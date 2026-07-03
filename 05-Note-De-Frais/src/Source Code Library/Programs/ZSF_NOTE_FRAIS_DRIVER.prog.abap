*&---------------------------------------------------------------------*
*& Report ZSF_NOTE_FRAIS_DRIVER
*&---------------------------------------------------------------------*
*& Projet 05 - Note de frais (SmartForm ZSF_NOTE_FRAIS)
*& Lit les tables ZTEM_RAPORT / ZTEM_ITEM (memes definitions que ton
*& BO RAP sur BTP) et imprime la note selectionnee par son titre.
*& Prerequis : executer ZTEM_DATA_GEN_ONPREM une fois.
*&---------------------------------------------------------------------*
REPORT zsf_note_frais_driver.

CONSTANTS gc_formname TYPE tdsfname VALUE 'ZSF_NOTE_FRAIS'.

" recherche libre sur le titre (LIKE %...%)
PARAMETERS p_titre TYPE ztem_raport-report_title LOWER CASE
           DEFAULT 'Casablanca' OBLIGATORY.

DATA: gv_fm_name TYPE rs38l_fnam,
      gs_raport  TYPE ztem_raport,
      gt_items   TYPE STANDARD TABLE OF ztem_item WITH EMPTY KEY,
      gv_statut  TYPE c LENGTH 20,
      gs_control TYPE ssfctrlop,
      gs_options TYPE ssfcompop.

START-OF-SELECTION.
  PERFORM lire_donnees.
  PERFORM imprimer.


*&---------------------------------------------------------------------*
FORM lire_donnees.

  DATA(lv_motif) = |%{ p_titre }%|.

  SELECT SINGLE * FROM ztem_raport
    WHERE report_title LIKE @lv_motif
    INTO @gs_raport.
  IF sy-subrc <> 0.
    MESSAGE |Aucune note de frais dont le titre contient "{ p_titre }"| TYPE 'E'.
  ENDIF.

  SELECT * FROM ztem_item
    WHERE report_uuid = @gs_raport-report_uuid
    ORDER BY item_pos
    INTO TABLE @gt_items.

  " libelle du statut : fourni par le driver (le formulaire ne connait
  " que les codes ; l'Alternative du form gere seulement les couleurs)
  gv_statut = SWITCH #( gs_raport-status
                        WHEN 'D' THEN 'Brouillon'
                        WHEN 'S' THEN 'Soumise'
                        WHEN 'A' THEN 'Approuvee'
                        WHEN 'R' THEN 'Rejetee'
                        ELSE gs_raport-status ).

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
      is_raport          = gs_raport
      iv_statut_texte    = gv_statut
    TABLES
      gt_items           = gt_items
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
