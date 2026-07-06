@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'RPDETTMAT Form Currency'
@Metadata.ignorePropagatedAnnotations: true
define view entity /EACM/C_RPDETTMAT_FORM_C
  as select from /EACM/I_RPDETTMAT as Detail
  association [0..*] to /EACM/C_RPDETTMAT_FORM_U as _Customer
    on  $projection.Bukrs = _Customer.Bukrs
    and $projection.Zamco = _Customer.Zamco
    and $projection.Zamcf = _Customer.Zamcf
    and $projection.Zcdaz = _Customer.Zcdaz
    and $projection.Waerk = _Customer.Waerk
{
  key Detail.Bukrs                     as Bukrs,
  key Detail.Zamco                     as Zamco,
  key Detail.Zamcf                     as Zamcf,
  key Detail.Zcdaz                     as Zcdaz,
  key Detail.Waerk                     as Waerk,
  

      cast(
        sum( cast( Detail.Zimco as abap.dec( 23, 2 ) ) )
        as abap.dec( 23, 2 ) )         as CurrencyTotalZimco,

      cast(
        sum( cast( Detail.Ziprv as abap.dec( 23, 2 ) ) )
        as abap.dec( 23, 2 ) )         as CurrencyTotalZiprv,

      _Customer
}
group by
  Detail.Bukrs,
  Detail.Zamco,
  Detail.Zamcf,
  Detail.Zcdaz,
  Detail.Waerk
