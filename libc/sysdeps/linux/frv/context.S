/* Context functions, the part in assembly.  FR-V version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include <features.h>
#include "ucontext_i.h"

#ifndef __FRV_FDPIC__
# error "only for FDPIC"
#endif

#define GR(n) @(gr8, UCONTEXT_GR0 + 4 * (n))
#define FR(n) @(gr8, UCONTEXT_FR0 + 4 * (n))

	.text
	.hidden	__getcontext
	.hidden	__context_switch
	.hidden	__context_load
	.hidden	__context_start
	.hidden	__context_end

/* int getcontext (ucontext_t *oucp) is swapcontext without a ucp.  */
	.align	4
	.global	__getcontext
	.type	__getcontext,@function
__getcontext:
	setlos	#0, gr9
/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */
	.weak	swapcontext
	.type	swapcontext, @function
swapcontext:
	.irp	n, 16,18,20,22,24,26,28,30
	stdi	gr\n, GR (\n)
	.endr
#if __FRV_GPR__ != 32
	.irp	n, 48,50,52,54,56,58,60,62
	stdi	gr\n, GR (\n)
	.endr
#endif
#if __FRV_FPR__ != 0
	.irp	n, 16,18,20,22,24,26,28,30
	stdfi	fr\n, FR (\n)
	.endr
# if __FRV_FPR__ != 32
	.irp	n, 48,50,52,54,56,58,60,62
	stdfi	fr\n, FR (\n)
	.endr
# endif
#endif
	sti	sp, GR (1)
	sti	fp, GR (2)
	movsg	lr, gr4
	sti	gr4, @(gr8, UCONTEXT_PC)
	sti	gr0, GR (8)		/* the value to return */
	bra	__context_switch
	.size	__getcontext, .-__getcontext
weak_alias (__getcontext, getcontext)

/* void __context_load (const ucontext_t *ucp) */
	.align	4
	.global	__context_load
	.type	__context_load,@function
__context_load:
	.irp	n, 16,18,20,22,24,26,30
	lddi	GR (\n), gr\n
	.endr
	ldi	GR (28), gr28
#ifndef __UCLIBC_HAS_THREADS_NATIVE__
	/* Otherwise this is the thread pointer.  */
	ldi	GR (29), gr29
#endif
#if __FRV_GPR__ != 32
	.irp	n, 48,50,52,54,56,58,60,62
	lddi	GR (\n), gr\n
	.endr
#endif
#if __FRV_FPR__ != 0
	.irp	n, 16,18,20,22,24,26,28,30
	lddfi	FR (\n), fr\n
	.endr
# if __FRV_FPR__ != 32
	.irp	n, 48,50,52,54,56,58,60,62
	lddfi	FR (\n), fr\n
	.endr
# endif
#endif
	ldi	GR (1), sp
	ldi	GR (2), fp
	ldi	@(gr8, UCONTEXT_PC), gr4
	movgs	gr4, lr
	.irp	n, 13,12,11,10,9,8
	ldi	GR (\n), gr\n
	.endr
	ret
	.size	__context_load, .-__context_load

/* The function is in gr16, uc_link in gr17, the GOT of this library in
   gr18.  */
	.align	4
	.global	__context_start
	.type	__context_start,@function
__context_start:
	ldd	@(gr16, gr0), gr14
	calll	@(gr14, gr0)
	mov	gr17, gr8
	mov	gr18, gr15
	bra	__context_end
	.size	__context_start, .-__context_start
