/* Context functions, the part in assembly.  MicroBlaze version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include <features.h>
#include <sysdep.h>
#include "ucontext_i.h"

#define REG(n) (UCONTEXT_REGS + 4 * (n))

	.hidden	__getcontext
	.hidden	__context_switch
	.hidden	__context_load
	.hidden	__context_start
	.hidden	__context_end

/* int getcontext (ucontext_t *oucp) is swapcontext without a ucp.  */
ENTRY (__getcontext)
	addk	r6, r0, r0
/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */
	.weak	swapcontext
	.type	swapcontext, @function
swapcontext:
	swi	r1, r5, REG (1)
	swi	r2, r5, REG (2)
	swi	r13, r5, REG (13)
	.irp	n, 19,20,21,22,23,24,25,26,27,28,29,30,31
	swi	r\n, r5, REG (\n)
	.endr
	addik	r3, r15, 8
	swi	r3, r5, UCONTEXT_PC
	bri	__context_switch
END (__getcontext)
weak_alias (__getcontext, getcontext)

/* void __context_load (const ucontext_t *ucp) */
ENTRY (__context_load)
	lwi	r1, r5, REG (1)
	lwi	r2, r5, REG (2)
	lwi	r13, r5, REG (13)
	.irp	n, 19,20,22,23,24,25,26,27,28,29,30,31
	lwi	r\n, r5, REG (\n)
	.endr
#ifndef __UCLIBC_HAS_THREADS_NATIVE__
	/* Otherwise this is the thread pointer.  */
	lwi	r21, r5, REG (21)
#endif
	lwi	r12, r5, UCONTEXT_PC
	lwi	r10, r5, REG (10)
	lwi	r9, r5, REG (9)
	lwi	r8, r5, REG (8)
	lwi	r7, r5, REG (7)
	lwi	r6, r5, REG (6)
	lwi	r5, r5, REG (5)
	brad	r12
	addk	r3, r0, r0
END (__context_load)

/* The function is in r22, uc_link in r23.  */
ENTRY (__context_start)
	cfi_undefined (15)
	brald	r15, r22
	nop
	addk	r5, r23, r0
	brid	__context_end
	nop
END (__context_start)
