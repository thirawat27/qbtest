'===============================================================================
' qbtest_files ('$IMPORT:'qbtest_files')
'===============================================================================
' Files for qbtest:
'   checks: ExpectNoFile, ExpectFolder, ExpectNoFolder, ExpectSameFile,
'   ExpectSameFolder
'   saved results: ExpectSnapshot (QBTEST_UPDATE=1 writes them again)
'   helpers: TestFolder, TestFile
'   other programs: TestRun, TestRunOutput, TestRunErrors, TestRunCode,
'   TestRunTime
'===============================================================================

'$IMPORT:'qbtest'
'$IMPORT:'qbtest_tools'
'$IMPORT:'qbtest_saved'

DIM SHARED qtgFolder AS STRING, qtgFolderOf AS LONG, qtgOuterFolder AS STRING
DIM SHARED qtgOut AS STRING, qtgErr AS STRING, qtgCode AS LONG, qtgTook AS DOUBLE

' Passes when there is no file (and no folder) of that name.
SUB ExpectNoFile (file AS STRING, OPTIONAL what AS STRING = "")
    IF _FILEEXISTS(file) THEN
        qtFail "ExpectNoFile", what, "there is a file " + qtShow$(file)
    ELSEIF _DIREXISTS(file) THEN
        qtFail "ExpectNoFile", what, "there is a folder " + qtShow$(file)
    ELSE
        qtPass
    END IF
END SUB

' Passes when the folder is there.
SUB ExpectFolder (folder AS STRING, OPTIONAL what AS STRING = "")
    IF _DIREXISTS(folder) THEN qtPass ELSE qtFail "ExpectFolder", what, "there is no folder " + qtShow$(folder)
END SUB

' Passes when there is no such folder.
SUB ExpectNoFolder (folder AS STRING, OPTIONAL what AS STRING = "")
    IF _DIREXISTS(folder) THEN qtFail "ExpectNoFolder", what, "there is a folder " + qtShow$(folder) ELSE qtPass
END SUB

' Passes when two files hold the same bytes.
SUB ExpectSameFile (got AS STRING, want AS STRING, OPTIONAL what AS STRING = "")
    DIM why AS STRING
    why = qtFilesDiff$(got, want)
    IF why = "" THEN qtPass ELSE qtFail "ExpectSameFile", what, why
END SUB

' Passes when two folders hold the same files and folders, in all the folders
' below them too, and the files the same bytes.
SUB ExpectSameFolder (got AS STRING, want AS STRING, OPTIONAL what AS STRING = "")
    DIM gn AS LONG, wn AS LONG, i AS LONG, j AS LONG, why AS STRING, n AS LONG, one AS STRING
    REDIM g(1 TO 1) AS STRING, w(1 TO 1) AS STRING
    gn = qtListFolder&(got, g())
    IF gn < 0 THEN qtFail "ExpectSameFolder", what, "cannot read the folder " + qtShow$(got): EXIT SUB
    wn = qtListFolder&(want, w())
    IF wn < 0 THEN qtFail "ExpectSameFolder", what, "cannot read the folder " + qtShow$(want): EXIT SUB
    i = 1: j = 1
    DO WHILE i <= gn OR j <= wn
        one = ""
        IF j > wn THEN
            one = "only in the first: " + qtShow$(g(i)): i = i + 1
        ELSEIF i > gn THEN
            one = "only in the second: " + qtShow$(w(j)): j = j + 1
        ELSEIF g(i) < w(j) THEN
            one = "only in the first: " + qtShow$(g(i)): i = i + 1
        ELSEIF g(i) > w(j) THEN
            one = "only in the second: " + qtShow$(w(j)): j = j + 1
        ELSE
            IF RIGHT$(g(i), 1) <> "/" THEN
                IF qtFilesDiff$(got + "/" + g(i), want + "/" + w(j)) <> "" THEN one = "not the same: " + qtShow$(g(i))
            END IF
            i = i + 1: j = j + 1
        END IF
        IF one <> "" THEN
            n = n + 1
            IF n <= 20 THEN why = why + CHR$(10) + one
        END IF
    LOOP
    IF n = 0 THEN qtPass: EXIT SUB
    IF n > 20 THEN why = why + CHR$(10) + "... and " + qtN$(n - 20) + " more"
    qtFail "ExpectSameFolder", what, qtN$(n) + qtPlural$(n, " difference between ", " differences between ") + qtShow$(got) + " and " + qtShow$(want) + why
END SUB

' Passes when text is what it was the last time: it is kept in the file
' snapshots/name.txt. The first run makes the file (but not where CI is set in
' the environment: there it fails); with QBTEST_UPDATE=1 a run writes what
' differs again. Read such changes before you keep them.
SUB ExpectSnapshot (snapshot AS STRING, text AS STRING, OPTIONAL what AS STRING = "")
    DIM file AS STRING, why AS STRING, old AS STRING, there AS LONG
    IF NOT qtSnapReady%("ExpectSnapshot", snapshot, what) THEN EXIT SUB
    file = qtSnapFolder$ + "/" + snapshot + ".txt"
    there = _FILEEXISTS(file)
    IF there THEN
        IF NOT qtRead%(file, old) THEN qtFail "ExpectSnapshot", what, "cannot read " + qtShow$(file): EXIT SUB
        why = qtDiff$(text, old)
        IF why = "" THEN qtPass: EXIT SUB
    END IF
    IF NOT qtSnapWrites%(there) THEN
        IF NOT there THEN why = "there is no file " + qtShow$(file) + "; QBTEST_UPDATE=1 makes it" ELSE why = "not as in " + file + "; QBTEST_UPDATE=1 keeps the new text" + CHR$(10) + why
        qtFail "ExpectSnapshot", what, why
        EXIT SUB
    END IF
    IF qtMakeFolder%(qtSnapFolder$) _ANDALSO qtWrite%(file, text) THEN
        qtPass
        IF there THEN Note "wrote " + file + " again" ELSE Note "made " + file
    ELSE
        qtFail "ExpectSnapshot", what, "cannot write " + qtShow$(file)
    END IF
END SUB

' A new empty folder for the test being run, removed with all that is in it at
' the end of the test. Outside a test it is one for all of them, removed by
' TestDone.
FUNCTION TestFolder$
    IF qtgName = "" THEN
        IF NOT _DIREXISTS(qtgOuterFolder) THEN qtgOuterFolder = qtNewFolder$
        TestFolder$ = qtgOuterFolder
    ELSE
        IF qtgFolderOf <> qtgSerial THEN qtgFolder = qtNewFolder$: qtgFolderOf = qtgSerial
        TestFolder$ = qtgFolder
    END IF
END FUNCTION

' Makes a file that holds text in TestFolder, and gives its whole name. file may
' have folders in it ("data/a.txt"): they are made too.
FUNCTION TestFile$ (file AS STRING, OPTIONAL text AS STRING = "")
    DIM f AS STRING, n AS LONG, i AS LONG
    REDIM p(1 TO 1) AS STRING
    n = qtSplit&(qtSwap$(file, "\", "/"), "/", p())
    FOR i = 1 TO n
        IF p(i) = "" OR p(i) = "." OR p(i) = ".." OR INSTR(p(i), ":") > 0 THEN
            qtFail "TestFile", "", qtShow$(file) + " is not a name inside the test's folder": EXIT FUNCTION
        END IF
    NEXT
    f = TestFolder$
    FOR i = 1 TO n - 1
        f = f + qtSlash$ + p(i)
        IF NOT qtMakeFolder%(f) THEN qtFail "TestFile", "", "cannot make the folder " + qtShow$(f): EXIT FUNCTION
    NEXT
    f = f + qtSlash$ + p(n)
    IF qtWrite%(f, text) THEN TestFile$ = f ELSE qtFail "TestFile", "", "cannot write " + qtShow$(f)
END FUNCTION

' Runs a command line, waits until it ends, and keeps what it printed, its
' exit code and its time for the functions below. It reads input as its
' keyboard. The system's shell runs it: never build it from text you do not
' trust.
'   TestRun "mytool --version"
'   ExpectEqual TestRunCode, 0
'   ExpectLike TestRunOutput, "mytool #.#*"
SUB TestRun (commandLine AS STRING, OPTIONAL typed AS STRING = "")
    DIM q AS STRING, t AS DOUBLE, f AS STRING
    q = CHR$(34)
    qtgOut = "": qtgErr = "": qtgCode = -1: qtgTook = 0
    f = qtNewFolder$ + qtSlash$ + "run"
    IF NOT qtWrite%(f + ".in", typed) THEN qtFail "TestRun", "", "cannot write " + qtShow$(f + ".in"): EXIT SUB
    ' the names of the files go through the environment, so that no character in
    ' them means anything to the shell
    ENVIRON "QBTEST_RUN=" + f
    t = qtClock#
    IF INSTR(_OS$, "WIN") THEN
        qtgCode = SHELL("(" + commandLine + ") > " + q + "%QBTEST_RUN%.out" + q + " 2> " + q + "%QBTEST_RUN%.err" + q + " < " + q + "%QBTEST_RUN%.in" + q)
    ELSE
        qtgCode = SHELL("(" + commandLine + CHR$(10) + ") > " + q + "$QBTEST_RUN.out" + q + " 2> " + q + "$QBTEST_RUN.err" + q + " < " + q + "$QBTEST_RUN.in" + q)
    END IF
    qtgTook = qtSince#(t)
    ENVIRON "QBTEST_RUN="
    IF NOT qtRead%(f + ".out", qtgOut) THEN qtFail "TestRun", "", "the shell cannot run " + qtShow$(commandLine)
    IF NOT qtRead%(f + ".err", qtgErr) THEN qtgErr = ""
    qtRemoveFile f + ".in": qtRemoveFile f + ".out": qtRemoveFile f + ".err"
END SUB

' What the program of TestRun printed.
FUNCTION TestRunOutput$
    TestRunOutput$ = qtgOut
END FUNCTION

' What the program of TestRun wrote to standard error.
FUNCTION TestRunErrors$
    TestRunErrors$ = qtgErr
END FUNCTION

' The exit code of the program of TestRun.
FUNCTION TestRunCode&
    TestRunCode& = qtgCode
END FUNCTION

' How long the program of TestRun ran, in seconds.
FUNCTION TestRunTime#
    TestRunTime# = qtgTook
END FUNCTION

'-------------------------------------------------------------------------------
' The module's own
'-------------------------------------------------------------------------------

' Why two files differ; "" when they do not.
FUNCTION qtFilesDiff$ (got AS STRING, want AS STRING)
    DIM f1 AS LONG, f2 AS LONG, n1 AS _INTEGER64, n2 AS _INTEGER64, p AS _INTEGER64, g AS STRING, w AS STRING
    f1 = qtOpenFile&(got)
    IF f1 = 0 THEN qtFilesDiff$ = "cannot read the file " + qtShow$(got): EXIT FUNCTION
    f2 = qtOpenFile&(want)
    IF f2 = 0 THEN CLOSE #f1: qtFilesDiff$ = "cannot read the file " + qtShow$(want): EXIT FUNCTION
    n1 = LOF(f1): n2 = LOF(f2): p = 1
    ' a piece at a time, so that the size of the files does not matter
    DO
        qtPiece f1, p, n1, 262144, g: qtPiece f2, p, n2, 262144, w
        IF g <> w THEN
            p = p + qtFirstByte&(g, w) - 1
            qtPiece f1, p, n1, 20, g: qtPiece f2, p, n2, 20, w
            qtFilesDiff$ = qtShow$(got) + " has " + qtN$(n1) + qtPlural$(n1, " byte", " bytes") + ", " + qtShow$(want) + " has " + qtN$(n2) + CHR$(10) + "they differ at byte " + qtN$(p) + ": got " + qtShow$(g) + " but wanted " + qtShow$(w)
            EXIT DO
        END IF
        p = p + LEN(g)
    LOOP UNTIL g = ""
    CLOSE #f1: CLOSE #f2
END FUNCTION

' Opens a file for reading; 0 when it cannot be read.
FUNCTION qtOpenFile& (file AS STRING)
    DIM f AS LONG, e AS LONG
    IF NOT _FILEEXISTS(file) THEN EXIT FUNCTION
    f = FREEFILE
    TRY
        OPEN file FOR BINARY ACCESS READ AS #f
    CATCH e
        f = 0
    END TRY
    qtOpenFile& = f
END FUNCTION

' Reads up to most bytes from byte p on of an open file of size bytes.
SUB qtPiece (f AS LONG, p AS _INTEGER64, size AS _INTEGER64, most AS LONG, bytes AS STRING)
    DIM n AS LONG
    n = most: IF size - p + 1 < n THEN n = size - p + 1
    IF LEN(bytes) <> n THEN bytes = SPACE$(n)
    IF n > 0 THEN GET #f, p, bytes
END SUB

' All that is in a folder and the folders below it, sorted: names from the
' folder on, with / between and after a folder's name. -1 when it cannot be read.
FUNCTION qtListFolder& (folder AS STRING, names() AS STRING)
    DIM f AS STRING, text AS STRING, q AS STRING, code AS LONG, ln AS LONG, i AS LONG, n AS LONG, top AS STRING, s AS STRING, win AS LONG
    REDIM l(1 TO 1) AS STRING, ix(1 TO 1) AS LONG
    qtListFolder& = -1
    REDIM names(1 TO 1) AS STRING
    IF NOT _DIREXISTS(folder) THEN EXIT FUNCTION
    q = CHR$(34)
    f = qtNewFolder$ + qtSlash$ + "list.txt"
    ENVIRON "QBTEST_RUN=" + folder
    ENVIRON "QBTEST_LISTING=" + f
    win = INSTR(_OS$, "WIN")
    ' the first line is the folder itself. cmd /u writes UTF-16: every name comes
    ' out right
    IF win THEN
        code = SHELL("cmd /u /c " + q + "cd /d " + q + "%QBTEST_RUN%" + q + " && cd && dir /b /s /a" + q + " > " + q + "%QBTEST_LISTING%" + q + " 2> nul")
    ELSE
        code = SHELL("(CDPATH= cd -- " + q + "$QBTEST_RUN" + q + " && echo . && find . -mindepth 1 -print) > " + q + "$QBTEST_LISTING" + q + " 2> /dev/null")
    END IF
    ENVIRON "QBTEST_RUN=": ENVIRON "QBTEST_LISTING="
    i = qtRead%(f, text)
    qtRemoveFile f
    IF win THEN text = qtLf$(qtFromUtf16$(text))
    IF text = "" THEN EXIT FUNCTION
    ln = qtSplit&(text, CHR$(10), l())
    top = l(1)
    IF RIGHT$(top, 1) = "\" THEN top = LEFT$(top, LEN(top) - 1)
    FOR i = 2 TO ln
        IF l(i) <> "" THEN
            s = MID$(l(i), LEN(top) + 2)
            IF win THEN s = qtSwap$(s, "\", "/")
            IF _DIREXISTS(folder + "/" + s) THEN s = s + "/"
            qtAddText names(), n, s
        END IF
    NEXT
    REDIM ix(1 TO n + 1) AS LONG
    qtSortTexts names(), ix(), n
    qtListFolder& = n
END FUNCTION

' UTF-16 (little end first) as UTF-8.
FUNCTION qtFromUtf16$ (text AS STRING)
    DIM r AS STRING, i AS LONG, u AS LONG, v AS LONG
    FOR i = 1 TO LEN(text) - 1 STEP 2
        u = ASC(text, i) + ASC(text, i + 1) * 256&
        IF u >= &HD800& AND u <= &HDBFF& AND i + 3 <= LEN(text) THEN
            v = ASC(text, i + 2) + ASC(text, i + 3) * 256&
            u = &H10000 + (u - &HD800&) * 1024 + v - &HDC00&
            i = i + 2
        END IF
        r = r + qtUtf8$(u)
    NEXT
    qtFromUtf16$ = r
END FUNCTION

' A new folder in the computer's folder for temporary files, removed at the end
' of the test. MKDIR fails when the name is taken, so no other program shares it.
FUNCTION qtNewFolder$
    DIM base1 AS STRING, f AS STRING, e AS LONG, k AS LONG
    base1 = _DIR$("temp")
    IF RIGHT$(base1, 1) = "/" OR RIGHT$(base1, 1) = "\" THEN base1 = LEFT$(base1, LEN(base1) - 1)
    FOR k = 1 TO 1000
        f = base1 + qtSlash$ + "qbtest-" + qtN$(INT(TIMER(.001) * 1000)) + "-" + qtN$(k)
        e = 0
        TRY
            MKDIR f
        CATCH e
        END TRY
        IF e = 0 THEN EXIT FOR
    NEXT
    IF e THEN ERROR e
    qtUndoLater "D" + f
    qtNewFolder$ = f
END FUNCTION
