/* Context functions, the part in C.  LatticeMico32 version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include <stdint.h>
#include <ucontext.h>

#define CONTEXT_REG_ARGS 8
#define CONTEXT_ARG(ucp, n) (&(ucp)->uc_mcontext.regs.r1)[n]
#define CONTEXT_STACK_ALIGN 8
/* The stack pointer points to a free word.  */
#define CONTEXT_STACK_SLOT 1

extern void __context_start (void) attribute_hidden;

static void
context_init (ucontext_t *ucp, uintptr_t sp, void (*func) (void))
{
  ucp->uc_mcontext.regs.sp = sp;
  ucp->uc_mcontext.regs.fp = 0;
  ucp->uc_mcontext.regs.ea = (uintptr_t) __context_start;
  ucp->uc_mcontext.regs.r11 = (uintptr_t) func;
  ucp->uc_mcontext.regs.r12 = (uintptr_t) ucp->uc_link;
}

#include <common/ucontext-generic.h>
