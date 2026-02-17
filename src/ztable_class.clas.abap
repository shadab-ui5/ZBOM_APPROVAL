CLASS ztable_class DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .

    METHODS delete_entry
      RETURNING VALUE(rv_success) TYPE abap_bool.
ENDCLASS.



CLASS ZTABLE_CLASS IMPLEMENTATION.


  METHOD delete_entry.
*    DELETE FROM zcs02_1_table.

    IF sy-subrc = 0.
      rv_success = abap_true.
    ELSE.
      rv_success = abap_false.
    ENDIF.
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main .
    me->delete_entry(  ) .
  ENDMETHOD.
ENDCLASS.
