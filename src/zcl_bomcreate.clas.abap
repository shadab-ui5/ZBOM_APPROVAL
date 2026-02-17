CLASS zcl_bomcreate DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES : BEGIN OF ty_item,
              sno                    TYPE n LENGTH 10,
              BillOfMaterial         TYPE c LENGTH 8,
              item                   TYPE n LENGTH 4,
              Material               TYPE c LENGTH 40,
              bom                    TYPE c LENGTH 40,
              Plant                  TYPE n LENGTH 4,
              Usage                  TYPE c LENGTH 2,
              AlternativeBOM         TYPE c LENGTH 2,
              valid_from_date        TYPE I_BillOfMaterialItemDEX_3-ValidityStartDate,
              valid_to_date          TYPE I_BillOfMaterialItemDEX_3-ValidityStartDate,
              BillOfMaterialCategory TYPE c LENGTH 2,
              Component              TYPE c LENGTH 40,
              ComponentDescription   TYPE c LENGTH 40,
              ComponentQTY           TYPE p LENGTH 13 DECIMALS 3,
              Ict                    TYPE c LENGTH 1,
              uom                    TYPE c LENGTH 3,
              StorageLocation        TYPE c LENGTH 4,
              Baseqty                TYPE p LENGTH 13 DECIMALS 3,
              Remarks                TYPE c LENGTH 255,
              ChangeById             TYPE c LENGTH 12,
              validFromDate          TYPE I_BillOfMaterialItemDEX_3-ValidityStartDate,
              ChangeOnDate           TYPE  I_BillOfMaterialItemDEX_3-ValidityStartDate,
              requisitioners_remarks TYPE c LENGTH 255,
              approved_1_by          TYPE c LENGTH 12,
              approved_1_on          TYPE I_BillOfMaterialItemDEX_3-ValidityStartDate,
              approval_1_remarks     TYPE c LENGTH 255,
              approval_1_status      TYPE c LENGTH 1,
              final_approved_by      TYPE c LENGTH 12,
              final_approval_on      TYPE I_BillOfMaterialItemDEX_3-ValidityStartDate,
              final_approval_comment TYPE c LENGTH 255,
              final_approval_status  TYPE c LENGTH 1,
              approve                TYPE c LENGTH 1,
              reject                 TYPE c LENGTH 1,
              BaseQuantity           TYPE p LENGTH 13 DECIMALS 3,
              SerialNo               TYPE n LENGTH 10,
              SuppliedQuantity       TYPE p LENGTH 16 DECIMALS 3,

            END OF ty_item.

    CLASS-DATA : it_item TYPE TABLE OF ty_item,
                 wa_item TYPE ty_item.

    TYPES : BEGIN OF ty_hed,
              material              TYPE c LENGTH 40,
              plant                 TYPE n LENGTH 4,
              Usage                 TYPE c LENGTH 2,
              BomUsage              TYPE c LENGTH 2,
              AlternativeBOM        TYPE c LENGTH 2,
              bom                   TYPE c LENGTH 8,
              base_quantity         TYPE p LENGTH 13 DECIMALS 3,
              bom_status            TYPE n LENGTH 4,
              RequisitionerRemarks  TYPE c LENGTH 255,
              RequisitionersRemarks TYPE c LENGTH 255,
              ChangeOnDate          TYPE I_BillOfMaterialItemDEX_3-ValidityStartDate,
              Appvr1Remark          TYPE c LENGTH 255,
              Type                  TYPE c LENGTH 20,
              screen_id             TYPE c LENGTH 2,
              ChangeById            TYPE c LENGTH 12,
              BaseQuantity          TYPE p LENGTH 13 DECIMALS 3,
            END OF ty_hed.

    CLASS-DATA : wa_head TYPE ty_hed,
                 ty_str  TYPE STANDARD  TABLE OF ty_item.

    TYPES : BEGIN OF atabledata ,
              tabledata LIKE  ty_str,
            END OF atabledata .

    TYPES : BEGIN OF ty_final ,
              headerData TYPE  ty_hed,
              TableData  LIKE it_item,
            END OF ty_final .


    CLASS-DATA : it_data TYPE ty_final.


    CLASS-METHODS: update_header
      IMPORTING body        TYPE string
      RETURNING VALUE(resp) TYPE string ,

      update_item
        IMPORTING body        TYPE string
        RETURNING VALUE(resp) TYPE string .



    CLASS-DATA  : material_bapi  TYPE c LENGTH 18,
                  component_bapi TYPE c LENGTH 18,
                  AlternativeBOM TYPE c LENGTH 2.


    INTERFACES if_oo_adt_classrun.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_BOMCREATE IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.


  ENDMETHOD.


  METHOD update_header.
    xco_cp_json=>data->from_string( body )->write_to( REF #(  it_data ) ).
    material_bapi = |{ it_data-headerdata-material  ALPHA = IN }|.
    alternativebom = |{ it_data-headerdata-alternativebom ALPHA = IN }|.
    MODIFY ENTITIES OF i_billofmaterialtp_2
            ENTITY BillOfMaterial
              UPDATE
                SET FIELDS WITH VALUE
                  #( (
                       %key-billofmaterial              = it_data-headerdata-bom
                       %key-billofmaterialcategory      = 'M'
                       %key-material                    = material_bapi
                       %key-billofmaterialvariant       = alternativebom
                       %key-plant                       = it_data-headerdata-plant
                       %key-engineeringchangedocument   = ''
                       %key-billofmaterialversion       = ''
                       BOMHeaderQuantityInBaseUnit = it_data-headerdata-basequantity

                   ) )

                MAPPED DATA(ls_mapped)
                FAILED DATA(ls_failed)
                REPORTED DATA(ls_reported).

    COMMIT ENTITIES BEGIN
    RESPONSE OF i_billofmaterialtp_2
    FAILED   DATA(ls_save_failed)
    REPORTED DATA(ls_save_reported).

    IF sy-subrc <> 0.
      EXIT.
    ENDIF.

    COMMIT ENTITIES END.


    IF ls_failed IS NOT INITIAL .
      resp = ls_save_reported-billofmaterial[ 1 ]-%msg->if_message~get_text(  ).
    ELSE .
      resp = |Bom Approved 😊.|.
      DATA(update_item) = update_item( body = body ) .
    ENDIF.
  ENDMETHOD.


  METHOD update_item.

    xco_cp_json=>data->from_string( body )->write_to( REF #(  it_data ) ).


    material_bapi = |{ it_data-headerdata-material  ALPHA = IN }|.
    alternativebom = |{ it_data-headerdata-alternativebom ALPHA = IN }|.

    LOOP AT it_data-tabledata ASSIGNING FIELD-SYMBOL(<zfs>).
      component_bapi = |{ <zfs>-component ALPHA = IN }|.

      SELECT SINGLE BillOfMaterialItemNodeNumber FROM zbom_cds_approval
      WHERE BillOfMaterial = @it_data-headerdata-bom AND Material =  @material_bapi
      AND AlternativeBOM = @alternativebom  INTO @DATA(itemnode).

      DATA : data TYPE string .

      ROLLBACK WORK .
      MODIFY ENTITIES OF i_billofmaterialtp_2
                    ENTITY BillOfMaterialItem
                      UPDATE
                        SET FIELDS WITH VALUE
                          #(    (
                               %key-billofmaterial               =  it_data-headerdata-bom "'00000002'
                               %key-billofmaterialcategory       = 'M'
                               %key-material                     = material_bapi                                                             ""'000000000031000002'
                               %key-billofmaterialvariant        =  alternativebom     ""'01'
                               %key-plant                        = it_data-headerdata-plant ""'1300'
                             %key-headerchangedocument         = ''
                             %key-billofmaterialversion        = ''
                              %key-billofmaterialitemnodenumber = itemnode
                              BillOfMaterialComponent             =  <zfs>-component                              ""'000000000031000001'  ""update
                              BillOfMaterialItemNumber        = <zfs>-item        ""'0020'              ""update
                              BillOfMaterialItemQuantity      =   <zfs>-componentqty         ""'100'              ""quantity
                              BillOfMaterialItemUnit          =   <zfs>-uom                               ""'EA'           "" unit
                              ProdOrderIssueLocation          =  <zfs>-storagelocation                        ""'SF03'              ""location


                              ) )

      MAPPED DATA(ls_mapped)
      FAILED DATA(ls_failed)
      REPORTED DATA(ls_reported).

      IF sy-subrc <> 0.
        EXIT.
      ENDIF.

      COMMIT ENTITIES BEGIN
      RESPONSE OF i_billofmaterialtp_2
      FAILED   DATA(ls_save_failed)
      REPORTED DATA(ls_save_reported).
      IF sy-subrc <> 0.
        EXIT.
      ENDIF.
      COMMIT ENTITIES END.

    ENDLOOP.

  ENDMETHOD.
ENDCLASS.
