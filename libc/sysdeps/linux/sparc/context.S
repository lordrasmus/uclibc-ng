/* Context functions, the part in assembly.
   Copyright (C) 2008-2016 Free Software Foundation, Inc.
   This file is part of the GNU C Library.
   Contributed by David S. Miller <davem@davemloft.net>, 2008.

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
#include "ucontext_i.h"

#define ST_FLUSH_WINDOWS 3

	.hidden	__getcontext
	.hidden	__context_switch
	.hidden	__context_load
	.hidden	__context_start
	.hidden	__context_end

	.text
/* int getcontext (ucontext_t *oucp) is swapcontext without a ucp.  */
ENTRY(__getcontext)
	clr	%o1
/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */
	.weak	swapcontext
	.type	swapcontext, #function
swapcontext:
	st	%g0, [%o0 + UC_MCONTEXT + MC_GREGS + GREG_PSR]

	/* In reality, we only use the GREG_PC value when setting
	   or swapping contexts.  But we fill in NPC for completeness.  */
	add	%o7, 8, %o2
	st	%o2, [%o0 + UC_MCONTEXT + MC_GREGS + GREG_PC]
	add	%o2, 4, %o2
	st	%o2, [%o0 + UC_MCONTEXT + MC_GREGS + GREG_NPC]

	rd	%y, %o2
	st	%o2, [%o0 + UC_MCONTEXT + MC_GREGS + GREG_Y]

	st	%g1, [%o0 + UC_MCONTEXT + MC_GREGS + GREG_G1]
	st	%g2, [%o0 + UC_MCONTEXT + MC_GREGS + GREG_G2]
	st	%g3, [%o0 + UC_MCONTEXT + MC_GREGS + GREG_G3]
	st	%g4, [%o0 + UC_MCONTEXT + MC_GREGS + GREG_G4]
	st	%g5, [%o0 + UC_MCONTEXT + MC_GREGS + GREG_G5]
	st	%g6, [%o0 + UC_MCONTEXT + MC_GREGS + GREG_G6]
	st	%g7, [%o0 + UC_MCONTEXT + MC_GREGS + GREG_G7]

	/* Zero, success, return value.  */
	st	%g0, [%o0 + UC_MCONTEXT + MC_GREGS + GREG_O0]
	st	%o6, [%o0 + UC_MCONTEXT + MC_GREGS + GREG_O6]
	st	%o7, [%o0 + UC_MCONTEXT + MC_GREGS + GREG_O7]

	st	%g0, [%o0 + UC_MCONTEXT + MC_GWINS]

	/* Do not save the FPU registers, they are volatile across calls.  */
	stb	%g0, [%o0 + UC_MCONTEXT + MC_FPREGS + FPU_EN]
#ifndef _SOFT_FLOAT
	/* The rounding mode.  */
	st	%fsr, [%o0 + UC_MCONTEXT + MC_FPREGS + FPU_FSR]
#endif

	st	%g0, [%o0 + UC_MCONTEXT + MC_XRS + XRS_ID]
	st	%g0, [%o0 + UC_MCONTEXT + MC_XRS + XRS_PTR]
	mov	%o7, %g1
	call	__context_switch
	 mov	%g1, %o7
END(__getcontext)
weak_alias (__getcontext, getcontext)

/* void __context_load (const ucontext_t *ucp) */
ENTRY(__context_load)
	save	%sp, -96, %sp

	/* This is a bit on the expensive side, and we could optimize
	   the unwind similar to how the 32-bit sparc longjmp code
	   does if performance of this routine really matters.  */
	ta	ST_FLUSH_WINDOWS

#ifndef _SOFT_FLOAT
	ld	[%i0 + UC_MCONTEXT + MC_FPREGS + FPU_FSR], %fsr
#endif
	ldub	[%i0 + UC_MCONTEXT + MC_FPREGS + FPU_EN], %g1
	cmp	%g1, 0
	be	1f
	 nop
	ldd	[%i0 + UC_MCONTEXT + MC_FPREGS + FPU_D0], %f0
	ldd	[%i0 + UC_MCONTEXT + MC_FPREGS + FPU_D2], %f2
	ldd	[%i0 + UC_MCONTEXT + MC_FPREGS + FPU_D4], %f4
	ldd	[%i0 + UC_MCONTEXT + MC_FPREGS + FPU_D6], %f6
	ldd	[%i0 + UC_MCONTEXT + MC_FPREGS + FPU_D8], %f8
	ldd	[%i0 + UC_MCONTEXT + MC_FPREGS + FPU_D10], %f10
	ldd	[%i0 + UC_MCONTEXT + MC_FPREGS + FPU_D12], %f12
	ldd	[%i0 + UC_MCONTEXT + MC_FPREGS + FPU_D14], %f14
	ldd	[%i0 + UC_MCONTEXT + MC_FPREGS + FPU_D16], %f16
	ldd	[%i0 + UC_MCONTEXT + MC_FPREGS + FPU_D18], %f18
	ldd	[%i0 + UC_MCONTEXT + MC_FPREGS + FPU_D20], %f20
	ldd	[%i0 + UC_MCONTEXT + MC_FPREGS + FPU_D22], %f22
	ldd	[%i0 + UC_MCONTEXT + MC_FPREGS + FPU_D24], %f24
	ldd	[%i0 + UC_MCONTEXT + MC_FPREGS + FPU_D26], %f26
	ldd	[%i0 + UC_MCONTEXT + MC_FPREGS + FPU_D28], %f28
	ldd	[%i0 + UC_MCONTEXT + MC_FPREGS + FPU_D30], %f30
1:
	ld	[%i0 + UC_MCONTEXT + MC_GREGS + GREG_Y], %g1
	wr	%g1, 0x0, %y

	/* We specifically do not restore %g1 since we need it here as
	   a temporary, and not %g6 and %g7, which belong to the system and
	   the thread.  */
	ld	[%i0 + UC_MCONTEXT + MC_GREGS + GREG_G2], %g2
	ld	[%i0 + UC_MCONTEXT + MC_GREGS + GREG_G3], %g3
	ld	[%i0 + UC_MCONTEXT + MC_GREGS + GREG_G4], %g4
	ld	[%i0 + UC_MCONTEXT + MC_GREGS + GREG_G5], %g5
	ld	[%i0 + UC_MCONTEXT + MC_GREGS + GREG_O1], %i1
	ld	[%i0 + UC_MCONTEXT + MC_GREGS + GREG_O2], %i2
	ld	[%i0 + UC_MCONTEXT + MC_GREGS + GREG_O3], %i3
	ld	[%i0 + UC_MCONTEXT + MC_GREGS + GREG_O4], %i4
	ld	[%i0 + UC_MCONTEXT + MC_GREGS + GREG_O5], %i5
	ld	[%i0 + UC_MCONTEXT + MC_GREGS + GREG_O6], %i6
	restore
	ld	[%o0 + UC_MCONTEXT + MC_GREGS + GREG_O7], %o7
	ld	[%o0 + UC_MCONTEXT + MC_GREGS + GREG_PC], %g1
	jmpl	%g1, %g0
	 ld	[%o0 + UC_MCONTEXT + MC_GREGS + GREG_O0], %o0
END(__context_load)

/* Where the function of a context from makecontext returns to; uc_link
   is on the stack.  The nop and the missing unwind information end a backtrace: it
   looks for the return address - 1.  */
	nop
ENTRY_NOCFI(__context_start)
	call	__context_end
	 ld	[%sp + 64], %o0
	unimp
END_NOCFI(__context_start)
