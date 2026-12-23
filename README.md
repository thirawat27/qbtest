# qbtest

Unit tests for [QBNex](https://github.com/thirawat27/QBNex) programs and packages, as plain
BASIC statements: checks for numbers, text, files and errors, a summary, an exit code that CI
understands, and TAP output. Written entirely in QBNex BASIC: one file, no native library, the
same on Windows, Linux and macOS.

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

## Checks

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
| `TestFormat "tap"` | [TAP](https://testanything.org) for other tools |

The environment can do the last two without a change to the program:

```sh
QBTEST_FILTER=cart qb run tests.bas
QBTEST_FORMAT=tap qb run tests.bas
```

The code of a test that the filter leaves out still runs; only its result is not counted.

## In CI

The exit code is all CI needs. In GitHub Actions:

```yaml
- run: qb run tests/all_test.bas
```

A package can keep tests next to its examples, or use the QBNex conformance runner as this
repository does: `tests/cases` holds programs and the `.out` files that their output must match.

[docs/reference.md](docs/reference.md) has every statement and function.

## License

MIT
