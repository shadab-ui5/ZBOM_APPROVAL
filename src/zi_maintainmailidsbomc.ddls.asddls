@EndUserText.label: 'Maintain Mail IDs(Bom Change Request)'
@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
//@Search.searchable: true
define view entity ZI_MaintainMailIdsBomC
  as select from zpp_cs02_mail_id
  association to parent ZI_MaintainMailIdsBomC_S as _MaintainMailIdsBAll on $projection.SingletonID = _MaintainMailIdsBAll.SingletonID
{
  key tcode   as Tcode,
  key plant   as Plant,
  key user_id as UserId,
//  @Search.defaultSearchElement: true
  key server  as Server,
      mailid  as Mailid,
      cc,
      @Consumption.hidden: true
      1       as SingletonID,
      _MaintainMailIdsBAll

}
