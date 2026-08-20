# Project 4 — School Student Registration System

COBOL system for a secondary school: register students, enrol them in
subjects, record exam marks, look up profiles, and generate a class
list and a fee balance report.

## A note on formatting

The source is written in traditional fixed-column COBOL — columns 1-6
blank, column 7 blank (or `*` for a comment), Area A (division/section
headers, paragraph names, `01`/`FD`/`SD` entries) starting at column 8,
Area B (everything else) starting at column 12, nothing past column 72.
This is the classic, universally-supported style, and it's what most
mainframe-oriented editors (IBM Z Open Editor, Zowe, etc.) expect by
default. If your editor's built-in COBOL checker was previously showing
a wall of red squiggles on these files, that was it expecting this
column layout and not getting it — the actual compiler (`cobc`) was
compiling the code fine either way, but this fixes the editor's linting
too, so what you see in the Problems panel matches what actually
compiles.

## Files

- `STUDENT-RECORD.cpy` — COPY member, the `STUDENTS-FILE` record layout
- `STUREG.cbl` — main program: menu, all 7 functions, both `SORT`s
- `CALCGRD.cbl` — subprogram, implements CALC-GRADE
- `FMTLINE.cbl` — subprogram, implements FORMAT-REPORT-LINE
- `build.bat` / `build.sh` — compiles and runs the program in one step
- `testing/LOADTEST.cbl`, `testing/SORTTEST.cbl` — optional, not part of
  the required submission. These write sample data and re-run the two
  `SORT` procedures against it standalone, which is how the class-list
  and fee-balance logic got proven out before you ever ran the real
  thing. Safe to delete the whole `testing/` folder if you don't want
  it in what you submit — nothing else references it.

`CALCGRD.cbl` and `FMTLINE.cbl` are subprograms, not standalone
programs — they only compile when built together with `STUREG.cbl`
(that's what the build scripts do). Trying to compile either of them
on its own will fail with "executable program requested but
PROCEDURE/ENTRY has USING clause" — that's expected, not a bug.

## Running it

**Windows:** double-click `build.bat`, or run it from a terminal.

**Mac/Linux:** `./build.sh` from a terminal (or `bash build.sh`).

Either script compiles the three source files together and then runs
the program. If you'd rather type the command yourself, this is the
one line the script runs:

```
cobc -x -I . -o stureg STUREG.cbl CALCGRD.cbl FMTLINE.cbl
```

(on Windows, GnuCOBOL names the output `stureg.exe`)

`stureg` creates `STUDENTS.DAT` and `SUBJECTS.DAT` the first time it
runs — that's normal, not an error.

If you get `compiler is not configured to support ORGANIZATION
INDEXED`, your GnuCOBOL build doesn't have indexed-file (ISAM) support
compiled in. Most standard installs have this by default — the fix is
usually a fuller package (`gnucobol4` on most Linux distros) or
whatever COBOL environment/VM your course provides.

## Sample walkthrough

```
1. Register a new student
   ID: S001   Surname: MUTISO   First: JANE   DOB: 2009-04-12
   Gender: F  Class: F3A  Guardian: PETER MUTISO  Phone: 0722000111
   Fee balance: 15750.50

2. Enrol a student in a subject
   ID: S001   Code: MATH01   Name: Mathematics   Teacher: Mr. Owino

3. Record examination marks
   ID: S001   Code: MATH01   Marks: 82   -> Grade: A

4. View profile
   ID: S001   -> shows full profile + MATH01/82/A

5. Class list -> CLASSLIST.TXT, sorted by class then surname
6. Fee balance report -> FEEBALANCE.TXT, balance>0, descending, paginated
7. Withdraw a student -> asks Y/N before setting status
```

## How this was tested

I don't have a full ISAM-enabled COBOL setup in the environment I
worked in, so I can't hand you a transcript of `stureg` running
against real indexed files. What I did check:

- The full program compiles clean — `cobc -x -Wall` on all three
  files reports only the ISAM limitation above, nothing else, at any
  warning level.
- Both subprograms compile and run correctly on their own — all six
  grade bands (A–F) came back right, and the line-formatting logic
  produced a correctly assembled 80-byte line.
- The `SORT` logic (the part most likely to have a subtle bug) ran
  correctly end-to-end against sample data with a harness using the
  exact same paragraphs, substituting a sequential file for the
  indexed one: withdrawn students were excluded from the class list
  but correctly included in the fee report (they can still owe
  money), classes sorted ascending with surnames ascending within
  each, balances sorted strictly descending, pagination broke pages
  at the right points.

What's genuinely unverified: the indexed-file mechanics themselves —
duplicate-ID rejection on `WRITE`, `REWRITE`, and the keyed `START`
scan in Function 4. Standard syntax I'm confident in, but worth
watching the first time you run it: register a student, try
registering the same ID again (should be rejected), enrol them in a
subject, try again (should say already enrolled), record marks, pull
up their profile.

## Design notes

- `STU-DOB` is a plain `X(10)` (`"YYYY-MM-DD"`), not a broken-out
  numeric date — simpler to `ACCEPT` and the spec only asks for a
  date-of-birth field.
- `FORMAT-REPORT-LINE`'s third parameter carries fee balance in both
  reports rather than literal exam marks, since neither Function 5
  nor Function 6 is a marks listing. Noted in `FMTLINE.cbl`.
- Files are opened and closed within each function, not held open for
  the program's lifetime — keeps the FILE STATUS handling simple.
- Both indexed files are auto-created empty on first run.

## Rubric checklist

- [x] Two indexed files — `STUDENTS-FILE` (key: `STU-ID`),
      `SUBJECTS-FILE` (composite key: student ID + subject code)
- [x] All 7 functions
- [x] Two subprograms, both called via `CALL`
- [x] `STUDENT-RECORD.cpy` COPY member
- [x] `SORT` in Function 5 and Function 6, each with its own
      INPUT/OUTPUT PROCEDURE
- [x] FILE STATUS checked after every I/O statement against both
      indexed files
