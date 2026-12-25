'===============================================================================
' qbtest_json ('$IMPORT:'qbtest_json')
'===============================================================================
' Checks for qbtest that compare JSON by what it means: ExpectJson, ExpectJsonAt
'===============================================================================

'$IMPORT:'qbtest'
'$IMPORT:'qbtest_tools'

' The text that is read and the place in it, what is wrong with it, what was read
' (see qtJsonRead), and the path of the only value that counts.
DIM SHARED qtgJ AS STRING, qtgJAt AS LONG, qtgJWhy AS STRING, qtgJOut AS STRING, qtgJUnder AS STRING

' Passes when both are JSON and mean the same: white space, the order of the
' names in an object and the way a number or text is written do not count.
SUB ExpectJson (got AS STRING, want AS STRING, OPTIONAL what AS STRING = "")
    DIM why AS STRING
    why = qtJsonDiff$(got, want)
    IF why = "" THEN qtPass ELSE qtFail "ExpectJson", what, why
END SUB

' Passes when got is JSON and the value at path in it, such as "user.tags[0]",
' means the same as want. want is JSON; a text may be without its quotes, and
' then "5" is both the number 5 and the text "5".
SUB ExpectJsonAt (got AS STRING, path AS STRING, want AS STRING, OPTIONAL what AS STRING = "")
    DIM why AS STRING
    why = qtJsonDiff$(got, want, qtSwap$(path, CHR$(10), "\n"))
    IF why = "" THEN qtPass ELSE qtFail "ExpectJsonAt", what, why
END SUB

'-------------------------------------------------------------------------------
' The module's own
'-------------------------------------------------------------------------------

' Why two JSON texts do not mean the same; "" when they do. Each becomes a list
' of paths ("user.tags[0]") and values. Mostly the lists are the same; when not,
' they are sorted and compared. With under only the value at that path of got
' counts, and want may be a plain text.
FUNCTION qtJsonDiff$ (got AS STRING, want AS STRING, OPTIONAL under AS STRING = "")
    DIM gn AS LONG, wn AS LONG, g AS STRING, w AS STRING
    REDIM gp(1 TO 1) AS STRING, gv(1 TO 1) AS STRING, gi(1 TO 1) AS LONG, wp(1 TO 1) AS STRING, wv(1 TO 1) AS STRING, wi(1 TO 1) AS LONG
    DIM i AS LONG, j AS LONG, k AS LONG, n AS LONG, best AS LONG, order AS LONG, s AS STRING, why AS STRING
    qtgJUnder = ""
    IF NOT qtJsonRead%(want, under) THEN
        IF under = "" THEN qtJsonDiff$ = "the wanted text is not JSON: " + qtgJWhy: EXIT FUNCTION
        qtgJOut = "": qtJsonAdd under, CHR$(34) + want
    END IF
    w = qtgJOut
    qtgJUnder = under
    IF NOT qtJsonRead%(got, "") THEN qtJsonDiff$ = "it is not JSON: " + qtgJWhy + CHR$(10) + "got " + qtShort$(got): EXIT FUNCTION
    g = qtgJOut: qtgJOut = ""
    IF g = w THEN EXIT FUNCTION
    IF under <> "" THEN
        qtgJUnder = "": qtJsonAdd under, CHR$(34) + want
        IF g = qtgJOut THEN EXIT FUNCTION
    END IF
    gn = qtJsonList&(g, gp(), gv(), gi())
    wn = qtJsonList&(w, wp(), wv(), wi())
    i = 1: j = 1: best = 2000000000
    DO WHILE i <= gn OR j <= wn
        s = ""
        IF j > wn THEN
            order = 1000000000 + gi(i)
        ELSEIF i > gn THEN
            order = wi(j)
        ELSEIF gp(i) < wp(j) THEN
            order = 1000000000 + gi(i)
        ELSE
            order = wi(j)
        END IF
        IF order > 1000000000 THEN
            s = qtJsonAt$(gp(i)) + ": got " + qtJsonName$(gv(gi(i))) + " but wanted nothing there"
            i = i + 1
        ELSEIF i > gn _ORELSE gp(i) > wp(j) THEN
            s = qtJsonAt$(wp(j)) + ": got nothing but wanted " + qtJsonName$(wv(wi(j)))
            j = j + 1
        ELSE
            IF gv(gi(i)) <> wv(wi(j)) THEN
                k = qtFirstByte&(gv(gi(i)), wv(wi(j)))
                s = qtJsonAt$(wp(j)) + ": got " + qtJsonName$(gv(gi(i)), k) + " but wanted " + qtJsonName$(wv(wi(j)), k)
            END IF
            i = i + 1: j = j + 1
        END IF
        IF s <> "" THEN
            n = n + 1
            IF order < best THEN best = order: why = s
        END IF
    LOOP
    IF n > 1 THEN why = why + CHR$(10) + qtN$(n) + " values differ; this is the first"
    qtJsonDiff$ = why
END FUNCTION

FUNCTION qtJsonAt$ (path AS STRING)
    IF path = "" THEN qtJsonAt$ = "the whole value" ELSE qtJsonAt$ = path
END FUNCTION

' A value as a failure shows it: of a long text the part around byte at.
FUNCTION qtJsonName$ (value AS STRING, OPTIONAL at AS LONG = 1)
    SELECT CASE LEFT$(value, 1)
        CASE "{": qtJsonName$ = "an object"
        CASE "[": qtJsonName$ = "an array"
        CASE CHR$(34): qtJsonName$ = qtShort$(MID$(value, 2), at - 1)
        CASE ELSE: qtJsonName$ = value
    END SELECT
END FUNCTION

' The paths and values in what qtJsonRead read, and how many: p sorted, and ix
' the place each path had, which is the place of its value in v.
FUNCTION qtJsonList& (text AS STRING, p() AS STRING, v() AS STRING, ix() AS LONG)
    DIM i AS LONG, j AS LONG, n AS LONG, k AS LONG, size AS LONG
    i = 1
    DO WHILE i <= LEN(text)
        j = INSTR(i, text, CHR$(10))
        size = CVL(MID$(text, j + 1, 4))
        k = n
        qtAddText p(), k, MID$(text, i, j - i)
        qtAddText v(), n, MID$(text, j + 5, size)
        i = j + 5 + size
    LOOP
    REDIM ix(1 TO n + 1) AS LONG
    FOR i = 1 TO n: ix(i) = i: NEXT
    qtSortTexts p(), ix(), n
    qtJsonList& = n
END FUNCTION

' Reads a JSON text (RFC 8259), whose own path is at; 0 and qtgJWhy when it is
' not JSON. qtgJOut gets for each value its path, a line end (no path has one),
' the length of the value (4 bytes) and the value: { [ true, a number, or the
' bytes of a text after a quote.
FUNCTION qtJsonRead% (text AS STRING, at AS STRING)
    qtgJ = text: qtgJAt = 1: qtgJWhy = "": qtgJOut = ""
    qtJsonValue at, 0
    IF qtgJWhy = "" THEN
        qtJsonSpace
        IF qtgJAt <= LEN(qtgJ) THEN qtJsonBad "there is more after the value"
    END IF
    qtJsonRead% = (qtgJWhy = "")
    qtgJ = ""
END FUNCTION

SUB qtJsonBad (why AS STRING)
    IF qtgJWhy = "" THEN qtgJWhy = why + " (at byte " + qtN$(qtgJAt) + ")"
END SUB

SUB qtJsonSpace
    DO WHILE qtgJAt <= LEN(qtgJ)
        SELECT CASE ASC(qtgJ, qtgJAt)
            CASE 32, 9, 10, 13: qtgJAt = qtgJAt + 1
            CASE ELSE: EXIT SUB
        END SELECT
    LOOP
END SUB

SUB qtJsonAdd (path AS STRING, value AS STRING)
    IF qtgJUnder <> "" THEN
        IF LEFT$(path, LEN(qtgJUnder)) <> qtgJUnder THEN EXIT SUB
        IF LEN(path) > LEN(qtgJUnder) THEN
            IF INSTR(".[", MID$(path, LEN(qtgJUnder) + 1, 1)) = 0 THEN EXIT SUB
        END IF
    END IF
    qtgJOut = qtgJOut + path + CHR$(10) + MKL$(LEN(value)) + value
END SUB

SUB qtJsonValue (path AS STRING, depth AS LONG)
    DIM c AS STRING, k AS STRING, n AS LONG, p AS LONG, i AS LONG, ending AS STRING, digits AS LONG
    IF depth > 500 THEN qtJsonBad "it is nested more than 500 deep": EXIT SUB
    qtJsonSpace
    c = MID$(qtgJ, qtgJAt, 1)
    SELECT CASE c
        CASE "{", "["
            qtJsonAdd path, c
            ending = "]": IF c = "{" THEN ending = "}"
            qtgJAt = qtgJAt + 1
            qtJsonSpace
            IF MID$(qtgJ, qtgJAt, 1) = ending THEN qtgJAt = qtgJAt + 1: EXIT SUB
            DO
                IF c = "{" THEN
                    qtJsonSpace
                    IF MID$(qtgJ, qtgJAt, 1) <> CHR$(34) THEN qtJsonBad "a name in quotes must be here": EXIT SUB
                    k = qtJsonText$
                    IF qtgJWhy <> "" THEN EXIT SUB
                    qtJsonSpace
                    IF MID$(qtgJ, qtgJAt, 1) <> ":" THEN qtJsonBad "a : must be here": EXIT SUB
                    qtgJAt = qtgJAt + 1
                    IF NOT qtJsonPlain%(k) THEN
                        k = path + "[" + qtShow$(k) + "]"
                    ELSEIF path <> "" THEN
                        k = path + "." + k
                    END IF
                ELSE
                    k = path + "[" + LTRIM$(STR$(n)) + "]"
                    n = n + 1
                END IF
                qtJsonValue k, depth + 1
                IF qtgJWhy <> "" THEN EXIT SUB
                qtJsonSpace
                IF MID$(qtgJ, qtgJAt, 1) = ending THEN qtgJAt = qtgJAt + 1: EXIT SUB
                IF MID$(qtgJ, qtgJAt, 1) <> "," THEN qtJsonBad "a , or " + ending + " must be here": EXIT SUB
                qtgJAt = qtgJAt + 1
            LOOP
        CASE CHR$(34)
            k = qtJsonText$
            IF qtgJWhy = "" THEN qtJsonAdd path, CHR$(34) + k
        CASE ELSE
            p = qtgJAt
            digits = -1
            DO WHILE qtgJAt <= LEN(qtgJ)
                SELECT CASE ASC(qtgJ, qtgJAt)
                    CASE 48 TO 57
                    CASE 43, 45, 46, 65 TO 90, 97 TO 122: digits = 0
                    CASE ELSE: EXIT DO
                END SELECT
                qtgJAt = qtgJAt + 1
            LOOP
            k = MID$(qtgJ, p, qtgJAt - p)
            IF digits <> 0 AND c >= "1" AND c <= "9" THEN
                qtJsonAdd path, k
            ELSEIF k = "true" OR k = "false" OR k = "null" THEN
                qtJsonAdd path, k
            ELSE
                ' -? (0 or digits without 0 before them), then as qtIsNumber
                i = 1: IF LEFT$(k, 1) = "-" THEN i = 2
                c = MID$(k, i, 1)
                IF qtIsNumber%(k) AND INSTR("0123456789", c) > 0 AND INSTR(LCASE$(k), "d") = 0 AND INSTR(k + "e", ".e") = 0 AND INSTR(k + "E", ".E") = 0 AND NOT (c = "0" AND INSTR("0123456789", MID$(k + "x", i + 1, 1)) > 0) THEN
                    qtJsonAdd path, qtJsonNumber$(k)
                ELSE
                    qtgJAt = p
                    qtJsonBad "a value must be here"
                END IF
            END IF
    END SELECT
END SUB

' A number in one way of writing it: 1, 1.0 and 1e0 are the same. Long whole
' numbers keep all their digits.
FUNCTION qtJsonNumber$ (k AS STRING)
    DIM v AS DOUBLE, n AS _INTEGER64
    IF INSTR(k, ".") = 0 AND INSTR(LCASE$(k), "e") = 0 AND k <> "-0" THEN qtJsonNumber$ = k: EXIT FUNCTION
    v = VAL(k)
    IF v - v <> 0 THEN qtJsonNumber$ = k: EXIT FUNCTION ' too large for a DOUBLE
    IF ABS(v) < 1D+15 AND v = INT(v) THEN
        n = v
        qtJsonNumber$ = LTRIM$(STR$(n))
    ELSE
        qtJsonNumber$ = qtNum$(v)
    END IF
END FUNCTION

' Whether a name can stand in a path as it is.
FUNCTION qtJsonPlain% (k AS STRING)
    DIM i AS LONG
    IF k = "" THEN EXIT FUNCTION
    FOR i = 1 TO LEN(k)
        SELECT CASE ASC(k, i)
            CASE IS <= 32, 34, 46, 91 TO 93, 127: EXIT FUNCTION ' also " . [ \ ]
        END SELECT
    NEXT
    qtJsonPlain% = -1
END FUNCTION

' The text in quotes at qtgJAt, with its escapes as UTF-8.
FUNCTION qtJsonText$
    DIM r AS STRING, a AS LONG, c AS STRING, u AS LONG, v AS LONG, from AS LONG
    qtgJAt = qtgJAt + 1
    from = qtgJAt
    DO
        IF qtgJAt > LEN(qtgJ) THEN qtJsonBad "a text has no quote at its end": EXIT FUNCTION
        a = ASC(qtgJ, qtgJAt)
        IF a = 34 THEN
            qtJsonText$ = r + MID$(qtgJ, from, qtgJAt - from)
            qtgJAt = qtgJAt + 1
            EXIT FUNCTION
        ELSEIF a < 32 THEN
            qtJsonBad "a control character in a text must be written as \u00" + RIGHT$("0" + HEX$(a), 2): EXIT FUNCTION
        ELSEIF a = 92 THEN
            r = r + MID$(qtgJ, from, qtgJAt - from)
            c = MID$(qtgJ, qtgJAt + 1, 1)
            SELECT CASE c
                CASE CHR$(34), "\", "/": r = r + c
                CASE "b": r = r + CHR$(8)
                CASE "f": r = r + CHR$(12)
                CASE "n": r = r + CHR$(10)
                CASE "r": r = r + CHR$(13)
                CASE "t": r = r + CHR$(9)
                CASE "u"
                    u = qtHex4&(qtgJAt + 2)
                    IF u < 0 THEN qtJsonBad "\u needs 4 hex digits": EXIT FUNCTION
                    IF u >= &HD800& AND u <= &HDBFF& AND MID$(qtgJ, qtgJAt + 6, 2) = "\u" THEN
                        v = qtHex4&(qtgJAt + 8)
                        IF v >= &HDC00& AND v <= &HDFFF& THEN u = &H10000 + (u - &HD800&) * 1024 + v - &HDC00&: qtgJAt = qtgJAt + 6
                    END IF
                    r = r + qtUtf8$(u)
                    qtgJAt = qtgJAt + 4
                CASE ELSE: qtJsonBad "there is no escape \" + c: EXIT FUNCTION
            END SELECT
            qtgJAt = qtgJAt + 2
            from = qtgJAt
        ELSE
            qtgJAt = qtgJAt + 1
        END IF
    LOOP
END FUNCTION

' The number of the 4 hex digits at p of the JSON text; -1 when they are not.
FUNCTION qtHex4& (p AS LONG)
    DIM i AS LONG, d AS LONG, r AS LONG
    FOR i = p TO p + 3
        d = 0
        IF i <= LEN(qtgJ) THEN d = INSTR("0123456789ABCDEF", UCASE$(MID$(qtgJ, i, 1)))
        IF d = 0 THEN qtHex4& = -1: EXIT FUNCTION
        r = r * 16 + d - 1
    NEXT
    qtHex4& = r
END FUNCTION
