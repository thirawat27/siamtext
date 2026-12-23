' A PromptPay payment: asks for a number and an amount, checks them, and
' prints the text of the QR code. Paste the text into any QR maker and scan
' it with a Thai bank app.
'   qb run examples/promptpay.bas
'$IMPORT:'siamtext'
$CONSOLE:ONLY
LINE INPUT "PromptPay number (mobile or Thai ID): ", who$
IF PromptPayPayload(who$) = "" THEN PRINT "That is not a Thai mobile number or ID.": SYSTEM 1
LINE INPUT "Amount in baht (Enter for any): ", amount$
' VAL stops at a comma: 1,000 would be 1 baht
FOR i = 1 TO LEN(amount$)
    c$ = MID$(amount$, i, 1)
    IF c$ <> "," AND c$ <> " " THEN digits$ = digits$ + c$
    IF INSTR("0123456789., ", c$) = 0 THEN PRINT "That is not an amount.": SYSTEM 1
NEXT
IF INSTR(INSTR(digits$, ".") + 1, digits$, ".") > 0 AND INSTR(digits$, ".") > 0 THEN PRINT "That is not an amount.": SYSTEM 1
amount# = VAL(digits$)
payload$ = PromptPayPayload(who$, amount#)
IF payload$ = "" THEN PRINT "That amount cannot be paid.": SYSTEM 1
IF ThaiPhoneValid(who$) THEN PRINT "To: "; ThaiPhoneFormat(who$) ELSE PRINT "To: "; ThaiIdFormat(who$)
IF amount# > 0 THEN PRINT "Amount: "; BahtText(amount#)
PRINT payload$
SYSTEM
