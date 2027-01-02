/* Context functions, the part in assembly.  OpenRISC version.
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

#define GPR(num)	(UCONTEXT_GPRS + (num) * 4)

	.hidden	__getcontext
	.hidden	__context_switch
	.hidden	__context_load
	.hidden	__context_start
	.hidden	__context_end

	.text
/* int getcontext (ucontext_t *oucp) is swapcontext without a ucp.  */
ENTRY (__getcontext)
	l.ori	r4, r0, 0
/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */
	.weak	swapcontext
	.type	swapcontext, @function
swapcontext:
	l.sw	GPR (1)(r3), r1
	l.sw	GPR (2)(r3), r2
	l.sw	GPR (9)(r3), r9
	l.sw	GPR (11)(r3), r9
	l.sw	GPR (14)(r3), r14
	l.sw	GPR (16)(r3), r16
	l.sw	GPR (18)(r3), r18
	l.sw	GPR (20)(r3), r20
	l.sw	GPR (22)(r3), r22
	l.sw	GPR (24)(r3), r24
	l.sw	GPR (26)(r3), r26
	l.sw	GPR (28)(r3), r28
	l.sw	GPR (30)(r3), r30
#ifdef __or1k_hard_float__
	l.mfspr	r6, r0, 20
	l.sw	UCONTEXT_FPCSR(r3), r6
#else
	l.sw	UCONTEXT_FPCSR(r3), r0
#endif
	l.j	__context_switch
	 l.nop
END (__getcontext)
weak_alias (__getcontext, getcontext)

/* void __context_load (const ucontext_t *ucp) */
ENTRY (__context_load)
	l.ori	r30, r3, 0
#ifdef __or1k_hard_float__
	l.lwz	r28, UCONTEXT_FPCSR(r30)
	l.mtspr	r0, r28, 20
#endif
	l.lwz	r1,  GPR (1)(r30)
	l.lwz	r2,  GPR (2)(r30)
	l.lwz	r3,  GPR (3)(r30)
	l.lwz	r4,  GPR (4)(r30)
	l.lwz	r5,  GPR (5)(r30)
	l.lwz	r6,  GPR (6)(r30)
	l.lwz	r7,  GPR (7)(r30)
	l.lwz	r8,  GPR (8)(r30)
	l.lwz	r9,  GPR (9)(r30)
	l.lwz	r11, GPR (11)(r30)
	l.lwz	r14, GPR (14)(r30)
	l.lwz	r16, GPR (16)(r30)
	l.lwz	r18, GPR (18)(r30)
	l.lwz	r20, GPR (20)(r30)
	l.lwz	r22, GPR (22)(r30)
	l.lwz	r24, GPR (24)(r30)
	l.lwz	r26, GPR (26)(r30)
	l.lwz	r28, GPR (28)(r30)
	l.lwz	r30, GPR (30)(r30)
	l.jr	r11
	 l.ori	r11, r0, 0
END (__context_load)

/* Where a context from makecontext starts: the function is in r16, uc_link in
   r14, and the arguments and r1 are set up.  */
ENTRY (__context_start)
	cfi_undefined (9)
	l.jalr	r16
	 l.nop
	l.j	__context_end
	 l.ori	r3, r14, 0
END (__context_start)
