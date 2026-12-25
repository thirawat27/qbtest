'===============================================================================
' qbtest_tools ('$IMPORT:'qbtest_tools')
'===============================================================================
' What the other qbtest modules share. All of it may change: programs do not
' import this one.
'===============================================================================

'$IMPORT:'qbtest'

' Adds item to the end of a list of n texts.
SUB qtAddText (list() AS STRING, n AS LONG, item AS STRING)
    n = n + 1
    IF n = 1 THEN
        REDIM list(1 TO 8) AS STRING
    ELSEIF n > UBOUND(list) THEN
        REDIM _PRESERVE list(1 TO n * 2) AS STRING
    END IF
    list(n) = item
END SUB

' The parts of text between the separators sep, and how many (1 or more).
FUNCTION qtSplit& (text AS STRING, sep AS STRING, p() AS STRING)
    DIM n AS LONG, i AS LONG, j AS LONG
    i = 1
    DO
        j = INSTR(i, text, sep)
        IF j = 0 OR i > LEN(text) THEN EXIT DO
        qtAddText p(), n, MID$(text, i, j - i)
        i = j + LEN(sep)
    LOOP
    qtAddText p(), n, MID$(text, i)
    qtSplit& = n
END FUNCTION

' The words of text, which are apart by commas or white space, and how many.
FUNCTION qtWords& (text AS STRING, p() AS STRING)
    DIM s AS STRING
    s = qtSqueeze$(qtSwap$(text, ",", " "))
    IF s <> "" THEN qtWords& = qtSplit&(s, " ", p())
END FUNCTION

' text with one space for each stretch of white space, and none at the ends.
FUNCTION qtSqueeze$ (text AS STRING)
    DIM r AS STRING, i AS LONG, from AS LONG, a AS LONG
    FOR i = 1 TO LEN(text) + 1
        a = 32
        IF i <= LEN(text) THEN a = ASC(text, i)
        IF a = 32 OR (a >= 9 AND a <= 13) THEN
            IF from > 0 THEN
                IF r <> "" THEN r = r + " "
                r = r + MID$(text, from, i - from)
            END IF
            from = 0
        ELSEIF from = 0 THEN
            from = i
        END IF
    NEXT
    qtSqueeze$ = r
END FUNCTION

' text with CHR$(10) as its line ends.
FUNCTION qtLf$ (text AS STRING)
    qtLf$ = qtSwap$(text, CHR$(13) + CHR$(10), CHR$(10))
END FUNCTION

' The characters (UTF-8) of text, and how many.
FUNCTION qtChars& (text AS STRING, c() AS STRING)
    DIM n AS LONG, i AS LONG, k AS LONG
    i = 1
    DO WHILE i <= LEN(text)
        k = qtCharLen(text, i)
        qtAddText c(), n, MID$(text, i, k)
        i = i + k
    LOOP
    qtChars& = n
END FUNCTION

FUNCTION qtUtf8$ (u AS LONG)
    IF u < 128 THEN
        qtUtf8$ = CHR$(u)
    ELSEIF u < 2048 THEN
        qtUtf8$ = CHR$(192 + u \ 64) + CHR$(128 + u MOD 64)
    ELSEIF u < 65536 THEN
        qtUtf8$ = CHR$(224 + u \ 4096) + CHR$(128 + (u \ 64) MOD 64) + CHR$(128 + u MOD 64)
    ELSE
        qtUtf8$ = CHR$(240 + u \ 262144) + CHR$(128 + (u \ 4096) MOD 64) + CHR$(128 + (u \ 64) MOD 64) + CHR$(128 + u MOD 64)
    END IF
END FUNCTION

' Whether text is a number: digits with a sign, a point or an exponent.
FUNCTION qtIsNumber% (text AS STRING)
    DIM s AS STRING, i AS LONG, digits AS LONG, points AS LONG, c AS STRING
    s = _TRIM$(text)
    i = 1
    IF LEFT$(s, 1) = "-" OR LEFT$(s, 1) = "+" THEN i = 2
    DO WHILE i <= LEN(s)
        c = MID$(s, i, 1)
        IF INSTR("0123456789", c) THEN
            digits = digits + 1
        ELSEIF c = "." THEN
            points = points + 1
        ELSE
            EXIT DO
        END IF
        i = i + 1
    LOOP
    IF digits = 0 OR points > 1 THEN EXIT FUNCTION
    IF i <= LEN(s) THEN
        IF INSTR("eEdD", c) = 0 THEN EXIT FUNCTION
        i = i + 1
        c = MID$(s, i, 1)
        IF c = "-" OR c = "+" THEN i = i + 1
        IF i > LEN(s) THEN EXIT FUNCTION
        FOR i = i TO LEN(s)
            IF INSTR("0123456789", MID$(s, i, 1)) = 0 THEN EXIT FUNCTION
        NEXT
    END IF
    qtIsNumber% = -1
END FUNCTION

' Sorts n texts, byte by byte (Shell's method); ix goes along with them.
SUB qtSortTexts (a() AS STRING, ix() AS LONG, n AS LONG)
    DIM gap AS LONG, i AS LONG, j AS LONG, s AS STRING, k AS LONG
    gap = n \ 2
    DO WHILE gap > 0
        FOR i = gap + 1 TO n
            s = a(i): k = ix(i)
            j = i
            DO WHILE j > gap
                IF a(j - gap) <= s THEN EXIT DO
                a(j) = a(j - gap): ix(j) = ix(j - gap)
                j = j - gap
            LOOP
            a(j) = s: ix(j) = k
        NEXT
        IF gap = 2 THEN gap = 1 ELSE gap = INT(gap / 2.2)
    LOOP
END SUB

' "once", "twice" or "7 times".
FUNCTION qtTimes$ (n AS LONG)
    qtTimes$ = qtN$(n) + " times"
    IF n = 1 THEN qtTimes$ = "once"
    IF n = 2 THEN qtTimes$ = "twice"
END FUNCTION

' Makes the folder when it is not there; 0 when it cannot be made.
FUNCTION qtMakeFolder% (folder AS STRING)
    DIM e AS LONG
    IF NOT _DIREXISTS(folder) THEN
        TRY
            MKDIR folder
        CATCH e
        END TRY
    END IF
    qtMakeFolder% = _DIREXISTS(folder)
END FUNCTION

SUB qtRemoveFile (file AS STRING)
    DIM e AS LONG
    IF NOT _FILEEXISTS(file) THEN EXIT SUB
    TRY
        KILL file
    CATCH e
    END TRY
END SUB

FUNCTION qtSlash$
    IF INSTR(_OS$, "WIN") THEN qtSlash$ = "\" ELSE qtSlash$ = "/"
END FUNCTION
