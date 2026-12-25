' Arrays of numbers (of every type) and of texts.
'$IMPORT:'qbtest'
'$IMPORT:'qbtest_checks'
$CONSOLE:ONLY
TestTiming 0
DIM a(1 TO 3) AS LONG, b(2) AS DOUBLE, c(2) AS _UNSIGNED _BYTE, d(2) AS SINGLE, f(1) AS _FLOAT, g(1, 1) AS INTEGER
DIM h(1) AS _INTEGER64, u(1) AS _UNSIGNED INTEGER, fixed(1) AS STRING * 3
DIM names(1 TO 3) AS STRING, others(2) AS STRING, m AS _MEM, w AS _MEM
FOR i = 1 TO 3: a(i) = i * 10: b(i - 1) = i * 10: c(i - 1) = 100 + i * 50: d(i - 1) = i / 10: NEXT
f(0) = 1.5: f(1) = -2: g(1, 0) = 5: g(0, 1) = -6: h(0) = 4294967296&&: u(0) = 65535
names(1) = "Ann": names(2) = "ข้าว": names(3) = "Cy"
FOR i = 1 TO 3: others(i - 1) = names(i): NEXT
Test "numbers pass"
    m = _MEM(a()): w = _MEM(b()): ExpectArray m, w
    ExpectNumbers m, "10, 20, 30"
    ExpectNumbers m, "1e1 20.0 +30"
    m = _MEM(c()): ExpectNumbers m, "150 200 250"
    m = _MEM(d()): ExpectNumbers m, ".1, .2, .3", 0.0001
    m = _MEM(f()): ExpectNumbers m, "1.5,-2"
    m = _MEM(g()): ExpectNumbers m, "0, 5, -6, 0"
    m = _MEM(h()): ExpectNumbers m, "4294967296, 0"
    m = _MEM(u()): ExpectNumbers m, "65535 0"
Test "numbers fail"
    m = _MEM(a()): ExpectNumbers m, "10, 21, 31", 0, "scores"
    ExpectNumbers m, "10, 20"
    ExpectNumbers m, "11, 20, 30, 40"
    ExpectNumbers m, ""
    ExpectNumbers m, "10, x, 30"
    ExpectNumbers m, "10, 20, 33", 2
    m = _MEM(fixed()): ExpectNumbers m, "1"
Test "sorted"
    m = _MEM(a()): ExpectSorted m
    ExpectSorted m, "strictly up"
    m = _MEM(c()): ExpectSorted m, "up"
    a(2) = 10: a(3) = 5
    m = _MEM(a()): ExpectSorted m, "strictly up", "equal"
    ExpectSorted m, "down"
    ExpectSorted m, "strictly down"
    ExpectSorted m
    ExpectSorted m, "sideways"
Test "texts pass"
    ExpectTextArray names(), others()
    ExpectTexts names(), "Ann|ข้าว|Cy"
    ExpectTexts others(), "Ann|ข้าว|Cy"
Test "texts fail"
    ExpectTexts names(), "Ann|ข้าง|Cx"
    ExpectTexts names(), "Ann|ข้าว"
    ExpectTexts others(), "Ann|ข้าว|Cy|Dan"
    ExpectTexts names(), ""
    ExpectTextsSorted names()
    names(2) = "Ann": ExpectTextsSorted names()
    ExpectTextsSorted names(), "strictly up"
    ExpectTextsSorted names(), "down"
TestDone
