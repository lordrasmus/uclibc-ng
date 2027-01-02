/*
 * Context functions, the part in assembly.
 *
 * Copyright (C) 2016-2017 Andes Technology, Inc.
 * Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.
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
ENTRY (__getcontext)
	move	$r1, 0
/* int swapcontext (ucontext_t *oucp, const ucontext_t *ucp) */
	.weak	swapcontext
	.type	swapcontext, @function
swapcontext:
	swi	$lp, [$r0 + UCONTEXT_PC]
	addi	$r15, $r0, UCONTEXT_GREGS
	xor	$r4, $r4, $r4
	smw.bim	$r4, [$r15], $r4	/* The value to return: 0.  */
	smw.bim	$r1, [$r15], $r14
	addi	$r15, $r15, 4
	smw.bim	$r16, [$r15], $r25, #0xf
#ifdef __NDS32_ABI_2FP_PLUS__
	addi	$r2, $r0, UCONTEXT_FDREGS
	fmfcfg	$r3
	slli	$r3, $r3, #28
	srli	$r3, $r3, #30	/* How many registers: $fpcfg.freg.  */
	beqz	$r3, .Lsave0
	xori	$r15, $r3, #0b10
	beqz	$r15, .Lsave2
	srli	$r3, $r3, #0b01
	beqz	$r3, .Lsave1
.Lsave3:
	fsdi $fd31, [$r2 + 248]
	fsdi $fd30, [$r2 + 240]
	fsdi $fd29, [$r2 + 232]
	fsdi $fd28, [$r2 + 224]
	fsdi $fd27, [$r2 + 216]
	fsdi $fd26, [$r2 + 208]
	fsdi $fd25, [$r2 + 200]
	fsdi $fd24, [$r2 + 192]
.Lsave2:
	fsdi $fd10, [$r2 + 80]
	fsdi $fd9, [$r2 + 72]
	fsdi $fd8, [$r2 + 64]
.Lsave1:
	fsdi $fd7, [$r2 + 56]
	fsdi $fd6, [$r2 + 48]
	fsdi $fd5, [$r2 + 40]
	fsdi $fd4, [$r2 + 32]
.Lsave0:
	fsdi $fd3, [$r2 + 24]
	/* $fpcsr */
	fmfcsr $r4
	swi $r4, [$r2 + 0x100]
#endif
	j	__context_switch
END (__getcontext)
weak_alias (__getcontext, getcontext)

/* void __context_load (const ucontext_t *ucp)
   Without $r25: that is the thread pointer, it belongs to the thread.  */
ENTRY (__context_load)
#ifdef __NDS32_ABI_2FP_PLUS__
	addi	$r2, $r0, UCONTEXT_FDREGS
	fmfcfg	$r3
	slli	$r3, $r3, #28
	srli	$r3, $r3, #30	/* How many registers: $fpcfg.freg.  */
	beqz	$r3, .Lload0
	xori	$r15, $r3, #0b10
	beqz	$r15, .Lload2
	srli	$r3, $r3, #0b01
	beqz	$r3, .Lload1
.Lload3:
	fldi $fd31, [$r2 + 248]
	fldi $fd30, [$r2 + 240]
	fldi $fd29, [$r2 + 232]
	fldi $fd28, [$r2 + 224]
	fldi $fd27, [$r2 + 216]
	fldi $fd26, [$r2 + 208]
	fldi $fd25, [$r2 + 200]
	fldi $fd24, [$r2 + 192]
.Lload2:
	fldi $fd10, [$r2 + 80]
	fldi $fd9, [$r2 + 72]
	fldi $fd8, [$r2 + 64]
.Lload1:
	fldi $fd7, [$r2 + 56]
	fldi $fd6, [$r2 + 48]
	fldi $fd5, [$r2 + 40]
	fldi $fd4, [$r2 + 32]
.Lload0:
	fldi $fd3, [$r2 + 24]
	/* $fpcsr */
	lwi $r1, [$r2 + 0x100]
	fmtcsr $r1
#endif
	addi	$r15, $r0, UCONTEXT_GREGS + 4
	lmw.bim	$r1, [$r15], $r14
	addi	$r15, $r15, 4
	lmw.bim	$r16, [$r15], $r24, #0
	addi	$r15, $r15, 4
	lmw.bim	$sp, [$r15], $sp, #0xf
	lwi	$r15, [$r0 + UCONTEXT_PC]
	lwi	$r0, [$r0 + UCONTEXT_GREGS]
	jr	$r15
END (__context_load)

/* Where a context from makecontext starts: the function is in $r7, uc_link in
   $r6, and the arguments and $sp are set up.  */
ENTRY (__context_start)
	cfi_undefined (lp)
	jral	$r7
	move	$r0, $r6
	j	__context_end
END (__context_start)
