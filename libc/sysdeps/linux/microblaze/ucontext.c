/* Context functions, the part in C.  MicroBlaze version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include <stdint.h>
#include <ucontext.h>

#define CONTEXT_REG_ARGS 6
#define CONTEXT_ARG(ucp, n) (&(ucp)->uc_mcontext.regs.r5)[n]
#define CONTEXT_STACK_ALIGN 8
/* The return address and the home area of the six arguments.  */
#define CONTEXT_STACK_SLOT 7

extern void __context_start (void) attribute_hidden;

static void
context_init (ucontext_t *ucp, uintptr_t sp, void (*func) (void))
{
  struct pt_regs *regs = &ucp->uc_mcontext.regs;

  regs->r1 = sp;
  regs->pc = (uintptr_t) __context_start;
  regs->r22 = (uintptr_t) func;
  regs->r23 = (uintptr_t) ucp->uc_link;
}

#include <common/ucontext-generic.h>
