' The files of TestReport: JUnit XML, JSON and TAP.
'$IMPORT:'qbtest'
'$IMPORT:'qbtest_report'
$CONSOLE:ONLY
TestTiming 0
DIM q AS STRING
q = CHR$(34)
TestReport "qbtest_r.xml; qbtest_r.json;qbtest_r.tap"
TestGroup "Cart <&> " + q + "ตะกร้า" + q
Test "good": ExpectEqual 1, 1: Note "a note & more"
Test "bad" + CHR$(9) + CHR$(1) + CHR$(255) + "\": ExpectText "a<b" + CHR$(10), "]]>": ExpectEqual 1, 2, CHR$(27)
TestGroup ""
Test "left out": Skip "no " + q + "net" + q
TestGroup "Cart <&> " + q + "ตะกร้า" + q
Test "later": TestTodo "issue 1": Fail "yet"
TestGroup ""
Test "nothing"
TestDone -1
IF ENVIRON$("QBTEST_KEEP") <> "" THEN SYSTEM
ShowFile "qbtest_r.xml"
ShowFile "qbtest_r.json"
ShowFile "qbtest_r.tap"
' a report that cannot be written is a failure
TestReport "no/such/folder/r.xml;r.txt"
TestDone

SUB ShowFile (file AS STRING)
    DIM s AS STRING
    PRINT "== "; file
    OPEN file FOR BINARY AS #1
    s = SPACE$(LOF(1)): GET #1, , s
    CLOSE #1
    KILL file
    PRINT s;
END SUB
