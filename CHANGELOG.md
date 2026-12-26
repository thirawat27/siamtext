# Changelog

All notable changes to siamtext are written here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-12-26

### Added

- `siamtext_words`: `ThaiWords`, `ThaiWrap`, `ThaiBreaks` and `ThaiAddWord` split Thai text into words and break lines between them, with a list of 16,000 words.
- `siamtext_text`: letters counted with their marks (`ThaiLength`, `ThaiLeft`, `ThaiRight`, `ThaiMid`, `ThaiCut`, `ThaiMarkAt`, `ThaiNextLetter`), clusters (`ThaiNextCluster`, `ThaiClusters`), `HasThai`, `ThaiClean` for text typed in the wrong order, `ThaiFromKeys` and `ThaiToKeys` for the wrong keyboard, `ThaiToCp874` and `ThaiFromCp874`.
- `siamtext_numbers`: Thai words read back (`ThaiNumberValue`, `ThaiNumberValid`), `ThaiDecimalText`, `ThaiOrdinal`, `ThaiShortNumber`, `BahtTextEnglish`, `ThaiCount`, `ThaiClassifier`, `ThaiVat`, `ThaiVatInside`, `ThaiWithholding`.
- `siamtext_dates`: `ThaiDateParse`, `ThaiRelativeDate`, `ThaiHoliday`, `ThaiTimeText`, `ThaiDateTime`.
- `siamtext_pay`: `PromptPayBill`, `PromptPayValid` and `PromptPayField` make bill payment codes and read payment codes back.
- `siamtext_data`: provinces, postcodes, banks, account numbers, and `ThaiMask`.
- `siamtext_sound`: `ThaiRomanize`, `ThaiSyllables`, `ThaiSoundex`.
- `siamtext_kit`: nine functions under names of their own, for packages that must not take names like `TodayIso` from the programs that use them.
- `ThaiDate` has the style `day` (`14 ธันวาคม`), and `ThaiWeekdayName` a second argument for short names (`จ.`).
- Examples `invoice`, `reader` and `qr-bill`.

### Changed

- ID and phone checks, PromptPay codes, dates, sort keys and `ThaiSort` are faster. Their results are the same.
- `siamtext` imports `siamtext_kit`; `qbit` installs both.

### Upgrading

- Programs written for 0.2.0 compile and give the same results without a change. The module `siamtext` has the same public names as before; the new functions need the import line of their module.
- Names that start with `st` were always private. Some are gone: a program that used one needs a copy of its own.
- Sort keys saved with 0.2.0 stay valid.

## [0.2.0] - 2026-12-23

### Added

- `ThaiMoney`: money in figures, with commas and two decimals.

### Changed

- `PromptPayPayload` gives `""` for a target or an amount that is not right, so that no money goes to a wrong number. Phone numbers that start with 01 are refused.
- `BahtText` gives `""` for more than 15 digits of baht and `ThaiNumberText` beyond ±9007199254740992, both also for infinity.
- `ThaiSort` stays fast with long lists.

### Fixed

- `BahtText` rounds 1.005 to 1.01, not to 1.00.
- `ThaiSortKey` compares the tone marks of words with a leading vowel in the right place. Keys saved with 0.1.0 have to be made again.

## [0.1.0] - 2026-12-14

- First release: baht and numbers in words, Thai digits, Buddhist-era dates, ID, tax and phone numbers, PromptPay codes, display width, and Thai dictionary order.
