class ZGZ_CL_001 definition
  public
  final
  create public .

public section.

  interfaces ZGZ_IF_001 .

  types NUMBER_TYP type INT4 .

  constants CV_NUMBER type NUMBER_TYP value 54 ##NO_TEXT.

  methods SUM_NUMBERS
    importing
      value(IV_NUM1) type INT4 optional
      value(IV_NUM2) type INT4 optional
    exporting
      !EV_RESULT type INT4 .
protected section.
private section.

  class-methods SUM_NUMBER .
ENDCLASS.



CLASS ZGZ_CL_001 IMPLEMENTATION.


  method SUM_NUMBER.
  endmethod.


  method SUM_NUMBERS.
    ev_result = iv_num1 + iv_num2 + cv_number.
  endmethod.
ENDCLASS.
