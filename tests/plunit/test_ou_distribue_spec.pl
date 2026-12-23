/*  TESTS DE SPÉCIFICATION de la PR-2a : distribution des alternatives des classes Iconclass.

    SPÉCIFICATION : /home/user/donnees/etudes/ou_et_2312/pr2/SPEC_OU_DISTRIBUE.md, version 0.1 (23/12), sha256 0fc04eb09d4f4221f5156a35db596bbfa214014a6a395f036d937f5b5f709f97
    (§ 2 portée, § 3 règle, § 4 invariants, § 6 cas). Les attendus viennent de ce texte et de rien d'autre. Le code de la branche d'implémentation n'a pas été lu. Le code de
    main (6c866186) n'a servi qu'à lire des interfaces (compiler/3, la forme des requêtes et des lectures, les données que la garde C1 de fidelite.pl consulte, pour que les libellés
    écrits ici soient « compilee » avant quand c'est possible) et, pour les seuls attendus « inchangé » (§ 2, § 4, § 6) et « avant »
    (§ 4, « aucune ligne de partielle à compilee »), à relever la sortie AVANT la correction : ces attendus sont définis par la sortie d'avant.

    SANS BASE ET SANS DONNÉES. Des libellés et leurs analyses (format UD de libelles_lus:partie/7) sont écrits ici ; WordNet est un petit lexique fictif, Iconclass est vide.
    Chaque libellé a un jumeau dans l'autre langue (définitions:type_libelle/2 lit l'anglais d'abord ; la garde C1 lit le nombre de segments de l'autre langue). Le même
    contrôle sur la vraie base est dans test_ou_distribue_spec_base.pl.

    CHOIX DE LECTURE (la spécification ne précise pas) :
      L1  l'entrée publique d'une ligne est requetes_iconclass:compiler/3 ;
      L2  « la même relation » : le nom de la relation de la branche 1 (pour amod : la préposition du second conjoint, « en buste ») ;
      L3  abstention « aucune recopie » : aucune relation ne lie la tête à un autre conjoint. Un type de tête que la lecture d'avant copiait DÉJÀ sans relation (ellipse) n'est ni
          exigé ni interdit (le retirer rendrait la branche plus générale, § 4) ;
      L4  une branche distribuée est connexe (§ 3 « ne jamais recopier un type ni une propriété seule ») ;
      L5  « la ligne prend la raison X et devient partielle » : la raison est exigée même si la ligne était déjà partielle pour une autre cause ;
      L6  la forme de alternative_lemme_douteux(Forme) : un atome ou une chaîne, le mot écrit ;
      L7  un pluriel français dont le lemme n'est que la forme sans « s » (« vigiles ») n'est jugé ni douteux ni sûr : les cas négatifs français sont au singulier ; de même
          l'anglais « matins » (connu de WordNet, lemme « matin ») n'est jugé ni douteux ni sûr ;
      L8  « nécessaire identique » (§ 2, § 4) : Q_n d'une ligne dont Q_s change reste celle d'avant ;
      L9  À DÉCIDER : dans la base, l'analyse de « peinture du corps ou du visage » (31A515 fr) fait de « visage » un conj de « peinture » (la tête) et non de « corps ». La règle
          du § 3, lue à la lettre, ne s'y applique pas, alors que les § 1, § 3 et § 6 donnent pour ce texte ou([peinture de corps, peinture de visage]). Le test sur la base exige
          la distribution (le texte de la spécification) ; ici, l'analyse réelle n'exige que « distribuée, ou partielle avec coordination_non_resolue ».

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
dernier_en(connu_en, saints, saint, pl).          % pluriel connu (saint)
dernier_en(invariable_en, grimps, grimps, pl).    % pluriel inconnu, lemme égal à la forme
dernier_en(singulier_en, grimpx, grimp, sg).      % inconnu, lemme différent, mais singulier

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
% cas limite (L9) : avec l'analyse de la base, la précondition de § 3 (« C2 dépend de C1 ») n'est pas remplie ; le § 1 exclut quand même de laisser « visage » seul dans une
% ligne compilee : soit la tête est distribuée, soit la ligne est partielle avec coordination_non_resolue
test(analyse_reelle_de_31A515_fr_pas_de_visage_seul_compile) :-
    cas(corps_visage_reel_fr, c(_, S, _, St, Rs)), branches(S, Bs),
    assertion(( forall(member(B, Bs), a_type(B, peinture)) -> true ; St == partielle, coordination_non_resolue_dans(Rs) )).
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

% positif (§ 6) : « offices nocturnes, vigiles ou matines » : alternative_lemme_douteux(matines), partielle
test(matines_douteux) :-
    cas(offices_fr, c(_, _, _, St, Rs)),
    assertion(douteux(Rs, matines)), assertion(St == partielle).
% positif (§ 3) : l'alternative reste celle des segments, chaque branche garde la tête de son segment, rien n'est recopié
test(branches_restent_les_segments) :-
    cas(offices_fr, c(_, S, _, _, _)), branches(S, Bs),
    assertion(length(Bs, 3)),
    branche_de(Bs, office, B1), branche_de(Bs, vigile, B2), branche_de(Bs, matin, B3),
    assertion(( atomes(B1, A1), memberchk(propriete(_, nocturne), A1) )),
    assertion(\+ a_type(B2, office)), assertion(\+ a_type(B3, office)).
test(douteux_en_pluriel_inconnu) :-
    cas(douteux_en, c(_, _, _, St, Rs)),
    assertion(douteux(Rs, grimps)), assertion(St == partielle).
% négatif : des pluriels connus de WordNet ne sont pas douteux
test(pluriels_connus_non_douteux) :-
    cas(connu_en, c(_, _, _, _, Rs)), assertion(aucun_douteux(Rs)).
% négatif : des singuliers (lemme égal à la forme) ne sont pas douteux
test(singuliers_non_douteux) :-
    cas(offices_sg_fr, c(_, _, _, _, Rs)), assertion(aucun_douteux(Rs)).
% cas limite : pluriel inconnu mais lemme égal à la forme
test(lemme_egal_a_la_forme_non_douteux) :-
    cas(invariable_en, c(_, _, _, _, Rs)), assertion(aucun_douteux(Rs)).
% cas limite : inconnu et lemme différent, mais au singulier (la règle vise le nom pluriel)
test(singulier_au_lemme_different_non_douteux) :-
    cas(singulier_en, c(_, _, _, _, Rs)), assertion(aucun_douteux(Rs)).

:- end_tests(ou_distribue_lemme).

% ================================================================================================================================
% § 3 : les abstentions
% ================================================================================================================================

% l'abstention : la raison, partielle, et aucune relation recopiée de la tête vers un autre conjoint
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
% cas limite : en français, aucun type de tête non plus sur la branche du second conjoint
test(abstention_francaise_sans_type_recopie, [forall(member(Nom, [negation_fr, sans_conj_fr]))]) :-
    cas(Nom, c(_, S, _, _, _)), branches(S, Bs),
    branche_de(Bs, visage, B2), assertion(\+ a_type(B2, peinture)).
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

categorie(nmod, distribution).
categorie(avec, distribution).
categorie(amod, distribution).
categorie(partage, abstention).
categorie(negation, abstention).
categorie(sans_conj, abstention).
categorie(gouverneurs, abstention).
categorie(autonomes, autonome).
categorie(especes, autonome).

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
attendu_par_categorie(abstention, _, Bs, Meta, St, Rs) :-
    Meta = meta(H, [_, C2]),
    coordination_non_resolue_dans(Rs), St == partielle,
    % aucune relation de la tête (partage : la première tête) vers le second terme (partage : le complément)
    \+ ( member(B, Bs), lie(B, H, _, C2) ).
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
    (   jamais_plus_generale(Bs, Segs) -> true ; signaler(branche_plus_generale, Graine, Forme, Texte, S, St, Rs), fail ),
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
% le générateur couvre chaque forme quelle que soit la graine
test(chaque_famille_est_tiree) :-
    findall(F, forme(F, _, _, _), Fs0), sort(Fs0, Fs),
    assertion(Fs == [amod, autonomes, avec, especes, gouverneurs, negation, nmod, partage, sans_conj]).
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
