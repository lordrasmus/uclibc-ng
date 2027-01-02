/* Context functions, the part in assembly.
   Copyright (C) 2002-2012 Free Software Foundation, Inc.
   This file is part of the GNU C Library.
   Contributed by Andreas Jaeger <aj@suse.de>, 2002.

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

/* This implementation is intended to be used for *synchronous* context
   switches only.  Therefore, it does not have to save anything
   other than the PRESERVED state.  */

	.hidden	__getcontext
	.hidden	__context_switch
	.hidden	__context_load
	.hidden	__context_start
	.hidden	__context_end

	.text
/* int getcontext (ucontext_t *oucp) is swapcontext without a ucp.  */
ENTRY (__getcontext)
	xorl	%esi, %esi
/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */
	.weak	swapcontext
	.type	swapcontext, @function
swapcontext:
	movq	%rbx, oRBX(%rdi)
	movq	%rbp, oRBP(%rdi)
	movq	%r12, oR12(%rdi)
	movq	%r13, oR13(%rdi)
	movq	%r14, oR14(%rdi)
	movq	%r15, oR15(%rdi)

	movq	(%rsp), %rcx
	movq	%rcx, oRIP(%rdi)
	leaq	8(%rsp), %rcx		/* Exclude the return address.  */
	movq	%rcx, oRSP(%rdi)

	/* We have separate floating-point register content memory on the
	   stack.  We use the __fpregs_mem block in the context.  Set the
	   links up correctly.  */

	leaq	oFPREGSMEM(%rdi), %rcx
	movq	%rcx, oFPREGS(%rdi)
	/* Save the floating-point environment.  */
	fnstenv	(%rcx)
	fldenv	(%rcx)
	stmxcsr oMXCSR(%rdi)

	jmp	__context_switch
END (__getcontext)
weak_alias (__getcontext, getcontext)

/* void __context_load (const ucontext_t *ucp) */
ENTRY (__context_load)
	/* Restore the floating-point context.  Not the registers, only the
	   rest.  */
	movq	oFPREGS(%rdi), %rcx
	fldenv	(%rcx)
	ldmxcsr oMXCSR(%rdi)

	/* The stack is that of the new context from here on.  */
	cfi_undefined (rip)
	movq	oRSP(%rdi), %rsp
	movq	oRBX(%rdi), %rbx
	movq	oRBP(%rdi), %rbp
	movq	oR12(%rdi), %r12
	movq	oR13(%rdi), %r13
	movq	oR14(%rdi), %r14
	movq	oR15(%rdi), %r15
	movq	oRIP(%rdi), %r11

	/* The arguments for makecontext.  */
	movq	oRSI(%rdi), %rsi
	movq	oRDX(%rdi), %rdx
	movq	oRCX(%rdi), %rcx
	movq	oR8(%rdi), %r8
	movq	oR9(%rdi), %r9
	movq	oRDI(%rdi), %rdi

	xorl	%eax, %eax
	jmp	*%r11
END (__context_load)

/* Where a context from makecontext starts: the function is in %rbx, uc_link in
   %r12, and the arguments and %rsp are set up.  */
ENTRY (__context_start)
	cfi_undefined (rip)
	call	*%rbx
	movq	%r12, %rdi
	call	__context_end
	hlt
END (__context_start)
