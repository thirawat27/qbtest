' Files and folders: TestFile, TestFolder, and the checks of files, with names
' in Thai and with spaces. All of it is gone after its test.
'$IMPORT:'qbtest'
'$IMPORT:'qbtest_checks'
'$IMPORT:'qbtest_files'
$CONSOLE:ONLY
TestTiming 0
Test "files"
    a$ = TestFile$("one.txt", "same")
    b$ = TestFile$("ข้อมูล/สอง & 1.txt", "same")
    c$ = TestFile$("three.txt", "some" + CHR$(10))
    ExpectFileText a$, "same"
    ExpectFile b$
    ExpectSameFile a$, b$
    ExpectNoFile a$ + ".no"
    ExpectFolder TestFolder$
    ExpectFolder TestFolder$ + "/ข้อมูล"
    ExpectNoFolder TestFolder$ + "/no"
    ExpectNoFolder a$
    ExpectText TestFolder$, TestFolder$
    ExpectFileText TestFile$("empty"), ""
    t$ = TestFolder$
Test "they are removed"
    ExpectNoFolder t$
    ExpectNoFile a$
Test "a folder of its own"
    ExpectNotText TestFolder$, t$
Test "names that would leave the folder"
    x$ = TestFile$("../up.txt", "x")
    x$ = TestFile$("", "x")
    x$ = TestFile$("a//b", "x")
    x$ = TestFile$("C:\x.txt", "x")
    ExpectEmpty x$

' outside a test: until TestDone
TestGroup ""
all$ = TestFolder$
OPEN all$ + "/mine.txt" FOR OUTPUT AS #1: PRINT #1, "one" + CHR$(10);: CLOSE #1
MakeTree all$ + "/ก 1", "x"
MakeTree all$ + "/ข", "x"
MakeTree all$ + "/other", "y"
KILL all$ + "/other/b/ค.txt"
MKDIR all$ + "/other/zz"
MKDIR all$ + "/none": MKDIR all$ + "/none2"

Test "folders that are the same"
    ExpectSameFolder all$ + "/ก 1", all$ + "/ข"
    ExpectSameFolder all$ + "/none", all$ + "/none2"
CHDIR all$ ' short names, so that the output is the same at every run
Test "folders that differ"
    ExpectSameFolder "other", "ข", "the copy"
    ExpectSameFolder "none", "nowhere"
Test "files that differ"
    ExpectSameFile "mine.txt", "ข/a.txt"
    ExpectSameFile "mine.txt", "nothing"
    ExpectNoFile "mine.txt"
    ExpectNoFile "ข"
    ExpectFolder "mine.txt"
    ExpectNoFolder "ข"
CHDIR _STARTDIR$
TestDone -1
PRINT "left behind:"; _DIREXISTS(all$)
TestDone

SUB MakeTree (root AS STRING, text AS STRING)
    MKDIR root: MKDIR root + "/b"
    OPEN root + "/a.txt" FOR OUTPUT AS #1: PRINT #1, text;: CLOSE #1
    OPEN root + "/b/ค.txt" FOR OUTPUT AS #1: PRINT #1, "same";: CLOSE #1
END SUB
