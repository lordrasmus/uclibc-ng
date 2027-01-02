/* Context functions, the part in C.  MIPS version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include <stdint.h>
#include <ucontext.h>
#include <sgidefs.h>

/* How the assembly stores the registers.  */
#if _MIPS_SIM == _ABIO32
typedef unsigned long context_reg_t;
# define CONTEXT_REG_ARGS 4
# define CONTEXT_STACK_ALIGN 8
/* The home area of the four arguments.  */
# define CONTEXT_STACK_SLOT 4
#else
typedef unsigned long long context_reg_t;
# define CONTEXT_REG_ARGS 8
# define CONTEXT_STACK_ALIGN 16
/* A slot has the size of a register, also where long is smaller.  */
# define CONTEXT_STACK_TYPE long long
#endif
#define CONTEXT_GREGS(ucp) ((context_reg_t *) (ucp)->uc_mcontext.gregs)
#define CONTEXT_ARG(ucp, n) CONTEXT_GREGS (ucp)[4 + (n)]

extern void __context_start (void) attribute_hidden;

static void
context_init (ucontext_t *ucp, uintptr_t sp, void (*func) (void))
{
  context_reg_t *gregs = CONTEXT_GREGS (ucp);

  /* The magic flag: not a context from the kernel.  */
  gregs[0] = 1;
  *(context_reg_t *) &ucp->uc_mcontext.pc = (long) __context_start;
  gregs[16] = (long) func;
  gregs[18] = (long) ucp->uc_link;
  gregs[29] = (long) sp;
  gregs[30] = 0;
  gregs[31] = 0;
}

#include <common/ucontext-generic.h>
