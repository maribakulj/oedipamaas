# Échantillon de travail : 60 cas (30 fr, 30 en)

Graine `graine` ; population : statut compilee et au moins une construction à risque ; ordre : sha256(graine|N|langue).

### E01 : 73C71111 (en), type scene, famille 7

- libellé : `two disciples of John the Baptist follow Christ`
- lu (Net) : `two disciples of John the Baptist follow Christ`
- requête suffisante : `et([type(v(e_1_2),disciple),nom(v(e_1_4),['JOHN']),nom(v(e_1_6),['BAPTIST']),nom(v(e_1_8),['CHRIST']),evenement(v(v_1_7),follow),role(v(v_1_7),agent,v(e_1_2)),role(v(v_1_7),patient,v(e_1_8)),relation(v(e_1_2),of,v(e_1_4)),meme(v(e_1_4),v(e_1_6)),distincts(v(e_1_4),v(e_1_6)),distincts(v(e_1_4),v(e_1_8)),distincts(v(e_1_6),v(e_1_8))])`
- requête nécessaire : `et([type(v(e_1_2),disciple),nom(v(e_1_4),['JOHN']),nom(v(e_1_6),['BAPTIST']),nom(v(e_1_8),['CHRIST'])])`
- constructions à risque : nombre, perdu_plein
- mots pleins perdus : NUM:two
- règles (attribution du chercheur) : C11, I07

### E02 : 85(RAVEN AND SCORPION) (en), type gabarit, famille 8

- libellé : `fable of the Raven and the Scorpion`
- lu (Net) : `fable of the Raven and the Scorpion`
- requête suffisante : `et([type(v(x),'raven and scorpion'),type(v(x),fable)])`
- requête nécessaire : `type(v(x),'raven and scorpion')`
- constructions à risque : coord_et
- mots pleins perdus : adp:of
- règles (attribution du chercheur) : C03

### E03 : 48C863 (en), type classe, famille 4

- libellé : `operetta, musical, 'Singspiel'`
- lu (Net) : `operetta, musical, 'Singspiel'`
- requête suffisante : `ou([nom(v(e_1_6),['SINGSPIEL']),type(v(e_1_1),operetta)])`
- requête nécessaire : `ou([nom(v(e_1_6),['SINGSPIEL']),type(v(e_1_1),operetta)])`
- constructions à risque : perdu_plein, virgule
- mots pleins perdus : ADJ:musical
- règles (attribution du chercheur) : C08, C11, D01, D02, D04

### E04 : 71X1(Ps. 49:3) (en), type gabarit, famille 7

- libellé : `'my mouth shall speak of wisdom'`
- lu (Net) : `'my mouth shall speak of wisdom'`
- requête suffisante : `et([type(v(x),'ps. 49:3'),type(v(x),book)])`
- requête nécessaire : `type(v(x),'ps. 49:3')`
- constructions à risque : perdu_plein, possessif
- mots pleins perdus : NOUN:mouth, VERB:speak, NOUN:wisdom, adp:of
- règles (attribution du chercheur) : C03, I01, I04

### E05 : 94R(CASTOR)69 (en), type gabarit, famille 9

- libellé : `one of the Dioscuri: Castor, the horse-tamer - apotheosis, deification`
- lu (Net) : `one of the Dioscuri: Castor, the horse-tamer`
- requête suffisante : `et([type(v(x),castor),ou([type(v(x),castor),type(v(x),pollux)])])`
- requête nécessaire : `type(v(x),castor)`
- constructions à risque : nombre, perdu_plein, virgule
- mots pleins perdus : PROPN:Dioscuri, NOUN:horse-tamer, NOUN:apotheosis, NOUN:deification, adp:of
- règles (attribution du chercheur) : C03, C11, I07

### E06 : 43C71461 (en), type scene, famille 4

- libellé : `ball games played by one person`
- lu (Net) : `ball games played by one person`
- requête suffisante : `et([type(v(e_1_2),'ball game'),type(v(e_1_6),person),evenement(v(v_1_3),play),role(v(v_1_3),agent,v(e_1_6)),role(v(v_1_3),patient,v(e_1_2))])`
- requête nécessaire : `et([type(v(e_1_2),'ball game'),type(v(e_1_6),person)])`
- constructions à risque : nombre
- mots pleins perdus : -
- règles (attribution du chercheur) : C11, I07

### E07 : 42D11 (en), type classe, famille 4

- libellé : `proposal, declaration of love`
- lu (Net) : `proposal, declaration of love`
- requête suffisante : `ou([et([type(v(e_1_3),declaration),type(v(e_1_5),love),relation(v(e_1_3),of,v(e_1_5))]),type(v(e_1_1),proposal)])`
- requête nécessaire : `ou([et([type(v(e_1_3),declaration),type(v(e_1_5),love)]),type(v(e_1_1),proposal)])`
- constructions à risque : virgule
- mots pleins perdus : -
- règles (attribution du chercheur) : C08, D01, D02, D04

### E08 : 71O934 (en), type scene, famille 7

- libellé : `Ezekiel's vision of the new temple (Ezekiel 40 - 47:12)`
- lu (Net) : `Ezekiel's vision of the new temple (Ezekiel 40`
- requête suffisante : `et([type(v(e_1_3),vision),type(v(e_1_7),temple),nom(v(e_1_1),['EZEKIEL']),nom(v(e_1_9),['EZEKIEL']),propriete(v(e_1_7),new),relation(v(e_1_3),'\'s',v(e_1_1)),relation(v(e_1_3),of,v(e_1_7)),meme(v(e_1_7),v(e_1_9))])`
- requête nécessaire : `et([type(v(e_1_3),vision),type(v(e_1_7),temple),nom(v(e_1_1),['EZEKIEL']),nom(v(e_1_9),['EZEKIEL'])])`
- constructions à risque : perdu_plein, possessif, ref_numerique
- mots pleins perdus : NUM:40, NUM:47, NUM:12
- règles (attribution du chercheur) : C11, I01, I04, L02

### E09 : 95B(DANAIDS)4 (en), type gabarit, famille 9

- libellé : `aggressive, unfriendly activities and relationships of the Danaids`
- lu (Net) : `aggressive, unfriendly activities and relationships of the Danaids`
- requête suffisante : `et([type(v(x),danaids),type(v(x),heroine)])`
- requête nécessaire : `type(v(x),danaids)`
- constructions à risque : coord_et, perdu_plein, virgule
- mots pleins perdus : ADJ:aggressive, ADJ:unfriendly, NOUN:activities, NOUN:relationships, adp:of
- règles (attribution du chercheur) : C03

### E10 : 98B(PAETUS) (en), type individu, famille 9

- libellé : `Paetus, the husband of Arria`
- lu (Net) : `Paetus, the husband of Arria`
- requête suffisante : `nom(v(p),['PAETUS'])`
- requête nécessaire : `nom(v(p),['PAETUS'])`
- constructions à risque : perdu_plein, virgule
- mots pleins perdus : NOUN:husband, PROPN:Arria, adp:of
- règles (attribution du chercheur) : C05

### E11 : 11I62(JOSHUA) (en), type individu, famille 1

- libellé : `Joshua (not in biblical context)`
- lu (Net) : `Joshua`
- requête suffisante : `nom(v(p),['JOSHUA','JOSUE'])`
- requête nécessaire : `nom(v(p),['JOSHUA','JOSUE'])`
- constructions à risque : m_exclusion
- mots pleins perdus : -
- règles (attribution du chercheur) : L01, L02

### E12 : 98B(DEMOCRITUS) (en), type recit, famille 9

- libellé : `(story of) Democritus, the philosopher`
- lu (Net) : `Democritus, the philosopher`
- requête suffisante : `nom(v(p),['DEMOCRITE','DEMOCRITUS'])`
- requête nécessaire : `nom(v(p),['DEMOCRITE','DEMOCRITUS'])`
- constructions à risque : perdu_plein, virgule
- mots pleins perdus : NOUN:philosopher
- règles (attribution du chercheur) : C05

### E13 : 47H462 (en), type scene, famille 4

- libellé : `weaving with pattern`
- lu (Net) : `weaving with pattern`
- requête suffisante : `et([type(v(e_1_3),pattern),evenement(v(v_1_1),weave),role(v(v_1_1),instrument,v(e_1_3))])`
- requête nécessaire : `type(v(e_1_3),pattern)`
- constructions à risque : with_avec
- mots pleins perdus : -
- règles (attribution du chercheur) : I03, I04

### E14 : 92G12 (en), type classe, famille 9

- libellé : `Lachesis, usually with spindle`
- lu (Net) : `Lachesis, usually with spindle`
- requête suffisante : `ou([nom(v(e_1_1),['LACHESIS']),type(v(e_1_5),spindle)])`
- requête nécessaire : `ou([nom(v(e_1_1),['LACHESIS']),type(v(e_1_5),spindle)])`
- constructions à risque : virgule, with_avec
- mots pleins perdus : adp:with
- règles (attribution du chercheur) : C08, C11, D01, D02, D04, I03, I04

### E15 : 83(OVID, Metamorphoses XIII:429-480) (en), type gabarit, famille 8

- libellé : `The deaths of Polydorus and Polyxena`
- lu (Net) : `The deaths of Polydorus and Polyxena`
- requête suffisante : `et([type(v(x),'ovid, metamorphoses xiii:429-480'),type(v(x),work)])`
- requête nécessaire : `type(v(x),'ovid, metamorphoses xiii:429-480')`
- constructions à risque : coord_et, perdu_plein
- mots pleins perdus : NOUN:deaths, PROPN:Polydorus, PROPN:Polyxena, adp:of
- règles (attribution du chercheur) : C03

### E16 : 71F311 (en), type classe, famille 7

- libellé : `annunciation of Samson's birth to the wife of Manoah by an angel`
- lu (Net) : `annunciation of Samson's birth to the wife of Manoah by an angel`
- requête suffisante : `et([type(v(e_1_1),annunciation),type(v(e_1_13),angel),type(v(e_1_5),birth),type(v(e_1_8),wife),nom(v(e_1_10),['MANOAH']),nom(v(e_1_3),['SAMSON']),relation(v(e_1_8),of,v(e_1_10)),relation(v(e_1_8),by,v(e_1_13)),relation(v(e_1_5),'\'s',v(e_1_3)),relation(v(e_1_1),of,v(e_1_5)),relation(v(e_1_1),to,v(e_1_8)),distincts(v(e_1_10),v(e_1_3))])`
- requête nécessaire : `et([type(v(e_1_1),annunciation),type(v(e_1_13),angel),type(v(e_1_5),birth),type(v(e_1_8),wife),nom(v(e_1_10),['MANOAH']),nom(v(e_1_3),['SAMSON'])])`
- constructions à risque : possessif
- mots pleins perdus : -
- règles (attribution du chercheur) : I01, I04

### E17 : 71B11 (en), type classe, famille 7

- libellé : `story of Enoch, son of Cain`
- lu (Net) : `story of Enoch, son of Cain`
- requête suffisante : `ou([et([type(v(e_1_1),story),nom(v(e_1_3),['ENOCH']),relation(v(e_1_1),of,v(e_1_3))]),et([type(v(e_1_5),son),nom(v(e_1_7),['CAIN']),relation(v(e_1_5),of,v(e_1_7))])])`
- requête nécessaire : `ou([et([type(v(e_1_1),story),nom(v(e_1_3),['ENOCH'])]),et([type(v(e_1_5),son),nom(v(e_1_7),['CAIN'])])])`
- constructions à risque : virgule
- mots pleins perdus : -
- règles (attribution du chercheur) : C08, D01, D02, D04

### E18 : 95A(ORESTES)341 (en), type gabarit, famille 9

- libellé : `Orestes and Pylades before Iphigenia and King Thoas`
- lu (Net) : `Orestes and Pylades before Iphigenia and King Thoas`
- requête suffisante : `et([type(v(x),orestes),type(v(x),hero)])`
- requête nécessaire : `type(v(x),orestes)`
- constructions à risque : coord_et, perdu_plein
- mots pleins perdus : PROPN:Pylades, PROPN:Iphigenia, PROPN:King, PROPN:Thoas, adp:before
- règles (attribution du chercheur) : C03

### E19 : 83(OVID, Metamorphoses XI:85-145) (en), type gabarit, famille 8

- libellé : `Midas and the golden touch`
- lu (Net) : `Midas and the golden touch`
- requête suffisante : `et([type(v(x),'ovid, metamorphoses xi:85-145'),type(v(x),work)])`
- requête nécessaire : `type(v(x),'ovid, metamorphoses xi:85-145')`
- constructions à risque : coord_et, perdu_plein
- mots pleins perdus : PROPN:Midas, ADJ:golden, NOUN:touch
- règles (attribution du chercheur) : C03

### E20 : 11H(SIXTUS II) (en), type individu, famille 1

- libellé : `the pope and martyr Sixtus II; possible attributes: money-bag, deacons Felicissimus and Agapitus, sword`
- lu (Net) : `the pope and martyr Sixtus II;`
- requête suffisante : `nom(v(p),['SIXTE II','SIXTUS II'])`
- requête nécessaire : `nom(v(p),['SIXTE II','SIXTUS II'])`
- constructions à risque : coord_et, nombre, perdu_plein, point_virgule
- mots pleins perdus : NOUN:pope, NOUN:martyr
- règles (attribution du chercheur) : C05, C11, I07, L04

### E21 : 11I62(ESAU) (en), type individu, famille 1

- libellé : `Esau (not in biblical context)`
- lu (Net) : `Esau`
- requête suffisante : `nom(v(p),['ESAU'])`
- requête nécessaire : `nom(v(p),['ESAU'])`
- constructions à risque : m_exclusion
- mots pleins perdus : -
- règles (attribution du chercheur) : L01, L02

### E22 : 92B326 (en), type scene, famille 9

- libellé : `Apollo, in the guise of a shepherd, seduces Isse`
- lu (Net) : `Apollo, in the guise of a shepherd, seduces Isse`
- requête suffisante : `et([type(v(e_1_5),guise),type(v(e_1_8),shepherd),nom(v(e_1_1),['APOLLO','APOLLON','PHEBUS','PHOEBUS']),nom(v(e_1_11),['ISSE']),evenement(v(v_1_10),seduce),role(v(v_1_10),agent,v(e_1_1)),role(v(v_1_10),lieu,v(e_1_5)),role(v(v_1_10),patient,v(e_1_11)),relation(v(e_1_5),of,v(e_1_8)),distincts(v(e_1_1),v(e_1_11))])`
- requête nécessaire : `et([type(v(e_1_5),guise),type(v(e_1_8),shepherd),nom(v(e_1_1),['APOLLO','APOLLON','PHEBUS','PHOEBUS']),nom(v(e_1_11),['ISSE'])])`
- constructions à risque : virgule
- mots pleins perdus : -
- règles (attribution du chercheur) : C07, C09, I01, I05

### E23 : 98B(MITHRIDATES) (en), type recit, famille 9

- libellé : `(story of) king Mithridates`
- lu (Net) : `king Mithridates`
- requête suffisante : `nom(v(p),['MITHRIDATE','MITHRIDATES'])`
- requête nécessaire : `nom(v(p),['MITHRIDATE','MITHRIDATES'])`
- constructions à risque : perdu_plein
- mots pleins perdus : NOUN:king
- règles (attribution du chercheur) : C05

### E24 : 83(SHAKESPEARE, Twelfth Night) (en), type recit, famille 8

- libellé : `(scenes from) specific works of literature: Shakespeare, Twelfth Night`
- lu (Net) : `specific works of literature: Shakespeare, Twelfth Night`
- requête suffisante : `nom(v(p),['SHAKESPEARE, TWELFTH NIGHT'])`
- requête nécessaire : `nom(v(p),['SHAKESPEARE, TWELFTH NIGHT'])`
- constructions à risque : perdu_plein, virgule
- mots pleins perdus : NOUN:works, NOUN:literature, adp:of
- règles (attribution du chercheur) : C05

### E25 : 95A(SISYPHUS)682 (en), type gabarit, famille 9

- libellé : `Sisyphus persuades Proserpina (and Pluto) to let him return to the upper world for a while`
- lu (Net) : `Sisyphus persuades Proserpina to let him return to the upper world for a while`
- requête suffisante : `et([type(v(x),sisyphus),type(v(x),hero)])`
- requête nécessaire : `type(v(x),sisyphus)`
- constructions à risque : perdu_plein
- mots pleins perdus : VERB:persuades, PROPN:Proserpina, VERB:let, VERB:return, ADJ:upper, NOUN:world, adp:to, adp:for
- règles (attribution du chercheur) : C03

### E26 : 83(OVID, Metamorphoses XV:237-258) (en), type gabarit, famille 8

- libellé : `Pythagoras’s Teachings: The Elements`
- lu (Net) : `Pythagoras’s Teachings: The Elements`
- requête suffisante : `et([type(v(x),'ovid, metamorphoses xv:237-258'),type(v(x),work)])`
- requête nécessaire : `type(v(x),'ovid, metamorphoses xv:237-258')`
- constructions à risque : perdu_plein, possessif
- mots pleins perdus : PROPN:Pythagoras, NOUN:Teachings, NOUN:Elements
- règles (attribution du chercheur) : C03, I01, I04

### E27 : 71X1(Ps. 26:1)3 (en), type gabarit, famille 7

- libellé : `'Dominus illuminatio' - 'The Lord is my light' - the book of Psalms ~ non-biblical Christian motifs`
- lu (Net) : `'Dominus illuminatio'`
- requête suffisante : `et([type(v(x),'ps. 26:1'),type(v(x),book)])`
- requête nécessaire : `type(v(x),'ps. 26:1')`
- constructions à risque : negation_lex, perdu_plein, possessif
- mots pleins perdus : X:Dominus, X:illuminatio, PROPN:Lord, NOUN:light, PROPN:Psalms, ADJ:non-biblical, ADJ:Christian, NOUN:motifs, adp:of
- règles (attribution du chercheur) : C03, C10, I01, I04, I06

### E28 : 83(OVID, Metamorphoses VIII:451-514) (en), type gabarit, famille 8

- libellé : `Althaea and the burning brand`
- lu (Net) : `Althaea and the burning brand`
- requête suffisante : `et([type(v(x),'ovid, metamorphoses viii:451-514'),type(v(x),work)])`
- requête nécessaire : `type(v(x),'ovid, metamorphoses viii:451-514')`
- constructions à risque : coord_et, perdu_plein
- mots pleins perdus : PROPN:Althaea, VERB:burning, NOUN:brand
- règles (attribution du chercheur) : C03

### E29 : 83(OVID, Metamorphoses XI:172-193) (en), type gabarit, famille 8

- libellé : `Midas and the ass’s ears`
- lu (Net) : `Midas and the ass’s ears`
- requête suffisante : `et([type(v(x),'ovid, metamorphoses xi:172-193'),type(v(x),work)])`
- requête nécessaire : `type(v(x),'ovid, metamorphoses xi:172-193')`
- constructions à risque : coord_et, perdu_plein, possessif
- mots pleins perdus : PROPN:Midas, NOUN:ass, NOUN:ears
- règles (attribution du chercheur) : C03, I01, I04

### E30 : 83(OVID, Metamorphoses IV:543-562) (en), type gabarit, famille 8

- libellé : `Juno transforms the Theban women`
- lu (Net) : `Juno transforms the Theban women`
- requête suffisante : `et([type(v(x),'ovid, metamorphoses iv:543-562'),type(v(x),work)])`
- requête nécessaire : `type(v(x),'ovid, metamorphoses iv:543-562')`
- constructions à risque : perdu_plein
- mots pleins perdus : PROPN:Juno, VERB:transforms, PROPN:Theban, NOUN:women
- règles (attribution du chercheur) : C03

### E31 : 12U(SOCINIANS)9 (fr), type gabarit, famille 1

- libellé : `autres religions, cultes et doctrines : socianisme - autres activités sociales`
- lu (Net) : `autres religions, cultes et doctrines : socianisme`
- requête suffisante : `et([type(v(x),socianisme),ou([type(v(x),culte),type(v(x),doctrine),type(v(x),religion)])])`
- requête nécessaire : `type(v(x),socianisme)`
- constructions à risque : coord_et, perdu_plein, virgule
- mots pleins perdus : NOUN:activités, ADJ:sociales
- règles (attribution du chercheur) : C03

### E32 : 31B0 (fr), type genre, famille 3

- libellé : `représentations symboliques, allégories et emblèmes ~ esprit`
- lu (Net) : `représentations symboliques, allégories et emblèmes`
- requête suffisante : `ou([genre(allégorie),genre(emblème),genre(esprit),genre(représentation),genre(symbolique)])`
- requête nécessaire : `ou([genre(allégorie),genre(emblème),genre(esprit),genre(représentation),genre(symbolique)])`
- constructions à risque : coord_et, virgule
- mots pleins perdus : -
- règles (attribution du chercheur) : C06

### E33 : 71F35 (fr), type classe, famille 7

- libellé : `Samson et la mâchoire d'âne (Juges 15:9-20)`
- lu (Net) : `Samson et la mâchoire d'âne`
- requête suffisante : `ou([et([type(v(e_1_4),mâchoire),type(v(e_1_6),âne),relation(v(e_1_4),de,v(e_1_6))]),nom(v(e_1_1),['SAMSON'])])`
- requête nécessaire : `ou([et([type(v(e_1_4),mâchoire),type(v(e_1_6),âne)]),nom(v(e_1_1),['SAMSON'])])`
- constructions à risque : coord_et
- mots pleins perdus : -
- règles (attribution du chercheur) : C08, D01, D02, D04

### E34 : 32B3213(THE NETHERLANDS) (fr), type individu, famille 3

- libellé : `Immigrants africains des Pays-Bas`
- lu (Net) : `Immigrants africains des Pays-Bas`
- requête suffisante : `nom(v(p),['THE NETHERLANDS'])`
- requête nécessaire : `nom(v(p),['THE NETHERLANDS'])`
- constructions à risque : perdu_plein
- mots pleins perdus : NOUN:Immigrants, ADJ:africains, PROPN:Pays-Bas
- règles (attribution du chercheur) : C05

### E35 : 44B127 (fr), type classe, famille 4

- libellé : `le souverain et ses sujets`
- lu (Net) : `le souverain et ses sujets`
- requête suffisante : `ou([type(v(e_1_2),souverain),type(v(e_1_5),sujet)])`
- requête nécessaire : `ou([type(v(e_1_2),souverain),type(v(e_1_5),sujet)])`
- constructions à risque : coord_et, possessif
- mots pleins perdus : -
- règles (attribution du chercheur) : C08, D01, D02, D04, I01, I04

### E36 : 46B354 (fr), type classe, famille 4

- libellé : `panneau publicitaire, enseigne`
- lu (Net) : `panneau publicitaire, enseigne`
- requête suffisante : `ou([et([type(v(e_1_1),panneau),propriete(v(e_1_1),publicitaire)]),type(v(e_1_4),enseigner)])`
- requête nécessaire : `ou([type(v(e_1_1),panneau),type(v(e_1_4),enseigner)])`
- constructions à risque : virgule
- mots pleins perdus : -
- règles (attribution du chercheur) : C08, D01, D02, D04

### E37 : 11D331 (fr), type classe, famille 1

- libellé : `le Christ adulte avec Marie`
- lu (Net) : `le Christ adulte avec Marie`
- requête suffisante : `et([nom(v(e_1_2),['CHRIST']),nom(v(e_1_5),['MARIE']),propriete(v(e_1_2),adulte),relation(v(e_1_2),avec,v(e_1_5)),distincts(v(e_1_2),v(e_1_5))])`
- requête nécessaire : `et([nom(v(e_1_2),['CHRIST']),nom(v(e_1_5),['MARIE'])])`
- constructions à risque : with_avec
- mots pleins perdus : -
- règles (attribution du chercheur) : I03, I04

### E38 : 25B (fr), type scene, famille 2

- libellé : `continents représentés allégoriquement`
- lu (Net) : `continents représentés allégoriquement`
- requête suffisante : `et([type(v(e_1_1),continent),propriete(v(e_1_1),représenter)])`
- requête nécessaire : `type(v(e_1_1),continent)`
- constructions à risque : adverbe, perdu_plein
- mots pleins perdus : ADV:allégoriquement
- règles (attribution du chercheur) : C11

### E39 : 45K122 (fr), type classe, famille 4

- libellé : `bastion, rempart`
- lu (Net) : `bastion, rempart`
- requête suffisante : `ou([type(v(e_1_1),bastion),type(v(e_1_3),rempart)])`
- requête nécessaire : `ou([type(v(e_1_1),bastion),type(v(e_1_3),rempart)])`
- constructions à risque : virgule
- mots pleins perdus : -
- règles (attribution du chercheur) : C08, D01, D02, D04

### E40 : 11H(JUDOC) (fr), type individu, famille 1

- libellé : `Josse (Judocus) de Ponthieu, ermite, pèlerin, prince breton; attribut possible : couronne en main ou aux pieds`
- lu (Net) : `Josse de Ponthieu, ermite, pèlerin, prince breton;`
- requête suffisante : `nom(v(p),['JOSSE','JOSSE DE PONTHIEU','JUDOC','JUDOCUS'])`
- requête nécessaire : `nom(v(p),['JOSSE','JOSSE DE PONTHIEU','JUDOC','JUDOCUS'])`
- constructions à risque : perdu_plein, point_virgule, virgule
- mots pleins perdus : NOUN:ermite, NOUN:pèlerin, NOUN:prince, ADJ:breton
- règles (attribution du chercheur) : C05, L04

### E41 : 41D2632 (fr), type classe, famille 4

- libellé : `parasol, ombrelle`
- lu (Net) : `parasol, ombrelle`
- requête suffisante : `ou([type(v(e_1_1),parasol),type(v(e_1_3),ombrelle)])`
- requête nécessaire : `ou([type(v(e_1_1),parasol),type(v(e_1_3),ombrelle)])`
- constructions à risque : virgule
- mots pleins perdus : -
- règles (attribution du chercheur) : C08, D01, D02, D04

### E42 : 11Q71423 (fr), type classe, famille 1

- libellé : `croix d'autel, crucifix`
- lu (Net) : `croix d'autel, crucifix`
- requête suffisante : `ou([et([type(v(e_1_1),croix),type(v(e_1_3),autel),relation(v(e_1_1),de,v(e_1_3))]),type(v(e_1_5),crucifix)])`
- requête nécessaire : `ou([et([type(v(e_1_1),croix),type(v(e_1_3),autel)]),type(v(e_1_5),crucifix)])`
- constructions à risque : virgule
- mots pleins perdus : -
- règles (attribution du chercheur) : C08, D01, D02, D04

### E43 : 25G4(CHONDRILLA) (fr), type gabarit, famille 2

- libellé : `plantes et herbes : chondrille`
- lu (Net) : `plantes et herbes : chondrille`
- requête suffisante : `et([type(v(x),chondrille),ou([type(v(x),herbe),type(v(x),plante)])])`
- requête nécessaire : `type(v(x),chondrille)`
- constructions à risque : coord_et
- mots pleins perdus : -
- règles (attribution du chercheur) : C03

### E44 : 11H(GILES) (fr), type individu, famille 1

- libellé : `Gilles (Aegidius), ermite et abbé bénédictin; attributs possibles : (main ou poitrine percée d'une) flèche, des mendiants et des estropiés à ses pieds, lis, biche (ou cerf)`
- lu (Net) : `Gilles , ermite et abbé bénédictin;`
- requête suffisante : `nom(v(p),['AEGIDIUS','GILES','GILLES'])`
- requête nécessaire : `nom(v(p),['AEGIDIUS','GILES','GILLES'])`
- constructions à risque : coord_et, perdu_plein, point_virgule, virgule
- mots pleins perdus : NOUN:ermite, NOUN:abbé, ADJ:bénédictin
- règles (attribution du chercheur) : C05, L04

### E45 : 71A321 (fr), type classe, famille 7

- libellé : `le jardin d'Éden, le paradis terrestre`
- lu (Net) : `le jardin d'Éden, le paradis terrestre`
- requête suffisante : `ou([et([type(v(e_1_2),jardin),nom(v(e_1_4),['EDEN']),relation(v(e_1_2),de,v(e_1_4))]),et([type(v(e_1_7),paradis),propriete(v(e_1_7),terrestre)])])`
- requête nécessaire : `ou([et([type(v(e_1_2),jardin),nom(v(e_1_4),['EDEN'])]),type(v(e_1_7),paradis)])`
- constructions à risque : virgule
- mots pleins perdus : -
- règles (attribution du chercheur) : C08, D01, D02, D04

### E46 : 83(OVID, Metamorphoses) (fr), type recit, famille 8

- libellé : `(scènes d') œuvres littéraires spécifiques : Ovide, Métamorphoses`
- lu (Net) : `œuvres littéraires spécifiques : Ovide, Métamorphoses`
- requête suffisante : `nom(v(p),['OVID, METAMORPHOSES'])`
- requête nécessaire : `nom(v(p),['OVID, METAMORPHOSES'])`
- constructions à risque : perdu_plein, virgule
- mots pleins perdus : NOUN:œuvres, ADJ:littéraires, ADJ:spécifiques, PROPN:Ovide
- règles (attribution du chercheur) : C05

### E47 : 49C (fr), type classe, famille 4

- libellé : `aspects (en général) de la science`
- lu (Net) : `aspects de la science`
- requête suffisante : `et([type(v(e_1_1),aspect),type(v(e_1_4),science),relation(v(e_1_1),de,v(e_1_4))])`
- requête nécessaire : `et([type(v(e_1_1),aspect),type(v(e_1_4),science)])`
- constructions à risque : m_qualificatif
- mots pleins perdus : -
- règles (attribution du chercheur) : L01, L02

### E48 : 49K1 (fr), type classe, famille 4

- libellé : `histoire et archéologie`
- lu (Net) : `histoire et archéologie`
- requête suffisante : `ou([type(v(e_1_1),histoire),type(v(e_1_3),archéologie)])`
- requête nécessaire : `ou([type(v(e_1_1),histoire),type(v(e_1_3),archéologie)])`
- constructions à risque : coord_et
- mots pleins perdus : -
- règles (attribution du chercheur) : C08, D01, D02, D04

### E49 : 73D551 (fr), type scene, famille 7

- libellé : `élévation de la croix sur laquelle Jésus-Christ est déjà fixé`
- lu (Net) : `élévation de la croix sur laquelle Jésus-Christ est déjà fixé`
- requête suffisante : `et([type(v(e_1_1),élévation),type(v(e_1_4),croix),nom(v(e_1_7),['JESUS-CHRIST']),evenement(v(v_1_10),fixer),role(v(v_1_10),lieu,v(e_1_4)),role(v(v_1_10),patient,v(e_1_7)),relation(v(e_1_1),de,v(e_1_4))])`
- requête nécessaire : `et([type(v(e_1_1),élévation),type(v(e_1_4),croix),nom(v(e_1_7),['JESUS-CHRIST'])])`
- constructions à risque : relatif
- mots pleins perdus : -
- règles (attribution du chercheur) : I02, I03

### E50 : 73F311 (fr), type scene, famille 7

- libellé : `Jacques à la tête de la communauté de Jérusalem en tant que leur premier évêque`
- lu (Net) : `Jacques à la tête de la communauté de Jérusalem en tant que leur premier évêque`
- requête suffisante : `et([type(v(e_1_15),évêque),type(v(e_1_4),tête),type(v(e_1_7),communauté),nom(v(e_1_1),['JACQUES']),nom(v(e_1_9),['JERUSALEM']),propriete(v(e_1_15),premier),relation(v(e_1_1),en,v(e_1_15)),relation(v(e_1_1),à,v(e_1_4)),relation(v(e_1_4),de,v(e_1_7)),relation(v(e_1_7),de,v(e_1_9)),distincts(v(e_1_1),v(e_1_9))])`
- requête nécessaire : `et([type(v(e_1_15),évêque),type(v(e_1_4),tête),type(v(e_1_7),communauté),nom(v(e_1_1),['JACQUES']),nom(v(e_1_9),['JERUSALEM'])])`
- constructions à risque : en_prep_fr, possessif
- mots pleins perdus : -
- règles (attribution du chercheur) : I01, I03, I04

### E51 : 11Q7441 (fr), type classe, famille 1

- libellé : `offices nocturnes, vigiles ou matines`
- lu (Net) : `offices nocturnes, vigiles ou matines`
- requête suffisante : `ou([et([type(v(e_1_1),office),propriete(v(e_1_1),nocturne)]),type(v(e_1_4),vigile),type(v(e_1_6),matin)])`
- requête nécessaire : `ou([type(v(e_1_1),office),type(v(e_1_4),vigile),type(v(e_1_6),matin)])`
- constructions à risque : coord_ou, virgule
- mots pleins perdus : -
- règles (attribution du chercheur) : C08, D01, D02, D04

### E52 : 25H19 (fr), type classe, famille 2

- libellé : `marais et polders`
- lu (Net) : `marais et polders`
- requête suffisante : `ou([type(v(e_1_1),marais),type(v(e_1_3),polder)])`
- requête nécessaire : `ou([type(v(e_1_1),marais),type(v(e_1_3),polder)])`
- constructions à risque : coord_et
- mots pleins perdus : -
- règles (attribution du chercheur) : C08, D01, D02, D04

### E53 : 41C422 (fr), type classe, famille 4

- libellé : `thé, goûter`
- lu (Net) : `thé, goûter`
- requête suffisante : `et([type(v(e_1_1),thé),propriete(v(e_1_1),goûter)])`
- requête nécessaire : `type(v(e_1_1),thé)`
- constructions à risque : virgule
- mots pleins perdus : -
- règles (attribution du chercheur) : C08, D01, D02, D04

### E54 : 11I412 (fr), type scene, famille 1

- libellé : `les évangélistes remettant leurs évangiles`
- lu (Net) : `les évangélistes remettant leurs évangiles`
- requête suffisante : `et([type(v(e_1_2),évangéliste),type(v(e_1_5),évangile),evenement(v(v_1_3),remettre),role(v(v_1_3),agent,v(e_1_2)),role(v(v_1_3),patient,v(e_1_5))])`
- requête nécessaire : `et([type(v(e_1_2),évangéliste),type(v(e_1_5),évangile)])`
- constructions à risque : possessif
- mots pleins perdus : -
- règles (attribution du chercheur) : I01, I04

### E55 : 95A(PENTHEUS)68 (fr), type gabarit, famille 9

- libellé : `mort de Penthée : pendant une orgie bachique il est mis en pièces par sa mère et d'autres femmes`
- lu (Net) : `mort de Penthée : pendant une orgie bachique il est mis en pièces par sa mère et d'autres femmes`
- requête suffisante : `et([type(v(x),'pendant une orgie bachique il est mis en pièces par sa mère et d\'autres femmes'),type(v(x),héros)])`
- requête nécessaire : `type(v(x),'pendant une orgie bachique il est mis en pièces par sa mère et d\'autres femmes')`
- constructions à risque : coord_et, en_prep_fr, perdu_plein, possessif
- mots pleins perdus : NOUN:mort, PROPN:Penthée
- règles (attribution du chercheur) : C03, I01, I03, I04

### E56 : 23M3 (fr), type genre, famille 2

- libellé : `les mois du troisième quart de l'année exprimés par des natures mortes de fleurs et/ou de fruits`
- lu (Net) : `les mois du troisième quart de l'année exprimés par des natures mortes de fleurs et/ou de fruits`
- requête suffisante : `ou([genre(année),genre(exprimer),genre(fleur),genre(fruit),genre(mois),genre(mort),genre(nature),genre(quart),genre(troisième)])`
- requête nécessaire : `ou([genre(année),genre(exprimer),genre(fleur),genre(fruit),genre(mois),genre(mort),genre(nature),genre(quart),genre(troisième)])`
- constructions à risque : coord_et, coord_ou
- mots pleins perdus : adp:de, adp:par, adp:de, adp:de
- règles (attribution du chercheur) : C06

### E57 : 31B21 (fr), type classe, famille 3

- libellé : `personne en transe ou en extase ayant une vision`
- lu (Net) : `personne en transe ou en extase ayant une vision`
- requête suffisante : `ou([et([type(v(e_1_6),extase),type(v(e_1_9),vision),evenement(v(v_1_7),avoir),role(v(v_1_7),agent,v(e_1_6)),role(v(v_1_7),patient,v(e_1_9))]),type(v(e_1_3),transe)])`
- requête nécessaire : `ou([et([type(v(e_1_6),extase),type(v(e_1_9),vision)]),type(v(e_1_3),transe)])`
- constructions à risque : coord_ou, en_prep_fr
- mots pleins perdus : adp:en, adp:en
- règles (attribution du chercheur) : C08, C11, D01, D02, D04, I03, I04

### E58 : 82A(MANDRICARDO) (fr), type individu, famille 8

- libellé : `Mandricard, roi des Tartares, fils d'Agricane`
- lu (Net) : `Mandricard, roi des Tartares, fils d'Agricane`
- requête suffisante : `nom(v(p),['MANDRICARD','MANDRICARDO'])`
- requête nécessaire : `nom(v(p),['MANDRICARD','MANDRICARDO'])`
- constructions à risque : perdu_plein, virgule
- mots pleins perdus : NOUN:roi, PROPN:Tartares, NOUN:fils, PROPN:Agricane, adp:d'
- règles (attribution du chercheur) : C05

### E59 : 25H1333 (fr), type classe, famille 2

- libellé : `crique, anse`
- lu (Net) : `crique, anse`
- requête suffisante : `ou([type(v(e_1_1),crique),type(v(e_1_3),anse)])`
- requête nécessaire : `ou([type(v(e_1_1),crique),type(v(e_1_3),anse)])`
- constructions à risque : virgule
- mots pleins perdus : -
- règles (attribution du chercheur) : C08, D01, D02, D04

### E60 : 25H232 (fr), type classe, famille 2

- libellé : `mers particulières, etc.`
- lu (Net) : `mers particulières, etc.`
- requête suffisante : `et([type(v(e_1_1),mer),propriete(v(e_1_1),particulier)])`
- requête nécessaire : `type(v(e_1_1),mer)`
- constructions à risque : virgule
- mots pleins perdus : -
- règles (attribution du chercheur) : C08, D01, D02, D04

