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
' Also QBTEST_TAGS, QBTEST_FAILFAST, QBTEST_LIST and QBTEST_COLOR.
'
' More is in modules of its own, so that a plain test compiles fast:
'   qbtest_checks   more checks: numbers, texts, lines, arrays
'   qbtest_json     ExpectJson, ExpectJsonAt
'   qbtest_regex    ExpectMatch, ExpectNoMatch
'   qbtest_files    files, folders, saved results (snapshots), TestRun
'   qbtest_image    pictures
'   qbtest_loops    tables of cases, TestRetry, TestBench
'   qbtest_random   TestForAll and random data
'   qbtest_mock     TestClock, TestEnv, TestCall
'   qbtest_report   TestReport (JUnit XML, JSON, TAP), TestSlowest
'   qbtest_all      all of them but qbtest_regex
'
' Names that start with qt are the module's own and may change.
'===============================================================================

DIM SHARED qtgStarted AS LONG, qtgName AS STRING, qtgGroup AS STRING, qtgCounted AS LONG
DIM SHARED qtgTests AS LONG, qtgPassed AS LONG, qtgFailed AS LONG, qtgSkipped AS LONG, qtgHidden AS LONG
DIM SHARED qtgChecks AS LONG, qtgCheckN AS LONG, qtgBad AS LONG, qtgSkip AS STRING, qtgSkipIt AS LONG
DIM SHARED qtgLines AS STRING, qtgFailList AS STRING
DIM SHARED qtgFilter AS STRING, qtgTap AS LONG, qtgTiming AS LONG
DIM SHARED qtgClock AS DOUBLE, qtgTestClock AS DOUBLE
DIM SHARED qtgOwn AS STRING, qtgWith AS STRING, qtgWords AS STRING, qtgGroupWords AS STRING, qtgTags AS STRING
DIM SHARED qtgTodoIt AS LONG, qtgTodoWhy AS STRING, qtgTodos AS LONG, qtgLimit AS DOUBLE, qtgLimitAll AS DOUBLE
DIM SHARED qtgQuiet AS LONG, qtgGithub AS LONG, qtgColor AS LONG, qtgFast AS LONG, qtgList AS LONG
' For qbtest_report: 6 texts for each test (qtKeepResult), its seconds, and the
' timer that calls the module at the end.
DIM SHARED qtgRMax AS LONG, qtgReporter AS LONG, qtgReported AS LONG, qtgNoReport AS LONG
REDIM SHARED qtgR(1 TO 1) AS STRING, qtgRTime(1 TO 1) AS DOUBLE
' For the modules qbtest_*, which qtEnd and qtCleanUp cannot call: the loop that
' runs, a number for each run of a test, how a failure ends, and what is put
' back at the end of a test.
DIM SHARED qtgLoop AS STRING, qtgLoopTitle AS STRING, qtgRun AS LONG, qtgRuns AS LONG, qtgSerial AS LONG
DIM SHARED qtgSeedLine AS STRING, qtgEnding AS STRING, qtgEndingBad AS LONG, qtgEndingChecks AS LONG
DIM SHARED qtgUndoN AS LONG, qtgUndoKeep AS LONG
REDIM SHARED qtgUndo(1 TO 1) AS STRING
DIM SHARED qtgFake AS LONG, qtgShift AS DOUBLE, qtgRealAt AS DOUBLE, qtgToday AS STRING, qtgTomorrow AS STRING
qtgTiming = -1

'-------------------------------------------------------------------------------
' Tests
'-------------------------------------------------------------------------------

' Starts a test called name; the checks after it belong to it. It ends the
' test before. tags are words to choose tests by ("slow network").
SUB Test (title AS STRING, OPTIONAL tags AS STRING = "")
    qtBegin
    qtEnd
    qtReset
    qtgOwn = title
    IF title = "" THEN qtgOwn = "(no name)"
    qtgName = qtgOwn
    IF qtgGroup <> "" THEN qtgName = qtgGroup + " > " + qtgName
    qtgWords = tags + " " + qtgGroupWords
    qtStart
END SUB

' Starts a test as Test does; 0 when it is left out, so that its code can be
' left out too: IF TestBegin("the big one", "slow") THEN ... END IF
FUNCTION TestBegin% (title AS STRING, OPTIONAL tags AS STRING = "")
    Test title, tags
    TestBegin% = qtgCounted
END FUNCTION

' A heading for the tests after it; their names start with it ("Cart > adds").
' TestGroup "" ends the group. The tests in it have the group's tags too.
SUB TestGroup (title AS STRING, OPTIONAL tags AS STRING = "")
    qtBegin
    qtEnd
    qtgGroup = title
    qtgGroupWords = tags
    IF title <> "" AND NOT (qtgTap OR qtgQuiet OR qtgList) THEN qtPrint "": qtPrint title
END SUB

' Ends the tests: prints the summary and ends the program with exit code 1
' when a test failed, else 0. keepRunning -1 prints the summary and goes on.
SUB TestDone (OPTIONAL keepRunning AS LONG = 0)
    DIM s AS STRING, bad AS LONG
    qtBegin
    qtEnd
    qtgCounted = 0
    qtgUndoKeep = 0: qtCleanUp
    IF qtgList THEN
        s = ""
    ELSEIF qtgTap THEN
        qtPrint "1.." + qtN$(qtgTests)
    ELSE
        IF qtgFailed > 0 OR NOT qtgQuiet THEN qtPrint ""
        IF qtgFailed THEN qtPrint "Failed:": qtPrintLines qtgFailList
        s = qtN$(qtgTests) + qtPlural$(qtgTests, " test", " tests") + ": " + qtN$(qtgPassed) + " passed"
        IF qtgFailed THEN s = s + ", " + qtN$(qtgFailed) + " failed"
        IF qtgSkipped THEN s = s + ", " + qtN$(qtgSkipped) + " skipped"
        IF qtgTodos THEN s = s + ", " + qtN$(qtgTodos) + " to do"
        s = s + " (" + qtN$(qtgChecks) + qtPlural$(qtgChecks, " check", " checks")
        IF qtgTiming THEN s = s + ", " + qtSeconds$(qtSince#(qtgClock))
        s = s + ")"
        IF qtgHidden THEN
            s = s + ", " + qtN$(qtgHidden) + " left out by "
            IF qtgFilter <> "" OR qtgTags = "" THEN s = s + "QBTEST_FILTER=" + qtgFilter
            IF qtgFilter <> "" AND qtgTags <> "" THEN s = s + " and "
            IF qtgTags <> "" THEN s = s + "QBTEST_TAGS=" + qtgTags
        END IF
        IF qtgFailed THEN qtPrint qtPaint$(s, "FAIL") ELSE qtPrint qtPaint$(s, "ok")
    END IF
    IF NOT qtgList THEN bad = NOT qtReports%
    IF keepRunning THEN EXIT SUB
    IF qtgFailed > 0 OR bad THEN SYSTEM 1
    SYSTEM 0
END SUB

' -1 when a test failed so far (not one that is skipped, to do or left out by the
' filter).
FUNCTION TestsFailed%
    TestsFailed% = (qtgFailed > 0 OR (qtgBad > 0 AND qtgCounted <> 0 AND qtgSkipIt = 0 AND qtgTodoIt = 0))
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

' How results are printed: "text" (the default), "tap" (Test Anything
' Protocol, as QBTEST_FORMAT=tap), "quiet" (only what fails, and the summary)
' or "github" (text, and an annotation for each failure in GitHub Actions).
' Call it before the first Test.
SUB TestFormat (style AS STRING)
    qtBegin
    qtSetFormat style
END SUB

' Counts only the tests with one of these tags (as QBTEST_TAGS does); -word
' leaves out the tests with the tag word: TestTags "network -slow"
SUB TestTags (tags AS STRING)
    qtBegin
    qtgTags = _TRIM$(tags)
END SUB

' Ends the tests at the first one that fails (as QBTEST_FAILFAST=1 does).
SUB TestFailFast (onOff AS LONG)
    qtBegin
    qtgFast = onOff
END SUB

' Results in colour, for a console that knows ANSI colours (as
' QBTEST_COLOR=1 does). A NO_COLOR in the environment wins over this.
SUB TestColor (onOff AS LONG)
    qtBegin
    qtgColor = onOff
    IF ENVIRON$("NO_COLOR") <> "" OR ENVIRON$("QBTEST_COLOR") = "0" THEN qtgColor = 0
END SUB

' How many so far: "tests", "passed", "failed", "skipped", "todo", "checks"
' or "left out". The test being run is not counted yet.
FUNCTION TestCount& (what AS STRING)
    SELECT CASE LCASE$(what)
        CASE "tests": TestCount& = qtgTests
        CASE "passed": TestCount& = qtgPassed
        CASE "failed": TestCount& = qtgFailed
        CASE "skipped": TestCount& = qtgSkipped
        CASE "todo": TestCount& = qtgTodos
        CASE "checks": TestCount& = qtgChecks
        CASE "left out": TestCount& = qtgHidden
        CASE ELSE: qtFail "TestCount", "", "there is no count called " + qtShow$(what)
    END SELECT
END FUNCTION

' The test being run is known to fail, for reason: its failures are shown but
' do not count. When all its checks pass it fails, so that this line is taken
' out. A test without checks is one still to be written.
SUB TestTodo (reason AS STRING)
    IF qtgName <> "" THEN qtgTodoIt = -1: qtgTodoWhy = reason
END SUB

' The test being run fails when it takes longer than seconds (it is not
' stopped). Outside a test: every test after it. 0 is no limit.
SUB TestLimit (seconds AS DOUBLE)
    IF qtgName = "" THEN qtgLimitAll = seconds
    qtgLimit = seconds
END SUB

' Text that the failures after it show, until the test ends: which round of a
' loop, for example. TestWith "i =" + STR$(i)
SUB TestWith (text AS STRING)
    qtgWith = text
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
    IF got - want = got - want AND qtNum$(got) = qtNum$(want) THEN why = why + " (they differ by " + qtNum$(got - want) + "; see ExpectNear)"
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
    DIM i AS LONG
    IF got = want THEN qtPass: EXIT SUB
    i = qtFirstByte&(got, want)
    qtFail "ExpectText", what, "got    " + qtShort$(got, i) + CHR$(10) + "wanted " + qtShort$(want, i) + CHR$(10) + "they differ at byte " + qtN$(i)
END SUB

' Passes when the texts differ.
SUB ExpectNotText (got AS STRING, other AS STRING, OPTIONAL what AS STRING = "")
    IF got <> other THEN qtPass ELSE qtFail "ExpectNotText", what, "got " + qtShort$(got) + ", which it should not be"
END SUB

' Passes when part is somewhere in text.
SUB ExpectContains (text AS STRING, part AS STRING, OPTIONAL what AS STRING = "")
    IF INSTR(text, part) > 0 OR part = "" THEN qtPass ELSE qtFail "ExpectContains", what, qtShort$(text) + " does not contain " + qtShort$(part)
END SUB

' Passes when text starts with part.
SUB ExpectStartsWith (text AS STRING, part AS STRING, OPTIONAL what AS STRING = "")
    IF LEFT$(text, LEN(part)) = part THEN qtPass ELSE qtFail "ExpectStartsWith", what, qtShort$(text) + " does not start with " + qtShort$(part)
END SUB

' Passes when text ends with part.
SUB ExpectEndsWith (text AS STRING, part AS STRING, OPTIONAL what AS STRING = "")
    IF RIGHT$(text, LEN(part)) = part THEN qtPass ELSE qtFail "ExpectEndsWith", what, qtShort$(text) + " does not end with " + qtShort$(part)
END SUB

' Passes when text is like pattern: ? is any one character, * any number of
' them, # a digit (LIKE in Visual Basic, without [ ]).
SUB ExpectLike (text AS STRING, pattern AS STRING, OPTIONAL what AS STRING = "")
    IF qtLike(text, pattern) THEN qtPass ELSE qtFail "ExpectLike", what, qtShort$(text) + " is not like " + qtShort$(pattern)
END SUB

' Passes when the file holds exactly text.
SUB ExpectFileText (file AS STRING, want AS STRING, OPTIONAL what AS STRING = "")
    DIM got AS STRING, label AS STRING
    IF NOT _FILEEXISTS(file) THEN qtFail "ExpectFileText", what, "there is no file " + qtShow$(file): EXIT SUB
    IF NOT qtRead%(file, got) THEN qtFail "ExpectFileText", what, "cannot read " + qtShow$(file): EXIT SUB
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
        IF qtgTap THEN qtPrintLines qtTapLines$(message) ELSE qtPrint "        " + message
        EXIT SUB
    END IF
    qtgLines = qtgLines + "        " + message + CHR$(10)
END SUB

'-------------------------------------------------------------------------------
' The module's own
'-------------------------------------------------------------------------------

' Before the first test: the settings and the clock.
SUB qtBegin
    IF qtgStarted THEN EXIT SUB
    qtgStarted = -1
    qtgClock = qtClock#
    qtgFilter = ENVIRON$("QBTEST_FILTER")
    qtgTags = _TRIM$(ENVIRON$("QBTEST_TAGS"))
    qtgFast = qtIsOn%("QBTEST_FAILFAST")
    qtgList = qtIsOn%("QBTEST_LIST")
    qtgColor = qtIsOn%("QBTEST_COLOR")
    qtSetFormat ENVIRON$("QBTEST_FORMAT")
END SUB

FUNCTION qtIsOn% (variable AS STRING)
    DIM s AS STRING
    s = ENVIRON$(variable)
    qtIsOn% = (s <> "" AND s <> "0")
END FUNCTION

SUB qtSetFormat (style AS STRING)
    DIM s AS STRING, was AS LONG
    s = LCASE$(style)
    was = qtgTap
    qtgTap = (s = "tap"): qtgQuiet = (s = "quiet"): qtgGithub = (s = "github")
    IF qtgTap AND NOT was AND NOT qtgList THEN qtPrint "TAP version 13"
END SUB

' Prints a line: on the console when the program has one, whatever it draws on
' (a game with $CONSOLE prints its results where CI sees them), else where
' PRINT goes.
SUB qtPrint (text AS STRING)
    DIM old AS LONG, e AS LONG
    old = _DEST
    TRY
        _DEST _CONSOLE
    CATCH e ' there is no console
    END TRY
    PRINT text
    IF e = 0 THEN _DEST old
END SUB

' Prints lines that all have their line end.
SUB qtPrintLines (text AS STRING)
    IF text <> "" THEN qtPrint LEFT$(text, LEN(text) - 1)
END SUB

' Ends the test being run: counts it and prints its line.
SUB qtEnd
    DIM t AS DOUBLE, s AS STRING, state AS STRING, why AS STRING
    IF qtgName = "" THEN EXIT SUB
    t = qtSince#(qtgTestClock)
    IF qtgEnding <> "" THEN qtgLines = qtgEnding: qtgBad = qtgEndingBad: qtgCheckN = qtgEndingChecks: qtgSeedLine = ""
    qtCleanUp
    IF NOT qtgCounted THEN
        IF NOT qtgList THEN qtgHidden = qtgHidden + 1
        qtReset: EXIT SUB
    END IF
    IF qtgSkipIt THEN
        state = "skip": why = qtgSkip
        qtgSkipped = qtgSkipped + 1
        qtgLines = "": qtgCheckN = 0: qtgBad = 0
    ELSE
        IF qtgLimit > 0 AND t > qtgLimit THEN
            s = "took longer than " + qtNum$(qtgLimit) + " s"
            IF qtgTiming THEN s = s + ": " + qtFixed$(t, 3) + " s"
            qtAddFailure "TestLimit", "", s
        END IF
        IF qtgTodoIt AND qtgBad = 0 AND qtgCheckN > 0 THEN
            qtgTodoIt = 0
            qtAddFailure "TestTodo", "", "the test passes now, so take TestTodo out (" + qtgTodoWhy + ")"
        END IF
        IF qtgBad THEN qtgLines = qtgLines + qtgSeedLine
        IF qtgTodoIt THEN
            state = "todo": why = qtgTodoWhy
            qtgTodos = qtgTodos + 1
        ELSEIF qtgBad THEN
            state = "FAIL"
            qtgFailed = qtgFailed + 1
            qtgFailList = qtgFailList + "  " + qtgName + CHR$(10)
        ELSE
            state = "ok"
            qtgPassed = qtgPassed + 1
        END IF
        qtgChecks = qtgChecks + qtgCheckN
    END IF
    qtgTests = qtgTests + 1
    qtKeepResult state, why, t
    IF qtgTap THEN
        qtPrintLines qtTapResult$(qtgTests)
    ELSEIF state = "FAIL" OR NOT qtgQuiet THEN
        s = "  " + qtPaint$(LEFT$(state + "    ", 6), state) + qtgName
        IF why <> "" THEN s = s + " (" + why + ")"
        IF state <> "skip" THEN
            IF qtgCheckN = 0 THEN s = s + " (no checks)"
            IF qtgTiming <> 0 AND t >= 0.1 THEN s = s + " (" + qtSeconds$(t) + ")"
        END IF
        qtPrint s
        qtPrintLines qtgLines
        IF qtgGithub AND state = "FAIL" THEN qtPrint "::error title=" + qtGithubText$(qtgName, -1) + "::" + qtGithubText$(qtgLines, 0)
    END IF
    qtReset
    IF qtgFast AND state = "FAIL" THEN
        IF qtgTap THEN qtPrint "# stopped at the first failure" ELSE qtPrint "": qtPrint "Stopped at the first failure."
        TestDone
    END IF
END SUB

' No test is being run.
SUB qtReset
    qtgName = "": qtgBad = 0: qtgCheckN = 0: qtgSkip = "": qtgSkipIt = 0: qtgLines = ""
    qtgOwn = "": qtgWith = "": qtgWords = "": qtgTodoIt = 0: qtgTodoWhy = "": qtgLimit = qtgLimitAll
    qtgLoop = "": qtgRun = 0: qtgRuns = 0: qtgSeedLine = "": qtgEnding = ""
END SUB

' Whether the filters want the test that starts now, and its clock.
SUB qtStart
    qtgCounted = -1
    IF qtgFilter <> "" THEN
        IF INSTR(LCASE$(qtgName), LCASE$(qtgFilter)) = 0 THEN qtgCounted = 0
    END IF
    IF qtgTags <> "" THEN
        IF NOT qtTagsWanted% THEN qtgCounted = 0
    END IF
    IF qtgList THEN
        IF qtgCounted THEN qtPrint qtgName
        qtgCounted = 0
    END IF
    qtgSerial = qtgSerial + 1
    qtgTestClock = qtClock#
END SUB

' Whether the test has one of the wanted tags and none of the unwanted.
FUNCTION qtTagsWanted%
    DIM t AS STRING, w AS STRING, p AS LONG, asked AS LONG, found AS LONG
    t = LCASE$(qtgTags) + " "
    DO WHILE LEN(t)
        p = INSTR(qtSwap$(t, ",", " "), " ")
        w = LEFT$(t, p - 1): t = MID$(t, p + 1)
        IF LEFT$(w, 1) = "-" THEN
            IF qtHasTag%(MID$(w, 2)) THEN EXIT FUNCTION
        ELSEIF w <> "" THEN
            asked = -1
            IF qtHasTag%(w) THEN found = -1
        END IF
    LOOP
    qtTagsWanted% = (found OR NOT asked)
END FUNCTION

FUNCTION qtHasTag% (tag AS STRING)
    qtHasTag% = INSTR(" " + qtSwap$(LCASE$(qtgWords), ",", " ") + " ", " " + tag + " ") > 0
END FUNCTION

' Starts the test of a loop (kind); -1 when its body is to run.
FUNCTION qtStartLoop% (kind AS STRING, title AS STRING)
    Test title
    IF NOT qtgCounted THEN EXIT FUNCTION
    qtgLoop = kind
    qtgLoopTitle = title
    qtStartLoop% = -1
END FUNCTION

' A check outside a test gets one of its own.
SUB qtOpen
    IF qtgName <> "" THEN EXIT SUB
    qtBegin
    qtgOwn = "(before the first Test)"
    qtgName = qtgOwn
    qtStart
END SUB

SUB qtPass
    qtOpen
    qtgCheckN = qtgCheckN + 1
END SUB

' A check failed: what kind, the words of the program, why.
SUB qtFail (kind AS STRING, what AS STRING, why AS STRING)
    qtOpen
    qtgCheckN = qtgCheckN + 1
    qtAddFailure kind + " #" + qtN$(qtgCheckN), what, why
END SUB

' Adds a failure to the lines of the test.
SUB qtAddFailure (kind AS STRING, what AS STRING, why AS STRING)
    DIM head AS STRING, p AS LONG, q AS LONG
    qtgBad = qtgBad + 1
    head = kind
    IF what <> "" THEN head = head + " (" + what + ")"
    IF qtgWith <> "" THEN head = head + " with " + qtgWith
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

' Puts back and removes what the test being run changed or made: E name=value
' of the environment, D a folder, C the clock.
SUB qtCleanUp
    DIM s AS STRING, t AS DOUBLE, w AS LONG
    DO WHILE qtgUndoN > qtgUndoKeep
        s = MID$(qtgUndo(qtgUndoN), 2)
        SELECT CASE LEFT$(qtgUndo(qtgUndoN), 1)
            CASE "E": ENVIRON s
            CASE "D": qtRemoveFolder s
            CASE "C"
                IF qtgFake THEN
                    ' TIME$ takes whole seconds only: what is lost stays in qtgShift
                    t = qtClock#: t = t - INT(t / 86400) * 86400
                    w = INT(t + 0.5): IF w = 86400 THEN w = 86399
                    IF t < qtgRealAt THEN DATE$ = qtgTomorrow ELSE DATE$ = qtgToday
                    qtSetTime w
                    qtgShift = w - t: qtgFake = 0
                END IF
        END SELECT
        qtgUndoN = qtgUndoN - 1
    LOOP
END SUB

' Notes what to put back at the end of the test (outside a test: at TestDone).
SUB qtUndoLater (what AS STRING)
    qtgUndoN = qtgUndoN + 1
    IF qtgUndoN > UBOUND(qtgUndo) THEN REDIM _PRESERVE qtgUndo(1 TO qtgUndoN * 2) AS STRING
    qtgUndo(qtgUndoN) = what
    IF qtgName = "" THEN qtgUndoKeep = qtgUndoN
END SUB

' Before a test runs once more: as if it had just started.
SUB qtAgain
    qtCleanUp
    qtgSerial = qtgSerial + 1
    qtgBad = 0: qtgCheckN = 0: qtgLines = "": qtgWith = "": qtgSeedLine = ""
END SUB

SUB qtSetTime (s AS LONG)
    TIME$ = RIGHT$("0" + qtN$(s \ 3600), 2) + ":" + RIGHT$("0" + qtN$((s \ 60) MOD 60), 2) + ":" + RIGHT$("0" + qtN$(s MOD 60), 2)
END SUB

' Removes a folder that qtNewFolder made, with all that is in it. The system's
' own command does it, since that removes a link and not what it points to.
SUB qtRemoveFolder (folder AS STRING)
    DIM e AS LONG, code AS LONG
    IF INSTR(folder, "qbtest-") = 0 OR _DIREXISTS(folder) = 0 THEN EXIT SUB
    TRY
        RMDIR folder
    CATCH e
    END TRY
    IF e = 0 THEN EXIT SUB
    ENVIRON "QBTEST_RUN=" + folder
    IF INSTR(_OS$, "WIN") THEN
        code = SHELL("rmdir /s /q " + CHR$(34) + "%QBTEST_RUN%" + CHR$(34) + " 2> nul")
    ELSE
        code = SHELL("rm -rf -- " + CHR$(34) + "$QBTEST_RUN" + CHR$(34) + " 2> /dev/null")
    END IF
    ENVIRON "QBTEST_RUN="
    IF _DIREXISTS(folder) THEN Note "could not remove " + folder + " (is a file in it still open?)"
END SUB

' Seconds on the real clock, whatever TestClock says: for measuring.
FUNCTION qtClock#
    qtClock# = TIMER(.001) - qtgShift
END FUNCTION

' Seconds since start, a time of qtClock (up to a day: TIMER begins again at
' midnight).
FUNCTION qtSince# (start AS DOUBLE)
    DIM t AS DOUBLE
    t = INT((qtClock# - start) * 1000 + 0.5) / 1000
    qtSince# = t - INT(t / 86400) * 86400
END FUNCTION

' A name in TAP, where # would start a directive (# TODO, # SKIP) and \ keeps
' the character after it as it is.
FUNCTION qtTapName$ (title AS STRING)
    qtTapName$ = qtSwap$(qtSwap$(qtOneLine$(title), "\", "\\"), "#", "\#")
END FUNCTION

' text with a space for each line end: a new line would be a result of its own.
FUNCTION qtOneLine$ (text AS STRING)
    qtOneLine$ = qtSwap$(qtSwap$(qtSwap$(text, CHR$(13) + CHR$(10), " "), CHR$(13), " "), CHR$(10), " ")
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

' The first byte that differs.
FUNCTION qtFirstByte& (a AS STRING, b AS STRING)
    DIM i AS LONG, n AS LONG
    n = LEN(a): IF LEN(b) < n THEN n = LEN(b)
    ' first whole pieces: much faster in long texts
    i = 1
    DO WHILE i + 1023 <= n
        IF MID$(a, i, 1024) <> MID$(b, i, 1024) THEN EXIT DO
        i = i + 1024
    LOOP
    FOR i = i TO n
        IF ASC(a, i) <> ASC(b, i) THEN EXIT FOR
    NEXT
    qtFirstByte& = i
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

' As qtShow, but only about 300 bytes of a long text: its start, or the part
' around byte at.
FUNCTION qtShort$ (text AS STRING, OPTIONAL at AS LONG = 1)
    DIM a AS LONG, b AS LONG, s AS STRING
    IF LEN(text) <= 400 THEN qtShort$ = qtShow$(text): EXIT FUNCTION
    a = 1: IF at > 150 THEN a = at - 100
    b = a + 299
    IF a > LEN(text) THEN a = LEN(text)
    IF b > LEN(text) THEN b = LEN(text)
    ' whole characters: not from or to the middle of one
    DO WHILE a > 1 _ANDALSO (ASC(text, a) AND 192) = 128: a = a - 1: LOOP
    DO WHILE b < LEN(text) _ANDALSO (ASC(text, b + 1) AND 192) = 128: b = b + 1: LOOP
    s = qtShow$(MID$(text, a, b - a + 1))
    IF a > 1 THEN s = "..." + s
    IF b < LEN(text) THEN s = s + "..."
    IF a > 1 THEN s = s + " (bytes " + qtN$(a) + " to " + qtN$(b) + " of " + qtN$(LEN(text)) + ")" ELSE s = s + " (" + qtN$(LEN(text)) + " bytes)"
    qtShort$ = s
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

' A number without the space in front, and with 0 before the point. STR$ gives
' " 0" for what is infinite (1 / 0) or no number (0 / 0).
FUNCTION qtNum$ (n AS DOUBLE)
    DIM s AS STRING
    IF n <> n THEN qtNum$ = "not a number": EXIT FUNCTION
    IF ABS(n) > 1.7976931348623157D+308 THEN
        IF n > 0 THEN qtNum$ = "infinity" ELSE qtNum$ = "-infinity"
        EXIT FUNCTION
    END IF
    s = LTRIM$(STR$(n))
    IF LEFT$(s, 1) = "." THEN s = "0" + s
    IF LEFT$(s, 2) = "-." THEN s = "-0" + MID$(s, 2)
    qtNum$ = s
END FUNCTION

FUNCTION qtPlural$ (n AS DOUBLE, one AS STRING, many AS STRING)
    IF n = 1 THEN qtPlural$ = one ELSE qtPlural$ = many
END FUNCTION

' A number that is not below 0 with so many digits after the point, never with
' an exponent.
FUNCTION qtFixed$ (n AS DOUBLE, digits AS LONG)
    DIM s AS STRING, whole AS _INTEGER64
    IF NOT (n < 1D+12) THEN qtFixed$ = qtNum$(n): EXIT FUNCTION
    whole = INT(n * 10 ^ digits + 0.5)
    s = LTRIM$(STR$(whole))
    IF LEN(s) <= digits THEN s = STRING$(digits + 1 - LEN(s), "0") + s
    qtFixed$ = LEFT$(s, LEN(s) - digits) + "." + RIGHT$(s, digits)
END FUNCTION

FUNCTION qtSeconds$ (t AS DOUBLE)
    ' STR$(0.56) is .5600000000000001
    DIM s AS STRING
    s = qtFixed$(t, 2)
    DO WHILE RIGHT$(s, 1) = "0": s = LEFT$(s, LEN(s) - 1): LOOP
    IF RIGHT$(s, 1) = "." THEN s = LEFT$(s, LEN(s) - 1)
    qtSeconds$ = s + " s"
END FUNCTION

' text in a colour that goes with state, when results are in colour.
FUNCTION qtPaint$ (text AS STRING, state AS STRING)
    IF NOT qtgColor THEN qtPaint$ = text: EXIT FUNCTION
    SELECT CASE state
        CASE "ok": qtPaint$ = CHR$(27) + "[32m" + text + CHR$(27) + "[0m"
        CASE "FAIL": qtPaint$ = CHR$(27) + "[31m" + text + CHR$(27) + "[0m"
        CASE ELSE: qtPaint$ = CHR$(27) + "[33m" + text + CHR$(27) + "[0m"
    END SELECT
END FUNCTION

' text with new for every old.
FUNCTION qtSwap$ (text AS STRING, old AS STRING, new AS STRING)
    DIM r AS STRING, i AS LONG, j AS LONG
    j = INSTR(text, old)
    IF j = 0 THEN qtSwap$ = text: EXIT FUNCTION
    i = 1
    DO WHILE j > 0
        r = r + MID$(text, i, j - i) + new
        i = j + LEN(old)
        IF i > LEN(text) THEN EXIT DO
        j = INSTR(i, text, old)
    LOOP
    qtSwap$ = r + MID$(text, i)
END FUNCTION

' Reads a whole file; 0 when it cannot be read.
FUNCTION qtRead% (file AS STRING, text AS STRING)
    DIM f AS LONG, e AS LONG
    text = ""
    IF NOT _FILEEXISTS(file) THEN EXIT FUNCTION
    f = FREEFILE
    TRY
        OPEN file FOR BINARY ACCESS READ AS #f
        text = SPACE$(LOF(f))
        GET #f, , text
        CLOSE #f
    CATCH e
        CLOSE #f
    END TRY
    qtRead% = (e = 0)
END FUNCTION

' Makes a file that holds text; 0 when it cannot be written.
FUNCTION qtWrite% (file AS STRING, text AS STRING)
    DIM f AS LONG, e AS LONG
    IF file = "" THEN EXIT FUNCTION
    f = FREEFILE
    TRY
        OPEN file FOR OUTPUT AS #f
        PRINT #f, text;
        CLOSE #f
    CATCH e
        CLOSE #f
    END TRY
    qtWrite% = (e = 0)
END FUNCTION

'-------------------------------------------------------------------------------
' Results for other tools
'-------------------------------------------------------------------------------

' Where the result of test number r is kept. Without qbtest_report nothing wants
' the tests before the last one, and all of them take the first place.
FUNCTION qtPlace& (r AS LONG)
    IF qtgReporter THEN qtPlace& = r ELSE qtPlace& = 1
END FUNCTION

' Keeps the result of the test that ends, for the reports: 1 group, 2 name,
' 3 state, 4 reason, 5 lines, 6 number of checks.
SUB qtKeepResult (state AS STRING, why AS STRING, seconds AS DOUBLE)
    DIM r AS LONG, k AS LONG
    r = qtPlace&(qtgTests)
    IF r > qtgRMax THEN
        qtgRMax = r * 2 + 30
        REDIM _PRESERVE qtgR(1 TO qtgRMax * 6) AS STRING, qtgRTime(1 TO qtgRMax) AS DOUBLE
    END IF
    k = r * 6 - 5
    qtgR(k) = qtgGroup: qtgR(k + 1) = qtgOwn: qtgR(k + 2) = state
    qtgR(k + 3) = why: qtgR(k + 4) = qtgLines: qtgR(k + 5) = qtN$(qtgCheckN)
    qtgRTime(r) = seconds
END SUB

' Lets qbtest_report write its files; 0 when one could not be written. This
' module cannot call that one (most programs do not import it), but the timer
' of qbtest_report can.
FUNCTION qtReports%
    DIM t AS DOUBLE
    qtReports% = -1
    IF qtgReporter = 0 THEN
        IF ENVIRON$("QBTEST_REPORT") <> "" THEN qtReports% = 0: qtPrint "# QBTEST_REPORT needs '$IMPORT:'qbtest_report' in the program"
        EXIT FUNCTION
    END IF
    qtgReported = 0: qtgNoReport = -1
    t = qtClock#
    TIMER(qtgReporter) ON
    DO: _DELAY 0.001: LOOP UNTIL qtgReported <> 0 OR qtSince#(t) > 5
    TIMER(qtgReporter) OFF
    IF NOT qtgReported THEN qtPrint "# No report: timers do not run where TestDone was called"
    qtReports% = NOT qtgNoReport
END FUNCTION

' The name of test number r, with its group.
FUNCTION qtFullName$ (r AS LONG)
    DIM k AS LONG
    k = qtPlace&(r) * 6 - 5
    IF qtgR(k) = "" THEN qtFullName$ = qtgR(k + 1) ELSE qtFullName$ = qtgR(k) + " > " + qtgR(k + 1)
END FUNCTION

' The lines of test number r in TAP.
FUNCTION qtTapResult$ (r AS LONG)
    DIM s AS STRING, k AS LONG, state AS STRING
    k = qtPlace&(r) * 6 - 5
    state = qtgR(k + 2)
    s = "ok "
    IF state = "FAIL" OR state = "todo" THEN s = "not ok "
    s = s + qtN$(r) + " - " + qtTapName$(qtFullName$(r))
    IF state = "skip" THEN s = s + RTRIM$(" # SKIP " + qtOneLine$(qtgR(k + 3)))
    IF state = "todo" THEN s = s + RTRIM$(" # TODO " + qtOneLine$(qtgR(k + 3)))
    s = s + CHR$(10)
    IF qtgR(k + 4) <> "" THEN s = s + qtTapLines$(qtgR(k + 4))
    qtTapResult$ = s
END FUNCTION

' text in a workflow command of GitHub Actions, where % and line ends (and, in
' a property such as the title, : and ,) are written as %XX.
FUNCTION qtGithubText$ (text AS STRING, isProperty AS LONG)
    DIM s AS STRING
    s = qtOutdent$(text)
    s = qtSwap$(qtSwap$(qtSwap$(s, "%", "%25"), CHR$(13), "%0D"), CHR$(10), "%0A")
    IF isProperty THEN s = qtSwap$(qtSwap$(s, ":", "%3A"), ",", "%2C")
    qtGithubText$ = s
END FUNCTION

' The lines of a failure without the spaces that all of them start with, and
' without the last line end.
FUNCTION qtOutdent$ (text AS STRING)
    DIM s AS STRING
    s = qtSwap$(CHR$(10) + text, CHR$(10) + "        ", CHR$(10))
    s = MID$(s, 2)
    IF RIGHT$(s, 1) = CHR$(10) THEN s = LEFT$(s, LEN(s) - 1)
    qtOutdent$ = s
END FUNCTION
