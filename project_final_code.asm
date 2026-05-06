.MODEL SMALL       ; Define memory model
.STACK 100H        ; Reserve 256 bytes for stack

.DATA
    ; Strings declaration
    INTRO DB 'SHOPPING MANAGEMENT SYSTEM$',10,13
    INTRO2 DB ' **************** COAL PROJECT BY MUHAMMAD YOUSAF *************** $',10,13
    ENTER DB 10,13,'PLEASE ENTER THE KEYS WHAT YOU WANT TO BUY: $'
    INFO DB 10,13,'KEYS ITEMS PRICE$'
    CS_MALE DB 10,13,' 1 CASUAL SHIRT(MALE) 150 USD $'
    FS_MALE DB 10,13,' 2 FORMAL SHIRT(MALE) 140 USD $'
    PANT_MALE DB 10,13,' 3 PANT (MALE) 210 USD $'
    M_SHOES DB 10,13,' 4 MALE SHOES 350 USD $'
    CS_FEMALE DB 10,13,' 5 CASUAL SHIRT(FEMALE) 140 USD $'
    PANT_FEMALE DB 10,13,' 6 PANT (FEMALE) 220 USD $'
    F_SHOES DB 10,13,' 7 FEMALE SHOES 310 USD $'
    PANJABI DB 10,13,' 8 PANJABI 180 USD $'
    KURTI DB 10,13,' 9 KURTI 225 USD $'
    
    E_QUANTITY DB 10,13,'ENTER QUANTITY: $'
    AGAIN DB 10,13,'DO YOU WANT TO BUY MORE? (1.YES || 2.NO): $'
    ER_MSG DB 10,13,'ERROR INPUT$'
    FT DB 10,13,'TOTAL AMOUNT IS :$'
    
    ; --- MODIFIED STRINGS ---
    E_DISCOUNT DB 10,13,'ENTER DISCOUNT PERCENT (e.g. 10 for 10%): $'
    DISC_MSG   DB 10,13,'CALCULATED DISCOUNT AMOUNT: $'
    ; ------------------------

    NL DB 10,13,'$'
    
    ; Price table for items 1-9
    PRICES DW 150, 140, 210, 350, 140, 220, 310, 180, 225
    
    A DW ?    ; Store item price / subtotal
    B DW ?    ; Store quantity / percent / discount amount
    S DW 0    ; Grand Total sum

.CODE
MAIN PROC
    MOV AX, @DATA    ; Load data segment
    MOV DS, AX       ; Initialize DS
    
START:
    CALL DISPLAY_HEADER  ; Show header
    CALL DISPLAY_MENU    ; Show items list
    
GET_CHOICE:
    LEA DX, ENTER    ; Prompt for choice
    MOV AH, 9        ; Display string
    INT 21H          ; DOS interrupt
    
    MOV AH, 1        ; Read character
    INT 21H          ; Get input
    
    CMP AL, '1'      ; Check if < '1'
    JB ERROR_MSG     ; Jump if invalid
    CMP AL, '9'      ; Check if > '9'
    JA ERROR_MSG     ; Jump if invalid
    
    SUB AL, '1'      ; Convert to number (0-8)
    MOV BL, AL       ; Move to BL
    MOV BH, 0        ; Clear upper byte
    SHL BX, 1        ; Multiply by 2 (word size)
    MOV AX, PRICES[BX] ; Get price from table
    MOV A, AX        ; Store price
    
GET_QUANTITY:
    LEA DX, E_QUANTITY ; Prompt for quantity
    MOV AH, 9        ; Display string
    INT 21H          ; DOS interrupt
    
    CALL GET_NUMBER  ; Get quantity input
    MOV B, AX        ; Store quantity
    
    MOV AX, A        ; Load price
    MUL B            ; Multiply by quantity (Price * Qty)
    MOV A, AX        ; Store Subtotal in A
    
GET_DISCOUNT:
    ; --- 1. ASK FOR PERCENTAGE ---
    LEA DX, E_DISCOUNT ; Prompt for discount PERCENT
    MOV AH, 9
    INT 21H
    
    CALL GET_NUMBER  ; Get percentage input (e.g., 20)
    MOV BX, AX       ; Move Percentage to BX
    
    ; --- 2. CALCULATE DISCOUNT AMOUNT ---
    ; Formula: (Subtotal * Percent) / 100
    MOV AX, A        ; Load Subtotal
    MUL BX           ; DX:AX = Subtotal * Percent
    MOV CX, 100      ; Load 100 for division
    DIV CX           ; AX = Result (Discount Amount)
    MOV B, AX        ; Store Calculated Discount Amount in B
    
    ; --- 3. SHOW CALCULATED DISCOUNT ---
    LEA DX, DISC_MSG ; Display "Calculated Discount:"
    MOV AH, 9
    INT 21H
    
    MOV AX, B        ; Load discount amount
    CALL DISPLAY_NUMBER ; Print the number
    
    ; --- 4. SUBTRACT AND UPDATE TOTAL ---
    MOV AX, A        ; Load original Subtotal
    SUB AX, B        ; Subtract Discount Amount
    ADD S, AX        ; Add net result to Grand Total (S)
    
CONTINUE:
    LEA DX, AGAIN    ; Ask to continue
    MOV AH, 9        ; Display string
    INT 21H          ; DOS interrupt
    
    MOV AH, 1        ; Read character
    INT 21H          ; Get input
    
    CMP AL, '1'      ; Check for '1' (YES)
    JE START         ; Restart if yes
    CMP AL, '2'      ; Check for '2' (NO)
    JE FINAL_TOTAL   ; Show total if no
    
    JMP CONTINUE     ; Repeat if invalid

ERROR_MSG:
    LEA DX, ER_MSG   ; Show error message
    MOV AH, 9        ; Display string
    INT 21H          ; DOS interrupt
    JMP START        ; Restart program

FINAL_TOTAL:
    LEA DX, FT       ; Show total message
    MOV AH, 9        ; Display string
    INT 21H          ; DOS interrupt
    
    MOV AX, S        ; Load total amount
    CALL DISPLAY_NUMBER ; Display number
    
EXIT:
    MOV AH, 4CH      ; Exit program
    INT 21H          ; DOS interrupt
MAIN ENDP

; ---------------- PROCEDURES ----------------

DISPLAY_HEADER PROC
    LEA DX, INTRO    ; Show intro
    MOV AH, 9        ; Display string
    INT 21H          ; DOS interrupt
    
    LEA DX, INTRO2   ; Show project title
    MOV AH, 9        ; Display string
    INT 21H          ; DOS interrupt
    
    LEA DX, INFO     ; Show table header
    MOV AH, 9        ; Display string
    INT 21H          ; DOS interrupt
    RET              ; Return
DISPLAY_HEADER ENDP

DISPLAY_MENU PROC
    LEA DX, CS_MALE  ; Show item 1
    MOV AH, 9
    INT 21H
    LEA DX, FS_MALE  ; Show item 2
    MOV AH, 9
    INT 21H
    LEA DX, PANT_MALE ; Show item 3
    MOV AH, 9
    INT 21H
    LEA DX, M_SHOES  ; Show item 4
    MOV AH, 9
    INT 21H
    LEA DX, CS_FEMALE ; Show item 5
    MOV AH, 9
    INT 21H
    LEA DX, PANT_FEMALE ; Show item 6
    MOV AH, 9
    INT 21H
    LEA DX, F_SHOES  ; Show item 7
    MOV AH, 9
    INT 21H
    LEA DX, PANJABI  ; Show item 8
    MOV AH, 9
    INT 21H
    LEA DX, KURTI    ; Show item 9
    MOV AH, 9
    INT 21H
    LEA DX, NL       ; New line
    MOV AH, 9
    INT 21H
    RET
DISPLAY_MENU ENDP

GET_NUMBER PROC
    PUSH BX          ; Save registers
    PUSH CX
    PUSH DX
    
    XOR BX, BX       ; Clear BX (store number)
    MOV CX, 10       ; Base 10 multiplier
    
NUM_INPUT_LOOP:
    MOV AH, 1        ; Read character
    INT 21H          ; Get input
    CMP AL, 0DH      ; Check Enter key
    JE NUM_INPUT_DONE ; Done if Enter
    SUB AL, '0'      ; Convert to number
    JL NUM_INPUT_ERROR ; Error if < 0
    CMP AL, 9        ; Check if > 9
    JG NUM_INPUT_ERROR ; Error if > 9
    XOR AH, AH       ; Clear AH
    XCHG AX, BX      ; Swap AX and BX
    MUL CX           ; Multiply by 10
    ADD BX, AX       ; Add digit to total
    JMP NUM_INPUT_LOOP ; Continue
    
NUM_INPUT_ERROR:
    LEA DX, ER_MSG   ; Show error
    MOV AH, 9        ; Display string
    INT 21H          ; DOS interrupt
    POP DX           ; Restore registers
    POP CX
    POP BX
    JMP GET_NUMBER   ; Retry input

NUM_INPUT_DONE:
    MOV AX, BX       ; Return number in AX
    POP DX           ; Restore registers
    POP CX
    POP BX
    RET              ; Return
GET_NUMBER ENDP

DISPLAY_NUMBER PROC
    PUSH AX          ; Save registers
    PUSH BX
    PUSH CX
    PUSH DX
    
    CMP AX, 0        ; Check if number is 0
    JNE START_CONVERT
    MOV DL, '0'      ; Handle 0 explicitly
    MOV AH, 2
    INT 21H
    JMP END_DISPLAY

START_CONVERT:
    MOV CX, 10       ; Divisor for base 10
    XOR BX, BX       ; Digit counter
    
NUM_CONVERT_LOOP:
    XOR DX, DX       ; Clear DX
    DIV CX           ; Divide AX by 10
    PUSH DX          ; Save remainder
    INC BX           ; Count digits
    TEST AX, AX      ; Check if quotient = 0
    JNZ NUM_CONVERT_LOOP ; Continue if not zero
    
NUM_DISPLAY_LOOP:
    POP DX           ; Get digit
    ADD DL, '0'      ; Convert to ASCII
    MOV AH, 2        ; Display character
    INT 21H          ; DOS interrupt
    DEC BX           ; Decrement counter
    JNZ NUM_DISPLAY_LOOP ; Continue if digits left

END_DISPLAY:
    POP DX           ; Restore registers
    POP CX
    POP BX
    POP AX
    RET              ; Return
DISPLAY_NUMBER ENDP

END MAIN            ; End of program