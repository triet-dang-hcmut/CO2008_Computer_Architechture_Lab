.data
    prompt_a: .asciiz "Please insert a: "
    prompt_b: .asciiz "Please insert b: "
    prompt_c: .asciiz "Please insert c: "
    prompt_x1: .asciiz "There are 2 solutions to x, x1 = "
    prompt_x2: .asciiz " and x2 = "
    prompt_x: .asciiz "There is one solution, x = "
    prompt_x_double: .asciiz "There is one solution (double root), x = "
    prompt_no_sol: .asciiz "There is no real solution"
    prompt_inf_sol: .asciiz "There are infinite solutions"
    zero_decimal: .asciiz ".0"
    minus: .asciiz "-"
    dot: .asciiz "."
    f_zero: .float 0.0
    f_two: .float 2.0
    f_four: .float 4.0
    f_scale: .float 10000.0
    f_limit: .float 2147483648.0 # 2^31
    

.text
.globl main
main:
    # Nhap a
    li $v0, 4
    la $a0, prompt_a
    syscall

    li $v0, 6
    syscall
    mov.s $f2, $f0 # $f2 = a

    # Nhap b
    li $v0, 4
    la $a0, prompt_b
    syscall

    li $v0, 6
    syscall
    mov.s $f4, $f0 # $f4 = b

    # Nhap c
    li $v0, 4
    la $a0, prompt_c
    syscall

    li $v0, 6
    syscall
    mov.s $f6, $f0 # $f6 = c

    # Giai PT ax^2 + bx + c = 0
    # TH 1 - a = 0
    l.s $f8, f_zero # $f8 = 0.0
    c.eq.s $f2, $f8 # a == 0 ?
    bc1t linear # a == 0 -> Giai PT bac nhat bx + c = 0

    # TH 2 - a != 0
    # Tinh delta = b^2 - 4ac
    mul.s $f10, $f4, $f4 # $f10 = b^2
    l.s $f14, f_four # $f14 = 4.0
    mul.s $f16, $f14, $f2 # $f16 = 4a
    mul.s $f16, $f16, $f6 # $f16 = 4ac
    sub.s $f10, $f10, $f16 # $f10 = b^2 - 4ac = delta

    # TH 2.1 - delta < 0
    c.lt.s $f10, $f8 # delta < 0 ?
    bc1t no_solution # delta < 0 -> No solution

    # TH 2.2 - delta = 0
    c.eq.s $f10, $f8 # delta == 0 ?
    bc1t double_root_solution # delta == 0 -> One solution (double root)

    # TH 2.3 - delta > 0
    # x1, x2 = (-b (+-) sqrt(delta)) / (2a)
    # Tinh q = - (b + sign(b)*sqrt(delta))/2
    # x1 = q / a, x2 = c / q (x1*x2 = c/a) (he thuc Vi-et)
    l.s $f14, f_two # $f14 = 2.0
    sqrt.s $f18, $f10 # $f18 = sqrt(delta)
    
    # Xet sign(b)
    c.lt.s $f4, $f8 # b < 0 ?
    bc1t b_negative # b < 0 -> b - sqrt(delta)
    add.s $f20, $f4, $f18 # b >= 0 -> b + sqrt(delta)
    j q_calculation

b_negative: 
    sub.s $f20, $f4, $f18 # b < 0 -> b - sqrt(delta)

q_calculation: # Tinh q
    neg.s $f20, $f20 # q = -(b + sign(b)*sqrt(delta))
    div.s $f20, $f20, $f14 # $f20 = q = -(b + sign(b)*sqrt(delta))/2
    div.s $f22, $f20, $f2 # $f22 = q/a (x1)
    div.s $f24, $f6, $f20 # $f24 = c/q (x2)

    # Dao nguoc x1 va x2 (neu x2 < x1)
    c.lt.s $f24, $f22 # x2 < x1 ?
    bc1t change_x1x2
    j two_solution

change_x1x2: # Doi gia tri x1,x2
    mov.s $f26, $f22
    mov.s $f22, $f24
    mov.s $f24, $f26

two_solution: # Hai nghiem x1,x2 phan biet
    li $v0, 4
    la $a0, prompt_x1
    syscall

    mov.s $f12, $f22
    jal print_float

    li $v0, 4
    la $a0, prompt_x2
    syscall

    mov.s $f12, $f24
    jal print_float

    j end

linear: # Giai PT bac nhat bx + c = 0
    c.eq.s $f4, $f8 # b == 0 ?
    bc1t inf_or_no_sol # b == 0 -> Xet c
    # b != 0 -> x = -c/b (nghiem don)
    neg.s $f30, $f6
    div.s $f30, $f30, $f4 # $f30 = -c/b
    j one_solution

inf_or_no_sol: # Xet c
    c.eq.s $f6, $f8 # c == 0 ?
    bc1t infinite_solution

no_solution: # Vo nghiem
    li $v0, 4
    la $a0, prompt_no_sol
    syscall
    j end

infinite_solution: # Vo so nghiem
    li $v0, 4
    la $a0, prompt_inf_sol
    syscall
    j end

double_root_solution: # TH delta = 0 -> x = -b / 2a
    l.s $f14, f_two 
    mul.s $f2, $f2, $f14 # $f2 = 2a
    neg.s $f4, $f4 # $f4 = -b
    div.s $f28, $f4, $f2 # $f28 = -b / 2a

    li $v0, 4
    la $a0, prompt_x_double
    syscall

    mov.s $f12, $f28
    jal print_float

    j end

one_solution: # Nghiem don
    li $v0, 4
    la $a0, prompt_x
    syscall

    mov.s $f12, $f30
    jal print_float
    
    j end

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






    