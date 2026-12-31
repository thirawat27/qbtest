' Tests of code that draws and of code that works on arrays. No window is opened: the
' pictures are in memory. Run them (in this folder):
'   qb run picture_test.bas
'$IMPORT:'qbtest'
'$IMPORT:'qbtest_checks'
'$IMPORT:'qbtest_image'
$CONSOLE:ONLY
DIM a AS LONG, b AS LONG, m AS _MEM

TestGroup "Bar"
a = _NEWIMAGE(100, 10, 32)
Bar a, .3
Test "is filled up to its value"
    ExpectPixel a, 0, 5, _RGB32(0, 160, 80)
    ExpectPixel a, 29, 5, _RGB32(0, 160, 80)
    ExpectPixel a, 30, 5, _RGB32(40, 40, 40)
Test "a value above 1 is a full bar"
    b = _NEWIMAGE(100, 10, 32)
    Bar a, 1: Bar b, 7
    ExpectImage b, a
    _FREEIMAGE b
_FREEIMAGE a

TestGroup "Mirror"
Test "twice is the picture itself"
    a = _NEWIMAGE(40, 30, 32)
    _DEST a: LINE (3, 4)-(20, 25), _RGB32(255, 200, 0), BF: LINE (0, 29)-(39, 0), _RGB32(0, 90, 255): _DEST _CONSOLE
    b = Mirror(a)
    ExpectPixel b, 39 - 10, 10, _RGB32(255, 200, 0)
    c& = Mirror(b)
    ExpectImage c&, a
    _FREEIMAGE a: _FREEIMAGE b: _FREEIMAGE c&

TestGroup "Histogram"
DIM v(1 TO 8) AS DOUBLE, h(1 TO 4) AS LONG
FOR i = 1 TO 8: READ v(i): NEXT
DATA 0,.1,.26,.3,.49,.5,.99,1
Histogram v(), h()
m = _MEM(h())
Test "counts each value once": ExpectNumbers m, "2, 3, 1, 2"

TestDone

' ---- the code to test ----

' Fills a picture from the left: value 0 is empty, 1 is full.
SUB Bar (image AS LONG, value AS SINGLE)
    DIM w AS LONG, before AS LONG
    before = _DEST: _DEST image
    CLS , _RGB32(40, 40, 40)
    w = CLNG(_WIDTH(image) * value)
    IF w > 0 THEN LINE (0, 0)-(w - 1, _HEIGHT(image) - 1), _RGB32(0, 160, 80), BF
    _DEST before
END SUB

' A new picture with left and right changed over.
FUNCTION Mirror& (image AS LONG)
    DIM r AS LONG, x AS LONG, y AS LONG, d AS LONG, s AS LONG
    r = _NEWIMAGE(_WIDTH(image), _HEIGHT(image), 32)
    d = _DEST: s = _SOURCE: _SOURCE image: _DEST r
    FOR y = 0 TO _HEIGHT(image) - 1
        FOR x = 0 TO _WIDTH(image) - 1: PSET (_WIDTH(image) - 1 - x, y), POINT(x, y): NEXT
    NEXT
    _DEST d: _SOURCE s
    Mirror& = r
END FUNCTION

' How many of the values (0 to 1) are in each of the equal parts.
SUB Histogram (v() AS DOUBLE, h() AS LONG)
    DIM i AS LONG, k AS LONG
    FOR i = LBOUND(v) TO UBOUND(v)
        k = INT(v(i) * UBOUND(h)) + 1
        IF k > UBOUND(h) THEN k = UBOUND(h)
        h(k) = h(k) + 1
    NEXT
END SUB
