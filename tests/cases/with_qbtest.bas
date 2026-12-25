' siamtext with the package qbtest: what screens and bots count on when they lay
' out Thai text.
'$IMPORT:'siamtext'
'$IMPORT:'siamtext_text'
'$IMPORT:'siamtext_words'
'$IMPORT:'qbtest'
$CONSOLE:ONLY
TestTiming 0
REDIM places(1 TO 1) AS LONG
DIM t AS STRING, part AS STRING, all AS STRING

t = "น้ำตกที่สวยที่สุด (ในประเทศ) เด็ก ๆ ชอบ!" + CHR$(10) + "ไปกันเถอะ 1,250 บาท"
Test "a line may end only between words"
n = ThaiBreaks(t, places()): p = 0
FOR i = 1 TO n
    part = MID$(t, p + 1, places(i) - p): p = places(i): all = all + part
    ExpectFalse ThaiMarkAt(part, 1), "a line that starts with a mark"
    ExpectFalse INSTR("ๆฯ)!", ThaiLeft(part, 1)) > 0, "a line that starts with a closing sign"
NEXT
ExpectText all, t
ExpectEqual places(n), LEN(t)

Test "text is cut between letters"
FOR w = 0 TO 40
    part = ThaiCut(t, w)
    ExpectStartsWith t, part
    Expect ThaiWidth(part) <= w
    ExpectFalse ThaiMarkAt(t, LEN(part) + 1)
NEXT

Test "letters and clusters meet at the end"
i = 1: c = 0
DO WHILE i <= LEN(t): i = ThaiNextLetter(t, i): c = c + 1: LOOP
ExpectEqual i, LEN(t) + 1
ExpectEqual c, ThaiLength(t)
i = 1
DO WHILE i <= LEN(t): i = ThaiNextCluster(t, i): LOOP
ExpectEqual i, LEN(t) + 1

Test "wrapped lines fit"
part = ThaiWrap(t, 12) + CHR$(10)
DO WHILE part <> ""
    i = INSTR(part, CHR$(10)): Expect ThaiWidth(LEFT$(part, i - 1)) <= 12, LEFT$(part, i - 1): part = MID$(part, i + 1)
LOOP
TestDone
