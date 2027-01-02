/* Context functions, the part in C.  KVX version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include <stdint.h>
#include <ucontext.h>
#define CONTEXT_REG_ARGS 12
#define CONTEXT_ARG(ucp, n) (&(ucp)->uc_mcontext.sc_regs.r0)[n]
#define CONTEXT_STACK_ALIGN 32

extern void __context_start (void) attribute_hidden;

static void
context_init (ucontext_t *ucp, uintptr_t sp, void (*func) (void))
{
  ucp->uc_mcontext.sc_regs.r12 = sp;
  ucp->uc_mcontext.sc_regs.r20 = (uintptr_t) ucp->uc_link;
  ucp->uc_mcontext.sc_regs.r21 = (uintptr_t) func;
  ucp->uc_mcontext.sc_regs.ra = (uintptr_t) __context_start;
}

#include <common/ucontext-generic.h>
