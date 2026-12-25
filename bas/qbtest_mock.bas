'===============================================================================
' qbtest_mock ('$IMPORT:'qbtest_mock')
'===============================================================================
' Stand-ins for qbtest, put back at the end of the test:
'   the clock: TestClock, TestClockAdd
'   the environment: TestEnv
'   calls of a procedure that stands in for a real one: TestCall, TestCalls,
'   TestCallArgs, ExpectCalled, ExpectCalledWith
'===============================================================================

'$IMPORT:'qbtest'
'$IMPORT:'qbtest_tools'

DIM SHARED qtgCallN AS LONG, qtgCallsOf AS LONG
REDIM SHARED qtgCallName(1 TO 1) AS STRING, qtgCallArgs(1 TO 1) AS STRING

' Sets the clock that DATE$, TIME$ and TIMER read in this program (not the
' computer's) until the end of the test: TestClock "2028-02-29 23:59:58". It
' runs on from there. Outside a test: until TestDone.
SUB TestClock (moment AS STRING)
    DIM y AS LONG, m AS LONG, d AS LONG, s AS LONG, t AS STRING
    t = _TRIM$(moment)
    IF LEN(t) = 10 THEN t = t + " 00:00:00"
    IF LEN(t) = 16 THEN t = t + ":00"
    IF qtLike(t, "####-##-## ##:##:##") THEN
        y = VAL(LEFT$(t, 4)): m = VAL(MID$(t, 6, 2)): d = VAL(MID$(t, 9, 2))
        s = VAL(MID$(t, 12, 2)) * 3600 + VAL(MID$(t, 15, 2)) * 60 + VAL(MID$(t, 18, 2))
        IF y >= 1980 AND y <= 2099 AND m >= 1 AND m <= 12 AND VAL(MID$(t, 12, 2)) < 24 AND VAL(MID$(t, 15, 2)) < 60 AND VAL(MID$(t, 18, 2)) < 60 THEN
            IF d >= 1 _ANDALSO qtDate$(qtDays&(y, m, d)) = LEFT$(t, 10) THEN
                qtSetClock qtDays&(y, m, d) * 86400# + s
                EXIT SUB
            END IF
        END IF
    END IF
    qtFail "TestClock", "", qtShow$(moment) + " is not a time from 1980 to 2099 such as 2028-02-29 23:59:58"
END SUB

' Moves the clock of TestClock on by seconds (or back, below 0), without
' waiting.
SUB TestClockAdd (seconds AS DOUBLE)
    DIM t AS DOUBLE
    t = INT(qtMoment# + seconds + 0.5)
    IF t < qtDays&(1980, 1, 1) * 86400# OR t >= qtDays&(2100, 1, 1) * 86400# THEN
        qtFail "TestClockAdd", "", "the clock goes from 1980 to 2099"
    ELSE
        qtSetClock t
    END IF
END SUB

' Sets an environment variable until the end of the test (outside a test:
' until TestDone).
SUB TestEnv (variable AS STRING, value AS STRING)
    IF variable = "" OR INSTR(variable, "=") > 0 THEN qtFail "TestEnv", "", qtShow$(variable) + " is not the name of a variable": EXIT SUB
    qtUndoLater "E" + variable + "=" + ENVIRON$(variable)
    ENVIRON variable + "=" + value
END SUB

' Writes down a call, for ExpectCalled: put it in a procedure that stands in
' for a real one (that sends mail, say). args is what it was called with.
SUB TestCall (proc AS STRING, OPTIONAL args AS STRING = "")
    DIM n AS LONG
    IF qtgCallsOf <> qtgSerial THEN qtgCallN = 0: qtgCallsOf = qtgSerial
    n = qtgCallN
    qtAddText qtgCallArgs(), n, args
    qtAddText qtgCallName(), qtgCallN, proc
END SUB

' How often TestCall was called for proc in this test.
FUNCTION TestCalls& (proc AS STRING)
    DIM i AS LONG, n AS LONG
    IF qtgCallsOf <> qtgSerial THEN qtgCallN = 0
    FOR i = 1 TO qtgCallN
        IF qtgCallName(i) = proc THEN n = n + 1
    NEXT
    TestCalls& = n
END FUNCTION

' The args of call number index (1 is the first) of proc in this test; ""
' when there was no such call.
FUNCTION TestCallArgs$ (proc AS STRING, index AS LONG)
    DIM i AS LONG, n AS LONG
    IF qtgCallsOf <> qtgSerial THEN qtgCallN = 0
    FOR i = 1 TO qtgCallN
        IF qtgCallName(i) = proc THEN
            n = n + 1
            IF n = index THEN TestCallArgs$ = qtgCallArgs(i): EXIT FUNCTION
        END IF
    NEXT
END FUNCTION

' Passes when TestCall was called for proc in this test: at least once, or as
' often as times says (0 is never).
SUB ExpectCalled (proc AS STRING, OPTIONAL times AS LONG = -1, OPTIONAL what AS STRING = "")
    DIM n AS LONG, why AS STRING
    n = TestCalls&(proc)
    IF n = times OR (times < 0 AND n > 0) THEN qtPass: EXIT SUB
    why = proc + " was called " + qtTimes$(n) + " but wanted "
    IF times < 0 THEN why = why + "a call" ELSE why = why + qtTimes$(times)
    qtFail "ExpectCalled", what, why + qtCallList$(proc)
END SUB

' Passes when one of the calls of proc in this test had these args.
SUB ExpectCalledWith (proc AS STRING, args AS STRING, OPTIONAL what AS STRING = "")
    DIM i AS LONG
    IF qtgCallsOf <> qtgSerial THEN qtgCallN = 0
    FOR i = 1 TO qtgCallN
        IF qtgCallName(i) = proc AND qtgCallArgs(i) = args THEN qtPass: EXIT SUB
    NEXT
    qtFail "ExpectCalledWith", what, "no call of " + proc + " with " + qtShort$(args) + qtCallList$(proc)
END SUB

'-------------------------------------------------------------------------------
' The module's own
'-------------------------------------------------------------------------------

FUNCTION qtCallList$ (proc AS STRING)
    DIM s AS STRING, i AS LONG, n AS LONG
    FOR i = 1 TO qtgCallN
        IF qtgCallName(i) = proc THEN
            n = n + 1
            IF n <= 10 THEN s = s + CHR$(10) + "call " + qtN$(n) + ": " + qtShort$(qtgCallArgs(i))
        END IF
    NEXT
    IF n > 10 THEN s = s + CHR$(10) + "... and " + qtN$(n - 10) + " more"
    IF n = 0 THEN s = "; it was not called"
    qtCallList$ = s
END FUNCTION

' TIME$ takes whole seconds only, and moment has no more.
SUB qtSetClock (moment AS DOUBLE)
    DIM now AS DOUBLE, d AS LONG
    now = qtMoment#
    d = INT(now / 86400)
    IF NOT qtgFake THEN qtgToday = DATE$: qtgTomorrow = qtUsDate$(d + 1): qtgRealAt = now - d * 86400# - qtgShift - 1
    qtgShift = qtgShift + moment - now
    qtgFake = -1
    qtUndoLater "C"
    d = INT(moment / 86400)
    DATE$ = qtUsDate$(d)
    qtSetTime moment - d * 86400#
END SUB

' That day as DATE$ takes it: mm-dd-yyyy.
FUNCTION qtUsDate$ (days AS LONG)
    qtUsDate$ = MID$(qtDate$(days), 6, 5) + "-" + LEFT$(qtDate$(days), 4)
END FUNCTION

' Seconds since 1 January 1970 on the clock of the program.
FUNCTION qtMoment#
    DIM d AS STRING, c AS STRING, t AS DOUBLE
    ' TIMER and DATE$ can be on different sides of midnight for a moment: read
    ' them until they agree
    DO
        d = DATE$
        c = TIME$
        t = TIMER(.001)
    LOOP UNTIL d = DATE$ AND INT(t) = VAL(LEFT$(c, 2)) * 3600& + VAL(MID$(c, 4, 2)) * 60 + VAL(RIGHT$(c, 2))
    qtMoment# = qtDays&(VAL(MID$(d, 7, 4)), VAL(LEFT$(d, 2)), VAL(MID$(d, 4, 2))) * 86400# + t
END FUNCTION

' Days from 1 January 1970 to a date.
FUNCTION qtDays& (y AS LONG, m AS LONG, d AS LONG)
    DIM a AS LONG, b AS LONG
    a = y: b = m
    IF b <= 2 THEN a = a - 1: b = b + 12
    qtDays& = 365 * a + a \ 4 - a \ 100 + a \ 400 + (153 * (b - 3) + 2) \ 5 + d - 1 - 719468
END FUNCTION

' The date (yyyy-mm-dd) so many days after 1 January 1970.
FUNCTION qtDate$ (days AS LONG)
    DIM y AS LONG, m AS LONG
    y = 1970 + INT(days / 366)
    DO WHILE qtDays&(y + 1, 1, 1) <= days: y = y + 1: LOOP
    m = 1
    DO WHILE m < 12
        IF qtDays&(y, m + 1, 1) > days THEN EXIT DO
        m = m + 1
    LOOP
    qtDate$ = qtN$(y) + "-" + RIGHT$("0" + qtN$(m), 2) + "-" + RIGHT$("0" + qtN$(days - qtDays&(y, m, 1) + 1), 2)
END FUNCTION
