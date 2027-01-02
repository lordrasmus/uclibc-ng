/* Context functions, the part in assembly.  Alpha version.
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

#include <features.h>
#include <sys/regdef.h>
#include "ucontext_i.h"

#define REG(num)	(MCONTEXT_REGS + (num) * 8)
#define FPREG(num)	(MCONTEXT_FPREGS + (num) * 8)

	.hidden	__getcontext
	.hidden	__context_switch
	.hidden	__context_load
	.hidden	__context_start
	.hidden	__context_end

	.text
/* int getcontext (ucontext_t *oucp) is swapcontext without a ucp.  */
	.globl	__getcontext
	.align	4
	.ent	__getcontext, 0
__getcontext:
	.cfi_startproc
	.frame	$30, 0, $26
	.prologue 0
	mov	$31, $17
/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */
	.weak	swapcontext
	.type	swapcontext, @function
swapcontext:
	stq	$26, MCONTEXT_PC($16)
	stq	$31, REG (0)($16)
	stq	$9, REG (9)($16)
	stq	$10, REG (10)($16)
	stq	$11, REG (11)($16)
	stq	$12, REG (12)($16)
	stq	$13, REG (13)($16)
	stq	$14, REG (14)($16)
	stq	$15, REG (15)($16)
	stq	$26, REG (26)($16)
	stq	$29, REG (29)($16)
	stq	$30, REG (30)($16)
	stt	$f2, FPREG (2)($16)
	stt	$f3, FPREG (3)($16)
	stt	$f4, FPREG (4)($16)
	stt	$f5, FPREG (5)($16)
	stt	$f6, FPREG (6)($16)
	stt	$f7, FPREG (7)($16)
	stt	$f8, FPREG (8)($16)
	stt	$f9, FPREG (9)($16)
	mf_fpcr	$f0
	stt	$f0, MCONTEXT_FPCR($16)
	/* The caller's gp is saved, load ours.  */
	br	$1, 1f
1:	ldgp	$29, 0($1)
	jmp	$31, __context_switch
	.cfi_endproc
	.end	__getcontext
weak_alias (__getcontext, getcontext)

/* void __context_load (const ucontext_t *ucp) */
	.globl	__context_load
	.align	4
	.ent	__context_load, 0
__context_load:
	.cfi_startproc
	.frame	$30, 0, $26
	.prologue 0
	mov	$16, $1
	ldt	$f0, MCONTEXT_FPCR($1)
	mt_fpcr	$f0
	ldt	$f2, FPREG (2)($1)
	ldt	$f3, FPREG (3)($1)
	ldt	$f4, FPREG (4)($1)
	ldt	$f5, FPREG (5)($1)
	ldt	$f6, FPREG (6)($1)
	ldt	$f7, FPREG (7)($1)
	ldt	$f8, FPREG (8)($1)
	ldt	$f9, FPREG (9)($1)
	ldq	$0, REG (0)($1)
	ldq	$9, REG (9)($1)
	ldq	$10, REG (10)($1)
	ldq	$11, REG (11)($1)
	ldq	$12, REG (12)($1)
	ldq	$13, REG (13)($1)
	ldq	$14, REG (14)($1)
	ldq	$15, REG (15)($1)
	ldq	$16, REG (16)($1)
	ldq	$17, REG (17)($1)
	ldq	$18, REG (18)($1)
	ldq	$19, REG (19)($1)
	ldq	$20, REG (20)($1)
	ldq	$21, REG (21)($1)
	ldq	$26, REG (26)($1)
	ldq	$29, REG (29)($1)
	ldq	$30, REG (30)($1)
	ldq	$1, MCONTEXT_PC($1)
	jmp	$31, ($1), 0
	.cfi_endproc
	.end	__context_load

/* Where a context from makecontext starts: the function is in $10, uc_link in
   $9, and the arguments and $30 are set up.  */
	.globl	__context_start
	.align	4
	.ent	__context_start, 0
__context_start:
	.cfi_startproc
	.cfi_undefined $26
	.frame	$30, 0, $26
	.prologue 0
	mov	$10, $27
	jsr	$26, ($27), 0
	ldgp	$29, 0($26)
	mov	$9, $16
	jsr	$26, __context_end
	halt
	.cfi_endproc
	.end	__context_start
