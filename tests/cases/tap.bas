' TAP output, a filter, and TestDone that goes on.
'$IMPORT:'qbtest'
$CONSOLE:ONLY
TestFormat "tap"
TestFilter "cart"
Test "cart adds an item"
    ExpectEqual 1, 1
Test "cart total"
    ExpectText "10", "11", "total"
Test "login"
    ExpectEqual 1, 2
Test "cart is empty at first"
    Skip "later"
TestDone -1
PRINT "after TestDone"
SYSTEM
