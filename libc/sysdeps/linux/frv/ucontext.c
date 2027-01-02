/* Context functions, the part in C.  FR-V version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include <stdint.h>
#include <ucontext.h>

#define CONTEXT_REG_ARGS 6
#define CONTEXT_ARG(ucp, n) (ucp)->uc_mcontext.gregs[REG_GR8 + (n)]
#define CONTEXT_STACK_ALIGN 8

extern void __context_start (void) attribute_hidden;

static void
context_init (ucontext_t *ucp, uintptr_t sp, void (*func) (void))
{
  unsigned long *gregs = (unsigned long *) ucp->uc_mcontext.gregs;
  /* A function pointer is the address of a descriptor: entry, GOT.  */
  const uintptr_t *start = (const uintptr_t *) __context_start;

  gregs[REG_GR1] = sp;
  gregs[REG_GR2] = 0;
  gregs[REG_PC] = start[0];
  gregs[REG_GR16] = (uintptr_t) func;
  gregs[REG_GR17] = (uintptr_t) ucp->uc_link;
  gregs[REG_GR18] = start[1];
}

#include <common/ucontext-generic.h>
