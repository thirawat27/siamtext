' A PromptPay payment: asks for a number and an amount, checks them, and
' prints the text of the QR code. Paste the text into any QR maker and scan
' it with a Thai bank app.
'   qb run examples/promptpay.bas
'$IMPORT:'siamtext'
$CONSOLE:ONLY
LINE INPUT "PromptPay number (mobile or Thai ID): ", who$
IF NOT ThaiPhoneValid(who$) AND NOT ThaiIdValid(who$) THEN PRINT "That is not a Thai mobile number or ID.": SYSTEM 1
LINE INPUT "Amount in baht (Enter for any): ", amount$
amount# = VAL(amount$)
IF ThaiPhoneValid(who$) THEN PRINT "To: "; ThaiPhoneFormat(who$) ELSE PRINT "To: "; ThaiIdFormat(who$)
IF amount# > 0 THEN PRINT "Amount: "; BahtText(amount#)
PRINT PromptPayPayload(who$, amount#)
SYSTEM
