/*
 * Lazy binding trampolines for sparc64
 * Ported from GNU libc
 * Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.
 */

/* Copyright (C) 1997-2025 Free Software Foundation, Inc.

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

/* .PLT0 and .PLT1 load the address of one of these into %g5 and enter
   it with "jmpl %g5, %g4", so %g4 is the address of that jmpl, 24 bytes
   into the PLT entry.  INIT_GOT has put the struct elf_resolve * at
   .PLT2.  The arguments of the real call are in %o0-%o5 and on the
   stack, %o7 is the return address into the caller: a new register
   window keeps them, and the restore in the delay slot of the jump to
   the function brings them back.  */

	.text
	.align	32

/* Entries .PLT4 to .PLT32767 are
	sethi	(. - .PLT0), %g1
	ba,a,pt	%xcc, .PLT1
   so %g1 is the PLT index << 15, and the R_SPARC_JMP_SLOT reloc is
   number index - 4 in .rela.plt.  %g4 is .PLT1 + 24.  */
	.globl	_dl_linux_resolve_1
	.hidden	_dl_linux_resolve_1
	.type	_dl_linux_resolve_1, @function
_dl_linux_resolve_1:
	save	%sp, -192, %sp
	srlx	%g1, 12, %o1		/* index * 8 */
	ldx	[%g4 + 8], %o0		/* .PLT2 */
	add	%o1, %o1, %o3		/* index * 16 */
	sub	%o1, 96, %o1		/* index * 8 - 4 * 24 */
	call	_dl_linux_resolver
	 add	%o1, %o3, %o1		/* (index - 4) * 24 */
	jmp	%o0
	 restore
	.size	_dl_linux_resolve_1, . - _dl_linux_resolve_1

/* Entries .PLT32768 and up come in blocks of 160: 160 sequences of six
   instructions, then 160 pointers.  The sequence ends in
	jmpl	%o7 + %g1, %g1
   to .PLT0, so %g1 is the address of that jmpl, 16 bytes into its
   sequence, and %g4 is .PLT0 + 24.  */
	.globl	_dl_linux_resolve_0
	.hidden	_dl_linux_resolve_0
	.type	_dl_linux_resolve_0, @function
_dl_linux_resolve_0:
	save	%sp, -192, %sp
	sub	%g1, %g4, %l0		/* offset in .plt - 8 */
	sethi	%hi(32768 * 32 - 8), %l1
	or	%l1, %lo(32768 * 32 - 8), %l1
	sub	%l0, %l1, %l0		/* offset past .PLT32767 */
	sethi	%hi(160 * 32), %l1	/* bytes in a block */
	udivx	%l0, %l1, %l2		/* block */
	mulx	%l2, %l1, %l3
	sub	%l0, %l3, %l0		/* offset in the block */
	udivx	%l0, 24, %l0		/* sequence in the block */
	mulx	%l2, 160, %l2
	add	%l2, %l0, %l0
	sethi	%hi(32768 - 4), %l1
	or	%l1, %lo(32768 - 4), %l1
	add	%l0, %l1, %l0		/* PLT index - 4 */
	ldx	[%g4 + 40], %o0		/* .PLT2 */
	call	_dl_linux_resolver
	 mulx	%l0, 24, %o1
	jmp	%o0
	 restore
	.size	_dl_linux_resolve_0, . - _dl_linux_resolve_0
