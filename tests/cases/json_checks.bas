' ExpectJson: what means the same, what does not, and texts that are not JSON.
' ' stands for " in this file.
'$IMPORT:'qbtest'
'$IMPORT:'qbtest_json'
$CONSOLE:ONLY
TestTiming 0
Test "the same"
    Same "{'a': 1, 'b': [1, 2, {'c': null}]}", "{'b':[1.0,2e0,{'c':null}],'a':1}"
    Same " [ ] ", "[]"
    Same "'\u0e01\n\ud83d\ude00\/'", "'ก" + "\u000a" + "😀/'"
    Same "12345678901234567890", "12345678901234567890"
    Same "-0", "0"
    Same "{'a.b': 1, '': 2}", "{'': 2, 'a.b': 1}"
    Same "[true, false, 1E-3]", "[true,false,0.001]"
Test "not the same"
    Same "{'user': {'age': 41, 'tags': ['x']}}", "{'user': {'age': 42, 'tags': ['x', 'y']}}"
    Same "{'a': 1}", "{'a': 1, 'b': null}"
    Same "{'a': 1, 'b': null}", "{'a': 1}"
    Same "{'a': '1'}", "{'a': 1}"
    Same "[]", "{}"
    Same "[1, 2]", "[2, 1]"
    Same "{'a.b': 1}", "{'a.b': 2}"
    Same "12345678901234567890", "12345678901234567891"
    Same "'ก'", "'ข'"
Test "not JSON"
    Same "", "1"
    Same "{'a': 1,}", "1"
    Same "[1 2]", "1"
    Same "[1, 2", "1"
    Same "01", "1"
    Same "1.", "1"
    Same ".5", "1"
    Same "+1", "1"
    Same "1d3", "1"
    Same "tru", "1"
    Same "'abc", "1"
    Same "'\q'", "1"
    Same "'\u12g4'", "1"
    Same "'a" + CHR$(10) + "'", "1"
    Same "{a: 1}", "1"
    Same "{'a' 1}", "1"
    Same "1 1", "1"
    Same "1", "[1"
    ExpectJson STRING$(600, "["), "1", "deep"
TestDone

SUB Same (got AS STRING, want AS STRING)
    ExpectJson Quoted$(got), Quoted$(want)
END SUB

FUNCTION Quoted$ (text AS STRING)
    DIM r AS STRING, i AS LONG
    r = text
    FOR i = 1 TO LEN(r)
        IF MID$(r, i, 1) = "'" THEN MID$(r, i, 1) = CHR$(34)
    NEXT
    Quoted$ = r
END FUNCTION
