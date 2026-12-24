%   Monde d'essai : l'analyse enregistrée des libellés (mot(I, Forme, Lemme, Pos, Traits, Tete, Relation, Debut, Fin)),
%   écrite à la main.
:- module(libelles_lus, [partie/7, type/2]).
:- encoding(utf8).
partie('2A', en, 1, propre, snakes, [],
       [phrase([mot(1,snakes,snake,'NOUN',[],0,root,0,6)])]).
partie('2A', fr, 1, propre, serpents, [],
       [phrase([mot(1,serpents,serpent,'NOUN',[],0,root,0,8)])]).
partie('2A(VIPER)', en, 1, propre, 'snakes: viper', [],
       [phrase([mot(1,snakes,snake,'NOUN',[],0,root,0,6),mot(2,':',':','PUNCT',[],3,punct,6,7),mot(3,viper,viper,'NOUN',[],1,appos,8,13)])]).
partie('2A(VIPER)', fr, 1, propre, 'serpents : vipère', [],
       [phrase([mot(1,serpents,serpent,'NOUN',[],0,root,0,8),mot(2,':',':','PUNCT',[],3,punct,9,10),mot(3,'vipère','vipère','NOUN',[],1,appos,11,17)])]).
partie('2C1(VIPER)', en, 1, propre, 'snakes: viper', [],
       [phrase([mot(1,snakes,snake,'NOUN',[],0,root,0,6),mot(2,':',':','PUNCT',[],3,punct,6,7),mot(3,viper,viper,'NOUN',[],1,appos,8,13)])]).
partie('2C1(VIPER)', fr, 1, propre, 'serpents : vipère', [],
       [phrase([mot(1,serpents,serpent,'NOUN',[],0,root,0,8),mot(2,':',':','PUNCT',[],3,punct,9,10),mot(3,'vipère','vipère','NOUN',[],1,appos,11,17)])]).
partie('2A(ASP)', en, 1, propre, 'snakes: asp', [],
       [phrase([mot(1,snakes,snake,'NOUN',[],0,root,0,6),mot(2,':',':','PUNCT',[],3,punct,6,7),mot(3,asp,asp,'NOUN',[],1,appos,8,11)])]).
partie('2A(ASP)', fr, 1, propre, 'serpents : aspic', [],
       [phrase([mot(1,serpents,serpent,'NOUN',[],0,root,0,8),mot(2,':',':','PUNCT',[],3,punct,9,10),mot(3,aspic,aspic,'NOUN',[],1,appos,11,16)])]).
partie('2C', en, 1, propre, nature, [qualificatif("turning")],
       [phrase([mot(1,nature,nature,'NOUN',[],0,root,0,6)])]).
partie('2C', fr, 1, propre, 'nature transformant', [],
       [phrase([mot(1,nature,nature,'NOUN',[],0,root,0,6),mot(2,transformant,transformer,'VERB',[],1,acl,7,19)])]).
partie('2C1', en, 1, propre, snakes, [],
       [phrase([mot(1,snakes,snake,'NOUN',[],0,root,0,6)])]).
partie('2C1', fr, 1, propre, serpents, [],
       [phrase([mot(1,serpents,serpent,'NOUN',[],0,root,0,8)])]).
partie('2D', en, 1, propre, 'crown and head', [],
       [phrase([mot(1,crown,crown,'NOUN',[],0,root,0,5),mot(2,and,and,'CCONJ',[],3,cc,6,9),mot(3,head,head,'NOUN',[],1,conj,10,14)])]).
partie('2D', fr, 1, propre, 'tête', [],
       [phrase([mot(1,'tête','tête','NOUN',[],0,root,0,4)])]).
partie('2E', en, 1, propre, serpents, [],
       [phrase([mot(1,serpents,serpent,'NOUN',[],0,root,0,8)])]).
partie('2E', fr, 1, propre, serpents, [],
       [phrase([mot(1,serpents,serpent,'NOUN',[],0,root,0,8)])]).
partie('2E(B)', en, 1, propre, worms, [],
       [phrase([mot(1,worms,worm,'NOUN',[],0,root,0,5)])]).
partie('2E(B)', fr, 1, propre, 'serpents : orvet', [],
       [phrase([mot(1,serpents,serpent,'NOUN',[],0,root,0,8),mot(2,':',':','PUNCT',[],3,punct,9,10),mot(3,orvet,orvet,'NOUN',[],1,appos,11,16)])]).
partie('2F', en, 1, propre, dandelion, [],
       [phrase([mot(1,dandelion,dandelion,'NOUN',[],0,root,0,9)])]).
partie('2F', en, 2, gabarit, taraxacum, [],
       [phrase([mot(1,taraxacum,taraxacum,'NOUN',[],0,root,0,9)])]).
partie('2F', fr, 1, propre, pissenlit, [],
       [phrase([mot(1,pissenlit,pissenlit,'NOUN',[],0,root,0,9)])]).
partie('2G', en, 1, propre, dandelion, [facultatif("taraxacum")],
       [phrase([mot(1,dandelion,dandelion,'NOUN',[],0,root,0,9)])]).
partie('2G', fr, 1, propre, pissenlit, [],
       [phrase([mot(1,pissenlit,pissenlit,'NOUN',[],0,root,0,9)])]).
partie('2H', en, 1, propre, snakes, [],
       [phrase([mot(1,snakes,snake,'NOUN',[],0,root,0,6)])]).
partie('2H', fr, 1, propre, serpents, [],
       [phrase([mot(1,serpents,serpent,'NOUN',[],0,root,0,8)])]).
partie('2H(ASP)', en, 1, propre, 'snakes: asp', [],
       [phrase([mot(1,snakes,snake,'NOUN',[],0,root,0,6),mot(2,':',':','PUNCT',[],3,punct,6,7),mot(3,asp,asp,'NOUN',[],1,appos,8,11)])]).
partie('2H(ASP)', en, 2, gabarit, reptiles, [],
       [phrase([mot(1,reptiles,reptile,'NOUN',[],0,root,0,8)])]).
partie('2H(ASP)', fr, 1, propre, 'serpents : aspic', [],
       [phrase([mot(1,serpents,serpent,'NOUN',[],0,root,0,8),mot(2,':',':','PUNCT',[],3,punct,9,10),mot(3,aspic,aspic,'NOUN',[],1,appos,11,16)])]).
partie('2I', en, 1, propre, 'crown and head', [],
       [phrase([mot(1,crown,crown,'NOUN',[],0,root,0,5),mot(2,and,and,'CCONJ',[],3,cc,6,9),mot(3,head,head,'NOUN',[],1,conj,10,14)])]).
partie('2I', fr, 1, propre, 'tête', [qualificatif("couronne")],
       [phrase([mot(1,'tête','tête','NOUN',[],0,root,0,4)])]).
partie('2K(HORN ASP)', en, 1, propre, 'snakes: horn asp', [],
       [phrase([mot(1,snakes,snake,'NOUN',[],0,root,0,6),mot(2,':',':','PUNCT',[],4,punct,6,7),mot(3,horn,horn,'NOUN',[],4,compound,8,12),mot(4,asp,asp,'NOUN',[],1,appos,13,16)])]).
partie('2K(HORN ASP)', fr, 1, propre, 'serpents : aspic', [],
       [phrase([mot(1,serpents,serpent,'NOUN',[],0,root,0,8),mot(2,':',':','PUNCT',[],3,punct,9,10),mot(3,aspic,aspic,'NOUN',[],1,appos,11,16)])]).
partie('2L', en, 1, propre, dandelion, [],
       [phrase([mot(1,dandelion,dandelion,'NOUN',[],0,root,0,9)])]).
partie('2L', fr, 1, propre, pissenlit, [],
       [phrase([mot(1,pissenlit,pissenlit,'NOUN',[],0,root,0,9)])]).
partie('2L', fr, 1, propre, pissenlit, [],
       [phrase([mot(1,pissenlit,pissenlit,'NOUN',[],0,root,0,9)])]).
partie('2L', fr, 2, gabarit, 'AA', [],
       [phrase([mot(1,'AA','AA','NOUN',[],0,root,0,2)])]).
partie('2L', fr, 3, gabarit, 'dent-de-lion', [],
       [phrase([mot(1,'dent-de-lion','dent-de-lion','NOUN',[],0,root,0,12)])]).
partie('2M(VIPER)', en, 1, propre, 'birds: viper', [],
       [phrase([mot(1,birds,bird,'NOUN',[],0,root,0,5),mot(2,':',':','PUNCT',[],3,punct,5,6),mot(3,viper,viper,'NOUN',[],1,appos,7,12)])]).
partie('2M(VIPER)', fr, 1, propre, 'serpents : vipère', [],
       [phrase([mot(1,serpents,serpent,'NOUN',[],0,root,0,8),mot(2,':',':','PUNCT',[],3,punct,9,10),mot(3,'vipère','vipère','NOUN',[],1,appos,11,17)])]).
partie('2M(VIPER)', fr, 1, propre, 'serpents : aspic', [],
       [phrase([mot(1,serpents,serpent,'NOUN',[],0,root,0,8),mot(2,':',':','PUNCT',[],3,punct,9,10),mot(3,aspic,aspic,'NOUN',[],1,appos,11,16)])]).
partie('2N', en, 1, propre, dandelion, [],
       [phrase([mot(1,dandelion,dandelion,'NOUN',[],0,root,0,9)])]).
partie('2N', fr, 1, propre, pissenlit, [qualificatif("12")],
       [phrase([mot(1,pissenlit,pissenlit,'NOUN',[],0,root,0,9)])]).
partie('2P', en, 1, propre, 'tiara and brow', [],
       [phrase([mot(1,tiara,tiara,'NOUN',[],0,root,0,5),mot(2,and,and,'CCONJ',[],3,cc,6,9),mot(3,brow,brow,'NOUN',[],1,conj,10,14)])]).
partie('2P', fr, 1, propre, front, [],
       [phrase([mot(1,front,front,'NOUN',[],0,root,0,5)])]).
partie('2Q', en, 1, propre, circlet, [],
       [phrase([mot(1,circlet,circlet,'NOUN',[],0,root,0,7)])]).
partie('2Q', fr, 1, propre, 'frontal et bandeaux', [],
       [phrase([mot(1,frontal,frontal,'NOUN',[],0,root,0,7),mot(2,et,et,'CCONJ',[],3,cc,8,10),mot(3,bandeaux,bandeau,'NOUN',[],1,conj,11,19)])]).
partie('2R', en, 1, propre, 'finger ring', [],
       [phrase([mot(1,finger,finger,'NOUN',[],2,compound,0,6),mot(2,ring,ring,'NOUN',[],0,root,7,11)])]).
partie('2R', fr, 1, propre, bague, [],
       [phrase([mot(1,bague,bague,'NOUN',[],0,root,0,5)])]).
partie('2S', en, 1, propre, 'tiara and brows', [],
       [phrase([mot(1,tiara,tiara,'NOUN',[],0,root,0,5),mot(2,and,and,'CCONJ',[],3,cc,6,9),mot(3,brows,brows,'NOUN',[],1,conj,10,15)])]).
partie('2S', fr, 1, propre, front, [],
       [phrase([mot(1,front,front,'NOUN',[],0,root,0,5)])]).
partie('2T', en, 1, propre, 'tiara and brow', [],
       [phrase([mot(1,tiara,tiara,'NOUN',[],0,root,0,5),mot(2,and,and,'CCONJ',[],3,cc,6,9),mot(3,brow,braw,'NOUN',[],1,conj,10,14)])]).
partie('2T', fr, 1, propre, front, [],
       [phrase([mot(1,front,front,'NOUN',[],0,root,0,5)])]).
partie('2U', en, 1, propre, 'tiara and brow', [],
       [phrase([mot(1,tiara,tiara,'NOUN',[],0,root,0,5),mot(2,and,and,'CCONJ',[],3,cc,6,9),mot(3,brow,brow,'NOUN',[],1,conj,10,14)])]).
partie('2U', fr, 1, propre, 'front et bases', [],
       [phrase([mot(1,front,front,'NOUN',[],0,root,0,5),mot(2,et,et,'CCONJ',[],3,cc,6,8),mot(3,bases,base,'NOUN',[],1,conj,9,14)])]).
partie('2V', en, 1, propre, 'tiara and brow and band', [],
       [phrase([mot(1,tiara,tiara,'NOUN',[],0,root,0,5),mot(2,and,and,'CCONJ',[],3,cc,6,9),mot(3,brow,brow,'NOUN',[],1,conj,10,14),mot(4,and,and,'CCONJ',[],5,cc,15,18),mot(5,band,band,'NOUN',[],1,conj,19,23)])]).
partie('2V', fr, 1, propre, front, [],
       [phrase([mot(1,front,front,'NOUN',[],0,root,0,5)])]).
partie('2W', en, 1, propre, cross, [],
       [phrase([mot(1,cross,cross,'NOUN',[],0,root,0,5)])]).
partie('2W', fr, 1, propre, croix, [],
       [phrase([mot(1,croix,croix,'NOUN',[],0,root,0,5)])]).
partie('2X', en, 1, propre, 'brush and badger', [],
       [phrase([mot(1,brush,brush,'NOUN',[],0,root,0,5),mot(2,and,and,'CCONJ',[],3,cc,6,9),mot(3,badger,badger,'NOUN',[],1,conj,10,16)])]).
partie('2X', fr, 1, propre, 'blaireau et habitant', [],
       [phrase([mot(1,blaireau,blaireau,'NOUN',[],0,root,0,8),mot(2,et,et,'CCONJ',[],3,cc,9,11),mot(3,habitant,habitant,'NOUN',[],1,conj,12,20)])]).
partie('2Y(ACER)', en, 1, propre, 'trees: acer', [],
       [phrase([mot(1,trees,tree,'NOUN',[],0,root,0,5),mot(2,':',':','PUNCT',[],3,punct,5,6),mot(3,acer,acer,'NOUN',[],1,appos,7,11)])]).
partie('2Y(ACER)', fr, 1, propre, 'arbres : érable', [],
       [phrase([mot(1,arbres,arbre,'NOUN',[],0,root,0,6),mot(2,':',':','PUNCT',[],3,punct,7,8),mot(3,'érable','érable','NOUN',[],1,appos,9,15)])]).
partie('2Z', en, 1, propre, 'glasses', [],
       [phrase([mot(1,glasses,glass,'NOUN',[],0,root,0,7)])]).
partie('2Z', fr, 1, propre, 'verre', [],
       [phrase([mot(1,verre,verre,'NOUN',[],0,root,0,5)])]).
partie('2ZB', en, 1, propre, 'tiara and head band', [],
       [phrase([mot(1,tiara,tiara,'NOUN',[],0,root,0,5),mot(2,and,and,'CCONJ',[],4,cc,6,9),mot(3,head,head,'NOUN',[],4,compound,10,14),mot(4,band,band,'NOUN',[],1,conj,15,19)])]).
partie('2ZB', fr, 1, propre, 'front', [],
       [phrase([mot(1,front,front,'NOUN',[],0,root,0,5)])]).
partie('2ZA', en, 1, propre, tiaras, [],
       [phrase([mot(1,tiaras,tiara,'NOUN',[],0,root,0,6)])]).
partie('2ZA', fr, 1, propre, front, [],
       [phrase([mot(1,front,front,'NOUN',[],0,root,0,5)])]).
partie('2ZC', en, 1, propre, diadems, [],
       [phrase([mot(1,diadems,diadem,'NOUN',[],0,root,0,7)])]).
partie('2ZC', fr, 1, propre, front, [],
       [phrase([mot(1,front,front,'NOUN',[],0,root,0,5)])]).
partie('2ZD', en, 1, propre, 'strike a blow', [],
       [phrase([mot(1,strike,strike,'NOUN',[],0,root,0,6),mot(2,a,a,'DET',[],3,det,7,8),mot(3,blow,blow,'NOUN',[],1,appos,9,13)])]).
partie('2ZD', fr, 1, propre, coup, [],
       [phrase([mot(1,coup,coup,'NOUN',[],0,root,0,4)])]).
partie('2ZE', en, 1, propre, 'tiara and head-bands', [],
       [phrase([mot(1,tiara,tiara,'NOUN',[],0,root,0,5),mot(2,and,and,'CCONJ',[],3,cc,6,9),mot(3,'head-bands','head-bands','NOUN',[],1,conj,10,20)])]).
partie('2ZE', fr, 1, propre, front, [],
       [phrase([mot(1,front,front,'NOUN',[],0,root,0,5)])]).
partie('2Q1', en, 1, propre, 'tiara and browses', [],
       [phrase([mot(1,tiara,tiara,'NOUN',[],0,root,0,5),mot(2,and,and,'CCONJ',[],3,cc,6,9),mot(3,browses,browse,'NOUN',[],1,conj,10,17)])]).
partie('2Q1', fr, 1, propre, front, [],
       [phrase([mot(1,front,front,'NOUN',[],0,root,0,5)])]).
partie('2Q3', en, 1, propre, tiara, [],
       [phrase([mot(1,tiara,tiara,'NOUN',[],0,root,0,5)])]).
partie('2Q3', fr, 1, propre, 'front et bandelettes', [],
       [phrase([mot(1,front,front,'NOUN',[],0,root,0,5),mot(2,et,et,'CCONJ',[],3,cc,6,8),mot(3,bandelettes,bandelettes,'NOUN',[],1,conj,9,20)])]).
partie('2Q7', en, 1, propre, 'tiara and men-of-war', [],
       [phrase([mot(1,tiara,tiara,'NOUN',[],0,root,0,5),mot(2,and,and,'CCONJ',[],3,cc,6,9),mot(3,'men-of-war','men-of-war','NOUN',[],1,conj,10,20)])]).
partie('2Q7', fr, 1, propre, front, [],
       [phrase([mot(1,front,front,'NOUN',[],0,root,0,5)])]).
partie('2Q9', en, 1, propre, 'tiara and ribbon', [],
       [phrase([mot(1,tiara,tiara,'NOUN',[],0,root,0,5),mot(2,and,and,'CCONJ',[],3,cc,6,9),mot(3,ribbon,ribbon,'NOUN',[],1,conj,10,16)])]).
partie('2Q9', fr, 1, propre, 'front et Galons', [],
       [phrase([mot(1,front,front,'NOUN',[],0,root,0,5),mot(2,et,et,'CCONJ',[],3,cc,6,8),mot(3,'Galons',galons,'NOUN',[],1,conj,9,15)])]).
type('2', concept).
type('2A', classe).
type('2A(VIPER)', classe).
type('2A(ASP)', classe).
type('2C', concept).
type('2C1', classe).
type('2C1(VIPER)', classe).
type('2D', concept).
type('2E', concept).
type('2E(B)', concept).
type('2F', concept).
type('2G', concept).
type('2H', classe).
type('2H(ASP)', classe).
type('2I', concept).
type('2K(HORN ASP)', classe).
type('2L', concept).
type('2M(VIPER)', classe).
type('2N', concept).
type('2P', concept).
type('2Q', concept).
type('2R', concept).
type('2S', concept).
type('2T', concept).
type('2U', concept).
type('2V', concept).
type('2W', concept).
type('2X', concept).
type('2Y(ACER)', classe).
type('2Z', concept).
type('2ZB', concept).
type('2ZA', concept).
type('2ZC', concept).
type('2ZD', concept).
type('2ZE', concept).
type('2Q1', concept).
type('2Q3', concept).
type('2Q7', concept).
type('2Q9', concept).
