' Tests of money.bm. Run them (in this folder):
'   qb run money_test.bas
' The program ends with exit code 1 when a test fails.
'$IMPORT:'qbtest'
$CONSOLE:ONLY

TestGroup "Baht"
Test "writes thousands with commas"
    ExpectText Baht(1234567.5), "1,234,567.50 THB"
    ExpectText Baht(999), "999.00 THB"
Test "rounds to satang"
    ExpectText Baht(0.125), "0.13 THB"
    ExpectText Baht(0.5), "0.50 THB"
Test "keeps the minus sign"
    ExpectStartsWith Baht(-20), "-"
    ExpectLike Baht(-20), "-##.## THB"

TestGroup "VAT"
Test "adds seven per cent"
    ExpectNear WithVat(100), 107, 0.0001
    ExpectBetween WithVat(9.99), 10.68, 10.7

TestGroup ""
Test "a missing file is error 53"
    e = 0
    TRY
        OPEN "no such file.txt" FOR INPUT AS #1
    CATCH e
    END TRY
    ExpectError e, 53

TestDone
'$INCLUDE:'money.bm'
