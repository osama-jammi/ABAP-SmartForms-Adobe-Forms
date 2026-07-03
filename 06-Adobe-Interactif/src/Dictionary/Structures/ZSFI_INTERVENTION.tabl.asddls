@EndUserText.label : 'Fiche intervention chauffeur (Adobe interactif)'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
define structure zsfi_intervention {

  // pre-rempli par ABAP (champs read-only dans le PDF)
  chauffeur    : abap.char(40);
  vehicule     : abap.char(20);
  numero_fiche : abap.char(12);

  // saisi par le chauffeur dans le PDF
  date_interv  : abap.dats;
  type_interv  : abap.char(4);    // PANN/ENTR/ACCD/AUTR (drop-down)
  km_vehicule  : abap.int4;
  duree_heures : abap.dec(5,2);
  description  : abap.char(255);
  valide_par   : abap.char(40);

}
