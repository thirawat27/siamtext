' Thai IDs, phone numbers and PromptPay payloads.
'$IMPORT:'siamtext'
$CONSOLE:ONLY
FOR i = 1 TO 7
    READ s$
    PRINT s$; ": "; ThaiIdValid(s$); " "; ThaiIdFormat(s$)
NEXT
DATA "1111111111119","1-1111-11111-11-9","1111111111118","1234567890121","0105536000315","111111111111","1111111111119x"
FOR i = 1 TO 11
    READ s$
    PRINT s$; ": "; ThaiPhoneValid(s$); " "; ThaiPhoneFormat(s$)
NEXT
DATA "0812345678","081 234 5678","+66812345678","66812345678","021234567","053123456","0012345678","081234567","08x2345678","(02) 123-4567","๐๘๑๒๓๔๕๖๗๘"
PRINT PromptPayPayload("0801234567")
PRINT PromptPayPayload("081-234-5678", 100)
PRINT PromptPayPayload("1-1111-11111-11-1")
PRINT PromptPayPayload("0812345678", 4.22)
PRINT HEX$(Crc16Ccitt("123456789"))
SYSTEM
