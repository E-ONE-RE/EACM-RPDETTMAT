@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: '/EACM/I_RPDETTMAT - Dett.provv.maturate'
@Metadata.ignorePropagatedAnnotations: true

define root view entity /EACM/I_RPDETTMAT
  as select from    /eacm/zprdp                as Prdp

    inner join      /eacm/prdo                 as Prdo  on  Prdo.vkorg = Prdp.vkorg
                                                        and Prdo.vtweg = Prdp.vtweg
                                                        and Prdo.zclpr = Prdp.zclpr
                                                        and Prdo.vbeln = Prdp.vbeln
                                                        and Prdo.posnr = Prdp.posnr
                                                        and Prdo.zcdaz = Prdp.zcdaz
                                                        and Prdo.zidag = Prdp.zidag

    inner join      /EACM/I_SDTYPESIGN         as Sign  on Sign.vbtyp = Prdo.vbtyp

    left outer join /EACM/I_AGENTDATA          as Agent on Agent.zcdaz = Prdp.zcdaz

    left outer join /EACM/I_BUSINESS_PARTNER_C as Kna1  on Kna1.BusinessPartner = Prdo.kunrg

{
  key Prdp.vkorg                                                                            as Vkorg,
  key Prdp.vtweg                                                                            as Vtweg,
  key Prdp.zclpr                                                                            as Zclpr,
  key Prdp.vbeln                                                                            as Vbeln,
  key Prdp.posnr                                                                            as Posnr,
  key Prdp.zcdaz                                                                            as Zcdaz,
  key Prdp.zidag                                                                            as Zidag,
  key Prdp.zidrg                                                                            as Zidrg,

      Prdp.bukrs                                                                            as Bukrs,
      Prdp.gjahr                                                                            as Gjahr,
      Prdp.fkdat                                                                            as Fkdat,
      Prdp.belnr                                                                            as Belnr,
      Prdp.bldat                                                                            as Bldat,
      Prdp.kunrg                                                                            as Kunrg,
      Prdp.matnr                                                                            as Matnr,
      Prdp.zamco                                                                            as Zamco,
      Prdp.zamcf                                                                            as Zamcf,
      Prdp.zidfs                                                                            as Zidfs,
      Prdp.waerk                                                                            as Waerk,
      Prdo.zwaer                                                                            as Zzwaer,

      Agent.name1                                                                           as Namea,
      Agent.ztpag                                                                           as Ztpag,
      Prdo.ztpag                                                                            as ZtpagDoc,
      Agent.Zdeag                                                                           as Zdeag,
      Kna1.Name                                                                             as CustomerName,
  //    cast('' as abap.char(40)) as CustomerName,
      Prdo.vkgrp                                                                            as Vkgrp,
      Prdo.vkbur                                                                            as Vkbur,
      Prdo.fkart                                                                            as Fkart,
      Prdo.vbtyp                                                                            as Vbtyp,
      Prdo.blart                                                                            as Blart,
      Prdo.budat                                                                            as Budat,
      Prdo.maktx                                                                            as Maktx,
      Prdo.ztprv                                                                            as Ztprv,
      Prdo.zdest                                                                            as Zdest,
      Prdo.zstre                                                                            as ZstreDoc,
      Prdp.zstre                                                                            as ZstreDet,
      Prdp.ztpcd                                                                            as Ztpcd,
      Prdp.zcspv                                                                            as Zcspv,
      Prdp.zpcpr                                                                            as Zpcpr,
      Prdp.zwaersp                                                                          as Zwaersp,
      Prdp.zkurrfp                                                                          as Zkurrfp,
      Prdp.zpercsosp                                                                        as Zpercsosp,
      @Semantics.amount.currencyCode: 'Zwaersp'
      Prdp.zinc                                                                             as Zzinc,
      Prdo.kurrf                                                                            as Kurrf,

      Sign.segno                                                                            as SignMultiplier,

      @Semantics.amount.currencyCode: 'Waerk'
      cast( ( curr_to_decfloat_amount( Prdo.zimpp ) * Sign.segno )  as /eacm/zimpp )        as Zimpp,

      @Semantics.amount.currencyCode: 'Waerk'
      cast( case
              when Prdp.ztpcd = 'S'
                then 0
              when Prdp.ziman <> 0
                then ( curr_to_decfloat_amount( Prdp.ziman ) * Sign.segno )
                else ( curr_to_decfloat_amount( Prdo.zimco ) * Sign.segno )
            end as abap.dec( 23, 2 ) )                                                      as Zimco,

      @Semantics.amount.currencyCode: 'Waerk'
      cast( case
              when Prdp.ziman <> 0 and Prdo.zstre <> 'C'
                then 0
              when Prdp.ziman <> 0
                then ( curr_to_decfloat_amount( Prdp.ziman ) * Sign.segno )
                else ( curr_to_decfloat_amount( Prdp.ziprv ) * Sign.segno )
            end as abap.dec( 23, 2 ) )                                                      as Ziprv,

      @Semantics.amount.currencyCode: 'Waerk'
      cast( case
              when Prdp.ztpcd = 'S'
                then ( curr_to_decfloat_amount( Prdp.ziprv ) * Sign.segno )
                else 0
            end as abap.dec( 23, 2 ) )                                                      as Ziprvs,

      @Semantics.amount.currencyCode: 'Waerk'
      cast( ( curr_to_decfloat_amount( Prdp.ziman ) * Sign.segno ) as abap.dec( 23, 2 ) )   as Ziman,

      @Semantics.amount.currencyCode: 'Waerk'
      cast( ( curr_to_decfloat_amount( Prdo.zimii ) * Sign.segno ) as /eacm/zimii )         as Zimii,

      @Semantics.amount.currencyCode: 'Waerk'
      cast( ( curr_to_decfloat_amount( Prdo.zimiidd ) * Sign.segno ) as abap.dec( 23, 2 ) ) as Zimiidd,

      @Semantics.amount.currencyCode: 'Waerk'
      cast( ( curr_to_decfloat_amount( Prdo.zimpe ) * Sign.segno ) as abap.dec( 23, 2 ) )   as Zimpe,

      @Semantics.amount.currencyCode: 'Waerk'
      cast( case
        when Prdp.ztpcd = 'S'
          then 0
        else ( curr_to_decfloat_amount( Prdo.zimst ) * Sign.segno )
      end as abap.dec( 23, 2 ) )                                                            as Zimst,

      @Semantics.amount.currencyCode: 'Waerk'
      cast( ( curr_to_decfloat_amount( Prdo.zlord ) * Sign.segno ) as abap.dec( 23, 2 ) )   as Zlord,

      @Semantics.amount.currencyCode: 'Zzwaer'
      cast( ( curr_to_decfloat_amount( Prdo.zimlr ) * Sign.segno ) as abap.dec( 23, 2 ) )   as Zimlr,

      @Semantics.amount.currencyCode: 'Zwaersp'
      cast( ( curr_to_decfloat_amount( Prdp.ziprvsf ) * Sign.segno ) as abap.dec( 23, 2 ) ) as Ziprvsf,

      @Semantics.amount.currencyCode: 'Zwaersp'
      cast( ( curr_to_decfloat_amount( Prdp.zimansf ) * Sign.segno ) as abap.dec( 23, 2 ) ) as Zimansf,

      @Semantics.amount.currencyCode: 'Zwaersp'
      cast( ( curr_to_decfloat_amount( Prdp.zirecsf ) * Sign.segno ) as abap.dec( 23, 2 ) ) as Zirecsf
}
where
      Agent.zcdaz is not null
  and Prdp.zstre  <> 'D'
