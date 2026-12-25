' The module qbtest_regex: ExpectMatch and ExpectNoMatch.
'$IMPORT:'qbtest_regex'
$CONSOLE:ONLY
TestTiming 0
Test "matches"
    ExpectMatch "2026-12-25", "^\d{4}-\d\d-\d\d$"
    ExpectMatch "ข้าว 25 บาท", "\d+ บาท"
    ExpectMatch "", "^$"
    ExpectNoMatch "abc", "\d"
    ExpectNoMatch "", "x"
Test "fails"
    ExpectMatch "25/12/2026", "^\d{4}", "year first"
    ExpectNoMatch "abc 12", "\d+", "digits"
    ExpectNoMatch "abc", "x*"
    TestWith "a bad pattern"
    ExpectMatch "a", "("
    ExpectNoMatch "a", "("
Test "after a bad pattern"
    ExpectMatch "a", "a"
TestDone
