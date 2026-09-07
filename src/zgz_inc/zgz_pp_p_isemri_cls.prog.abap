*&---------------------------------------------------------------------*
*& Include          ZGZ_PP_P_ISEMRI_CLS
*&---------------------------------------------------------------------*
CLASS cl_controller IMPLEMENTATION.

  METHOD create_instance.
    IF mo_instance IS INITIAL.
      mo_instance = NEW cl_controller( ).
    ENDIF.
    r_obj = mo_instance.
  ENDMETHOD.

  METHOD execute.
    CLEAR: mt_header, mt_vc, mt_oper, mt_comp.

    " Header verisi çekilemezse dur
    CHECK me->fetch_header_data( iv_aufnr ) = abap_true.

    " VC verisi çekilir (Boş olsa bile akışı kesmez)
    me->fetch_vc_data( ).

    " Operasyon bulunamazsa dur
    CHECK me->fetch_operations( ) = abap_true.

    " Bileşenleri çek ve formu bas
    me->fetch_components( ).
    me->print_form( ).
  ENDMETHOD.

  METHOD fetch_header_data.
    rv_success = abap_false.
    CLEAR mt_header.

    " MTS kontrolü: Müşteri siparişi (KDAUF) yoksa formu açma
    SELECT SINGLE kdauf
      FROM caufv
      WHERE aufnr = @iv_aufnr
      INTO @DATA(lv_kdauf).

    IF lv_kdauf IS INITIAL.
      MESSAGE text-m05 TYPE 'S' DISPLAY LIKE 'E'.
      RETURN.
    ENDIF.

    SELECT SINGLE a~aufnr,
                  k~gstrs,
                  k~gltrs,
                  k~dispo,
                  k~gamng,
                  p~matnr,
                  p~pwerk,
                  p~lgort,
                  p~kdauf AS vbeln,
                  p~kdpos AS posnr,
                  m~maktx,
                  v~auart,
                  v~erdat,
                  b~vdatu_ana,
                  b~cuobj
      FROM aufk AS a
      INNER JOIN afko AS k ON k~aufnr = a~aufnr
      INNER JOIN afpo AS p ON p~aufnr = a~aufnr
      LEFT JOIN makt AS m  ON m~matnr = p~matnr AND m~spras = @sy-langu
      LEFT JOIN vbak AS v  ON v~vbeln = p~kdauf
      LEFT JOIN vbap AS b  ON b~vbeln = p~kdauf AND b~posnr = p~kdpos
      WHERE a~aufnr = @iv_aufnr
      INTO @DATA(ls_data).

    IF sy-subrc <> 0.
      MESSAGE TEXT-m01 TYPE 'S' DISPLAY LIKE 'E'.
      RETURN.
    ENDIF.

    APPEND INITIAL LINE TO mt_header ASSIGNING FIELD-SYMBOL(<fs_header>).
    MOVE-CORRESPONDING ls_data TO <fs_header>.

    " Ardından VBELN / POSNR birleştirmesi
    IF ls_data-vbeln IS NOT INITIAL.
      DATA(lv_vbeln) = |{ ls_data-vbeln ALPHA = OUT }|.
      DATA(lv_posnr) = |{ ls_data-posnr ALPHA = OUT }|.

      CONDENSE lv_vbeln NO-GAPS.
      CONDENSE lv_posnr NO-GAPS.

      <fs_header>-vbeln_posnr = |{ lv_vbeln } / { lv_posnr }|.
    ENDIF.

    rv_success = abap_true.
  ENDMETHOD.

  METHOD fetch_vc_data.
    DATA: lt_conf_out TYPE TABLE OF conf_out,
          ls_conf_out TYPE conf_out,
          lt_zpp_vc   TYPE TABLE OF zgz_pp_vc_cfg,
          ls_zpp_vc   TYPE zgz_pp_vc_cfg,
          ls_vc_item  LIKE LINE OF mt_vc.

    CLEAR: mt_vc, mt_vc_left, mt_vc_right.

    DATA(ls_hdr) = VALUE #( mt_header[ 1 ] OPTIONAL ).
    IF ls_hdr-cuobj IS INITIAL.
      RETURN.
    ENDIF.

    SELECT * FROM zgz_pp_vc_cfg INTO TABLE @lt_zpp_vc WHERE is_active = 'X'.
    IF lt_zpp_vc IS INITIAL.
      RETURN.
    ENDIF.

    CALL FUNCTION 'VC_I_GET_CONFIGURATION'
      EXPORTING
        instance              = ls_hdr-cuobj
        language              = sy-langu
        iv_max_massprocessing = 0
        iv_no_value_check     = 'X'
      TABLES
        configuration         = lt_conf_out
      EXCEPTIONS
        instance_not_found    = 1
        internal_error        = 2
        no_class_allocation   = 3
        instance_not_valid    = 4
        OTHERS                = 5.

    IF sy-subrc = 0.
      LOOP AT lt_conf_out INTO ls_conf_out.
        READ TABLE lt_zpp_vc INTO ls_zpp_vc WITH KEY atnam = ls_conf_out-atnam.
        IF sy-subrc = 0.
          CLEAR ls_vc_item.

          ls_vc_item-seq   = ls_zpp_vc-print_seq.
          ls_vc_item-atnam = ls_conf_out-atnam.

          " Etiket belirleme
          ls_vc_item-label = COND #( WHEN ls_zpp_vc-header_label IS NOT INITIAL
                                     THEN ls_zpp_vc-header_label
                                     ELSE ls_conf_out-atbez ).

          " Değer belirleme (Öncelik ATWTB, yoksa ATWRT)
          ls_vc_item-value = COND #( WHEN ls_conf_out-atwtb IS NOT INITIAL
                                     THEN ls_conf_out-atwtb
                                       ELSE ls_conf_out-atwrt ).

          APPEND ls_vc_item TO mt_vc.
        ENDIF.
      ENDLOOP.

      SORT mt_vc BY seq.

      " İki sütuna dinamik paylaştırma:
      DATA(lv_total_lines) = lines( mt_vc ).
      DATA(lv_half)        = ceil( lv_total_lines / 2 ).

      LOOP AT mt_vc INTO DATA(ls_vc).
        IF sy-tabix <= lv_half.
          APPEND ls_vc TO mt_vc_left.
        ELSE.
          APPEND ls_vc TO mt_vc_right.
        ENDIF.
      ENDLOOP.

    ELSE.
      MESSAGE TEXT-m02 TYPE 'I' DISPLAY LIKE 'E'.
    ENDIF.
  ENDMETHOD.

  METHOD fetch_operations.
    rv_success = abap_false.
    DATA(ls_hdr) = VALUE #( mt_header[ 1 ] OPTIONAL ).

    " Operasyonları ve İş Merkezlerini Çek
    SELECT v~vornr,
           v~steus,
           v~ltxa1,
           c~arbpl,
           t~ktext,
           v~aufpl,
           k~gamng
      FROM afvc AS v
      INNER JOIN afko AS k ON k~aufpl = v~aufpl
      LEFT JOIN crhd AS c  ON c~objid = v~arbid
      LEFT JOIN crtx AS t  ON t~objid = c~objid
                          AND t~spras = @sy-langu
      WHERE k~aufnr = @ls_hdr-aufnr
      ORDER BY v~vornr
      INTO TABLE @DATA(lt_afvc).

    IF lt_afvc IS INITIAL.
      RETURN.
    ENDIF.

    " AFRU Teyitlerini Çekip En Son Kayda Göre Sıralıyoruz
    SELECT aufnr,
           vornr,
           lmnga,
           pernr,
           rueck,
           rmzhl
      FROM afru
      WHERE aufnr = @ls_hdr-aufnr
      ORDER BY aufnr, vornr, rueck DESCENDING, rmzhl DESCENDING
      INTO TABLE @DATA(lt_afru).

    " Operasyon Listesini Dolduruyoruz
    DATA: ls_oper LIKE LINE OF mt_oper.

    LOOP AT lt_afvc INTO DATA(ls_afvc).
      CLEAR ls_oper.
      ls_oper-vornr = ls_afvc-vornr.
      ls_oper-arbpl = ls_afvc-arbpl.
      ls_oper-ktext = ls_afvc-ktext.
      ls_oper-ltxa1 = ls_afvc-ltxa1.
      ls_oper-steus = ls_afvc-steus.
      ls_oper-gamng = ls_hdr-gamng.

      " Dinamik Kural 1: Toplam Teyit Miktarı SUM
      DATA: lv_sum_lmnga TYPE afru-lmnga VALUE 0.
      LOOP AT lt_afru INTO DATA(ls_afru) WHERE vornr = ls_afvc-vornr.
        lv_sum_lmnga = lv_sum_lmnga + ls_afru-lmnga.
      ENDLOOP.
      ls_oper-lmnga = lv_sum_lmnga.

      " Dinamik Kural 2: En Son Personel No
      READ TABLE lt_afru INTO DATA(ls_last_conf) WITH KEY vornr = ls_afvc-vornr.
      IF sy-subrc = 0.
        ls_oper-pernr = ls_last_conf-pernr.
      ENDIF.

      " Dinamik Kural 3 Fason Kontrolü (PP02 ise barkod oluşturulmaz)
      IF ls_afvc-steus = 'PP02'.
        ls_oper-barcode_id = ''.
        ls_oper-is_fason   = 'X'.
      ELSE.
        DATA(lv_clean_aufnr) = |{ ls_hdr-aufnr ALPHA = OUT }|.
        DATA(lv_clean_vornr) = |{ ls_afvc-vornr ALPHA = OUT }|.

        CONDENSE lv_clean_aufnr NO-GAPS.
        CONDENSE lv_clean_vornr NO-GAPS.

        " Operasyon tablosu için: 1000160-10, 1000160-20
        ls_oper-barcode_id = |{ lv_clean_aufnr }-{ lv_clean_vornr }|.
      ENDIF.

      APPEND ls_oper TO mt_oper.
    ENDLOOP.

    rv_success = abap_true.
  ENDMETHOD.

  METHOD fetch_components.
    DATA(ls_hdr) = VALUE #( mt_header[ 1 ] OPTIONAL ).
    CLEAR mt_comp.

    SELECT r~posnr,
           r~matnr,
           m~maktx,
           r~bdmng,
           r~enmng,
           r~meins,
           r~lgort,
           l~lgobe
      FROM resb AS r
      LEFT JOIN makt AS m  ON m~matnr = r~matnr
                          AND m~spras = @sy-langu
      LEFT JOIN t001l AS l ON l~werks = r~werks
                          AND l~lgort = r~lgort
      WHERE r~aufnr = @ls_hdr-aufnr
        AND r~xloek = @space
      ORDER BY r~posnr
      INTO TABLE @DATA(lt_resb).

    LOOP AT lt_resb INTO DATA(ls_resb).
      APPEND INITIAL LINE TO mt_comp ASSIGNING FIELD-SYMBOL(<fs_comp>).
      MOVE-CORRESPONDING ls_resb TO <fs_comp>.
    ENDLOOP.
  ENDMETHOD.

  METHOD print_form.
    DATA: lv_fm_name      TYPE rs38l_fnam,
          ls_outputparams TYPE sfpoutputparams,
          ls_docparams    TYPE sfpdocparams.

    " 1. Önce Form Fonksiyon Modülü Adını Alıyoruz
    CALL FUNCTION 'FP_FUNCTION_MODULE_NAME'
      EXPORTING
        i_name     = 'ZGZ_PP_F_IS_EMRI'
      IMPORTING
        e_funcname = lv_fm_name
      EXCEPTIONS
        OTHERS     = 1.

    IF sy-subrc <> 0.
      MESSAGE TEXT-m03 TYPE 'S' DISPLAY LIKE 'E'.
      RETURN.
    ENDIF.

    " Yazdırma Parametreleri
    CLEAR ls_outputparams.
    ls_outputparams-nodialog = abap_false.
    ls_outputparams-preview  = abap_true.

    "Yazdırma İşi
    CALL FUNCTION 'FP_JOB_OPEN'
      CHANGING
        ie_outputparams = ls_outputparams
      EXCEPTIONS
        cancel          = 1
        usage_error     = 2
        system_error    = 3
        internal_error  = 4
        OTHERS          = 5.

    IF sy-subrc <> 0.
      MESSAGE TEXT-m04 TYPE 'S' DISPLAY LIKE 'E'.
      RETURN.
    ENDIF.

    "  Dil ve Belge Parametreleri
    CLEAR ls_docparams.
    ls_docparams-langu   = sy-langu.
    ls_docparams-country = 'TR'.

    " Form Çağrısı
    CALL FUNCTION lv_fm_name
      EXPORTING
        /1bcdwb/docparams = ls_docparams
        is_header         = mt_header
        it_vc             = mt_vc
        it_vc_left        = mt_vc_left
        it_vc_right       = mt_vc_right
        it_oper           = mt_oper
        it_comp           = mt_comp
      EXCEPTIONS
        usage_error       = 1
        system_error      = 2
        internal_error    = 3
        OTHERS            = 4.

    DATA(lv_subrc) = sy-subrc.

    "  Her Koşulda İşi Kapat
    CALL FUNCTION 'FP_JOB_CLOSE'
      EXCEPTIONS
        usage_error    = 1
        system_error   = 2
        internal_error = 3
        OTHERS         = 4.

    IF lv_subrc <> 0.
      MESSAGE |Form basılamadı (Subrc: { lv_subrc })!| TYPE 'S' DISPLAY LIKE 'E'.
    ENDIF.

  ENDMETHOD.

ENDCLASS.
