/* Context functions, the part in C.  NDS32 version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include <stdint.h>
#include <ucontext.h>
#define CONTEXT_REG_ARGS 6
#define CONTEXT_ARG(ucp, n) (&(ucp)->uc_mcontext.nds32_r0)[n]
#define CONTEXT_STACK_ALIGN 8

extern void __context_start (void) attribute_hidden;

static void
context_init (ucontext_t *ucp, uintptr_t sp, void (*func) (void))
{
  ucp->uc_mcontext.nds32_ipc = (uintptr_t) __context_start;
  ucp->uc_mcontext.nds32_sp = sp;
  ucp->uc_mcontext.nds32_r6 = (uintptr_t) ucp->uc_link;
  ucp->uc_mcontext.nds32_r7 = (uintptr_t) func;
}

#include <common/ucontext-generic.h>
