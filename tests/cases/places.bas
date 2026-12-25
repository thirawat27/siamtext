' Provinces, postcodes, banks, account numbers, masking.
'$IMPORT:'siamtext_data'
$CONSOLE:ONLY
DIM t AS STRING, b AS STRING
PRINT ThaiProvince(50); "|"; ThaiProvince(50, "en"); "|"; ThaiProvince(50, "region"); "|"; ThaiProvince(50, "region_en"); "|"; ThaiProvince(50, "iso"); "|"; ThaiProvince(97); "|"; ThaiProvince(-1); "|"; ThaiProvince(50, "x"); "|"
DO
    READ t: IF t = "end" THEN EXIT DO
    PRINT ThaiProvinceCode(t);
LOOP
PRINT
DATA "เชียงใหม่","จังหวัดเชียงใหม่","จ.เชียงใหม่","chiang mai","TH-50","กทม.","อยุธยา","Lopburi","เชียง","","end"
' every province is found by its names
FOR i = 1 TO 77
    c& = ThaiProvinceAt(i)
    IF ThaiProvinceCode(ThaiProvince(c&)) <> c& OR ThaiProvinceCode(ThaiProvince(c&, "en")) <> c& OR ThaiProvince(c&, "region") = "" THEN PRINT "province"; c&
NEXT
PRINT ThaiProvinceAt(1); ThaiProvinceAt(77); ThaiProvinceAt(0); ThaiProvinceAt(78)
PRINT ThaiPostcodeProvince("50200"); ThaiPostcodeProvince("๑๐๒๐๐"); ThaiPostcodeProvince("10270"); ThaiPostcodeProvince("11000"); ThaiPostcodeProvince("19000"); ThaiPostcodeProvince("5020"); ThaiPostcodeProvince("")
PRINT ThaiPostcodeValid("50200"); ThaiPostcodeValid("50200", 50); ThaiPostcodeValid("50200", 51); ThaiPostcodeValid("58130", 58); ThaiPostcodeValid("58130", 50); ThaiPostcodeValid("5o200")
PRINT ThaiBank("004"); "|"; ThaiBank("004", "en"); "|"; ThaiBank("004", "short"); "|"; ThaiBank("004", "swift"); "|"; ThaiBank("999"); "|"; ThaiBank("4"); "|"; ThaiBank(""); "|"
PRINT ThaiBankCode("SCB"); "|"; ThaiBankCode("ธนาคารกรุงเทพ"); "|"; ThaiBankCode("ธ.ก.ส."); "|"; ThaiBankCode("กรุงศรี"); "|"; ThaiBankCode("KASITHBK"); "|"; ThaiBankCode("bank"); "|"; ThaiBankCode(""); "|"
i = 1
DO
    b = ThaiBankAt(i): IF b = "" THEN EXIT DO
    IF ThaiBank(b) = "" OR ThaiBank(b, "en") = "" OR ThaiBankCode(ThaiBank(b)) <> b THEN PRINT "bank "; b
    i = i + 1
LOOP
PRINT i - 1; ThaiBankAt(0); "|"
PRINT ThaiAccountValid("004", "123-4-56789-0"); ThaiAccountValid("004", "12345678901"); ThaiAccountValid("030", "123456789012"); ThaiAccountValid("004", "12345x7890"); ThaiAccountValid("999", "1234567890"); ThaiAccountValid("004", "")
PRINT ThaiAccountFormat("1234567890"); "|"; ThaiAccountFormat("๑๒๓ ๔๕๖๗๘๙๐"); "|"; ThaiAccountFormat("12345"); "|"
PRINT ThaiMask("1-1111-11111-11-9"); "|"; ThaiMask("081-234-5678", 3, "*"); "|"; ThaiMask("1234"); "|"; ThaiMask("12345", 0); "|"; ThaiMask("12345", -5); "|"; ThaiMask("ไม่มีเลข"); "|"; ThaiMask(""); "|"
SYSTEM
