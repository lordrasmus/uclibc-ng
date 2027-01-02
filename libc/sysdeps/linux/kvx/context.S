/*
 * Context functions, the part in assembly.
 *
 * This file is subject to the terms and conditions of the GNU General Public
 * License. See the file "COPYING" in the main directory of this archive for
 * more details.
 *
 * Copyright (C) 2025 Kalray Inc.
 * Author(s): Julian Vetter <jvetter@kalrayinc.com>
 */

#include <sysdep.h>
#include "ucontext_i.h"

	.hidden	__getcontext
	.hidden	__context_switch
	.hidden	__context_load
	.hidden	__context_start
	.hidden	__context_end

	.text
/* int getcontext (ucontext_t *oucp) is swapcontext without a ucp.  */
ENTRY(__getcontext)
	make $r1 = 0
	;;
/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */
	.weak	swapcontext
	.type	swapcontext, @function
swapcontext:
	/* Save callee saved registers ($r14, $r18 - $r31)
	 * and some special registers */

	/* Save the entire occtuple, although we only need $sp and $r14 */
	so MCONTEXT_Q12[$r0] = $r12r13r14r15
	get $r4 = $lc
	;;
	/* Don't need to save veneer registers $r16 and $r17 */
	sq (MCONTEXT_Q16 + 16)[$r0] = $r18r19
	get $r5 = $le
	;;
	so MCONTEXT_Q20[$r0] = $r20r21r22r23
	get $r6 = $ls
	;;
	so MCONTEXT_Q24[$r0] = $r24r25r26r27
	get $r7 = $ra
	;;
	so MCONTEXT_Q28[$r0] = $r28r29r30r31
	get $r8 = $cs
	;;
	so MCONTEXT_LC_LE_LS_RA[$r0] = $r4r5r6r7
	make $r9 = 0
	;;
	sd MCONTEXT_CS_SPC[$r0] = $r8
	;;
	/* When the context is resumed, the function returns 0. */
	sd MCONTEXT_Q0[$r0] = $r9
	goto __context_switch
	;;
END(__getcontext)
weak_alias (__getcontext, getcontext)

/* void __context_load (const ucontext_t *ucp) */
ENTRY(__context_load)
	copyd $r16 = $r0
	;;
	/* Restore callee saved registers */
	lq $r18r19 = (MCONTEXT_Q16 + 16)[$r16]
	;;
	/* Setup $r20, $r21 for the __context_start to work */
	lo $r20r21r22r23 = MCONTEXT_Q20[$r16]
	;;
	lo $r24r25r26r27 = MCONTEXT_Q24[$r16]
	;;
	lo $r28r29r30r31 = MCONTEXT_Q28[$r16]
	;;
	/* Restore special registers */
	lo $r40r41r42r43 = MCONTEXT_LC_LE_LS_RA[$r16]
	;;
	/* Now load argument registers */
	lo $r0r1r2r3 = MCONTEXT_Q0[$r16]
	set $lc = $r40
	;;
	lo $r4r5r6r7 = MCONTEXT_Q4[$r16]
	set $le = $r41
	;;
	lo $r8r9r10r11 = MCONTEXT_Q8[$r16]
	set $ls = $r42
	;;
	/* Restore $sp */
	ld $r12 = MCONTEXT_Q12[$r16]
	/* Restore $ra which points to the $ra set by __getcontext or
	 * to __context_start if makecontext was called in between */
	set $ra = $r43
	;;
	ld $r40 = MCONTEXT_CS_SPC[$r16]
	;;
	ld $r14 = (MCONTEXT_Q12 + 16)[$r16]
	set $cs = $r40
	;;
	ret
	;;
END(__context_load)

/* Where a context from makecontext starts: the function is in $r21, uc_link
 * in $r20, and the arguments and $sp are set up. */
ENTRY(__context_start)
	icall $r21
	;;
	copyd $r0 = $r20
	goto __context_end
	;;
END(__context_start)
