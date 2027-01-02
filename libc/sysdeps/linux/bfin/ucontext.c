/* Context functions, the part in C.  Blackfin version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include <stdint.h>
#include <ucontext.h>
#include "ucontext_i.h"

#define CONTEXT_REG_ARGS 3
#define CONTEXT_ARG(ucp, n) (ucp)->uc_mcontext.gregs[REG_R0 + (n)]
#define CONTEXT_STACK_ALIGN 4
/* Room for the three arguments in registers.  */
#define CONTEXT_STACK_SLOT 3

extern void __context_start (void) attribute_hidden;

static void
context_init (ucontext_t *ucp, uintptr_t sp, void (*func) (void))
{
  greg_t *gregs = ucp->uc_mcontext.gregs;

#ifdef __BFIN_FDPIC__
  /* A function pointer is the address of a descriptor: entry, GOT.  */
  gregs[REG_PC] = ((const uintptr_t *) __context_start)[0];
  gregs[REG_P5] = ((const uintptr_t *) __context_start)[1];
#else
  gregs[REG_PC] = (uintptr_t) __context_start;
#endif
  gregs[REG_USP] = sp;
  gregs[REG_FP] = 0;
  gregs[REG_P4] = (uintptr_t) func;
  gregs[REG_R7] = (uintptr_t) ucp->uc_link;
}

#include <common/ucontext-generic.h>
