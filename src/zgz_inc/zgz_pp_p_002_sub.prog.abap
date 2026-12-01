*&---------------------------------------------------------------------*
*& Include          ZGZ_PP_P_002_SUB
*&---------------------------------------------------------------------*

MODULE status OUTPUT.
  go_obj->pbo( sy-dynnr ).
ENDMODULE.

MODULE user_command INPUT.
  go_obj->pai( ).
ENDMODULE.
