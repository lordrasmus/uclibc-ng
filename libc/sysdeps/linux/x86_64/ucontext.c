/* Context functions, the part in C.  x86-64 version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include <stdint.h>
#include <ucontext.h>
static const unsigned char arg_regs[] =
  { REG_RDI, REG_RSI, REG_RDX, REG_RCX, REG_R8, REG_R9 };

#define CONTEXT_REG_ARGS 6
#define CONTEXT_ARG(ucp, n) (ucp)->uc_mcontext.gregs[arg_regs[n]]
#define CONTEXT_STACK_ALIGN 16

extern void __context_start (void) attribute_hidden;

static void
context_init (ucontext_t *ucp, uintptr_t sp, void (*func) (void))
{
  greg_t *gregs = ucp->uc_mcontext.gregs;

  gregs[REG_RIP] = (uintptr_t) __context_start;
  gregs[REG_RSP] = sp;
  gregs[REG_RBP] = 0;
  gregs[REG_RBX] = (uintptr_t) func;
  gregs[REG_R12] = (uintptr_t) ucp->uc_link;
}

#include <common/ucontext-generic.h>
