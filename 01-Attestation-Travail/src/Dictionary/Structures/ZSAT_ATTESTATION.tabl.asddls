@EndUserText.label : 'Attestation de travail - donnees du formulaire'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
define structure zsat_attestation {

  nom_salarie   : abap.char(60);   // nom complet du salarie
  fonction      : abap.char(40);   // poste occupe
  date_embauche : abap.dats;       // date d'entree
  societe       : abap.char(60);   // raison sociale
  ville         : abap.char(40);   // lieu d'edition
  date_edition  : abap.dats;       // date du jour
  date_lettres  : abap.char(60);   // date formatee "2 juillet 2026"
  signataire    : abap.char(60);   // nom + fonction du signataire

}
