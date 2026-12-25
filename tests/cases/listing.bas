' QBTEST_LIST prints the names, runs no loop and no TestBegin, and ends with 0.
' The other settings from the environment are read at the first statement.
'$IMPORT:'qbtest'
'$IMPORT:'qbtest_loops'
'$IMPORT:'qbtest_random'
$CONSOLE:ONLY
ENVIRON "QBTEST_LIST=1": ENVIRON "QBTEST_TAGS=-slow": ENVIRON "QBTEST_REPORT=never.json"
TestGroup "Cart"
Test "adds": ExpectEqual 1, 2
IF TestBegin("removes") THEN PRINT "not run"
Test "loads", "slow"
TestGroup ""
DO WHILE TestForAll("any data"): PRINT "not run": LOOP
DO WHILE TestRetry("again"): PRINT "not run": LOOP
DO WHILE TestBench("fast"): PRINT "not run": LOOP
TestTable "n": TestRow "1": TestRow "2"
DO WHILE TestNext("row {n}"): PRINT "not run": LOOP
PRINT "failed:"; TestsFailed; _FILEEXISTS("never.json")
TestDone
