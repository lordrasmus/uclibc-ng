/* Context functions, the part in C.  ARM version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include <stdint.h>
#include <ucontext.h>
#define CONTEXT_REG_ARGS 4
#define CONTEXT_ARG(ucp, n) (&(ucp)->uc_mcontext.arm_r0)[n]
#define CONTEXT_STACK_ALIGN 8

extern void __context_start (void) attribute_hidden;

static void
context_init (ucontext_t *ucp, uintptr_t sp, void (*func) (void))
{
#ifdef __FDPIC__
  /* A function pointer is the address of a descriptor: entry, GOT.  */
  ucp->uc_mcontext.arm_pc = ((const uintptr_t *) __context_start)[0];
  ucp->uc_mcontext.arm_r9 = ((const uintptr_t *) __context_start)[1];
#else
  ucp->uc_mcontext.arm_pc = (uintptr_t) __context_start;
#endif
  ucp->uc_mcontext.arm_sp = sp;
  ucp->uc_mcontext.arm_lr = 0;
  ucp->uc_mcontext.arm_r4 = (uintptr_t) func;
  ucp->uc_mcontext.arm_r5 = (uintptr_t) ucp->uc_link;
}

#include <common/ucontext-generic.h>
