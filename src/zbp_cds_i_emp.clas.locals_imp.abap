CLASS lhc_zcds_i_emp DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PUBLIC SECTION.

    METHODS create_sales_orders.
    METHODS post_goods_issue.
    METHODS create_delivery_document.
    METHODS create_billing_document.


    DATA lv_file_content   TYPE xstring.

    DATA:
      gv_username TYPE string,
      gv_password TYPE string.

    " Define multiple orders structure
    TYPES: BEGIN OF ty_order,
             sold_to  TYPE string,
             material TYPE string,
             qty      TYPE string,
           END OF ty_order.

    TYPES tt_order TYPE STANDARD TABLE OF ty_order WITH EMPTY KEY.

    TYPES: BEGIN OF ty_so_payload,
             index                  TYPE string,
             salesordertype         TYPE string,
             salesorganization      TYPE string,
             distributionchannel    TYPE string,
             organizationdivision   TYPE string,
             soldtoparty            TYPE string,
             material               TYPE string,
             requestedquantity      TYPE string,
             requestedquantityunit  TYPE string,
             salesorderitemcategory TYPE string,
              plant type char4,
                     storage_loc TYPE char4 ,
*             shippingpoint          TYPE string,
             salesorder             TYPE string,
             salesorderitem         TYPE string,
             deliverydocument       TYPE string,


           END OF ty_so_payload.



    TYPES: BEGIN OF ty_sheet_data,
             id                   TYPE string,  " First column - SalesOrder grouping
             salesordertype       TYPE string,
             salesorganization    TYPE string,
             distributionchannel  TYPE string,
             organizationdivision TYPE string,
             soldtoparty          TYPE string,
             material             TYPE string,  " Column 7
             qty                  TYPE string,  " Column 8 - RequestedQuantity
             unit                 TYPE string,  " Column 9 - RequestedQuantityUnit
             category             TYPE string,  " Column 10 - SalesOrderItemCategory
             plant type char4,
                     storage_loc TYPE char4 ,
             salesorder           TYPE string,
             salesorderitem       TYPE string,


           END OF ty_sheet_data.
"code by smriti
TYPES: BEGIN OF ty_result,
         salesorder TYPE string,
         delivery   TYPE string,
         invoice    TYPE string,
         message    TYPE string,
       END OF ty_result.

DATA: gt_result TYPE HASHED TABLE OF ty_result
                WITH UNIQUE KEY salesorder.
DATA ls_res TYPE ty_result.
"end by smriti

    TYPES: BEGIN OF ty_so_itm,
             salesorder      TYPE string,
             salesorderitem  TYPE string,
             deliverydocuent TYPE string,
           END OF ty_so_itm.

    DATA: tt_so TYPE STANDARD TABLE OF ty_so_itm." WITH DEFAULT KEY.
    DATA: ww_so TYPE ty_so_itm.
    DATA lt_sheet_data     TYPE STANDARD TABLE OF ty_so_payload.
    DATA: ls_payload TYPE  ty_so_payload .

*         DATA lt_listing_create TYPE TABLE FOR CREATE zcds_c_emp.


  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zcds_i_emp RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zcds_i_emp RESULT result.
    METHODS excelupload FOR MODIFY
      IMPORTING keys FOR ACTION zcds_i_emp~excelupload.

    "    METHODS create_sales_orders.
    "      IMPORTING
    "        io_out TYPE REF TO if_oo_adt_classrun_out.


    "     IMPORTING
    "       io_out TYPE REF TO if_oo_adt_classrun_out.
    " PRIVATE SECTION.
*    DATA:
*      gv_username TYPE string,
*      gv_password TYPE string.
ENDCLASS.





CLASS lhc_zcds_i_emp IMPLEMENTATION.

  METHOD create_sales_orders.
  DATA:
    lv_url            TYPE string,
    lo_client         TYPE REF TO if_web_http_client,
    lo_request        TYPE REF TO if_web_http_request,
    lo_response       TYPE REF TO if_web_http_response,
    lv_csrf           TYPE string,
    lv_payload        TYPE string,
    lt_items          TYPE STANDARD TABLE OF string,  " For item JSON strings
    lv_current_id     TYPE string,
    lv_items_json     TYPE string,
    lv_header_json    TYPE string,
    lv_complete_json  TYPE string.

  " Updated TYPES for full Excel data - add these to your CLASS DEFINITION PRIVATE SECTION
  " TYPES: BEGIN OF ty_item_json,
  "          item_json TYPE string,
  "        END OF ty_item_json.

  lv_url = |https://my431616-api.s4hana.cloud.sap/sap/opu/odata/sap/API_SALES_ORDER_SRV/A_SalesOrder|.

  " Step 1: Create HTTP client & fetch CSRF token
  lo_client = cl_web_http_client_manager=>create_by_http_destination(
    cl_http_destination_provider=>create_by_url( lv_url ) ).

  lo_request = lo_client->get_http_request( ).
  lo_request->set_uri_path( lv_url ).
  lo_request->set_header_fields( VALUE #(
    ( name = 'Accept' value = 'application/json' )
    ( name = 'x-csrf-token' value = 'fetch' )
  ) ).
  lo_request->set_authorization_basic(
    i_username = gv_username
    i_password = gv_password ).

  lo_response = lo_client->execute( if_web_http_client=>get ).
  lv_csrf = lo_response->get_header_field( 'x-csrf-token' ).

*   lt_sheet_data = VALUE #(
*  ( index                  = '1'
*    salesordertype         = 'OR'
*    salesorganization      = '1000'
*    distributionchannel    = '10'
*    organizationdivision   = '20'
*    soldtoparty            = '0000500038'
*    material               = '1000015'
*    requestedquantity      = '1'
*    requestedquantityunit  = 'CS'
*    salesorderitemcategory = 'TAN'
*    plant = '1101'
*    storage_loc = 'FG01'
*    )
*
*  ( index                  = '1'
*       salesordertype         = 'OR'
*    salesorganization      = '1000'
*    distributionchannel    = '10'
*    organizationdivision   = '20'
*    soldtoparty            = '0000500038'
*    material               = '1000015'
*    requestedquantity      = '1'
*    requestedquantityunit  = 'CS'
*    salesorderitemcategory = 'TAN'
*    plant = '1101'
*    storage_loc = 'FG01'  )
*
*  ( index                  = '1'
*    salesordertype         = 'OR'
*    salesorganization      = '1000'
*    distributionchannel    = '10'
*    organizationdivision   = '20'
*    soldtoparty            = '0000500038'
*    material               = '1000015'
*    requestedquantity      = '1'
*    requestedquantityunit  = 'CS'
*    salesorderitemcategory = 'TAN'
*    plant = '1101'
*    storage_loc = 'FG01'
*    )
*
*  ( index                  = '2'
*      salesordertype         = 'OR'
*    salesorganization      = '1000'
*    distributionchannel    = '10'
*    organizationdivision   = '20'
*    soldtoparty            = '0000500038'
*    material               = '1000015'
*    requestedquantity      = '1'
*    requestedquantityunit  = 'CS'
*    salesorderitemcategory = 'TAN'
*    plant = '1101'
*    storage_loc = 'FG01'
*    )
*
*  ( index                  = '2'
*     salesordertype         = 'OR'
*    salesorganization      = '1000'
*    distributionchannel    = '10'
*    organizationdivision   = '20'
*    soldtoparty            = '0000500038'
*    material               = '1000015'
*    requestedquantity      = '1'
*    requestedquantityunit  = 'CS'
*    salesorderitemcategory = 'TAN'
*    plant = '1101'
*    storage_loc = 'FG01'
*    )
*).


  LOOP AT lt_sheet_data INTO DATA(ls_row).
    " Check if new SalesOrder ID (first column changed)
    IF lv_current_id IS NOT INITIAL AND ls_row-index <> lv_current_id AND lines( lt_items ) > 0.
      " Build and POST previous SalesOrder JSON
      CLEAR: lv_items_json.

      " Build items array
      LOOP AT lt_items INTO DATA(lv_single_item).
        IF lv_items_json IS INITIAL.
          lv_items_json = lv_single_item.
        ELSE.
          lv_items_json = |{ lv_items_json }, { lv_single_item }|.
        ENDIF.
      ENDLOOP.

      " Build header JSON (take from first item of group)
      READ TABLE lt_sheet_data INTO DATA(ls_header) INDEX sy-tabix.
        " Build COMPLETE JSON using CONCATENATE (your style)
        data : pv_payload TYPE string.
  CLEAR pv_payload.
  IF ls_header-salesordertype IS INITIAL OR ls_header-salesorganization IS INITIAL OR
   ls_header-soldtoparty IS INITIAL OR lv_items_json IS INITIAL.
  RETURN.  " Skip invalid SalesOrder
ENDIF.
  CONCATENATE
    '{'
    '"SalesOrderType":"'        ls_header-salesordertype        '",'
    '"SalesOrganization":"'     ls_header-salesorganization     '",'
    '"DistributionChannel":"'   ls_header-distributionchannel   '",'
    '"OrganizationDivision":"'  ls_header-organizationdivision  '",'
    '"SoldToParty":"'           ls_header-soldtoparty           '",'
    '"TransactionCurrency":"INR",'
    '"RequestedDeliveryDate":"/Date(1769731200000)/",'
    '"to_Item": { "results": [ ' lv_items_json ' ] }'
    '}'
  INTO pv_payload.
      " POST request
      lo_request = lo_client->get_http_request( ).
      lo_request->set_uri_path( lv_url ).
      lo_request->set_header_fields( VALUE #(
        ( name = 'Accept' value = 'application/json' )
        ( name = 'Content-Type' value = 'application/json' )
        ( name = 'x-csrf-token' value = lv_csrf )
      ) ).
      lo_request->set_authorization_basic(
        i_username = gv_username
        i_password = gv_password ).
      lo_request->set_text( pv_payload ).
      lo_response = lo_client->execute( if_web_http_client=>post ).

DATA lv_json TYPE string.
lv_json = lo_response->get_text( ).   " your full JSON



DATA: lv_part1 TYPE string,
      lv_part2 TYPE string,
      lv_salesorder TYPE string.

" Step 1: Split on 'SalesOrder":'
SPLIT lv_json AT '"SalesOrder":"' INTO lv_part1 lv_part2.

" Step 2: Split again to cut after number
SPLIT lv_part2 AT '"' INTO lv_salesorder DATA(dummy).

"code by smriti


ls_res-salesorder = lv_salesorder.
ls_res-message    = |SO { lv_salesorder } created|.

INSERT ls_res INTO TABLE gt_result.

"end by smriti


DATA: lv_item_no TYPE i,
      lv_item_c  TYPE char6.

CLEAR lv_item_no.


do lines( lt_items ) TIMES.

  lv_item_no = lv_item_no + 10.

  lv_item_c = lv_item_no.
  SHIFT lv_item_c RIGHT DELETING TRAILING space.
  TRANSLATE lv_item_c USING ' 0'.

  ww_so-salesorder     = lv_salesorder.
  ww_so-salesorderitem = lv_item_c.

  APPEND ww_so TO tt_so.
ENDDO.




DATA: lv_pos TYPE i VALUE 0.

LOOP AT lt_sheet_data ASSIGNING FIELD-SYMBOL(<ls_sheet>)
     WHERE index = lv_current_id.

  lv_pos = lv_pos + 1.

  READ TABLE tt_so INTO DATA(ls_so) INDEX lv_pos.
  IF sy-subrc = 0.
    <ls_sheet>-salesorder     = ls_so-salesorder.
    <ls_sheet>-salesorderitem = ls_so-salesorderitem.
  ENDIF.

ENDLOOP.





      " Clear for next group
      CLEAR: lt_items, lv_items_json.
    ENDIF.

    " Update current SalesOrder ID
    lv_current_id = ls_row-index.

    " Build single item JSON for this row and add to items array

   " DATA(lv_item_json) = |{{"Material":"{ls_row-material}","RequestedQuantity":"{ls_row-qty}","RequestedQuantityUnit":"{ls_row-unit}","SalesOrderItemCategory":"{ls_row-category}"}}|.
   DATA: lv_item_json TYPE string.

CLEAR lv_item_json.
CONCATENATE
  '{'
  '"Material":"'                    ls_row-material                           '",'
  '"RequestedQuantity":"'           ls_row-requestedquantity                  '",'
  '"ProductionPlant":"'                        ls_row-plant                 '",'
  '"RequestedQuantityUnit":"'       ls_row-requestedquantityunit              '",'
  '"StorageLocation":"'       ls_row-storage_loc             '",'
  '"SalesOrderItemCategory":"'      ls_row-salesorderitemcategory             '"'
  '}'
INTO lv_item_json.


    APPEND lv_item_json TO lt_items.
  ENDLOOP.

  " POST last SalesOrder group
  IF lines( lt_items ) > 0.
    CLEAR: lv_items_json.

    " Build items array for last group
    LOOP AT lt_items INTO DATA(lv_last_item).
      IF lv_items_json IS INITIAL.
        lv_items_json = lv_last_item.
      ELSE.
        lv_items_json = |{ lv_items_json }, { lv_last_item }|.
      ENDIF.
    ENDLOOP.

    " Build header JSON (take from first row of last group)
    READ TABLE lt_sheet_data INTO DATA(ls_last_header) WITH KEY index = lv_current_id.
  " " lv_header_json = |{{{"SalesOrderType":"{ls_last_header-salesordertype}","SalesOrganization":"{ls_last_header-salesorganization}","DistributionChannel":"{ls_last_header-distributionchannel}","OrganizationDivision":"{ls_last_header-organizationdivisi
"on}","SoldToParty":"{ls_last_header-soldtoparty}","TransactionCurrency":"INR","RequestedDeliveryDate":"/Date(1700000500000)/","to_Item":{{"results":[{lv_items_json}]}}}}|.


  CLEAR lv_header_json.
  IF ls_header-salesordertype IS INITIAL OR ls_header-salesorganization IS INITIAL OR
   ls_header-soldtoparty IS INITIAL OR lv_items_json IS INITIAL.
  RETURN.  " Skip invalid SalesOrder
ENDIF.
  CONCATENATE
    '{'
    '"SalesOrderType":"'        ls_header-salesordertype        '",'
    '"SalesOrganization":"'     ls_header-salesorganization     '",'
    '"DistributionChannel":"'   ls_header-distributionchannel   '",'
    '"OrganizationDivision":"'  ls_header-organizationdivision  '",'
    '"SoldToParty":"'           ls_header-soldtoparty           '",'
    '"TransactionCurrency":"INR",'
    '"RequestedDeliveryDate":"/Date(1769731200000)/",'
    '"to_Item": { "results": [ ' lv_items_json ' ] }'
    '}'
    INTO lv_header_json.

    " POST final request
    lo_request = lo_client->get_http_request( ).
    lo_request->set_uri_path( lv_url ).
    lo_request->set_header_fields( VALUE #(
      ( name = 'Accept' value = 'application/json' )
      ( name = 'Content-Type' value = 'application/json' )
      ( name = 'x-csrf-token' value = lv_csrf )
    ) ).
    lo_request->set_authorization_basic(
      i_username = gv_username
      i_password = gv_password ).
    lo_request->set_text( lv_header_json ).
    lo_response = lo_client->execute( if_web_http_client=>post ).






clear : lv_json.
lv_json = lo_response->get_text( ).   " your full JSON


clear: lv_part1, lv_part2, lv_salesorder.


" Step 1: Split on 'SalesOrder":'
SPLIT lv_json AT '"SalesOrder":"' INTO lv_part1 lv_part2.

" Step 2: Split again to cut after number
SPLIT lv_part2 AT '"' INTO lv_salesorder DATA(dummy1).


"code by smriti
ls_res-salesorder = lv_salesorder.
ls_res-message    = |SO { lv_salesorder } created|.

INSERT ls_res INTO TABLE gt_result.

"end by smriti


clear : lv_item_no,
lv_item_c.


CLEAR lv_item_no.


do lines( lt_items ) TIMES.

  lv_item_no = lv_item_no + 10.

  lv_item_c = lv_item_no.
  SHIFT lv_item_c RIGHT DELETING TRAILING space.
  TRANSLATE lv_item_c USING ' 0'.

  ww_so-salesorder     = lv_salesorder.
  ww_so-salesorderitem = lv_item_c.

  APPEND ww_so TO tt_so.
ENDDO.



clear : lv_pos.
LOOP AT lt_sheet_data ASSIGNING FIELD-SYMBOL(<ls_sheet1>)
     WHERE index = lv_current_id.

  lv_pos = lv_pos + 1.
clear: ls_so.
  READ TABLE tt_so INTO ls_so INDEX lv_pos.
  IF sy-subrc = 0.
    <ls_sheet1>-salesorder     = lv_salesorder.
    <ls_sheet1>-salesorderitem = ls_so-salesorderitem.
  ENDIF.

ENDLOOP.


  ENDIF.

ENDMETHOD.

  METHOD create_delivery_document.

  DATA:
    lv_url            TYPE string,
    lo_client         TYPE REF TO if_web_http_client,
    lo_request        TYPE REF TO if_web_http_request,
    lo_response       TYPE REF TO if_web_http_response,
    lv_csrf           TYPE string,
    lv_payload        TYPE string,

    lv_current_so     TYPE vbeln,
    lt_items          TYPE STANDARD TABLE OF string,
    lv_items_json     TYPE string,
    lv_delivery_json  TYPE string.


DATA: lv_json            TYPE string,
      lv_part1           TYPE string,
      lv_part2           TYPE string,
      lv_delivery        TYPE string.


  "------------------------------------------------------------
  " Delivery API URL
  "------------------------------------------------------------
  lv_url = |https://my431616-api.s4hana.cloud.sap/sap/opu/odata/sap/API_OUTBOUND_DELIVERY_SRV/A_OutbDeliveryHeader|.

  "------------------------------------------------------------
  " Step 1: HTTP Client + CSRF Token
  "------------------------------------------------------------
  lo_client = cl_web_http_client_manager=>create_by_http_destination(
    cl_http_destination_provider=>create_by_url( lv_url ) ).

  lo_request = lo_client->get_http_request( ).
  lo_request->set_uri_path( lv_url ).
  lo_request->set_header_fields( VALUE #(
    ( name = 'Accept' value = 'application/json' )
    ( name = 'x-csrf-token' value = 'fetch' )
  ) ).
  lo_request->set_authorization_basic(
     i_username = 'ZSALES_AUTOMATION'
        i_password = 'iTTMLbE\)+pBCz[%k[42~QVeiBcp)=h[<YL5>N~J' ).

  lo_response = lo_client->execute( if_web_http_client=>get ).
  lv_csrf = lo_response->get_header_field( 'x-csrf-token' ).

  "------------------------------------------------------------
  " Step 2: Sort by SalesOrder
  "------------------------------------------------------------
  SORT lt_sheet_data BY salesorder.

  CLEAR: lv_current_so, lt_items.

  "------------------------------------------------------------
  " Step 3: LOOP lt_sheet_data
  "------------------------------------------------------------
  LOOP AT lt_sheet_data INTO DATA(ls_row).

    "----------------------------------------------------------
    " If SalesOrder changed -> POST previous Delivery
    "----------------------------------------------------------
    IF lv_current_so IS NOT INITIAL
       AND ls_row-salesorder <> lv_current_so
       AND lines( lt_items ) > 0.

      CLEAR lv_items_json.

      LOOP AT lt_items INTO DATA(lv_single_item).
        IF lv_items_json IS INITIAL.
          lv_items_json = lv_single_item.
        ELSE.
          lv_items_json = |{ lv_items_json }, { lv_single_item }|.
        ENDIF.
      ENDLOOP.

      CONCATENATE
        '{'
        '"to_DeliveryDocumentItem": { "results": [ '
        lv_items_json
        ' ] }'
        '}'
      INTO lv_delivery_json.

      lo_request = lo_client->get_http_request( ).
      lo_request->set_uri_path( lv_url ).
      lo_request->set_header_fields( VALUE #(
        ( name = 'Accept' value = 'application/json' )
        ( name = 'Content-Type' value = 'application/json' )
        ( name = 'x-csrf-token' value = lv_csrf )
      ) ).
      lo_request->set_authorization_basic(
        i_username = 'ZSALES_AUTOMATION'
        i_password = 'iTTMLbE\)+pBCz[%k[42~QVeiBcp)=h[<YL5>N~J').

      lo_request->set_text( lv_delivery_json ).
      lo_response = lo_client->execute( if_web_http_client=>post ).

lv_json = lo_response->get_text( ).

" Step 1: Split on DeliveryDocument
SPLIT lv_json AT '"DeliveryDocument":"' INTO lv_part1 lv_part2.

" Step 2: Cut after delivery number
SPLIT lv_part2 AT '"' INTO lv_delivery DATA(lv_dummy).


"code by smriti
READ TABLE gt_result INTO ls_res
     WITH TABLE KEY salesorder = lv_current_so.

IF sy-subrc = 0.
  ls_res-delivery = lv_delivery.
 MODIFY TABLE gt_result FROM ls_res.
ENDIF.


"end by smriti

DATA: lv_pos TYPE i VALUE 0.

clear : lv_pos.
LOOP AT lt_sheet_data ASSIGNING FIELD-SYMBOL(<ls_sheet1>)
     WHERE salesorder = lv_current_so.

  lv_pos = lv_pos + 1.

  READ TABLE tt_so INTO data(lv_del) INDEX lv_pos.
  IF sy-subrc = 0.
    <ls_sheet1>-deliverydocument     = lv_delivery.

  ENDIF.



ENDLOOP.
* io_out->write( |Delivery Creation Response: { lv_current_so } && { lo_response->get_text( ) }| ).


      CLEAR: lt_items, lv_items_json.
    ENDIF.

    "----------------------------------------------------------
    " Update current SalesOrder
    "----------------------------------------------------------
    lv_current_so = ls_row-salesorder.

    "----------------------------------------------------------
    " Build Delivery Item JSON
    "----------------------------------------------------------
    data: lv_item_json TYPE string.
    CLEAR lv_item_json.
  CONCATENATE

  '{'
  '"ReferenceSDDocument":"'     ls_row-salesorder        '",'
  '"ReferenceSDDocumentItem":"' ls_row-salesorderitem    '"'
*    '"OriginalDeliveryQuantity":' '2' ','
*  '"BaseUnit":"' ls_row-requestedquantityunit '"'
*      '"ShippingPoint":"'              ls_row-shippingpoint           '"'
      '}'
    INTO lv_item_json.

    APPEND lv_item_json TO lt_items.

  ENDLOOP.

  "------------------------------------------------------------
  " Step 4: POST Last Delivery
  "------------------------------------------------------------
  IF lines( lt_items ) > 0.

    CLEAR lv_items_json.

    LOOP AT lt_items INTO DATA(lv_last_item).
      IF lv_items_json IS INITIAL.
        lv_items_json = lv_last_item.
      ELSE.
        lv_items_json = |{ lv_items_json }, { lv_last_item }|.
      ENDIF.
    ENDLOOP.

    CONCATENATE
      '{'
      '"to_DeliveryDocumentItem": { "results": [ '
      lv_items_json
      ' ] }'
      '}'
    INTO lv_delivery_json.

    lo_request = lo_client->get_http_request( ).
    lo_request->set_uri_path( lv_url ).
    lo_request->set_header_fields( VALUE #(
      ( name = 'Accept' value = 'application/json' )
      ( name = 'Content-Type' value = 'application/json' )
      ( name = 'x-csrf-token' value = lv_csrf )
    ) ).
    lo_request->set_authorization_basic(
      i_username = 'ZSALES_AUTOMATION'
        i_password = 'iTTMLbE\)+pBCz[%k[42~QVeiBcp)=h[<YL5>N~J' ).

    lo_request->set_text( lv_delivery_json ).
    lo_response = lo_client->execute( if_web_http_client=>post ).

  ENDIF.


lv_json = lo_response->get_text( ).

" Step 1: Split on DeliveryDocument
SPLIT lv_json AT '"DeliveryDocument":"' INTO lv_part1 lv_part2.

" Step 2: Cut after delivery number
clear : lv_dummy.
SPLIT lv_part2 AT '"' INTO lv_delivery lv_dummy.

"code by smriti
READ TABLE gt_result INTO ls_res
     WITH TABLE KEY salesorder = lv_current_so.

IF sy-subrc = 0.
  ls_res-delivery = lv_delivery.
 MODIFY TABLE gt_result FROM ls_res.
ENDIF.

"endcode


clear : lv_pos.
LOOP AT lt_sheet_data ASSIGNING FIELD-SYMBOL(<ls_sheet2>)
     WHERE salesorder = lv_current_so.

  lv_pos = lv_pos + 1.
clear : lv_del.
  READ TABLE tt_so INTO lv_del INDEX lv_pos.
  IF sy-subrc = 0.
    <ls_sheet2>-deliverydocument     = lv_delivery.

  ENDIF.

ENDLOOP.

*sort lt_listing_create by DocumentNumber  ASCENDING DocumentTYpe ASCENDING DeliveryDocument DESCENDING.
*
*" ✅ RAP CREATE – data ab ready hai
*MODIFY ENTITIES OF zcds_i_emp IN LOCAL MODE
*  ENTITY zcds_i_emp
*  CREATE AUTO FILL CID FIELDS
*    ( DocumentNumber DocumentTYpe Message )
*  WITH lt_listing_create
*  MAPPED DATA(lt_mapped)
*  REPORTED DATA(lt_reported)
*  FAILED DATA(lt_failed1).


ENDMETHOD.


METHOD post_goods_issue.

  DATA:
    lv_base_url TYPE string VALUE
      'https://my431616-api.s4hana.cloud.sap',

    lo_client   TYPE REF TO if_web_http_client,
    lo_request  TYPE REF TO if_web_http_request,
    lo_response TYPE REF TO if_web_http_response,
    lv_csrf     TYPE string,
    lv_path     TYPE string,
    lv_delivery TYPE string.

*  TRY.

      "--------------------------------------------------
      " Create HTTP Client
      "--------------------------------------------------
      lo_client = cl_web_http_client_manager=>create_by_http_destination(
        cl_http_destination_provider=>create_by_url( lv_base_url ) ).

      "--------------------------------------------------
      " 1. FETCH CSRF TOKEN
      "--------------------------------------------------
      lo_request = lo_client->get_http_request( ).
      lo_request->set_uri_path(
        '/sap/opu/odata/sap/API_OUTBOUND_DELIVERY_SRV;v=0002'
      ).

      lo_request->set_header_fields( VALUE #(
        ( name = 'Accept' value = 'application/json' )
        ( name = 'x-csrf-token' value = 'fetch' )
        ( name = 'If-Match' value = '*' )
      ) ).

      lo_request->set_authorization_basic(
        i_username = 'ZSALES_AUTOMATION'
        i_password = 'iTTMLbE\)+pBCz[%k[42~QVeiBcp)=h[<YL5>N~J' ).


      lo_response = lo_client->execute( if_web_http_client=>get ).
      lv_csrf = lo_response->get_header_field( 'x-csrf-token' ).

      IF lv_csrf IS INITIAL.
*        io_out->write( 'CSRF token not received' ).
        RETURN.
      ENDIF.

      "--------------------------------------------------
      " 2. READ DELIVERY NUMBER
      "--------------------------------------------------
      DATA: lv_prev_delivery TYPE string.

SORT lt_sheet_data BY deliverydocument.
CLEAR lv_prev_delivery.

LOOP AT lt_sheet_data INTO DATA(ls_pgi).

  " Skip empty delivery
  IF ls_pgi-deliverydocument IS INITIAL.
    CONTINUE.
  ENDIF.

  " Avoid duplicate PGI for same delivery
  IF ls_pgi-deliverydocument = lv_prev_delivery.
    CONTINUE.
  ENDIF.

  lv_prev_delivery = ls_pgi-deliverydocument.
  lv_delivery      = ls_pgi-deliverydocument.




      "--------------------------------------------------
      " 3. POST → PGI (Dynamic)
      "--------------------------------------------------
      lv_path =
        |/sap/opu/odata/sap/API_OUTBOUND_DELIVERY_SRV;v=0002/|
        && |PostGoodsIssue?DeliveryDocument='{ lv_delivery }'|.

      lo_request = lo_client->get_http_request( ).
      lo_request->set_uri_path( lv_path ).

      lo_request->set_header_fields( VALUE #(
        ( name = 'Accept' value = 'application/json' )
        ( name = 'x-csrf-token' value = lv_csrf )
        ( name = 'If-Match' value = '*' )
      ) ).

      lo_request->set_authorization_basic(
       i_username = 'ZSALES_AUTOMATION'
        i_password = 'iTTMLbE\)+pBCz[%k[42~QVeiBcp)=h[<YL5>N~J' ).



      lo_response = lo_client->execute( if_web_http_client=>post ).

"code by smriti
READ TABLE gt_result INTO ls_res
     WITH TABLE KEY salesorder = ls_pgi-salesorder.

IF sy-subrc = 0.
  ls_res-message = |SO { ls_pgi-salesorder }, DN { ls_res-delivery }, PGI done|.
  MODIFY table gt_result FROM ls_res.
ENDIF.
"end smriti

ENDLOOP.
ENDMETHOD.


METHOD create_billing_document.

  DATA:
    lv_base_url TYPE string,
    lo_client   TYPE REF TO if_web_http_client,
    lo_request  TYPE REF TO if_web_http_request,
    lo_response TYPE REF TO if_web_http_response,
    lv_csrf     TYPE string,
    lv_payload  TYPE string,
    lv_json     TYPE string,
 lv_delivery TYPE string,
    lv_part1    TYPE string,
    lv_part2    TYPE string,
    lv_billing  TYPE string.

  "------------------------------------------------------------
  " Billing API Base URL (V4)
  "------------------------------------------------------------
  lv_base_url =
    'https://my431616-api.s4hana.cloud.sap'.

  "------------------------------------------------------------
  " Step 1: HTTP Client + CSRF Token
  "------------------------------------------------------------
  lo_client = cl_web_http_client_manager=>create_by_http_destination(
    cl_http_destination_provider=>create_by_url( lv_base_url ) ).

  lo_request = lo_client->get_http_request( ).
  lo_request->set_uri_path(
    '/sap/opu/odata4/sap/api_billingdocument/srvd_a2x/sap/billingdocument/0001/BillingDocument'
  ).

  lo_request->set_header_fields( VALUE #(
    ( name = 'Accept'       value = 'application/json' )
    ( name = 'x-csrf-token' value = 'fetch' )

  ) ).

  lo_request->set_authorization_basic(
    i_username = 'ZSALES_AUTOMATION'
        i_password = 'iTTMLbE\)+pBCz[%k[42~QVeiBcp)=h[<YL5>N~J' ).



  lo_response = lo_client->execute( if_web_http_client=>get ).
  lv_csrf = lo_response->get_header_field( 'x-csrf-token' ).

  IF lv_csrf IS INITIAL.
*    io_out->write( 'CSRF token not received for Billing' ).
    RETURN.
  ENDIF.


    DATA: lv_prev_delivery TYPE string.

SORT lt_sheet_data BY deliverydocument.
CLEAR lv_prev_delivery.

LOOP AT lt_sheet_data INTO DATA(ls_pgi).

  " Skip empty delivery
  IF ls_pgi-deliverydocument IS INITIAL.
    CONTINUE.
  ENDIF.

  " Avoid duplicate PGI for same delivery
  IF ls_pgi-deliverydocument = lv_prev_delivery.
    CONTINUE.
  ENDIF.

  lv_prev_delivery = ls_pgi-deliverydocument.
  lv_delivery      = ls_pgi-deliverydocument.



*  CONCATENATE
*    '{'
*    '"_Reference": ['
*      '{ "SDDocument": '{ lv_delivery }' }'
*    ']'
*    '}'
*  INTO lv_payload.

CONCATENATE
  '{'
  '"_Reference": ['
  '{ "SDDocument": "' lv_delivery '" }'
  ']'
  '}'
INTO lv_payload.

  "------------------------------------------------------------
  " Step 3: POST → CREATE BILLING DOCUMENT
  "------------------------------------------------------------
  lo_request = lo_client->get_http_request( ).
  lo_request->set_uri_path(
    '/sap/opu/odata4/sap/api_billingdocument/srvd_a2x/sap/billingdocument/0001/' &&
    'BillingDocument/SAP__self.CreateFromSDDocument'
  ).

  lo_request->set_header_fields( VALUE #(
    ( name = 'Accept'       value = 'application/json' )
    ( name = 'Content-Type' value = 'application/json' )
    ( name = 'x-csrf-token' value = lv_csrf )
  ) ).

  lo_request->set_authorization_basic(
   i_username = 'ZSALES_AUTOMATION'
        i_password = 'iTTMLbE\)+pBCz[%k[42~QVeiBcp)=h[<YL5>N~J' ).



  lo_request->set_text( lv_payload ).
  lo_response = lo_client->execute( if_web_http_client=>post ).

  "------------------------------------------------------------
  " Step 4: Parse Billing Document Number (same SPLIT logic)
  "------------------------------------------------------------
  lv_json = lo_response->get_text( ).

  SPLIT lv_json AT '"BillingDocument":"' INTO lv_part1 lv_part2.
  SPLIT lv_part2 AT '"' INTO lv_billing DATA(lv_dummy).

READ TABLE gt_result INTO ls_res
     WITH TABLE KEY salesorder = ls_pgi-salesorder.

IF sy-subrc = 0.
  ls_res-invoice = lv_billing.
  ls_res-message =
    |SO { ls_pgi-salesorder }, DN { ls_res-delivery }, PGI, INV { lv_billing }|.
  MODIFY table gt_result FROM ls_res.
ENDIF.


ENDLOOP.
ENDMETHOD.

*        gv_username = 'ZSALES_USER'.
*        gv_password = '7#&5TJVx%yf<VS6jHQ\ykR~i3+#rJlZ(k6k=~k)c'.
*        create_sales_orders(  ).



  METHOD excelupload.
*   TYPES : BEGIN OF ty_sheet_data,
*              id                  TYPE zrk_r_lib_listings-id,
*              title               TYPE zrk_r_lib_listings-title,
*              type                TYPE zrk_r_lib_listings-Type,
*              author              TYPE zrk_r_lib_listings-author,
*              PublisherStudio     TYPE zrk_r_lib_listings-PublisherStudio,
*              IsbnEan             TYPE zrk_r_lib_listings-IsbnEan,
*              LanguageCode        TYPE zrk_r_lib_listings-LanguageCode,
*              PublicationYear     TYPE zrk_r_lib_listings-PublicationYear,
*              description         TYPE zrk_r_lib_listings-Description,
*              Totalcopies         TYPE zrk_r_lib_listings-Totalcopies,
*              AvailableCopies     TYPE zrk_r_lib_listings-AvailableCopies,
*              LocationShelfID     TYPE zrk_r_lib_listings-LocationShelfID,
*              LendingDurationDays TYPE zrk_r_lib_listings-LendingDurationDays,
*              status              TYPE zrk_r_lib_listings-Status,
*            END OF ty_sheet_data.

    DATA lv_file_content   TYPE xstring.
*    DATA lt_sheet_data     TYPE STANDARD TABLE OF ty_sheet_data.
   DATA lt_listing_create TYPE TABLE FOR CREATE zcds_i_emp.
*    DATA lS_listing_create TYPE LINE OF lt_listing_create.

*    DELETE ztab_emp.
DATA lt_delete TYPE TABLE FOR DELETE zcds_i_emp.

" IDs jo delete karne hain
select saleorder , saleordermessgage
  from ztab_emp
into table @data(lt_data123).
.
LOOP AT lt_data123 INTO DATA(ls_data).
  APPEND VALUE #(
    saleorder = ls_data-saleorder
    saleordermessgage   = ls_data-saleordermessgage
"    Message = ls_data-message
  ) TO lt_delete.
ENDLOOP.

MODIFY ENTITIES OF zcds_i_emp IN LOCAL MODE
  ENTITY zcds_i_emp
  DELETE FROM lt_delete
  FAILED DATA(lt_failed).

IF lt_failed IS NOT INITIAL.
  " debug here
ENDIF.


    lv_file_content = VALUE #( keys[ 1 ]-%param-_streamproperties-StreamProperty OPTIONAL ).

    " Error handling in case file content is initial

    DATA(lo_document) = xco_cp_xlsx=>document->for_file_content( lv_file_content )->read_access( ).

    DATA(lo_worksheet) = lo_document->get_workbook( )->worksheet->at_position( 1 ).

    DATA(o_sel_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
      )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )  " Start reading from Column A
      )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'L' )   " End reading at Column N
      )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 2 )    " *** Start reading from ROW 2 to skip the header ***
      )->get_pattern( ).

    lo_worksheet->select( o_sel_pattern
                                     )->row_stream(
                                     )->operation->write_to( REF #( lt_sheet_data )
                                     )->set_value_transformation(
                                         xco_cp_xlsx_read_access=>value_transformation->string_value
                                     )->execute( ).

*    lt_listing_create = CORRESPONDING #( lt_sheet_data ).
*lt_listing_create = CORRESPONDING #(
*  lt_sheet_data
*  MAPPING
*DocumentNumber = id
*    DocumentTYpe = salesordertype
*    Message = salesorganization
*
*).

      gv_username = 'ZSALES_AUTOMATION'.
gv_password = 'iTTMLbE\)+pBCz[%k[42~QVeiBcp)=h[<YL5>N~J'.

create_sales_orders(  ).

" ✅ YAHAN RAKHO — EXACT YAHAN
*CLEAR lt_listing_create.
*
*LOOP AT lt_sheet_data INTO DATA(ls_sheet).
*  IF ls_sheet-salesorder IS NOT INITIAL.
*    APPEND VALUE #(
*      DocumentNumber = ls_sheet-salesorder
*      DocumentType   = ls_sheet-salesordertype
*      Message        = 'Success'
*    ) TO lt_listing_create.
*  ENDIF.
*ENDLOOP.

create_delivery_document(  ).
post_goods_issue(  ).
create_billing_document(  ).

" ✅ RAP CREATE – data ab ready hai
*MODIFY ENTITIES OF zcds_i_emp IN LOCAL MODE
*  ENTITY zcds_i_emp
*  CREATE AUTO FILL CID FIELDS
*    ( DocumentNumber DocumentTYpe Message )
*  WITH lt_listing_create
*  MAPPED DATA(lt_mapped)
*  REPORTED DATA(lt_reported)
*  FAILED DATA(lt_failed1).
*    " Communicate the messages to UI - not in scope of this demo
*    IF lt_failed1 IS INITIAL.
*      APPEND VALUE #( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success
*                                                    text     = 'Listings have been uploaded - please refresh the list!!' ) )
*             TO reported-zcds_i_emp.
*    ENDIF.


"code by smriti

LOOP AT gt_result INTO ls_res.
  APPEND VALUE #(
    saleorder   = ls_res-salesorder
      saleordermessgage   = 'Success'
    deliverydocument = ls_res-delivery
    deliverydocumentmessage        = 'Success'
    pgidonestatus    = 'Success'
  billingdocument =  ls_res-invoice
  billingdocumentmessage = 'Success'
  ) TO lt_listing_create.
ENDLOOP.


mODIFY ENTITIES OF zcds_i_emp IN LOCAL MODE
    ENTITY zcds_i_emp
    CREATE AUTO FILL CID FIELDS
      (
       saleorder
   saleordermessgage
  deliverydocument
  deliverydocumentmessage
  pgidonestatus
  billingdocument
  billingdocumentmessage




       )
    WITH lt_listing_create
    FAILED DATA(lt_failed1).


  DATA: lv_salesorder TYPE string,
        lv_delivery   TYPE string.






  ENDMETHOD.

  METHOD get_global_authorizations.

  ENDMETHOD.

  METHOD get_instance_authorizations.

  ENDMETHOD.

ENDCLASS.
