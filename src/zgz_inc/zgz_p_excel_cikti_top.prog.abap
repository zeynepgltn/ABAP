*&---------------------------------------------------------------------*
*& Include          ZGZ_P_EXCEL_CIKTI_TOP
*&---------------------------------------------------------------------*

CLASS lcl_main DEFINITION FINAL CREATE PRIVATE.
  PUBLIC SECTION.
  TYPES: BEGIN OF ty_scarr,
           mandt    TYPE scarr-mandt,
           carrid   TYPE scarr-carrid,
           carrname TYPE scarr-carrname,
           currcode TYPE scarr-currcode,
           url      TYPE scarr-url,
         END OF ty_scarr,
         tty_scarr TYPE STANDARD TABLE OF ty_scarr WITH DEFAULT KEY.

  CLASS-METHODS:
    create_instance
      RETURNING
        VALUE(ro_instance) TYPE REF TO lcl_main.

  METHODS:
    run.

PRIVATE SECTION.
  CLASS-DATA:
    mo_instance TYPE REF TO lcl_main.

  DATA:
    mt_scarr       TYPE tty_scarr,
    mo_application TYPE ole2_object,
    mo_workbook    TYPE ole2_object,
    mo_sheet       TYPE ole2_object,
    mo_cells       TYPE ole2_object.

  METHODS:
    read_data
      EXCEPTIONS
        no_data_found,

    export_to_excel_ole,

    fill_cell
      IMPORTING
        iv_row TYPE i
        iv_col TYPE i
        iv_val TYPE any,

    free_ole_objects.
ENDCLASS.

DATA: go_main TYPE REF TO lcl_main.
