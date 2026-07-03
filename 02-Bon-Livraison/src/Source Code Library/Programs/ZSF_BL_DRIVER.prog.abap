*&---------------------------------------------------------------------*
*& Report ZSF_BL_DRIVER
*&---------------------------------------------------------------------*
*& Projet 02 - Bon de livraison (SmartForm ZSF_BON_LIVRAISON)
*&
*& Nouveautes par rapport au projet 01 :
*&  - une TABLE dans l'interface (GT_ITEMS)
*&  - recuperation de l'OTF (getotf) et conversion en PDF
*&    (CONVERT_OTF + GUI_DOWNLOAD) : la version ABAP de ce que faisait
*&    ton backend Java avec JasperReports sur /bl/imprimer
*&---------------------------------------------------------------------*
REPORT zsf_bl_driver.

CONSTANTS gc_formname TYPE tdsfname VALUE 'ZSF_BON_LIVRAISON'.

PARAMETERS:
  p_numbl TYPE zsbl_header-numero_bl DEFAULT 'BL2600042',
  p_pdf   AS CHECKBOX DEFAULT space,   " X = telecharger en PDF
  p_file  TYPE string LOWER CASE DEFAULT 'C:\temp\bon_livraison.pdf'.

DATA: gv_fm_name TYPE rs38l_fnam,
      gs_header  TYPE zsbl_header,
      gt_items   TYPE STANDARD TABLE OF zsbl_item WITH EMPTY KEY,
      gs_control TYPE ssfctrlop,
      gs_options TYPE ssfcompop,
      gs_result  TYPE ssfcrescl.        " en sortie : OTF + stats

START-OF-SELECTION.
  PERFORM remplir_donnees.
  PERFORM imprimer.


*&---------------------------------------------------------------------*
*& Donnees de demo (dans un vrai flux : SELECT sur LIKP/LIPS ou tes
*& tables voyage/livraison)
*&---------------------------------------------------------------------*
FORM remplir_donnees.
  gs_header = VALUE #( numero_bl      = p_numbl
                       date_bl        = sy-datum
                       client_nom     = 'STE ATLAS BATIMENT SARL'
                       client_adresse = 'Zone industrielle, lot 14'
                       client_ville   = 'Tanger'
                       voyage         = 'VOY-0128'
                       chauffeur      = 'Mohammed EL AMRANI'
                       vehicule       = '12345-A-6' ).

  gt_items = VALUE #(
    ( pos = '001' article = 'ART-CIM-025' designation = 'Ciment CPJ 45 sac 25kg'
      quantite = '120.000' unite = 'ST' )
    ( pos = '002' article = 'ART-FER-012' designation = 'Fer a beton HA12 barre 12m'
      quantite = '85.000'  unite = 'ST' )
    ( pos = '003' article = 'ART-BRQ-006' designation = 'Brique rouge 6 trous'
      quantite = '2500.000' unite = 'ST' )
    ( pos = '004' article = 'ART-SAB-001' designation = 'Sable de construction'
      quantite = '12.500'  unite = 'M3' ) ).
ENDFORM.


*&---------------------------------------------------------------------*
*& Impression / conversion PDF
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

  " getotf = X : le formulaire ne part pas au spool, il revient au
  " programme sous forme OTF -> convertible en PDF
  gs_control-no_dialog = abap_true.
  gs_control-preview   = COND #( WHEN p_pdf = abap_true
                                 THEN abap_false ELSE abap_true ).
  gs_control-getotf    = p_pdf.
  gs_options-tddest    = 'LP01'.

  CALL FUNCTION gv_fm_name
    EXPORTING
      control_parameters = gs_control
      output_options     = gs_options
      is_header          = gs_header
    IMPORTING
      job_output_info    = gs_result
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

  IF p_pdf = abap_true.
    PERFORM otf_vers_pdf.
  ENDIF.

ENDFORM.


*&---------------------------------------------------------------------*
*& OTF -> PDF -> fichier local
*&---------------------------------------------------------------------*
FORM otf_vers_pdf.

  DATA: lv_taille    TYPE i,
        lt_pdf_lignes TYPE STANDARD TABLE OF tline WITH EMPTY KEY.

  CALL FUNCTION 'CONVERT_OTF'
    EXPORTING
      format                = 'PDF'
    IMPORTING
      bin_filesize          = lv_taille
    TABLES
      otf                   = gs_result-otfdata
      lines                 = lt_pdf_lignes
    EXCEPTIONS
      err_max_linewidth     = 1
      err_format            = 2
      err_conv_not_possible = 3
      OTHERS                = 4.
  IF sy-subrc <> 0.
    MESSAGE 'Echec conversion OTF -> PDF' TYPE 'E'.
  ENDIF.

  CALL FUNCTION 'GUI_DOWNLOAD'
    EXPORTING
      bin_filesize            = lv_taille
      filename                = p_file
      filetype                = 'BIN'
    TABLES
      data_tab                = lt_pdf_lignes
    EXCEPTIONS
      file_write_error        = 1
      access_denied           = 5
      OTHERS                  = 22.
  IF sy-subrc = 0.
    MESSAGE |PDF genere : { p_file }| TYPE 'S'.
  ELSE.
    MESSAGE |Echec ecriture fichier (subrc { sy-subrc })| TYPE 'E'.
  ENDIF.

ENDFORM.
