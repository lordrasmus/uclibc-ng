/*
 * Copyright (C) 2016 Andes Technology, Inc.
 * Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.
 */

/* Also define the asm-generic guard so the kernel's posix_types.h is
   skipped and our definitions win (see csky/riscv/aarch64). */
#if !defined(__ARCH_NDS32_POSIX_TYPES_H) || !defined(__ASM_GENERIC_POSIX_TYPES_H)
#define __ARCH_NDS32_POSIX_TYPES_H
#define __ASM_GENERIC_POSIX_TYPES_H

/*
 * This file is generally used by user-level software, so you need to
 * be a little careful about namespace pollution etc.  Also, we cannot
 * assume GCC is being used.
 */

#include <linux/version.h>

/* Mainline (nds32 came with 4.17) has the asm-generic types, the Andes BSP
   kernels before it the 16-bit ones. */
#if LINUX_VERSION_CODE >= KERNEL_VERSION(4, 17, 0)
typedef unsigned int		__kernel_mode_t;
typedef unsigned int		__kernel_uid_t;
typedef unsigned int		__kernel_gid_t;
#else
typedef unsigned short		__kernel_mode_t;
typedef unsigned short		__kernel_uid_t;
typedef unsigned short		__kernel_gid_t;
#endif
typedef unsigned short		__kernel_dev_t;
typedef unsigned long		__kernel_ino_t;
typedef unsigned short		__kernel_nlink_t;
typedef long			__kernel_off_t;
typedef int			__kernel_pid_t;
typedef unsigned short		__kernel_ipc_pid_t;
typedef unsigned int		__kernel_size_t;
typedef int			__kernel_ssize_t;
typedef int			__kernel_ptrdiff_t;
typedef long			__kernel_time_t;
typedef long			__kernel_suseconds_t;
typedef long			__kernel_clock_t;
typedef int			__kernel_daddr_t;
typedef char *			__kernel_caddr_t;
typedef unsigned short		__kernel_uid16_t;
typedef unsigned short		__kernel_gid16_t;
typedef unsigned int		__kernel_uid32_t;
typedef unsigned int		__kernel_gid32_t;

typedef unsigned short		__kernel_old_uid_t;
typedef unsigned short		__kernel_old_gid_t;
typedef __kernel_dev_t		__kernel_old_dev_t;
typedef long			__kernel_long_t;
typedef unsigned long		__kernel_ulong_t;
__extension__ typedef long long	__kernel_loff_t;

typedef struct {
#ifdef __USE_ALL
	int val[2];
#else
	int __val[2];
#endif
} __kernel_fsid_t;

#endif /* __ARCH_NDS32_POSIX_TYPES_H */
