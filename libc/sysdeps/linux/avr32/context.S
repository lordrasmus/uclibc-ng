/* Context functions, the part in assembly.  AVR32 version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include "ucontext_i.h"

#define REG(n) (UCONTEXT_R12 + 4 * (12 - (n)))

	.text
	.hidden	__getcontext
	.hidden	__context_switch
	.hidden	__context_load
	.hidden	__context_start
	.hidden	__context_end

/* int getcontext (ucontext_t *oucp) is swapcontext without a ucp.  */
	.global	__getcontext
	.type	__getcontext,"function"
	.align	1
__getcontext:
	mov	r11, 0
/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */
	.weak	swapcontext
	.type	swapcontext, "function"
swapcontext:
	.irp	n, 0,1,2,3,4,5,6,7
	st.w	r12[REG (\n)], r\n
	.endr
	st.w	r12[UCONTEXT_SP], sp
	st.w	r12[UCONTEXT_PC], lr
	mov	r8, 0			/* the value to return */
	st.w	r12[REG (12)], r8
	rjmp	__context_switch
	.size	__getcontext, . - __getcontext
weak_alias (__getcontext, getcontext)

/* void __context_load (const ucontext_t *ucp) */
	.global	__context_load
	.type	__context_load,"function"
	.align	1
__context_load:
	.irp	n, 0,1,2,3,4,5,6,7,8,9,10,11
	ld.w	r\n, r12[REG (\n)]
	.endr
	ld.w	sp, r12[UCONTEXT_SP]
	ld.w	lr, r12[UCONTEXT_PC]
	ld.w	r12, r12[REG (12)]
	frs
	/* A return also sets the flags for r12, and gcc relies on that.  */
	retal	r12
	.size	__context_load, . - __context_load

/* The function is in r0, uc_link in r1.  */
	.global	__context_start
	.type	__context_start,"function"
	.align	1
__context_start:
	icall	r0
	mov	r12, r1
	rjmp	__context_end
	.size	__context_start, . - __context_start
