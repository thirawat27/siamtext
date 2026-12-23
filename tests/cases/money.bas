' Money in figures: commas, the satang, rounding and the limits.
'$IMPORT:'siamtext'
$CONSOLE:ONLY
DIM v AS DOUBLE
FOR i = 1 TO 17
    READ v
    PRINT ThaiMoney(v)
NEXT
DATA 0,1,0.5,0.05,999,1000,1234.5,999999.99,1234567.895,4.35,1.005,-1234.5,-0.004,0.995,999.995,-999.996,100000000
PRINT ThaiMoney(999999999999999#)
PRINT "["; ThaiMoney(1D15); ThaiMoney(-1D15); ThaiMoney(1.7D308); "]"
' it rounds as BahtText does
PRINT ThaiMoney(1.005); " "; BahtText(1.005)
PRINT ThaiPadLeft(ThaiMoney(1234.5), 12)
SYSTEM
