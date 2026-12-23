' Numbers too large for their digits to be exact, the longest PromptPay amount,
' and words with a leading vowel whose tone marks are in different places.
'$IMPORT:'siamtext'
$CONSOLE:ONLY
PRINT ThaiNumberText(1000000000000000#)
PRINT ThaiNumberText(9007199254740992#)
PRINT "["; ThaiNumberText(9007199254740994#); ThaiNumberText(-1D25); ThaiNumberText(1.7D308); "]"
p$ = PromptPayPayload("0812345678", 9999999999.99#)
PRINT MID$(p$, INSTR(p$, "5303764") + 7, 17)
PRINT "["; PromptPayPayload("0812345678", 10000000000#); PromptPayPayload("0812345678", 9999999999.999#); "]"
PRINT ThaiCompare("พี่โต", "พีโต่"); ThaiCompare("พีโต่", "พี่โต")
PRINT ThaiCompare("แม่เก", "แมเก้"); ThaiCompare("แม่กา", "แมก้า"); ThaiCompare("แม่", "แม้")
DIM a(1 TO 4) AS STRING
a(1) = "แม่เก": a(2) = "แมเก้": a(3) = "เก่ง": a(4) = "เกง"
ThaiSort a()
PRINT a(1); " "; a(2); " "; a(3); " "; a(4)
SYSTEM
