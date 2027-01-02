/* Context functions, the part in C.  Tile version.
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
#define CONTEXT_REG_ARGS 10
#define CONTEXT_ARG(ucp, n) (ucp)->uc_mcontext.gregs[n]
#define CONTEXT_STACK_ALIGN 16
/* The function called may use 16 bytes.  A slot has the size of a register,
   also where long is smaller.  */
#define CONTEXT_STACK_SLOT 2
#define CONTEXT_STACK_TYPE greg_t

extern void __context_start (void) attribute_hidden;

static void
context_init (ucontext_t *ucp, uintptr_t sp, void (*func) (void))
{
  greg_t *gregs = ucp->uc_mcontext.gregs;

  ((greg_t *) sp)[0] = 0;
  ((greg_t *) sp)[1] = 0;
  ucp->uc_mcontext.pc = (uintptr_t) __context_start;
  ucp->uc_mcontext.sp = sp;
  ucp->uc_mcontext.lr = 0;
  gregs[30] = (uintptr_t) ucp->uc_link;
  gregs[31] = (uintptr_t) func;
}

#include <common/ucontext-generic.h>
