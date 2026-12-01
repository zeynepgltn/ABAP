*&---------------------------------------------------------------------*
*& Include          ZGZ_PP_P_002_TOP
*&---------------------------------------------------------------------*

TABLES: marc, vbak, vbap, mara, afko, aufk , stpox.

CLASS cl_main DEFINITION FINAL CREATE PRIVATE.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_data,
             "--- Ekranda Gösterilecek Çıktı Kolonları ---"
             matnr_top  TYPE mara-matnr,        " Üst Malzeme
             stufe_text TYPE char20,            " Düzey (0, 1, 1.1...)
             stufe      TYPE stpox-stufe,       " Seviye (0, 1, 2...)
             auftyp_txt TYPE char20,            " Belge (Ür.Siparişi)
             werks      TYPE aufk-werks,        " Üretim Yeri
             matnr      TYPE afpo-matnr,        " Malzeme
             maktx      TYPE makt-maktx,        " Malzeme Tanımı
             kdauf      TYPE afpo-kdauf,        " Satış Belgesi
             kdpos      TYPE afpo-kdpos,        " Stş.Belg.Kalemi
             gamng      TYPE afko-gamng,        " Sipariş Mikt.
             wemng      TYPE afpo-wemng,        " MG Miktarı
             kl_mkt     TYPE afko-gamng,        " Kalan Mikt.
             gmein      TYPE afko-gmein,        " TÖB
             gstrp      TYPE afko-gstrp,        " Tarih

             "--- Arka Plan / Toplu Mod Alanları (Münferit'te Gizlenecek) ---"
             selkz      TYPE xfeld,             " Seçim kutusu
             aufnr      TYPE aufk-aufnr,        " Üretim Siparişi
             gltrp      TYPE afko-gltrp,        " Bitiş Tarihi
             cy_seqnr   TYPE afko-cy_seqnr,     " Sıralama
             durum      TYPE char10,            " Durum
             objnr      TYPE aufk-objnr,        " VC / Statü nesne no
             node_key   TYPE lvc_nkey,          " Ağaç anahtarı
           END OF ty_data,
           tty_data TYPE STANDARD TABLE OF ty_data WITH EMPTY KEY.

    DATA: mt_alv_data  TYPE tty_data,
          ms_layout    TYPE lvc_s_layo,
          mt_fieldcat  TYPE lvc_t_fcat,
          mo_grid      TYPE REF TO cl_gui_alv_grid,
          mo_tree      TYPE REF TO cl_gui_alv_tree,       " Ağaç yapısı için
          mo_container TYPE REF TO cl_gui_docking_container.

    CLASS-METHODS
      create_instance RETURNING VALUE(r_obj) TYPE REF TO cl_main.

    METHODS:
      at_selection_screen_output,
      run,
      read_data             EXCEPTIONS no_data_found,
      pbo                   IMPORTING iv_dynnr TYPE sy-dynnr,
      pai,
      fieldcat,
      read_i_data,
      read_b_data.

    " ALV / Tree Event Handler Metotları
    "handler_toolbar       FOR EVENT toolbar OF cl_gui_alv_grid IMPORTING e_object e_interactive,
    " handler_user_command  FOR EVENT user_command OF cl_gui_alv_grid IMPORTING e_ucomm.
    " handler_hotspot_click FOR EVENT hotspot_click OF cl_gui_alv_grid IMPORTING e_row_id e_column_id es_row_no,
    " handler_node_double_click FOR EVENT node_double_click OF cl_gui_alv_tree IMPORTING node_key.

  PRIVATE SECTION.
    CLASS-DATA mo_instance TYPE REF TO cl_main.
    METHODS:
      explode_bom IMPORTING iv_matnr TYPE matnr
                            iv_werks TYPE werks_d.
    "get_vc_data IMPORTING iv_objnr TYPE j_objnr.
ENDCLASS.

DATA go_obj TYPE REF TO cl_main.

*--- Seçim Ekranı ------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK b01 WITH FRAME TITLE TEXT-001.
  SELECT-OPTIONS s_werks FOR marc-werks OBLIGATORY.         " Üretim Yeri
SELECTION-SCREEN END OF BLOCK b01.

SELECTION-SCREEN BEGIN OF BLOCK b02 WITH FRAME TITLE TEXT-002.
  PARAMETERS p_munf RADIOBUTTON GROUP grp1 DEFAULT 'X' USER-COMMAND rad. " Münferit
  SELECT-OPTIONS: s_vbeln FOR vbak-vbeln MODIF ID mun,      " Satış Belgesi
                  s_posnr FOR vbap-posnr MODIF ID mun.      " Stş.Belg.Kalemi

  SELECTION-SCREEN SKIP 1.
  PARAMETERS p_toplu RADIOBUTTON GROUP grp1.                " Toplu
  SELECT-OPTIONS: s_matnr FOR mara-matnr MODIF ID top,      " Malzeme
                  s_dispo FOR marc-dispo MODIF ID top,      " MİP Sorumlusu
                  s_fevor FOR marc-fevor MODIF ID top,      " Üretim Sorumlusu
                  s_gstrp FOR afko-gstrp MODIF ID top.      " Tarih
SELECTION-SCREEN END OF BLOCK b02.

SELECTION-SCREEN BEGIN OF BLOCK b03 WITH FRAME TITLE TEXT-003.
  PARAMETERS p_tmm AS CHECKBOX DEFAULT 'X'.                 " TMM Hariç
SELECTION-SCREEN END OF BLOCK b03.
