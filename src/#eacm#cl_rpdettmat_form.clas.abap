CLASS /eacm/cl_rpdettmat_form DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES ty_agent_code TYPE c LENGTH 10.

    " Mappa veloce della classe:
    " 1) get_pdf_from_data sceglie riepilogo o dettaglio
    " 2) build_*_form_model riorganizza il dataset flat in gerarchia
    " 3) build_*_xml serializza la gerarchia nell'ordine Adobe
    " 4) render_pdf_from_xml chiama ADS e restituisce il PDF finale
    CLASS-METHODS get_pdf_from_data
      IMPORTING
        is_action_input TYPE /eacm/cl_rpdettmat_data=>ty_action_input
        it_detail       TYPE /eacm/cl_rpdettmat_data=>tt_detail
      RETURNING VALUE(rv_pdf) TYPE xstring
      RAISING
        /eacm/cx_exception
        cx_fp_fdp_error
        cx_fp_form_reader
        cx_fp_ads_util.

protected section.
  PRIVATE SECTION.
    " I tipi sotto non descrivono tabelle DB:
    " descrivono la gerarchia finale che Adobe si aspetta nell'XML.
    TYPES:
      BEGIN OF ty_summary_header,
        bukrs           TYPE bukrs,
        bukrsname       TYPE string,
        competencemonth TYPE string,
        facsimilemonth  TYPE string,
        totalzimco      TYPE /eacm/zimco,
        totalziprv      TYPE /eacm/ziprv,
      END OF ty_summary_header.
    TYPES tt_period_value TYPE SORTED TABLE OF string
      WITH UNIQUE KEY table_line.

    TYPES:
      BEGIN OF ty_summary_item,
        invoicedate      TYPE fkdat,
        invoicenumber    TYPE vbeln,
        classification   TYPE /eacm/zclpr,
        accountantdoc    TYPE belnr_d,
        maturatedamount  TYPE /eacm/zimco,
        commissionamount TYPE /eacm/ziprv,
      END OF ty_summary_item.
    TYPES tt_summary_item TYPE SORTED TABLE OF ty_summary_item
      WITH UNIQUE KEY invoicedate invoicenumber classification accountantdoc.

    TYPES:
      BEGIN OF ty_summary_customer,
        customercode            TYPE kunrg,
        customername            TYPE name1_gp,
        items                   TYPE tt_summary_item,
        customertotalmaturato   TYPE /eacm/zimco,
        customertotalprovvigione TYPE /eacm/ziprv,
      END OF ty_summary_customer.
    TYPES tt_summary_customer TYPE SORTED TABLE OF ty_summary_customer
      WITH UNIQUE KEY customercode.

    TYPES:
      BEGIN OF ty_summary_currency,
        currencycode            TYPE waers,
        customers               TYPE tt_summary_customer,
        currencytotalmaturato   TYPE /eacm/zimco,
        currencytotalprovvigione TYPE /eacm/ziprv,
      END OF ty_summary_currency.
    TYPES tt_summary_currency TYPE SORTED TABLE OF ty_summary_currency
      WITH UNIQUE KEY currencycode.

    TYPES:
      BEGIN OF ty_summary_total_by_class,
        classification   TYPE /eacm/zclpr,
        currencycode     TYPE waers,
        totalmaturato    TYPE /eacm/zimco,
        totalprovvigione TYPE /eacm/ziprv,
      END OF ty_summary_total_by_class.
    TYPES tt_summary_total_by_class TYPE SORTED TABLE OF ty_summary_total_by_class
      WITH UNIQUE KEY classification currencycode.

    TYPES:
      BEGIN OF ty_summary_agent,
        agentcode         TYPE ty_agent_code,
        agentname         TYPE /eacm/cl_rpdettmat_data=>ty_agent_name,
        agentstate        TYPE c LENGTH 20,
        agenttotalzimco   TYPE /eacm/zimco,
        agenttotalziprv   TYPE /eacm/ziprv,
        currencies        TYPE tt_summary_currency,
        agenttotalsbyclass TYPE tt_summary_total_by_class,
      END OF ty_summary_agent.
    TYPES tt_summary_agent TYPE SORTED TABLE OF ty_summary_agent
      WITH UNIQUE KEY agentcode.

    TYPES:
      BEGIN OF ty_summary_form,
        header                TYPE ty_summary_header,
        agents                TYPE tt_summary_agent,
        generaltotalsbyclass  TYPE tt_summary_total_by_class,
      END OF ty_summary_form.

    TYPES:
      BEGIN OF ty_detail_form_item,
        invoicedate      TYPE fkdat,
        invoicenumber    TYPE vbeln,
        posnr            TYPE posnr,
        zidrg            TYPE /eacm/zidrg,
        classification   TYPE /eacm/zclpr,
        accountantdoc    TYPE belnr_d,
        facsimilemonth   TYPE /eacm/zamcf,
        facsimilenumber  TYPE /eacm/zidfs,
        blockcode        TYPE /eacm/ztpcd,
        maturatedamount  TYPE /eacm/zimco,
        commissionamount TYPE /eacm/ziprv,
      END OF ty_detail_form_item.
    TYPES tt_detail_form_item TYPE SORTED TABLE OF ty_detail_form_item
      WITH UNIQUE KEY invoicedate invoicenumber posnr zidrg classification accountantdoc facsimilemonth facsimilenumber blockcode.

    TYPES:
      BEGIN OF ty_detail_form_customer,
        customercode             TYPE kunrg,
        customername             TYPE name1_gp,
        items                    TYPE tt_detail_form_item,
        customertotalmaturato    TYPE /eacm/zimco,
        customertotalprovvigione TYPE /eacm/ziprv,
      END OF ty_detail_form_customer.
    TYPES tt_detail_form_customer TYPE SORTED TABLE OF ty_detail_form_customer
      WITH UNIQUE KEY customercode.

    TYPES:
      BEGIN OF ty_detail_form_currency,
        currencycode             TYPE waers,
        customers                TYPE tt_detail_form_customer,
        currencytotalmaturato    TYPE /eacm/zimco,
        currencytotalprovvigione TYPE /eacm/ziprv,
      END OF ty_detail_form_currency.
    TYPES tt_detail_form_currency TYPE SORTED TABLE OF ty_detail_form_currency
      WITH UNIQUE KEY currencycode.

    TYPES:
      BEGIN OF ty_detail_form_agent,
        agentcode          TYPE ty_agent_code,
        agentname          TYPE /eacm/cl_rpdettmat_data=>ty_agent_name,
        agentstate         TYPE c LENGTH 20,
        agenttotalzimco    TYPE /eacm/zimco,
        agenttotalziprv    TYPE /eacm/ziprv,
        currencies         TYPE tt_detail_form_currency,
        agenttotalsbyclass TYPE tt_summary_total_by_class,
      END OF ty_detail_form_agent.
    TYPES tt_detail_form_agent TYPE SORTED TABLE OF ty_detail_form_agent
      WITH UNIQUE KEY agentcode.

    TYPES:
      BEGIN OF ty_detail_form,
        header               TYPE ty_summary_header,
        agents               TYPE tt_detail_form_agent,
        generaltotalsbyclass TYPE tt_summary_total_by_class,
      END OF ty_detail_form.

    CLASS-METHODS resolve_form_header_keys
      IMPORTING
        is_action_input TYPE /eacm/cl_rpdettmat_data=>ty_action_input
      EXPORTING
        ev_bukrs        TYPE bukrs
        ev_zamco        TYPE /eacm/zamco
        ev_zamcf        TYPE /eacm/zamcf.

    CLASS-METHODS build_form_header
      IMPORTING
        is_action_input TYPE /eacm/cl_rpdettmat_data=>ty_action_input
      RETURNING VALUE(rs_header) TYPE ty_summary_header.

    CLASS-METHODS complete_header_from_detail
      IMPORTING
        it_detail TYPE /eacm/cl_rpdettmat_data=>tt_detail
      CHANGING
        cs_header TYPE ty_summary_header.

    CLASS-METHODS build_period_label
      IMPORTING
        it_periods      TYPE tt_period_value
      RETURNING
        VALUE(rv_label) TYPE string.

    CLASS-METHODS period_to_index
      IMPORTING
        iv_period       TYPE string
      RETURNING
        VALUE(rv_index) TYPE i.

    CLASS-METHODS build_summary_xml
      IMPORTING
        is_action_input TYPE /eacm/cl_rpdettmat_data=>ty_action_input
        it_detail       TYPE /eacm/cl_rpdettmat_data=>tt_detail
      RETURNING VALUE(rv_xml_data) TYPE xstring.

    CLASS-METHODS build_detail_xml
      IMPORTING
        is_action_input TYPE /eacm/cl_rpdettmat_data=>ty_action_input
        it_detail       TYPE /eacm/cl_rpdettmat_data=>tt_detail
      RETURNING VALUE(rv_xml_data) TYPE xstring.

    CLASS-METHODS build_summary_form_model
      IMPORTING
        is_action_input TYPE /eacm/cl_rpdettmat_data=>ty_action_input
        it_detail       TYPE /eacm/cl_rpdettmat_data=>tt_detail
      RETURNING VALUE(rs_form) TYPE ty_summary_form.

    CLASS-METHODS build_detail_form_model
      IMPORTING
        is_action_input TYPE /eacm/cl_rpdettmat_data=>ty_action_input
        it_detail       TYPE /eacm/cl_rpdettmat_data=>tt_detail
      RETURNING VALUE(rs_form) TYPE ty_detail_form.

    CLASS-METHODS append_xml_element
      IMPORTING
        io_writer TYPE REF TO if_sxml_writer
        iv_name   TYPE string
        iv_value  TYPE string
      RAISING
        cx_sxml_state_error
        cx_sxml_name_error.

    CLASS-METHODS append_common_context_xml
      IMPORTING
        io_writer       TYPE REF TO if_sxml_writer
        iv_bukrs        TYPE bukrs
        iv_zamco        TYPE string
        iv_zamcf        TYPE string
        iv_agentcode    TYPE ty_agent_code OPTIONAL
        iv_currencycode TYPE waers OPTIONAL
        iv_customercode TYPE kunrg OPTIONAL
      RAISING
        cx_sxml_state_error
        cx_sxml_name_error.

    CLASS-METHODS append_header_xml
      IMPORTING
        io_writer TYPE REF TO if_sxml_writer
        is_header TYPE ty_summary_header
      RAISING
        cx_sxml_state_error
        cx_sxml_name_error.

    CLASS-METHODS append_totals_by_class_xml
      IMPORTING
        io_writer         TYPE REF TO if_sxml_writer
        iv_container_name TYPE string
        iv_item_name      TYPE string
        it_totals         TYPE tt_summary_total_by_class
      RAISING
        cx_sxml_state_error
        cx_sxml_name_error.

    CLASS-METHODS format_date_for_pdf
      IMPORTING
        iv_date        TYPE d
      RETURNING
        VALUE(rv_date) TYPE string.

    CLASS-METHODS render_pdf_from_xml
      IMPORTING
        iv_xml_data TYPE xstring
        iv_form_name TYPE fpname
      RETURNING VALUE(rv_pdf) TYPE xstring
      RAISING
        /eacm/cx_exception
        cx_fp_form_reader
        cx_fp_ads_util.
ENDCLASS.



CLASS /EACM/CL_RPDETTMAT_FORM IMPLEMENTATION.


  METHOD get_pdf_from_data.
    CONSTANTS lc_form_name TYPE fpname VALUE '/EACM/FR_RPDETTMAT'.     " Summary
    CONSTANTS lc_form_name_d TYPE fpname VALUE '/EACM/FR_RPDETTMAT_D'. " Detail
    CONSTANTS lc_form_name_a TYPE fpname VALUE '/EACM/FR_RPDETTMAT'.   " Summary x Agent (Mail)
    CONSTANTS lc_form_name_b TYPE fpname VALUE '/EACM/FR_RPDETTMAT_D'. " Detail x Agent (Mail)

    DATA lv_xml_data TYPE xstring.
    DATA lv_formname TYPE fpname.

    " Punto di ingresso corrente del rendering PDF:
    " il query provider PdfDownload passa qui i dati gia filtrati.
    IF is_action_input-DetailPrint = abap_true.
      lv_xml_data = build_detail_xml(
        is_action_input = is_action_input
        it_detail       = it_detail ).
    ELSE.
      lv_xml_data = build_summary_xml(
        is_action_input = is_action_input
        it_detail       = it_detail ).
    ENDIF.

    IF lv_xml_data IS INITIAL.
      CLEAR rv_pdf.
      RETURN.
    ENDIF.

    lv_formname = COND #( WHEN is_action_input-isSendMail = abap_false
          THEN COND #( WHEN is_action_input-DetailPrint = abap_true
                       THEN lc_form_name_d
                       ELSE lc_form_name )
          ELSE COND #( WHEN is_action_input-DetailPrint = abap_true
                       THEN lc_form_name_b
                       ELSE lc_form_name_a ) ).
    CASE sy-langu.
      WHEN 'I'.
        lv_formname = lv_formname && '_IT'.
      WHEN OTHERS.
    ENDCASE.

    TRY.
      rv_pdf = render_pdf_from_xml(
        iv_xml_data  = lv_xml_data
        iv_form_name = lv_formname ).
      CATCH /eacm/cx_exception INTO DATA(lx_catch).
        DATA(lv_text) = lx_catch->get_text( ).
        DATA(lv_long) = lx_catch->get_longtext( ).
        CLEAR rv_pdf.
        RAISE EXCEPTION TYPE /eacm/cx_exception
              EXPORTING text = lv_text
                        long = lv_long.
      CATCH cx_root INTO DATA(lx_root).
        DATA(lv_etxt) = lx_root->get_text( ).
        DATA(lv_ltxt) = lx_root->get_longtext( ).
        RAISE EXCEPTION TYPE /eacm/cx_exception
              EXPORTING text = lv_etxt
                        long = lv_ltxt.
    ENDTRY.

  ENDMETHOD.


  METHOD resolve_form_header_keys.
    " Header "minimo" del PDF:
    " non cerca piu logiche vecchie, legge solo il contesto attivo di stampa.
    ev_bukrs = is_action_input-CompanyCodeFrom.
    ev_zamco = is_action_input-CompetenceMonthFrom.
    ev_zamcf = is_action_input-FacsimileMonthFrom.
  ENDMETHOD.


  METHOD build_form_header.
    DATA lv_bukrs TYPE bukrs.
    DATA lv_zamco TYPE /eacm/zamco.
    DATA lv_zamcf TYPE /eacm/zamcf.

    resolve_form_header_keys(
      EXPORTING
        is_action_input = is_action_input
      IMPORTING
        ev_bukrs        = lv_bukrs
        ev_zamco        = lv_zamco
        ev_zamcf        = lv_zamcf ).

    rs_header-bukrs = lv_bukrs.
    rs_header-bukrsname = lv_bukrs.
    rs_header-competencemonth = lv_zamco.
    rs_header-facsimilemonth = lv_zamcf.
  ENDMETHOD.


  METHOD complete_header_from_detail.
    DATA lt_zamco TYPE tt_period_value.
    DATA lt_zamcf TYPE tt_period_value.

    FIELD-SYMBOLS <detail> TYPE /eacm/cl_rpdettmat_data=>ty_detail.

    LOOP AT it_detail ASSIGNING <detail>.
      IF cs_header-bukrs IS INITIAL AND <detail>-bukrs IS NOT INITIAL.
        cs_header-bukrs = <detail>-bukrs.
        cs_header-bukrsname = <detail>-bukrs.
      ENDIF.

      IF <detail>-zamco IS NOT INITIAL.
        INSERT |{ <detail>-zamco }| INTO TABLE lt_zamco.
      ENDIF.

      IF <detail>-zamcf IS NOT INITIAL.
        INSERT |{ <detail>-zamcf }| INTO TABLE lt_zamcf.
      ENDIF.
    ENDLOOP.

    IF lt_zamco IS NOT INITIAL.
      cs_header-competencemonth = build_period_label( lt_zamco ).
    ENDIF.

    IF lt_zamcf IS NOT INITIAL.
      cs_header-facsimilemonth = build_period_label( lt_zamcf ).
    ENDIF.
  ENDMETHOD.


  METHOD build_period_label.
    DATA lv_first TYPE string.
    DATA lv_last TYPE string.
    DATA lv_previous_index TYPE i.
    DATA lv_current_index TYPE i.

    CASE lines( it_periods ).
      WHEN 0.
        CLEAR rv_label.
        RETURN.
      WHEN 1.
        READ TABLE it_periods INTO rv_label INDEX 1.
        RETURN.
    ENDCASE.

    LOOP AT it_periods INTO DATA(lv_period).
      lv_current_index = period_to_index( lv_period ).

      IF lv_current_index <= 0.
        rv_label = 'MISTA'.
        RETURN.
      ENDIF.

      IF lv_first IS INITIAL.
        lv_first = lv_period.
      ELSEIF lv_current_index <> lv_previous_index + 1.
        rv_label = 'MISTA'.
        RETURN.
      ENDIF.

      lv_last = lv_period.
      lv_previous_index = lv_current_index.
    ENDLOOP.

    IF lv_first IS INITIAL OR lv_last IS INITIAL.
      rv_label = 'MISTA'.
      RETURN.
    ENDIF.

    rv_label = |{ lv_first }-{ lv_last }|.
  ENDMETHOD.


  METHOD period_to_index.
    DATA lv_year TYPE i.
    DATA lv_month TYPE i.

    rv_index = 0.

    IF strlen( iv_period ) <> 6.
      RETURN.
    ENDIF.

    TRY.
        lv_year = CONV i( iv_period+0(4) ).
        lv_month = CONV i( iv_period+4(2) ).
      CATCH cx_sy_conversion_no_number.
        RETURN.
    ENDTRY.

    IF lv_month < 1 OR lv_month > 12.
      RETURN.
    ENDIF.

    rv_index = lv_year * 12 + lv_month.
  ENDMETHOD.


  METHOD build_summary_xml.
    DATA ls_form TYPE ty_summary_form.

    FIELD-SYMBOLS:
      <agent>    TYPE ty_summary_agent,
      <currency> TYPE ty_summary_currency,
      <customer> TYPE ty_summary_customer,
      <item>     TYPE ty_summary_item.

    " Prima costruiamo il modello gerarchico leggibile,
    " poi lo serializziamo in XML per Adobe.
    ls_form = build_summary_form_model(
      is_action_input = is_action_input
      it_detail       = it_detail ).

    IF ls_form-agents IS INITIAL.
      CLEAR rv_xml_data.
      RETURN.
    ENDIF.

    TRY.
        DATA(lo_writer) = CAST if_sxml_writer(
          cl_sxml_string_writer=>create(
            type     = if_sxml=>co_xt_xml10
            encoding = 'UTF-8' ) ).

        " Da qui in poi il metodo non fa business logic:
        " scrive solo l'XML nell'ordine richiesto dal binding Adobe.
        lo_writer->open_element( name = 'Form' ).
        lo_writer->open_element( name = 'Header' ).

        append_header_xml(
          io_writer = lo_writer
          is_header = ls_form-header ).

        lo_writer->open_element( name = '_Agent' ).
        LOOP AT ls_form-agents ASSIGNING <agent>.
          lo_writer->open_element( name = 'Agent' ).
          " Alcuni campi header vengono ripetuti su ogni nodo:
          " il binding Adobe resta piu semplice se ogni livello e autosufficiente.
          append_common_context_xml(
            io_writer    = lo_writer
            iv_bukrs     = ls_form-header-bukrs
            iv_zamco     = ls_form-header-competencemonth
            iv_zamcf     = ls_form-header-facsimilemonth
            iv_agentcode = <agent>-agentcode ).
          append_xml_element( io_writer = lo_writer iv_name = 'Namea' iv_value = |{ <agent>-agentname }| ).
          append_xml_element( io_writer = lo_writer iv_name = 'AgentState' iv_value = |{ <agent>-agentstate }| ).
          append_xml_element( io_writer = lo_writer iv_name = 'AgentTotalZimco' iv_value = |{ <agent>-agenttotalzimco }| ).
          append_xml_element( io_writer = lo_writer iv_name = 'AgentTotalZiprv' iv_value = |{ <agent>-agenttotalziprv }| ).

          lo_writer->open_element( name = '_Currency' ).

          " La gerarchia reale del riepilogo e:
          " Agent -> Currency -> Customer -> Item.
          LOOP AT <agent>-currencies ASSIGNING <currency>.
            lo_writer->open_element( name = 'Currency' ).
            append_common_context_xml(
              io_writer       = lo_writer
              iv_bukrs        = ls_form-header-bukrs
              iv_zamco        = ls_form-header-competencemonth
              iv_zamcf        = ls_form-header-facsimilemonth
              iv_agentcode    = <agent>-agentcode
              iv_currencycode = <currency>-currencycode ).
            append_xml_element( io_writer = lo_writer iv_name = 'CurrencyTotalZimco' iv_value = |{ <currency>-currencytotalmaturato }| ).
            append_xml_element( io_writer = lo_writer iv_name = 'CurrencyTotalZiprv' iv_value = |{ <currency>-currencytotalprovvigione }| ).

            lo_writer->open_element( name = '_Customer' ).

            LOOP AT <currency>-customers ASSIGNING <customer>.
              lo_writer->open_element( name = 'Customer' ).
              append_common_context_xml(
                io_writer       = lo_writer
                iv_bukrs        = ls_form-header-bukrs
                iv_zamco        = ls_form-header-competencemonth
                iv_zamcf        = ls_form-header-facsimilemonth
                iv_agentcode    = <agent>-agentcode
                iv_currencycode = <currency>-currencycode
                iv_customercode = <customer>-customercode ).
              append_xml_element( io_writer = lo_writer iv_name = 'CustomerName' iv_value = |{ <customer>-customername }| ).
              append_xml_element( io_writer = lo_writer iv_name = 'CustomerTotalZimco' iv_value = |{ <customer>-customertotalmaturato }| ).
              append_xml_element( io_writer = lo_writer iv_name = 'CustomerTotalZiprv' iv_value = |{ <customer>-customertotalprovvigione }| ).

              lo_writer->open_element( name = '_Item' ).

              LOOP AT <customer>-items ASSIGNING <item>.
                lo_writer->open_element( name = 'Item' ).
                append_common_context_xml(
                  io_writer       = lo_writer
                  iv_bukrs        = ls_form-header-bukrs
                  iv_zamco        = ls_form-header-competencemonth
                  iv_zamcf        = ls_form-header-facsimilemonth
                  iv_agentcode    = <agent>-agentcode
                  iv_currencycode = <currency>-currencycode
                  iv_customercode = <customer>-customercode ).
                append_xml_element(
                  io_writer = lo_writer
                  iv_name   = 'Fkdat'
                  iv_value  = format_date_for_pdf( <item>-invoicedate ) ).
                append_xml_element( io_writer = lo_writer iv_name = 'Vbeln' iv_value = |{ <item>-invoicenumber }| ).
                append_xml_element( io_writer = lo_writer iv_name = 'Zclpr' iv_value = |{ <item>-classification }| ).
                append_xml_element( io_writer = lo_writer iv_name = 'Belnr' iv_value = |{ <item>-accountantdoc }| ).
                append_xml_element( io_writer = lo_writer iv_name = 'Zimco' iv_value = |{ <item>-maturatedamount }| ).
                append_xml_element( io_writer = lo_writer iv_name = 'Ziprv' iv_value = |{ <item>-commissionamount }| ).
                lo_writer->close_element( ).
              ENDLOOP.
              lo_writer->close_element( ).
              lo_writer->close_element( ).
            ENDLOOP.
            lo_writer->close_element( ).
            lo_writer->close_element( ).
          ENDLOOP.
          lo_writer->close_element( ).

          " I totali agente stanno sotto il nodo Agent, non in fondo al form.
          append_totals_by_class_xml(
            io_writer         = lo_writer
            iv_container_name = '_AgentTotalsByClass'
            iv_item_name      = 'AgentTotalByClass'
            it_totals         = <agent>-agenttotalsbyclass ).
          lo_writer->close_element( ).
        ENDLOOP.
        lo_writer->close_element( ).

        " I totali generali stanno invece a livello header/form.
        append_totals_by_class_xml(
          io_writer         = lo_writer
          iv_container_name = '_GeneralTotalsByClass'
          iv_item_name      = 'GeneralTotalByClass'
          it_totals         = ls_form-generaltotalsbyclass ).
        lo_writer->close_element( ).
        lo_writer->close_element( ).

        rv_xml_data = CAST cl_sxml_string_writer( lo_writer )->get_output( ).
      CATCH cx_sxml_state_error cx_sxml_name_error.
        CLEAR rv_xml_data.
    ENDTRY.
  ENDMETHOD.


  METHOD build_detail_xml.
    DATA ls_form TYPE ty_detail_form.

    FIELD-SYMBOLS:
      <agent>    TYPE ty_detail_form_agent,
      <currency> TYPE ty_detail_form_currency,
      <customer> TYPE ty_detail_form_customer,
      <item>     TYPE ty_detail_form_item.

    " Stesso schema del riepilogo:
    " prima modello gerarchico, poi sola serializzazione XML.
    ls_form = build_detail_form_model(
      is_action_input = is_action_input
      it_detail       = it_detail ).

    IF ls_form-agents IS INITIAL.
      CLEAR rv_xml_data.
      RETURN.
    ENDIF.

    TRY.
        DATA(lo_writer) = CAST if_sxml_writer(
          cl_sxml_string_writer=>create(
            type     = if_sxml=>co_xt_xml10
            encoding = 'UTF-8' ) ).

        " Qui cambia il layout dati del nodo Item,
        " ma non cambia il principio: nessuna SELECT, solo scrittura XML.
        lo_writer->open_element( name = 'Form' ).
        lo_writer->open_element( name = 'Header' ).

        append_header_xml(
          io_writer = lo_writer
          is_header = ls_form-header ).

        lo_writer->open_element( name = '_Agent' ).
        LOOP AT ls_form-agents ASSIGNING <agent>.
          lo_writer->open_element( name = 'Agent' ).
          " Anche nel dettaglio i campi chiave vengono ripetuti per mantenere stabile il binding.
          append_common_context_xml(
            io_writer    = lo_writer
            iv_bukrs     = ls_form-header-bukrs
            iv_zamco     = ls_form-header-competencemonth
            iv_zamcf     = ls_form-header-facsimilemonth
            iv_agentcode = <agent>-agentcode ).
          append_xml_element( io_writer = lo_writer iv_name = 'Namea' iv_value = |{ <agent>-agentname }| ).
          append_xml_element( io_writer = lo_writer iv_name = 'AgentState' iv_value = |{ <agent>-agentstate }| ).
          append_xml_element( io_writer = lo_writer iv_name = 'AgentTotalZimco' iv_value = |{ <agent>-agenttotalzimco }| ).
          append_xml_element( io_writer = lo_writer iv_name = 'AgentTotalZiprv' iv_value = |{ <agent>-agenttotalziprv }| ).

          lo_writer->open_element( name = '_Currency' ).

          LOOP AT <agent>-currencies ASSIGNING <currency>.
            lo_writer->open_element( name = 'Currency' ).
            append_common_context_xml(
              io_writer       = lo_writer
              iv_bukrs        = ls_form-header-bukrs
              iv_zamco        = ls_form-header-competencemonth
              iv_zamcf        = ls_form-header-facsimilemonth
              iv_agentcode    = <agent>-agentcode
              iv_currencycode = <currency>-currencycode ).
            append_xml_element( io_writer = lo_writer iv_name = 'CurrencyTotalZimco' iv_value = |{ <currency>-currencytotalmaturato }| ).
            append_xml_element( io_writer = lo_writer iv_name = 'CurrencyTotalZiprv' iv_value = |{ <currency>-currencytotalprovvigione }| ).

            lo_writer->open_element( name = '_Customer' ).

            LOOP AT <currency>-customers ASSIGNING <customer>.
              lo_writer->open_element( name = 'Customer' ).
              append_common_context_xml(
                io_writer       = lo_writer
                iv_bukrs        = ls_form-header-bukrs
                iv_zamco        = ls_form-header-competencemonth
                iv_zamcf        = ls_form-header-facsimilemonth
                iv_agentcode    = <agent>-agentcode
                iv_currencycode = <currency>-currencycode
                iv_customercode = <customer>-customercode ).
              append_xml_element( io_writer = lo_writer iv_name = 'CustomerName' iv_value = |{ <customer>-customername }| ).
              append_xml_element( io_writer = lo_writer iv_name = 'CustomerTotalZimco' iv_value = |{ <customer>-customertotalmaturato }| ).
              append_xml_element( io_writer = lo_writer iv_name = 'CustomerTotalZiprv' iv_value = |{ <customer>-customertotalprovvigione }| ).

              lo_writer->open_element( name = '_Item' ).

              LOOP AT <customer>-items ASSIGNING <item>.
                lo_writer->open_element( name = 'Item' ).
                append_common_context_xml(
                  io_writer       = lo_writer
                  iv_bukrs        = ls_form-header-bukrs
                  iv_zamco        = ls_form-header-competencemonth
                  iv_zamcf        = |{ <item>-facsimilemonth }|
                  iv_agentcode    = <agent>-agentcode
                  iv_currencycode = <currency>-currencycode
                  iv_customercode = <customer>-customercode ).
                append_xml_element(
                  io_writer = lo_writer
                  iv_name   = 'Fkdat'
                  iv_value  = format_date_for_pdf( <item>-invoicedate ) ).
                append_xml_element( io_writer = lo_writer iv_name = 'Vbeln' iv_value = |{ <item>-invoicenumber }| ).
                append_xml_element( io_writer = lo_writer iv_name = 'Posnr' iv_value = |{ <item>-posnr }| ).
                append_xml_element( io_writer = lo_writer iv_name = 'Zidrg' iv_value = |{ <item>-zidrg }| ).
                append_xml_element( io_writer = lo_writer iv_name = 'Zclpr' iv_value = |{ <item>-classification }| ).
                append_xml_element( io_writer = lo_writer iv_name = 'Belnr' iv_value = |{ <item>-accountantdoc }| ).
                append_xml_element( io_writer = lo_writer iv_name = 'Zidfs' iv_value = |{ <item>-facsimilenumber }| ).
                append_xml_element( io_writer = lo_writer iv_name = 'Ztpcd' iv_value = |{ <item>-blockcode }| ).
                append_xml_element( io_writer = lo_writer iv_name = 'Zimco' iv_value = |{ <item>-maturatedamount }| ).
                append_xml_element( io_writer = lo_writer iv_name = 'Ziprv' iv_value = |{ <item>-commissionamount }| ).
                lo_writer->close_element( ).
              ENDLOOP.
              lo_writer->close_element( ).
              lo_writer->close_element( ).
            ENDLOOP.
            lo_writer->close_element( ).
            lo_writer->close_element( ).
          ENDLOOP.
          lo_writer->close_element( ).

          append_totals_by_class_xml(
            io_writer         = lo_writer
            iv_container_name = '_AgentTotalsByClass'
            iv_item_name      = 'AgentTotalByClass'
            it_totals         = <agent>-agenttotalsbyclass ).
          lo_writer->close_element( ).
        ENDLOOP.
        lo_writer->close_element( ).

        append_totals_by_class_xml(
          io_writer         = lo_writer
          iv_container_name = '_GeneralTotalsByClass'
          iv_item_name      = 'GeneralTotalByClass'
          it_totals         = ls_form-generaltotalsbyclass ).
        lo_writer->close_element( ).
        lo_writer->close_element( ).

        rv_xml_data = CAST cl_sxml_string_writer( lo_writer )->get_output( ).
      CATCH cx_sxml_state_error cx_sxml_name_error.
        CLEAR rv_xml_data.
    ENDTRY.
  ENDMETHOD.


  METHOD build_summary_form_model.
    DATA ls_item TYPE ty_summary_item.
    DATA ls_total TYPE ty_summary_total_by_class.

    FIELD-SYMBOLS:
      <detail>   TYPE /eacm/cl_rpdettmat_data=>ty_detail,
      <agent>    TYPE ty_summary_agent,
      <currency> TYPE ty_summary_currency,
      <customer> TYPE ty_summary_customer.

    " Nota di manutenzione:
    " questo metodo e build_detail_form_model restano volutamente paralleli.
    " La gerarchia e quasi identica, ma il payload Item cambia abbastanza
    " da rendere poco leggibile una fusione "generica" dei due rami.
    " Header tecnico/visivo usato dal form.
    rs_form-header = build_form_header(
      is_action_input = is_action_input ).

    " Trasforma righe flat in una gerarchia Agent -> Currency -> Customer -> Item.
    LOOP AT it_detail ASSIGNING <detail>.
      READ TABLE rs_form-agents ASSIGNING <agent>
        WITH TABLE KEY agentcode = <detail>-zcdaz.
      IF sy-subrc <> 0.
        INSERT VALUE #(
          agentcode  = <detail>-zcdaz
          agentname  = <detail>-namea
          agentstate = 'Active' ) INTO TABLE rs_form-agents ASSIGNING <agent>.
      ENDIF.

      READ TABLE <agent>-currencies ASSIGNING <currency>
        WITH TABLE KEY currencycode = <detail>-waerk.
      IF sy-subrc <> 0.
        INSERT VALUE #(
          currencycode = <detail>-waerk ) INTO TABLE <agent>-currencies ASSIGNING <currency>.
      ENDIF.

      READ TABLE <currency>-customers ASSIGNING <customer>
        WITH TABLE KEY customercode = <detail>-kunrg.
      IF sy-subrc <> 0.
        INSERT VALUE #(
          customercode = <detail>-kunrg
          customername = <detail>-customername ) INTO TABLE <currency>-customers ASSIGNING <customer>.
      ELSEIF <customer>-customername IS INITIAL
         AND <detail>-customername IS NOT INITIAL.
        <customer>-customername = <detail>-customername.
      ENDIF.

      CLEAR ls_item.
      ls_item-invoicedate = <detail>-fkdat.
      ls_item-invoicenumber = <detail>-vbeln.
      ls_item-classification = <detail>-zclpr.
      ls_item-accountantdoc = <detail>-belnr.
      ls_item-maturatedamount = <detail>-zimco.
      ls_item-commissionamount = <detail>-ziprv.
      " COLLECT compatta eventuali righe identiche al livello di stampa.
      COLLECT ls_item INTO <customer>-items.

      <customer>-customertotalmaturato += <detail>-zimco.
      <customer>-customertotalprovvigione += <detail>-ziprv.
      <currency>-currencytotalmaturato += <detail>-zimco.
      <currency>-currencytotalprovvigione += <detail>-ziprv.
      <agent>-agenttotalzimco += <detail>-zimco.
      <agent>-agenttotalziprv += <detail>-ziprv.
      rs_form-header-totalzimco += <detail>-zimco.
      rs_form-header-totalziprv += <detail>-ziprv.

      CLEAR ls_total.
      ls_total-classification = <detail>-zclpr.
      ls_total-currencycode = <detail>-waerk.
      ls_total-totalmaturato = <detail>-zimco.
      ls_total-totalprovvigione = <detail>-ziprv.
      " Gli stessi importi alimentano sia i totali agente sia i totali generali.
      COLLECT ls_total INTO <agent>-agenttotalsbyclass.
      COLLECT ls_total INTO rs_form-generaltotalsbyclass.
    ENDLOOP.

    " Fallback finale:
    " se il filtro non ha valorizzato l'header, lo completiamo dalla prima riga dati.
    complete_header_from_detail(
      EXPORTING
        it_detail = it_detail
      CHANGING
        cs_header = rs_form-header ).
  ENDMETHOD.


  METHOD build_detail_form_model.
    DATA ls_item TYPE ty_detail_form_item.
    DATA ls_total TYPE ty_summary_total_by_class.

    FIELD-SYMBOLS:
      <detail>   TYPE /eacm/cl_rpdettmat_data=>ty_detail,
      <agent>    TYPE ty_detail_form_agent,
      <currency> TYPE ty_detail_form_currency,
      <customer> TYPE ty_detail_form_customer.

    " Anche il dettaglio usa lo stesso header di base del riepilogo.
    rs_form-header = build_form_header(
      is_action_input = is_action_input ).

    " Stessa gerarchia del riepilogo, ma con item piu ricchi per il layout dettaglio.
    LOOP AT it_detail ASSIGNING <detail>.
      READ TABLE rs_form-agents ASSIGNING <agent>
        WITH TABLE KEY agentcode = <detail>-zcdaz.
      IF sy-subrc <> 0.
        INSERT VALUE #(
          agentcode  = <detail>-zcdaz
          agentname  = <detail>-namea
          agentstate = 'Active' ) INTO TABLE rs_form-agents ASSIGNING <agent>.
      ENDIF.

      READ TABLE <agent>-currencies ASSIGNING <currency>
        WITH TABLE KEY currencycode = <detail>-waerk.
      IF sy-subrc <> 0.
        INSERT VALUE #(
          currencycode = <detail>-waerk ) INTO TABLE <agent>-currencies ASSIGNING <currency>.
      ENDIF.

      READ TABLE <currency>-customers ASSIGNING <customer>
        WITH TABLE KEY customercode = <detail>-kunrg.
      IF sy-subrc <> 0.
        INSERT VALUE #(
          customercode = <detail>-kunrg
          customername = <detail>-customername ) INTO TABLE <currency>-customers ASSIGNING <customer>.
      ELSEIF <customer>-customername IS INITIAL
         AND <detail>-customername IS NOT INITIAL.
        <customer>-customername = <detail>-customername.
      ENDIF.

      CLEAR ls_item.
      ls_item-invoicedate = <detail>-fkdat.
      ls_item-invoicenumber = <detail>-vbeln.
      ls_item-posnr = <detail>-posnr.
      ls_item-zidrg = <detail>-zidrg.
      ls_item-classification = <detail>-zclpr.
      ls_item-accountantdoc = <detail>-belnr.
      ls_item-facsimilemonth = <detail>-zamcf.
      ls_item-facsimilenumber = <detail>-zidfs.
      ls_item-blockcode = <detail>-ztpcd.
      ls_item-maturatedamount = <detail>-zimco.
      ls_item-commissionamount = <detail>-ziprv.
      " COLLECT compatta eventuali righe identiche al livello di stampa.
      COLLECT ls_item INTO <customer>-items.

      <customer>-customertotalmaturato += <detail>-zimco.
      <customer>-customertotalprovvigione += <detail>-ziprv.
      <currency>-currencytotalmaturato += <detail>-zimco.
      <currency>-currencytotalprovvigione += <detail>-ziprv.
      <agent>-agenttotalzimco += <detail>-zimco.
      <agent>-agenttotalziprv += <detail>-ziprv.
      rs_form-header-totalzimco += <detail>-zimco.
      rs_form-header-totalziprv += <detail>-ziprv.

      CLEAR ls_total.
      ls_total-classification = <detail>-zclpr.
      ls_total-currencycode = <detail>-waerk.
      ls_total-totalmaturato = <detail>-zimco.
      ls_total-totalprovvigione = <detail>-ziprv.
      " Gli stessi importi alimentano sia i totali agente sia i totali generali.
      COLLECT ls_total INTO <agent>-agenttotalsbyclass.
      COLLECT ls_total INTO rs_form-generaltotalsbyclass.
    ENDLOOP.

    " Stesso fallback finale del riepilogo per evitare header vuoti.
    complete_header_from_detail(
      EXPORTING
        it_detail = it_detail
      CHANGING
        cs_header = rs_form-header ).
  ENDMETHOD.


  METHOD append_xml_element.
    " Helper minimale per non ripetere open/write/close su ogni singolo campo.
    io_writer->open_element( name = iv_name ).
    io_writer->write_value( iv_value ).
    io_writer->close_element( ).
  ENDMETHOD.


  METHOD append_common_context_xml.
    " Scrive le chiavi di contesto condivise dai nodi del form.
    " Questo evita di riscrivere sempre gli stessi campi in Agent/Currency/Customer/Item.
    append_xml_element( io_writer = io_writer iv_name = 'Bukrs' iv_value = |{ iv_bukrs }| ).
    append_xml_element( io_writer = io_writer iv_name = 'Zamco' iv_value = |{ iv_zamco }| ).
    append_xml_element( io_writer = io_writer iv_name = 'Zamcf' iv_value = |{ iv_zamcf }| ).

    IF iv_agentcode IS NOT INITIAL.
      append_xml_element( io_writer = io_writer iv_name = 'Zcdaz' iv_value = |{ iv_agentcode }| ).
    ENDIF.
    IF iv_currencycode IS NOT INITIAL.
      append_xml_element( io_writer = io_writer iv_name = 'Waerk' iv_value = |{ iv_currencycode }| ).
    ENDIF.
    IF iv_customercode IS NOT INITIAL.
      append_xml_element( io_writer = io_writer iv_name = 'Kunrg' iv_value = |{ iv_customercode }| ).
    ENDIF.
  ENDMETHOD.


  METHOD append_header_xml.
    " Scrive solo i campi comuni della testata.
    append_xml_element( io_writer = io_writer iv_name = 'Bukrs' iv_value = |{ is_header-bukrs }| ).
    append_xml_element( io_writer = io_writer iv_name = 'Zamco' iv_value = |{ is_header-competencemonth }| ).
    append_xml_element( io_writer = io_writer iv_name = 'Zamcf' iv_value = |{ is_header-facsimilemonth }| ).
    append_xml_element( io_writer = io_writer iv_name = 'TotalZimco' iv_value = |{ is_header-totalzimco }| ).
    append_xml_element( io_writer = io_writer iv_name = 'TotalZiprv' iv_value = |{ is_header-totalziprv }| ).
  ENDMETHOD.


  METHOD append_totals_by_class_xml.
    FIELD-SYMBOLS <total> TYPE ty_summary_total_by_class.

    " Stesso helper riusato per:
    " - totali per agente
    " - totali generali finali
    io_writer->open_element( name = iv_container_name ).
    LOOP AT it_totals ASSIGNING <total>.
      io_writer->open_element( name = iv_item_name ).
      append_xml_element( io_writer = io_writer iv_name = 'Classification' iv_value = |{ <total>-classification }| ).
      append_xml_element( io_writer = io_writer iv_name = 'CurrencyCode' iv_value = |{ <total>-currencycode }| ).
      append_xml_element( io_writer = io_writer iv_name = 'TotalMaturato' iv_value = |{ <total>-totalmaturato }| ).
      append_xml_element( io_writer = io_writer iv_name = 'TotalProvvigione' iv_value = |{ <total>-totalprovvigione }| ).
      io_writer->close_element( ).
    ENDLOOP.
    io_writer->close_element( ).
  ENDMETHOD.


  METHOD format_date_for_pdf.
    DATA lv_date TYPE string.

    IF iv_date IS INITIAL.
      CLEAR rv_date.
      RETURN.
    ENDIF.

    lv_date = |{ iv_date }|.

    IF strlen( lv_date ) = 8.
      rv_date = |{ lv_date+6(2) }.{ lv_date+4(2) }.{ lv_date(4) }|.
    ELSE.
      rv_date = lv_date.
    ENDIF.
  ENDMETHOD.


  METHOD render_pdf_from_xml.
    " ADS riceve XML dati + layout XDP e restituisce il PDF finale.
    DATA(lo_reader) = cl_fp_form_reader=>create_form_reader( iv_form_name ).
    DATA(lv_layout) = lo_reader->get_layout( ).
    DATA lv_langu TYPE string.

    lv_langu = COND #( WHEN sy-langu EQ 'I' THEN 'it_IT' ELSE 'en_US' ).
    TRY.
      cl_fp_ads_util=>render_pdf(
        EXPORTING
          iv_xml_data   = iv_xml_data
          iv_xdp_layout = lv_layout
          iv_locale     = lv_langu " 'en_US'
        IMPORTING
          ev_pdf        = rv_pdf ).
      CATCH cx_root INTO DATA(lx_root).
        DATA(lv_text) = lx_root->get_text( ).
        DATA(lv_long) = lx_root->get_longtext( ).
        CLEAR rv_pdf.
        RAISE EXCEPTION TYPE /eacm/cx_exception
              EXPORTING text = lv_text
                        long = lv_long.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
