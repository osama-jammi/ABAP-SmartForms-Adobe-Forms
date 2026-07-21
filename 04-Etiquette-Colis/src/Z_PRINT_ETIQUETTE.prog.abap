*&---------------------------------------------------------------------*
*& Report Z_PRINT_ETIQUETTE
*& Description : Programme Driver pour Étiquette Colis avec Code-barres
*&---------------------------------------------------------------------*
REPORT Z_PRINT_ETIQUETTE.

PARAMETERS: p_vbeln TYPE likp-vbeln OBLIGATORY.

START-OF-SELECTION.

  " L'architecture de l'appel reste identique (FP_JOB_OPEN, Name, FM, FP_JOB_CLOSE).
  " Ce qui change, c'est que vous passez 'P_VBELN' en entrée, et dans l'interface,
  " vous liez ce champ directement à un objet 'Barcode' dans le layout.
  
  WRITE: / 'Driver pour ZAF_ETIQUETTE_COLIS à implémenter de manière similaire à l''exercice 01.'.
