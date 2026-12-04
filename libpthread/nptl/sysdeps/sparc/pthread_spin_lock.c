/* Copyright (C) 2003 Free Software Foundation, Inc.
   This file is part of the GNU C Library.
   Contributed by Jakub Jelinek <jakub@redhat.com>, 2003.

   The GNU C Library is free software; you can redistribute it and/or
   modify it under the terms of the GNU Lesser General Public
   License as published by the Free Software Foundation; either
   version 2.1 of the License, or (at your option) any later version.

   The GNU C Library is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
   Lesser General Public License for more details.

   You should have received a copy of the GNU Lesser General Public
   License along with the GNU C Library; if not, see
   <http://www.gnu.org/licenses/>.  */

#include "pthreadP.h"

int
pthread_spin_lock (pthread_spinlock_t *lock)
{
  int tmp;

  __asm__ __volatile__
    ("1: ldstub [%1], %0\n"
     "   orcc   %0, 0x0, %%g0\n"
     "   bne,a  2f\n"
     "   ldub   [%1], %0\n"
     ".subsection 2\n"
     "2: orcc   %0, 0x0, %%g0\n"
     "   bne,a  2b\n"
     "   ldub   [%1], %0\n"
     "   b,a    1b\n"
     ".previous\n"
#ifdef __arch64__
     "   membar #StoreLoad | #StoreStore\n"
#endif
     : "=&r" (tmp)
     : "r" (lock)
     : "memory", "cc");
  return 0;
}
