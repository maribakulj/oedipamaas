/*  TESTS DE SPÉCIFICATION de DIS : deux noms dits identiques ne sont pas dits distincts.

    SPÉCIFICATION. SPEC_DISTINCTION.md v0.1 puis v0.2 (01/01, « identité dite par la forme »), qui prévaut ; SHA-256 de la version lue :
    0a2b316e5c0dc2831d0890af5443fa3dde53e8ddfe19eead9e0937a144fde7d0
    (/home/user/donnees/etudes/distinction_0101/).

      DIS v0.2  la présomption distincts(X, Y) n'est levée que si l'identité est dite par la forme, lue sur le texte et l'arbre :
        (a) épithète : N1 puis N2, contigus, avec au plus un déterminant défini entre eux, sans ponctuation ni conjonction ;
        (b) apposition à virgule : N1, virgule (guillemets ignorés), déterminant défini, N2 (modifieurs de N2 admis), et N1 n'est le
            complément d'aucun nom ou verbe placé avant lui par une préposition ; rien d'autre entre N1 et la virgule.
        Tout autre `meme` entre deux noms propres garde `distincts` et donne la raison identite_non_etablie(N1, N2), qui interdit
        compilee. La fermeture ne se fait que sur les identités établies. `meme` ne change pas.
      D-1 bis  toute suffisante qui exige encore meme et distincts d'un même couple porte identite_non_etablie, aucune n'est compilee.
      D-2 bis  seuls changent le retrait de distincts entre identités établies, l'ajout de la raison et des baisses de statut. Aucun
               statut ne monte.

    ATTENDUS CHANGÉS PAR LA v0.2 (la v0.1 tenait tout `meme` pour un fait du libellé) : deux_appositions (le troisième nom n'est pas
    contigu au premier : distinction gardée), les faits écrits sans texte (aucune forme : rien n'est levé), D-1, D-2.

    ATTENDUS. D'après la spécification, sur des analyses et des faits écrits à la main ; jamais d'après les sorties du code testé. Le code
    n'a été lu que pour ses interfaces : interpretation:interpreter/5 (arbre vers faits), requetes_iconclass:graphe_requete/5 (faits vers
    conditions, là où `distincts` est posé) et compiler/3.

    CE QUE LE FICHIER NE DÉCIDE PAS : l'ordre des conditions ; la forme des arguments N1 et N2 de identite_non_etablie/2 (seuls le
    foncteur et l'arité sont exigés) ; le jugement D-3 bis (lecture à l'aveugle).

    MONTAGE. Les arbres écrits à la main et les lignes synthétiques (notation 97Q9, type scène posé ici) se jouent avec des doublures
    déclarées (morphologie, WordNet, Iconclass et lexique des noms joints vides). Avec OEDIPAMAAS_BASE, les groupes dis_reel compilent des libellés de la base.
    La satisfiabilité est jugée par le noyau (satisfaction:satisfaire/5) sur un K et des graphes écrits ici. L'aide
    identite_par_la_forme.pl (lecture de (a) et (b) sans code du moteur) est contrôlée contre les attendus écrits à la main.

    ENVIRONNEMENT
      OEDIPAMAAS_BASE               base compilée (libelles_lus) ; absente : dis_reel et dis_reel_option SAUTÉS ; incomplète : échec.
      OEDIPAMAAS_INDEX_DIS          requetes_index.pl entier produit avec DIS ; absent : dis_index SAUTÉ.
      OEDIPAMAAS_INDEX_DIS_AVANT    le même sans DIS (même code, même base), pour D-2 ; absent : dis_index_diff SAUTÉ.
      OEDIPAMAAS_GRAINE             graine variable du générateur (défaut : horloge) ; la graine fixée est 20270102.
    UN TEST QUI ÉCHOUE est un résultat : il ne s'affaiblit pas (rôle : ingénieur de tests).  */
:- encoding(utf8).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/interpretation', []).
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/sujets', []).
:- use_module('../../oedipamaas/socle/coordination_classes', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(prolog_wrap)).
:- use_module(identite_par_la_forme, [etablie_par_la_forme/3]).

:- dynamic libelles_lus:partie/7.
:- dynamic dis_base_chargee/0, dis_doublure/1, dis_avant/3, dis_apres/3, dis_partie_synthetique/1, dis_lexique_vide/0.

% ================================================================================================================================
% La morphologie, la base
% ================================================================================================================================

dis_base(B) :- getenv('OEDIPAMAAS_BASE', B), B \== ''.
base_donnee :- dis_base(_).
index_donne :- getenv('OEDIPAMAAS_INDEX_DIS', P), P \== ''.
index_avant_donne :- index_donne, getenv('OEDIPAMAAS_INDEX_DIS_AVANT', P), P \== ''.

:- initialization(annoncer).
annoncer :-
    (   base_donnee -> true
    ;   format(user_error, "test_distinction_noms : groupe dis_reel SAUTE : OEDIPAMAAS_BASE absente (11C1 et 73B831 non mesures)~n", []),
        format(user_error, "test_distinction_noms : groupe dis_reel_option SAUTE : OEDIPAMAAS_BASE absente (coordination avec l'option non mesuree)~n", [])
    ),
    (   index_donne -> true
    ;   format(user_error, "test_distinction_noms : groupe dis_index SAUTE : OEDIPAMAAS_INDEX_DIS absent (D-1 sur l'index entier non mesure)~n", [])
    ),
    (   index_avant_donne -> true
    ;   format(user_error, "test_distinction_noms : groupe dis_index_diff SAUTE : OEDIPAMAAS_INDEX_DIS_AVANT absent (D-2 non mesure)~n", [])
    ).

charger_la_base :-
    (   dis_base_chargee -> true
    ;   dis_base(B),
        oedipamaas:charger_base(B),
        directory_file_path(B, 'ressources.qlf', R), load_files(R, []),
        directory_file_path(B, 'libelles_lus.pl', Corpus), load_files(Corpus, []),
        assertz(dis_base_chargee)
    ).

% les arbres écrits à la main se jouent avec la doublure, que OEDIPAMAAS_BASE soit posé ou non : leurs attendus ne dépendent pas d'un
% lexique réel. La base n'est chargée que par les groupes dis_reel, placés après.
morphologie_en_place :-
    (   dis_base_chargee -> true
    ;   dynamic([wordnet:s/6, wordnet:exc/3]),
        wrap_predicate(sujets:morphologie_exigee, dism, _, true),
        assertz(morphologie:lemmes(_, _, []), R1),
        assertz((morphologie:tous_lemmes(W, Ws) :- Ws = [W]), R2),
        assertz(dis_doublure(R1)), assertz(dis_doublure(R2)),
        lexique_vide_en_place
    ).
morphologie_retiree :-
    ignore(unwrap_predicate(sujets:morphologie_exigee/0, dism)),
    forall(retract(dis_doublure(R)), erase(R)),
    (   retract(dis_lexique_vide) -> abolish(noms_joints_index:nom_joint/1) ; true ).
% doublure déclarée : lexique des noms joints vide (aucun des noms inventés n'est un nom joint) ; posée seulement s'il n'est pas chargé
lexique_vide_en_place :-
    (   predicate_property(noms_joints_index:nom_joint(_), defined) -> true
    ;   dynamic(noms_joints_index:nom_joint/1), assertz(dis_lexique_vide) ).

% ================================================================================================================================
% Arbre écrit à la main -> faits du lecteur -> conditions de la requête
% ================================================================================================================================

% w(Forme, Upos, Tete, Dep) ; lemme = forme
mots_lus(Ws, Texte, Ms) :- mots_lus(Ws, 1, 0, Fs, Ms), atomic_list_concat(Fs, Texte).
mots_lus([], _, _, [], []).
mots_lus([w(F, U, H, D)|Ws], I, Prec, [Txt|Fs], [mot(I, F, Lm, U, Tr, H, D, Deb, Fin)|Ms]) :-
    ( U == 'PROPN' -> Lm = F, Tr = ['Number'='Sing']
    ; U == 'DET' -> Lm = F, ( memberchk(F, [a, an]) -> Tr = ['Definite'='Ind', 'PronType'='Art'] ; Tr = ['Definite'='Def', 'PronType'='Art'] )
    ; Lm = F, Tr = [] ),
    ( I == 1 -> Deb = 0, Txt = F ; Deb is Prec + 1, atom_concat(' ', F, Txt) ),
    atom_length(F, Len), Fin is Deb + Len, I1 is I + 1,
    mots_lus(Ws, I1, Fin, Fs, Ms).

conditions(Ws, Cs) :-
    mots_lus(Ws, Texte, Ms), Ph = [phrase(Ms)],
    interpretation:interpreter(Texte, en, description, Ph, Fs),
    b_setval(definitions_langue, en),
    requetes_iconclass:graphe_requete(Fs, Ph, all, Cs, _), !.

% l'arbre : « God the Father » et ses variantes ; les noms aux positions 1, 3, 5
arbre(god_the_father, [w('God', 'PROPN', 0, root), w(the, 'DET', 3, det), w('Father', 'PROPN', 1, appos)]).
arbre(john_the_baptist, [w('John', 'PROPN', 0, root), w(the, 'DET', 3, det), w('Baptist', 'PROPN', 1, appos)]).
% chaîne : God <- Father <- Son (meme(1,3), meme(3,5) ; la fermeture donne 1 et 5)
arbre(chaine, [w('God', 'PROPN', 0, root), w(the, 'DET', 3, det), w('Father', 'PROPN', 1, appos), w(the, 'DET', 5, det),
               w('Son', 'PROPN', 3, appos)]).
% deux appositions à la même tête : 3 et 5 par symétrie et transitivité
arbre(deux_appositions, [w('God', 'PROPN', 0, root), w(the, 'DET', 3, det), w('Father', 'PROPN', 1, appos), w(the, 'DET', 5, det),
                         w('Son', 'PROPN', 1, appos)]).
% un nom hors de la classe
arbre(hors_classe, [w('God', 'PROPN', 0, root), w(the, 'DET', 3, det), w('Father', 'PROPN', 1, appos), w(and, 'CCONJ', 5, cc),
                    w('Mary', 'PROPN', 1, conj)]).
% deux classes
arbre(deux_classes, [w('God', 'PROPN', 0, root), w(the, 'DET', 3, det), w('Father', 'PROPN', 1, appos), w(and, 'CCONJ', 5, cc),
                     w('John', 'PROPN', 1, conj), w(the, 'DET', 7, det), w('Baptist', 'PROPN', 5, appos)]).
% aucune apposition
arbre(sans_meme, [w('Peter', 'PROPN', 0, root), w(and, 'CCONJ', 3, cc), w('Paul', 'PROPN', 1, conj)]).
arbre(sans_meme_trois, [w('Peter', 'PROPN', 0, root), w(with, 'ADP', 3, case), w('Paul', 'PROPN', 1, nmod), w(and, 'CCONJ', 5, cc),
                        w('Mary', 'PROPN', 3, conj)]).

% ---- v0.2 : phrases de contrôle inventées ici (aucune n'est citée par la spécification) ------------------------------------------
% (a) épithète, avec et sans déterminant
arbre(pepin, [w('Pepin', 'PROPN', 0, root), w(the, 'DET', 3, det), w('Short', 'PROPN', 1, appos)]).
arbre(judas, [w('Judas', 'PROPN', 0, root), w('Iscariot', 'PROPN', 1, appos)]).
arbre(chaine_etablie, [w('Pepin', 'PROPN', 0, root), w(the, 'DET', 3, det), w('Short', 'PROPN', 1, appos), w(the, 'DET', 5, det),
                       w('Bold', 'PROPN', 3, appos)]).
% (b) virgule : déterminant défini, modifieur, guillemets, N1 objet sans préposition, N1 complément d'un verbe placé APRÈS lui
arbre(hecate, [w('Hecate', 'PROPN', 0, root), w(',', 'PUNCT', 4, punct), w(the, 'DET', 4, det), w('Wanderer', 'PROPN', 1, appos)]).
arbre(apollon_modifie, [w('Apollo', 'PROPN', 0, root), w(',', 'PUNCT', 5, punct), w(the, 'DET', 5, det), w(radiant, 'ADJ', 5, amod),
                        w('Archer', 'PROPN', 1, appos)]).
arbre(neron_guillemets, [w('Nero', 'PROPN', 0, root), w(',', 'PUNCT', 5, punct), w('\'', 'PUNCT', 5, punct), w(the, 'DET', 5, det),
                         w('Matricide', 'PROPN', 1, appos), w('\'', 'PUNCT', 5, punct)]).
arbre(ganymede_objet, [w('Jupiter', 'PROPN', 2, nsubj), w(abducts, 'VERB', 0, root), w('Ganymede', 'PROPN', 2, obj),
                       w(',', 'PUNCT', 6, punct), w(the, 'DET', 6, det), w('Cupbearer', 'PROPN', 3, appos)]).
arbre(troie_en_tete, [w('From', 'ADP', 2, case), w('Troy', 'PROPN', 8, obl), w(',', 'PUNCT', 5, punct), w(the, 'DET', 5, det),
                      w('Ilion', 'PROPN', 2, appos), w(',', 'PUNCT', 5, punct), w('Aeneas', 'PROPN', 8, nsubj), w(flees, 'VERB', 0, root)]).
% contre-exemples : énumération, indéfini, titre entre guillemets, complément suivi d'une virgule (d'un nom, d'un verbe), quelque chose
% entre N1 et la virgule, nom non contigu, autre ponctuation
arbre(enumeration, [w('Castor', 'PROPN', 0, root), w(',', 'PUNCT', 3, punct), w('Pollux', 'PROPN', 1, appos)]).
arbre(indefini_virgule, [w('Simon', 'PROPN', 0, root), w(',', 'PUNCT', 4, punct), w(a, 'DET', 4, det), w('Zealot', 'PROPN', 1, appos)]).
arbre(indefini_nu, [w('Simon', 'PROPN', 0, root), w(a, 'DET', 3, det), w('Zealot', 'PROPN', 1, appos)]).
arbre(titre_guillemets, [w('Madonna', 'PROPN', 0, root), w(',', 'PUNCT', 4, punct), w('\'', 'PUNCT', 4, punct),
                         w('Misericordia', 'PROPN', 1, appos), w('\'', 'PUNCT', 4, punct)]).
arbre(complement_d_un_nom, [w(the, 'DET', 2, det), w(temple, 'NOUN', 0, root), w(of, 'ADP', 4, case), w('Apollo', 'PROPN', 2, nmod),
                            w(',', 'PUNCT', 7, punct), w(the, 'DET', 7, det), w('Pythia', 'PROPN', 4, appos)]).
arbre(complement_d_un_verbe, [w('Aeneas', 'PROPN', 2, nsubj), w(flees, 'VERB', 0, root), w(from, 'ADP', 4, case),
                              w('Troy', 'PROPN', 2, obl), w(',', 'PUNCT', 7, punct), w(the, 'DET', 7, det), w('Ilion', 'PROPN', 4, appos)]).
arbre(entre_n1_et_virgule, [w('Hecate', 'PROPN', 0, root), w(of, 'ADP', 3, case), w('Caria', 'PROPN', 1, nmod), w(',', 'PUNCT', 6, punct),
                            w(the, 'DET', 6, det), w('Wanderer', 'PROPN', 1, appos)]).
arbre(non_contigu, [w('Mary', 'PROPN', 0, root), w(of, 'ADP', 3, case), w('Bethany', 'PROPN', 1, nmod), w(the, 'DET', 5, det),
                    w('Magdalene', 'PROPN', 1, appos)]).
arbre(tiret, [w('Diana', 'PROPN', 0, root), w('-', 'PUNCT', 4, punct), w(the, 'DET', 4, det), w('Huntress', 'PROPN', 1, appos)]).
% fermeture : Pepin = Short (a) ; Charles rattaché à Short par une virgule nue : non établi, il reste distinct des deux
arbre(fermeture_mixte, [w('Pepin', 'PROPN', 0, root), w(the, 'DET', 3, det), w('Short', 'PROPN', 1, appos), w(',', 'PUNCT', 5, punct),
                        w('Charles', 'PROPN', 3, appos)]).

nom_at(I, K, nom(v(E), [K])) :- atom_concat(e_1_, I, E).
meme_at(I, J, meme(v(A), v(B))) :- atom_concat(e_1_, I, A), atom_concat(e_1_, J, B).
dist_at(I, J, distincts(v(A), v(B))) :- atom_concat(e_1_, I, A), atom_concat(e_1_, J, B).

% les atomes de noms, d'identité et de distinction attendus : noms(P-K), memes(I-J), distincts(I-J) (I < J)
attendu(god_the_father, [1-'GOD', 3-'FATHER'], [1-3], []).
attendu(john_the_baptist, [1-'JOHN', 3-'BAPTIST'], [1-3], []).
attendu(chaine, [1-'GOD', 3-'FATHER', 5-'SON'], [1-3, 3-5], []).
% v0.2 : « Son » n'est pas contigu à « God » (attendu v0.1 : aucune distinction)
attendu(deux_appositions, [1-'GOD', 3-'FATHER', 5-'SON'], [1-3, 1-5], [1-5, 3-5]).
attendu(hors_classe, [1-'GOD', 3-'FATHER', 5-'MARY'], [1-3], [1-5, 3-5]).
attendu(deux_classes, [1-'GOD', 3-'FATHER', 5-'JOHN', 7-'BAPTIST'], [1-3, 5-7], [1-5, 1-7, 3-5, 3-7]).
attendu(sans_meme, [1-'PETER', 3-'PAUL'], [], [1-3]).
attendu(sans_meme_trois, [1-'PETER', 3-'PAUL', 5-'MARY'], [], [1-3, 1-5, 3-5]).

attendu(pepin, [1-'PEPIN', 3-'SHORT'], [1-3], []).
attendu(judas, [1-'JUDAS', 2-'ISCARIOT'], [1-2], []).
attendu(chaine_etablie, [1-'PEPIN', 3-'SHORT', 5-'BOLD'], [1-3, 3-5], []).
attendu(hecate, [1-'HECATE', 4-'WANDERER'], [1-4], []).
attendu(apollon_modifie, [1-'APOLLO', 5-'ARCHER'], [1-5], []).
attendu(neron_guillemets, [1-'NERO', 5-'MATRICIDE'], [1-5], []).
attendu(ganymede_objet, [1-'JUPITER', 3-'GANYMEDE', 6-'CUPBEARER'], [3-6], [1-3, 1-6]).
attendu(troie_en_tete, [2-'TROY', 5-'ILION', 7-'AENEAS'], [2-5], [2-7, 5-7]).
attendu(enumeration, [1-'CASTOR', 3-'POLLUX'], [1-3], [1-3]).
attendu(indefini_virgule, [1-'SIMON', 4-'ZEALOT'], [1-4], [1-4]).
attendu(indefini_nu, [1-'SIMON', 3-'ZEALOT'], [1-3], [1-3]).
attendu(titre_guillemets, [1-'MADONNA', 4-'MISERICORDIA'], [1-4], [1-4]).
attendu(complement_d_un_nom, [4-'APOLLO', 7-'PYTHIA'], [4-7], [4-7]).
attendu(complement_d_un_verbe, [1-'AENEAS', 4-'TROY', 7-'ILION'], [4-7], [1-4, 1-7, 4-7]).
attendu(entre_n1_et_virgule, [1-'HECATE', 3-'CARIA', 6-'WANDERER'], [1-6], [1-3, 1-6, 3-6]).
attendu(non_contigu, [1-'MARY', 3-'BETHANY', 5-'MAGDALENE'], [1-5], [1-3, 1-5, 3-5]).
attendu(tiret, [1-'DIANA', 4-'HUNTRESS'], [1-4], [1-4]).
attendu(fermeture_mixte, [1-'PEPIN', 3-'SHORT', 5-'CHARLES'], [1-3, 3-5], [1-5, 3-5]).

% les identités dites par la forme, écrites à la main (les autres `meme` de l'arbre sont non établis)
etablies(god_the_father, [1-3]).
etablies(john_the_baptist, [1-3]).
etablies(chaine, [1-3, 3-5]).
etablies(deux_appositions, [1-3]).
etablies(hors_classe, [1-3]).
etablies(deux_classes, [1-3, 5-7]).
etablies(sans_meme, []).
etablies(sans_meme_trois, []).
etablies(pepin, [1-3]).
etablies(judas, [1-2]).
etablies(chaine_etablie, [1-3, 3-5]).
etablies(hecate, [1-4]).
etablies(apollon_modifie, [1-5]).
etablies(neron_guillemets, [1-5]).
etablies(ganymede_objet, [3-6]).
etablies(troie_en_tete, [2-5]).
etablies(fermeture_mixte, [1-3]).
etablies(C, []) :- memberchk(C, [enumeration, indefini_virgule, indefini_nu, titre_guillemets, complement_d_un_nom, complement_d_un_verbe,
                                 entre_n1_et_virgule, non_contigu, tiret]).

% on compare les atomes nom, meme et distincts (comme ensembles, sans doublon)
identite(C) :- C = nom(_, _) ; C = meme(_, _) ; C = distincts(_, _).
canon_atome(distincts(X, Y), distincts(A, B)) :- !, msort([X, Y], [A, B]).
canon_atome(meme(X, Y), meme(A, B)) :- !, msort([X, Y], [A, B]).
canon_atome(C, C).
canon(Cs, S) :- include(identite, Cs, Is), maplist(canon_atome, Is, Js), msort(Js, S).

verifier_arbre(Cas) :-
    arbre(Cas, Ws), attendu(Cas, Ns, Ms, Ds), conditions(Ws, Cs),
    findall(A, ( member(I-K, Ns), nom_at(I, K, A) ), A1), findall(A, ( member(I-J, Ms), meme_at(I, J, A) ), A2),
    findall(A, ( member(I-J, Ds), dist_at(I, J, A) ), A3), append([A1, A2, A3], Att0),
    canon(Att0, Att), canon(Cs, Obt),
    (   Obt == Att -> true
    ;   mots_lus(Ws, T, _), format(user_error, "~n  ~w, « ~w » :~n    attendu ~q~n    obtenu  ~q~n", [Cas, T, Att, Obt]), fail ).

:- begin_tests(dis_arbres, [setup(morphologie_en_place), cleanup(morphologie_retiree)]).

test(apposition_de_deux_noms, [forall(member(C, [god_the_father, john_the_baptist]))]) :- verifier_arbre(C).
test(fermeture_transitive, [forall(member(C, [chaine, deux_appositions]))]) :- verifier_arbre(C).
test(nom_hors_de_la_classe_reste_distinct) :- verifier_arbre(hors_classe).
test(deux_classes_restent_distinctes) :- verifier_arbre(deux_classes).
test(sans_meme_rien_ne_change, [forall(member(C, [sans_meme, sans_meme_trois]))]) :- verifier_arbre(C).
% v0.2 (a) et (b) : formes établies
test(forme_a_epithete, [forall(member(C, [pepin, judas, chaine_etablie]))]) :- verifier_arbre(C).
test(forme_b_apposition_a_virgule, [forall(member(C, [hecate, apollon_modifie, neron_guillemets, ganymede_objet, troie_en_tete]))]) :-
    verifier_arbre(C).
% v0.2, contre-exemples : la distinction reste (rien n'est gagné)
test(identite_non_etablie_la_distinction_reste,
     [forall(member(C, [enumeration, indefini_virgule, indefini_nu, titre_guillemets, complement_d_un_nom, complement_d_un_verbe,
                        entre_n1_et_virgule, non_contigu, tiret]))]) :- verifier_arbre(C).
test(la_fermeture_ne_passe_que_par_les_identites_etablies) :- verifier_arbre(fermeture_mixte).
% l'aide de lecture des formes (identite_par_la_forme.pl) dit la même chose que les attendus écrits à la main
test(aide_de_forme_conforme_aux_attendus, [forall(etablies(Cas, Es))]) :-
    arbre(Cas, Ws), attendu(Cas, _, Liens, _), mots_lus(Ws, _, Ms),
    findall(I-J, ( member(I-J, Liens), etablie_par_la_forme(Ms, I, J) ), Lues),
    assertion(Lues == Es).

:- end_tests(dis_arbres).

% ================================================================================================================================
% Faits écrits à la main : fermeture à travers une entité sans nom, sens de la coréférence, alternatives séparées
% ================================================================================================================================

% ent(I, Nom) : une entité du mot I (Nom = sans : un type « man » sans nom) ; le passage de I commence à 10 * I
faits(Ents, Corefs, Fs) :-
    findall(F, ( member(ent(I, Nom), Ents), fait_ent(I, Nom, F) ), F1),
    findall(coref(A, B), ( member(I-J, Corefs), atom_concat(e_1_, I, A), atom_concat(e_1_, J, B) ), F2),
    append(F1, F2, Fs).
fait_ent(I, Nom, F) :-
    atom_concat(e_1_, I, E), atom_concat(p_, I, P), D is 10 * I, Fin is D + 5,
    (   Nom == sans -> ( F = entite(E, man, P) ; F = passage(P, D, Fin) )
    ;   atom_concat(n_, E, Id), ( F = entite(E, nom_propre, P) ; F = passage(P, D, Fin) ; F = nom(Id, E, Nom, P) ) ).

conditions_faits(Ents, Corefs, Portee, Cs) :-
    faits(Ents, Corefs, Fs), b_setval(definitions_langue, en),
    requetes_iconclass:graphe_requete(Fs, [], Portee, Cs, _), !.

distincts_de(Cs, Ds) :-
    findall(I-J, ( member(distincts(v(A), v(B)), Cs), indice(A, IA), indice(B, IB), I is min(IA, IB), J is max(IA, IB) ), Ds0),
    msort(Ds0, Ds).
memes_de(Cs, Ms) :-
    findall(I-J, ( member(meme(v(A), v(B)), Cs), indice(A, IA), indice(B, IB), I is min(IA, IB), J is max(IA, IB) ), Ms0),
    msort(Ms0, Ms).
indice(E, I) :- atom_concat(e_1_, A, E), atom_number(A, I).

% faits_cas(Cas, Entites, Corefs, Portee, Memes, Distincts)
% v0.2 : ces faits n'ont ni texte ni arbre, aucune forme ne dit l'identité : la distinction reste (v0.1 : elle était levée)
faits_cas(entite_sans_nom_intermediaire, [ent(1, 'God'), ent(2, sans), ent(3, 'Father')], [1-2, 2-3], all, [1-2, 2-3], [1-3]).
faits_cas(coreference_inversee, [ent(1, 'God'), ent(3, 'Father')], [3-1], all, [1-3], [1-3]).
faits_cas(cycle, [ent(1, 'God'), ent(3, 'Father'), ent(5, 'Son')], [1-3, 3-5, 5-1], all, [1-3, 1-5, 3-5], [1-3, 1-5, 3-5]).
% meme nom deux fois, sans coréférence : jamais distincts (même clé)
faits_cas(meme_nom_deux_fois, [ent(1, 'God'), ent(3, 'God')], [], all, [], []).
% deux alternatives : la coréférence de l'une ne lève rien dans l'autre (les noms sont les mêmes)
faits_cas(alternative_avec_meme, [ent(1, 'God'), ent(2, 'Father'), ent(5, 'God'), ent(6, 'Father')], [1-2], debuts([10, 20]), [1-2], [1-2]).
faits_cas(alternative_sans_meme, [ent(1, 'God'), ent(2, 'Father'), ent(5, 'God'), ent(6, 'Father')], [1-2], debuts([50, 60]), [], [5-6]).
% limite : l'intermédiaire de la chaîne n'est pas dans l'alternative : ses `meme` n'y sont pas, la distinction reste
faits_cas(intermediaire_hors_de_l_alternative, [ent(1, 'God'), ent(2, sans), ent(3, 'Father')], [1-2, 2-3], debuts([10, 30]), [], [1-3]).

:- begin_tests(dis_faits, [setup(morphologie_en_place), cleanup(morphologie_retiree)]).

test(cas, [forall(faits_cas(Cas, Es, Co, Po, Ms, Ds))]) :-
    conditions_faits(Es, Co, Po, Cs), memes_de(Cs, M), distincts_de(Cs, D),
    (   M == Ms, D == Ds -> true
    ;   format(user_error, "~n  ~w : attendu meme ~q distincts ~q, obtenu meme ~q distincts ~q~n", [Cas, Ms, Ds, M, D]), fail ).

:- end_tests(dis_faits).

% ================================================================================================================================
% Satisfiabilité : un petit K écrit à la main, des graphes écrits à la main
% ================================================================================================================================

% « God », « Father » et « Son » désignent le même individu ; « Mary » un autre, documenté distinct
dis_k(dis_k_un_individu,
      [ cle_de_nom('God', 'GOD'), cle_de_nom('Father', 'FATHER'), cle_de_nom('Son', 'SON'), cle_de_nom('Mary', 'MARY'),
        designe(en, 'GOD', i_dieu), designe(en, 'FATHER', i_dieu), designe(en, 'SON', i_dieu), designe(en, 'MARY', i_marie),
        distincts(i_dieu, i_marie, test),
        exhaustif(designe(en, 'GOD')), exhaustif(designe(en, 'FATHER')), exhaustif(designe(en, 'SON')),
        exhaustif(designe(en, 'MARY')) ]).
% « God » et « Father » désignent deux individus documentés distincts : le `meme` de l'apposition ne peut pas être satisfait
dis_k(dis_k_deux_individus,
      [ cle_de_nom('God', 'GOD'), cle_de_nom('Father', 'FATHER'), designe(en, 'GOD', i_dieu), designe(en, 'FATHER', i_pere),
        distincts(i_dieu, i_pere, test), exhaustif(designe(en, 'GOD')), exhaustif(designe(en, 'FATHER')) ]).
construire_k(M) :-
    dis_k(M, Fs),
    forall(member(N/A, [sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, version/1, cle_de_nom/2, designe/3, alias/2,
                        distincts/3]),
           ( M:dynamic(N/A), functor(H, N, A), M:retractall(H) )),
    M:assertz(version('distinction 1')),
    forall(member(F, Fs), ( M:assertz(F), ( F = cle_de_nom(_, _) -> true ; M:assertz(fondement(F, attestee(test))) ) )).

% graphe(Entites, G) : Entites, des listes de noms, une entité représentée et affirmée par liste
graphe_noms(Entites, [texte("x"), doc(en, description)|Fs]) :- graphe_noms_(Entites, 1, 1, Fs).
graphe_noms_([], _, _, []).
graphe_noms_([Noms|Es], K, N0, Fs) :-
    atom_concat(e, K, E), atom_concat(p_, E, P),
    qualifies(E, Qe), append([entite(E, homme, P), passage(P, 0, 1)|Qe], Fn, Fs),
    noms_graphe(Noms, E, N0, N1, Fn, Reste),
    K1 is K + 1, graphe_noms_(Es, K1, N1, Reste).
noms_graphe([], _, N, N, R, R).
noms_graphe([Nom|Ns], E, N0, N, Fs, R) :-
    atom_concat(n, N0, Id), atom_concat(p_, Id, P), qualifies(Id, Q),
    append([nom(Id, E, Nom, P), passage(P, 0, 1)|Q], F1, Fs), N1 is N0 + 1,
    noms_graphe(Ns, E, N1, N, F1, R).
qualifies(A, [polarite(A, pos), modalite(A, affirme), portee(A, represente), enonciateur(A, auteur)]).

statut(Conditions, Entites, St) :- statut(dis_k_un_individu, Conditions, Entites, St).
statut(K, Conditions, Entites, St) :-
    construire_k(K), graphe_noms(Entites, G), satisfaction:oublier_tables,
    satisfaction:satisfaire(K, G, requete(q, et(Conditions)), [langue_requete(en)], resultat(St, _, _)).

% satisfiable(Arbre, Graphe, Statut) : le statut de la requête compilée sur le graphe
satisfiable(god_the_father, [['God', 'Father']], etablie).
satisfiable(chaine, [['God', 'Father', 'Son']], etablie).
satisfiable(hors_classe, [['God', 'Father'], ['Mary']], etablie).
% négatifs : « God » et « Father » documentés distincts (meme tient) ; une seule personne qui porterait aussi « Mary » (distincts reste)
non_satisfiable(dis_k_deux_individus, god_the_father, [['God'], ['Father']]).
non_satisfiable(dis_k_un_individu, hors_classe, [['God', 'Father', 'Mary']]).
non_satisfiable(dis_k_un_individu, sans_meme, [['Peter', 'Paul']]).
% v0.2 : « Son » n'est pas établi identique à « God » : la distinction reste (v0.1 : satisfiable)
non_satisfiable(dis_k_un_individu, deux_appositions, [['God', 'Father', 'Son']]).

:- begin_tests(dis_satisfaction, [setup(morphologie_en_place), cleanup(morphologie_retiree)]).

% garde du montage : la forme d'avant la règle n'est pas satisfiable sur ces K et graphe ; la même sans le `distincts` l'est
test(montage_avant_insatisfiable_apres_satisfiable) :-
    Sans = [nom(v(x), ['GOD']), nom(v(y), ['FATHER']), meme(v(x), v(y))],
    statut(Sans, [['God', 'Father']], S1), assertion(S1 == etablie),
    append(Sans, [distincts(v(x), v(y))], Avec),
    statut(Avec, [['God', 'Father']], S2), assertion(S2 \== etablie).
test(requete_compilee_satisfiable, [forall(satisfiable(Cas, Es, Att))]) :-
    arbre(Cas, Ws), conditions(Ws, Cs), statut(Cs, Es, St),
    (   St == Att -> true ; format(user_error, "~n  ~w sur ~q : attendu ~w, obtenu ~w~n    ~q~n", [Cas, Es, Att, St, Cs]), fail ).
test(requete_compilee_non_satisfiable, [forall(non_satisfiable(K, Cas, Es))]) :-
    arbre(Cas, Ws), conditions(Ws, Cs), statut(K, Cs, Es, St), assertion(St \== etablie).

:- end_tests(dis_satisfaction).

% ================================================================================================================================
% Propriété tirée au hasard : des entités (nommées ou non), des coréférences, une alternative ; la fermeture est calculée ici
% ================================================================================================================================

graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE', T), atom_number(T, G0), integer(G0) -> G = G0
    ;   get_time(Now), G is truncate(Now * 1000) mod 1000000000 ).
graines(Gs) :- graine_variable(G), Gs = [20270102, G].

cas_hasard(Ents, Corefs, Portee, Attendu_M, Attendu_D) :-
    random_between(2, 7, N), numlist(1, N, Is),
    maplist([I, ent(I, Nom)]>>random_member(Nom, ['God', 'Father', 'Son', 'Mary', 'John', 'Paul', sans, sans]), Is, Ents),
    findall(I-J, ( member(I, Is), member(J, Is), I < J ), Paires),
    random_between(0, 4, K), random_permutation(Paires, Pm), length(Pm, Lp), K1 is min(K, Lp),
    length(Pris, K1), append(Pris, _, Pm),
    maplist([A-B, C]>>( random_between(0, 1, 0) -> C = A-B ; C = B-A ), Pris, Corefs),
    (   random_between(0, 2, 0)
    ->  include([_]>>(random_between(0, 2, V), V > 0), Is, Dedans0), ( Dedans0 == [] -> Dedans = Is ; Dedans = Dedans0 ),
        findall(D, ( member(I, Dedans), D is 10 * I ), Ds), Portee = debuts(Ds)
    ;   Dedans = Is, Portee = all ),
    findall(I-J, ( member(I0-J0, Pris), memberchk(I0, Dedans), memberchk(J0, Dedans), I = I0, J = J0 ), M0), msort(M0, Attendu_M),
    findall(I-J, ( member(I, Dedans), member(J, Dedans), I < J, memberchk(ent(I, A), Ents), memberchk(ent(J, B), Ents),
                   A \== sans, B \== sans, A \== B ), D0), msort(D0, Attendu_D).          % v0.2 : sans forme, rien n'est levé
% J est atteint depuis Vus par la fermeture des coréférences
relies(M, Vus, J) :-
    (   memberchk(J, Vus) -> true
    ;   findall(Y, ( member(X, Vus), ( member(X-Y, M) ; member(Y-X, M) ), \+ memberchk(Y, Vus) ), Ys0), sort(Ys0, Ys), Ys \== [],
        append(Vus, Ys, Vus1), relies(M, Vus1, J) ).

:- begin_tests(dis_generateur, [setup(morphologie_en_place), cleanup(morphologie_retiree)]).

% non-vacuité : des classes de `meme` entre noms différents (que la v0.1 aurait levées), et des distinctions
test(le_generateur_n_est_pas_vide) :-
    set_random(seed(20270102)),
    findall(L-D, ( between(1, 500, _), cas_hasard(Es, _, _, M, D),
                   findall(x, ( member(ent(I, A), Es), member(ent(J, B), Es), I < J, A \== sans, B \== sans, A \== B,
                                relies(M, [I], J) ), Xs), length(Xs, L) ), Ls),
    include([L-_]>>(L > 0), Ls, Leves), include([_-D]>>(D \== []), Ls, Gardes),
    length(Leves, K1), length(Gardes, K2), assertion(K1 > 50), assertion(K2 > 150).

test(distincts_et_meme_exacts, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (dis) : ~w~n", [G]), set_random(seed(G)),
    forall(between(1, 500, K),
           ( cas_hasard(Es, Co, Po, Ms, Ds), conditions_faits(Es, Co, Po, Cs), memes_de(Cs, M), distincts_de(Cs, D),
             (   M == Ms, D == Ds -> true
             ;   format(user_error, "~n  graine ~w cas ~w : ~q ~q ~q :~n    attendu meme ~q distincts ~q~n    obtenu  meme ~q distincts ~q~n",
                        [G, K, Es, Co, Po, Ms, Ds, M, D]), fail ) )).

:- end_tests(dis_generateur).

% ---- v0.2 : phrases tirées au hasard ; la forme de chaque lien est tirée, l'attendu vient de la construction ------------------------

forme_lien(a_det, oui).        forme_lien(a_nu, oui).          forme_lien(b_det, oui).
forme_lien(virgule_nue, non).  forme_lien(virgule_indef, non). forme_lien(indef_nu, non).

jetons_du_lien(a_det, N, P, I, [w(the, 'DET', J, det), w(N, 'PROPN', P, appos)], J) :- J is I + 1.
jetons_du_lien(a_nu, N, P, I, [w(N, 'PROPN', P, appos)], I).
jetons_du_lien(b_det, N, P, I, [w(',', 'PUNCT', J, punct), w(the, 'DET', J, det), w(N, 'PROPN', P, appos)], J) :- J is I + 2.
jetons_du_lien(virgule_nue, N, P, I, [w(',', 'PUNCT', J, punct), w(N, 'PROPN', P, appos)], J) :- J is I + 1.
jetons_du_lien(virgule_indef, N, P, I, [w(',', 'PUNCT', J, punct), w(a, 'DET', J, det), w(N, 'PROPN', P, appos)], J) :- J is I + 2.
jetons_du_lien(indef_nu, N, P, I, [w(a, 'DET', J, det), w(N, 'PROPN', P, appos)], J) :- J is I + 1.

% un groupe : un nom, puis des noms rattachés chacun au précédent ; I : position libre ; un second groupe suit « and »
satellites(0, Noms, _, I, [], I, Noms, [], []) :- !.
satellites(K, [N|Noms], Prec, I0, Js, I, Reste, [Prec-Pos|Liens], [Forme-(Prec-Pos)|Formes]) :-
    findall(F, forme_lien(F, _), Fs), random_member(Forme, Fs),
    jetons_du_lien(Forme, N, Prec, I0, Js0, Pos), length(Js0, Lg), I1 is I0 + Lg, K1 is K - 1,
    append(Js0, Js1, Js), satellites(K1, Reste0, Pos, I1, Js1, I, Reste1, Liens, Formes), Reste0 = Noms, Reste = Reste1.

phrase_tiree(Ws, Liens, Etablies, Noms_attendus) :-
    random_permutation(['Pepin', 'Short', 'Hecate', 'Wanderer', 'Nero', 'Castor', 'Pollux', 'Simon'], [N1, N2|Autres]),
    random_between(1, 2, K1), satellites(K1, [N2|Autres], 1, 2, Js1, I1, Reste, Liens1, Formes1),
    (   random_between(0, 1, 0), Reste = [N3|Reste1]
    ->  C = I1, H is I1 + 1, I2 is H + 1, random_between(0, 2, K2),
        satellites(K2, Reste1, H, I2, Js2, _, _, Liens2, Formes2),
        append([[w(N1, 'PROPN', 0, root)|Js1], [w(and, 'CCONJ', H, cc), w(N3, 'PROPN', 1, conj)], Js2], Ws), C = _
    ;   Ws = [w(N1, 'PROPN', 0, root)|Js1], Liens2 = [], Formes2 = [] ),
    append(Liens1, Liens2, Liens), append(Formes1, Formes2, Formes),
    findall(L, ( member(F-L, Formes), forme_lien(F, oui) ), Etablies),
    findall(P-K, ( nth1(P, Ws, w(W, 'PROPN', _, _)), upcase_atom(W, K) ), Noms_attendus).

% attendu d'après la construction : meme = les liens ; distincts = tout couple de noms hors de la fermeture des seuls liens établis
attendu_tire(Noms, Etablies, Distincts) :-
    findall(I-J, ( member(I-_, Noms), member(J-_, Noms), I < J, \+ relies(Etablies, [I], J) ), D0), msort(D0, Distincts).

controle_tire(G, K) :-
    phrase_tiree(Ws, Liens, Etablies, Noms), attendu_tire(Noms, Etablies, Ds), msort(Liens, Ms),
    conditions(Ws, Cs), memes_de(Cs, M), distincts_de(Cs, D),
    (   M == Ms, D == Ds -> true
    ;   mots_lus(Ws, T, _),
        format(user_error, "~n  graine ~w cas ~w « ~w » établies ~q :~n    attendu meme ~q distincts ~q~n    obtenu  meme ~q distincts ~q~n",
               [G, K, T, Etablies, Ms, Ds, M, D]), fail ).

:- begin_tests(dis_generateur_formes, [setup(morphologie_en_place), cleanup(morphologie_retiree)]).

test(non_vacuite) :-
    set_random(seed(20270102)),
    findall(E-L, ( between(1, 200, _), phrase_tiree(_, Ls, Es, _), length(Es, E), length(Ls, L) ), Xs),
    include([E-_]>>(E > 0), Xs, AvecEtablies), include([E-L]>>(L > E), Xs, AvecNon),
    length(AvecEtablies, K1), length(AvecNon, K2), assertion(K1 > 60), assertion(K2 > 60).
test(meme_et_distincts_selon_les_formes, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (dis, formes) : ~w~n", [G]), set_random(seed(G)),
    forall(between(1, 200, K), controle_tire(G, K)).

:- end_tests(dis_generateur_formes).

% ---- v0.2 : raison et statut, par compiler/3 sur une ligne synthétique ---------------------------------------------------------

type_synthetique_en_place :-
    morphologie_en_place,
    dynamic(ressources:wolf/2), dynamic(iconclass:n/1), dynamic(iconclass:enfant/3), dynamic(iconclass:libelle/3),
    dynamic(iconclass:mot_cle/3),
    wrap_predicate(definitions:type_libelle(N, T), dis_type, Reel, ( nonvar(N), N == '97Q9' -> T = scene ; Reel )),
    abolish_all_tables.
type_synthetique_retire :-
    ignore(unwrap_predicate(definitions:type_libelle/2, dis_type)),
    forall(retract(dis_partie_synthetique(R)), erase(R)),
    morphologie_retiree, abolish_all_tables.

compiler_arbre(Ws, St, Rs, F) :-
    mots_lus(Ws, Texte, Ms),
    setup_call_cleanup(
        ( assertz(libelles_lus:partie('97Q9', en, 1, propre, Texte, [], [phrase(Ms)]), R), assertz(dis_partie_synthetique(R)),
          abolish_all_tables ),
        once(requetes_iconclass:compiler('97Q9', en, compilation('97Q9', en, _, requete(_, F), _, St, Rs, _))),
        ( erase(R), retractall(dis_partie_synthetique(R)), abolish_all_tables )).

raison_identite(Rs) :- member(R, Rs), nonvar(R), R = identite_non_etablie(_, _), !.

% une ligne sans autre cause : son statut reste compilee quand toute identité est établie
etablie_sans_autre_cause(C) :- memberchk(C, [god_the_father, john_the_baptist, chaine, pepin, judas, chaine_etablie, hecate,
                                             apollon_modifie, neron_guillemets]).
non_etablie(C) :- memberchk(C, [deux_appositions, enumeration, indefini_virgule, indefini_nu, titre_guillemets, complement_d_un_nom,
                                complement_d_un_verbe, entre_n1_et_virgule, non_contigu, tiret, fermeture_mixte]).

:- begin_tests(dis_statut, [setup(type_synthetique_en_place), cleanup(type_synthetique_retire)]).

% montage : la ligne d'un seul nom est compilee, sans raison
test(montage_un_nom_seul_est_compilee) :-
    compiler_arbre([w('Pepin', 'PROPN', 0, root)], St, Rs, _), assertion(St == compilee), assertion(\+ raison_identite(Rs)).
test(identite_etablie_ni_raison_ni_baisse, [forall(( arbre(C, Ws), etablie_sans_autre_cause(C) ))]) :-
    compiler_arbre(Ws, St, Rs, F),
    (   St == compilee, \+ raison_identite(Rs), \+ une_alternative_contradictoire(F) -> true
    ;   format(user_error, "~n  ~w : ~w ~q~n    ~q~n", [C, St, Rs, F]), fail ).
test(identite_non_etablie_raison_et_jamais_compilee, [forall(( arbre(C, Ws), non_etablie(C) ))]) :-
    compiler_arbre(Ws, St, Rs, F),
    (   St \== compilee, raison_identite(Rs) -> true
    ;   format(user_error, "~n  ~w : ~w ~q~n    ~q~n", [C, St, Rs, F]), fail ).
% D-1 bis sur ces lignes : la contradiction meme/distincts ne reste qu'avec la raison
test(contradiction_seulement_avec_la_raison, [forall(( arbre(C, Ws), \+ memberchk(C, [sans_meme, sans_meme_trois]) ))]) :-
    compiler_arbre(Ws, _, Rs, F),
    ( une_alternative_contradictoire(F) -> assertion(raison_identite(Rs)) ; true ),
    ( raison_identite(Rs) -> assertion(non_etablie(C)) ; true ).
% D-2 bis : une ligne partielle pour une autre cause le reste ; elle ne monte pas quand son identité est établie
test(aucun_statut_ne_monte) :-
    compiler_arbre([w('Pepin', 'PROPN', 4, nsubj), w(the, 'DET', 3, det), w('Short', 'PROPN', 1, appos), w(preaches, 'VERB', 0, root)],
                   St1, Rs1, _),
    assertion(St1 == compilee), assertion(\+ raison_identite(Rs1)),
    compiler_arbre([w('Simon', 'PROPN', 6, nsubj), w(the, 'DET', 3, det), w('Zealot', 'PROPN', 1, appos), w(and, 'CCONJ', 5, cc),
                    w('Paul', 'PROPN', 1, conj), w(preach, 'VERB', 0, root)], St2, Rs2, _),
    assertion(St2 \== compilee), assertion(\+ raison_identite(Rs2)).

:- end_tests(dis_statut).

% ================================================================================================================================
% Contradiction dans une suffisante : meme et distincts d'un même couple, à la fermeture près, dans une même alternative
% ================================================================================================================================

% alternatives(F, Alts) : la forme normale disjonctive des seuls atomes meme et distincts (petite, même sur les unions)
alternatives(et(Fs), Alts) :- !, foldl(alternatives_et, Fs, [[]], Alts).
alternatives(ou(Fs), Alts) :- !, findall(A, ( member(F, Fs), alternatives(F, As), member(A, As) ), Alts0), sort(Alts0, Alts).
alternatives(meme(v(X), v(Y)), [[m(X, Y)]]) :- !.
alternatives(distincts(v(X), v(Y)), [[d(X, Y)]]) :- !.
alternatives(_, [[]]).
alternatives_et(F, Acc, Alts) :-
    alternatives(F, As), findall(C, ( member(A, Acc), member(B, As), ord_union_(A, B, C) ), Cs), sort(Cs, Alts).
ord_union_(A, B, C) :- append(A, B, AB), sort(AB, C).

contradictoire(Alt) :-
    member(d(X, Y), Alt), findall(A-B, member(m(A, B), Alt), Ms), relies(Ms, [X], Y), !.
% une alternative contradictoire (règle DIS) ; toutes contradictoires (D-1 : la suffisante EXIGE le couple)
une_alternative_contradictoire(F) :- alternatives(F, As), member(A, As), contradictoire(A), !.
exige_la_contradiction(F) :- alternatives(F, As), forall(member(A, As), contradictoire(A)).

:- begin_tests(dis_controle).

test(positif) :- exige_la_contradiction(et([meme(v(a), v(b)), distincts(v(a), v(b))])).
test(par_la_fermeture) :- exige_la_contradiction(et([meme(v(b), v(a)), et([meme(v(b), v(c)), distincts(v(c), v(a))])])).
test(negatif, [fail]) :- une_alternative_contradictoire(et([meme(v(a), v(b)), distincts(v(a), v(c))])).
test(alternatives_separees, [fail]) :- une_alternative_contradictoire(ou([meme(v(a), v(b)), distincts(v(a), v(b))])).
test(une_seule_branche) :-
    F = ou([nom(v(a), ['X']), et([meme(v(a), v(b)), distincts(v(a), v(b))])]),
    une_alternative_contradictoire(F), \+ exige_la_contradiction(F).

:- end_tests(dis_controle).

% ================================================================================================================================
% Sur la base : des libellés réels
% ================================================================================================================================

compiler_reel(N, F, St, Rs) :- compiler_reel(N, en, F, St, Rs).
compiler_reel(N, L, F, St, Rs) :-
    charger_la_base,
    requetes_iconclass:compiler(N, L, compilation(N, L, _, requete(_, F), _, St, Rs, _)), !.
% lignes que la v0.2 tient pour non établies : 71X2 en et 11D3371 fr (compilee fausses de D-3), 94L3291 (limite acceptée : N1 est le
% complément d'un nom)
reelle_non_etablie('71X2', en).
reelle_non_etablie('11D3371', fr).
reelle_non_etablie('94L3291', fr).
reelle_non_etablie('94L3291', en).

lecture_stanza :- libelles_lus:analyseur_des_libelles(A), functor(A, stanza, _), !.

:- begin_tests(dis_reel, [condition(base_donnee), setup(charger_la_base)]).

% 11C1 en, « symbols of God the Father » (constat) : plus de distinction entre les noms de l'apposition
test(identite_non_etablie_sur_la_base, [forall(reelle_non_etablie(N, L))]) :-
    compiler_reel(N, L, F, St, Rs),
    (   St \== compilee, raison_identite(Rs) -> true
    ;   format(user_error, "~n  ~w ~w : ~w ~q~n    ~q~n", [N, L, St, Rs, F]), fail ).
test(symbols_of_god_the_father) :-
    compiler_reel('11C1', F, St, Rs), assertion(\+ raison_identite(Rs)),
    (   une_alternative_contradictoire(F)
    ->  format(user_error, "~n  11C1 en contradictoire : ~w ~q~n", [St, F]), fail ; true ),
    ( lecture_stanza -> term_to_atom(F, T), assertion(sub_atom(T, _, _, _, 'meme(')) ; true ).
test(suffisante_73B831_sans_contradiction) :-
    compiler_reel('73B831', F, _, Rs), assertion(\+ raison_identite(Rs)),
    (   une_alternative_contradictoire(F) -> format(user_error, "~n  73B831 en contradictoire : ~q~n", [F]), fail ; true ).

:- end_tests(dis_reel).

% la coordination des classes est une option du processus : activée dans ce seul groupe, placé après les autres groupes sur la base,
% et le drapeau est retiré ensuite
option_activee :- charger_la_base, coordination_classes:activer_coordination_classes.
option_retiree :- set_prolog_flag(oedipamaas_coordination_classes, false).

:- begin_tests(dis_reel_option, [condition(base_donnee), setup(option_activee), cleanup(option_retiree)]).

% « Mary and the Christ-child with John the Baptist » : la coordination exige les termes, la conjonction reste satisfiable
test(conjonction_73B831) :-
    compiler_reel('73B831', F, St, Rs), assertion(\+ raison_identite(Rs)),
    (   une_alternative_contradictoire(F)
    ->  format(user_error, "~n  73B831 en (option) contradictoire : ~w ~q ~q~n", [St, Rs, F]), fail ; true ),
    (   lecture_stanza
    ->  term_to_atom(F, T), assertion(sub_atom(T, _, _, _, 'meme(')), assertion(sub_atom(T, _, _, _, 'distincts('))
    ;   true ).

:- end_tests(dis_reel_option).

% ================================================================================================================================
% L'index entier : D-1, et D-2 quand l'index sans la règle est donné
% ================================================================================================================================

lire_index(V, Pred) :-
    (   getenv(V, P), exists_file(P) -> true
    ;   format(user_error, "test_distinction_noms : DONNEE MANQUANTE : ~w ; ce test ECHOUE~n", [V]), fail ),
    setup_call_cleanup(open(P, read, S, [encoding(utf8)]),
        ( repeat, read_term(S, T, []),
          ( T == end_of_file -> !
          ; T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa), C =.. [Pred, N, L, l(Ty, Su, Ne, St, Rs, Fa)], assertz(C), fail
          ; fail ) ),
        close(S)).
charger_apres :- ( dis_apres(_, _, _) -> true ; lire_index('OEDIPAMAAS_INDEX_DIS', dis_apres) ), dis_apres(_, _, _), !.
charger_avant :- ( dis_avant(_, _, _) -> true ; lire_index('OEDIPAMAAS_INDEX_DIS_AVANT', dis_avant) ), dis_avant(_, _, _), !.

% retirer(F0, F) : F0 sans les distincts entre membres d'une même classe des meme de la même conjonction ; formes normalisées
plat(et(Fs), L) :- !, maplist(plat, Fs, Ls), append(Ls, L).
plat(F, [F]).
normalise(F0, F) :-
    (   F0 = et(_) -> plat(F0, L0), maplist(normalise, L0, L1), msort(L1, L), ( L = [F] -> true ; F = et(L) )
    ;   F0 = ou(Fs) -> maplist(normalise, Fs, L1), sort(L1, L), ( L = [F] -> true ; F = ou(L) )
    ;   F = F0 ).
retirer(F0, F) :-
    (   F0 = et(_)
    ->  plat(F0, L0), findall(X-Y, member(meme(v(X), v(Y)), L0), Ms),
        exclude(distinction_levee(Ms), L0, L1), maplist(retirer, L1, L2), F = et(L2)
    ;   F0 = ou(Fs) -> maplist(retirer, Fs, L), F = ou(L)
    ;   F = F0 ).

distinction_levee(Ms, distincts(v(X), v(Y))) :- relies(Ms, [X], Y).

ecart(cles, N-L) :- dis_avant(N, L, _), \+ dis_apres(N, L, _).
ecart(cles, N-L) :- dis_apres(N, L, _), \+ dis_avant(N, L, _).
% D-2 bis : Ty, la nécessaire et la famille sont inchangées ; la raison ne fait que s'ajouter ; le statut ne fait que baisser, et
% seulement avec elle ; la suffisante ne perd que des distincts pris dans une classe de meme (jamais un ajout)
ecart(Quoi, N-L) :-
    dis_avant(N, L, A), dis_apres(N, L, B), A \=@= B,
    A = l(Ty, Su, Ne, St, Rs, Fa), B = l(Ty1, Su1, Ne1, St1, Rs1, Fa1),
    (   \+ ( Ty1 == Ty, Ne1 =@= Ne, Fa1 == Fa ) -> Quoi = autre_champ
    ;   exclude([R]>>( nonvar(R), R = identite_non_etablie(_, _) ), Rs1, R1), \+ msort_variant(Rs, R1) -> Quoi = raisons(Rs, Rs1)
    ;   St1 \== St, \+ ( St == compilee, St1 == partielle, raison_identite(Rs1) ) -> Quoi = statut(St, St1)
    ;   \+ suffisante_admise(Su, Su1) -> Quoi = suffisante ).
msort_variant(A, B) :- msort(A, A1), msort(B, B1), A1 =@= B1.
suffisante_admise(Su, Su1) :- Su =@= Su1, !.
suffisante_admise(requete(I, F), requete(I, F1)) :-
    retirer(F, R), normalise(R, Rn), retirer(F1, R1), normalise(R1, R1n), Rn == R1n,
    findall(D, ( sub_term(D, F), nonvar(D), D = distincts(_, _) ), D0), msort(D0, Ds0),
    findall(D, ( sub_term(D, F1), nonvar(D), D = distincts(_, _) ), D1), msort(D1, Ds1),
    sous_multiensemble(Ds1, Ds0).
sous_multiensemble([], _).
sous_multiensemble([X|Xs], L) :- selectchk(X, L, L1), sous_multiensemble(Xs, L1).

:- begin_tests(dis_index, [condition(index_donne)]).

% D-1 bis : ce qui exige encore la contradiction porte la raison et n'est pas compilee
test(d1_exiger_meme_et_distincts_seulement_avec_la_raison_et_jamais_compilee) :-
    charger_apres,
    findall(N-L-St, ( dis_apres(N, L, l(_, requete(_, F), _, St, Rs, _)), une_alternative_contradictoire(F),
                      exige_la_contradiction(F), ( St == compilee -> true ; \+ raison_identite(Rs) ) ), Ks),
    length(Ks, K), format(user_error, "test_distinction_noms index : ~d suffisantes exigent la contradiction sans raison ou compilee~n", [K]),
    (   K =:= 0 -> true ; findall(E, limit(15, member(E, Ks)), Ex), format(user_error, "  exemples : ~q~n", [Ex]), fail ).
% la règle vaut pour chaque alternative, y compris une branche morte d'une union
test(dis_aucune_alternative_contradictoire_sans_la_raison) :-
    charger_apres,
    findall(N-L-St, ( dis_apres(N, L, l(_, requete(_, F), _, St, Rs, _)), une_alternative_contradictoire(F),
                      \+ raison_identite(Rs) ), Ks),
    length(Ks, K), format(user_error, "test_distinction_noms index : ~d suffisantes contradictoires sans la raison~n", [K]),
    (   K =:= 0 -> true ; findall(E, limit(15, member(E, Ks)), Ex), format(user_error, "  exemples : ~q~n", [Ex]), fail ).

:- end_tests(dis_index).

:- begin_tests(dis_index_diff, [condition(index_avant_donne)]).

test(d2_seuls_retraits_raison_et_baisses) :-
    charger_avant, charger_apres,
    findall(Q-K, ecart(Q, K), Es), length(Es, NE),
    aggregate_all(count, ( dis_avant(N, L, A), dis_apres(N, L, B), A \=@= B ), NC),
    format(user_error, "test_distinction_noms index : ~d lignes changees~n", [NC]),
    (   NE =:= 0 -> true ; findall(E, limit(15, member(E, Es)), Ex), format(user_error, "  ~d ecarts interdits : ~q~n", [NE, Ex]), fail ).

:- end_tests(dis_index_diff).
