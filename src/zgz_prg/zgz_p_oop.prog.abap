*&---------------------------------------------------------------------*
*& Report ZGZ_P_OOP
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zgz_p_oop.

INCLUDE zgz_p_oop_top.
INCLUDE zgz_p_oop_cls.

START-OF-SELECTION.
  CREATE OBJECT go_cat.
  CREATE OBJECT go_main.

*  WRITE: / 'Bacak Sayisi:', go_cat->get_number_of_legs( ),
*         / 'Kol Sayisi:  ', go_cat->get_number_of_arms( ).
  go_main->play( io_animal = go_cat ).
