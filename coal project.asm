org 100h
jmp start


menuTitle  db 13,10,'    ========================================'
           db 13,10,'    * WELCOME TO AI CAFE           *'
           db 13,10,'    ========================================$'

mainMenu   db 13,10,'      [1] Cold Drinks'
           db 13,10,'      [2] Fast Food'
           db 13,10,'      [3] Sweet Desserts'
           db 13,10,'      [4] Checkout & Exit'
           db 13,10,13,10,'    Select Category: $'

drinksMenu db 13,10,'    --- DRINKS MENU ---'
           db 13,10,'    1. Tea      - Rs 20'
           db 13,10,'    2. Coffee   - Rs 50$'

foodMenu   db 13,10,'    --- FOOD MENU ---'
           db 13,10,'    1. Burger   - Rs 120'
           db 13,10,'    2. Pizza    - Rs 200$'

dessertMenu db 13,10,'    --- DESSERT MENU ---'
            db 13,10,'    1. Ice Cream - Rs 80'
            db 13,10,'    2. Cake      - Rs 150$'

msgSelect  db 13,10,13,10,'    Enter Choice: $'
msgQty     db 13,10,'    Enter Quantity: $'
msgAgain   db 13,10,13,10,'    Order more? (Y/N): $'
msgService db 13,10,13,10,'    [1] Dining  [2] Takeaway: $'

line       db 13,10,'    ----------------------------------------$'
msgBill    db 13,10,'    >>> TOTAL BILL: Rs $'
msgDining  db 13,10,'    >>> Service: DINING (Table 05)$'
msgTakeaway db 13,10,'    >>> Service: TAKEAWAY (Packed)$'
thankYou   db 13,10,13,10,'    THANK YOU FOR VISITING! HAVE A NICE DAY!$'

choice db 0
qty    dw 0
total  dw 0
srvChoice db 0


start:
    ; Text mode settings
    mov ax, 0003h
    int 10h

mainLoop:
    call cls_blue      
    mov dx, offset menuTitle
    call print
    mov dx, offset mainMenu
    call print

    mov ah, 01h
    int 21h
    sub al, '0'
    mov [choice], al

    cmp al, 1
    je drinks
    cmp al, 2
    je food
    cmp al, 3
    je dessert
    cmp al, 4
    je exitCafe
    jmp mainLoop

;CATEGORIES
drinks:
    call cls_green     
    mov dx, offset drinksMenu
    call print
    mov bx, offset drinkPrices
    jmp processOrder

food:
    call cls_green
    mov dx, offset foodMenu
    call print
    mov bx, offset foodPrices
    jmp processOrder

dessert:
    call cls_green
    mov dx, offset dessertMenu
    call print
    mov bx, offset dessertPrices
    jmp processOrder

processOrder:
    push bx           
    mov dx, offset msgSelect
    call print
    mov ah, 01h
    int 21h
    sub al, '0'
    mov [choice], al

    mov dx, offset msgQty
    call print
    mov ah, 01h
    int 21h
    sub al, '0'
    mov ah, 0
    mov [qty], ax
    
    pop bx        ; Restore price array
    call calculateTotal
    jmp askAgain

;  CALCULATION 
calculateTotal:
    mov al, [choice]
    dec al
    mov ah, 0
    add ax, ax
    add bx, ax
    mov ax, [bx]
    mul [qty]
    add [total], ax
    ret

; ASK AGAIN 
askAgain:
    mov dx, offset line
    call print
    mov dx, offset msgBill
    call print
    mov ax, [total]
    call printNum

    mov dx, offset msgAgain
    call print
    mov ah, 01h
    int 21h
    cmp al, 'Y'
    je mainLoop
    cmp al, 'y'
    je mainLoop

    mov dx, offset msgService
    call print
    mov ah, 01h
    int 21h
    mov [srvChoice], al
    jmp exitCafe

;EXIT
exitCafe:
    call cls_final     
    mov dx, offset menuTitle
    call print
    mov dx, offset line
    call print
    mov dx, offset msgBill
    call print
    mov ax, [total]
    call printNum

    cmp [srvChoice], '1'
    je showDining
    cmp [srvChoice], '2'
    je showTakeaway
    jmp finish

showDining:
    mov dx, offset msgDining
    call print
    jmp finish

showTakeaway:
    mov dx, offset msgTakeaway
    call print

finish:
    mov dx, offset line
    call print
    mov dx, offset thankYou
    call print
    mov ah, 4Ch
    int 21h

; UTILS
print:
    mov ah, 09h
    int 21h
    ret

printNum:
    mov cx, 0
    mov bx, 10
p1:
    mov dx, 0
    div bx
    push dx
    inc cx
    cmp ax, 0
    jne p1
p2:
    pop dx
    add dl, '0'
    mov ah, 02h
    int 21h
    loop p2
    ret


cls_blue:
    mov ax, 0600h
    mov bh, 1Fh        
    jmp do_cls

cls_green:
    mov ax, 0600h
    mov bh, 2Fh        
    jmp do_cls

cls_final:
    mov ax, 0600h
    mov bh, 4Fh        
    jmp do_cls

do_cls:
    mov cx, 0000h
    mov dx, 184Fh
    int 10h
    mov ah, 02h  
    mov bh, 0
    mov dx, 0405h      
    int 10h
    ret

; Prices Data
drinkPrices   dw 20, 50
foodPrices    dw 120, 200
dessertPrices dw 80, 150