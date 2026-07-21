*&---------------------------------------------------------------------*
*& Report Z_INTERACTIVE_FORM
*& Description : Programme Driver pour générer un PDF interactif
*&---------------------------------------------------------------------*
REPORT Z_INTERACTIVE_FORM.

DATA: fp_outputparams TYPE sfpoutputparams.

START-OF-SELECTION.

  " Le paramètre CLÉ pour un formulaire interactif
  fp_outputparams-fillable = 'X'.

  " La suite est identique : FP_JOB_OPEN, FP_FUNCTION_MODULE_NAME...
  
  WRITE: / 'Driver pour ZAF_INTERACTIF à implémenter de manière similaire à l''exercice 01.'.
