' qbtest with other packages: siamtext, clockwork and codemark. TestClock is the
' clock that they see too, and it goes back after each test.
' Needs: qbit install siamtext clockwork codemark
'$IMPORT:'siamtext'
'$IMPORT:'clockwork'
'$IMPORT:'codemark'
'$IMPORT:'qbtest'
'$IMPORT:'qbtest_checks'
'$IMPORT:'qbtest_files'
'$IMPORT:'qbtest_image'
'$IMPORT:'qbtest_loops'
'$IMPORT:'qbtest_mock'
'$IMPORT:'qbtest_random'
$CONSOLE:ONLY
TestTiming 0
TestTable "date | style | text"
TestRow "2028-02-29 | long | 29 กุมภาพันธ์ 2571"
TestRow "2026-12-14 | short | 14 ธ.ค. 69"
TestRow "2027-02-29 | long | "
DO WHILE TestNext("siamtext: {date} as {style}")
    ExpectText ThaiDate$(TestCell("date"), TestCell("style")), TestCell("text")
LOOP
Test "siamtext: today is the day of TestClock"
    TestClock "2028-02-29"
    ExpectText TodayIso$, "2028-02-29"
    ExpectText ThaiToday$, "29 กุมภาพันธ์ 2571"

Test "clockwork: a job of tomorrow"
    TestClock "2028-02-29 23:59:50"
    Job "report", "daily 09:00"
    ExpectText NextRun$("report"), "2028-03-01 09:00:00"
    TestClock "2028-03-01 09:00:00"
    ExpectNotEqual ClockPoll, 0
    Expect Due("report")
    ExpectText NextRun$("report"), "2028-03-02 09:00:00"
    JobRemove "report"
Test "clockwork: a rule that is wrong"
    ExpectFalse JobRuleValid("daily 25:00")
    ExpectNotEmpty JobRuleError$

DO WHILE TestForAll("codemark: a check digit makes an EAN valid", 50)
    d$ = AnyText$(12, "0123456789")
    d$ = d$ + STRING$(12 - LEN(d$), "0")
    ExpectNotEqual EanValid(d$ + LTRIM$(STR$(EanCheckDigit(d$)))), 0
LOOP
Test "codemark: the PNG and SVG of a PromptPay code"
    p$ = PromptPayPayload$("081-234-5678", 100)
    ExpectStartsWith p$, "000201"
    file$ = TestFile$("pay.png", QrPng$(p$, 2))
    DIM image AS LONG
    image = _LOADIMAGE(file$, 32)
    ExpectImage image, image
    ExpectPixel image, 0, 0, _RGB32(255, 255, 255)
    ExpectPixel image, 8, 8, _RGB32(0, 0, 0) ' the corner, after a border of 4
    ExpectContains QrSvg$(p$), "<svg"
    IF image < -1 THEN _FREEIMAGE image
TestDone
