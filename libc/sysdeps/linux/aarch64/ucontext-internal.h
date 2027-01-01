/* Saving and restoring the call-saved registers in a ucontext_t.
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

/* Save the registers a function call preserves to the ucontext_t at x0.
   The context returns to the caller with the value 0.  The floating point
   registers go into a record like the kernel's, closed by an empty one.
   Clobbers x2 to x4.  */
	.macro	save_context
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
	.endm
