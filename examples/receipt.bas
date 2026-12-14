' A receipt in Thai: a table that lines up, the total in words and the date
' in the Buddhist era.
'   qb run examples/receipt.bas
'$IMPORT:'siamtext'
$CONSOLE:ONLY
DIM item(1 TO 4) AS STRING, qty(1 TO 4) AS LONG, price(1 TO 4) AS DOUBLE
FOR i = 1 TO 4: READ item(i), qty(i), price(i): NEXT
DATA "กาแฟเย็น",2,45,"ชาไทย",1,40,"ขนมปังปิ้ง",3,25.5,"น้ำเปล่า",2,10

PRINT "ร้านกาแฟริมทาง   " + ThaiToday("full")
PRINT STRING$(40, "-")
PRINT ThaiPadRight("รายการ", 18); ThaiPadLeft("จำนวน", 6); ThaiPadLeft("บาท", 14)
FOR i = 1 TO 4
    amount# = qty(i) * price(i)
    total# = total# + amount#
    PRINT ThaiPadRight(item(i), 18); ThaiPadLeft(STR$(qty(i)), 6); ThaiPadLeft(Money$(amount#), 14)
NEXT
PRINT STRING$(40, "-")
PRINT ThaiPadRight("รวม", 24); ThaiPadLeft(Money$(total#), 14)
PRINT "(" + BahtText(total#) + ")"
PRINT "โทร " + ThaiPhoneFormat("0812345678") + "  เลขผู้เสียภาษี " + ThaiIdFormat("1234567890121")
SYSTEM

FUNCTION Money$ (v AS DOUBLE)
    Money$ = LTRIM$(STR$(INT(v))) + "." + RIGHT$("0" + LTRIM$(STR$(INT(v * 100 + 0.5) MOD 100)), 2)
END FUNCTION
