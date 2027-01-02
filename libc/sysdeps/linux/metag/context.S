/* Context functions, the part in assembly.  Meta version.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include "ucontext_i.h"

#ifdef __PIC__
# define JUMP(name) B name##@PLT
#else
# define JUMP(name) B name
#endif

	.text
	.hidden	___getcontext
	.hidden	___context_switch
	.hidden	___context_load
	.hidden	___context_start
	.hidden	___context_end

!! int getcontext (ucontext_t *oucp) is swapcontext without a ucp.
	.global	___getcontext
	.type	___getcontext,function
___getcontext:
	MOV	D0Ar2, #0
!! int swapcontext (ucontext_t *oucp, const ucontext_t *ucp)
	.weak	_swapcontext
	.type	_swapcontext,function
_swapcontext:
	MOV	D1Ar3, D1Ar1
	ADD	D1Ar3, D1Ar3, #UCONTEXT_AX
	MSETL	[D1Ar3++], A0.0, A0.1
	!! Now D1Ar3 is two pairs further.
	SETD	[D1Ar3+#(UCONTEXT_PC - UCONTEXT_AX - 16)], D1RtP
	MOV	A0.3, D1Ar1
	ADD	A0.3, A0.3, #UCONTEXT_DX4
	MSETL	[A0.3++], D0FrT, D0.5, D0.6, D0.7
	JUMP (___context_switch)
	.size	___getcontext, .-___getcontext
weak_alias (__getcontext, getcontext)

!! void __context_load (const ucontext_t *ucp)
	.global	___context_load
	.type	___context_load,function
___context_load:
	MOV	D1Ar3, D1Ar1
	ADD	D1Ar3, D1Ar3, #UCONTEXT_AX
	MGETL	A0.0, A0.1, [D1Ar3++]
	MOV	A0.2, D1Ar1
	MOV	A0.3, D1Ar1
	ADD	A0.3, A0.3, #UCONTEXT_DX4
	MGETL	D0FrT, D0.5, D0.6, D0.7, [A0.3++]
	ADD	A0.2, A0.2, #UCONTEXT_DX1
	MGETL	D0.1, D0.2, D0.3, [A0.2++]
	MOV	D0Re0, #0
	MOV	PC, D1RtP
	.size	___context_load, .-___context_load

!! The function is in D0.5, uc_link in D1.5.
	.global	___context_start
	.type	___context_start,function
___context_start:
	MOV	D1RtP, PC
	ADD	D1RtP, D1RtP, #8
	MOV	PC, D0.5
	MOV	D1Ar1, D1.5
	JUMP (___context_end)
	.size	___context_start, .-___context_start
