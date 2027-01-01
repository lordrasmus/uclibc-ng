/* Save current context and switch to another.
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

#include "ucontext-internal.h"

/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */

	.text
	.hidden	__swapcontext
	.hidden	__setcontext
ENTRY (__swapcontext)
	save_context

	/* Preserve ucp; the system call changes only x0.  */
	mov	x9, x1

	/* rt_sigprocmask (SIG_BLOCK, NULL, &oucp->uc_sigmask, _NSIG8) */
	add	x2, x0, #UCONTEXT_SIGMASK
	mov	x0, #SIG_BLOCK
	mov	x1, #0
	mov	x3, #_NSIG8
	DO_CALL (rt_sigprocmask, 4)
	cbnz	x0, .Lsyscall_error

	/* Returns here only on an error, straight to our caller.  */
	mov	x0, x9
	b	__setcontext
PSEUDO_END (__swapcontext)
weak_alias (__swapcontext, swapcontext)
