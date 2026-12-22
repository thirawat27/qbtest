' Checks before the first Test that pass, conditions that LONG cannot hold,
' the patterns of ExpectLike, TestsFailed with skipped and filtered tests,
' and # in a TAP name.
'$IMPORT:'qbtest'
$CONSOLE:ONLY
TestTiming 0
ExpectEqual 1, 1
Expect 0.4
Test "conditions"
    Expect 4294967296&&
    Expect 0.001
Test "patterns"
    ExpectLike "ก", "?"
    ExpectLike "ไทย 2569", "??? ####"
    ExpectLike "ไทย", "*?ย"
    ExpectLike "", ""
    ExpectLike "", "**"
    ExpectLike "abcabd", "*ab?"
    ExpectLike "a*b", "a*b"
    ExpectLike STRING$(5000, "a") + "b", "*a*a*a*a*a*a*a*a*b"
    ExpectLike CHR$(200) + "x", "?x"
Test "patterns that do not fit"
    ExpectLike "ก", "??"
    ExpectLike "", "?"
    ExpectLike "abc", "ab"
    ExpectLike "ab", "abc"
    ExpectLike STRING$(60, "a"), "*a*a*a*a*a*a*a*a*b"
TestDone -1
PRINT "failed:"; TestsFailed

what$ = ""
OPEN "qbtest_edge.txt" FOR OUTPUT AS #1: PRINT #1, "one";: CLOSE #1
Test "a file": ExpectFileText "qbtest_edge.txt", "one", what$
KILL "qbtest_edge.txt"
PRINT "the variable of the program: ["; what$; "]"
TestFormat "tap"
Test "issue #12 # TODO": ExpectEqual 1, 1
Test "skip #3": Skip "later"
TestDone -1
SYSTEM
