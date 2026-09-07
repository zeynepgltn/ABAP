FUNCTION zgz_fm_malzeme.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(IT_MATNR) TYPE  ZGZ_TT_MATNR
*"  EXPORTING
*"     VALUE(ET_STATUS) TYPE  ZGZ_TT_CHECKED_MATNR
*"----------------------------------------------------------------------

  DATA: lt_mara    TYPE TABLE OF mara,
        ls_mara    TYPE mara,
        ls_matnr   TYPE zgz_s_matnr,
        ls_checked TYPE zgz_s_checked_matnr.

  IF it_matnr IS NOT INITIAL.
    SELECT * FROM mara
      INTO TABLE lt_mara
      FOR ALL ENTRIES IN it_matnr
      WHERE matnr EQ it_matnr-matnr.

    LOOP AT it_matnr INTO ls_matnr.
      ls_checked-matnr = ls_matnr-matnr.
      READ TABLE lt_mara INTO ls_mara WITH KEY matnr = ls_matnr-matnr.
      IF sy-subrc EQ 0.
        ls_checked-status = 'VAR'.
      ELSE.
        ls_checked-status = 'YOK'.
      ENDIF.
      APPEND ls_checked TO et_status.
    ENDLOOP.
  ENDIF.

ENDFUNCTION.
