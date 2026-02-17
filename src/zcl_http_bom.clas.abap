CLASS zcl_http_bom DEFINITION
  PUBLIC
  CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES : BEGIN OF ty_item,
*              sno                          TYPE n LENGTH 10,
              billofmaterial               TYPE c LENGTH 8,
              item                         TYPE n LENGTH 4,
              material                     TYPE c LENGTH 18,
              bom                          TYPE c LENGTH 8,
              plant                        TYPE n LENGTH 4,
              usage                        TYPE c LENGTH 2,
              alternativebom               TYPE c LENGTH 2,
              valid_from_date              TYPE i_billofmaterialitemdex_3-validitystartdate,
              valid_to_date                TYPE i_billofmaterialitemdex_3-validitystartdate,
              billofmaterialcategory       TYPE c LENGTH 2,
              component                    TYPE c LENGTH 18,
              componentdescription         TYPE c LENGTH 40,
              componentqty                 TYPE p LENGTH 13 DECIMALS 3,
              componentqty1                TYPE p LENGTH 13 DECIMALS 3,
              stockqty                     TYPE p LENGTH 13 DECIMALS 3,
              componentqty_old             TYPE p LENGTH 13 DECIMALS 3,
              ict                          TYPE c LENGTH 1,
              uom                          TYPE c LENGTH 3,
              storagelocation              TYPE c LENGTH 4,
              baseqty                      TYPE p LENGTH 13 DECIMALS 3,
              remarks                      TYPE c LENGTH 255,
              changebyid                   TYPE c LENGTH 12,
              validfromdate                TYPE i_billofmaterialitemdex_3-validitystartdate,
              changeondate                 TYPE i_billofmaterialitemdex_3-validitystartdate,
              requisitioners_remarks       TYPE c LENGTH 255,
              approved_1_by                TYPE c LENGTH 12,
              approved_1_on                TYPE i_billofmaterialitemdex_3-validitystartdate,
              approval_1_remarks           TYPE c LENGTH 255,
              approval_1_status            TYPE c LENGTH 1,
              final_approved_by            TYPE c LENGTH 12,
              final_approval_on            TYPE i_billofmaterialitemdex_3-validitystartdate,
              final_approval_comment       TYPE c LENGTH 255,
              final_approval_status        TYPE c LENGTH 1,
              approve                      TYPE c LENGTH 1,
              adddelete                    TYPE c LENGTH 1,
              reject                       TYPE c LENGTH 1,
              basequantity                 TYPE p LENGTH 13 DECIMALS 3,
              serialno                     TYPE n LENGTH 10,
              suppliedquantity             TYPE p LENGTH 16 DECIMALS 3,
*              deletion                     TYPE c LENGTH 1,
              billofmaterialitemnodenumber TYPE zbom_cds_approval-billofmaterialitemnodenumber,
            END OF ty_item.

    CLASS-DATA it_item TYPE TABLE OF ty_item.
    CLASS-DATA wa_item TYPE ty_item.

    TYPES : BEGIN OF ty_hed,
              material              TYPE c LENGTH 18,
              plant                 TYPE n LENGTH 4,
              bomusage              TYPE c LENGTH 2,
              usage                 TYPE c LENGTH 2,
              alternativebom        TYPE c LENGTH 2,
              bom                   TYPE c LENGTH 8,
              bom_status            TYPE n LENGTH 4,
              requisitionerremarks  TYPE c LENGTH 255,
              requisitionersremarks TYPE c LENGTH 255,
              changeondate          TYPE i_billofmaterialitemdex_3-validitystartdate,
              appvr1remark          TYPE c LENGTH 255,
              type                  TYPE c LENGTH 20,
              screen_id             TYPE c LENGTH 2,
              changebyid            TYPE c LENGTH 12,
              adddelete             TYPE c LENGTH 1,
              basequantity          TYPE p LENGTH 13 DECIMALS 3,
              basequantity_old      TYPE p LENGTH 13 DECIMALS 3,
              finalcomment          TYPE c LENGTH 255,
              storeremark           TYPE c LENGTH 255,
              purchaseremark        TYPE c LENGTH 255,
              itemcategory          TYPE c LENGTH 1,
              currentuserid         TYPE c LENGTH 12,
            END OF ty_hed.

    DATA : wa_head TYPE ty_hed.

    DATA : ty_str TYPE STANDARD  TABLE OF ty_item.

    TYPES : BEGIN OF atabledata ,
              tabledata LIKE  ty_str,
            END OF atabledata .

    TYPES : BEGIN OF ty_final ,
              headerdata TYPE  ty_hed,
              tabledata  LIKE it_item,
            END OF ty_final .

    DATA it_data TYPE ty_final.

    CLASS-DATA i_responce TYPE TABLE OF string.

    DATA ye TYPE c LENGTH 10.
    DATA :lv_nr         TYPE c LENGTH 10,
          lv_nr1        TYPE c LENGTH 10,
          nr_number     TYPE cl_numberrange_runtime=>nr_number,
          lv_error_text TYPE string.
    DATA zcs02_1_table TYPE   zcs02_1_table.
    CLASS-METHODS:
      send_mail IMPORTING data LIKE it_data.

    INTERFACES if_http_service_extension.

  PROTECTED SECTION.

  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_HTTP_BOM IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.
    DATA(req) = request->get_form_fields( ).
    response->set_header_field( i_name  = 'Access-Control-Allow-Origin'
                                    i_value = '*' ).
    response->set_header_field( i_name  = 'Access-Control-Allow-Credentials'
                                    i_value = 'true' ).

    DATA(body) = request->get_text( ).
    xco_cp_json=>data->from_string( body )->write_to( REF #(  it_data ) ).

    ye = sy-datum+2(2).

    IF it_data-headerdata-screen_id = ' ' .

      TRY.
          cl_numberrange_runtime=>number_get(
              EXPORTING nr_range_nr = '01'
                        object      = 'ZBOMNO'
                        quantity    = 1
              IMPORTING number      = nr_number ).
        CATCH cx_nr_object_not_found INTO DATA(lv_obj_error).
          lv_error_text = lv_obj_error->get_text( ).
          RETURN.
        CATCH cx_number_ranges INTO DATA(lv_nr_error).
          lv_error_text = lv_nr_error->get_text( ).
          RETURN.
      ENDTRY.

      lv_nr = nr_number+13(7).
      lv_nr1 = | { ye }{ lv_nr }|.
      response->set_text( |{ lv_nr1 }| ).

    ENDIF.

    LOOP AT it_data-tabledata ASSIGNING FIELD-SYMBOL(<fsnew>).
      IF lv_nr1 IS NOT INITIAL AND <fsnew>-serialno IS INITIAL.
        <fsnew>-serialno = lv_nr1.
      ENDIF.

      it_data-headerdata-material       = |{ it_data-headerdata-material ALPHA = IN }|.
      it_data-headerdata-alternativebom = |{ it_data-headerdata-alternativebom ALPHA = IN }|.
      <fsnew>-material                  = |{ <fsnew>-material ALPHA = IN }|.
      <fsnew>-alternativebom            = |{ <fsnew>-alternativebom ALPHA = IN }|.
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
        SELECT SINGLE billofmaterialitemnodenumber FROM zbom_cds_approval
        WHERE billofmaterial = @it_data-headerdata-bom
          AND material       = @it_data-headerdata-material
          AND alternativebom = @<fsnew>-alternativebom
          AND item           = @<fsnew>-item
        INTO @<fsnew>-billofmaterialitemnodenumber.
      ENDIF.

    ENDLOOP.

    IF it_data-headerdata-screen_id = ' '  ."AND it_data-headerdata-screen_id <> 'S3' ).
      LOOP AT it_data-tabledata ASSIGNING FIELD-SYMBOL(<zfs>).

        zcs02_1_table-bom_usage = it_data-headerdata-usage.
        zcs02_1_table-requisitioners_remarks  = it_data-headerdata-requisitionerremarks.
        zcs02_1_table-sno                     = lv_nr1 .
        zcs02_1_table-bomno                   = <zfs>-bom.
        zcs02_1_table-item                    = <zfs>-item.
        zcs02_1_table-material                = <zfs>-material.
        zcs02_1_table-plant                   = <zfs>-plant.
        zcs02_1_table-alternative_bom         = <zfs>-alternativebom.
        zcs02_1_table-item_category           = <zfs>-billofmaterialcategory.
        zcs02_1_table-component               = <zfs>-component.
        zcs02_1_table-component_desc          = <zfs>-componentdescription.
        zcs02_1_table-quantity                = <zfs>-componentqty.
        zcs02_1_table-oldquantity             = <zfs>-componentqty1.
        zcs02_1_table-stockqty                = <zfs>-stockqty.
        zcs02_1_table-uom                     = <zfs>-uom.
        zcs02_1_table-storage_location        = <zfs>-storagelocation.
        zcs02_1_table-base_quantity           = it_data-headerdata-basequantity.
        zcs02_1_table-basequantity_old        = it_data-headerdata-basequantity_old.
        zcs02_1_table-ict                     = <zfs>-ict.
        zcs02_1_table-remark                  = <zfs>-remarks.
        zcs02_1_table-change_by_id            = <zfs>-changebyid.
        zcs02_1_table-change_on_date          = <zfs>-changeondate.
        zcs02_1_table-approved_1_on           = <zfs>-approved_1_on.
        zcs02_1_table-approval_1_status       = <zfs>-approval_1_status.
        zcs02_1_table-final_approved_by       = <zfs>-final_approved_by.
        zcs02_1_table-final_approval_on       = <zfs>-final_approval_on.
        zcs02_1_table-final_approval_comment  = <zfs>-final_approval_comment.
        zcs02_1_table-final_approval_status   = <zfs>-final_approval_status.
        zcs02_1_table-adddelete               = <zfs>-adddelete.

        MODIFY zcs02_1_table FROM @zcs02_1_table.

      ENDLOOP.
    ENDIF.

    IF it_data-headerdata-screen_id = 'S2'.

      LOOP AT it_data-tabledata ASSIGNING FIELD-SYMBOL(<zfs1>).

        zcs02_1_table-sno                     = <zfs1>-serialno .
        zcs02_1_table-bomno                   = it_data-headerdata-bom.
        zcs02_1_table-bom_usage               = it_data-headerdata-bomusage.
        zcs02_1_table-item                    = <zfs1>-item.
        zcs02_1_table-material                = it_data-headerdata-material    . .
        zcs02_1_table-plant                   = it_data-headerdata-plant.
        zcs02_1_table-alternative_bom         = it_data-headerdata-alternativebom.
        zcs02_1_table-base_quantity           = it_data-headerdata-basequantity.
        zcs02_1_table-basequantity_old        = it_data-headerdata-basequantity_old.
        zcs02_1_table-component               = <zfs1>-component.
        zcs02_1_table-component_desc          = <zfs1>-componentdescription.
        zcs02_1_table-quantity                = <zfs1>-componentqty.
        zcs02_1_table-oldquantity             = <zfs1>-componentqty_old.
        zcs02_1_table-stockqty                = <zfs1>-stockqty.
        zcs02_1_table-ict                     = <zfs1>-ict.
        zcs02_1_table-storage_location        = <zfs1>-storagelocation.
        zcs02_1_table-uom                     = <zfs1>-uom.
        zcs02_1_table-approval_1_status       = it_data-headerdata-type.
        zcs02_1_table-approved_1_by           = it_data-headerdata-changebyid.
        zcs02_1_table-change_by_id            = it_data-headerdata-changebyid.
        zcs02_1_table-change_on_date          = it_data-headerdata-changeondate.
        zcs02_1_table-approved_1_on           = it_data-headerdata-changeondate.
        zcs02_1_table-approval_1_remarks      = it_data-headerdata-appvr1remark.
        zcs02_1_table-requisitioners_remarks  = it_data-headerdata-requisitionersremarks.
        zcs02_1_table-bom_usage               = it_data-headerdata-bomusage.
        zcs02_1_table-storeremark             = it_data-headerdata-storeremark.
        zcs02_1_table-storechange_by_id       = it_data-headerdata-currentuserid.
        zcs02_1_table-storechange_on_date     = it_data-headerdata-changeondate.
        zcs02_1_table-purchaseremark          = it_data-headerdata-purchaseremark.
        zcs02_1_table-item_category           = it_data-headerdata-itemcategory.
        zcs02_1_table-purchasechange_by_id    = it_data-headerdata-currentuserid.
        zcs02_1_table-purchasechange_on_date  = it_data-headerdata-changeondate.
        zcs02_1_table-adddelete               = <zfs1>-adddelete.

        IF it_data-headerdata-type = 'Reject'.
          zcs02_1_table-reject                  = 'X'.
        ELSE.
          zcs02_1_table-approve                 = 'A'.
        ENDIF.

        MODIFY zcs02_1_table FROM @zcs02_1_table.
      ENDLOOP.
    ENDIF.

    IF it_data-headerdata-screen_id = 'S3' .

      LOOP AT it_data-tabledata ASSIGNING FIELD-SYMBOL(<zfs3>).

        zcs02_1_table-sno                     = <zfs3>-serialno .
        zcs02_1_table-bomno                   = it_data-headerdata-bom.
        zcs02_1_table-item                    = <zfs3>-item.
        zcs02_1_table-material                = it_data-headerdata-material    .
        zcs02_1_table-plant                   = it_data-headerdata-plant.
        zcs02_1_table-alternative_bom         = it_data-headerdata-alternativebom.
        zcs02_1_table-base_quantity           = it_data-headerdata-basequantity.
        zcs02_1_table-basequantity_old        = it_data-headerdata-basequantity_old.
        zcs02_1_table-component               = <zfs3>-component.
        zcs02_1_table-component_desc          = <zfs3>-componentdescription.
        zcs02_1_table-quantity                = <zfs3>-componentqty.
        zcs02_1_table-oldquantity             = <zfs3>-componentqty1.
        zcs02_1_table-stockqty                = <zfs3>-stockqty.
        zcs02_1_table-ict                     = <zfs3>-ict.
        zcs02_1_table-storage_location        = <zfs3>-storagelocation.
        zcs02_1_table-uom                     = <zfs3>-uom.
        zcs02_1_table-approval_1_status       = it_data-headerdata-type.
        zcs02_1_table-approved_1_by           = it_data-headerdata-changebyid.
        zcs02_1_table-change_by_id            = it_data-headerdata-changebyid.
        zcs02_1_table-change_on_date          = it_data-headerdata-changeondate.
        zcs02_1_table-approved_1_on           = it_data-headerdata-changeondate.
        zcs02_1_table-approval_1_remarks      = it_data-headerdata-appvr1remark.
        zcs02_1_table-requisitioners_remarks  = it_data-headerdata-requisitionersremarks.
        zcs02_1_table-final_approval_on       = it_data-headerdata-changeondate.
        zcs02_1_table-final_approved_by       = it_data-headerdata-changebyid.
        zcs02_1_table-final_approval_status   = it_data-headerdata-type.
        zcs02_1_table-final_approval_comment  = it_data-headerdata-finalcomment.
        zcs02_1_table-adddelete               = <zfs3>-adddelete.

        IF it_data-headerdata-type = 'Reject'.
          zcs02_1_table-reject                  = 'X'.
        ELSE.
          zcs02_1_table-approve                 = 'A'.
        ENDIF.

        MODIFY zcs02_1_table FROM @zcs02_1_table.

      ENDLOOP.

    ENDIF.

    send_mail( data = it_data ).

    IF it_data-headerdata-screen_id = ''.

      DATA(message) = | Changes Sent for Approval with Approval Unique Serial No.{ lv_nr1  } 😊🙏.| .
      response->set_text( |{ message }| ).

    ELSEIF it_data-headerdata-screen_id = 'S2'.

      IF it_data-headerdata-type = 'Approve'.
        message = |Request no Approved.| .
      ELSEIF it_data-headerdata-type = 'Reject'.
        message = |Request no Rejected| .
      ENDIF.
      response->set_text( |{ message }| ).

    ELSEIF it_data-headerdata-screen_id = 'S3'.

      IF it_data-headerdata-type = 'Approve'.
*        message = call_bapi( it_data ).
      ELSEIF it_data-headerdata-type = 'Reject'.
        message = |Request no Rejected| .
      ENDIF.

      response->set_text( |{ message }| ).

    ENDIF.


  ENDMETHOD.


  METHOD send_mail.

    IF data-headerdata-screen_id = 'S2'.
      SELECT SINGLE * FROM zuser_id
      WHERE user_id = @sy-uname
        AND indicatorfor = 'H'
       INTO @DATA(i_user).
      CHECK sy-subrc = 0.
      CHECK data-headerdata-type = 'Approve' OR data-headerdata-type = 'Reject'.
    ENDIF.


    TYPES : BEGIN OF it_solisti1 ,
              line TYPE c LENGTH 255,
            END OF it_solisti1.

    DATA : i_objtxt TYPE TABLE OF it_solisti1,
           w_objtxt LIKE LINE OF i_objtxt.

    DATA :
      lv          TYPE string,
      v_lines_txt TYPE i,
      v_lines_bin TYPE i.

    CLEAR i_objtxt.


    IF data-headerdata-screen_id = ''.

      IF sy-sysid = 'MRF'.
        SELECT * FROM zpp_cs02_mail_id
        WHERE tcode = 'ZCS02_01'
          AND plant = @data-headerdata-plant
          AND ( server = 'D' or server = 'd' )
        INTO TABLE @DATA(i_mailid).
      ELSEIF sy-sysid = 'P6K'.
        SELECT * FROM zpp_cs02_mail_id
        WHERE tcode = 'ZCS02_01'
          AND plant = @data-headerdata-plant
          AND ( server = 'Q' or server = 'q' )
        INTO TABLE @i_mailid.
      ELSEIF sy-sysid = 'PRT'.
        SELECT * FROM zpp_cs02_mail_id
        WHERE tcode = 'ZCS02_01'
          AND plant = @data-headerdata-plant
          AND ( server = 'P' or server = 'p' )
        INTO TABLE @i_mailid.
      ENDIF.

      w_objtxt-line = |<!DOCTYPE html>|.
      APPEND w_objtxt TO i_objtxt.
      w_objtxt-line = |<br>Dear Sir,</br>|.
      APPEND w_objtxt TO i_objtxt.
      w_objtxt = '<br></br>'.
      APPEND w_objtxt TO i_objtxt.
      w_objtxt-line = |<br>Please find the below change request for Bill of materials:</br>|.
      APPEND w_objtxt TO i_objtxt.
      w_objtxt = '<br></br>'.
      APPEND w_objtxt TO i_objtxt.

      TRY.
          DATA(url) = |"https://{ cl_abap_context_info=>get_system_url(  ) }/ui#zcs02_2-display"|.
        CATCH cx_abap_context_info_error.
      ENDTRY.

      DATA(subject) = |Bom Change Request|.

    ELSEIF data-headerdata-screen_id = 'S2'.


      IF sy-sysid = 'MRF'.
        SELECT * FROM zpp_cs02_mail_id
        WHERE tcode = 'ZCS02_02'
          AND plant = @data-headerdata-plant
          AND ( server = 'D' or server = 'd' )
        INTO TABLE @i_mailid.
      ELSEIF sy-sysid = 'P6K'.
        SELECT * FROM zpp_cs02_mail_id
        WHERE tcode = 'ZCS02_02'
          AND plant = @data-headerdata-plant
          AND ( server = 'Q' or server = 'q' )
        INTO TABLE @i_mailid.
      ELSEIF sy-sysid = 'PRT'.
        SELECT * FROM zpp_cs02_mail_id
        WHERE tcode = 'ZCS02_02'
          AND plant = @data-headerdata-plant
          AND ( server = 'P' or server = 'p' )
        INTO TABLE @i_mailid.
      ENDIF.


*      SELECT * FROM zpp_cs02_mail_id
*      WHERE tcode = 'ZCS02_02'
*        AND plant = @data-headerdata-plant
*      INTO TABLE @i_mailid.

      w_objtxt-line = |<!DOCTYPE html>|.
      APPEND w_objtxt TO i_objtxt.
      w_objtxt-line = |<br>Dear Sir,</br>|.
      APPEND w_objtxt TO i_objtxt.
      w_objtxt = ''.
      APPEND w_objtxt TO i_objtxt.

      IF data-headerdata-type = 'Approve'.
        w_objtxt-line = |<br>As per your given change request for bill of materials has been approved.</br>|.
      ELSE.
        w_objtxt-line = |<br>As per your given change request for bill of materials has been rejected.</br>|.
      ENDIF.

      APPEND w_objtxt TO i_objtxt.
      APPEND INITIAL LINE TO i_objtxt.
      w_objtxt = '<br></br>'.
      APPEND w_objtxt TO i_objtxt.

      subject = |Bom Approval 1|.
      TRY.
          url = |"https://{ cl_abap_context_info=>get_system_url(  ) }/ui#zcs02_03-display"|.
        CATCH cx_abap_context_info_error.
      ENDTRY.

    ELSEIF data-headerdata-screen_id = 'S3'.

*      SELECT * FROM zpp_cs02_mail_id
*      WHERE tcode = 'ZCS02_03'
*        AND plant = @data-headerdata-plant
*      INTO TABLE @i_mailid.

      IF sy-sysid = 'MRF'.
        SELECT * FROM zpp_cs02_mail_id
        WHERE tcode = 'ZCS02_03'
          AND plant = @data-headerdata-plant
          AND ( server = 'D' or server = 'd' )
        INTO TABLE @i_mailid.
      ELSEIF sy-sysid = 'P6K'.
        SELECT * FROM zpp_cs02_mail_id
        WHERE tcode = 'ZCS02_03'
          AND plant = @data-headerdata-plant
          AND ( server = 'Q' or server = 'q' )
        INTO TABLE @i_mailid.
      ELSEIF sy-sysid = 'PRT'.
        SELECT * FROM zpp_cs02_mail_id
        WHERE tcode = 'ZCS02_03'
          AND plant = @data-headerdata-plant
          AND ( server = 'P' or server = 'p' )
        INTO TABLE @i_mailid.
      ENDIF.

      w_objtxt-line = |<!DOCTYPE html>|.
      APPEND w_objtxt TO i_objtxt.
      w_objtxt-line = |<br>Dear Sir,</br>|.
      APPEND w_objtxt TO i_objtxt.
      w_objtxt = '</br>'.
      APPEND w_objtxt TO i_objtxt.
      IF data-headerdata-type = 'Approve'.
        w_objtxt-line = |<br>As per your given change request for bill of materials has been approved.</br>|.
      ELSE.
        w_objtxt-line = |<br>As per your given change request for bill of materials has been rejected.</br>|.
      ENDIF.
      APPEND w_objtxt TO i_objtxt.
      w_objtxt = '<br></br>'.
      APPEND w_objtxt TO i_objtxt.

      subject = |Bom Approval 2|.
*      TRY.
*          url = |"https://{ cl_abap_context_info=>get_system_url(  ) }/ui#zcs02_2-display"|.
*        CATCH cx_abap_context_info_error.
*      ENDTRY.


    ENDIF..


    DATA(item) = VALUE #( data-tabledata[ 1 ] OPTIONAL ).
    DATA(material_bapi) = |{ data-headerdata-material  ALPHA = IN }|.

    SELECT SINGLE FROM i_productdescription_2
    FIELDS productdescription
    WHERE language = @sy-langu
      AND product  = @material_bapi
    INTO @DATA(desc).

    IF url IS NOT INITIAL.
      w_objtxt-line = |<br><B>Request no           :</B>{ item-serialno }  "<a href={ url }>BOM Approval</a>" </br>|.
      APPEND w_objtxt TO i_objtxt.
    ELSE.
      w_objtxt-line = |<br><B>Request no           :</B>{ item-serialno } </br>|.
      APPEND w_objtxt TO i_objtxt.
    ENDIF.

    w_objtxt-line = |<br><B>Material             :</B>{ data-headerdata-material ALPHA = OUT }</br>|.
    APPEND w_objtxt TO i_objtxt.
    w_objtxt-line = |<br><B>Material Description :</B>{ desc } </br>|.
    APPEND w_objtxt TO i_objtxt.
    w_objtxt-line = |<br><B>Plant                :</B>{ data-headerdata-plant } </br>|.
    APPEND w_objtxt TO i_objtxt.
    w_objtxt-line = |<br><B>Alt bom              :</B>{ data-headerdata-alternativebom } </br>|.
    APPEND w_objtxt TO i_objtxt.
    w_objtxt-line = |<br><B>Old Base Qty         :</B>{ data-headerdata-basequantity_old } </br>|.
    APPEND w_objtxt TO i_objtxt.
    w_objtxt-line = |<br><B>New Base Qty         :</B>{ data-headerdata-basequantity } </br>|.
    APPEND w_objtxt TO i_objtxt.
    w_objtxt-line = |<br><B>Remark               :</B>{ data-headerdata-requisitionerremarks } </br>|.
    APPEND w_objtxt TO i_objtxt.


    w_objtxt-line = '<html> <body style="background-color:#FFFFFF;"> <basefont face="arial, verdana, courier" size="2" >'.
    APPEND w_objtxt TO i_objtxt.
*    w_objtxt-line = '<table style="MARGIN: 10px" bordercolor="#050211" width = "100%" border="1px"> '.
    w_objtxt-line = '<table style="margin-top: 15px" bordercolor="#050211" width = "100%" border="1px"> '.
    APPEND w_objtxt TO i_objtxt.

    w_objtxt-line = |<tr><td><B>Item No</B></td>|.
    APPEND w_objtxt TO i_objtxt.
    w_objtxt-line = |<td><B>Component</B></td>|.
    APPEND w_objtxt TO i_objtxt.
    w_objtxt-line = |<td><B>Component Description</B></td>|.
    APPEND w_objtxt TO i_objtxt.
    w_objtxt-line = |<td><B>Old Compo. Qty</B></td>|.
    APPEND w_objtxt TO i_objtxt.
    w_objtxt-line = |<td><B>New Compo. Qty</B></td>|.
    APPEND w_objtxt TO i_objtxt.
    w_objtxt-line = |<td><B>Sloc</B></td></tr>|.
    APPEND w_objtxt TO i_objtxt.

    LOOP AT data-tabledata INTO DATA(w_data).
      w_objtxt-line = |<tr><td>{ w_data-item }</td>|.
      APPEND w_objtxt TO i_objtxt.
      w_objtxt-line = |<td>{ w_data-component ALPHA = OUT }</td>|.
      APPEND w_objtxt TO i_objtxt.
      w_objtxt-line = |<td>{ w_data-componentdescription }</td>|.
      APPEND w_objtxt TO i_objtxt.

      IF data-headerdata-screen_id = 'S2' OR data-headerdata-screen_id = 'S3'.
        w_objtxt-line = |<td>{ w_data-componentqty_old }</td>|.
        APPEND w_objtxt TO i_objtxt.
      ELSE.
        w_objtxt-line = |<td>{ w_data-componentqty1 }</td>|.
        APPEND w_objtxt TO i_objtxt.
      ENDIF.

      w_objtxt-line = |<td>{ w_data-componentqty }</td>|.
      APPEND w_objtxt TO i_objtxt.
      w_objtxt-line = |<td>{ w_data-storagelocation }</td></tr>|.
      APPEND w_objtxt TO i_objtxt.
    ENDLOOP.

    w_objtxt-line = '</table> '.
    APPEND w_objtxt TO i_objtxt.
    w_objtxt-line = '</body></html>'.
    APPEND w_objtxt TO i_objtxt.

    w_objtxt = '<br><B>With Regards</B></br>'.
    APPEND w_objtxt TO i_objtxt.

    SELECT SINGLE FROM i_businessuserbasic
    FIELDS personfullname
    WHERE userid = @sy-uname
    INTO @DATA(fullname).

    w_objtxt-line = |<br>{ fullname }</br>|.
    APPEND w_objtxt TO i_objtxt.

    v_lines_txt = lines( i_objtxt ).
    LOOP  AT i_objtxt INTO w_objtxt .
      IF lv = ''.
        lv = w_objtxt.
      ELSE.
        CONCATENATE lv w_objtxt INTO lv.
        CONDENSE lv .
      ENDIF.
    ENDLOOP.


    TRY.
        DATA(lo_mail) = cl_bcs_mail_message=>create_instance( ).
*          lo_mail->set_sender( 'shekhawaty73@gmail.com' ).
*        lo_mail->add_recipient( |yuvraj.s@novelveritas.com| ).
        LOOP AT i_mailid INTO DATA(w_mailid).
          IF w_mailid-cc IS INITIAL.
            lo_mail->add_recipient( |{ w_mailid-mailid }| ).
          ELSE.
            lo_mail->add_recipient( iv_address = |{ w_mailid-mailid }| iv_copy = cl_bcs_mail_message=>cc ).
          ENDIF.
        ENDLOOP.

        lo_mail->set_subject( |{ subject }| ).
        lo_mail->set_main( cl_bcs_mail_textpart=>create_instance(
        iv_content      = lv
        iv_content_type = 'text/html'        ) ).
        lo_mail->send( IMPORTING et_status = DATA(lt_status) ).
      CATCH cx_bcs_mail INTO DATA(lx_bcs_mail).
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
