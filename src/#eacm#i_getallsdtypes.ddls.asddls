@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Report - Get all SD document types'
@Metadata.ignorePropagatedAnnotations: true
define view entity /EACM/I_GETALLSDTYPES
  as select from /eacm/prdo
{
    key vbtyp
}
group by vbtyp
