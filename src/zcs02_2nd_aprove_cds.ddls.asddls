@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS FOR 1ST SCREEN'
@Metadata.ignorePropagatedAnnotations: true
define root view entity zcs02_2ND_APROVE_CDS
  as select from    zcs02_1_table        as a

    left outer join I_ProductDescription as b on(
      b.Product      = lpad(
        a.material, 18, '0'
      )
      and b.Language = 'E'
    )
{
  key  a.sno                     as Sno,
  key  a.bomno                   as Bomno,
  key  a.item                    as Item,
  key  ltrim( a.material,'0' )   as Material,
  key  a.plant                   as Plant,
  key  a.bom_usage               as BomUsage,
  key  a.alternative_bom         as AlternativeBom,
       a.valid_from_date         as ValidFromDate,
       a.valid_to_date           as ValidToDate,
       a.item_category           as ItemCategory,
       ltrim(  a.component,'0' ) as Component,
       a.component_desc          as ComponentDesc,
       @Semantics.quantity.unitOfMeasure : 'UoM'
       a.quantity                as Quantity,
       @Semantics.quantity.unitOfMeasure : 'UoM'
       a.oldquantity             as Qldquantity,
       @Semantics.quantity.unitOfMeasure : 'UoM'
       a.stockqty                as Stockqty,
       a.ict                     as Ict,
       a.uom                     as Uom,
       a.storage_location        as StorageLocation,
       @Semantics.quantity.unitOfMeasure : 'UoM'
       a.base_quantity           as BaseQuantity,
       @Semantics.quantity.unitOfMeasure : 'UoM'
       a.basequantity_old        as BaseQuantity_old,
       a.remark                  as Remark,
       a.change_by_id            as ChangeById,
       a.change_on_date          as ChangeOnDate,
       a.storeremark             as StoreRemark,
       a.storechange_by_id       as Storechangebyid,
       a.storechange_on_date     as Storechangeondate,
       a.purchaseremark          as PurchaseRemark,
       a.purchasechange_by_id    as Purchasechangebyid,
       a.purchasechange_on_date  as Purchasechangeondate,
       a.requisitioners_remarks  as RequisitionersRemarks,
       a.approved_1_by           as Approved1By,
       a.approved_1_on           as Approved1On,
       a.approval_1_remarks      as Approval1Remarks,
       a.approval_1_status       as Approval1Status,
       a.final_approved_by       as FinalApprovedBy,
       a.final_approval_on       as FinalApprovalOn,
       a.final_approval_comment  as FinalApprovalComment,
       a.final_approval_status   as FinalApprovalStatus,
       a.approve                 as Approve,
       a.reject                  as Reject,
       a.adddelete               as adddelete,
       b.ProductDescription      as Materialdesc

}

where
  (
        a.approval_1_status     =  'A'
    and a.final_approval_status <> 'A'
  )
