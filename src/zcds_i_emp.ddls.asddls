@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View for EMP H'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Zcds_I_Emp as select from ztab_emp
{

  key saleorder as Saleorder,
 key saleordermessgage as Saleordermessgage,
deliverydocument as Deliverydocument,
deliverydocumentmessage as Deliverydocumentmessage,
pgidonestatus as Pgidonestatus,
billingdocument as Billingdocument,
billingdocumentmessage as Billingdocumentmessage
   
    
    
}
