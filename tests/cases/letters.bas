' Letters with their marks, clusters, cleaning, the keyboard, CP874.
'$IMPORT:'siamtext_text'
'$IMPORT:'siamtext'
$CONSOLE:ONLY
REDIM p(1 TO 1) AS STRING
DIM t AS STRING, r AS STRING
t = "ที่นี่ดีมาก"
PRINT ThaiLength(t); ThaiLength("น้ำ"); ThaiLength("abc"); ThaiLength("")
PRINT ThaiLeft(t, 2); "|"; ThaiRight(t, 3); "|"; ThaiMid(t, 3, 1); "|"; ThaiMid(t, 4); "|"; ThaiMid(t, 9); "|"; ThaiLeft(t, 0); "|"; ThaiLeft(t, 99); "|"; ThaiRight(t, -1); "|"; ThaiMid(t, -3, 1); "|"
PRINT ThaiCut(t, 2); "|"; ThaiCut("abcdef", 4); "|"; ThaiCut("น้ำ", 1); "|"; ThaiCut(t, 0); "|"; ThaiCut(t, -1); "|"; ThaiCut(t, 99); "|"
' walking through text: letters, clusters, marks
i = 1: DO WHILE i <= LEN(t): PRINT i;: i = ThaiNextLetter(t, i): LOOP: PRINT i; ThaiNextLetter(t, 99); ThaiNextLetter(t, 0); ThaiNextLetter("", 1)
i = 1: DO WHILE i <= LEN(t): PRINT i;: i = ThaiNextCluster(t, i): LOOP: PRINT i; ThaiNextCluster("", 1)
PRINT ThaiMarkAt(t, 1); ThaiMarkAt(t, 4); ThaiMarkAt(t, 7); ThaiMarkAt("abc", 2); ThaiMarkAt(t, 0); ThaiMarkAt(t, 999); ThaiMarkAt("", 1)
PRINT HasThai("abc ก"); HasThai("abc é漢"); HasThai("")
n = ThaiClusters("เรียนรู้เพื่อจันทร์ก็ดี ok", p()): GOSUB show
n = ThaiClusters("", p()): PRINT n; LEN(p(1))
' marks in the wrong order or twice, เ and เ, ํ and า, a zero-width space
r = CHR$(&HE2) + CHR$(&H80) + CHR$(&H8B)
PRINT ThaiClean("ก่ี") = "กี่"; ThaiClean("นํ้า") = "น้ำ"; ThaiClean("นำ้") = "น้ำ"; ThaiClean("เเมว") = "แมว"; ThaiClean("ที่่") = "ที่"; ThaiClean("ก" + r + "ข") = "กข"; ThaiClean("ปีที่แล้ว ok") = "ปีที่แล้ว ok"; ThaiClean("") = ""
PRINT ThaiFromKeys("l;ylfu"); "|"; ThaiToKeys("้ำสสน"); "|"; ThaiFromKeys("G-H"); "|"; ThaiToKeys("漢 1"); "|"
bad = 0
FOR i = 33 TO 126
    IF ThaiToKeys(ThaiFromKeys(CHR$(i))) <> CHR$(i) THEN bad = bad + 1
NEXT
PRINT "bad"; bad
r = ThaiToCp874("กข฿๛ A€…–漢")
FOR i = 1 TO LEN(r): PRINT HEX$(ASC(r, i)); " ";: NEXT: PRINT
PRINT ThaiFromCp874(r); "|"; ThaiFromCp874(CHR$(&HDB) + CHR$(&H81), "_"); "|"; ThaiToCp874("é", ""); "|"
' bytes that are no text come through
PRINT ThaiLength(CHR$(&HE0)); LEN(ThaiClean(CHR$(&HE0) + CHR$(&HB8))); LEN(ThaiLeft("ก" + CHR$(&H80), 1))
SYSTEM
show:
FOR i = 1 TO n: PRINT p(i); "/";: NEXT: PRINT
RETURN
