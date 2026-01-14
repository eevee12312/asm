; simple_tcp_client.asm
global _start
section .data
    msg db "Hello from client",10
    msg_len equ $-msg
    buf resb 128

section .text
_start:

    ; ---- socket(AF_INET=2, SOCK_STREAM=1, 0) ----
    mov rax, 41
    mov rdi, 2
    mov rsi, 1
    xor rdx, rdx
    syscall
    mov r12, rax       ; socket fd

    ; ---- connect(socket, sockaddr_in, addrlen) ----
    lea rsi, [rel sockaddr]
    mov rdx, 16
    mov rax, 42        ; sys_connect
    mov rdi, r12
    syscall

    ; ---- write(socket, msg, msg_len) ----
    mov rax, 1
    mov rdi, r12
    lea rsi, [msg]
    mov rdx, msg_len
    syscall

    ; ---- read(socket, buf, 128) ----
    mov rax, 0
    mov rdi, r12
    lea rsi, [buf]
    mov rdx, 128
    syscall

    ; ---- write(1, buf, n) ----
    mov rax, 1
    mov rdi, 1
    lea rsi, [buf]
    syscall

    ; ---- close socket ----
    mov rax, 3
    mov rdi, r12
    syscall

    ; ---- exit ----
    mov rax, 60
    xor rdi, rdi
    syscall

section .data
sockaddr:
    dw 2                  ; AF_INET
    dw 0x5000             ; port 8080
    dd 0x0100007f         ; 127.0.0.1
    dq 0                  ; padding
