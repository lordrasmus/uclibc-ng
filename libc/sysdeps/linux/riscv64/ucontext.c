/* Context functions, the part in C.  RISC-V version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include <stdint.h>
#include <ucontext.h>
#define CONTEXT_REG_ARGS 8
#define CONTEXT_ARG(ucp, n) (ucp)->uc_mcontext.__gregs[REG_A0 + (n)]
#define CONTEXT_STACK_ALIGN 16

extern void __context_start (void) attribute_hidden;

static void
context_init (ucontext_t *ucp, uintptr_t sp, void (*func) (void))
{
  unsigned long *gregs = ucp->uc_mcontext.__gregs;

  gregs[REG_PC] = (uintptr_t) __context_start;
  gregs[REG_RA] = 0;
  gregs[REG_SP] = sp;
  gregs[REG_S0] = 0;
  gregs[REG_S1] = (uintptr_t) func;
  gregs[REG_S2] = (uintptr_t) ucp->uc_link;
}

#include <common/ucontext-generic.h>
