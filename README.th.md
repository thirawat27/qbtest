# qbtest

เขียน unit test ให้โปรแกรมและ package ของ [QBNex](https://github.com/thirawat27/QBNex) ด้วยคำสั่ง BASIC ธรรมดา
ตรวจได้ทั้งตัวเลข ข้อความ ไฟล์ และ error มีสรุปผล ส่ง exit code ที่ CI เข้าใจ และพิมพ์ผลแบบ TAP ได้
เขียนด้วยภาษา QBNex ล้วน ไฟล์เดียว ไม่มีไลบรารีภายนอก ใช้ได้เหมือนกันบน Windows, Linux และ macOS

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

## การตรวจ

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
| `TestFormat "tap"` | พิมพ์แบบ [TAP](https://testanything.org) ให้เครื่องมืออื่นอ่าน |

สองคำสั่งหลังสั่งผ่าน environment ได้โดยไม่ต้องแก้โปรแกรม

```sh
QBTEST_FILTER=cart qb run tests.bas
QBTEST_FORMAT=tap qb run tests.bas
```

เทสต์ที่ถูกกรองออกยังรันโค้ดอยู่ แค่ไม่นับผล

## ใช้ใน CI

CI ดูแค่ exit code ก็พอ ใน GitHub Actions เขียนแบบนี้

```yaml
- run: qb run tests/all_test.bas
```

package จะเก็บเทสต์ไว้ข้างตัวอย่างก็ได้ หรือใช้ conformance runner ของ QBNex แบบที่ repo นี้ใช้ คือ
`tests/cases` มีโปรแกรมกับไฟล์ `.out` ที่ผลลัพธ์ต้องตรงกัน

ทุกคำสั่งและฟังก์ชันอยู่ใน [docs/reference.md](docs/reference.md)

## สัญญาอนุญาต

MIT
