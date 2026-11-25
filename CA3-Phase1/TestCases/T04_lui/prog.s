# T04 - LUI in isolation (4 nops between instructions).
# Expected: $s0=12340000 $s1=ffff0000 $s2=80000000 $s3=00010000 $s4=00000000
#           $s5=12345678 (LUI followed much later by ORI: the usual way to build a constant)
#           $s6=7fff0000 $s7=00018000 (0x7fff0000 + 0x00018000 does not fit -> only checks LUI)
        lui   $s0,0x1234         ; nop 4
        lui   $s1,0xffff         ; nop 4
        lui   $s2,0x8000         ; nop 4
        lui   $s3,1              ; nop 4
        lui   $s4,0              ; nop 4
        lui   $s5,0x1234         ; nop 4
        ori   $s5,$s5,0x5678     ; nop 4
        lui   $s6,0x7fff         ; nop 4
        lui   $s7,1              ; nop 4
        ori   $s7,$s7,0x8000     ; nop 4
        halt
