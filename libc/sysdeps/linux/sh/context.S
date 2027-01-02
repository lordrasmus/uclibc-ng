/* Context functions, the part in assembly.  SuperH version.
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

#include <features.h>
#include <sysdep.h>
#include "ucontext_i.h"

#if defined __SH_FPU_ANY__ && !defined __SH4__
# error "ucontext_t has no room for the floating point registers"
#endif

/* Offsets go through r0 in units of four bytes: an immediate is a signed
   byte.  */
	.macro	ld_offset offset
	.if	(\offset) / 4 > 127
	.error	"offset too large"
	.endif
	mov	#((\offset) / 4), r0
	shll2	r0
	.endm

	.hidden	__getcontext
	.hidden	__context_switch
	.hidden	__context_load
	.hidden	__context_start
	.hidden	__context_end

	.text
/* int getcontext (ucontext_t *oucp) is swapcontext without a ucp.  */
ENTRY (__getcontext)
	mov	#0, r5
/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */
	.weak	swapcontext
	.type	swapcontext, @function
swapcontext:
	ld_offset MCONTEXT_R0 + 64
	add	r4, r0
	mov.l	r15, @-r0
	mov.l	r14, @-r0
	mov.l	r13, @-r0
	mov.l	r12, @-r0
	mov.l	r11, @-r0
	mov.l	r10, @-r0
	mov.l	r9, @-r0
	mov.l	r8, @-r0
	mov	#0, r1
	mov.l	r1, @(MCONTEXT_R0, r4)
	sts	pr, r1
	ld_offset MCONTEXT_PC
	mov.l	r1, @(r0, r4)
	add	#4, r0
	mov.l	r1, @(r0, r4)
#ifdef __SH_FPU_ANY__
	sts	fpscr, r1
	ld_offset MCONTEXT_FPSCR
	mov.l	r1, @(r0, r4)
	ld_offset MCONTEXT_FR0 + 48
	add	r4, r0
	add	#16, r0
	fmov.s	fr15, @-r0
	fmov.s	fr14, @-r0
	fmov.s	fr13, @-r0
	fmov.s	fr12, @-r0
#endif
	mov.l	.Lswitch, r1
	braf	r1
	 nop
2:
	.align	2
.Lswitch:
	.long	__context_switch - 2b
END (__getcontext)
weak_alias (__getcontext, getcontext)

/* void __context_load (const ucontext_t *ucp) */
ENTRY (__context_load)
	mov	r4, r1
#ifdef __SH_FPU_ANY__
	ld_offset MCONTEXT_FR0 + 48
	add	r1, r0
	fmov.s	@r0+, fr12
	fmov.s	@r0+, fr13
	fmov.s	@r0+, fr14
	fmov.s	@r0+, fr15
	ld_offset MCONTEXT_FPSCR
	mov.l	@(r0, r1), r2
	lds	r2, fpscr
#endif
	ld_offset MCONTEXT_PC
	mov.l	@(r0, r1), r2
	add	#4, r0
	mov.l	@(r0, r1), r3
	lds	r3, pr
	ld_offset MCONTEXT_R0 + 32
	add	r1, r0
	mov.l	@r0+, r8
	mov.l	@r0+, r9
	mov.l	@r0+, r10
	mov.l	@r0+, r11
	mov.l	@r0+, r12
	mov.l	@r0+, r13
	mov.l	@r0+, r14
	mov.l	@r0+, r15
	mov.l	@(MCONTEXT_R0 + 16, r1), r4
	mov.l	@(MCONTEXT_R0 + 20, r1), r5
	mov.l	@(MCONTEXT_R0 + 24, r1), r6
	mov.l	@(MCONTEXT_R0 + 28, r1), r7
	jmp	@r2
	 mov.l	@(MCONTEXT_R0, r1), r0
END (__context_load)

/* Where a context from makecontext starts: the function is in r8, uc_link in
   r9, and the arguments and r15 are set up.  With FDPIC r10 is our GOT.  */
ENTRY (__context_start)
	cfi_undefined (17)
#ifdef __SH_FDPIC__
	mov.l	@(4, r8), r12
	mov.l	@r8, r8
#endif
	jsr	@r8
	 nop
#ifdef __SH_FDPIC__
	mov	r10, r12
#endif
	mov.l	.Lend, r1
	braf	r1
	 mov	r9, r4
2:
	.align	2
.Lend:
	.long	__context_end - 2b
END (__context_start)
