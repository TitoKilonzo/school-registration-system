@echo off
echo Compiling School Student Registration System...
cobc -x -I . -o stureg.exe STUREG.cbl CALCGRD.cbl FMTLINE.cbl
if errorlevel 1 (
    echo.
    echo Compile failed - see the error above.
    pause
    exit /b 1
)
echo.
echo Compiled OK. Starting the program...
echo.
stureg.exe
pause
