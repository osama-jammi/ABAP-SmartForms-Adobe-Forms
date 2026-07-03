@EndUserText.label : 'Facture - En-tete (SmartForm)'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
define structure zsfa_header {

  numero_facture      : abap.char(10);
  date_facture        : abap.dats;
  client_nom          : abap.char(60);
  client_adresse      : abap.char(80);
  client_ville        : abap.char(40);
  client_ice          : abap.char(20);  // identifiant fiscal du client
  devise              : abap.cuky;
  taux_tva            : abap.dec(5,2);  // en %
  // montants calcules dans le DRIVER (pas dans le formulaire) :
  montant_ht          : abap.dec(15,2);
  montant_tva         : abap.dec(15,2);
  montant_ttc         : abap.dec(15,2);
  conditions_paiement : abap.char(60);

}
