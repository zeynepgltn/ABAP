*&---------------------------------------------------------------------*
*& Include          ZPP_P_IS_EMRI_CIKTISI_TOP
*&---------------------------------------------------------------------*
TABLES: aufk.

CLASS cl_controller DEFINITION CREATE PRIVATE.
  PUBLIC SECTION.
    CLASS-METHODS:
      create_instance RETURNING VALUE(r_obj) TYPE REF TO cl_controller.

    TYPES: BEGIN OF ty_vc_item,
             seq   TYPE numc3,
             atnam TYPE atnam,
             label TYPE string,
             value TYPE string,
           END OF ty_vc_item.

    TYPES: BEGIN OF ty_oper,
             vornr      TYPE afvc-vornr,
             arbpl      TYPE crhd-arbpl,
             ktext      TYPE crtx-ktext,
             ltxa1      TYPE afvc-ltxa1,
             steus      TYPE afvc-steus,
             gamng      TYPE afko-gamng,
             pernr      TYPE afru-pernr,
             lmnga      TYPE afru-lmnga,
             barcode_id TYPE string,
             is_fason   TYPE flag,
           END OF ty_oper.

    " Metotlar
    METHODS:
      execute IMPORTING iv_aufnr TYPE aufk-aufnr ,
      fetch_header_data IMPORTING iv_aufnr TYPE aufk-aufnr RETURNING VALUE(rv_success) TYPE abap_bool," İş emri, sipariş ve malzeme üst bilgileri
      fetch_vc_data , " ZPP_VC_CFG tablosuna göre malzemenin varyant konfigürasyonu karakteristik değerleri
      fetch_operations  RETURNING VALUE(rv_success) TYPE abap_bool, " İş emrine bağlı operasyonları, iş merkezlerini, teyit/personel , fason durumu
      fetch_components , " Üretimde kullanılacak hammadde/yarı mamul bileşenleri ve stok depo
      print_form.

    " Sınıf İçi Veriler Arayüzdeki DDIC Tipleriyle Birebir Eşitle
    DATA: mt_header TYPE zgz_pp_tt_isemri_header, " Interface'deki Structure tipi
          mt_vc     TYPE zgz_pp_tt_vc,            " Interface'deki Table tipi
          mt_vc_left  LIKE mt_vc,
          mt_vc_right LIKE mt_vc,
          mt_oper   TYPE zgz_pp_tt_isemri_oper,   " Interface'deki Table tipi
          mt_comp   TYPE zpp_pp_tt_isemri_comp.   " Interface'deki Table tipi

  PRIVATE SECTION.
    CLASS-DATA: mo_instance TYPE REF TO cl_controller.
ENDCLASS.

DATA: go_controller TYPE REF TO cl_controller.

" Seçim Ekranı
SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
  PARAMETERS: p_aufnr TYPE aufk-aufnr OBLIGATORY.
SELECTION-SCREEN END OF BLOCK b1.
