*&---------------------------------------------------------------------*
*& Report ZPP_P_IS_EMRI_CIKTISI
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zgz_pp_p_isemri.

INCLUDE zgz_pp_p_isemri_top.
INCLUDE zgz_pp_p_isemri_cls.
INCLUDE zgz_pp_p_isemri_sub.

INITIALIZATION.
  go_controller = cl_controller=>create_instance( ).

START-OF-SELECTION.
  go_controller->execute( iv_aufnr = p_aufnr ).
