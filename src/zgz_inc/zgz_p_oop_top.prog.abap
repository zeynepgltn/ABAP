*&---------------------------------------------------------------------*
*& Include          ZGZ_P_OOP_TOP
*&---------------------------------------------------------------------*
CLASS: lcl_animal DEFINITION DEFERRED,
       lcl_cat    DEFINITION DEFERRED,
       lcl_main DEFINITION DEFERRED.

DATA: go_animal TYPE REF TO lcl_animal,
      go_cat    TYPE REF TO lcl_cat,
      go_main TYPE REF TO lcl_main.

"INTERFACE
INTERFACE lif_animal.
  METHODS:
    get_number_of_arms RETURNING VALUE(rv_arms) TYPE i,
    get_number_of_legs RETURNING VALUE(rv_legs) TYPE i.

  DATA: mv_legs2 TYPE i,
        mv_arms2 TYPE i.
ENDINTERFACE.

"ABSTRACT
CLASS lcl_animal DEFINITION ABSTRACT.
  PUBLIC SECTION.
    METHODS:
      get_number_of_legs ABSTRACT RETURNING VALUE(rv_legs) TYPE i,
      get_number_of_arms RETURNING VALUE(rv_arms) TYPE i.

    DATA: mv_legs TYPE i,
          mv_arms TYPE i.
ENDCLASS.


*CLASS lcl_cat DEFINITION INHERITING FROM lcl_animal.
*  PUBLIC SECTION.
*    METHODS:
*      constructor,
*      get_number_of_legs REDEFINITION.
*
*    INTERFACES lif_animal.
*ENDCLASS.

*CLASS lcl_animal2 DEFINITION ABSTRACT.
*  PUBLIC SECTION.
*    METHODS:
*      get_type ABSTRACT,
*      speak ABSTRACT.
*ENDCLASS.


CLASS lcl_animal2 DEFINITION ABSTRACT.
  PUBLIC SECTION.
    METHODS:
      get_type ABSTRACT,
      speak ABSTRACT.
ENDCLASS.

CLASS lcl_dog DEFINITION INHERITING FROM lcl_animal2.
  PUBLIC SECTION.
    METHODS:
      get_type REDEFINITION,
      speak REDEFINITION.
ENDCLASS.

CLASS lcl_cat DEFINITION INHERITING FROM lcl_animal2.
  PUBLIC SECTION.
    METHODS:
      get_type REDEFINITION,
      speak REDEFINITION.
ENDCLASS.

CLASS lcl_main DEFINITION.
PUBLIC SECTION.
  METHODS:
  "methodun object alması
  play IMPORTING io_animal TYPE REF TO lcl_animal2.
ENDCLASS.
