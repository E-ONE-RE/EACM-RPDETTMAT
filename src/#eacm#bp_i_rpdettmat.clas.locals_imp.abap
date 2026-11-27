CLASS lhc_commissiondetail DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PUBLIC SECTION.
  PRIVATE SECTION.
    METHODS:
      READ FOR READ
        IMPORTING keys FOR READ CommissionDetail
        RESULT result.

    METHODS:
      LOCK FOR LOCK
        IMPORTING keys FOR LOCK CommissionDetail.

    METHODS:
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
          REQUEST requested_authorizations FOR CommissionDetail
        RESULT result.
ENDCLASS.

CLASS lsc_commissiondetail DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS finalize REDEFINITION.
    METHODS check_before_save REDEFINITION.
    METHODS save REDEFINITION.
    METHODS cleanup REDEFINITION.
    METHODS cleanup_finalize REDEFINITION.
ENDCLASS.

CLASS lhc_commissiondetail IMPLEMENTATION.
  METHOD READ.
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
        CustomerName, "27/11/2026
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
      FOR ALL ENTRIES IN @keys
      WHERE Vkorg = @keys-Vkorg
        AND Vtweg = @keys-Vtweg
        AND Zclpr = @keys-Zclpr
        AND Vbeln = @keys-Vbeln
        AND Posnr = @keys-Posnr
        AND Zcdaz = @keys-Zcdaz
        AND Zidag = @keys-Zidag
        AND Zidrg = @keys-Zidrg
      INTO CORRESPONDING FIELDS OF TABLE @result.
  ENDMETHOD.

  METHOD LOCK.
  ENDMETHOD.

  METHOD GET_GLOBAL_AUTHORIZATIONS.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_commissiondetail IMPLEMENTATION.
  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD save.
    " Nessun salvataggio tecnico:
    " il PDF passa dalla URL PdfDownload e non da una staging table.
  ENDMETHOD.

  METHOD cleanup.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.
ENDCLASS.

