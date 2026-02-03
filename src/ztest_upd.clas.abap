CLASS ztest_upd DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

    DATA:
      gv_username TYPE string,
      gv_password TYPE string.

    " Define multiple orders structure
    TYPES: BEGIN OF ty_order,
             sold_to TYPE string,
             material TYPE string,
             qty TYPE string,
           END OF ty_order.

    TYPES tt_order TYPE STANDARD TABLE OF ty_order WITH EMPTY KEY.

TYPES: BEGIN OF ty_so_payload,
         index                     TYPE string,
         salesordertype            TYPE string,
         salesorganization         TYPE string,
         distributionchannel       TYPE string,
         organizationdivision      TYPE string,
         soldtoparty               TYPE string,
         material                  TYPE string,
         requestedquantity    TYPE STRING,
         requestedquantityunit     TYPE string,
         salesorderitemcategory    TYPE string,
         shippingpoint TYPE string,
          salesorder type string,
                     salesorderitem TYPE string,
                     deliverydocument type string,
                     plant type char4,
                     storage_loc TYPE char4 ,

       END OF ty_so_payload.







            TYPES: BEGIN OF ty_sheet_data,
         id                  TYPE string,  " First column - SalesOrder grouping
         salesordertype      TYPE string,
         salesorganization   TYPE string,
         distributionchannel TYPE string,
         organizationdivision TYPE string,
         soldtoparty         TYPE string,
         material            TYPE string,  " Column 7
         qty                 TYPE string,  " Column 8 - RequestedQuantity
         unit                TYPE string,  " Column 9 - RequestedQuantityUnit
         category            TYPE string,  " Column 10 - SalesOrderItemCategory
          salesorder type string,
                     salesorderitem TYPE string,
                     plant type char4,
       END OF ty_sheet_data.


  METHODS post_goods_issue
      IMPORTING
        io_out TYPE REF TO if_oo_adt_classrun_out.


METHODS create_billing_document
  IMPORTING
    io_out TYPE REF TO if_oo_adt_classrun_out.


TYPES: BEGIN OF ty_so_itm,
       SalesOrder TYPE string,
         SalesOrderItem TYPE string,
         deliverydocuent type string,
       END OF ty_so_itm.

    data: tt_so TYPE STANDARD TABLE OF ty_so_itm." WITH DEFAULT KEY.
data: ww_so TYPE ty_so_itm.
    DATA lt_sheet_data     TYPE STANDARD TABLE OF ty_so_payload.
        data: ls_payload TYPE  ty_so_payload .


    .


    METHODS create_delivery_document
      IMPORTING
        io_out TYPE REF TO if_oo_adt_classrun_out.
  PRIVATE SECTION.
*    DATA:
*      gv_username TYPE string,
*      gv_password TYPE string.
ENDCLASS.



CLASS ztest_upd IMPLEMENTATION.







METHOD create_delivery_document.

ENDMETHOD.

METHOD post_goods_issue.


ENDMETHOD.


METHOD create_billing_document.



  ENDMETHOD.
ENDCLASS.
