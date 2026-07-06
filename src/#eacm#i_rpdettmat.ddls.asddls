@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: '/EACM/I_RPDETTMAT - Dett.provv.maturate'
@Metadata.ignorePropagatedAnnotations: true

define root view entity /EACM/I_RPDETTMAT
  as select from /eacm/zprdp as Prdp

    inner join /eacm/prdo as Prdo
      on  Prdo.vkorg = Prdp.vkorg
      and Prdo.vtweg = Prdp.vtweg
      and Prdo.zclpr = Prdp.zclpr
      and Prdo.vbeln = Prdp.vbeln
      and Prdo.posnr = Prdp.posnr
      and Prdo.zcdaz = Prdp.zcdaz
      and Prdo.zidag = Prdp.zidag

    left outer join /EACM/I_RPAGENT as LastAgent
      on LastAgent.zcdaz = Prdp.zcdaz

    left outer join /eacm/zpraa as Agent
      on  Agent.zcdaz = LastAgent.zcdaz
      and Agent.erdat = LastAgent.erdat
      and Agent.zstre <> 'A'
      and Agent.zstre <> 'S'

    left outer join /eacm/zpr02 as AgentType
      on AgentType.ztpag = Agent.ztpag
      


    left outer join /eacm/zpr48 as SignRule
      on SignRule.vbtyp = Prdo.vbtyp

{
  key Prdp.vkorg             as Vkorg,
  key Prdp.vtweg             as Vtweg,
  key Prdp.zclpr             as Zclpr,
  key Prdp.vbeln             as Vbeln,
  key Prdp.posnr             as Posnr,
  key Prdp.zcdaz             as Zcdaz,
  key Prdp.zidag             as Zidag,
  key Prdp.zidrg             as Zidrg,

      Prdp.bukrs             as Bukrs,
      Prdp.gjahr             as Gjahr,
      Prdp.fkdat             as Fkdat,
      Prdp.belnr             as Belnr,
      Prdp.bldat             as Bldat,
      Prdp.kunrg             as Kunrg,
      Prdp.matnr             as Matnr,
      Prdp.zamco             as Zamco,
      Prdp.zamcf             as Zamcf,
      Prdp.zidfs             as Zidfs,
      Prdp.waerk             as Waerk,
      Prdo.zwaer             as Zzwaer,

      Agent.name1            as Namea,
      Agent.ztpag            as Ztpag,
      Prdo.ztpag             as ZtpagDoc,
      AgentType.zdeag        as Zdeag,
      cast( '' as abap.char(35) ) as CustomerName,

      Prdo.vkgrp             as Vkgrp,
      Prdo.vkbur             as Vkbur,
      Prdo.fkart             as Fkart,
      Prdo.vbtyp             as Vbtyp,
      Prdo.blart             as Blart,
      Prdo.budat             as Budat,
      Prdo.maktx             as Maktx,
      Prdo.ztprv             as Ztprv,
      Prdo.zdest             as Zdest,
      Prdo.zstre             as ZstreDoc,
      Prdp.zstre             as ZstreDet,
      Prdp.ztpcd             as Ztpcd,
      Prdp.zcspv             as Zcspv,
      Prdp.zpcpr             as Zpcpr,
      Prdp.zwaersp           as Zwaersp,
      Prdp.zkurrfp           as Zkurrfp,
      Prdp.zpercsosp         as Zpercsosp,
      @Semantics.amount.currencyCode: 'Zwaersp'
      Prdp.zinc              as Zzinc,
      Prdo.kurrf             as Kurrf,

      case when SignRule.zsegn = '-1' then -1 else 1 end as SignMultiplier,

      @Semantics.amount.currencyCode: 'Waerk'
      cast( case
        when SignRule.zsegn = '-1'
          then curr_to_decfloat_amount( Prdo.zimpp ) * -1
        else curr_to_decfloat_amount( Prdo.zimpp )
      end as abap.dec( 23, 2 ) ) as Zimpp,

      @Semantics.amount.currencyCode: 'Waerk'
      cast( case
        when Prdp.ztpcd = 'S'
          then 0
        when Prdp.ziman <> 0 and SignRule.zsegn = '-1'
          then curr_to_decfloat_amount( Prdp.ziman ) * -1
        when Prdp.ziman <> 0
          then curr_to_decfloat_amount( Prdp.ziman )
        when SignRule.zsegn = '-1'
          then curr_to_decfloat_amount( Prdo.zimco ) * -1
        else curr_to_decfloat_amount( Prdo.zimco )
      end as abap.dec( 23, 2 ) ) as Zimco,

      @Semantics.amount.currencyCode: 'Waerk'
      cast( case
        when Prdp.ziman <> 0 and Prdo.zstre <> 'C'
          then 0
        when Prdp.ziman <> 0 and SignRule.zsegn = '-1'
          then curr_to_decfloat_amount( Prdp.ziman ) * -1
        when Prdp.ziman <> 0
          then curr_to_decfloat_amount( Prdp.ziman )
        when SignRule.zsegn = '-1'
          then curr_to_decfloat_amount( Prdp.ziprv ) * -1
        else curr_to_decfloat_amount( Prdp.ziprv )
      end as abap.dec( 23, 2 ) ) as Ziprv,

      @Semantics.amount.currencyCode: 'Waerk'
      cast( case
        when Prdp.ztpcd = 'S' and SignRule.zsegn = '-1'
          then curr_to_decfloat_amount( Prdp.ziprv ) * -1
        when Prdp.ztpcd = 'S'
          then curr_to_decfloat_amount( Prdp.ziprv )
        else 0
      end as abap.dec( 23, 2 ) ) as Ziprvs,

      @Semantics.amount.currencyCode: 'Waerk'
      cast( case
        when SignRule.zsegn = '-1'
          then curr_to_decfloat_amount( Prdp.ziman ) * -1
        else curr_to_decfloat_amount( Prdp.ziman )
      end as abap.dec( 23, 2 ) ) as Ziman,

      @Semantics.amount.currencyCode: 'Waerk'
      cast( case
        when SignRule.zsegn = '-1'
          then curr_to_decfloat_amount( Prdo.zimii ) * -1
        else curr_to_decfloat_amount( Prdo.zimii )
      end as abap.dec( 23, 2 ) ) as Zimii,

      @Semantics.amount.currencyCode: 'Waerk'
      cast( case
        when SignRule.zsegn = '-1'
          then curr_to_decfloat_amount( Prdo.zimiidd ) * -1
        else curr_to_decfloat_amount( Prdo.zimiidd )
      end as abap.dec( 23, 2 ) ) as Zimiidd,

      @Semantics.amount.currencyCode: 'Waerk'
      cast( case
        when SignRule.zsegn = '-1'
          then curr_to_decfloat_amount( Prdo.zimpe ) * -1
        else curr_to_decfloat_amount( Prdo.zimpe )
      end as abap.dec( 23, 2 ) ) as Zimpe,

      @Semantics.amount.currencyCode: 'Waerk'
      cast( case
        when Prdp.ztpcd = 'S'
          then 0
        when SignRule.zsegn = '-1'
          then curr_to_decfloat_amount( Prdo.zimst ) * -1
        else curr_to_decfloat_amount( Prdo.zimst )
      end as abap.dec( 23, 2 ) ) as Zimst,

      @Semantics.amount.currencyCode: 'Waerk'
      cast( case
        when SignRule.zsegn = '-1'
          then curr_to_decfloat_amount( Prdo.zlord ) * -1
        else curr_to_decfloat_amount( Prdo.zlord )
      end as abap.dec( 23, 2 ) ) as Zlord,

      @Semantics.amount.currencyCode: 'Zzwaer'
      cast( case
        when SignRule.zsegn = '-1'
          then curr_to_decfloat_amount( Prdo.zimlr ) * -1
        else curr_to_decfloat_amount( Prdo.zimlr )
      end as abap.dec( 23, 2 ) ) as Zimlr,

      @Semantics.amount.currencyCode: 'Zwaersp'
      cast( case
        when SignRule.zsegn = '-1'
          then curr_to_decfloat_amount( Prdp.ziprvsf ) * -1
        else curr_to_decfloat_amount( Prdp.ziprvsf )
      end as abap.dec( 23, 2 ) ) as Ziprvsf,

      @Semantics.amount.currencyCode: 'Zwaersp'
      cast( case
        when SignRule.zsegn = '-1'
          then curr_to_decfloat_amount( Prdp.zimansf ) * -1
        else curr_to_decfloat_amount( Prdp.zimansf )
      end as abap.dec( 23, 2 ) ) as Zimansf,

      @Semantics.amount.currencyCode: 'Zwaersp'
      cast( case
        when SignRule.zsegn = '-1'
          then curr_to_decfloat_amount( Prdp.zirecsf ) * -1
        else curr_to_decfloat_amount( Prdp.zirecsf )
      end as abap.dec( 23, 2 ) ) as Zirecsf
}
where LastAgent.zcdaz is not null
  and Prdp.zstre <> 'D'
