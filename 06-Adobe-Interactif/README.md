# Exercice 06 : Adobe Interactif (Interactive Forms)

## 🎯 Objectif
Créer un formulaire **PDF interactif** (Interactive Form) que l'utilisateur peut remplir lui-même hors ligne (Offline) ou en ligne, et le soumettre à SAP.

## 🛠️ Spécificités Techniques
- **Code ABAP (Driver) :** Il faut paramétrer `fp_outputparams-fillable = 'X'` pour générer un PDF modifiable.
- **Layout :**
  - Ajout de champs de saisie (TextField, CheckBox, Dropdown).
  - Ajout d'un bouton de type **Submit** (HTTP Post ou Email).
- **Processus Inbound :** Pour le scénario avancé, il faut un programme qui lit le PDF rempli en retour, et extrait les données XML pour mettre à jour SAP.

## 📂 Contenu du dossier `src/`
- `Z_INTERACTIVE_FORM.prog.abap` : Driver ABAP pour générer le PDF Fillable.
- *(À venir)* Fichiers d'interface et de layout SFP.

## 📸 Captures d'écran attendues
- `pdf_fillable.png` : Le PDF ouvert dans Adobe Acrobat, montrant les champs modifiables.
- `bouton_submit.png` : Configuration du bouton d'envoi.
