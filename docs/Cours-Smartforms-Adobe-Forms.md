# Cours complet — SAP Smart Forms & Adobe Forms

Ce cours couvre la **théorie et la pratique** des deux technologies de formulaires SAP :
concepts, architecture interne, transactions, étapes d'utilisation détaillées, et
comparaison. Les 6 projets du repo ([../README.md](../README.md)) sont les TP qui
appliquent ce cours ; ce fichier est la référence à laquelle te reporter pendant que tu
les construis.

---

## Partie 0 — Où se situent ces technos dans SAP

```
Programme ABAP (driver)
        │
        ▼
   Formulaire (SmartForm ou Adobe Form)
        │  généré automatiquement en Function Module au moment de l'activation
        ▼
   Function Module généré (nom dynamique, jamais en dur dans le code)
        │
        ▼
   Sortie : OTF (Output Text Format) ──► spool ──► impression / PDF / e-mail
```

Un formulaire n'est **jamais appelé directement** : à l'activation, SAP génère un module
fonction (nom du type `/1BCDWB/SF00000123` pour SmartForms) et c'est **ce nom** que le
driver récupère dynamiquement puis appelle. C'est la base du "pattern driver" que tu vas
retrouver dans les deux technos.

---

## Partie 1 — SAP Smart Forms

### 1.1 Concepts clés

| Terme | Rôle |
|---|---|
| **Formulaire (Form)** | L'objet SMARTFORMS lui-même : interface + logique + mise en page |
| **Interface** | Les paramètres d'entrée (`IMPORT`), comme la signature d'une méthode |
| **Global Settings** | Format de page, styles par défaut, tables internes/variables globales du formulaire |
| **Pages** | Une ou plusieurs pages, chacune avec ses fenêtres |
| **Fenêtre MAIN** | La **seule** fenêtre à flux continu — texte qui déborde sur la page suivante automatiquement |
| **Fenêtre Secondary** | Fenêtre fixe (logo, en-tête, pied de page, bloc adresse) — ne "coule" pas d'une page à l'autre |
| **Nœuds (Nodes)** | Les éléments qu'on place dans une fenêtre : Text, Table, Graphic, Address, Folder, Alternative, Command, Loop |

### 1.2 Les nœuds essentiels

- **Text** : texte statique + variables `&STRUCTURE-CHAMP&`, avec options de format
  (`&CHAMP(D)&` pour une date, `&CHAMP(C)&` pour une devise, etc.)
- **Include Text** : insère un texte SO10 (module de texte) — utile pour du contenu
  long, traduisible, réutilisable entre formulaires
- **Table** : boucle sur une table interne ABAP — a une ligne d'en-tête et des lignes de
  détail, avec des conditions d'affichage par ligne
- **Loop** : boucle générique (moins structurée que Table, plus flexible)
- **Alternative** : condition (`IF/ELSE`) — affiche un sous-arbre de nœuds selon une
  condition ABAP
- **Graphic** : image importée via SE78 (logos, tampons)
- **Address** : formatage automatique d'une adresse selon les règles pays (via
  `ADDRESS_INTO_PRINTFORM`)
- **Command** : saut de page forcé, changement de fenêtre, etc.

### 1.3 Étapes d'utilisation (transaction SMARTFORMS)

1. **Form Interface** (onglet) : déclare les paramètres `IMPORT` (structures/tables que
   le driver va remplir et transmettre), les exceptions, et éventuellement du code global
   (`Global Definitions` → onglet Form Interface → `Global Data`).
2. **Global Settings → Form Attributes** : format de page (A4, paysage/portrait), style
   par défaut, langue d'origine (`Original Language` — critique pour la traduction).
3. **Pages and Windows** : clic droit → *Create Page* → dans la page, *Create Window*.
   - Une page a toujours au minimum une fenêtre **MAIN**.
   - Les fenêtres secondaires se positionnent en cm/pouces (X, Y, largeur, hauteur).
4. **Ajouter les nœuds** dans chaque fenêtre (texte, table, graphique...).
5. **Activer** (Ctrl+F3) → SAP génère le Function Module.
6. **Tester** directement depuis SMARTFORMS (bouton *Test/Print*, F8) avec des données
   factices, ou via le driver ABAP pour des données réelles.

### 1.4 Le driver ABAP (pattern à connaître par cœur)

```abap
DATA: lv_fm_name TYPE rs38l_fnam.

" 1. Récupérer le nom du FM généré (jamais en dur, il change par système)
CALL FUNCTION 'SSF_FUNCTION_MODULE_NAME'
  EXPORTING
    formname           = 'ZSF_MONFORM'
  IMPORTING
    fm_name             = lv_fm_name
  EXCEPTIONS
    no_form             = 1
    no_function_module  = 2
    OTHERS              = 3.

" 2. Préparer les paramètres de contrôle
DATA(ls_control) = VALUE ssfctrlop( no_dialog = abap_true getotf = abap_false ).

" 3. Appeler le FM généré dynamiquement
CALL FUNCTION lv_fm_name
  EXPORTING
    control_parameters = ls_control
    is_att             = ls_donnees        " la structure définie dans l'interface
  EXCEPTIONS
    formatting_error   = 1
    internal_error     = 2
    send_error         = 3
    user_canceled      = 4
    OTHERS             = 5.
```

Points d'entretien classiques :
- **Pourquoi ne jamais coder le nom du FM en dur ?** → il est régénéré (nom différent)
  à chaque transport/système ; toujours passer par `SSF_FUNCTION_MODULE_NAME`.
- **Comment récupérer un PDF au lieu d'imprimer ?** → `control_parameters-getotf = 'X'`,
  récupérer la table OTF en sortie, puis `CONVERT_OTF` (ou `CONVERT_OTF_2_PDF`) pour
  obtenir le PDF binaire (utile pour joindre à un e-mail ou stocker en GOS).

### 1.5 Textes, styles, logos, code-barres, traduction

| Besoin | Transaction |
|---|---|
| Texte long réutilisable/traduisible | **SO10** (module de texte, catégorie `ST`) |
| Styles (polices, paragraphes, tabulations) | **SMARTSTYLES** |
| Logo / image | **SE78** (import BMP/TIFF en bibliothèque graphique) |
| Code-barres | **SE73** (police de code-barres système) |
| Traduction du formulaire et des textes SO10 | **SE63** → *Translation → ABAP Objects → SSF* |
| Format de papier personnalisé | **SPAD** (device type, format de page) |

### 1.6 Pièges fréquents

- Oublier la fenêtre **MAIN** → erreur d'activation (une page doit toujours en avoir une).
- Afficher une date brute (`20240901`) au lieu du format lisible → utiliser l'option
  `(D)` ou formater en ABAP avant de remplir la structure.
- Modifier un texte SO10 sans revalider les langues traduites → décalage FR/EN.
- Oublier que **Table** node a besoin d'une table interne *triée/cohérente* avec les
  variables globales du formulaire (déclarées dans Global Definitions), sinon la boucle
  ne trouve pas les données.

---

## Partie 2 — SAP Adobe Forms (Interactive Forms by Adobe)

### 2.1 Différence fondamentale avec Smart Forms

| | Smart Forms | Adobe Forms |
|---|---|---|
| Rendu | Moteur SAP natif (OTF) | **PDF natif**, généré par **ADS** (Adobe Document Services) |
| Interactivité | ❌ Statique | ✅ Champs remplissables, cases à cocher, signatures |
| Mise en page | Éditeur SMARTFORMS (arbre de nœuds) | **Adobe LiveCycle Designer** (drag & drop, proche InDesign) |
| Logique de mise en forme | ABAP + options d'affichage | **FormCalc** ou **JavaScript** embarqué dans le layout |
| Dépendance externe | Aucune | **ADS obligatoire** (serveur Java, souvent externe/à part) |
| Cas d'usage typique | Documents imprimés en masse (factures, bons) | Documents à remplir/signer, PDF envoyés au client final |

### 2.2 Architecture Adobe Forms

```
Interface (paramètres IMPORT, comme SmartForms)
        │
Context (arbre XML Schema — la "vue" des données pour le designer)
        │
Layout (dessiné dans LiveCycle Designer, lié au Context)
        │  ADS transforme Layout + données XML → PDF
        ▼
      PDF (statique ou interactif/remplissable)
```

Le **Context** est la différence structurelle majeure : contrairement à SmartForms où le
node "Text" référence directement `&STRUCTURE-CHAMP&`, ici on construit un **schéma XML**
(le Context) qui expose les données à Designer sous forme d'arbre, et c'est *Designer* qui
fait le data binding visuellement (drag du champ du Context vers le canevas du layout).

### 2.3 Étapes d'utilisation (transaction SFP)

1. **Créer le formulaire** dans SFP → nom `ZAF_MONFORM`.
2. **Interface** (onglet) : identique à SmartForms — les structures/tables en entrée.
3. **Context** (onglet) : construire l'arbre de données exposé au Designer — glisser les
   champs de l'interface dans le Context (ou les ajouter manuellement), organiser en
   dossiers/nœuds répétables (pour les tables de lignes).
4. **Layout** (onglet) → ouvre **Adobe LiveCycle Designer** :
   - Glisser les champs du Context (panneau de gauche) sur le canevas.
   - Ajouter des objets d'interface : Text Field, Checkbox, Drop-down, Date/Time Field,
     Signature Field (pour le PDF interactif).
   - **Data binding** : chaque objet du layout est lié à un nœud du Context — vérifie ce
     lien dans le panneau *Object → Binding*.
5. **Scripts** (dans Designer, onglet *Script Editor*) :
   - **FormCalc** : langage simple façon Excel, pour les calculs/validations basiques
     (`sum()`, conditions sur les champs).
   - **JavaScript** : plus puissant, pour la logique complexe (afficher/masquer un champ,
     valider un format, calculer un total dynamique).
6. **PDF interactif ou non** : dans les propriétés du formulaire, choisir
   *Interactive* (remplissable, avec signature électronique possible) ou *Non-Interactive*
   (aplati, comme un document imprimé classique).
7. **Activer**.

### 2.4 Le driver ABAP pour Adobe Forms

Le pattern est proche de SmartForms mais avec le préfixe `FP_` (Form Processing) :

```abap
DATA: lv_fm_name TYPE funcname.

" 1. Récupérer le nom du FM généré
CALL FUNCTION 'FP_FUNCTION_MODULE_NAME'
  EXPORTING
    i_name     = 'ZAF_MONFORM'
  IMPORTING
    e_funcname = lv_fm_name.

" 2. Ouvrir le job de génération (obligatoire, spécifique Adobe Forms)
DATA(ls_outputparams) = VALUE sfpoutputparams( nodialog = abap_true getpdf = abap_true ).

CALL FUNCTION 'FP_JOB_OPEN'
  CHANGING
    ie_outputparams = ls_outputparams.

" 3. Appeler le FM généré (structure IMPORT identique au principe SmartForms)
CALL FUNCTION lv_fm_name
  EXPORTING
    /1bcdwb/docparams  = ls_docparams
    is_donnees         = ls_donnees
  IMPORTING
    /1bcdwb/formoutput = ls_formoutput.

" 4. Fermer le job
CALL FUNCTION 'FP_JOB_CLOSE'.

" ls_formoutput-pdf contient le PDF binaire (xstring)
```

Différence clé avec SmartForms : le couple **`FP_JOB_OPEN` / `FP_JOB_CLOSE`** est
obligatoire autour de l'appel — il gère la session avec ADS. C'est une question
d'entretien fréquente : *« pourquoi Adobe Forms a besoin d'un JOB_OPEN/CLOSE et pas
SmartForms ? »* → parce qu'ADS est un service externe (Java), il faut ouvrir/fermer une
session de traitement avec lui.

### 2.5 ADS (Adobe Document Services) — le point de blocage classique

- ADS est un **serveur Java séparé** (souvent installé sur l'AS Java ou via un serveur
  Adobe dédié) qui fait le rendu réel PDF. Sans lui : `FP_JOB_OPEN` échoue avec une
  erreur de connexion.
- **Test technique standard** : programme `FP_TEST_00` (SE38) → s'il produit un PDF, ADS
  est correctement configuré.
- **Connexion technique** : SM59 → destination HTTP `ADS`, utilisateur technique
  `ADSUSER`, souvent avec un certificat SSL entre AS ABAP et ADS.
- Sur un environnement sans ADS (ex. trial Docker), les Adobe Forms se **conçoivent** très
  bien (Interface, Context, Layout dans Designer) mais le **rendu final échoue** — voir
  [environnement.md](environnement.md) pour les options qui incluent ADS.

### 2.6 FormCalc vs JavaScript — lequel choisir

| Besoin | FormCalc | JavaScript |
|---|---|---|
| Somme d'une colonne | ✅ `sum(Ligne[*].Montant)` | possible mais plus verbeux |
| Afficher/masquer un champ selon condition | limité | ✅ `this.presence = "hidden"` |
| Validation de format (email, régulier) | limité | ✅ `.match(regex)` |
| Interaction entre plusieurs champs (calcul TVA en direct) | ✅ simple et lisible | possible, plus de contrôle |

Règle pratique : **FormCalc pour les calculs simples**, **JavaScript dès qu'il y a de la
logique conditionnelle ou de l'interactivité**.

---

## Partie 3 — Comparaison finale et quand utiliser quoi

| Cas d'usage réel en entreprise | Choix recommandé |
|---|---|
| Facture client envoyée en masse (milliers/jour) | **Smart Forms** (rapide, pas de dépendance ADS, moins coûteux en ressources serveur) |
| Bon de livraison avec code-barres à scanner | **Smart Forms** |
| Contrat à faire signer électroniquement par le client | **Adobe Forms interactif** |
| Formulaire de demande de congé avec validation en direct | **Adobe Forms interactif** (JavaScript) |
| Étiquette d'expédition (format papier spécifique) | **Smart Forms** |
| Fiche d'intervention terrain remplie sur tablette | **Adobe Forms interactif** |
| S/4HANA Cloud / ABAP Cloud (BTP) | Ni l'un ni l'autre — équivalent cloud : **SAP Forms Service by Adobe** (templates XDP + output management), techno différente, hors périmètre SMARTFORMS/SFP classiques |

---

## Partie 4 — Lien avec les 6 projets pratiques du repo

| # | Projet | Concept du cours qu'il applique |
|---|---|---|
| 1 | [01-Attestation-Travail](../01-Attestation-Travail/) | Driver pattern, interface, SO10, styles, SE63 |
| 2 | [02-Bon-Livraison](../02-Bon-Livraison/) | Fenêtres secondaires, table (boucle lignes), code-barres, OTF→PDF |
| 3 | [03-Facture-Client](../03-Facture-Client/) | Multi-pages (flux MAIN), report de total (*carry forward*), sous-totaux, déclenchement via NAST |
| 4 | [04-Etiquette-Colis](../04-Etiquette-Colis/) | Format papier custom (SPAD), positionnement millimétrique |
| 5 | [05-Note-De-Frais](../05-Note-De-Frais/) | Pont concret avec ton projet RAP (mêmes données, sortie imprimée) |
| 6 | [06-Adobe-Interactif](../06-Adobe-Interactif/) | Context, Designer, FormCalc/JavaScript, PDF remplissable, extraction des données saisies |

Ordre conseillé : **1 → 2 → 3** (le cœur de Smart Forms), puis **4 et 5** (rapides,
consolidation), puis **6** dès que tu as un système avec ADS.

---

## Partie 5 — Questions d'entretien fréquentes (résumé)

1. *Comment récupère-t-on le nom du Function Module généré, et pourquoi jamais en dur ?*
   → `SSF_FUNCTION_MODULE_NAME` / `FP_FUNCTION_MODULE_NAME`, car il change par système.
2. *Différence fondamentale Smart Forms vs Adobe Forms ?*
   → rendu natif OTF vs PDF réel via ADS ; statique vs interactif.
3. *Comment sort un texte non traduit dans un formulaire ?*
   → dans la langue de secours (*fallback*) du formulaire, d'où l'importance de bien
   définir la langue d'origine.
4. *Pourquoi Adobe Forms a besoin de `FP_JOB_OPEN`/`FP_JOB_CLOSE`  ?*
   → ADS est un service externe (Java) ; il faut ouvrir/fermer une session de traitement.
5. *Comment transformer la sortie SmartForms en PDF (pour l'envoyer par e-mail) ?*
   → `getotf = 'X'` dans `control_parameters`, puis `CONVERT_OTF` / `CONVERT_OTF_2_PDF`.
6. *FormCalc ou JavaScript pour une logique conditionnelle complexe ?*
   → JavaScript (FormCalc reste pour des calculs simples).

---

## Ressources complémentaires

- SAP Learning (gratuit) : cours *"SAP Smart Forms"* et *"Interactive Forms by Adobe"*.
- Aide SAP : mots-clés `SSF_FUNCTION_MODULE_NAME`, `FP_JOB_OPEN`, transaction `SFP`.
- Environnement pour pratiquer : voir [environnement.md](environnement.md) (Docker trial,
  SAP CAL, limites BTP).
