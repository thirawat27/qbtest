' Large texts, files and pictures: fast, and failures that stay short.
'$IMPORT:'qbtest_all'
$CONSOLE:ONLY
DIM a AS STRING, b AS STRING, i AS LONG, d AS DOUBLE, e AS DOUBLE, q AS STRING, home AS STRING, f AS STRING
DIM g AS LONG, w AS LONG, s AS LONG
TestTiming 0
q = CHR$(34)
a = STRING$(300000, "a") + "x" + STRING$(300000, "b")
b = STRING$(300000, "a") + "y" + STRING$(300000, "b")

Test "a long text in an array"
REDIM t(1 TO 2) AS STRING
t(1) = "first": t(2) = a
ExpectTexts t(), "first|" + b
ExpectTexts t(), "first"
ExpectTextsSorted t(), "up"
ExpectTextsSorted t(), "down"
Test "long lines"
ExpectLines "one" + CHR$(10) + a + CHR$(10) + "three", "one" + CHR$(10) + b + CHR$(10) + "three"
Test "a long part"
ExpectContains "short", a
ExpectStartsWith "short", a
ExpectOneOf "c", a
Test "a long value in JSON"
ExpectJson "{" + q + "v" + q + ": " + q + a + q + "}", "{" + q + "v" + q + ": " + q + b + q + "}"
ExpectJsonAt "{" + q + "v" + q + ": " + q + a + q + "}", "v", a
Test "calls with long arguments"
TestCall "Send", a
ExpectCalledWith "Send", b
Test "two files that differ after a piece"
home = _CWD$ ' short names, the same at every run
f = TestFile$("a", a): f = TestFile$("b", b): f = TestFile$("one", "1"): f = TestFile$("none", "")
CHDIR TestFolder$
ExpectSameFile "a", "b"
ExpectSameFile "a", "a"
ExpectSameFile "one", "none"
CHDIR home

Test "many lines that differ here and there"
a = "": b = ""
FOR i = 1 TO 1500
    a = a + "line" + STR$(i) + CHR$(10)
    IF i MOD 500 = 0 THEN b = b + "other" + CHR$(10) ELSE b = b + "line" + STR$(i) + CHR$(13) + CHR$(10)
NEXT
ExpectLines a, b
Test "much JSON in another order"
a = "[": b = "["
FOR i = 1 TO 2000
    IF i > 1 THEN a = a + ",": b = b + ", "
    a = a + "{" + q + "id" + q + ":" + STR$(i) + "," + q + "ok" + q + ":true}"
    b = b + "{" + q + "ok" + q + ": true, " + q + "id" + q + ": " + LTRIM$(STR$(i)) + ".0}"
NEXT
ExpectJson a + "]", b + "]"
ExpectJsonAt a + "]", "[1999].id", "2000"
ExpectJsonAt "{}", "a" + CHR$(10) + "b", "1"

Test "large pictures"
g = _NEWIMAGE(1920, 1080, 32): w = _NEWIMAGE(1920, 1080, 32)
_DEST w: LINE (1000, 700)-(1009, 709), _RGB32(1, 2, 3), BF: _DEST _CONSOLE
CHDIR TestFolder$
ExpectImage g, w, 0, "diff.png"
s = _LOADIMAGE("diff.png", 32)
CHDIR home
ExpectEqual _WIDTH(s), 1920
ExpectPixel s, 1009, 709, _RGB32(255, 0, 0)
ExpectPixel s, 1010, 709, _RGB32(191, 191, 191)
_FREEIMAGE s
s = _LOADIMAGE(TestFile$("w.png", qtPng$(w)), 32)
ExpectImage s, w
_FREEIMAGE s

Test "infinite, and no number"
d = 1D+308: d = d * 10: e = d - d
ExpectEqual d, 0
ExpectEqual -d, 0
ExpectEqual e, 0
ExpectEqual e, e
ExpectNear e, 1
ExpectPercent d, 5, 1
ExpectJson "1e999", "0"
ExpectJson "1e999", "1e999"

Test "much to put back"
FOR i = 1 TO 3000: TestEnv "QBTEST_CASE", STR$(i): NEXT
Test "it was put back"
ExpectText ENVIRON$("QBTEST_CASE"), ""
TestDone
