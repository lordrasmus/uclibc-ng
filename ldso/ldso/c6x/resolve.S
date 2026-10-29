;;
;;  Copyright (C) 2010 Texas Instruments Incorporated
;;  Mark Salter <msalter@redhat.com>
;;
;;  Licensed under the LGPL v2.1, see the file COPYING.LIB in this tarball.
;;

;;      The function below is tail-called by resolver stubs when a
;; 	lazily-bound function is called.  It must preserve all
;; 	registers that could be used to pass arguments to the actual
;; 	function.

;; 	_dl_linux_resolver() figures out where the jump symbol is
;; 	_really_ supposed to have jumped to and returns that to us.
;; 	Once we have that, we prepare to tail-call the actual
;; 	function, clean up after ourselves, restoring the original
;; 	arguments, then jump to the fixed up address.  */

; resolver stub - called from PLT to resolve target address and update GOT
;
;   B0        : reloc offset (bytes from DT_RELPLT)
;   B1        : module pointer, loaded from GOT[1]
;   DP        : caller's DP
;   A4,B4, etc: callee's arguments
;   B3        : return address

	.text
	.align 5
	.global	_dl_linux_resolve
_dl_linux_resolve:
	stw .d2t2	B14, *B15--[2]
	stdw .d2t1	A15:A14, *B15--
	stdw .d2t2	B13:B12, *B15--
	stdw .d2t1	A13:A12, *B15--
	stdw .d2t2	B11:B10, *B15--
	stdw .d2t1	A11:A10, *B15--
	stdw .d2t2	B9:B8, *B15--
	stdw .d2t1	A9:A8, *B15--
	stdw .d2t2	B7:B6, *B15--
	stdw .d2t1	A7:A6, *B15--
	stdw .d2t2	B5:B4, *B15--
	stdw .d2t1	A5:A4, *B15--
	stdw .d2t2	B3:B2, *B15--
	stdw .d2t1	A3:A2, *B15--
	; __c6xabi_get_tp may be called through the PLT and must not
	; change more than A4: keep what the resolver may use as well
	stdw .d2t1	A1:A0, *B15--
	stdw .d2t1	A17:A16, *B15--
	stdw .d2t1	A19:A18, *B15--
	stdw .d2t1	A21:A20, *B15--
	stdw .d2t1	A23:A22, *B15--
	stdw .d2t1	A25:A24, *B15--
	stdw .d2t1	A27:A26, *B15--
	stdw .d2t1	A29:A28, *B15--
	stdw .d2t1	A31:A30, *B15--
	stdw .d2t2	B17:B16, *B15--
	stdw .d2t2	B19:B18, *B15--
	stdw .d2t2	B21:B20, *B15--
	stdw .d2t2	B23:B22, *B15--
	stdw .d2t2	B25:B24, *B15--
	stdw .d2t2	B27:B26, *B15--
	stdw .d2t2	B29:B28, *B15--
	stdw .d2t2	B31:B30, *B15--

	; call lookup routine
	MV .S1X		B1, A4		; arg 1: module id
||	MV .S2		B0,B4		; arg 2: reloc offset
	CALLP .S2	_dl_linux_resolver, B3	; returns &f in A4
	MV .S2X		A4,B0            ; &f

	lddw .d2t2	*++B15, B31:B30
	lddw .d2t2	*++B15, B29:B28
	lddw .d2t2	*++B15, B27:B26
	lddw .d2t2	*++B15, B25:B24
	lddw .d2t2	*++B15, B23:B22
	lddw .d2t2	*++B15, B21:B20
	lddw .d2t2	*++B15, B19:B18
	lddw .d2t2	*++B15, B17:B16
	lddw .d2t1	*++B15, A31:A30
	lddw .d2t1	*++B15, A29:A28
	lddw .d2t1	*++B15, A27:A26
	lddw .d2t1	*++B15, A25:A24
	lddw .d2t1	*++B15, A23:A22
	lddw .d2t1	*++B15, A21:A20
	lddw .d2t1	*++B15, A19:A18
	lddw .d2t1	*++B15, A17:A16
	lddw .d2t1	*++B15, A1:A0
	lddw .d2t1	*++B15, A3:A2
	lddw .d2t2	*++B15, B3:B2
	lddw .d2t1	*++B15, A5:A4
	lddw .d2t2	*++B15, B5:B4
	lddw .d2t1	*++B15, A7:A6
	lddw .d2t2	*++B15, B7:B6
	lddw .d2t1	*++B15, A9:A8
	lddw .d2t2	*++B15, B9:B8
	lddw .d2t1	*++B15, A11:A10
	lddw .d2t2	*++B15, B11:B10
	lddw .d2t1	*++B15, A13:A12
	lddw .d2t2	*++B15, B13:B12
	lddw .d2t1	*++B15, A15:A14
	ldw .d2t2	*++B15[2], B14

	B .S2		B0               ; tail-call f
	NOP		5
