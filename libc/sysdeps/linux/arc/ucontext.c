/* Context functions, the part in C.  ARC version.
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

#include <stdint.h>
#include <ucontext.h>
#define CONTEXT_REG_ARGS 8
/* The registers are stored in descending order.  */
#define CONTEXT_ARG(ucp, n) (&(ucp)->uc_mcontext.regs.scratch.r0)[-(n)]
#define CONTEXT_STACK_ALIGN 8

extern void __context_start (void) attribute_hidden;

static void
context_init (ucontext_t *ucp, uintptr_t sp, void (*func) (void))
{
  struct user_regs_struct *regs = &ucp->uc_mcontext.regs;

  regs->scratch.sp = sp;
  regs->scratch.fp = 0;
  regs->scratch.blink = (uintptr_t) __context_start;
  regs->callee.r14 = (uintptr_t) func;
  regs->callee.r15 = (uintptr_t) ucp->uc_link;
}

#include <common/ucontext-generic.h>
