# Reference

Every function of siamtext. `[...]` may be left out. Text is UTF-8. Names that start with `st`
are the module's own and may change.

## Numbers in words

| | |
|---|---|
| `ThaiMoney(amount#)` | money in figures, with commas and two decimals: `1,234.50`. Rounded and limited as `BahtText` is |
| `BahtText(amount#)` | money in Thai words. Rounded to the satang (half up); `ถ้วน` when there are no satang; `ศูนย์บาทถ้วน` for 0; `ลบ` before a negative amount. Up to 15 digits of baht; `""` for more, and for infinity |
| `ThaiNumberText(number#)` | a whole number in Thai words; decimals are dropped. `""` for infinity and beyond ±9007199254740992, where a `DOUBLE` no longer holds every digit |
| `ThaiDigits(text$)` | 0-9 as ๐-๙; everything else stays |
| `ArabicDigits(text$)` | ๐-๙ as 0-9; everything else stays |

A 1 in the units is `เอ็ด` when a digit comes before it, also across millions:
`11 สิบเอ็ด`, `101 หนึ่งร้อยเอ็ด`, `1000001 หนึ่งล้านเอ็ด`. 20 is `ยี่สิบ`. Millions repeat:
`1000000000000 หนึ่งล้านล้าน`.

## Dates

`date$` is `YYYY-MM-DD` in the Christian era; a time after it (`2026-12-14 09:00`, or `T` in place
of the space) is not read. A date that does not exist gives `""` (or -1).

| | |
|---|---|
| `ThaiDate(date$, [style$])` | `long` (default) `14 ธันวาคม 2569`, `full` `วันจันทร์ที่ 14 ธันวาคม พ.ศ. 2569`, `short` `14 ธ.ค. 69`, `numeric` `14/12/2569` |
| `ThaiToday([style$])` | today as `ThaiDate` writes it |
| `TodayIso` | today as `YYYY-MM-DD` |
| `ThaiMonthName(month, [short])` | `ธันวาคม`, or `ธ.ค.` when `short` is -1; `""` outside 1 to 12 |
| `ThaiWeekdayName(day)` | 0 `อาทิตย์` to 6 `เสาร์` |
| `WeekdayOf(date$)` | 0 Sunday to 6 Saturday; -1 for a date that does not exist |
| `BuddhistYear(year)`, `ChristianYear(year)` | +543 and -543 |

## IDs and phone numbers

| | |
|---|---|
| `ThaiIdValid(id$)` | -1 for 13 digits whose last is the check digit: `(11 - (d1*13 + d2*12 + ... + d12*2) MOD 11) MOD 10`. Dashes and spaces may be in it; anything else makes it not valid. The same check is used for tax numbers |
| `ThaiIdFormat(id$)` | `1-2345-67890-12-1`; anything that is not 13 digits with dashes or spaces comes back as it was |
| `ThaiPhoneValid(phone$)` | 10 digits starting with 06, 08 or 09, or 9 digits starting with 0 and an area code (none starts with 0 or 1). `+66` or `66` in front is read as 0. Spaces, `-`, `(`, `)`, `.` and Thai digits are allowed |
| `ThaiPhoneFormat(phone$)` | `081-234-5678`, `02-123-4567` (Bangkok), `053-123-456`; not valid: as it was |

## PromptPay

| | |
|---|---|
| `PromptPayPayload(target$, [amount#])` | the text of a PromptPay QR code. `target$`: a mobile number that `ThaiPhoneValid` takes (sent as `0066` and 9 digits), 13 digits that `ThaiIdValid` takes (ID or tax number) or 15 digits (e-wallet); Thai digits, dashes and spaces are allowed. Anything else, a fixed line or a wrong check digit too, gives `""`. With `amount#` above 0 the code is for one payment of that amount (point of initiation 12), else any amount (11). `""` for an amount that rounds to 0.00 or to 10,000,000,000.00 and more (the QR code has room for 13 characters) |
| `Crc16Ccitt(text$)` | CRC-16/CCITT-FALSE: start `FFFF`, polynomial `1021`; `HEX$(Crc16Ccitt("123456789"))` is `29B1` |

The payload has the fields `00` (version 01), `01` (11 or 12), `29` (PromptPay: AID
`A000000677010111` and the target), `58` (`TH`), `53` (`764`, baht), `54` (the amount, two
decimals) and `63` (the CRC of everything before it, with `6304`).

## Thai text on screen

| | |
|---|---|
| `ThaiWidth(text$)` | columns on screen: one for every character but the marks above and below the line (U+0E31, U+0E34 to U+0E3A, U+0E47 to U+0E4E) |
| `ThaiPadRight(text$, columns)` | spaces after it up to `columns`; longer text is not cut |
| `ThaiPadLeft(text$, columns)` | spaces before it |

## Thai dictionary order

| | |
|---|---|
| `ThaiSortKey(text$)` | a key to compare with `<` and `>`: a leading vowel (เ แ โ ใ ไ) goes after the consonant that follows it, and the tone marks (่ ้ ๊ ๋) are compared only after the rest. Keys saved by version 0.1.0 differ for words with a leading vowel: make them again |
| `ThaiCompare(a$, b$)` | -1, 0 or 1 |
| `ThaiSort items$(), [first], [last]` | sorts the array, or a part of it, in that order; equal keys keep their order |

The order is the one of Thai dictionaries for most words. Words that differ only in rarer marks
(such as ็ or ์) are ordered by those marks' code points.
