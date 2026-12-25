' A bill to pay by phone: siamtext makes the text of the PromptPay code and the
' amount in words, codemark the QR picture.
'   qbit install codemark
'   qb run examples/with-packages/qr-bill.bas
'$IMPORT:'siamtext_pay'
'$IMPORT:'siamtext_numbers'
'$IMPORT:'codemark'
$CONSOLE:ONLY
DIM bill AS STRING
amount# = ThaiNumberValue("หนึ่งพันสองร้อยห้าสิบบาทห้าสิบสตางค์")
bill = PromptPayBill("099999999999990", "INV001", "", amount#)
IF NOT PromptPayValid(bill) THEN PRINT "the bill is not right": SYSTEM 1
PRINT QrText(bill)
PRINT "Reference " + PromptPayField(bill, "ref1") + "  " + ThaiMoney(amount#) + " baht"
PRINT "(" + BahtText(amount#) + ")"
QrSavePng "qr-bill.png", bill
PRINT "qr-bill.png"
SYSTEM
