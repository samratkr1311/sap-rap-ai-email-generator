CLASS lhc_Email DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Email RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Email RESULT result.

    METHODS Email_Text FOR MODIFY
      IMPORTING keys FOR ACTION Email~Email_Text RESULT result.

    METHODS copy_email_to_subject FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Email~copy_email_to_subject.

ENDCLASS.

CLASS lhc_Email IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD Email_Text.

    DATA : lv_prompt   TYPE string,
           lo_http     TYPE REF TO if_http_destination,
           lo_client   TYPE REF TO if_web_http_client,
           lo_request  TYPE REF TO if_web_http_request,
           lo_response TYPE REF TO if_web_http_response,
           lv_output   TYPE string,
           lv_response TYPE string.



    DATA: lv_json    TYPE string,
          lv_ai_text TYPE string.

    TYPES: BEGIN OF ty_message,
             role    TYPE string,
             content TYPE string,
           END OF ty_message.

    TYPES: BEGIN OF ty_choice,
             index   TYPE i,
             message TYPE ty_message,
           END OF ty_choice.

    TYPES: tt_choice TYPE STANDARD TABLE OF ty_choice WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_response,
             id      TYPE string,
             object  TYPE string,
             created TYPE i,
             model   TYPE string,
             choices TYPE tt_choice,
           END OF ty_response.

    DATA: ls_response TYPE ty_response.

    DATA: lt_update2 TYPE TABLE FOR UPDATE zai_email_proj.


    READ ENTITIES OF zai_email_proj
    ENTITY Email
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_data2).


    LOOP AT lt_data2 INTO DATA(ls_data2).

*  2) Build the prompt that we will send to OPen AI.

      lv_prompt = |Generate a professional email notification from the details below.\n|.
      lv_prompt = lv_prompt && |Email Type: { ls_data2-AiEmailSubject }\n|  .
      lv_prompt = lv_prompt && |Email Tone: { ls_data2-EmailTone }\n|.
      lv_prompt = lv_prompt && |Email Subject: { ls_data2-Subject }\n|.
      lv_prompt = lv_prompt && |Priority: { ls_data2-Priority }\n|.
      lv_prompt = lv_prompt && |PO Number: { ls_data2-PoNumber }\n|.
      lv_prompt = lv_prompt && |Delivery Date : { ls_data2-DeliveryDate }\n|.
      lv_prompt = lv_prompt && |Sender Email: { ls_data2-Email }\n| .
      lv_prompt = lv_prompt && |Email Signature: { ls_data2-Signature }\n| .

      lv_prompt = lv_prompt && |Write an  concise professional email including: Email Type Emial Tone EMail Subject Priority PO Number Delivery Date Email. |.


      REPLACE ALL OCCURRENCES OF '"' IN lv_prompt WITH '\"'.
      REPLACE ALL OCCURRENCES OF '\' IN lv_prompt WITH '\\'.
      REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>newline IN lv_prompt WITH '\n'.




      TRY.
          lo_client = cl_web_http_client_manager=>create_by_http_destination( lo_http ).
        CATCH cx_web_http_client_error.
          "handle exception
      ENDTRY.


      lo_request = lo_client->get_http_request(  ).

      lo_request->set_header_fields( VALUE #(
               ( name = 'Content-Type' value = 'application/json' )
        ) ).


      DATA(lv_body) =
        '{' &&
          '"model":"gpt-4o-mini",' &&
          '"messages":[' &&
            '{' &&
              '"role":"user",' &&
              '"content":"'
                && lv_prompt &&
              '"}' &&
          ']}'.




      lo_request->set_text( lv_body ).

      TRY.
          lo_response = lo_client->execute( if_web_http_client=>post ).
        CATCH cx_web_http_client_error.
          "handle exception
      ENDTRY.

      lv_response = lo_response->get_text( ).


*Converting Jason To String
      lv_json = lo_response->get_text( ).

      /ui2/cl_json=>deserialize(
        EXPORTING
          json = lv_json
        CHANGING
          data = ls_response
      ).

      lv_ai_text = ls_response-choices[ 1 ]-message-content.
*Converting Jason To String

      APPEND VALUE #(
                  %tky = ls_data2-%tky
                  AiEmailBody = lv_ai_text   )  TO lt_update2.


*EMAIL

      TRY.
          DATA(lo_http2) = cl_http_destination_provider=>create_by_url(
                            i_url = '' ).
        CATCH cx_http_dest_provider_error.
          "handle exception
      ENDTRY.

      TRY.
          DATA(lo_client2) = cl_web_http_client_manager=>create_by_http_destination( lo_http ).
        CATCH cx_web_http_client_error.
          "handle exception
      ENDTRY.
      DATA(lo_request2) = lo_client->get_http_request( ).

      lo_request->set_header_fields( VALUE #(
          ( name = 'Content-Type' value = 'application/json' )
      ) ).


    ENDLOOP.


    MODIFY ENTITIES OF zai_email_proj
    ENTITY Email
    UPDATE FIELDS ( AiEmailBody )
    WITH lt_update2.


  ENDMETHOD.

*//*============================================================
*//*================ Determinition Logic.==========================

  METHOD copy_email_to_subject.
    DATA lt_update TYPE TABLE FOR UPDATE zai_email_proj.


    READ ENTITIES OF zai_email_proj
      ENTITY Email
      FIELDS ( EmailType Subject )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_data).

    LOOP AT lt_data INTO DATA(ls_data).

      SELECT SINGLE text FROM zai_email_edom
       WHERE Value = @ls_data-EmailType
       INTO @DATA(lt_text).

      IF sy-subrc = 0.

        APPEND VALUE #(
                    %tky = ls_data-%tky
                     AiEmailSubject = lt_text   )  TO lt_update.

      ENDIF.

    ENDLOOP.

    MODIFY ENTITIES OF zai_email_proj
    ENTITY Email
    UPDATE FIELDS ( AiEmailSubject )
    WITH lt_update.


  ENDMETHOD.
*//*============================================================
*//*================ Determinition Logic.==========================

ENDCLASS.
