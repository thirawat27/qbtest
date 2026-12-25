'===============================================================================
' qbtest_saved ('$IMPORT:'qbtest_saved')
'===============================================================================
' What qbtest_checks, qbtest_files and qbtest_image share: TestSnapshots, the
' files of saved results, and the difference of two texts line by line. Each of
' them brings it in; programs do not import this one.
'===============================================================================

'$IMPORT:'qbtest'
'$IMPORT:'qbtest_tools'

DIM SHARED qtgSnap AS STRING

' The folder that holds the files of ExpectSnapshot ("snapshots" is the default).
SUB TestSnapshots (folder AS STRING)
    qtgSnap = folder
END SUB

'-------------------------------------------------------------------------------
' The module's own
'-------------------------------------------------------------------------------

FUNCTION qtSnapFolder$
    IF qtgSnap = "" THEN qtSnapFolder$ = "snapshots" ELSE qtSnapFolder$ = qtgSnap
END FUNCTION

' Whether a snapshot check is to go on: not in a test that is left out or
' skipped (it must write nothing), and not with a name that is no file name.
FUNCTION qtSnapReady% (kind AS STRING, snapshot AS STRING, what AS STRING)
    DIM i AS LONG, bad AS LONG
    qtOpen
    IF qtgCounted = 0 OR qtgSkipIt <> 0 THEN EXIT FUNCTION
    bad = (snapshot = "" OR LEFT$(snapshot, 1) = "." OR LEN(snapshot) > 200)
    FOR i = 1 TO LEN(snapshot)
        IF ASC(snapshot, i) < 32 OR INSTR("/\:*?<>|" + CHR$(34), MID$(snapshot, i, 1)) > 0 THEN bad = -1
    NEXT
    IF bad THEN qtFail kind, what, qtShow$(snapshot) + " cannot be the name of a file": EXIT FUNCTION
    qtSnapReady% = -1
END FUNCTION

' Whether a snapshot is written: a new one (but not in CI), or with
' QBTEST_UPDATE.
FUNCTION qtSnapWrites% (there AS LONG)
    IF qtIsOn%("QBTEST_UPDATE") THEN
        qtSnapWrites% = -1
    ELSEIF NOT there THEN
        qtSnapWrites% = NOT qtIsOn%("CI")
    END IF
END FUNCTION

' The lines that differ between two texts, with two lines around them; "" when
' the lines are the same.
FUNCTION qtDiff$ (got AS STRING, want AS STRING)
    DIM gn AS LONG, wn AS LONG, head AS LONG, tail AS LONG, a AS LONG, b AS LONG
    REDIM g(1 TO 1) AS STRING, w(1 TO 1) AS STRING, gc(1 TO 1) AS LONG, wc(1 TO 1) AS LONG
    DIM i AS LONG, j AS LONG, n AS LONG, r AS STRING, k AS LONG, near AS LONG
    REDIM t(0, 0) AS INTEGER, kind(1 TO 1) AS STRING, at(1 TO 1) AS LONG
    DIM shown AS LONG, changed AS LONG, gap AS LONG, s AS STRING, alike AS LONG, s2 AS STRING
    IF got = want THEN EXIT FUNCTION
    s = qtLf$(got): s2 = qtLf$(want)
    IF s = s2 THEN EXIT FUNCTION
    gn = qtSplit&(s, CHR$(10), g())
    wn = qtSplit&(s2, CHR$(10), w())
    ' the same lines at the start and at the end
    DO WHILE head < gn AND head < wn
        IF g(head + 1) <> w(head + 1) THEN EXIT DO
        head = head + 1
    LOOP
    DO WHILE tail < gn - head AND tail < wn - head
        IF g(gn - tail) <> w(wn - tail) THEN EXIT DO
        tail = tail + 1
    LOOP
    a = gn - head - tail: b = wn - head - tail
    ' the longest row of lines that both have in between; not looked for in very
    ' long texts, which would take too much memory
    IF CDBL(a) * b <= 4000000 THEN
        REDIM t(0 TO a, 0 TO b) AS INTEGER
        ' a number for each line: numbers are faster to compare
        REDIM gc(0 TO a) AS LONG, wc(0 TO b) AS LONG
        FOR i = 0 TO a - 1: gc(i) = qtLineCode&(g(head + i + 1)): NEXT
        FOR j = 0 TO b - 1: wc(j) = qtLineCode&(w(head + j + 1)): NEXT
        FOR i = a - 1 TO 0 STEP -1
            k = gc(i)
            FOR j = b - 1 TO 0 STEP -1
                IF k = wc(j) _ANDALSO g(head + i + 1) = w(head + j + 1) THEN
                    t(i, j) = t(i + 1, j + 1) + 1
                ELSEIF t(i + 1, j) > t(i, j + 1) THEN
                    t(i, j) = t(i + 1, j)
                ELSE
                    t(i, j) = t(i, j + 1)
                END IF
            NEXT
        NEXT
    ELSE
        REDIM t(0, 0) AS INTEGER
    END IF
    ' every line in order: " " both have it, "-" only want, "+" only got
    REDIM kind(1 TO a + b + 6) AS STRING, at(1 TO a + b + 6) AS LONG
    FOR i = head - 1 TO head
        IF i >= 1 THEN n = n + 1: kind(n) = " ": at(n) = i
    NEXT
    i = 0: j = 0
    DO WHILE i < a OR j < b
        n = n + 1
        IF i >= a THEN
            k = 1
        ELSEIF j >= b THEN
            k = 2
        ELSEIF UBOUND(t) = 0 THEN
            k = 1
        ELSEIF g(head + i + 1) = w(head + j + 1) THEN
            k = 0
        ELSEIF t(i, j + 1) >= t(i + 1, j) THEN
            k = 1
        ELSE
            k = 2
        END IF
        IF k = 0 THEN i = i + 1: j = j + 1: kind(n) = " ": at(n) = head + i
        IF k = 1 THEN j = j + 1: kind(n) = "-": at(n) = head + j: changed = changed + 1
        IF k = 2 THEN i = i + 1: kind(n) = "+": at(n) = head + i: changed = changed + 1
    LOOP
    FOR i = gn - tail + 1 TO gn - tail + 2
        IF i <= gn THEN n = n + 1: kind(n) = " ": at(n) = i
    NEXT
    r = qtN$(changed) + qtPlural$(changed, " line differs", " lines differ") + " (- wanted, + got)"
    FOR k = 1 TO n
        near = 0
        FOR i = k - 2 TO k + 2
            IF i >= 1 AND i <= n THEN
                IF kind(i) <> " " THEN near = -1
            END IF
        NEXT
        IF near THEN
            IF shown >= 40 THEN r = r + CHR$(10) + "... and more": EXIT FOR
            IF gap THEN r = r + CHR$(10) + "  ..."
            gap = 0
            ' of many lines of one kind, the first 10
            alike = alike + 1
            IF k = 1 THEN
                alike = 1
            ELSEIF kind(k) <> kind(k - 1) THEN
                alike = 1
            END IF
            IF alike <= 10 THEN
                shown = shown + 1
                IF kind(k) = "-" THEN s = w(at(k)) ELSE s = g(at(k))
                i = 1
                IF LEN(s) > 400 AND kind(k) <> " " AND at(k) <= gn AND at(k) <= wn THEN i = qtFirstByte&(g(at(k)), w(at(k)))
                r = r + CHR$(10) + kind(k) + " " + LEFT$(qtN$(at(k)) + "    ", 5) + qtShort$(s, i)
            ELSEIF kind(k + 1) <> kind(k) THEN
                r = r + CHR$(10) + kind(k) + " ... " + qtN$(alike - 10) + " more"
            END IF
        ELSEIF shown > 0 THEN
            gap = -1
        END IF
    NEXT
    qtDiff$ = r
END FUNCTION

' A number made from all the bytes of a line; other lines seldom have the same.
FUNCTION qtLineCode& (text AS STRING)
    DIM i AS LONG, h AS _INTEGER64
    FOR i = 1 TO LEN(text): h = (h * 257 + ASC(text, i)) AND 1073741823: NEXT
    qtLineCode& = h
END FUNCTION
