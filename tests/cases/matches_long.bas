' A failure of ExpectMatch or ExpectNoMatch shows only a part of a long text.
'$IMPORT:'qbtest_regex'
$CONSOLE:ONLY
TestTiming 0
Test "long texts"
ExpectMatch STRING$(5000, "a"), "b"
ExpectNoMatch STRING$(5000, "a") + "b7" + STRING$(5000, "a"), "b\d"
ExpectNoMatch STRING$(5000, "a"), "a+"
TestDone
