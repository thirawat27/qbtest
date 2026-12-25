'===============================================================================
' qbtest_image ('$IMPORT:'qbtest_image')
'===============================================================================
' Pictures for qbtest: ExpectImage, ExpectPixel, ExpectImageSnapshot
'===============================================================================

'$IMPORT:'qbtest'
'$IMPORT:'qbtest_tools'
'$IMPORT:'qbtest_saved'

' Passes when two pictures (image handles) have the same size and pixels; red,
' green, blue and alpha may each differ by tolerance (0 to 255). A failure
' saves a PNG picture in diffFile when it is given: what differs in red.
SUB ExpectImage (got AS LONG, want AS LONG, OPTIONAL tolerance AS LONG = 0, OPTIONAL diffFile AS STRING = "", OPTIONAL what AS STRING = "")
    DIM why AS STRING
    why = qtImageDiff$(got, want, tolerance, diffFile)
    IF why = "" THEN qtPass ELSE qtFail "ExpectImage", what, why
END SUB

' Passes when the pixel at x, y of a picture has the colour want (_RGB32);
' red, green, blue and alpha may each differ by tolerance.
SUB ExpectPixel (image AS LONG, x AS LONG, y AS LONG, want AS _UNSIGNED LONG, OPTIONAL tolerance AS LONG = 0, OPTIONAL what AS STRING = "")
    DIM w AS LONG, h AS LONG, m AS _MEM, c AS _UNSIGNED LONG, k AS LONG
    IF NOT qtImageSize%(image, w, h) THEN qtFail "ExpectPixel", what, "it is not a picture of pixels": EXIT SUB
    IF x < 0 OR y < 0 OR x >= w OR y >= h THEN
        qtFail "ExpectPixel", what, "(" + qtN$(x) + ", " + qtN$(y) + ") is outside the picture of " + qtN$(w) + " x " + qtN$(h): EXIT SUB
    END IF
    m = _MEMIMAGE(image)
    IF _PIXELSIZE(image) = 4 THEN
        c = _MEMGET(m, m.OFFSET + (y * w + x) * 4, _UNSIGNED LONG)
    ELSE
        k = _MEMGET(m, m.OFFSET + y * w + x, _UNSIGNED _BYTE)
        c = _PALETTECOLOR(k, image)
    END IF
    _MEMFREE m
    IF qtColorsApart&(c, want) <= tolerance THEN
        qtPass
    ELSE
        qtFail "ExpectPixel", what, "at (" + qtN$(x) + ", " + qtN$(y) + ") got " + qtColorName$(c) + " but wanted " + qtColorName$(want)
    END IF
END SUB

' ExpectSnapshot for a picture (an image handle), kept as snapshots/name.png.
' A failure saves name.got.png and name.diff.png beside it.
SUB ExpectImageSnapshot (snapshot AS STRING, image AS LONG, OPTIONAL tolerance AS LONG = 0, OPTIONAL what AS STRING = "")
    DIM file AS STRING, stem AS STRING, why AS STRING, there AS LONG, old AS LONG, w AS LONG, h AS LONG
    IF NOT qtSnapReady%("ExpectImageSnapshot", snapshot, what) THEN EXIT SUB
    IF NOT qtImageSize%(image, w, h) THEN qtFail "ExpectImageSnapshot", what, "it is not a picture of pixels": EXIT SUB
    stem = qtSnapFolder$ + "/" + snapshot
    file = stem + ".png"
    there = _FILEEXISTS(file)
    IF there THEN
        old = _LOADIMAGE(file, 32)
        IF old < -1 THEN
            why = qtImageDiff$(image, old, tolerance, stem + ".diff.png")
            _FREEIMAGE old
        ELSE
            why = "it is not a picture that can be read"
        END IF
        IF why = "" OR qtSnapWrites%(-1) THEN qtRemoveFile stem + ".got.png": qtRemoveFile stem + ".diff.png"
        IF why = "" THEN qtPass: EXIT SUB
    END IF
    IF NOT qtSnapWrites%(there) THEN
        IF there THEN
            IF NOT qtSavePng%(stem + ".got.png", image) THEN why = why + CHR$(10) + "cannot write " + qtShow$(stem + ".got.png")
            why = "not as in " + file + "; QBTEST_UPDATE=1 keeps the new picture" + CHR$(10) + why
        ELSE
            why = "there is no file " + qtShow$(file) + "; QBTEST_UPDATE=1 makes it"
        END IF
        qtFail "ExpectImageSnapshot", what, why
        EXIT SUB
    END IF
    IF qtMakeFolder%(qtSnapFolder$) _ANDALSO qtSavePng%(file, image) THEN
        qtPass
        IF there THEN Note "wrote " + file + " again" ELSE Note "made " + file
    ELSE
        qtFail "ExpectImageSnapshot", what, "cannot write " + qtShow$(file)
    END IF
END SUB

'-------------------------------------------------------------------------------
' The module's own
'-------------------------------------------------------------------------------

' The size of a picture; 0 when image is not the handle of one with pixels.
FUNCTION qtImageSize% (image AS LONG, w AS LONG, h AS LONG)
    DIM size AS LONG, e AS LONG
    TRY
        w = _WIDTH(image): h = _HEIGHT(image): size = _PIXELSIZE(image)
    CATCH e
        size = 0
    END TRY
    qtImageSize% = (size > 0)
END FUNCTION

' Row y of a picture w pixels wide as 32-bit colours. m is its _MEMIMAGE, and
' colours what qtColours gives for it.
SUB qtRow (m AS _MEM, w AS LONG, y AS LONG, colours() AS _UNSIGNED LONG, px() AS _UNSIGNED LONG)
    DIM x AS LONG, k AS LONG, r AS _MEM
    IF UBOUND(px) <> w THEN REDIM px(0 TO w) AS _UNSIGNED LONG
    IF UBOUND(colours) = 0 THEN
        r = _MEM(px())
        _MEMCOPY m, m.OFFSET + CDBL(y) * w * 4, w * 4 TO r, r.OFFSET
        _MEMFREE r
    ELSE
        FOR x = 0 TO w - 1
            k = _MEMGET(m, m.OFFSET + CDBL(y) * w + x, _UNSIGNED _BYTE)
            px(x) = colours(k)
        NEXT
    END IF
END SUB

' The colours of a picture's palette; only 0 when it has 32-bit colours.
SUB qtColours (image AS LONG, colours() AS _UNSIGNED LONG)
    DIM i AS LONG
    REDIM colours(0 TO 0) AS _UNSIGNED LONG
    IF _PIXELSIZE(image) = 4 THEN EXIT SUB
    REDIM colours(0 TO 255) AS _UNSIGNED LONG
    FOR i = 0 TO 255: colours(i) = _PALETTECOLOR(i, image): NEXT
END SUB

' How far apart two colours are: the largest difference of red, green, blue and
' alpha. Two that are both invisible are the same.
FUNCTION qtColorsApart& (a AS _UNSIGNED LONG, b AS _UNSIGNED LONG)
    DIM d AS LONG, k AS LONG
    IF a = b THEN EXIT FUNCTION
    IF _ALPHA32(a) = 0 AND _ALPHA32(b) = 0 THEN EXIT FUNCTION
    d = ABS(_RED32(a) - _RED32(b))
    k = ABS(_GREEN32(a) - _GREEN32(b)): IF k > d THEN d = k
    k = ABS(_BLUE32(a) - _BLUE32(b)): IF k > d THEN d = k
    k = ABS(_ALPHA32(a) - _ALPHA32(b)): IF k > d THEN d = k
    qtColorsApart& = d
END FUNCTION

FUNCTION qtColorName$ (c AS _UNSIGNED LONG)
    DIM s AS STRING
    s = "red " + qtN$(_RED32(c)) + ", green " + qtN$(_GREEN32(c)) + ", blue " + qtN$(_BLUE32(c))
    IF _ALPHA32(c) < 255 THEN s = s + ", alpha " + qtN$(_ALPHA32(c))
    qtColorName$ = s
END FUNCTION

' Why two pictures differ; "" when they do not. diffFile, when it is not "",
' gets a picture of the difference.
FUNCTION qtImageDiff$ (got AS LONG, want AS LONG, tolerance AS LONG, diffFile AS STRING)
    DIM w AS LONG, h AS LONG, w2 AS LONG, h2 AS LONG, x AS LONG, y AS LONG, s AS STRING, k AS LONG, m1 AS _MEM, m2 AS _MEM
    REDIM a(0) AS _UNSIGNED LONG, b(0) AS _UNSIGNED LONG, c1(0) AS _UNSIGNED LONG, c2(0) AS _UNSIGNED LONG
    DIM d AS LONG, far AS LONG, bad AS LONG, first AS STRING, image AS LONG, m AS _MEM, c AS _UNSIGNED LONG
    IF NOT qtImageSize%(got, w, h) THEN qtImageDiff$ = "the first is not a picture of pixels": EXIT FUNCTION
    IF NOT qtImageSize%(want, w2, h2) THEN qtImageDiff$ = "the second is not a picture of pixels": EXIT FUNCTION
    IF w <> w2 OR h <> h2 THEN qtImageDiff$ = "got a picture of " + qtN$(w) + " x " + qtN$(h) + " but wanted " + qtN$(w2) + " x " + qtN$(h2): EXIT FUNCTION
    m1 = _MEMIMAGE(got): qtColours got, c1()
    m2 = _MEMIMAGE(want): qtColours want, c2()
    FOR y = 0 TO h - 1
        qtRow m1, w, y, c1(), a()
        qtRow m2, w, y, c2(), b()
        FOR x = 0 TO w - 1
            IF a(x) <> b(x) THEN
                d = qtColorsApart&(a(x), b(x))
                IF d > far THEN far = d
                IF d > tolerance THEN
                    IF bad = 0 THEN first = "(" + qtN$(x) + ", " + qtN$(y) + "):" + CHR$(10) + "got    " + qtColorName$(a(x)) + CHR$(10) + "wanted " + qtColorName$(b(x))
                    bad = bad + 1
                END IF
            END IF
        NEXT
    NEXT
    IF bad THEN
        s = qtN$(bad) + " of " + qtN$(CDBL(w) * h) + " pixels differ, by up to " + qtN$(far)
        IF tolerance > 0 THEN s = s + " (" + qtN$(tolerance) + " is allowed)"
        s = s + CHR$(10) + "the first is at " + first
    END IF
    IF bad > 0 AND diffFile <> "" THEN
        ' what is the same in light grey, what differs in red
        image = _NEWIMAGE(w, h, 32)
        m = _MEMIMAGE(image)
        FOR y = 0 TO h - 1
            qtRow m1, w, y, c1(), a()
            qtRow m2, w, y, c2(), b()
            FOR x = 0 TO w - 1
                d = 0
                IF a(x) <> b(x) THEN d = qtColorsApart&(a(x), b(x))
                IF d > tolerance THEN
                    c = _RGB32(255, 0, 0)
                ELSE
                    k = 191 + (_RED32(a(x)) * 3 + _GREEN32(a(x)) * 6 + _BLUE32(a(x))) \ 40
                    c = _RGB32(k, k, k)
                END IF
                _MEMPUT m, m.OFFSET + (CDBL(y) * w + x) * 4, c
            NEXT
        NEXT
        _MEMFREE m
        IF qtSavePng%(diffFile, image) THEN s = s + CHR$(10) + "see " + diffFile ELSE s = s + CHR$(10) + "cannot write " + qtShow$(diffFile)
        _FREEIMAGE image
    END IF
    _MEMFREE m1: _MEMFREE m2
    qtImageDiff$ = s
END FUNCTION

FUNCTION qtSavePng% (file AS STRING, image AS LONG)
    qtSavePng% = qtWrite%(file, qtPng$(image))
END FUNCTION

' The bytes of a PNG picture: 8 bits each of red, green, blue and alpha, no
' filter.
FUNCTION qtPng$ (image AS LONG)
    DIM s AS STRING, x AS LONG, y AS LONG, c AS _UNSIGNED LONG, w AS LONG, h AS LONG, m AS _MEM, r AS _MEM, bytes AS STRING
    REDIM colours(0) AS _UNSIGNED LONG, px(0) AS _UNSIGNED LONG
    w = _WIDTH(image): h = _HEIGHT(image)
    s = STRING$(h * (w * 4 + 1), 0)
    bytes = SPACE$(w * 4)
    m = _MEMIMAGE(image): qtColours image, colours()
    FOR y = 0 TO h - 1
        qtRow m, w, y, colours(), px()
        FOR x = 0 TO w - 1
            ' red and blue change places
            c = px(x)
            px(x) = (c AND &HFF00FF00~&) OR ((c \ 65536) AND 255) OR (c AND 255) * 65536
        NEXT
        r = _MEM(px())
        _MEMGET r, r.OFFSET, bytes
        _MEMFREE r
        MID$(s, y * (w * 4 + 1) + 2, w * 4) = bytes
    NEXT
    _MEMFREE m
    qtPng$ = CHR$(137) + "PNG" + CHR$(13) + CHR$(10) + CHR$(26) + CHR$(10) + qtChunk$("IHDR", qtBig4$(w) + qtBig4$(h) + CHR$(8) + CHR$(6) + STRING$(3, 0)) + qtChunk$("IDAT", _DEFLATE$(s)) + qtChunk$("IEND", "")
END FUNCTION

' A part of a PNG file: its length, its name, what is in it, and their CRC-32.
FUNCTION qtChunk$ (kind AS STRING, content AS STRING)
    DIM t(0 TO 255) AS _UNSIGNED LONG, c AS _UNSIGNED LONG, i AS LONG, k AS LONG, s AS STRING
    FOR i = 0 TO 255
        c = i
        FOR k = 1 TO 8
            IF c AND 1 THEN c = (c \ 2) XOR &HEDB88320~& ELSE c = c \ 2
        NEXT
        t(i) = c
    NEXT
    s = kind + content
    c = &HFFFFFFFF~&
    FOR i = 1 TO LEN(s)
        c = t((c XOR ASC(s, i)) AND 255) XOR (c \ 256)
    NEXT
    c = c XOR &HFFFFFFFF~&
    qtChunk$ = qtBig4$(LEN(content)) + s + qtBig4$(c)
END FUNCTION

FUNCTION qtBig4$ (v AS _UNSIGNED LONG)
    qtBig4$ = CHR$((v \ 16777216) AND 255) + CHR$((v \ 65536) AND 255) + CHR$((v \ 256) AND 255) + CHR$(v AND 255)
END FUNCTION
