' ExpectImage, ExpectPixel and ExpectImageSnapshot, with 32-bit pictures and
' ones with a palette, and the pictures they save.
'$IMPORT:'qbtest'
'$IMPORT:'qbtest_files'
'$IMPORT:'qbtest_image'
$CONSOLE:ONLY
TestTiming 0
DIM a AS LONG, b AS LONG, p AS LONG, t AS LONG
a = Square&(10): b = Square&(10)
Test "the same"
    ExpectImage a, b
    ExpectPixel a, 2, 2, _RGB32(200, 100, 50)
    ExpectPixel a, 0, 0, _RGB32(0, 0, 255)
    ExpectPixel a, 2, 2, _RGB32(204, 98, 50), 4
p = _NEWIMAGE(4, 3, 256)
Plot p, 1, 2, 4
Test "a palette"
    ExpectPixel p, 1, 2, _PALETTECOLOR(4, p)
    ExpectImage p, p
Test "tolerance"
    Plot32 b, 3, 1, _RGB32(3, 0, 255)
    ExpectImage a, b, 3
    ExpectImage a, b, 2
Test "a picture of the difference"
    Plot32 b, 9, 7, _RGBA32(0, 0, 255, 100)
    d$ = TestFolder$ + "/diff.png"
    CHDIR TestFolder$ ' a short name, the same at every run
    ExpectImage a, b, 0, "diff.png"
    CHDIR _STARTDIR$
    ExpectFile d$
    t = _LOADIMAGE(d$, 32)
    ExpectPixel t, 3, 1, _RGB32(255, 0, 0)
    ExpectPixel t, 9, 7, _RGB32(255, 0, 0)
    ExpectPixel t, 0, 0, _RGB32(197, 197, 197)
    _FREEIMAGE t
Test "not a picture"
    ExpectImage a, 12345
    ExpectImage 12345, a
    ExpectPixel 12345, 0, 0, 0
    ExpectPixel a, 10, 0, 0
    ExpectPixel a, 0, -1, 0, 0, "above"
    ExpectPixel a, 0, 0, _RGB32(1, 2, 3)
    ExpectImage a, p
    t = _NEWIMAGE(80, 25, 0): ExpectImage a, t: _FREEIMAGE t

TestGroup ""
CHDIR TestFolder$
TestSnapshots "pics"
where$ = "pics"
ENVIRON "CI=": ENVIRON "QBTEST_UPDATE="
Test "a snapshot is made, then compared"
    ExpectImageSnapshot "square", a
    ExpectImageSnapshot "square", a
    ExpectImageSnapshot "see through", b
    ExpectImageSnapshot "see through", b
    t = _LOADIMAGE(where$ + "/see through.png", 32)
    ExpectImage t, b
    _FREEIMAGE t
ENVIRON "CI=1"
bad = TestCount("failed")
Test "a snapshot that differs"
    TestTodo "to see what it makes"
    ExpectImageSnapshot "square", b
    PRINT "files:"; _FILEEXISTS(where$ + "/square.got.png"); _FILEEXISTS(where$ + "/square.diff.png")
    ENVIRON "QBTEST_UPDATE=1"
    ExpectImageSnapshot "square", b, 0
    ENVIRON "QBTEST_UPDATE="
    PRINT "files:"; _FILEEXISTS(where$ + "/square.got.png"); _FILEEXISTS(where$ + "/square.diff.png")
Test "it is the new one now"
    ExpectImageSnapshot "square", b
TestGroup ""
CHDIR _STARTDIR$
TestDone

' A blue picture of size x size with an orange pixel at 2, 2.
FUNCTION Square& (size AS LONG)
    DIM i AS LONG, x AS LONG, y AS LONG
    i = _NEWIMAGE(size, size, 32)
    FOR y = 0 TO size - 1: FOR x = 0 TO size - 1: Plot32 i, x, y, _RGB32(0, 0, 255): NEXT: NEXT
    Plot32 i, 2, 2, _RGB32(200, 100, 50)
    Square& = i
END FUNCTION

SUB Plot32 (i AS LONG, x AS LONG, y AS LONG, c AS _UNSIGNED LONG)
    DIM m AS _MEM
    m = _MEMIMAGE(i)
    _MEMPUT m, m.OFFSET + (y * _WIDTH(i) + x) * 4, c
    _MEMFREE m
END SUB

SUB Plot (i AS LONG, x AS LONG, y AS LONG, c AS _UNSIGNED _BYTE)
    DIM m AS _MEM
    m = _MEMIMAGE(i)
    _MEMPUT m, m.OFFSET + y * _WIDTH(i) + x, c
    _MEMFREE m
END SUB
