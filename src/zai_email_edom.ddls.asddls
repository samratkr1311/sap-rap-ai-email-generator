@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Domain CDS'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZAI_EMAIL_EDOM
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T( p_domain_name: 'ZAI_EMAIL_EDOM'  )
{
  key domain_name,
  key value_position,
      @Semantics.language: true
  key language,
      value_low as Value,
      @Semantics.text: true
      text
}
