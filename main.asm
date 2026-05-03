;CIS-11 Assembly
;Jullian Toledo
;Lab 9: Compute Day of the Week
;Problem Statement: Write an LC-3 program that, given the day, month, and year, 
;will return the day of the week.

;Take/manage input
;Likely separate subroutines for each operation in the formula
;Get value each variable
;Zeller's formula
;Result%7 will output value between 0-6 that corresponds to a day of the week.

.ORIG x3000

;Get month
	LDI R0, MONTH_IN 		;Input value for "month" will be converted to Zeller month
	ST R0, XMONTH 			;Store a copy of month input (usual month)

	;Compute Zeller  month.
	;m=(x+21)%12+1

	ST R0, ZMONTH			;Store Zeller month

;Get year
	LDI R1, YEAR_IN 		;Input value for year, use previous year if Jan or Feb for Zeller
	ST R1, XYEAR

	;Convert year (if needed) for Zeller formula
	;Use previous year if Jan or Feb

	ST R1, ZYEAR			;Store zeller year

;Get day
	LDI R2, DAY_IN 			;Input value for day. Will be directly used in formula	

;Zellers formula
;Store result as "f"

;f%7 to find which day of the week	

	MONTH_IN 		.FILL x31F0
	DAY_IN 			.FILL x31F1
	YEAR_IN 		.FILL x31F2

	XMONTH 			.BLKW 1
	ZMONTH 			.BLKW 1
	XYEAR 			.BLKW 1
	ZYEAR 			.BLKW 1
