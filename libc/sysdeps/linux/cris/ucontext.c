/* Context functions, the part in C.  CRIS version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include <stdint.h>
#include <ucontext.h>

#define CONTEXT_REG_ARGS 4
#ifdef __arch_v32
# define CONTEXT_ARG(ucp, n) (&(ucp)->uc_mcontext.regs.r10)[n]
# define CONTEXT_PC erp
#else
# define CONTEXT_ARG(ucp, n) (&(ucp)->uc_mcontext.regs.r10)[-(n)]
# define CONTEXT_PC irp
#endif
#define CONTEXT_STACK_ALIGN 4

extern void __context_start (void) attribute_hidden;

static void
context_init (ucontext_t *ucp, uintptr_t sp, void (*func) (void))
{
  ucp->uc_mcontext.usp = sp;
  ucp->uc_mcontext.regs.CONTEXT_PC = (uintptr_t) __context_start;
  ucp->uc_mcontext.regs.r0 = (uintptr_t) func;
  ucp->uc_mcontext.regs.r1 = (uintptr_t) ucp->uc_link;
  ucp->uc_mcontext.regs.r8 = 0;
}

#include <common/ucontext-generic.h>
