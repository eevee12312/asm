

global _start

section .data
    msg_welcome db "ASM Calculator", 10
    msg_welcome_len equ $ - msg_welcome

    msg_a db "Enter first number: ",10
    msg_a_len equ $ - msg_a

    msg_b db "Enter second number: ",10
    msg_b_len equ $ - msg_b

    msg_c db "Enter operator (+ - *): ",10
    msg_c_len equ $ - msg_c

    msg_res db "Result: "
    msg_res_len equ $ - msg_res

    newline db 10

section .bss
    buf_a   resb 32
    buf_b   resb 32
    buf_out resb 32
    op      resb 2

section .text

_start:
    ; welcome
    mov rax,1
    mov rdi,1
    mov rsi,msg_welcome
    mov rdx,msg_welcome_len
    syscall

    ; first number
    mov rax,1
    mov rdi,1
    mov rsi,msg_a
    mov rdx,msg_a_len
    syscall

    mov rax,0
    mov rdi,0
    mov rsi,buf_a
    mov rdx,32
    syscall

    mov rsi,buf_a
    call atoi
    mov r12,rax

    ; second number
    mov rax,1
    mov rdi,1
    mov rsi,msg_b
    mov rdx,msg_b_len
    syscall

    mov rax,0
    mov rdi,0
    mov rsi,buf_b
    mov rdx,32
    syscall

    mov rsi,buf_b
    call atoi
    mov r13,rax

    ; operator
    mov rax,1
    mov rdi,1
    mov rsi,msg_c
    mov rdx,msg_c_len
    syscall

    mov rax,0
    mov rdi,0
    mov rsi,op
    mov rdx,2
    syscall

    mov al,[op]

    cmp al,'+'
    je math_add
    cmp al,'-'
    je math_sub
    cmp al,'*'
    je math_mul

    ; default (invalid op)
    xor rax,rax
    jmp print_result

math_add:
    add r12,r13
    mov rax,r12
    jmp print_result

math_sub:
    sub r12,r13
    mov rax,r12
    jmp print_result

math_mul:
    imul r12,r13
    mov rax,r12
    jmp print_result

print_result:
    mov rbx, rax            ; save result

    ; print "Result: "
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_res
    mov rdx, msg_res_len
    syscall

    ; convert number to ASCII
    mov rax, rbx
    mov rdi, buf_out
    call itoa               ; rcx = length

    ; print number
    mov rax, 1
    mov rdi, 1
    mov rsi, buf_out
    mov rdx, rcx
    syscall

    ; newline
    mov rax, 1
    mov rdi, 1
    mov rsi, newline
    mov rdx, 1
    syscall

    ; exit
    mov rax, 60
    xor rdi, rdi
    syscall

; =========================
; atoi
; =========================
atoi:
    xor rax,rax
    xor rcx,rcx

.loop:
    movzx rbx, byte [rsi + rcx]
    cmp bl,10
    je .done
    cmp bl,0
    je .done
    sub bl,'0'
    imul rax,rax,10
    add rax,rbx
    inc rcx
    jmp .loop
.done:
    ret

; =========================
; itoa
; =========================
itoa:
    push rbx
    push rdx

    cmp rax, 0
    jne .start

    mov byte [rdi], '0'
    mov rcx, 1
    pop rdx
    pop rbx
    ret

.start:
    xor rcx, rcx
    mov rbx, 10

.convert:
    xor rdx, rdx
    div rbx
    add dl, '0'
    push rdx
    inc rcx
    test rax, rax
    jnz .convert

    mov rdx, rcx

.write:
    mov rsi, rdi

.pop:
    pop rax
    mov [rsi], al
    inc rsi
    dec rcx
    jnz .pop

    mov rcx, rdx

    pop rdx
    pop rbx
    ret
