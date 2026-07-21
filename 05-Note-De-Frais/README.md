# Exercice 05 : Note de Frais (Tableaux Dynamiques)

## 🎯 Objectif
Créer un formulaire de **Note de Frais** qui gère l'affichage d'un nombre variable de lignes de dépenses (un tableau).

## 🛠️ Spécificités Techniques
- **Données :** Structure d'en-tête (Employé, Période) et Table interne de postes (Lignes de dépenses).
- **Layout (Adobe LiveCycle Designer) :** 
  - Utilisation de **Subforms (Sous-formulaires)** configurés en mode "Flowed" (Enchaînement).
  - Gestion du saut de page automatique si le tableau contient beaucoup de lignes.
  - Calcul du Total au pied du tableau directement via un script FormCalc ou JavaScript côté Layout, ou côté ABAP.

## 📂 Contenu du dossier `src/`
- `Z_PRINT_NOTE_FRAIS.prog.abap` : Driver ABAP qui passe une table interne (`ITAB`) au formulaire.
- *(À venir)* Fichiers d'interface et de layout SFP.

## 📸 Captures d'écran attendues
- `subform_flowed.png` : Paramétrage du sous-formulaire en "Flowed".
- `resultat_page1.png` et `resultat_page2.png` : PDF généré montrant le débordement sur 2 pages.
