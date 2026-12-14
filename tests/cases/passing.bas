' Every check passes: the summary and exit code 0.
'$IMPORT:'qbtest'
$CONSOLE:ONLY
TestTiming 0
Test "numbers"
    ExpectEqual 2 + 3, 5
    ExpectNotEqual 2 + 2, 5
    ExpectNear 1 / 3, 0.3333, 0.001
    ExpectBetween 5, 1, 10
    Expect 3 > 2
    ExpectFalse 3 < 2
Test "texts"
    ExpectText "abc" + "def", "abcdef"
    ExpectNotText "a", "b"
    ExpectContains "hello world", "lo wo"
    ExpectStartsWith "hello", "he"
    ExpectEndsWith "hello", "llo"
    ExpectLike "INV-2026-0042", "INV-####-*"
    ExpectLike "cat", "c?t"
    ExpectText "ไทย", "ไทย"
TestGroup "files"
Test "a file and its text"
    OPEN "qbtest_pass.txt" FOR OUTPUT AS #1: PRINT #1, "one";: CLOSE #1
    ExpectFile "qbtest_pass.txt"
    ExpectFileText "qbtest_pass.txt", "one"
    KILL "qbtest_pass.txt"
Test "errors"
    TRY
        ERROR 6
    CATCH e
    END TRY
    ExpectError e, 6
    Note "a note under the test"
TestGroup ""
Test "skipped"
    Skip "not on this computer"
    ExpectEqual 1, 2
Test "empty"
PRINT "failed so far:"; TestsFailed
TestDone
