' An order as a customer types it, read back into numbers; then the bill with
' VAT and withholding tax, and the text of a QR code that pays it.
'   qb run examples/invoice.bas
'$IMPORT:'siamtext_pay'
'$IMPORT:'siamtext_numbers'
'$IMPORT:'siamtext_dates'
'$IMPORT:'siamtext_data'
$CONSOLE:ONLY
DIM due AS STRING, bank AS STRING, bill AS STRING
price# = ThaiNumberValue("หนึ่งหมื่นสองพันบาท")
due = ThaiDateParse("อีก 7 วัน")
province& = ThaiProvinceCode("จ.เชียงใหม่")

vat# = ThaiVat(price#)
tax# = ThaiWithholding(price#, 3)
total# = price# + vat# - tax#

PRINT "Send to: " + ThaiProvince(province&, "en") + " (" + ThaiProvince(province&) + ", " + ThaiProvince(province&, "region") + ")"
PRINT "Due: " + ThaiDate(due, "full") + " (" + ThaiRelativeDate(due) + ")"
IF ThaiHoliday(due) <> "" THEN PRINT "Holiday: " + ThaiHoliday(due)
PRINT ThaiPadRight("Price", 24); ThaiPadLeft(ThaiMoney(price#), 14)
PRINT ThaiPadRight("VAT 7%", 24); ThaiPadLeft(ThaiMoney(vat#), 14)
PRINT ThaiPadRight("Withholding tax 3%", 24); ThaiPadLeft(ThaiMoney(-tax#), 14)
PRINT ThaiPadRight("To pay", 24); ThaiPadLeft(ThaiMoney(total#), 14)
PRINT BahtText(total#)
PRINT BahtTextEnglish(total#)

bank = ThaiBankCode("กสิกรไทย")
PRINT "Bank: " + ThaiBank(bank) + " (" + ThaiBank(bank, "short") + ") " + ThaiMask(ThaiAccountFormat("1234567890"))
bill = PromptPayBill("099999999999990", "INV001", "", total#)
PRINT bill
PRINT PromptPayField(bill, "kind"); " "; PromptPayField(bill, "ref1"); " "; PromptPayField(bill, "amount")
SYSTEM
