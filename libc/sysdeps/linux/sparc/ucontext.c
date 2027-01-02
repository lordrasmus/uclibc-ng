/* Context functions, the part in C.  SPARC version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include <stdint.h>
#include <ucontext.h>
#define CONTEXT_REG_ARGS 6
#define CONTEXT_ARG(ucp, n) (ucp)->uc_mcontext.gregs[REG_O0 + (n)]
#define CONTEXT_STACK_ALIGN 8
/* The register window, the address for a struct to return and the home area of
   the six arguments.  */
#define CONTEXT_STACK_SLOT (16 + 1 + 6)

extern void __context_start (void) attribute_hidden;

static void
context_init (ucontext_t *ucp, uintptr_t sp, void (*func) (void))
{
  greg_t *gregs = ucp->uc_mcontext.gregs;
  unsigned long *window = (unsigned long *) sp;

  /* The last frame: no frame pointer, no return address.  */
  window[14] = 0;
  window[15] = 0;
  /* The address for a struct is unused, so uc_link goes there.  */
  window[16] = (uintptr_t) ucp->uc_link;

  gregs[REG_PC] = (uintptr_t) func;
  gregs[REG_nPC] = (uintptr_t) func + 4;
  gregs[REG_O6] = sp;
  gregs[REG_O7] = (uintptr_t) __context_start - 8;
}

#include <common/ucontext-generic.h>
