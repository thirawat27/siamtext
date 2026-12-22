' What the functions refuse: wrong PromptPay targets, amounts and dates out of
' range; and a sort of a long list, of a part, and of an empty part.
'$IMPORT:'siamtext'
$CONSOLE:ONLY
FOR i = 1 TO 17
    READ s$
    PRINT "["; s$; "] "; PromptPayPayload(s$, 100)
NEXT
DATA "0812345678","๐๘๑-๒๓๔-๕๖๗๘","+66 81 234 5678","1-1111-11111-11-9","0105536000313","123456789012345","1234-5678-9012-345"
DATA "","abc","12345","021234567","08123456789","1111111111118","12345678901234","1234567890123456","12345678901234x5","081234567x"
inf# = 1D308: inf# = inf# * 10
nan# = inf# - inf#
PRINT "[" + BahtText(inf#) + BahtText(-inf#) + BahtText(nan#) + BahtText(1D15) + ThaiNumberText(inf#) + ThaiNumberText(nan#) + "]"
PRINT "[" + PromptPayPayload("0812345678", inf#) + PromptPayPayload("0812345678", nan#) + PromptPayPayload("0812345678", 0.001) + "]"
PRINT PromptPayPayload("0812345678", 0.01)
PRINT PromptPayPayload("0812345678", 1999.999)
PRINT BahtText(400000000000001#)
PRINT BahtText(999999999999999#)
PRINT BahtText(1.005#); " "; BahtText(0.995#); " "; BahtText(0.994#); " "; BahtText(-2.675#)
PRINT "[" + ThaiDate("2026-12-145") + "] [" + ThaiDate("2026-12-14xyz") + "] " + ThaiDate("2026-12-14 09:00") + " " + ThaiDate("2026-12-14T09:00:00Z")
PRINT ThaiPhoneValid("012345678"); ThaiPhoneValid("032123456")

DIM w(1 TO 3000) AS STRING, small(1 TO 4) AS STRING
FOR i = 1 TO 3000
    w(i) = CHR$(&HE0) + CHR$(&HB8) + CHR$(&H81 + (i * 7919) MOD 40) + LTRIM$(STR$((i * 31) MOD 97))
NEXT
ThaiSort w()
bad = 0
FOR i = 2 TO 3000
    IF ThaiCompare(w(i - 1), w(i)) > 0 THEN bad = bad + 1
NEXT
PRINT "out of order in 3000:"; bad
FOR i = 1 TO 4: READ small(i): NEXT
DATA "ง","ค","ข","ก"
ThaiSort small(), 3, 2
ThaiSort small(), 2, 3
FOR i = 1 TO 4: PRINT small(i); " ";: NEXT: PRINT
SYSTEM
