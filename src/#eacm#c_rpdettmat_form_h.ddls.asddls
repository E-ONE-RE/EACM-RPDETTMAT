@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'RPDETTMAT Form Header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.supportedCapabilities: [ #OUTPUT_FORM_DATA_PROVIDER ]
define root view entity /EACM/C_RPDETTMAT_FORM_H
  as select from /EACM/I_RPDETTMAT as Detail
  association [0..*] to /EACM/C_RPDETTMAT_FORM_A as _Agent
    on  $projection.Bukrs = _Agent.Bukrs
    and $projection.Zamco = _Agent.Zamco
    and $projection.Zamcf = _Agent.Zamcf
  association [0..*] to /EACM/C_RPDETTMAT_FORM_G as _GeneralTotalsByClass
    on  $projection.Bukrs = _GeneralTotalsByClass.Bukrs
    and $projection.Zamco = _GeneralTotalsByClass.Zamco
    and $projection.Zamcf = _GeneralTotalsByClass.Zamcf
{
  key Detail.Bukrs               as Bukrs,
  key Detail.Zamco               as Zamco,
  key Detail.Zamcf               as Zamcf,
      cast(
        sum( cast( Detail.Zimco as abap.dec( 23, 2 ) ) )
        as abap.dec( 23, 2 ) )   as TotalZimco,
      cast(
        sum( cast( Detail.Ziprv as abap.dec( 23, 2 ) ) )
        as abap.dec( 23, 2 ) )   as TotalZiprv,
      _GeneralTotalsByClass,
      _Agent
}
group by
  Detail.Bukrs,
  Detail.Zamco,
  Detail.Zamcf
