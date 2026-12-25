' TestTodo, TestRetry, TestLimit, TestBench and TestCount.
'$IMPORT:'qbtest'
'$IMPORT:'qbtest_checks'
'$IMPORT:'qbtest_files'
'$IMPORT:'qbtest_loops'
'$IMPORT:'qbtest_mock'
$CONSOLE:ONLY
TestTiming 0
Test "a known bug": TestTodo "issue 12": ExpectEqual 1, 2
PRINT "a todo counts as failed:"; TestsFailed
Test "to be written": TestTodo ""
Test "repaired": TestTodo "issue 7": ExpectEqual 1, 1
Test "skipped and todo": TestTodo "x": Skip "y"

DO WHILE TestRetry("passes at once")
    a = a + 1: ExpectEqual a, 1
LOOP
DO WHILE TestRetry("passes on the third try", 5, .01)
    b = b + 1: ExpectEqual b, 3: Note "try" + STR$(b)
    TestCall "ping": ExpectCalled "ping", 1
    ExpectNoFile TestFolder$ + "/x": x$ = TestFile$("x")
LOOP
DO WHILE TestRetry("never passes", 2)
    c = c + 1: ExpectEqual c, 9
LOOP
DO WHILE TestRetry("one try", 1): d = d + 1: ExpectEqual d, 9: LOOP
DO WHILE TestRetry("skipped"): Skip "no network": ExpectEqual 1, 2: LOOP
PRINT "tries:"; a; b; c; d

Test "too slow": TestLimit .05: _DELAY .12: ExpectEqual 1, 1
Test "no limit any more": _DELAY .06: ExpectEqual 1, 1

DO WHILE TestBench("measured", .05)
    runs = runs + 1
    ExpectEqual 1, 1
LOOP
Expect runs > 100, "many runs"
ExpectGreater TestBenchTime, 0
ExpectBetween TestBenchTime("median"), TestBenchTime("min"), TestBenchTime("max")
ExpectBetween TestBenchTime("mean"), TestBenchTime("min"), TestBenchTime("max")
Expect TestBenchTime("sd") >= 0
DO WHILE TestBench("a wait of 25 ms", .01): _DELAY .025: LOOP
ExpectBetween TestBenchTime, .02, .2
DO WHILE TestBench("a check in it fails"): bad = bad + 1: ExpectEqual bad, 0: LOOP
ExpectEqual bad, 1
ExpectEqual TestBenchTime, 0
x# = TestBenchTime("best")
Test "counts"
    ExpectEqual TestCount("tests"), TestCount("passed") + TestCount("failed") + TestCount("skipped") + TestCount("todo")
    ExpectEqual TestCount("todo"), 2
    ExpectEqual TestCount("skipped"), 2
    ExpectEqual TestCount("left out"), 0
    n = TestCount("nothing")
TestDone
