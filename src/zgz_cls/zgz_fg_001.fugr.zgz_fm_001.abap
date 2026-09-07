FUNCTION zgz_fm_001.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(IV_BELNR) TYPE  BELNR_D
*"  TABLES
*"      ETT_BELGE TYPE  ZGZ_TT_BELGEB OPTIONAL
*"  EXCEPTIONS
*"      KAYIT_BULUNAMADI
*"----------------------------------------------------------------------

  DATA: gt_t TYPE TABLE OF zgz_s_belge.

  CLEAR:  ett_belge[].

  SELECT b~bukrs,
      b~gjahr,
      l~name1,
      a~street,
      a~city1,
      a~city2,
      l~stcd1,
      l~stcd2,
      b~belnr,
      b~bldat,
      bs~buzei,
      bs~shkzg,
      bs~wrbtr,
      b~waers,
      bs~sgtxt
 FROM bkpf AS b
 INNER JOIN bseg AS bs
   ON  b~bukrs = bs~bukrs
 LEFT JOIN lfa1 AS l
   ON l~lifnr = bs~kunnr
 LEFT JOIN adrc AS a
 ON a~addrnumber = l~adrnr
 WHERE b~belnr = @iv_belnr
 INTO TABLE @ett_belge.

  IF sy-subrc <> 0.
    RAISE kayit_bulunamadi.
  ENDIF.
ENDFUNCTION.
