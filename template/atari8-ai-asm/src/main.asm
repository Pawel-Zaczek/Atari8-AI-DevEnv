        org $2000
start   lda #$2a
        sta $0600
loop    jmp loop
        run start
