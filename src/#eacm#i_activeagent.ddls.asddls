@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Report - Get last active agent'
@Metadata.ignorePropagatedAnnotations: true
define view entity /EACM/I_ACTIVEAGENT 
  as select from /eacm/zpraa
{
    key  zcdaz,
    max( erdat ) as erdat
}
where zstre <> 'A'
  and zstre <> 'S'
  and erdat <= $session.system_date
group by zcdaz
