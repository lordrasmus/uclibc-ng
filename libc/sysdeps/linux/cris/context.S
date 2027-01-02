/* Context functions, the part in assembly.  CRIS version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include <features.h>
#include "sysdep.h"
#include "ucontext_i.h"

	.syntax no_register_prefix

	.hidden	__getcontext
	.hidden	__context_switch
	.hidden	__context_load
	.hidden	__context_start
	.hidden	__context_end

/* v32 has no address with an offset, so add it by hand.  */

/* int getcontext (ucontext_t *oucp) is swapcontext without a ucp.  */
ENTRY (__getcontext)
	clear.d	r11
/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */
	.weak	swapcontext
	.type	swapcontext, @function
swapcontext:
	move.d	r10,r9
	add.d	UCONTEXT_R0_R8,r9
	movem	r8,[r9]
	move.d	r10,r9
	add.d	UCONTEXT_USP,r9
	move.d	sp,[r9]
	move.d	r10,r9
	add.d	UCONTEXT_PC,r9
	move	srp,[r9]
	/* The value to return.  */
	move.d	r10,r9
	add.d	UCONTEXT_R10,r9
	clear.d	[r9]
	PLTJUMP (__context_switch)
END (__getcontext)
weak_alias (__getcontext, getcontext)

/* void __context_load (const ucontext_t *ucp) */
ENTRY (__context_load)
#if defined __UCLIBC_HAS_THREADS_NATIVE__ && !defined __arch_v32
	/* The thread pointer.  */
	move.d	r6,r12
#endif
	move.d	r10,r9
	add.d	UCONTEXT_R0_R8,r9
	movem	[r9],r8
#if defined __UCLIBC_HAS_THREADS_NATIVE__ && !defined __arch_v32
	move.d	r12,r6
#endif
	move.d	r10,r9
	add.d	UCONTEXT_USP,r9
	move.d	[r9],sp
	move.d	r10,r9
	add.d	UCONTEXT_PC,r9
	move	[r9],srp
	add.d	UCONTEXT_R10_R13,r10
	move.d	r10,r9
#ifdef __arch_v32
	move.d	[r9+],r10
	move.d	[r9+],r11
	move.d	[r9+],r12
	move.d	[r9+],r13
#else
	move.d	[r9+],r13
	move.d	[r9+],r12
	move.d	[r9+],r11
	move.d	[r9+],r10
#endif
	Ret
	nop
END (__context_load)

/* The function is in r0, uc_link in r1.  */
ENTRY (__context_start)
	jsr	r0
	nop
	move.d	r1,r10
	PLTJUMP (__context_end)
END (__context_start)
