@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZAI_EMAIL_PROJ
  provider contract transactional_query
  as projection on ZAI_EMAIL_CDS
{
  key Noteid,
      Email,
      EmailType,
      Subject,
      ItemNo,
      MaterialNo,
      PoNumber,
      DeliveryDate,
      CustomerName,
      ErrorIssue,
      EmailTone,
      PromptNotes,
      Priority,
      AiEmailSubject,
      AiEmailBody,
      AiPreview,
      Signature,
      CreatedBy,
      CreatedAt
}
