@EndUserText.label : 'Etiquette colis (SmartForm)'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
define structure zset_colis {

  numero_colis  : abap.char(20);   // -> code-barres Code 128
  destinataire  : abap.char(60);
  adresse       : abap.char(80);
  ville         : abap.char(40);
  numero_voyage : abap.char(10);
  poids         : abap.dec(7,3);
  unite_poids   : abap.unit(3);

}
