/*
 * The fork and vfork system calls are special on sparc64:
 * they return the "other process" pid in %o0 and the
 * "is child" flag in %o1
 */

#include <features.h>
#include <sys/syscall.h>

.text
.global	fork
.type 	fork, @function
.align 4

fork:
	mov	__NR_fork, %g1
	ta	0x6d
	bcc,pt	%xcc, 1f
	 mov	%o7, %g1
	/* errno may be thread-local and libc shared: have __syscall_error
	   set it.  It returns -1 to our caller.  */
	call	__syscall_error
	 mov	%g1, %o7
1:	sub	%o1, 1, %o1
	retl
	 and	%o0, %o1, %o0

.size fork, . - fork

#ifndef __UCLIBC_HAS_THREADS__
/* No threads: no descriptor to put right and no handler to skip.  */
strong_alias(fork,_Fork)
#endif
/* With linuxthreads _Fork is in ptfork.c alone, where the child's
   thread descriptor can be put right.  Not even a weak alias here: it
   would satisfy the reference from this file, which comes first in
   libc.a, and a static link would never pull ptfork.o in.  */
libc_hidden_def(fork)
