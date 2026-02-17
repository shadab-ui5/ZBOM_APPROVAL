@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'STOCK SUM'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_STOCKQUANTITY_TOTAL 
as select from ZI_STOCKQUANTITYCURRENTVALUE_2
{
key Product,
key Plant,
//key StorageLocation,
//key Supplier,
//key SDDocument,
//key SDDocumentItem,
//key WBSElementInternalID,
//key Customer,
//key SpecialStockIdfgStockOwner,
//key InventorySpecialStockType,
key MaterialBaseUnit,
//key Currency,
@Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
sum(MatlWrhsStkQtyInMatlBaseUnit ) as Stockqty    
}

group by
Product,
MaterialBaseUnit,
Plant
