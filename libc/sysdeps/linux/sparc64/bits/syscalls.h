/*
 * Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.
 * ported from GNU C Library
 */

/* Copyright (C) 2000-2017 Free Software Foundation, Inc.

The GNU C Library is free software; you can redistribute it and/or
modify it under the terms of the GNU Lesser General Public License as
published by the Free Software Foundation; either version 2.1 of the
License, or (at your option) any later version.

The GNU C Library is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
Lesser General Public License for more details.

You should have received a copy of the GNU Lesser General Public
License along with the GNU C Library; if not, see
<http://www.gnu.org/licenses/>.  */

#ifndef _BITS_SYSCALLS_H
#define _BITS_SYSCALLS_H
#ifndef _SYSCALL_H
# error "Never use <bits/syscalls.h> directly; include <sys/syscall.h> instead."
#endif

/* The headers number these, but a 64-bit task gets sys_nis_syscall for
   them (syscall.tbl lists them for 32-bit only).  Without the numbers,
   the callers take the replacements they have for other arches --
   pause() went out as syscall 29 and always failed with ENOSYS.  */
#undef __NR_execv
#undef __NR_pause
#undef __NR_sigpending
#undef __NR_sigaction
#undef __NR_sigsuspend
#undef __NR_readdir
#undef __NR_sigreturn
#undef __NR_sigprocmask
#undef __NR_nfsservctl

#ifndef __ASSEMBLER__

#define __SYSCALL_CLOBBERS						\
	"f0", "f1", "f2", "f3", "f4", "f5", "f6", "f7",			\
	"f8", "f9", "f10", "f11", "f12", "f13", "f14", "f15",		\
	"f16", "f17", "f18", "f19", "f20", "f21", "f22", "f23",		\
	"f24", "f25", "f26", "f27", "f28", "f29", "f30", "f31",		\
	"f32", "f34", "f36", "f38", "f40", "f42", "f44", "f46",		\
	"f48", "f50", "f52", "f54", "f56", "f58", "f60", "f62",		\
	"cc", "memory"

#define __SYSCALL_STRING						\
	"ta	0x6d;"							\
	"bcc,pt	%%xcc, 1f;"						\
	" mov	0, %%g1;"						\
	"sub	%%g0, %%o0, %%o0;"					\
	"mov	1, %%g1;"						\
	"1:"

/* All arguments are evaluated before any register is bound: an
   argument with a function call in it would clobber %g1 and %o0-%o5.  */
#define INTERNAL_SYSCALL_NCS(name, err, nr, args...)			\
({									\
	long __sc_name = (long) (name);					\
	LOAD_ARGS_##nr (args)						\
	register long __g1 __asm__ ("g1") = __sc_name;			\
	LOAD_REGS_##nr							\
	__asm__ __volatile__ (__SYSCALL_STRING				\
		: "=r" (__g1), ASM_O0_##nr (__o0)			\
		: "0" (__g1) ASM_ARGS_##nr				\
		: __SYSCALL_CLOBBERS);					\
	__o0;								\
})

#define INLINE_CLONE_SYSCALL(arg1,arg2,arg3,arg4,arg5)			\
({									\
	LOAD_ARGS_5 (arg1, arg2, arg3, arg4, arg5)			\
	register long __g1 __asm__ ("g1") = __NR_clone;			\
	LOAD_REGS_5							\
	__asm __volatile (__SYSCALL_STRING :				\
			  "=r" (__g1), "+r" (__o0), "+r" (__o1)	:	\
			  "0" (__g1), "r" (__o2), "r" (__o3),		\
			  "r" (__o4) :					\
			  __SYSCALL_CLOBBERS);				\
	if (INTERNAL_SYSCALL_ERROR_P (__o0, __g1))			\
	  {		     			       		   	\
	    __set_errno (INTERNAL_SYSCALL_ERRNO (__o0, __g1));		\
	    __o0 = -1L;			    				\
	  } 	      							\
	else								\
	  { 	      							\
	    __o0 &= (__o1 - 1);						\
	  } 	    	    						\
	__o0;								\
})

#define LOAD_ARGS_0()
#define LOAD_ARGS_1(a1)							\
	long __sc_a1 = (long) (a1);
#define LOAD_ARGS_2(a1, a2)						\
	LOAD_ARGS_1 (a1) long __sc_a2 = (long) (a2);
#define LOAD_ARGS_3(a1, a2, a3)						\
	LOAD_ARGS_2 (a1, a2) long __sc_a3 = (long) (a3);
#define LOAD_ARGS_4(a1, a2, a3, a4)					\
	LOAD_ARGS_3 (a1, a2, a3) long __sc_a4 = (long) (a4);
#define LOAD_ARGS_5(a1, a2, a3, a4, a5)					\
	LOAD_ARGS_4 (a1, a2, a3, a4) long __sc_a5 = (long) (a5);
#define LOAD_ARGS_6(a1, a2, a3, a4, a5, a6)				\
	LOAD_ARGS_5 (a1, a2, a3, a4, a5) long __sc_a6 = (long) (a6);

#define LOAD_REGS_0							\
	register long __o0 __asm__ ("o0");
#define LOAD_REGS_1							\
	register long __o0 __asm__ ("o0") = __sc_a1;
#define LOAD_REGS_2							\
	LOAD_REGS_1 register long __o1 __asm__ ("o1") = __sc_a2;
#define LOAD_REGS_3							\
	LOAD_REGS_2 register long __o2 __asm__ ("o2") = __sc_a3;
#define LOAD_REGS_4							\
	LOAD_REGS_3 register long __o3 __asm__ ("o3") = __sc_a4;
#define LOAD_REGS_5							\
	LOAD_REGS_4 register long __o4 __asm__ ("o4") = __sc_a5;
#define LOAD_REGS_6							\
	LOAD_REGS_5 register long __o5 __asm__ ("o5") = __sc_a6;

/* Without arguments %o0 is only an output.  */
#define ASM_O0_0	"=r"
#define ASM_O0_1	"+r"
#define ASM_O0_2	"+r"
#define ASM_O0_3	"+r"
#define ASM_O0_4	"+r"
#define ASM_O0_5	"+r"
#define ASM_O0_6	"+r"

#define ASM_ARGS_0
#define ASM_ARGS_1
#define ASM_ARGS_2	ASM_ARGS_1, "r" (__o1)
#define ASM_ARGS_3	ASM_ARGS_2, "r" (__o2)
#define ASM_ARGS_4	ASM_ARGS_3, "r" (__o3)
#define ASM_ARGS_5	ASM_ARGS_4, "r" (__o4)
#define ASM_ARGS_6	ASM_ARGS_5, "r" (__o5)

#endif /* __ASSEMBLER__ */
#endif /* _BITS_SYSCALLS_H */
