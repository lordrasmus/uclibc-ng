/* Context functions, the part in assembly.
   Copyright (C) 2009-2023 Free Software Foundation, Inc.

   This file is part of the GNU C Library.

   The GNU C Library is free software; you can redistribute it and/or
   modify it under the terms of the GNU Lesser General Public License as
   published by the Free Software Foundation; either version 2.1 of the
   License, or (at your option) any later version.

   The GNU C Library is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
   Lesser General Public License for more details.

   You should have received a copy of the GNU Lesser General Public
   License along with the GNU C Library; if not, see
   <http://www.gnu.org/licenses/>.  */

#include <sysdep.h>
#include "ucontext_i.h"

/* Sizes of an X and a V register in bytes.  */
#define SZREG	8
#define SZVREG	16

	.hidden	__getcontext
	.hidden	__context_switch
	.hidden	__context_load
	.hidden	__context_start
	.hidden	__context_end

	.text
/* int getcontext (ucontext_t *oucp) is swapcontext without a ucp.  */
ENTRY (__getcontext)
	mov	x1, #0
/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */
	.weak	swapcontext
	.type	swapcontext, @function
swapcontext:
	str	xzr,      [x0, oX0 +  0 * SZREG]
	stp	x18, x19, [x0, oX0 + 18 * SZREG]
	stp	x20, x21, [x0, oX0 + 20 * SZREG]
	stp	x22, x23, [x0, oX0 + 22 * SZREG]
	stp	x24, x25, [x0, oX0 + 24 * SZREG]
	stp	x26, x27, [x0, oX0 + 26 * SZREG]
	stp	x28, x29, [x0, oX0 + 28 * SZREG]
	str	x30,      [x0, oX0 + 30 * SZREG]
	str	x30,      [x0, oPC]
	mov	x2, sp
	str	x2,       [x0, oSP]
	str	xzr,      [x0, oPSTATE]

	add	x2, x0, #oEXTENSION
	mov	w3, #(FPSIMD_MAGIC & 0xffff)
	movk	w3, #(FPSIMD_MAGIC >> 16), lsl #16
	str	w3, [x2, #oHEAD + oMAGIC]
	mov	w3, #FPSIMD_CONTEXT_SIZE
	str	w3, [x2, #oHEAD + oSIZE]

	add	x3, x2, #oV0 + 8 * SZVREG
	stp	 q8,  q9, [x3], #2 * SZVREG
	stp	q10, q11, [x3], #2 * SZVREG
	stp	q12, q13, [x3], #2 * SZVREG
	stp	q14, q15, [x3], #2 * SZVREG

	mrs	x4, fpsr
	str	w4, [x2, #oFPSR]
	mrs	x4, fpcr
	str	w4, [x2, #oFPCR]

	add	x2, x2, #FPSIMD_CONTEXT_SIZE
	str	wzr, [x2, #oHEAD + oMAGIC]
	str	wzr, [x2, #oHEAD + oSIZE]
	b	__context_switch
END (__getcontext)
weak_alias (__getcontext, getcontext)

/* void __context_load (const ucontext_t *ucp) */
ENTRY (__context_load)
	ldp	x18, x19, [x0, oX0 + 18 * SZREG]
	ldp	x20, x21, [x0, oX0 + 20 * SZREG]
	ldp	x22, x23, [x0, oX0 + 22 * SZREG]
	ldp	x24, x25, [x0, oX0 + 24 * SZREG]
	ldp	x26, x27, [x0, oX0 + 26 * SZREG]
	ldp	x28, x29, [x0, oX0 + 28 * SZREG]
	ldr	x30,      [x0, oX0 + 30 * SZREG]
	ldr	x2,       [x0, oSP]
	mov	sp, x2

	/* getcontext puts the floating point record first.  */
	add	x2, x0, #oEXTENSION
	mov	w3, #(FPSIMD_MAGIC & 0xffff)
	movk	w3, #(FPSIMD_MAGIC >> 16), lsl #16
	ldr	w1, [x2, #oHEAD + oMAGIC]
	cmp	w1, w3
	b.ne	1f

	add	x3, x2, #oV0 + 8 * SZVREG
	ldp	 q8,  q9, [x3], #2 * SZVREG
	ldp	q10, q11, [x3], #2 * SZVREG
	ldp	q12, q13, [x3], #2 * SZVREG
	ldp	q14, q15, [x3], #2 * SZVREG

	ldr	w4, [x2, #oFPSR]
	msr	fpsr, x4
	ldr	w4, [x2, #oFPCR]
	msr	fpcr, x4
1:
	ldr	x16, [x0, oPC]
	ldp	x2, x3, [x0, oX0 + 2 * SZREG]
	ldp	x4, x5, [x0, oX0 + 4 * SZREG]
	ldp	x6, x7, [x0, oX0 + 6 * SZREG]
	ldp	x0, x1, [x0, oX0 + 0 * SZREG]
	br	x16
END (__context_load)

/* Where a context from makecontext starts: the function is in x20, uc_link in
   x19, and the arguments, x29, x30 and sp are set up.  */
ENTRY (__context_start)
	cfi_undefined (x30)
	blr	x20
	mov	x0, x19
	b	__context_end
END (__context_start)
