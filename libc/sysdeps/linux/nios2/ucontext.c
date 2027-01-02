/* Context functions, the part in C.  Nios II version.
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
#define CONTEXT_REG_ARGS 4
#define CONTEXT_ARG(ucp, n) (ucp)->uc_mcontext.regs[3 + (n)]
#define CONTEXT_STACK_ALIGN 4

extern void __context_start (void) attribute_hidden;

static void
context_init (ucontext_t *ucp, uintptr_t sp, void (*func) (void))
{
  unsigned long *regs = (unsigned long *) ucp->uc_mcontext.regs;

  /* regs[n - 1] is rn, but 23 is ra, 24 fp, 27 the PC and 28 sp.  */
  regs[15] = (uintptr_t) ucp->uc_link;
  regs[16] = (uintptr_t) func;
  regs[23] = 0;
  regs[24] = 0;
  regs[27] = (uintptr_t) __context_start;
  regs[28] = sp;
}

#include <common/ucontext-generic.h>
