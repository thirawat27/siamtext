' PromptPay bills, and reading QR payments back.
'$IMPORT:'siamtext_pay'
'$IMPORT:'siamtext'
$CONSOLE:ONLY
DIM b AS STRING, p AS STRING
PRINT PromptPayBill("099999999999990", "INV001")
b = PromptPayBill("0-9999-99999-99-9 90", "CUST9", "JAN26", 1250.5, "TILL1")
PRINT b
PRINT PromptPayBill("1234567890123", "A"); "|"; PromptPayBill("099999999999990", ""); "|"; PromptPayBill("099999999999990", "123456789012345678901"); "|"; PromptPayBill("099999999999990", "บิล"); "|"; PromptPayBill("099999999999990", "A", "", 0.001); "|"
CALL ShowAll(b)
CALL ShowAll(PromptPayPayload("081-234-5678", 100))
CALL ShowAll(PromptPayPayload("1-1111-11111-11-9"))
CALL ShowAll(PromptPayPayload("012345678901234"))
CALL ShowAll("00020101021129370016A000000677010111041300412345678905802TH530376463040D7E")
CALL ShowAll("00020126070003x.y5802SG5904SHOP6004CITY630448FF")
PRINT PromptPayField(b, "54"); "|"; PromptPayField(b, "30.02"); "|"; PromptPayField(b, "99"); "|"; PromptPayField(b, "x"); "|"; PromptPayField(b, ""); "|"
PRINT PromptPayField("00020126070003x.y5802SG5904SHOP6004CITY630448FF", "name"); "|"; PromptPayField("00020126070003x.y5802SG5904SHOP6004CITY630448FF", "city"); "|"; PromptPayField("00020126070003x.y5802SG5904SHOP6004CITY630448FF", "country"); "|"
' one character that is wrong anywhere makes the code not valid
FOR i = 1 TO LEN(b)
    p = b: MID$(p, i, 1) = CHR$(ASC(p, i) XOR 1)
    IF PromptPayValid(p) THEN PRINT "taken with a wrong character at"; i
NEXT
PRINT PromptPayValid(b); PromptPayValid(LEFT$(b, LEN(b) - 4) + LCASE$(RIGHT$(b, 4))); PromptPayValid(LEFT$(b, LEN(b) - 1)); PromptPayValid(b + "0"); PromptPayValid(""); PromptPayValid("0002015999ab6304DFD7"); PromptPayValid(STRING$(5000, "0"))
SYSTEM

SUB ShowAll (payload AS STRING)
    PRINT PromptPayField(payload, "kind"); "|"; PromptPayField(payload, "target"); "|"; PromptPayField(payload, "amount"); "|"; PromptPayField(payload, "ref1"); "|"; PromptPayField(payload, "ref2"); "|"; PromptPayField(payload, "terminal")
END SUB
