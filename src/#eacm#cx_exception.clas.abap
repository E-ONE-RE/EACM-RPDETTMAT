CLASS /eacm/cx_exception DEFINITION
  PUBLIC
  INHERITING FROM cx_static_check
  FINAL
  CREATE PUBLIC.

*"* public components of class CX_ABAP_TEMPLATE_PARSE_ERROR
*"* do not include other source files here!!!
  PUBLIC SECTION.

    DATA text TYPE string.
    DATA longtext TYPE string.

    METHODS constructor
      IMPORTING
        !textid     LIKE textid OPTIONAL
        !previous   LIKE previous OPTIONAL
        text        TYPE string OPTIONAL
        long        TYPE string OPTIONAL.

    METHODS if_message~get_text
        REDEFINITION.

    METHODS if_message~get_longtext
        REDEFINITION.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS /EACM/CX_EXCEPTION IMPLEMENTATION.


  METHOD constructor ##ADT_SUPPRESS_GENERATION.
    super->constructor( textid   = textid
                        previous = previous ).
    me->text = text.
    me->longtext = long.
  ENDMETHOD.


  METHOD if_message~get_text.
    result = text.
  ENDMETHOD.


  METHOD if_message~get_longtext.
    result = longtext.
  ENDMETHOD.
ENDCLASS.
