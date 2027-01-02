/* Context functions, the part in C.  AVR32 version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include <stdint.h>
#include <ucontext.h>

/* r12 down to r8, and sigcontext has r12 first.  */
#define CONTEXT_REG_ARGS 5
#define CONTEXT_ARG(ucp, n) (&(ucp)->uc_mcontext.r12)[n]
#define CONTEXT_STACK_ALIGN 4

extern void __context_start (void) attribute_hidden;

static void
context_init (ucontext_t *ucp, uintptr_t sp, void (*func) (void))
{
  ucp->uc_mcontext.sp = sp;
  ucp->uc_mcontext.pc = (uintptr_t) __context_start;
  ucp->uc_mcontext.r0 = (uintptr_t) func;
  ucp->uc_mcontext.r1 = (uintptr_t) ucp->uc_link;
  ucp->uc_mcontext.r7 = 0;
}

#include <common/ucontext-generic.h>
