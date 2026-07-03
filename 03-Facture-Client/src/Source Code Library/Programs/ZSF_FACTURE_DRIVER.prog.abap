*&---------------------------------------------------------------------*
*& Report ZSF_FACTURE_DRIVER
*&---------------------------------------------------------------------*
*& Projet 03 - Facture client (SmartForm ZSF_FACTURE)
*&
*& Genere assez de postes pour forcer le multi-pages et verifier :
*&  - page FIRST differente des pages NEXT
*&  - report de page (carry forward) via GV_REPORT (program lines)
*&  - totaux uniquement en fin de tableau
*& Regle enseignee ici : les CALCULS METIER (montants, TVA) se font
*& dans le driver ; le formulaire ne calcule que ce qui depend de la
*& pagination (le cumul de report).
*&---------------------------------------------------------------------*
REPORT zsf_facture_driver.

CONSTANTS gc_formname TYPE tdsfname VALUE 'ZSF_FACTURE'.

PARAMETERS:
  p_numfa  TYPE zsfa_header-numero_facture DEFAULT 'FA2600017',
  p_postes TYPE i DEFAULT 18,              " nb de postes (multi-pages)
  p_tva    TYPE zsfa_header-taux_tva DEFAULT '20.00'.

DATA: gv_fm_name TYPE rs38l_fnam,
      gs_header  TYPE zsfa_header,
      gt_items   TYPE STANDARD TABLE OF zsfa_item WITH EMPTY KEY,
      gs_control TYPE ssfctrlop,
      gs_options TYPE ssfcompop.

START-OF-SELECTION.
  PERFORM remplir_donnees.
  PERFORM calculer_totaux.
  PERFORM imprimer.


*&---------------------------------------------------------------------*
FORM remplir_donnees.

  gs_header = VALUE #( numero_facture      = p_numfa
                       date_facture        = sy-datum
                       client_nom          = 'STE ATLAS BATIMENT SARL'
                       client_adresse      = 'Zone industrielle, lot 14'
                       client_ville        = 'Tanger'
                       client_ice          = 'ICE001234567000089'
                       devise              = 'MAD'
                       taux_tva            = p_tva
                       conditions_paiement = 'Paiement a 60 jours fin de mois' ).

  " postes de demo generes en boucle (quantites/prix varies pour
  " rendre les sous-totaux lisibles)
  DATA lv_pos TYPE i.
  DO p_postes TIMES.
    lv_pos = sy-index.
    APPEND VALUE zsfa_item(
      pos           = lv_pos
      designation   = |Prestation / fourniture n° { lv_pos }|
      quantite      = lv_pos MOD 5 + 1
      unite         = 'ST'
      prix_unitaire = ( lv_pos MOD 7 + 1 ) * 150 ) TO gt_items.
  ENDDO.

ENDFORM.


*&---------------------------------------------------------------------*
*& Montant par poste + totaux d'en-tete : DANS LE DRIVER.
*&---------------------------------------------------------------------*
FORM calculer_totaux.

  LOOP AT gt_items ASSIGNING FIELD-SYMBOL(<ls_item>).
    <ls_item>-montant = <ls_item>-quantite * <ls_item>-prix_unitaire.
    gs_header-montant_ht = gs_header-montant_ht + <ls_item>-montant.
  ENDLOOP.

  gs_header-montant_tva = gs_header-montant_ht * gs_header-taux_tva / 100.
  gs_header-montant_ttc = gs_header-montant_ht + gs_header-montant_tva.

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
      is_header          = gs_header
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
