@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C View for EMP H'
@Metadata.ignorePropagatedAnnotations: true

@UI.headerInfo: {
    typeName: 'Sales Document',
    typeNamePlural: 'Sales Documents',
    title: { value: 'Saleorder' },
    description: { value: 'Saleordermessgage' }
}
define root view entity ZCDS_C_EMP
 provider contract transactional_query
  as projection on Zcds_I_Emp
{
//    key Saleorder,
//    Saleordermessgage,
//    Deliverydocument,
//    Deliverydocumentmessage,
//    Pgidonestatus,
//    Billingdocument,
//    Billingdocumentmessage
    
    
    
    @UI.lineItem: [{ position: 10, label: 'Sales Order' },
  { type:#FOR_ACTION , dataAction: 'ExcelUpload' , label: 'Upload Excel' }
  ]
  key Saleorder,
   
//
  @UI.lineItem: [{ position: 20, label: 'SaleOrder Messgage' }]
  key Saleordermessgage,
  

  @UI.lineItem: [{ position: 30, label: 'Delivery Document ' }]
  Deliverydocument,
  
  @UI.lineItem: [{ position: 40, label: 'Delivery Document Message' }]
  Deliverydocumentmessage,

  @UI.lineItem: [{ position: 45, label: 'PGI Status' }]
Pgidonestatus,

 @UI.lineItem: [{ position: 50, label: 'Billing Document' }]
Billingdocument,

@UI.lineItem: [{ position: 50, label: 'Billing Document Message' }]
Billingdocumentmessage

}



//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'C View for EMP H'
//@Metadata.ignorePropagatedAnnotations: true
//
//@UI.headerInfo: {
//    typeName: 'Sales Document',
//    typeNamePlural: 'Sales Documents',
//    title: { value: 'DocumentNumber' },
//    description: { value: 'DocumentType' }
//}
//
//define root view entity ZCDS_C_EMP
// provider contract transactional_query
//  as projection on Zcds_I_Emp
//{
//
//  @UI.lineItem: [{ position: 10, label: 'Document Number' },
//  { type:#FOR_ACTION , dataAction: 'ExcelUpload' , label: 'Upload Excel' }
//  ]
//  key DocumentNumber,
//   
////
//  @UI.lineItem: [{ position: 20, label: 'Document Type' }]
//  key DocumentTYpe,
//  
//
//  @UI.lineItem: [{ position: 30, label: 'Message' }]
//  Message,
//  
//  @UI.lineItem: [{ position: 40, label: 'DeliveryDocument' }]
//  DeliveryDocument,
//
//  @UI.lineItem: [{ position: 50, label: 'DeliveryDocumentMessage' }]
//DeliveryDocumentMessage
//

