' TestClock, TestEnv, TestCall and TestRun: what they change is put back.
'$IMPORT:'qbtest'
'$IMPORT:'qbtest_checks'
'$IMPORT:'qbtest_files'
'$IMPORT:'qbtest_mock'
$CONSOLE:ONLY
TestTiming 0
real$ = DATE$: ENVIRON "QBTEST_X=before": start# = TIMER(.001)
Test "a clock"
    TestClock "2028-02-29 23:59:58"
    ExpectText DATE$ + " " + TIME$, "02-29-2028 23:59:58"
    TestClockAdd 3
    ExpectText DATE$ + " " + TIME$, "03-01-2028 00:00:01"
    TestClockAdd -86400
    ExpectText DATE$ + " " + TIME$, "02-29-2028 00:00:01"
    TestClock "1999-12-31"
    ExpectText DATE$ + " " + TIME$, "12-31-1999 00:00:00"
    TestClock "2099-12-31 08:30": ExpectText TIME$, "08:30:00"
    ExpectText DATE$, "12-31-2099"
Test "the real clock is back"
    ExpectText DATE$, real$
    ExpectBetween TIMER(.001) - start#, -1, 20 ' half a second off at most
Test "times that are none"
    TestClock "2027-02-29": TestClock "2027-13-01": TestClock "2027-01-01 24:00:00"
    TestClock "yesterday": TestClock "1970-01-01": TestClock ""
    TestClockAdd 1D+15
    ExpectText DATE$, real$
Test "the environment"
    TestEnv "QBTEST_X", "ใน test": TestEnv "QBTEST_X", "twice"
    ExpectText ENVIRON$("QBTEST_X"), "twice"
    TestEnv "", "x": TestEnv "A=B", "x"
Test "it is back": ExpectText ENVIRON$("QBTEST_X"), "before"

Test "calls"
    SendMail "ann@example.com", "สวัสดี"
    SendMail "bob@example.com", "bye"
    ExpectCalled "SendMail"
    ExpectCalled "SendMail", 2
    ExpectCalled "SendFax", 0
    ExpectCalledWith "SendMail", "bob@example.com, bye"
    ExpectEqual TestCalls("SendMail"), 2
    ExpectText TestCallArgs("SendMail", 1), "ann@example.com, สวัสดี"
    ExpectEmpty TestCallArgs("SendMail", 3)
Test "calls that were not made"
    ExpectCalled "SendMail"
    SendMail "a", "b"
    ExpectCalled "SendMail", 0, "no mail"
    ExpectCalledWith "SendMail", "a, c"
    ExpectCalledWith "SendFax", "a"

Test "programs"
    ' (sort of macOS orders Thai by its locale, so there it is told to go by the bytes)
    IF INSTR(_OS$, "WIN") THEN also$ = " & ": sort$ = "sort" ELSE also$ = "; ": sort$ = "LC_ALL=C sort"
    TestRun "echo one" + also$ + "echo two 1>&2" + also$ + "exit 3"
    ExpectContains TestRunOutput, "one"
    ExpectNotContains TestRunOutput, "two"
    ExpectContains TestRunErrors, "two"
    ExpectEqual TestRunCode, 3
    ExpectBetween TestRunTime, 0, 20
    TestRun sort$, "ข" + CHR$(10) + "ก" + CHR$(10)
    ExpectLines TestRunOutput, "ก" + CHR$(10) + "ข" + CHR$(10)
    ExpectEqual TestRunCode, 0
    TestRun sort$ ' nothing typed: it ends at once
    ExpectEmpty TestRunOutput
    TestRun "no-such-program-here"
    ExpectNotEqual TestRunCode, 0
    ExpectNotEmpty TestRunErrors

TestGroup ""
TestClock "2030-01-01": TestEnv "QBTEST_X", "all"
Test "outside a test": ExpectText DATE$, "01-01-2030": ExpectText ENVIRON$("QBTEST_X"), "all"
Test "for all of them": ExpectText DATE$, "01-01-2030": ExpectText ENVIRON$("QBTEST_X"), "all"
TestDone -1
PRINT "back again:"; DATE$ = real$; " "; ENVIRON$("QBTEST_X")

SUB SendMail (who AS STRING, text AS STRING)
    TestCall "SendMail", who + ", " + text
END SUB
