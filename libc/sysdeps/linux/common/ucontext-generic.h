/* The parts of the context functions that do not depend on the architecture.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

/* An architecture includes this from its ucontext.c, after defining

     CONTEXT_REG_ARGS		how many arguments go into registers
     CONTEXT_ARG(ucp, n)	where argument n goes, if in a register
     CONTEXT_STACK_ALIGN	alignment of the stack at a call, in bytes
     CONTEXT_STACK_SLOT		words between the stack pointer and the first
				argument on the stack (0 if not defined)
     CONTEXT_STACK_TYPE		such a word (long if not defined)
     context_init (ucp, sp, func)
				makes ucp start __context_start, which finds
				func and uc_link in call-saved registers

   and has these short functions in context.S:

     __getcontext, swapcontext	save the call-saved registers, and 0 as the
				value to return, and go to __context_switch
     __context_load		loads what swapcontext saved and the registers
				for arguments, and goes on there
     __context_start		calls func and then __context_end (uc_link)

   The thread pointer is not part of a context, it stays with the thread.  */

#include <errno.h>
#include <signal.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdlib.h>
#include <bits/stackinfo.h>
#include <sys/syscall.h>

extern void __context_load (const ucontext_t *ucp)
  attribute_hidden attribute_noreturn;
int __context_switch (ucontext_t *oucp, const ucontext_t *ucp) attribute_hidden;
void __context_end (const ucontext_t *link) attribute_hidden attribute_noreturn;
int __setcontext (const ucontext_t *ucp);

#ifndef CONTEXT_STACK_SLOT
# define CONTEXT_STACK_SLOT 0
#endif
#ifndef CONTEXT_STACK_TYPE
# define CONTEXT_STACK_TYPE long
#endif

/* The registers are in oucp, get the signal mask; without ucp that is all.  */
int
__context_switch (ucontext_t *oucp, const ucontext_t *ucp)
{
  if (INLINE_SYSCALL (rt_sigprocmask, 4, SIG_SETMASK,
		      ucp != NULL ? &ucp->uc_sigmask : NULL, &oucp->uc_sigmask,
		      _NSIG / 8) != 0)
    return -1;
  if (ucp != NULL)
    __context_load (ucp);
  return 0;
}

int
__setcontext (const ucontext_t *ucp)
{
  if (INLINE_SYSCALL (rt_sigprocmask, 4, SIG_SETMASK, &ucp->uc_sigmask, NULL,
		      _NSIG / 8) != 0)
    return -1;
  __context_load (ucp);
}
weak_alias (__setcontext, setcontext)

void
__context_end (const ucontext_t *link)
{
  if (link == NULL)
    exit (0);
  __setcontext (link);
  exit (-1);
}

void weak_function
makecontext (ucontext_t *ucp, void (*func) (void), int argc, ...)
{
  int on_stack = argc > CONTEXT_REG_ARGS ? argc - CONTEXT_REG_ARGS : 0;
  uintptr_t top = (uintptr_t) ucp->uc_stack.ss_sp;
  CONTEXT_STACK_TYPE *sp;
  va_list ap;
  int i;

#ifdef _STACK_GROWS_UP
  top += (on_stack + CONTEXT_STACK_SLOT) * sizeof (*sp);
  sp = (CONTEXT_STACK_TYPE *)
    ((top + CONTEXT_STACK_ALIGN - 1) & -(uintptr_t) CONTEXT_STACK_ALIGN);
#else
  top += ucp->uc_stack.ss_size;
  top -= (on_stack + CONTEXT_STACK_SLOT) * sizeof (*sp);
  sp = (CONTEXT_STACK_TYPE *) (top & -(uintptr_t) CONTEXT_STACK_ALIGN);
#endif

  context_init (ucp, (uintptr_t) sp, func);

  va_start (ap, argc);
  for (i = 0; i < argc; ++i)
    {
      long arg = va_arg (ap, long);

      if (i < CONTEXT_REG_ARGS)
	CONTEXT_ARG (ucp, i) = arg;
      else
#ifdef _STACK_GROWS_UP
	sp[-1 - CONTEXT_STACK_SLOT - (i - CONTEXT_REG_ARGS)] = arg;
#else
	sp[CONTEXT_STACK_SLOT + i - CONTEXT_REG_ARGS] = arg;
#endif
    }
  va_end (ap);
}
