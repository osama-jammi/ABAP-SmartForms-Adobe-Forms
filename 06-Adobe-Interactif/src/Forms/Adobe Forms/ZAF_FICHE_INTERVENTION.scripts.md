# Scripts du formulaire ZAF_FICHE_INTERVENTION

À coller dans LiveCycle Designer (palette **Script Editor**, choisir l'objet + l'événement
+ le langage indiqués). Rappel : **FormCalc** s'exécute très bien pour les calculs simples ;
**JavaScript** pour la logique et les messages. Les deux tournent *dans le PDF* (client),
pas en ABAP.

## 1. Date du jour par défaut — champ `DATE_INTERV`, événement `initialize`, FormCalc

```
if (HasValue($) == 0) then
  $ = num2date(date(), "YYYYMMDD")
endif
```

## 2. Description obligatoire si Panne ou Accident — champ `TYPE_INTERV`, événement `exit`, JavaScript

```javascript
var oDesc = xfa.resolveNode("$record.IS_INTERVENTION.DESCRIPTION");
var oDescField = DESCRIPTION;   // reference directe au champ voisin (meme subform)

if (this.rawValue == "PANN" || this.rawValue == "ACCD") {
    DESCRIPTION.mandatory = "error";           // champ requis
    DESCRIPTION.caption.font.weight = "bold";
} else {
    DESCRIPTION.mandatory = "disabled";
    DESCRIPTION.caption.font.weight = "normal";
}
```

## 3. Contrôle kilométrage — champ `KM_VEHICULE`, événement `validate`, JavaScript

```javascript
// true = valide ; false declenche le message de validation du champ
(this.rawValue == null) || (this.rawValue > 0 && this.rawValue < 2000000)
```

(Onglet Object → Value → *Validation Script Message* : « Kilométrage invalide ».)

## 4. Bouton « Vérifier la fiche » — événement `click`, JavaScript

```javascript
var aErreurs = [];

if (TYPE_INTERV.rawValue == null || TYPE_INTERV.rawValue == "") {
    aErreurs.push("- Type d'intervention non choisi");
}
if ((TYPE_INTERV.rawValue == "PANN" || TYPE_INTERV.rawValue == "ACCD")
    && (DESCRIPTION.rawValue == null || DESCRIPTION.rawValue == "")) {
    aErreurs.push("- Description obligatoire pour une panne / un accident");
}
if (DUREE_HEURES.rawValue == null || DUREE_HEURES.rawValue <= 0) {
    aErreurs.push("- Durée manquante ou nulle");
}

if (aErreurs.length > 0) {
    xfa.host.messageBox("Fiche incomplète :\n" + aErreurs.join("\n"),
                        "Vérification", 3);
} else {
    xfa.host.messageBox("Fiche complète — vous pouvez l'enregistrer et la renvoyer.",
                        "Vérification", 3);
}
```

## 5. Durée en toutes lettres dans le récap (optionnel) — champ texte `RECAP`, événement `calculate`, FormCalc

```
concat("Intervention ", TYPE_INTERV, " du ", num2date(date2num(DATE_INTERV, "YYYYMMDD"), "DD/MM/YYYY"),
       " - ", DUREE_HEURES, " h")
```

## Notes de binding

- Les noms ci-dessus supposent que les champs ont été glissés depuis la **Data View**
  (binding `$record.IS_INTERVENTION.<CHAMP>`) et gardent leur nom DDIC.
- Si un script ne « voit » pas un champ voisin, préfixer par le subform :
  `xfa.resolveNode("FICHE.DESCRIPTION")` — la hiérarchie exacte se lit dans la palette
  *Hierarchy* du Designer.
- Tester les scripts avec **Preview PDF** du Designer (nécessite le rendu dynamique,
  cf. Form Properties → Defaults → Dynamic XML Form).
