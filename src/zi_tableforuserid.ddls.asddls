@EndUserText.label: 'Approval User ID(Bom Change Req.)'
@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
//@Search.searchable: true
define view entity ZI_TableForUserId
  as select from zuser_id
  association to parent ZI_TableForUserId_S as _TableForUserIdAll on $projection.SingletonID = _TableForUserIdAll.SingletonID
{
  key user_id      as UserId,
  key plant        as Plant,
  key tcode        as Tcode,
//      @Search.defaultSearchElement: true
  key server       as Server,
      indicatorfor as Indicatorfor,
      @Consumption.hidden: true
      1            as SingletonID,
      _TableForUserIdAll

}
