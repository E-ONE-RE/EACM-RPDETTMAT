@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'RPDETTMAT Form Customer'
@Metadata.ignorePropagatedAnnotations: true
define view entity /EACM/C_RPDETTMAT_FORM_U
  as select from /EACM/I_RPDETTMAT as Detail
  association [0..*] to /EACM/C_RPDETTMAT_FORM_I as _Item
    on  $projection.Bukrs = _Item.Bukrs
    and $projection.Zamco = _Item.Zamco
    and $projection.Zamcf = _Item.Zamcf
    and $projection.Zcdaz = _Item.Zcdaz
    and $projection.Waerk = _Item.Waerk
    and $projection.Kunrg = _Item.Kunrg
{
  key Detail.Bukrs                     as Bukrs,
  key Detail.Zamco                     as Zamco,
  key Detail.Zamcf                     as Zamcf,
  key Detail.Zcdaz                     as Zcdaz,
  key Detail.Waerk                     as Waerk,
  key Detail.Kunrg                     as Kunrg,
      Detail.CustomerName              as CustomerName,

      cast(
        sum( cast( Detail.Zimco as abap.dec( 23, 2 ) ) )
        as abap.dec( 23, 2 ) )         as CustomerTotalZimco,

      cast(
        sum( cast( Detail.Ziprv as abap.dec( 23, 2 ) ) )
        as abap.dec( 23, 2 ) )         as CustomerTotalZiprv,

      _Item
}
group by
  Detail.Bukrs,
  Detail.Zamco,
  Detail.Zamcf,
  Detail.Zcdaz,
  Detail.Waerk,
  Detail.Kunrg,
  Detail.CustomerName
