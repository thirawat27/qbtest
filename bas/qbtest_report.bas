'===============================================================================
' qbtest_report ('$IMPORT:'qbtest_report')
'===============================================================================
' Results of qbtest for other tools: TestReport "results.xml" (or QBTEST_REPORT)
' writes JUnit XML, JSON or TAP at TestDone; TestSlowest (or QBTEST_SLOWEST)
' lists the slowest tests.
'===============================================================================

'$IMPORT:'qbtest'

DIM SHARED qtgReport AS STRING, qtgReportSet AS LONG, qtgSlowest AS LONG
qtgReporter = _FREETIMER
ON TIMER(qtgReporter, 0.001) qtReportNow

' Writes the results to file at TestDone, for other tools: .xml is JUnit XML,
' .json is JSON, .tap is TAP. Several files are apart by ;. "" writes none.
' (QBTEST_REPORT does the same.)
SUB TestReport (file AS STRING)
    qtgReport = file: qtgReportSet = -1
END SUB

' Lists the slowest tests after the summary (as QBTEST_SLOWEST=5 does).
SUB TestSlowest (howMany AS LONG)
    qtgSlowest = howMany
END SUB

'-------------------------------------------------------------------------------
' The module's own
'-------------------------------------------------------------------------------

' What the timer calls when TestDone asks for it.
SUB qtReportNow
    IF qtgReported THEN EXIT SUB
    IF qtgSlowest = 0 THEN qtgSlowest = VAL(ENVIRON$("QBTEST_SLOWEST"))
    IF qtgSlowest > 0 AND qtgTiming <> 0 AND qtgTap = 0 THEN qtShowSlowest
    IF NOT qtgReportSet THEN qtgReport = ENVIRON$("QBTEST_REPORT")
    qtgNoReport = 0
    IF qtgReport <> "" THEN qtgNoReport = NOT qtWriteReports%
    qtgReported = -1
END SUB

' The slowest tests, slowest first.
SUB qtShowSlowest
    DIM used AS STRING, i AS LONG, k AS LONG, best AS LONG, s AS STRING
    used = SPACE$(qtgTests)
    qtPrint "": qtPrint "Slowest:"
    FOR k = 1 TO qtgSlowest
        best = 0
        FOR i = 1 TO qtgTests
            IF ASC(used, i) = 32 AND qtgR(i * 6 - 3) <> "skip" THEN
                IF best = 0 THEN best = i
                IF qtgRTime(i) > qtgRTime(best) THEN best = i
            END IF
        NEXT
        IF best = 0 THEN EXIT FOR
        ASC(used, best) = 1
        s = qtFixed$(qtgRTime(best), 3) + " s"
        IF LEN(s) < 10 THEN s = SPACE$(10 - LEN(s)) + s
        qtPrint s + "  " + qtFullName$(best)
    NEXT
END SUB

' Writes the files of TestReport; 0 when one could not be written.
FUNCTION qtWriteReports%
    DIM all AS STRING, file AS STRING, kind AS STRING, s AS STRING, why AS STRING, r AS LONG, part AS STRING
    qtWriteReports% = -1
    all = qtgReport + ";"
    DO WHILE LEN(all)
        file = _TRIM$(LEFT$(all, INSTR(all, ";") - 1)): all = MID$(all, INSTR(all, ";") + 1)
        kind = LCASE$(MID$(file, _INSTRREV(file, ".") + 1))
        why = ""
        SELECT CASE kind
            CASE "xml": s = qtJunit$
            CASE "json": s = qtJsonReport$
            CASE "tap"
                s = "TAP version 13" + CHR$(10): part = ""
                FOR r = 1 TO qtgTests
                    ' in pieces: every joint copies the whole text
                    part = part + qtTapResult$(r)
                    IF LEN(part) > 20000 OR r = qtgTests THEN s = s + part: part = ""
                NEXT
                s = s + "1.." + qtN$(qtgTests) + CHR$(10)
            CASE ELSE: why = "its name must end with .xml, .json or .tap"
        END SELECT
        IF why = "" _ANDALSO NOT qtWrite%(file, s) THEN why = "the file cannot be written"
        IF why <> "" AND file <> "" THEN
            qtWriteReports% = 0
            why = "No report in " + qtShow$(file) + ": " + why
            IF qtgTap THEN why = "# " + why
            qtPrint why
        END IF
    LOOP
END FUNCTION

' JUnit XML as CI servers read it: a testsuite for each group.
FUNCTION qtJunit$
    DIM s AS STRING, body AS STRING, r AS LONG, i AS LONG, done AS STRING, n(0 TO 3) AS LONG, t AS DOUBLE, all AS DOUBLE, group AS STRING
    done = SPACE$(qtgTests)
    FOR r = 1 TO qtgTests
        IF ASC(done, r) = 32 THEN
            n(0) = 0: n(1) = 0: n(2) = 0: n(3) = 0: t = 0: body = "": group = qtgR(r * 6 - 5)
            FOR i = r TO qtgTests
                IF qtgR(i * 6 - 5) = group THEN
                    ASC(done, i) = 1
                    n(0) = n(0) + 1: n(3) = n(3) + VAL(qtgR(i * 6)): t = t + qtgRTime(i)
                    body = body + qtFill$("    <testcase name=`~1` classname=`~7` assertions=`~5`~8>|", i, -1)
                    SELECT CASE qtgR(i * 6 - 3)
                        CASE "FAIL": n(1) = n(1) + 1: body = body + qtFill$("      <failure type=`failure` message=`~4`/>|", i, -1)
                        CASE "skip": n(2) = n(2) + 1: body = body + qtFill$("      <skipped message=`~3`/>|", i, -1)
                        CASE "todo": n(2) = n(2) + 1: body = body + qtFill$("      <skipped message=`to do: ~3`/>|", i, -1)
                        CASE ELSE: IF qtgR(i * 6 - 1) <> "" THEN body = body + qtFill$("      <system-out>~4</system-out>|", i, -1)
                    END SELECT
                    body = body + "    </testcase>" + CHR$(10)
                END IF
            NEXT
            all = all + t
            s = s + qtFill$("  <testsuite name=`~7`", r, -1) + qtXmlCounts$(n(0), n(1), n(2), n(3), t) + body + "  </testsuite>" + CHR$(10)
        END IF
    NEXT
    qtJunit$ = qtFill$("<?xml version=`1.0` encoding=`UTF-8`?>|<testsuites name=`qbtest`", 0, -1) + qtXmlCounts$(qtgTests, qtgFailed, qtgSkipped + qtgTodos, qtgChecks, all) + s + "</testsuites>" + CHR$(10)
END FUNCTION

FUNCTION qtXmlCounts$ (n AS LONG, bad AS LONG, skipped AS LONG, checks AS LONG, t AS DOUBLE)
    DIM s AS STRING
    s = " tests=`" + qtN$(n) + "` failures=`" + qtN$(bad) + "` errors=`0` skipped=`" + qtN$(skipped) + "` assertions=`" + qtN$(checks) + "`"
    IF qtgTiming THEN s = s + " time=`" + qtFixed$(t, 3) + "`"
    qtXmlCounts$ = qtFill$(s + ">|", 0, -1)
END FUNCTION

' A piece of a report: ` is a quote, | a line end, and ~ with a digit something
' of test number r: 0 to 5 what qtKeepResult kept, 6 its state in words, 7 its
' suite, 8 and 9 its time.
FUNCTION qtFill$ (piece AS STRING, r AS LONG, xml AS LONG)
    DIM t AS STRING, s AS STRING, v AS STRING, p AS LONG, k AS LONG
    t = qtSwap$(qtSwap$(piece, "`", CHR$(34)), "|", CHR$(10))
    DO
        p = INSTR(t, "~")
        IF p = 0 THEN qtFill$ = s + t: EXIT FUNCTION
        s = s + LEFT$(t, p - 1)
        k = VAL(MID$(t, p + 1, 1)): t = MID$(t, p + 2)
        IF k <= 5 THEN v = qtgR(r * 6 - 5 + k)
        SELECT CASE k
            CASE 4: v = qtOutdent$(v)
            CASE 6
                v = qtgR(r * 6 - 3)
                IF v = "ok" THEN v = "passed"
                IF v = "FAIL" THEN v = "failed"
                IF v = "skip" THEN v = "skipped"
            CASE 7: v = qtgR(r * 6 - 5): IF v = "" THEN v = "tests"
            CASE 8, 9
                v = ""
                IF qtgTiming THEN
                    IF k = 8 THEN t = " time=" + CHR$(34) + qtFixed$(qtgRTime(r), 3) + CHR$(34) + t ELSE t = ", " + CHR$(34) + "seconds" + CHR$(34) + ": " + qtFixed$(qtgRTime(r), 3) + t
                END IF
        END SELECT
        s = s + qtEscape$(v, xml)
    LOOP
END FUNCTION

' text for XML or, with xml 0, for JSON, between quotes. XML has no way to write
' most control characters: they become \xNN.
FUNCTION qtEscape$ (text AS STRING, xml AS LONG)
    DIM s AS STRING, r AS STRING, i AS LONG, a AS LONG, from AS LONG, code AS STRING
    s = qtCleanUtf8$(text)
    from = 1
    FOR i = 1 TO LEN(s)
        a = ASC(s, i)
        code = ""
        SELECT CASE a
            CASE 9, 10: IF xml THEN code = "&#" + qtN$(a) + ";" ELSE code = "\u00" + RIGHT$("0" + HEX$(a), 2)
            CASE IS < 32: IF xml THEN code = "\x" ELSE code = "\u00"
                code = code + RIGHT$("0" + HEX$(a), 2)
            CASE 34: IF xml THEN code = "&quot;" ELSE code = "\" + CHR$(34)
            CASE 38: IF xml THEN code = "&amp;"
            CASE 60: IF xml THEN code = "&lt;"
            CASE 62: IF xml THEN code = "&gt;"
            CASE 92: IF NOT xml THEN code = "\\"
        END SELECT
        IF code <> "" THEN r = r + MID$(s, from, i - from) + code: from = i + 1
    NEXT
    IF from = 1 THEN qtEscape$ = s ELSE qtEscape$ = r + MID$(s, from)
END FUNCTION

' The results as JSON.
FUNCTION qtJsonReport$
    DIM s AS STRING, r AS LONG
    s = "{|  `summary`: {`tests`: " + qtN$(qtgTests) + ", `passed`: " + qtN$(qtgPassed) + ", `failed`: " + qtN$(qtgFailed)
    s = s + ", `skipped`: " + qtN$(qtgSkipped) + ", `todo`: " + qtN$(qtgTodos) + ", `leftOut`: " + qtN$(qtgHidden) + ", `checks`: " + qtN$(qtgChecks)
    IF qtgTiming THEN s = s + ", `seconds`: " + qtFixed$(qtSince#(qtgClock), 3)
    s = qtFill$(s + "},|  `tests`: [", 0, 0)
    FOR r = 1 TO qtgTests
        IF r > 1 THEN s = s + ","
        s = s + qtFill$("|    {`name`: `~1`, `group`: `~0`, `status`: `~6`, `reason`: `~3`, `checks`: ~5~9, `output`: `~4`}", r, 0)
    NEXT
    qtJsonReport$ = s + qtFill$("|  ]|}|", 0, 0)
END FUNCTION

' text with the replacement character for bytes that are not UTF-8 (and for
' the characters U+FFFE and U+FFFF, which XML does not have).
FUNCTION qtCleanUtf8$ (text AS STRING)
    DIM r AS STRING, i AS LONG, n AS LONG, a AS LONG, b AS LONG, good AS LONG, from AS LONG
    i = 1: from = 1
    DO WHILE i <= LEN(text)
        a = ASC(text, i)
        n = 1
        IF a >= 128 THEN
            n = qtCharLen(text, i)
            good = (n > 1 AND a >= &HC2 AND a <= &HF4)
            IF good THEN
                b = ASC(text, i + 1)
                IF (a = &HE0 AND b < &HA0) OR (a = &HED AND b > &H9F) OR (a = &HF0 AND b < &H90) OR (a = &HF4 AND b > &H8F) THEN good = 0
                IF a = &HEF AND b = &HBF THEN good = (ASC(text, i + 2) < &HBE)
            END IF
            IF NOT good THEN
                r = r + MID$(text, from, i - from) + CHR$(239) + CHR$(191) + CHR$(189)
                n = 1: from = i + 1
            END IF
        END IF
        i = i + n
    LOOP
    qtCleanUtf8$ = r + MID$(text, from)
END FUNCTION
