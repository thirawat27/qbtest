'===============================================================================
' qbtest_loops ('$IMPORT:'qbtest_loops')
'===============================================================================
' Tests for qbtest that run more than once, as loops DO WHILE ...: ... LOOP:
'   a table of cases: TestTable, TestRow, TestTableFile, TestNext, TestCell,
'   TestCellNumber
'   what fails now and then: TestRetry
'   speed: TestBench, TestBenchTime
'===============================================================================

'$IMPORT:'qbtest'
'$IMPORT:'qbtest_tools'

DIM SHARED qtgColN AS LONG, qtgRowN AS LONG, qtgRowAt AS LONG
REDIM SHARED qtgCols(1 TO 1) AS STRING, qtgRows(1 TO 1) AS STRING, qtgCells(1 TO 1) AS STRING
DIM SHARED qtgLeft AS LONG, qtgLeftOf AS LONG, qtgBatch AS LONG, qtgBatchClock AS DOUBLE, qtgLong AS DOUBLE, qtgSpent AS DOUBLE
DIM SHARED qtgTimeN AS LONG
REDIM SHARED qtgTimes(1 TO 1) AS DOUBLE

' Starts a table of cases; columns are its names, apart by |. TestRow adds a
' row, and TestNext walks the rows:
'   TestTable "a | b | sum"
'   TestRow "2 | 3 | 5"
'   TestRow "-1 | 1 | 0"
'   DO WHILE TestNext("adds {a} and {b}")
'       ExpectEqual Add(TestCellNumber("a"), TestCellNumber("b")), TestCellNumber("sum")
'   LOOP
SUB TestTable (columns AS STRING)
    qtgColN = qtCells&(columns, qtgCols())
    qtgRowN = 0: qtgRowAt = 0
END SUB

' Adds a row to the table. Spaces around a cell do not count: put quotes
' around a cell to keep them. \| is a | in a cell.
SUB TestRow (cells AS STRING)
    DIM n AS LONG
    REDIM c(1 TO 1) AS STRING
    n = qtCells&(cells, c())
    IF n <> qtgColN THEN
        qtFail "TestRow", "", qtShow$(cells) + " has " + qtN$(n) + qtPlural$(n, " cell", " cells") + " but the table has " + qtN$(qtgColN) + qtPlural$(qtgColN, " column", " columns")
        EXIT SUB
    END IF
    qtAddText qtgRows(), qtgRowN, cells
END SUB

' A table from a file: the first line has the columns, every other line is a
' row. Empty lines are left out.
SUB TestTableFile (file AS STRING)
    DIM text AS STRING, n AS LONG, i AS LONG, head AS LONG
    REDIM l(1 TO 1) AS STRING
    TestTable ""
    IF NOT qtRead%(file, text) THEN qtFail "TestTableFile", "", "cannot read " + qtShow$(file): EXIT SUB
    IF LEFT$(text, 3) = CHR$(239) + CHR$(187) + CHR$(191) THEN text = MID$(text, 4)
    n = qtSplit&(qtLf$(text), CHR$(10), l())
    FOR i = 1 TO n
        IF _TRIM$(l(i)) <> "" THEN
            IF head THEN TestRow l(i) ELSE TestTable l(i): head = -1
        END IF
    NEXT
END SUB

' Goes to the next row of the table: -1, or 0 after the last one. With a name
' every row is a test of its own, and {a} in the name is the cell of column a.
' Without one the rows belong to the test being run, and failures show the row.
FUNCTION TestNext% (OPTIONAL title AS STRING = "")
    DIM n AS LONG, i AS LONG, s AS STRING
    DO WHILE qtgRowAt < qtgRowN
        qtgRowAt = qtgRowAt + 1
        n = qtCells&(qtgRows(qtgRowAt), qtgCells())
        IF title = "" THEN
            s = "row " + qtN$(qtgRowAt) + " ("
            FOR i = 1 TO qtgColN
                IF i > 1 THEN s = s + ", "
                s = s + qtgCols(i) + " = " + qtOneLine$(qtgCells(i))
            NEXT
            qtgWith = s + ")"
            TestNext% = -1: EXIT FUNCTION
        END IF
        s = title
        FOR i = 1 TO qtgColN
            s = qtSwap$(s, "{" + qtgCols(i) + "}", qtgCells(i))
        NEXT
        IF TestBegin%(s) THEN TestNext% = -1: EXIT FUNCTION
    LOOP
    qtgRowAt = 0
    IF title = "" THEN qtgWith = ""
END FUNCTION

' The text in column of the row of TestNext.
FUNCTION TestCell$ (column AS STRING)
    DIM i AS LONG
    IF qtgRowAt = 0 THEN qtFail "TestCell", "", "there is no row: TestNext goes to the first one": EXIT FUNCTION
    FOR i = 1 TO qtgColN
        IF qtgCols(i) = column THEN TestCell$ = qtgCells(i): EXIT FUNCTION
    NEXT
    qtFail "TestCell", "", "the table has no column " + qtShow$(column)
END FUNCTION

' The number in column of the row of TestNext.
FUNCTION TestCellNumber# (column AS STRING)
    DIM s AS STRING, bad AS LONG
    bad = qtgBad
    s = TestCell$(column)
    IF qtIsNumber%(s) THEN
        TestCellNumber# = VAL(s)
    ELSEIF qtgBad = bad THEN
        qtFail "TestCellNumber", "", qtShow$(s) + " in column " + qtShow$(column) + " is not a number"
    END IF
END FUNCTION

' Runs a test again and again until it passes, at most tries times, waiting
' waitSeconds between them: for what fails now and then (a network).
'   DO WHILE TestRetry("the server answers", 3)
'       Expect Ping
'   LOOP
FUNCTION TestRetry% (title AS STRING, OPTIONAL tries AS LONG = 3, OPTIONAL waitSeconds AS DOUBLE = 0)
    IF qtgLoop <> "retry" OR title <> qtgLoopTitle THEN
        TestRetry% = qtStartLoop%("retry", title)
        qtgRuns = tries
        qtgRun = 1
        EXIT FUNCTION
    END IF
    IF qtgBad = 0 OR qtgSkipIt THEN
        qtgLoop = ""
        IF qtgRun > 1 AND NOT qtgSkipIt THEN Note "passed on try " + qtN$(qtgRun) + " of " + qtN$(qtgRuns)
    ELSEIF qtgRun >= qtgRuns THEN
        qtgLoop = ""
        IF qtgRun > 1 THEN Note "failed on all " + qtN$(qtgRun) + " tries; this is the last"
    ELSE
        qtgRun = qtgRun + 1
        qtAgain
        IF waitSeconds > 0 THEN _DELAY waitSeconds
        TestRetry% = -1
    END IF
END FUNCTION

' Measures the code in a loop: runs it again and again for about seconds and
' notes how long one run takes.
'   DO WHILE TestBench("sorts 1000 names")
'       SortNames
'   LOOP
'   ExpectLess TestBenchTime, 0.001
FUNCTION TestBench% (title AS STRING, OPTIONAL seconds AS DOUBLE = 0.5)
    DIM t AS DOUBLE
    ' the checks of one run count
    IF qtgLeft > 0 _ANDALSO qtgLeftOf = qtgSerial _ANDALSO title = qtgLoopTitle THEN
        IF qtgBad = 0 THEN qtgLeft = qtgLeft - 1: qtgCheckN = 0: TestBench% = -1: EXIT FUNCTION
    END IF
    IF qtgLoop <> "bench" OR title <> qtgLoopTitle THEN
        qtgTimeN = 0
        TestBench% = qtStartLoop%("bench", title)
        qtgBatch = 1: qtgLong = seconds: qtgSpent = 0
    ELSEIF qtgBad > 0 OR qtgSkipIt THEN
        qtgLoop = "": qtgLeft = 0: qtgTimeN = 0
        EXIT FUNCTION
    ELSE
        ' The clock ticks in milliseconds, so a sample is a batch of runs that
        ' takes 20 of them or more.
        t = qtSince#(qtgBatchClock)
        IF t < 0.02 AND qtgTimeN = 0 AND qtgBatch < 500000000 THEN
            IF t < 0.002 THEN qtgBatch = qtgBatch * 10 ELSE qtgBatch = qtgBatch * 2
        ELSE
            qtgTimeN = qtgTimeN + 1
            REDIM _PRESERVE qtgTimes(1 TO qtgTimeN) AS DOUBLE
            qtgTimes(qtgTimeN) = t / qtgBatch
            qtgSpent = qtgSpent + t
        END IF
        IF qtgTimeN >= 3 AND (qtgSpent >= qtgLong OR qtgTimeN >= 10000) THEN
            qtgLoop = ""
            qtSortNumbers qtgTimes(), qtgTimeN
            IF qtgTiming THEN
                Note "median " + qtUnits$(TestBenchTime#("median")) + " a run (mean " + qtUnits$(TestBenchTime#("mean")) + ", min " + qtUnits$(TestBenchTime#("min")) + ", max " + qtUnits$(TestBenchTime#("max")) + ", sd " + qtUnits$(TestBenchTime#("sd")) + "; " + qtN$(qtgTimeN) + " samples of " + qtN$(qtgBatch) + qtPlural$(qtgBatch, " run)", " runs)")
            END IF
            EXIT FUNCTION
        END IF
        qtgCheckN = 0
        TestBench% = -1
    END IF
    qtgLeft = qtgBatch - 1: qtgLeftOf = qtgSerial
    qtgBatchClock = qtClock#
END FUNCTION

' What the last TestBench measured, in seconds for one run: "median", "mean",
' "min", "max" or "sd" (the standard deviation). 0 when nothing was measured.
FUNCTION TestBenchTime# (OPTIONAL which AS STRING = "median")
    DIM i AS LONG, m AS DOUBLE, d AS DOUBLE
    IF INSTR("|median|mean|min|max|sd|", "|" + LCASE$(which) + "|") = 0 THEN qtFail "TestBenchTime", "", "there is no time called " + qtShow$(which): EXIT FUNCTION
    IF qtgTimeN = 0 THEN EXIT FUNCTION
    FOR i = 1 TO qtgTimeN: m = m + qtgTimes(i): NEXT
    m = m / qtgTimeN
    SELECT CASE LCASE$(which)
        CASE "median": TestBenchTime# = (qtgTimes((qtgTimeN + 1) \ 2) + qtgTimes(qtgTimeN \ 2 + 1)) / 2
        CASE "mean": TestBenchTime# = m
        CASE "min": TestBenchTime# = qtgTimes(1)
        CASE "max": TestBenchTime# = qtgTimes(qtgTimeN)
        CASE "sd"
            FOR i = 1 TO qtgTimeN: d = d + (qtgTimes(i) - m) ^ 2: NEXT
            IF qtgTimeN > 1 THEN TestBenchTime# = SQR(d / (qtgTimeN - 1))
    END SELECT
END FUNCTION

'-------------------------------------------------------------------------------
' The module's own
'-------------------------------------------------------------------------------

' The cells of a row of a table, and how many.
FUNCTION qtCells& (cells AS STRING, p() AS STRING)
    DIM n AS LONG, i AS LONG
    n = qtSplit&(qtSwap$(cells, "\|", CHR$(1)), "|", p())
    FOR i = 1 TO n
        p(i) = qtSwap$(_TRIM$(p(i)), CHR$(1), "|")
        IF LEN(p(i)) >= 2 AND LEFT$(p(i), 1) = CHR$(34) AND RIGHT$(p(i), 1) = CHR$(34) THEN p(i) = MID$(p(i), 2, LEN(p(i)) - 2)
    NEXT
    qtCells& = n
END FUNCTION

SUB qtSortNumbers (a() AS DOUBLE, n AS LONG)
    DIM gap AS LONG, i AS LONG, j AS LONG, v AS DOUBLE
    gap = n \ 2
    DO WHILE gap > 0
        FOR i = gap + 1 TO n
            v = a(i)
            j = i
            DO WHILE j > gap
                IF a(j - gap) <= v THEN EXIT DO
                a(j) = a(j - gap)
                j = j - gap
            LOOP
            a(j) = v
        NEXT
        IF gap = 2 THEN gap = 1 ELSE gap = INT(gap / 2.2)
    LOOP
END SUB

' A short time: 12.3 us, 4.56 ms.
FUNCTION qtUnits$ (seconds AS DOUBLE)
    IF seconds >= 1 THEN
        qtUnits$ = qtFixed$(seconds, 2) + " s"
    ELSEIF seconds >= 0.001 THEN
        qtUnits$ = qtFixed$(seconds * 1000, 2) + " ms"
    ELSEIF seconds >= 0.000001 THEN
        qtUnits$ = qtFixed$(seconds * 1000000, 2) + " us"
    ELSE
        qtUnits$ = qtFixed$(seconds * 1000000000, 1) + " ns"
    END IF
END FUNCTION
