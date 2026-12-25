'===============================================================================
' qbtest_random ('$IMPORT:'qbtest_random')
'===============================================================================
' Random data for qbtest: TestForAll runs a test again and again with other
' data and looks for the simplest data that fails. The data: AnyInteger,
' AnyNumber, AnyText, AnyOf, AnyFlag, and TestSeed (or QBTEST_SEED).
'===============================================================================

'$IMPORT:'qbtest'
'$IMPORT:'qbtest_tools'

' The generator, what a run drew, and the search for a simpler failure.
DIM SHARED qtgSeed AS _INTEGER64, qtgSeedSet AS LONG, qtgDrewOf AS LONG, qtgSum AS LONG, qtgA AS _INTEGER64, qtgB AS _INTEGER64
DIM SHARED qtgDrawN AS LONG, qtgDrawMax AS LONG, qtgLog AS STRING, qtgLogN AS LONG
REDIM SHARED qtgDraw(1 TO 1) AS _INTEGER64
DIM SHARED qtgBestN AS LONG, qtgBestLog AS STRING, qtgBestLines AS STRING, qtgBestBad AS LONG
REDIM SHARED qtgBest(1 TO 1) AS _INTEGER64
DIM SHARED qtgCandN AS LONG, qtgSimplify AS LONG, qtgTries AS LONG, qtgSimpler AS LONG
REDIM SHARED qtgCand(1 TO 1) AS _INTEGER64
DIM SHARED qtgAlphabet AS STRING, qtgLetterN AS LONG ' of the last AnyText
REDIM SHARED qtgLetter(1 TO 1) AS STRING
DIM SHARED qtgStage AS LONG, qtgSize AS LONG, qtgPos AS LONG, qtgLow AS _INTEGER64, qtgBetter AS LONG

' Runs a test runs times with other random data (AnyInteger, AnyText, ...).
' When a run fails, it looks for simpler data that fails too, and shows the
' simplest it found:
'   DO WHILE TestForAll("turning a text round twice changes nothing")
'       s$ = AnyText$
'       ExpectText Reverse$(Reverse$(s$)), s$
'   LOOP
FUNCTION TestForAll% (title AS STRING, OPTIONAL runs AS LONG = 100)
    DIM simpler AS LONG
    IF qtgLoop <> "all" OR title <> qtgLoopTitle THEN
        TestForAll% = qtStartLoop%("all", title)
        qtgRuns = runs: qtgRun = 1
        qtgSum = 0: qtgSimplify = 0: qtgTries = 0: qtgSimpler = 0
        qtNextRun
        EXIT FUNCTION
    END IF
    IF qtgSkipIt THEN qtgLoop = "": EXIT FUNCTION
    IF qtgSimplify = 0 THEN
        qtgSum = qtgSum + qtgCheckN
        IF qtgBad = 0 THEN
            IF qtgRun >= qtgRuns THEN qtgLoop = "": qtgCheckN = qtgSum: EXIT FUNCTION
            qtgRun = qtgRun + 1
            qtNextRun
            TestForAll% = -1
            EXIT FUNCTION
        END IF
        qtKeepBest
        qtgSimplify = -1
        qtgStage = 1: qtgSize = 8: qtgPos = 1: qtgBetter = 0
    ELSE
        qtgTries = qtgTries + 1
        IF qtgBad > 0 THEN simpler = qtIsSimpler%
        IF simpler THEN qtKeepBest: qtgSimpler = qtgSimpler + 1: qtgBetter = -1
        IF qtgStage = 1 THEN
            IF NOT simpler THEN qtgPos = qtgPos + 1
        ELSEIF NOT simpler THEN
            qtgLow = qtgCand(qtgPos)
        END IF
    END IF
    IF qtgTries < 1000 _ANDALSO qtNextCandidate% THEN
        qtNextRun
        qtShowBest 0
        TestForAll% = -1
    ELSE
        qtShowBest -1
    END IF
END FUNCTION

' A random whole number from low to high; the ends, 0 and small numbers come
' more often than others.
FUNCTION AnyInteger&& (low AS _INTEGER64, high AS _INTEGER64)
    DIM a AS _INTEGER64, b AS _INTEGER64, r AS _INTEGER64
    a = low: b = high
    IF a > b THEN SWAP a, b
    ' room for the arithmetic: 2 ^ 62
    IF a < -4611686018427387904&& THEN a = -4611686018427387904&&
    IF b > 4611686018427387904&& THEN b = 4611686018427387904&&
    IF b < a THEN b = a
    r = qtWhole&&(a, b)
    qtLog "AnyInteger " + LTRIM$(STR$(r))
    AnyInteger&& = r
END FUNCTION

' A random number from low to high, with up to 6 digits after the point.
FUNCTION AnyNumber# (low AS DOUBLE, high AS DOUBLE)
    DIM a AS DOUBLE, b AS DOUBLE, r AS DOUBLE, i AS _INTEGER64, j AS _INTEGER64, d AS _INTEGER64
    a = low: b = high
    IF a > b THEN SWAP a, b
    IF ABS(a) < 4D+18 THEN i = INT(a) ELSE i = SGN(a) * 4000000000000000000&&
    IF ABS(b) < 4D+18 THEN j = INT(b) ELSE j = SGN(b) * 4000000000000000000&&
    r = qtWhole&&(i, j)
    d = qtRandom&&(999999)
    IF qtRandom&&(3) = 0 THEN d = 0
    r = r + qtTake&&(999999, d) / 1000000
    IF r < a THEN r = a
    IF r > b THEN r = b
    qtLog "AnyNumber " + qtNum$(r)
    AnyNumber# = r
END FUNCTION

' A random text of up to maxLen characters of alphabet (UTF-8). Without one:
' letters, digits, punctuation, accents, Thai, and an emoji.
FUNCTION AnyText$ (OPTIONAL maxLen AS LONG = 20, OPTIONAL alphabet AS STRING = "")
    DIM k AS LONG, size AS LONG, r AS STRING, a AS STRING
    a = alphabet
    IF a = "" THEN a = "abcdefghijklmnopqrstuvwxyz0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ .,;:!?-_'/\()[]{}<>|&%#" + CHR$(34) + "éñßก่าทีำ้ไ€中😀"
    IF a <> qtgAlphabet THEN qtgAlphabet = a: qtgLetterN = qtChars&(a, qtgLetter())
    size = qtPick&&(maxLen)
    ' "one more?" before each character, so that taking a character out of the
    ' middle leaves a text that is one shorter
    DO WHILE k < maxLen
        IF qtTake&&(1, -(k < size)) = 0 THEN EXIT DO
        r = r + qtgLetter(qtTake&&(qtgLetterN - 1, qtRandom&&(qtgLetterN - 1)) + 1)
        k = k + 1
    LOOP
    IF qtgLogN < 20 AND qtgLoop = "all" THEN qtLog "AnyText " + qtShort$(r) ELSE qtLog ""
    AnyText$ = r
END FUNCTION

' One of the texts in list, which are apart by |: AnyOf$("red|green|blue")
FUNCTION AnyOf$ (list AS STRING)
    DIM n AS LONG, i AS LONG
    REDIM p(1 TO 1) AS STRING
    n = qtSplit&(list, "|", p())
    i = qtTake&&(n - 1, qtRandom&&(n - 1)) + 1
    qtLog "AnyOf " + qtShort$(p(i))
    AnyOf$ = p(i)
END FUNCTION

' -1 or 0.
FUNCTION AnyFlag%
    DIM r AS LONG
    r = -qtTake&&(1, qtRandom&&(1))
    qtLog "AnyFlag " + qtN$(r)
    AnyFlag% = r
END FUNCTION

' The seed of random data (AnyInteger and the others): the same seed gives
' the same data. Without it (or QBTEST_SEED) every run has another one.
SUB TestSeed (seed AS _INTEGER64)
    qtgSeed = ABS(seed MOD 2147483647)
    qtgSeedSet = -1
    qtgDrewOf = 0
END SUB

'-------------------------------------------------------------------------------
' The module's own
'-------------------------------------------------------------------------------

' Every random choice is a whole number from 0 (the simplest) up, and a run of
' TestForAll is the row of its choices. A simpler run is a row that is shorter,
' or has a smaller number where it first differs. The search changes the row
' and runs the test with it, so it needs to know nothing about the data.

' A random whole number from 0 to n (up to 2 ^ 62): two generators combined
' (L'Ecuyer 1988). RND is left to the program. Each test has a row of numbers of
' its own, so it gets the same ones when it runs alone.
FUNCTION qtRandom&& (n AS _INTEGER64)
    DIM h AS _INTEGER64, i AS LONG, z AS _INTEGER64, r AS _INTEGER64
    IF qtgDrewOf <> qtgSerial THEN
        IF NOT qtgSeedSet THEN
            IF qtIsNumber%(ENVIRON$("QBTEST_SEED")) THEN TestSeed VAL(ENVIRON$("QBTEST_SEED")) ELSE TestSeed INT(TIMER(.001) * 1000) + VAL(MID$(DATE$, 4, 2)) * 86400000
        END IF
        FOR i = 1 TO LEN(qtgName): h = (h * 31 + ASC(qtgName, i)) MOD 2147483563: NEXT
        IF qtgLoop = "retry" THEN h = h + qtgRun
        qtgA = 1 + (qtgSeed * 7919 + h) MOD 2147483562
        qtgB = 1 + (qtgSeed * 104729 + h * 3) MOD 2147483398
        qtgDrewOf = qtgSerial
        qtgSeedLine = "        random data: QBTEST_SEED=" + qtN$(qtgSeed) + " gives the same" + CHR$(10)
        FOR i = 1 TO 5: h = qtRandom&&(1): NEXT
    END IF
    FOR i = 1 TO 2
        qtgA = (qtgA * 40014) MOD 2147483563
        qtgB = (qtgB * 40692) MOD 2147483399
        z = qtgA - qtgB
        IF z < 1 THEN z = z + 2147483562
        r = r * 2147483562 + z - 1
    NEXT
    qtRandom&& = r MOD (n + 1)
END FUNCTION

' A random whole number from 0 to n; 0, n and small ones come more often.
FUNCTION qtPick&& (n AS _INTEGER64)
    DIM k AS LONG
    IF n < 1 THEN EXIT FUNCTION
    k = 9
    IF n > 20 THEN k = qtRandom&&(9)
    SELECT CASE k
        CASE 0: qtPick&& = 0
        CASE 1: qtPick&& = n
        CASE 2, 3: qtPick&& = qtRandom&&(20)
        CASE ELSE: qtPick&& = qtRandom&&(n)
    END SELECT
END FUNCTION

' Makes a choice from 0 to n: drawn, or the one of the row that is tried.
FUNCTION qtTake&& (n AS _INTEGER64, drawn AS _INTEGER64)
    DIM c AS _INTEGER64
    c = drawn
    IF qtgLoop = "all" THEN
        IF qtgSimplify THEN
            c = 0
            IF qtgDrawN < qtgCandN THEN c = qtgCand(qtgDrawN + 1)
        END IF
        IF c > n THEN c = n
        qtgDrawN = qtgDrawN + 1
        IF qtgDrawN > qtgDrawMax THEN
            qtgDrawMax = qtgDrawN * 2 + 60
            REDIM _PRESERVE qtgDraw(1 TO qtgDrawMax) AS _INTEGER64
        END IF
        qtgDraw(qtgDrawN) = c
    END IF
    qtTake&& = c
END FUNCTION

' A random whole number from a to b; the one nearest to 0 is the simplest.
FUNCTION qtWhole&& (a AS _INTEGER64, b AS _INTEGER64)
    DIM minus AS LONG
    IF a >= 0 THEN
        qtWhole&& = a + qtTake&&(b - a, qtPick&&(b - a))
    ELSEIF b <= 0 THEN
        qtWhole&& = b - qtTake&&(b - a, qtPick&&(b - a))
    ELSE
        IF qtRandom&&(999999) / 1000000 < -a / (CDBL(b) - a) THEN minus = 1
        IF qtTake&&(1, minus) THEN
            qtWhole&& = -qtTake&&(-a, qtPick&&(-a))
        ELSE
            qtWhole&& = qtTake&&(b, qtPick&&(b))
        END IF
    END IF
END FUNCTION

' Writes down what a run of TestForAll got.
SUB qtLog (text AS STRING)
    IF qtgLoop <> "all" THEN EXIT SUB
    qtgLogN = qtgLogN + 1
    IF qtgLogN > 20 THEN EXIT SUB
    IF qtgLogN > 1 THEN qtgLog = qtgLog + ", "
    qtgLog = qtgLog + text
END SUB

' The next run of TestForAll goes on with the same row of random numbers.
SUB qtNextRun
    DIM same AS LONG
    same = (qtgDrewOf = qtgSerial)
    qtAgain
    IF same THEN qtgDrewOf = qtgSerial
    qtgDrawN = 0: qtgLog = "": qtgLogN = 0
END SUB

' The run that just failed is the simplest so far.
SUB qtKeepBest
    DIM i AS LONG
    REDIM qtgBest(1 TO qtgDrawN + 1) AS _INTEGER64
    FOR i = 1 TO qtgDrawN: qtgBest(i) = qtgDraw(i): NEXT
    qtgBestN = qtgDrawN
    qtgBestLog = qtgLog
    IF qtgLogN > 20 THEN qtgBestLog = qtgBestLog + ", ... and " + qtN$(qtgLogN - 20) + " more"
    qtgBestLines = qtgLines
    qtgBestBad = qtgBad
END SUB

FUNCTION qtIsSimpler%
    DIM i AS LONG
    IF qtgDrawN <> qtgBestN THEN qtIsSimpler% = (qtgDrawN < qtgBestN): EXIT FUNCTION
    FOR i = 1 TO qtgBestN
        IF qtgDraw(i) <> qtgBest(i) THEN qtIsSimpler% = (qtgDraw(i) < qtgBest(i)): EXIT FUNCTION
    NEXT
END FUNCTION

' The next row of choices to try; 0 when nothing simpler is left. First parts
' of the row are taken out (8, 4, 2, 1 choices), then each choice is made
' smaller, by halves between what passed and what failed. This goes on until a
' whole round finds nothing.
FUNCTION qtNextCandidate%
    DIM i AS LONG
    DO
        IF qtgStage = 1 THEN
            IF qtgPos + qtgSize - 1 <= qtgBestN THEN
                qtgCandN = qtgBestN - qtgSize
                REDIM qtgCand(1 TO qtgCandN + 1) AS _INTEGER64
                FOR i = 1 TO qtgCandN
                    IF i < qtgPos THEN qtgCand(i) = qtgBest(i) ELSE qtgCand(i) = qtgBest(i + qtgSize)
                NEXT
                qtNextCandidate% = -1: EXIT FUNCTION
            END IF
            qtgPos = 1: qtgSize = qtgSize \ 2
            IF qtgSize = 0 THEN qtgStage = 2: qtgLow = -1
        ELSEIF qtgPos > qtgBestN THEN
            IF NOT qtgBetter THEN EXIT FUNCTION
            qtgBetter = 0: qtgStage = 1: qtgSize = 8: qtgPos = 1
        ELSEIF qtgBest(qtgPos) - qtgLow <= 1 THEN
            qtgPos = qtgPos + 1: qtgLow = -1
        ELSE
            qtgCandN = qtgBestN
            REDIM qtgCand(1 TO qtgCandN) AS _INTEGER64
            FOR i = 1 TO qtgCandN: qtgCand(i) = qtgBest(i): NEXT
            IF qtgLow < 0 THEN qtgCand(qtgPos) = 0 ELSE qtgCand(qtgPos) = qtgLow + (qtgBest(qtgPos) - qtgLow) \ 2
            qtNextCandidate% = -1: EXIT FUNCTION
        END IF
    LOOP
END FUNCTION

' Ends the search: the test fails with the simplest failure. With now 0 this
' is for qtEnd, when the program leaves the loop.
SUB qtShowBest (now AS LONG)
    DIM s AS STRING
    s = "        fails for: " + qtgBestLog + CHR$(10)
    IF qtgBestLog = "" THEN s = "        fails without random data" + CHR$(10)
    s = s + "        (run " + qtN$(qtgRun) + " of " + qtN$(qtgRuns)
    IF qtgSimpler THEN s = s + ", then made simpler " + qtTimes$(qtgSimpler)
    IF qtgDrewOf = qtgSerial THEN s = s + "; QBTEST_SEED=" + qtN$(qtgSeed) + " gives the same"
    s = qtgBestLines + s + ")" + CHR$(10)
    IF now THEN
        qtgLines = s: qtgBad = qtgBestBad: qtgCheckN = qtgSum
        qtgLoop = "": qtgEnding = "": qtgSeedLine = ""
    ELSE
        qtgEnding = s: qtgEndingBad = qtgBestBad: qtgEndingChecks = qtgSum
    END IF
END SUB
