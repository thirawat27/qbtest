' What else qbtest can do: tables of cases, random data, calls that are
' written down, a clock of its own, files that go away, and measuring speed.
' Run it (in this folder):
'   qb run tour_test.bas
' Try also, with these in the environment:
'   QBTEST_TAGS=-slow, QBTEST_REPORT=results.xml, QBTEST_COLOR=1
'$IMPORT:'qbtest'
'$IMPORT:'qbtest_checks'
'$IMPORT:'qbtest_files'
'$IMPORT:'qbtest_json'
'$IMPORT:'qbtest_loops'
'$IMPORT:'qbtest_mock'
'$IMPORT:'qbtest_random'
$CONSOLE:ONLY

TestGroup "Shipping"
TestTable "country | grams | baht"
TestRow "  TH    |   500 |   40"
TestRow "  TH    |  1500 |   60"
TestRow "  JP    |   500 |  400"
DO WHILE TestNext("{grams} g to {country}")
    ExpectEqual Shipping(TestCell("country"), TestCellNumber("grams")), TestCellNumber("baht")
LOOP

DO WHILE TestForAll("a heavier parcel never costs less")
    g& = AnyInteger(1, 20000)
    more& = AnyInteger(0, 5000)
    ExpectBetween Shipping("TH", g&), 40, Shipping("TH", g& + more&)
LOOP

TestGroup "Orders"
Test "an order is written down and the customer is told"
    file$ = TestFile$("orders.txt") ' in a folder that is removed after the test
    TestClock "2028-02-29 23:59:00" ' only for this test
    Order file$, "ann@example.com", 3
    ExpectLines ReadAll$(file$), "02-29-2028 ann@example.com 3" + CHR$(10)
    ExpectCalled "SendMail", 1
    ExpectCalledWith "SendMail", "ann@example.com: 3 on the way"
Test "an order as JSON"
    q$ = CHR$(34) ' the order of the names does not count
    ExpectJson OrderJson$("Ann", 3), "{" + q$ + "count" + q$ + ": 3, " + q$ + "name" + q$ + ": " + q$ + "Ann" + q$ + "}"
Test "refunds": TestTodo "not written yet"

TestGroup ""
IF TestBegin("a big list is sorted", "slow") THEN
    DIM n(1 TO 20000) AS LONG, m AS _MEM
    FOR i = 1 TO 20000: n(i) = (i * 7919#) MOD 20011: NEXT
    SortNumbers n()
    m = _MEM(n())
    ExpectSorted m, "strictly up"
END IF

DO WHILE TestBench("the price of a parcel", .2)
    p = Shipping("JP", 1234)
LOOP
ExpectLess TestBenchTime, .001, "seconds"

TestDone

' ---- the code to test ----

FUNCTION Shipping (country AS STRING, grams AS LONG)
    IF country = "TH" THEN Shipping = 40 + 20 * ((grams - 1) \ 1000) ELSE Shipping = 400 * ((grams + 999) \ 1000)
END FUNCTION

SUB Order (file AS STRING, mail AS STRING, count AS LONG)
    OPEN file FOR APPEND AS #1
    PRINT #1, DATE$ + " " + mail + STR$(count)
    CLOSE #1
    SendMail mail, LTRIM$(STR$(count)) + " on the way"
END SUB

' Stands in for the SUB that really sends mail.
SUB SendMail (mail AS STRING, text AS STRING)
    TestCall "SendMail", mail + ": " + text
END SUB

FUNCTION OrderJson$ (who AS STRING, count AS LONG)
    DIM q AS STRING
    q = CHR$(34)
    OrderJson$ = "{" + q + "name" + q + ":" + q + who + q + "," + q + "count" + q + ":" + LTRIM$(STR$(count)) + "}"
END FUNCTION

FUNCTION ReadAll$ (file AS STRING)
    DIM s AS STRING
    OPEN file FOR BINARY AS #1
    s = SPACE$(LOF(1)): GET #1, , s
    CLOSE #1
    ReadAll$ = s
END FUNCTION

SUB SortNumbers (a() AS LONG)
    DIM gap AS LONG, i AS LONG, j AS LONG, v AS LONG
    gap = UBOUND(a) \ 2
    DO WHILE gap > 0
        FOR i = gap + 1 TO UBOUND(a)
            v = a(i): j = i
            DO WHILE j > gap
                IF a(j - gap) <= v THEN EXIT DO
                a(j) = a(j - gap): j = j - gap
            LOOP
            a(j) = v
        NEXT
        gap = gap \ 2
    LOOP
END SUB
