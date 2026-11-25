# T17 - every register of the Register File: write a unique value, read it as store data,
#       then read it again as ALU operand (rs and rt) in a running sum.
# Expected: M[400+4*i] = 0x101*i for i = 1..31 (M[400] = 0), and $i = sum of 0x101*k for k <= i
#           e.g. $1=00000101 $2=00000303 $3=00000606 ... $31=0001f1f0
        addi $1,$zero,0x101   ; addi $2,$zero,0x202   ; addi $3,$zero,0x303   ; addi $4,$zero,0x404
        addi $5,$zero,0x505   ; addi $6,$zero,0x606   ; addi $7,$zero,0x707   ; addi $8,$zero,0x808
        addi $9,$zero,0x909   ; addi $10,$zero,0xa0a  ; addi $11,$zero,0xb0b  ; addi $12,$zero,0xc0c
        addi $13,$zero,0xd0d  ; addi $14,$zero,0xe0e  ; addi $15,$zero,0xf0f  ; addi $16,$zero,0x1010
        addi $17,$zero,0x1111 ; addi $18,$zero,0x1212 ; addi $19,$zero,0x1313 ; addi $20,$zero,0x1414
        addi $21,$zero,0x1515 ; addi $22,$zero,0x1616 ; addi $23,$zero,0x1717 ; addi $24,$zero,0x1818
        addi $25,$zero,0x1919 ; addi $26,$zero,0x1a1a ; addi $27,$zero,0x1b1b ; addi $28,$zero,0x1c1c
        addi $29,$zero,0x1d1d ; addi $30,$zero,0x1e1e ; addi $31,$zero,0x1f1f ; addi $0,$zero,0x7777
        nop 4
        sw $0,400($zero)  ; sw $1,404($zero)  ; sw $2,408($zero)  ; sw $3,412($zero)
        sw $4,416($zero)  ; sw $5,420($zero)  ; sw $6,424($zero)  ; sw $7,428($zero)
        sw $8,432($zero)  ; sw $9,436($zero)  ; sw $10,440($zero) ; sw $11,444($zero)
        sw $12,448($zero) ; sw $13,452($zero) ; sw $14,456($zero) ; sw $15,460($zero)
        sw $16,464($zero) ; sw $17,468($zero) ; sw $18,472($zero) ; sw $19,476($zero)
        sw $20,480($zero) ; sw $21,484($zero) ; sw $22,488($zero) ; sw $23,492($zero)
        sw $24,496($zero) ; sw $25,500($zero) ; sw $26,504($zero) ; sw $27,508($zero)
        sw $28,512($zero) ; sw $29,516($zero) ; sw $30,520($zero) ; sw $31,524($zero)
        nop 4
        add $1,$1,$zero   ; add $2,$2,$1   ; add $3,$3,$2   ; add $4,$4,$3   ; add $5,$5,$4
        add $6,$6,$5      ; add $7,$7,$6   ; add $8,$8,$7   ; add $9,$9,$8   ; add $10,$10,$9
        add $11,$11,$10   ; add $12,$12,$11 ; add $13,$13,$12 ; add $14,$14,$13 ; add $15,$15,$14
        add $16,$16,$15   ; add $17,$17,$16 ; add $18,$18,$17 ; add $19,$19,$18 ; add $20,$20,$19
        add $21,$21,$20   ; add $22,$22,$21 ; add $23,$23,$22 ; add $24,$24,$23 ; add $25,$25,$24
        add $26,$26,$25   ; add $27,$27,$26 ; add $28,$28,$27 ; add $29,$29,$28 ; add $30,$30,$29
        add $31,$31,$30
        nop 4
        halt
