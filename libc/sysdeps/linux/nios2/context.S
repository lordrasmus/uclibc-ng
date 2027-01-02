/* Context functions, the part in assembly.  Nios II version.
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

#define MCONTEXT_VERSION	2
#define REG(num)		(MCONTEXT + (num) * 4)

/* Jump to a hidden function of this library.  */
	.macro	tail_jump target
	nextpc	r8
99:	movhi	r9, %hiadj (\target - 99b)
	addi	r9, r9, %lo (\target - 99b)
	add	r8, r8, r9
	jmp	r8
	.endm

	.hidden	__getcontext
	.hidden	__context_switch
	.hidden	__context_load
	.hidden	__context_start
	.hidden	__context_end

	.text
/* int getcontext (ucontext_t *oucp) is swapcontext without a ucp.  */
ENTRY (__getcontext)
	cfi_startproc
	mov	r5, zero
/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */
	.weak	swapcontext
	.type	swapcontext, @function
swapcontext:
	movi	r2, MCONTEXT_VERSION
	stw	r2, MCONTEXT(r4)
	stw	zero, REG (2)(r4)
	stw	r16, REG (16)(r4)
	stw	r17, REG (17)(r4)
	stw	r18, REG (18)(r4)
	stw	r19, REG (19)(r4)
	stw	r20, REG (20)(r4)
	stw	r21, REG (21)(r4)
	stw	r22, REG (22)(r4)
	stw	ra, REG (24)(r4)
	stw	fp, REG (25)(r4)
	stw	gp, REG (26)(r4)
	stw	ra, REG (28)(r4)
	stw	sp, REG (29)(r4)
	tail_jump __context_switch
	cfi_endproc
END (__getcontext)
weak_alias (__getcontext, getcontext)

/* void __context_load (const ucontext_t *ucp) */
ENTRY (__context_load)
	cfi_startproc
	mov	r3, r4
	ldw	r4, REG (4)(r3)
	ldw	r5, REG (5)(r3)
	ldw	r6, REG (6)(r3)
	ldw	r7, REG (7)(r3)
	ldw	r16, REG (16)(r3)
	ldw	r17, REG (17)(r3)
	ldw	r18, REG (18)(r3)
	ldw	r19, REG (19)(r3)
	ldw	r20, REG (20)(r3)
	ldw	r21, REG (21)(r3)
	ldw	r22, REG (22)(r3)
	ldw	ra, REG (24)(r3)
	ldw	fp, REG (25)(r3)
	ldw	gp, REG (26)(r3)
	ldw	sp, REG (29)(r3)
	ldw	r2, REG (2)(r3)
	ldw	r3, REG (28)(r3)
	jmp	r3
	cfi_endproc
END (__context_load)

/* Where a context from makecontext starts: the function is in r17, uc_link in
   r16, and the arguments and sp are set up.  */
ENTRY (__context_start)
	cfi_startproc
	cfi_undefined (ra)
	callr	r17
	mov	r4, r16
	tail_jump __context_end
	cfi_endproc
END (__context_start)
