/* Context functions, the part in assembly.  ARC version.
   Copyright (C) 2022-2026 Free Software Foundation, Inc.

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
   License along with the GNU C Library.  If not, see
   <https://www.gnu.org/licenses/>.  */

#include <sysdep.h>
#include "ucontext_i.h"

/* The registers are stored in descending order.  */
#define REG_R0(num)	(MCONTEXT_R0 - (num) * 4)
#define REG_R13(num)	(MCONTEXT_R13 - ((num) - 13) * 4)

	.hidden	__getcontext
	.hidden	__context_switch
	.hidden	__context_load
	.hidden	__context_start
	.hidden	__context_end

	.text
/* int getcontext (ucontext_t *oucp) is swapcontext without a ucp.  */
ENTRY(__getcontext)
	cfi_startproc
	mov	r1, 0
/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */
	.weak	swapcontext
	.type	swapcontext, @function
swapcontext:
	st	r13, [r0, REG_R13 (13)]
	st	r14, [r0, REG_R13 (14)]
	st	r15, [r0, REG_R13 (15)]
	st	r16, [r0, REG_R13 (16)]
	st	r17, [r0, REG_R13 (17)]
	st	r18, [r0, REG_R13 (18)]
	st	r19, [r0, REG_R13 (19)]
	st	r20, [r0, REG_R13 (20)]
	st	r21, [r0, REG_R13 (21)]
	st	r22, [r0, REG_R13 (22)]
	st	r23, [r0, REG_R13 (23)]
	st	r24, [r0, REG_R13 (24)]
	st	blink, [r0, MCONTEXT_BLINK]
	st	fp, [r0, MCONTEXT_FP]
	st	gp, [r0, MCONTEXT_GP]
	st	sp, [r0, MCONTEXT_SP]
	mov	r9, 0
	st	r9, [r0, REG_R0 (0)]
#if defined __ARC_FPU_SP__ || defined __ARC_FPU_DP__
	lr	r9, [0x300]
	st	r9, [r0, MCONTEXT_FPU_CTRL]
	lr	r9, [0x301]
	st	r9, [r0, MCONTEXT_FPU_STATUS]
#endif
	b	__context_switch
	cfi_endproc
END(__getcontext)
weak_alias(__getcontext, getcontext)

/* void __context_load (const ucontext_t *ucp) */
ENTRY(__context_load)
	cfi_startproc
	mov	r9, r0
#if defined __ARC_FPU_SP__ || defined __ARC_FPU_DP__
	ld	r0, [r9, MCONTEXT_FPU_CTRL]
	sr	r0, [0x300]
	/* Bit 31 allows writing the exception flags.  */
	ld	r0, [r9, MCONTEXT_FPU_STATUS]
	bset	r0, r0, 31
	sr	r0, [0x301]
#endif
	ld	r0, [r9, REG_R0 (0)]
	ld	r1, [r9, REG_R0 (1)]
	ld	r2, [r9, REG_R0 (2)]
	ld	r3, [r9, REG_R0 (3)]
	ld	r4, [r9, REG_R0 (4)]
	ld	r5, [r9, REG_R0 (5)]
	ld	r6, [r9, REG_R0 (6)]
	ld	r7, [r9, REG_R0 (7)]
	ld	r13, [r9, REG_R13 (13)]
	ld	r14, [r9, REG_R13 (14)]
	ld	r15, [r9, REG_R13 (15)]
	ld	r16, [r9, REG_R13 (16)]
	ld	r17, [r9, REG_R13 (17)]
	ld	r18, [r9, REG_R13 (18)]
	ld	r19, [r9, REG_R13 (19)]
	ld	r20, [r9, REG_R13 (20)]
	ld	r21, [r9, REG_R13 (21)]
	ld	r22, [r9, REG_R13 (22)]
	ld	r23, [r9, REG_R13 (23)]
	ld	r24, [r9, REG_R13 (24)]
	ld	blink, [r9, MCONTEXT_BLINK]
	ld	fp, [r9, MCONTEXT_FP]
	ld	gp, [r9, MCONTEXT_GP]
	ld	sp, [r9, MCONTEXT_SP]
	j	[blink]
	cfi_endproc
END(__context_load)

/* Where a context from makecontext starts: the function is in r14, uc_link in
   r15, and the arguments and sp are set up.  */
ENTRY(__context_start)
	cfi_startproc
	cfi_undefined (blink)
	jl	[r14]
	mov	r0, r15
	b	__context_end
	cfi_endproc
END(__context_start)
