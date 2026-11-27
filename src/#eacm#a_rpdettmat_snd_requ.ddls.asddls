@EndUserText.label: 'RPDETTMAT Send Mail Result'
define abstract entity /EACM/A_RPDETTMAT_SND_REQU
{
    MailTitle               : abap.string;
    MailBody                : abap.string;
    DetailPrint             : abap_boolean;
    IncludeBlocked          : abap_boolean;
    IncludeAntMinReceived   : abap_boolean;
    FiltersJson             : abap.string;    
}
