@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'RPDETTMAT Form Agent Total By Class'
@Metadata.ignorePropagatedAnnotations: true
define view entity /EACM/C_RPDETTMAT_FORM_T
  as select from /EACM/I_RPDETTMAT as Detail
{
  key Detail.Bukrs                     as Bukrs,
  key Detail.Zamco                     as Zamco,
  key Detail.Zamcf                     as Zamcf,
  key Detail.Zcdaz                     as Zcdaz,
  key Detail.Waerk                     as CurrencyCode,
  key Detail.Zclpr                     as Classification,

      cast(
        sum( cast( Detail.Zimco as abap.dec( 23, 2 ) ) )
//        as abap.dec( 23, 2 ) )         as TotalMaturato
        as abap.dec( 23, 2 ) )         as TotalProvvigione,

      cast(
        sum( cast( Detail.Ziprv as abap.dec( 23, 2 ) ) )
//        as abap.dec( 23, 2 ) )         as TotalProvvigione
        as abap.dec( 23, 2 ) )         as TotalMaturato
}
group by  
  Detail.Bukrs,
  Detail.Zamco,
  Detail.Zamcf,
  Detail.Zcdaz,
  Detail.Waerk,
  Detail.Zclpr
