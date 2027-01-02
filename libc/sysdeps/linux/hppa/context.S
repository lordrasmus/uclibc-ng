/* Context functions, the part in assembly.  HP-PA version.
   Copyright (C) 2022-2026 Free Software Foundation, Inc.

   This file is part of the GNU C Library.

   The GNU C Library is free software; you can redistribute it and/or
   modify it under the terms of the GNU Lesser General Public
   License as published by the Free Software Foundation; either
   version 2.1 of the License, or (at your option) any later version.

   The GNU C Library is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
   Lesser General Public License for more details.

   You should have received a copy of the GNU Lesser General Public
   License along with the GNU C Library.  If not, see
   <https://www.gnu.org/licenses/>.  */

#include <sysdep.h>
#include "ucontext_i.h"

#define GR(num)		(MCONTEXT_GR + (num) * 4)
#define FR(num)		(MCONTEXT_FR + (num) * 8)

/* Apply \op to all registers a function call preserves, except %r2, %r19 and
   %r30.  */
	.macro	each_register grop, frop
	\grop	3
	\grop	4
	\grop	5
	\grop	6
	\grop	7
	\grop	8
	\grop	9
	\grop	10
	\grop	11
	\grop	12
	\grop	13
	\grop	14
	\grop	15
	\grop	16
	\grop	17
	\grop	18
	\grop	27
	\frop	12
	\frop	13
	\frop	14
	\frop	15
	\frop	16
	\frop	17
	\frop	18
	\frop	19
	\frop	20
	\frop	21
	.endm

	.macro	save_gr num
	stw	%r\num, GR (\num)(%r26)
	.endm
	.macro	save_fr num
	ldo	FR (\num)(%r26), %r1
	fstds	%fr\num, 0(%r1)
	.endm

	.macro	load_gr num
	ldw	GR (\num)(%r20), %r\num
	.endm
	.macro	load_fr num
	ldo	FR (\num)(%r20), %r1
	fldds	0(%r1), %fr\num
	.endm

	.hidden	__getcontext
	.hidden	__context_switch
	.hidden	__context_load
	.hidden	__context_start
	.hidden	__context_end

	.text
/* int getcontext (ucontext_t *oucp) is swapcontext without a ucp.  */
ENTRY (__getcontext)
	copy	%r0, %r25
/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */
	.weak	swapcontext
	.type	swapcontext, @function
swapcontext:
	stw	%r2, -20(%sp)	/* as ENTRY says */
	stw	%r2, MCONTEXT_PC(%r26)
	stw	%r2, GR (2)(%r26)
	stw	%r19, GR (19)(%r26)
	stw	%sp, GR (30)(%r26)
	each_register save_gr, save_fr
	save_fr	0
	b	__context_switch
	nop
END (__getcontext)
weak_alias (__getcontext, getcontext)

/* void __context_load (const ucontext_t *ucp) */
ENTRY (__context_load)
	copy	%r26, %r20
	each_register load_gr, load_fr
	load_fr	0
	load_gr	2
	load_gr	19
	load_gr	23
	load_gr	24
	load_gr	25
	load_gr	26
	load_gr	30
	ldw	MCONTEXT_PC(%r20), %r1

	/* makecontext cannot know the address of __context_start, only that of
	   a function descriptor, and leaves it to us.  */
	comib,=,n 0, %r1, __context_start
	bv	%r0(%r1)
	copy	%r0, %ret0
END (__context_load)

/* Where a context from makecontext starts: the function is in %r4, uc_link in
   %r5, our %r19 in %r6, and the arguments and %r30 are set up.  */
ENTRY (__context_start)
	cfi_undefined (2)
	copy	%r4, %r22
	bl	$$dyncall, %r31
	copy	%r31, %r2
	copy	%r6, %r19
	bl	__context_end, %r2
	copy	%r5, %r26
	nop
END (__context_start)
