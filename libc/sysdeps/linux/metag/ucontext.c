/* Context functions, the part in C.  Meta version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include <stdint.h>
#include <ucontext.h>

/* D1Ar1, D0Ar2, D1Ar3, D0Ar4, D1Ar5, D0Ar6.  */
#define CONTEXT_REG_ARGS 6
#define CONTEXT_ARG(ucp, n) (ucp)->uc_mcontext.regs.dx[3 - (n) / 2][1 - (n) % 2]
#define CONTEXT_STACK_ALIGN 8

extern void __context_start (void) attribute_hidden;

static void
context_init (ucontext_t *ucp, uintptr_t sp, void (*func) (void))
{
  struct user_gp_regs *regs = &ucp->uc_mcontext.regs;

  regs->ax[0][0] = sp;
  regs->ax[1][0] = sp;
  regs->dx[4][1] = (uintptr_t) __context_start;
  regs->dx[5][0] = (uintptr_t) func;
  regs->dx[5][1] = (uintptr_t) ucp->uc_link;
}

#include <common/ucontext-generic.h>
