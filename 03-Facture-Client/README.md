# 03 — Facture client complète (le classique absolu)

Facture multi-pages : première page différente des suivantes, tableau de postes avec
sous-totaux, **report de page (« carry forward »)**, totaux/TVA en dernière page seulement,
mentions conditionnelles. C'est LE formulaire des postes de maintenance ABAP.

## Objets à créer

| Objet | Nom | Où |
|---|---|---|
| Structures | `ZSFA_HEADER`, `ZSFA_ITEM` | ADT ([src/Dictionary/Structures/](src/Dictionary/Structures/)) |
| SmartForm | `ZSF_FACTURE` | SMARTFORMS |
| Driver de test | `ZSF_FACTURE_DRIVER` | ADT |
| Routine NAST | `ZSF_FACTURE_NAST` | ADT (pour le rattachement NACE, voir plus bas) |

## Le formulaire (SMARTFORMS)

**Interface :**

```
Import :  IS_HEADER  TYPE ZSFA_HEADER
Tables :  GT_ITEMS   LIKE ZSFA_ITEM
```

**Global Definitions :**

```
GS_ITEM       TYPE ZSFA_ITEM     " variable de boucle
GV_REPORT     TYPE ZSFA_ITEM-MONTANT   " cumul pour le report de page
GV_PAGE_TOTAL TYPE ZSFA_ITEM-MONTANT   " total de la page en cours
```

**Deux pages — le point central du projet :**

```
FIRST (première page)             NEXT (pages suivantes)
├── WINDOW_LOGO                   ├── WINDOW_ENTETE_LIGHT (rappel n° facture)
├── WINDOW_ADRESSE  (fenêtre      ├── WINDOW_REPORT   ← "Report : &GV_REPORT&"
│    adresse normalisée : à la    ├── MAIN            (SUITE du tableau)
│    position enveloppe fenêtre)  └── WINDOW_PIED
├── WINDOW_INFOS (n°, date, ICE,
│    conditions de paiement)
├── MAIN            (tableau)
└── WINDOW_PIED     (mentions)
```

- Attribut de page : FIRST → *Next Page* = `NEXT` ; NEXT → *Next Page* = `NEXT`.
  C'est le mécanisme « layout FIRST différent des suivantes ».
- La fenêtre MAIN doit avoir **le même nom** sur les deux pages (même largeur) : le tableau
  « coule » de FIRST vers NEXT automatiquement.

**Le tableau (nœud TABLE dans MAIN) :**

```
TABLE TAB_POSTES (loop GT_ITEMS INTO GS_ITEM)
├── Header (☑ at start + ☑ on each page) : titres de colonnes
├── Main Area
│   ├── PROGRAM LINES "CUMUL" (avant la ligne) :
│   │     input GS_ITEM, output GV_REPORT, GV_PAGE_TOTAL
│   │     code :  GV_REPORT     = GV_REPORT     + GS_ITEM-MONTANT.
│   │             GV_PAGE_TOTAL = GV_PAGE_TOTAL + GS_ITEM-MONTANT.
│   └── ligne L1 : &GS_ITEM-POS& | &GS_ITEM-DESIGNATION& | &GS_ITEM-QUANTITE&
│                  | &GS_ITEM-PRIX_UNITAIRE& | &GS_ITEM-MONTANT&
└── Footer : rien (les totaux sont dans une fenêtre dédiée, voir dessous)
```

**Report de page (carry forward)** : la fenêtre `WINDOW_REPORT` (pages NEXT uniquement)
affiche `&GV_REPORT&` = cumul des pages précédentes. Comme les PROGRAM LINES s'exécutent
au fil de la boucle, la valeur affichée en haut d'une page NEXT est exactement le cumul à
la fin de la page précédente. Événement de page à connaître : la fenêtre est simplement
absente de FIRST — pas besoin de condition.

**Totaux en dernière page seulement** : à la fin de MAIN (APRÈS le nœud TABLE, donc rendu
là où le tableau se termine) :

```
FOLDER F_TOTAUX
├── TEXT : "Total HT :  &IS_HEADER-MONTANT_HT&  &IS_HEADER-DEVISE&"
├── TEXT : "TVA &IS_HEADER-TAUX_TVA& % :  &IS_HEADER-MONTANT_TVA&"
└── TEXT : "Total TTC : &IS_HEADER-MONTANT_TTC&"
```

**Mention conditionnelle** (onglet *Conditions* d'un nœud TEXT) : par ex. afficher
« Exonéré de TVA — art. 92 CGI » seulement si `IS_HEADER-MONTANT_TVA = 0`.

**Calculs formulaire vs driver — la question d'entretien** : ici les totaux d'en-tête sont
calculés **dans le driver** (fiable, débogable, testable) et le cumul de report **dans le
formulaire** (PROGRAM LINES, car il dépend de la pagination que seul le formulaire connaît).
Règle : tout ce qui ne dépend pas de la mise en page se calcule dans le driver.

## Rattachement NAST (sur l'appliance S/4 avec données SD)

1. `NACE` → application **V3** (factures) → *Output types* → copier `RD00` en `ZRD0`.
2. Onglet *Processing routines* : Program = `ZSF_FACTURE_NAST`, Form routine = `ENTRY`,
   (champ PDF/SmartForm = `ZSF_FACTURE` selon la version d'écran).
3. La routine `ENTRY` ([src/.../ZSF_FACTURE_NAST.prog.abap](src/Source%20Code%20Library/Programs/ZSF_FACTURE_NAST.prog.abap))
   lit `NAST-OBJKY` (n° de facture), sélectionne VBRK/VBRP, remplit ZSFA_* et appelle le
   même SmartForm. VF02 → Extras → Output → ZRD0 → l'impression part par la détermination
   de messages. C'est ce circuit (TNAPR/NAST → ENTRY → form) qu'on te demandera de déboguer
   en mission.

## Test

Driver F8 : 18 postes de démo → 2-3 pages. Vérifier : adresse uniquement page 1, report
en haut des pages 2+, en-têtes de colonnes répétés, totaux uniquement à la fin, mention
TVA conditionnelle (mettre le taux à 0 sur l'écran de sélection pour la voir).
