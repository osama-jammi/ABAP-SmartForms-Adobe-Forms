# Exercice 04 : Étiquette de Colis avec Code-barres

## 🎯 Objectif
Créer une **Étiquette de Colis** pour les expéditions logistiques, qui inclut obligatoirement un **Code-barres** (ou QR Code) scannable par les magasiniers.

## 🛠️ Spécificités Techniques
- **Données :** Informations de livraison (`LIKP`, `LIPS`) ou document article.
- **Layout (Adobe LiveCycle Designer) :** 
  - Utilisation de l'objet de bibliothèque **Barcode** (Code 128, EAN, ou QR Code).
  - Binding de la valeur du code-barres (ex: Numéro de livraison) directement sur l'objet.
- **Orientation :** Souvent en format paysage ou petite taille (ex: format Zebra).

## 📂 Contenu du dossier `src/`
- `Z_PRINT_ETIQUETTE.prog.abap` : Programme Driver.
- *(À venir)* Fichiers d'interface et de layout SFP.

## 📸 Captures d'écran attendues
- `barcode_properties.png` : Propriétés du code-barres dans Adobe Designer.
- `resultat_etiquette.png` : Le rendu PDF de l'étiquette.
