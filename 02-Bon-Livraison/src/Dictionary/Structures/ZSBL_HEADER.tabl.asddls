@EndUserText.label : 'BL - En-tete (SmartForm/Adobe)'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
define structure zsbl_header {

  numero_bl      : abap.char(10);  // numero du bon de livraison (-> code-barres)
  date_bl        : abap.dats;
  client_nom     : abap.char(60);
  client_adresse : abap.char(80);
  client_ville   : abap.char(40);
  voyage         : abap.char(10);  // reference du voyage (cf. Transport-Livraison)
  chauffeur      : abap.char(40);
  vehicule       : abap.char(20);  // immatriculation

}
