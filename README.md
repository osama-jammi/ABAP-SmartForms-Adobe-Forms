# SmartForms & Adobe Forms — Portfolio ABAP

6 projets de formulaires (SmartForms + Adobe Forms) construits en progression, du certificat
d'une page au PDF interactif. Chaque projet a son dossier avec :

- `README.md` — objectif, **spec de construction du formulaire pas à pas** (pages, fenêtres,
  nœuds), et scénario de test ;
- `src/` — le code ABAP **dans l'arborescence Eclipse ADT** (même convention que le repo
  [RAP-Travel-Expense-Manager](../RAP-Travel-Expense-Manager)) : `Dictionary/` pour les
  structures/tables, `Source Code Library/Programs/` pour les drivers.

> ⚠️ Le **layout** d'un formulaire n'est pas du code texte : il se dessine dans SMARTFORMS /
> LiveCycle Designer. Une fois ton formulaire créé dans le système, exporte-le dans ce repo :
> SMARTFORMS → *Utilities → Download* (fichier XML) · SFP → Layout → *Edit → Save As* (XDP),
> et range-les dans `src/Forms/Smart Forms/` ou `src/Forms/Adobe Forms/` du projet.

## 📘 Cours complet

Avant (ou pendant) les projets, lis le cours théorique détaillé :
[**docs/Cours-Smartforms-Adobe-Forms.md**](docs/Cours-Smartforms-Adobe-Forms.md) —
concepts, architecture, transactions, driver pattern (SmartForms *et* Adobe Forms),
FormCalc/JavaScript, ADS, comparaison, et questions d'entretien.

Pour le **déroulé pratique pas à pas** de la création d'un SmartForm (les 11 étapes,
de `SMARTFORMS` jusqu'au PDF), voir [**docs/smartform.md**](docs/smartform.md).

## Environnement requis

Ces technos n'existent **pas** sur BTP ABAP Environment (ton trial RAP). Voir
[docs/environnement.md](docs/environnement.md) pour le détail. Résumé :

| Système | SmartForms | Adobe Forms (design) | Adobe Forms (rendu PDF) |
|---|---|---|---|
| **ABAP Platform Trial (Docker, gratuit)** | ✅ complet | ✅ (SFP + Designer) | ❌ pas d'ADS inclus |
| **S/4HANA appliance (SAP CAL, payant/heure)** | ✅ | ✅ | ✅ ADS inclus |
| **BTP ABAP Environment (ton trial)** | ❌ | ❌ | ❌ (autre techno : Forms Service) |

Plan réaliste : projets 1→5 en SmartForms sur le Docker ; conception Adobe (2 et 6) en
parallèle ; rendu Adobe le jour où tu as un système avec ADS (CAL ou entreprise).

## Comment travailler dans Eclipse ADT

ADT édite les objets ABAP ; les formulaires s'ouvrent dans le **SAP GUI intégré** d'Eclipse.

1. **Projet ABAP** : File → New → ABAP Project → connexion vers ton système (Docker : `A4H`,
   client 001, DEVELOPER). Crée un paquet `ZFORMS` (ou un par projet).
2. **Code ABAP (ce repo)** : dans ADT, File → New → ABAP Program / Structure (DDL), puis
   copie-colle le contenu des fichiers `src/...`. Les structures `.tabl.asddls` se collent
   telles quelles dans l'éditeur DDL d'ADT (New → Dictionary → Structure).
3. **Formulaires et objets GUI** : clique sur l'icône **SAP GUI** de la barre d'outils ADT
   (ou `Ctrl+6` selon version) puis lance la transaction :
   - `SMARTFORMS` — formulaires Smart Forms · `SMARTSTYLES` — styles
   - `SFP` — Adobe Forms (interface + layout Designer)
   - `SO10` — text modules · `SE78` — import du logo (BMP/TIFF)
   - `SE73` — codes-barres système · `SE63` — traduction · `SPAD` — formats de page
4. **Exécuter un driver** : F8 depuis ADT, comme n'importe quel report.

## Correspondance dossiers ↔ ADT

```
src/Dictionary/Structures/*.tabl.asddls        → ADT : Dictionary > Structures
src/Dictionary/Database Tables/*.tabl.asddls   → ADT : Dictionary > Database Tables
src/Source Code Library/Programs/*.prog.abap   → ADT : Source Code Library > Programs
src/Forms/Smart Forms/                         → SAP GUI : SMARTFORMS (exports XML)
src/Forms/Adobe Forms/                         → SAP GUI : SFP (exports XDP + scripts)
```

Astuce : installe **abapGit** (report standalone) sur le Docker — il sérialise aussi les
SmartForms (`.ssfo.xml`) et les Adobe Forms (`.sfpf`/`.sfpi`), ce qui versionnera tes
formulaires automatiquement dans ce repo.

## Les 6 projets

| # | Dossier | Formulaire | Ce que tu apprends |
|---|---|---|---|
| 1 | [01-Attestation-Travail](01-Attestation-Travail/) | `ZSF_ATTESTATION` | driver pattern, interface, SO10, styles, SE63 |
| 2 | [02-Bon-Livraison](02-Bon-Livraison/) | `ZSF_BON_LIVRAISON` (+ variante Adobe) | fenêtres, table, code-barres, OTF→PDF |
| 3 | [03-Facture-Client](03-Facture-Client/) | `ZSF_FACTURE` | réutilisation de tables (jointure), logo, couleurs — multi-pages/carry forward en complément |
| 4 | [04-Etiquette-Colis](04-Etiquette-Colis/) | `ZSF_ETIQUETTE` | format papier custom, positionnement précis |
| 5 | [05-Note-De-Frais](05-Note-De-Frais/) | `ZSF_NOTE_FRAIS` | pont avec ton RAP Expense Manager |
| 6 | [06-Adobe-Interactif](06-Adobe-Interactif/) | `ZAF_FICHE_INTERVENTION` | PDF remplissable, FormCalc/JS, extraction des données |

Ordre conseillé : 1 → 2 → 3 (le cœur du sujet), puis 4 et 5 rapides, et 6 quand tu as un ADS.
