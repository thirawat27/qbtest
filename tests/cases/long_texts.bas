' Failures of long texts show a part of them, and ExpectJsonAt.
'$IMPORT:'qbtest'
'$IMPORT:'qbtest_checks'
'$IMPORT:'qbtest_json'
$CONSOLE:ONLY
TestTiming 0
a$ = STRING$(20000, "x")
b$ = a$: MID$(b$, 10000, 1) = "y"
t$ = "": FOR i = 1 TO 300: t$ = t$ + "ก": NEXT
Test "a part of a long text"
    ExpectContains a$, "y"
    ExpectText b$, a$
    ExpectText t$ + "ข" + t$, t$ + "ค" + t$
    ExpectText a$ + "z", a$
    ExpectNotContains b$, "y"
    ExpectEmpty t$
    ExpectContains STRING$(400, "x"), "z"

j$ = "{'user': {'name': 'Ann', 'age': 5, 'code': '5', 'tags': ['red', {'a.b': null}], 'username': 1}, 'empty': {}}"
FOR i = 1 TO LEN(j$): IF MID$(j$, i, 1) = "'" THEN MID$(j$, i, 1) = CHR$(34)
NEXT
Test "values of JSON"
    ExpectJsonAt j$, "user.name", "Ann"
    ExpectJsonAt j$, "user.name", CHR$(34) + "Ann" + CHR$(34)
    ExpectJsonAt j$, "user.age", "5.0"
    ExpectJsonAt j$, "user.code", "5"
    ExpectJsonAt j$, "user.tags[0]", "red"
    ExpectJsonAt j$, "user.tags", "[" + CHR$(34) + "red" + CHR$(34) + ", {" + CHR$(34) + "a.b" + CHR$(34) + ": null}]"
    ExpectJsonAt j$, "empty", "{}"
    ExpectJsonAt j$, "", j$
Test "values of JSON that differ"
    ExpectJsonAt j$, "user.name", "Bob", "the name"
    ExpectJsonAt j$, "user.code", CHR$(34) + "6" + CHR$(34)
    ExpectJsonAt j$, "user.age", CHR$(34) + "5" + CHR$(34)
    ExpectJsonAt j$, "user.nam", "Ann"
    ExpectJsonAt j$, "user.tags", "[" + CHR$(34) + "red" + CHR$(34) + "]"
    ExpectJsonAt j$, "user", "Ann"
    ExpectJsonAt "{", "user", "Ann"
TestDone
