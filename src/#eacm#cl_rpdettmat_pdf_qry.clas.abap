CLASS /eacm/cl_rpdettmat_pdf_qry DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.
protected section.
ENDCLASS.



CLASS /EACM/CL_RPDETTMAT_PDF_QRY IMPLEMENTATION.


  METHOD if_rap_query_provider~select.
    " Mappa veloce del metodo:
    " 1) legge i filtri OData del List Report
    " 2) li traduce in request backend
    " 3) legge il dataset reale
    " 4) chiama la classe form e restituisce una sola riga tecnica con il PDF
    " Questa custom entity non espone dati business "navigabili":
    " prepara una sola riga tecnica che contiene il PDF finale.
    TYPES:
      BEGIN OF ty_result,
        companycodefrom       TYPE bukrs,
        companycodeto         TYPE bukrs,
        competencemonthfrom   TYPE /eacm/zamco,
        competencemonthto     TYPE /eacm/zamco,
        facsimilemonthfrom    TYPE /eacm/zamcf,
        facsimilemonthto      TYPE /eacm/zamcf,
        facsimilenumberfrom   TYPE /eacm/zidfs,
        facsimilenumberto     TYPE /eacm/zidfs,
        salesorgfrom          TYPE vkorg,
        salesorgto            TYPE vkorg,
        commissionclassfrom   TYPE /eacm/zclpr,
        commissionclassto     TYPE /eacm/zclpr,
        agenttypefrom         TYPE /eacm/cl_rpdettmat_data=>ty_agent_type,
        agenttypeto           TYPE /eacm/cl_rpdettmat_data=>ty_agent_type,
        agentfrom             TYPE /eacm/cl_rpdettmat_data=>ty_agent_code,
        agentto               TYPE /eacm/cl_rpdettmat_data=>ty_agent_code,
        salesdocumentfrom     TYPE vbeln,
        salesdocumentto       TYPE vbeln,
        detailprint           TYPE abap_boolean,
        includeblocked        TYPE abap_boolean,
        includeantminreceived TYPE abap_boolean,
        bukrs                 TYPE bukrs,
        zamco                 TYPE /eacm/zamco,
        zamcf                 TYPE /eacm/zamcf,
        zidfs                 TYPE /eacm/zidfs,
        vkorg                 TYPE vkorg,
        zclpr                 TYPE /eacm/zclpr,
        ztpagdoc              TYPE /eacm/ztpag,
        zcdaz                 TYPE /eacm/cl_rpdettmat_data=>ty_agent_code,
        vbeln                 TYPE vbeln,
        printscope            TYPE c LENGTH 10,
        processedrows         TYPE i,
        attachment            TYPE xstring,
        mimetype              TYPE c LENGTH 128,
        filename              TYPE c LENGTH 255,
      END OF ty_result.

    DATA lt_result TYPE STANDARD TABLE OF ty_result WITH EMPTY KEY.
    DATA lt_ranges TYPE if_rap_query_filter=>tt_name_range_pairs.
    DATA ls_request TYPE /eacm/cl_rpdettmat_data=>ty_request.
    DATA ls_input TYPE /eacm/cl_rpdettmat_data=>ty_action_input.
    DATA lt_detail TYPE /eacm/cl_rpdettmat_data=>tt_detail.
    DATA lv_pdf TYPE xstring.
    DATA lv_total_records TYPE int8.
    DATA lv_name TYPE string.
    DATA lv_use_direct_filters TYPE abap_bool.
    DATA lv_file_name TYPE string.
    DATA lv_period TYPE /eacm/zamco.
    DATA lv_scope TYPE string.
    DATA lo_paging TYPE REF TO if_rap_query_paging.
    DATA lv_page_size TYPE i.
    DATA lv_offset TYPE i.
    DATA lt_paged_result TYPE STANDARD TABLE OF ty_result WITH EMPTY KEY.

    FIELD-SYMBOLS:
      <range_pair> LIKE LINE OF lt_ranges,
      <detail>     TYPE /eacm/cl_rpdettmat_data=>ty_detail,
      <result_row> TYPE ty_result.

    " RAP pretende che il query provider gestisca anche il paging,
    " anche se qui di fatto restituiamo al massimo una sola riga tecnica.
    lo_paging = io_request->get_paging( ).
    lv_page_size = lo_paging->get_page_size( ).
    lv_offset = lo_paging->get_offset( ).

    " Il frontend passa i filtri attivi del List Report:
    " qui il provider li traduce nella request backend e genera il PDF.
    TRY.
        lt_ranges = io_request->get_filter( )->get_as_ranges( ).
      CATCH cx_rap_query_filter_no_range INTO DATA(lx_excp).
        DATA(lv_extx) = lx_excp->get_text( ).
        DATA(lv_exlt) = lx_excp->get_longtext( ).
        CLEAR lt_ranges.
    ENDTRY.

    " Traduce i filtri OData del List Report in una request ABAP interna.
    LOOP AT lt_ranges ASSIGNING <range_pair>.
      lv_name = <range_pair>-name.
      TRANSLATE lv_name TO UPPER CASE.

      READ TABLE <range_pair>-range ASSIGNING FIELD-SYMBOL(<range>) INDEX 1.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.

      CASE lv_name.
        WHEN 'DETAILPRINT'.
          ls_input-DetailPrint = COND abap_boolean(
            WHEN <range>-low = 'true' OR <range>-low = 'X' OR <range>-low = '1'
            THEN abap_true ELSE abap_false ).
          ls_request-detail = ls_input-DetailPrint.
        WHEN 'INCLUDEBLOCKED'.
          ls_input-IncludeBlocked = COND abap_boolean(
            WHEN <range>-low = 'true' OR <range>-low = 'X' OR <range>-low = '1'
            THEN abap_true ELSE abap_false ).
          ls_request-include_blocked = ls_input-IncludeBlocked.
        WHEN 'INCLUDEANTMINRECEIVED'.
          ls_input-IncludeAntMinReceived = COND abap_boolean(
            WHEN <range>-low = 'true' OR <range>-low = 'X' OR <range>-low = '1'
            THEN abap_true ELSE abap_false ).
          ls_request-include_antmin = ls_input-IncludeAntMinReceived.
        WHEN 'BUKRS'.
          lv_use_direct_filters = abap_true.
          ls_input-CompanyCodeFrom = <range>-low.
          LOOP AT <range_pair>-range ASSIGNING FIELD-SYMBOL(<range_bukrs>).
            APPEND VALUE #(
              sign   = <range_bukrs>-sign
              option = <range_bukrs>-option
              low    = <range_bukrs>-low
              high   = <range_bukrs>-high ) TO ls_request-r_bukrs.
          ENDLOOP.
        WHEN 'ZAMCO'.
          lv_use_direct_filters = abap_true.
          ls_input-CompetenceMonthFrom = <range>-low.
          LOOP AT <range_pair>-range ASSIGNING FIELD-SYMBOL(<range_zamco>).
            APPEND VALUE #(
              sign   = <range_zamco>-sign
              option = <range_zamco>-option
              low    = <range_zamco>-low
              high   = <range_zamco>-high ) TO ls_request-r_zamco.
          ENDLOOP.
        WHEN 'ZAMCF'.
          lv_use_direct_filters = abap_true.
          ls_input-FacsimileMonthFrom = <range>-low.
          LOOP AT <range_pair>-range ASSIGNING FIELD-SYMBOL(<range_zamcf>).
            APPEND VALUE #(
              sign   = <range_zamcf>-sign
              option = <range_zamcf>-option
              low    = <range_zamcf>-low
              high   = <range_zamcf>-high ) TO ls_request-r_zamcf.
          ENDLOOP.
        WHEN 'ZIDFS'.
          lv_use_direct_filters = abap_true.
          ls_input-FacsimileNumberFrom = <range>-low.
          LOOP AT <range_pair>-range ASSIGNING FIELD-SYMBOL(<range_zidfs>).
            APPEND VALUE #(
              sign   = <range_zidfs>-sign
              option = <range_zidfs>-option
              low    = <range_zidfs>-low
              high   = <range_zidfs>-high ) TO ls_request-r_zidfs.
          ENDLOOP.
        WHEN 'VKORG'.
          lv_use_direct_filters = abap_true.
          ls_input-SalesOrgFrom = <range>-low.
          LOOP AT <range_pair>-range ASSIGNING FIELD-SYMBOL(<range_vkorg>).
            APPEND VALUE #(
              sign   = <range_vkorg>-sign
              option = <range_vkorg>-option
              low    = <range_vkorg>-low
              high   = <range_vkorg>-high ) TO ls_request-r_vkorg.
          ENDLOOP.
        WHEN 'ZCLPR'.
          lv_use_direct_filters = abap_true.
          ls_input-CommissionClassFrom = <range>-low.
          LOOP AT <range_pair>-range ASSIGNING FIELD-SYMBOL(<range_zclpr>).
            APPEND VALUE #(
              sign   = <range_zclpr>-sign
              option = <range_zclpr>-option
              low    = <range_zclpr>-low
              high   = <range_zclpr>-high ) TO ls_request-r_zclpr.
          ENDLOOP.
        WHEN 'ZTPAGDOC'.
          lv_use_direct_filters = abap_true.
          ls_input-AgentTypeFrom = <range>-low.
          LOOP AT <range_pair>-range ASSIGNING FIELD-SYMBOL(<range_ztpag>).
            APPEND VALUE #(
              sign   = <range_ztpag>-sign
              option = <range_ztpag>-option
              low    = <range_ztpag>-low
              high   = <range_ztpag>-high ) TO ls_request-r_ztpag.
          ENDLOOP.
        WHEN 'ZCDAZ'.
          lv_use_direct_filters = abap_true.
          ls_input-AgentFrom = <range>-low.
          LOOP AT <range_pair>-range ASSIGNING FIELD-SYMBOL(<range_zcdaz>).
            APPEND VALUE #(
              sign   = <range_zcdaz>-sign
              option = <range_zcdaz>-option
              low    = <range_zcdaz>-low
              high   = <range_zcdaz>-high ) TO ls_request-r_zcdaz.
          ENDLOOP.
        WHEN 'VBELN'.
          lv_use_direct_filters = abap_true.
          ls_input-SalesDocumentFrom = <range>-low.
          LOOP AT <range_pair>-range ASSIGNING FIELD-SYMBOL(<range_vbeln>).
            APPEND VALUE #(
              sign   = <range_vbeln>-sign
              option = <range_vbeln>-option
              low    = <range_vbeln>-low
              high   = <range_vbeln>-high ) TO ls_request-r_vbeln.
          ENDLOOP.
      ENDCASE.
    ENDLOOP.

    " Non stampiamo "a vuoto":
    " serve almeno un filtro business arrivato dalla filter bar.
    IF lv_use_direct_filters <> abap_true.
      io_response->set_total_number_of_records( 0 ).
      io_response->set_data( lt_result ).
      RETURN.
    ENDIF.

    /eacm/cl_rpdettmat_data=>get_data(
      EXPORTING
        is_request = ls_request
      IMPORTING
        et_detail  = lt_detail ).

    " Se qualche campo header non e arrivato dal filtro,
    " lo recuperiamo dalla prima riga dati per avere un contesto stampa coerente.
    READ TABLE lt_detail ASSIGNING <detail> INDEX 1.
    IF sy-subrc = 0.
      IF ls_input-CompanyCodeFrom IS INITIAL.
        ls_input-CompanyCodeFrom = <detail>-bukrs.
      ENDIF.
      IF ls_input-CompetenceMonthFrom IS INITIAL.
        ls_input-CompetenceMonthFrom = <detail>-zamco.
      ENDIF.
      IF ls_input-FacsimileMonthFrom IS INITIAL.
        ls_input-FacsimileMonthFrom = <detail>-zamcf.
      ENDIF.
    ENDIF.

    lv_period = ls_input-CompetenceMonthFrom.
    IF lv_period IS INITIAL.
      lv_period = ls_input-FacsimileMonthFrom.
    ENDIF.

    " Il nome file e derivato dal contesto minimo leggibile per l'utente.
    lv_scope = COND string(
      WHEN ls_input-DetailPrint = abap_true
      THEN 'DETAIL'
      ELSE 'SUMMARY' ).
    lv_file_name = |CommissionDetail_{ ls_input-CompanyCodeFrom }_{ lv_period }_{ lv_scope }.pdf|.

    IF lt_detail IS INITIAL.
      io_response->set_total_number_of_records( 0 ).
      io_response->set_data( lt_result ).
      RETURN.
    ENDIF.

    " Da qui in poi la SELECT e finita:
    " il form lavora solo sul dataset gia letto e filtrato.
    TRY.
        " Riusa il dataset gia filtrato, cosi il form non deve rifare la SELECT.
        lv_pdf = /eacm/cl_rpdettmat_form=>get_pdf_from_data(
          is_action_input = ls_input
          it_detail       = lt_detail ).
      CATCH /eacm/cx_exception INTO DATA(lx_catch).
        DATA(lv_text) = lx_catch->get_text( ).
        DATA(lv_long) = lx_catch->get_longtext( ).
        io_response->set_total_number_of_records( -1 ).
        RETURN.
      CATCH cx_root INTO DATA(lx_root).
*       CLEAR lv_pdf.
        DATA(lv_etxt) = lx_root->get_text( ).
        DATA(lv_ltxt) = lx_root->get_longtext( ).
        io_response->set_total_number_of_records( -1 ).
        RETURN.
    ENDTRY.

    IF lv_pdf IS INITIAL.
      io_response->set_total_number_of_records( 0 ).
      io_response->set_data( lt_result ).
      RETURN.
    ENDIF.

    " La custom entity restituisce una sola riga tecnica:
    " il contenuto PDF inline e alcuni campi utili al frontend.
    APPEND VALUE #(
      companycodefrom       = ls_input-CompanyCodeFrom
      companycodeto         = ls_input-CompanyCodeTo
      competencemonthfrom   = ls_input-CompetenceMonthFrom
      competencemonthto     = ls_input-CompetenceMonthTo
      facsimilemonthfrom    = ls_input-FacsimileMonthFrom
      facsimilemonthto      = ls_input-FacsimileMonthTo
      facsimilenumberfrom   = ls_input-FacsimileNumberFrom
      facsimilenumberto     = ls_input-FacsimileNumberTo
      salesorgfrom          = ls_input-SalesOrgFrom
      salesorgto            = ls_input-SalesOrgTo
      commissionclassfrom   = ls_input-CommissionClassFrom
      commissionclassto     = ls_input-CommissionClassTo
      agenttypefrom         = ls_input-AgentTypeFrom
      agenttypeto           = ls_input-AgentTypeTo
      agentfrom             = ls_input-AgentFrom
      agentto               = ls_input-AgentTo
      salesdocumentfrom     = ls_input-SalesDocumentFrom
      salesdocumentto       = ls_input-SalesDocumentTo
      detailprint           = ls_input-DetailPrint
      includeblocked        = ls_input-IncludeBlocked
      includeantminreceived = ls_input-IncludeAntMinReceived
      bukrs                 = ls_input-CompanyCodeFrom
      zamco                 = ls_input-CompetenceMonthFrom
      zamcf                 = ls_input-FacsimileMonthFrom
      zidfs                 = ls_input-FacsimileNumberFrom
      vkorg                 = ls_input-SalesOrgFrom
      zclpr                 = ls_input-CommissionClassFrom
      ztpagdoc              = ls_input-AgentTypeFrom
      zcdaz                 = ls_input-AgentFrom
      vbeln                 = ls_input-SalesDocumentFrom
      printscope            = COND #( WHEN ls_input-DetailPrint = abap_true THEN 'DETAIL' ELSE 'SUMMARY' )
      processedrows         = lines( lt_detail )
      attachment            = lv_pdf
      mimetype              = 'application/pdf'
      filename              = lv_file_name ) TO lt_result.

    lv_total_records = lines( lt_result ).

    IF io_request->is_total_numb_of_rec_requested( ).
      io_response->set_total_number_of_records( lv_total_records ).
    ENDIF.

    " Anche se la riga e una sola, rispettiamo il contratto RAP del paging.
    IF io_request->is_data_requested( ).
      IF lv_page_size >= 0.
        LOOP AT lt_result ASSIGNING <result_row>.
          IF sy-tabix <= lv_offset.
            CONTINUE.
          ENDIF.

          IF lines( lt_paged_result ) >= lv_page_size.
            EXIT.
          ENDIF.

          APPEND <result_row> TO lt_paged_result.
        ENDLOOP.

        io_response->set_data( lt_paged_result ).
      ELSE.
        io_response->set_data( lt_result ).
      ENDIF.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
