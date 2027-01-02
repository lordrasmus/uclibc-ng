/* Context functions, the part in C.  TMS320C6000 version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include <stdint.h>
#include <ucontext.h>

/* A4, B4, A6, B6, A8, B8 have their place in sigcontext.  The registers a call
   preserves do not, as the kernel has no need to save them for a signal.  They
   go where the registers A16 to A26 belong, which a call does not preserve:
   A10 to A15, B10 to B14, in the order context.S has them.  */
#define CONTEXT_SAVED(ucp, n) (&(ucp)->uc_mcontext.sc_a16)[n]
#define CONTEXT_REG_ARGS 10
#define CONTEXT_ARG(ucp, n) \
  (*((n) < 6 ? &(&(ucp)->uc_mcontext.sc_a4)[n] \
     : &CONTEXT_SAVED (ucp, ((n) - 6) % 2 * 6 + ((n) - 6) / 2 * 2)))
#define CONTEXT_STACK_ALIGN 8
/* The stack pointer points to a free word.  */
#define CONTEXT_STACK_SLOT 1

extern void __context_start (void) attribute_hidden;

static void
context_init (ucontext_t *ucp, uintptr_t sp, void (*func) (void))
{
  ucp->uc_mcontext.sc_sp = sp;
  ucp->uc_mcontext.sc_pc = (uintptr_t) __context_start;
  CONTEXT_SAVED (ucp, 1) = (uintptr_t) func;		/* A11 */
  CONTEXT_SAVED (ucp, 7) = (uintptr_t) ucp->uc_link;	/* B11 */
}

#include <common/ucontext-generic.h>
