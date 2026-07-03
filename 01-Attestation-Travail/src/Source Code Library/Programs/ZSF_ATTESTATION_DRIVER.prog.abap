*&---------------------------------------------------------------------*
*& Report ZSF_ATTESTATION_DRIVER
*&---------------------------------------------------------------------*
*& Projet 01 - Attestation de travail (SmartForm ZSF_ATTESTATION)
*&
*& LE pattern driver a connaitre par coeur :
*&   1. SSF_FUNCTION_MODULE_NAME : retrouve le FM genere du form
*&      (son nom /1BCDWB/SF000000xx change d'un systeme a l'autre,
*&       il ne faut JAMAIS le coder en dur)
*&   2. Remplissage des donnees de l'interface
*&   3. CALL FUNCTION du FM genere + gestion des exceptions
*&---------------------------------------------------------------------*
REPORT zsf_attestation_driver.

CONSTANTS gc_formname TYPE tdsfname VALUE 'ZSF_ATTESTATION'.

" Ecran de selection : les donnees de l'attestation
PARAMETERS:
  p_nom   TYPE zsat_attestation-nom_salarie LOWER CASE
          DEFAULT 'Osama JAMMI' OBLIGATORY,
  p_fonc  TYPE zsat_attestation-fonction LOWER CASE
          DEFAULT 'Consultant technique SAP',
  p_embch TYPE zsat_attestation-date_embauche DEFAULT '20240901',
  p_langu TYPE sylangu DEFAULT 'F',
  p_prev  AS CHECKBOX DEFAULT 'X'.   " apercu avant impression

DATA: gv_fm_name TYPE rs38l_fnam,
      gs_att     TYPE zsat_attestation,
      gs_control TYPE ssfctrlop,
      gs_options TYPE ssfcompop.

START-OF-SELECTION.
  PERFORM remplir_donnees.
  PERFORM imprimer.


*&---------------------------------------------------------------------*
*& Remplissage de la structure passee au formulaire
*&---------------------------------------------------------------------*
FORM remplir_donnees.
  gs_att-nom_salarie   = p_nom.
  gs_att-fonction      = p_fonc.
  gs_att-date_embauche = p_embch.
  gs_att-societe       = 'DivNet Solutions'.
  gs_att-ville         = 'Tanger'.
  gs_att-date_edition  = sy-datum.
  gs_att-signataire    = 'Le Directeur des Ressources Humaines'.

  PERFORM date_en_lettres USING sy-datum CHANGING gs_att-date_lettres.
ENDFORM.


*&---------------------------------------------------------------------*
*& "2 juillet 2026" : noms de mois lus dans T247 (table standard,
*& dependante de la langue de connexion)
*&---------------------------------------------------------------------*
FORM date_en_lettres USING    iv_date   TYPE d
                     CHANGING cv_lettres TYPE zsat_attestation-date_lettres.
  DATA lv_mnr TYPE t247-mnr.

  lv_mnr = iv_date+4(2).
  SELECT SINGLE ltx FROM t247
    INTO @DATA(lv_mois)
    WHERE spras = @sy-langu
      AND mnr   = @lv_mnr.
  IF sy-subrc <> 0.
    lv_mois = iv_date+4(2).
  ENDIF.

  " +6(2) = jour, (4) = annee ; le CONV enleve le zero de tete du jour
  cv_lettres = |{ CONV i( iv_date+6(2) ) } { lv_mois } { iv_date(4) }|.
ENDFORM.


*&---------------------------------------------------------------------*
*& Appel du SmartForm
*&---------------------------------------------------------------------*
FORM imprimer.

  " ---- 1) retrouver le nom du FM genere -----------------------------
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

  " ---- 2) parametres de controle et d'impression --------------------
  gs_control-no_dialog = abap_true.      " pas de popup imprimante
  gs_control-preview   = p_prev.         " apercu ecran
  gs_control-langu     = p_langu.        " langue du formulaire (test SE63)

  gs_options-tddest    = 'LP01'.         " peripherique de sortie
  gs_options-tdnoprev  = COND #( WHEN p_prev = abap_true
                                 THEN abap_false ELSE abap_true ).

  " ---- 3) appel du FM genere ----------------------------------------
  " NB : le parametre IS_ATT doit exister tel quel dans l'interface
  " du formulaire (onglet Form Interface -> Import).
  CALL FUNCTION gv_fm_name
    EXPORTING
      control_parameters = gs_control
      output_options     = gs_options
      user_settings      = space          " ignorer les reglages user
      is_att             = gs_att
    EXCEPTIONS
      formatting_error   = 1
      internal_error     = 2
      send_error         = 3
      user_canceled      = 4
      OTHERS             = 5.

  CASE sy-subrc.
    WHEN 0.
      MESSAGE 'Attestation generee' TYPE 'S'.
    WHEN 4.
      MESSAGE 'Impression annulee par l''utilisateur' TYPE 'S'
              DISPLAY LIKE 'W'.
    WHEN OTHERS.
      MESSAGE |Erreur formulaire (subrc { sy-subrc })| TYPE 'E'.
  ENDCASE.

ENDFORM.
