'===============================================================================
' qbtest_checks ('$IMPORT:'qbtest_checks')
'===============================================================================
' More checks for qbtest:
'   numbers: ExpectGreater, ExpectLess, ExpectPercent
'   texts: ExpectEmpty, ExpectNotEmpty, ExpectNotContains, ExpectCount,
'   ExpectOneOf, ExpectTextLoose, ExpectLines
'   arrays: ExpectArray, ExpectNumbers, ExpectSorted, ExpectTextArray,
'   ExpectTexts, ExpectTextsSorted
'===============================================================================

'$IMPORT:'qbtest'
'$IMPORT:'qbtest_tools'
'$IMPORT:'qbtest_saved'

' Passes when got > limit.
SUB ExpectGreater (got AS DOUBLE, limit AS DOUBLE, OPTIONAL what AS STRING = "")
    IF got > limit THEN qtPass ELSE qtFail "ExpectGreater", what, "got " + qtNum$(got) + " but wanted more than " + qtNum$(limit)
END SUB

' Passes when got < limit.
SUB ExpectLess (got AS DOUBLE, limit AS DOUBLE, OPTIONAL what AS STRING = "")
    IF got < limit THEN qtPass ELSE qtFail "ExpectLess", what, "got " + qtNum$(got) + " but wanted less than " + qtNum$(limit)
END SUB

' Passes when got is want give or take percent per cent of want.
SUB ExpectPercent (got AS DOUBLE, want AS DOUBLE, percent AS DOUBLE, OPTIONAL what AS STRING = "")
    DIM why AS STRING
    IF ABS(got - want) <= ABS(want) * percent / 100 THEN qtPass: EXIT SUB
    why = "got " + qtNum$(got) + " but wanted " + qtNum$(want) + " (+/- " + qtNum$(percent) + "%)"
    IF want <> 0 THEN why = why + "; it is " + qtFixed$(ABS(got - want) / ABS(want) * 100, 2) + "% off"
    qtFail "ExpectPercent", what, why
END SUB

' Passes when text is "".
SUB ExpectEmpty (text AS STRING, OPTIONAL what AS STRING = "")
    IF text = "" THEN qtPass ELSE qtFail "ExpectEmpty", what, "got " + qtShort$(text) + " but wanted nothing"
END SUB

' Passes when text is not "".
SUB ExpectNotEmpty (text AS STRING, OPTIONAL what AS STRING = "")
    IF text <> "" THEN qtPass ELSE qtFail "ExpectNotEmpty", what, "the text is empty"
END SUB

' Passes when part is nowhere in text.
SUB ExpectNotContains (text AS STRING, part AS STRING, OPTIONAL what AS STRING = "")
    DIM p AS LONG
    IF part <> "" THEN p = INSTR(text, part)
    IF p = 0 AND part <> "" THEN
        qtPass
    ELSE
        IF p = 0 THEN p = 1
        qtFail "ExpectNotContains", what, qtShort$(text, p) + " contains " + qtShort$(part) + " at byte " + qtN$(p)
    END IF
END SUB

' Passes when part is in text times times (they do not overlap).
SUB ExpectCount (text AS STRING, part AS STRING, times AS LONG, OPTIONAL what AS STRING = "")
    DIM n AS LONG, p AS LONG
    IF part <> "" THEN p = INSTR(text, part)
    DO WHILE p > 0
        n = n + 1
        p = INSTR(p + LEN(part), text, part)
    LOOP
    IF n = times THEN qtPass ELSE qtFail "ExpectCount", what, qtShort$(part) + " is there " + qtTimes$(n) + " but wanted " + qtTimes$(times) + ", in " + qtShort$(text)
END SUB

' Passes when got is one of the texts in list, which are apart by |:
' ExpectOneOf colour$, "red|green|blue"
SUB ExpectOneOf (got AS STRING, list AS STRING, OPTIONAL what AS STRING = "")
    IF INSTR(got, "|") = 0 AND INSTR("|" + list + "|", "|" + got + "|") > 0 THEN
        qtPass
    ELSE
        qtFail "ExpectOneOf", what, "got " + qtShort$(got) + " but wanted one of " + qtShort$(list)
    END IF
END SUB

' Passes when two arrays of numbers hold the same numbers, give or take
' tolerance. _MEM takes an array of any type (dimensions do not count):
'   DIM g AS _MEM, w AS _MEM
'   g = _MEM(got()): w = _MEM(want()): ExpectArray g, w
SUB ExpectArray (got AS _MEM, want AS _MEM, OPTIONAL tolerance AS DOUBLE = 0, OPTIONAL what AS STRING = "")
    DIM gn AS LONG, wn AS LONG, why AS STRING
    REDIM g(1 TO 1) AS DOUBLE, w(1 TO 1) AS DOUBLE
    gn = qtMemNumbers&(got, g())
    wn = qtMemNumbers&(want, w())
    IF gn < 0 OR wn < 0 THEN qtFail "ExpectArray", what, "it needs _MEM of arrays of numbers": EXIT SUB
    why = qtNumbersDiff$(g(), gn, w(), wn, tolerance)
    IF why = "" THEN qtPass ELSE qtFail "ExpectArray", what, why
END SUB

' Passes when an array holds the numbers in list, apart by commas or spaces:
'   DIM m AS _MEM
'   m = _MEM(scores()): ExpectNumbers m, "10, 20, 30"
SUB ExpectNumbers (got AS _MEM, list AS STRING, OPTIONAL tolerance AS DOUBLE = 0, OPTIONAL what AS STRING = "")
    DIM gn AS LONG, wn AS LONG, i AS LONG, why AS STRING
    REDIM g(1 TO 1) AS DOUBLE, w(1 TO 1) AS DOUBLE, words(1 TO 1) AS STRING
    gn = qtMemNumbers&(got, g())
    IF gn < 0 THEN qtFail "ExpectNumbers", what, "it needs _MEM of an array of numbers": EXIT SUB
    wn = qtWords&(list, words())
    REDIM w(1 TO wn + 1) AS DOUBLE
    FOR i = 1 TO wn
        IF NOT qtIsNumber%(words(i)) THEN qtFail "ExpectNumbers", what, qtShow$(words(i)) + " in the list is not a number": EXIT SUB
        w(i) = VAL(words(i))
    NEXT
    why = qtNumbersDiff$(g(), gn, w(), wn, tolerance)
    IF why = "" THEN qtPass ELSE qtFail "ExpectNumbers", what, why
END SUB

' Passes when the numbers of an array are in order: "up" (each is as big as
' the one before or bigger), "down", "strictly up" (each is bigger) or
' "strictly down".
SUB ExpectSorted (got AS _MEM, OPTIONAL order AS STRING = "up", OPTIONAL what AS STRING = "")
    DIM n AS LONG, i AS LONG, o AS LONG, d AS LONG
    REDIM g(1 TO 1) AS DOUBLE
    o = qtOrder&(order)
    IF o = 0 THEN qtFail "ExpectSorted", what, "there is no order called " + qtShow$(order): EXIT SUB
    n = qtMemNumbers&(got, g())
    IF n < 0 THEN qtFail "ExpectSorted", what, "it needs _MEM of an array of numbers": EXIT SUB
    FOR i = 2 TO n
        d = SGN(g(i) - g(i - 1)) * SGN(o)
        IF d < 0 OR (d = 0 AND ABS(o) = 2) THEN
            qtFail "ExpectSorted", what, "not in order (" + order + "): number " + qtN$(i) + " of " + qtN$(n) + " is " + qtNum$(g(i)) + ", after " + qtNum$(g(i - 1))
            EXIT SUB
        END IF
    NEXT
    qtPass
END SUB

' Passes when two arrays of texts hold the same texts in the same order.
SUB ExpectTextArray (got() AS STRING, want() AS STRING, OPTIONAL what AS STRING = "")
    DIM why AS STRING
    why = qtTextsDiff$(got(), want())
    IF why = "" THEN qtPass ELSE qtFail "ExpectTextArray", what, why
END SUB

' Passes when an array holds the texts in list, which are apart by |:
' ExpectTexts names$(), "Ann|Bob|Cy". "" is one empty text.
SUB ExpectTexts (got() AS STRING, list AS STRING, OPTIONAL what AS STRING = "")
    DIM n AS LONG, why AS STRING
    REDIM w(1 TO 1) AS STRING
    n = qtSplit&(list, "|", w())
    REDIM _PRESERVE w(1 TO n) AS STRING
    why = qtTextsDiff$(got(), w())
    IF why = "" THEN qtPass ELSE qtFail "ExpectTexts", what, why
END SUB

' Passes when the texts of an array are in order, byte by byte as < compares
' them; order is as for ExpectSorted.
SUB ExpectTextsSorted (got() AS STRING, OPTIONAL order AS STRING = "up", OPTIONAL what AS STRING = "")
    DIM i AS LONG, o AS LONG, d AS LONG
    o = qtOrder&(order)
    IF o = 0 THEN qtFail "ExpectTextsSorted", what, "there is no order called " + qtShow$(order): EXIT SUB
    FOR i = LBOUND(got) + 1 TO UBOUND(got)
        d = SGN(o)
        IF got(i) = got(i - 1) THEN d = 0
        IF got(i) < got(i - 1) THEN d = -d
        IF d < 0 OR (d = 0 AND ABS(o) = 2) THEN
            qtFail "ExpectTextsSorted", what, "not in order (" + order + "): element " + qtN$(i) + " is " + qtShort$(got(i)) + ", after " + qtShort$(got(i - 1))
            EXIT SUB
        END IF
    NEXT
    qtPass
END SUB

' Passes when the texts have the same lines (CHR$(13) before a line end does
' not count). A failure shows only the lines that differ: for long texts.
SUB ExpectLines (got AS STRING, want AS STRING, OPTIONAL what AS STRING = "")
    DIM why AS STRING
    why = qtDiff$(got, want)
    IF why = "" THEN qtPass ELSE qtFail "ExpectLines", what, why
END SUB

' Passes when the texts are the same but for what ignore names: "case" (of
' the letters A to Z), "space" (how much white space there is between words
' and at both ends), or both.
SUB ExpectTextLoose (got AS STRING, want AS STRING, OPTIONAL ignore AS STRING = "case space", OPTIONAL what AS STRING = "")
    DIM a AS STRING, b AS STRING, i AS LONG, n AS LONG, w AS LONG
    REDIM words(1 TO 1) AS STRING
    a = got: b = want
    n = qtWords&(LCASE$(ignore), words())
    FOR w = 1 TO n
        IF words(w) = "case" THEN
            a = LCASE$(a): b = LCASE$(b)
        ELSEIF words(w) = "space" THEN
            a = qtSqueeze$(a): b = qtSqueeze$(b)
        ELSE
            qtFail "ExpectTextLoose", what, "ignore can be " + qtShow$("case") + " and " + qtShow$("space") + ", not " + qtShow$(words(w)): EXIT SUB
        END IF
    NEXT
    IF a = b THEN qtPass: EXIT SUB
    i = qtFirstByte&(a, b)
    qtFail "ExpectTextLoose", what, "got    " + qtShort$(got) + CHR$(10) + "wanted " + qtShort$(want) + CHR$(10) + "ignoring " + ignore + ", they differ at " + qtShow$(MID$(a, i, 20)) + " and " + qtShow$(MID$(b, i, 20))
END SUB

'-------------------------------------------------------------------------------
' The module's own
'-------------------------------------------------------------------------------

' Why two rows of numbers differ; "" when they do not.
FUNCTION qtNumbersDiff$ (g() AS DOUBLE, gn AS LONG, w() AS DOUBLE, wn AS LONG, tolerance AS DOUBLE)
    DIM i AS LONG, n AS LONG, bad AS LONG, first AS LONG, s AS STRING
    n = gn: IF wn < n THEN n = wn
    FOR i = 1 TO n
        IF g(i) <> w(i) THEN
            IF NOT (ABS(g(i) - w(i)) <= tolerance) THEN
                bad = bad + 1
                IF first = 0 THEN first = i
            END IF
        END IF
    NEXT
    IF bad = 0 AND gn = wn THEN EXIT FUNCTION
    IF first THEN
        s = "number " + qtN$(first) + " of " + qtN$(gn) + ": got " + qtNum$(g(first)) + " but wanted " + qtNum$(w(first))
        IF tolerance > 0 THEN s = s + " (+/- " + qtNum$(tolerance) + ")"
        IF bad > 1 THEN s = s + "; " + qtN$(bad) + " differ"
    END IF
    IF gn <> wn THEN
        IF s <> "" THEN s = CHR$(10) + s
        s = "got " + qtN$(gn) + qtPlural$(gn, " number", " numbers") + " but wanted " + qtN$(wn) + s
    END IF
    IF gn <= 20 AND wn <= 20 THEN s = s + CHR$(10) + "got    " + qtNumberList$(g(), gn) + CHR$(10) + "wanted " + qtNumberList$(w(), wn)
    qtNumbersDiff$ = s
END FUNCTION

FUNCTION qtNumberList$ (a() AS DOUBLE, n AS LONG)
    DIM s AS STRING, i AS LONG
    FOR i = 1 TO n
        IF i > 1 THEN s = s + ", "
        s = s + qtNum$(a(i))
    NEXT
    IF n = 0 THEN s = "none"
    qtNumberList$ = s
END FUNCTION

' Why two arrays of texts differ; "" when they do not.
FUNCTION qtTextsDiff$ (g() AS STRING, w() AS STRING)
    DIM i AS LONG, n AS LONG, gn AS LONG, wn AS LONG, bad AS LONG, first AS LONG, s AS STRING, a AS STRING, b AS STRING
    gn = UBOUND(g) - LBOUND(g) + 1: wn = UBOUND(w) - LBOUND(w) + 1
    n = gn: IF wn < n THEN n = wn
    FOR i = 1 TO n
        IF g(LBOUND(g) + i - 1) <> w(LBOUND(w) + i - 1) THEN
            bad = bad + 1
            IF first = 0 THEN first = i
        END IF
    NEXT
    IF bad = 0 AND gn = wn THEN EXIT FUNCTION
    IF gn <> wn THEN s = "got " + qtN$(gn) + qtPlural$(gn, " text", " texts") + " but wanted " + qtN$(wn)
    IF first THEN
        a = g(LBOUND(g) + first - 1): b = w(LBOUND(w) + first - 1): i = qtFirstByte&(a, b)
        IF s <> "" THEN s = s + CHR$(10)
        s = s + "text " + qtN$(first) + " of " + qtN$(gn) + " (element " + qtN$(LBOUND(g) + first - 1) + "):"
        s = s + CHR$(10) + "got    " + qtShort$(a, i) + CHR$(10) + "wanted " + qtShort$(b, i) + CHR$(10) + "they differ at byte " + qtN$(i)
        IF bad > 1 THEN s = s + "; " + qtN$(bad) + " texts differ"
    ELSEIF gn > wn THEN
        s = s + "; the first too many is " + qtShort$(g(LBOUND(g) + wn))
    ELSE
        s = s + "; the first missing is " + qtShort$(w(LBOUND(w) + gn))
    END IF
    qtTextsDiff$ = s
END FUNCTION

' The numbers in a block of memory made by _MEM(array()), and how many; -1 when
' it does not hold numbers.
FUNCTION qtMemNumbers& (m AS _MEM, a() AS DOUBLE)
    DIM n AS LONG, i AS LONG, kind AS LONG
    qtMemNumbers& = -1
    REDIM a(1 TO 1) AS DOUBLE
    IF NOT _MEMEXISTS(m) THEN EXIT FUNCTION
    ' TYPE: 128 whole numbers, 256 with a point, 1024 unsigned (512 is text)
    IF (m.TYPE AND 384) = 0 OR (m.TYPE AND 512) <> 0 THEN EXIT FUNCTION
    kind = VAL(STR$(m.ELEMENTSIZE)) ' an _OFFSET, which = cannot turn into a number
    n = VAL(STR$(m.SIZE)) \ kind
    IF (m.TYPE AND 256) THEN kind = kind + 100
    IF (m.TYPE AND 1024) THEN kind = kind + 200
    REDIM a(1 TO n + 1) AS DOUBLE
    FOR i = 1 TO n
        SELECT CASE kind
            CASE 1: a(i) = _MEMGET(m, m.OFFSET + i - 1, _BYTE)
            CASE 2: a(i) = _MEMGET(m, m.OFFSET + (i - 1) * 2, INTEGER)
            CASE 4: a(i) = _MEMGET(m, m.OFFSET + (i - 1) * 4, LONG)
            CASE 8: a(i) = _MEMGET(m, m.OFFSET + (i - 1) * 8, _INTEGER64)
            CASE 104: a(i) = _MEMGET(m, m.OFFSET + (i - 1) * 4, SINGLE)
            CASE 108: a(i) = _MEMGET(m, m.OFFSET + (i - 1) * 8, DOUBLE)
            CASE 132: a(i) = _MEMGET(m, m.OFFSET + (i - 1) * 32, _FLOAT)
            CASE 201: a(i) = _MEMGET(m, m.OFFSET + i - 1, _UNSIGNED _BYTE)
            CASE 202: a(i) = _MEMGET(m, m.OFFSET + (i - 1) * 2, _UNSIGNED INTEGER)
            CASE 204: a(i) = _MEMGET(m, m.OFFSET + (i - 1) * 4, _UNSIGNED LONG)
            CASE 208: a(i) = _MEMGET(m, m.OFFSET + (i - 1) * 8, _UNSIGNED _INTEGER64)
            CASE ELSE: EXIT FUNCTION
        END SELECT
    NEXT
    qtMemNumbers& = n
END FUNCTION

' 1 up, 2 strictly up, -1 down, -2 strictly down, 0 another word.
FUNCTION qtOrder& (order AS STRING)
    SELECT CASE qtSqueeze$(LCASE$(order))
        CASE "up": qtOrder& = 1
        CASE "strictly up": qtOrder& = 2
        CASE "down": qtOrder& = -1
        CASE "strictly down": qtOrder& = -2
    END SELECT
END FUNCTION
