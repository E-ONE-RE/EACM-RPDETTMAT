@EndUserText.label: 'RPDETTMAT PDF download'
@ObjectModel.query.implementedBy: 'ABAP:/EACM/CL_RPDETTMAT_PDF_QRY'
define root custom entity /EACM/R_RPDETTMAT_PDF
{
  key CompanyCodeFrom       : bukrs;
  key CompanyCodeTo         : bukrs;
  key CompetenceMonthFrom   : /eacm/zamco;
  key CompetenceMonthTo     : /eacm/zamco;
  key FacsimileMonthFrom    : /eacm/zamcf;
  key FacsimileMonthTo      : /eacm/zamcf;
  key FacsimileNumberFrom   : /eacm/zidfs;
  key FacsimileNumberTo     : /eacm/zidfs;
  key SalesOrgFrom          : vkorg;
  key SalesOrgTo            : vkorg;
  key CommissionClassFrom   : /eacm/zclpr;
  key CommissionClassTo     : /eacm/zclpr;
  key AgentTypeFrom         : /eacm/ztpag;
  key AgentTypeTo           : /eacm/ztpag;
  key AgentFrom             : /eacm/zcdaz;
  key AgentTo               : /eacm/zcdaz;
  key SalesDocumentFrom     : vbeln;
  key SalesDocumentTo       : vbeln;
  key DetailPrint           : abap_boolean;
  key IncludeBlocked        : abap_boolean;
  key IncludeAntMinReceived : abap_boolean;

  @UI.hidden: true
  Bukrs                     : bukrs;

  @UI.hidden: true
  Zamco                     : /eacm/zamco;

  @UI.hidden: true
  Zamcf                     : /eacm/zamcf;

  @UI.hidden: true
  Zidfs                     : /eacm/zidfs;

  @UI.hidden: true
  Vkorg                     : vkorg;

  @UI.hidden: true
  Zclpr                     : /eacm/zclpr;

  @UI.hidden: true
  ZtpagDoc                  : /eacm/ztpag;

  @UI.hidden: true
  Zcdaz                     : /eacm/zcdaz;

  @UI.hidden: true
  Vbeln                     : vbeln;

  PrintScope                : abap.char(10);
  ProcessedRows             : abap.int4;

  @UI.hidden: true
  Attachment                : abap.rawstring(0);

  FileName                  : abap.char(255);

  @UI.hidden: true
  MimeType                  : abap.char(128);
}
