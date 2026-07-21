# Étapes de création d'un Smart Form — guide pas à pas

Ce fichier détaille, étape par étape, le pipeline complet de création d'un SmartForm.
Pour la théorie (nœuds, driver pattern, comparaison avec Adobe Forms), voir
[Cours-Smartforms-Adobe-Forms.md](Cours-Smartforms-Adobe-Forms.md). Ici : uniquement
**le déroulé pratique**, étape par étape.

```
SMARTFORMS
     ↓
Créer le formulaire
     ↓
Définir les paramètres globaux
     ↓
Créer les pages
     ↓
Créer les fenêtres
     ↓
Ajouter les textes/tables/templates
     ↓
Ajouter la logique (IF, LOOP, Program Lines)
     ↓
Activer le Smart Form
     ↓
Récupérer le Function Module
     ↓
Appeler le Smart Form depuis ABAP
     ↓
Tester et générer le PDF/impression
```

---

## 1. SMARTFORMS

C'est le **point d'entrée** : la transaction qui ouvre l'éditeur de formulaires.

- Lancer la transaction **`SMARTFORMS`** (SAP GUI, ou depuis ADT via l'icône "SAP GUI"
  intégrée).
- L'écran d'accueil te propose de créer un objet parmi : **Form** (le formulaire),
  **Style** (SMARTSTYLES), ou d'ouvrir un objet existant.
- Choisis **Form**, saisis un nom `Z...` ou `Y...` (namespace client obligatoire),
  clique sur **Create**.

## 2. Créer le formulaire

- Un popup demande le **texte descriptif** (`Short text`) — décris le document
  (ex. « Attestation de travail »).
- Le formulaire est rattaché à un **package** (`$TMP` pour test local non transportable,
  ou un package `Z...` réel pour le transporter en DEV→QAS→PRD).
- Le formulaire s'ouvre alors dans l'**arborescence de navigation** à gauche, avec les
  nœuds racine : *Form Interface*, *Global Settings*, *Pages and Windows*.

## 3. Définir les paramètres globaux

Deux sous-étapes distinctes, toutes deux dans l'arbre racine :

### a) Form Interface (onglet)
- **Import** : les paramètres que le driver ABAP va transmettre (structures, tables,
  variables). C'est l'équivalent de la signature d'une méthode.
- **Exceptions** : les exceptions personnalisées que le formulaire peut lever.
- **Tables** (optionnel) : tables internes passées en paramètre.

### b) Global Settings (onglet)
- **Form Attributes** : format de page (A4, Letter…), orientation (portrait/paysage),
  **style par défaut** (le SMARTSTYLE à appliquer globalement), et surtout la
  **langue d'origine** (`Original Language`) — critique pour la traduction plus tard.
- **Global Definitions → Global Data** : variables/constantes ABAP disponibles dans
  tout le formulaire (déclarées une fois, utilisées partout).
- **Global Definitions → Form Interface** (onglet miroir) : types de données custom si
  besoin de structures locales au formulaire.
- **Initialization** : code ABAP exécuté une seule fois à l'ouverture du formulaire
  (ex. calculs préparatoires, initialisation de compteurs).

## 4. Créer les pages

- Clic droit sur **Pages and Windows** → *Create Page*.
- Chaque page a ses propres **Page Attributes** : format de page (hérité ou surchargé),
  **Next Page** (quelle page suit celle-ci quand le contenu déborde — permet d'alterner
  entre une "page 1" et une "page suivante" différente, typique facture avec en-tête
  différent en page 1).
- Un formulaire peut avoir **plusieurs pages** définies, mais une seule s'affiche à la
  fois selon le flux (la page suivante se déclenche automatiquement au débordement du
  contenu de la fenêtre MAIN, ou manuellement via un nœud *Command*).

## 5. Créer les fenêtres

- Clic droit sur une page → *Create Window*.
- **Fenêtre MAIN (obligatoire)** : la seule à **flux continu** — si le texte dépasse la
  hauteur de la page, il continue automatiquement sur la page suivante. Chaque page doit
  en avoir une (même topologie qu'un traitement de texte : le corps du document).
- **Fenêtres Secondary** : position fixe en cm/pouces (**General Attributes → Position**
  : X, Y, largeur, hauteur) — pour tout ce qui ne "coule" pas : logo, en-tête, pied de
  page, bloc adresse, bloc signature.
- Une fenêtre peut être configurée pour n'apparaître que sur certaines pages
  (**Output Options → Display type**, condition d'affichage).

## 6. Ajouter les textes/tables/templates

À l'intérieur de chaque fenêtre, clic droit → *Create* → choisir le type de nœud :

| Nœud | Usage |
|---|---|
| **Text** | Texte statique + variables `&STRUCTURE-CHAMP&`, avec options de format (`&CHAMP(D)&` = date, `&CHAMP(C)&` = devise) |
| **Include Text** | Insère un module de texte **SO10** (contenu long, traduisible, réutilisable) |
| **Table** | Boucle sur une table interne (déclarée dans Global Data) — a une ligne d'en-tête (Header) et une ligne de détail (Item), avec des **conditions d'affichage par ligne** |
| **Template** | Grille de mise en page en lignes/colonnes fixes (alternative à Table pour un contenu structuré sans boucle) |
| **Graphic** | Image importée via **SE78** (logos, tampons) |
| **Address** | Formatage automatique d'une adresse selon les règles pays (`ADDRESS_INTO_PRINTFORM`) |

C'est l'étape où le formulaire prend visuellement forme : positionnement du texte,
polices (via les styles **SMARTSTYLES**), disposition des colonnes de la table.

## 7. Ajouter la logique (IF, LOOP, Program Lines)

Les nœuds de contrôle, à insérer dans l'arbre comme n'importe quel autre nœud :

- **Alternative** (= `IF`/`ELSE`) : affiche un sous-arbre de nœuds selon une condition
  ABAP (ex. n'afficher le bloc "remise" que si `IS_DATA-REMISE > 0`).
- **Loop** : boucle générique sur une table interne, plus flexible que le nœud *Table*
  mais moins structurée visuellement (pas de header/item automatiques).
- **Program Lines** : bloc de **code ABAP libre** exécuté à cet endroit précis du
  formulaire (calculs intermédiaires, remplissage de variables globales, appels de
  fonctions) — l'échappatoire quand aucun nœud standard ne suffit.
- **Command** : actions techniques comme un saut de page forcé, changement de fenêtre,
  ou déclenchement d'une nouvelle fenêtre secondaire à un point précis du flux.

C'est l'étape qui transforme un document statique en formulaire réellement dynamique.

## 8. Activer le Smart Form

- **Ctrl+F3** (ou bouton *Activate*) une fois l'arbre complet.
- SAP **vérifie la cohérence** (références aux champs, types, styles) puis **génère
  automatiquement un Function Module** — c'est cette génération qui rend le formulaire
  appelable depuis ABAP.
- En cas d'erreur d'activation : la fenêtre de log indique le nœud fautif (référence à
  un champ inexistant, style manquant, structure non déclarée dans l'interface…).

## 9. Récupérer le Function Module

Le nom du FM généré **change à chaque système** (DEV ≠ QAS ≠ PRD) et à chaque
réactivation — il ne faut **jamais** le coder en dur. On le récupère dynamiquement :

```abap
DATA: lv_fm_name TYPE rs38l_fnam.

CALL FUNCTION 'SSF_FUNCTION_MODULE_NAME'
  EXPORTING
    formname           = 'ZSF_MONFORM'
  IMPORTING
    fm_name             = lv_fm_name
  EXCEPTIONS
    no_form             = 1
    no_function_module  = 2
    OTHERS              = 3.
```

Question d'entretien classique : *pourquoi cette étape est obligatoire ?* → parce que
le nom technique du FM (type `/1BCDWB/SF00000123`) est régénéré à chaque transport, donc
imprévisible en dur dans le code.

## 10. Appeler le Smart Form depuis ABAP

Une fois le nom du FM récupéré, on l'appelle **dynamiquement** (`CALL FUNCTION lv_fm_name`,
pas de nom fixe) avec les paramètres définis dans la **Form Interface** (étape 3a) :

```abap
DATA(ls_control) = VALUE ssfctrlop( no_dialog = abap_true ).

CALL FUNCTION lv_fm_name
  EXPORTING
    control_parameters = ls_control
    is_donnees         = ls_donnees        " la structure de ton interface
  EXCEPTIONS
    formatting_error   = 1
    internal_error     = 2
    send_error         = 3
    user_canceled      = 4
    OTHERS             = 5.
```

C'est le programme qu'on appelle le **driver** : il prépare les données (SELECT, calculs),
récupère le nom du FM (étape 9), puis l'appelle (cette étape).

## 11. Tester et générer le PDF/impression

Deux façons de tester, du plus rapide au plus réaliste :

- **Depuis SMARTFORMS directement** (bouton *Test/Print* ou F8) : ouvre un écran de test
  où tu saisis des valeurs factices pour l'interface — rapide, mais sans passer par le
  driver réel.
- **Depuis le driver ABAP** : F8 sur le programme driver → exécute avec de vraies données
  → aperçu à l'écran (spool) ou impression réelle selon `control_parameters`.

Pour **récupérer un PDF** (au lieu d'imprimer directement) :

```abap
ls_control-getotf = abap_true.   " demande la sortie en OTF au lieu de spool direct

" ... appel du FM comme à l'étape 10, en récupérant la table OTF en sortie ...

CALL FUNCTION 'CONVERT_OTF'
  EXPORTING
    format                = 'PDF'
  IMPORTING
    bin_filesize          = lv_size
  TABLES
    otf                   = lt_otf
    lines                 = lt_pdf_lines
  EXCEPTIONS
    err_max_linewidth     = 1
    err_format            = 2
    err_conv_not_possible = 3
    err_bad_otf           = 4
    OTHERS                = 5.
```

Le résultat (`lt_pdf_lines`) est le contenu binaire du PDF — exploitable pour l'attacher
à un e-mail, le stocker, ou le télécharger.

---

## Récap express (aide-mémoire)

| # | Étape | Transaction / outil |
|---|---|---|
| 1 | Point d'entrée | `SMARTFORMS` |
| 2 | Créer le formulaire | `SMARTFORMS` → Create → Form |
| 3 | Paramètres globaux | Onglets *Form Interface* + *Global Settings* |
| 4 | Pages | Clic droit sur *Pages and Windows* → *Create Page* |
| 5 | Fenêtres | Clic droit sur une page → *Create Window* (MAIN + Secondary) |
| 6 | Textes/Tables/Templates | Clic droit dans une fenêtre → *Create* → Text/Table/Template/Graphic |
| 7 | Logique | Nœuds *Alternative*, *Loop*, *Program Lines*, *Command* |
| 8 | Activation | `Ctrl+F3` |
| 9 | Function Module | `SSF_FUNCTION_MODULE_NAME` |
| 10 | Appel depuis ABAP | `CALL FUNCTION lv_fm_name` (driver) |
| 11 | Test / PDF | F8 (test) · `getotf` + `CONVERT_OTF` (PDF) |

Applique ce pipeline directement sur le projet
[01-Attestation-Travail](../01-Attestation-Travail/) : c'est le TP qui suit exactement
ces 11 étapes du début à la fin.
