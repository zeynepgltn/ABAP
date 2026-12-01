*& Report ZGZ_PP_P_002
*& Title       : Üretim Sipariş Kokpiti
*&  MTO / MTS üretim emirlerinin hiyerarşik (BOM/Ağaç) yapıda
*&  listelenmesi, sıralama numaralarının (CY_SEQNR) toplu
*&  güncellenmesi ve VC bilgilerinin dinamik gösterimi.

REPORT zgz_pp_p_002 NO STANDARD PAGE HEADING.

INCLUDE zgz_pp_p_002_top.
INCLUDE zgz_pp_p_002_sub.
INCLUDE zgz_pp_p_002_cls.

INITIALIZATION.
  go_obj = cl_main=>create_instance( ).

AT SELECTION-SCREEN OUTPUT.
  go_obj->at_selection_screen_output( ).

START-OF-SELECTION.
  go_obj->run( ).
