# 02 — Bon de livraison (le projet signature)

Le même BL que tu as construit en **JasperReports** dans Transport-Livraison, refait en
**SmartForm** (puis en Adobe Form) : en-tête client/voyage/chauffeur, tableau des articles
avec en-tête répété, **code-barres** du numéro de BL, zone de signature.
Argument d'entretien unique : comparer 3 technologies de formulaire sur le même document réel.

## Objets à créer

| Objet | Nom | Où |
|---|---|---|
| Structures | `ZSBL_HEADER`, `ZSBL_ITEM` | ADT ([src/Dictionary/Structures/](src/Dictionary/Structures/)) |
| Code-barres système | `ZBC_CD128` | SE73 |
| Style | `ZSTYLE_BL` (avec format car. `BC` → code-barres) | SMARTSTYLES |
| SmartForm | `ZSF_BON_LIVRAISON` | SMARTFORMS |
| Driver | `ZSF_BL_DRIVER` | ADT ([src/Source Code Library/Programs/ZSF_BL_DRIVER.prog.abap](src/Source%20Code%20Library/Programs/ZSF_BL_DRIVER.prog.abap)) |

## Étape 1 — Code-barres (SE73)

SE73 → **System bar codes** → Change → Create (bouton « nouvelle technologie ») →
`ZBC_CD128`, symbologie **Code 128**, largeur module ~0,35 mm, hauteur ~13 mm.
Puis SMARTSTYLES → style `ZSTYLE_BL` → **Character Formats** → `BC` → onglet
*Standard Settings* → Bar code = `ZBC_CD128`.

> QR code : possible en SmartForms seulement si le kernel/type de périphérique le supporte
> (symbologie QR dans SE73 « new technology » sur systèmes récents). Sinon c'est un
> argument pour Adobe Forms, qui a un objet QR natif — à dire tel quel en entretien.

## Étape 2 — Le formulaire (SMARTFORMS)

**Interface :**

```
Import :  IS_HEADER  TYPE ZSBL_HEADER
Tables :  GT_ITEMS   LIKE ZSBL_ITEM
```

**Arborescence :**

```
PAGE1 (A4 portrait, page suivante = PAGE1)
├── WINDOW_ENTETE (secondary, haut de page — répétée sur CHAQUE page)
│   ├── TEXT : "BON DE LIVRAISON N° &IS_HEADER-NUMERO_BL&"
│   ├── TEXT : client — &IS_HEADER-CLIENT_NOM&, &IS_HEADER-CLIENT_ADRESSE&
│   └── TEXT : "Voyage &IS_HEADER-VOYAGE& — Chauffeur &IS_HEADER-CHAUFFEUR&
│               — Véhicule &IS_HEADER-VEHICULE& — le &IS_HEADER-DATE_BL(D)&"
├── WINDOW_BARCODE (secondary, en haut à droite)
│   └── TEXT T_BC : "&IS_HEADER-NUMERO_BL&" avec format de caractère BC
│        → le texte s'imprime en Code 128 scannable
├── MAIN (main window)
│   └── TABLE TAB_ITEMS  (boucle sur GT_ITEMS)
│        ├── Onglet Data : Loop sur GT_ITEMS INTO GS_ITEM (var. globale, cf. Global Def.)
│        ├── Ligne type L1 : 5 colonnes (Pos | Article | Désignation | Qté | Unité)
│        ├── Header (☑ "at start of table" + ☑ "on each page") : ligne de titres
│        │    → C'EST ça "l'en-tête répété par page" : coché = répété
│        └── Main Area : cellules &GS_ITEM-POS&, &GS_ITEM-ARTICLE&, etc.
└── WINDOW_SIGNATURE (secondary, bas de page)
     ├── TEXT : "Reçu conforme le ____/____/______"
     └── TEXT : "Nom et signature du client :" + cadre (bordure de fenêtre)
```

Global Definitions (onglet Global Data) : `GS_ITEM TYPE ZSBL_ITEM` (la variable de boucle
de la table — piège classique : elle ne se déclare pas dans l'interface mais ici).

## Étape 3 — Driver

Le driver ajoute une brique importante : **récupérer l'OTF et le convertir en PDF**
(`getotf` + `CONVERT_OTF` + `GUI_DOWNLOAD`) — exactement ce que faisait ton backend Java
avec Jasper (`/bl/imprimer`), version ABAP. Coller, activer, F8.

## Étape 4 — Variante Adobe Form (quand tu as un ADS)

1. SFP → **Interface** `ZAFI_BON_LIVRAISON` : mêmes paramètres (IS_HEADER, GT_ITEMS).
2. SFP → **Form** `ZAF_BON_LIVRAISON` : glisser les champs du contexte dans le layout
   (Designer) ; le tableau = Subform « Body Row » liée à `GT_ITEMS` avec
   *Repeat subform for each data item* ; l'en-tête répété = subform d'en-tête avec
   *Include Header Row in Subsequent Pages*.
3. Code-barres : objet **Code 128** (ou **QR Code**) de la palette, binding sur `NUMERO_BL`.
4. Driver : même squelette que le projet 06 (FP_JOB_OPEN → FM généré → FP_JOB_CLOSE).

## Comparatif à préparer pour l'entretien

| Critère | JasperReports (ton stage) | SmartForms | Adobe Forms |
|---|---|---|---|
| Éditeur | Jaspersoft Studio | SMARTFORMS (GUI) | LiveCycle Designer |
| Rendu | lib Java (JRXML) | moteur intégré ABAP (OTF) | serveur ADS (XDP→PDF) |
| QR/Barcode | natif | SE73 (limité QR) | natif |
| Interactif | non | non | **oui** |
| Où on le trouve | hors SAP | legacy massif ECC/S4 | cible stratégique SAP |
