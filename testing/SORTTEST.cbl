       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
       SELECT STUDENTS-SEQ ASSIGN TO "STUDENTS_SEQ.TXT"
             ORGANIZATION IS LINE SEQUENTIAL
             FILE STATUS IS WS-STU-FS.

       SELECT SORT-WORK ASSIGN TO "SRTWK1".
       SELECT FEE-SORT-WORK ASSIGN TO "SRTWK2".

       DATA DIVISION.
       FILE SECTION.
       FD  STUDENTS-SEQ.
       COPY STUDENT-RECORD.

       SD  SORT-WORK.
       01  SORT-RECORD.
           05  SRT-CLASS                PIC X(6).
           05  SRT-SURNAME               PIC X(15).
           05  SRT-FIRSTNAME             PIC X(15).
           05  SRT-ID                    PIC X(8).
           05  SRT-BALANCE               PIC 9(7)V99.

       SD  FEE-SORT-WORK.
       01  FEE-SORT-RECORD.
           05  SRT2-BALANCE              PIC 9(7)V99.
           05  SRT2-SURNAME              PIC X(15).
           05  SRT2-FIRSTNAME            PIC X(15).
           05  SRT2-CLASS                PIC X(6).
           05  SRT2-ID                   PIC X(8).

       WORKING-STORAGE SECTION.
       01  WS-STU-FS          PIC XX.
       01  WS-EOF-SW           PIC X VALUE "N".
       01  WS-EOF-SW2          PIC X VALUE "N".
       01  WS-FULL-NAME        PIC X(30).
       01  WS-FORMATTED-LINE   PIC X(80).
       01  WS-LIST-COUNT       PIC 9(5) VALUE 0.
       01  WS-FEE-COUNT        PIC 9(5) VALUE 0.
       01  WS-PAGE-SIZE        PIC 9(2) VALUE 2.
       01  WS-PAGE-NO          PIC 9(3) VALUE 0.
       01  WS-PAGE-NO-ED       PIC ZZ9.
       01  WS-LINE-ON-PAGE     PIC 9(2) VALUE 0.

       PROCEDURE DIVISION.

       0000-MAIN.
           DISPLAY "=== TESTING FUNCTION 5 LOGIC: CLASS LIST SORT ==="
           SORT SORT-WORK
             ON ASCENDING KEY SRT-CLASS
             ON ASCENDING KEY SRT-SURNAME
             INPUT PROCEDURE IS 5000-CLASS-LIST-SORT-IN
             OUTPUT PROCEDURE IS 5100-CLASS-LIST-SORT-OUT
           IF SORT-RETURN NOT = 0
             DISPLAY "SORT ERROR - RETURN CODE: " SORT-RETURN
           END-IF

           DISPLAY " "
           DISPLAY "=== TESTING FUNCTION 6 LOGIC: FEE BALANCE SORT "
             "(PAGE SIZE=2) ==="
           SORT FEE-SORT-WORK
             ON DESCENDING KEY SRT2-BALANCE
             INPUT PROCEDURE IS 6000-FEE-SORT-IN
             OUTPUT PROCEDURE IS 6100-FEE-SORT-OUT
           IF SORT-RETURN NOT = 0
             DISPLAY "SORT ERROR - RETURN CODE: " SORT-RETURN
           END-IF

           STOP RUN.

       5000-CLASS-LIST-SORT-IN.
           OPEN INPUT STUDENTS-SEQ
           PERFORM UNTIL WS-STU-FS NOT = "00"
             READ STUDENTS-SEQ
               AT END CONTINUE
             END-READ
             IF WS-STU-FS = "00"
               IF STU-IS-ENROLLED
                 MOVE STU-CLASS       TO SRT-CLASS
                 MOVE STU-SURNAME     TO SRT-SURNAME
                 MOVE STU-FIRSTNAME   TO SRT-FIRSTNAME
                 MOVE STU-ID          TO SRT-ID
                 MOVE STU-FEE-BALANCE TO SRT-BALANCE
                 RELEASE SORT-RECORD
               END-IF
             END-IF
           END-PERFORM
           CLOSE STUDENTS-SEQ.

       5100-CLASS-LIST-SORT-OUT.
           MOVE 0 TO WS-LIST-COUNT
           DISPLAY "STUDENT NAME                    CLASS   FEE BALANCE"
           MOVE "N" TO WS-EOF-SW
           PERFORM UNTIL WS-EOF-SW = "Y"
             RETURN SORT-WORK
               AT END MOVE "Y" TO WS-EOF-SW
             END-RETURN
             IF WS-EOF-SW NOT = "Y"
               ADD 1 TO WS-LIST-COUNT
               MOVE SPACES TO WS-FULL-NAME
               STRING SRT-SURNAME DELIMITED BY SPACE
                 ", " DELIMITED BY SIZE
                 SRT-FIRSTNAME DELIMITED BY SPACE
               INTO WS-FULL-NAME
               END-STRING
               CALL "FMTLINE" USING WS-FULL-NAME SRT-CLASS
                 SRT-BALANCE WS-FORMATTED-LINE
               DISPLAY WS-FORMATTED-LINE
             END-IF
           END-PERFORM
           DISPLAY "Total enrolled listed: " WS-LIST-COUNT.

       6000-FEE-SORT-IN.
           OPEN INPUT STUDENTS-SEQ
           PERFORM UNTIL WS-STU-FS NOT = "00"
             READ STUDENTS-SEQ
               AT END CONTINUE
             END-READ
             IF WS-STU-FS = "00"
               IF STU-FEE-BALANCE > 0
                 MOVE STU-FEE-BALANCE TO SRT2-BALANCE
                 MOVE STU-SURNAME     TO SRT2-SURNAME
                 MOVE STU-FIRSTNAME   TO SRT2-FIRSTNAME
                 MOVE STU-CLASS       TO SRT2-CLASS
                 MOVE STU-ID          TO SRT2-ID
                 RELEASE FEE-SORT-RECORD
               END-IF
             END-IF
           END-PERFORM
           CLOSE STUDENTS-SEQ.

       6100-FEE-SORT-OUT.
           MOVE 0 TO WS-FEE-COUNT
           MOVE 0 TO WS-PAGE-NO
           MOVE WS-PAGE-SIZE TO WS-LINE-ON-PAGE
           MOVE "N" TO WS-EOF-SW2
           PERFORM UNTIL WS-EOF-SW2 = "Y"
             RETURN FEE-SORT-WORK
               AT END MOVE "Y" TO WS-EOF-SW2
             END-RETURN
             IF WS-EOF-SW2 NOT = "Y"
               IF WS-LINE-ON-PAGE >= WS-PAGE-SIZE
                 ADD 1 TO WS-PAGE-NO
                 MOVE 0 TO WS-LINE-ON-PAGE
                 MOVE WS-PAGE-NO TO WS-PAGE-NO-ED
                 DISPLAY " "
                 DISPLAY "FEE BALANCE REPORT - PAGE " WS-PAGE-NO-ED
                 DISPLAY "STUDENT NAME                    CLASS   "
                   "FEE BALANCE"
               END-IF
               ADD 1 TO WS-FEE-COUNT
               ADD 1 TO WS-LINE-ON-PAGE
               MOVE SPACES TO WS-FULL-NAME
               STRING SRT2-SURNAME DELIMITED BY SPACE
                 ", " DELIMITED BY SIZE
                 SRT2-FIRSTNAME DELIMITED BY SPACE
               INTO WS-FULL-NAME
               END-STRING
               CALL "FMTLINE" USING WS-FULL-NAME SRT2-CLASS
                 SRT2-BALANCE WS-FORMATTED-LINE
               DISPLAY WS-FORMATTED-LINE
             END-IF
           END-PERFORM
           DISPLAY " "
           DISPLAY "Total with balance>0: " WS-FEE-COUNT
             " across " WS-PAGE-NO " page(s).".

