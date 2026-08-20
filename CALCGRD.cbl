      * CALCGRD - the CALC-GRADE subprogram.
      * Converts a numeric mark (0-100) into a letter grade (A-F).
      * Called from STUREG via CALL "CALCGRD" whenever marks are
      * recorded. LS-MARKS (in) is the mark, LS-GRADE (out) is the
      * resulting letter grade.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALCGRD.

       DATA DIVISION.
       LINKAGE SECTION.
       01  LS-MARKS                PIC 9(3).
       01  LS-GRADE                PIC X(1).

       PROCEDURE DIVISION USING LS-MARKS LS-GRADE.

       0000-CALC-GRADE.

           EVALUATE TRUE
             WHEN LS-MARKS >= 80
               MOVE "A" TO LS-GRADE
             WHEN LS-MARKS >= 70
               MOVE "B" TO LS-GRADE
             WHEN LS-MARKS >= 60
               MOVE "C" TO LS-GRADE
             WHEN LS-MARKS >= 50
               MOVE "D" TO LS-GRADE
             WHEN LS-MARKS >= 40
               MOVE "E" TO LS-GRADE
             WHEN OTHER
               MOVE "F" TO LS-GRADE
           END-EVALUATE

           GOBACK.

       END PROGRAM CALCGRD.
