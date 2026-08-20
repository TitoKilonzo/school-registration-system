#!/bin/bash
echo "Compiling School Student Registration System..."
cobc -x -I . -o stureg STUREG.cbl CALCGRD.cbl FMTLINE.cbl
if [ $? -ne 0 ]; then
    echo ""
    echo "Compile failed - see the error above."
    exit 1
fi
echo ""
echo "Compiled OK. Starting the program..."
echo ""
./stureg
