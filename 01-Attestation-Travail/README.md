# Exercice 01 : Attestation de Travail (Adobe Forms)

## 🎯 Objectif
Générer une **Attestation de Travail** simple au format PDF pour un employé en utilisant SAP Adobe Forms. Ce formulaire doit inclure le logo de l'entreprise, les informations de l'employé et un texte standard.

## 🛠️ Spécificités Techniques
- **Données :** Récupération depuis les infotypes RH (tables `PA0001` - Affectation et `PA0002` - Données personnelles).
- **Interface :** L'interface Adobe doit importer le numéro d'employé (`PERNR`) en entrée.
- **Layout :** Positionnement absolu, insertion d'un objet "Image" pour le logo, champs textes normaux.

## 📂 Contenu du dossier `src/`
- `Z_PRINT_ATTESTATION.prog.abap` : Le programme Driver qui prépare les données et appelle le formulaire.
- *(À venir)* `ZAF_ATTESTATION.sfpf.xml` : L'interface et le Layout exportés.

## 📸 Captures d'écran attendues
*Renommez vos images de la façon suivante une fois l'exercice terminé :*
- `interface.png` : Les paramètres de l'interface SFP.
- `layout_designer.png` : L'écran de Adobe LiveCycle Designer.
- `resultat_pdf.png` : Le PDF final généré.
