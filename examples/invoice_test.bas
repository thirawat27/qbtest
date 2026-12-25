' Tests of an invoice that other packages help to make: the date and the amount
' in words from siamtext, the QR code to pay with from codemark, and the
' reminder from clockwork.
'   qbit install qbtest siamtext codemark clockwork
'   qb run invoice_test.bas
'$IMPORT:'qbtest'
'$IMPORT:'qbtest_checks'
'$IMPORT:'qbtest_files'
'$IMPORT:'qbtest_image'
'$IMPORT:'qbtest_mock'
'$IMPORT:'qbtest_random'
'$IMPORT:'siamtext_numbers'
'$IMPORT:'codemark'
'$IMPORT:'clockwork'
$CONSOLE:ONLY

Test "the text of the invoice"
    TestClock "2028-02-29 10:00:00" ' "today" for all of these packages
    ExpectLines Invoice$("Ann Lee", 1250.5), "Invoice for Ann Lee" + CHR$(10) + "Date: 2028-02-29" + CHR$(10) + "Total: One Thousand Two Hundred Fifty Baht and Fifty Satang"

Test "the QR code is a picture that opens"
    file$ = TestFile$("pay.png", PayCode$("081-234-5678", 1250.5))
    DIM image AS LONG
    image = _LOADIMAGE(file$, 32)
    ExpectLess image, -1, "the handle"
    ExpectPixel image, 0, 0, _RGB32(255, 255, 255)
    IF image < -1 THEN _FREEIMAGE image

DO WHILE TestForAll("every amount can be paid")
    baht# = AnyInteger(1, 999999)
    ExpectNotEmpty PayCode$("081-234-5678", baht#)
LOOP
Test "no code for a number that is not a phone"
    ExpectEmpty PayCode$("12", 100)

Test "the reminder comes on the next working day"
    TestClock "2028-03-03 17:00:00" ' a Friday
    Remind
    ExpectText NextRun$("remind"), "2028-03-06 09:00:00"

TestDone

' ---- the code to test ----

FUNCTION Invoice$ (customer AS STRING, amount AS DOUBLE)
    Invoice$ = "Invoice for " + customer + CHR$(10) + "Date: " + TodayIso$ + CHR$(10) + "Total: " + BahtTextEnglish$(amount)
END FUNCTION

' The PNG of a PromptPay code; "" when phone is not a phone number.
FUNCTION PayCode$ (phone AS STRING, amount AS DOUBLE)
    DIM payload AS STRING
    payload = PromptPayPayload$(phone, amount)
    IF payload <> "" THEN PayCode$ = QrPng$(payload, 4)
END FUNCTION

SUB Remind
    Job "remind", "mon-fri 09:00"
END SUB
