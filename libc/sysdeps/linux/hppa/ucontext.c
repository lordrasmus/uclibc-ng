/* Context functions, the part in C.  HP-PA version.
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
#define CONTEXT_ARG(ucp, n) (ucp)->uc_mcontext.sc_gr[26 - (n)]
#define CONTEXT_STACK_ALIGN 64
/* The frame marker and the home area of the four arguments.  */
#define CONTEXT_STACK_SLOT 12

static void
context_init (ucontext_t *ucp, uintptr_t sp, void (*func) (void))
{
  unsigned long *gr = ucp->uc_mcontext.sc_gr;

  /* The previous stack pointer: none.  */
  ((unsigned long *) sp)[-1] = 0;

  /* In C the address of __context_start would be that of a function
     descriptor; __context_load goes there for the address 0.  */
  ucp->uc_mcontext.sc_iaoq[0] = 0;
  gr[2] = 0;
  gr[3] = 0;
  gr[4] = (uintptr_t) func;
  gr[5] = (uintptr_t) ucp->uc_link;
  gr[6] = gr[19];
  gr[30] = sp;
}

#include <common/ucontext-generic.h>
