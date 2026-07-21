*&---------------------------------------------------------------------*
*& Report Z_PRINT_ATTESTATION
*& Description : Programme Driver pour l'Attestation de Travail (Adobe Forms)
*&---------------------------------------------------------------------*
REPORT Z_PRINT_ATTESTATION.

*--- Déclarations ---*
DATA: fm_name         TYPE rs38l_fnam,
      fp_docparams    TYPE sfpdocparams,
      fp_outputparams TYPE sfpoutputparams.

*--- Écran de sélection ---*
PARAMETERS: p_pernr TYPE pa0001-pernr OBLIGATORY.

*--- Logique Principale ---*
START-OF-SELECTION.

  " 1. Récupération des données (Simulation)
  " Normalement, vous feriez un SELECT sur PA0001 et PA0002 ici.

  " 2. Configuration de la sortie Adobe Forms
  fp_outputparams-connection = 'ADS'. " Utiliser le serveur Adobe Document Services
  " fp_outputparams-preview = 'X'. " Pour forcer l'aperçu avant impression

  " 3. Ouverture du Job d'impression
  CALL FUNCTION 'FP_JOB_OPEN'
    CHANGING
      ie_outputparams = fp_outputparams
    EXCEPTIONS
      cancel          = 1
      usage_error     = 2
      system_error    = 3
      internal_error  = 4
      OTHERS          = 5.
  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
      WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

  " 4. Récupération du nom du module fonction généré
  CALL FUNCTION 'FP_FUNCTION_MODULE_NAME'
    EXPORTING
      i_name     = 'ZAF_ATTESTATION' " Remplacez par le nom de votre formulaire
    IMPORTING
      e_funcname = fm_name.

  " 5. Appel du Formulaire (Module Fonction)
  CALL FUNCTION fm_name
    EXPORTING
      /1bcdwb/docparams  = fp_docparams
      iv_pernr           = p_pernr " Paramètre de votre interface
    EXCEPTIONS
      usage_error        = 1
      system_error       = 2
      internal_error     = 3
      OTHERS             = 4.

  " 6. Fermeture du Job d'impression
  CALL FUNCTION 'FP_JOB_CLOSE'
    EXCEPTIONS
      usage_error    = 1
      system_error   = 2
      internal_error = 3
      OTHERS         = 4.
