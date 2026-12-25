' ExpectLines: the small difference of long texts.
'$IMPORT:'qbtest'
'$IMPORT:'qbtest_checks'
$CONSOLE:ONLY
TestTiming 0
e$ = CHR$(10)
FOR i = 1 TO 100
    a$ = a$ + "line" + STR$(i) + e$
    IF i <> 10 AND i <> 60 THEN b$ = b$ + "line" + STR$(i) + e$
    IF i = 60 THEN b$ = b$ + "บรรทัด 60" + e$
    IF i = 61 THEN b$ = b$ + "one more" + e$
    c$ = c$ + "line" + STR$(i) + CHR$(13) + e$
    d$ = d$ + "other" + STR$(i) + e$
NEXT
Test "the same"
    ExpectLines a$, a$
    ExpectLines a$, c$
    ExpectLines "", ""
Test "a few lines"
    ExpectLines a$, b$, "the list"
Test "short"
    ExpectLines "", "one"
    ExpectLines "one" + e$, "one"
    ExpectLines "a" + e$ + "b " + e$ + "c", "a" + e$ + "b" + e$ + "c"
    ExpectLines "x" + e$ + "a", "a"
    ExpectLines "a", "x" + e$ + "a"
Test "all of them"
    ExpectLines a$, d$
FOR i = 1 TO 2100: f$ = f$ + "f" + e$: g$ = g$ + "g" + e$: NEXT
Test "too long for the best answer"
    ExpectLines f$, g$
TestDone
