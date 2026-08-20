      * Test-only utility - writes sample student records to a plain
      * sequential file, used only to prove the report/SORT logic
      * (see SORTTEST.cbl). Not part of the required submission.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOADTEST.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.

       SELECT STUDENTS-SEQ ASSIGN TO "STUDENTS_SEQ.TXT"
             ORGANIZATION IS LINE SEQUENTIAL.

       DATA DIVISION.
       FILE SECTION.
       FD  STUDENTS-SEQ.
       COPY STUDENT-RECORD.

       PROCEDURE DIVISION.

       0000-MAIN.

           OPEN OUTPUT STUDENTS-SEQ

           MOVE "S001"          TO STU-ID
           MOVE "MUTISO"        TO STU-SURNAME
           MOVE "JANE"          TO STU-FIRSTNAME
           MOVE "2009-04-12"    TO STU-DOB
           MOVE "F"             TO STU-GENDER
           MOVE "F3A"           TO STU-CLASS
           MOVE "PETER MUTISO"  TO STU-GUARDIAN-NAME
           MOVE "0722000111"    TO STU-GUARDIAN-PHONE
           MOVE 15750.50        TO STU-FEE-BALANCE
           SET STU-IS-ENROLLED TO TRUE
           WRITE STUDENT-RECORD

           MOVE "S002"          TO STU-ID
           MOVE "ABDI"          TO STU-SURNAME
           MOVE "OMAR"          TO STU-FIRSTNAME
           MOVE "2008-11-02"    TO STU-DOB
           MOVE "M"             TO STU-GENDER
           MOVE "F3A"           TO STU-CLASS
           MOVE "FATUMA ABDI"   TO STU-GUARDIAN-NAME
           MOVE "0733000222"    TO STU-GUARDIAN-PHONE
           MOVE 0               TO STU-FEE-BALANCE
           SET STU-IS-ENROLLED TO TRUE
           WRITE STUDENT-RECORD

           MOVE "S003"          TO STU-ID
           MOVE "KAMAU"         TO STU-SURNAME
           MOVE "BRIAN"         TO STU-FIRSTNAME
           MOVE "2009-01-20"    TO STU-DOB
           MOVE "M"             TO STU-GENDER
           MOVE "F2B"           TO STU-CLASS
           MOVE "ALICE KAMAU"   TO STU-GUARDIAN-NAME
           MOVE "0700000333"    TO STU-GUARDIAN-PHONE
           MOVE 42300.00        TO STU-FEE-BALANCE
           SET STU-IS-ENROLLED TO TRUE
           WRITE STUDENT-RECORD

           MOVE "S004"          TO STU-ID
           MOVE "NJERI"         TO STU-SURNAME
           MOVE "GRACE"         TO STU-FIRSTNAME
           MOVE "2008-06-30"    TO STU-DOB
           MOVE "F"             TO STU-GENDER
           MOVE "F2B"           TO STU-CLASS
           MOVE "JOHN NJERI"    TO STU-GUARDIAN-NAME
           MOVE "0711000444"    TO STU-GUARDIAN-PHONE
           MOVE 8900.25         TO STU-FEE-BALANCE
           SET STU-IS-WITHDRAWN TO TRUE
           WRITE STUDENT-RECORD

           MOVE "S005"          TO STU-ID
           MOVE "OTIENO"        TO STU-SURNAME
           MOVE "KEVIN"         TO STU-FIRSTNAME
           MOVE "2009-09-09"    TO STU-DOB
           MOVE "M"             TO STU-GENDER
           MOVE "F1A"           TO STU-CLASS
           MOVE "MARY OTIENO"   TO STU-GUARDIAN-NAME
           MOVE "0799000555"    TO STU-GUARDIAN-PHONE
           MOVE 61200.75        TO STU-FEE-BALANCE
           SET STU-IS-ENROLLED TO TRUE
           WRITE STUDENT-RECORD

           MOVE "S006"          TO STU-ID
           MOVE "WANJIRU"       TO STU-SURNAME
           MOVE "ANN"           TO STU-FIRSTNAME
           MOVE "2009-03-15"    TO STU-DOB
           MOVE "F"             TO STU-GENDER
           MOVE "F1A"           TO STU-CLASS
           MOVE "SAMUEL WANJIRU" TO STU-GUARDIAN-NAME
           MOVE "0788000666"     TO STU-GUARDIAN-PHONE
           MOVE 5000.00         TO STU-FEE-BALANCE
           SET STU-IS-ENROLLED TO TRUE
           WRITE STUDENT-RECORD

           CLOSE STUDENTS-SEQ
           DISPLAY "Sample data written."
           STOP RUN.
