' TestForAll: random data with a seed, and the simplest failure.
'$IMPORT:'qbtest'
'$IMPORT:'qbtest_checks'
'$IMPORT:'qbtest_random'
$CONSOLE:ONLY
TestTiming 0
TestSeed 2026
DIM n AS _INTEGER64, big AS _INTEGER64
DO WHILE TestForAll("data in its range", 300)
    n = AnyInteger(-5, 5): ExpectBetween n, -5, 5
    n = AnyInteger(10, 3): ExpectBetween n, 3, 10
    n = AnyInteger(-9, -7): ExpectBetween n, -9, -7
    n = AnyInteger(7, 7): ExpectEqual n, 7
    n = AnyInteger(-4611686018427387904&&, 4611686018427387904&&)
    x# = AnyNumber(.25, .75): ExpectBetween x#, .25, .75
    x# = AnyNumber(-2, 1D+30): ExpectBetween x#, -2, 1D+30
    ExpectBetween AnyFlag, -1, 0
    ExpectOneOf AnyOf("ก|ข|"), "ก|ข|"
    a$ = AnyText(5, "กข"): ExpectBetween LEN(a$) MOD 3, 0, 0: ExpectBetween LEN(a$), 0, 15
    ExpectEmpty AnyText(0)
LOOP
ExpectEqual 1, 1, "after the loop"

DO WHILE TestForAll("the edges come", 200)
    n = AnyInteger(0, 1000000)
    IF n = 0 THEN low% = -1
    IF n = 1000000 THEN high% = -1
    IF AnyFlag THEN yes% = -1 ELSE no% = -1
LOOP
Expect low% AND high% AND yes% AND no%

DO WHILE TestForAll("small enough")
    n = AnyInteger(-100000, 1000000)
    ExpectLess n, 1234
LOOP
DO WHILE TestForAll("not below")
    ExpectGreater AnyInteger(-100000, 1000000), -77
LOOP
DO WHILE TestForAll("no ก in it")
    b$ = AnyText(30)
    k = AnyInteger(1, 9)
    ExpectNotContains b$, "ก"
LOOP
DO WHILE TestForAll("two numbers")
    x# = AnyNumber(0, 100): y# = AnyNumber(0, 100)
    ExpectLess x# + y#, 50, "their sum"
LOOP
DO WHILE TestForAll("a list")
    m = AnyInteger(0, 30): big = 0
    FOR i = 1 TO m
        n = AnyInteger(0, 500): IF n > big THEN big = n
    NEXT
    ExpectLess big, 100
LOOP
DO WHILE TestForAll("always wrong")
    Fail "no data"
LOOP
DO WHILE TestForAll("skipped"): Skip "later": LOOP

DO WHILE TestForAll("left early")
    IF AnyInteger(1, 3) = 3 THEN Fail "three": EXIT DO
LOOP
Test "the same data for the same seed"
    a$ = AnyText(20): n = AnyInteger(1, 1000000000)
TestSeed 2026
Test "the same data for the same seed"
    ExpectText AnyText(20), a$
    ExpectEqual AnyInteger(1, 1000000000), n
TestSeed 2027
Test "the same data for the same seed"
    ExpectNotEqual AnyInteger(1, 1000000000), n
    IF AnyFlag THEN Fail "a test with random data" ELSE Fail "a test with random data"
ExpectEqual TestCount("failed"), 7
TestDone
