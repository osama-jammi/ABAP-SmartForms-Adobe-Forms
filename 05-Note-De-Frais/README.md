# 05 — Note de frais PDF (le pont avec ton RAP)

Impression d'une note de frais : en-tête (titre, employé, statut coloré), lignes de
dépense, bloc d'approbation. **Même modèle de données que ton
[RAP-Travel-Expense-Manager](../../RAP-Travel-Expense-Manager)** — les tables
`ZTEM_RAPORT`/`ZTEM_ITEM` sont recréées à l'identique sur le système on-premise.
Cohérence de portfolio : la même note de frais existe en Fiori Elements, en UI5
freestyle, et maintenant en PDF SmartForm.

## Objets à créer

| Objet | Nom | Où |
|---|---|---|
| Tables | `ZTEM_RAPORT`, `ZTEM_ITEM` | ADT ([src/Dictionary/Database Tables/](src/Dictionary/Database%20Tables/)) — mêmes définitions que sur BTP |
| Génération de données | `ZTEM_DATA_GEN_ONPREM` | ADT (version report classique de ta classe `ZCL_TEM_DATA_GEN`) |
| SmartForm | `ZSF_NOTE_FRAIS` | SMARTFORMS |
| Driver | `ZSF_NOTE_FRAIS_DRIVER` | ADT |

## Le formulaire (SMARTFORMS)

**Interface :**

```
Import :  IS_RAPORT       TYPE ZTEM_RAPORT
          IV_STATUT_TEXTE TYPE CHAR20      " libelle du statut (fourni par le driver)
Tables :  GT_ITEMS        LIKE ZTEM_ITEM
```

**Global Definitions :** `GS_ITEM TYPE ZTEM_ITEM`.

**Arborescence :**

```
PAGE1 (A4 portrait)
├── WINDOW_ENTETE
│   ├── TEXT : "NOTE DE FRAIS — &IS_RAPORT-REPORT_TITLE&"
│   ├── TEXT : "Employé : &IS_RAPORT-EMPLOYEE_ID&"
│   └── ALTERNATIVE A_STATUT  ← le concept nouveau de ce projet
│         condition : IS_RAPORT-STATUS = 'A'
│         ├── TRUE  : TEXT "Statut : APPROUVÉE" (format car. vert/gras)
│         └── FALSE : ALTERNATIVE imbriquée sur 'R'
│               ├── TRUE  : TEXT "Statut : REJETÉE" (rouge)
│               └── FALSE : TEXT "Statut : &IV_STATUT_TEXTE&"
│         (le nœud Alternative = le IF/ELSE du formulaire ; l'équivalent
│          de ta criticality Fiori, refait à la main)
├── MAIN
│   ├── TABLE TAB_DEPENSES (loop GT_ITEMS INTO GS_ITEM)
│   │    colonnes : Pos | Type | Description | Date | Montant | Devise
│   │    Header ☑ répété par page
│   └── TEXT (après la table) : "TOTAL : &IS_RAPORT-TOTAL_AMOUNT&
│         &IS_RAPORT-CURRENCY&"  — le total vient de la table (déjà
│         calculé par ta détermination RAP calcTotalAmount : on ne
│         recalcule PAS ce que le backend calcule déjà)
└── WINDOW_APPROBATION (bas de page)
     ├── TEXT : "Soumise le : &IS_RAPORT-SUBMITTED_AT&"  (timestamp)
     ├── TEXT : "Visa employé : ______________"
     └── TEXT : "Visa superviseur : ______________"
        + condition sur la fenêtre : visible seulement si STATUS <> 'D'
          (une note brouillon n'a pas de bloc d'approbation)
```

## Ordre de mise en route

1. Coller/activer les 2 tables dans ADT.
2. F8 sur `ZTEM_DATA_GEN_ONPREM` → 3 notes de frais de démo (mêmes données que sur BTP).
3. Construire le formulaire, coller le driver, F8 : la recherche se fait par titre
   (`p_titre`, recherche libre) — le driver montre le `SELECT ... LIKE` + gestion
   « aucun résultat ».

## L'argument portfolio

Même document, quatre restitutions : **Fiori Elements** (généré), **UI5 freestyle**
(codé), **SmartForm PDF** (imprimé), et les données naissent dans ton BO **RAP**.
En entretien, ça permet de répondre à « comment sortez-vous un PDF depuis une appli
Fiori ? » avec une vraie comparaison (SmartForm on-prem vs Adobe vs génération côté
frontend), vécue sur ton propre cas.
