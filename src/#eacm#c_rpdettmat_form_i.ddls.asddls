@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'RPDETTMAT Form Item'
@Metadata.ignorePropagatedAnnotations: true
define view entity /EACM/C_RPDETTMAT_FORM_I
  as select from /EACM/I_RPDETTMAT as Detail
{
  key Detail.Bukrs                     as Bukrs,
  key Detail.Zamco                     as Zamco,
  key Detail.Zamcf                     as Zamcf,
  key Detail.Zcdaz                     as Zcdaz,
  key Detail.Waerk                     as Waerk,
  key Detail.Kunrg                     as Kunrg,
  key Detail.Fkdat                     as Fkdat,
  key Detail.Vbeln                     as Vbeln,
  key Detail.Posnr                     as Posnr,
  key Detail.Zidrg                     as Zidrg,
  key Detail.Zclpr                     as Zclpr,
  key Detail.Belnr                     as Belnr,
  key Detail.Zidfs                     as Zidfs,
  key Detail.Ztpcd                     as Ztpcd,

      cast(
        sum( cast( Detail.Zimco as abap.dec( 23, 2 ) ) )
        as abap.dec( 23, 2 ) )         as Zimco,

      cast(
        sum( cast( Detail.Ziprv as abap.dec( 23, 2 ) ) )
        as abap.dec( 23, 2 ) )         as Ziprv
}
group by
  Detail.Bukrs,
  Detail.Zamco,
  Detail.Zamcf,
  Detail.Zcdaz,
  Detail.Waerk,
  Detail.Kunrg,
  Detail.Fkdat,
  Detail.Vbeln,
  Detail.Posnr,
  Detail.Zidrg,
  Detail.Zclpr,
  Detail.Belnr,
  Detail.Zidfs,
  Detail.Ztpcd
