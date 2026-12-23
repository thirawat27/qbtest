' Notes and checks outside a test, a test without a name, a skip without a
' reason, numbers that look the same, and names that TAP would read wrongly.
'$IMPORT:'qbtest'
$CONSOLE:ONLY
TestTiming 0
Note "a note before the tests"
Test "": ExpectEqual 1, 1
Test "no reason": Skip "": ExpectEqual 1, 2
PRINT "in a skipped test:"; TestsFailed
TestGroup "Sums"
Note "a note under the heading"
Test "nearly": ExpectEqual .1# + .2#, .3#
TestGroup ""
TestDone -1

TestFilter "cart"
ExpectEqual 1, 2, "outside a test that the filter wants"
TestDone -1
TestFilter ""
TestFormat "tap"
Note "a note in TAP"
Test "C:\# TODO": ExpectEqual 1, 2
Test "two" + CHR$(13) + CHR$(10) + "lines": ExpectEqual 1, 1
Test "skip": Skip "not" + CHR$(10) + "ok 9"
Test "skip again": Skip ""
TestDone -1
SYSTEM
