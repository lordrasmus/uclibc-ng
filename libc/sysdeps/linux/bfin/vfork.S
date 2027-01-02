/*
 * Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.
 */

#include <sys/syscall.h>

.text
.global ___vfork
.hidden ___vfork
.type  ___vfork,STT_FUNC;
.align 4
___vfork:
       p0 = __NR_vfork;
       excpt 0;
       r1 = -4096 (x);
       cc = r0 <= r1 (iu);
       if !cc jump .Lerror;
       rts;

       /* No child, so the stack may be used.  */
.Lerror:
       r0 = -r0;
       [--sp] = rets;
       [--sp] = r0;
       sp += -12;
       call ___errno_location;
       sp += 12;
       p0 = r0;
       r1 = [sp++];
       [p0] = r1;
       rets = [sp++];
       r0 = -1 (x);
       rts;
.size ___vfork,.-___vfork
weak_alias(__vfork,vfork)
libc_hidden_weak(vfork)
