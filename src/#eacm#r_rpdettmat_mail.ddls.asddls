@EndUserText.label: 'RPDETTMAT PDF mail sender'
@ObjectModel.query.implementedBy: 'ABAP:/EACM/CL_RPDETTMAT_MAIL_QRY'
define root custom entity /EACM/R_RPDETTMAT_MAIL
{
  key DetailPrint           : abap_boolean;
  key IncludeBlocked        : abap_boolean;
  key IncludeAntMinReceived : abap_boolean;
  key AgentCode             : /eacm/zcdaz;

  AgentName                 : /eacm/zname1_gp;
  StatusCode                : abap.char(1);
  LogMessage                : abap.string;
  ProcessedObj              : abap.int4;
  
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

}
