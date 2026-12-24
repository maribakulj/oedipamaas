%   Monde d'essai : quelques notations inventées. 2A et 2C1 : des sœurs « snakes: … » (2C1 sous un ancêtre dont le libellé
%   porte un verbe de changement d'état, en anglais dans une parenthèse) ; 2D : deux mots anglais, un seul mot français ;
%   2E : une composante contradictoire ; 2F et 2G : une arête qui n'est vitale que sans la deuxième partie ou sans la
%   parenthèse ; 2H : une recopie qui n'est pas stricte. 2I : une arête vitale dans le graphe complet mais pas dans celui
%   des points ; 2K : une clé sans sens dans K ; 2L : un second libellé qui ajoute un mot ; 2M : deux libellés dont les
%   clés diffèrent ; 2N : un numéral ; 2P à 2T : le mot d'un point ne masque aucun jeton (2P : deux mots anglais, un français ;
%   2Q : un pluriel français ; 2R : un composé qui a un sens ; 2S : un lemme fautif que seul le mot retenu corrige ; 2T : un
%   lemme fautif que seule la forme rattrape).
%   2U (un mot retenu qui n'est ni la forme ni le lemme), 2V (un composé non contigu) : la contre-vérification ; 2W : la casse.
%   2X, 2Y, 2Z, 2ZB (§ 4.8) : un retrait qui ne tient pas dans toutes les lectures (casse, mot retenu, découpage).
%   2ZA, 2ZC (variante sans entrée), 2ZD (composé verbal), 2ZE (forme de base d'un pluriel à trait d'union).
%   2Q7 (exception écrite avec un autre séparateur que le mot), 2Q9 (singulier français à casse exacte).
:- module(iconclass, [libelle/3, enfant/3]).
:- encoding(utf8).
libelle('2', en, nature).
libelle('2', fr, nature).
libelle('2A', en, snakes).
libelle('2A', fr, serpents).
libelle('2A(VIPER)', en, 'snakes: viper').
libelle('2A(VIPER)', fr, 'serpents : vipère').
libelle('2A(ASP)', en, 'snakes: asp').
libelle('2A(ASP)', fr, 'serpents : aspic').
libelle('2C', en, 'nature (turning)').
libelle('2C', fr, 'nature transformant').
libelle('2C1', en, snakes).
libelle('2C1', fr, serpents).
libelle('2C1(VIPER)', en, 'snakes: viper').
libelle('2C1(VIPER)', fr, 'serpents : vipère').
libelle('2D', en, 'crown and head').
libelle('2D', fr, 'tête').
libelle('2E', en, serpents).
libelle('2E', fr, serpents).
libelle('2E(B)', en, worms).
libelle('2E(B)', fr, 'serpents : orvet').
libelle('2F', en, 'dandelion ~ taraxacum').
libelle('2F', fr, pissenlit).
libelle('2G', en, 'dandelion (taraxacum)').
libelle('2G', fr, pissenlit).
libelle('2H', en, snakes).
libelle('2H', fr, serpents).
libelle('2H(ASP)', en, 'snakes: asp ~ reptiles').
libelle('2H(ASP)', fr, 'serpents : aspic').
libelle('2I', en, 'crown and head').
libelle('2I', fr, 'tête (couronne)').
libelle('2K(HORN ASP)', en, 'snakes: horn asp').
libelle('2K(HORN ASP)', fr, 'serpents : aspic').
libelle('2L', en, dandelion).
libelle('2L', fr, pissenlit).
libelle('2L', fr, 'pissenlit - AA - dent-de-lion').
libelle('2M(VIPER)', en, 'birds: viper').
libelle('2M(VIPER)', fr, 'serpents : vipère').
libelle('2M(VIPER)', fr, 'serpents : aspic').
libelle('2N', en, dandelion).
libelle('2N', fr, 'pissenlit (12)').
libelle('2P', en, 'tiara and brow').
libelle('2P', fr, 'front').
libelle('2Q', en, 'circlet').
libelle('2Q', fr, 'frontal et bandeaux').
libelle('2R', en, 'finger ring').
libelle('2R', fr, 'bague').
libelle('2S', en, 'tiara and brows').
libelle('2S', fr, 'front').
libelle('2T', en, 'tiara and brow').
libelle('2T', fr, 'front').
libelle('2U', en, 'tiara and brow').
libelle('2U', fr, 'front et bases').
libelle('2V', en, 'tiara and brow and band').
libelle('2V', fr, 'front').
libelle('2W', en, 'cross').
libelle('2W', fr, 'croix').
libelle('2X', en, 'brush and badger').
libelle('2X', fr, 'blaireau et habitant').
libelle('2Y(ACER)', en, 'trees: acer').
libelle('2Y(ACER)', fr, 'arbres : érable').
libelle('2Z', en, 'glasses').
libelle('2Z', fr, 'verre').
libelle('2ZA', en, 'tiaras').
libelle('2ZA', fr, 'front').
libelle('2ZC', en, 'diadems').
libelle('2ZC', fr, 'front').
libelle('2ZD', en, 'strike a blow').
libelle('2ZD', fr, 'coup').
libelle('2ZE', en, 'tiara and head-bands').
libelle('2ZE', fr, 'front').
libelle('2ZB', en, 'tiara and head band').
libelle('2ZB', fr, 'front').
libelle('2Q1', en, 'tiara and browses').
libelle('2Q1', fr, 'front').
libelle('2Q3', en, 'tiara').
libelle('2Q3', fr, 'front et bandelettes').
libelle('2Q7', en, 'tiara and men-of-war').
libelle('2Q7', fr, 'front').
libelle('2Q9', en, 'tiara and ribbon').
libelle('2Q9', fr, 'front et Galons').
enfant('2', '2A', 0).
enfant('2A', '2A(...)', 0).
enfant('2A(...)', '2A(VIPER)', 0).
enfant('2A(...)', '2A(ASP)', 1).
enfant('2', '2C', 2).
enfant('2C', '2C1', 0).
enfant('2C1', '2C1(...)', 0).
enfant('2C1(...)', '2C1(VIPER)', 0).
enfant('2', '2D', 3).
enfant('2', '2E', 4).
enfant('2E', '2E(B)', 0).
enfant('2', '2F', 5).
enfant('2', '2G', 6).
enfant('2', '2H', 7).
enfant('2H', '2H(...)', 0).
enfant('2H(...)', '2H(ASP)', 0).
enfant('2', '2I', 8).
enfant('2', '2K(HORN ASP)', 9).
enfant('2', '2L', 10).
enfant('2', '2M(VIPER)', 11).
enfant('2', '2N', 12).
enfant('2', '2P', 13).
enfant('2', '2Q', 14).
enfant('2', '2R', 15).
enfant('2', '2S', 16).
enfant('2', '2T', 17).
enfant('2', '2U', 18).
enfant('2', '2V', 19).
enfant('2', '2W', 20).
enfant('2', '2X', 21).
enfant('2', '2Y(ACER)', 22).
enfant('2', '2Z', 23).
enfant('2', '2ZB', 24).
enfant('2', '2ZA', 25).
enfant('2', '2ZC', 26).
enfant('2', '2ZD', 27).
enfant('2', '2ZE', 28).
enfant('2', '2Q1', 41).
enfant('2', '2Q3', 42).
enfant('2', '2Q7', 43).
enfant('2', '2Q9', 45).
