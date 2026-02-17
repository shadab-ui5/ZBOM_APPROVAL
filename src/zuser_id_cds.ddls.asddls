@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS FOR USER ID'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZUSER_ID_CDS as select from zuser_id
{
    key user_id as UserId,
    key plant as Plant,
    key tcode as Tcode,
    key server as Server,
    indicatorfor as Indicatorfor
}
