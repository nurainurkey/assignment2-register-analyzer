section .data
value_a dq 100 
value_b dq 250
value_c dq 500
numbers dq 10, 20, 30, 40, 50
byte_data db 0x3A
word_data dw 0x1234
bit_a db 0x3C
bit_b  db 0x0F

section .bss
direct_first resq 1
indirect_first resq 1
indexed_third resq 1
indexed_fourth resq 1
second_value resq 1
third_value resq 1
fifth_value resq 1
zero_result resq 1
borrow_result resw 1
overflow_result resb 1
and_result resb 1
or_result resb 1
xor_result resb 1
not_result resb 1

section .text
global main
main:
    mov rbp, rsp; for correct debugging
push rbx

mov rax, [rel value_a]
mov rbx, [rel value_b]
mov rcx, [rel value_c]
mov al, [rel byte_data]
mov dx, [rel word_data]

mov rax, 0x123456789ABCDEF0
mov al, 0x55
mov ax, 0x1122
mov eax, 0xAABBCCDD

mov rbx, 0x123456789ABCDEF0
mov bl, 0x55
mov bx, 0x1122
mov ebx, 0xAABBCCDD

mov rcx, 0x123456789ABCDEF0
mov cl, 0x55
mov cx, 0x1122
mov ecx, 0xAABBCCDD

mov rdx, 0x123456789ABCDEF0
mov dl, 0x55
mov dx, 0x1122
mov edx, 0xAABBCCDD

mov rax, rbx
mov rcx, 100
mov rdx, 0x1234

mov rax, [numbers]
mov [direct_first], rax

lea rbx, [numbers]
mov rax, [rbx]
mov [indirect_first], rax

mov rcx, 2
mov rax, [rbx+rcx*8]
mov[indexed_third], rax
mov rcx, 3

mov rax, [rbx+rcx*8]
mov [indexed_fourth], rax

mov rax, [rbx+8]
mov [second_value], rax

mov rax, [rbx+16]
mov [third_value], rax

mov rax, [rbx+rcx*8+8]
mov [fifth_value], rax

mov rax, 25
sub rax, 25
mov [zero_result], rax

mov ax, 3
sub ax, 5
mov [borrow_result], ax

mov al, 127
add al, 1
mov [overflow_result], al

mov al, [bit_a]
and al, [bit_b]
mov [and_result], al

mov al, [bit_a]
or al, [bit_b]
mov [or_result], al

mov al, [bit_a]
xor al, [bit_b]
mov [xor_result], al

mov al, [bit_a]
not al
mov [not_result], al

pop rbx
mov eax, 0
ret

section .note.GNU-stack noalloc noexec nowrite progbits