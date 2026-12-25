' Tables of cases, TestWith, and tags with TestBegin.
'$IMPORT:'qbtest'
'$IMPORT:'qbtest_checks'
'$IMPORT:'qbtest_files'
'$IMPORT:'qbtest_loops'
$CONSOLE:ONLY
TestTiming 0
TestTable "a | b | sum"
TestRow " 2 | 3 |  5"
TestRow "-1 | 1 | 0"
TestRow "1e2 | .5 | 100"
DO WHILE TestNext("adds {a} and {b}")
    ExpectEqual TestCellNumber("a") + TestCellNumber("b"), TestCellNumber("sum")
LOOP
Test "all in one test"
DO WHILE TestNext
    ExpectEqual TestCellNumber("a") + TestCellNumber("b"), TestCellNumber("sum"), "sum"
LOOP
ExpectEqual 1, 2, "after the loop"

TestTable "text | size"
TestRow "ก\|ข | 3"
TestRow CHR$(34) + " x " + CHR$(34) + " | 3"
TestRow "C:\temp | 7"
TestRow " | 0"
DO WHILE TestNext("the size of [{text}]")
    ExpectEqual Letters(TestCell("text")), TestCellNumber("size")
LOOP

Test "mistakes in a table"
    x$ = TestCell("a")
    TestRow "1 | 2 | 3"
    TestTable "n"
    DO WHILE TestNext: Fail "there is no row": LOOP
    TestRow "one"
    DO WHILE TestNext
        x$ = TestCell("m")
        x = TestCellNumber("n")
    LOOP
Test "a table in a file"
    TestTableFile TestFile("t.txt", "n | twice" + CHR$(13) + CHR$(10) + "2 | 4" + CHR$(13) + CHR$(10) + CHR$(10) + "ก | 7")
    DO WHILE TestNext
        ExpectNotEmpty TestCell("twice")
        ExpectNotText TestCell("n"), "ก"
    LOOP
    TestTableFile "nowhere.txt"

Test "TestWith"
    FOR i = 1 TO 3
        TestWith "i =" + STR$(i)
        ExpectNotEqual i, 2, "the round"
    NEXT
Test "it ends with the test": ExpectEqual 1, 2

TestGroup ""
TestTags "net db -slow"
IF TestBegin("no tags") THEN PRINT "not run"
IF TestBegin("a database", "DB") THEN PRINT "run 1": ExpectEqual 1, 1
IF TestBegin("a slow database", "db slow") THEN PRINT "not run"
Test "slower", "netslow": ExpectEqual 1, 2
TestGroup "Network", "net"
Test "one": ExpectEqual 1, 1
TestTable "n": TestRow "1": TestRow "2"
DO WHILE TestNext("row {n}"): ExpectEqual 1, 1: LOOP
Test "two", "slow": ExpectEqual 1, 2
TestGroup ""
TestTags "-slow"
Test "no tags": ExpectEqual 1, 1
Test "slow", "slow": ExpectEqual 1, 2
TestFilter "tags"
Test "a name without the word": ExpectEqual 1, 2
Test "tags but slow", "a,slow": ExpectEqual 1, 2
TestDone

FUNCTION Letters& (text AS STRING)
    DIM i AS LONG, n AS LONG
    FOR i = 1 TO LEN(text)
        IF (ASC(text, i) AND 192) <> 128 THEN n = n + 1
    NEXT
    Letters& = n
END FUNCTION
