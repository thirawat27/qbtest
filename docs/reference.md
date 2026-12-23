# Reference

Every statement and function of qbtest. `[...]` may be left out. Names that start with `qt` are
the module's own and may change.

## Tests

| | |
|---|---|
| `Test name$` | starts a test; it ends the test before. The checks after it belong to it |
| `TestGroup title$` | a heading; the tests after it are called `title > name`. `TestGroup ""` ends it |
| `TestDone [keepRunning]` | ends the last test, prints the summary, and ends the program with exit code 1 when a test failed, else 0. With `keepRunning` -1 the program goes on |
| `Skip reason$` | the test being run neither passes nor fails; its checks are not counted |
| `Note text$` | a line under the test; outside a test it is printed at once |
| `TestsFailed` | -1 when a test, or the one being run, failed; tests that are skipped or left out by the filter do not count |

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

## Settings

| | environment | |
|---|---|---|
| `TestFilter word$` | `QBTEST_FILTER=word` | counts only the tests whose names contain `word` (any letter case). The code of the others still runs |
| `TestFormat "tap"` | `QBTEST_FORMAT=tap` | Test Anything Protocol, version 13; `"text"` is the default |
| `TestTiming 0` | | no times in the output |

## Output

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

A `#` in the name of a test is written `\#`, so it is not read as a directive.
