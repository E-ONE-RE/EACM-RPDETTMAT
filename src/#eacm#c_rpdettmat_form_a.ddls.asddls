@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'RPDETTMAT Form Agent'
@Metadata.ignorePropagatedAnnotations: true
define view entity /EACM/C_RPDETTMAT_FORM_A
  as select from /EACM/I_RPDETTMAT as Detail
  association [0..*] to /EACM/C_RPDETTMAT_FORM_C as _Currency
    on  $projection.Bukrs = _Currency.Bukrs
    and $projection.Zamco = _Currency.Zamco
    and $projection.Zamcf = _Currency.Zamcf
    and $projection.Zcdaz = _Currency.Zcdaz
  association [0..*] to /EACM/C_RPDETTMAT_FORM_T as _AgentTotalsByClass
    on  $projection.Bukrs = _AgentTotalsByClass.Bukrs
    and $projection.Zamco = _AgentTotalsByClass.Zamco
    and $projection.Zamcf = _AgentTotalsByClass.Zamcf
    and $projection.Zcdaz = _AgentTotalsByClass.Zcdaz
{
  key Detail.Bukrs                     as Bukrs,
  key Detail.Zamco                     as Zamco,
  key Detail.Zamcf                     as Zamcf,
  key Detail.Zcdaz                     as Zcdaz,
      Detail.Namea                     as Namea,
      cast( 'Active' as abap.char( 20 ) ) as AgentState,

      cast(
        sum( cast( Detail.Zimco as abap.dec( 23, 2 ) ) )
        as abap.dec( 23, 2 ) )         as AgentTotalZimco,

      cast(
        sum( cast( Detail.Ziprv as abap.dec( 23, 2 ) ) )
        as abap.dec( 23, 2 ) )         as AgentTotalZiprv,

      _AgentTotalsByClass,
      _Currency
}
group by
  Detail.Bukrs,
  Detail.Zamco,
  Detail.Zamcf,
  Detail.Zcdaz,
  Detail.Namea
