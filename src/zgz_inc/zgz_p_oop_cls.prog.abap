*&---------------------------------------------------------------------*
*& Include          ZGZ_P_OOP_CLS
*&---------------------------------------------------------------------*
CLASS lcl_animal IMPLEMENTATION.
*  METHOD get_number_of_legs.
*    rv_legs = mv_legs.
*  ENDMETHOD.

  METHOD get_number_of_arms.
    rv_arms = mv_arms.
  ENDMETHOD.
ENDCLASS.


*CLASS lcl_cat IMPLEMENTATION.
*  METHOD constructor.
*    super->constructor( ).
*    mv_legs = 4.
*    mv_arms = 0.
*
*    lif_animal~mv_legs2 = 4.
*    lif_animal~mv_arms2 = 4.
*  ENDMETHOD.
*
*  METHOD lif_animal~get_number_of_arms.
*    rv_arms = lif_animal~mv_arms2.
*  ENDMETHOD.
*
*  METHOD lif_animal~get_number_of_legs.
*    rv_legs = lif_animal~mv_legs2.
*  ENDMETHOD.
*
*  METHOD get_number_of_legs.
*    rv_legs = mv_legs.
*  ENDMETHOD.
*ENDCLASS.

CLASS lcl_dog IMPLEMENTATION.
  METHOD get_type.
    WRITE: 'DOG'.
  ENDMETHOD.

  METHOD speak.
    WRITE: 'BARK'.
  ENDMETHOD.
ENDCLASS.


CLASS lcl_cat IMPLEMENTATION.
  METHOD get_type.
    WRITE: 'CAT'.
  ENDMETHOD.

  METHOD speak.
    WRITE: 'EOW'.
  ENDMETHOD.
ENDCLASS.


CLASS lcl_main IMPLEMENTATION.
  METHOD play.
    WRITE: 'The'.
    io_animal->get_type( ).

    WRITE: 'says'.
    io_animal->speak( ).

    NEW-LINE.
  ENDMETHOD.
ENDCLASS.
