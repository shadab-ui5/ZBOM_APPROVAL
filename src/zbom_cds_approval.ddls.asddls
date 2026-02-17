@AbapCatalog.sqlViewName: 'YBOM_APP'
@EndUserText.label: 'BOM REPORT'


define view ZBOM_CDS_APPROVAL
  as select from    I_MaterialBOMLink           as a
    left outer join I_BillOfMaterialItemDEX_3   as b        on(
             b.BillOfMaterial             = a.BillOfMaterial
             and b.BillOfMaterialVariant  = a.BillOfMaterialVariant
             and b.BillOfMaterialCategory = 'M'
           ) 

    left outer join I_ProductDescription        as c        on(
             c.Product      = b.BillOfMaterialComponent
             and c.Language = 'E'
           )

    left outer join I_Product                   as D        on(
             D.Product = b.BillOfMaterialComponent
           )


    left outer join I_BillOfMaterialHeaderDEX_2 as f        on(
             f.BillOfMaterial             = a.BillOfMaterial
             and f.BillOfMaterialVariant  = a.BillOfMaterialVariant
             and f.BillOfMaterialCategory = a.BillOfMaterialCategory
             //       and f.BOMHeaderInternalChangeCount = b.BillOfMaterialItemNodeNumber
           )

    left outer join ZI_STOCKQUANTITY_TOTAL      as stockqty on(
      stockqty.Product   = b.BillOfMaterialComponent
      and stockqty.Plant = a.Plant
    )


{
  key a.BillOfMaterialCategory,
  key a.Material,
  key cast( a.BillOfMaterial as abap.char(8) ) as BillOfMaterial,
  key b.BillOfMaterialVariant                  as AlternativeBOM,
  key b.BillOfMaterialItemNodeNumber,
      b.BOMInstceInternalChangeNumber,
      b.BillOfMaterialComponent                as Component,
      b.BillOfMaterialItemUnit,
      @Semantics.quantity.unitOfMeasure: 'BillOfMaterialItemUnit'
      b.BillOfMaterialItemQuantity             as ComponentQTY,
      b.BillOfMaterialItemUnit                 as UOM,
      b.BillOfMaterialItemNumber               as item,
      a.Plant,
      c.ProductDescription                     as ComponentDescription,
      D.ProductGroup,
      D.ProductType,
      b.ProdOrderIssueLocation                 as StorageLocation,
      b.BillOfMaterialItemCategory             as Ict,
      f.BOMHeaderBaseUnit,
      f.BOMHeaderQuantityInBaseUnit            as Baseqty,
      f.BillOfMaterialStatus                   as Bomstatus,
      stockqty.MaterialBaseUnit,
      stockqty.Stockqty





}
