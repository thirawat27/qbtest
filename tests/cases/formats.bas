' The formats "quiet", "github" and "text" in colour, TAP with a todo, and
' names that would mean something to the tools.
'$IMPORT:'qbtest'
'$IMPORT:'qbtest_loops'
$CONSOLE:ONLY
TestTiming 0
ENVIRON "NO_COLOR=": ENVIRON "QBTEST_COLOR="
TestFormat "quiet"
Some
TestFormat "github"
Some
TestFormat "text": TestColor -1
Some
ENVIRON "NO_COLOR=1": TestColor -1
Test "no colour": ExpectEqual 1, 1
TestDone -1
TestFormat "tap"
Some
TestFormat "none of these"
TestFailFast -1
Test "goes on": ExpectEqual 1, 1
DO WHILE TestRetry("stops after the last try", 2): PRINT "a try": Fail "broken": LOOP
Test "not reached"
TestDone

SUB Some
    TestGroup "Cart"
    Test "good": ExpectEqual 1, 1: Note "a note"
    Test "bad: 50%, ข้าว": ExpectText "a%b" + CHR$(10), "a": ExpectEqual 1, 2
    Test "left": Skip "no # reason"
    Test "later": TestTodo "issue #1": Fail "yet"
    TestGroup ""
    TestDone -1
END SUB
