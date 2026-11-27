CLASS /eacm/cl_rpdettmat_data DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    " Mappa veloce della classe:
    " - ty_request = filtri backend normalizzati
    " - ty_detail  = dataset flat base del report
    " - get_data   = coordinatore leggero
    " - get_detail = SELECT reale su /EACM/I_RPDETTMAT
    " Tipi di contesto condivisi fra query provider, lettura dati e form PDF.
    TYPES ty_agent_type TYPE c LENGTH 1.
    TYPES ty_agent_code TYPE c LENGTH 10.
    TYPES ty_agent_id TYPE c LENGTH 4.
    TYPES ty_agent_name TYPE c LENGTH 35.
    TYPES ty_split_flag TYPE c LENGTH 1.
    TYPES ty_percent_5 TYPE p LENGTH 5 DECIMALS 5.
    TYPES tt_r_bukrs TYPE RANGE OF bukrs.
    TYPES tt_r_zamco TYPE RANGE OF /eacm/zamco.
    TYPES tt_r_zamcf TYPE RANGE OF /eacm/zamcf.
    TYPES tt_r_zidfs TYPE RANGE OF /eacm/zidfs.
    TYPES tt_r_vkorg TYPE RANGE OF vkorg.
    TYPES tt_r_zclpr TYPE RANGE OF /eacm/zclpr.
    TYPES tt_r_ztpag TYPE RANGE OF ty_agent_type.
    TYPES tt_r_zcdaz TYPE RANGE OF ty_agent_code.
    TYPES tt_r_vbeln TYPE RANGE OF vbeln.

    TYPES:
      " Contesto tecnico della stampa:
      " oggi arriva dal query provider, ma mantiene ancora nomi storici From/To.
      BEGIN OF ty_action_input,
        CompanyCodeFrom       TYPE bukrs,
        CompanyCodeTo         TYPE bukrs,
        CompetenceMonthFrom   TYPE /eacm/zamco,
        CompetenceMonthTo     TYPE /eacm/zamco,
        FacsimileMonthFrom    TYPE /eacm/zamcf,
        FacsimileMonthTo      TYPE /eacm/zamcf,
        FacsimileNumberFrom   TYPE /eacm/zidfs,
        FacsimileNumberTo     TYPE /eacm/zidfs,
        SalesOrgFrom          TYPE vkorg,
        SalesOrgTo            TYPE vkorg,
        CommissionClassFrom   TYPE /eacm/zclpr,
        CommissionClassTo     TYPE /eacm/zclpr,
        AgentTypeFrom         TYPE ty_agent_type,
        AgentTypeTo           TYPE ty_agent_type,
        AgentFrom             TYPE ty_agent_code,
        AgentTo               TYPE ty_agent_code,
        SalesDocumentFrom     TYPE vbeln,
        SalesDocumentTo       TYPE vbeln,
        DetailPrint           TYPE abap_boolean,
        IncludeBlocked        TYPE abap_boolean,
        IncludeAntMinReceived TYPE abap_boolean,
        isSendMail            TYPE abap_boolean,
      END OF ty_action_input.

    TYPES:
      " Request backend normalizzata:
      " qui i filtri OData sono gia tradotti in range ABAP utilizzabili in SELECT.
      BEGIN OF ty_request,
        detail          TYPE abap_bool,
        include_blocked TYPE abap_bool,
        include_antmin  TYPE abap_bool,
        r_bukrs         TYPE tt_r_bukrs,
        r_zamco         TYPE tt_r_zamco,
        r_zamcf         TYPE tt_r_zamcf,
        r_zidfs         TYPE tt_r_zidfs,
        r_vkorg         TYPE tt_r_vkorg,
        r_zclpr         TYPE tt_r_zclpr,
        r_ztpag         TYPE tt_r_ztpag,
        r_zcdaz         TYPE tt_r_zcdaz,
        r_vbeln         TYPE tt_r_vbeln,
      END OF ty_request.

    TYPES:
      " Dataset flat base del report.
      " Tutto il resto nasce da qui: PDF riepilogo, PDF dettaglio e futuri riusi.
      BEGIN OF ty_detail,
        vkorg          TYPE vkorg,
        vtweg          TYPE vtweg,
        zclpr          TYPE /eacm/zclpr,
        vbeln          TYPE vbeln,
        posnr          TYPE posnr,
        zcdaz          TYPE ty_agent_code,
        zidag          TYPE ty_agent_id,
        zidrg          TYPE /eacm/zidrg,
        bukrs          TYPE bukrs,
        gjahr          TYPE gjahr,
        fkdat          TYPE fkdat,
        belnr          TYPE belnr_d,
        bldat          TYPE bldat,
        kunrg          TYPE kunrg,
        customername   TYPE name1_gp,
        matnr          TYPE matnr,
        zamco          TYPE /eacm/zamco,
        zamcf          TYPE /eacm/zamcf,
        zidfs          TYPE /eacm/zidfs,
        waerk          TYPE waers,
        zzwaer         TYPE /eacm/zcuky,
        namea          TYPE ty_agent_name,
        ztpag          TYPE ty_agent_type,
        ztpagdoc       TYPE ty_agent_type,
        zdeag          TYPE /eacm/zdeag,
        vkgrp          TYPE vkgrp,
        vkbur          TYPE vkbur,
        fkart          TYPE fkart,
        vbtyp          TYPE vbtyp,
        blart          TYPE blart,
        budat          TYPE /eacm/zbudat,
        maktx          TYPE maktx,
        ztprv          TYPE /eacm/ztprv,
        zdest          TYPE /eacm/zdest,
        zstredoc       TYPE ty_split_flag,
        zstredet       TYPE ty_split_flag,
        ztpcd          TYPE /eacm/ztpcd,
        zcspv          TYPE /eacm/zcdcau,
        zpcpr          TYPE ty_percent_5,
        zwaersp        TYPE /eacm/zwaersp,
        zkurrfp        TYPE /eacm/zkurrfp,
        zpercsosp      TYPE /eacm/zpercsosp,
        zzinc          TYPE /eacm/zzincasso,
        kurrf          TYPE /eacm/zkurrf,
        signmultiplier TYPE i,
        zimpp          TYPE /eacm/zimpp,
        zimco          TYPE /eacm/zimco,
        ziprv          TYPE /eacm/ziprv,
        ziprvs         TYPE /eacm/ziprv,
        ziman          TYPE /eacm/ziman,
        zimii          TYPE /eacm/zimii,
        zimiidd        TYPE /eacm/zimiidd,
        zimpe          TYPE /eacm/zimpe,
        zimst          TYPE /eacm/zimst,
        zlord          TYPE /eacm/zlord,
        zimlr          TYPE /eacm/zimlr,
        ziprvsf        TYPE /eacm/ziprvsf,
        zimansf        TYPE /eacm/zimansf,
        zirecsf        TYPE /eacm/zirecsf,
      END OF ty_detail.
    TYPES tt_detail TYPE STANDARD TABLE OF ty_detail WITH EMPTY KEY.

    CLASS-METHODS get_data
      IMPORTING
        is_request TYPE ty_request
      EXPORTING
        et_detail  TYPE tt_detail.

    CLASS-METHODS get_detail
      IMPORTING
        is_request       TYPE ty_request
      RETURNING
        VALUE(rt_detail) TYPE tt_detail.

protected section.
  PRIVATE SECTION.
    CLASS-METHODS apply_antmin_detail
      IMPORTING
        is_request TYPE ty_request
      CHANGING
        ct_detail  TYPE tt_detail.
ENDCLASS.



CLASS /EACM/CL_RPDETTMAT_DATA IMPLEMENTATION.


  METHOD get_data.
    CLEAR et_detail.

    " Punto di ingresso dati:
    " restituisce sempre il dettaglio filtrato completo.
    et_detail = get_detail( is_request ).

    IF is_request-include_antmin = abap_true.
      " Questo checkbox non filtra: arricchisce o modifica il dataset trovato.
      apply_antmin_detail(
        EXPORTING
          is_request = is_request
          CHANGING
          ct_detail  = et_detail ).
    ENDIF.
  ENDMETHOD.


  METHOD get_detail.
    DATA lv_include_blocked TYPE c LENGTH 1.
    DATA lv_has_bukrs TYPE c LENGTH 1.
    DATA lv_has_zamco TYPE c LENGTH 1.
    DATA lv_has_zamcf TYPE c LENGTH 1.
    DATA lv_has_zidfs TYPE c LENGTH 1.
    DATA lv_has_vkorg TYPE c LENGTH 1.
    DATA lv_has_zclpr TYPE c LENGTH 1.
    DATA lv_has_ztpag TYPE c LENGTH 1.
    DATA lv_has_zcdaz TYPE c LENGTH 1.
    DATA lv_has_vbeln TYPE c LENGTH 1.

    IF is_request-include_blocked = abap_true.
      lv_include_blocked = 'X'.
    ENDIF.

    IF is_request-r_bukrs IS NOT INITIAL.
      lv_has_bukrs = 'X'.
    ENDIF.
    IF is_request-r_zamco IS NOT INITIAL.
      lv_has_zamco = 'X'.
    ENDIF.
    IF is_request-r_zamcf IS NOT INITIAL.
      lv_has_zamcf = 'X'.
    ENDIF.
    IF is_request-r_zidfs IS NOT INITIAL.
      lv_has_zidfs = 'X'.
    ENDIF.
    IF is_request-r_vkorg IS NOT INITIAL.
      lv_has_vkorg = 'X'.
    ENDIF.
    IF is_request-r_zclpr IS NOT INITIAL.
      lv_has_zclpr = 'X'.
    ENDIF.
    IF is_request-r_ztpag IS NOT INITIAL.
      lv_has_ztpag = 'X'.
    ENDIF.
    IF is_request-r_zcdaz IS NOT INITIAL.
      lv_has_zcdaz = 'X'.
    ENDIF.
    IF is_request-r_vbeln IS NOT INITIAL.
      lv_has_vbeln = 'X'.
    ENDIF.

    " I flag lv_has_* evitano WHERE dinamici:
    " ogni filtro si attiva solo se la relativa range contiene almeno una condizione.
    SELECT FROM /eacm/i_rpdettmat
      FIELDS
        Vkorg,
        Vtweg,
        Zclpr,
        Vbeln,
        Posnr,
        Zcdaz,
        Zidag,
        Zidrg,
        Bukrs,
        Gjahr,
        Fkdat,
        Belnr,
        Bldat,
        Kunrg,
        CustomerName,
        Matnr,
        Zamco,
        Zamcf,
        Zidfs,
        Waerk,
        Zzwaer,
        Namea,
        Ztpag,
        ZtpagDoc,
        Zdeag,
        Vkgrp,
        Vkbur,
        Fkart,
        Vbtyp,
        Blart,
        Budat,
        Maktx,
        Ztprv,
        Zdest,
        ZstreDoc,
        ZstreDet,
        Ztpcd,
        Zcspv,
        Zpcpr,
        Zwaersp,
        Zkurrfp,
        Zpercsosp,
        Zzinc,
        Kurrf,
        SignMultiplier,
        Zimpp,
        Zimco,
        Ziprv,
        Ziprvs,
        Ziman,
        Zimii,
        Zimiidd,
        Zimpe,
        Zimst,
        Zlord,
        Zimlr,
        Ziprvsf,
        Zimansf,
        Zirecsf
      WHERE ( @lv_has_bukrs = '' OR Bukrs IN @is_request-r_bukrs )
        AND ( @lv_has_zamco = '' OR Zamco IN @is_request-r_zamco )
        AND ( @lv_has_zamcf = '' OR Zamcf IN @is_request-r_zamcf )
        AND ( @lv_has_zidfs = '' OR Zidfs IN @is_request-r_zidfs )
        AND ( @lv_has_vkorg = '' OR Vkorg IN @is_request-r_vkorg )
        AND ( @lv_has_zclpr = '' OR Zclpr IN @is_request-r_zclpr )
        AND ( @lv_has_ztpag = '' OR ZtpagDoc IN @is_request-r_ztpag )
        AND ( @lv_has_zcdaz = '' OR Zcdaz IN @is_request-r_zcdaz )
        AND ( @lv_has_vbeln = '' OR Vbeln IN @is_request-r_vbeln )
        AND ( @lv_include_blocked = 'X' OR Ztpcd = '' )
      INTO CORRESPONDING FIELDS OF TABLE @rt_detail.
  ENDMETHOD.


  METHOD apply_antmin_detail.
    " Gestisce il checkbox 'Ant.A./Min.G. ricevuti'.
    " Non e un filtro puro: il report storico legge altre sorgenti
    " e puo modificare o aggiungere righe al dettaglio gia trovato.
  ENDMETHOD.
ENDCLASS.
