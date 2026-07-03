*&---------------------------------------------------------------------*
*& Report ZAF_FICHE_INTERV_DRIVER
*&---------------------------------------------------------------------*
*& Projet 06 - Generation de la fiche d'intervention INTERACTIVE
*& (Adobe Form ZAF_FICHE_INTERVENTION, interface ZAFI_FICHE_INTERVENTION)
*&
*& Pattern driver Adobe, a comparer au pattern SmartForms :
*&   FP_FUNCTION_MODULE_NAME  (~ SSF_FUNCTION_MODULE_NAME)
*&   FP_JOB_OPEN              (ouvre le job vers l'ADS)
*&   CALL FUNCTION <fm genere> avec /1BCDWB/DOCPARAMS
*&        -> DOCPARAMS-FILLABLE = 'X'  ==> PDF REMPLISSABLE (interactif)
*&   FP_JOB_CLOSE
*& Prerequis : ADS configure (test : report FP_TEST_00).
*&---------------------------------------------------------------------*
REPORT zaf_fiche_interv_driver.

CONSTANTS gc_formname TYPE fpname VALUE 'ZAF_FICHE_INTERVENTION'.

PARAMETERS:
  p_chauf TYPE zsfi_intervention-chauffeur LOWER CASE
          DEFAULT 'Mohammed EL AMRANI',
  p_vehic TYPE zsfi_intervention-vehicule DEFAULT '12345-A-6',
  p_file  TYPE string LOWER CASE DEFAULT 'C:\temp\fiche_intervention.pdf'.

DATA: gv_fm_name TYPE rs38l_fnam,
      gs_interv  TYPE zsfi_intervention,
      gs_outpar  TYPE sfpoutputparams,   " parametres du job ADS
      gs_docpar  TYPE sfpdocparams,      " parametres du document
      gs_output  TYPE fpformoutput.      " en sortie : le PDF (xstring)

START-OF-SELECTION.
  PERFORM remplir_donnees.
  PERFORM generer_pdf.
  PERFORM telecharger_pdf.


*&---------------------------------------------------------------------*
*& Pre-remplissage : ce que le dispatcheur connait deja.
*& Le reste (type, description, duree...) sera saisi PAR LE CHAUFFEUR
*& directement dans le PDF.
*&---------------------------------------------------------------------*
FORM remplir_donnees.
  gs_interv-numero_fiche = |FI{ sy-datum }{ sy-uzeit(4) }|.
  gs_interv-chauffeur    = p_chauf.
  gs_interv-vehicule     = p_vehic.
  gs_interv-date_interv  = sy-datum.
ENDFORM.


*&---------------------------------------------------------------------*
FORM generer_pdf.

  " ---- 1) nom du FM genere -------------------------------------------
  CALL FUNCTION 'FP_FUNCTION_MODULE_NAME'
    EXPORTING
      i_name     = gc_formname
    IMPORTING
      e_funcname = gv_fm_name.

  " ---- 2) ouverture du job ADS ---------------------------------------
  gs_outpar-nodialog = abap_true.   " pas de popup d'impression
  gs_outpar-getpdf   = abap_true.   " le PDF revient au programme

  CALL FUNCTION 'FP_JOB_OPEN'
    CHANGING
      ie_outputparams = gs_outpar
    EXCEPTIONS
      cancel          = 1
      usage_error     = 2
      system_error    = 3
      internal_error  = 4
      OTHERS          = 5.
  IF sy-subrc <> 0.
    MESSAGE 'FP_JOB_OPEN en erreur (ADS configure ? cf. FP_TEST_00)' TYPE 'E'.
  ENDIF.

  " ---- 3) appel du FM genere : FILLABLE = la ligne qui change tout ---
  gs_docpar-langu    = 'F'.
  gs_docpar-fillable = abap_true.   " PDF interactif (necessite form DYNAMIQUE)

  CALL FUNCTION gv_fm_name
    EXPORTING
      /1bcdwb/docparams  = gs_docpar
      is_intervention    = gs_interv
    IMPORTING
      /1bcdwb/formoutput = gs_output
    EXCEPTIONS
      usage_error        = 1
      system_error       = 2
      internal_error     = 3
      OTHERS             = 4.
  IF sy-subrc <> 0.
    " ne pas laisser le job ouvert en cas d'erreur
    CALL FUNCTION 'FP_JOB_CLOSE'
      EXCEPTIONS
        OTHERS = 0.
    MESSAGE |Erreur de rendu Adobe (subrc { sy-subrc })| TYPE 'E'.
  ENDIF.

  " ---- 4) fermeture du job -------------------------------------------
  CALL FUNCTION 'FP_JOB_CLOSE'
    EXCEPTIONS
      usage_error    = 1
      system_error   = 2
      internal_error = 3
      OTHERS         = 4.
  IF sy-subrc <> 0.
    MESSAGE 'FP_JOB_CLOSE en erreur' TYPE 'E'.
  ENDIF.

ENDFORM.


*&---------------------------------------------------------------------*
*& xstring -> fichier local (a envoyer au chauffeur par mail dans un
*& vrai flux ; ici : telechargement pour la demo)
*&---------------------------------------------------------------------*
FORM telecharger_pdf.

  DATA(lv_taille) = xstrlen( gs_output-pdf ).
  IF lv_taille = 0.
    MESSAGE 'Aucun PDF recu de l''ADS' TYPE 'E'.
  ENDIF.

  DATA(lt_solix) = cl_bcs_convert=>xstring_to_solix( gs_output-pdf ).

  CALL FUNCTION 'GUI_DOWNLOAD'
    EXPORTING
      bin_filesize = lv_taille
      filename     = p_file
      filetype     = 'BIN'
    TABLES
      data_tab     = lt_solix
    EXCEPTIONS
      OTHERS       = 1.
  IF sy-subrc = 0.
    MESSAGE |PDF remplissable genere : { p_file }| TYPE 'S'.
  ELSE.
    MESSAGE 'Echec ecriture du fichier local' TYPE 'E'.
  ENDIF.

ENDFORM.
