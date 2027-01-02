/* Context functions, the part in assembly.  LoongArch version.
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
#include <sys/asm.h>
#include "ucontext_i.h"

#define GREG(num)	(MCONTEXT_GREGS + (num) * SZREG)

/* The kernel's ucontext has room for the floating point registers only behind
   its end, in records of variable size.  The eight call-saved ones and fcsr0
   fit into what it reserves for a larger sigset_t.  */
#define FREG(num)	(UCONTEXT_RESERVED + (num) * SZFREG)
#define FCSR		FREG (8)

	.hidden	__getcontext
	.hidden	__context_switch
	.hidden	__context_load
	.hidden	__context_start
	.hidden	__context_end

	.text
/* int getcontext (ucontext_t *oucp) is swapcontext without a ucp.  */
LEAF (__getcontext)
	move	$a1, $zero
/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */
	.weak	swapcontext
	.type	swapcontext, @function
swapcontext:
	REG_S	$ra,   $a0, MCONTEXT_PC
	REG_S	$ra,   $a0, GREG (1)
	REG_S	$sp,   $a0, GREG (3)
	REG_S	$zero, $a0, GREG (4)
	REG_S	$r21,  $a0, GREG (21)
	REG_S	$fp,   $a0, GREG (22)
	REG_S	$s0,   $a0, GREG (23)
	REG_S	$s1,   $a0, GREG (24)
	REG_S	$s2,   $a0, GREG (25)
	REG_S	$s3,   $a0, GREG (26)
	REG_S	$s4,   $a0, GREG (27)
	REG_S	$s5,   $a0, GREG (28)
	REG_S	$s6,   $a0, GREG (29)
	REG_S	$s7,   $a0, GREG (30)
	REG_S	$s8,   $a0, GREG (31)
#ifndef __loongarch_soft_float
	FREG_S	$fs0,  $a0, FREG (0)
	FREG_S	$fs1,  $a0, FREG (1)
	FREG_S	$fs2,  $a0, FREG (2)
	FREG_S	$fs3,  $a0, FREG (3)
	FREG_S	$fs4,  $a0, FREG (4)
	FREG_S	$fs5,  $a0, FREG (5)
	FREG_S	$fs6,  $a0, FREG (6)
	FREG_S	$fs7,  $a0, FREG (7)
	movfcsr2gr	$t0, $fcsr0
	st.w	$t0,   $a0, FCSR
#endif
	b	__context_switch
END (__getcontext)
weak_alias (__getcontext, getcontext)

/* void __context_load (const ucontext_t *ucp) */
LEAF (__context_load)
	move	$t0, $a0
#ifndef __loongarch_soft_float
	FREG_L	$fs0,  $t0, FREG (0)
	FREG_L	$fs1,  $t0, FREG (1)
	FREG_L	$fs2,  $t0, FREG (2)
	FREG_L	$fs3,  $t0, FREG (3)
	FREG_L	$fs4,  $t0, FREG (4)
	FREG_L	$fs5,  $t0, FREG (5)
	FREG_L	$fs6,  $t0, FREG (6)
	FREG_L	$fs7,  $t0, FREG (7)
	ld.w	$t1,   $t0, FCSR
	movgr2fcsr	$fcsr0, $t1
#endif
	REG_L	$ra,   $t0, GREG (1)
	REG_L	$sp,   $t0, GREG (3)
	REG_L	$a0,   $t0, GREG (4)
	REG_L	$a1,   $t0, GREG (5)
	REG_L	$a2,   $t0, GREG (6)
	REG_L	$a3,   $t0, GREG (7)
	REG_L	$a4,   $t0, GREG (8)
	REG_L	$a5,   $t0, GREG (9)
	REG_L	$a6,   $t0, GREG (10)
	REG_L	$a7,   $t0, GREG (11)
	REG_L	$r21,  $t0, GREG (21)
	REG_L	$fp,   $t0, GREG (22)
	REG_L	$s0,   $t0, GREG (23)
	REG_L	$s1,   $t0, GREG (24)
	REG_L	$s2,   $t0, GREG (25)
	REG_L	$s3,   $t0, GREG (26)
	REG_L	$s4,   $t0, GREG (27)
	REG_L	$s5,   $t0, GREG (28)
	REG_L	$s6,   $t0, GREG (29)
	REG_L	$s7,   $t0, GREG (30)
	REG_L	$s8,   $t0, GREG (31)
	REG_L	$t1,   $t0, MCONTEXT_PC
	jr	$t1
END (__context_load)

/* Where a context from makecontext starts: the function is in $s1, uc_link in
   $s2, and the arguments and $sp are set up.  */
LEAF (__context_start)
	cfi_undefined (1)
	jirl	$ra, $s1, 0
	move	$a0, $s2
	b	__context_end
END (__context_start)
