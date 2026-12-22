' TestsFailed does not count checks of tests that are skipped or filtered out.
'$IMPORT:'qbtest'
$CONSOLE:ONLY
TestTiming 0
TestFilter "cart"
Test "cart": ExpectEqual 1, 1
Test "login": ExpectEqual 1, 2
PRINT "in a test left out:"; TestsFailed
Test "cart later": Skip "not ready": ExpectEqual 1, 2
PRINT "in a skipped test:"; TestsFailed
TestDone -1
PRINT "after TestDone:"; TestsFailed
Test "cart fails": ExpectEqual 1, 2
PRINT "in a test that fails:"; TestsFailed
TestDone
