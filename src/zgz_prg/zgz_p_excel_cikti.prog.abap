*&---------------------------------------------------------------------*
*& Report ZGZ_P_EXCEL_CIKTI
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zgz_p_excel_cikti NO STANDARD PAGE HEADING.

INCLUDE zgz_p_excel_cikti_top.
INCLUDE zgz_p_excel_cikti_sub.
INCLUDE zgz_p_excel_cikti_cls.

START-OF-SELECTION.
  go_main = lcl_main=>create_instance( ).
  go_main->run( ).
