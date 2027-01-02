/* Context functions, the part in assembly.  Tile version.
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
#include <arch/abi.h>
#include "ucontext_i.h"

/* 54 is sp, 55 lr and 56 the PC.  */
#define REG(num)	(MCONTEXT_GREGS + (num) * REGSIZE)

	.hidden	__getcontext
	.hidden	__context_switch
	.hidden	__context_load
	.hidden	__context_start
	.hidden	__context_end

	.text
/* int getcontext (ucontext_t *oucp) is swapcontext without a ucp.  */
ENTRY (__getcontext)
	movei	r1, 0
/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */
	.weak	swapcontext
	.type	swapcontext, @function
swapcontext:
	ADDLI_PTR r10, r0, REG (0)
	st	r10, zero
	ADDLI_PTR r10, r0, REG (30)
	.irp	num, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, \
		44, 45, 46, 47, 48, 49, 50, 51, 52
	st	r10, r\num
	ADDI_PTR r10, r10, REGSIZE
	.endr
	ADDLI_PTR r10, r0, REG (54)
	st	r10, sp
	ADDI_PTR r10, r10, REGSIZE
	st	r10, lr
	ADDI_PTR r10, r10, REGSIZE
	st	r10, lr
	j	__context_switch
END (__getcontext)
weak_alias (__getcontext, getcontext)

/* void __context_load (const ucontext_t *ucp) */
ENTRY (__context_load)
	move	r11, r0
	ADDLI_PTR r10, r11, REG (30)
	.irp	num, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, \
		44, 45, 46, 47, 48, 49, 50, 51, 52
	ld	r\num, r10
	ADDI_PTR r10, r10, REGSIZE
	.endr
	ADDLI_PTR r10, r11, REG (54)
	ld	sp, r10
	ADDI_PTR r10, r10, REGSIZE
	ld	lr, r10
	ADDI_PTR r10, r10, REGSIZE
	ld	r12, r10
	ADDLI_PTR r10, r11, REG (0)
	.irp	num, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9
	ld	r\num, r10
	ADDI_PTR r10, r10, REGSIZE
	.endr
	jr	r12
END (__context_load)

/* Where a context from makecontext starts: the function is in r31, uc_link in
   r30, and the arguments and sp are set up.  */
ENTRY (__context_start)
	cfi_undefined (lr)
	jalr	r31
	move	r0, r30
	j	__context_end
END (__context_start)
