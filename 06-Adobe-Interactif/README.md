# 06 — Adobe Form interactif : fiche d'intervention chauffeur

Un PDF **remplissable** : le dispatcheur génère la fiche pré-remplie (chauffeur, véhicule),
le chauffeur la complète dans Adobe Reader (type d'intervention en liste déroulante,
description, durée…), et un programme ABAP **extrait les données saisies** du PDF retourné.
C'est le scénario « offline interactive form » — ce que SmartForms ne sait pas faire.

> ⚠️ Prérequis : un système avec **ADS** (appliance S/4 CAL ou système d'entreprise) —
> voir [docs/environnement.md](../docs/environnement.md). Test rapide : `FP_TEST_00` doit
> sortir un PDF. Sans ADS : tu peux créer interface + layout, mais pas générer/extraire.

## Objets à créer

| Objet | Nom | Où |
|---|---|---|
| Structure | `ZSFI_INTERVENTION` | ADT ([src/Dictionary/Structures/ZSFI_INTERVENTION.tabl.asddls](src/Dictionary/Structures/ZSFI_INTERVENTION.tabl.asddls)) |
| Interface Adobe | `ZAFI_FICHE_INTERVENTION` | SFP |
| Formulaire Adobe | `ZAF_FICHE_INTERVENTION` | SFP (layout dans LiveCycle Designer) |
| Driver génération | `ZAF_FICHE_INTERV_DRIVER` | ADT |
| Extraction | `ZAF_FICHE_INTERV_EXTRACT` | ADT |
| Scripts du form | — | [src/Forms/Adobe Forms/ZAF_FICHE_INTERVENTION.scripts.md](src/Forms/Adobe%20Forms/ZAF_FICHE_INTERVENTION.scripts.md) |

## Étape 1 — Interface (SFP)

SFP → Interface `ZAFI_FICHE_INTERVENTION` (type **ABAP Dictionary-Based**) :

```
Import : IS_INTERVENTION  TYPE ZSFI_INTERVENTION
```

C'est l'équivalent SFP de l'interface SmartForms — mais séparée du formulaire :
**1 interface peut servir à N formulaires** (question d'entretien).

## Étape 2 — Contexte + layout (SFP → Form)

1. SFP → Form `ZAF_FICHE_INTERVENTION`, interface = `ZAFI_FICHE_INTERVENTION`.
2. **Contexte** : glisser `IS_INTERVENTION` de la fenêtre Interface vers le Context —
   c'est la hiérarchie de données que le Designer verra (Data View).
3. **Layout** (LiveCycle Designer s'ouvre) :
   - glisser les champs depuis la **Data View** → ils arrivent bindés (`$record.IS_INTERVENTION.CHAUFFEUR`…) ;
   - `CHAUFFEUR`, `VEHICULE` : Text Field, *ReadOnly* (pré-remplis par ABAP) ;
   - `DATE_INTERV` : **Date/Time Field** (calendrier natif) ;
   - `TYPE_INTERV` : **Drop-down List** — onglet Object → Field → items :
     `PANN` Panne · `ENTR` Entretien · `ACCD` Accident · `AUTR` Autre
     (*Specify Item Values* coché : texte affiché ≠ valeur stockée) ;
   - `DESCRIPTION` : Text Field multiligne (*Allow Multiple Lines*) ;
   - `KM_VEHICULE`, `DUREE_HEURES` : Numeric Field ;
   - bouton « Vérifier la fiche » (Regular Button) avec le script JS fourni.
4. **Réglage crucial** : File → Form Properties → Defaults →
   **PDF Render Format = Dynamic XML Form**. Un PDF statique ignore l'interactivité.
5. Scripts : copier depuis le fichier [scripts.md](src/Forms/Adobe%20Forms/ZAF_FICHE_INTERVENTION.scripts.md)
   (FormCalc pour les valeurs par défaut, JavaScript pour la validation).

## Étape 3 — Génération du PDF remplissable

Driver [ZAF_FICHE_INTERV_DRIVER](src/Source%20Code%20Library/Programs/ZAF_FICHE_INTERV_DRIVER.prog.abap) :
le pattern Adobe (à comparer au pattern SmartForms) :

```
FP_FUNCTION_MODULE_NAME        " nom du FM genere (comme SSF_FUNCTION_MODULE_NAME)
FP_JOB_OPEN                    " ouvre le job ADS (getpdf = X)
CALL FUNCTION <fm genere>      " /1BCDWB/DOCPARAMS-FILLABLE = 'X'  ← l'interactif !
FP_JOB_CLOSE
```

`FILLABLE = 'X'` est LE paramètre qui rend le PDF saisissable.
Nuance à connaître : pour que l'utilisateur puisse **enregistrer** le PDF rempli avec
Adobe **Reader** (pas Acrobat), l'ADS doit avoir la « Reader Rights credential »
(sinon : remplissable mais enregistrement bloqué dans Reader). À citer en entretien.

## Étape 4 — Extraction des données saisies

Programme [ZAF_FICHE_INTERV_EXTRACT](src/Source%20Code%20Library/Programs/ZAF_FICHE_INTERV_EXTRACT.prog.abap) :
upload du PDF rempli → `CL_FP_PDF_OBJECT` (`set_document` + `set_extractdata` + `execute`)
→ l'ADS renvoie le **XML des données** → parsing sXML → liste champ/valeur.
Dans un vrai flux, ce XML alimenterait une table Z ou un BO RAP (boucle bouclée avec
ton Transport-Livraison : la fiche pourrait créer une intervention en base).

## Scénario de démo complet (à filmer pour le portfolio)

1. F8 driver → `fiche_intervention.pdf` pré-remplie (chauffeur/véhicule/date).
2. Ouvrir dans Adobe Reader : compléter type (liste), description, durée ; bouton
   « Vérifier » → contrôles JS ; enregistrer.
3. F8 extraction → sélectionner le PDF rempli → les valeurs saisies s'affichent
   côté ABAP. SmartForms ne peut faire aucune de ces 3 étapes.
