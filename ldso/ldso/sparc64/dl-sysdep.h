/*
 * Various assembly language/system dependent hacks that are required
 * so that we can minimize the amount of platform specific code.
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

/* Define this if the system uses RELOCA.  */
#define ELF_USES_RELOCA

#include <elf.h>
#include <link.h>

/* Here we define the magic numbers that this dynamic loader should accept */
#define MAGIC1 EM_SPARCV9
#undef  MAGIC2

/* Used for error messages */
#define ELF_TARGET "sparc64"

/* binutils counts .rela.plt in DT_RELASZ too, at its end.  */
#define ELF_MACHINE_PLTREL_OVERLAP 1

/* DT_PLTGOT points at .plt, whose first four entries binutils leaves
   zero.  INIT_GOT puts the jumps to the lazy binding trampolines into
   .PLT0 and .PLT1 and the struct elf_resolve * at .PLT2.  */
struct elf_resolve;
extern void _dl_sparc64_init_plt(unsigned long *plt, struct elf_resolve *tpnt);
#define INIT_GOT(GOT_BASE, MODULE) _dl_sparc64_init_plt(GOT_BASE, MODULE)

unsigned long _dl_linux_resolver(struct elf_resolve *tpnt, int reloc_entry);

#define ELF_MACHINE_JMP_SLOT R_SPARC_JMP_SLOT

/* The low 8 bits of the type of an ELF64 sparc reloc are the type, the
   upper 24 bits are extra data, used by R_SPARC_OLO10 only.  */
#define SPARC64_R_TYPE(info)	(ELF64_R_TYPE(info) & 0xff)
#define SPARC64_R_DATA(info)	\
	((Elf64_Sxword) ((ELF64_R_TYPE(info) >> 8) ^ 0x800000) - 0x800000)

/* ELF_RTYPE_CLASS_PLT iff TYPE describes relocation of a PLT entry or
   TLS variable, so undefined references should not be allowed to
   define the value.
   ELF_RTYPE_CLASS_COPY iff TYPE should not be allowed to resolve to one
   of the main executable's symbols, as for a COPY reloc.  */
#define elf_machine_type_class(type)                           \
  ((ELF_RTYPE_CLASS_PLT * ((type) == ELF_MACHINE_JMP_SLOT      \
     || (type) == R_SPARC_TLS_DTPMOD64                         \
     || (type) == R_SPARC_TLS_DTPOFF64                         \
     || (type) == R_SPARC_TLS_TPOFF64))                        \
   | (ELF_RTYPE_CLASS_COPY * ((type) == R_SPARC_COPY)))

/* We have to do this because elf_machine_{dynamic,load_address} can be
   invoked from functions that have no GOT references, and thus the
   compiler has no obligation to load the PIC register.  */
#define LOAD_PIC_REG(PIC_REG)					\
do {								\
	register Elf64_Addr pc __asm__("o7");			\
	__asm__("sethi %%hi(_GLOBAL_OFFSET_TABLE_-4), %1\n\t"	\
		"call 1f\n\t"					\
		" add %1, %%lo(_GLOBAL_OFFSET_TABLE_+4), %1\n"	\
		"1:\tadd %1, %0, %1"				\
		: "=r" (pc), "=r" (PIC_REG));			\
} while (0)

/* Return the link-time address of _DYNAMIC.  Conveniently, this is the
   first element of the GOT, which binutils fills in and the loader does
   not relocate.  */
static __always_inline Elf64_Addr
elf_machine_dynamic(void)
{
	register Elf64_Addr *got __asm__("%l7");

	LOAD_PIC_REG(got);

	return *got;
}

/* Return the run-time load address of the shared object.  This runs
   before the loader has relocated itself, so take everything from
   pc-relative code: the GOT, and two calls whose displacements give
   _DYNAMIC - _GLOBAL_OFFSET_TABLE_.  */
static __always_inline Elf64_Addr
elf_machine_load_address(void)
{
	register Elf32_Addr *pc __asm__("%o7");
	register Elf64_Addr *got __asm__("%l7");

	__asm__("sethi %%hi(_GLOBAL_OFFSET_TABLE_-4), %1\n\t"
		"call 1f\n\t"
		" add %1, %%lo(_GLOBAL_OFFSET_TABLE_+4), %1\n\t"
		"call _DYNAMIC\n\t"
		"call _GLOBAL_OFFSET_TABLE_\n"
		"1:\tadd %1, %0, %1\n\t"
		: "=r" (pc), "=r" (got));

	/* got is now l_addr + _GLOBAL_OFFSET_TABLE_
	   *got is _DYNAMIC
	   pc[2]*4 is l_addr + _DYNAMIC - (long)pc - 8
	   pc[3]*4 is l_addr + _GLOBAL_OFFSET_TABLE_ - (long)pc - 12  */
	return (Elf64_Addr) got - *got
		+ (Elf32_Sword) ((pc[2] - pc[3]) * 4) - 4;
}

static __always_inline void
elf_machine_relative(Elf64_Addr load_off, const Elf64_Addr rel_addr,
		     Elf64_Word relative_count)
{
	Elf64_Rela *rpnt = (Elf64_Rela *) rel_addr;

	--rpnt;
	do {
		Elf64_Addr *const reloc_addr = (void *) (load_off + (++rpnt)->r_offset);

		*reloc_addr = load_off + rpnt->r_addend;
	} while (--relative_count);
}
