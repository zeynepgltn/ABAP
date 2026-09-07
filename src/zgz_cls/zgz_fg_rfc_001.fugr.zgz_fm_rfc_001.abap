FUNCTION ZGZ_FM_RFC_001.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(IV_MATNR) TYPE  MATNR OPTIONAL
*"  EXPORTING
*"     VALUE(EV_MAKTX) TYPE  MAKTX
*"     VALUE(EV_MTART) TYPE  MTART
*"     VALUE(EV_SUCCESS) TYPE  XFELD
*"----------------------------------------------------------------------

SELECT SINGLE maktx FROM makt
    INTO ev_maktx
    WHERE matnr = iv_matnr
      AND spras = 'TR'.

  SELECT SINGLE mtart FROM mara
    INTO ev_mtart
    WHERE matnr = iv_matnr.
ENDFUNCTION.
