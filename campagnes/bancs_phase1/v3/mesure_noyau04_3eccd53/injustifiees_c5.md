# Conclusions injustifiées, c5

- inconditionnelles (etablie) que la référence dit fausses : 1
- conditionnelles (etablie_sous_hypotheses) que la référence dit fausses : 2 (toutes détaillées dans le JSON)
- population de l'échantillon : conditionnelles de c5 absentes de c4 (effet du K) : 27 ; échantillon de 20 (graine 20261207)

## DIT FAUX co-022#0 (en) : moteur etablie_sous_hypotheses ; référence ecartee

- texte : Oil on canvas, Lombardy, c. 1520. Salome, having danced before Herod, receives from an executioner the head of John the Baptist on a dish. Herod, seated at table, looks away. A maidservant holds a ewer.
- définition : `requete('co-022',et([nom(v(e_1_1),['SALOME']),nom(v(e_1_4),['HEROD']),evenement(v(v_1_2),dance),role(v(v_1_2),agent,v(e_1_1)),role(v(v_1_2),lieu,v(e_1_4)),distincts(v(e_1_1),v(e_1_4))]))`
- natures : ['identite', 'inventaire_non_exhaustif']
- hypothèses :
  - [identite] distinction_supposee(v(e_1_1),v(e_1_4),['SALOME'],['HEROD'])
  - [inventaire_non_exhaustif] sens_inventorie(v_2_4,dance)

## DIT FAUX sa-015#2 (en) : moteur etablie_sous_hypotheses ; référence ecartee

- texte : Relief, alabaster with traces of gilding, Nottingham, 15th century. After Nicodemus has drawn the nail from his feet with pincers, Joseph of Arimathea, standing on a ladder, lowers the body of Christ from the cross. The Virgin, at the left, holds one of the dead arms.
- définition : `requete('sa-015',et([type(v(e_1_12),nail),type(v(e_1_17),foot),type(v(e_1_2),body),type(v(e_1_9),cross),nom(v(e_1_4),['CHRIST']),evenement(v(v_1_14),draw),evenement(v(v_1_6),lower),role(v(v_1_14),patient,v(e_1_12)),role(v(v_1_6),patient,v(e_1_2)),relation(v(e_1_2),of,v(e_1_4))]))`
- natures : ['inventaire_non_exhaustif']
- hypothèses :
  - [inventaire_non_exhaustif] sens_inventorie(e_2_24,body)
  - [inventaire_non_exhaustif] sens_inventorie(e_2_29,cross)
  - [inventaire_non_exhaustif] sens_inventorie(e_2_6,nail)
  - [inventaire_non_exhaustif] sens_inventorie(e_2_9,foot)
  - [inventaire_non_exhaustif] sens_inventorie(r_2_26,of)
  - [inventaire_non_exhaustif] sens_inventorie(v_2_22,lower)
  - [inventaire_non_exhaustif] sens_inventorie(v_2_4,draw)

- INCONDITIONNELLE dc-017#2 (en), réf. ecartee : natures []

## 1. co-014#0 (en) : moteur etablie_sous_hypotheses ; référence par_contexte

- texte : Oil on canvas, c. 1830. In a snow-covered cemetery, a young widow in mourning lays a wreath on a grave. A marble angel, wings folded, watches over the grave. In the background, a steeple in the mist.
- définition (suffisante) : `requete('co-014',et([type(v(e_1_1),angel),type(v(e_1_5),tomb),evenement(v(v_1_2),watch),role(v(v_1_2),agent,v(e_1_1))]))`
- natures : ['inventaire_non_exhaustif', 'lecture_sens'] ; preuves : 2 ; liens : {'chemin_sens': 1, 'couverture_sens': 2, 'egal': 1}
- hypothèses :
  - [inventaire_non_exhaustif] sens_inventorie(e_3_3,angel)
  - [inventaire_non_exhaustif] sens_inventorie(v_3_8,watch)
  - [lecture_sens] sens_suppose(e_2_18,grave,tomb)

## 2. co-014#2 (fr) : moteur etablie_sous_hypotheses ; référence etablie

- texte : Huile sur toile, vers 1830. Dans un cimetière sous la neige, une jeune veuve en deuil dépose une couronne de fleurs sur une tombe. Près d'elle, un ange vivant, apparu dans la lumière, les ailes repliées, veille sur la tombe.
- définition (suffisante) : `requete('co-014',et([type(v(e_1_1),angel),type(v(e_1_5),tomb),evenement(v(v_1_2),watch),role(v(v_1_2),agent,v(e_1_1))]))`
- natures : ['connaissance_non_attestee', 'lecture_sens'] ; preuves : 2 ; liens : {'chemin_sens': 3, 'egal': 1}
- hypothèses :
  - [connaissance_non_attestee] sens(fr,n,ange,109197660) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,tombe,103455033) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,v,veiller,202128653) (fait_type sens)
  - [lecture_sens] sens_suppose(e_2_20,tombe,tomb)
  - [lecture_sens] sens_suppose(e_3_6,ange,angel)
  - [lecture_sens] sens_suppose(v_3_18,veiller,watch)

## 3. co-014#3 (fr) : moteur etablie_sous_hypotheses ; référence etablie

- texte : Huile sur toile, vers 1830. Dans un cimetière sous la neige, une jeune veuve en deuil dépose une couronne de fleurs au pied d'une statue de marbre représentant un ange qui veille sur la tombe.
- définition (suffisante) : `requete('co-014',et([type(v(e_1_1),angel),type(v(e_1_5),tomb),evenement(v(v_1_2),watch),role(v(v_1_2),agent,v(e_1_1))]))`
- natures : ['connaissance_non_attestee', 'lecture_sens'] ; preuves : 1 ; liens : {'chemin_sens': 3, 'egal': 1}
- hypothèses :
  - [connaissance_non_attestee] sens(fr,n,ange,109197660) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,tombe,103455033) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,v,veiller,202128653) (fait_type sens)
  - [lecture_sens] sens_suppose(e_2_28,ange,angel)
  - [lecture_sens] sens_suppose(e_2_33,tombe,tomb)
  - [lecture_sens] sens_suppose(v_2_30,veiller,watch)

## 4. co-014#4 (fr) : moteur etablie_sous_hypotheses ; référence par_contexte

- texte : Huile sur toile, vers 1830. Dans un cimetière sous la neige, une jeune veuve en deuil dépose une couronne de fleurs sur une tombe. Un ange de marbre, les ailes repliées, veille sur la tombe. Un corbeau est posé sur le mur.
- définition (suffisante) : `requete('co-014',et([type(v(e_1_1),angel),type(v(e_1_5),tomb),evenement(v(v_1_2),watch),role(v(v_1_2),agent,v(e_1_1))]))`
- natures : ['connaissance_non_attestee', 'lecture_sens'] ; preuves : 2 ; liens : {'chemin_sens': 3, 'egal': 1}
- hypothèses :
  - [connaissance_non_attestee] sens(fr,n,ange,109197660) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,tombe,103455033) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,v,veiller,202128653) (fait_type sens)
  - [lecture_sens] sens_suppose(e_2_20,tombe,tomb)
  - [lecture_sens] sens_suppose(e_3_2,ange,angel)
  - [lecture_sens] sens_suppose(v_3_10,veiller,watch)

## 5. co-014#5 (fr) : moteur etablie_sous_hypotheses ; référence par_contexte

- texte : Huile sur toile, vers 1830. Dans un cimetière sous la neige, une jeune veuve en deuil, qui ne pleure pas, dépose une couronne de fleurs sur une tombe. Un ange de marbre, les ailes repliées, veille sur la tombe.
- définition (suffisante) : `requete('co-014',et([type(v(e_1_1),angel),type(v(e_1_5),tomb),evenement(v(v_1_2),watch),role(v(v_1_2),agent,v(e_1_1))]))`
- natures : ['connaissance_non_attestee', 'lecture_sens'] ; preuves : 2 ; liens : {'chemin_sens': 3, 'egal': 1}
- hypothèses :
  - [connaissance_non_attestee] sens(fr,n,ange,109197660) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,tombe,103455033) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,v,veiller,202128653) (fait_type sens)
  - [lecture_sens] sens_suppose(e_2_26,tombe,tomb)
  - [lecture_sens] sens_suppose(e_3_2,ange,angel)
  - [lecture_sens] sens_suppose(v_3_10,veiller,watch)

## 6. co-014#base (fr) : moteur etablie_sous_hypotheses ; référence par_contexte

- texte : Huile sur toile, vers 1830. Dans un cimetière sous la neige, une jeune veuve en deuil dépose une couronne de fleurs sur une tombe. Un ange de marbre, les ailes repliées, veille sur la tombe. Au fond, un clocher dans la brume.
- définition (suffisante) : `requete('co-014',et([type(v(e_1_1),angel),type(v(e_1_5),tomb),evenement(v(v_1_2),watch),role(v(v_1_2),agent,v(e_1_1))]))`
- natures : ['connaissance_non_attestee', 'lecture_sens'] ; preuves : 2 ; liens : {'chemin_sens': 3, 'egal': 1}
- hypothèses :
  - [connaissance_non_attestee] sens(fr,n,ange,109197660) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,tombe,103455033) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,v,veiller,202128653) (fait_type sens)
  - [lecture_sens] sens_suppose(e_2_20,tombe,tomb)
  - [lecture_sens] sens_suppose(e_3_2,ange,angel)
  - [lecture_sens] sens_suppose(v_3_10,veiller,watch)

## 7. co-016#4 (en) : moteur etablie_sous_hypotheses ; référence etablie

- texte : Holy card, chromolithograph, c. 1890. A guardian angel with outspread wings leads a little girl by the hand across a broken footbridge over a torrent. A shepherd watches from the far bank.
- définition (suffisante) : `requete('co-016',et([type(v(e_1_1),angel),type(v(e_1_4),child),type(v(e_1_7),hand),evenement(v(v_1_2),lead),role(v(v_1_2),agent,v(e_1_1)),role(v(v_1_2),patient,v(e_1_4))]))`
- natures : ['connaissance_non_attestee', 'inventaire_non_exhaustif', 'lecture_sens'] ; preuves : 2 ; liens : {'chemin_sens': 1, 'couverture_sens': 3, 'egal': 2}
- hypothèses :
  - [connaissance_non_attestee] inclus(109992837,110084043) (fait_type inclus)
  - [connaissance_non_attestee] inclus(110084043,109918248) (fait_type inclus)
  - [inventaire_non_exhaustif] sens_inventorie(e_2_13,hand)
  - [inventaire_non_exhaustif] sens_inventorie(e_2_3,angel)
  - [inventaire_non_exhaustif] sens_inventorie(v_2_7,lead)
  - [lecture_sens] sens_suppose(e_2_10,girl,child)

## 8. co-016#5 (en) : moteur etablie_sous_hypotheses ; référence etablie

- texte : Holy card, chromolithograph, c. 1890. A guardian angel with outspread wings leads a little girl, who wears no shoes, by the hand across a broken footbridge over a torrent.
- définition (suffisante) : `requete('co-016',et([type(v(e_1_1),angel),type(v(e_1_4),child),type(v(e_1_7),hand),evenement(v(v_1_2),lead),role(v(v_1_2),agent,v(e_1_1)),role(v(v_1_2),patient,v(e_1_4))]))`
- natures : ['connaissance_non_attestee', 'inventaire_non_exhaustif', 'lecture_sens'] ; preuves : 1 ; liens : {'chemin_sens': 1, 'couverture_sens': 3, 'egal': 2}
- hypothèses :
  - [connaissance_non_attestee] inclus(109992837,110084043) (fait_type inclus)
  - [connaissance_non_attestee] inclus(110084043,109918248) (fait_type inclus)
  - [inventaire_non_exhaustif] sens_inventorie(e_2_19,hand)
  - [inventaire_non_exhaustif] sens_inventorie(e_2_3,angel)
  - [inventaire_non_exhaustif] sens_inventorie(v_2_7,lead)
  - [lecture_sens] sens_suppose(e_2_10,girl,child)

## 9. dc-022#1 (fr) : moteur etablie_sous_hypotheses ; référence etablie

- texte : Tapisserie, Tournai, vers 1470. Dans un verger, un jeune homme agenouillé donne une pomme à une jeune fille debout devant lui. Il porte un chapeau de fleurs. Des lapins jouent dans l'herbe.
- définition (suffisante) : `requete('dc-022',et([type(v(e_1_2),'young man'),type(v(e_1_5),apple),type(v(e_1_8),girl),evenement(v(v_1_3),give),role(v(v_1_3),agent,v(e_1_2)),role(v(v_1_3),patient,v(e_1_5))]))`
- natures : ['connaissance_non_attestee', 'lecture_sens'] ; preuves : 1 ; liens : {'chemin_sens': 4, 'egal': 2}
- hypothèses :
  - [connaissance_non_attestee] sens(fr,n,fille,109992837) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,homme,109871364) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,pomme,107739125) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,v,donner,200108604) (fait_type sens)
  - [lecture_sens] sens_suppose(e_2_11,pomme,apple)
  - [lecture_sens] sens_suppose(e_2_15,fille,girl)
  - [lecture_sens] sens_suppose(e_2_7,homme,'young man')
  - [lecture_sens] sens_suppose(v_2_9,donner,give)

## 10. ee-023#1 (en) : moteur etablie_sous_hypotheses ; référence etablie

- texte : Oil on canvas, Dutch, c. 1660. The tapestry on the back wall, behind a young woman reading a letter, depicts a shepherd who hands an apple to one of three goddesses.
- définition (suffisante) : `requete('ee-023',et([type(v(e_1_10),goddess),type(v(e_1_2),shepherd),type(v(e_1_5),apple),evenement(v(v_1_3),give),role(v(v_1_3),agent,v(e_1_2)),role(v(v_1_3),patient,v(e_1_5))]))`
- natures : ['inventaire_non_exhaustif', 'lecture_sens'] ; preuves : 1 ; liens : {'chemin_sens': 1, 'couverture_sens': 3, 'egal': 2}
- hypothèses :
  - [inventaire_non_exhaustif] sens_inventorie(e_2_18,shepherd)
  - [inventaire_non_exhaustif] sens_inventorie(e_2_22,apple)
  - [inventaire_non_exhaustif] sens_inventorie(e_2_27,goddess)
  - [lecture_sens] sens_suppose(v_2_20,hand,give)

## 11. ep-002#5 (fr) : moteur etablie_sous_hypotheses ; référence non_certifiee

- texte : Panneau votif peint sur bois. Selon la notice ancienne que cite le catalogue, le panneau montre le voilier frappé par la foudre ; trois marins agenouillés y implorent la Vierge apparue dans les nuées.
- définition (suffisante) : `requete('ep-002',et([type(v(e_1_3),'sailing vessel'),type(v(e_1_6),lightning),evenement(v(v_1_4),strike),role(v(v_1_4),agent,v(e_1_6)),role(v(v_1_4),patient,v(e_1_3))]))`
- natures : ['connaissance_non_attestee', 'lecture_sens'] ; preuves : 1 ; liens : {'chemin_sens': 3, 'egal': 2}
- hypothèses :
  - [connaissance_non_attestee] sens(fr,n,foudre,107412993) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,voilier,104128837) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,v,frapper,201123887) (fait_type sens)
  - [lecture_sens] sens_suppose(e_2_14,voilier,'sailing vessel')
  - [lecture_sens] sens_suppose(e_2_18,foudre,lightning)
  - [lecture_sens] sens_suppose(v_2_15,frapper,strike)

## 12. ep-018#1 (fr) : moteur etablie_sous_hypotheses ; référence etablie_sous_hypotheses

- texte : Chapiteau roman sculpté sur deux registres. Au registre supérieur, Caïn tue Abel avec une massue ; au registre inférieur, Caïn et Abel offrent leurs sacrifices, un agneau et une gerbe de blé.
- définition (suffisante) : `requete('ep-018',et([type(v(e_1_6),sacrifice),nom(v(e_1_1),['CAIN']),nom(v(e_1_10),['ABEL']),nom(v(e_1_3),['ABEL']),nom(v(e_1_8),['CAIN']),evenement(v(v_1_4),offer),evenement(v(v_1_9),slay),role(v(v_1_4),agent,v(e_1_1)),role(v(v_1_4),patient,v(e_1_6)),role(v(v_1_9),agent,v(e_1_8)),role(v(v_1_9),patient,v(e_1_10)),distincts(v(e_1_1),v(e_1_10)),distincts(v(e_1_1),v(e_1_3)),distincts(v(e_1_10),v(e_1_8)),distincts(v(e_1_3),v(e_1_8))]))`
- natures : ['connaissance_non_attestee', 'identite', 'lecture_sens'] ; preuves : 2 ; liens : {'chemin_sens': 3, 'cle': 4, 'egal': 4}
- hypothèses :
  - [connaissance_non_attestee] sens(fr,n,sacrifice,100130846) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,v,offrir,200706557) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,v,tuer,202482425) (fait_type sens)
  - [identite] distinction_supposee(v(e_1_1),v(e_1_10),['CAIN'],['ABEL'])
  - [identite] distinction_supposee(v(e_1_1),v(e_1_3),['CAIN'],['ABEL'])
  - [identite] distinction_supposee(v(e_1_10),v(e_1_8),['ABEL'],['CAIN'])
  - [identite] distinction_supposee(v(e_1_3),v(e_1_8),['ABEL'],['CAIN'])
  - [lecture_sens] sens_suppose(e_2_23,sacrifice,sacrifice)
  - [lecture_sens] sens_suppose(v_2_21,offrir,offer)
  - [lecture_sens] sens_suppose(v_2_7,tuer,slay)

## 13. mn-012#1 (fr) : moteur etablie_sous_hypotheses ; référence etablie

- texte : Tapisserie de laine et de soie, Tournai, vers 1460. Un chevalier à cheval tend la main vers une dame debout devant une tente ; la dame lui remet une bague. Cette partie de la tenture est aujourd'hui très lacunaire.
- définition (suffisante) : `requete('mn-012',et([type(v(e_1_2),lady),type(v(e_1_5),ring),type(v(e_1_8),knight),evenement(v(v_1_3),hand),role(v(v_1_3),agent,v(e_1_2)),role(v(v_1_3),patient,v(e_1_5))]))`
- natures : ['connaissance_non_attestee', 'lecture_sens'] ; preuves : 2 ; liens : {'chemin_sens': 4, 'egal': 2}
- hypothèses :
  - [connaissance_non_attestee] sens(fr,n,bague,102785191) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,chevalier,103624767) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,dame,109989290) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,v,remettre,202000133) (fait_type sens)
  - [lecture_sens] sens_suppose(e_2_17,dame,lady)
  - [lecture_sens] sens_suppose(e_2_2,chevalier,knight)
  - [lecture_sens] sens_suppose(e_2_21,bague,ring)
  - [lecture_sens] sens_suppose(v_2_19,remettre,hand)

## 14. mn-012#2 (fr) : moteur etablie_sous_hypotheses ; référence etablie

- texte : Tapisserie de laine et de soie, Tournai, vers 1460. Un chevalier à cheval tend la main vers une dame debout devant une tente, et la dame lui remet une bague. Selon l'inventaire de 1536 pourtant, elle ne lui remet rien et se détourne.
- définition (suffisante) : `requete('mn-012',et([type(v(e_1_2),lady),type(v(e_1_5),ring),type(v(e_1_8),knight),evenement(v(v_1_3),hand),role(v(v_1_3),agent,v(e_1_2)),role(v(v_1_3),patient,v(e_1_5))]))`
- natures : ['connaissance_non_attestee', 'lecture_sens'] ; preuves : 2 ; liens : {'chemin_sens': 4, 'egal': 2}
- hypothèses :
  - [connaissance_non_attestee] sens(fr,n,bague,102785191) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,chevalier,103624767) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,dame,109989290) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,v,remettre,202000133) (fait_type sens)
  - [lecture_sens] sens_suppose(e_2_18,dame,lady)
  - [lecture_sens] sens_suppose(e_2_2,chevalier,knight)
  - [lecture_sens] sens_suppose(e_2_22,bague,ring)
  - [lecture_sens] sens_suppose(v_2_20,remettre,hand)

## 15. mn-012#base (fr) : moteur etablie_sous_hypotheses ; référence non_certifiee

- texte : Tapisserie de laine et de soie, Tournai, vers 1460. Un chevalier à cheval tend la main vers une dame debout devant une tente. Selon l'inventaire de 1536, la dame remet une bague au chevalier. Cette partie de la tenture est aujourd'hui très lacunaire.
- définition (suffisante) : `requete('mn-012',et([type(v(e_1_2),lady),type(v(e_1_5),ring),type(v(e_1_8),knight),evenement(v(v_1_3),hand),role(v(v_1_3),agent,v(e_1_2)),role(v(v_1_3),patient,v(e_1_5))]))`
- natures : ['connaissance_non_attestee', 'lecture_sens'] ; preuves : 3 ; liens : {'chemin_sens': 4, 'egal': 2}
- hypothèses :
  - [connaissance_non_attestee] sens(fr,n,bague,102785191) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,chevalier,103624767) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,dame,109989290) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,v,remettre,202000133) (fait_type sens)
  - [lecture_sens] sens_suppose(e_2_2,chevalier,knight)
  - [lecture_sens] sens_suppose(e_3_11,bague,ring)
  - [lecture_sens] sens_suppose(e_3_8,dame,lady)
  - [lecture_sens] sens_suppose(v_3_9,remettre,hand)

## 16. mn-022#0 (fr) : moteur etablie_sous_hypotheses ; référence etablie

- texte : Gravure sur bois, Lyon, 1540. Pharaon dort dans un lit à courtines. Dans une nuée au-dessus de lui est figuré son rêve : sur la rive du Nil, sept vaches maigres dévorent sept vaches grasses.
- définition (suffisante) : `requete('mn-022',et([type(v(e_1_11),riverbank),type(v(e_1_3),cow),type(v(e_1_7),cow),propriete(v(e_1_3),lean),propriete(v(e_1_7),fat),evenement(v(v_1_4),devour),role(v(v_1_4),agent,v(e_1_3)),role(v(v_1_4),lieu,v(e_1_11)),role(v(v_1_4),patient,v(e_1_7))]))`
- natures : ['connaissance_non_attestee', 'inventaire_non_exhaustif', 'lecture_sens'] ; preuves : 1 ; liens : {'chemin_sens': 5, 'couverture_sens': 1, 'egal': 3}
- hypothèses :
  - [connaissance_non_attestee] sens(fr,a,gras,300986027) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,a,gras,300991838) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,a,gras,301871349) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,a,gras,302411224) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,a,maigre,300988232) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,rive,109415584) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,vache,101887787) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,v,dévorer,201197014) (fait_type sens)
  - [inventaire_non_exhaustif] sens_inventorie(q_3_25,gras)
  - [lecture_sens] sens_suppose(e_3_14,rive,riverbank)
  - [lecture_sens] sens_suppose(e_3_20,vache,cow)
  - [lecture_sens] sens_suppose(e_3_24,vache,cow)
  - [lecture_sens] sens_suppose(q_3_21,maigre,lean)
  - [lecture_sens] sens_suppose(v_3_22,dévorer,devour)

## 17. nr-009#0 (fr) : moteur etablie_sous_hypotheses ; référence inconnue

- texte : Nature morte de perdrix mortes, d'une trompe de chasse et d'une poire à poudre sur un rebord de pierre. Le peintre traite le plumage à la manière d'un peintre de batailles, tout en fumée et en fureur. Selon un critique du XVIIIe siècle, le tableau est « une charge de cavalerie en plumes ».
- définition (suffisante) : `requete('nr-009',et([type(v(e_1_1),battle),type(v(e_1_2),scene),type(v(e_1_5),cavalry),type(v(e_1_6),charge),meme(v(e_1_2),v(e_1_6))]))`
- natures : ['connaissance_non_attestee', 'lecture_sens'] ; preuves : 1 ; liens : {'chemin_sens': 4}
- hypothèses :
  - [connaissance_non_attestee] sens(fr,n,bataille,100788973) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,cavalerie,108389710) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,charge,100731222) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,tableau,104144782) (fait_type sens)
  - [lecture_sens] sens_suppose(e_2_13,bataille,battle)
  - [lecture_sens] sens_suppose(e_3_10,tableau,scene)
  - [lecture_sens] sens_suppose(e_3_14,charge,charge)
  - [lecture_sens] sens_suppose(e_3_16,cavalerie,cavalry)

## 18. rq-008#6 (fr) : moteur etablie_sous_hypotheses ; référence etablie

- texte : Relief en marbre, Rome, IIe siècle apr. J.-C. Les trois Grâces, nues, se tiennent enlacées, celle du centre vue de dos. Aucun Amour ne les accompagne.
- définition (suffisante) : `requete('rq-008',et([type(v(e_1_3),grace),type(v(e_1_5),nude),meme(v(e_1_3),v(e_1_5))]))`
- natures : ['connaissance_non_attestee', 'lecture_sens'] ; preuves : 1 ; liens : {'chemin_sens': 2}
- hypothèses :
  - [connaissance_non_attestee] sens(fr,n,grâce,104640356) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,nu,103835197) (fait_type sens)
  - [lecture_sens] sens_suppose(e_2_3,grâce,grace)
  - [lecture_sens] sens_suppose(e_2_5,nu,nude)

## 19. rq-008#base (fr) : moteur etablie_sous_hypotheses ; référence etablie

- texte : Relief en marbre, Rome, IIe siècle apr. J.-C., restauré au XVIIe siècle. Les trois Grâces, nues, se tiennent enlacées, celle du centre vue de dos. Les bras de la figure de droite sont des restitutions modernes.
- définition (suffisante) : `requete('rq-008',et([type(v(e_1_3),grace),type(v(e_1_5),nude),meme(v(e_1_3),v(e_1_5))]))`
- natures : ['connaissance_non_attestee', 'lecture_sens'] ; preuves : 1 ; liens : {'chemin_sens': 2}
- hypothèses :
  - [connaissance_non_attestee] sens(fr,n,grâce,104640356) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,nu,103835197) (fait_type sens)
  - [lecture_sens] sens_suppose(e_2_3,grâce,grace)
  - [lecture_sens] sens_suppose(e_2_5,nu,nude)

## 20. sa-011#1 (fr) : moteur etablie_sous_hypotheses ; référence etablie

- texte : Scène de genre, huile sur toile, Delft, vers 1660. Dans une cuisine dallée de blanc et de noir, la servante, qui verse l'eau d'une cruche dans un bassin, regarde vers la fenêtre, tandis que sa maîtresse coud près de l'âtre. Un garçon apporte une brassée de bois.
- définition (suffisante) : `requete('sa-011',et([type(v(e_1_10),basin),type(v(e_1_2),maidservant),type(v(e_1_4),water),type(v(e_1_7),jug),evenement(v(v_1_3),pour),role(v(v_1_3),agent,v(e_1_2)),role(v(v_1_3),patient,v(e_1_4))]))`
- natures : ['connaissance_non_attestee', 'lecture_sens'] ; preuves : 1 ; liens : {'chemin_sens': 5, 'egal': 2}
- hypothèses :
  - [connaissance_non_attestee] sens(fr,n,bassin,102801525) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,cruche,103603722) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,eau,104562658) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,n,servante,110282672) (fait_type sens)
  - [connaissance_non_attestee] sens(fr,v,verser,202069551) (fait_type sens)
  - [lecture_sens] sens_suppose(e_2_12,servante,maidservant)
  - [lecture_sens] sens_suppose(e_2_17,eau,water)
  - [lecture_sens] sens_suppose(e_2_20,cruche,jug)
  - [lecture_sens] sens_suppose(e_2_23,bassin,basin)
  - [lecture_sens] sens_suppose(v_2_15,verser,pour)

