;CIS-11 
;Jullian Toledo
;Lab 9: Compute Day of the Week
;Problem Statement: Write an LC-3 program that, given the day, month, and year, 
;will return the day of the week.

.ORIG x3000

;Get month
	LDI R0, MONTH_IN 		;Input value for "month" will be converted to Zeller month
	ST R0, XMONTH 			;Store a copy of month input (usual month)

	ADD R1, R0, #-2			;Test if input is Jan or Feb
	BRp MINUS2				;Mar-Dec goes through different process for zellers month.

	ADD R0, R0, #10  		;Jan and Feb case	
	BR MONTH_DONE

MINUS2
	ADD R0, R0, #-2			;Mar-Dec cases	

MONTH_DONE
	ST R0, ZMONTH			;Store Zeller month. Both cases end here after conversion.

;Get year
	LDI R1, YEAR_IN 		;Input year, use previous year if Jan or Feb for Zeller.
	ST R1, ZYEAR			;Zeller year = input year by default.

	LD R0, XMONTH 			;Load input month, check if Jan or Feb
	ADD R0, R0, #-2
	BRp YEAR_DONE

	LD R1, ZYEAR			;Jan and Feb use 1 year before.
	ADD R1, R1, #-1 		;ZYEAR = ZYEAR - 1

YEAR_DONE
	ST R1, ZYEAR				;Store Zeller year.

;Split year ZYEAR to C and D
	LD R0, ZYEAR			;Divident
	LD R1, CONST100 		;Divisor	
	JSR DIV

	ST R5, CVAL				;Quotient is the first two digits of the year
	ST R0, DVAL 			;Last two digits (remainder).

;Get day
	LDI R2, DAY_IN 			;Input value for day. Will be used in formula	
	ST R2, DAYVAL

;Zellers formula 
;TERM1 = (13m-1)/5
	LD R0, ZMONTH
	LD R1, CONST13
	JSR MULT

	ADD R0, R2, #-1 		;(13M-1)
	LD R1, CONST5 			;R1 = 5 (divisor)
	JSR DIV
	ST R5, TERM1 			;TERM1 = (13m-1)/5

;TERM2 = D/4
	LD R0, DVAL
	LD R1, CONST4
	JSR DIV
	ST R5, TERM2

;TERM3 = C/4
	LD R0, CVAL
	LD R1, CONST4
	JSR DIV
	ST R5, TERM3 

;f = K + TERM1 + DVAL + TERM2 + TERM3 - 2*CVAL
	LD R0, DAYVAL
	LD R1, TERM1
	ADD R0, R0, R1 			;R0 = K + TERM1 

	LD R1, DVAL
	ADD R0, R0, R1 			;+ DVAL
	LD R1, TERM2
	ADD R0, R0, R1 			;+ TERM2
	LD R1, TERM3
	ADD R0, R0, R1 			;+ TERM3

	LD R1, CVAL
	ADD R1, R1, R1			;R1 = 2C
	NOT R1, R1
	ADD R1, R1, #1 			;R1 = -2C

	ADD R0, R0, R1			;- 2C
	ST R0, f 				;Store result as "f"

;MODF = f%7
	LD R0, f
	LD R1, CONST7
	JSR DIV

	ST R0, MODF

;Print day from MODF
	LD R0, MODF
	LEA R1, DAY_TABLE		;R1 = Address of table. Itterate through till day found.

DAY_LOOKUP
	ADD R0, R0, #0 			;Check if MODF = 0
	BRz DAY_FOUND 			;If MODF = 0; Branch to DAY_FOUND block
	ADD R1, R1, #1 			;Move to the next address in the table.
	ADD R0, R0, #-1 		;Decrement MODF
	BRnzp DAY_LOOKUP 		;Loops until MODF = 0

DAY_FOUND
	LDR R0, R1, #0 			;Load address of day string
	PUTS

	HALT

; Enter subroutine MULT
; Input R0 = X, R1 = Y
; Output R2 = XY
; Handles positive/negative X and Y

MULT 	
	ST R3, M_SaveR3			; Preserve values in register, will load them later.
	ST R4, M_SaveR4

	AND R2, R2, #0 			; Product (XY) = 0 
	AND R4, R4, #0			; Clear R4. R4 = 0
	ADD R4, R4, #1 			; Track signs, default = 1

;Handle X sign
	ADD R0, R0, #0			; Add 0 so we can check value for zero or positive.
	BRzp CHECK_Y			; If X > 0 branch, else make X positive, done with X
	NOT R0, R0			; Invert for 2s complement
	ADD R0, R0, #1 			; Make X positive: X = -X
	NOT R4, R4			; Invert to switch tracker sign
	ADD R4, R4, #1 			; 2s complement. Tracker sign = -1 (negative = on)

;Handle Y sign
CHECK_Y ADD R1, R1, #0 			; Add 0 to Y, check value
	BRzp M_SETUP 			; If Y > 0 branch to M_LOOP, else make Y positive
	NOT R1, R1					
	ADD R1, R1, #1 			; Y = -Y
	NOT R4, R4
	ADD R4, R4, #1 			; Flip sign tracker

M_SETUP ADD R3, R1, #0 			; Counter = Y. Overwrites current content of R3.

M_LOOP 	ADD R3, R3, #0 			; While Y != 0
	BRz M_SIGN			; Branch to M_SIGN if Y = 0
	ADD R2, R2, R0 			; product += X
	ADD R3, R3, #-1			; Decrement counter --1
	BRnzp M_LOOP			; Repeat until counter = 0

M_SIGN 	ADD R4, R4, #0
	BRp M_DONE			; If sign tracker positive, done.
	NOT R2, R2			; 2s complement to flip sign
	ADD R2, R2, #1

M_DONE	
	LD R3, M_SaveR3			; Restore R3, R4
	LD R4, M_SaveR4

	RET

; Enter subroutine DIV
; Input: R0 = X, R1 = Y
; Output: R5 = Quotient, R0 = remainder
; Valid only for X >= 0 and Y > 0
; If invalid: quotient = 0, remainder = 0

DIV     ST R3, D_SaveR3
		ST R4, D_SaveR4

        AND R5, R5, #0          ; quotient = 0

        ADD R0, R0, #0 			; Check validity: X >= 0
        BRn D_INVALID
        
        ADD R1, R1, #0 			; Check validity: Y > 0
        BRnz D_INVALID

        NOT R3, R1					
        ADD R3, R3, #1			; R3 = -Y

D_LOOP  ADD R4, R0, R3          ; temp = remainder - Y
        BRn D_DONE              ; if temp < 0, stop
        ADD R0, R4, #0          ; remainder = temp
        ADD R5, R5, #1          ; quotient++
        BRnzp D_LOOP			; Repeat untill temp < 0

D_DONE  LD R3, D_SaveR3			; Restore content in R3
		LD R6, D_SaveR6
        RET

D_INVALID
        AND R5, R5, #0          ; quotient = 0
        AND R0, R0, #0          ; remainder = 0

        LD R3, D_SaveR3
        LD R4, D_SaveR4
        RET



;f%7 to find which day of the week	

	MONTH_IN 		.FILL x31F0
	DAY_IN 			.FILL x31F1
	YEAR_IN 		.FILL x31F2
	CONST100 		.FILL #100
	CONST13 		.FILL #13
	CONST4 			.FILL #4
	CONST7 			.FILL #7	
	CONST5 			.FILL #5

	XMONTH 			.BLKW 1
	ZMONTH 			.BLKW 1
	XYEAR 			.BLKW 1
	ZYEAR 			.BLKW 1
	DAYVAL 			.BLKW 1
	CVAL			.BLKW 1
	DVAL 			.BLKW 1
	TERM1 			.BLKW 1
	TERM2 			.BLKW 1
	TERM3 			.BLKW 1
	f 				.BLKW 1
	MODF 			.BLKW 1
	M_SaveR3 		.BLKW 1			
	M_SaveR4		.BLKW 1
	D_SaveR3		.BLKW 1
	D_SaveR4		.BLKW 1

DAY_TABLE
        			.FILL SUNDAY
        			.FILL MONDAY
        			.FILL TUESDAY
        			.FILL WEDNESDAY
        			.FILL THURSDAY
        			.FILL FRIDAY
        			.FILL SATURDAY

	SUNDAY      	.STRINGZ "Sunday"
	MONDAY      	.STRINGZ "Monday"
	TUESDAY     	.STRINGZ "Tuesday"
	WEDNESDAY   	.STRINGZ "Wednesday"
	THURSDAY    	.STRINGZ "Thursday"
	FRIDAY      	.STRINGZ "Friday"
	SATURDAY    	.STRINGZ "Saturday"




