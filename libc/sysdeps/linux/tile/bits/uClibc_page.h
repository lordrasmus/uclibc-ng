/* Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

/* Supply an architecture specific value for PAGE_SIZE and friends.  */

#ifndef _UCLIBC_PAGE_H
#define _UCLIBC_PAGE_H

/* TILE-Gx kernels have 16K or 64K pages, default is 64K.  */
#define PAGE_SHIFT	16

/* No PAGE_SIZE for programs: it would be wrong on 16K kernels.  */
#define __UCLIBC_PAGE_SIZE_VARIES__ 1

#endif /* _UCLIBC_PAGE_H */
