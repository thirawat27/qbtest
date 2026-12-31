# Changelog

All notable changes to qbtest are written here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-12-31

### Added

- `TestBegin`: `Test` as a function, so that the code of a test that is left out can be left out too.
- Tags: a second argument of `Test` and `TestGroup`; `TestTags` or `QBTEST_TAGS` chooses tests by them.
- `TestTodo`, `TestLimit`, `TestWith`, `TestCount`, `TestFailFast` (`QBTEST_FAILFAST`) and `TestColor` (`QBTEST_COLOR`, `NO_COLOR`).
- `QBTEST_LIST=1` prints the names of the tests. `TestFormat` and `QBTEST_FORMAT` also take `quiet` and `github` (annotations in GitHub Actions).
- Module `qbtest_checks`: `ExpectGreater`, `ExpectLess`, `ExpectPercent`, `ExpectEmpty`, `ExpectNotEmpty`, `ExpectNotContains`, `ExpectCount`, `ExpectOneOf`, `ExpectTextLoose`, `ExpectLines`, and arrays with `ExpectArray`, `ExpectNumbers`, `ExpectSorted`, `ExpectTextArray`, `ExpectTexts`, `ExpectTextsSorted`.
- Module `qbtest_json`: `ExpectJson` and `ExpectJsonAt` compare JSON by what it means.
- Module `qbtest_regex`: `ExpectMatch` and `ExpectNoMatch`.
- Module `qbtest_files`: `ExpectNoFile`, `ExpectFolder`, `ExpectNoFolder`, `ExpectSameFile`, `ExpectSameFolder`; `TestFolder` and `TestFile`, removed after the test; `TestRun` for other programs; saved results with `ExpectSnapshot`, `TestSnapshots` and `QBTEST_UPDATE`.
- Module `qbtest_image`: `ExpectImage`, `ExpectPixel` and `ExpectImageSnapshot`.
- Module `qbtest_loops`: tables of cases (`TestTable`, `TestRow`, `TestTableFile`, `TestNext`, `TestCell`, `TestCellNumber`), `TestRetry`, and `TestBench` with `TestBenchTime`.
- Module `qbtest_random`: `TestForAll` with `AnyInteger`, `AnyNumber`, `AnyText`, `AnyOf` and `AnyFlag` finds the simplest data that fails; `TestSeed` and `QBTEST_SEED`.
- Module `qbtest_mock`: `TestClock`, `TestClockAdd`, `TestEnv`, and calls that are written down (`TestCall`, `TestCalls`, `TestCallArgs`, `ExpectCalled`, `ExpectCalledWith`).
- Module `qbtest_report`: `TestReport` (`QBTEST_REPORT`) writes JUnit XML, JSON or TAP; `TestSlowest` (`QBTEST_SLOWEST`).
- Module `qbtest_all`: all of them but `qbtest_regex`.

### Changed

- A failure shows about 300 bytes of a text of more than 400: its start, or the part that differs. It showed all of it.
- The first byte that differs in long texts is found much faster, and the results of tests that ended take no memory (without `qbtest_report`).
- Results go to the console when the program has one, also when it draws in a window or on a picture.

### Fixed

- `ExpectFileText` with a file that cannot be read (another program has it locked, for example) fails the test. It stopped the program with a runtime error.
- A result that is infinite or no number (`1 / 0`, `0 / 0`) is shown as `infinity` or `not a number`. It was shown as 0: `got 0 but wanted 0`.

### Upgrading

- Tests for 0.1 run as they are. `'$IMPORT:'qbtest'` has new names, which a program cannot use for its own procedures or shared variables any more: `TestBegin`, `TestTags`, `TestFailFast`, `TestColor`, `TestCount`, `TestTodo`, `TestLimit` and `TestWith`. The other new names come only with the modules that have them.
- A program that draws and has a `$CONSOLE` finds its results on the console now, not in its window.
- A tool that reads the text of failures finds long texts cut.

## [0.1.1] - 2026-12-23

### Added

- `Note` outside a test prints its line at once.

### Fixed

- `Expect 0.4` passes: a condition was rounded to a whole number.
- A check before the first `Test` belongs to a test called `(before the first Test)`, also when it passes.
- `Skip ""` skips the test, and a test without a name is called `(no name)`.
- `TestsFailed` counts no tests that are skipped or left out by the filter.
- `ExpectLike` with many `*` takes no longer than with one.
- TAP: `#`, `\` and line ends in names are written so that they are not read as directives or results.

## [0.1.0] - 2026-12-14

- First release: `Test`, `TestGroup`, `TestDone`, the checks for numbers, texts, files and errors, `Skip`, `Note`, `TestFilter`, and TAP.
