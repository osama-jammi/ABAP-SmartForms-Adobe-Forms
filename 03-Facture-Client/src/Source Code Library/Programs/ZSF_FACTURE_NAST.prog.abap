*&---------------------------------------------------------------------*
*& Program ZSF_FACTURE_NAST
*&---------------------------------------------------------------------*
*& Routine de traitement pour la DETERMINATION DE MESSAGES (NAST).
*&
*& Customizing (NACE) : application V3 (factures SD)
*&   -> type de message ZRD0 (copie de RD00)
*&   -> Processing routines : Program   = ZSF_FACTURE_NAST
*&                            Routine   = ENTRY
*&                            Form      = ZSF_FACTURE
*&
*& Le framework standard (RSNAST00) appelle :
*&   PERFORM entry IN PROGRAM zsf_facture_nast USING return_code us_screen
*& avec l'enregistrement NAST courant dans la table globale NAST.
*& NAST-OBJKY contient la cle du document (ici : n° de facture VBELN).
*&
*& NB : ne fonctionne qu'avec des donnees SD (appliance S/4 CAL) ;
*& sur le Docker trial, garde ce programme comme squelette de reference.
*&---------------------------------------------------------------------*
PROGRAM zsf_facture_nast.

TABLES: nast.                " rempli par RSNAST00 avant le PERFORM

*&---------------------------------------------------------------------*
*& Point d'entree appele par la determination de messages.
*& Signature imposee par le standard : 2 parametres NON types.
*&---------------------------------------------------------------------*
FORM entry USING return_code
                 us_screen.

  DATA lv_retcode TYPE i.

  CLEAR return_code.
  PERFORM traitement USING us_screen CHANGING lv_retcode.

  IF lv_retcode <> 0.
    return_code = 1.         " statut message = erreur (rouge dans VF03)
  ELSE.
    return_code = 0.         " statut message = traite (vert)
  ENDIF.

ENDFORM.


*&---------------------------------------------------------------------*
*& Lecture du document + appel du SmartForm ZSF_FACTURE
*&---------------------------------------------------------------------*
FORM traitement USING    iv_screen
                CHANGING cv_retcode TYPE i.

  DATA: lv_fm_name TYPE rs38l_fnam,
        ls_header  TYPE zsfa_header,
        lt_items   TYPE STANDARD TABLE OF zsfa_item WITH EMPTY KEY,
        ls_control TYPE ssfctrlop,
        ls_options TYPE ssfcompop,
        lv_vbeln   TYPE vbeln_vf.

  cv_retcode = 0.
  lv_vbeln = nast-objky(10).

  " ---- 1) donnees d'en-tete depuis la facture SD ---------------------
  SELECT SINGLE vbeln, fkdat, waerk, kunag
    FROM vbrk
    WHERE vbeln = @lv_vbeln
    INTO @DATA(ls_vbrk).
  IF sy-subrc <> 0.
    cv_retcode = 1.
    RETURN.
  ENDIF.

  ls_header-numero_facture = ls_vbrk-vbeln.
  ls_header-date_facture   = ls_vbrk-fkdat.
  ls_header-devise         = ls_vbrk-waerk.

  " nom/adresse du client (simplifie ; en reel : CVI / ADRC)
  SELECT SINGLE name1, ort01
    FROM kna1
    WHERE kunnr = @ls_vbrk-kunag
    INTO ( @ls_header-client_nom, @ls_header-client_ville ).

  " ---- 2) postes ------------------------------------------------------
  SELECT posnr, arktx, fkimg, vrkme, netwr
    FROM vbrp
    WHERE vbeln = @lv_vbeln
    ORDER BY posnr
    INTO TABLE @DATA(lt_vbrp).

  LOOP AT lt_vbrp INTO DATA(ls_vbrp).
    APPEND VALUE zsfa_item(
      pos           = ls_vbrp-posnr+3(3)
      designation   = ls_vbrp-arktx
      quantite      = ls_vbrp-fkimg
      unite         = ls_vbrp-vrkme
      prix_unitaire = COND #( WHEN ls_vbrp-fkimg IS NOT INITIAL
                              THEN ls_vbrp-netwr / ls_vbrp-fkimg )
      montant       = ls_vbrp-netwr ) TO lt_items.
    ls_header-montant_ht = ls_header-montant_ht + ls_vbrp-netwr.
  ENDLOOP.

  ls_header-taux_tva    = '20.00'.   " en reel : depuis KONV/PRCD_ELEMENTS
  ls_header-montant_tva = ls_header-montant_ht * ls_header-taux_tva / 100.
  ls_header-montant_ttc = ls_header-montant_ht + ls_header-montant_tva.

  " ---- 3) appel du formulaire ----------------------------------------
  CALL FUNCTION 'SSF_FUNCTION_MODULE_NAME'
    EXPORTING
      formname           = 'ZSF_FACTURE'
    IMPORTING
      fm_name            = lv_fm_name
    EXCEPTIONS
      OTHERS             = 3.
  IF sy-subrc <> 0.
    cv_retcode = 1.
    RETURN.
  ENDIF.

  " en NAST : pas de dialogue ; us_screen = 'X' quand l'utilisateur
  " demande un apercu depuis VF02/VF03 (bouton "Print preview")
  ls_control-no_dialog = abap_true.
  ls_control-preview   = COND #( WHEN iv_screen = 'X'
                                 THEN abap_true ELSE abap_false ).
  ls_control-device    = 'PRINTER'.
  ls_control-langu     = nast-spras.
  ls_options-tddest    = nast-ldest.
  ls_options-tdimmed   = nast-dimme.   " impression immediate
  ls_options-tdnewid   = abap_true.

  CALL FUNCTION lv_fm_name
    EXPORTING
      control_parameters = ls_control
      output_options     = ls_options
      is_header          = ls_header
    TABLES
      gt_items           = lt_items
    EXCEPTIONS
      formatting_error   = 1
      internal_error     = 2
      send_error         = 3
      user_canceled      = 4
      OTHERS             = 5.
  IF sy-subrc <> 0.
    cv_retcode = 1.
  ENDIF.

ENDFORM.
