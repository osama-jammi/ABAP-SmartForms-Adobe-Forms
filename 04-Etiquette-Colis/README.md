# 04 — Étiquette colis avec code-barres

Étiquette 10×15 cm : une par colis, code-barres du numéro de colis, positionnement au
millimètre, texte pivoté à 90°. Court mais très formateur sur la gestion fine du layout.

## Objets à créer

| Objet | Nom | Où |
|---|---|---|
| Structure | `ZSET_COLIS` | ADT ([src/Dictionary/Structures/ZSET_COLIS.tabl.asddls](src/Dictionary/Structures/ZSET_COLIS.tabl.asddls)) |
| Code-barres | `ZBC_CD128` (réutilisé du projet 02) | SE73 |
| SmartForm | `ZSF_ETIQUETTE` | SMARTFORMS |
| Driver | `ZSF_ETIQUETTE_DRIVER` | ADT |

## Le format papier — deux options

**Option simple (recommandée pour commencer)** : le format standard **A6** fait
105×148 mm ≈ ton étiquette 10×15. Page du formulaire : format A6, orientation portrait.
Zéro customizing.

**Option complète (pour apprendre SPAD)** : créer un vrai format 100×150 mm :
1. `SPAD` → *Full administration* → onglet *Device types* → bouton **Page formats** →
   créer `Z10X15` (largeur 100 mm, hauteur 150 mm, portrait).
2. Toujours dans SPAD → **Format types** → créer `Z10X15` de type page `Z10X15`,
   utilisable par les types de périphérique dont ton imprimante d'étiquettes.
3. Dans le SmartForm, la page référence ce format.
En entretien : c'est exactement la mécanique demandée pour les imprimantes Zebra & co
(types de périphérique dédiés, voire SAPscript/SmartForms → ZPL via device type).

## Le formulaire (SMARTFORMS)

**Interface :**

```
Tables : GT_COLIS LIKE ZSET_COLIS
```

**Global Definitions :** `GS_COLIS TYPE ZSET_COLIS`.

**Le principe « une étiquette par page »** : la fenêtre MAIN occupe TOUTE la page.
Le nœud TABLE boucle sur `GT_COLIS` ; chaque itération remplit une étiquette complète et
un nœud COMMAND force le saut de page → l'étiquette N+1 part sur une page neuve.

```
PAGE1 (format A6 ou Z10X15, Next Page = PAGE1)
└── MAIN (pleine page : marges 5 mm partout)
    └── LOOP L_COLIS (onglet Data : GT_COLIS INTO GS_COLIS)
        ├── TEXT T_DEST     : &GS_COLIS-DESTINATAIRE&  (police 14 gras)
        │     position : Output Options → origine 5mm/10mm — LE réflexe
        │     "positionnement au millimètre" = tout se règle en Output Options
        ├── TEXT T_ADRESSE  : &GS_COLIS-ADRESSE&, &GS_COLIS-VILLE&
        ├── TEXT T_BC       : &GS_COLIS-NUMERO_COLIS& (format car. BC → Code 128)
        ├── TEXT T_INFOS    : "Voyage &GS_COLIS-NUMERO_VOYAGE& — Poids
        │                     &GS_COLIS-POIDS& &GS_COLIS-UNITE_POIDS&"
        └── COMMAND C_SAUT  : ☑ "Go to new page" → PAGE1
              + onglet Conditions : seulement si PAS le dernier colis
              (sinon page blanche finale) → condition sur un compteur, cf. note
```

Note anti-page-blanche : déclare `GV_INDEX TYPE I` et `GV_TOTAL TYPE I` en Global Data,
remplis `GV_TOTAL` dans l'Initialization (`GV_TOTAL = lines( GT_COLIS ).` — input GT_COLIS,
output GV_TOTAL), incrémente `GV_INDEX` dans un PROGRAM LINES au début de la boucle, et
mets sur le COMMAND la condition `GV_INDEX <> GV_TOTAL`.

**Texte pivoté** : la mention latérale (ex. « FRAGILE ») se met dans une **fenêtre
secondaire** étroite sur le bord, avec *Output Options → Rotation = 90°*. La rotation est
un attribut de fenêtre, pas de texte — piège classique.

## Driver

Génère N colis de démo et imprime N étiquettes. Sur imprimante PDF (LP01 + aperçu),
tu vérifies le rendu page par page.
