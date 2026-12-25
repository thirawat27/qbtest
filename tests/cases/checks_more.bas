' The checks for numbers and texts that were added later: passing, failing,
' at the edge, and with Thai text.
'$IMPORT:'qbtest'
'$IMPORT:'qbtest_checks'
$CONSOLE:ONLY
TestTiming 0
n$ = CHR$(10)
Test "numbers pass"
    ExpectGreater 2, 1
    ExpectLess -1, 0
    ExpectPercent 95, 100, 5
    ExpectPercent -105, -100, 5
    ExpectPercent 0, 0, 0
Test "texts pass"
    ExpectOneOf "green", "red|green|blue"
    ExpectOneOf "", "a||b"
    ExpectOneOf "ข", "ก|ข"
    ExpectEmpty ""
    ExpectNotEmpty " "
    ExpectNotContains "abc", "d"
    ExpectNotContains "", "d"
    ExpectCount "banana", "an", 2
    ExpectCount "aaaa", "aa", 2
    ExpectCount "abc", "", 0
    ExpectTextLoose "Hello   World " + n$, " hello" + CHR$(9) + "world"
    ExpectTextLoose "Hello", "HELLO", "case"
    ExpectTextLoose "a  b", "a b", "space"
    ExpectTextLoose "ก  ข", " ก ข"
    ExpectTextLoose "", " ", "space"
Test "numbers fail"
    ExpectGreater 1, 1, "same"
    ExpectLess 2, 1
    ExpectPercent 106, 100, 5
    ExpectPercent 1, 0, 50, "of nothing"
Test "texts fail"
    ExpectOneOf "re", "red|green", "colour"
    ExpectOneOf "red|green", "red|green|blue"
    ExpectEmpty "ก" + n$
    ExpectNotEmpty ""
    ExpectNotContains "abc", "bc"
    ExpectNotContains "abc", ""
    ExpectCount "banana", "a", 2, "letters"
    ExpectCount "banana", "x", 1
    ExpectTextLoose "Hello  World", "hello there"
    ExpectTextLoose "Hello", "hello", "space"
    ExpectTextLoose "a", "a", "colour"
TestDone
