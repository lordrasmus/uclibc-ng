/* Find the exception index table of the module containing an address.
   Copyright (C) 2005 Free Software Foundation, Inc.

   Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.  */

#include <stddef.h>
#include <link.h>
#include <unwind.h>

struct unw_eh_callback_data
{
  _Unwind_Ptr pc;
  _Unwind_Ptr exidx_start;
  int exidx_len;
};

/* The segments of a DSBT module are placed independently; the load map
   says where each one went.  */
static int
find_exidx_callback (struct dl_phdr_info *info, size_t size, void *ptr)
{
  struct unw_eh_callback_data *data = ptr;
  struct elf32_dsbt_loadmap *map = info->dlpi_addr.map;
  const ElfW(Phdr) *phdr;
  int i;

  if (map == NULL)
    return 0;

  for (i = 0; i < map->nsegs; i++)
    if (data->pc >= map->segs[i].addr
	&& data->pc < map->segs[i].addr + map->segs[i].p_memsz)
      break;
  if (i == map->nsegs)
    return 0;

  phdr = info->dlpi_phdr;
  for (i = info->dlpi_phnum; i > 0; i--, phdr++)
    if (phdr->p_type == PT_C6000_EXIDX)
      {
	data->exidx_start =
	  (_Unwind_Ptr) __RELOC_POINTER (phdr->p_vaddr, info->dlpi_addr);
	data->exidx_len = phdr->p_memsz;
      }

  return 1;
}

_Unwind_Ptr __gnu_Unwind_Find_exidx (_Unwind_Ptr pc, int *pcount);
_Unwind_Ptr __gnu_Unwind_Find_exidx (_Unwind_Ptr pc, int *pcount)
{
  struct unw_eh_callback_data data;

  data.pc = pc;
  data.exidx_start = 0;
  data.exidx_len = 0;
  if (dl_iterate_phdr (find_exidx_callback, &data) <= 0)
    return 0;

  *pcount = data.exidx_len / 8;
  return data.exidx_start;
}
