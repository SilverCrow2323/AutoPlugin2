    .arch armv7a
    .macro qmr_stub symbol, libnid, fnid
    .align 4
    .global \symbol
    .type \symbol, %function
\symbol:
    .word 0x00000008
    .word \libnid
    .word \fnid
    .align 4
    .endm
    .section .vitalink.fstubs.QuickMenuReborn,"ax",%progbits
    qmr_stub QuickMenuRebornRegisterWidget, 0x6642F554, 0x77BD7806
    qmr_stub QuickMenuRebornUnregisterWidget, 0x6642F554, 0xAD586CDF
    qmr_stub QuickMenuRebornRegisterEventHanlder, 0x6642F554, 0x0863AF23
    qmr_stub QuickMenuRebornSeparator, 0x6642F554, 0x554D28CD
    qmr_stub QuickMenuRebornRemoveSeparator, 0x6642F554, 0x7550C9BF
    qmr_stub QuickMenuRebornSetWidgetSize, 0x6642F554, 0xB49B464C
    qmr_stub QuickMenuRebornSetWidgetPosition, 0x6642F554, 0x979759AE
    qmr_stub QuickMenuRebornSetWidgetColor, 0x6642F554, 0x72BF9D2A
    qmr_stub QuickMenuRebornSetWidgetLabel, 0x6642F554, 0x2CD65CA6
    .section .note.GNU-stack,"",%progbits
