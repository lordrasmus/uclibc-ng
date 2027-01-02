/* Context functions, the part in assembly.  C-SKY version.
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

	.hidden	__getcontext
	.hidden	__context_switch
	.hidden	__context_load
	.hidden	__context_start
	.hidden	__context_end

	.text
/* int getcontext (ucontext_t *oucp) is swapcontext without a ucp.  */
ENTRY (__getcontext)
	cfi_startproc
	movi	a1, 0
/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */
	.weak	swapcontext
	.type	swapcontext, @function
swapcontext:
	/* The registers a function call preserves, and the return value 0.
	   r31 is the thread pointer: it belongs to the thread, not to the
	   context.  */
	mov	t0, a0
	addi	t1, t0, MCONTEXT_R4
	stm	r4-r11, (t1)
	addi	t1, t0, MCONTEXT_R16
	stm	r16-r30, (t1)
	stw	sp, (t0, MCONTEXT_SP)
	stw	lr, (t0, MCONTEXT_LR)
	stw	lr, (t0, MCONTEXT_PC)
	movi	a0, 0
	stw	a0, (t0, MCONTEXT_A0)
#ifndef __csky_soft_float__
	/* All floating point registers are for the caller to save, but not
	   the rounding mode.  */
	mfcr	a0, cr<1, 2>
	lrw	t1, MCONTEXT_FCR
	addu	t1, t0
	stw	a0, (t1, 0)
#endif

	/* A branch may not reach that far.  */
	mov	a0, t0
	subi	sp, 8
	cfi_adjust_cfa_offset (8)
	stw	lr, (sp, 0)
	cfi_rel_offset (15, 0)
	bsr	__context_switch
	ldw	lr, (sp, 0)
	cfi_restore (15)
	addi	sp, 8
	cfi_adjust_cfa_offset (-8)
	rts
	cfi_endproc
END (__getcontext)
weak_alias (__getcontext, getcontext)

/* void __context_load (const ucontext_t *ucp) */
ENTRY (__context_load)
	cfi_startproc
	mov	t0, a0
#ifndef __csky_soft_float__
	lrw	t1, MCONTEXT_FCR
	addu	t1, t0
	ldw	a0, (t1, 0)
	mtcr	a0, cr<1, 2>
#endif
	addi	t1, t0, MCONTEXT_R16
	ldm	r16-r30, (t1)
	addi	t1, t0, MCONTEXT_A0
	ldm	r0-r11, (t1)
	ldw	sp, (t0, MCONTEXT_SP)
	ldw	lr, (t0, MCONTEXT_LR)
	ldw	t0, (t0, MCONTEXT_PC)
	jmp	t0
	cfi_endproc
END (__context_load)

/* Where a context from makecontext starts: the function is in r8, uc_link in
   r9, and the arguments and sp are set up.  */
ENTRY (__context_start)
	cfi_startproc
	cfi_undefined (15)
	jsr	r8
	mov	a0, r9
	bsr	__context_end
	cfi_endproc
END (__context_start)
