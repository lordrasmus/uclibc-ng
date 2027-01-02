/* Context functions, the part in assembly.
   Copyright (C) 2012 Free Software Foundation, Inc.
   This file is part of the GNU C Library.

   The GNU C Library is free software; you can redistribute it and/or
   modify it under the terms of the GNU Lesser General Public
   License as published by the Free Software Foundation; either
   version 2.1 of the License, or (at your option) any later version.

   The GNU C Library is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
   Lesser General Public License for more details.

   You should have received a copy of the GNU Lesser General Public
   License along with the GNU C Library; if not, see
   <http://www.gnu.org/licenses/>.  */

#include <sysdep.h>
#include <bits/arm_bx.h>
#include "ucontext_i.h"

	.syntax unified

	.hidden	__getcontext
	.hidden	__context_switch
	.hidden	__context_load
	.hidden	__context_start
	.hidden	__context_end

	.text
/* int getcontext (ucontext_t *oucp) is swapcontext without a ucp.  */
ENTRY (__getcontext)
	mov	r1, #0
/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */
	.weak	swapcontext
	.type	swapcontext, %function
swapcontext:
	/* No need to save r0-r3, d0-d7, or d16-d31.  */
	add	r3, r0, #MCONTEXT_ARM_R4
	stmia	r3, {r4-r11}

	/* Save R13 separately as Thumb can't STM it.  */
	str	r13, [r0, #MCONTEXT_ARM_SP]
	str	r14, [r0, #MCONTEXT_ARM_LR]
	/* Return to LR */
	str	r14, [r0, #MCONTEXT_ARM_PC]
	/* Return zero */
	mov	r2, #0
	str	r2, [r0, #MCONTEXT_ARM_R0]

	add	r3, r0, #UCONTEXT_REGSPACE
#if defined __UCLIBC_HAS_FLOATS__ && ! defined __UCLIBC_HAS_SOFT_FLOAT__
# ifdef __VFP_FP__
	/* Store the VFP registers.  */
	/* Following instruction is fstmiax r3!, {d8-d15}.  */
	stc	p11, cr8, [r3], #64
	/* Store the floating-point status register.  */
	/* Following instruction is fmrx r2, fpscr.  */
	mrc	p10, 7, r2, cr1, cr0, 0
	str	r2, [r3], #4
# endif
#endif
#ifdef __IWMMXT__
	/* Save the call-preserved iWMMXt registers.  */
	/* Following instructions are wstrd wr10, [r3], #8 (etc.)  */
	stcl	p1, cr10, [r3], #8
	stcl	p1, cr11, [r3], #8
	stcl	p1, cr12, [r3], #8
	stcl	p1, cr13, [r3], #8
	stcl	p1, cr14, [r3], #8
	stcl	p1, cr15, [r3], #8
#endif
	b	__context_switch
END (__getcontext)
weak_alias (__getcontext, getcontext)

/* void __context_load (const ucontext_t *ucp) */
ENTRY (__context_load)
	add	r1, r0, #UCONTEXT_REGSPACE
#if defined __UCLIBC_HAS_FLOATS__ && ! defined __UCLIBC_HAS_SOFT_FLOAT__
# ifdef __VFP_FP__
	/* Following instruction is vldmia r1!, {d8-d15}.  */
	ldc	p11, cr8, [r1], #64
	/* Restore the floating-point status register.  */
	ldr	r2, [r1], #4
	/* Following instruction is fmxr fpscr, r2.  */
	mcr	p10, 7, r2, cr1, cr0, 0
# endif
#endif
#ifdef __IWMMXT__
	/* Restore the call-preserved iWMMXt registers.  */
	/* Following instructions are wldrd wr10, [r1], #8 (etc.)  */
	ldcl	p1, cr10, [r1], #8
	ldcl	p1, cr11, [r1], #8
	ldcl	p1, cr12, [r1], #8
	ldcl	p1, cr13, [r1], #8
	ldcl	p1, cr14, [r1], #8
	ldcl	p1, cr15, [r1], #8
#endif

	/* Loading r0-r3 makes makecontext easier.  */
	add	r14, r0, #MCONTEXT_ARM_R0
	ldmia	r14, {r0-r11}
	ldr	r13, [r14, #(MCONTEXT_ARM_SP - MCONTEXT_ARM_R0)]
	add	r14, r14, #(MCONTEXT_ARM_LR - MCONTEXT_ARM_R0)
#if defined __ARM_ARCH_4T__ || defined __thumb2__
	/* On ARMv4T loading pc does not change to Thumb, and Thumb cannot load
	   lr and pc at once.  */
	ldr	r12, [r14, #(MCONTEXT_ARM_PC - MCONTEXT_ARM_LR)]
	ldr	r14, [r14]
	BX (r12)
#else
	ldmia	r14, {r14, pc}
#endif
END (__context_load)

/* Where a context from makecontext starts: the function is in r4, uc_link in
   r5, and the arguments and sp are set up.  With FDPIC r9 is our GOT.  */
ENTRY (__context_start)
	.fnstart
	.cantunwind
#ifdef __FDPIC__
	mov	r6, r9
	ldr	r9, [r4, #4]
	ldr	r4, [r4]
#endif
#if defined __ARM_ARCH_4__ || defined __ARM_ARCH_4T__
	mov	lr, pc
	BX (r4)
#else
	blx	r4
#endif
#ifdef __FDPIC__
	mov	r9, r6
#endif
	mov	r0, r5
	b	__context_end
	.fnend
END (__context_start)
