 ; Context functions, the part in assembly.  TMS320C6000 version.
 ;
 ; Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.

#include "ucontext_i.h"

	.cfi_sections .c6xabi.exidx
	.text
	.hidden	__getcontext
	.hidden	__context_switch
	.hidden	__context_load
	.hidden	__context_start
	.hidden	__context_end

 ; int getcontext (ucontext_t *oucp) is swapcontext without a ucp.
	.global	__getcontext
	.type	__getcontext,@function
__getcontext:
	MVK .S2	0,B4
 ; int swapcontext (ucontext_t *oucp, const ucontext_t *ucp)
	.weak	swapcontext
	.type	swapcontext,@function
swapcontext:
	MVK .S1	UCONTEXT_A16,A5
	ADD .L1	A4,A5,A5
	STW .D1T1	A10,*A5++
	STW .D1T1	A11,*A5++
	STW .D1T1	A12,*A5++
	STW .D1T1	A13,*A5++
	STW .D1T1	A14,*A5++
	STW .D1T1	A15,*A5++
	STW .D1T2	B10,*A5++
	STW .D1T2	B11,*A5++
	STW .D1T2	B12,*A5++
	STW .D1T2	B13,*A5++
	STW .D1T2	B14,*A5++
	MVK .S1	UCONTEXT_PC,A5
	ADD .L1	A4,A5,A5
	STW .D1T2	B3,*A5
||	MVK .S1	UCONTEXT_SP,A5
	ADD .L1	A4,A5,A5
	STW .D1T2	B15,*A5
||	MVK .S1	UCONTEXT_A4,A5
	ADD .L1	A4,A5,A5
||	MVK .S1	0,A6		; the value to return
	STW .D1T1	A6,*A5
||	B .S2	__context_switch
	NOP	5
	.size	__getcontext, .-__getcontext
weak_alias (__getcontext, getcontext)

 ; void __context_load (const ucontext_t *ucp)
	.global	__context_load
	.type	__context_load,@function
__context_load:
	MVK .S1	UCONTEXT_A16,A3
	ADD .L1	A4,A3,A3
||	MVK .S1	UCONTEXT_SP,A5
	LDW .D1T1	*A3++,A10
	LDW .D1T1	*A3++,A11
	LDW .D1T1	*A3++,A12
	LDW .D1T1	*A3++,A13
	LDW .D1T1	*A3++,A14
	LDW .D1T1	*A3++,A15
	LDW .D1T2	*A3++,B10
	LDW .D1T2	*A3++,B11
	LDW .D1T2	*A3++,B12
	LDW .D1T2	*A3++,B13
	LDW .D1T2	*A3++,B14
	ADD .L1	A4,A5,A5
||	MVK .S1	UCONTEXT_PC,A3
	LDW .D1T2	*A5,B15
||	ADD .L1	A4,A3,A3
	LDW .D1T2	*A3,B3
||	MVK .S1	UCONTEXT_A4,A3
	ADD .L1	A4,A3,A3
	LDW .D1T1	*A3++,A4
	LDW .D1T2	*A3++,B4
	LDW .D1T1	*A3++,A6
	LDW .D1T2	*A3++,B6
	LDW .D1T1	*A3++,A8
	LDW .D1T2	*A3++,B8
||	B .S2	B3
	NOP	5
	.size	__context_load, .-__context_load

 ; The function is in A11, uc_link in B11.
	.global	__context_start
	.type	__context_start,@function
__context_start:
	.cfi_startproc
	.cantunwind
	B .S2X	A11
	ADDKPC .S2	__context_return,B3,4
__context_return:
	MV .L1X	B11,A4
||	B .S2	__context_end
	NOP	5
	.cfi_endproc
	.endp
	.size	__context_start, .-__context_start
