*&---------------------------------------------------------------------*
*& Report ZSF_ETIQUETTE_DRIVER
*&---------------------------------------------------------------------*
*& Projet 04 - Etiquettes colis (SmartForm ZSF_ETIQUETTE)
*& Une etiquette par page (format A6 ou Z10X15) ; le saut de page est
*& gere DANS le formulaire (noeud COMMAND), pas dans le driver.
*&---------------------------------------------------------------------*
REPORT zsf_etiquette_driver.

CONSTANTS gc_formname TYPE tdsfname VALUE 'ZSF_ETIQUETTE'.

PARAMETERS p_nb TYPE i DEFAULT 5.          " nombre de colis de demo

DATA: gv_fm_name TYPE rs38l_fnam,
      gt_colis   TYPE STANDARD TABLE OF zset_colis WITH EMPTY KEY,
      gs_control TYPE ssfctrlop,
      gs_options TYPE ssfcompop.

START-OF-SELECTION.
  PERFORM remplir_donnees.
  PERFORM imprimer.


*&---------------------------------------------------------------------*
FORM remplir_donnees.

  DATA lv_num TYPE i.
  DO p_nb TIMES.
    lv_num = sy-index.
    APPEND VALUE zset_colis(
      numero_colis  = |COL{ sy-datum(4) }{ lv_num WIDTH = 6 PAD = '0' ALIGN = RIGHT }|
      destinataire  = |Client destinataire { lv_num }|
      adresse       = |{ lv_num * 3 } avenue des FAR|
      ville         = SWITCH #( lv_num MOD 3 WHEN 0 THEN 'Tanger'
                                             WHEN 1 THEN 'Rabat'
                                             ELSE 'Casablanca' )
      numero_voyage = 'VOY-0128'
      poids         = lv_num * '2.750'
      unite_poids   = 'KG' ) TO gt_colis.
  ENDDO.

ENDFORM.


*&---------------------------------------------------------------------*
FORM imprimer.

  CALL FUNCTION 'SSF_FUNCTION_MODULE_NAME'
    EXPORTING
      formname           = gc_formname
    IMPORTING
      fm_name            = gv_fm_name
    EXCEPTIONS
      no_form            = 1
      no_function_module = 2
      OTHERS             = 3.
  IF sy-subrc <> 0.
    MESSAGE |SmartForm { gc_formname } introuvable ou inactif| TYPE 'E'.
  ENDIF.

  gs_control-no_dialog = abap_true.
  gs_control-preview   = abap_true.
  gs_options-tddest    = 'LP01'.

  CALL FUNCTION gv_fm_name
    EXPORTING
      control_parameters = gs_control
      output_options     = gs_options
    TABLES
      gt_colis           = gt_colis
    EXCEPTIONS
      formatting_error   = 1
      internal_error     = 2
      send_error         = 3
      user_canceled      = 4
      OTHERS             = 5.
  IF sy-subrc <> 0.
    MESSAGE |Erreur formulaire (subrc { sy-subrc })| TYPE 'E'.
  ENDIF.

ENDFORM.
