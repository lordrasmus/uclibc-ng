/* Context functions, the part in C.  AArch64 version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include <stdint.h>
#include <ucontext.h>
#define CONTEXT_REG_ARGS 8
#define CONTEXT_ARG(ucp, n) (ucp)->uc_mcontext.regs[n]
#define CONTEXT_STACK_ALIGN 16

extern void __context_start (void) attribute_hidden;

static void
context_init (ucontext_t *ucp, uintptr_t sp, void (*func) (void))
{
  ucp->uc_mcontext.regs[19] = (uintptr_t) ucp->uc_link;
  ucp->uc_mcontext.regs[20] = (uintptr_t) func;
  ucp->uc_mcontext.regs[29] = 0;
  ucp->uc_mcontext.regs[30] = 0;
  ucp->uc_mcontext.sp = sp;
  ucp->uc_mcontext.pc = (uintptr_t) __context_start;
}

#include <common/ucontext-generic.h>
