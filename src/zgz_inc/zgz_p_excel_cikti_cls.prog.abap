*&---------------------------------------------------------------------*
*& Include          ZGZ_P_EXCEL_CIKTI_CLS
*&---------------------------------------------------------------------*
*----------------------------------------------------------------------*
* CLASS lcl_main IMPLEMENTATION
*----------------------------------------------------------------------*
CLASS lcl_main IMPLEMENTATION.

  METHOD create_instance.
    IF mo_instance IS NOT BOUND.
      CREATE OBJECT mo_instance.
    ENDIF.
    ro_instance = mo_instance.
  ENDMETHOD.

  METHOD run.
    me->read_data(
      EXCEPTIONS
        no_data_found = 1
        OTHERS        = 2 ).
    IF sy-subrc NE 0.
      MESSAGE i055(00) WITH 'Kayıt bulunamadı!' DISPLAY LIKE 'E'.
      RETURN.
    ENDIF.

    me->export_to_excel_ole( ).
  ENDMETHOD.

  METHOD read_data.
    SELECT mandt,
           carrid,
           carrname,
           currcode,
           url
      FROM scarr
      INTO TABLE @mt_scarr.

    IF sy-subrc NE 0 OR mt_scarr IS INITIAL.
      RAISE no_data_found.
    ENDIF.
  ENDMETHOD.

  METHOD export_to_excel_ole.
    DATA: lv_row TYPE i VALUE 2.

    CREATE OBJECT mo_application 'excel.application'. "excel uygulamasını bağla
    SET PROPERTY OF mo_application 'visible' = 1. "arka planda çalışmasın
    CALL METHOD OF mo_application 'Workbooks' = mo_workbook.
    CALL METHOD OF mo_workbook 'Add'. "boş sfya

    CALL METHOD OF mo_application 'Worksheets' = mo_sheet
      EXPORTING
        #1 = 1.

    CALL METHOD OF mo_sheet 'Activate'.
    SET PROPERTY OF mo_sheet 'Name' = 'Sheet1'.

    " Başlıklar
    me->fill_cell( iv_row = 1 iv_col = 1 iv_val = 'Üst birim' ).
    me->fill_cell( iv_row = 1 iv_col = 2 iv_val = 'Kısa Tanım' ).
    me->fill_cell( iv_row = 1 iv_col = 3 iv_val = 'Havayolu Şirketinin Adı' ).
    me->fill_cell( iv_row = 1 iv_col = 4 iv_val = 'PB' ).
    me->fill_cell( iv_row = 1 iv_col = 5 iv_val = 'URL' ).

    " Veri satırları
    LOOP AT mt_scarr INTO DATA(ls_scarr).
      me->fill_cell( iv_row = lv_row iv_col = 1 iv_val = ls_scarr-mandt ).
      me->fill_cell( iv_row = lv_row iv_col = 2 iv_val = ls_scarr-carrid ).
      me->fill_cell( iv_row = lv_row iv_col = 3 iv_val = ls_scarr-carrname ).
      me->fill_cell( iv_row = lv_row iv_col = 4 iv_val = ls_scarr-currcode ).
      me->fill_cell( iv_row = lv_row iv_col = 5 iv_val = ls_scarr-url ).
      lv_row = lv_row + 1.
    ENDLOOP.

    me->free_ole_objects( ).
  ENDMETHOD.

  METHOD fill_cell.
    CALL METHOD OF mo_sheet 'Cells' = mo_cells
      EXPORTING
        #1 = iv_row
        #2 = iv_col.
    SET PROPERTY OF mo_cells 'Value' = iv_val.
  ENDMETHOD.

  METHOD free_ole_objects.
    FREE OBJECT: mo_cells, mo_sheet, mo_workbook, mo_application.
  ENDMETHOD.
ENDCLASS.
