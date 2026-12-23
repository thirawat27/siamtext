# siamtext

Thai text and data for [QBNex](https://github.com/thirawat27/QBNex), as plain BASIC functions:
baht in words, Buddhist-era dates, Thai ID and tax number checks, PromptPay QR payloads, Thai
digits, phone numbers, the width of Thai text on screen, and Thai dictionary order. Written
entirely in QBNex BASIC: one file, no native library, the same on Windows, Linux and macOS.

[ภาษาไทย](README.th.md)

```basic
'$IMPORT:'siamtext'
$CONSOLE:ONLY

PRINT BahtText(1250.5)                ' หนึ่งพันสองร้อยห้าสิบบาทห้าสิบสตางค์
PRINT ThaiDate("2026-12-14", "full")  ' วันจันทร์ที่ 14 ธันวาคม พ.ศ. 2569
PRINT ThaiIdValid("1-1111-11111-11-9")    ' -1
PRINT ThaiPhoneFormat("+66812345678")     ' 081-234-5678
PRINT PromptPayPayload("081-234-5678", 100)
```

## Install

```sh
qbit install siamtext          # from the registry
qbit install ./siamtext        # or from a copy of this repository
```

## Showcase

What [`receipt`](examples/receipt.bas) prints: Thai text in columns, the total in words, the date in the
Buddhist era.

```text
ร้านกาแฟริมทาง   วันพุธที่ 23 ธันวาคม พ.ศ. 2569
----------------------------------------
รายการ             จำนวน           บาท
กาแฟเย็น                2         90.00
ชาไทย                  1         40.00
ขนมปังปิ้ง                3         76.50
น้ำเปล่า                 2         20.00
----------------------------------------
รวม                             226.50
(สองร้อยยี่สิบหกบาทห้าสิบสตางค์)
โทร 081-234-5678  เลขผู้เสียภาษี 1-2345-67890-12-1
```

[`promptpay`](examples/promptpay.bas) checks the number and makes the text of a PromptPay QR code:

```text
PromptPay number (mobile or Thai ID): 0812345678
Amount in baht (Enter for any):
To: 081-234-5678
00020101021129370016A000000677010111011300668123456785802TH530376463045D82
```

## Examples

| | |
|---|---|
| [receipt](examples/receipt.bas) | a Thai receipt: a table that lines up, the total in words, the date in the Buddhist era |
| [promptpay](examples/promptpay.bas) | checks a mobile number or ID and prints the text of a PromptPay QR code |

## Money and numbers in words

| | |
|---|---|
| `ThaiMoney(1234.5)` | `1,234.50` |
| `BahtText(121.25)` | `หนึ่งร้อยยี่สิบเอ็ดบาทยี่สิบห้าสตางค์`; `BahtText(100)` is `หนึ่งร้อยบาทถ้วน` |
| `ThaiNumberText(2021)` | `สองพันยี่สิบเอ็ด` |
| `ThaiDigits("2569")` | `๒๕๖๙` |
| `ArabicDigits("๒๕๖๙")` | `2569` |

`ThaiMoney` and `BahtText` round to the satang; `BahtText` writes `เอ็ด` for a 1 in the units after other digits
(`สิบเอ็ด`, `หนึ่งร้อยเอ็ด`, `หนึ่งล้านเอ็ด`), as on cheques, and starts negative amounts with `ลบ`.

## Dates

Dates are `YYYY-MM-DD` in the Christian era, as `datetime` and databases keep them; siamtext
writes them in the Buddhist era.

| `ThaiDate("2026-12-14", style$)` | |
|---|---|
| `"long"` (default) | `14 ธันวาคม 2569` |
| `"full"` | `วันจันทร์ที่ 14 ธันวาคม พ.ศ. 2569` |
| `"short"` | `14 ธ.ค. 69` |
| `"numeric"` | `14/12/2569` |

Also `ThaiToday([style$])`, `TodayIso`, `ThaiMonthName(12, [short])`, `ThaiWeekdayName(1)`,
`WeekdayOf("2026-12-14")` (0 Sunday to 6 Saturday), `BuddhistYear(2026)` and
`ChristianYear(2569)`. A date that does not exist (`2023-02-29`) gives `""`.

## IDs and phone numbers

| | |
|---|---|
| `ThaiIdValid(id$)` | -1 when the 13 digits and the check digit are right; for ID cards and tax numbers. Dashes and spaces are allowed |
| `ThaiIdFormat(id$)` | `1-2345-67890-12-1` |
| `ThaiPhoneValid(phone$)` | mobiles (06, 08, 09: 10 digits) and fixed lines (9 digits); `+66`, Thai digits, dashes, spaces and brackets are allowed |
| `ThaiPhoneFormat(phone$)` | `081-234-5678`, `02-123-4567`, `053-123-456` |

## PromptPay

```basic
payload$ = PromptPayPayload("081-234-5678")         ' the payer types the amount
payload$ = PromptPayPayload("081-234-5678", 150)    ' the amount is filled in
payload$ = PromptPayPayload("1-2345-67890-12-1")    ' a Thai ID or tax number
```

The result is the text of the QR code that Thai bank apps read (EMVCo, with its CRC16). Make the
picture from it with any QR maker. A target that is not a mobile number, an ID or tax number with the
right check digit, or a 15-digit e-wallet number gives `""`: check it before you show a code. `Crc16Ccitt(text$)` is the check sum it uses.

## Thai text on screen

Vowels above and below the line and tone marks take no column of their own, so `LEN` and
`LEFT$` count wrong for lining up Thai in a console or a table.

| | |
|---|---|
| `ThaiWidth("น้ำ")` | 2 (`LEN` gives 9: UTF-8 has 3 bytes for each Thai character) |
| `ThaiPadRight(text$, 18)` | spaces after it up to 18 columns |
| `ThaiPadLeft(text$, 8)` | spaces before it, for numbers |

## Thai dictionary order

Sorting by the bytes puts `เกม` after `ขนม`, because `เ` is written first. siamtext sorts the
way a Thai dictionary does: the consonant first, then the vowel, and tone marks only when the
rest is equal.

```basic
ThaiSort words$()                    ' the whole array, or ThaiSort words$(), 1, n
IF ThaiCompare(a$, b$) < 0 THEN ...  ' -1, 0 or 1
key$ = ThaiSortKey(name$)            ' keep it in a database column and ORDER BY it
```

`กา ก่า กาน ก้าน เกม แกง โกง ไก่ ขนม ข้าว` is the order it gives.

[docs/reference.md](docs/reference.md) has every function.

## License

MIT
