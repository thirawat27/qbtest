'===============================================================================
' qbtest ('$IMPORT:'qbtest')
'===============================================================================
' Tests for QBNex programs and packages, as plain BASIC statements:
'
'   '$IMPORT:'qbtest'
'   Test "adds two numbers"
'       ExpectEqual Add(2, 3), 5
'   Test "greets by name"
'       ExpectText Greet$("Ann"), "Hello, Ann!"
'   TestDone
'
' Test starts a test; the checks after it belong to it, until the next Test.
' TestDone prints what passed and what failed, and ends the program with exit
' code 1 when something failed (0 when all passed), so CI sees it.
'
' Settings from the environment: QBTEST_FILTER=word counts only the tests
' whose names contain word; QBTEST_FORMAT=tap prints TAP for other tools.
'
' Names that start with qt are the module's own and may change.
'===============================================================================

DIM SHARED qtgStarted AS LONG, qtgName AS STRING, qtgGroup AS STRING, qtgCounted AS LONG
DIM SHARED qtgTests AS LONG, qtgPassed AS LONG, qtgFailed AS LONG, qtgSkipped AS LONG, qtgHidden AS LONG
DIM SHARED qtgChecks AS LONG, qtgCheckN AS LONG, qtgBad AS LONG, qtgSkip AS STRING, qtgSkipIt AS LONG
DIM SHARED qtgLines AS STRING, qtgFailList AS STRING
DIM SHARED qtgFilter AS STRING, qtgTap AS LONG, qtgTiming AS LONG
DIM SHARED qtgClock AS DOUBLE, qtgTestClock AS DOUBLE
qtgTiming = -1

'-------------------------------------------------------------------------------
' Tests
'-------------------------------------------------------------------------------

' Starts a test called name; the checks after it belong to it. It ends the
' test before.
SUB Test (title AS STRING)
    qtBegin
    qtEnd
    qtReset
    qtgName = title
    IF title = "" THEN qtgName = "(no name)"
    IF qtgGroup <> "" THEN qtgName = qtgGroup + " > " + qtgName
    qtStart
END SUB

' A heading for the tests after it; their names start with it ("Cart > adds").
' TestGroup "" ends the group.
SUB TestGroup (title AS STRING)
    qtBegin
    qtEnd
    qtgGroup = title
    IF title <> "" AND NOT qtgTap THEN PRINT: PRINT title
END SUB

' Ends the tests: prints the summary and ends the program with exit code 1
' when a test failed, else 0. keepRunning -1 prints the summary and goes on.
SUB TestDone (OPTIONAL keepRunning AS LONG = 0)
    DIM s AS STRING, t AS DOUBLE
    qtBegin
    qtEnd
    qtgCounted = 0
    IF qtgTap THEN
        PRINT "1.." + qtN$(qtgTests)
    ELSE
        PRINT
        IF qtgFailed THEN PRINT "Failed:": PRINT qtgFailList;
        s = qtN$(qtgTests) + qtPlural$(qtgTests, " test", " tests") + ": " + qtN$(qtgPassed) + " passed"
        IF qtgFailed THEN s = s + ", " + qtN$(qtgFailed) + " failed"
        IF qtgSkipped THEN s = s + ", " + qtN$(qtgSkipped) + " skipped"
        s = s + " (" + qtN$(qtgChecks) + qtPlural$(qtgChecks, " check", " checks")
        IF qtgTiming THEN
            t = TIMER(.001) - qtgClock: IF t < 0 THEN t = t + 86400
            s = s + ", " + qtSeconds$(t)
        END IF
        s = s + ")"
        IF qtgHidden THEN s = s + ", " + qtN$(qtgHidden) + " left out by QBTEST_FILTER=" + qtgFilter
        PRINT s
    END IF
    IF keepRunning THEN EXIT SUB
    IF qtgFailed THEN SYSTEM 1
    SYSTEM 0
END SUB

' -1 when a test failed so far (not one that is skipped or left out by the
' filter).
FUNCTION TestsFailed%
    TestsFailed% = (qtgFailed > 0 OR (qtgBad > 0 AND qtgCounted <> 0 AND qtgSkipIt = 0))
END FUNCTION

' No times in what TestDone prints (on is the default: TestTiming -1). For
' output that is the same at every run.
SUB TestTiming (onOff AS LONG)
    qtgTiming = onOff
END SUB

' Counts only the tests whose names contain word (as QBTEST_FILTER does).
' Their code still runs; the others are left out of the result.
SUB TestFilter (word AS STRING)
    qtBegin
    qtgFilter = word
END SUB

' How results are printed: "text" (the default) or "tap" (Test Anything
' Protocol, as QBTEST_FORMAT=tap). Call it before the first Test.
SUB TestFormat (style AS STRING)
    qtBegin
    IF LCASE$(style) = "tap" THEN
        IF NOT qtgTap THEN qtgTap = -1: PRINT "TAP version 13"
    ELSE
        qtgTap = 0
    END IF
END SUB

'-------------------------------------------------------------------------------
' Checks
'-------------------------------------------------------------------------------

' Passes when condition is true (not 0).
SUB Expect (condition AS DOUBLE, OPTIONAL what AS STRING = "")
    IF condition THEN qtPass ELSE qtFail "Expect", what, "the condition is false"
END SUB

' Passes when condition is false (0).
SUB ExpectFalse (condition AS DOUBLE, OPTIONAL what AS STRING = "")
    IF condition = 0 THEN qtPass ELSE qtFail "ExpectFalse", what, "the condition is true"
END SUB

' Passes when the numbers are equal. They are compared as DOUBLE: _INTEGER64
' values above 2^53 are rounded first (compare those with Expect a = b).
SUB ExpectEqual (got AS DOUBLE, want AS DOUBLE, OPTIONAL what AS STRING = "")
    DIM why AS STRING
    IF got = want THEN qtPass: EXIT SUB
    why = "got " + qtNum$(got) + " but wanted " + qtNum$(want)
    IF qtNum$(got) = qtNum$(want) THEN why = why + " (they differ by " + qtNum$(got - want) + "; see ExpectNear)"
    qtFail "ExpectEqual", what, why
END SUB

' Passes when the numbers are not equal.
SUB ExpectNotEqual (got AS DOUBLE, other AS DOUBLE, OPTIONAL what AS STRING = "")
    IF got <> other THEN qtPass ELSE qtFail "ExpectNotEqual", what, "got " + qtNum$(got) + ", which it should not be"
END SUB

' Passes when got is want give or take tolerance: for SINGLE and DOUBLE
' results, which are seldom exact.
SUB ExpectNear (got AS DOUBLE, want AS DOUBLE, OPTIONAL tolerance AS DOUBLE = 0.000001, OPTIONAL what AS STRING = "")
    IF ABS(got - want) <= tolerance THEN
        qtPass
    ELSE
        qtFail "ExpectNear", what, "got " + qtNum$(got) + " but wanted " + qtNum$(want) + " (+/- " + qtNum$(tolerance) + ")"
    END IF
END SUB

' Passes when low <= got <= high.
SUB ExpectBetween (got AS DOUBLE, low AS DOUBLE, high AS DOUBLE, OPTIONAL what AS STRING = "")
    IF got >= low AND got <= high THEN
        qtPass
    ELSE
        qtFail "ExpectBetween", what, "got " + qtNum$(got) + " but wanted " + qtNum$(low) + " to " + qtNum$(high)
    END IF
END SUB

' Passes when the texts are the same, byte for byte. A failure shows both,
' with control characters made visible, and where they first differ.
SUB ExpectText (got AS STRING, want AS STRING, OPTIONAL what AS STRING = "")
    DIM i AS LONG, n AS LONG
    IF got = want THEN qtPass: EXIT SUB
    n = LEN(got): IF LEN(want) < n THEN n = LEN(want)
    FOR i = 1 TO n
        IF MID$(got, i, 1) <> MID$(want, i, 1) THEN EXIT FOR
    NEXT
    qtFail "ExpectText", what, "got    " + qtShow$(got) + CHR$(10) + "wanted " + qtShow$(want) + CHR$(10) + "they differ at byte " + qtN$(i)
END SUB

' Passes when the texts differ.
SUB ExpectNotText (got AS STRING, other AS STRING, OPTIONAL what AS STRING = "")
    IF got <> other THEN qtPass ELSE qtFail "ExpectNotText", what, "got " + qtShow$(got) + ", which it should not be"
END SUB

' Passes when part is somewhere in text.
SUB ExpectContains (text AS STRING, part AS STRING, OPTIONAL what AS STRING = "")
    IF INSTR(text, part) > 0 OR part = "" THEN qtPass ELSE qtFail "ExpectContains", what, qtShow$(text) + " does not contain " + qtShow$(part)
END SUB

' Passes when text starts with part.
SUB ExpectStartsWith (text AS STRING, part AS STRING, OPTIONAL what AS STRING = "")
    IF LEFT$(text, LEN(part)) = part THEN qtPass ELSE qtFail "ExpectStartsWith", what, qtShow$(text) + " does not start with " + qtShow$(part)
END SUB

' Passes when text ends with part.
SUB ExpectEndsWith (text AS STRING, part AS STRING, OPTIONAL what AS STRING = "")
    IF RIGHT$(text, LEN(part)) = part THEN qtPass ELSE qtFail "ExpectEndsWith", what, qtShow$(text) + " does not end with " + qtShow$(part)
END SUB

' Passes when text is like pattern: ? is any one character, * any number of
' them, # a digit (LIKE in Visual Basic, without [ ]).
SUB ExpectLike (text AS STRING, pattern AS STRING, OPTIONAL what AS STRING = "")
    IF qtLike(text, pattern) THEN qtPass ELSE qtFail "ExpectLike", what, qtShow$(text) + " is not like " + qtShow$(pattern)
END SUB

' Passes when the file holds exactly text.
SUB ExpectFileText (file AS STRING, want AS STRING, OPTIONAL what AS STRING = "")
    DIM f AS LONG, got AS STRING, label AS STRING
    IF NOT _FILEEXISTS(file) THEN qtFail "ExpectFileText", what, "there is no file " + qtShow$(file): EXIT SUB
    f = FREEFILE
    OPEN file FOR BINARY AS #f
    got = SPACE$(LOF(f))
    GET #f, , got
    CLOSE #f
    label = what: IF label = "" THEN label = file
    ExpectText got, want, label
END SUB

' Passes when the file is there.
SUB ExpectFile (file AS STRING, OPTIONAL what AS STRING = "")
    IF _FILEEXISTS(file) THEN qtPass ELSE qtFail "ExpectFile", what, "there is no file " + qtShow$(file)
END SUB

' Passes when errorCode is want: for the error number that CATCH gave.
'   e = 0 ' without an error e keeps what it was
'   TRY: OPEN "nothing.txt" FOR INPUT AS #1: CATCH e: END TRY
'   ExpectError e, 53
SUB ExpectError (errorCode AS LONG, want AS LONG, OPTIONAL what AS STRING = "")
    IF errorCode = want THEN
        qtPass
    ELSEIF errorCode = 0 THEN
        qtFail "ExpectError", what, "no error, but wanted error " + qtN$(want)
    ELSE
        qtFail "ExpectError", what, "error " + qtN$(errorCode) + " but wanted error " + qtN$(want)
    END IF
END SUB

' Fails the test with message.
SUB Fail (message AS STRING)
    qtFail "Fail", "", message
END SUB

' Leaves the test out with reason: it neither passes nor fails, and its
' checks are not counted.
SUB Skip (reason AS STRING)
    IF qtgName <> "" THEN qtgSkip = reason: qtgSkipIt = -1
END SUB

' A line printed under the test; outside a test it is printed at once.
SUB Note (message AS STRING)
    IF qtgName = "" THEN
        qtBegin
        IF qtgTap THEN PRINT qtTapLines$(message); ELSE PRINT "        " + message
        EXIT SUB
    END IF
    qtgLines = qtgLines + "        " + message + CHR$(10)
END SUB

'-------------------------------------------------------------------------------
' The module's own
'-------------------------------------------------------------------------------

' Before the first test: the settings and the clock.
SUB qtBegin
    DIM f AS STRING
    IF qtgStarted THEN EXIT SUB
    qtgStarted = -1
    qtgClock = TIMER(.001)
    qtgFilter = ENVIRON$("QBTEST_FILTER")
    f = LCASE$(ENVIRON$("QBTEST_FORMAT"))
    qtgTap = (f = "tap")
    IF qtgTap THEN PRINT "TAP version 13"
END SUB

' Ends the test being run: counts it and prints its line.
SUB qtEnd
    DIM mark AS STRING, t AS DOUBLE, s AS STRING
    IF qtgName = "" THEN EXIT SUB
    IF NOT qtgCounted THEN
        qtgHidden = qtgHidden + 1
        qtReset: EXIT SUB
    END IF
    qtgTests = qtgTests + 1
    IF qtgSkipIt THEN
        qtgSkipped = qtgSkipped + 1
        IF qtgTap THEN
            PRINT "ok " + qtN$(qtgTests) + " - " + qtTapName$(qtgName) + RTRIM$(" # SKIP " + qtOneLine$(qtgSkip))
        ELSE
            s = "  skip  " + qtgName
            IF qtgSkip <> "" THEN s = s + " (" + qtgSkip + ")"
            PRINT s
        END IF
        qtReset: EXIT SUB
    END IF
    qtgChecks = qtgChecks + qtgCheckN
    IF qtgBad THEN
        qtgFailed = qtgFailed + 1
        qtgFailList = qtgFailList + "  " + qtgName + CHR$(10)
        mark = "FAIL"
    ELSE
        qtgPassed = qtgPassed + 1
        mark = "ok"
    END IF
    IF qtgTap THEN
        s = "ok "
        IF qtgBad THEN s = "not ok "
        PRINT s + qtN$(qtgTests) + " - " + qtTapName$(qtgName)
        IF qtgLines <> "" THEN PRINT qtTapLines$(qtgLines);
    ELSE
        s = "  " + LEFT$(mark + "    ", 6) + qtgName
        IF qtgCheckN = 0 THEN s = s + " (no checks)"
        IF qtgTiming THEN
            t = TIMER(.001) - qtgTestClock: IF t < 0 THEN t = t + 86400
            IF t >= 0.1 THEN s = s + " (" + qtSeconds$(t) + ")"
        END IF
        PRINT s
        PRINT qtgLines;
    END IF
    qtReset
END SUB

' No test is being run.
SUB qtReset
    qtgName = "": qtgBad = 0: qtgCheckN = 0: qtgSkip = "": qtgSkipIt = 0: qtgLines = ""
END SUB

' Whether the filter wants the test that starts now, and its clock.
SUB qtStart
    qtgCounted = -1
    IF qtgFilter <> "" THEN
        IF INSTR(LCASE$(qtgName), LCASE$(qtgFilter)) = 0 THEN qtgCounted = 0
    END IF
    qtgTestClock = TIMER(.001)
END SUB

' A check outside a test gets one of its own.
SUB qtOpen
    IF qtgName <> "" THEN EXIT SUB
    qtBegin
    qtgName = "(before the first Test)"
    qtStart
END SUB

SUB qtPass
    qtOpen
    qtgCheckN = qtgCheckN + 1
END SUB

' A check failed: what kind, the words of the program, why.
SUB qtFail (kind AS STRING, what AS STRING, why AS STRING)
    DIM head AS STRING, p AS LONG, q AS LONG
    qtOpen
    qtgCheckN = qtgCheckN + 1
    qtgBad = qtgBad + 1
    head = kind + " #" + qtN$(qtgCheckN)
    IF what <> "" THEN head = head + " (" + what + ")"
    qtgLines = qtgLines + "        " + head + ":"
    IF INSTR(why, CHR$(10)) THEN qtgLines = qtgLines + CHR$(10) + "          " ELSE qtgLines = qtgLines + " "
    p = 1
    DO
        q = INSTR(p, why, CHR$(10))
        IF q = 0 THEN qtgLines = qtgLines + MID$(why, p) + CHR$(10): EXIT DO
        qtgLines = qtgLines + MID$(why, p, q - p) + CHR$(10) + "          "
        p = q + 1
    LOOP
END SUB

' A name in TAP, where # would start a directive (# TODO, # SKIP) and \ keeps
' the character after it as it is.
FUNCTION qtTapName$ (title AS STRING)
    DIM r AS STRING, s AS STRING, i AS LONG
    s = qtOneLine$(title)
    FOR i = 1 TO LEN(s)
        IF INSTR("#\", MID$(s, i, 1)) THEN r = r + "\"
        r = r + MID$(s, i, 1)
    NEXT
    qtTapName$ = r
END FUNCTION

' text with a space for each line end: a new line would be a result of its own.
FUNCTION qtOneLine$ (text AS STRING)
    DIM r AS STRING, i AS LONG, c AS STRING
    FOR i = 1 TO LEN(text)
        c = MID$(text, i, 1)
        IF c = CHR$(10) OR (c = CHR$(13) AND MID$(text, i + 1, 1) <> CHR$(10)) THEN c = " "
        IF c <> CHR$(13) THEN r = r + c
    NEXT
    qtOneLine$ = r
END FUNCTION

' Lines of a failed test as TAP comments.
FUNCTION qtTapLines$ (lines AS STRING)
    DIM r AS STRING, p AS LONG, q AS LONG
    p = 1
    DO WHILE p <= LEN(lines)
        q = INSTR(p, lines, CHR$(10)): IF q = 0 THEN q = LEN(lines) + 1
        r = r + "# " + LTRIM$(MID$(lines, p, q - p)) + CHR$(10)
        p = q + 1
    LOOP
    qtTapLines$ = r
END FUNCTION

' text in quotes, with control characters as \n, \t, \r or \xNN.
FUNCTION qtShow$ (text AS STRING)
    DIM r AS STRING, i AS LONG, a AS LONG
    FOR i = 1 TO LEN(text)
        a = ASC(text, i)
        SELECT CASE a
            CASE 10: r = r + "\n"
            CASE 13: r = r + "\r"
            CASE 9: r = r + "\t"
            CASE 92: r = r + "\\"
            CASE IS < 32, 127: r = r + "\x" + RIGHT$("0" + HEX$(a), 2)
            CASE ELSE: r = r + CHR$(a)
        END SELECT
    NEXT
    qtShow$ = CHR$(34) + r + CHR$(34)
END FUNCTION

' -1 when text is like pattern. After a part that does not fit, only the last
' * takes one more character: earlier ones never need to.
FUNCTION qtLike% (text AS STRING, pattern AS STRING)
    DIM ti AS LONG, pi AS LONG, star AS LONG, from AS LONG, c AS STRING, ok AS LONG
    qtLike% = 0
    ti = 1: pi = 1
    DO WHILE ti <= LEN(text)
        c = MID$(pattern, pi, 1)
        ok = 0
        IF c = "*" THEN
            star = pi: from = ti: pi = pi + 1: ok = -1
        ELSEIF c = "?" THEN
            ti = ti + qtCharLen(text, ti): pi = pi + 1: ok = -1
        ELSEIF c = "#" THEN
            IF INSTR("0123456789", MID$(text, ti, 1)) THEN ti = ti + 1: pi = pi + 1: ok = -1
        ELSEIF c = MID$(text, ti, 1) THEN
            ti = ti + 1: pi = pi + 1: ok = -1
        END IF
        IF NOT ok THEN
            IF star = 0 THEN EXIT FUNCTION
            from = from + qtCharLen(text, from): ti = from: pi = star + 1
        END IF
    LOOP
    DO WHILE MID$(pattern, pi, 1) = "*": pi = pi + 1: LOOP
    qtLike% = (pi > LEN(pattern))
END FUNCTION

' The bytes of the UTF-8 character at i (1 for a byte that is not UTF-8).
FUNCTION qtCharLen& (text AS STRING, i AS LONG)
    DIM n AS LONG, k AS LONG
    qtCharLen& = 1
    SELECT CASE ASC(text, i)
        CASE &HC0 TO &HDF: n = 2
        CASE &HE0 TO &HEF: n = 3
        CASE &HF0 TO &HF7: n = 4
        CASE ELSE: EXIT FUNCTION
    END SELECT
    IF i + n - 1 > LEN(text) THEN EXIT FUNCTION
    FOR k = 1 TO n - 1
        IF (ASC(text, i + k) AND &HC0) <> &H80 THEN EXIT FUNCTION
    NEXT
    qtCharLen& = n
END FUNCTION

FUNCTION qtN$ (n AS DOUBLE)
    qtN$ = LTRIM$(STR$(n))
END FUNCTION

' A number without the space in front, and with 0 before the point.
FUNCTION qtNum$ (n AS DOUBLE)
    DIM s AS STRING
    s = LTRIM$(STR$(n))
    IF LEFT$(s, 1) = "." THEN s = "0" + s
    IF LEFT$(s, 2) = "-." THEN s = "-0" + MID$(s, 2)
    qtNum$ = s
END FUNCTION

FUNCTION qtPlural$ (n AS LONG, one AS STRING, many AS STRING)
    IF n = 1 THEN qtPlural$ = one ELSE qtPlural$ = many
END FUNCTION

FUNCTION qtSeconds$ (t AS DOUBLE)
    qtSeconds$ = LTRIM$(STR$(INT(t * 100 + 0.5) / 100)) + " s"
END FUNCTION
