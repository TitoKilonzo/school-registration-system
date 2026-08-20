      * Record layout for STUDENTS-FILE. Pulled into the FD via
      * COPY STUDENT-RECORD. Key is STU-ID.
       01  STUDENT-RECORD.
           05  STU-ID                  PIC X(8).
           05  STU-SURNAME             PIC X(15).
           05  STU-FIRSTNAME           PIC X(15).
           05  STU-DOB                 PIC X(10).
           05  STU-GENDER              PIC X(1).
           05  STU-CLASS               PIC X(6).
           05  STU-GUARDIAN-NAME       PIC X(25).
           05  STU-GUARDIAN-PHONE      PIC X(13).
           05  STU-FEE-BALANCE         PIC 9(7)V99.
           05  STU-STATUS              PIC X(9).
               88  STU-IS-ENROLLED     VALUE "ENROLLED".
               88  STU-IS-WITHDRAWN    VALUE "WITHDRAWN".
