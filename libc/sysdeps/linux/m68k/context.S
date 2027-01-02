/* Context functions, the part in assembly.  m68k version.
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
#include "m68k_pic.S"
#include "ucontext_i.h"

	.hidden	__getcontext
	.hidden	__context_switch
	.hidden	__context_load
	.hidden	__context_start
	.hidden	__context_end

	.text
/* int getcontext (ucontext_t *oucp) is swapcontext without a ucp.  */
ENTRY (__getcontext)
	clr.l	%d1
	jra	1f
/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */
	.weak	swapcontext
	.type	swapcontext, @function
swapcontext:
	move.l	8(%sp), %d1
1:	move.l	4(%sp), %a0
	movem.l	%d2-%d7, MCONTEXT_D2(%a0)
	movem.l	%a2-%a6, MCONTEXT_A2(%a0)
	lea	4(%sp), %a1
	move.l	%a1, MCONTEXT_SP(%a0)
	move.l	(%sp), MCONTEXT_PC(%a0)
#if defined __mcffpu__ && defined __UCLIBC_HAS_FPU__
	fmove.l	%fpcr, MCONTEXT_FPCR(%a0)
	fmove.l	%fpsr, MCONTEXT_FPSR(%a0)
	fmovem.d %fp2-%fp7, MCONTEXT_FP2(%a0)
#elif defined __HAVE_68881__
	fmove.l	%fpcr, MCONTEXT_FPCR(%a0)
	fmove.l	%fpsr, MCONTEXT_FPSR(%a0)
	fmovem.x %fp2-%fp7, MCONTEXT_FP2(%a0)
#endif
	move.l	%d1, -(%sp)
	cfi_adjust_cfa_offset (4)
	move.l	%a0, -(%sp)
	cfi_adjust_cfa_offset (4)
	CALL	__context_switch,%a0
	addq.l	#8, %sp
	cfi_adjust_cfa_offset (-8)
	rts
END (__getcontext)
weak_alias (__getcontext, getcontext)

/* void __context_load (const ucontext_t *ucp) */
ENTRY (__context_load)
	move.l	4(%sp), %a0
#if defined __mcffpu__ && defined __UCLIBC_HAS_FPU__
	fmovem.d MCONTEXT_FP2(%a0), %fp2-%fp7
	fmove.l	MCONTEXT_FPCR(%a0), %fpcr
	fmove.l	MCONTEXT_FPSR(%a0), %fpsr
#elif defined __HAVE_68881__
	fmovem.x MCONTEXT_FP2(%a0), %fp2-%fp7
	fmove.l	MCONTEXT_FPCR(%a0), %fpcr
	fmove.l	MCONTEXT_FPSR(%a0), %fpsr
#endif
	movem.l	MCONTEXT_D2(%a0), %d2-%d7
	movem.l	MCONTEXT_A2(%a0), %a2-%a6
	move.l	MCONTEXT_SP(%a0), %sp
	move.l	MCONTEXT_PC(%a0), %a0
	clr.l	%d0
	jmp	(%a0)
END (__context_load)

/* Where a context from makecontext starts: the function is in %a2, uc_link in
   %a3, and the arguments are on the stack.  */
ENTRY (__context_start)
	cfi_undefined (pc)
	jsr	(%a2)
	move.l	%a3, -(%sp)
	CALL	__context_end,%a0
	illegal
END (__context_start)
