'===============================================================================
' siamtext_pay ('$IMPORT:'siamtext_pay')
'===============================================================================
' PromptPay bills, and reading payment codes back:
'
'   bill$ = PromptPayBill("099999999999990", "INV001", "", 100)
'   IF PromptPayValid(bill$) THEN PRINT PromptPayField(bill$, "amount")
'
' PromptPayBill, PromptPayValid, PromptPayField. PromptPayPayload is in siamtext, which
' this module brings with it.
'
' Names that start with st are the module's own and may change.
'===============================================================================

'$IMPORT:'siamtext'

' The text of a PromptPay QR code that pays a bill: biller is the 15-digit biller
' ID (tax number and 2 digits), ref1 and ref2 the reference numbers the shop
' finds the payment by (up to 20 letters and digits; ref2 may be left out), amount
' as in PromptPayPayload, terminal the name of the till (up to 25). "" when one of
' them is not right.
FUNCTION PromptPayBill$ (biller AS STRING, ref1 AS STRING, OPTIONAL ref2 AS STRING = "", OPTIONAL amount AS DOUBLE = 0, OPTIONAL terminal AS STRING = "")
    DIM d AS STRING, m AS STRING, till AS STRING
    PromptPayBill$ = ""
    d = stDashed$(ArabicDigits$(biller))
    IF LEN(d) <> 15 THEN EXIT FUNCTION
    IF ref1 = "" OR NOT stPlain(ref1, 20) OR NOT stPlain(ref2, 20) OR NOT stPlain(terminal, 25) THEN EXIT FUNCTION
    m = stTlv$("00", "A000000677010112") + stTlv$("01", d) + stTlv$("02", ref1)
    IF ref2 <> "" THEN m = m + stTlv$("03", ref2)
    IF terminal <> "" THEN till = stTlv$("62", stTlv$("07", terminal))
    PromptPayBill$ = stPayment$(stTlv$("30", m), amount, till)
END FUNCTION

' -1 when payload is the whole text of a payment QR code (EMVCo): it starts with
' 000201, every field is as long as it says and the check sum at the end is right.
FUNCTION PromptPayValid% (payload AS STRING)
    DIM p AS LONG, n AS LONG, body AS STRING
    PromptPayValid% = 0
    IF LEN(payload) < 18 OR LEN(payload) > 1000 OR LEFT$(payload, 6) <> "000201" THEN EXIT FUNCTION
    body = LEFT$(payload, LEN(payload) - 4)
    IF RIGHT$(body, 4) <> "6304" THEN EXIT FUNCTION
    p = 1
    DO WHILE p <= LEN(payload)
        n = stTlvLength(payload, p): IF n < 0 THEN EXIT FUNCTION
        ' the check sum is the last field, and there is one
        IF MID$(payload, p, 2) = "63" AND p <> LEN(payload) - 7 THEN EXIT FUNCTION
        p = p + 4 + n
    LOOP
    IF p <> LEN(payload) + 1 THEN EXIT FUNCTION
    IF UCASE$(RIGHT$(payload, 4)) = RIGHT$("000" + HEX$(Crc16Ccitt&(body)), 4) THEN PromptPayValid% = -1
END FUNCTION

' What a payment QR code says, "" when the code is not valid or has no such field:
'   "kind"      mobile, id, ewallet, account, bill, or "" when it is not PromptPay
'   "target"    0812345678, the ID, e-wallet or biller number, or the account
'               (3 digits of the bank, then the number)
'   "amount"    100.00
'   "ref1" "ref2" "terminal"   of a bill
'   "name" "city" "country" "currency"
'   "54", "30.02"   any field by its number, and one inside another
FUNCTION PromptPayField$ (payload AS STRING, field AS STRING)
    DIM f AS STRING, pay AS STRING, kind AS STRING, target AS STRING, v AS STRING, p AS LONG
    PromptPayField$ = ""
    IF field = "" OR NOT PromptPayValid(payload) THEN EXIT FUNCTION
    f = LCASE$(field)
    SELECT CASE f
        CASE "amount": PromptPayField$ = stTlvFind$(payload, "54"): EXIT FUNCTION
        CASE "name": PromptPayField$ = stTlvFind$(payload, "59"): EXIT FUNCTION
        CASE "city": PromptPayField$ = stTlvFind$(payload, "60"): EXIT FUNCTION
        CASE "country": PromptPayField$ = stTlvFind$(payload, "58"): EXIT FUNCTION
        CASE "currency": PromptPayField$ = stTlvFind$(payload, "53"): EXIT FUNCTION
        CASE "terminal": PromptPayField$ = stTlvFind$(stTlvFind$(payload, "62"), "07"): EXIT FUNCTION
        CASE "kind", "target", "ref1", "ref2"
        CASE ELSE
            ' numbers: 54 or 30.02
            v = payload
            DO WHILE f <> ""
                p = INSTR(f, "."): IF p = 0 THEN p = LEN(f) + 1
                IF p <> 3 OR LEN(stOnlyDigits$(LEFT$(f, 2))) <> 2 THEN EXIT FUNCTION
                v = stTlvFind$(v, LEFT$(f, 2)): f = MID$(f, 4)
            LOOP
            PromptPayField$ = v: EXIT FUNCTION
    END SELECT

    pay = stTlvFind$(payload, "30")
    IF stTlvFind$(pay, "00") = "A000000677010112" THEN
        kind = "bill": target = stTlvFind$(pay, "01")
        IF f = "ref1" THEN PromptPayField$ = stTlvFind$(pay, "02")
        IF f = "ref2" THEN PromptPayField$ = stTlvFind$(pay, "03")
    ELSE
        pay = stTlvFind$(payload, "29")
        v = stTlvFind$(pay, "00")
        IF v = "A000000677010111" OR v = "A000000677010114" THEN
            IF stTlvFind$(pay, "01") <> "" THEN
                kind = "mobile": target = stTlvFind$(pay, "01")
                IF LEFT$(target, 4) = "0066" THEN target = "0" + MID$(target, 5)
            ELSEIF stTlvFind$(pay, "02") <> "" THEN
                kind = "id": target = stTlvFind$(pay, "02")
            ELSEIF stTlvFind$(pay, "03") <> "" THEN
                kind = "ewallet": target = stTlvFind$(pay, "03")
            ELSEIF stTlvFind$(pay, "04") <> "" THEN
                kind = "account": target = stTlvFind$(pay, "04")
            END IF
        END IF
    END IF
    IF f = "kind" THEN PromptPayField$ = kind
    IF f = "target" THEN PromptPayField$ = target
END FUNCTION

'-------------------------------------------------------------------------------
' The module's own
'-------------------------------------------------------------------------------

' Printable ASCII, up to size characters, no space at the ends.
FUNCTION stPlain% (text AS STRING, size AS LONG)
    DIM i AS LONG
    stPlain% = 0
    IF LEN(text) > size OR LTRIM$(RTRIM$(text)) <> text THEN EXIT FUNCTION
    FOR i = 1 TO LEN(text)
        IF ASC(text, i) < 32 OR ASC(text, i) > 126 THEN EXIT FUNCTION
    NEXT
    stPlain% = -1
END FUNCTION

' The length of the value of the field at p (2 digits of its number, 2 of the
' length, the value); -1 when there is no whole field there.
FUNCTION stTlvLength& (data AS STRING, p AS LONG)
    DIM n AS LONG
    stTlvLength& = -1
    IF p + 3 > LEN(data) THEN EXIT FUNCTION
    IF LEN(stOnlyDigits$(MID$(data, p, 4))) <> 4 THEN EXIT FUNCTION
    n = VAL(MID$(data, p + 2, 2))
    IF p + 3 + n > LEN(data) THEN EXIT FUNCTION
    stTlvLength& = n
END FUNCTION

' The value of field id, "" when data does not have it.
FUNCTION stTlvFind$ (data AS STRING, id AS STRING)
    DIM p AS LONG, n AS LONG
    stTlvFind$ = ""
    p = 1
    DO WHILE p <= LEN(data)
        n = stTlvLength(data, p): IF n < 0 THEN EXIT FUNCTION
        IF MID$(data, p, 2) = id THEN stTlvFind$ = MID$(data, p + 4, n): EXIT FUNCTION
        p = p + 4 + n
    LOOP
END FUNCTION
