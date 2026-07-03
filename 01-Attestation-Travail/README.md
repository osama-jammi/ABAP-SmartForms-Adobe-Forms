# 01 — Attestation de travail (l'échauffement)

Document d'une page : logo, texte avec variables, date en toutes lettres, bloc signature.
Objectif : maîtriser **le pattern driver** (`SSF_FUNCTION_MODULE_NAME` → appel du FM généré),
l'interface du formulaire, les text modules SO10 et la traduction.

## Objets à créer

| Objet | Nom | Où |
|---|---|---|
| Structure DDIC | `ZSAT_ATTESTATION` | ADT (coller [src/Dictionary/Structures/ZSAT_ATTESTATION.tabl.asddls](src/Dictionary/Structures/ZSAT_ATTESTATION.tabl.asddls)) |
| Text module | `ZSO10_ATTESTATION_CORPS` | SO10 (texte ci-dessous) |
| Style | `ZSTYLE_ATTESTATION` | SMARTSTYLES |
| SmartForm | `ZSF_ATTESTATION` | SMARTFORMS |
| Driver | `ZSF_ATTESTATION_DRIVER` | ADT (coller [src/Source Code Library/Programs/ZSF_ATTESTATION_DRIVER.prog.abap](src/Source%20Code%20Library/Programs/ZSF_ATTESTATION_DRIVER.prog.abap)) |
| Logo | `ZLOGO_SOCIETE` | SE78 (import BMP) |

## Étape 1 — Text module (SO10)

SO10 → nom `ZSO10_ATTESTATION_CORPS`, ID texte `ST`, langue `FR`. Contenu (les `&...&`
sont les champs du formulaire) :

```
Nous soussignés, la société &IS_ATT-SOCIETE&, attestons que
&IS_ATT-NOM_SALARIE& est employé(e) au sein de notre société
depuis le &IS_ATT-DATE_EMBAUCHE& en qualité de &IS_ATT-FONCTION&.

La présente attestation est délivrée à l'intéressé(e) pour servir
et valoir ce que de droit.
```

## Étape 2 — Style (SMARTSTYLES)

`ZSTYLE_ATTESTATION` : paragraphe `P1` (Times 12, justifié, interligne 1,5 — corps),
`T1` (Times 16 gras centré — titre), format de caractère `C1` (gras).

## Étape 3 — Le formulaire (SMARTFORMS)

**Interface (onglet Form Interface → Import) :**

```
IS_ATT   TYPE ZSAT_ATTESTATION
```

**Global Settings → Form Attributes** : page A4 portrait, style par défaut `ZSTYLE_ATTESTATION`.

**Arborescence des nœuds :**

```
PAGE1 (A4, mode d'impression PORTRAIT)
├── WINDOW_LOGO      (secondary, 2×2 cm en haut à droite)
│   └── GRAPHIC : ZLOGO_SOCIETE (SE78, BMP couleur)
├── WINDOW_TITRE     (secondary, pleine largeur, y=4cm)
│   └── TEXT T_TITRE (para T1) : "ATTESTATION DE TRAVAIL"
├── MAIN             (main window, y=6cm, hauteur 16cm)
│   └── TEXT T_CORPS : type "Include Text"
│         Text Name = ZSO10_ATTESTATION_CORPS, Object = TEXT, ID = ST
│         ☑ "No error if no text exists" décoché (pour voir les erreurs)
└── WINDOW_SIGNATURE (secondary, bas de page à droite)
    ├── TEXT T_LIEU_DATE : "Fait à &IS_ATT-VILLE&, le &IS_ATT-DATE_LETTRES&"
    └── TEXT T_SIGNATAIRE : "&IS_ATT-SIGNATAIRE&" + 3 lignes vides + "Signature et cachet"
```

Détails qui comptent :
- `&IS_ATT-DATE_EMBAUCHE&` s'affiche brut (`20240901`) → utiliser l'option de formatage
  SmartForms `&IS_ATT-DATE_EMBAUCHE(D)&` ou passer la date déjà formatée (le driver fournit
  aussi `DATE_LETTRES` construite en ABAP — compare les deux approches).
- Fenêtre MAIN obligatoire même pour une page : c'est elle qui porte le flux principal.

## Étape 4 — Driver

Coller le programme, l'activer, F8. Le driver montre le trio d'entretien :
1. `SSF_FUNCTION_MODULE_NAME` (le nom du FM généré change par système → jamais en dur) ;
2. remplissage de la structure ;
3. appel du FM généré avec `control_parameters` / `output_options` + gestion des exceptions.

## Étape 5 — Traduction (SE63)

SE63 → Translation → ABAP Objects → Other Long Texts → **SSF** SmartForms →
`ZSF_ATTESTATION` FR→EN. Traduire aussi le SO10 (même transaction, catégorie Text).
Test : `gs_control-langu = 'E'` dans le driver → le formulaire sort en anglais.
Question d'entretien : *« comment sortent les textes non traduits ? »* → dans la langue de
secours du formulaire, d'où l'importance de la langue originale.

## Test

- F8 avec aperçu → contrôler logo, gras, justification, date en lettres.
- Vider le nom → le driver montre la gestion d'erreur.
- Changer la langue → version anglaise.
