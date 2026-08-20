      * Project 4 - School Student Registration System.
      * Registers students, tracks subject enrolments and exam marks,
      * and produces a class list and a fee balance report.
      *
      * STUDENTS-FILE is indexed on STU-ID. SUBJECTS-FILE is indexed on
      * a composite key, student ID + subject code. Subprograms CALCGRD
      * and FMTLINE are called for grade conversion and report-line
      * formatting. STUDENT-RECORD.CPY holds the student record layout.
      * SORT is used in Function 5 and Function 6.
      *
      * Every file I/O statement against STUDENTS-FILE/SUBJECTS-FILE is
      * followed by a FILE STATUS check - see paragraphs 8000-8210.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STUREG.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.

       SELECT STUDENTS-FILE
             ASSIGN TO "STUDENTS.DAT"
             ORGANIZATION IS INDEXED
             ACCESS MODE IS DYNAMIC
             RECORD KEY IS STU-ID
             FILE STATUS IS WS-STU-FS.

       SELECT SUBJECTS-FILE
             ASSIGN TO "SUBJECTS.DAT"
             ORGANIZATION IS INDEXED
             ACCESS MODE IS DYNAMIC
             RECORD KEY IS SUB-KEY
             FILE STATUS IS WS-SUB-FS.

       SELECT SORT-WORK
             ASSIGN TO "SRTWK1".

       SELECT FEE-SORT-WORK
             ASSIGN TO "SRTWK2".

       SELECT CLASS-LIST-RPT
             ASSIGN TO "CLASSLIST.TXT"
             ORGANIZATION IS LINE SEQUENTIAL
             FILE STATUS IS WS-RPT-FS.

       SELECT FEE-RPT
             ASSIGN TO "FEEBALANCE.TXT"
             ORGANIZATION IS LINE SEQUENTIAL
             FILE STATUS IS WS-FEE-RPT-FS.

       DATA DIVISION.
       FILE SECTION.

       FD  STUDENTS-FILE.
       COPY STUDENT-RECORD.

       FD  SUBJECTS-FILE.
       01  SUBJECT-RECORD.
           05  SUB-KEY.
               10  SUB-STU-ID           PIC X(8).
               10  SUB-CODE             PIC X(6).
           05  SUB-NAME                 PIC X(20).
           05  SUB-TEACHER              PIC X(20).
           05  SUB-MARKS                PIC 9(3).
           05  SUB-GRADE                PIC X(1).

       SD  SORT-WORK.
       01  SORT-RECORD.
           05  SRT-CLASS                PIC X(6).
           05  SRT-SURNAME              PIC X(15).
           05  SRT-FIRSTNAME            PIC X(15).
           05  SRT-ID                   PIC X(8).
           05  SRT-BALANCE              PIC 9(7)V99.

       SD  FEE-SORT-WORK.
       01  FEE-SORT-RECORD.
           05  SRT2-BALANCE             PIC 9(7)V99.
           05  SRT2-SURNAME             PIC X(15).
           05  SRT2-FIRSTNAME           PIC X(15).
           05  SRT2-CLASS               PIC X(6).
           05  SRT2-ID                  PIC X(8).

       FD  CLASS-LIST-RPT.
       01  CLASS-LIST-LINE              PIC X(80).

       FD  FEE-RPT.
       01  FEE-LIST-LINE                PIC X(80).

       WORKING-STORAGE SECTION.

      * control / menu fields
       01  WS-MENU-CHOICE                PIC X(1).
       01  WS-CONTINUE-SW                PIC X(1) VALUE "Y".

      * file status codes, checked after every I/O statement
       01  WS-STU-FS                     PIC XX.
       01  WS-SUB-FS                     PIC XX.
       01  WS-RPT-FS                     PIC XX.
       01  WS-FEE-RPT-FS                 PIC XX.

      * open / found switches
       01  WS-STU-OPEN-SW                PIC X(1) VALUE "N".
       01  WS-FOUND-SW                   PIC X(1) VALUE "N".
       01  WS-EOF-SW                     PIC X(1) VALUE "N".
       01  WS-EOF-SW2                    PIC X(1) VALUE "N".

      * input capture fields
       01  WS-INPUT-ID                   PIC X(8).
       01  WS-SUB-CODE-INPUT             PIC X(6).
       01  WS-FEE-INPUT                  PIC X(12).
       01  WS-MARKS-INPUT                PIC X(6).
       01  WS-CONFIRM                    PIC X(1).
       01  WS-CAPTURED-STATUS            PIC X(9).

      * report-building work fields
       01  WS-FULL-NAME                  PIC X(30).
       01  WS-FORMATTED-LINE             PIC X(80).
       01  WS-LIST-COUNT                 PIC 9(5) VALUE 0.
       01  WS-FEE-COUNT                  PIC 9(5) VALUE 0.
       01  WS-PAGE-SIZE                  PIC 9(2) VALUE 15.
       01  WS-PAGE-NO                    PIC 9(3) VALUE 0.
       01  WS-PAGE-NO-ED                 PIC ZZ9.
       01  WS-LINE-ON-PAGE               PIC 9(2) VALUE 0.

       PROCEDURE DIVISION.

      * Main control loop and startup.
       0000-MAIN-LOGIC.

           PERFORM 1000-INITIALIZE

           PERFORM UNTIL WS-CONTINUE-SW = "N"
             PERFORM 2000-DISPLAY-MENU
             PERFORM 3000-PROCESS-CHOICE
           END-PERFORM

           DISPLAY " "
           DISPLAY "Goodbye."
           STOP RUN.

       1000-INITIALIZE.

      * Create STUDENTS-FILE if this is the first run (status 35 means
      * "file does not exist" - a normal, expected condition on the
      * very first execution, not an error).
           OPEN INPUT STUDENTS-FILE
           IF WS-STU-FS = "00"
             CLOSE STUDENTS-FILE
           ELSE
             IF WS-STU-FS = "35"
               OPEN OUTPUT STUDENTS-FILE
               CLOSE STUDENTS-FILE
               DISPLAY "STUDENTS-FILE created (first run)."
             ELSE
               PERFORM 8000-DISPLAY-STU-FS-ERROR
             END-IF
           END-IF

      * Same idea for SUBJECTS-FILE.
           OPEN INPUT SUBJECTS-FILE
           IF WS-SUB-FS = "00"
             CLOSE SUBJECTS-FILE
           ELSE
             IF WS-SUB-FS = "35"
               OPEN OUTPUT SUBJECTS-FILE
               CLOSE SUBJECTS-FILE
               DISPLAY "SUBJECTS-FILE created (first run)."
             ELSE
               PERFORM 8100-DISPLAY-SUB-FS-ERROR
             END-IF
           END-IF.

       2000-DISPLAY-MENU.

           DISPLAY " "
           DISPLAY "================================================="
           DISPLAY "   GREENVALE SECONDARY SCHOOL - STUDENT REGISTER "
           DISPLAY "================================================="
           DISPLAY " 1. Register a new student"
           DISPLAY " 2. Enrol a student in a subject"
           DISPLAY " 3. Record examination marks"
           DISPLAY " 4. View student profile and grades"
           DISPLAY " 5. Class list (enrolled students, "
             "by class/surname)"
           DISPLAY " 6. Fee balance report"
           DISPLAY " 7. Withdraw a student"
           DISPLAY " 8. Exit"
           DISPLAY "-------------------------------------------------"
           DISPLAY "Enter your choice (1-8): " WITH NO ADVANCING
           ACCEPT WS-MENU-CHOICE.

       3000-PROCESS-CHOICE.

           EVALUATE WS-MENU-CHOICE
             WHEN "1" PERFORM 4100-REGISTER-STUDENT
             WHEN "2" PERFORM 4200-ENROL-SUBJECT
             WHEN "3" PERFORM 4300-RECORD-MARKS
             WHEN "4" PERFORM 4400-VIEW-PROFILE
             WHEN "5" PERFORM 4500-CLASS-LIST-REPORT
             WHEN "6" PERFORM 4600-FEE-BALANCE-REPORT
             WHEN "7" PERFORM 4700-WITHDRAW-STUDENT
             WHEN "8" MOVE "N" TO WS-CONTINUE-SW
             WHEN OTHER
               DISPLAY "Invalid choice - please enter 1-8."
           END-EVALUATE.

      * Function 1 - register a new student.
       4100-REGISTER-STUDENT.

           DISPLAY " "
           DISPLAY "----- REGISTER NEW STUDENT -----"
           DISPLAY "Enter Student ID (8 characters): " WITH NO ADVANCING
           ACCEPT WS-INPUT-ID

           PERFORM 8020-OPEN-STUDENTS-IO

           IF WS-STU-FS NOT = "00"
             DISPLAY "Cannot open student file - registration aborted."
           ELSE
             MOVE WS-INPUT-ID TO STU-ID
             READ STUDENTS-FILE
               INVALID KEY
                 CONTINUE
             END-READ

             IF WS-STU-FS = "00"
               DISPLAY "A student with ID " WS-INPUT-ID
                 " already exists."
             ELSE
               IF WS-STU-FS NOT = "23"
                 PERFORM 8000-DISPLAY-STU-FS-ERROR
               ELSE
                 MOVE WS-INPUT-ID TO STU-ID
                 DISPLAY "Surname: " WITH NO ADVANCING
                 ACCEPT STU-SURNAME
                 DISPLAY "First Name: " WITH NO ADVANCING
                 ACCEPT STU-FIRSTNAME
                 DISPLAY "Date of Birth (YYYY-MM-DD): "
                   WITH NO ADVANCING
                 ACCEPT STU-DOB
                 DISPLAY "Gender (M/F): " WITH NO ADVANCING
                 ACCEPT STU-GENDER
                 DISPLAY "Class (e.g. F3A): " WITH NO ADVANCING
                 ACCEPT STU-CLASS
                 DISPLAY "Guardian Name: " WITH NO ADVANCING
                 ACCEPT STU-GUARDIAN-NAME
                 DISPLAY "Guardian Phone: " WITH NO ADVANCING
                 ACCEPT STU-GUARDIAN-PHONE
                 DISPLAY "Initial Fee Balance (e.g. 15000.00): "
                   WITH NO ADVANCING
                 ACCEPT WS-FEE-INPUT
                 MOVE FUNCTION NUMVAL(WS-FEE-INPUT) TO STU-FEE-BALANCE
                 SET STU-IS-ENROLLED TO TRUE

                 WRITE STUDENT-RECORD
                 IF WS-STU-FS = "00"
                   DISPLAY "Student " WS-INPUT-ID
                     " registered successfully."
                 ELSE
                   PERFORM 8000-DISPLAY-STU-FS-ERROR
                 END-IF
               END-IF
             END-IF

             CLOSE STUDENTS-FILE
             IF WS-STU-FS NOT = "00"
               PERFORM 8000-DISPLAY-STU-FS-ERROR
             END-IF
           END-IF.

      * Function 2 - enrol a student in a subject.
       4200-ENROL-SUBJECT.

           DISPLAY " "
           DISPLAY "----- ENROL STUDENT IN SUBJECT -----"
           DISPLAY "Enter Student ID: " WITH NO ADVANCING
           ACCEPT WS-INPUT-ID

           PERFORM 8020-OPEN-STUDENTS-IO

           IF WS-STU-FS NOT = "00"
             DISPLAY "Cannot open student file - enrolment aborted."
           ELSE
             MOVE WS-INPUT-ID TO STU-ID
             READ STUDENTS-FILE
               INVALID KEY
                 CONTINUE
             END-READ

             IF WS-STU-FS = "23"
               DISPLAY "No student found with ID " WS-INPUT-ID "."
               CLOSE STUDENTS-FILE
             ELSE
               IF WS-STU-FS NOT = "00"
                 PERFORM 8000-DISPLAY-STU-FS-ERROR
                 CLOSE STUDENTS-FILE
               ELSE
                 MOVE STU-STATUS TO WS-CAPTURED-STATUS
                 CLOSE STUDENTS-FILE
                 IF WS-STU-FS NOT = "00"
                   PERFORM 8000-DISPLAY-STU-FS-ERROR
                 END-IF

                 IF WS-CAPTURED-STATUS NOT = "ENROLLED "
                   DISPLAY "Student " WS-INPUT-ID
                     " is WITHDRAWN; cannot enrol in new subjects."
                 ELSE
                   PERFORM 4210-ADD-SUBJECT-ENROLMENT
                 END-IF
               END-IF
             END-IF
           END-IF.

       4210-ADD-SUBJECT-ENROLMENT.

           PERFORM 8021-OPEN-SUBJECTS-IO

           IF WS-SUB-FS NOT = "00"
             DISPLAY "Cannot open subjects file - enrolment aborted."
           ELSE
             DISPLAY "Subject Code (up to 6 characters): "
               WITH NO ADVANCING
             ACCEPT WS-SUB-CODE-INPUT

             MOVE WS-INPUT-ID       TO SUB-STU-ID
             MOVE WS-SUB-CODE-INPUT TO SUB-CODE
             READ SUBJECTS-FILE
               INVALID KEY
                 CONTINUE
             END-READ

             IF WS-SUB-FS = "00"
               DISPLAY "Student is already enrolled in "
                 WS-SUB-CODE-INPUT "."
             ELSE
               IF WS-SUB-FS NOT = "23"
                 PERFORM 8100-DISPLAY-SUB-FS-ERROR
               ELSE
                 DISPLAY "Subject Name: " WITH NO ADVANCING
                 ACCEPT SUB-NAME
                 DISPLAY "Teacher: " WITH NO ADVANCING
                 ACCEPT SUB-TEACHER
                 MOVE 0      TO SUB-MARKS
                 MOVE SPACES TO SUB-GRADE

                 WRITE SUBJECT-RECORD
                 IF WS-SUB-FS = "00"
                   DISPLAY "Enrolled " WS-INPUT-ID " in "
                     WS-SUB-CODE-INPUT " successfully."
                 ELSE
                   PERFORM 8100-DISPLAY-SUB-FS-ERROR
                 END-IF
               END-IF
             END-IF

             CLOSE SUBJECTS-FILE
             IF WS-SUB-FS NOT = "00"
               PERFORM 8100-DISPLAY-SUB-FS-ERROR
             END-IF
           END-IF.

      * Function 3 - record examination marks for a student/subject.
       4300-RECORD-MARKS.

           DISPLAY " "
           DISPLAY "----- RECORD EXAMINATION MARKS -----"
           DISPLAY "Enter Student ID: " WITH NO ADVANCING
           ACCEPT WS-INPUT-ID
           DISPLAY "Enter Subject Code: " WITH NO ADVANCING
           ACCEPT WS-SUB-CODE-INPUT

           PERFORM 8021-OPEN-SUBJECTS-IO

           IF WS-SUB-FS NOT = "00"
             DISPLAY "Cannot open subjects file - operation aborted."
           ELSE
             MOVE WS-INPUT-ID       TO SUB-STU-ID
             MOVE WS-SUB-CODE-INPUT TO SUB-CODE
             READ SUBJECTS-FILE
               INVALID KEY
                 CONTINUE
             END-READ

             IF WS-SUB-FS = "23"
               DISPLAY "No enrolment found for " WS-INPUT-ID "/"
                 WS-SUB-CODE-INPUT "."
             ELSE
               IF WS-SUB-FS NOT = "00"
                 PERFORM 8100-DISPLAY-SUB-FS-ERROR
               ELSE
                 DISPLAY "Marks obtained (0-100): " WITH NO ADVANCING
                 ACCEPT WS-MARKS-INPUT
                 MOVE FUNCTION NUMVAL(WS-MARKS-INPUT) TO SUB-MARKS

                 IF SUB-MARKS > 100
                   DISPLAY "Invalid mark - must be 0-100. "
                     "Entry not saved."
                 ELSE
                   CALL "CALCGRD" USING SUB-MARKS SUB-GRADE

                   REWRITE SUBJECT-RECORD
                   IF WS-SUB-FS = "00"
                     DISPLAY "Marks recorded. Grade: " SUB-GRADE
                   ELSE
                     PERFORM 8100-DISPLAY-SUB-FS-ERROR
                   END-IF
                 END-IF
               END-IF
             END-IF

             CLOSE SUBJECTS-FILE
             IF WS-SUB-FS NOT = "00"
               PERFORM 8100-DISPLAY-SUB-FS-ERROR
             END-IF
           END-IF.

      * Function 4 - look up a student's profile and subject grades.
       4400-VIEW-PROFILE.

           DISPLAY " "
           DISPLAY "----- STUDENT PROFILE -----"
           DISPLAY "Enter Student ID: " WITH NO ADVANCING
           ACCEPT WS-INPUT-ID
           MOVE "N" TO WS-FOUND-SW

           PERFORM 8022-OPEN-STUDENTS-INPUT

           IF WS-STU-OPEN-SW = "Y"
             MOVE WS-INPUT-ID TO STU-ID
             READ STUDENTS-FILE
               INVALID KEY
                 CONTINUE
             END-READ

             IF WS-STU-FS = "23"
               DISPLAY "No student found with ID " WS-INPUT-ID "."
             ELSE
               IF WS-STU-FS NOT = "00"
                 PERFORM 8000-DISPLAY-STU-FS-ERROR
               ELSE
                 MOVE "Y" TO WS-FOUND-SW
                 DISPLAY " "
                 DISPLAY "Student ID    : " STU-ID
                 DISPLAY "Name          : " STU-FIRSTNAME " "
                   STU-SURNAME
                 DISPLAY "Date of Birth : " STU-DOB
                 DISPLAY "Gender        : " STU-GENDER
                 DISPLAY "Class         : " STU-CLASS
                 DISPLAY "Guardian      : " STU-GUARDIAN-NAME
                   " (" STU-GUARDIAN-PHONE ")"
                 DISPLAY "Fee Balance   : " STU-FEE-BALANCE
                 DISPLAY "Status        : " STU-STATUS
               END-IF
             END-IF

             CLOSE STUDENTS-FILE
             IF WS-STU-FS NOT = "00"
               PERFORM 8000-DISPLAY-STU-FS-ERROR
             END-IF
           END-IF

           IF WS-FOUND-SW = "Y"
             PERFORM 4410-LIST-STUDENT-SUBJECTS
           END-IF.

       4410-LIST-STUDENT-SUBJECTS.

           DISPLAY " "
           DISPLAY "Subjects Enrolled:"
           DISPLAY "  CODE    SUBJECT              TEACHER          "
             "MARKS  GRADE"
           DISPLAY "  ------  -------------------  -------------------"
             "-----  -----"
           MOVE 0 TO WS-LIST-COUNT

           OPEN INPUT SUBJECTS-FILE
           IF WS-SUB-FS = "35"
             DISPLAY "  (no subjects file yet)"
           ELSE
             IF WS-SUB-FS NOT = "00"
               PERFORM 8100-DISPLAY-SUB-FS-ERROR
             ELSE
               MOVE WS-INPUT-ID  TO SUB-STU-ID
               MOVE LOW-VALUES   TO SUB-CODE

               START SUBJECTS-FILE KEY IS NOT LESS THAN SUB-KEY
                 INVALID KEY
                   MOVE "10" TO WS-SUB-FS
               END-START

               PERFORM UNTIL WS-SUB-FS NOT = "00"
                 READ SUBJECTS-FILE NEXT RECORD
                   AT END
                     CONTINUE
                 END-READ
                 IF WS-SUB-FS = "00"
                   IF SUB-STU-ID = WS-INPUT-ID
                     DISPLAY "  " SUB-CODE "  " SUB-NAME "  "
                       SUB-TEACHER "  " SUB-MARKS "    "
                       SUB-GRADE
                     ADD 1 TO WS-LIST-COUNT
                   ELSE
                     MOVE "10" TO WS-SUB-FS
                   END-IF
                 END-IF
               END-PERFORM

               CLOSE SUBJECTS-FILE
               IF WS-SUB-FS NOT = "00"
                 PERFORM 8100-DISPLAY-SUB-FS-ERROR
               END-IF

               IF WS-LIST-COUNT = 0
                 DISPLAY "  (not enrolled in any subjects yet)"
               END-IF
             END-IF
           END-IF.

      * Function 5 - class list of enrolled students, sorted by class
      * then surname (uses SORT).
       4500-CLASS-LIST-REPORT.

           DISPLAY " "
           DISPLAY "----- CLASS LIST REPORT (Enrolled Students) -----"

           SORT SORT-WORK
             ON ASCENDING KEY SRT-CLASS
             ON ASCENDING KEY SRT-SURNAME
             INPUT PROCEDURE IS 5000-CLASS-LIST-SORT-IN
             OUTPUT PROCEDURE IS 5100-CLASS-LIST-SORT-OUT

           IF SORT-RETURN NOT = 0
             DISPLAY "SORT ERROR - RETURN CODE: " SORT-RETURN
           END-IF.

       5000-CLASS-LIST-SORT-IN.

           PERFORM 8022-OPEN-STUDENTS-INPUT

           IF WS-STU-OPEN-SW = "Y"
             PERFORM UNTIL WS-STU-FS NOT = "00"
               READ STUDENTS-FILE NEXT RECORD
                 AT END
                   CONTINUE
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
               ELSE
                 IF WS-STU-FS NOT = "10"
                   PERFORM 8000-DISPLAY-STU-FS-ERROR
                 END-IF
               END-IF
             END-PERFORM

             CLOSE STUDENTS-FILE
             IF WS-STU-FS NOT = "00" AND WS-STU-FS NOT = "10"
               PERFORM 8000-DISPLAY-STU-FS-ERROR
             END-IF
           END-IF.

       5100-CLASS-LIST-SORT-OUT.

           MOVE 0 TO WS-LIST-COUNT
           OPEN OUTPUT CLASS-LIST-RPT

           IF WS-RPT-FS NOT = "00"
             PERFORM 8200-DISPLAY-RPT-FS-ERROR
           ELSE
             DISPLAY " "
             DISPLAY "STUDENT NAME                    CLASS   "
               "FEE BALANCE"
             DISPLAY "------------------------------  ------  "
               "-----------"

             MOVE "N" TO WS-EOF-SW
             PERFORM UNTIL WS-EOF-SW = "Y"
               RETURN SORT-WORK
                 AT END
                   MOVE "Y" TO WS-EOF-SW
               END-RETURN

               IF WS-EOF-SW NOT = "Y"
                 ADD 1 TO WS-LIST-COUNT
                 MOVE SPACES TO WS-FULL-NAME
                 STRING SRT-SURNAME    DELIMITED BY SPACE
                   ", "           DELIMITED BY SIZE
                   SRT-FIRSTNAME  DELIMITED BY SPACE
                 INTO WS-FULL-NAME
                 END-STRING

                 CALL "FMTLINE" USING WS-FULL-NAME SRT-CLASS
                   SRT-BALANCE WS-FORMATTED-LINE
                 DISPLAY WS-FORMATTED-LINE

                 MOVE WS-FORMATTED-LINE TO CLASS-LIST-LINE
                 WRITE CLASS-LIST-LINE
                 IF WS-RPT-FS NOT = "00"
                   PERFORM 8200-DISPLAY-RPT-FS-ERROR
                 END-IF
               END-IF
             END-PERFORM

             CLOSE CLASS-LIST-RPT
             IF WS-RPT-FS NOT = "00"
               PERFORM 8200-DISPLAY-RPT-FS-ERROR
             END-IF

             DISPLAY " "
             IF WS-LIST-COUNT = 0
               DISPLAY "No enrolled students found."
             ELSE
               DISPLAY "Total enrolled students listed: "
                 WS-LIST-COUNT "."
               DISPLAY "Saved to CLASSLIST.TXT"
             END-IF
           END-IF.

      * Function 6 - fee balance report, balance > 0, sorted by balance
      * descending, paginated (uses SORT).
       4600-FEE-BALANCE-REPORT.

           DISPLAY " "
           DISPLAY "----- FEE BALANCE REPORT "
             "(Balance > 0, Descending) -----"

           SORT FEE-SORT-WORK
             ON DESCENDING KEY SRT2-BALANCE
             INPUT PROCEDURE IS 6000-FEE-SORT-IN
             OUTPUT PROCEDURE IS 6100-FEE-SORT-OUT

           IF SORT-RETURN NOT = 0
             DISPLAY "SORT ERROR - RETURN CODE: " SORT-RETURN
           END-IF.

       6000-FEE-SORT-IN.

           PERFORM 8022-OPEN-STUDENTS-INPUT

           IF WS-STU-OPEN-SW = "Y"
             PERFORM UNTIL WS-STU-FS NOT = "00"
               READ STUDENTS-FILE NEXT RECORD
                 AT END
                   CONTINUE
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
               ELSE
                 IF WS-STU-FS NOT = "10"
                   PERFORM 8000-DISPLAY-STU-FS-ERROR
                 END-IF
               END-IF
             END-PERFORM

             CLOSE STUDENTS-FILE
             IF WS-STU-FS NOT = "00" AND WS-STU-FS NOT = "10"
               PERFORM 8000-DISPLAY-STU-FS-ERROR
             END-IF
           END-IF.

       6100-FEE-SORT-OUT.

           MOVE 0            TO WS-FEE-COUNT
           MOVE 0            TO WS-PAGE-NO
           MOVE WS-PAGE-SIZE TO WS-LINE-ON-PAGE
           OPEN OUTPUT FEE-RPT

           IF WS-FEE-RPT-FS NOT = "00"
             PERFORM 8210-DISPLAY-FEE-RPT-FS-ERROR
           ELSE
             MOVE "N" TO WS-EOF-SW2
             PERFORM UNTIL WS-EOF-SW2 = "Y"
               RETURN FEE-SORT-WORK
                 AT END
                   MOVE "Y" TO WS-EOF-SW2
               END-RETURN

               IF WS-EOF-SW2 NOT = "Y"
                 IF WS-LINE-ON-PAGE >= WS-PAGE-SIZE
                   ADD 1 TO WS-PAGE-NO
                   MOVE 0 TO WS-LINE-ON-PAGE
                   PERFORM 6200-WRITE-FEE-PAGE-HEADER
                 END-IF

                 ADD 1 TO WS-FEE-COUNT
                 ADD 1 TO WS-LINE-ON-PAGE

                 MOVE SPACES TO WS-FULL-NAME
                 STRING SRT2-SURNAME    DELIMITED BY SPACE
                   ", "            DELIMITED BY SIZE
                   SRT2-FIRSTNAME  DELIMITED BY SPACE
                 INTO WS-FULL-NAME
                 END-STRING

                 CALL "FMTLINE" USING WS-FULL-NAME SRT2-CLASS
                   SRT2-BALANCE WS-FORMATTED-LINE
                 DISPLAY WS-FORMATTED-LINE

                 MOVE WS-FORMATTED-LINE TO FEE-LIST-LINE
                 WRITE FEE-LIST-LINE
                 IF WS-FEE-RPT-FS NOT = "00"
                   PERFORM 8210-DISPLAY-FEE-RPT-FS-ERROR
                 END-IF
               END-IF
             END-PERFORM

             CLOSE FEE-RPT
             IF WS-FEE-RPT-FS NOT = "00"
               PERFORM 8210-DISPLAY-FEE-RPT-FS-ERROR
             END-IF

             DISPLAY " "
             IF WS-FEE-COUNT = 0
               DISPLAY "No students with an outstanding balance."
             ELSE
               DISPLAY "Total students listed: " WS-FEE-COUNT
                 " across " WS-PAGE-NO " page(s)."
               DISPLAY "Saved to FEEBALANCE.TXT"
             END-IF
           END-IF.

       6200-WRITE-FEE-PAGE-HEADER.

           MOVE WS-PAGE-NO TO WS-PAGE-NO-ED
           DISPLAY " "
           DISPLAY "FEE BALANCE REPORT - PAGE " WS-PAGE-NO-ED
           DISPLAY "STUDENT NAME                    CLASS   "
             "FEE BALANCE"
           DISPLAY "------------------------------  ------  "
             "-----------"

           MOVE SPACES TO FEE-LIST-LINE
           STRING "FEE BALANCE REPORT - PAGE " DELIMITED BY SIZE
             WS-PAGE-NO-ED               DELIMITED BY SIZE
           INTO FEE-LIST-LINE
           END-STRING
           WRITE FEE-LIST-LINE
           IF WS-FEE-RPT-FS NOT = "00"
             PERFORM 8210-DISPLAY-FEE-RPT-FS-ERROR
           END-IF

           MOVE "STUDENT NAME                    CLASS   FEE BALANCE"
             TO FEE-LIST-LINE
           WRITE FEE-LIST-LINE
           IF WS-FEE-RPT-FS NOT = "00"
             PERFORM 8210-DISPLAY-FEE-RPT-FS-ERROR
           END-IF

           MOVE "------------------------------  ------  -----------"
             TO FEE-LIST-LINE
           WRITE FEE-LIST-LINE
           IF WS-FEE-RPT-FS NOT = "00"
             PERFORM 8210-DISPLAY-FEE-RPT-FS-ERROR
           END-IF.

      * Function 7 - withdraw a student, with confirmation.
       4700-WITHDRAW-STUDENT.

           DISPLAY " "
           DISPLAY "----- WITHDRAW STUDENT -----"
           DISPLAY "Enter Student ID: " WITH NO ADVANCING
           ACCEPT WS-INPUT-ID

           PERFORM 8020-OPEN-STUDENTS-IO

           IF WS-STU-FS NOT = "00"
             DISPLAY "Cannot open student file - operation aborted."
           ELSE
             MOVE WS-INPUT-ID TO STU-ID
             READ STUDENTS-FILE
               INVALID KEY
                 CONTINUE
             END-READ

             IF WS-STU-FS = "23"
               DISPLAY "No student found with ID " WS-INPUT-ID "."
             ELSE
               IF WS-STU-FS NOT = "00"
                 PERFORM 8000-DISPLAY-STU-FS-ERROR
               ELSE
                 IF STU-IS-WITHDRAWN
                   DISPLAY "Student " WS-INPUT-ID " ("
                     STU-FIRSTNAME " " STU-SURNAME
                     ") is already withdrawn."
                 ELSE
                   DISPLAY "Student found: " STU-FIRSTNAME " "
                     STU-SURNAME " - Class " STU-CLASS
                   DISPLAY "Confirm withdrawal? (Y/N): "
                     WITH NO ADVANCING
                   ACCEPT WS-CONFIRM

                   IF WS-CONFIRM = "Y" OR WS-CONFIRM = "y"
                     SET STU-IS-WITHDRAWN TO TRUE
                     REWRITE STUDENT-RECORD
                     IF WS-STU-FS = "00"
                       DISPLAY "Student " WS-INPUT-ID
                         " has been withdrawn."
                     ELSE
                       PERFORM 8000-DISPLAY-STU-FS-ERROR
                     END-IF
                   ELSE
                     DISPLAY "Withdrawal cancelled."
                   END-IF
                 END-IF
               END-IF
             END-IF

             CLOSE STUDENTS-FILE
             IF WS-STU-FS NOT = "00"
               PERFORM 8000-DISPLAY-STU-FS-ERROR
             END-IF
           END-IF.

      * File-open helpers and file status error messages.
       8020-OPEN-STUDENTS-IO.

           OPEN I-O STUDENTS-FILE
           IF WS-STU-FS = "35"
             OPEN OUTPUT STUDENTS-FILE
             CLOSE STUDENTS-FILE
             OPEN I-O STUDENTS-FILE
           END-IF
           IF WS-STU-FS NOT = "00"
             PERFORM 8000-DISPLAY-STU-FS-ERROR
           END-IF.

       8021-OPEN-SUBJECTS-IO.

           OPEN I-O SUBJECTS-FILE
           IF WS-SUB-FS = "35"
             OPEN OUTPUT SUBJECTS-FILE
             CLOSE SUBJECTS-FILE
             OPEN I-O SUBJECTS-FILE
           END-IF
           IF WS-SUB-FS NOT = "00"
             PERFORM 8100-DISPLAY-SUB-FS-ERROR
           END-IF.

       8022-OPEN-STUDENTS-INPUT.

           MOVE "N" TO WS-STU-OPEN-SW
           OPEN INPUT STUDENTS-FILE
           IF WS-STU-FS = "00"
             MOVE "Y" TO WS-STU-OPEN-SW
           ELSE
             IF WS-STU-FS = "35"
               DISPLAY "No student records found yet."
             ELSE
               PERFORM 8000-DISPLAY-STU-FS-ERROR
             END-IF
           END-IF.

       8000-DISPLAY-STU-FS-ERROR.

           DISPLAY "*** STUDENTS-FILE ERROR - FILE STATUS: "
             WS-STU-FS " ***"
           EVALUATE WS-STU-FS
             WHEN "22" DISPLAY "    (Duplicate key)"
             WHEN "23" DISPLAY "    (Record not found)"
             WHEN "35" DISPLAY "    (File does not exist)"
             WHEN "41" DISPLAY "    (File already open)"
             WHEN "42" DISPLAY "    (File not open)"
             WHEN "43" DISPLAY "    (No current record for "
                     "REWRITE/DELETE)"
             WHEN "48" DISPLAY "    (WRITE attempted - file not open "
                     "OUTPUT/I-O)"
             WHEN "49" DISPLAY "    (Invalid operation for open mode)"
             WHEN OTHER DISPLAY "    (See COBOL FILE STATUS code table)"
           END-EVALUATE.

       8100-DISPLAY-SUB-FS-ERROR.

           DISPLAY "*** SUBJECTS-FILE ERROR - FILE STATUS: "
             WS-SUB-FS " ***"
           EVALUATE WS-SUB-FS
             WHEN "22" DISPLAY "    (Duplicate key)"
             WHEN "23" DISPLAY "    (Record not found)"
             WHEN "35" DISPLAY "    (File does not exist)"
             WHEN "41" DISPLAY "    (File already open)"
             WHEN "42" DISPLAY "    (File not open)"
             WHEN "43" DISPLAY "    (No current record for "
                     "REWRITE/DELETE)"
             WHEN OTHER DISPLAY "    (See COBOL FILE STATUS code table)"
           END-EVALUATE.

       8200-DISPLAY-RPT-FS-ERROR.

           DISPLAY "*** CLASSLIST.TXT ERROR - FILE STATUS: "
             WS-RPT-FS " ***".

       8210-DISPLAY-FEE-RPT-FS-ERROR.

           DISPLAY "*** FEEBALANCE.TXT ERROR - FILE STATUS: "
             WS-FEE-RPT-FS " ***".

