@EndUserText.label : 'BL - Ligne article (SmartForm/Adobe)'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
define structure zsbl_item {

  pos         : abap.numc(3);      // position
  article     : abap.char(18);     // code article
  designation : abap.char(60);
  // DEC plutot que QUAN : QUAN exigerait un champ unite de reference
  // (contrainte DDIC) ; pour un formulaire, DEC + UNIT separes suffisent
  quantite    : abap.dec(13,3);
  unite       : abap.unit(3);

}
