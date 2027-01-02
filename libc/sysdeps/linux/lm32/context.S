/* Context functions, the part in assembly.  LatticeMico32 version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include "ucontext_i.h"

#define REG(n) (UCONTEXT_REGS + 4 * (n))

	.text
	.hidden	__getcontext
	.hidden	__context_switch
	.hidden	__context_load
	.hidden	__context_start
	.hidden	__context_end

/* int getcontext (ucontext_t *oucp) is swapcontext without a ucp.  */
	.global	__getcontext
	.type	__getcontext,@function
	.align	4
__getcontext:
	mvi	r2, 0
/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */
	.weak	swapcontext
	.type	swapcontext, @function
swapcontext:
	.irp	n, 11,12,13,14,15,16,17,18,19,20,21,22,23,24,25
	sw	(r1+REG (\n)), r\n
	.endr
	sw	(r1+REG (26)), gp
	sw	(r1+REG (27)), fp
	sw	(r1+REG (28)), sp
	sw	(r1+REG (29)), ra
	/* Exception address: where to go on.  */
	sw	(r1+REG (30)), ra
	/* The value to return.  */
	sw	(r1+REG (1)), r0
	bi	__context_switch
	.size	__getcontext, .-__getcontext
weak_alias (__getcontext, getcontext)

/* void __context_load (const ucontext_t *ucp) */
	.global	__context_load
	.type	__context_load,@function
	.align	4
__context_load:
	.irp	n, 11,12,13,14,15,16,17,18,19,20,21,22,23,24,25
	lw	r\n, (r1+REG (\n))
	.endr
	lw	gp, (r1+REG (26))
	lw	fp, (r1+REG (27))
	lw	sp, (r1+REG (28))
	lw	ra, (r1+REG (30))
	.irp	n, 8,7,6,5,4,3,2,1
	lw	r\n, (r1+REG (\n))
	.endr
	ret
	.size	__context_load, .-__context_load

/* The function is in r11, uc_link in r12.  */
	.global	__context_start
	.type	__context_start,@function
	.align	4
__context_start:
	call	r11
	mv	r1, r12
	bi	__context_end
	.size	__context_start, .-__context_start
