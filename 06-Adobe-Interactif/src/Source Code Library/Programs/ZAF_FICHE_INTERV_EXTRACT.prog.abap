*&---------------------------------------------------------------------*
*& Report ZAF_FICHE_INTERV_EXTRACT
*&---------------------------------------------------------------------*
*& Projet 06 - EXTRACTION des donnees saisies dans le PDF interactif.
*&
*& Le chauffeur a rempli la fiche dans Adobe Reader et l'a renvoyee.
*& Ce programme :
*&   1. charge le PDF rempli depuis le poste
*&   2. le passe a l'ADS via CL_FP_PDF_OBJECT (set_extractdata)
*&   3. recupere le XML des donnees et l'affiche champ par champ
*& Dans un vrai flux : le XML alimenterait une table Z / un BO RAP
*& (creation automatique de l'intervention en base).
*&---------------------------------------------------------------------*
REPORT zaf_fiche_interv_extract.

START-OF-SELECTION.
  PERFORM extraire.


FORM extraire.

  DATA: lt_fichiers TYPE filetable,
        lv_rc       TYPE i,
        lt_solix    TYPE solix_tab,
        lv_longueur TYPE i.

  " ---- 1) choisir et charger le PDF rempli ---------------------------
  cl_gui_frontend_services=>file_open_dialog(
    EXPORTING
      window_title      = 'Choisir la fiche PDF remplie'
      default_extension = 'pdf'
      file_filter       = 'PDF (*.pdf)|*.pdf'
    CHANGING
      file_table        = lt_fichiers
      rc                = lv_rc
    EXCEPTIONS
      OTHERS            = 1 ).
  IF sy-subrc <> 0 OR lt_fichiers IS INITIAL.
    MESSAGE 'Aucun fichier choisi' TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.

  DATA(lv_fichier) = CONV string( lt_fichiers[ 1 ]-filename ).

  CALL FUNCTION 'GUI_UPLOAD'
    EXPORTING
      filename   = lv_fichier
      filetype   = 'BIN'
    IMPORTING
      filelength = lv_longueur
    TABLES
      data_tab   = lt_solix
    EXCEPTIONS
      OTHERS     = 1.
  IF sy-subrc <> 0.
    MESSAGE 'Echec lecture du fichier' TYPE 'E'.
  ENDIF.

  DATA(lv_pdf) = cl_bcs_convert=>solix_to_xstring( it_solix = lt_solix
                                                   iv_size  = lv_longueur ).

  " ---- 2) extraction des donnees via l'ADS ---------------------------
  DATA lv_xml TYPE xstring.

  TRY.
      DATA(lo_pdfobj) = cl_fp=>get_reference( )->create_pdf_object(
                          connection = 'ADS' ).
      lo_pdfobj->set_document( pdfdata = lv_pdf ).
      lo_pdfobj->set_extractdata( ).
      lo_pdfobj->execute( ).
      lo_pdfobj->get_data( IMPORTING formdata = lv_xml ).
    CATCH cx_fp_runtime_internal
          cx_fp_runtime_system
          cx_fp_runtime_usage INTO DATA(lx_fp).
      MESSAGE |Erreur ADS : { lx_fp->get_text( ) }| TYPE 'E'.
  ENDTRY.

  " ---- 3) affichage champ par champ (parsing sXML generique) ---------
  WRITE: / 'Donnees extraites de la fiche :', /.

  DATA lv_element TYPE string.
  TRY.
      DATA(lo_reader) = cl_sxml_string_reader=>create( lv_xml ).
      DO.
        DATA(lo_node) = lo_reader->read_next_node( ).
        IF lo_node IS INITIAL.
          EXIT.
        ENDIF.
        CASE lo_node->type.
          WHEN if_sxml_node=>co_nt_element_open.
            lv_element = CAST if_sxml_open_element( lo_node )->qname-name.
          WHEN if_sxml_node=>co_nt_value.
            DATA(lv_valeur) = CAST if_sxml_value_node( lo_node )->get_value( ).
            WRITE: / |{ lv_element WIDTH = 20 }| , '=', lv_valeur.
        ENDCASE.
      ENDDO.
    CATCH cx_sxml_parse_error.
      " si le parsing echoue : afficher le XML brut pour analyse
      cl_abap_conv_in_ce=>create( input = lv_xml )->read(
        IMPORTING data = DATA(lv_xml_texte) ).
      cl_demo_output=>display( lv_xml_texte ).
  ENDTRY.

ENDFORM.
