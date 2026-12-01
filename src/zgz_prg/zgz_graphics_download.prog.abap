*&---------------------------------------------------------------------*
*& Title      : SE78 grafiğini BMP olarak bilgisayara indirme
*& Date       : 15.10.2026
*& Dev. notes : Yerel yardımcı araç ($TMP), transport edilmez.
*&---------------------------------------------------------------------*
REPORT ztest_se78_download NO STANDARD PAGE HEADING.

PARAMETERS: p_name  TYPE stxbitmaps-tdname OBLIGATORY,
            p_btype TYPE stxbitmaps-tdbtype DEFAULT 'BCOL',
            p_file  TYPE string LOWER CASE OBLIGATORY
                    DEFAULT 'C:\temp\grafik.bmp'.

START-OF-SELECTION.

  DATA: lv_bmp  TYPE xstring,
        lt_bin  TYPE solix_tab,
        lv_size TYPE i.

  CALL METHOD cl_ssf_xsf_utilities=>get_bds_graphic_as_bmp
    EXPORTING
      p_object       = 'GRAPHICS'
      p_name         = p_name
      p_id           = 'BMAP'
      p_btype        = p_btype
    RECEIVING
      p_bmp          = lv_bmp
    EXCEPTIONS
      not_found      = 1
      internal_error = 2
      OTHERS         = 3.
  IF sy-subrc NE 0.
    MESSAGE 'Grafik bulunamadı (ad / BCOL-BMON kontrol edin)'
      TYPE 'I' DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.

  lv_size = xstrlen( lv_bmp ).
  lt_bin  = cl_bcs_convert=>xstring_to_solix( lv_bmp ).

  CALL FUNCTION 'GUI_DOWNLOAD'
    EXPORTING
      bin_filesize = lv_size
      filename     = p_file
      filetype     = 'BIN'
    TABLES
      data_tab     = lt_bin
    EXCEPTIONS
      OTHERS       = 1.
  IF sy-subrc EQ 0.
    MESSAGE |{ p_file } indirildi.| TYPE 'S'.
  ELSE.
    MESSAGE 'İndirme başarısız' TYPE 'I' DISPLAY LIKE 'E'.
  ENDIF.
