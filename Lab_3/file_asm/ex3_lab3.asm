.data
    input_file: .asciiz "raw_input.txt"
    output_file: .asciiz "formatted_result.txt"
    prompt_header: .asciiz "-----Student personal information-----\n"
    prompt_name: .asciiz "Name: "
    prompt_id: .asciiz "ID: "
    prompt_address: .asciiz "Address: "
    prompt_age: .asciiz "Age: "
    prompt_religion: .asciiz "Religion: "
    newline: .asciiz "\n"
    prompt_open_error: .asciiz "Can not open file raw_input.txt!"
    prompt_format_error: .asciiz "Invalid format! The line must be <name>,<id>,<address>,<age>,<religion>"
    prompt_write_error: .asciiz "Can not create file formatted_result.txt!"
    .align 2
    fields: .space 20 # Dia chi bat dau cua 5 truong (name, id, address, age, religion)


.text
.globl main
main:
    # Mo file raw_input.txt de doc
    li $v0, 13 # Mo file
    la $a0, input_file # Lay file raw_input.txt
    li $a1, 0 # 0 = doc
    li $a2, 0
    syscall
    bltz $v0, open_error # $v0 < 0 -> Khong mo duoc file
    move $s0, $v0 # $s0 = file descriptor

    # Cap phat chuoi tren heap (512 byte)
    li $v0, 9 # Cap phat bo nho tren heap 
    li $a0, 1000 # Cap 1000 byte
    syscall
    move $s1, $v0 # $s1 = dia chi chuoi tren heap

    # Doc dong van ban tu file vao chuoi tren heap
    li $v0, 14 # Doc file
    move $a0, $s0 # file descriptor
    move $a1, $s1 # doc vao chuoi tren heap
    li $a2, 999 # Toi da 999 byte, chua 1 byte cho '\0'
    syscall
    move $s2, $v0 # $s2 = so byte doc duoc

    # Dong file
    li $v0, 16 # Dong file
    move $a0, $s0
    syscall

    blez $s2, format_error # File rong hoac doc loi ($s2 <= 0) -> Sai dinh dang
    add $t0, $s1, $s2 # $t0 = dia chi ngay sau ky tu cuoi
    sb $zero, 0($t0) # Them '\0' vao cuoi chuoi

    # Tach chuoi thanh 5 truong
    # Gap ',' -> thay bang '\0' va luu dia chi bat dau truong ke tiep vao fields
    la $t1, fields # $t1 = vi tri luu dia chi truong
    sw $s1, 0($t1) # Truong 0 (name) bat dau tu dau chuoi
    addi $t1, $t1, 4
    li $t2, 1 # $t2 = so truong da tim thay
    move $t0, $s1 # $t0 = con tro duyet chuoi

split_fields: # Duyet tung ky tu
    lbu $t3, 0($t0) # $t3 = ky tu hien tai
    beq $t3, $zero, check_fields # '\0' -> Het chuoi
    beq $t3, 10, end_of_line # '\n' -> Het dong
    beq $t3, 13, end_of_line # '\r' -> Het dong (file tao tren Windows)
    bne $t3, 44, next_char # Khong phai ',' (ASCII 44) -> Ky tu tiep theo

    beq $t2, 5, format_error # Da du 5 truong ma van con ',' -> Sai dinh dang
    sb $zero, 0($t0) # ',' -> '\0' (ket thuc truong hien tai)
    addi $t4, $t0, 1 # Truong moi bat dau ngay sau ','
    sw $t4, 0($t1) # Luu dia chi truong moi
    addi $t1, $t1, 4
    addi $t2, $t2, 1 # So truong++

next_char: # Ky tu tiep theo
    addi $t0, $t0, 1
    j split_fields

end_of_line: # Chi lay dong dau tien
    sb $zero, 0($t0) # '\n' hoac '\r' -> '\0'

check_fields: # Kiem tra so truong
    bne $t2, 5, format_error # Khong du 5 truong -> Sai dinh dang

    # Cap phat chuoi ket qua tren heap (640 byte)
    li $v0, 9 # Cap phat bo nho tren heap 
    li $a0, 2000 # Cap 2000 byte 
    syscall
    move $s3, $v0 # $s3 = dia chi chuoi ket qua
    move $s6, $s3 # $s6 = vi tri ghi tiep theo trong chuoi ket qua
    la $s5, fields # $s5 = dia chi mang fields

    # Ghi tieu de
    la $a0, prompt_header
    jal append_string

    # Ghi Name
    la $a0, prompt_name
    jal append_string
    lw $a0, 0($s5) # fields[0] = name
    jal append_string
    la $a0, newline
    jal append_string

    # Ghi ID
    la $a0, prompt_id
    jal append_string
    lw $a0, 4($s5) # fields[1] = id
    jal append_string
    la $a0, newline
    jal append_string

    # Ghi Address
    la $a0, prompt_address
    jal append_string
    lw $a0, 8($s5) # fields[2] = address
    jal append_string
    la $a0, newline
    jal append_string

    # Ghi Age
    la $a0, prompt_age
    jal append_string
    lw $a0, 12($s5) # fields[3] = age
    jal append_string
    la $a0, newline
    jal append_string

    # Ghi Religion
    la $a0, prompt_religion
    jal append_string
    lw $a0, 16($s5) # fields[4] = religion
    jal append_string
    la $a0, newline
    jal append_string

    sb $zero, 0($s6) # Them '\0' vao cuoi chuoi ket qua
    sub $s4, $s6, $s3 # $s4 = do dai chuoi ket qua

    # In chuoi ket qua ra man hinh
    li $v0, 4
    move $a0, $s3
    syscall

    # Mo file formatted_result.txt de ghi
    li $v0, 13 # Mo file
    la $a0, output_file # Mo file formatted_result.txt
    li $a1, 1 # 1 = ghi (tao moi hoac ghi de)
    li $a2, 0
    syscall
    bltz $v0, write_error # $v0 < 0 -> Khong tao duoc file
    move $s0, $v0 # $s0 = file descriptor

    # Ghi chuoi ket qua vao file
    li $v0, 15 # Ghi file
    move $a0, $s0 # file descriptor
    move $a1, $s3 # ghi tu dau chuoi ket qua
    move $a2, $s4 # so byte can ghi
    syscall

    # Dong file
    li $v0, 16 # Dong file
    move $a0, $s0
    syscall

    j end

open_error: # Khong mo duoc raw_input.txt
    li $v0, 4
    la $a0, prompt_open_error
    syscall
    j end

format_error: # Dong van ban sai dinh dang
    li $v0, 4
    la $a0, prompt_format_error
    syscall
    j end

write_error: # Khong tao duoc formatted_result.txt
    li $v0, 4
    la $a0, prompt_write_error
    syscall
    j end

append_string: # Chep chuoi $a0 vao vi tri $s6 cua chuoi ket qua, $s6 tro toi sau ky tu cuoi
    lbu $t0, 0($a0) # $t0 = ky tu hien tai
    beq $t0, $zero, append_end # '\0' -> Chep xong
    sb $t0, 0($s6) # Ghi ky tu vao chuoi ket qua
    addi $a0, $a0, 1
    addi $s6, $s6, 1
    j append_string

append_end:
    jr $ra

end:
    li $v0, 10
    syscall
