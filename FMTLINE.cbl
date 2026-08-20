      * FMTLINE - the FORMAT-REPORT-LINE subprogram.
      * Assembles one formatted 80-character line from a student
      * name, class, and a numeric value. Used by both Function 5
      * (class list) and Function 6 (fee balance report) - the spec
      * calls the third parameter "marks", but neither report is a
      * marks listing, so here it carries whichever figure that
      * report needs next to the name and class (fee balance, in
      * both cases). LS-NAME/LS-CLASS/LS-VALUE (in), LS-LINE (out).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTLINE.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-VALUE-EDITED          PIC ZZZ,ZZ9.99.

       LINKAGE SECTION.
       01  LS-NAME                  PIC X(30).
       01  LS-CLASS                 PIC X(6).
       01  LS-VALUE                 PIC 9(7)V99.
       01  LS-LINE                  PIC X(80).

       PROCEDURE DIVISION USING LS-NAME LS-CLASS LS-VALUE LS-LINE.

       0000-FORMAT-LINE.

           MOVE SPACES  TO LS-LINE
           MOVE LS-VALUE TO WS-VALUE-EDITED

           STRING LS-NAME        DELIMITED BY SIZE
             "  "                DELIMITED BY SIZE
             LS-CLASS             DELIMITED BY SIZE
             "  "                DELIMITED BY SIZE
             WS-VALUE-EDITED      DELIMITED BY SIZE
             INTO LS-LINE
           END-STRING

           GOBACK.

       END PROGRAM FMTLINE.
