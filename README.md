# qbtest

Unit tests for [QBNex](https://github.com/thirawat27/QBNex) programs and packages, as plain
BASIC statements: checks for numbers, text, arrays, JSON, files, pictures and errors; tables of
cases, random data that shrinks to the simplest failure, saved results, retries, time limits and
speed; a summary, an exit code that CI understands, and TAP, JUnit XML and JSON results. Written
entirely in QBNex BASIC: no native library, the same on Windows, Linux and macOS.

[ภาษาไทย](README.th.md)

```basic
'$IMPORT:'qbtest'
$CONSOLE:ONLY

Test "adds two numbers"
    ExpectEqual Add(2, 3), 5
    ExpectEqual Add(-1, 1), 0

Test "greets by name"
    ExpectText Greet$("Ann"), "Hello, Ann!"

TestDone
'$INCLUDE:'mycode.bm'
```

`Test` starts a test, and the checks after it belong to it until the next `Test`. `TestDone`
prints the result and ends the program with exit code 1 when a test failed, or 0 when all
passed. Do not leave it out: without it the exit code is 0 even when a test failed, and the last
test is not shown:

```text
  ok    adds two numbers
  FAIL  greets by name
        ExpectText #1:
          got    "Hello, Ann"
          wanted "Hello, Ann!"
          they differ at byte 11

Failed:
  greets by name
2 tests: 1 passed, 1 failed (3 checks, 0.01 s)
```

## Install

```sh
qbit install qbtest          # from the registry
qbit install ./qbtest        # or from a copy of this repository
```

## Showcase

What [`money_test`](examples/money_test.bas) prints:

```text
Baht
  ok    Baht > writes thousands with commas
  ok    Baht > rounds to satang
  ok    Baht > keeps the minus sign

VAT
  ok    VAT > adds seven per cent
  ok    a missing file is error 53

5 tests: 5 passed (9 checks, 0 s)
```

## Example

[examples/money_test.bas](examples/money_test.bas) tests the functions of
[examples/money.bm](examples/money.bm):

```sh
cd examples
qb run money_test.bas
```

[examples/tour_test.bas](examples/tour_test.bas) shows the rest: a table of cases, random data,
a clock of its own, files that go away, calls that are written down, and measuring speed.

[examples/text_test.bas](examples/text_test.bas) tests functions that make text, with random text and a
long result that is kept in a file, and [examples/picture_test.bas](examples/picture_test.bas) tests drawing
and arrays, without a window.

[examples/invoice_test.bas](examples/invoice_test.bas) tests code that uses other packages. It needs
them too: `qbit install siamtext codemark clockwork`. qbtest itself uses no package, and works beside
all of them: `TestClock` also sets the day for `ThaiToday$` of siamtext and the jobs of clockwork.

## Checks

`'$IMPORT:'qbtest'` has the checks of the first table of checks below. The rest is in modules of its own, so that a
plain test compiles fast; import those you use, or all of them with `'$IMPORT:'qbtest_all'`:

| module | |
|---|---|
| `qbtest_checks` | more checks for numbers and texts; lines and arrays |
| `qbtest_json` | JSON |
| `qbtest_regex` | regular expressions (not in `qbtest_all`: it brings in the names of the standard library's `regex`) |
| `qbtest_files` | files and folders, saved results, running programs |
| `qbtest_image` | pictures |
| `qbtest_loops` | tables of cases, retries, speed |
| `qbtest_random` | random data |
| `qbtest_mock` | a clock, the environment, calls that are written down |
| `qbtest_report` | results in a file, the slowest tests |

Each imports `qbtest` itself.

Every check takes a last, optional `what$` that is printed when it fails:
`ExpectEqual total, 30, "the total of the cart"`.

| | passes when |
|---|---|
| `Expect condition` | the condition is true (not 0) |
| `ExpectFalse condition` | it is 0 |
| `ExpectEqual got, want` | the numbers are equal |
| `ExpectNotEqual got, other` | they are not |
| `ExpectNear got, want, [tolerance]` | they are equal give or take `tolerance` (default 0.000001): for SINGLE and DOUBLE |
| `ExpectBetween got, low, high` | `low <= got <= high` |
| `ExpectText got$, want$` | the texts are equal, byte for byte; a failure shows where they differ |
| `ExpectNotText got$, other$` | they are not |
| `ExpectContains text$, part$` | `part$` is in `text$` |
| `ExpectStartsWith text$, part$`, `ExpectEndsWith text$, part$` | |
| `ExpectLike text$, pattern$` | `?` is any character, `*` any number of them, `#` a digit |
| `ExpectFile file$` | the file is there |
| `ExpectFileText file$, want$` | the file holds exactly `want$` |
| `ExpectError code, want` | `code` (from `CATCH`) is the error `want` |
| `Fail message$` | never: fails the test |

| in a module | passes when | |
|---|---|---|
| `ExpectGreater got, limit`, `ExpectLess got, limit` | `got > limit`, `got < limit` | `qbtest_checks` |
| `ExpectPercent got, want, percent` | they are equal give or take so many per cent | `qbtest_checks` |
| `ExpectOneOf got$, "red\|green"` | it is one of the texts in the list | `qbtest_checks` |
| `ExpectTextLoose got$, want$` | they are equal but for letter case and white space | `qbtest_checks` |
| `ExpectLines got$, want$` | the lines are equal; a failure shows only the lines that differ | `qbtest_checks` |
| `ExpectJson got$, want$` | both are JSON that means the same; a failure says where: `user.tags[1]`. `ExpectJsonAt got$, "user.name", "Ann"` checks one value | `qbtest_json` |
| `ExpectNumbers m, "1, 2, 3"`, `ExpectSorted m` | an array holds these numbers, or is in order (`m = _MEM(a())`) | `qbtest_checks` |
| `ExpectTexts names$(), "Ann\|Bob"` | an array holds these texts | `qbtest_checks` |
| `ExpectSameFile`, `ExpectSameFolder`, `ExpectFolder`, `ExpectNoFile` | two files or folders are equal, or are there or not | `qbtest_files` |
| `ExpectImage got&, want&, [tolerance], [diffFile$]` | two pictures are equal; saves a picture of the difference | `qbtest_image` |
| `ExpectSnapshot name$, text$` | the text is what it was the last time | `qbtest_files` |
| `ExpectMatch text$, pattern$` | it matches the regular expression | `qbtest_regex` |

There are more in the [reference](docs/reference.md).

## Errors

A runtime error stops a QBNex program. To test that code raises one, catch it with `TRY`:

```basic
Test "a missing file is error 53"
    e = 0
    TRY
        OPEN "nothing.txt" FOR INPUT AS #1
    CATCH e
    END TRY
    ExpectError e, 53
```

`e = 0` matters: when there is no error, `e` keeps the number of the error before.

## Many cases, random data, speed

These are loops, and the lines between `DO` and `LOOP` are the test:

```basic
'$IMPORT:'qbtest'
'$IMPORT:'qbtest_checks'
'$IMPORT:'qbtest_loops'
'$IMPORT:'qbtest_random'

' every row is a test
TestTable "a | b | sum"
TestRow "2 | 3 | 5"
TestRow "-1 | 1 | 0"
DO WHILE TestNext("adds {a} and {b}")
    ExpectEqual Add(TestCellNumber("a"), TestCellNumber("b")), TestCellNumber("sum")
LOOP

' 100 runs with other data
DO WHILE TestForAll("the order does not matter")
    a = AnyInteger(-1000, 1000): b = AnyInteger(-1000, 1000)
    ExpectEqual Add(a, b), Add(b, a)
LOOP

' up to 3 tries
DO WHILE TestRetry("the server answers", 3)
    Expect ServerAnswers
LOOP

' measures one run of the lines
DO WHILE TestBench("adding")
    c = Add(1, 2)
LOOP
ExpectLess TestBenchTime, 0.001
```

When a run of `TestForAll` fails, qbtest looks for the simplest data that still fails, and says how
to get the same data again:

```text
  FAIL  small enough
        ExpectLess #1: got 1234 but wanted less than 1234
        fails for: AnyInteger 1234
        (run 1 of 100, then made simpler 13 times; QBTEST_SEED=2026 gives the same)
```

`AnyInteger`, `AnyNumber`, `AnyText`, `AnyOf` and `AnyFlag` work in every test.

## Setting up and cleaning up

What these make or change goes away or is put back at the end of the test:

| | | |
|---|---|---|
| `TestFolder$` | a new empty folder for the test | `qbtest_files` |
| `TestFile$("a.txt", "text")` | makes a file in it, and gives its whole name | `qbtest_files` |
| `TestEnv "HOME", "x"` | sets an environment variable | `qbtest_mock` |
| `TestClock "2028-02-29 23:59:58"`, `TestClockAdd 60` | sets what `DATE$`, `TIME$` and `TIMER` read in the program | `qbtest_mock` |
| `TestCall "SendMail", args$` | writes down a call in a procedure that stands in for the real one; then `ExpectCalled "SendMail", 1` | `qbtest_mock` |
| `TestRun "mytool --version"` | runs a program; then check `TestRunOutput`, `TestRunErrors`, `TestRunCode` and `TestRunTime` | `qbtest_files` |

A check that fails does not stop the test, so clean-up lines of your own at the end of a test always
run.

## Saved results

`ExpectSnapshot "bill", Bill$` keeps the text in `snapshots/bill.txt` at the first run, and compares
with it from then on. After a change that is right, `QBTEST_UPDATE=1 qb run tests.bas` writes the
files again; look at what changed before you commit them. Where `CI` is set, a missing file is a
failure. It is in `qbtest_files`; `ExpectImageSnapshot`, in `qbtest_image`, does the same for a
picture.

## More

| | |
|---|---|
| `TestGroup "Cart"` | a heading; the names of the tests after it start with `Cart > ` |
| `Skip "reason"` | leaves the test being run out: it neither passes nor fails |
| `Note "text"` | a line printed under the test |
| `TestsFailed` | -1 when a test failed so far |
| `TestDone -1` | prints the summary and goes on, without ending the program |
| `TestTiming 0` | no times in the output, so it is the same at every run |
| `TestFilter "cart"` | counts only the tests whose names contain `cart` |
| `TestFormat "tap"` | [TAP](https://testanything.org) for other tools; also `"quiet"` and `"github"` |
| `TestTodo "issue 12"` | the test is known to fail: it does not count, until it passes |
| `TestLimit 0.5` | the test fails when it takes longer |
| `TestWith "i =" + STR$(i)` | failures after it say so |
| `Test "name", "slow db"` | tags, for `QBTEST_TAGS` |
| `TestReport "results.xml"` | writes the results to a file: `.xml` (JUnit), `.json` or `.tap`; in `qbtest_report` |

The environment can set these without a change to the program:

```sh
QBTEST_FILTER=cart qb run tests.bas          # tests with cart in the name
QBTEST_TAGS="db -slow" qb run tests.bas      # tests with the tag db, and not slow
QBTEST_FORMAT=tap qb run tests.bas           # tap, quiet or github
QBTEST_REPORT=results.xml qb run tests.bas   # needs qbtest_report
QBTEST_FAILFAST=1 qb run tests.bas           # stop at the first failure
QBTEST_SLOWEST=5 qb run tests.bas            # list the slowest tests; needs qbtest_report
QBTEST_LIST=1 qb run tests.bas               # only the names
QBTEST_COLOR=1 qb run tests.bas
```

The code of a test that the filter leaves out still runs; only its result is not counted. Put it in
an `IF` when it must not run (the loops above need none):

```basic
IF TestBegin("a big database", "slow db") THEN
    ExpectEqual CountRows, 1000000
END IF
```

## Limits

- The tests run one after the other in one program. A runtime error that nothing catches ends all of
  them, without the summary; a test that hangs is not stopped (`TestLimit` only reports it).
- Numbers are compared as DOUBLE. Compare `_INTEGER64` values above 2^53 with `Expect a = b`.
- `ExpectLines` and `ExpectSnapshot` match up the lines between the first and the last that differ
  when that is up to about 2000 lines on each side. Above that they show all of the wanted lines, then
  all of the others.
- `ExpectJson` reads JSON that is nested up to 500 deep.
- `TestClock` takes whole seconds, from 1980 to 2099.

## In CI

The exit code is all CI needs. In GitHub Actions:

```yaml
- run: qb run tests/all_test.bas
  env:
    QBTEST_FORMAT: github        # failures as annotations
    QBTEST_REPORT: results.xml   # JUnit XML, for tools that show test results; needs qbtest_report
```

A package can keep tests next to its examples, or use the QBNex conformance runner as this
repository does: `tests/cases` holds programs and the `.out` files that their output must match.

[docs/reference.md](docs/reference.md) has every statement and function.

## License

MIT
