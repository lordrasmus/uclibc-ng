/* Context functions, the part in C.  H8/300 version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include <stdint.h>
#include <ucontext.h>

#define CONTEXT_REG_ARGS 3
#define CONTEXT_ARG(ucp, n) (&(ucp)->uc_mcontext.sc_er0)[n]
#define CONTEXT_STACK_ALIGN 4

extern void __context_start (void) attribute_hidden;

static void
context_init (ucontext_t *ucp, uintptr_t sp, void (*func) (void))
{
  ucp->uc_mcontext.sc_usp = sp;
  ucp->uc_mcontext.sc_pc = (uintptr_t) __context_start;
  ucp->uc_mcontext.sc_er4 = (uintptr_t) func;
  ucp->uc_mcontext.sc_er6 = (uintptr_t) ucp->uc_link;
}

#include <common/ucontext-generic.h>
