# Reference

Every statement and function of qbtest. `[...]` may be left out. Names that start with `qt` are
the module's own and may change. The tests run in the order they are written.

## Modules

`'$IMPORT:'qbtest'` has what is under Tests, Settings and Output here, and the checks up to "More for
numbers and texts". Each of the others is imported by its own name, brings `qbtest` with it, and is named in its
section: `qbtest_checks`, `qbtest_json`, `qbtest_files`, `qbtest_image`, `qbtest_regex`,
`qbtest_loops`, `qbtest_random`, `qbtest_mock` and `qbtest_report`. `qbtest_all` is all of them but `qbtest_regex`. A
plain test does not wait for the compiler to read what it does not use. (`qbtest_tools` and `qbtest_saved`
are what they share, not for programs.)

Take care with an import that is missing. For most names it is an error of the compiler, but QBNex
takes a function without arguments (`TestFolder$`, `AnyFlag`) for a new variable, and one that takes
only numbers (`AnyInteger`) for an array: both are empty. With `OPTION _EXPLICIT` they are errors too.

## Tests

| | |
|---|---|
| `Test name$, [tags$]` | starts a test; it ends the test before. The checks after it belong to it. `tags$` are words to choose tests by: `"slow db"` |
| `TestBegin(name$, [tags$])` | the same as a function: 0 when the test is left out, so its code can be left out too with `IF` |
| `TestGroup title$, [tags$]` | a heading; the tests after it are called `title > name`, and have its tags too. `TestGroup ""` ends it |
| `TestDone [keepRunning]` | ends the last test, prints the summary, and ends the program with exit code 1 when a test failed, else 0. With `keepRunning` -1 the program goes on |
| `Skip reason$` | the test being run neither passes nor fails; its checks are not counted |
| `Note text$` | a line under the test; outside a test it is printed at once |
| `TestsFailed` | -1 when a test, or the one being run, failed; tests that are skipped, to do or left out by the filter do not count |
| `TestCount(what$)` | how many tests have ended: `"tests"`, `"passed"`, `"failed"`, `"skipped"`, `"todo"` or `"left out"`; or how many `"checks"` they had |
| `TestTodo reason$` | the test being run is known to fail: its failures are shown but do not count. When its checks all pass, it fails, so that the line is taken out. Without checks it is a test still to be written |
| `TestLimit seconds` | the test being run fails when it takes longer. It is not stopped. Outside a test: a limit for every test after it. 0 is none |
| `TestWith text$` | the failures after it say `with text$`, until the test ends: which round of a loop, for example |

"Outside a test" is before the first `Test`, or after a `TestGroup`: `TestGroup ""` ends the test
before it.

A check before the first `Test` belongs to a test called `(before the first Test)`. A test with
no checks passes and says `(no checks)`.

## Checks

Each takes a last, optional `what$`, printed with the failure.

| | passes when | the failure says |
|---|---|---|
| `Expect condition` | `condition` is not 0 | the condition is false |
| `ExpectFalse condition` | `condition` is 0 | the condition is true |
| `ExpectEqual got, want` | `got = want` | got 4 but wanted 5 |
| `ExpectNotEqual got, other` | `got <> other` | got 3, which it should not be |
| `ExpectNear got, want, [tolerance]` | `ABS(got - want) <= tolerance` (0.000001) | got 0.3 but wanted 0.4 (+/- 0.000001) |
| `ExpectBetween got, low, high` | `low <= got <= high` | got 11 but wanted 1 to 10 |
| `ExpectText got$, want$` | the bytes are the same | both texts, with `\n`, `\r`, `\t`, `\\` and `\xNN` for control characters, and the first byte that differs |
| `ExpectNotText got$, other$` | the texts differ | |
| `ExpectContains text$, part$` | `INSTR(text$, part$) > 0`, or `part$` is empty | |
| `ExpectStartsWith text$, part$` | `LEFT$(text$, LEN(part$)) = part$` | |
| `ExpectEndsWith text$, part$` | `RIGHT$(text$, LEN(part$)) = part$` | |
| `ExpectLike text$, pattern$` | `?` one character (a whole UTF-8 character, such as a Thai letter), `*` any number, `#` one digit; the rest must be equal | |
| `ExpectFile file$` | `_FILEEXISTS(file$)` | there is no file |
| `ExpectFileText file$, want$` | the bytes of the file are `want$` | as `ExpectText` |
| `ExpectError code, want` | `code = want` | no error, or which error it was |
| `Fail message$` | never | `message$` |

Numbers are compared as DOUBLE, so INTEGER, LONG, SINGLE and DOUBLE all work. `_INTEGER64` values
above 2^53 (9007199254740992) are rounded first: compare those with `Expect a = b`.

Of a text of more than 400 bytes a failure shows about 300: its start, or the part that differs.

### More for numbers and texts

In `qbtest_checks`.

| | passes when |
|---|---|
| `ExpectGreater got, limit` | `got > limit` |
| `ExpectLess got, limit` | `got < limit` |
| `ExpectPercent got, want, percent` | `got` is `want` give or take `percent` per cent of `want` |
| `ExpectOneOf got$, list$` | `got$` is one of the texts in `list$`, which are apart by `\|` |
| `ExpectEmpty text$`, `ExpectNotEmpty text$` | `text$` is `""`, or is not |
| `ExpectNotContains text$, part$` | `part$` is nowhere in `text$` |
| `ExpectCount text$, part$, times` | `part$` is there so many times |

### Lines and arrays

In `qbtest_checks`.

| | passes when |
|---|---|
| `ExpectLines got$, want$` | the lines are the same, whether they end with CR LF or LF. A failure shows the lines that differ with two around them: `-` was wanted, `+` was got |
| `ExpectTextLoose got$, want$, [ignore$]` | the texts are the same but for `ignore$`: `"case"` (of A to Z), `"space"` (how much white space is between words and at the ends), or `"case space"`, the default |

```text
ExpectLines #1:
  2 lines differ (- wanted, + got)
    1    "tea 10"
  - 2    "coffee 20"
  + 2    "coffee 25"
    3    "total"
```

| | passes when |
|---|---|
| `ExpectArray got, want, [tolerance]` | two arrays of numbers hold the same numbers |
| `ExpectNumbers got, list$, [tolerance]` | an array holds the numbers in `list$`: `"1, 2, 3"` |
| `ExpectSorted got, [order$]` | the numbers are in order: `"up"` (the default), `"down"`, `"strictly up"` or `"strictly down"` (no two the same) |
| `ExpectTextArray got$(), want$()` | two arrays hold the same texts |
| `ExpectTexts got$(), list$` | an array holds the texts in `list$`: `"Ann\|Bob"` |
| `ExpectTextsSorted got$(), [order$]` | the texts are in order, byte by byte |

Arrays of numbers are passed as a `_MEM`, which takes every type of number, and as many dimensions
as there are:

```basic
DIM scores(1 TO 3) AS LONG, m AS _MEM
m = _MEM(scores())
ExpectNumbers m, "10, 20, 30"
```

Failures count the numbers from 1, whatever the array starts with.

### JSON

In `qbtest_json`.

| | passes when |
|---|---|
| `ExpectJson got$, want$` | both are JSON (RFC 8259) that means the same. White space, the order of names in an object, and how a number or text is written do not count. A failure names the first value that differs |
| `ExpectJsonAt got$, path$, want$` | the value at `path$` of the JSON `got$` means the same as `want$`: `ExpectJsonAt j$, "user.tags[0]", "red"`. `want$` is JSON; a text may be without its quotes, and then `"5"` is both the number 5 and the text "5" |

```text
ExpectJson #2: user.tags[1]: got "x" but wanted "y"
```

### Files and folders

In `qbtest_files`.

| | passes when |
|---|---|
| `ExpectNoFile file$` | there is no file and no folder of that name |
| `ExpectFolder folder$`, `ExpectNoFolder folder$` | the folder is there, or is not |
| `ExpectSameFile got$, want$` | two files hold the same bytes |
| `ExpectSameFolder got$, want$` | two folders hold the same files, with the same bytes, and the same folders, all the way down |

### Pictures

In `qbtest_image`. A picture is an image handle (`_NEWIMAGE`, `_LOADIMAGE`), with 32-bit colours or a palette.

| | passes when |
|---|---|
| `ExpectImage got&, want&, [tolerance], [diffFile$]` | the size and every pixel are the same. Red, green, blue and alpha may each differ by `tolerance` (0 to 255). With `diffFile$` a failure saves a PNG picture: what differs is red |
| `ExpectPixel image&, x, y, colour~&, [tolerance]` | the pixel has that colour (`_RGB32`) |

### Saved results

`ExpectSnapshot` is in `qbtest_files`, `ExpectImageSnapshot` in `qbtest_image`.

| | |
|---|---|
| `ExpectSnapshot name$, text$` | passes when `text$` has the lines of the file `snapshots/name.txt` |
| `ExpectImageSnapshot name$, image&, [tolerance]` | the same for a picture, `snapshots/name.png`. A failure saves `name.got.png` and `name.diff.png` beside it |
| `TestSnapshots folder$` | another folder. Like every relative name, it starts from the current folder of the program |

A file that is not there is made, and the test passes with a note, unless `CI` is set in the
environment: then the test fails. With `QBTEST_UPDATE=1` files that differ are written again. A
test that is skipped or left out writes nothing.

### Regular expressions

`'$IMPORT:'qbtest_regex'` adds two checks, and brings in `qbtest` and the standard library's `regex`:

| | passes when |
|---|---|
| `ExpectMatch text$, pattern$` | `text$`, or a part of it, matches. `^` and `$` are its ends |
| `ExpectNoMatch text$, pattern$` | nothing in it matches |

## Tests that run more than once

Each is a loop `DO WHILE ...: LOOP` that starts a test. The checks after the loop, until the next
`Test`, belong to it too. The name must stay the same while the loop runs. A test that is left out
does not run at all.

### Tables

In `qbtest_loops`.

| | |
|---|---|
| `TestTable columns$` | starts a table: `"a \| b \| sum"` |
| `TestRow cells$` | adds a row. Spaces around a cell do not count: `" x "` in quotes keeps them. `\\|` is a `\|` in a cell |
| `TestTableFile file$` | a table from a text file: a line of columns, then a line for each row; empty lines do not count |
| `TestNext([name$])` | goes to the next row; 0 after the last. With a name every row is a test, and `{a}` in the name is the cell of column a. Without one the rows are part of the test being run, and failures show the row |
| `TestCell$(column$)`, `TestCellNumber(column$)` | the cell of the row, as text or as a number |

### Random data

In `qbtest_random`. `TestForAll(name$, [runs])` runs the test `runs` times (100) with other data. When a run fails, it
is run again with simpler data (up to 1000 times) until nothing simpler fails. So the test must do
the same every time it gets the same data.

| | |
|---|---|
| `AnyInteger&&(low, high)` | a whole number. The two ends, 0 and small numbers come more often. The simplest is the one nearest to 0. `low` and `high` are at most 2^62 from 0 |
| `AnyNumber#(low, high)` | a number with up to 6 digits after the point |
| `AnyText$([maxLen], [alphabet$])` | up to `maxLen` characters (20) of `alphabet$`: without one, letters, digits, punctuation, accents, Thai and an emoji, as UTF-8 |
| `AnyOf$(list$)` | one of the texts in `list$`, which are apart by `\|`; the first is the simplest |
| `AnyFlag` | -1 or 0 |
| `TestSeed seed` | the same seed gives the same data, for each test on its own. Without it every run of the program has another one, and failures show it |

They work in every test. Outside `TestForAll` a failure shows the seed but looks for nothing
simpler. `RND` is not touched.

### Tries and speed

In `qbtest_loops`.

| | |
|---|---|
| `TestRetry(name$, [tries], [waitSeconds])` | runs the test until it passes, at most `tries` times (3). Only the last try counts |
| `TestBench(name$, [seconds])` | runs the lines again and again for about `seconds` (0.5; at least 3 samples), and notes the time of one run. The time of the loop itself, well below a microsecond, is in it |
| `TestBenchTime([which$])` | the seconds one run took: `"median"` (the default), `"mean"`, `"min"`, `"max"` or `"sd"` (standard deviation) |

## Help for tests

What these make or change is removed or put back when the test ends, and before the next run of
`TestForAll` or `TestRetry`. Outside a test it stays until `TestDone`. A program that a runtime error
stops leaves its folder (`qbtest-...`) in the computer's folder for temporary files.

`TestFolder$`, `TestFile$` and `TestRun` with what belongs to it are in `qbtest_files`, the others in
`qbtest_mock`.

| | |
|---|---|
| `TestFolder$` | an empty folder of the test |
| `TestFile$(name$, [text$])` | makes a file in that folder and gives its whole name. `name$` may have folders in it |
| `TestEnv name$, value$` | sets an environment variable. One that was not set is empty after it |
| `TestClock moment$` | sets the clock of the program (`DATE$`, `TIME$`, `TIMER`; not the computer's) to `"2028-02-29 23:59:58"`; the time may be left out. It runs on from there. After it the real time can be up to half a second off |
| `TestClockAdd seconds` | moves that clock on, or back, by whole seconds |
| `TestCall name$, [args$]` | writes down a call: for a procedure that stands in for a real one |
| `TestCalls(name$)`, `TestCallArgs$(name$, n)` | how many calls there were in this test, and the `args$` of the nth |
| `ExpectCalled name$, [times]` | passes when there were `times` calls; without `times`, at least one |
| `ExpectCalledWith name$, args$` | passes when one of the calls had these `args$` |
| `TestRun command$, [input$]` | runs a command line with the system's shell and waits for it; it reads `input$` as its keyboard. Never build `command$` from text you do not trust |
| `TestRunOutput$`, `TestRunErrors$` | what it printed, and what it wrote to standard error |
| `TestRunCode`, `TestRunTime` | its exit code, and the seconds it took |

## Settings

A setting in the environment counts from the first statement of qbtest on; the statement, when the
program has it, comes after and wins.

| | environment | |
|---|---|---|
| `TestFilter word$` | `QBTEST_FILTER=word` | counts only the tests whose names contain `word` (any letter case). The code of the others still runs (but see `TestBegin`) |
| `TestTags tags$` | `QBTEST_TAGS="db -slow"` | counts only the tests with one of these tags, and none of those with a `-` |
| `TestFormat style$` | `QBTEST_FORMAT=tap` | `"tap"`: Test Anything Protocol, version 13. `"quiet"`: only failures and the summary. `"github"`: text, and an `::error` line for each failure, which GitHub Actions shows as an annotation. `"text"` is the default |
| `TestReport files$` | `QBTEST_REPORT=results.xml` | `TestDone` writes the results to a file: JUnit XML (`.xml`), JSON (`.json`) or TAP (`.tap`). Several are apart by `;`. When one cannot be written, the exit code is 1. In `qbtest_report`: `QBTEST_REPORT` without that import is a failure too |
| `TestFailFast -1` | `QBTEST_FAILFAST=1` | the first test that fails ends the program, with the summary |
| `TestSlowest n` | `QBTEST_SLOWEST=5` | lists the slowest tests after the summary (`qbtest_report`) |
| `TestColor -1` | `QBTEST_COLOR=1` | colours, for a console that knows ANSI colours. `NO_COLOR` wins over `TestColor`, `QBTEST_COLOR` over `NO_COLOR` |
| `TestSeed n` | `QBTEST_SEED=n` | the seed of random data (`qbtest_random`) |
| `TestSnapshots folder$` | `QBTEST_UPDATE=1` | the folder of saved results (`qbtest_files`); writes them again |
| | `QBTEST_LIST=1` | prints the names of the tests and counts nothing. The code of a plain `Test` still runs |
| `TestTiming 0` | | no times in the output |

## Output

The results go to the console when the program has one, also when it draws in a window or on a
picture (`_DEST` stays as it was). So give a program with a window a `$CONSOLE`; without one the
results go where `PRINT` goes.

Text, the default:

```text
Cart
  ok    Cart > adds an item
  FAIL  Cart > total
        ExpectEqual #2 (the total): got 25 but wanted 30
  skip  Cart > coupons (not ready)

Failed:
  Cart > total
3 tests: 1 passed, 1 failed, 1 skipped (3 checks, 0.02 s)
```

A test that takes 0.1 s or more shows its time. TAP:

```text
TAP version 13
ok 1 - Cart > adds an item
not ok 2 - Cart > total
# ExpectEqual #2 (the total): got 25 but wanted 30
ok 3 - Cart > coupons # SKIP not ready
1..3
```

A `#` in the name of a test is written `\#`, so it is not read as a directive. A test to do is
`not ok ... # TODO reason`.

JUnit XML has a `testsuite` for each group (`tests` for the tests without one), and a test to do is
`skipped`. JSON:

```text
{
  "summary": {"tests": 2, "passed": 1, "failed": 1, "skipped": 0, "todo": 0, "leftOut": 0, "checks": 3, "seconds": 0.021},
  "tests": [
    {"name": "adds an item", "group": "Cart", "status": "passed", "reason": "", "checks": 1, "seconds": 0.001, "output": ""},
    {"name": "total", "group": "Cart", "status": "failed", "reason": "", "checks": 2, "seconds": 0.002, "output": "ExpectEqual #2 (the total): got 25 but wanted 30"}
  ]
}
```
