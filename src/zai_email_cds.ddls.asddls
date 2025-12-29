@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZAI_EMAIL_CDS
  as select from ztb_ai_email
{
  key noteid           as Noteid,
      email            as Email,
      email_type       as EmailType,
      subject          as Subject,
      item_no          as ItemNo,
      material_no      as MaterialNo,
      po_number        as PoNumber,
      delivery_date    as DeliveryDate,
      customer_name    as CustomerName,
      error_issue      as ErrorIssue,
      email_tone       as EmailTone,
      prompt_notes     as PromptNotes,
      priority         as Priority,
      ai_email_subject as AiEmailSubject,
      ai_email_body    as AiEmailBody,
      ai_preview       as AiPreview,
      signature        as Signature,
      created_by       as CreatedBy,
      created_at       as CreatedAt
}
