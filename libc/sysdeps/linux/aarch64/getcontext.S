/* Save current context.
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

/* int getcontext (ucontext_t *ucp) */

	.text
	.hidden	__getcontext
ENTRY (__getcontext)
	save_context

	/* rt_sigprocmask (SIG_BLOCK, NULL, &ucp->uc_sigmask, _NSIG8) */
	add	x2, x0, #UCONTEXT_SIGMASK
	mov	x0, #SIG_BLOCK
	mov	x1, #0
	mov	x3, #_NSIG8
	DO_CALL (rt_sigprocmask, 4)
	cbnz	x0, .Lsyscall_error
	RET
PSEUDO_END (__getcontext)
weak_alias (__getcontext, getcontext)
