# qbtest

เขียน unit test ให้โปรแกรมและ package ของ [QBNex](https://github.com/thirawat27/QBNex) ด้วยคำสั่ง BASIC ธรรมดา
ตรวจได้ทั้งตัวเลข ข้อความ อาร์เรย์ JSON ไฟล์ รูปภาพ และ error เขียนกรณีทดสอบเป็นตารางได้ สุ่มข้อมูลแล้วย่อให้เหลือ
ตัวอย่างที่ง่ายที่สุดที่ยังพังได้ เทียบกับผลที่บันทึกไว้ ลองซ้ำ จำกัดเวลา และวัดความเร็วได้ มีสรุปผล ส่ง exit code ที่ CI
เข้าใจ และส่งผลออกเป็น TAP, JUnit XML และ JSON ได้ เขียนด้วยภาษา QBNex ล้วน ไม่มีไลบรารีภายนอก
ใช้ได้เหมือนกันบน Windows, Linux และ macOS

[English](README.md)

```basic
'$IMPORT:'qbtest'
$CONSOLE:ONLY

Test "บวกเลขสองตัว"
    ExpectEqual Add(2, 3), 5
    ExpectEqual Add(-1, 1), 0

Test "ทักทายด้วยชื่อ"
    ExpectText Greet$("Ann"), "Hello, Ann!"

TestDone
'$INCLUDE:'mycode.bm'
```

`Test` เริ่มเทสต์หนึ่งตัว การตรวจที่ตามมาเป็นของเทสต์นั้นจนกว่าจะเจอ `Test` ถัดไป `TestDone` พิมพ์ผล
แล้วจบโปรแกรมด้วย exit code 1 ถ้ามีเทสต์ไม่ผ่าน หรือ 0 ถ้าผ่านทั้งหมด อย่าลืมบรรทัดนี้ เพราะถ้าไม่มี
exit code จะเป็น 0 แม้มีเทสต์ไม่ผ่าน และผลของเทสต์ตัวสุดท้ายจะไม่แสดง

```text
  ok    บวกเลขสองตัว
  FAIL  ทักทายด้วยชื่อ
        ExpectText #1:
          got    "Hello, Ann"
          wanted "Hello, Ann!"
          they differ at byte 11

Failed:
  ทักทายด้วยชื่อ
2 tests: 1 passed, 1 failed (3 checks, 0.01 s)
```

## ติดตั้ง

```sh
qbit install qbtest          # จากทะเบียนกลาง
qbit install ./qbtest        # หรือจากสำเนาของ repo นี้
```

## Showcase

ผลที่ [`money_test`](examples/money_test.bas) พิมพ์ออกมา:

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

## ตัวอย่าง

[examples/money_test.bas](examples/money_test.bas) ทดสอบฟังก์ชันใน [examples/money.bm](examples/money.bm)

```sh
cd examples
qb run money_test.bas
```

ส่วน [examples/tour_test.bas](examples/tour_test.bas) แสดงความสามารถที่เหลือ ทั้งตารางกรณีทดสอบ ข้อมูลสุ่ม
นาฬิกาจำลอง ไฟล์ที่ลบตัวเองเมื่อจบเทสต์ การจดการเรียกใช้ และการวัดความเร็ว

[examples/text_test.bas](examples/text_test.bas) ทดสอบฟังก์ชันที่สร้างข้อความ ด้วยข้อความสุ่มและผลยาว ๆ ที่เก็บไว้ในไฟล์
และ [examples/picture_test.bas](examples/picture_test.bas) ทดสอบโค้ดวาดภาพกับอาร์เรย์โดยไม่เปิดหน้าต่าง

[examples/invoice_test.bas](examples/invoice_test.bas) ทดสอบโค้ดที่ใช้ package อื่นร่วมด้วย จึงต้องติดตั้งเพิ่ม
`qbit install siamtext codemark clockwork` ตัว qbtest เองไม่ต้องพึ่ง package ใด และใช้คู่กับ package อื่นได้
เช่น `TestClock` ตั้งวันให้ `ThaiToday$` ของ siamtext และงานตามเวลาของ clockwork ด้วย

## การตรวจ

`'$IMPORT:'qbtest'` มีคำสั่งตรวจในตาราง "ผ่านเมื่อ" ตารางแรกครบ ส่วนที่เหลือแยกเป็นโมดูลย่อยเพื่อให้เทสต์ธรรมดาคอมไพล์ได้เร็ว
ใช้อะไรก็ import ตัวนั้นเพิ่ม หรือเอาทั้งหมดด้วย `'$IMPORT:'qbtest_all'`

| โมดูล | |
|---|---|
| `qbtest_checks` | การตรวจตัวเลขและข้อความเพิ่มเติม เทียบทีละบรรทัด และอาร์เรย์ |
| `qbtest_json` | JSON |
| `qbtest_regex` | regular expression (ไม่รวมใน `qbtest_all` เพราะจะนำชื่อจาก `regex` ของไลบรารีมาตรฐานเข้ามาด้วย) |
| `qbtest_files` | ไฟล์และโฟลเดอร์ ผลที่บันทึกไว้ และการรันโปรแกรม |
| `qbtest_image` | รูปภาพ |
| `qbtest_loops` | ตารางกรณีทดสอบ การลองซ้ำ และความเร็ว |
| `qbtest_random` | ข้อมูลสุ่ม |
| `qbtest_mock` | นาฬิกาจำลอง ตัวแปร environment และการจดการเรียกใช้ |
| `qbtest_report` | เขียนผลลงไฟล์ และแสดงเทสต์ที่ช้าที่สุด |

โมดูลย่อยทุกตัว import `qbtest` ให้เอง

ทุกคำสั่งรับ `what$` เป็นตัวสุดท้าย (ไม่ใส่ก็ได้) ซึ่งจะพิมพ์ออกมาเมื่อไม่ผ่าน เช่น
`ExpectEqual total, 30, "ยอดรวมในตะกร้า"`

| | ผ่านเมื่อ |
|---|---|
| `Expect condition` | เงื่อนไขเป็นจริง (ไม่ใช่ 0) |
| `ExpectFalse condition` | เป็น 0 |
| `ExpectEqual got, want` | ตัวเลขเท่ากัน |
| `ExpectNotEqual got, other` | ไม่เท่ากัน |
| `ExpectNear got, want, [tolerance]` | ต่างกันไม่เกิน `tolerance` (ค่าเริ่มต้น 0.000001) ใช้กับ SINGLE และ DOUBLE |
| `ExpectBetween got, low, high` | `low <= got <= high` |
| `ExpectText got$, want$` | ข้อความเหมือนกันทุกไบต์ ถ้าไม่ผ่านจะบอกว่าต่างกันตรงไหน |
| `ExpectNotText got$, other$` | ข้อความต่างกัน |
| `ExpectContains text$, part$` | มี `part$` อยู่ใน `text$` |
| `ExpectStartsWith text$, part$`, `ExpectEndsWith text$, part$` | ขึ้นต้นหรือลงท้ายด้วย `part$` |
| `ExpectLike text$, pattern$` | `?` แทนอักขระใดก็ได้หนึ่งตัว `*` แทนกี่ตัวก็ได้ `#` แทนตัวเลข |
| `ExpectFile file$` | มีไฟล์นี้อยู่ |
| `ExpectFileText file$, want$` | ไฟล์มีเนื้อหาเท่ากับ `want$` พอดี |
| `ExpectError code, want` | `code` (จาก `CATCH`) เป็น error หมายเลข `want` |
| `Fail message$` | ไม่ผ่านเสมอ ใช้สั่งให้เทสต์ล้มเอง |

| อยู่ในโมดูลย่อย | ผ่านเมื่อ | |
|---|---|---|
| `ExpectGreater got, limit`, `ExpectLess got, limit` | มากกว่าหรือน้อยกว่า `limit` | `qbtest_checks` |
| `ExpectPercent got, want, percent` | ต่างกันไม่เกินกี่เปอร์เซ็นต์ | `qbtest_checks` |
| `ExpectOneOf got$, "red\|green"` | เป็นข้อความหนึ่งในรายการ | `qbtest_checks` |
| `ExpectTextLoose got$, want$` | เหมือนกันโดยไม่สนตัวพิมพ์เล็กใหญ่และช่องว่าง | `qbtest_checks` |
| `ExpectLines got$, want$` | ทุกบรรทัดเหมือนกัน ถ้าไม่ผ่านจะแสดงเฉพาะบรรทัดที่ต่าง | `qbtest_checks` |
| `ExpectJson got$, want$` | เป็น JSON ที่มีความหมายเดียวกัน ถ้าไม่ผ่านจะบอกตำแหน่ง เช่น `user.tags[1]` ส่วน `ExpectJsonAt got$, "user.name", "Ann"` ตรวจเฉพาะค่าเดียว | `qbtest_json` |
| `ExpectNumbers m, "1, 2, 3"`, `ExpectSorted m` | อาร์เรย์มีตัวเลขตามนี้ หรือเรียงลำดับแล้ว (`m = _MEM(a())`) | `qbtest_checks` |
| `ExpectTexts names$(), "Ann\|Bob"` | อาร์เรย์มีข้อความตามนี้ | `qbtest_checks` |
| `ExpectSameFile`, `ExpectSameFolder`, `ExpectFolder`, `ExpectNoFile` | ไฟล์หรือโฟลเดอร์เหมือนกัน มีอยู่ หรือไม่มีอยู่ | `qbtest_files` |
| `ExpectImage got&, want&, [tolerance], [diffFile$]` | รูปสองรูปเหมือนกัน และบันทึกรูปที่แสดงจุดต่างให้ได้ | `qbtest_image` |
| `ExpectSnapshot name$, text$` | ข้อความเหมือนกับครั้งก่อน | `qbtest_files` |
| `ExpectMatch text$, pattern$` | ข้อความตรงกับ regular expression | `qbtest_regex` |

ที่เหลืออยู่ใน[เอกสารอ้างอิง](docs/reference.md)

## Error

runtime error ทำให้โปรแกรม QBNex หยุด ถ้าจะทดสอบว่าโค้ดเกิด error จริง ให้ดักด้วย `TRY`

```basic
Test "ไม่มีไฟล์ต้องเป็น error 53"
    e = 0
    TRY
        OPEN "nothing.txt" FOR INPUT AS #1
    CATCH e
    END TRY
    ExpectError e, 53
```

ต้องมี `e = 0` เพราะถ้าไม่เกิด error ตัวแปร `e` จะยังเป็นเลขของ error ครั้งก่อน

## หลายกรณี ข้อมูลสุ่ม และความเร็ว

คำสั่งกลุ่มนี้ใช้เป็นลูป บรรทัดระหว่าง `DO` กับ `LOOP` คือตัวเทสต์

```basic
'$IMPORT:'qbtest'
'$IMPORT:'qbtest_checks'
'$IMPORT:'qbtest_loops'
'$IMPORT:'qbtest_random'

' แต่ละแถวเป็นเทสต์หนึ่งตัว
TestTable "a | b | sum"
TestRow "2 | 3 | 5"
TestRow "-1 | 1 | 0"
DO WHILE TestNext("adds {a} and {b}")
    ExpectEqual Add(TestCellNumber("a"), TestCellNumber("b")), TestCellNumber("sum")
LOOP

' รัน 100 รอบ ข้อมูลไม่ซ้ำกัน
DO WHILE TestForAll("the order does not matter")
    a = AnyInteger(-1000, 1000): b = AnyInteger(-1000, 1000)
    ExpectEqual Add(a, b), Add(b, a)
LOOP

' ลองได้ไม่เกิน 3 ครั้ง
DO WHILE TestRetry("the server answers", 3)
    Expect ServerAnswers
LOOP

' วัดเวลาของการรันหนึ่งรอบ
DO WHILE TestBench("adding")
    c = Add(1, 2)
LOOP
ExpectLess TestBenchTime, 0.001
```

ถ้า `TestForAll` เจอรอบที่ไม่ผ่าน qbtest จะหาข้อมูลที่ง่ายที่สุดที่ยังทำให้ไม่ผ่าน แล้วบอกวิธีเรียกข้อมูลชุดเดิมกลับมา

```text
  FAIL  small enough
        ExpectLess #1: got 1234 but wanted less than 1234
        fails for: AnyInteger 1234
        (run 1 of 100, then made simpler 13 times; QBTEST_SEED=2026 gives the same)
```

`AnyInteger`, `AnyNumber`, `AnyText`, `AnyOf` และ `AnyFlag` ใช้ในเทสต์ไหนก็ได้

## เตรียมของและเก็บกวาด

สิ่งที่คำสั่งเหล่านี้สร้างหรือเปลี่ยน จะถูกลบหรือคืนค่าเดิมเมื่อจบเทสต์

| | | |
|---|---|---|
| `TestFolder$` | โฟลเดอร์ว่างใหม่ของเทสต์นั้น | `qbtest_files` |
| `TestFile$("a.txt", "text")` | สร้างไฟล์ในโฟลเดอร์นั้น แล้วคืนชื่อเต็ม | `qbtest_files` |
| `TestEnv "HOME", "x"` | ตั้งค่าตัวแปร environment | `qbtest_mock` |
| `TestClock "2028-02-29 23:59:58"`, `TestClockAdd 60` | ตั้งเวลาที่ `DATE$`, `TIME$` และ `TIMER` อ่านได้ในโปรแกรม (ไม่แตะนาฬิกาของเครื่อง) | `qbtest_mock` |
| `TestCall "SendMail", args$` | จดการเรียกไว้ในคำสั่งที่ใช้แทนของจริง แล้วตรวจด้วย `ExpectCalled "SendMail", 1` | `qbtest_mock` |
| `TestRun "mytool --version"` | รันโปรแกรม แล้วตรวจ `TestRunOutput`, `TestRunErrors`, `TestRunCode` และ `TestRunTime` | `qbtest_files` |

การตรวจที่ไม่ผ่านไม่ได้หยุดเทสต์ บรรทัดเก็บกวาดที่เขียนเองไว้ท้ายเทสต์จึงได้รันเสมอ

## ผลที่บันทึกไว้

`ExpectSnapshot "bill", Bill$` เก็บข้อความลง `snapshots/bill.txt` ในครั้งแรก และเทียบกับไฟล์นั้นในครั้งต่อไป
ถ้าผลเปลี่ยนเพราะตั้งใจแก้ ให้รัน `QBTEST_UPDATE=1 qb run tests.bas` เพื่อเขียนไฟล์ใหม่ และดูก่อนว่าอะไรเปลี่ยนไปบ้าง
แล้วค่อย commit ถ้ามีตัวแปร `CI` อยู่ การไม่มีไฟล์จะนับว่าไม่ผ่าน
คำสั่งนี้อยู่ใน `qbtest_files` ส่วนรูปภาพใช้ `ExpectImageSnapshot` ใน `qbtest_image`

## คำสั่งอื่น

| | |
|---|---|
| `TestGroup "Cart"` | หัวข้อ ชื่อเทสต์ที่ตามมาจะขึ้นต้นด้วย `Cart > ` |
| `Skip "เหตุผล"` | ข้ามเทสต์ที่กำลังรัน ไม่นับว่าผ่านหรือไม่ผ่าน |
| `Note "ข้อความ"` | พิมพ์บรรทัดใต้เทสต์ |
| `TestsFailed` | -1 ถ้ามีเทสต์ไม่ผ่านแล้ว |
| `TestDone -1` | พิมพ์สรุปแล้วทำงานต่อ ไม่จบโปรแกรม |
| `TestTiming 0` | ไม่พิมพ์เวลา ผลจะเหมือนเดิมทุกครั้งที่รัน |
| `TestFilter "cart"` | นับเฉพาะเทสต์ที่ชื่อมีคำว่า `cart` |
| `TestFormat "tap"` | พิมพ์แบบ [TAP](https://testanything.org) ให้เครื่องมืออื่นอ่าน มีแบบ `"quiet"` และ `"github"` ด้วย |
| `TestTodo "issue 12"` | รู้อยู่แล้วว่าเทสต์นี้ไม่ผ่าน จึงยังไม่นับ จนกว่าจะผ่าน |
| `TestLimit 0.5` | ไม่ผ่านถ้าใช้เวลานานกว่านี้ (วินาที) |
| `TestWith "i =" + STR$(i)` | ข้อความนี้จะแสดงในการตรวจที่ไม่ผ่านหลังจากนี้ |
| `Test "name", "slow db"` | ติดแท็กให้เทสต์ ใช้กับ `QBTEST_TAGS` |
| `TestReport "results.xml"` | เขียนผลลงไฟล์ `.xml` (JUnit), `.json` หรือ `.tap` (อยู่ใน `qbtest_report`) |

ตั้งผ่าน environment ได้โดยไม่ต้องแก้โปรแกรม

```sh
QBTEST_FILTER=cart qb run tests.bas          # เทสต์ที่ชื่อมีคำว่า cart
QBTEST_TAGS="db -slow" qb run tests.bas      # เทสต์ที่มีแท็ก db และไม่มีแท็ก slow
QBTEST_FORMAT=tap qb run tests.bas           # tap, quiet หรือ github
QBTEST_REPORT=results.xml qb run tests.bas   # ต้อง import qbtest_report
QBTEST_FAILFAST=1 qb run tests.bas           # หยุดเมื่อเจอตัวแรกที่ไม่ผ่าน
QBTEST_SLOWEST=5 qb run tests.bas            # แสดงเทสต์ที่ช้าที่สุด ต้อง import qbtest_report
QBTEST_LIST=1 qb run tests.bas               # แสดงแค่ชื่อเทสต์
QBTEST_COLOR=1 qb run tests.bas              # พิมพ์เป็นสี
```

เทสต์ที่ถูกกรองออกยังรันโค้ดอยู่ แค่ไม่นับผล ถ้าไม่ต้องการให้รันเลยให้ครอบด้วย `IF` (เทสต์แบบลูปข้างบนไม่ต้องครอบ)

```basic
IF TestBegin("a big database", "slow db") THEN
    ExpectEqual CountRows, 1000000
END IF
```

## ข้อจำกัด

- เทสต์รันทีละตัวตามลำดับในโปรแกรมเดียว runtime error ที่ไม่มีอะไรจับจะจบเทสต์ทั้งหมดโดยไม่มีสรุป
  และเทสต์ที่ค้างจะไม่ถูกหยุดให้ (`TestLimit` เพียงรายงานว่าเกินเวลา)
- ตัวเลขเทียบกันเป็น DOUBLE ค่า `_INTEGER64` ที่เกิน 2^53 ให้เทียบด้วย `Expect a = b`
- `ExpectLines` และ `ExpectSnapshot` จับคู่บรรทัดระหว่างบรรทัดแรกกับบรรทัดสุดท้ายที่ต่างกันได้ราว 2000 บรรทัดต่อฝั่ง
  ถ้ามากกว่านั้นจะแสดงบรรทัดที่ต้องการทั้งหมดก่อน แล้วตามด้วยบรรทัดที่ได้
- `ExpectJson` อ่าน JSON ที่ซ้อนกันได้ไม่เกิน 500 ชั้น
- `TestClock` รับเวลาเป็นวินาทีเต็ม ตั้งแต่ปี ค.ศ. 1980 ถึง 2099

## ใช้ใน CI

CI ดูแค่ exit code ก็พอ ใน GitHub Actions เขียนแบบนี้

```yaml
- run: qb run tests/all_test.bas
  env:
    QBTEST_FORMAT: github        # แสดงตัวที่ไม่ผ่านเป็น annotation
    QBTEST_REPORT: results.xml   # JUnit XML ให้เครื่องมือที่แสดงผลเทสต์ ต้อง import qbtest_report
```

package จะเก็บเทสต์ไว้ข้างตัวอย่างก็ได้ หรือใช้ conformance runner ของ QBNex แบบที่ repo นี้ใช้ คือ
`tests/cases` มีโปรแกรมกับไฟล์ `.out` ที่ผลลัพธ์ต้องตรงกัน

ทุกคำสั่งและฟังก์ชันอยู่ใน [docs/reference.md](docs/reference.md)

## สัญญาอนุญาต

MIT
