# siamtext

Thai text and data for [QBNex](https://github.com/thirawat27/QBNex), as plain BASIC functions:
baht in words, Buddhist-era dates, Thai ID and tax number checks, PromptPay QR payloads, Thai
digits, phone numbers, the width of Thai text on screen, and Thai dictionary order. Also words and
lines of Thai text, reading numbers and dates back, provinces and banks, cleaning, romanization and
soundex, each in a module of its own. Written entirely in QBNex BASIC: no native library, the same on Windows, Linux and macOS.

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
Coffee shop   วันพุธที่ 23 ธันวาคม พ.ศ. 2569
----------------------------------------
Item              Pieces          Baht
กาแฟเย็น                2         90.00
ชาไทย                  1         40.00
ขนมปังปิ้ง                3         76.50
น้ำเปล่า                 2         20.00
----------------------------------------
Total                           226.50
(สองร้อยยี่สิบหกบาทห้าสิบสตางค์)
Tel. 081-234-5678  Tax ID 1-2345-67890-12-1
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
| [receipt](examples/receipt.bas) | a receipt with Thai items: a table that lines up, the total in words, the date in the Buddhist era |
| [promptpay](examples/promptpay.bas) | checks a mobile number or ID and prints the text of a PromptPay QR code |
| [invoice](examples/invoice.bas) | an order typed by a customer read back, VAT and withholding tax, a bill QR code |
| [reader](examples/reader.bas) | splits Thai text into words, wraps it, romanizes it |
| [qr-bill](examples/with-packages/qr-bill.bas) | the QR picture of a bill, with [codemark](https://github.com/thirawat27/codemark) |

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

With `'$IMPORT:'siamtext_numbers'`:

| | |
|---|---|
| `ThaiNumberValue("สองพันยี่สิบเอ็ด")` | 2021; also `๑.๕ ล้าน` and `ห้าสิบบาทยี่สิบห้าสตางค์`. `ThaiNumberValid` says whether it is a number |
| `ThaiDecimalText(3.14)` | `สามจุดหนึ่งสี่` |
| `ThaiShortNumber(1250000)` | `1.25 ล้าน` |
| `ThaiOrdinal(3)` | `ที่สาม` |
| `BahtTextEnglish(1250.5)` | `One Thousand Two Hundred Fifty Baht and Fifty Satang` |
| `ThaiCount("แมว", 3)` | `แมว 3 ตัว` |
| `ThaiVat(199.5)` | 13.97; `ThaiVatInside(107)` is 7, `ThaiWithholding(10000, 3)` is 300 |

## Dates

Dates are `YYYY-MM-DD` in the Christian era, as `datetime` and databases keep them; siamtext
writes them in the Buddhist era.

| `ThaiDate("2026-12-14", style$)` | |
|---|---|
| `"long"` (default) | `14 ธันวาคม 2569` |
| `"full"` | `วันจันทร์ที่ 14 ธันวาคม พ.ศ. 2569` |
| `"short"` | `14 ธ.ค. 69` |
| `"numeric"` | `14/12/2569` |
| `"day"` | `14 ธันวาคม` |

Also `ThaiToday([style$])`, `TodayIso`, `ThaiMonthName(12, [short])`, `ThaiWeekdayName(1)`,
`WeekdayOf("2026-12-14")` (0 Sunday to 6 Saturday), `BuddhistYear(2026)` and
`ChristianYear(2569)`. A date that does not exist (`2023-02-29`) gives `""`.

With `'$IMPORT:'siamtext_dates'` also dates read back:

```basic
'$IMPORT:'siamtext_dates'
PRINT ThaiDateParse("14 ธ.ค. 69")                       ' 2026-12-14
PRINT ThaiRelativeDate("2026-12-14", "2026-12-10")     ' อีก 4 วัน
PRINT ThaiTimeText("14:30", "spoken")                  ' บ่ายสองโมงครึ่ง
PRINT ThaiDateTime("2026-12-14 09:30")                ' 14 ธันวาคม 2569 เวลา 09.30 น.
PRINT ThaiHoliday("2026-05-31")                        ' วันวิสาขบูชา
```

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

```basic
'$IMPORT:'siamtext_pay'
bill$ = PromptPayBill("099999999999990", "INV001", "", 100)   ' biller ID, reference, amount
IF PromptPayValid(bill$) THEN PRINT PromptPayField(bill$, "ref1"), PromptPayField(bill$, "amount")
```

`PromptPayField` reads the code of a mobile number, ID, e-wallet, account or bill.

## Provinces, postcodes and banks

```basic
'$IMPORT:'siamtext_data'
code& = ThaiProvinceCode("จ.เชียงใหม่")                  ' 50
PRINT ThaiProvince(code&, "en"), ThaiProvince(code&, "region")   ' Chiang Mai  ภาคเหนือ
PRINT ThaiPostcodeValid("50200", code&)                ' -1
PRINT ThaiBankCode("กสิกรไทย"), ThaiBank("004", "swift")  ' 004  KASITHBK
PRINT ThaiAccountValid("004", "123-4-56789-0")         ' -1: it has the right number of digits
PRINT ThaiMask("1-1111-11111-11-9")                    ' X-XXXX-XXXX1-11-9
```

## Thai text on screen

Vowels above and below the line and tone marks take no column of their own, so `LEN` and
`LEFT$` count wrong for lining up Thai in a console or a table.

| | |
|---|---|
| `ThaiWidth("น้ำ")` | 2 (`LEN` gives 9: UTF-8 has 3 bytes for each Thai character) |
| `ThaiPadRight(text$, 18)` | spaces after it up to 18 columns |
| `ThaiPadLeft(text$, 8)` | spaces before it, for numbers |

With `'$IMPORT:'siamtext_text'`:

| | |
|---|---|
| `ThaiCut(text$, 18)` | cut to 18 columns, for a cell of a table |
| `ThaiLeft(text$, 5)`, `ThaiRight`, `ThaiMid`, `ThaiLength` | count letters with their marks, and never cut one |
| `ThaiClean(text$)` | marks in the right order and only once, `เเ` as `แ`, no zero-width characters |
| `ThaiFromKeys("l;ylfu")` | `สวัสดี`, typed with the keyboard set to English; `ThaiToKeys` is the other way |
| `ThaiToCp874(text$)`, `ThaiFromCp874(bytes$)` | for old files and receipt printers |

## Words and lines

Thai has no spaces between words. The module `siamtext_words` finds them with a list of 16,000 words:

```basic
'$IMPORT:'siamtext_words'
REDIM w(1 TO 1) AS STRING
n = ThaiWords("ฉันรักภาษาไทย", w())      ' 4: ฉัน รัก ภาษา ไทย
PRINT ThaiWrap(text$, 40)               ' lines of up to 40 columns, broken between words
ThaiAddWord "สยามเท็กซ์"                  ' a name it does not know
```

It is about as good as the ICU library; [the reference](docs/reference.md#words-and-lines) has the numbers.
A program that measures text in pixels asks `ThaiBreaks` where a line may end, and
`ThaiNextLetter`, `ThaiNextCluster` and `ThaiMarkAt` go through text
[letter by letter](docs/reference.md#for-packages-and-programs-that-draw-text).

## How Thai sounds

`'$IMPORT:'siamtext_sound'`

| | |
|---|---|
| `ThaiRomanize("เชียงใหม่", -1)` | `Chiangmai` (the Royal Thai General System, by rules: right for about 95 in 100 place names) |
| `ThaiSyllables("พัฒนาการ", s$())` | `พัฒ`, `นา`, `การ` |
| `ThaiSoundex("รักษ์")` | `ร1000`, the same as for `รัก` |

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

## Limits

- Text is UTF-8. Turn CP874 or TIS-620 into it with `ThaiFromCp874` first.
- Words and romanization come from a word list and rules: names and new words can come out wrong. Do not
  put a romanized name on a document without a look.
- `ThaiIdValid`, `ThaiPhoneValid`, `ThaiAccountValid` and `ThaiPostcodeValid` check how a number is made,
  not whether it exists.
- `ThaiHoliday` has the Buddhist holidays of 2023 to 2027 and no days off in place of another;
  `ThaiWithholding` does not know the tax rates.
- `ThaiWidth` counts a Chinese or Japanese character or an emoji as one column.

[docs/reference.md](docs/reference.md) has every function, [CHANGELOG.md](CHANGELOG.md) what each version changed.

## License

MIT
