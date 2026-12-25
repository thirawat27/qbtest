'===============================================================================
' qbtest_regex ('$IMPORT:'qbtest_regex')
'===============================================================================
' ExpectMatch and ExpectNoMatch, checks for qbtest with regular expressions:
'
'   '$IMPORT:'qbtest_regex'
'   Test "the date"
'       ExpectMatch Today$, "^\d{4}-\d\d-\d\d$"
'   TestDone
'
' A module of its own, since it brings in the standard library's regex (Rust
' syntax: https://docs.rs/regex) and with it the names List, Dict and Set. It
' imports qbtest too.
'===============================================================================

'$IMPORT:'qbtest'
'$IMPORT:'regex'

' Passes when text, or a part of it, matches the regular expression pattern.
SUB ExpectMatch (text AS STRING, pattern AS STRING, OPTIONAL what AS STRING = "")
    DIM found AS LONG
    found = Regex_Test&(pattern, text)
    IF LastError$ <> "" THEN
        qtFail "ExpectMatch", what, "the pattern " + qtShow$(pattern) + " is wrong: " + LastError$
    ELSEIF found THEN
        qtPass
    ELSE
        qtFail "ExpectMatch", what, qtShort$(text) + " does not match " + qtShort$(pattern)
    END IF
END SUB

' Passes when no part of text matches the regular expression pattern.
SUB ExpectNoMatch (text AS STRING, pattern AS STRING, OPTIONAL what AS STRING = "")
    DIM found AS STRING
    found = Regex_Find$(pattern, text)
    IF LastError$ <> "" THEN
        qtFail "ExpectNoMatch", what, "the pattern " + qtShow$(pattern) + " is wrong: " + LastError$
    ELSEIF Regex_Pos& = 0 THEN
        qtPass
    ELSE
        qtFail "ExpectNoMatch", what, qtShort$(text, Regex_Pos&) + " matches " + qtShort$(pattern) + " at byte " + qtN$(Regex_Pos&) + ": " + qtShort$(found)
    END IF
END SUB
