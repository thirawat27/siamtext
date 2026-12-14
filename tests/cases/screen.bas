' The width of Thai text, padding, and Thai dictionary order.
'$IMPORT:'siamtext'
$CONSOLE:ONLY
PRINT ThaiWidth("น้ำ"); ThaiWidth("ที่นี่"); ThaiWidth("สวัสดีครับ"); ThaiWidth("abc"); ThaiWidth(""); ThaiWidth("ปู่ย่า")
PRINT "[" + ThaiPadRight("กิน", 5) + "]" + "[" + ThaiPadLeft("๑๒", 4) + "]" + "[" + ThaiPadRight("ยาวมากเลย", 3) + "]"
DIM w(1 TO 10) AS STRING
FOR i = 1 TO 10: READ w(i): NEXT
DATA "ไก่","กา","เกม","ขนม","แกง","ก้าน","กาน","โกง","ข้าว","ก่า"
ThaiSort w()
FOR i = 1 TO 10: PRINT w(i); " ";: NEXT: PRINT
PRINT ThaiCompare("กา", "ก่า"); ThaiCompare("ก่า", "กา"); ThaiCompare("เกม", "เกม"); ThaiCompare("ไก่", "ขนม")
SYSTEM
