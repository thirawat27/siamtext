' Soundex, romanization, syllables.
'$IMPORT:'siamtext_sound'
$CONSOLE:ONLY
REDIM p(1 TO 1) AS STRING
DIM t AS STRING
PRINT ThaiSoundex("รัก"); " "; ThaiSoundex("รักษ์"); " "; ThaiSoundex("ลัก"); " "; ThaiSoundex("บูรณการ"); " "; ThaiSoundex("ปัจจุบัน"); "|"; ThaiSoundex(""); "|"; ThaiSoundex("น์"); "|"
PRINT ThaiSoundex("รัก", "udom83"); " "; ThaiSoundex("รักษ์", "udom83"); " "; ThaiSoundex("บูรณการ", "udom83"); " "; ThaiSoundex("ปัจจุบัน", "udom83"); " "; ThaiSoundex("รถ", "udom83"); "|"; ThaiSoundex("", "udom83"); "|"
DO
    READ t: IF t = "end" THEN EXIT DO
    PRINT ThaiRomanize(t, -1); "|";
LOOP
PRINT
DATA "เชียงใหม่","นครราชสีมา","สุราษฎร์ธานี","พระนครศรีอยุธยา","กาญจนบุรี","ภูเก็ต","สงขลา","สมุทรปราการ","ขอนแก่น","สะอาด","สง่า","บางอ้อ","end"
PRINT ThaiRomanize("เด็กๆ ไป โรงเรียน กรุงเทพฯ ๒๕๖๙ ok"); "|"; ThaiRomanize(""); "|"; ThaiRomanize("ๆ"); "|"
n = ThaiSyllables("พัฒนาการ โรงเรียน จันทร์", p()): GOSUB show
n = ThaiSyllables("เทศบาลนครเชียงใหม่ 2 แห่ง", p()): GOSUB show
n = ThaiSyllables("", p()): PRINT n
SYSTEM
show:
FOR i = 1 TO n: PRINT p(i); "/";: NEXT: PRINT
RETURN
