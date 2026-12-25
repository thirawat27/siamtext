' Words and lines of Thai text (the module siamtext_words).
'$IMPORT:'siamtext'
'$IMPORT:'siamtext_words'
$CONSOLE:ONLY
REDIM w(1 TO 1) AS STRING
DIM t AS STRING, r AS STRING
n = ThaiWords("ฉันรักภาษาไทย และไปโรงเรียนทุกวัน", w()): GOSUB show
n = ThaiWords("ราคา 1,250.50 บาท (don't) เด็กๆ กรุงเทพฯ ฯลฯ", w()): GOSUB show
n = ThaiWords("ไป มา", w(), -1): GOSUB show
n = ThaiWords("", w()): PRINT n; LEN(w(1))
n = ThaiWords("  " + CHR$(10), w()): PRINT n
n = ThaiWords("คุณกฤตเมธไป", w()): PRINT n > 3;
ThaiAddWord "กฤตเมธ": ThaiAddWord "": ThaiAddWord "a b"
n = ThaiWords("คุณกฤตเมธไป", w()): GOSUB show
' the pieces one after another are the text, whatever it is
t = "กรุงเทพมหานคร" + CHR$(13) + CHR$(10) + "abc-ๆ์์ x" + CHR$(&HE0) + "ๆฯ  " + CHR$(9) + "นํ้า"
n = ThaiWords(t, w(), -1): r = "": FOR i = 1 TO n: r = r + w(i): NEXT: PRINT r = t

PRINT ThaiWrap("ฉันรักภาษาไทย และไปโรงเรียนทุกวัน", 12)
PRINT "--"
PRINT ThaiWrap("เด็กๆ ไป (โรงเรียน) แล้ว!", 5, "/")
PRINT ThaiWrap("ที่นี่", 1, "/"); " "; ThaiWrap("ไป" + CHR$(10) + CHR$(10) + "มา", 10, "/"); " "; ThaiWrap("abcdefgh", 3, "/"); " "; ThaiWrap("  ไป มา", 5, "/"); "|"; ThaiWrap("", 5); "|"; ThaiWrap("ไปมา", 0); "|"
' the places where a line may end, for programs that measure in pixels
REDIM b(1 TO 1) AS LONG
t = "ไป  (มา) เด็ก ๆ" + CHR$(10) + "ไทย!"
n = ThaiBreaks(t, b()): p = 0
FOR i = 1 TO n: PRINT b(i); "["; RTRIM$(MID$(t, p + 1, b(i) - p)); "]";: p = b(i): NEXT: PRINT
n = ThaiBreaks("", b()): PRINT n
' no line is too wide, and only spaces at the breaks are gone
t = "": FOR i = 1 TO 300: t = t + "ประเทศไทยมีภาษาเป็นของตัวเองมานานแล้ว ": NEXT
r = ThaiWrap(t, 30) + CHR$(10): bad = 0
DO WHILE r <> ""
    i = INSTR(r, CHR$(10)): IF ThaiWidth(LEFT$(r, i - 1)) > 30 THEN bad = bad + 1
    r = MID$(r, i + 1)
LOOP
PRINT "bad"; bad
SYSTEM
show:
FOR i = 1 TO n: PRINT w(i); "/";: NEXT: PRINT
RETURN
