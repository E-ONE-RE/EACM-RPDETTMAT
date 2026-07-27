@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Report - Get sign from SD document type'
@Metadata.ignorePropagatedAnnotations: true

define view entity /EACM/I_SDTYPESIGN
  as select from /EACM/I_GETALLSDTYPES as SdType
      left outer join /eacm/zpr48 as Sign
       on Sign.vbtyp = SdType.vbtyp
{
  key SdType.vbtyp as vbtyp,
      cast( case
        when Sign.zsegn is null 
          then 1
        when Sign.zsegn = '1' 
          then 1
        when Sign.zsegn = '-1' 
          then -1
        else 1
      end as abap.int4 ) as segno
}
