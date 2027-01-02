/* Context functions, the part in C.  SuperH version.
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
#define CONTEXT_ARG(ucp, n) (ucp)->uc_mcontext.gregs[4 + (n)]
#define CONTEXT_STACK_ALIGN 8

extern void __context_start (void) attribute_hidden;

static void
context_init (ucontext_t *ucp, uintptr_t sp, void (*func) (void))
{
  greg_t *gregs = ucp->uc_mcontext.gregs;

#ifdef __SH_FDPIC__
  /* A function pointer is the address of a descriptor: entry, GOT.  */
  ucp->uc_mcontext.pc = ((const uintptr_t *) __context_start)[0];
  gregs[10] = ((const uintptr_t *) __context_start)[1];
#else
  ucp->uc_mcontext.pc = (uintptr_t) __context_start;
#endif
  ucp->uc_mcontext.pr = 0;
  gregs[8] = (greg_t) func;
  gregs[9] = (greg_t) ucp->uc_link;
  gregs[14] = 0;
  gregs[15] = (greg_t) sp;
}

#include <common/ucontext-generic.h>
