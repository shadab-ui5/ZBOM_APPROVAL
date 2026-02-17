CLASS zi_billofmaterial DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES : BEGIN OF line_item,
              sno                          TYPE n LENGTH 4,
              BillOfMaterial               TYPE c LENGTH 8,
              item                         TYPE c LENGTH 4,
              Material                     TYPE c LENGTH 40,
              Plant                        TYPE n LENGTH 4,
              bom_usage                    TYPE c LENGTH 2,
              AlternativeBOM               TYPE c LENGTH 2,
              valid_from_date              TYPE I_BillOfMaterialItemDEX_3-LastChangeDateTime,
              valid_to_date                TYPE I_BillOfMaterialItemDEX_3-LastChangeDateTime,
              item_category                TYPE c LENGTH 2,
              Component                    TYPE c LENGTH 18,
              ComponentDescription         TYPE c LENGTH 40,
              ComponentQTY                 TYPE p LENGTH 13 DECIMALS 3,
              ComponentQTY_Old             TYPE p LENGTH 13 DECIMALS 3,
              Stockqty                     TYPE p LENGTH 13 DECIMALS 3,
              Ict                          TYPE c LENGTH 1,
              uom                          TYPE c LENGTH 3,
              StorageLocation              TYPE c LENGTH 4,
              Baseqty                      TYPE p LENGTH 13 DECIMALS 3,
              remark                       TYPE c LENGTH 255,
              ChangeById                   TYPE c LENGTH 12,
              validFromDate                TYPE I_BillOfMaterialItemDEX_3-LastChangeDateTime,
              requisitioners_remarks       TYPE c LENGTH 255,
              approved_1_by                TYPE c LENGTH 12,
              approved_1_on                TYPE I_BillOfMaterialItemDEX_3-LastChangeDateTime,
              approval_1_remarks           TYPE c LENGTH 255,
              approval_1_status            TYPE c LENGTH 1,
              final_approved_by            TYPE c LENGTH 12,
              final_approval_on            TYPE I_BillOfMaterialItemDEX_3-LastChangeDateTime,
              final_approval_comment       TYPE c LENGTH 255,
              final_approval_status        TYPE c LENGTH 1,
              approve                      TYPE c LENGTH 1,
              reject                       TYPE c LENGTH 1,
              SerialNo                     TYPE n LENGTH 10,
              BomUsage                     TYPE c LENGTH 2,
              SuppliedQuantity             TYPE p LENGTH 16 DECIMALS 3,
              AddDelete                    TYPE c LENGTH 1,
              BillOfMaterialItemNodeNumber TYPE zbom_cds_approval-BillOfMaterialItemNodeNumber,

            END OF line_item.

    CLASS-DATA it_item TYPE TABLE OF line_item.
    CLASS-DATA wa_item TYPE line_item.

    TYPES : BEGIN OF ty_hed,
              material              TYPE c LENGTH 18,
              plant                 TYPE n LENGTH 4,
              BomUsage              TYPE c LENGTH 2,
              AlternativeBOM        TYPE c LENGTH 2,
              bom                   TYPE c LENGTH 8,
              BaseQuantity          TYPE p LENGTH 13 DECIMALS 3,
              BaseQuantity_old      TYPE p LENGTH 13 DECIMALS 3,
              bom_status            TYPE n LENGTH 4,
              remark                TYPE c LENGTH 255,
              ChangeOnDate          TYPE I_BillOfMaterialItemDEX_3-ValidityStartDate,
              FinalComment          TYPE c LENGTH 255,
              screen_id             TYPE c LENGTH 2,
              ChangeById            TYPE c LENGTH 12,
              Type                  TYPE c LENGTH 20,
              Appvr1Remark          TYPE c LENGTH 255,
              RequisitionersRemarks TYPE c LENGTH 255,
              AddDelete             TYPE c LENGTH 1,
              StoreRemark           TYPE c LENGTH 255,
              PurchaseRemark        TYPE c LENGTH 255,
              ItemCategory          TYPE c LENGTH 1,


*              aTableData      LIKE it_item,
            END OF ty_hed.


    DATA : ty_str TYPE STANDARD TABLE OF line_item.

    TYPES : BEGIN OF atabledata ,
              tabledata LIKE ty_str,
            END OF atabledata .


    TYPES : BEGIN OF ty_final ,
              headerData TYPE  ty_hed,
              TableData  LIKE it_item,
            END OF ty_final .

    DATA it_data TYPE ty_final.


    CLASS-DATA lv_cid     TYPE abp_behv_cid.
    CLASS-DATA i_responce TYPE TABLE OF string.

    CONSTANTS: c_access_control_origin      TYPE string VALUE 'Access-Control-Allow-Origin',
               c_access_control_credentials TYPE string VALUE 'Access-Control-Allow-Credentials',
               c_asterisk                   TYPE string VALUE '*',
               c_true                       TYPE string VALUE 'true'.


    CLASS-METHODS:call_bapi IMPORTING data          TYPE zi_billofmaterial=>ty_final
                            RETURNING VALUE(result) TYPE string.

    DATA : zcs02_1_table TYPE   zcs02_1_table.

    INTERFACES if_http_service_extension.
*    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZI_BILLOFMATERIAL IMPLEMENTATION.


  METHOD call_bapi.

    DATA(material_bapi) = |{ data-headerdata-material  ALPHA = IN }|.
    DATA(alternativebom) = |{ data-headerdata-alternativebom ALPHA = IN }|.

    DATA(newitem)    = data-tabledata.
    DELETE newitem WHERE AddDelete <> 'A'.

    DATA(updateitem) = data-tabledata.
    DELETE updateitem WHERE AddDelete = 'A'.

    MODIFY ENTITIES OF i_billofmaterialtp_2
            ENTITY BillOfMaterial
              UPDATE
                SET FIELDS WITH VALUE
                  #( (
                       %key-billofmaterial              = data-headerdata-bom
                       %key-billofmaterialcategory      = 'M'
                       %key-material                    = material_bapi
                       %key-billofmaterialvariant       = alternativebom
                       %key-plant                       = data-headerdata-plant
                       %key-engineeringchangedocument   = ''
                       %key-billofmaterialversion       = ''
                       BOMHeaderQuantityInBaseUnit      = data-headerdata-basequantity
                   ) )

                   "====================
                   "==== New Item ======
                   "====================

                 CREATE BY \_billofmaterialitem
                  AUTO FILL CID
                  SET FIELDS WITH VALUE
                  #( (  Billofmaterial            = data-headerdata-bom
                        BillOfMaterialCategory    = 'M'
                        BillOfMaterialVariant     = alternativebom
                        BillOfMaterialVersion     = ''
                        EngineeringChangeDocument = ''
                        Material                  = material_bapi
                        Plant                     = data-headerdata-plant

                  %target = VALUE #( FOR any IN newitem INDEX INTO i (
                      billofmaterialitemcategory = any-ict
                      billofmaterialitemquantity = any-componentqty
                      billofmaterialitemunit     = any-uom
                      billofmaterialcomponent    = any-component
                      ProdOrderIssueLocation     = any-storagelocation ) ) ) )

                   "====================
                   "==== Update Item ===
                   "====================

                ENTITY BillOfMaterialItem
                UPDATE SET FIELDS WITH VALUE
                              #( FOR any IN updateitem INDEX INTO i (
                                 %key-billofmaterial               =  data-headerdata-bom
                                 %key-billofmaterialcategory       = 'M'
                                 %key-material                     = material_bapi                                                             ""'000000000031000002'
                                 %key-billofmaterialvariant        = alternativebom
                                 %key-plant                        = data-headerdata-plant
                                 %key-headerchangedocument         = ''
                                 %key-billofmaterialversion        = ''
                                 %key-billofmaterialitemnodenumber = any-BillOfMaterialItemNodeNumber
                                 BillOfMaterialComponent           = any-component
                                 BillOfMaterialItemNumber          = any-item
                                 BillOfMaterialItemQuantity        = any-componentqty
                                 BillOfMaterialItemUnit            = COND #( WHEN any-uom = 'M' THEN any-uom ELSE any-uom )
                                 ProdOrderIssueLocation            = any-storagelocation
                                 IsDeleted                         = COND #( WHEN any-adddelete = 'D' THEN 'X' ELSE '' )
                                ) )

                MAPPED DATA(ls_mapped)
                FAILED DATA(ls_failed)
                REPORTED DATA(ls_reported).

    IF ls_failed IS NOT INITIAL .

      LOOP AT ls_reported-billofmaterial INTO DATA(wa_reportedbillofmaterial).
        result = result && wa_reportedbillofmaterial-%msg->if_message~get_longtext(  ).
      ENDLOOP.
      LOOP AT ls_reported-billofmaterialitem INTO DATA(wa_reportedbillofmaterialitem).
        result = result && wa_reportedbillofmaterialitem-%msg->if_message~get_longtext(  ).
      ENDLOOP.
      result = 'ERROR:-' && result.

    ELSE.

      COMMIT ENTITIES BEGIN
      RESPONSE OF i_billofmaterialtp_2
      FAILED   DATA(ls_save_failed)
      REPORTED DATA(ls_save_reported).

      COMMIT ENTITIES END.
      IF ls_save_failed IS NOT INITIAL.
        LOOP AT ls_save_reported-billofmaterial INTO DATA(wa_save_reportedbillofmaterial).
          result = result && wa_save_reportedbillofmaterial-%msg->if_message~get_longtext(  ).
        ENDLOOP.
        LOOP AT ls_save_reported-billofmaterialitem INTO DATA(ls_savebillofmaterialitem).
          result = result && ls_savebillofmaterialitem-%msg->if_message~get_longtext(  ).
        ENDLOOP.
        result = 'ERROR:-' && result.
      ELSE.
        result = |Bom request is approved|.
      ENDIF.

    ENDIF.


  ENDMETHOD.


  METHOD if_http_service_extension~handle_request.

    response->set_header_field( i_name  = c_access_control_origin
                                i_value = c_asterisk ).
    response->set_header_field( i_name  = c_access_control_credentials
                                i_value = c_true ).
    DATA(body) = request->get_text( ).
    xco_cp_json=>data->from_string( body )->write_to( REF #(  it_data ) ).


*    DATA(resp) = zcl_bomcreate=>update_header( body = body ) .




    LOOP AT it_data-tabledata ASSIGNING FIELD-SYMBOL(<fsnew>).

      it_data-headerdata-material       = |{ it_data-headerdata-material ALPHA = IN }|.
      it_data-headerdata-alternativebom = |{ it_data-headerdata-alternativebom ALPHA = IN }|.
      <fsnew>-material                  = |{ <fsnew>-material ALPHA = IN }|.
      <fsnew>-AlternativeBOM            = it_data-headerdata-alternativebom.
      <fsnew>-component                 = |{ <fsnew>-component ALPHA = IN }|.
      <fsnew>-item                      = |{ <fsnew>-item ALPHA = IN }|.

      IF it_data-headerdata-screen_id <> ' '.
        <fsnew>-serialno = |{ <fsnew>-serialno ALPHA = IN }|.
        SELECT SINGLE FROM zcs02_1_table
        FIELDS adddelete,
               basequantity_old
        WHERE sno  = @<fsnew>-serialno
          AND item = @<fsnew>-item
        INTO ( @<fsnew>-adddelete,@it_data-headerdata-basequantity_old ).
      ENDIF.

      IF <fsnew>-adddelete <> 'A'.
        SELECT SINGLE BillOfMaterialItemNodeNumber FROM zbom_cds_approval
        WHERE BillOfMaterial = @it_data-headerdata-bom
          AND Material       = @it_data-headerdata-material
          AND AlternativeBOM = @<fsnew>-alternativebom
          AND item           = @<fsnew>-item
        INTO @<fsnew>-BillOfMaterialItemNodeNumber.
      ENDIF.


    ENDLOOP.


    LOOP AT it_data-tabledata ASSIGNING FIELD-SYMBOL(<zfs>).

      """"""""""""""""""""""""""""""""for save data """"""""""""'''

      zcs02_1_table-sno                     = <zfs>-serialno .
      zcs02_1_table-item_category           = it_data-headerdata-itemcategory.
      zcs02_1_table-bomno                   = it_data-headerdata-bom.
      zcs02_1_table-item                    = <zfs>-item.
      zcs02_1_table-material                = it_data-headerdata-material    .
      zcs02_1_table-plant                   = it_data-headerdata-plant.
      zcs02_1_table-alternative_bom         = it_data-headerdata-AlternativeBOM.
      zcs02_1_table-base_quantity           = it_data-headerdata-basequantity.
      zcs02_1_table-basequantity_old        = it_data-headerdata-basequantity_old.
      zcs02_1_table-component               = <zfs>-component.
      zcs02_1_table-component_desc          = <zfs>-ComponentDescription.
      zcs02_1_table-quantity                = <zfs>-componentqty.
      zcs02_1_table-oldquantity             = <zfs>-componentqty_old.
      zcs02_1_table-stockqty                = <zfs>-stockqty.
      zcs02_1_table-bom_usage               = <zfs>-bomusage.
      zcs02_1_table-ict                     = <zfs>-ict.
      zcs02_1_table-storage_location        = <zfs>-storagelocation.
      zcs02_1_table-uom                     = <zfs>-uom.
      zcs02_1_table-approval_1_status       = it_data-headerdata-Type.
      zcs02_1_table-approved_1_by           = it_data-headerdata-changebyid.
      zcs02_1_table-change_by_id            = it_data-headerdata-changebyid.
      zcs02_1_table-change_on_date          = it_data-headerdata-changeondate.
      zcs02_1_table-approved_1_on           = it_data-headerdata-changeondate.
      zcs02_1_table-approval_1_remarks      = it_data-headerdata-appvr1remark.
      zcs02_1_table-requisitioners_remarks  = it_data-headerdata-RequisitionersRemarks.
      zcs02_1_table-final_approval_on       = it_data-headerdata-changeondate.
      zcs02_1_table-final_approved_by       = it_data-headerdata-changebyid.
      zcs02_1_table-final_approval_status   = it_data-headerdata-type.
      zcs02_1_table-final_approval_comment  = it_data-headerdata-finalcomment.
      zcs02_1_table-storeremark             = it_data-headerdata-storeremark.
      zcs02_1_table-storechange_by_id       = it_data-headerdata-changebyid.
      zcs02_1_table-storechange_on_date     = it_data-headerdata-changeondate.
      zcs02_1_table-purchaseremark          = it_data-headerdata-purchaseremark.
      zcs02_1_table-purchasechange_by_id    = it_data-headerdata-changebyid.
      zcs02_1_table-purchasechange_on_date  = it_data-headerdata-changeondate.
      zcs02_1_table-adddelete               = <zfs>-adddelete.

      MODIFY zcs02_1_table FROM @zcs02_1_table.
    ENDLOOP.

    " Call Bapi
    IF it_data-headerdata-type = 'Approve'.
      DATA(resp) = call_bapi( it_data ) ."body = body ) .
    ENDIF.

    "=============  Send Mail  ==================.
    DATA:it_mail TYPE zcl_http_bom=>ty_final.
    MOVE-CORRESPONDING it_data-headerdata TO it_mail-headerdata.
    it_mail-headerdata-screen_id = 'S3'.
    MOVE-CORRESPONDING it_data-tabledata  TO it_mail-tabledata.
    zcl_http_bom=>send_mail( it_mail ).
    "=============  Send Mail  ==================.

    response->set_text( |{ resp }| ).
  ENDMETHOD.
ENDCLASS.
