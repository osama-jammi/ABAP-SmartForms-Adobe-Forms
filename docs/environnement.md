# Mise en place de l'environnement

## Option A — ABAP Platform Trial en Docker (gratuit, recommandé pour démarrer)

Image officielle SAP (ABAP Platform 1909/2022 Developer Edition) :

```bash
docker pull sapse/abap-platform-trial:latest
docker run --stop-timeout 3600 -i --name a4h -h vhcala4hci \
  -p 3200:3200 -p 3300:3300 -p 8443:8443 -p 30213:30213 -p 50000:50000 -p 50001:50001 \
  sapse/abap-platform-trial:latest -agree-to-license
```

- Prévois **~16 Go de RAM** alloués à Docker et ~150 Go de disque.
- Connexion SAP GUI : serveur `localhost`, instance `00`, système `A4H`, client `001`,
  utilisateur `DEVELOPER` (mot de passe dans la doc de l'image sur hub.docker.com).
- Connexion ADT : même hôte/instance dans « New ABAP Project ».
- **Inclus** : SMARTFORMS, SFP (design), SO10, SE78, SE73, abapGit installable.
- **Non inclus** : ADS → le rendu PDF des Adobe Forms échoue (`ADS: connection error`).
  Les SmartForms, eux, se rendent nativement (spool/aperçu/OTF) sans serveur externe.

## Option B — S/4HANA Fully-Activated Appliance (SAP CAL)

- https://cal.sap.com → appliance « S/4HANA Fully-Activated » → déployée sur ton compte
  cloud (AWS/Azure/GCP). Licence d'essai 30 jours, coût d'infrastructure à l'heure —
  **éteins l'instance** quand tu ne travailles pas.
- Inclut **ADS configuré** → Adobe Forms de bout en bout (design + rendu + interactif),
  et des données SD/MM réelles pour brancher la facture sur NAST.

## Adobe LiveCycle Designer (poste de travail)

Le layout Adobe se dessine dans **Adobe LiveCycle Designer**, installé en même temps que
SAP GUI pour Windows (composant optionnel dans l'installeur SAP GUI — coche « Adobe
LiveCycle Designer »). Sans lui, la transaction SFP ne peut pas ouvrir l'onglet Layout.

## Vérifier ADS (quand tu en as un)

- Test technique : report standard `FP_TEST_00` (SE38) → doit produire un PDF.
- Connexion : transaction `SM59` → destination `ADS` (HTTP) ; user technique `ADSUSER`.
- Si `FP_TEST_00` sort un PDF, tout le projet 6 fonctionnera.

## Rappel BTP (ton trial RAP)

En ABAP Cloud il n'y a **ni SMARTFORMS ni SFP**. L'équivalent cloud est le service BTP
« Forms Service by Adobe » + l'output management basé sur des templates XDP stockés dans
le référentiel — hors périmètre de ce repo (mais bon à citer en entretien).
