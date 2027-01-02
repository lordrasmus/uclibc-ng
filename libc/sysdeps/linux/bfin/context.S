/* Context functions, the part in assembly.  Blackfin version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include "ucontext_i.h"

#define GREG(n) (UCONTEXT_GREGS + 4 * (n))

.text
.hidden ___getcontext;
.hidden ___context_switch;
.hidden ___context_load;
.hidden ___context_start;
.hidden ___context_end;

/* int getcontext (ucontext_t *oucp) is swapcontext without a ucp.  */
.global ___getcontext;
.type ___getcontext, STT_FUNC;
.align 4;
___getcontext:
	R1 = 0;
/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */
.weak _swapcontext;
.type _swapcontext, STT_FUNC;
_swapcontext:
	P0 = R0;
	[P0 + GREG (REG_R0 + 4)] = R4;
	[P0 + GREG (REG_R0 + 5)] = R5;
	[P0 + GREG (REG_R0 + 6)] = R6;
	[P0 + GREG (REG_R0 + 7)] = R7;
	[P0 + GREG (REG_P0 + 3)] = P3;
	[P0 + GREG (REG_P0 + 4)] = P4;
	[P0 + GREG (REG_P0 + 5)] = P5;
	[P0 + GREG (REG_FP)] = FP;
	[P0 + GREG (REG_USP)] = SP;
	R2 = RETS;
	[P0 + GREG (REG_PC)] = R2;
	R2 = 0;				/* the value to return */
	[P0 + GREG (REG_R0)] = R2;
	JUMP.L ___context_switch;
.size ___getcontext, .-___getcontext
weak_alias (__getcontext, getcontext)

/* void __context_load (const ucontext_t *ucp) */
.global ___context_load;
.type ___context_load, STT_FUNC;
.align 4;
___context_load:
	P0 = R0;
	R4 = [P0 + GREG (REG_R0 + 4)];
	R5 = [P0 + GREG (REG_R0 + 5)];
	R6 = [P0 + GREG (REG_R0 + 6)];
	R7 = [P0 + GREG (REG_R0 + 7)];
	P3 = [P0 + GREG (REG_P0 + 3)];
	P4 = [P0 + GREG (REG_P0 + 4)];
	P5 = [P0 + GREG (REG_P0 + 5)];
	FP = [P0 + GREG (REG_FP)];
	SP = [P0 + GREG (REG_USP)];
	R0 = [P0 + GREG (REG_PC)];
	RETS = R0;
	R2 = [P0 + GREG (REG_R0 + 2)];
	R1 = [P0 + GREG (REG_R0 + 1)];
	R0 = [P0 + GREG (REG_R0)];
	RTS;
.size ___context_load, .-___context_load

/* The function is in P4, uc_link in R7, and with FDPIC the GOT of this
   library in P5.  Without FDPIC P5 stays as it is, it may point to the data.  */
.global ___context_start;
.type ___context_start, STT_FUNC;
.align 4;
___context_start:
#ifdef __BFIN_FDPIC__
	P1 = [P4];
	P3 = [P4 + 4];
	CALL (P1);
	P3 = P5;
#else
	CALL (P4);
#endif
	R0 = R7;
	JUMP.L ___context_end;
.size ___context_start, .-___context_start

.section .note.GNU-stack,"",%progbits
