' Thai text split into words, broken into lines and written in Latin letters.
'   qb run examples/reader.bas
'$IMPORT:'siamtext_text'
'$IMPORT:'siamtext_words'
'$IMPORT:'siamtext_sound'
$CONSOLE:ONLY
REDIM w(1 TO 1) AS STRING
DIM text AS STRING, roman AS STRING
text = "ภาษาไทยเขียนติดกันโดยไม่เว้นวรรคระหว่างคำ การตัดบรรทัดจึงต้องรู้ว่าคำไหนจบตรงไหน"

n = ThaiWords(text, w())
FOR i = 1 TO n
    PRINT w(i); "|";
    roman = roman + ThaiRomanize(w(i)) + " "
NEXT
PRINT: PRINT
PRINT ThaiWrap(text, 24)
PRINT
PRINT ThaiWrap(roman, 48)
PRINT
PRINT "l;ylfu -> " + ThaiFromKeys("l;ylfu")
SYSTEM
