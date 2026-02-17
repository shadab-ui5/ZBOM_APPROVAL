@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection  CDS'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZUSER_ID_CDS_proj 
provider contract transactional_query as projection on ZUSER_ID_CDS
{

key UserId,
key Plant,
key Tcode,
key Server,
    Indicatorfor
    
}
