' Tests of functions that make text: patterns, texts that are nearly the same, random
' text, and a long result that is kept in a file. Run them (in this folder):
'   qb run text_test.bas
' The text of the last test is in snapshots/wrapped.txt. When it should change, run it
' once with QBTEST_UPDATE=1 in the environment.
'$IMPORT:'qbtest'
'$IMPORT:'qbtest_checks'
'$IMPORT:'qbtest_files'
'$IMPORT:'qbtest_loops'
'$IMPORT:'qbtest_random'
'$IMPORT:'qbtest_regex'
$CONSOLE:ONLY

TestGroup "Slug"
TestTable "title                | slug"
TestRow "  Hello World          | hello-world"
TestRow "  10 Tips & Tricks!    | 10-tips-tricks"
TestRow "  '  spaces  around  ' | spaces-around"
TestRow "  C++ -- the basics    | c-the-basics"
DO WHILE TestNext("{title}")
    ExpectText Slug$(TestCell$("title")), TestCell$("slug")
LOOP
DO WHILE TestForAll("any text gives letters, digits and single hyphens")
    s$ = Slug$(AnyText$(40))
    IF s$ <> "" THEN ExpectMatch s$, "^[a-z0-9]+(-[a-z0-9]+)*$"
    ExpectText Slug$(s$), s$ ' a second time changes nothing
LOOP

TestGroup "Wrap"
Test "cuts between words"
    ExpectLines Wrap$("one two three four", 9), "one two" + CHR$(10) + "three" + CHR$(10) + "four"
Test "loses no word"
    story$ = "The ferry leaves at seven. It carries eleven passengers, two dogs and a piano that nobody has claimed."
    ExpectTextLoose Wrap$(story$, 24), story$, "space"
Test "a word longer than the line stays whole"
    ExpectText Wrap$("a extraordinary b", 5), "a" + CHR$(10) + "extraordinary" + CHR$(10) + "b"
Test "a whole paragraph looks as it did"
    ExpectSnapshot "wrapped", Wrap$(story$, 24)

TestDone

' ---- the code to test ----

' A title as a part of a web address.
FUNCTION Slug$ (title AS STRING)
    DIM i AS LONG, c AS STRING, r AS STRING
    FOR i = 1 TO LEN(title)
        c = LCASE$(MID$(title, i, 1))
        IF (c >= "a" AND c <= "z") OR (c >= "0" AND c <= "9") THEN
            r = r + c
        ELSEIF r <> "" AND RIGHT$(r, 1) <> "-" THEN
            r = r + "-"
        END IF
    NEXT
    IF RIGHT$(r, 1) = "-" THEN r = LEFT$(r, LEN(r) - 1)
    Slug$ = r
END FUNCTION

' The text in lines of at most so many letters.
FUNCTION Wrap$ (text AS STRING, most AS LONG)
    DIM rest AS STRING, w AS STRING, ln AS STRING, r AS STRING, p AS LONG
    rest = text + " "
    DO WHILE LEN(rest)
        p = INSTR(rest, " "): w = LEFT$(rest, p - 1): rest = MID$(rest, p + 1)
        IF w <> "" THEN
            IF ln = "" THEN
                ln = w
            ELSEIF LEN(ln) + 1 + LEN(w) <= most THEN
                ln = ln + " " + w
            ELSE
                r = r + ln + CHR$(10): ln = w
            END IF
        END IF
    LOOP
    Wrap$ = r + ln
END FUNCTION
