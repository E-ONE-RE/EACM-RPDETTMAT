@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Dettaglio provvigioni maturate'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define root view entity /EACM/C_RPDETTMAT
  provider contract transactional_query

  as projection on /EACM/I_RPDETTMAT
{
  key Vkorg, 
  key Vtweg,
  key Zclpr,
  key Vbeln,
  key Posnr,
  key Zcdaz,
  key Zidag,
  key Zidrg,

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
      @Semantics.amount.currencyCode: 'Zwaersp'
      Zzinc,
      Kurrf,
      SignMultiplier,
      @Semantics.amount.currencyCode: 'Waerk'
      Zimpp,
      Zimco,
      Ziprv,
      Ziprvs,
      Ziman,
      @Semantics.amount.currencyCode: 'Waerk'
      Zimii,
      Zimiidd,
      Zimpe,
      Zimst,
      Zlord,
      Zimlr,
      Ziprvsf,
      Zimansf,
      Zirecsf,
//      @EndUserText.label: 'Customer name' // add CustomerName 13112026
      CustomerName  // add CustomerName 13112026
}
