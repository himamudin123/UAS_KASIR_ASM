; ================================================================
; PROGRAM  : SISTEM KASIR RESTORAN
; FORMAT   : NASM 16-BIT .COM
; COMPILE  : nasm -f bin KASIR.ASM -o KASIR.COM
; RUN      : DOSBox-X -> KASIR
; ================================================================

org 100h

start:
    call clear_screen
    mov dx, title1
    call print_string
    mov dx, title2
    call print_string
    mov dx, title1
    call print_string
    call login
    cmp byte [login_status], 1
    je main_menu
    mov dx, login_fail
    call print_string
    jmp exit_program

login:
    mov dx, login_title
    call print_string
    mov dx, ask_user
    call print_string
    call read_char
    cmp al, '1'
    jne bad_login
    mov dx, ask_pass
    call print_string
    call read_char
    cmp al, '2'
    jne bad_login
    mov byte [login_status], 1
    mov dx, login_ok
    call print_string
    call pause
    ret
bad_login:
    mov byte [login_status], 0
    ret

main_menu:
    call clear_screen
    mov dx, title1
    call print_string
    mov dx, app_name
    call print_string
    mov dx, title1
    call print_string
    mov dx, menu1
    call print_string
    mov dx, menu2
    call print_string
    mov dx, menu3
    call print_string
    mov dx, menu4
    call print_string
    mov dx, menu5
    call print_string
    mov dx, menu6
    call print_string
    mov dx, choose_menu
    call print_string
    call read_char
    cmp al, '1'
    je show_food_menu
    cmp al, '2'
    je order_menu
    cmp al, '3'
    je show_total
    cmp al, '4'
    je payment_menu
    cmp al, '5'
    je reset_transaction
    cmp al, '6'
    je exit_program
    mov dx, invalid_msg
    call print_string
    call pause
    jmp main_menu

show_food_menu:
    call clear_screen
    call print_food_menu
    call pause
    jmp main_menu

print_food_menu:
    mov dx, title1
    call print_string
    mov dx, food_title
    call print_string
    mov dx, line
    call print_string
    mov dx, food1
    call print_string
    mov dx, food2
    call print_string
    mov dx, food3
    call print_string
    mov dx, food4
    call print_string
    mov dx, food5
    call print_string
    mov dx, drink1
    call print_string
    mov dx, drink2
    call print_string
    mov dx, drink3
    call print_string
    mov dx, drink4
    call print_string
    mov dx, paket1
    call print_string
    mov dx, title1
    call print_string
    ret

order_menu:
    call clear_screen
    call print_food_menu
    mov dx, order_title
    call print_string
    mov dx, ask_item
    call print_string
    call read_char
    mov [selected_item], al
    call set_price
    cmp word [price], 0
    je order_error
    mov dx, ask_qty
    call print_string
    call read_char
    cmp al, '1'
    jb order_error
    cmp al, '9'
    ja order_error
    sub al, '0'
    xor ah, ah
    mov [qty], ax
    call calculate_subtotal
    call add_total
    call add_recap
    mov dx, price_text
    call print_string
    mov ax, [price]
    call print_number
    mov dx, qty_text
    call print_string
    mov ax, [qty]
    call print_number
    mov dx, subtotal_text
    call print_string
    mov ax, [subtotal]
    call print_number
    mov dx, success_order
    call print_string
    call pause
    jmp main_menu

order_error:
    mov dx, invalid_msg
    call print_string
    call pause
    jmp main_menu

set_price:
    mov word [price], 0
    mov al, [selected_item]
    cmp al, '1'
    je price_1
    cmp al, '2'
    je price_2
    cmp al, '3'
    je price_3
    cmp al, '4'
    je price_4
    cmp al, '5'
    je price_5
    cmp al, '6'
    je price_6
    cmp al, '7'
    je price_7
    cmp al, '8'
    je price_8
    cmp al, '9'
    je price_9
    cmp al, 'A'
    je price_10
    cmp al, 'a'
    je price_10
    ret
price_1:
    mov word [price], 15000
    ret
price_2:
    mov word [price], 13000
    ret
price_3:
    mov word [price], 17000
    ret
price_4:
    mov word [price], 12000
    ret
price_5:
    mov word [price], 16000
    ret
price_6:
    mov word [price], 5000
    ret
price_7:
    mov word [price], 7000
    ret
price_8:
    mov word [price], 6000
    ret
price_9:
    mov word [price], 4000
    ret
price_10:
    mov word [price], 22000
    ret

calculate_subtotal:
    mov ax, [price]
    mov bx, [qty]
    mul bx
    mov [subtotal], ax
    ret

add_total:
    mov ax, [total]
    add ax, [subtotal]
    mov [total], ax
    mov word [has_transaction], 1
    ret

add_recap:
    mov al, [selected_item]
    mov bx, [qty]
    cmp al, '1'
    je add_r1
    cmp al, '2'
    je add_r2
    cmp al, '3'
    je add_r3
    cmp al, '4'
    je add_r4
    cmp al, '5'
    je add_r5
    cmp al, '6'
    je add_r6
    cmp al, '7'
    je add_r7
    cmp al, '8'
    je add_r8
    cmp al, '9'
    je add_r9
    cmp al, 'A'
    je add_r10
    cmp al, 'a'
    je add_r10
    ret
add_r1:
    add [r_qty1], bx
    ret
add_r2:
    add [r_qty2], bx
    ret
add_r3:
    add [r_qty3], bx
    ret
add_r4:
    add [r_qty4], bx
    ret
add_r5:
    add [r_qty5], bx
    ret
add_r6:
    add [r_qty6], bx
    ret
add_r7:
    add [r_qty7], bx
    ret
add_r8:
    add [r_qty8], bx
    ret
add_r9:
    add [r_qty9], bx
    ret
add_r10:
    add [r_qty10], bx
    ret

show_total:
    call clear_screen
    mov dx, total_text
    call print_string
    mov ax, [total]
    call print_number
    call print_recap
    call pause
    jmp main_menu

payment_menu:
    call clear_screen
    cmp word [has_transaction], 0
    je no_transaction
    call calculate_discount
    call calculate_tax
    call calculate_grand
    mov dx, payment_title
    call print_string
    mov dx, total_bill_text
    call print_string
    mov ax, [total]
    call print_number
    mov dx, discount_text
    call print_string
    mov ax, [discount]
    call print_number
    mov dx, tax_text
    call print_string
    mov ax, [tax]
    call print_number
    mov dx, grand_text
    call print_string
    mov ax, [grand_total]
    call print_number
    mov dx, pay_text
    call print_string
    call input_number
    mov [paid], ax
    mov ax, [paid]
    cmp ax, [grand_total]
    jb not_enough_money
    sub ax, [grand_total]
    mov [change], ax
    call print_receipt
    call reset_data_only
    call pause
    jmp main_menu

no_transaction:
    mov dx, no_transaction_text
    call print_string
    call pause
    jmp main_menu

not_enough_money:
    mov dx, not_enough_text
    call print_string
    call pause
    jmp main_menu

calculate_discount:
    mov word [discount], 0
    mov ax, [total]
    cmp ax, 60000
    jae disc_big
    cmp ax, 50000
    jae disc_small
    ret
disc_big:
    mov word [discount], 10000
    ret
disc_small:
    mov word [discount], 5000
    ret

calculate_tax:
    mov ax, [total]
    sub ax, [discount]
    mov bx, 10
    mul bx
    mov bx, 100
    div bx
    mov [tax], ax
    ret

calculate_grand:
    mov ax, [total]
    sub ax, [discount]
    add ax, [tax]
    mov [grand_total], ax
    ret

print_receipt:
    call clear_screen
    mov dx, receipt_line
    call print_string
    mov dx, receipt_title
    call print_string
    mov dx, receipt_line
    call print_string
    mov dx, cashier_text
    call print_string
    call print_recap
    mov dx, total_bill_text
    call print_string
    mov ax, [total]
    call print_number
    mov dx, discount_text
    call print_string
    mov ax, [discount]
    call print_number
    mov dx, tax_text
    call print_string
    mov ax, [tax]
    call print_number
    mov dx, grand_text
    call print_string
    mov ax, [grand_total]
    call print_number
    mov dx, paid_text
    call print_string
    mov ax, [paid]
    call print_number
    mov dx, change_text
    call print_string
    mov ax, [change]
    call print_number
    mov dx, receipt_status
    call print_string
    mov dx, receipt_thanks
    call print_string
    mov dx, receipt_line
    call print_string
    ret

print_recap:
    mov dx, recap_title
    call print_string
    mov dx, rec1
    call print_string
    mov ax, [r_qty1]
    call print_number
    mov dx, portion_text
    call print_string
    mov dx, rec2
    call print_string
    mov ax, [r_qty2]
    call print_number
    mov dx, portion_text
    call print_string
    mov dx, rec3
    call print_string
    mov ax, [r_qty3]
    call print_number
    mov dx, portion_text
    call print_string
    mov dx, rec4
    call print_string
    mov ax, [r_qty4]
    call print_number
    mov dx, portion_text
    call print_string
    mov dx, rec5
    call print_string
    mov ax, [r_qty5]
    call print_number
    mov dx, portion_text
    call print_string
    mov dx, rec6
    call print_string
    mov ax, [r_qty6]
    call print_number
    mov dx, portion_text
    call print_string
    mov dx, rec7
    call print_string
    mov ax, [r_qty7]
    call print_number
    mov dx, portion_text
    call print_string
    mov dx, rec8
    call print_string
    mov ax, [r_qty8]
    call print_number
    mov dx, portion_text
    call print_string
    mov dx, rec9
    call print_string
    mov ax, [r_qty9]
    call print_number
    mov dx, portion_text
    call print_string
    mov dx, rec10
    call print_string
    mov ax, [r_qty10]
    call print_number
    mov dx, portion_text
    call print_string
    ret

reset_transaction:
    call reset_data_only
    mov dx, reset_text
    call print_string
    call pause
    jmp main_menu

reset_data_only:
    mov word [total], 0
    mov word [subtotal], 0
    mov word [price], 0
    mov word [qty], 0
    mov word [discount], 0
    mov word [tax], 0
    mov word [grand_total], 0
    mov word [paid], 0
    mov word [change], 0
    mov word [has_transaction], 0
    mov word [r_qty1], 0
    mov word [r_qty2], 0
    mov word [r_qty3], 0
    mov word [r_qty4], 0
    mov word [r_qty5], 0
    mov word [r_qty6], 0
    mov word [r_qty7], 0
    mov word [r_qty8], 0
    mov word [r_qty9], 0
    mov word [r_qty10], 0
    ret

input_number:
    xor bx, bx
input_loop:
    mov ah, 01h
    int 21h
    cmp al, 13
    je input_done
    cmp al, '0'
    jb input_loop
    cmp al, '9'
    ja input_loop
    sub al, '0'
    xor ah, ah
    mov cx, ax
    mov ax, bx
    mov dx, 10
    mul dx
    add ax, cx
    mov bx, ax
    jmp input_loop
input_done:
    mov ax, bx
    ret

print_number:
    push ax
    push bx
    push cx
    push dx
    cmp ax, 0
    jne print_number_nonzero
    mov dl, '0'
    mov ah, 02h
    int 21h
    jmp print_number_done
print_number_nonzero:
    xor cx, cx
    mov bx, 10
print_div_loop:
    xor dx, dx
    div bx
    push dx
    inc cx
    cmp ax, 0
    jne print_div_loop
print_digit_loop:
    pop dx
    add dl, '0'
    mov ah, 02h
    int 21h
    loop print_digit_loop
print_number_done:
    pop dx
    pop cx
    pop bx
    pop ax
    ret

print_string:
    mov ah, 09h
    int 21h
    ret

read_char:
    mov ah, 01h
    int 21h
    ret

pause:
    mov dx, pause_text
    call print_string
    mov ah, 01h
    int 21h
    ret

clear_screen:
    mov ah, 00h
    mov al, 03h
    int 10h
    ret

exit_program:
    mov dx, exit_text
    call print_string
    mov ax, 4c00h
    int 21h

title1 db 13,10,'====================================================$'
title2 db 13,10,'        SISTEM KASIR RESTORAN - NASM DOSBOX        $'
app_name db 13,10,'                MENU UTAMA PROGRAM                 $'

login_title db 13,10,'LOGIN KASIR$'
ask_user db 13,10,'Masukkan kode kasir [1]: $'
ask_pass db 13,10,'Masukkan password [2]: $'
login_ok db 13,10,'Login berhasil.$'
login_fail db 13,10,'Login gagal. Program dihentikan.$'

menu1 db 13,10,'1. Lihat daftar menu restoran$'
menu2 db 13,10,'2. Input pesanan$'
menu3 db 13,10,'3. Lihat total sementara$'
menu4 db 13,10,'4. Bayar dan cetak struk$'
menu5 db 13,10,'5. Reset transaksi$'
menu6 db 13,10,'6. Keluar program$'
choose_menu db 13,10,'Pilih menu utama: $'

food_title db 13,10,'DAFTAR MENU RESTORAN$'
line db 13,10,'----------------------------------------------------$'
food1 db 13,10,'1. Nasi Goreng Spesial       Rp15000$'
food2 db 13,10,'2. Mie Ayam Bakso            Rp13000$'
food3 db 13,10,'3. Ayam Geprek               Rp17000$'
food4 db 13,10,'4. Soto Ayam                 Rp12000$'
food5 db 13,10,'5. Bakso Urat                Rp16000$'
drink1 db 13,10,'6. Es Teh Manis              Rp5000$'
drink2 db 13,10,'7. Es Jeruk                  Rp7000$'
drink3 db 13,10,'8. Kopi Hitam                Rp6000$'
drink4 db 13,10,'9. Air Mineral               Rp4000$'
paket1 db 13,10,'A. Paket Hemat Ayam + Es Teh Rp22000$'

order_title db 13,10,'INPUT PESANAN$'
ask_item db 13,10,'Pilih kode menu [1-9/A]: $'
ask_qty db 13,10,'Masukkan jumlah porsi [1-9]: $'
price_text db 13,10,'Harga satuan  : Rp$'
qty_text db 13,10,'Jumlah porsi  : $'
subtotal_text db 13,10,'Subtotal item : Rp$'
success_order db 13,10,'Pesanan berhasil ditambahkan.$'
invalid_msg db 13,10,'Input tidak valid.$'

total_text db 13,10,'Total sementara: Rp$'
payment_title db 13,10,'PEMBAYARAN$'
total_bill_text db 13,10,'Total belanja : Rp$'
discount_text db 13,10,'Diskon        : Rp$'
tax_text db 13,10,'Pajak 10%     : Rp$'
grand_text db 13,10,'Grand total   : Rp$'
pay_text db 13,10,'Masukkan uang bayar lalu tekan ENTER: Rp$'
paid_text db 13,10,'Uang bayar    : Rp$'
change_text db 13,10,'Kembalian     : Rp$'
not_enough_text db 13,10,'Uang bayar kurang. Transaksi dibatalkan.$'
no_transaction_text db 13,10,'Belum ada pesanan.$'

receipt_line db 13,10,'====================================================$'
receipt_title db 13,10,'                 STRUK RESTORAN ASM                $'
cashier_text db 13,10,'Kasir: Admin 1$'
receipt_status db 13,10,'Status: LUNAS$'
receipt_thanks db 13,10,'Terima kasih sudah berbelanja.$'

recap_title db 13,10,'REKAP PESANAN:$'
rec1 db 13,10,'Nasi Goreng Spesial       : $'
rec2 db 13,10,'Mie Ayam Bakso            : $'
rec3 db 13,10,'Ayam Geprek               : $'
rec4 db 13,10,'Soto Ayam                 : $'
rec5 db 13,10,'Bakso Urat                : $'
rec6 db 13,10,'Es Teh Manis              : $'
rec7 db 13,10,'Es Jeruk                  : $'
rec8 db 13,10,'Kopi Hitam                : $'
rec9 db 13,10,'Air Mineral               : $'
rec10 db 13,10,'Paket Hemat Ayam + Es Teh : $'
portion_text db ' porsi$'

reset_text db 13,10,'Transaksi berhasil direset.$'
pause_text db 13,10,'Tekan tombol apa saja untuk lanjut...$'
exit_text db 13,10,'Program selesai. Terima kasih.$'

login_status db 0
selected_item db 0
total dw 0
subtotal dw 0
price dw 0
qty dw 0
discount dw 0
tax dw 0
grand_total dw 0
paid dw 0
change dw 0
has_transaction dw 0

r_qty1 dw 0
r_qty2 dw 0
r_qty3 dw 0
r_qty4 dw 0
r_qty5 dw 0
r_qty6 dw 0
r_qty7 dw 0
r_qty8 dw 0
r_qty9 dw 0
r_qty10 dw 0

; ================================================================