/* Context functions, the part in C.  i386 version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include <stdint.h>
#include <ucontext.h>
#define CONTEXT_REG_ARGS 0
/* Never used: all arguments go on the stack.  */
#define CONTEXT_ARG(ucp, n) (ucp)->uc_mcontext.gregs[n]
#define CONTEXT_STACK_ALIGN 16

extern void __context_start (void) attribute_hidden;

static void
context_init (ucontext_t *ucp, uintptr_t sp, void (*func) (void))
{
  greg_t *gregs = ucp->uc_mcontext.gregs;

  gregs[REG_EIP] = (greg_t) __context_start;
  gregs[REG_ESP] = (greg_t) sp;
  gregs[REG_EBP] = 0;
  gregs[REG_ESI] = (greg_t) func;
  gregs[REG_EDI] = (greg_t) ucp->uc_link;
}

#include <common/ucontext-generic.h>
