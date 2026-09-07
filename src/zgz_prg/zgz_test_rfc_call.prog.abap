*&---------------------------------------------------------------------*
*& Report ZGZ_TEST_RFC_CALL
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zgz_test_rfc_call.

DATA: lv_maktx TYPE maktx,
      lv_mtart TYPE mtart.

CALL FUNCTION 'ZGZ_FM_RFC_001'
  DESTINATION 'CLIENT_200'
  EXPORTING
    iv_matnr = '000000000100000005'   " test malzeme kodu
  IMPORTING
    ev_maktx              = lv_maktx
    ev_mtart              = lv_mtart
  EXCEPTIONS
    system_failure        = 1 MESSAGE lv_maktx
    communication_failure = 2 MESSAGE lv_maktx
    OTHERS                = 3.

IF sy-subrc <> 0.
  WRITE: / 'Hata:', sy-subrc.
ELSE.
  WRITE: / 'Malzeme Açıklaması:', lv_maktx.
  WRITE: / 'Malzeme Türü:', lv_mtart.
ENDIF.
