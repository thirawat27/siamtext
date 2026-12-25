'===============================================================================
' siamtext_data ('$IMPORT:'siamtext_data')
'===============================================================================
' Provinces, postcodes, banks and account numbers:
'
'   PRINT ThaiProvince(50), ThaiProvinceCode("จ.เชียงใหม่")
'   PRINT ThaiBank("004"), ThaiBankCode("SCB")
'
' ThaiProvince, ThaiProvinceCode, ThaiProvinceAt, ThaiPostcodeProvince,
' ThaiPostcodeValid, ThaiBank, ThaiBankCode, ThaiBankAt, ThaiAccountValid,
' ThaiAccountFormat, ThaiMask.
'
' Names that start with st are the module's own and may change.
'===============================================================================

'$IMPORT:'siamtext'
'$IMPORT:'siamtext_clean'

'-------------------------------------------------------------------------------
' Provinces and postcodes
'-------------------------------------------------------------------------------

' About the province with this number (10 Bangkok to 96 Narathiwat, as in
' ISO 3166-2:TH and at the start of district codes). field:
'   "th"        เชียงใหม่ (the default)
'   "en"        Chiang Mai
'   "region"    ภาคเหนือ (the six regions of geography)
'   "region_en" North
'   "iso"       TH-50
' "" for a number that is not a province.
FUNCTION ThaiProvince$ (code AS LONG, OPTIONAL field AS STRING = "th")
    DIM row AS STRING, r AS LONG
    ThaiProvince$ = ""
    row = stRow$(stProvinces$, LTRIM$(STR$(code)))
    IF row = "" THEN EXIT FUNCTION
    r = INSTR("NICEWS", stPart$(row, 4))
    SELECT CASE LCASE$(field)
        CASE "th": ThaiProvince$ = stPart$(row, 2)
        CASE "en": ThaiProvince$ = stPart$(row, 3)
        CASE "region": ThaiProvince$ = stPart$("ภาคเหนือ|ภาคตะวันออกเฉียงเหนือ|ภาคกลาง|ภาคตะวันออก|ภาคตะวันตก|ภาคใต้", r)
        CASE "region_en": ThaiProvince$ = stPart$("North|Northeast|Central|East|West|South", r)
        CASE "iso": ThaiProvince$ = "TH-" + LTRIM$(STR$(code))
    END SELECT
END FUNCTION

' The number of the province with this name, Thai or English; 0 when there is
' none. จังหวัด or จ. in front, spaces and capitals do not matter: "จ.เชียงใหม่",
' "chiangmai", "TH-50", "กทม.", "อยุธยา", "โคราช".
FUNCTION ThaiProvinceCode& (provinceName AS STRING)
    DIM t AS STRING, list AS STRING, p AS LONG, q AS LONG, row AS STRING
    ThaiProvinceCode& = 0
    IF LEN(provinceName) > 200 THEN EXIT FUNCTION
    t = stWithout$(stWithout$(stWithout$(LCASE$(ThaiClean$(provinceName)), " "), "-"), ".")
    IF LEFT$(t, 21) = "จังหวัด" THEN
        t = MID$(t, 22)
    ELSEIF LEFT$(LTRIM$(provinceName), 4) = "จ." THEN
        t = MID$(t, 4)
    END IF
    SELECT CASE t
        CASE "กทม", "กรุงเทพ", "กรุงเทพฯ", "krungthep": t = "กรุงเทพมหานคร"
        CASE "อยุธยา", "ayutthaya": t = "พระนครศรีอยุธยา"
        CASE "โคราช", "korat": t = "นครราชสีมา"
    END SELECT
    IF t = "" THEN EXIT FUNCTION
    list = stProvinces$
    ' the Thai name, with the number in the two characters before it
    p = INSTR(list, "|" + t + "|")
    IF p > 0 THEN ThaiProvinceCode& = VAL(MID$(list, p - 2, 2)): EXIT FUNCTION
    p = 1: q = INSTR(2, list, ";")
    DO WHILE q > 0
        row = MID$(list, p + 1, q - p - 1)
        IF t = LCASE$(stWithout$(stPart$(row, 3), " ")) OR t = "th" + LEFT$(row, 2) THEN ThaiProvinceCode& = VAL(row): EXIT FUNCTION
        p = q: q = INSTR(p + 1, list, ";")
    LOOP
END FUNCTION

' The numbers of the 77 provinces one after another: ThaiProvinceAt(1) is 10,
' ThaiProvinceAt(77) is 96; 0 outside 1 to 77.
FUNCTION ThaiProvinceAt& (index AS LONG)
    IF index < 1 OR index > 77 THEN ThaiProvinceAt& = 0 ELSE ThaiProvinceAt& = VAL(stLine$(stProvinces$, index))
END FUNCTION

' The number of the province a postcode belongs to; 0 when no province has
' postcodes that start like it. It does not know whether the last three digits are
' in use.
FUNCTION ThaiPostcodeProvince& (postcode AS STRING)
    DIM t AS STRING, code AS LONG
    ThaiPostcodeProvince& = 0
    t = LTRIM$(RTRIM$(ArabicDigits$(postcode)))
    IF LEN(t) <> 5 OR LEN(stOnlyDigits$(t)) <> 5 THEN EXIT FUNCTION
    code = VAL(LEFT$(t, 2))
    IF code >= 11 AND code <= 18 THEN
        code = code + 1 ' 11xxx is Nonthaburi (12) ... 18xxx is Saraburi (19)
    ELSEIF code = 19 THEN
        EXIT FUNCTION
    ELSEIF code = 10 THEN
        ' Samut Prakan (11) has postcodes among those of Bangkok
        IF INSTR("10130 10270 10280 10290 10540 10550 10560 10570", t) > 0 THEN code = 11
    END IF
    IF ThaiProvince$(code) <> "" THEN ThaiPostcodeProvince& = code
END FUNCTION

' -1 when postcode has five digits and starts like the postcodes of a province;
' with a province number, when it is one of that province. A few postcodes serve
' places in two provinces (30130, 58130, ...): both are right.
FUNCTION ThaiPostcodeValid% (postcode AS STRING, OPTIONAL province AS LONG = 0)
    DIM code AS LONG, t AS STRING
    ThaiPostcodeValid% = 0
    code = ThaiPostcodeProvince&(postcode)
    IF code = 0 THEN EXIT FUNCTION
    IF province = 0 OR province = code THEN ThaiPostcodeValid% = -1: EXIT FUNCTION
    t = LTRIM$(RTRIM$(ArabicDigits$(postcode))) + " " + LTRIM$(STR$(province))
    IF INSTR("13240 16|18220 16|22160 21|30130 19|36220 30|58130 50|70190 71|80240 81|83000 82|", t + "|") > 0 THEN ThaiPostcodeValid% = -1
END FUNCTION

'-------------------------------------------------------------------------------
' Banks and account numbers
'-------------------------------------------------------------------------------

' About the bank with this 3-digit code of the Bank of Thailand ("004"). field:
' "th" its short Thai name (the default), "en" its English name, "short" the
' letters people know it by (KBANK; "" for some), "swift" its SWIFT code (""
' when not listed). "" for a code that is not in the list.
FUNCTION ThaiBank$ (code AS STRING, OPTIONAL field AS STRING = "th")
    DIM row AS STRING
    ThaiBank$ = ""
    IF LEN(code) <> 3 OR LEN(stOnlyDigits$(code)) <> 3 THEN EXIT FUNCTION
    row = stRow$(stBanks$, code)
    IF row = "" THEN EXIT FUNCTION
    SELECT CASE LCASE$(field)
        CASE "th": ThaiBank$ = stPart$(row, 5)
        CASE "en": ThaiBank$ = stPart$(row, 6)
        CASE "short": ThaiBank$ = stPart$(row, 2)
        CASE "swift": ThaiBank$ = stPart$(row, 3)
    END SELECT
END FUNCTION

' The code of a bank from its short letters, SWIFT code or name: "KBANK",
' "กสิกรไทย", "ธนาคารกรุงเทพ", "Kasikornbank", "ธกส". Part of a name is enough when
' only one bank has it; "" when none or more than one does.
FUNCTION ThaiBankCode$ (bankName AS STRING)
    DIM t AS STRING, list AS STRING, i AS LONG, row AS STRING, found AS STRING, many AS LONG
    ThaiBankCode$ = ""
    IF LEN(bankName) > 200 THEN EXIT FUNCTION
    t = stWithout$(stWithout$(LCASE$(ThaiClean$(bankName)), " "), ".")
    IF LEFT$(t, 18) = "ธนาคาร" THEN t = MID$(t, 19)
    SELECT CASE t
        CASE "": EXIT FUNCTION
        CASE "ธกส": t = "baac"
        CASE "ธอส": t = "ghb"
        CASE "ธสน": t = "exim"
    END SELECT
    list = stBanks$
    i = 1
    DO
        row = stLine$(list, i): IF row = "" THEN EXIT DO
        IF t = LCASE$(stPart$(row, 2)) OR t = LCASE$(stPart$(row, 3)) OR t = stWithout$(LCASE$(stPart$(row, 5)), " ") THEN
            ThaiBankCode$ = stPart$(row, 1): EXIT FUNCTION
        END IF
        IF LEN(t) >= 4 THEN
            IF INSTR(stWithout$(LCASE$(stPart$(row, 5)), " "), t) > 0 OR INSTR(stWithout$(LCASE$(stPart$(row, 6)), " "), t) > 0 THEN
                found = stPart$(row, 1): many = many + 1
            END IF
        END IF
        i = i + 1
    LOOP
    IF many = 1 THEN ThaiBankCode$ = found
END FUNCTION

' The codes one after another, from ThaiBankAt(1); "" after the last.
FUNCTION ThaiBankAt$ (index AS LONG)
    IF index < 1 THEN ThaiBankAt$ = "" ELSE ThaiBankAt$ = stPart$(stLine$(stBanks$, index), 1)
END FUNCTION

' -1 when account has as many digits as accounts of that bank: 10 for most, 12
' or 15 for ออมสิน, 12 for ธ.ก.ส. and ธอส., 14 for ทิสโก้ and เกียรตินาคินภัทร; 10 to
' 15 for a bank whose number of digits siamtext does not know. Only a check of the
' form: only the bank knows whether there is such an account.
FUNCTION ThaiAccountValid% (bankCode AS STRING, account AS STRING)
    DIM t AS STRING, d AS STRING, n AS STRING
    ThaiAccountValid% = 0
    IF ThaiBank$(bankCode) = "" THEN EXIT FUNCTION
    t = ArabicDigits$(account)
    d = stOnlyDigits$(t)
    IF LEN(d) + stCount(t, "-") + stCount(t, " ") <> LEN(t) OR LEN(d) < 10 OR LEN(d) > 15 THEN EXIT FUNCTION
    n = stPart$(stRow$(stBanks$, bankCode), 4)
    IF n = "" OR INSTR(n, LTRIM$(STR$(LEN(d)))) > 0 THEN ThaiAccountValid% = -1
END FUNCTION

' An account number of 10 digits as it is in the bank book: 123-4-56789-0.
' Anything else comes back as it was.
FUNCTION ThaiAccountFormat$ (account AS STRING)
    DIM t AS STRING, d AS STRING
    t = ArabicDigits$(account)
    d = stOnlyDigits$(t)
    IF LEN(d) <> 10 OR LEN(d) + stCount(t, "-") + stCount(t, " ") <> LEN(t) THEN ThaiAccountFormat$ = account: EXIT FUNCTION
    ThaiAccountFormat$ = LEFT$(d, 3) + "-" + MID$(d, 4, 1) + "-" + MID$(d, 5, 5) + "-" + RIGHT$(d, 1)
END FUNCTION

' Hides the digits of an ID, a phone or an account number but the last ones:
' ThaiMask("1-1111-11111-11-9") is X-XXXX-XXXX1-11-9. Dashes and the like stay.
' keep is the number of digits left to see, mark what stands for the others. When
' there are no more digits than keep, all of them are hidden.
FUNCTION ThaiMask$ (text AS STRING, OPTIONAL keep AS LONG = 4, OPTIONAL mark AS STRING = "X")
    DIM t AS STRING, r AS STRING, i AS LONG, c AS STRING, n AS LONG, k AS LONG, digits AS LONG
    t = ArabicDigits$(text)
    digits = LEN(stOnlyDigits$(t))
    k = keep: IF k < 0 OR digits <= k THEN k = 0
    FOR i = 1 TO LEN(t)
        c = MID$(t, i, 1)
        IF c >= "0" AND c <= "9" THEN
            n = n + 1
            IF n <= digits - k THEN c = mark
        END IF
        r = r + c
    NEXT
    ThaiMask$ = r
END FUNCTION

'-------------------------------------------------------------------------------
' The module's own
'-------------------------------------------------------------------------------

' Row n (from 1) of such a list.
FUNCTION stLine$ (list AS STRING, n AS LONG)
    DIM p AS LONG, k AS LONG
    stLine$ = ""
    p = 1
    FOR k = 2 TO n
        p = INSTR(p + 1, list, ";")
        IF p = 0 THEN EXIT FUNCTION
    NEXT
    IF p < LEN(list) THEN stLine$ = MID$(list, p + 1, INSTR(p + 1, list, ";") - p - 1)
END FUNCTION

' Number, Thai name, English name, region (N north, I northeast, C central,
' E east, W west, S south) of the provinces.
FUNCTION stProvinces$
    DIM r AS STRING
    r = ";10|กรุงเทพมหานคร|Bangkok|C;11|สมุทรปราการ|Samut Prakan|C;12|นนทบุรี|Nonthaburi|C;13|ปทุมธานี|Pathum Thani|C;"
    r = r + "14|พระนครศรีอยุธยา|Phra Nakhon Si Ayutthaya|C;15|อ่างทอง|Ang Thong|C;16|ลพบุรี|Lop Buri|C;17|สิงห์บุรี|Sing Buri|C;18|ชัยนาท|Chai Nat|C;"
    r = r + "19|สระบุรี|Saraburi|C;20|ชลบุรี|Chon Buri|E;21|ระยอง|Rayong|E;22|จันทบุรี|Chanthaburi|E;23|ตราด|Trat|E;24|ฉะเชิงเทรา|Chachoengsao|E;"
    r = r + "25|ปราจีนบุรี|Prachin Buri|E;26|นครนายก|Nakhon Nayok|C;27|สระแก้ว|Sa Kaeo|E;30|นครราชสีมา|Nakhon Ratchasima|I;31|บุรีรัมย์|Buri Ram|I;"
    r = r + "32|สุรินทร์|Surin|I;33|ศรีสะเกษ|Si Sa Ket|I;34|อุบลราชธานี|Ubon Ratchathani|I;35|ยโสธร|Yasothon|I;36|ชัยภูมิ|Chaiyaphum|I;"
    r = r + "37|อำนาจเจริญ|Amnat Charoen|I;38|บึงกาฬ|Bueng Kan|I;39|หนองบัวลำภู|Nong Bua Lam Phu|I;40|ขอนแก่น|Khon Kaen|I;41|อุดรธานี|Udon Thani|I;42|เลย|Loei|I;"
    r = r + "43|หนองคาย|Nong Khai|I;44|มหาสารคาม|Maha Sarakham|I;45|ร้อยเอ็ด|Roi Et|I;46|กาฬสินธุ์|Kalasin|I;47|สกลนคร|Sakon Nakhon|I;48|นครพนม|Nakhon Phanom|I;"
    r = r + "49|มุกดาหาร|Mukdahan|I;50|เชียงใหม่|Chiang Mai|N;51|ลำพูน|Lamphun|N;52|ลำปาง|Lampang|N;53|อุตรดิตถ์|Uttaradit|N;54|แพร่|Phrae|N;55|น่าน|Nan|N;"
    r = r + "56|พะเยา|Phayao|N;57|เชียงราย|Chiang Rai|N;58|แม่ฮ่องสอน|Mae Hong Son|N;60|นครสวรรค์|Nakhon Sawan|C;61|อุทัยธานี|Uthai Thani|C;"
    r = r + "62|กำแพงเพชร|Kamphaeng Phet|C;63|ตาก|Tak|W;64|สุโขทัย|Sukhothai|C;65|พิษณุโลก|Phitsanulok|C;66|พิจิตร|Phichit|C;67|เพชรบูรณ์|Phetchabun|C;"
    r = r + "70|ราชบุรี|Ratchaburi|W;71|กาญจนบุรี|Kanchanaburi|W;72|สุพรรณบุรี|Suphan Buri|C;73|นครปฐม|Nakhon Pathom|C;74|สมุทรสาคร|Samut Sakhon|C;"
    r = r + "75|สมุทรสงคราม|Samut Songkhram|C;76|เพชรบุรี|Phetchaburi|W;77|ประจวบคีรีขันธ์|Prachuap Khiri Khan|W;80|นครศรีธรรมราช|Nakhon Si Thammarat|S;"
    r = r + "81|กระบี่|Krabi|S;82|พังงา|Phangnga|S;83|ภูเก็ต|Phuket|S;84|สุราษฎร์ธานี|Surat Thani|S;85|ระนอง|Ranong|S;86|ชุมพร|Chumphon|S;90|สงขลา|Songkhla|S;"
    r = r + "91|สตูล|Satun|S;92|ตรัง|Trang|S;93|พัทลุง|Phatthalung|S;94|ปัตตานี|Pattani|S;95|ยะลา|Yala|S;96|นราธิวาส|Narathiwat|S;"
    stProvinces$ = r
END FUNCTION

' Code, short letters, SWIFT code, digits of an account, Thai name, English name:
' the codes are from the Bank of Thailand's list of financial institutions, the
' digits from what the e-Social Welfare system asks for ("" when it has none).
FUNCTION stBanks$
    DIM r AS STRING
    r = ";002|BBL|BKKBTHBK|10|กรุงเทพ|Bangkok Bank;004|KBANK|KASITHBK|10|กสิกรไทย|Kasikornbank;006|KTB|KRTHTHBK|10|กรุงไทย|Krungthai Bank;"
    r = r + "008||CHASTHBX||เจพีมอร์แกน เชส|JPMorgan Chase Bank;009|OCBC|OCBCTHBK||โอเวอร์ซี-ไชนีส แบงกิ้ง คอร์ปอเรชั่น|Oversea-Chinese Banking Corporation;"
    r = r + "011|TTB|TMBKTHBK|10|ทหารไทยธนชาต|TMBThanachart Bank;014|SCB|SICOTHBK|10|ไทยพาณิชย์|Siam Commercial Bank;017|CITI|CITITHBX|10|ซิตี้แบงก์|Citibank;"
    r = r + "018|SMBC|SMBCTHBK||ซูมิโตโม มิตซุย แบงกิ้ง คอร์ปอเรชั่น|Sumitomo Mitsui Banking Corporation;"
    r = r + "020|SCBT|SCBLTHBX|10|สแตนดาร์ดชาร์เตอร์ด (ไทย)|Standard Chartered Bank (Thai);022|CIMBT|UBOBTHBK|10|ซีไอเอ็มบี ไทย|CIMB Thai Bank;"
    r = r + "023|RHB|DCBBTHBK||อาร์ เอช บี|RHB Bank;024|UOBT|UOVBTHBK|10|ยูโอบี|United Overseas Bank (Thai);025|BAY|AYUDTHBK|10|กรุงศรีอยุธยา|Bank of Ayudhya;"
    r = r + "026||ICBCTHBK||เมกะ สากลพาณิชย์|Mega International Commercial Bank;027|BOFA|BOFATH2X||แห่งอเมริกา เนชั่นแนล แอสโซซิเอชั่น|Bank of America;"
    r = r + "029|IOB|BHOBTHBK||อินเดียน โอเวอร์ซีส์|Indian Overseas Bank;030|GSB|GSBATHBK|12 15|ออมสิน|Government Savings Bank;"
    r = r + "031|HSBC|HSBCTHBK||ฮ่องกงและเซี่ยงไฮ้แบงกิ้งคอร์ปอเรชั่น|Hongkong and Shanghai Banking Corporation;032||DEUTTHBK||ดอยซ์แบงก์|Deutsche Bank;"
    r = r + "033|GHB|GOHUTHB1|12|อาคารสงเคราะห์|Government Housing Bank;"
    r = r + "034|BAAC|BAABTHBK|12|เพื่อการเกษตรและสหกรณ์การเกษตร|Bank for Agriculture and Agricultural Cooperatives;"
    r = r + "035|EXIM|EXTHTHBK||เพื่อการส่งออกและนำเข้าแห่งประเทศไทย|Export-Import Bank of Thailand;039||MHCBTHBK||มิซูโฮ|Mizuho Bank;"
    r = r + "045|BNPP|BNPATHBK||บีเอ็นพี พารีบาส์|BNP Paribas;052|BOC|BKCHTHBK||แห่งประเทศจีน (ไทย)|Bank of China (Thai);"
    r = r + "066|IBANK|TIBTTHBK|10|อิสลามแห่งประเทศไทย|Islamic Bank of Thailand;067|TISCO|TFPCTHB1|14|ทิสโก้|TISCO Bank;"
    r = r + "069|KKP|KKPBTHBK|14|เกียรตินาคินภัทร|Kiatnakin Phatra Bank;070||ICBKTHBK||ไอซีบีซี (ไทย)|Industrial and Commercial Bank of China (Thai);"
    r = r + "071||THCETHB1||ไทยเครดิต|Thai Credit Bank;073|LH|LAHRTHB2|10|แลนด์ แอนด์ เฮ้าส์|Land and Houses Bank;"
    r = r + "080||STBCTHBK||ซูมิโตโม มิตซุย ทรัสต์ (ไทย)|Sumitomo Mitsui Trust Bank (Thai);088||||คลิกซ์|CLICX Bank;"
    r = r + "098|SME|SMEBTHBK||พัฒนาวิสาหกิจขนาดกลางและขนาดย่อมแห่งประเทศไทย|SME Development Bank of Thailand;"
    stBanks$ = r
END FUNCTION
