/* vfork for Nios II Linux.
   Copyright (C) 2005-2016 Free Software Foundation, Inc.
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
   License along with the GNU C Library; if not, see
   <http://www.gnu.org/licenses/>.  */

#include <sysdep.h>

ENTRY(__vfork)
	movi	r4, 0x4111 /* (CLONE_VM | CLONE_VFORK | SIGCHLD) */
	mov	r5, zero

	/* Do the system call.  */
    	movi 	r2, SYS_ify(clone)

    	trap

	bne	r7, zero, 1f
	ret

	/* __syscall_error expects the negated error number.  */
1:	sub	r4, zero, r2
#ifdef __PIC__
	/* Not in r22: that is the GOT pointer of the caller.  */
	nextpc	r3
2:	movhi	r8, %hiadj(_gp_got - 2b)
	addi	r8, r8, %lo(_gp_got - 2b)
	add	r3, r3, r8
	ldw	r8, %call(__syscall_error)(r3)
	jmp	r8
#else
	jmpi	__syscall_error
#endif

END(__vfork)

weak_alias(__vfork, vfork)
libc_hidden_def(vfork)
