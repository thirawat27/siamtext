' Numbers and money in Thai words, and Thai digits.
'$IMPORT:'siamtext'
$CONSOLE:ONLY
FOR i = 1 TO 22
    READ v#
    PRINT LTRIM$(STR$(v#)); " "; BahtText(v#)
NEXT
DATA 0,1,10,11,20,21,100,101,111,121.25,1000001,0.5,0.01,0.21,1250.5,-75,999999.99
DATA 10000000,21000000,1234567890123.45,2.25,100.1
PRINT ThaiNumberText(0); " "; ThaiNumberText(2021); " "; ThaiNumberText(-11); " "; ThaiNumberText(3.99)
PRINT ThaiDigits("Tel 02-123 4567"); " "; ArabicDigits(ThaiDigits("2569/12")); " "; ArabicDigits("abc๑x")
SYSTEM
