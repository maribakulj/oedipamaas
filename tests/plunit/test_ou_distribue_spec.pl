/*  TESTS DE SPÉCIFICATION de la PR-2a : distribution des alternatives des classes Iconclass.

    SPÉCIFICATION : /home/user/donnees/etudes/ou_et_2312/pr2/SPEC_OU_DISTRIBUE.md, version 0.2 (23/12), sha256 f615d8d1641faf18ca8a04c849d1190818e520547561f6d3ac0d8ece943738b9
    (§ 2 portée, § 3 règle, § 3 bis adjudications, § 4 invariants, § 6 cas). Les attendus viennent de ce texte et de rien d'autre. Le code de la branche d'implémentation n'a pas
    été lu. Le code de main (6c866186) n'a servi qu'à lire des interfaces (compiler/3, la forme des requêtes et des lectures, les données que la garde C1 de fidelite.pl consulte,
    pour que les libellés écrits ici soient « compilee » avant quand c'est possible) et, pour les seuls attendus « inchangé » (§ 2, § 4, § 6) et « avant » (§ 3 bis, § 4 : raisons
    gardées, aucune ligne vers compilee), à relever la sortie AVANT la correction : ces attendus sont définis par la sortie d'avant.

    SANS BASE ET SANS DONNÉES. Des libellés et leurs analyses (format UD de libelles_lus:partie/7) sont écrits ici ; WordNet est un petit lexique fictif, Iconclass est vide.
    Chaque libellé a un jumeau dans l'autre langue (définitions:type_libelle/2 lit l'anglais d'abord ; la garde C1 lit le nombre de segments de l'autre langue). Le même
    contrôle sur la vraie base est dans test_ou_distribue_spec_base.pl.

    CHOIX DE LECTURE (la spécification ne précise pas) :
      L1  l'entrée publique d'une ligne est requetes_iconclass:compiler/3 ;
      L2  « la même relation » : le nom de la relation de la branche 1 (pour amod : la préposition du second conjoint, « en buste ») ;
      L3  abstention « aucune recopie » : aucune relation ne lie la tête à un autre conjoint. Un type de tête que la lecture d'avant copiait DÉJÀ sans relation (ellipse, en
          anglais) n'est ni exigé ni interdit (le retirer rendrait la branche plus générale, § 4) ;
      L4  une branche distribuée est connexe (§ 3 « ne jamais recopier un type ni une propriété seule ») ;
      L5  « la ligne prend la raison X et devient partielle » : la raison est exigée même si la ligne était déjà partielle pour une autre cause ;
      L6  la forme de alternative_lemme_douteux(Forme) : un atome ou une chaîne, le mot écrit ;
      L8  « nécessaire identique » (§ 2) : Q_n d'une ligne dont Q_s change et garde au moins une branche reste celle d'avant ; sans branche restante, Q_n n'est pas jugée ;
      L9  C2 rattaché à H SANS aucun marqueur (« painting of body or face », « face » conj de « painting ») : aucune recopie de relation exigée, la raison n'est ni exigée ni
          interdite (le § 3 bis ne dit « sinon abstention » que pour le marqueur) ;
      L10 À DÉCIDER : un pluriel invariable (« bras », « croix » : lemme égal à la forme) n'est PAS douteux (§ 3 : « lemme différent de la forme »). La lettre de E2 (§ 3 bis :
          « le lemme n'est pas la forme moins s ou x ») le dirait douteux ;
      L11 un pluriel irrégulier (« chevaux » → « cheval », « yeux » → « œil ») est douteux (lettre de E2) ;
      L12 « la branche douteuse est retirée » : aucun atome type(_, lemme douteux) ne reste dans Q_s ;
      L13 « un âne et des serviteurs » seul n'a pas de tête H : on exige l'absence de recopie, pas la raison. Le cas « des » avec une tête H (« peinture d'un âne et des
          serviteurs », « peinture des corps ou des visages ») exige l'abstention complète. « de » face à « d' » n'est pas testé.

    GRAINES : fixée 20261223 ; variable par OEDIPAMAAS_GRAINE (sinon tirée de l'horloge et écrite sur la sortie d'erreur). Chaque forme de cas est tirée quel que soit la graine : la
    graine ne choisit que les mots.  */
:- encoding(utf8).

% le lexique fictif et l'Iconclass vide sont déclarés AVANT le chargement des modules (la morphologie indexe au chargement)
:- discontiguous texte_cas/3.
:- dynamic iconclass:enfant/3, iconclass:n/1, iconclass:libelle/3, iconclass:famille_cle/2, iconclass:suffixe_cle/3, iconclass:mot_cle/3,
           wordnet:s/6, wordnet:exc/3, wordnet:lexfile/2, wordnet:hyp/2, wordnet:ins/2, libelles_lus:partie/7, ressources:wolf/2, sujets:ferme/2.

:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/morphologie', []).
:- use_module('../../oedipamaas/socle/interpretation', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(gensym)).
:- use_module(library(yall)).
:- use_module(library(aggregate)).

% ================================================================================================================================
% Le lexique
% ================================================================================================================================

lexique_en([painting, drawing, body, face, angel, sceptre, globe, office, vigil, statue, saint, god, banquet, feast, accident, snow, ice, mask, cup, vase, lamp,
            hand, foot, arm, head, emblem]).
installer_lexique :-
    lexique_en(Ws),
    forall(nth1(I, Ws, W), ( S is 900000000 + I, ( wordnet:s(S, _, _, _, _, _) -> true ; assertz(wordnet:s(S, 1, W, n, 1, 0)) ) )),
    morphologie:indexer.

% ================================================================================================================================
% Les libellés synthétiques : une liste de m(Forme, Lemme, Upos, Traits, Gouverneur, Relation)
% ================================================================================================================================

traits(sg, ['Number'='Sing']).
traits(pl, ['Number'='Plur']).
traits(x, []).
traits(neg, ['Polarity'='Neg']).

marqueur(du, H, m(du, de, 'DET', x, H, det)) :- !.
marqueur(Q, H, m(Q, L, 'ADP', x, H, case)) :- ( Q == 'd''' -> L = de ; L = Q ).

% « a, b ou c » : des noms coordonnés, rattachés au premier
coordonnes(L, [X|Xs], Ms) :- mot_de(X, 0, root, M), cc_mot(L, ou, Cc), coordonnes_(Xs, Cc, [M], Ms).
mot_de(pl(F, Le), H, R, m(F, Le, 'NOUN', pl, H, R)).
mot_de(sg(F, Le), H, R, m(F, Le, 'NOUN', sg, H, R)).
coordonnes_([X], Cc, Ms0, Ms) :- !,
    length(Ms0, N0), Id is N0 + 2, mot_de(X, 1, conj, M), append(Ms0, [m(Cc, Cc, 'CCONJ', x, Id, cc), M], Ms).
coordonnes_([X|Xs], Cc, Ms0, Ms) :-
    length(Ms0, N0), Id is N0 + 2, mot_de(X, 1, conj, M), append(Ms0, [m(',', ',', 'PUNCT', x, Id, punct), M], Ms1),
    coordonnes_(Xs, Cc, Ms1, Ms).

% texte et lecture : les formes séparées par une espace, sauf avant une virgule
lecture(Ms, Texte, phrase(Mots)) :- lecture_(Ms, 1, 0, Mots, Codes), string_codes(S, Codes), atom_string(Texte, S).
lecture_([], _, _, [], []).
lecture_([m(F, Le, P, T, H, R)|Ms], I, B0, [mot(I, F, Le, P, Fs, H, R, B, E)|Mots], Codes) :-
    traits(T, Fs),
    ( ( I =:= 1 ; F == ',' ) -> Sp = [], B = B0 ; Sp = [0' ], B is B0 + 1 ),
    atom_length(F, Lg), E is B + Lg, atom_codes(F, Cs), append(Sp, Reste, Codes), append(Cs, Suite, Reste),
    I1 is I + 1, lecture_(Ms, I1, E, Mots, Suite).

autre_langue(en, fr).
autre_langue(fr, en).

% le nombre de segments : les séparateurs plus un
separateur(F) :- downcase_atom(F, W), memberchk(W, [',', ';', and, or, et, ou, '&']).
nombre_de_segments(Ms, K) :- aggregate_all(count, ( member(m(F, _, _, _, _, _), Ms), separateur(F) ), K0), K is K0 + 1.

% le jumeau par défaut : K noms inventés, coordonnés par des virgules
jumeau_factice(K, Ms) :-
    numlist(1, K, Is), maplist([I, W]>>atom_concat(zorb, I, W), Is, [P|Ws]),
    foldl([W, Acc0, Acc]>>( length(Acc0, N0), Id is N0 + 2, append(Acc0, [m(',', ',', 'PUNCT', x, Id, punct), m(W, W, 'NOUN', sg, 1, conj)], Acc) ),
          Ws, [m(P, P, 'NOUN', sg, 0, root)], Ms).

% compiler_cas(+Langue, +Mots, +Jumeau, -Compilation) : Jumeau = factice ou la liste des mots de l'autre langue
compiler_cas(L, Ms, Jumeau, C) :-
    installer_lexique,
    gensym('T_ou_', N),
    lecture(Ms, Texte, Ph),
    autre_langue(L, L2),
    ( Jumeau == factice -> nombre_de_segments(Ms, K), jumeau_factice(K, Ms2) ; Ms2 = Jumeau ),
    lecture(Ms2, Texte2, Ph2),
    setup_call_cleanup(
        ( assertz(libelles_lus:partie(N, L, 1, propre, Texte, [], [Ph])),
          assertz(libelles_lus:partie(N, L2, 1, propre, Texte2, [], [Ph2])) ),
        ( abolish_all_tables, once(requetes_iconclass:compiler(N, L, C0)) ),
        retractall(libelles_lus:partie(N, _, _, _, _, _, _))),
    C0 = compilation(_, _, T, S, Ne, St, Rs, _),
    C = c(T, S, Ne, St, Rs).

% un cas nommé : cas(Nom, Langue, Mots)
cas(Nom, C) :- texte_cas(Nom, L, Ms), !, ( jumeau_cas(Nom, J) -> true ; J = factice ), compiler_cas(L, Ms, J, C).

% § 6 et § 3 : « peinture du corps ou du visage »
texte_cas(corps_visage_fr, fr, [m(peinture, peinture, 'NOUN', sg, 0, root), m(du, de, 'DET', x, 3, det), m(corps, corps, 'NOUN', sg, 1, nmod),
    m(ou, ou, 'CCONJ', x, 6, cc), m(du, de, 'DET', x, 6, det), m(visage, visage, 'NOUN', sg, 3, conj)]).
% le même texte avec l'analyse de la base pour 31A515 fr : « visage » est conj de « peinture » (la tête), non de « corps » (L9)
texte_cas(corps_visage_reel_fr, fr, [m(peinture, peinture, 'NOUN', sg, 0, root), m(du, du, 'DET', x, 3, det), m(corps, corps, 'NOUN', sg, 1, nmod),
    m(ou, ou, 'CCONJ', x, 6, cc), m(du, du, 'DET', x, 6, det), m(visage, visage, 'NOUN', sg, 1, conj)]).
texte_cas(body_face_en, en, [m(painting, painting, 'NOUN', sg, 0, root), m(of, of, 'ADP', x, 3, case), m(body, body, 'NOUN', sg, 1, nmod),
    m(or, or, 'CCONJ', x, 5, cc), m(face, face, 'NOUN', sg, 3, conj)]).
texte_cas(sceptre_globe_en, en, [m(angel, angel, 'NOUN', sg, 0, root), m(with, with, 'ADP', x, 3, case), m(sceptre, sceptre, 'NOUN', sg, 1, nmod),
    m(and, and, 'CCONJ', x, 7, cc), m('/', '/', 'SYM', x, 6, cc), m(or, or, 'CCONJ', x, 4, conj), m(globe, globe, 'NOUN', sg, 3, conj)]).
texte_cas(sceptre_globe_fr, fr, [m(ange, ange, 'NOUN', sg, 0, root), m(avec, avec, 'ADP', x, 3, case), m(sceptre, sceptre, 'NOUN', sg, 1, nmod),
    m(et, et, 'CCONJ', x, 7, cc), m('/', '/', 'SYM', x, 6, cc), m(ou, ou, 'CCONJ', x, 4, conj), m(globe, globe, 'NOUN', sg, 3, conj)]).
% § 3 bis E1 : C2 rattaché à H avec le même marqueur que C1. mq(Nom, Langue, H, Marqueur1, C1, Marqueur2, C2)
mq(mq_de, fr, statue, de, bois, de, pierre).
mq(mq_d, fr, statue, 'd''', ange, 'd''', enfant).
mq(mq_avec, fr, ange, avec, sceptre, avec, globe).
mq(mq_en, fr, statue, en, bois, en, pierre).
mq(mq_of, en, painting, of, body, of, face).
mq(mq_with, en, angel, with, sceptre, with, globe).
% § 3 bis E1 : marqueur différent, « des », ou hors de la liste : abstention
mq(mq_de_du, fr, peinture, de, corps, du, visage).
mq(mq_du_de, fr, peinture, du, corps, de, visage).
mq(mq_avec_en, fr, statue, avec, ange, en, bois).
mq(mq_sur, fr, peinture, sur, bois, sur, toile).
texte_cas(Nom, L, [MH, M1c, M1, m(Cc, Cc, 'CCONJ', x, 6, cc), M2c, M2]) :-
    mq(Nom, L, H, Q1, C1, Q2, C2), cc_mot(L, ou, Cc),
    MH = m(H, H, 'NOUN', sg, 0, root), marqueur(Q1, 3, M1c), M1 = m(C1, C1, 'NOUN', sg, 1, nmod), marqueur(Q2, 6, M2c), M2 = m(C2, C2, 'NOUN', sg, 1, conj).
% « des » (§ 3 bis E1 : ambigu avec l'article indéfini) : des deux côtés, puis après « d'un » ; et le cas cité seul, sans tête H
texte_cas(des_des_fr, fr, [m(peinture, peinture, 'NOUN', sg, 0, root), m(des, de, 'DET', x, 3, det), m(corps, corps, 'NOUN', pl, 1, nmod),
    m(ou, ou, 'CCONJ', x, 6, cc), m(des, de, 'DET', x, 6, det), m(visages, visage, 'NOUN', pl, 1, conj)]).
texte_cas(dun_des_fr, fr, [m(peinture, peinture, 'NOUN', sg, 0, root), m('d''', de, 'ADP', x, 4, case), m(un, un, 'DET', x, 4, det),
    m('âne', 'âne', 'NOUN', sg, 1, nmod), m(et, et, 'CCONJ', x, 7, cc), m(des, un, 'DET', x, 7, det), m(serviteurs, serviteur, 'NOUN', pl, 1, conj)]).
texte_cas(ane_serviteurs_fr, fr, [m(un, un, 'DET', x, 2, det), m('âne', 'âne', 'NOUN', sg, 0, root), m(et, et, 'CCONJ', x, 5, cc), m(des, un, 'DET', x, 5, det),
    m(serviteurs, serviteur, 'NOUN', pl, 2, conj)]).
% L9 : C2 rattaché à H sans marqueur
texte_cas(nu_en, en, [m(painting, painting, 'NOUN', sg, 0, root), m(of, of, 'ADP', x, 3, case), m(body, body, 'NOUN', sg, 1, nmod),
    m(or, or, 'CCONJ', x, 5, cc), m(face, face, 'NOUN', sg, 1, conj)]).
% § 3 bis : H est lui-même un conjoint
texte_cas(h_conjoint_fr, fr, [m(statue, statue, 'NOUN', sg, 0, root), m(et, et, 'CCONJ', x, 3, cc), m(peinture, peinture, 'NOUN', sg, 1, conj),
    m(du, de, 'DET', x, 5, det), m(corps, corps, 'NOUN', sg, 3, nmod), m(ou, ou, 'CCONJ', x, 8, cc), m(du, de, 'DET', x, 8, det),
    m(visage, visage, 'NOUN', sg, 5, conj)]).
texte_cas(h_conjoint_en, en, [m(statue, statue, 'NOUN', sg, 0, root), m(and, and, 'CCONJ', x, 3, cc), m(painting, painting, 'NOUN', sg, 1, conj),
    m(of, of, 'ADP', x, 5, case), m(body, body, 'NOUN', sg, 3, nmod), m(or, or, 'CCONJ', x, 7, cc), m(face, face, 'NOUN', sg, 5, conj)]).
% § 3 bis : H sous une négation
texte_cas(h_negation_fr, fr, [m(pas, pas, 'ADV', neg, 3, advmod), m(de, de, 'ADP', x, 3, case), m(peinture, peinture, 'NOUN', sg, 0, root),
    m(du, de, 'DET', x, 5, det), m(corps, corps, 'NOUN', sg, 3, nmod), m(ou, ou, 'CCONJ', x, 8, cc), m(du, de, 'DET', x, 8, det),
    m(visage, visage, 'NOUN', sg, 5, conj)]).
texte_cas(h_negation_en, en, [m(not, not, 'PART', neg, 2, advmod), m(painting, painting, 'NOUN', sg, 0, root), m(of, of, 'ADP', x, 4, case),
    m(body, body, 'NOUN', sg, 2, nmod), m(or, or, 'CCONJ', x, 6, cc), m(face, face, 'NOUN', sg, 4, conj)]).
% § 3 bis E2 : les lemmes, des noms coordonnés (pl(Forme, Lemme) ou sg(Forme, Lemme))
lemmes(jumelles_fr, fr, [pl(offices, office), pl(jumelles, jumeau), pl(vigiles, vigile)]).
lemmes(tous_douteux_fr, fr, [pl(matines, matin), pl(jumelles, jumeau)]).
lemmes(reguliers_fr, fr, [pl(statues, statue), pl(bateaux, bateau)]).
lemmes(chevaux_fr, fr, [pl(chevaux, cheval), pl(statues, statue)]).
lemmes(invariables_fr, fr, [pl(bras, bras), pl(croix, croix)]).
lemmes(majuscule_fr, fr, [pl('Vigiles', vigile), pl(statues, statue)]).
lemmes(singulier_different_fr, fr, [sg(office, office), sg(matine, matin)]).
texte_cas(Nom, L, Ms) :- lemmes(Nom, L, Ls), coordonnes(L, Ls, Ms).

% virgule puis « ou » : trois conjoints
texte_cas(trois_fr, fr, [m(peinture, peinture, 'NOUN', sg, 0, root), m(du, de, 'DET', x, 3, det), m(corps, corps, 'NOUN', sg, 1, nmod),
    m(',', ',', 'PUNCT', x, 6, punct), m(du, de, 'DET', x, 6, det), m(visage, visage, 'NOUN', sg, 3, conj),
    m(ou, ou, 'CCONJ', x, 10, cc), m(de, de, 'ADP', x, 10, case), m(la, le, 'DET', x, 10, det), m(main, main, 'NOUN', sg, 3, conj)]).
texte_cas(et_fr, fr, [m(peinture, peinture, 'NOUN', sg, 0, root), m(du, de, 'DET', x, 3, det), m(corps, corps, 'NOUN', sg, 1, nmod),
    m(et, et, 'CCONJ', x, 6, cc), m(du, de, 'DET', x, 6, det), m(visage, visage, 'NOUN', sg, 3, conj)]).
texte_cas(amod_fr, fr, [m(statue, statue, 'NOUN', sg, 0, root), m('équestre', 'équestre', 'ADJ', sg, 1, amod), m(ou, ou, 'CCONJ', x, 5, cc),
    m(en, en, 'ADP', x, 5, case), m(buste, buste, 'NOUN', sg, 2, conj)]).
% § 3 « ne jamais recopier un meme » : la tête a une apposition
texte_cas(meme_fr, fr, [m(ange, ange, 'NOUN', sg, 0, root), m('Gabriel', 'Gabriel', 'PROPN', sg, 1, appos), m(avec, avec, 'ADP', x, 4, case),
    m(sceptre, sceptre, 'NOUN', sg, 1, nmod), m(ou, ou, 'CCONJ', x, 6, cc), m(globe, globe, 'NOUN', sg, 4, conj)]).

% § 6 et § 3 : « offices nocturnes, vigiles ou matines »
texte_cas(offices_fr, fr, [m(offices, office, 'NOUN', pl, 0, root), m(nocturnes, nocturne, 'ADJ', pl, 1, amod), m(',', ',', 'PUNCT', x, 4, punct),
    m(vigiles, vigile, 'NOUN', pl, 1, conj), m(ou, ou, 'CCONJ', x, 6, cc), m(matines, matin, 'NOUN', pl, 1, conj)]).
texte_cas(offices_sg_fr, fr, [m(office, office, 'NOUN', sg, 0, root), m(nocturne, nocturne, 'ADJ', sg, 1, amod), m(',', ',', 'PUNCT', x, 4, punct),
    m(vigile, vigile, 'NOUN', sg, 1, conj), m(ou, ou, 'CCONJ', x, 6, cc), m(matine, matine, 'NOUN', sg, 1, conj)]).
texte_cas(Nom, en, [m(office, office, 'NOUN', sg, 0, root), m(',', ',', 'PUNCT', x, 3, punct), m(vigils, vigil, 'NOUN', pl, 1, conj),
    m(or, or, 'CCONJ', x, 5, cc), m(F, Le, 'NOUN', T, 1, conj)]) :- dernier_en(Nom, F, Le, T).
dernier_en(douteux_en, grimps, grimp, pl).        % pluriel inconnu de WordNet, lemme différent
dernier_en(irregulier_en, matines, matin, pl).    % le même couple que « matines » en français : l'anglais n'est pas concerné

% § 3 complément partagé porté par la dernière tête : § 6 « banquets, feasts of the gods »
texte_cas(banquets_en, en, [m(banquets, banquet, 'NOUN', pl, 0, root), m(',', ',', 'PUNCT', x, 3, punct), m(feasts, feast, 'NOUN', pl, 1, conj),
    m(of, of, 'ADP', x, 6, case), m(the, the, 'DET', x, 6, det), m(gods, god, 'NOUN', pl, 3, nmod)]).
texte_cas(banquets_fr, fr, [m(banquets, banquet, 'NOUN', pl, 0, root), m(',', ',', 'PUNCT', x, 3, punct), m(festins, festin, 'NOUN', pl, 1, conj),
    m(des, de, 'DET', x, 5, det), m(dieux, dieu, 'NOUN', pl, 3, nmod)]).
texte_cas(banquets_ou_fr, fr, [m(banquet, banquet, 'NOUN', sg, 0, root), m(ou, ou, 'CCONJ', x, 3, cc), m(festin, festin, 'NOUN', sg, 1, conj),
    m(du, de, 'DET', x, 5, det), m(dieu, dieu, 'NOUN', sg, 3, nmod)]).
% § 3 « plusieurs gouverneurs possibles »
texte_cas(gouverneurs_fr, fr, [m(statue, statue, 'NOUN', sg, 0, root), m(et, et, 'CCONJ', x, 3, cc), m(peinture, peinture, 'NOUN', sg, 1, conj),
    m(du, de, 'DET', x, 5, det), m(saint, saint, 'NOUN', sg, 3, nmod), m(ou, ou, 'CCONJ', x, 8, cc), m(du, de, 'DET', x, 8, det),
    m(dieu, dieu, 'NOUN', sg, 5, conj)]).
texte_cas(gouverneurs_en, en, [m(statues, statue, 'NOUN', pl, 0, root), m(and, and, 'CCONJ', x, 3, cc), m(paintings, painting, 'NOUN', pl, 1, conj),
    m(of, of, 'ADP', x, 5, case), m(saints, saint, 'NOUN', pl, 3, nmod), m(or, or, 'CCONJ', x, 7, cc), m(gods, god, 'NOUN', pl, 5, conj)]).
% § 3 « conjoint sous une négation »
texte_cas(negation_fr, fr, [m(peinture, peinture, 'NOUN', sg, 0, root), m(pas, pas, 'ADV', neg, 4, advmod), m(du, de, 'DET', x, 4, det),
    m(corps, corps, 'NOUN', sg, 1, nmod), m(ou, ou, 'CCONJ', x, 7, cc), m(du, de, 'DET', x, 7, det), m(visage, visage, 'NOUN', sg, 4, conj)]).
texte_cas(negation_en, en, [m(painting, painting, 'NOUN', sg, 0, root), m(not, not, 'PART', neg, 4, advmod), m(of, of, 'ADP', x, 4, case),
    m(body, body, 'NOUN', sg, 1, nmod), m(or, or, 'CCONJ', x, 6, cc), m(face, face, 'NOUN', sg, 4, conj)]).
% § 3 « analyse sans conj »
texte_cas(sans_conj_fr, fr, [m(peinture, peinture, 'NOUN', sg, 0, root), m(du, de, 'DET', x, 3, det), m(corps, corps, 'NOUN', sg, 1, nmod),
    m(ou, ou, 'CCONJ', x, 6, cc), m(du, de, 'DET', x, 6, det), m(visage, visage, 'NOUN', sg, 3, appos)]).
texte_cas(sans_conj_en, en, [m(painting, painting, 'NOUN', sg, 0, root), m(of, of, 'ADP', x, 3, case), m(body, body, 'NOUN', sg, 1, nmod),
    m(or, or, 'CCONJ', x, 5, cc), m(face, face, 'NOUN', sg, 3, appos)]).
% § 6 « procréation, naissance et petite enfance » : trois têtes autonomes
texte_cas(procreation_fr, fr, [m('procréation', 'procréation', 'NOUN', sg, 0, root), m(',', ',', 'PUNCT', x, 3, punct), m(naissance, naissance, 'NOUN', sg, 1, conj),
    m(et, et, 'CCONJ', x, 6, cc), m(petite, petit, 'ADJ', sg, 6, amod), m(enfance, enfance, 'NOUN', sg, 1, conj)]).
% § 6 une scène avec « ou » (le jumeau anglais, à nom d'événement, fait la scène)
texte_cas(scene_en, en, [m(accident, accident, 'NOUN', sg, 0, root), m(on, on, 'ADP', x, 3, case), m(snow, snow, 'NOUN', sg, 1, nmod),
    m(or, or, 'CCONJ', x, 5, cc), m(ice, ice, 'NOUN', sg, 3, conj)]).
texte_cas(scene_fr, fr, [m(accident, accident, 'NOUN', sg, 0, root), m(sur, sur, 'ADP', x, 4, case), m(la, le, 'DET', x, 4, det), m(neige, neige, 'NOUN', sg, 1, nmod),
    m(ou, ou, 'CCONJ', x, 7, cc), m(la, le, 'DET', x, 7, det), m(glace, glace, 'NOUN', sg, 4, conj)]).
jumeau_cas(scene_en, Ms) :- texte_cas(scene_fr, fr, Ms).
jumeau_cas(scene_fr, Ms) :- texte_cas(scene_en, en, Ms).

% la scène n'a ce type que si « accident » est un nom d'événement : lexfile posé pour le seul groupe des scènes
evenement_accident :- forall(wordnet:s(S, _, accident, _, _, _), ( wordnet:lexfile(S, _) -> true ; assertz(wordnet:lexfile(S, 'noun.event')) )).

% ================================================================================================================================
% Lire une requête
% ================================================================================================================================

branches(aucune, []) :- !.
branches(requete(_, ou(Bs)), Bs) :- !.
branches(requete(_, F), [F]).
atomes(et(As), Bs) :- !, maplist(atomes, As, Ls), append(Ls, Bs).
atomes(A, [A]).

% la branche (unique) qui porte le type W
branche_de(Bs, W, B) :- include({W}/[X]>>(atomes(X, As), memberchk(type(_, W), As)), Bs, [B]).
a_type(B, W) :- atomes(B, As), memberchk(type(_, W), As).
lie(B, H, R, C) :- atomes(B, As), member(type(V1, H), As), member(type(V2, C), As), member(relation(V1, R, V2), As), !.
relation_de(B, H, C, R) :- lie(B, H, R, C).
sommets(type(V, _), [V]).
sommets(propriete(V, _), [V]).
sommets(nom(V, _), [V]).
sommets(relation(V, _, W), [V, W]).
sommets(meme(V, W), [V, W]).
% connexe : toutes les variables de la branche sont liées par les relations et les identités
connexe(B) :-
    atomes(B, As), findall(V, ( member(A, As), sommets(A, Vs), member(V, Vs) ), Vs0), sort(Vs0, [V1|Autres]),
    atteints(As, [V1], Atteints), forall(member(V, Autres), memberchk(V, Atteints)).
atteints(As, Vus, Tous) :-
    findall(W, ( member(A, As), sommets(A, [X, Y]), ( memberchk(X, Vus), W = Y ; memberchk(Y, Vus), W = X ), \+ memberchk(W, Vus) ), Ws0),
    sort(Ws0, Ws),
    ( Ws == [] -> Tous = Vus ; append(Ws, Vus, Vus1), atteints(As, Vus1, Tous) ).

coordination_non_resolue_dans(Rs) :- memberchk(coordination_non_resolue(_), Rs).
douteux(Rs, Forme) :- member(alternative_lemme_douteux(F), Rs), text_to_string(F, S), atom_string(Forme, S), !.
aucun_douteux(Rs) :- \+ memberchk(alternative_lemme_douteux(_), Rs).

% forme canonique d'une requête : les « et » et les « ou » sont des ensembles
canonique(requete(N0, F0), requete(x, F)) :- !, canonique(F0, F), ignore(N0 = _).
canonique(et(As0), et(As)) :- !, maplist(canonique, As0, As1), msort(As1, As).
canonique(ou(As0), ou(As)) :- !, maplist(canonique, As0, As1), msort(As1, As).
canonique(X, X).

% l'attendu « inchangé » : la sortie d'avant la correction, relevée sur main 6c866186
inchange(Nom, c(T, S, N, St, Rs)) :-
    cas(Nom, c(T1, S1, N1, St1, Rs1)),
    canonique(S, CS), canonique(S1, CS1), canonique(N, CN), canonique(N1, CN1), msort(Rs, MR), msort(Rs1, MR1),
    (   T1 == T, CS1 == CS, CN1 == CN, St1 == St, MR1 == MR -> true
    ;   format(user_error, "~w a change :~n  avant  ~q ~q~n  S=~q~n  N=~q~n  apres ~q ~q~n  S=~q~n  N=~q~n", [Nom, T, Rs, S, N, T1, Rs1, S1, N1]), fail ).

% ================================================================================================================================
% § 3 et § 6 : la distribution d'une tête
% ================================================================================================================================

:- begin_tests(ou_distribue_tete).

% positif (§ 6) : « peinture du corps ou du visage » donne ou([peinture de corps, peinture de visage])
test(corps_ou_visage_deux_branches_de_peinture) :-
    cas(corps_visage_fr, c(classe, S, _, _, _)), branches(S, Bs),
    assertion(length(Bs, 2)),
    branche_de(Bs, corps, B1), branche_de(Bs, visage, B2),
    assertion(a_type(B2, peinture)),
    assertion(( relation_de(B1, peinture, corps, R), relation_de(B2, peinture, visage, R) )),
    assertion(connexe(B2)).
% § 3 bis E1 (31A515 fr, l'analyse de la base) : « visage » est conj de la tête, avec le même « du » que « corps » : la distribution est exigée
test(arbre_francais_c2_rattache_a_la_tete_du) :-
    cas(corps_visage_reel_fr, c(classe, S, _, _, _)), branches(S, Bs),
    assertion(length(Bs, 2)),
    branche_de(Bs, corps, B1), branche_de(Bs, visage, B2),
    assertion(( relation_de(B1, peinture, corps, R), relation_de(B2, peinture, visage, R) )),
    assertion(connexe(B2)), assertion(\+ a_type(B2, corps)).
% § 3 bis E1 : chaque marqueur de la liste (« de », « d' », « avec », « en », « of », « with » ; « du » ci-dessus)
test(meme_marqueur_distribue, [forall(member(Nom, [mq_de, mq_d, mq_avec, mq_en, mq_of, mq_with]))]) :-
    mq(Nom, _, H, _, C1, _, C2),
    cas(Nom, c(classe, S, _, _, _)), branches(S, Bs),
    assertion(length(Bs, 2)),
    branche_de(Bs, C1, B1), branche_de(Bs, C2, B2),
    assertion(( relation_de(B1, H, C1, R), relation_de(B2, H, C2, R) )),
    assertion(connexe(B2)), assertion(\+ a_type(B2, C1)).
% négatif : la branche du second ne reçoit pas le premier conjoint, ni l'inverse
test(corps_et_visage_ne_se_melangent_pas) :-
    cas(corps_visage_fr, c(_, S, _, _, _)), branches(S, Bs),
    branche_de(Bs, corps, B1), branche_de(Bs, visage, B2),
    assertion(\+ a_type(B1, visage)), assertion(\+ a_type(B2, corps)).
% positif (§ 3, motivation) : « visage » seul ne satisfait plus aucune branche : toute branche exige la peinture
test(toute_branche_exige_la_tete) :-
    cas(corps_visage_fr, c(_, S, _, _, _)), branches(S, Bs),
    assertion(forall(member(B, Bs), a_type(B, peinture))).
% positif (anglais) : la branche « face » est liée à « painting » par « of » ; la ligne, partielle avant, ne devient pas compilee (§ 4)
test(body_or_face_relie_la_tete) :-
    cas(body_face_en, c(classe, S, _, St, _)), branches(S, Bs),
    assertion(length(Bs, 2)),
    branche_de(Bs, body, B1), branche_de(Bs, face, B2),
    assertion(( relation_de(B1, painting, body, R), relation_de(B2, painting, face, R) )),
    assertion(connexe(B2)),
    assertion(St \== compilee).
% positif (§ 6) : « angel with sceptre and/or globe » donne ou([angel with sceptre, angel with globe])
test(angel_sceptre_and_or_globe) :-
    cas(sceptre_globe_en, c(classe, S, _, St, _)), branches(S, Bs),
    assertion(length(Bs, 2)),
    branche_de(Bs, sceptre, B1), branche_de(Bs, globe, B2),
    assertion(( relation_de(B1, angel, sceptre, R), relation_de(B2, angel, globe, R) )),
    assertion(connexe(B2)),
    assertion(\+ a_type(B2, sceptre)),
    assertion(St \== compilee).
test(ange_sceptre_et_ou_globe_francais) :-
    cas(sceptre_globe_fr, c(classe, S, _, St, _)), branches(S, Bs),
    branche_de(Bs, sceptre, B1), branche_de(Bs, globe, B2),
    assertion(( relation_de(B1, ange, sceptre, R), relation_de(B2, ange, globe, R) )),
    assertion(St \== compilee).
% cas limite : trois conjoints, une virgule puis « ou »
test(virgule_puis_ou_trois_branches) :-
    cas(trois_fr, c(_, S, _, _, _)), branches(S, Bs),
    assertion(length(Bs, 3)),
    forall(member(C, [corps, visage, main]), ( branche_de(Bs, C, B), assertion(( relation_de(B, peinture, C, _), connexe(B) )) )).
% cas limite : la coordination « et » (§ 3 : ou/or/et/and ou virgule)
test(coordination_et_distribuee) :-
    cas(et_fr, c(_, S, _, _, _)), branches(S, Bs),
    branche_de(Bs, visage, B2), assertion(relation_de(B2, peinture, visage, _)).
% cas limite : C1 est un amod de la tête (« statue équestre ou en buste ») : la branche de C2 reçoit la tête, liée par la préposition de C2
test(amod_statue_en_buste) :-
    cas(amod_fr, c(_, S, _, St, _)), branches(S, Bs),
    branche_de(Bs, buste, B2),
    assertion(relation_de(B2, statue, buste, en)),
    assertion(\+ ( atomes(B2, As), memberchk(propriete(_, 'équestre'), As) )),
    assertion(St \== compilee).
% cas limite (§ 3 « ne jamais recopier un meme ») : la tête a une apposition, la branche distribuée n'a pas de meme
test(pas_de_meme_recopie) :-
    cas(meme_fr, c(_, S, _, _, _)), branches(S, Bs),
    branche_de(Bs, globe, B2),
    assertion(\+ ( atomes(B2, As), memberchk(meme(_, _), As) )).

% § 2 et § 4 « nécessaire : identique » (L8) : Q_s change, Q_n reste celle d'avant (main 6c866186)
necessaire_avant(corps_visage_fr, ou([et([type(v(e_1_1), peinture), type(v(e_1_3), corps)]), type(v(e_1_6), visage)])).
necessaire_avant(body_face_en, ou([et([type(v(e_1_1), painting), type(v(e_1_3), body)]), et([type(v(e_1_1), painting), type(v(e_1_5), face)])])).
necessaire_avant(sceptre_globe_en, ou([et([type(v(e_1_1), angel), type(v(e_1_3), sceptre)]), type(v(e_1_7), globe)])).
necessaire_avant(amod_fr, ou([type(v(e_1_1), statue), type(v(e_1_5), buste)])).
test(necessaire_inchangee, [forall(necessaire_avant(Nom, F0))]) :-
    cas(Nom, c(_, _, requete(_, F), _, _)),
    canonique(F, CF), canonique(F0, CF0),
    assertion(CF == CF0).

:- end_tests(ou_distribue_tete).

% ================================================================================================================================
% § 3 et § 6 : hyperonyme suivi d'espèces et lemme douteux
% ================================================================================================================================

:- begin_tests(ou_distribue_lemme).

% aucun atome type(_, W) ne reste dans la requête (L12)
sans_type(S, W) :- \+ ( sub_term(A, S), nonvar(A), A = type(_, T), T == W ).

% positif (§ 6, § 3 bis E2) : « offices nocturnes, vigiles ou matines » : la branche « matines » est retirée, raison, partielle
test(matines_retiree) :-
    cas(offices_fr, c(_, S, _, St, Rs)), branches(S, Bs),
    assertion(douteux(Rs, matines)), assertion(St == partielle),
    assertion(sans_type(S, matin)),
    assertion(length(Bs, 2)),
    branche_de(Bs, office, B1), branche_de(Bs, vigile, B2),
    assertion(( atomes(B1, A1), memberchk(propriete(_, nocturne), A1) )),
    assertion(\+ a_type(B2, office)).
% négatif : « vigiles » (singulier régulier) n'est pas douteux
test(vigiles_non_douteux) :-
    cas(offices_fr, c(_, _, _, _, Rs)), assertion(\+ douteux(Rs, vigiles)).
test(jumelles_retiree) :-
    cas(jumelles_fr, c(_, S, _, St, Rs)), branches(S, Bs),
    assertion(douteux(Rs, jumelles)), assertion(St == partielle), assertion(sans_type(S, jumeau)),
    assertion(length(Bs, 2)), assertion(( branche_de(Bs, office, _), branche_de(Bs, vigile, _) )).
test(singuliers_reguliers_en_s_et_x_non_douteux) :-
    cas(reguliers_fr, c(_, S, _, _, Rs)), branches(S, Bs), assertion(aucun_douteux(Rs)), assertion(length(Bs, 2)).
% cas limite (L11) : pluriel irrégulier en x
test(chevaux_douteux) :-
    cas(chevaux_fr, c(_, S, _, St, Rs)),
    assertion(douteux(Rs, chevaux)), assertion(St == partielle), assertion(sans_type(S, cheval)), assertion(\+ sans_type(S, statue)).
% cas limite (L10, à décider) : pluriels invariables
test(invariables_non_douteux) :-
    cas(invariables_fr, c(_, S, _, _, Rs)), branches(S, Bs), assertion(aucun_douteux(Rs)), assertion(length(Bs, 2)).
% cas limite : la forme en tête de libellé porte la majuscule
test(majuscule_non_douteuse) :-
    cas(majuscule_fr, c(_, _, _, _, Rs)), assertion(aucun_douteux(Rs)).
% négatif : des singuliers, même au lemme différent de la forme (la règle vise le nom pluriel)
test(singuliers_non_douteux, [forall(member(Nom, [offices_sg_fr, singulier_different_fr]))]) :-
    cas(Nom, c(_, _, _, _, Rs)), assertion(aucun_douteux(Rs)).
% cas limite : plus aucune branche : non_prise_en_charge
test(tous_douteux_non_prise_en_charge) :-
    cas(tous_douteux_fr, c(_, S, _, St, Rs)),
    assertion(St == non_prise_en_charge),
    assertion(( douteux(Rs, matines) ; douteux(Rs, jumelles) )),
    assertion(sans_type(S, matin)), assertion(sans_type(S, jumeau)).
% négatif (§ 3 bis) : « l'anglais n'est jamais concerné » : ni raison ni retrait
test(anglais_jamais_concerne, [forall(member(Nom-Lemme, [douteux_en-grimp, irregulier_en-matin]))]) :-
    cas(Nom, c(_, S, _, St, Rs)), branches(S, Bs),
    assertion(aucun_douteux(Rs)), assertion(St \== non_prise_en_charge),
    assertion(length(Bs, 3)), assertion(\+ sans_type(S, Lemme)).

:- end_tests(ou_distribue_lemme).

% ================================================================================================================================
% § 3 : les abstentions
% ================================================================================================================================

% l'abstention : la raison, partielle, et aucune relation recopiée de la tête vers un autre conjoint
sans_recopie(S, Paires) :- branches(S, Bs), forall(member(H-C, Paires), assertion(\+ ( member(B, Bs), lie(B, H, _, C) ))).
abstention(Nom, Paires) :-
    cas(Nom, c(_, S, _, St, Rs)), branches(S, Bs),
    assertion(coordination_non_resolue_dans(Rs)),
    assertion(St == partielle),
    forall(member(H-C, Paires), assertion(\+ ( member(B, Bs), lie(B, H, _, C) ))).

:- begin_tests(ou_distribue_abstention).

% positif (§ 6) : le complément partagé « banquets, feasts of the gods » : abstention, « of the gods » n'est pas recopié sur « banquets »
test(banquets_of_the_gods_en) :- abstention(banquets_en, [banquet-god]).
test(banquets_des_dieux_fr) :- abstention(banquets_fr, [banquet-dieu]).
% cas limite : le complément partagé avec « ou »
test(banquet_ou_festin_du_dieu) :- abstention(banquets_ou_fr, [banquet-dieu]).
% positif : plusieurs gouverneurs possibles
test(gouverneurs_multiples_fr) :- abstention(gouverneurs_fr, [peinture-dieu, statue-dieu, statue-saint]).
test(gouverneurs_multiples_en) :- abstention(gouverneurs_en, [painting-god, statue-god, statue-saint]).
% positif : un conjoint sous une négation
test(negation_fr) :- abstention(negation_fr, [peinture-visage]).
test(negation_en) :- abstention(negation_en, [painting-face]).
% positif : l'analyse n'a pas de « conj »
test(sans_conj_fr) :- abstention(sans_conj_fr, [peinture-visage]).
test(sans_conj_en) :- abstention(sans_conj_en, [painting-face]).
% § 3 bis E1 : marqueur différent ou hors de la liste
test(marqueur_different, [forall(member(Nom, [mq_de_du, mq_du_de, mq_avec_en, mq_sur]))]) :-
    mq(Nom, _, H, _, _, _, C2), abstention(Nom, [H-C2]).
% § 3 bis E1 : « des » est exclu
test(des_exclu_des_deux_cotes) :- abstention(des_des_fr, [peinture-visage]).
test(des_exclu_apres_d_un) :- abstention(dun_des_fr, ['peinture'-serviteur]).
% cas limite (L13) : « un âne et des serviteurs » : pas de tête, rien n'est recopié
test(un_ane_et_des_serviteurs) :-
    cas(ane_serviteurs_fr, c(classe, S, _, _, Rs)), branches(S, Bs),
    sans_recopie(S, ['âne'-serviteur, serviteur-'âne']),
    assertion(length(Bs, 2)), assertion(forall(member(B, Bs), ( atomes(B, As), findall(T, member(type(_, T), As), [_]) ))),
    assertion(aucun_douteux(Rs)).
% cas limite (L9) : C2 rattaché à H sans marqueur : aucune relation recopiée
test(c2_sans_marqueur_rien_recopie) :- cas(nu_en, c(_, S, _, _, _)), sans_recopie(S, [painting-face]).
% § 3 bis : H est lui-même un conjoint
test(tete_conjointe, [forall(member(Nom-H-C2, [h_conjoint_fr-peinture-visage, h_conjoint_en-painting-face]))]) :-
    abstention(Nom, [H-C2, statue-C2]).
% § 3 bis : H sous une négation
test(tete_niee_pas_de_recopie, [forall(member(Nom-H-C2, [h_negation_fr-peinture-visage, h_negation_en-painting-face]))]) :-
    cas(Nom, c(_, S, _, St, Rs)),
    sans_recopie(S, [H-C2]),
    assertion(coordination_non_resolue_dans(Rs)), assertion(St == partielle).
% cas limite : en français, aucun type de tête non plus sur la branche du second conjoint
test(abstention_francaise_sans_type_recopie,
     [forall(member(Nom-H-C2, [negation_fr-peinture-visage, sans_conj_fr-peinture-visage, h_conjoint_fr-peinture-visage, h_negation_fr-peinture-visage,
                               mq_de_du-peinture-visage, mq_du_de-peinture-visage, mq_avec_en-statue-bois, mq_sur-peinture-toile,
                               des_des_fr-peinture-visage, dun_des_fr-peinture-serviteur]))]) :-
    cas(Nom, c(_, S, _, _, _)), branches(S, Bs),
    branche_de(Bs, C2, B2), assertion(\+ a_type(B2, H)).
% négatif : les mêmes libellés sans le motif d'abstention distribuent (la raison n'est pas posée partout) : la relation apparaît
test(sans_le_motif_la_tete_est_distribuee) :-
    cas(corps_visage_fr, c(_, S, _, _, _)), branches(S, Bs), assertion(( member(B, Bs), lie(B, peinture, _, visage) )).

:- end_tests(ou_distribue_abstention).

% ================================================================================================================================
% § 2, § 4, § 6 : ce qui ne change pas. Les attendus sont la sortie d'avant la correction (main 6c866186).
% ================================================================================================================================

:- begin_tests(ou_distribue_inchange, [setup(evenement_accident)]).

% positif (§ 6) : « procréation, naissance et petite enfance » : trois têtes autonomes, inchangé
test(procreation_trois_tetes_inchangee) :-
    inchange(procreation_fr, c(classe,
        requete(x, ou([et([type(v(e_1_6), enfance), propriete(v(e_1_6), petit)]), type(v(e_1_1), 'procréation'), type(v(e_1_3), naissance)])),
        requete(x, ou([type(v(e_1_1), 'procréation'), type(v(e_1_3), naissance), type(v(e_1_6), enfance)])),
        compilee, [])).
% négatif : « petite » reste à « enfance » ; aucune tête n'est recopiée
test(procreation_rien_recopie) :-
    cas(procreation_fr, c(_, S, _, _, _)), branches(S, Bs),
    assertion(length(Bs, 3)),
    assertion(forall(member(B, Bs), ( atomes(B, As), findall(W, member(type(_, W), As), [_]) ))).
% positif (§ 6) : la scène avec « ou » est inchangée
test(scene_avec_ou_inchangee) :-
    inchange(scene_en, c(scene,
        requete(x, et([type(v(e_1_1), accident), type(v(e_1_3), snow), type(v(e_1_5), ice), relation(v(e_1_1), on, v(e_1_3))])),
        requete(x, et([type(v(e_1_1), accident), ou([type(v(e_1_3), snow), type(v(e_1_5), ice)])])),
        partielle, [non_lie([v(e_1_1), v(e_1_5)])])).
% § 3 bis « Statut » : une ligne dont la requête change garde ses raisons (relevées sur main) et ne devient pas compilee
test(raisons_gardees, [forall(raisons_avant(Nom, St0, Rs0))]) :-
    cas(Nom, c(_, _, _, St, Rs)),
    assertion(forall(member(R, Rs0), memberchk(R, Rs))),
    assertion(( St0 == compilee ; St \== compilee )).
% § 6 : le même texte comme description d'œuvre : lecture inchangée
test(description_inchangee_fr) :-
    description(corps_visage_fr, fr, Fs), description_avant(corps_visage_fr, Av), msort(Fs, A), msort(Av, B), assertion(A == B).
test(description_inchangee_en) :-
    description(body_face_en, en, Fs), description_avant(body_face_en, Av), msort(Fs, A), msort(Av, B), assertion(A == B).
% cas limite : la description garde son « alternative » et aucune tête n'y est recopiée (deux mentions de peinture : non)
test(description_sans_tete_dupliquee) :-
    description(corps_visage_fr, fr, Fs),
    assertion(aggregate_all(count, member(entite(_, peinture, _), Fs), 1)),
    assertion(\+ member(relation(_, _, _, _, _), Fs)).

:- end_tests(ou_distribue_inchange).

description(Nom, L, Fs) :-
    installer_lexique, once(texte_cas(Nom, L, Ms)), lecture(Ms, Texte, Ph),
    once(interpretation:interpreter(Texte, L, description, [Ph], Fs)).

% statut et raisons d'avant, relevés sur main 6c866186
raisons_avant(body_face_en, partielle, [non_lie([v(e_1_1), v(e_1_5)])]).
raisons_avant(sceptre_globe_en, partielle, [coordination_non_resolue(['angel with sceptre', '/ globe'])]).
raisons_avant(sceptre_globe_fr, partielle, [coordination_non_resolue(['ange avec sceptre', '/ globe'])]).
raisons_avant(amod_fr, partielle, [coordination_non_resolue(['statue équestre', 'en buste'])]).
raisons_avant(mq_of, partielle, [non_lie([v(e_1_1), v(e_1_6)]), limite_necessaire(alternative_de_portee_incertaine), limite_necessaire(necessaire_vide)]).
raisons_avant(mq_with, partielle, [non_lie([v(e_1_1), v(e_1_6)]), limite_necessaire(alternative_de_portee_incertaine), limite_necessaire(necessaire_vide)]).
raisons_avant(mq_de, partielle, [coordination_non_resolue(['statue de bois', 'de pierre'])]).
raisons_avant(offices_fr, partielle, [non_couvert(matines)]).
raisons_avant(jumelles_fr, partielle, [non_couvert(jumelles)]).

% relevé sur main 6c866186
description_avant(corps_visage_fr, Fs) :- fs_avant_fr(Fs).
description_avant(body_face_en, Fs) :- fs_avant_en(Fs).

% ================================================================================================================================
% § 4 : « une branche ne devient jamais plus générale », « aucune ligne ne passe de partielle à compilee » : un générateur
% ================================================================================================================================

% forme(Famille, Langue, Cc, N) : chaque forme est tirée, quelle que soit la graine ; la graine ne choisit que les mots
forme(nmod, L, Cc, N) :- member(L, [fr, en]), member(Cc, [ou, et]), member(N, [2, 3]).
forme(avec, L, Cc, 2) :- member(L, [fr, en]), member(Cc, [ou, et_ou]).
forme(amod, fr, ou, 2).
forme(autonomes, L, Cc, N) :- member(L, [fr, en]), member(Cc, [ou, et]), member(N, [2, 3]).
forme(especes, fr, ou, 3).
forme(partage, L, Cc, 2) :- member(L, [fr, en]), member(Cc, [virgule, ou]).
forme(negation, L, ou, 2) :- member(L, [fr, en]).
forme(sans_conj, L, ou, 2) :- member(L, [fr, en]).
forme(gouverneurs, L, ou, 2) :- member(L, [fr, en]).
forme(marqueur_meme(Q), fr, Cc, 2) :- member(Q, [du, de, 'd''', avec, en]), member(Cc, [ou, et]).
forme(marqueur_meme(Q), en, Cc, 2) :- member(Q, [of, with]), member(Cc, [ou, et]).
forme(marqueur_autre(P), fr, ou, 2) :- member(P, [du-de, de-du, avec-en, sur-sur, des-des, 'd'''-des]).
forme(h_conjoint, L, ou, 2) :- member(L, [fr, en]).
forme(h_negation, L, ou, 2) :- member(L, [fr, en]).
forme(lemme(Motif), fr, ou, N) :- member(Motif, [[r, r], [r, d], [d, r], [d, d], [r, d, r], [d, r, d], [d, d, d]]), length(Motif, N).
forme(lemme(Motif), en, ou, 2) :- member(Motif, [[d, r], [d, d]]).

categorie(nmod, distribution).
categorie(avec, distribution).
categorie(amod, distribution).
categorie(partage, abstention).
categorie(negation, abstention).
categorie(sans_conj, abstention).
categorie(gouverneurs, abstention).
categorie(autonomes, autonome).
categorie(especes, autonome).
categorie(marqueur_meme(_), distribution).
categorie(marqueur_autre(_), abstention).
categorie(h_conjoint, abstention).
categorie(h_negation, abstention).
categorie(lemme(_), lemme).

% des pluriels réguliers (r : singulier = forme moins s ou x) et irréguliers (d : douteux en français seulement)
pluriels(fr, r, [statues-statue, vigiles-vigile, lampes-lampe, masques-masque, bateaux-bateau, coupes-coupe]).
pluriels(fr, d, [matines-matin, jumelles-jumeau, chevaux-cheval, vitraux-vitrail, yeux-'œil', travaux-travail]).
pluriels(en, r, [angels-angel, cups-cup, masks-mask, vases-vase, lamps-lamp]).
pluriels(en, d, [grimps-grimp, matines-matin, blorves-blorf]).
% des mots distincts, un par lettre du motif
choisir_pluriels(_, [], _, []).
choisir_pluriels(L, [G|Gs], Pris, [G-F-Le|Ws]) :-
    pluriels(L, G, Pool0), subtract(Pool0, Pris, Pool), random_member(F-Le, Pool), !, choisir_pluriels(L, Gs, [F-Le|Pris], Ws).

mots_de(fr, tetes, [statue, ange, masque, coupe, vase, lampe]).
mots_de(en, tetes, [statue, angel, mask, cup, vase, lamp]).
mots_de(fr, objets, [corps, visage, pied, bras, sceptre, globe]).
mots_de(en, objets, [body, face, hand, foot, arm, sceptre]).
mots_de(fr, adjectifs, ['équestre', rouge, ancien, 'doré']).
% les mots du langage
cc_mot(fr, ou, ou).   cc_mot(fr, et, et).
cc_mot(en, ou, or).   cc_mot(en, et, and).
% « du » est lu comme dans la base (DET, lemme de) ; « of » est une préposition
de_mot(fr, m(du, de, 'DET', x, _, det)).
de_mot(en, m(of, of, 'ADP', x, _, case)).
avec_mot(fr, avec).   avec_mot(en, with).

tirer(L, Cat, K, Ws) :- mots_de(L, Cat, Pool), length(Ws, K), random_permutation(Pool, P), append(Ws, _, P), !.

nom(W, H, R, m(W, W, 'NOUN', sg, H, R)).

% generer(+Forme, -Mots, -Segments, -Meta) : Segments = [seg(Types, Proprietes, Liee)] ce que chaque segment dit à lui seul ; Meta = les têtes et les conjoints
generer(forme(nmod, L, Cc, N), Ms, Segs, meta(H, [C1|Cs])) :-
    tirer(L, tetes, 1, [H]), tirer(L, objets, N, [C1|Cs]), cc_mot(L, Cc, CcM),
    nom(H, 0, root, MH), nom(C1, 1, nmod, M1), liaison(L, 3, D),
    Tete = [MH, D, M1],
    conjoints(L, Cs, CcM, Tete, Ms),
    findall(seg([X], [], non), member(X, Cs), SegsC),
    Segs = [seg([H, C1], [], oui)|SegsC].
generer(forme(avec, L, Cc, _), Ms, [seg([H, C1], [], oui), seg([C2], [], non)], meta(H, [C1, C2])) :-
    tirer(L, tetes, 1, [H]), tirer(L, objets, 2, [C1, C2]), avec_mot(L, Av),
    nom(H, 0, root, MH), nom(C1, 1, nmod, M1),
    (   Cc == ou
    ->  cc_mot(L, ou, Ou), Ms = [MH, m(Av, Av, 'ADP', x, 3, case), M1, m(Ou, Ou, 'CCONJ', x, 5, cc), M2], M2 = m(C2, C2, 'NOUN', sg, 3, conj)
    ;   cc_mot(L, et, Et), cc_mot(L, ou, Ou),
        Ms = [MH, m(Av, Av, 'ADP', x, 3, case), M1, m(Et, Et, 'CCONJ', x, 7, cc), m('/', '/', 'SYM', x, 6, cc), m(Ou, Ou, 'CCONJ', x, 4, conj),
              m(C2, C2, 'NOUN', sg, 3, conj)]
    ).
generer(forme(amod, fr, _, _), [MH, m(A, A, 'ADJ', sg, 1, amod), m(ou, ou, 'CCONJ', x, 5, cc), m(en, en, 'ADP', x, 5, case), m(C2, C2, 'NOUN', sg, 2, conj)],
        [seg([H], [A], non), seg([C2], [], non)], meta(H, [A, C2])) :-
    tirer(fr, tetes, 1, [H]), tirer(fr, adjectifs, 1, [A]), tirer(fr, objets, 1, [C2]), nom(H, 0, root, MH).
generer(forme(autonomes, L, Cc, N), Ms, Segs, meta(aucune, Hs)) :-
    tirer(L, tetes, N, Hs), cc_mot(L, Cc, CcM), Hs = [H1|Reste], nom(H1, 0, root, M1),
    liste_de_tetes(Reste, CcM, [M1], Ms),
    findall(seg([H], [], non), member(H, Hs), Segs).
generer(forme(especes, fr, _, _), Ms, [seg([H], [A], non), seg([E1], [], non), seg([E2], [], non)], meta(aucune, [H, E1, E2])) :-
    tirer(fr, tetes, 3, [H, E1, E2]), tirer(fr, adjectifs, 1, [A]),
    nom(H, 0, root, MH), Ms = [MH, m(A, A, 'ADJ', sg, 1, amod), m(',', ',', 'PUNCT', x, 4, punct), m(E1, E1, 'NOUN', sg, 1, conj),
                              m(ou, ou, 'CCONJ', x, 6, cc), m(E2, E2, 'NOUN', sg, 1, conj)].
generer(forme(partage, L, Cc, _), Ms, [seg([H1], [], non), seg([H2, C], [], oui)], meta(H1, [H2, C])) :-
    tirer(L, tetes, 2, [H1, H2]), tirer(L, objets, 1, [C]), liaison(L, 5, D),
    ( Cc == virgule -> S = m(',', ',', 'PUNCT', x, 3, punct) ; cc_mot(L, ou, Ou), S = m(Ou, Ou, 'CCONJ', x, 3, cc) ),
    nom(H1, 0, root, M1), Ms = [M1, S, m(H2, H2, 'NOUN', sg, 1, conj), D, m(C, C, 'NOUN', sg, 3, nmod)].
generer(forme(negation, L, _, _), Ms, [seg([H, C1], [], oui), seg([C2], [], non)], meta(H, [C1, C2])) :-
    tirer(L, tetes, 1, [H]), tirer(L, objets, 2, [C1, C2]), liaison(L, 4, D1), liaison(L, 7, D2), cc_mot(L, ou, Ou),
    ( L == fr -> Neg = m(pas, pas, 'ADV', neg, 4, advmod) ; Neg = m(not, not, 'PART', neg, 4, advmod) ),
    nom(H, 0, root, MH), Ms = [MH, Neg, D1, m(C1, C1, 'NOUN', sg, 1, nmod), m(Ou, Ou, 'CCONJ', x, 7, cc), D2, m(C2, C2, 'NOUN', sg, 4, conj)].
generer(forme(sans_conj, L, _, _), Ms, [seg([H, C1], [], oui), seg([C2], [], non)], meta(H, [C1, C2])) :-
    tirer(L, tetes, 1, [H]), tirer(L, objets, 2, [C1, C2]), liaison(L, 3, D1), liaison(L, 6, D2), cc_mot(L, ou, Ou),
    nom(H, 0, root, MH), Ms = [MH, D1, m(C1, C1, 'NOUN', sg, 1, nmod), m(Ou, Ou, 'CCONJ', x, 6, cc), D2, m(C2, C2, 'NOUN', sg, 3, appos)].
generer(forme(gouverneurs, L, _, _), Ms, [seg([H1], [], non), seg([H2, C1], [], oui), seg([C2], [], non)], meta(H2, [C1, C2])) :-
    tirer(L, tetes, 2, [H1, H2]), tirer(L, objets, 2, [C1, C2]), liaison(L, 5, D1), liaison(L, 8, D2), cc_mot(L, et, Et), cc_mot(L, ou, Ou),
    nom(H1, 0, root, M1), Ms = [M1, m(Et, Et, 'CCONJ', x, 3, cc), m(H2, H2, 'NOUN', sg, 1, conj), D1, m(C1, C1, 'NOUN', sg, 3, nmod),
                                m(Ou, Ou, 'CCONJ', x, 8, cc), D2, m(C2, C2, 'NOUN', sg, 5, conj)].

generer(forme(marqueur_meme(Q), L, Cc, _), [MH, M1c, m(C1, C1, 'NOUN', sg, 1, nmod), m(CcM, CcM, 'CCONJ', x, 6, cc), M2c, m(C2, C2, 'NOUN', sg, 1, conj)],
        [seg([H, C1], [], oui), seg([C2], [], non)], meta(H, [C1, C2])) :-
    !, tirer(L, tetes, 1, [H]), tirer(L, objets, 2, [C1, C2]), cc_mot(L, Cc, CcM), nom(H, 0, root, MH), marqueur(Q, 3, M1c), marqueur(Q, 6, M2c).
generer(forme(marqueur_autre(Q1-Q2), fr, _, _), [MH, M1c, M1, m(ou, ou, 'CCONJ', x, 6, cc), M2c, M2],
        [seg([H, C1], [], oui), seg([C2], [], non)], meta(H, [C1, C2])) :-
    !, tirer(fr, tetes, 1, [H]), nom(H, 0, root, MH),
    (   ( Q1 == des ; Q2 == des ) -> random_permutation([visage-visages, pied-pieds, sceptre-sceptres, globe-globes], [C1-F1, C2-F2|_]), T = pl
    ;   tirer(fr, objets, 2, [C1, C2]), F1 = C1, F2 = C2, T = sg ),
    liaison_de(Q1, 3, M1c), M1 = m(F1, C1, 'NOUN', T, 1, nmod), liaison_de(Q2, 6, M2c), M2 = m(F2, C2, 'NOUN', T, 1, conj).
generer(forme(h_conjoint, L, _, _), Ms, [seg([H1], [], non), seg([H2, C1], [], oui), seg([C2], [], non)], meta(H2, [C1, C2])) :-
    !, tirer(L, tetes, 2, [H1, H2]), tirer(L, objets, 2, [C1, C2]), liaison(L, 5, D1), liaison(L, 8, D2), cc_mot(L, et, Et), cc_mot(L, ou, Ou),
    nom(H1, 0, root, M1), Ms = [M1, m(Et, Et, 'CCONJ', x, 3, cc), m(H2, H2, 'NOUN', sg, 1, conj), D1, m(C1, C1, 'NOUN', sg, 3, nmod),
                                m(Ou, Ou, 'CCONJ', x, 8, cc), D2, m(C2, C2, 'NOUN', sg, 5, conj)].
generer(forme(h_negation, L, _, _), Ms, [seg([H, C1], [], oui), seg([C2], [], non)], meta(H, [C1, C2])) :-
    !, tirer(L, tetes, 1, [H]), tirer(L, objets, 2, [C1, C2]), cc_mot(L, ou, Ou),
    (   L == fr
    ->  liaison(L, 5, D1), liaison(L, 8, D2),
        Ms = [m(pas, pas, 'ADV', neg, 3, advmod), m(de, de, 'ADP', x, 3, case), m(H, H, 'NOUN', sg, 0, root), D1, m(C1, C1, 'NOUN', sg, 3, nmod),
              m(Ou, Ou, 'CCONJ', x, 8, cc), D2, m(C2, C2, 'NOUN', sg, 5, conj)]
    ;   liaison(L, 4, D1),
        Ms = [m(not, not, 'PART', neg, 2, advmod), m(H, H, 'NOUN', sg, 0, root), D1, m(C1, C1, 'NOUN', sg, 2, nmod),
              m(Ou, Ou, 'CCONJ', x, 6, cc), m(C2, C2, 'NOUN', sg, 4, conj)]
    ).
generer(forme(lemme(Motif), L, _, _), Ms, Segs, meta(lemme, Retires)) :-
    !, choisir_pluriels(L, Motif, [], Ws),
    findall(pl(F, Le), member(_-F-Le, Ws), Ls), coordonnes(L, Ls, Ms),
    (   L == fr -> findall(F-Le, member(d-F-Le, Ws), Retires), findall(seg([Le], [], non), member(r-_-Le, Ws), Segs)
    ;   Retires = [], findall(seg([Le], [], non), member(_-_-Le, Ws), Segs) ).

% le marqueur écrit ; « des » (contraction) est lu comme « du »
liaison_de(des, H, m(des, de, 'DET', x, H, det)) :- !.
liaison_de(Q, H, M) :- marqueur(Q, H, M).

% les conjoints suivants de C1 (le gouverneur 3) : une virgule entre eux, « ou »/« et » avant le dernier
conjoints(L, [C], Cc, Ms0, Ms) :- !,
    length(Ms0, N0), Id is N0 + 3, liaison(L, Id, D),
    append(Ms0, [m(Cc, Cc, 'CCONJ', x, Id, cc), D, m(C, C, 'NOUN', sg, 3, conj)], Ms).
conjoints(L, [C|Cs], Cc, Ms0, Ms) :-
    length(Ms0, N0), Id is N0 + 3, liaison(L, Id, D),
    append(Ms0, [m(',', ',', 'PUNCT', x, Id, punct), D, m(C, C, 'NOUN', sg, 3, conj)], Ms1),
    conjoints(L, Cs, Cc, Ms1, Ms).
% liaison(+Langue, +Gouverneur, -Mot) : « du » ou « of »
liaison(L, H, m(F, Le, P, T, H, R)) :- de_mot(L, m(F, Le, P, T, _, R)).
liste_de_tetes([H], Cc, Ms0, Ms) :- !,
    length(Ms0, N0), Id is N0 + 2, append(Ms0, [m(Cc, Cc, 'CCONJ', x, Id, cc), m(H, H, 'NOUN', sg, 1, conj)], Ms).
liste_de_tetes([H|Hs], Cc, Ms0, Ms) :-
    length(Ms0, N0), Id is N0 + 2, append(Ms0, [m(',', ',', 'PUNCT', x, Id, punct), m(H, H, 'NOUN', sg, 1, conj)], Ms1),
    liste_de_tetes(Hs, Cc, Ms1, Ms).

% LE STATUT AVANT la correction, forme par forme (main 6c866186 ; il ne dépend pas des mots tirés) : les formes compilee ; toutes les autres sont partielle.
compilee_avant(forme(nmod, fr, ou, 2)).
compilee_avant(forme(nmod, fr, ou, 3)).
compilee_avant(forme(nmod, fr, et, 2)).
compilee_avant(forme(nmod, fr, et, 3)).
compilee_avant(forme(autonomes, _, _, _)).
compilee_avant(forme(especes, _, _, _)).
compilee_avant(forme(negation, fr, _, _)).
compilee_avant(forme(sans_conj, fr, _, _)).
compilee_avant(forme(marqueur_meme(du), fr, _, _)).
compilee_avant(forme(marqueur_autre(de-du), fr, _, _)).
compilee_avant(forme(marqueur_autre(des-des), fr, _, _)).
compilee_avant(forme(marqueur_autre('d'''-des), fr, _, _)).
compilee_avant(forme(h_negation, fr, _, _)).
compilee_avant(forme(lemme(_), _, _, _)).       % selon les mots ; avec une branche retirée, l'attendu exige partielle

% ce que la branche du segment doit toujours contenir : ses types, ses propriétés, et une relation s'il a un complément
contient_segment(B, seg(Ts, Ps, Liee)) :-
    atomes(B, As),
    forall(member(T, Ts), memberchk(type(_, T), As)),
    forall(member(P, Ps), memberchk(propriete(_, P), As)),
    ( Liee == oui -> memberchk(relation(_, _, _), As) ; true ).

% l'invariant : autant de branches que de segments, chaque segment est dans une branche, chaque branche contient un segment (rien n'est retiré)
jamais_plus_generale(Bs, Segs) :-
    length(Bs, K), length(Segs, K),
    forall(member(S, Segs), ( member(B, Bs), contient_segment(B, S) )),
    forall(member(B, Bs), ( member(S, Segs), contient_segment(B, S) )).

attendu_par_categorie(distribution, forme(F, _, _, _), Bs, meta(H, Conjoints), _, _) :-
    ( F == amod -> Conjoints = [_, C2], Autres = [C2], R = en ; Conjoints = [C1|Autres] ),
    forall(member(C, Autres),
           ( branche_de(Bs, C, B), connexe(B), lie(B, H, R1, C),
             ( F == amod -> R1 == R ; branche_de(Bs, C1, B1), lie(B1, H, R1, C1) ) )).
attendu_par_categorie(abstention, forme(F, L, _, _), Bs, Meta, St, Rs) :-
    Meta = meta(H, [_, C2]),
    % en français, pas non plus le type de la tête sur la branche du second ; « partage » excepté (L3 : la lecture d'avant y copie déjà le complément sans relation)
    ( ( L == fr, F \== partage ) -> \+ ( member(B2, Bs), a_type(B2, C2), a_type(B2, H) ) ; true ),
    coordination_non_resolue_dans(Rs), St == partielle,
    % aucune relation de la tête (partage : la première tête) vers le second terme (partage : le complément)
    \+ ( member(B, Bs), lie(B, H, _, C2) ).
% § 3 bis E2 : chaque forme douteuse a sa raison, sa branche n'est plus dans la requête, les autres formes n'en ont pas
attendu_par_categorie(lemme, _, Bs, meta(lemme, Retires), St, Rs) :-
    ( Retires == [] -> aucun_douteux(Rs) ; memberchk(St, [partielle, non_prise_en_charge]) ),
    forall(member(F-Le, Retires), ( douteux(Rs, F), \+ ( member(B, Bs), a_type(B, Le) ) )),
    forall(member(alternative_lemme_douteux(X), Rs), ( member(F-_, Retires), text_to_string(X, XS), atom_string(F, XS) )).
attendu_par_categorie(autonome, _, Bs, _, _, _) :-
    % aucune recopie : chaque branche a un seul type
    forall(member(B, Bs), ( atomes(B, As), findall(T, member(type(_, T), As), [_]) )).

verifier_forme(Forme, Graine) :-
    Forme = forme(F, L, _, _),
    generer(Forme, Ms, Segs, Meta), !,
    lecture(Ms, Texte, _),
    (   compiler_cas(L, Ms, factice, c(classe, S, _, St, Rs)) -> true ; format(user_error, "graine ~w ~q « ~w » : compilation en echec~n", [Graine, Forme, Texte]), fail ),
    branches(S, Bs),
    categorie(F, Cat),
    (   ( Segs == [] -> St == non_prise_en_charge ; St \== non_prise_en_charge, jamais_plus_generale(Bs, Segs) ) -> true ; signaler(branche_plus_generale, Graine, Forme, Texte, S, St, Rs), fail ),
    (   ( St \== compilee ; compilee_avant(Forme) ) -> true ; signaler(partielle_devenue_compilee, Graine, Forme, Texte, S, St, Rs), fail ),
    (   attendu_par_categorie(Cat, Forme, Bs, Meta, St, Rs) -> true ; signaler(Cat, Graine, Forme, Texte, S, St, Rs), fail ).
signaler(Quoi, Graine, Forme, Texte, S, St, Rs) :-
    format(user_error, "~w non tenu : graine ~w ~q « ~w »~n  S=~q~n  statut ~w raisons ~q~n", [Quoi, Graine, Forme, Texte, S, St, Rs]).

% toutes les formes d'une catégorie, K tirages chacune ; les échecs sont tous relevés
verifier_categorie(Cat, Graine, K) :-
    set_random(seed(Graine)),
    findall(Forme-I, ( forme(F, L, Cc, N), categorie(F, Cat), Forme = forme(F, L, Cc, N), between(1, K, I) ), Tirages),
    Tirages \== [],
    exclude({Graine}/[Forme-_]>>verifier_forme(Forme, Graine), Tirages, Echecs),
    (   Echecs == [] -> true
    ;   length(Echecs, NE), length(Tirages, NT), pairs_formes(Echecs, FE),
        format(user_error, "categorie ~w, graine ~w : ~d echecs sur ~d tirages ; formes : ~q~n", [Cat, Graine, NE, NT, FE]), fail ).
pairs_formes(Es, Fs) :- findall(F, member(F-_, Es), Fs0), sort(Fs0, Fs).

graine_fixee(20261223).
graine_variable(S) :-
    (   getenv('OEDIPAMAAS_GRAINE', A), atom_number(A, S0), integer(S0) -> S = S0
    ;   nb_current(ou_graine, S) -> true
    ;   get_time(T), S is floor(T) mod 100000000, nb_setval(ou_graine, S) ).
annoncer_graine :- graine_variable(V), format(user_error, "test_ou_distribue_spec : graine fixee 20261223 ; graine variable ~d (OEDIPAMAAS_GRAINE=~d la rejoue)~n", [V, V]).

:- begin_tests(ou_distribue_generateur, [setup(annoncer_graine)]).

% positif : les formes à tête distribuable
test(distribution_graine_fixee) :- graine_fixee(S), verifier_categorie(distribution, S, 4).
test(distribution_graine_variable) :- graine_variable(S), verifier_categorie(distribution, S, 4).
% négatif : les formes à abstention
test(abstention_graine_fixee) :- graine_fixee(S), verifier_categorie(abstention, S, 4).
test(abstention_graine_variable) :- graine_variable(S), verifier_categorie(abstention, S, 4).
% cas limite : les têtes autonomes et l'hyperonyme suivi d'espèces : rien n'est recopié
test(autonomes_graine_fixee) :- graine_fixee(S), verifier_categorie(autonome, S, 4).
test(autonomes_graine_variable) :- graine_variable(S), verifier_categorie(autonome, S, 4).
% E2 : retrait de la branche douteuse (positif : motifs avec d ; négatif : motifs r et l'anglais ; cas limite : tout douteux)
test(lemme_graine_fixee) :- graine_fixee(S), verifier_categorie(lemme, S, 4).
test(lemme_graine_variable) :- graine_variable(S), verifier_categorie(lemme, S, 4).
% le générateur couvre chaque forme quelle que soit la graine
test(chaque_famille_est_tiree) :-
    findall(N, ( forme(F, _, _, _), functor(F, N, _) ), Fs0), sort(Fs0, Fs),
    assertion(Fs == [amod, autonomes, avec, especes, gouverneurs, h_conjoint, h_negation, lemme, marqueur_autre, marqueur_meme, negation, nmod, partage, sans_conj]).
% le vérificateur n'est pas vide : il refuse une branche privée d'une condition et une branche de trop
test(invariant_refuse_une_branche_affaiblie) :-
    Segs = [seg([statue, corps], [], oui), seg([visage], [], non)],
    B1 = et([type(a, statue), type(b, corps), relation(a, de, b)]),
    assertion(jamais_plus_generale([B1, type(c, visage)], Segs)),
    assertion(\+ jamais_plus_generale([type(b, corps), type(c, visage)], Segs)),
    assertion(\+ jamais_plus_generale([B1, type(c, visage), type(d, main)], Segs)),
    assertion(\+ jamais_plus_generale([B1, type(c, statue)], Segs)).

:- end_tests(ou_distribue_generateur).

% ================================================================================================================================
% Les lectures de description d'avant la correction (main 6c866186)
% ================================================================================================================================

fs_avant_fr([
    texte('peinture du corps ou du visage'),alternative(g_1_3,[e_1_3,e_1_6]),doc(fr,description),
    enonciateur(e_1_1,auteur),enonciateur(e_1_3,auteur),enonciateur(e_1_6,auteur),
    modalite(e_1_1,affirme),modalite(e_1_3,affirme),modalite(e_1_6,affirme),
    polarite(e_1_1,pos),polarite(e_1_3,pos),polarite(e_1_6,pos),
    portee(e_1_1,represente),portee(e_1_3,represente),portee(e_1_6,represente),
    entite(e_1_1,peinture,pn_1_1_1),entite(e_1_3,corps,pn_1_3_3),entite(e_1_6,visage,pn_1_6_6),
    passage(pn_1_1_1,0,8),passage(pn_1_3_3,12,17),passage(pn_1_6_6,24,30)]).
fs_avant_en([
    texte('painting of body or face'),alternative(g_1_3,[e_1_3,e_1_5]),doc(en,description),
    enonciateur(e_1_1,auteur),enonciateur(e_1_3,auteur),enonciateur(e_1_5,auteur),enonciateur(r_1_3,auteur),
    modalite(e_1_1,affirme),modalite(e_1_3,affirme),modalite(e_1_5,affirme),modalite(r_1_3,affirme),
    polarite(e_1_1,pos),polarite(e_1_3,pos),polarite(e_1_5,pos),polarite(r_1_3,pos),
    portee(e_1_1,represente),portee(e_1_3,represente),portee(e_1_5,represente),portee(r_1_3,represente),
    entite(e_1_1,painting,pn_1_1_1),entite(e_1_3,body,pn_1_3_3),entite(e_1_5,face,pn_1_5_5),
    passage(p_1_3,12,16),passage(pn_1_1_1,0,8),passage(pn_1_3_3,12,16),passage(pn_1_5_5,20,24),relation(r_1_3,e_1_1,of,e_1_3,p_1_3)]).
