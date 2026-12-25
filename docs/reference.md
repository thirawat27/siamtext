# Reference

Every function of siamtext. What most programs need is in the module `siamtext`; the rest is in modules
of its own, so that a program compiles only what it uses:

| | | brings with it |
|---|---|---|
| `siamtext` | money and numbers in words, dates, IDs, phones, PromptPay, width, order | |
| `siamtext_text` | [letters, cleaning and encodings](#letters-cleaning-and-encodings) | |
| `siamtext_words` | [words, line breaks, wrapping](#words-and-lines) | |
| `siamtext_numbers` | [words back to numbers, English words, counting, tax](#more-with-numbers) | `siamtext`, `ThaiClean` |
| `siamtext_dates` | [dates read back, days from today, holidays, the time in words](#more-with-dates) | `siamtext`, `ThaiClean` |
| `siamtext_pay` | [PromptPay bills, payment codes read back](#bills-and-codes-read-back) | `siamtext` |
| `siamtext_data` | [provinces and postcodes](#provinces-and-postcodes), [banks and account numbers](#banks-and-account-numbers) | `siamtext`, `ThaiClean` |
| `siamtext_sound` | [romanization, syllables, soundex](#how-thai-sounds) | `siamtext`, `ThaiClean` |
| `siamtext_kit` | nine functions [for authors of packages](#for-authors-of-packages) | |

`ThaiClean` is in a small module, `siamtext_clean`, which the others bring. Every module a program imports
costs the compiler a little time: import those you use.

`[...]` may be left out. Text is UTF-8. Names that start with `st`
are the modules' own and may change, but for the nine of `siamtext_kit`.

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
| `ThaiDate(date$, [style$])` | `long` (default) `14 ธันวาคม 2569`, `full` `วันจันทร์ที่ 14 ธันวาคม พ.ศ. 2569`, `short` `14 ธ.ค. 69`, `numeric` `14/12/2569`, `day` `14 ธันวาคม` |
| `ThaiToday([style$])` | today as `ThaiDate` writes it |
| `TodayIso` | today as `YYYY-MM-DD` |
| `ThaiMonthName(month, [short])` | `ธันวาคม`, or `ธ.ค.` when `short` is -1; `""` outside 1 to 12 |
| `ThaiWeekdayName(day, [short])` | 0 `อาทิตย์` to 6 `เสาร์`; `อา.` to `ส.` when `short` is -1 |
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

## Bills and codes read back

`'$IMPORT:'siamtext_pay'`

| | |
|---|---|
| `PromptPayBill(biller$, ref1$, [ref2$], [amount#], [terminal$])` | the text of a QR code that pays a bill: the 15-digit biller ID, one or two references (up to 20 characters) and the name of the till (up to 25), in printable ASCII. `amount#` as above. `""` when one of them is not right |
| `PromptPayValid(payload$)` | -1 when it is the whole text of a payment QR code (EMVCo): every field as long as it says, and the right CRC |
| `PromptPayField(payload$, field$)` | what a payment QR code says; `""` when it is not valid or has no such field |

`PromptPayBill` puts the biller in field `30` (AID `A000000677010112`) and the till in `62`, as in the
Bank of Thailand's Thai QR Code standard. The fields of `PromptPayField`:

| | |
|---|---|
| `kind` | `mobile`, `id`, `ewallet`, `account` or `bill`; `""` for a code that is not PromptPay |
| `target` | `0812345678`, the ID, e-wallet or biller number, or the account with the bank's code before it |
| `amount`, `ref1`, `ref2`, `terminal` | the amount (`100.00`), the references and the till of a bill |
| `name`, `city`, `country`, `currency` | of the shop, when they are there |
| `54`, `30.02` | any field by its number, and one inside another |

## More with numbers

`'$IMPORT:'siamtext_numbers'`

| | |
|---|---|
| `ThaiNumberValue(text$)` | the number that Thai words or figures say: `สองพันยี่สิบเอ็ด` is 2021, `๑.๕ ล้าน` 1500000, `ลบสามจุดห้า` -3.5, `ห้าสิบบาทยี่สิบห้าสตางค์` 50.25. Reads what `BahtText`, `ThaiNumberText`, `ThaiDecimalText` and `ThaiMoney` write. 0 when it is not a number |
| `ThaiNumberValid(text$)` | -1 when `ThaiNumberValue` can read it. The places must go down (`ร้อยพัน` is not a number) and commas stand before three digits. Below 1E18 |
| `ThaiDecimalText(number#, [places])` | with decimals: `สามจุดหนึ่งสี่`. Rounded to `places` (2; 0 to 9), without zeros at the end. `""` for 1E15 and more |
| `ThaiOrdinal(number)` | `ที่สาม`; `""` below 1 |
| `ThaiShortNumber(number#, [places])` | `1.25 ล้าน`, `3.5 หมื่น`, `2 พันล้าน`; below a thousand the number itself. `places` 0 to 6; `""` for 1E15 and more |
| `BahtTextEnglish(amount#)` | `One Thousand Two Hundred Fifty Baht and Fifty Satang`, `One Hundred Baht Only`; rounded and limited as `BahtText` is |
| `ThaiCount(noun$, number, [classifier$])` | a noun, the number and the word Thai counts it with: `แมว 3 ตัว` |
| `ThaiClassifier(noun$)` | that word, for about 120 everyday nouns; `""` for the others |

The tax functions:

| | |
|---|---|
| `ThaiVat(price#, [rate#])` | the VAT on a price without VAT, rounded to the satang (half up). `rate#` is in percent, 7 when left out |
| `ThaiVatInside(total#, [rate#])` | the VAT in a price that includes it: 7 of 107 |
| `ThaiWithholding(price#, rate#)` | the tax the payer keeps back, from the price without VAT. siamtext does not know the rates: they depend on the kind of income |

0 for a rate below 0 or above 1000 and for an amount past the limit of `BahtText`.

## More with dates

`'$IMPORT:'siamtext_dates'`

| | |
|---|---|
| `ThaiDateParse(text$, [today$])` | a Thai date as `YYYY-MM-DD`: `14 ธันวาคม 2569`, `วันจันทร์ที่ 14 ธันวาคม พ.ศ. 2569`, `14 ธ.ค. 69`, `14/12/2569` (the day first), `๑๔-๑๒-๖๙`, `2026-12-14`, and `วันนี้`, `พรุ่งนี้`, `มะรืนนี้`, `เมื่อวาน`, `เมื่อวานซืน`, `อีก 3 วัน`, `3 วันที่แล้ว`. A year from 2400 on is Buddhist, one of two digits is 25xx; after `ค.ศ.` it is Christian. `""` when it is not a date, does not exist, or the weekday written with it is wrong |
| `ThaiRelativeDate(date$, [today$])` | `วันนี้`, `พรุ่งนี้`, `มะรืนนี้`, `เมื่อวาน`, `เมื่อวานซืน`, `อีก 5 วัน`, `5 วันที่แล้ว`, then whole months (`อีก 2 เดือน`) and years (`3 ปีที่แล้ว`) |
| `ThaiTimeText(clock$, [style$])` | `HH:MM` (24 hours, seconds are dropped) as `formal` `สิบสี่นาฬิกาสามสิบนาที` (default), `spoken` `บ่ายสองโมงครึ่ง`, `numeric` `14.30 น.`; `""` when it is not a time |
| `ThaiDateTime(datetime$, [style$])` | `2026-12-14 09:30` (or with `T`) as `14 ธันวาคม 2569 เวลา 09.30 น.`; `""` without a time |
| `ThaiHoliday(date$)` | the name of the public holiday on that day, `""` when there is none |

`today$` is `YYYY-MM-DD`, the real today when left out.

`ThaiHoliday` knows the holidays with a fixed date from 2023 on, and มาฆบูชา, วิสาขบูชา, อาสาฬหบูชา and
เข้าพรรษา of 2023 to 2027. It does not know days off in place of a holiday on a weekend, one-time
holidays, the Ploughing Ceremony, or Chinese and Muslim days. The government can change holidays:
look at its announcement for the year before you count on them.

## Provinces and postcodes

`'$IMPORT:'siamtext_data'`

| | |
|---|---|
| `ThaiProvince(code, [field$])` | the province with this number (10 to 96, as in ISO 3166-2:TH): `th` `เชียงใหม่` (default), `en` `Chiang Mai`, `region` `ภาคเหนือ`, `region_en` `North`, `iso` `TH-50`. `""` for a number that is not a province |
| `ThaiProvinceCode(name$)` | the number of a province from its Thai or English name or ISO code; `จังหวัด`, `จ.`, spaces and capitals do not matter, and `กทม.`, `อยุธยา` and `โคราช` are known. 0 when there is none |
| `ThaiProvinceAt(index)` | the numbers one after another, 1 to 77; 0 outside |
| `ThaiPostcodeProvince(postcode$)` | the number of the province with postcodes like it, 0 when there is none |
| `ThaiPostcodeValid(postcode$, [province])` | -1 for five digits that start like the postcodes of a province, or of that province. The last three digits are not checked against a list |

The regions are the six of geography: `ภาคเหนือ`, `ภาคตะวันออกเฉียงเหนือ`, `ภาคกลาง`, `ภาคตะวันออก`, `ภาคตะวันตก`, `ภาคใต้`.

## Banks and account numbers

`'$IMPORT:'siamtext_data'`

| | |
|---|---|
| `ThaiBank(code$, [field$])` | the bank with this code of the Bank of Thailand (`"004"`): `th` `กสิกรไทย` (default), `en` `Kasikornbank`, `short` `KBANK`, `swift` `KASITHBK`. `""` when it is not known |
| `ThaiBankCode(name$)` | the code from the letters, the SWIFT code, the name or a part of it that only one bank has |
| `ThaiBankAt(index)` | the codes one after another, from 1; `""` after the last |
| `ThaiAccountValid(code$, account$)` | -1 when the number of digits is right for the bank: 10 for most, 12 or 15 for 030, 12 for 033 and 034, 14 for 067 and 069, 10 to 15 where siamtext does not know. It cannot say whether there is such an account |
| `ThaiAccountFormat(account$)` | 10 digits as `123-4-56789-0`; anything else as it was |
| `ThaiMask(text$, [keep], [mark$])` | hides the digits but the last `keep` (4): `X-XXXX-XXXX1-11-9`. All of them when there are no more than `keep` |

## Letters, cleaning and encodings

`'$IMPORT:'siamtext_text'`

| | |
|---|---|
| `ThaiLength(text$)` | the number of letters, each with its marks above and below: `ที่นี่` is 2 |
| `ThaiLeft(text$, count)`, `ThaiRight(text$, count)`, `ThaiMid(text$, start, [count])` | like `LEFT$`, `RIGHT$` and `MID$`, but they count as `ThaiLength` does and never cut a character or take a mark from its letter |
| `HasThai(text$)` | -1 when there is a Thai character in it |
| `ThaiClusters(text$, parts$())` | splits into character clusters, the pieces a line or a word never ends in: `เรีย`, `น`, `รู้`. Makes `parts$()` anew from 1 and gives their number |
| `ThaiClean(text$)` | text as it should be typed: marks in the right order and only once, `ํ` and `า` as `ำ`, `เเ` as `แ`, no zero-width characters. Use it before you store, compare or search |
| `ThaiFromKeys(text$)` | Thai typed with the keyboard set to English: `l;ylfu` is `สวัสดี` (Kedmanee layout) |
| `ThaiToKeys(text$)` | the other way: `้ำสสน` is `hello` |
| `ThaiToCp874(text$, [unknown$])` | UTF-8 to CP874 (TIS-620 with a few signs more), for old files and receipt printers; `unknown$` (`?`) for a character it does not have |
| `ThaiFromCp874(bytes$, [unknown$])` | CP874 or TIS-620 to UTF-8 |

## How Thai sounds

`'$IMPORT:'siamtext_sound'`

| | |
|---|---|
| `ThaiSoundex(text$, [system$])` | a code that words of the same sound share, for finding names: `รัก` and `รักษ์` are both `ร1000`. `lk82` (5 characters, default) or `udom83` (7). One word at a time |
| `ThaiRomanize(text$, [capitals])` | Latin letters by the Royal Thai General System: `เชียงใหม่` is `chiangmai`. Put spaces where you want them. `capitals` -1: a capital letter at the start of every word |
| `ThaiSyllables(text$, parts$())` | splits words into syllables as they are written (`วัฒ`, `นา`); array and result as with `ThaiClusters` |

Reading Thai needs a dictionary for words that are not said as they are spelled. siamtext uses rules
and a list of 164 common roots instead. Compared with the English names in a list of 5,212
subdistricts, 95 in 100 come out the same (94 before the list was improved with some of them); for
other text expect less. Do not use it for names on documents without a look.

## Words and lines

`'$IMPORT:'siamtext_words'`. Its word list adds about 75 KB to a program and takes about 3 ms to read, at
the first use. A paragraph that fits in the line is wrapped without it.

| | |
|---|---|
| `ThaiWords(text$, words$(), [all])` | splits into words; makes `words$()` anew from 1 and gives their number. Numbers, words of other scripts and signs are pieces too. Spaces and line ends are left out, but not when `all` is -1: then the pieces joined are `text$` again |
| `ThaiWrap(text$, columns, [lineEnd$])` | breaks lines between words so that none is wider than `columns` (as `ThaiWidth` counts). Line ends in the text stay; no line starts with `ๆ`, `ฯ`, `)` and the like; a word wider than a line is cut between clusters. `lineEnd$` is `CHR$(10)` when left out |
| `ThaiBreaks(text$, places&())` | the places where a line may end, by the same rules, for programs that measure in pixels or points: bytes of `text$`, from 1, and their number. The last is `LEN(text$)` |
| `ThaiAddWord word$` | teaches it a name or a term, until the program ends |

The words are the 16,000 most frequent ones of the Thai National Corpus and the Thai Textbook
Corpus, from the word lists of [PyThaiNLP](https://github.com/PyThaiNLP/pythainlp) (CC0 1.0). The split with the
most frequent words wins. On two sets of sentences split by hand (Universal Dependencies TUD and PUD)
the ends of words are right with an F1 of 0.93 and 0.89, about the same as the ICU library of Windows
(0.92 and 0.89). Names and new words are where it goes wrong.

## For packages and programs that draw text

These make no arrays, so they can run in every frame. `at` is the byte where a character starts.
`ThaiWidth` is in `siamtext`, the others in `siamtext_text`.

| | |
|---|---|
| `ThaiWidth(text$)` | columns, see below |
| `ThaiCut(text$, columns)` | the start of `text$` that is at most `columns` wide; never cuts a character or takes a mark from its letter |
| `ThaiMarkAt(text$, at)` | -1 when the character there stands above or below the letter before it and takes no room of its own |
| `ThaiNextLetter(text$, at)` | the byte after the letter there and all its marks; `LEN(text$) + 1` after the last. For a caret, Backspace, and drawing letter by letter |
| `ThaiNextCluster(text$, at)` | the same for a cluster: where a word that is too long for a line may be cut |

Laying out text in pixels: ask `ThaiBreaks` once for each text and keep the places, then add up the
widths of the pieces.

```basic
'$IMPORT:'siamtext_words'
REDIM places(1 TO 1) AS LONG
n = ThaiBreaks(text$, places())
start = 1: last = 0
FOR k = 1 TO n
    IF last >= start AND _PRINTWIDTH(RTRIM$(MID$(text$, start, places(k) - start + 1))) > 300 THEN
        PRINT RTRIM$(MID$(text$, start, last - start + 1)): start = last + 1
    END IF
    last = places(k)
NEXT
PRINT MID$(text$, start)
```

## For authors of packages

A program that imports a package gets the names of everything the package imports. If a package
imports `siamtext`, a program that has its own `BahtText` or `TodayIso` stops compiling. So a package
imports `siamtext_kit`, a small module that imports nothing, and uses these names, which do not
change:

| `siamtext_kit` | the same as |
|---|---|
| `stDate(date$, [style$])` | `ThaiDate` |
| `stMonthName(month, [short])` | `ThaiMonthName` |
| `stWeekdayName(day, [short])` | `ThaiWeekdayName` |
| `stBuddhistYear(year)`, `stChristianYear(year)` | `BuddhistYear`, `ChristianYear` |
| `stWidth(text$)` | `ThaiWidth` |
| `stMarkAt(text$, at)` | `ThaiMarkAt` |
| `stNextCluster(text$, at)` | `ThaiNextCluster` |
| `stSortKey(text$)` | `ThaiSortKey` |

Every other name in it is its own and may change. `siamtext_text` and `siamtext_words` do
not import `siamtext`, the other modules do: use them in an optional module of the package.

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
