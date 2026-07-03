@EndUserText.label : 'Facture - Poste (SmartForm)'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
define structure zsfa_item {

  pos           : abap.numc(3);
  designation   : abap.char(60);
  quantite      : abap.dec(13,3);
  unite         : abap.unit(3);
  prix_unitaire : abap.dec(15,2);
  montant       : abap.dec(15,2);  // quantite * prix_unitaire (calcule driver)

}
