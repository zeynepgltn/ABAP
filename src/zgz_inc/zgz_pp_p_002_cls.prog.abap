*&---------------------------------------------------------------------*
*& Include          ZGZ_PP_P_002_CLS
*&---------------------------------------------------------------------*

CLASS cl_main IMPLEMENTATION.

  METHOD create_instance.
    IF mo_instance IS NOT BOUND.
      CREATE OBJECT mo_instance.
    ENDIF.
    r_obj = mo_instance.
  ENDMETHOD.

  METHOD at_selection_screen_output.
    " Radiobutton seçimine göre ekran alanlarını açma/kapama
    LOOP AT SCREEN.
      IF p_munf = abap_true.
        IF screen-group1 = 'TOP'.
          screen-active = '0'.
        ENDIF.
      ELSEIF p_toplu = abap_true.
        IF screen-group1 = 'MUN'.
          screen-active = '0'.
        ENDIF.
      ENDIF.
      MODIFY SCREEN.
    ENDLOOP.
  ENDMETHOD.

  METHOD run.
    me->read_data(
      EXCEPTIONS
        no_data_found = 1
        OTHERS        = 2 ).

    IF sy-subrc <> 0.
      MESSAGE TEXT-004 TYPE 'S' DISPLAY LIKE 'E'.
      RETURN.
    ENDIF.

    CALL SCREEN 100.
  ENDMETHOD.

  METHOD read_data.
    CLEAR mt_alv_data.

    IF p_munf = abap_true.
      me->read_i_data( ).
    ELSEIF p_toplu = abap_true.
      me->read_b_data( ).
    ENDIF.

    IF mt_alv_data IS INITIAL.
      RAISE no_data_found.
    ENDIF.
  ENDMETHOD.

  METHOD pai.
    DATA(lv_ucomm) = sy-ucomm.
    CLEAR sy-ucomm.

    CASE lv_ucomm.
      WHEN '&BACK'.
        SET SCREEN 0.
        LEAVE SCREEN.
    ENDCASE.
  ENDMETHOD.

  METHOD fieldcat.
    DATA: lo_struct TYPE REF TO cl_abap_structdescr.

    CLEAR mt_fieldcat.

    DATA(lo_typedescr) = cl_abap_typedescr=>describe_by_name( 'CL_MAIN=>TY_DATA' ).
    lo_struct ?= lo_typedescr.
    DATA(lt_dfies) = cl_salv_data_descr=>read_structdescr( lo_struct ).

    mt_fieldcat = VALUE #( FOR ls_dfies IN lt_dfies
      ( fieldname = ls_dfies-fieldname
        ref_table = ls_dfies-reftable
        ref_field = ls_dfies-reffield
        scrtext_s = ls_dfies-fieldtext
        scrtext_m = ls_dfies-fieldtext
        scrtext_l = ls_dfies-fieldtext
        coltext   = ls_dfies-fieldtext
        datatype  = ls_dfies-datatype
        intlen    = ls_dfies-leng
        col_pos   = ls_dfies-position ) ).

    LOOP AT mt_fieldcat ASSIGNING FIELD-SYMBOL(<ls_fcat>).
      CASE <ls_fcat>-fieldname.
          " Ekranda istenen 13 kolonun etiket ve sıralama ayarları:
        WHEN 'MATNR_TOP'.
          <ls_fcat>-coltext   = 'Üst Malzeme'.
          <ls_fcat>-col_pos   = 1.
        WHEN 'STUFE_TEXT'.
          <ls_fcat>-coltext   = 'Düzey'.
          <ls_fcat>-col_pos   = 2.
        WHEN 'STUFE'.
          <ls_fcat>-coltext   = 'Seviye'.
          <ls_fcat>-col_pos   = 3.
        WHEN 'AUFTYP_TXT'.
          <ls_fcat>-coltext   = 'Belge'.
          <ls_fcat>-col_pos   = 4.
        WHEN 'WERKS'.
          <ls_fcat>-coltext   = 'Üretim Yeri'.
          <ls_fcat>-col_pos   = 5.
        WHEN 'MATNR'.
          <ls_fcat>-coltext   = 'Malzeme'.
          <ls_fcat>-col_pos   = 6.
        WHEN 'MAKTX'.
          <ls_fcat>-coltext   = 'Malzeme Tanımı'.
          <ls_fcat>-col_pos   = 7.
        WHEN 'KDAUF'.
          <ls_fcat>-coltext   = 'Satış Belgesi'.
          <ls_fcat>-col_pos   = 8.
        WHEN 'KDPOS'.
          <ls_fcat>-coltext   = 'Stş.Belg.Kalemi'.
          <ls_fcat>-col_pos   = 9.
        WHEN 'GAMNG'.
          <ls_fcat>-coltext   = 'Sipariş Mikt.'.
          <ls_fcat>-col_pos   = 10.
        WHEN 'WEMNG'.
          <ls_fcat>-coltext   = 'MG Miktarı'.
          <ls_fcat>-col_pos   = 11.
        WHEN 'KL_MKT'.
          <ls_fcat>-coltext   = 'Kalan Mikt.'.
          <ls_fcat>-col_pos   = 12.
        WHEN 'GMEIN'.
          <ls_fcat>-coltext   = 'TÖB'.
          <ls_fcat>-col_pos   = 13.
        WHEN 'GSTRP'.
          <ls_fcat>-coltext   = 'Tarih'.
          <ls_fcat>-col_pos   = 14.

          " Münferit modda gizlenmesi gereken alanlar:
        WHEN 'SELKZ' OR 'AUFNR' OR 'GLTRP' OR 'CY_SEQNR' OR 'DURUM' OR 'OBJNR' OR 'NODE_KEY'.
          IF p_munf = abap_true.
            <ls_fcat>-tech   = abap_true.
            <ls_fcat>-no_out = abap_true.
          ELSE.
            " Toplu modda görünmesi gerekiyorsa:
            IF <ls_fcat>-fieldname = 'CY_SEQNR'.
              <ls_fcat>-edit = abap_true.
            ENDIF.
          ENDIF.
      ENDCASE.
    ENDLOOP.
  ENDMETHOD.

  METHOD pbo.
    " 1. Menü ve Başlık Ayarı
    SET PF-STATUS 'PF100'.
    SET TITLEBAR 'T100'.

    " 2. ALV Oluşturma (İlk açılışta)
    IF mo_container IS INITIAL.
      CREATE OBJECT mo_container
        EXPORTING
          repid     = sy-repid
          dynnr     = iv_dynnr
          extension = cl_gui_docking_container=>ws_maximizebox
          side      = cl_gui_docking_container=>dock_at_bottom.

      CREATE OBJECT mo_grid
        EXPORTING
          i_parent = mo_container.

      " Fieldcatalog üretimi
      me->fieldcat( ).

      " Düzen ayarları
      ms_layout-zebra      = abap_true.
      ms_layout-cwidth_opt = abap_true.
      ms_layout-sel_mode   = 'A'.

      " ALV İlk Gösterim
      mo_grid->set_table_for_first_display(
        EXPORTING
          is_layout       = ms_layout
        CHANGING
          it_outtab       = mt_alv_data
          it_fieldcatalog = mt_fieldcat ).
    ELSE.
      " Ekran yenilendiğinde
      DATA: ls_stable TYPE lvc_s_stbl.
      ls_stable-row = abap_true.
      ls_stable-col = abap_true.
      mo_grid->refresh_table_display( is_stable = ls_stable ).
    ENDIF.
  ENDMETHOD.

  METHOD read_i_data.
    DATA: lt_orders TYPE STANDARD TABLE OF ty_data.

    " 1. Ana Siparişlerin Çekilmesi (AFPO + AFKO)
    SELECT afpo~aufnr,
           afpo~pwerk AS werks,
           afpo~matnr,
           makt~maktx,
           afpo~kdauf,
           afpo~kdpos,
           afko~gstrp,
           afko~gamng,
           afpo~wemng,
           afko~gmein,
           afko~cy_seqnr
      FROM afpo
      INNER JOIN afko ON afko~aufnr = afpo~aufnr
      LEFT JOIN  makt ON makt~matnr = afpo~matnr
                     AND makt~spras = @sy-langu
      WHERE afpo~pwerk IN @s_werks
        AND afpo~kdauf IN @s_vbeln
        AND afpo~kdpos IN @s_posnr
      INTO CORRESPONDING FIELDS OF TABLE @lt_orders.

    DATA: lt_exploded_materials TYPE HASHED TABLE OF matnr WITH UNIQUE KEY table_line.
    LOOP AT lt_orders ASSIGNING FIELD-SYMBOL(<ls_order>).
      " Kalan miktar hesabı
      <ls_order>-kl_mkt    = <ls_order>-gamng - <ls_order>-wemng.
      <ls_order>-auftyp_txt = 'Ür.Siparişi'.
      <ls_order>-stufe      = 0.
      <ls_order>-stufe_text = '0'.
      APPEND <ls_order> TO mt_alv_data.

      " 2. Alt Bileşenlerin BOM Patlatma Fonksiyonu İle Okunması
      " Aynı malzeme daha önce patlatıldıysa fonksiyonu tekrar çağırma
      READ TABLE lt_exploded_materials TRANSPORTING NO FIELDS WITH TABLE KEY table_line = <ls_order>-matnr.
      IF sy-subrc <> 0.
        INSERT <ls_order>-matnr INTO TABLE lt_exploded_materials.
        me->explode_bom( iv_matnr = <ls_order>-matnr
                         iv_werks = <ls_order>-werks ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD explode_bom.
    DATA: lt_stb TYPE STANDARD TABLE OF stpox,
          lt_mat TYPE STANDARD TABLE OF cscmat.

    TYPES: BEGIN OF ty_mat_filter,
             matnr TYPE afpo-matnr,
             pwerk TYPE afpo-pwerk,
           END OF ty_mat_filter,
           tty_mat_filter TYPE STANDARD TABLE OF ty_mat_filter WITH EMPTY KEY.

    DATA: lt_mat_filter TYPE tty_mat_filter,
          lt_afpo_sub   TYPE SORTED TABLE OF ty_data
                        WITH NON-UNIQUE KEY matnr werks.

    CALL FUNCTION 'CS_BOM_EXPL_MAT_V2'
      EXPORTING
        capid                 = 'PP01'
        datuv                 = sy-datum
        mtnrv                 = iv_matnr
        werks                 = iv_werks
        mehrs                 = 'X'
      TABLES
        stb                   = lt_stb
        matcat                = lt_mat
      EXCEPTIONS
        alt_not_found         = 1
        call_invalid          = 2
        material_not_found    = 3
        missing_authorization = 4
        no_bom_found          = 5
        no_plant_data         = 6
        no_suitable_bom_found = 7
        conversion_error      = 8
        OTHERS                = 9.

    IF sy-subrc <> 0 OR lt_stb IS INITIAL.
      RETURN.
    ENDIF.

    " 1. Filtre listesini hazırla
    lt_mat_filter = VALUE #( FOR ls IN lt_stb
                             ( matnr = ls-idnrk pwerk = ls-werks ) ).

    SORT lt_mat_filter BY matnr pwerk.
    DELETE ADJACENT DUPLICATES FROM lt_mat_filter COMPARING matnr pwerk.

    IF lt_mat_filter IS NOT INITIAL.
      " 2. Doğrudan AFPO'dan alt siparişleri çek
      SELECT afpo~matnr,
             afpo~pwerk AS werks,
             afpo~aufnr,
             afpo~wemng
        FROM afpo
        FOR ALL ENTRIES IN @lt_mat_filter
        WHERE afpo~matnr = @lt_mat_filter-matnr
          AND afpo~pwerk = @lt_mat_filter-pwerk
        INTO CORRESPONDING FIELDS OF TABLE @lt_afpo_sub.
    ENDIF.

    " 3. Bellekte eşleştirip mt_alv_data'ya ekle
    LOOP AT lt_stb ASSIGNING FIELD-SYMBOL(<ls_stb>).
      APPEND INITIAL LINE TO mt_alv_data ASSIGNING FIELD-SYMBOL(<ls_child>).

      <ls_child>-matnr_top  = <ls_stb>-ojtxb.
      <ls_child>-matnr      = <ls_stb>-idnrk.
      <ls_child>-maktx      = <ls_stb>-ojtxp.
      <ls_child>-stufe      = <ls_stb>-stufe.
      <ls_child>-stufe_text = |{ <ls_stb>-stufe }|.
      <ls_child>-werks      = <ls_stb>-werks.
      <ls_child>-gamng      = <ls_stb>-menge.
      <ls_child>-gmein      = <ls_stb>-mmein.
      <ls_child>-kl_mkt     = <ls_stb>-menge.

      " İlgili alt bileşenin açık üretim emri var mı?
      READ TABLE lt_afpo_sub ASSIGNING FIELD-SYMBOL(<ls_sub>)
        WITH TABLE KEY matnr = <ls_stb>-idnrk
                       werks = <ls_stb>-werks.
      IF sy-subrc = 0.
        <ls_child>-aufnr      = <ls_sub>-aufnr.
        <ls_child>-wemng      = <ls_sub>-wemng.
        <ls_child>-auftyp_txt = 'Ür.Siparişi'.
        <ls_child>-kl_mkt     = <ls_child>-gamng - <ls_child>-wemng.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD read_b_data.
    " Toplu modda filtreleme ve sorgulama mantığı
    SELECT aufk~aufnr,
           "aufk~auart,
           aufk~werks,
           aufk~objnr,
           afpo~matnr,
           makt~maktx,
           afpo~kdauf,
           afpo~kdpos,
           "afko~dispo,
           "afko~fevor,
           afko~gstrp,
           afko~gltrp,
           afko~gamng,
           afpo~wemng,
           afko~gmein,
           afko~cy_seqnr
      FROM aufk
      INNER JOIN afko ON afko~aufnr = aufk~aufnr
      INNER JOIN afpo ON afpo~aufnr = aufk~aufnr
      LEFT JOIN  makt ON makt~matnr = afpo~matnr AND makt~spras = @sy-langu
      WHERE aufk~werks IN @s_werks
        AND afpo~matnr IN @s_matnr
        AND afko~dispo IN @s_dispo
        AND afko~fevor IN @s_fevor
        AND afko~gstrp IN @s_gstrp
      INTO CORRESPONDING FIELDS OF TABLE @mt_alv_data.

    LOOP AT mt_alv_data ASSIGNING FIELD-SYMBOL(<ls_row>).
      <ls_row>-kl_mkt    = <ls_row>-gamng - <ls_row>-wemng.
      <ls_row>-auftyp_txt = 'Ür.Siparişi'.

      " TMM Hariç filtresi veya Durum Belirleme (STATUS_READ ile TJ02T kontrolü)
      " Tamamlanmış (DLV/TMM) sipariş kontrolü gerekiyorsa buradan elenir.
    ENDLOOP.

    IF p_tmm = abap_true.
      DELETE mt_alv_data WHERE kl_mkt <= 0.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
