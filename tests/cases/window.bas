' A program that draws in a window: the results go to the console, and _DEST
' stays what the program set.
'$IMPORT:'qbtest'
'$IMPORT:'qbtest_image'
$CONSOLE
SCREEN _NEWIMAGE(100, 60, 32)
TestTiming 0
DIM page AS LONG
page = _NEWIMAGE(20, 20, 32)
TestGroup "Window"
_DEST page
Test "draws on the page"
    PSET (3, 4), _RGB32(255, 0, 0)
    ExpectPixel page, 3, 4, _RGB32(255, 0, 0)
    ExpectPixel page, 4, 4, 0 ' nothing there
Test "_DEST is kept"
    ExpectEqual _DEST, page
    Note "a note"
TestGroup ""
ExpectEqual _DEST, page
TestDone
