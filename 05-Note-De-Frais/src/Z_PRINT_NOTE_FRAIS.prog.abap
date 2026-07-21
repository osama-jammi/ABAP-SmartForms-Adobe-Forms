*&---------------------------------------------------------------------*
*& Report Z_PRINT_NOTE_FRAIS
*& Description : Programme Driver pour Note de Frais (avec table interne)
*&---------------------------------------------------------------------*
REPORT Z_PRINT_NOTE_FRAIS.

" Définition d'une structure et table pour les dépenses
TYPES: BEGIN OF ty_expense,
         date   TYPE d,
         motif  TYPE string,
         montant TYPE p DECIMALS 2,
       END OF ty_expense.
DATA: it_expenses TYPE TABLE OF ty_expense.

START-OF-SELECTION.

  " L'architecture de l'appel reste identique (FP_JOB_OPEN, Name, FM, FP_JOB_CLOSE).
  " Dans l'interface (SFP), vous devez créer un paramètre d'import de type "Table".
  " Le vrai défi de cet exercice est dans Adobe LiveCycle Designer (Subforms Flowed).
  
  WRITE: / 'Driver pour ZAF_NOTE_FRAIS à implémenter de manière similaire à l''exercice 01.'.
