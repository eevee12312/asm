; simple_tcp_server.asm
; i gave up on debuging it no idea why it doesnt start the server
global _start
section .data
    port dw 8080
    buf  resb 128
    msg  db "Hello from server!",10
    msg_len equ $-msg

section .text
_start:

    ; ---- socket(AF_INET=2, SOCK_STREAM=1, 0) ----
    mov rax, 41        ; sys_socket
    mov rdi, 2         ; AF_INET
    mov rsi, 1         ; SOCK_STREAM
    xor rdx, rdx       ; protocol=0
    syscall
    mov r12, rax       ; save socket fd

    ; ---- bind(socket, sockaddr_in, addrlen) ----
    ; struct sockaddr_in {
    ;   short sin_family; 2 bytes
    ;   unsigned short sin_port; 2 bytes (network byte order)
    ;   struct in_addr sin_addr; 4 bytes
    ;   char padding[8];
    ; };
    mov rdi, r12       ; socket fd
    lea rsi, [rel sockaddr] ; pointer to sockaddr
    mov rdx, 16        ; size of sockaddr_in
    mov rax, 49        ; sys_bind
    syscall

    ; ---- listen(socket, backlog=1) ----
    mov rax, 50        ; sys_listen
    mov rdi, r12       ; socket fd
    mov rsi, 1         ; backlog
    syscall

    ; ---- accept(socket, NULL, NULL) ----
    xor rsi, rsi       ; addr=NULL
    xor rdx, rdx       ; addrlen=NULL
    mov rax, 43        ; sys_accept
    mov rdi, r12       ; listening socket
    syscall
    mov r13, rax       ; client socket

    ; ---- read(client, buf, 128) ----
    mov rax, 0         ; sys_read
    mov rdi, r13
    lea rsi, [buf]
    mov rdx, 128
    syscall

    ; ---- write(client, buf, n) ----
    mov rax, 1         ; sys_write
    mov rdi, r13
    lea rsi, [buf]
    syscall

    ; ---- write(client, msg, msg_len) ----
    mov rax, 1
    mov rdi, r13
    lea rsi, [msg]
    mov rdx, msg_len
    syscall

    ; ---- close sockets ----
    mov rax, 3         ; sys_close
    mov rdi, r13
    syscall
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
    dw 0x5000             ; port 8080 in network byte order (htons(8080))
    dd 0x0100007f         ; 127.0.0.1
    dq 0                  ; padding
