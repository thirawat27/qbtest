' Checks that fail: what is printed for each, and exit code 1.
'$IMPORT:'qbtest'
$CONSOLE:ONLY
TestTiming 0
ExpectEqual 1, 2, "before any test"
Test "passes"
    ExpectEqual 1, 1
Test "numbers"
    ExpectEqual 2 + 2, 5, "two and two"
    ExpectNear 0.1 + 0.2, 0.4
    ExpectBetween 11, 1, 10
    ExpectNotEqual 3, 3
    Expect 0
    ExpectFalse -1, "flag"
Test "texts"
    ExpectText "Hello, Ann" + CHR$(10), "Hello, Ann!"
    ExpectContains "abc", "x"
    ExpectStartsWith "abc", "b"
    ExpectEndsWith "abc", "b"
    ExpectLike "INV-20x6", "INV-####"
    ExpectNotText "same", "same"
Test "files and errors"
    ExpectFile "no such file"
    ExpectFileText "no such file", ""
    ExpectError 0, 53
    ExpectError 6, 53
    Fail "by hand"
PRINT "failed so far:"; TestsFailed
TestDone
PRINT "not reached"
