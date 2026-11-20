.data
    prompt_u: .asciiz "Please insert u: "
    prompt_v: .asciiz "Please insert v: "
    prompt_a: .asciiz "Please insert a: "
    prompt_b: .asciiz "Please insert b: "
    prompt_c: .asciiz "Please insert c: "
    prompt_d: .asciiz "Please insert d: "
    prompt_e: .asciiz "Please insert e: "
    prompt_result: .asciiz "The result is: "
    prompt_error: .asciiz "Can not calculate: d^4 + e^3 = 0!"
    zero_decimal: .asciiz ".0"
    minus: .asciiz "-"
    dot: .asciiz "."
    f_zero: .float 0.0
    f_two: .float 2.0
    f_six: .float 6.0
    f_seven: .float 7.0
    f_scale: .float 10000.0
    f_limit: .float 2147483648.0 # 2^31


.text
.globl main
main:
    # Nhap u
    li $v0, 4
    la $a0, prompt_u
    syscall

    li $v0, 6
    syscall
    mov.s $f18, $f0 # $f18 = u

    # Nhap v
    li $v0, 4
    la $a0, prompt_v
    syscall

    li $v0, 6
    syscall
    mov.s $f20, $f0 # $f20 = v

    # Nhap a
    li $v0, 4
    la $a0, prompt_a
    syscall

    li $v0, 6
    syscall
    mov.s $f22, $f0 # $f22 = a

    # Nhap b
    li $v0, 4
    la $a0, prompt_b
    syscall

    li $v0, 6
    syscall
    mov.s $f24, $f0 # $f24 = b

    # Nhap c
    li $v0, 4
    la $a0, prompt_c
    syscall

    li $v0, 6
    syscall
    mov.s $f26, $f0 # $f26 = c

    # Nhap d
    li $v0, 4
    la $a0, prompt_d
    syscall

    li $v0, 6
    syscall
    mov.s $f28, $f0 # $f28 = d

    # Nhap e
    li $v0, 4
    la $a0, prompt_e
    syscall

    li $v0, 6
    syscall
    mov.s $f30, $f0 # $f30 = e

    # Tich phan tu v den u cua (ax^6 + bx^5 + cx) / (d^4 + e^3)
    # Nguyen ham cua (ax^6 + bx^5 + cx): F(x) = (a/7)x^7 + (b/6)x^6 + (c/2)x^2
    # 1/(d^4 + e^3) la hang so: khong doi
    # Ket qua = (F(u) - F(v)) / (d^4 + e^3)

    # Tinh mau so d^4 + e^3
    mul.s $f0, $f28, $f28 # $f0 = d^2
    mul.s $f0, $f0, $f0 # $f0 = d^4
    mul.s $f2, $f30, $f30 # $f2 = e^2
    mul.s $f2, $f2, $f30 # $f2 = e^3
    add.s $f14, $f0, $f2 # $f14 = d^4 + e^3

    l.s $f0, f_zero # $f0 = 0.0
    c.eq.s $f14, $f0 # d^4 + e^3 == 0 ?
    bc1t error # d^4 + e^3 == 0 -> Khong chia duoc -> In loi

    # Tinh F(u) va F(v)
    mov.s $f12, $f18 # x = u
    jal F_calculation # $f0 = F(u)
    mov.s $f16, $f0 # $f16 = F(u)

    mov.s $f12, $f20 # x = v
    jal F_calculation # $f0 = F(v)

    sub.s $f12, $f16, $f0 # $f12 = F(u) - F(v)
    div.s $f12, $f12, $f14 # $f12 = (F(u) - F(v)) / (d^4 + e^3)

    # In ket qua
    li $v0, 4
    la $a0, prompt_result
    syscall

    jal print_float

    j end

error: # Mau so = 0
    li $v0, 4
    la $a0, prompt_error
    syscall
    j end

F_calculation: # Tinh F(x) = (a/7)x^7 + (b/6)x^6 + (c/2)x^2, x = $f12, tra ve $f0
    mul.s $f2, $f12, $f12 # $f2 = x^2
    mul.s $f4, $f2, $f2 # $f4 = x^4
    mul.s $f4, $f4, $f2 # $f4 = x^6
    mul.s $f6, $f4, $f12 # $f6 = x^7

    mul.s $f0, $f22, $f6 # $f0 = a * x^7
    l.s $f10, f_seven # $f10 = 7.0
    div.s $f0, $f0, $f10 # $f0 = (a/7)x^7

    mul.s $f8, $f24, $f4 # $f8 = b * x^6
    l.s $f10, f_six # $f10 = 6.0
    div.s $f8, $f8, $f10 # $f8 = (b/6)x^6
    add.s $f0, $f0, $f8 # $f0 = (a/7)x^7 + (b/6)x^6

    mul.s $f8, $f26, $f2 # $f8 = c * x^2
    l.s $f10, f_two # $f10 = 2.0
    div.s $f8, $f8, $f10 # $f8 = (c/2)x^2
    add.s $f0, $f0, $f8 # $f0 = F(x)
    jr $ra

print_float: # In so thap phan
    mtc1 $zero, $f0 # $f0 = 0.0
    li $t0, 0 # Bool check so am hay duong (1 neu la am)
    c.lt.s $f12, $f0 # x < 0 ?
    bc1f get_abs
    li $t0, 1

get_abs: # Lay abs(x)
    abs.s $f0, $f12 # y = $f0 = |$f12| = |x|
    l.s $f16, f_limit # 2^31
    c.lt.s $f0, $f16  # y < 2^31 ?
    bc1t get_integer_and_decimal
    li $v0, 2 # y >= 2^31 -> in thang ko lam tron
    syscall
    jr $ra

get_integer_and_decimal: # Tach phan nguyen va phan thap phan
    trunc.w.s $f2, $f0 # Lay phan nguyen -> $f2
    mfc1 $t1, $f2 # $t1 = phan nguyen (de tien xu li = cac lenh so nguyen)
    cvt.s.w $f2, $f2 # $f2 (so nguyen - > so thuc)
    sub.s $f4, $f0, $f2 # $f4 = |x| - phan nguyen = phan thap phan
    l.s $f16, f_scale # $f16 = 10000.0
    mul.s $f4, $f4, $f16 # $f4 = phan thap phan * 10000
    round.w.s $f4, $f4 # lam tron phan thap phan
    mfc1 $t2, $f4 # $t2 = phan thap phan (de tien xu li = cac lenh so nguyen)

    li $t3, 10000
    bne $t2, $t3, positive_or_negative # phan thap phan == 10000 ?
    addi $t1, $t1, 1 # phan thap phan (sau khi lam tron) == 10000 -> phan nguyen++
    li $t2, 0 # phan thap phan = 0

positive_or_negative: # Xet so duong hay am
    beq $t0, $zero, print_integer # positive -> In phan nguyen
    bne $t1, $zero, print_minus # negative && phan nguyen != 0 -> In dau -
    beq $t2, $zero, print_integer # negative && phan nguyen == 0 && phan thap phan == 0 -> In 0.0
    j print_minus # negative && ca 2 phan deu != 0 -> In dau -

print_zerodecimal: # In .0
    li $v0, 4
    la $a0, zero_decimal # .0
    syscall
    jr $ra

print_minus: # In dau -
    li $v0, 4
    la $a0, minus
    syscall

print_integer: # In phan nguyen
    li $v0, 1
    move $a0, $t1 # $t1 = phan nguyen
    syscall
    
    beq $t2, $zero, print_zerodecimal # phan thap phan == 0 -> In .0
    # phan nguyen != 0 -> phan nguyen co it nhat 1 chu so != 0
    li $t3, 1000 # Ban dau phan thap phan can 4 chu so
    li $t5, 10

delete_zeros_back: # Loai bo 0 o cuoi thap phan
    div $t2, $t5 # phan thap phan / 10
    mfhi $t6 # phan thap phan % 10
    bne $t6, $zero, print_dot # so cuoi != 0 -> rut gon xong -> in dau .
    mflo $t2 # phan thap phan = phan thap phan / 10
    div $t3, $t3, 10 
    j delete_zeros_back

print_dot: # In dau .
    li $v0, 4                
    la $a0, dot
    syscall

add_zeros_front: # Them so 0 vao dau
    bge $t2, $t3, print_decimal # khi du so 0 bu vao truoc -> in phan thap phan
    li $v0, 1
    move $a0, $zero
    syscall

    div $t3, $t3, 10
    j add_zeros_front

print_decimal: # In phan thap phan
    li $v0, 1 
    move $a0, $t2
    syscall
    jr $ra

end:
    li $v0, 10
    syscall
