/* Context functions, the part in assembly.  H8/300 version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include "ucontext_i.h"

#ifdef __PIC__
# error "needs a way to call its C part"
#endif

#ifdef __H8300S__
	.h8300s
#else
	.h8300h
#endif

#define REG(n) @(UCONTEXT_ER0 + 4 * (n):16,er0)

	.text
	.hidden	__getcontext
	.hidden	__context_switch
	.hidden	__context_load
	.hidden	__context_start
	.hidden	__context_end

/* int getcontext (ucontext_t *oucp) is swapcontext without a ucp.  */
	.global	__getcontext
	.type	__getcontext,@function
__getcontext:
	sub.l	er1,er1
/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */
	.weak	swapcontext
	.type	swapcontext,@function
swapcontext:
	mov.l	er4,REG (4)
	mov.l	er5,REG (5)
	mov.l	er6,REG (6)
	mov.l	@sp,er2		/* the return address */
	mov.l	er2,@(UCONTEXT_PC:16,er0)
	mov.l	sp,er2
	adds	#4,er2
	mov.l	er2,@(UCONTEXT_USP:16,er0)
	sub.l	er2,er2		/* the value to return */
	mov.l	er2,REG (0)
	jmp	@__context_switch
	.size	__getcontext, .-__getcontext
weak_alias (__getcontext, getcontext)

/* void __context_load (const ucontext_t *ucp) */
	.global	__context_load
	.type	__context_load,@function
__context_load:
	mov.l	REG (4),er4
	mov.l	REG (5),er5
	mov.l	REG (6),er6
	mov.l	@(UCONTEXT_USP:16,er0),sp
	mov.l	@(UCONTEXT_PC:16,er0),er3
	mov.l	REG (2),er2
	mov.l	REG (1),er1
	mov.l	REG (0),er0
	jmp	@er3
	.size	__context_load, .-__context_load

/* The function is in er4, uc_link in er6.  */
	.global	__context_start
	.type	__context_start,@function
__context_start:
	jsr	@er4
	mov.l	er6,er0
	jsr	@__context_end
	.size	__context_start, .-__context_start
