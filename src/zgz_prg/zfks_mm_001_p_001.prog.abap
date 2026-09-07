*&---------------------------------------------------------------------*
*& Report ZFKS_MM_001_P_001
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zfks_mm_001_p_001.

DATA:gv_txtdokumanstring TYPE string,
     gv_dokumanindex     TYPE /saptrx/index.

INCLUDE zfks_mm_001_p_001_top.
INCLUDE zfks_mm_001_p_001_cls.
INCLUDE zfks_mm_001_p_001_sub.

INITIALIZATION.
  go_obj = cl_main=>create_instance( ).

AT SELECTION-SCREEN.
  go_obj->set_seltab( sy-repid ).

AT SELECTION-SCREEN OUTPUT.
  go_obj->at_selection_screen_output( ).

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_submi.
  go_obj->at_selection_screen_valreq( ).

START-OF-SELECTION.
  go_obj->run( ).
