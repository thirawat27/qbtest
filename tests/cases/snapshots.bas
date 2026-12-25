' ExpectSnapshot: made at the first run, compared after it, written again with
' QBTEST_UPDATE, and never made in CI.
'$IMPORT:'qbtest'
'$IMPORT:'qbtest_files'
'$IMPORT:'qbtest_mock'
$CONSOLE:ONLY
TestTiming 0
folder$ = TestFolder$
CHDIR folder$
ENVIRON "CI=": ENVIRON "QBTEST_UPDATE="
e$ = CHR$(10)
Test "the first run"
    ExpectSnapshot "bill", "tea 10" + e$ + "ชา 20" + e$
    ExpectFileText "snapshots/bill.txt", "tea 10" + e$ + "ชา 20" + e$
Test "the same"
    ExpectSnapshot "bill", "tea 10" + e$ + "ชา 20" + e$
    ExpectSnapshot "bill", "tea 10" + CHR$(13) + e$ + "ชา 20" + e$
Test "a difference"
    ExpectSnapshot "bill", "tea 10" + e$ + "ชา 25" + e$, "the bill"
TestGroup ""
TestEnv "CI", "true"
Test "a new one in CI"
    ExpectSnapshot "new", "x"
    ExpectNoFile "snapshots/new.txt"
Test "names"
    ExpectSnapshot "../x", "x"
    ExpectSnapshot "", "x"
    ExpectSnapshot "a:b", "x"
TestGroup ""
TestEnv "QBTEST_UPDATE", "1"
Test "updated"
    ExpectSnapshot "bill", "new"
    ExpectFileText "snapshots/bill.txt", "new"
Test "skipped tests write nothing"
    Skip "later"
    ExpectSnapshot "bill", "newer"
TestFilter "wanted"
Test "left out tests write nothing"
    ExpectSnapshot "bill", "newer"
Test "wanted"
    ExpectFileText "snapshots/bill.txt", "new"
    TestSnapshots "no/such/folder"
    ExpectSnapshot "bill", "x"
TestGroup ""
CHDIR _STARTDIR$
TestDone
