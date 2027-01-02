/*  TESTS DE SPÉCIFICATION de la fidélité propre d'une définition (FDEF). Rôle : ingénieur de tests.

    SPÉCIFICATION. SPEC_FIDELITE_DEFINITIONS.md (v0.1 du 31/12, § 13 « v0.2 » et § 14 « v0.3 » du 01/01, qui prévalent dans cet ordre
    inverse), SHA-256 de la version lue : 48f5e90ef726142f1abf965e4ee4e6f3b9b7844a46a6490cd743305e0496cfa8
    (/home/user/donnees/etudes/fidelite_definitions_3112/). Sections couvertes : FDEF-0 à FDEF-10, I1 à I8, § 10, § 11 points 1 et 2,
    § 13 (D1 (a), D2 (a), D3 (a), D4 (a), D5 bis, DEG), § 14. La règle DEG vient de SPEC_COMPLEMENT_NON_REPRESENTE.md, v0.9.

    ATTENDUS CHANGÉS PAR LA v0.3 : « individu, recit : la partie propre est hors_champ(biographie) » (§ 6) ne protège plus aucun statut
    (FDEF-8) : les attendus hors_champ(biographie) sont remplacés.

    ATTENDUS. Établis d'après la spécification, sur des analyses écrites à la main (ou, pour le § 10, sur la lecture des libellés de la base,
    qui est une entrée) ; jamais d'après les sorties du code testé. Le code n'a été lu que pour ses noms, signatures et formats.
    La population du § 11 (graine 20270101) n'est pas tirée ici.

    INTERFACE EMPLOYÉE (celle que la spécification nomme) : le fait écrit fidelite(N, L, Lexique, Structure) de definitions_index.pl,
    definitions:definition_tracee/4, bilan_mots:bilan_par_couverture/5, le module fidelite_definitions. Tout ce que la spécification ne fixe
    pas est dans la section ADAPTATION ci-dessous, et nulle part ailleurs. Les facettes sont lues dans l'index écrit par la commande
    outils/definitions/compiler_definitions.pl : aucun nom de prédicat interne de FDEF n'est supposé.

    CE QUE LE FICHIER NE DÉCIDE PAS (spécification muette ou ambiguë ; aucun attendu) :
      - la facette de unite_niee_exigee (arbitrage : structure ou lexique, au choix de l'implémentation ; les deux sont acceptées) ;
      - la valeur (perte ou impossible, les deux sont acceptées) d'une parenthèse non examinée, dont la facette est lexicale (FDEF-5), et le
        contenu exact de ses Mots ;
      - le niveau (proche ou separe) d'un lien entre deux alternatives d'un même groupe ;
      - l'autre bout d'un lien de groupe (aspect, personne héritée, parenthèse) : seule l'unité du groupe est exigée ;
      - « attributes of » en tête d'un libellé d'attribut (arbitrage : aucune règle ne le dispense, il reste nommé ; abstention, limite
        écrite) : la facette lexicale des attributs n'est pas jugée ici ;
      - r « identifiable » quand plusieurs compléments portent sur la tête : ni exigé ni refusé par le générateur ;
      - la place relative des raisons lexicales et de structure dans statut/4 ; le protocole de Couverture de bilan_par_couverture/5 ;
      - la facette de notice_non_examinee et de nom_d_un_autre_referent (l'une ou l'autre acceptée), la facette de structure d'un
        individu ou d'un récit (réduit au nom ou non) ;
      - FDEF-9 quand chaque membre d'une coordination a sa propre unité, les deux exigées (« unit un autre référent qu'elle » : aucun
        attendu), et un ordinal de règne (HENRY IV pour « Henry ») : épithète ou autre référent, la spécification ne le dit pas.

    MONTAGE. Sans OEDIPAMAAS_BASE, la commande tourne dans un processus à part avec des doublures déclarées : base non chargée, WordNet vide,
    morphologie sans lemme, type de libellé et ancêtres donnés par le montage, sens des mots vides, et la requête de D5 remplacée (non prise
    en charge par défaut ; FDEF n'en dépend pas, I4). Les définitions, le statut, FDEF et le lecteur sont ceux du dépôt.
    Avec OEDIPAMAAS_BASE, le groupe du § 10 compile une mini-base (liens vers la base, libelles_lus réduit aux notations du § 10 et à leurs
    ancêtres) ; la base n'est que lue. Le groupe de l'index entier (I1, I2, I7, I8) lit des index donnés par l'environnement :
        OEDIPAMAAS_FDEF_DEF_AVANT, OEDIPAMAAS_FDEF_DEF_APRES       definitions_index.pl avant et après le lot (obligatoires ensemble)
        OEDIPAMAAS_FDEF_DEF_APRES_BIS                              une seconde construction d'après (I7)
        OEDIPAMAAS_FDEF_REQ_AVANT, OEDIPAMAAS_FDEF_REQ_APRES       requetes_index.pl avant et après (I2)
    Il se joue une fois par analyseur (Stanza, puis UDPipe).

    GÉNÉRATEURS. Graine fixée 20261231 et graine variable OEDIPAMAAS_GRAINE (défaut : l'horloge), écrite sur la sortie d'erreur.
    UN TEST QUI ÉCHOUE est un résultat : il ne s'affaiblit pas.  */
:- encoding(utf8).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/fidelite', []).
:- use_module('../../oedipamaas/socle/bilan_mots', []).
:- use_module('../../oedipamaas/socle/definitions', []).
:- use_module('../../oedipamaas/socle/compilation', []).
:- use_module('../../oedipamaas/socle/sujets', []).
:- use_module('../../oedipamaas/socle/libelles_iconclass', []).
:- use_module('../../oedipamaas/socle/interpretation', []).
:- use_module('../../oedipamaas/socle/arbre', []).
:- use_module('../../oedipamaas/socle/empreinte_code', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(aggregate)).
:- use_module(library(prolog_wrap)).
:- use_module(library(assoc)).
:- use_module(library(pcre)).
:- use_module(library(yall)).

:- dynamic fd_dossier/1, fd_type/2, fd_ancetre/2, fd_gabarit/2, fd_statut_force/3, fd_injection/2, fd_injection_texte/2,
           fd_mode_requete/1, fd_doublure_posee/1, fd_resultat/2, fd_base_resultat/2, fd_index/4.
:- dynamic libelles_lus:partie/7.
:- discontiguous montage/4, fd_ancetre_de_montage/2.
:- prolog_load_context(directory, D), asserta(fd_dossier(D)).

% le module de FDEF, s'il existe (sur le code d'avant le lot, il manque : les tests le disent)
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle/fidelite_definitions.pl', F),
   ( exists_file(F) -> use_module(F, []) ; true ).

% ================================================================================================================================
% ADAPTATION : tout ce que la spécification ne fixe pas, ici seulement
% ================================================================================================================================

% une facette : complet | perte(Raisons) | hors_champ(Motif) | impossible(Raison) (§ 5)
raisons_de_facette(complet, []).
raisons_de_facette(perte(Rs), L) :- ( is_list(Rs) -> L = Rs ; L = [Rs] ).
raisons_de_facette(hors_champ(_), []).
raisons_de_facette(impossible(R), L) :- ( is_list(R) -> L = R ; L = [R] ).
facette_bien_formee(complet).
facette_bien_formee(perte(Rs)) :- is_list(Rs), Rs \== [].
facette_bien_formee(hors_champ(_)).
facette_bien_formee(impossible(_)).
facette_incomplete(perte(_)).
facette_incomplete(impossible(_)).

% un mot d'une raison : une forme du texte (atome ou chaîne), éventuellement dans un terme qui la porte en dernier argument
forme(M, A) :- ( atom(M) -> downcase_atom(M, A) ; string(M) -> atom_string(A0, M), downcase_atom(A0, A)
               ; compound(M), M =.. [_|Args], last(Args, X), forme(X, A) ).
% le nom d'une unité, quelle que soit sa forme écrite, sans casse ni accent (un nom propre est écrit normalisé : TRINITE) ; une unité
% nom([K1, K2…]) désigne chacun de ses noms (retour arrière)
nom_d_unite(U, A) :-
    (   U = mot(W) -> forme(W, A0) ; U = genre(W) -> forme(W, A0) ; U = nom(Ks), is_list(Ks) -> member(K, Ks), forme(K, A0)
    ;   forme(U, A0) ),
    sans_accents(A0, A).
sans_accents(A0, A) :- atom_codes(A0, Cs0), maplist(sans_accent, Cs0, Cs), atom_codes(A, Cs).
sans_accent(C, D) :- ( member(C-D, [0'é-0'e, 0'è-0'e, 0'ê-0'e, 0'à-0'a, 0'â-0'a, 0'î-0'i, 0'ô-0'o, 0'û-0'u, 0'ç-0'c]) -> true ; D = C ).
% un mot attendu désigne l'unité de ce nom, ou de son pluriel (le lemme français gardé est parfois la forme : « cercles »)
nom_correspond(Attendu, Nom) :- sans_accents(Attendu, A), ( Nom == A -> true ; atom_concat(A, s, Nom) ).
% lien(Niveau, Classe, Unite1, Unite2, Marque) (FDEF-3)
lien_de(lien(Niveau, _, U1, U2, _), Niveau, A, B) :- nom_d_unite(U1, A), nom_d_unite(U2, B).
% l'origine d'une unité de la trace : des occurrences o(R, P, I), heritee, biographie ou parenthese(I) (FDEF-0)
occurrences_d_origine(O, Os) :-
    (   is_list(O) -> Os = O ; O = o(_, _, _) -> Os = [O] ; O = occurrences(Os0) -> Os = Os0 ; Os = [] ).
raison_impossible(detecteur_en_erreur(fdef, _)).
raison_impossible(detecteur_en_echec(fdef)).
raison_c1(R) :- functor(R, F, _), memberchk(F, [union_non_resolue, coordination_non_resolue, coordination_non_resolu]).

% ================================================================================================================================
% Les montages (analyses écrites à la main)
% ================================================================================================================================
% w(Forme, Lemme, Upos, Traits, Tete, Dep) ; montage(Id, N, Type, [p(Langue, Partie, Genre, Marques, Mots)])

n(F, Lm, H, D, w(F, Lm, 'NOUN', ['Number'='Sing'], H, D)).
n(Lm, H, D, W) :- n(Lm, Lm, H, D, W).
pn(F, H, D, w(F, F, 'PROPN', [], H, D)).
aj(F, H, w(F, F, 'ADJ', [], H, amod)).
vb(F, Lm, H, D, w(F, Lm, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], H, D)).
ad(F, H, w(F, F, 'ADP', [], H, case)).
art(F, H, w(F, F, 'DET', ['PronType'='Art'], H, det)).
ponct(F, H, w(F, F, 'PUNCT', [], H, punct)).
cc(F, H, w(F, F, 'CCONJ', [], H, cc)).

propre(L, Ws, p(L, 1, propre, [], Ws)).
marquee(L, Ms, Ws, p(L, 1, propre, Ms, Ws)).
aspect(L, R, Ws, p(L, R, gabarit, [], Ws)).

% --- CM1 : mot perdu -------------------------------------------------------------------------------------------------------------
montage(cm1, 'F9FD_cm1', classe, [En, Fr]) :-
    n(hands, hand, 0, root, H), ad(against, 4, A),
    propre(en, [H, A, w(each, each, 'DET', ['PronType'='Rcp'], 4, det), w(other, other, 'PRON', ['PronType'='Rcp'], 1, nmod)], En),
    art('l\'', 3, L1), ad(contre, 6, C), art('l\'', 6, L2),
    propre(fr, [w(mains, main, 'NOUN', ['Number'='Plur'], 0, root), L1, w(une, un, 'PRON', ['PronType'='Rcp'], 1, nmod), C, L2,
                w(autre, autre, 'PRON', ['PronType'='Rcp'], 1, nmod)], Fr).
montage(cm1_neg, 'F9FD_cm1neg', classe, [En]) :- n(hands, hand, 0, root, H), propre(en, [H], En).
montage(cm1_lim, 'F9FD_cm1lim', classe, [En]) :- art(a, 2, A), n(hand, 0, root, H), ponct('.', 2, P), propre(en, [A, H, P], En).

% --- CM2 : épithète ---------------------------------------------------------------------------------------------------------------
montage(cm2, 'F9FD_cm2', classe, [En, Fr]) :-
    aj(dead, 2, D), n(bird, 0, root, B), propre(en, [D, B], En),
    n(oiseau, 0, root, O), aj(mort, 1, M), propre(fr, [O, M], Fr).
montage(cm2_neg, 'F9FD_cm2neg', classe, [En]) :- n(bird, 0, root, B), propre(en, [B], En).
montage(cm2_lim, 'F9FD_cm2lim', classe, [En]) :- art(a, 3, A), aj(dead, 3, D), n(bird, 0, root, B), propre(en, [A, D, B], En).

% --- CM3 : relation écrite, r identifiable ou non ---------------------------------------------------------------------------------
montage(cm3, 'F9FD_cm3', classe, [En]) :-
    n(woman, 0, root, W), ad(with, 4, P), art(a, 4, A), n(child, 1, nmod, C), propre(en, [W, P, A, C], En).
montage(cm3_r_non_identifiable, 'F9FD_cm3nr', classe, [En]) :-
    aj(dead, 2, D), n(woman, 0, root, W), ad(with, 5, P), art(a, 5, A), n(child, 2, nmod, C), propre(en, [D, W, P, A, C], En).
montage(cm3_lien_entre_complements, 'F9FD_cm3ec', classe, [En]) :-
    n(man, 0, root, M), ad(with, 3, P1), n(dog, 1, nmod, D), ad(near, 5, P2), n(cat, 3, nmod, C), propre(en, [M, P1, D, P2, C], En).

% --- CM4 : deux groupes (propre et aspect) ----------------------------------------------------------------------------------------
montage(cm4, 'F9FD_cm4', classe, [En, Fr, As, AsFr]) :-
    propre(en, [w(three, three, 'NUM', ['NumType'='Card'], 3, nummod), Co, Ci], En), aj(concentric, 3, Co), n(circles, circle, 0, root, Ci),
    pn('Trinity', 0, root, T), aspect(en, 2, [T], As),
    propre(fr, [w(trois, trois, 'NUM', ['NumType'='Card'], 2, nummod), Cf, Kf], Fr), n(cercles, cercle, 0, root, Cf),
    w(concentriques, concentrique, 'ADJ', [], 2, amod) = Kf,
    pn('Trinité', 0, root, Tf), aspect(fr, 2, [Tf], AsFr).
montage(cm4_neg, 'F9FD_cm4neg', classe, [En]) :- n(circles, circle, 0, root, Ci), propre(en, [Ci], En).

% --- CM5 : porteur ; CM6 : rôles d'une scène --------------------------------------------------------------------------------------
attributs_de_venus(En) :-
    w(attributes, attribute, 'NOUN', ['Number'='Plur'], 0, root) = A, ad(of, 3, O), pn('Venus', 1, nmod, V), ponct(':', 5, P),
    n(torch, 1, appos, T), propre(en, [A, O, V, P, T], En).
montage(cm5, 'F9FDA(TORCH)', attribut, [En]) :- attributs_de_venus(En).
montage(cm6, 'F9FD_cm6', scene, [En]) :-
    pn('David', 2, nsubj, D), vb(beheads, behead, 0, root, V), pn('Goliath', 2, obj, G), propre(en, [D, V, G], En).

% --- CM7 : polarité ---------------------------------------------------------------------------------------------------------------
sans_ombre(En, Fr) :-
    n(man, 0, root, M), ad(without, 3, W), n(shadow, 1, nmod, S), propre(en, [M, W, S], En),
    n(homme, 0, root, H), ad(sans, 3, Sn), n(ombre, 1, nmod, O), propre(fr, [H, Sn, O], Fr).
montage(cm7, 'F9FD_cm7', classe, [En, Fr]) :- sans_ombre(En, Fr).
montage(cm7_scene, 'F9FD_cm7sc', scene, [En, Fr]) :- sans_ombre(En, Fr).
montage(cm7_neg, 'F9FD_cm7neg', classe, [En]) :-
    n(man, 0, root, M), ad(with, 3, W), n(shadow, 1, nmod, S), propre(en, [M, W, S], En).
montage(cm7_lim, 'F9FD_cm7lim', classe, [En]) :-               % l'occurrence niée est dans un exemple : aucune unité exigée
    n(man, 0, root, M), ponct(',', 6, P), w('e.g.', 'e.g.', 'ADV', [], 6, advmod) = E, n(woman, 1, appos, Wm), ad(without, 6, W),
    n(shadow, 4, nmod, S), propre(en, [M, P, E, Wm, W, S], En).

% --- CM8 : coordination -----------------------------------------------------------------------------------------------------------
soleil_et_lune(En) :- n(sun, 0, root, S), cc(and, 3, C), n(moon, 1, conj, M), propre(en, [S, C, M], En).
montage(cm8, 'F9FD_cm8', classe, [En, Fr]) :-
    soleil_et_lune(En), n(soleil, 0, root, S), cc(et, 3, C), n(lune, 1, conj, L), propre(fr, [S, C, L], Fr).
montage(cm8_non_reconnue, 'F9FD_cm8nr', classe, [En, Fr]) :-   % l'autre langue a trois termes : C1 ne reconnaît pas l'union
    soleil_et_lune(En), n(soleil, 0, root, S), ponct(',', 3, P), n(lune, 1, conj, L), cc(et, 5, C), n('étoile', 1, conj, E),
    propre(fr, [S, P, L, C, E], Fr).

% --- Liens internes, conjoint à adposition propre ---------------------------------------------------------------------------------
montage(interne, 'F9FD_interne', classe, [En]) :-
    pn('John', 0, root, J), pn('Baptist', 1, flat, B), propre(en, [J, B], En).
montage(conj_adposition, 'F9FD_conjad', classe, [En]) :-
    n(man, 0, root, M), ad(with, 3, P1), n(dog, 1, nmod, D), cc(and, 6, C), ad(near, 6, P2), n(cat, 3, conj, K),
    propre(en, [M, P1, D, C, P2, K], En).
montage(conj_sans_adposition, 'F9FD_conjsa', classe, [En]) :-
    n(man, 0, root, M), ad(with, 3, P1), n(dog, 1, nmod, D), cc(and, 5, C), n(cat, 3, conj, K), propre(en, [M, P1, D, C, K], En).

% --- Marques de lien, dispenses, négation, reste ----------------------------------------------------------------------------------
montage(apres, 'F9FD_apres', classe, [En]) :-                  % adposition sans gouverneur porté
    ad(after, 3, A), art(the, 3, T), n(coronation, 0, root, C), propre(en, [A, T, C], En).
montage(locution, 'F9FD_locution', classe, [En]) :-
    n(woman, 0, root, W), ad(because, 4, B), w(of, of, 'ADP', [], 2, fixed) = O, n(child, 1, nmod, C), propre(en, [W, B, O, C], En).
montage(relatif_copule, 'F9FD_rel', classe, [En]) :-
    art(the, 2, T), n(dog, 0, root, D), w(which, which, 'PRON', ['PronType'='Rel'], 5, nsubj) = W,
    w(is, be, 'AUX', [], 5, cop) = Is, w(black, black, 'ADJ', [], 2, 'acl:relcl') = B, ponct('.', 2, P),
    propre(en, [T, D, W, Is, B, P], En).
montage(auxiliaire, 'F9FD_aux', scene, [En]) :-
    n(dog, 3, nsubj, D), w(is, be, 'AUX', [], 3, aux) = Is, w(barking, bark, 'VERB', ['VerbForm'='Ger'], 0, root) = B,
    propre(en, [D, Is, B], En).
montage(completive, 'F9FD_compl', scene, [En]) :-
    art(a, 2, A1), n(man, 3, nsubj, M), vb(says, say, 0, root, S), w(that, that, 'SCONJ', [], 7, mark) = T, art(a, 6, A2),
    n(dog, 7, nsubj, D), vb(sleeps, sleep, 3, ccomp, V), propre(en, [A1, M, S, T, A2, D, V], En).
montage(expletif, 'F9FD_expl', scene, [Fr]) :-
    art(un, 2, A), n(homme, 4, nsubj, H), w(se, se, 'PRON', ['Reflex'='Yes'], 4, 'expl:pv') = S, vb('lève', lever, 0, root, V),
    propre(fr, [A, H, S, V], Fr).
montage(possessif, 'F9FD_poss', classe, [En]) :-
    w(his, he, 'PRON', ['Poss'='Yes', 'PronType'='Prs'], 2, 'nmod:poss') = H, n(dog, 0, root, D), propre(en, [H, D], En).
montage(chaque, 'F9FD_chaque', classe, [En]) :-
    w(each, each, 'DET', ['PronType'='Tot'], 2, det) = E, n(dog, 0, root, D), propre(en, [E, D], En).
montage(exemple, 'F9FD_exemple', classe, [En]) :-
    n(birds, bird, 0, root, B), ponct(',', 5, P), w('e.g.', 'e.g.', 'ADV', [], 5, advmod) = E, art(an, 5, A), n(eagle, 1, appos, Ea),
    propre(en, [B, P, E, A, Ea], En).
montage(frequence, 'F9FD_freq', classe, [En]) :-
    n(dog, 0, root, D), w(often, often, 'ADV', [], 3, advmod) = O, w(barking, bark, 'VERB', ['VerbForm'='Ger'], 1, acl) = B,
    propre(en, [D, O, B], En).
montage(metalangage_en_tete_d_aspect, 'F9FD_meta', classe, [En, As]) :-
    n(animals, animal, 0, root, An), propre(en, [An], En), aj(other, 2, O), n(dogs, dog, 0, root, D), aspect(en, 2, [O, D], As).
montage(metalangage_hors_tete, 'F9FD_metaneg', classe, [En]) :-
    n(dogs, dog, 0, root, D), aj(other, 1, O), propre(en, [D, O], En).
montage(negation_particule, 'F9FD_negp', classe, [En]) :-
    art(a, 2, A), n(dog, 0, root, D), w(not, not, 'PART', ['Polarity'='Neg'], 4, advmod) = Nt, aj(black, 2, B),
    propre(en, [A, D, Nt, B], En).
montage(negation_determinant, 'F9FD_negd', classe, [En]) :-
    w(no, no, 'DET', ['Polarity'='Neg', 'PronType'='Neg'], 2, det) = No, n(dog, 0, root, D), propre(en, [No, D], En).
montage(noir, 'F9FD_noir', classe, [En]) :- aj(black, 2, B), n(dog, 0, root, D), propre(en, [B, D], En).

% implique_par_la_personne : l'aspect d'une notation dont le gabarit de personnes dit « male saints »
saints_males(N, Mots2, [En, As]) :-
    fd_notation_gabarit(N, _), n(penitence, 0, root, Pn), propre(en, [Pn], En), aspect(en, 2, Mots2, As).
fd_notation_gabarit('F9FDS(PAUL)1', 'F9FDS(...)').
fd_notation_gabarit('F9FDS(PAUL)2', 'F9FDS(...)').
fd_notation_gabarit('F9FDS(PAUL)3', 'F9FDS(...)').
montage(gabarit_saints, 'F9FDS(...)', classe, [En]) :-
    aj(male, 2, M), n(saints, saint, 0, root, S), propre(en, [M, S], En).
montage(implique, 'F9FDS(PAUL)1', classe, Ps) :-
    aj(male, 2, M), n(saint, 0, root, S), ponct(',', 4, P), n(dove, 2, appos, D), saints_males('F9FDS(PAUL)1', [M, S, P, D], Ps).
montage(implique_neg, 'F9FDS(PAUL)2', classe, Ps) :-
    aj(male, 2, M), n(saint, 0, root, S), ponct(',', 5, P),
    w(each, each, 'DET', ['PronType'='Tot'], 5, det) = E, n(dove, 2, appos, D), saints_males('F9FDS(PAUL)2', [M, S, P, E, D], Ps).
montage(implique_lim, 'F9FDS(PAUL)3', classe, Ps) :-
    aj(male, 2, M), n(saint, 0, root, S), saints_males('F9FDS(PAUL)3', [M, S], Ps).

montage(lettre_doublee, 'F9FD_lettre', classe, [En, As]) :-
    n(letters, letter, 0, root, L), propre(en, [L], En), pn('AA', 0, root, AA), aspect(en, 2, [AA], As).
montage(lettre_simple, 'F9FD_lettreneg', classe, [En, As]) :-
    n(letters, letter, 0, root, L), propre(en, [L], En), pn('Ox', 0, root, Ox), aspect(en, 2, [Ox], As).

% DEG (§ 13 ; FCR v0.9)
degre(F, Lm, Deg, En) :- w(F, Lm, 'ADJ', ['Degree'=Deg], 2, amod) = A, n(man, 0, root, M), propre(en, [A, M], En).
montage(comparatif, 'F9FD_deg1', classe, [En]) :- degre(taller, tall, 'Cmp', En).
montage(comparatif_egal_au_lemme, 'F9FD_deg2', classe, [En]) :- degre(further, further, 'Cmp', En).
montage(superlatif, 'F9FD_deg3', classe, [En]) :- degre(tallest, tall, 'Sup', En).

% D3 : « St » d'un nom porté
eglise(Titre, En) :-
    n(church, 0, root, Ch), ad(of, 4, Of), pn('Peter', 1, nmod, Pe),
    propre(en, [Ch, Of, w(Titre, Titre, 'PROPN', [], 4, compound), Pe], En).
montage(d3, 'F9FD_d3', classe, [En]) :- eglise('St', En).
montage(d3_neg, 'F9FD_d3neg', classe, [En]) :-
    w(each, each, 'DET', ['PronType'='Tot'], 2, det) = E, n(church, 0, root, Ch), ad(of, 5, Of), pn('Peter', 2, nmod, Pe),
    propre(en, [E, Ch, Of, w('St', 'St', 'PROPN', [], 5, compound), Pe], En).
montage(d3_lim, 'F9FD_d3lim', classe, [En]) :- eglise('St.', En).

% --- Parenthèses (FDEF-5) ---------------------------------------------------------------------------------------------------------
lettre_avec(Marques, En) :- n(letter, 0, root, L), marquee(en, Marques, [L], En).
montage(parenthese, 'F9FD_par', classe, [En]) :- lettre_avec([facultatif("doctrine on")], En).
montage(parenthese_portee, 'F9FD_parneg', classe, [En]) :- lettre_avec([facultatif("female")], En).
montage(parenthese_non_exigee, 'F9FD_parlim', classe, [En]) :- lettre_avec([renvoi, variante("Bustum")], En).

% --- Exclusion, résiduel, contexte (FDEF-4) ---------------------------------------------------------------------------------------
prophetes(Marques, En) :- n(prophets, prophet, 0, root, P), marquee(en, Marques, [P], En).
montage(exclusion, 'F9FD_excl', classe, [En]) :- prophetes([exclusion("not in biblical context")], En).
montage(residuel, 'F9FD_resid', classe, [En]) :- prophetes([residuel], En).
montage(sans_marque, 'F9FD_sansm', classe, [En]) :- prophetes([], En).
montage(contexte, 'F9FD_ctx', classe, [En]) :-
    n(tools, tool, 0, root, T), ponct(':', 3, P), n(hammer, 1, appos, H), propre(en, [T, P, H], En).
montage(contexte_absent, 'F9FD_ctxneg', classe, [En]) :- n(hammer, 0, root, H), propre(en, [H], En).
montage(contexte_sans_mot_plein, 'F9FD_ctxlim', classe, [En]) :-
    ad(of, 4, O), art(the, 4, T), ponct(':', 4, P), n(hammer, 0, root, H), propre(en, [O, T, P, H], En).

% --- Individus, récits, genres, héritage (§ 6) ------------------------------------------------------------------------------------
jean(En, Fr) :-
    pn('John', 0, root, J), ponct(',', 4, P), art(the, 4, T), n(bishop, 1, appos, B), propre(en, [J, P, T, B], En),
    pn('Jean', 0, root, Jf), propre(fr, [Jf], Fr).
montage(individu, 'F9FDI(JOHN)', individu, [En, Fr]) :- jean(En, Fr).
montage(individu_avec_aspect, 'F9FDJ(JOHN)', individu, [En, Fr, As]) :- jean(En, Fr), n(death, 0, root, D), aspect(en, 2, [D], As).
montage(individu_avec_exclusion, 'F9FDK(JOHN)', individu, [En]) :-
    pn('John', 0, root, J), marquee(en, [exclusion("not the evangelist")], [J], En).
montage(recit, 'F9FDR(JOHN)', recit, [En, Fr]) :- jean(En, Fr).

portrait(Forme, En) :- w(Forme, portrait, 'NOUN', [], 0, root) = P, propre(en, [P], En).
montage(genre_avec_sujet, 'F9FD_genre', genre, [En]) :-
    n(portrait, 0, root, P), ad(of, 4, O), art(a, 4, A), n(woman, 1, nmod, W), propre(en, [P, O, A, W], En).
montage(genre_seul, 'F9FD_genreneg', genre, [En]) :- portrait(portrait, En).
montage(genre_pluriel, 'F9FD_genrelim', genre, [En]) :- portrait(portraits, En).

montage(eneas, 'F9FDE(ENEAS)', individu, [En]) :- pn('Eneas', 0, root, E), propre(en, [E], En).
montage(heritage, 'F9FDH(TORCH)', attribut, [En]) :- attributs_de_venus(En).
montage(ancetre_classe, 'F9FD_classe', classe, [En]) :- n(animals, animal, 0, root, A), propre(en, [A], En).
montage(heritage_sans_personne, 'F9FDL(TORCH)', attribut, [En]) :- attributs_de_venus(En).
fd_ancetre_de_montage('F9FDH(TORCH)', 'F9FDE(ENEAS)').
fd_ancetre_de_montage('F9FDL(TORCH)', 'F9FD_classe').

% --- FDEF-6 : statuts -------------------------------------------------------------------------------------------------------------
oiseau_mort(En) :- aj(dead, 2, D), n(bird, 0, root, B), propre(en, [D, B], En).
montage(rubrique, 'F9FD_rubrique', rubrique, [En]) :- oiseau_mort(En).
montage(cle, 'F9FD(+1)', classe, [En]) :- oiseau_mort(En).
montage(invalide, 'F9FD_invalide', classe, [En]) :- oiseau_mort(En).
montage(deja_partielle, 'F9FD_dejap', classe, [En]) :- oiseau_mort(En).
montage(deja_partielle_complete, 'F9FD_dejac', classe, [En]) :- n(bird, 0, root, B), propre(en, [B], En).
% --- § 14, FDEF-8 : notice d'un individu ou d'un récit (phrases inventées) -------------------------------------------------------
montage(notice_article, 'F9FDM(ENEAS)', individu, [En]) :- art(the, 2, T), pn('Eneas', 0, root, E), ponct('.', 2, P), propre(en, [T, E, P], En).
montage(notice_sous_individu, 'F9FDE(ENEAS)1', individu, [En]) :-
    pn('Eneas', 0, root, E), w(fleeing, flee, 'VERB', ['VerbForm'='Ger'], 1, acl) = F, pn('Troy', 2, obj, Tr), propre(en, [E, F, Tr], En).
fd_ancetre_de_montage('F9FDE(ENEAS)1', 'F9FDE(ENEAS)').
montage(notice_aspect_seul, 'F9FDN(JOHN)', individu, [En, As]) :-
    pn('John', 0, root, J), propre(en, [J], En),
    n(death, 0, root, D), w(each, each, 'DET', ['PronType'='Tot'], 1, det) = Ea, aspect(en, 2, [D, Ea], As).
% --- § 14, FDEF-9 : le nom d'un autre référent ---------------------------------------------------------------------------------------
couple(En, Fa, Conj, Fb) :- pn(Fa, 0, root, A), cc(Conj, 3, C), pn(Fb, 1, conj, B), propre(en, [A, C, B], En).
montage(membre_seul, 'F9FDC(ORPHEUS & EURYDICE)', individu, [En]) :- pn('Orpheus', 0, root, O), propre(en, [O], En).
montage(membre_et_esperluette, 'F9FDC(CASTOR & POLLUX)', individu, [En]) :- couple(En, 'Castor', and, 'Pollux').
montage(membre_and, 'F9FDC(FAUNUS AND FAUNA)', individu, [En]) :- couple(En, 'Faunus', and, 'Fauna').
montage(membre_et, 'F9FDC(BAUCIS ET PHILEMON)', individu, [En]) :- couple(En, 'Baucis', and, 'Philemon').
montage(membre_recit, 'F9FDR(PYRAMUS & THISBE)', recit, [En]) :- pn('Thisbe', 0, root, T), propre(en, [T], En).
montage(groupe_numeral, 'F9FDN(HORATII, THREE)', individu, [En]) :-
    w(three, three, 'NUM', ['NumType'='Card'], 2, nummod) = Tr, pn('Horatii', 0, root, H), propre(en, [Tr, H], En).
montage(possesseur, 'F9FDP(NIOBE\'S DAUGHTERS)', recit, [En]) :-
    n(daughters, daughter, 0, root, D), ad(of, 3, O), pn('Niobe', 1, nmod, Ni), propre(en, [D, O, Ni], En).
montage(epithete_omise, 'F9FDE(CATO THE YOUNGER)', individu, [En]) :- pn('Cato', 0, root, C), propre(en, [C], En).
montage(titre_omis, 'F9FDE(KING ARTHUR)', individu, [En]) :- pn('Arthur', 0, root, A), propre(en, [A], En).
% « and » à l'intérieur d'un mot n'est pas une coordination
montage(lettres_and, 'F9FDE(ALEXANDER THE GREAT)', individu, [En]) :- pn('Alexander', 0, root, A), propre(en, [A], En).
% --- § 14, FDEF-10 : « other » comme « autre » ---------------------------------------------------------------------------------------
montage(altere_adj, 'F9FD_alt1', classe, [En, Fr]) :-
    n(woman, 0, root, W), ad(with, 4, Wi), aj(other, 4, O), n(child, 1, nmod, C), propre(en, [W, Wi, O, C], En),
    n(femme, 0, root, F), ad(avec, 4, Av), aj(autre, 4, Au), n(enfant, 1, nmod, E), propre(fr, [F, Av, Au, E], Fr).
montage(altere_det, 'F9FD_alt2', classe, [En, Fr]) :-
    n(man, 0, root, M), ad(with, 4, Wi), w(another, another, 'DET', ['PronType'='Ind'], 4, det) = An, n(dog, 1, nmod, D),
    propre(en, [M, Wi, An, D], En),
    n(homme, 0, root, H), ad(avec, 5, Av), art(un, 5, Un), w(autre, autre, 'ADJ', [], 5, amod) = Au, n(chien, 1, nmod, Ch),
    propre(fr, [H, Av, Un, Au, Ch], Fr).
montage(altere_article, 'F9FD_alt5', classe, [En, Fr]) :-
    art(the, 3, T), aj(other, 3, O), n(dogs, dog, 0, root, D), propre(en, [T, O, D], En),
    art(les, 3, L), aj(autres, 3, Au), n(chiens, chien, 0, root, C), propre(fr, [L, Au, C], Fr).
montage(altere_absent, 'F9FD_alt3', classe, [En, Fr]) :-
    n(woman, 0, root, W), ad(with, 3, Wi), n(child, 1, nmod, C), propre(en, [W, Wi, C], En),
    n(femme, 0, root, F), ad(avec, 3, Av), n(enfant, 1, nmod, E), propre(fr, [F, Av, E], Fr).
montage(altere_en_tete, 'F9FD_alt4', classe, [En, Fr, As, AsFr]) :-
    n(animals, animal, 0, root, An), propre(en, [An], En), n(animaux, animal, 0, root, Ax), propre(fr, [Ax], Fr),
    aj(other, 2, O), n(dogs, dog, 0, root, D), aspect(en, 2, [O, D], As),
    aj(autres, 2, Au), n(chiens, chien, 0, root, Ch), aspect(fr, 2, [Au, Ch], AsFr).
fd_statut_de_montage('F9FD_invalide', invalide, [alternative_vide]).
fd_statut_de_montage('F9FD_dejap', partielle, [x_avant, y_avant]).
fd_statut_de_montage('F9FD_dejac', partielle, [x_avant, y_avant]).

% ================================================================================================================================
% Les doublures (sans base)
% ================================================================================================================================

poser(Tete, Corps) :-
    strip_module(Tete, M, T), functor(T, F, A),
    wrap_predicate(M:T, fdef, Vrai, user:fd_corps(Corps, Vrai)),
    assertz(fd_doublure_posee(M:F/A)).
fd_corps(Corps, Vrai) :- ( Corps == vrai -> true ; call(Corps, Vrai) ).

doublures_communes :-
    dynamic([wordnet:s/6, wordnet:exc/3, wordnet:lexfile/2, wordnet:hyp/2, wordnet:ins/2, ressources:wolf/2, iconclass:mot_cle/3,
             iconclass:libelle/3]),
    poser(sujets:morphologie_exigee, vrai),
    assertz(morphologie:lemmes(_, _, []), R1), assertz((morphologie:tous_lemmes(W, Ws) :- Ws = [W]), R2),
    assertz(fd_doublure_posee(clause(R1))), assertz(fd_doublure_posee(clause(R2))),
    poser(definitions:type_libelle(N, T), d_type(N, T)),
    poser(arbre:ancetre(N2, A), d_ancetre(N2, A)),
    poser(libelles_iconclass:gabarit_ou_soi(N3, G), d_gabarit_ou_soi(N3, G)),
    poser(libelles_iconclass:gabarit_de_personnes(N4), d_gabarit_de_personnes(N4)).
d_type(N, T, Vrai) :- ( fd_type(N, T0) -> T = T0 ; call(Vrai) ).
d_ancetre(N, A, _) :- fd_ancetre(N, A).
d_gabarit_ou_soi(N, G, _) :- ( fd_gabarit(N, G0) -> G = G0 ; G = N ).
d_gabarit_de_personnes(N, _) :- ( fd_gabarit(N, _) ; fd_gabarit(_, N) ), !.

doublures_retirees :-
    forall(retract(fd_doublure_posee(P)),
           (   P = clause(R) -> erase(R) ; ignore(unwrap_predicate(P, fdef)) )),
    abolish_all_tables.

% les doublures du processus de la commande
fd_installer_commande :-
    poser(oedipamaas:charger_base(_), vrai),
    doublures_communes,
    poser(compilation:sens_de_mot(_, _, _, S, O), d_sens(S, O)),
    poser(empreinte_code:controler_coordination_du_produit(_, _), vrai),
    poser(empreinte_code:ecrire_empreinte_du_programme(_, _, _, _), vrai),
    poser(requetes_iconclass:compiler(N, L, C), d_compiler(N, L, C)),
    poser(compilation:statut(N5, _, _, St, Rs), d_statut(N5, St, Rs)),
    ( ( fd_injection(_, _) ; fd_injection_texte(_, _) ) -> installer_injections ; true ).
d_sens([], [], _).
d_statut(N, St, Rs, Vrai) :- ( fd_statut_force(N, St0, Rs0) -> St = St0, Rs = Rs0 ; call(Vrai) ).
d_compiler(N, L, C, _) :-
    ( fd_mode_requete(M) -> true ; M = non_prise ),
    requete_de_mode(M, N, L, C).
requete_de_mode(non_prise, N, L, compilation(N, L, classe, aucune, aucune, non_prise_en_charge, [pas_de_lecture], classe-aucune)).
requete_de_mode(compilee_vide, N, L, compilation(N, L, classe, requete(N, et([])), requete(N, et([])), compilee, [], classe-union)).
requete_de_mode(echec_absorbe, N, L, compilation(N, L, classe, aucune, aucune, invalide, [echec], classe-aucune)).
requete_de_mode(autre_requete, N, L, compilation(N, L, classe, requete(N, F), requete(N, F), compilee, [], classe-union)) :-
    F = et([type(v(e_1_1), zorglub), type(v(e_1_2), bidule), relation(v(e_1_1), with, v(e_1_2))]).

% --- FDEF-7 : les injections ------------------------------------------------------------------------------------------------------
installer_injections :-
    (   current_predicate(definitions:definition_tracee/4)
    ->  wrap_predicate(definitions:definition_tracee(N, L, D, T), fdef_inj, Vrai, user:inj_trace(N, L, D, T, Vrai)) ; true ),
    wrap_predicate(interpretation:interpreter(Tx, _, _, _, _, _, _, _), fdef_inj, V2, user:inj_lecteur(Tx, V2)),
    wrap_predicate(fidelite:union_non_resolue(N3, _, _, _), fdef_inj, V3, user:inj_n(N3, c1_leve, V3)),
    wrap_predicate(fidelite:marques_non_representees(N4, _, _), fdef_inj, V4, user:inj_n(N4, c6_leve, V4)),
    wrap_predicate(fidelite:contexte_coupe(_, Ws, _), fdef_inj, V5, user:inj_mots(Ws, c5_leve, V5)),
    (   current_predicate(bilan_mots:bilan_par_couverture/5)
    ->  wrap_predicate(bilan_mots:bilan_par_couverture(_, _, Ph, _, _), fdef_inj, V6, user:inj_bilan(Ph, V6)) ; true ).

marque(K) :- format(user_error, "FD_INJECTION ~w~n", [K]).
inj_trace(N, _, D, T, Vrai) :-
    (   fd_injection(N, Mode), memberchk(Mode, [trace_tronquee, trace_ajoutee, trace_mot_change, definition_alteree])
    ->  copy_term(Vrai-D-T, Vrai2-D2-T2), call(Vrai2), marque(N-Mode), alterer(Mode, D2, T2, D, T)
    ;   call(Vrai) ).
alterer(trace_tronquee, D, T0, D, T) :- append(T, [_], T0).
alterer(trace_ajoutee, D, T0, D, T) :- T0 = [u(G, A, _, O)|_], append(T0, [u(G, A, mot(intrus), O)], T).
alterer(trace_mot_change, D, [u(G, A, _, O)|T], D, [u(G, A, mot(intrus), O)|T]).
alterer(definition_alteree, def(Ty, [un_de([[_|U]|As])|Gs], C, Cs, Ms), T,
        def(Ty, [un_de([[mot(intrus)|U]|As])|Gs], C, Cs, Ms), T).
texte_injecte(Tx, Cle, Mode) :- fd_injection_texte(Cle, Mode), ( atom(Tx) ; string(Tx) ), sub_atom(Tx, _, _, _, Cle), !.
inj_lecteur(Tx, Vrai) :-
    (   texte_injecte(Tx, Cle, Mode), memberchk(Mode, [lecteur_echoue, lecteur_leve, lecteur_ressource])
    ->  marque(Cle-Mode), agir(Mode)
    ;   call(Vrai) ).
agir(lecteur_echoue) :- fail.
agir(lecteur_leve) :- throw(error(panne_du_lecteur, context(fd/0, injectee))).
agir(lecteur_ressource) :- throw(error(resource_error(memory), context(fd/0, injectee))).
inj_n(N, Mode, Vrai) :-
    ( fd_injection(N, Mode) -> marque(N-Mode), throw(error(panne_du_detecteur, context(fd/0, injectee))) ; call(Vrai) ).
formes_de_mots(Ms, Fs) :- findall(F, member(mot(_, F, _, _, _, _, _, _, _), Ms), Fs).
inj_mots(Ws, Mode, Vrai) :-
    (   formes_de_mots(Ws, Fs), fd_injection_texte(Cle, Mode), memberchk(Cle, Fs)
    ->  marque(Cle-Mode), throw(error(panne_du_detecteur, context(fd/0, injectee)))
    ;   call(Vrai) ).
inj_bilan(Ph, Vrai) :-
    (   findall(F, ( member(phrase(Ms), Ph), member(mot(_, F, _, _, _, _, _, _, _), Ms) ), Fs),
        fd_injection_texte(Cle, Mode), memberchk(Mode, [bilan_leve, bilan_echoue]), memberchk(Cle, Fs)
    ->  marque(Cle-Mode),
        ( Mode == bilan_leve -> throw(error(panne_du_bilan, context(fd/0, injectee))) ; fail )
    ;   call(Vrai) ).

% ================================================================================================================================
% La commande dans un processus à part, et la lecture de son index
% ================================================================================================================================

mots_lus(Ws, Net, Ms) :- mots_lus(Ws, 1, 0, Fs, Ms), atomic_list_concat(Fs, Net).
mots_lus([], _, _, [], []).
mots_lus([w(F, Lm, U, Tr, H, Dp)|Ws], I, Prec, [Txt|Fs], [mot(I, F, Lm, U, Tr, H, Dp, Deb, Fin)|Ms]) :-
    (   I == 1 -> Deb = 0, Txt = F ; Deb is Prec + 1, atom_concat(' ', F, Txt) ),
    atom_length(F, Len), Fin is Deb + Len, I1 is I + 1,
    mots_lus(Ws, I1, Fin, Fs, Ms).

% les parties écrites d'une liste de lignes l(N, Type, Parties)
partie_de(l(N, _, Ps), partie(N, L, R, G, Net, Ms, [phrase(Mots)])) :- member(p(L, R, G, Ms, Ws), Ps), mots_lus(Ws, Net, Mots).
lignes_des_montages(Ids, Lignes) :- findall(l(N, T, Ps), ( montage(Id, N, T, Ps), memberchk(Id, Ids) ), Lignes).

ecrire_termes(F, Termes) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
        ( format(S, ":- encoding(utf8).~n", []), forall(member(T, Termes), ( write_canonical(S, T), format(S, ".~n", []) )) ),
        close(S)).
lire_termes(F, Ts) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_flux(S, Ts), close(S)).
lire_flux(S, Ts) :-
    read_term(S, T, []),
    (   T == end_of_file -> Ts = [] ; T = (:- _) -> lire_flux(S, Ts) ; Ts = [T|R], lire_flux(S, R) ).

racine(R) :- fd_dossier(D), atom_concat(D, '/../..', R0), absolute_file_name(R0, R).

% commande(+Lignes, +Faits, -r(Code, Erreur, Texte, Termes))
commande(Lignes, Faits, r(Code, Err, Texte, Termes)) :-
    tmp_file(fdef, D), make_directory(D),
    setup_call_cleanup(true,
        (   findall(P, ( member(L, Lignes), partie_de(L, P) ), Parties),
            directory_file_path(D, 'libelles_lus.pl', Lus), ecrire_termes(Lus, [(:- module(libelles_lus, [partie/7]))|Parties]),
            directory_file_path(D, 'ressources.pl', Res), ecrire_termes(Res, []), qcompile(Res),
            fd_dossier(Dt), directory_file_path(Dt, 'test_fidelite_definitions.pl', Ici),
            findall((:- assertz(fd_type(N, T))), member(l(N, T, _), Lignes), Types),
            findall((:- assertz(Fait)), member(Fait, Faits), Autres),
            directory_file_path(D, 'doublures.pl', Doublures),
            append([[(:- ensure_loaded(Ici))], Types, Autres, [(:- fd_installer_commande)]], Corps),
            ecrire_termes(Doublures, Corps),
            racine(Racine), directory_file_path(Racine, 'outils/definitions/compiler_definitions.pl', Prog),
            lancer_swipl(D, [Doublures, Prog, '--', D], Code, Err),
            directory_file_path(D, 'definitions_index.pl', Index),
            (   exists_file(Index) -> read_file_to_string(Index, Texte, [encoding(utf8)]), lire_termes(Index, Termes)
            ;   Texte = absent, Termes = [] )
        ),
        delete_directory_and_contents(D)).

lancer_swipl(D, Args, Code, Err) :-
    directory_file_path(D, 'erreur.txt', FErr),
    setup_call_cleanup(
        open(FErr, write, SE, [encoding(utf8)]),
        ( process_create(path(swipl), Args, [stdin(null), stdout(null), stderr(stream(SE)), process(P),
                                             environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8'])]),
          process_wait(P, Statut, []) ),
        close(SE)),
    ( Statut = exit(Code) -> true ; Code = Statut ),
    read_file_to_string(FErr, Err, [encoding(utf8)]).

faits_des_montages(Faits) :-
    findall(fd_ancetre(N, A), fd_ancetre_de_montage(N, A), F1),
    findall(fd_gabarit(N2, G), fd_notation_gabarit(N2, G), F2),
    findall(fd_statut_force(N3, S, R), fd_statut_de_montage(N3, S, R), F3),
    append([F1, F2, F3], Faits).

% tous les montages, compilés une fois par mode de requête (Passe distingue deux constructions pour I7)
resultat(Mode, Passe, R) :- fd_resultat(Mode-Passe, R), !.
resultat(Mode, Passe, R) :-
    findall(l(N, T, Ps), montage(_, N, T, Ps), Lignes),
    faits_des_montages(F0),
    commande(Lignes, [fd_mode_requete(Mode)|F0], R),
    assertz(fd_resultat(Mode-Passe, R)).
resultat(R) :- resultat(non_prise, 1, R).

% exiger que la commande ait écrit un index
index_ecrit(r(Code, Err, Texte, Termes), Termes) :-
    (   Code == 0, Texte \== absent -> true
    ;   format(user_error, "~n  compiler_definitions.pl : code ~w~n~s~n", [Code, Err]), fail ).

% ligne(+Termes, +N, +L, -ligne(Statut, Raisons, Lexique, Structure)) ; Lexique = absente sans fait fidelite/4
ligne(Termes, N, L, ligne(St, Rs, Lx, Sx)) :-
    (   member(statut(N, L, St, Rs), Termes) -> true
    ;   format(user_error, "~n  ~w ~w : aucun statut ecrit~n", [N, L]), fail ),
    findall(A-B, member(fidelite(N, L, A, B), Termes), Fs),
    ( Fs = [Lx-Sx] -> true ; Fs == [] -> Lx = absente, Sx = absente
    ; format(user_error, "~n  ~w ~w : plusieurs faits fidelite/4~n", [N, L]), fail ).
definition_ecrite(Termes, N, L, D) :- member(definition(N, L, D), Termes), !.

% ================================================================================================================================
% Les attendus
% ================================================================================================================================

raisons(Lx, Sx, Rs) :- raisons_de_facette(Lx, A), raisons_de_facette(Sx, B), append(A, B, Rs).
mots_perdus(F, Ms) :- raisons_de_facette(F, Rs), findall(A, ( member(mot_non_porte(M0), Rs), member(M, M0), forme(M, A) ), Ms0), msort(Ms0, Ms).
liens(F, Ls) :- raisons_de_facette(F, Rs), findall(Lk, ( member(lien_non_porte(L0), Rs), member(Lk, L0) ), Ls).
lien_entre(Sx, Niveau, A, B) :-
    liens(Sx, Ls), member(Lk, Ls), lien_de(Lk, Niveau, X, Y),
    ( nom_correspond(A, X), nom_correspond(B, Y) -> true ; nom_correspond(B, X), nom_correspond(A, Y) ).
% le lien d'une unité A avec une autre, quelconque, B
lien_avec(Sx, Niveau, A, B) :-
    liens(Sx, Ls), member(Lk, Ls), lien_de(Lk, Niveau, X, Y), ( nom_correspond(A, X), B = Y ; nom_correspond(A, Y), B = X ).

% sans fait fidelite/4 (Lexique = absente), tout attendu sur une facette échoue
verifie(Item, ligne(St, Rs, Lx, Sx)) :- verifie_(Item, St, Rs, Lx, Sx).
tenu(Ligne, Item) :- verifie(Item, Ligne), !.
verifie_(statut(S), S0, _, _, _) :- S0 == S.
verifie_(lex(V), _, _, Lx, _) :- Lx == V.
verifie_(str(V), _, _, _, Sx) :- Sx == V.
verifie_(lex_perdus(Fs), _, _, Lx, _) :- mots_perdus(Lx, Ms), forall(member(F, Fs), ( downcase_atom(F, G), memberchk(G, Ms) )).
verifie_(lex_exact(Fs), _, _, Lx, _) :- mots_perdus(Lx, Ms), maplist(downcase_atom, Fs, Gs0), msort(Gs0, Gs), Ms == Gs.
verifie_(lex_non(Fs), _, _, Lx, _) :-
    Lx \== absente, mots_perdus(Lx, Ms), forall(member(F, Fs), ( downcase_atom(F, G), \+ memberchk(G, Ms) )).
verifie_(niee(Us), _, _, Lx, Sx) :-
    raisons(Lx, Sx, Rs), findall(A, ( member(unite_niee_exigee(U0), Rs), member(U, U0), nom_d_unite(U, A) ), As),
    forall(member(U1, Us), memberchk(U1, As)).
verifie_(pas_niee, _, _, Lx, Sx) :- Lx \== absente, raisons(Lx, Sx, Rs), \+ memberchk(unite_niee_exigee(_), Rs).
verifie_(lien(A, B), _, _, _, Sx) :- once(lien_entre(Sx, _, A, B)).
verifie_(lien_niveau(Nv, A, B), _, _, _, Sx) :- once(lien_entre(Sx, Nv, A, B)).
verifie_(lien_de_l_unite(Nv, A), _, _, _, Sx) :- once(lien_avec(Sx, Nv, A, _)).
verifie_(pas_lien(A, B), _, _, _, Sx) :- Sx \== absente, \+ lien_entre(Sx, _, A, B).
verifie_(pas_lien_de(A), _, _, _, Sx) :- Sx \== absente, \+ lien_avec(Sx, _, A, _).
verifie_(lien_seulement(A, B), _, _, _, Sx) :- Sx \== absente, forall(lien_avec(Sx, _, A, X), nom_correspond(B, X)).
verifie_(raison(lex, R), _, _, Lx, _) :- raisons_de_facette(Lx, Rs), memberchk(R, Rs).
verifie_(raison(str_c1), _, _, _, Sx) :- raisons_de_facette(Sx, Rs), once(( member(R, Rs), raison_c1(R) )).
verifie_(pas_raison(R), _, _, Lx, Sx) :- Lx \== absente, raisons(Lx, Sx, Rs), \+ memberchk(R, Rs).
verifie_(pas_c1, _, _, _, Sx) :- Sx \== absente, raisons_de_facette(Sx, Rs), \+ ( member(R, Rs), raison_c1(R) ).
verifie_(parenthese(Fs), _, _, Lx, _) :-
    raisons_de_facette(Lx, Rs), findall(A, ( member(parenthese_non_examinee(M0), Rs), member(M, M0), forme(M, A) ), Ms),
    forall(member(F, Fs), memberchk(F, Ms)).
verifie_(pas_parenthese, _, _, Lx, Sx) :- Lx \== absente, raisons(Lx, Sx, Rs), \+ memberchk(parenthese_non_examinee(_), Rs).
verifie_(raisons_du_statut(Rs0), _, Rs, _, _) :- Rs =@= Rs0.
% § 14
verifie_(notice(Presents, Absents), _, Rs, Lx, Sx) :-
    formes_de_notice(Rs, Lx, Sx, Ms), Ms \== [],
    forall(member(P, Presents), ( forme(P, A), memberchk(A, Ms) )),
    forall(member(Q, Absents), ( forme(Q, B), \+ memberchk(B, Ms) )).
verifie_(pas_notice, _, Rs, Lx, Sx) :- Lx \== absente, formes_de_notice(Rs, Lx, Sx, []).
verifie_(nom_autre(Membres, Cle), _, Rs, Lx, Sx) :-
    autres_referents(Rs, Lx, Sx, Paires), sans_casse(Cle, C), member(K-C, Paires),
    member(M, Membres), sans_casse(M, K), !.
verifie_(pas_nom_autre, _, Rs, Lx, Sx) :- Lx \== absente, autres_referents(Rs, Lx, Sx, []).

toutes_les_raisons(Rs, Lx, Sx, Toutes) :- raisons(Lx, Sx, Fs), append(Rs, Fs, Toutes).
formes_de_notice(Rs, Lx, Sx, Ms) :-
    toutes_les_raisons(Rs, Lx, Sx, T),
    findall(A, ( member(R, T), nonvar(R), R = notice_non_examinee(F0), member(M, F0), forme(M, A) ), Ms0), sort(Ms0, Ms).
autres_referents(Rs, Lx, Sx, Paires) :-
    toutes_les_raisons(Rs, Lx, Sx, T),
    findall(K-C, ( member(R, T), nonvar(R), R = nom_d_un_autre_referent(K0, C0), sans_casse(K0, K), sans_casse(C0, C) ), P0),
    sort(P0, Paires).
sans_casse(X, A) :- forme(X, A0), sans_accents(A0, A).

% attendu(Id, Langue, Items)
attendu(cm1, en, [statut(partielle), lex_perdus([against, each, other]), lex_non([hands]), str(complet)]).
attendu(cm1, fr, [statut(partielle), lex_perdus([contre, autre, une]), lex_non([mains])]).
attendu(cm1_neg, en, [statut(compilee), lex(complet), str(complet)]).
attendu(cm1_lim, en, [statut(compilee), lex(complet), str(complet)]).
attendu(cm2, en, [statut(partielle), lex(complet), lien_niveau(proche, dead, bird)]).
attendu(cm2, fr, [statut(partielle), lex(complet), lien_niveau(proche, mort, oiseau)]).
attendu(cm2_neg, en, [statut(compilee), lex(complet), str(complet)]).
attendu(cm2_lim, en, [statut(partielle), lex(complet), lien_niveau(proche, dead, bird)]).
attendu(cm3, en, [statut(compilee), lex(complet), str(complet)]).
attendu(cm3_r_non_identifiable, en, [statut(partielle), lex(complet), lien(woman, child), lien(dead, woman)]).
attendu(cm3_lien_entre_complements, en, [statut(partielle), lex(complet), lien(dog, cat)]).
attendu(cm4, en, [statut(partielle), lex(complet), lien(three, circle), lien(concentric, circle), lien_de_l_unite(separe, trinity)]).
attendu(cm4, fr, [statut(partielle), lex(complet), lien(trois, cercle), lien(concentrique, cercle), lien_de_l_unite(separe, trinite)]).
attendu(cm4_neg, en, [statut(compilee), lex(complet), str(complet)]).
attendu(cm5, en, [pas_lien(torch, venus)]).
attendu(cm6, en, [statut(compilee), lex(complet), str(complet)]).
attendu(cm7, en, [statut(partielle), niee([shadow])]).
attendu(cm7, fr, [statut(partielle), niee([ombre])]).
attendu(cm7_scene, en, [statut(partielle), niee([shadow])]).
attendu(cm7_scene, fr, [statut(partielle), niee([ombre])]).
attendu(cm7_neg, en, [statut(compilee), pas_niee, lex(complet), str(complet)]).
attendu(cm7_lim, en, [pas_niee]).
attendu(cm8, en, [statut(compilee), lex(complet), str(complet)]).
attendu(cm8, fr, [pas_lien(soleil, lune)]).
attendu(cm8_non_reconnue, en, [statut(partielle), raison(str_c1), pas_lien(sun, moon)]).
attendu(interne, en, [statut(compilee), lex(complet), str(complet)]).
attendu(conj_adposition, en, [lex_non([near, with, and, cat]), pas_lien(dog, cat), lien_seulement(cat, man)]).
attendu(conj_sans_adposition, en, [lex_non([and, with, cat]), pas_lien(dog, cat)]).
attendu(apres, en, [statut(partielle), lex_exact([after]), str(complet)]).
attendu(locution, en, [lex(complet)]).
attendu(relatif_copule, en, [statut(partielle), lex(complet), lien(black, dog)]).
attendu(auxiliaire, en, [lex(complet)]).
attendu(completive, en, [lex(complet)]).
attendu(expletif, fr, [lex(complet)]).
attendu(possessif, en, [statut(partielle), lex_exact([his])]).
attendu(chaque, en, [statut(partielle), lex_exact([each])]).
attendu(exemple, en, [statut(compilee), lex(complet), str(complet)]).
attendu(frequence, en, [lex(complet)]).
attendu(metalangage_en_tete_d_aspect, en, [lex(complet)]).
attendu(metalangage_hors_tete, en, [statut(partielle), lex_perdus([other])]).
attendu(negation_particule, en, [statut(partielle), lex_perdus([not])]).
attendu(negation_determinant, en, [statut(partielle), lex_perdus([no])]).
attendu(noir, en, [lex(complet), pas_niee]).
attendu(implique, en, [lex(complet)]).
attendu(implique_neg, en, [statut(partielle), lex_exact([each])]).
attendu(implique_lim, en, [statut(compilee), lex(complet), str(complet)]).
attendu(lettre_doublee, en, [statut(compilee), lex(complet), str(complet)]).
attendu(lettre_simple, en, [statut(partielle), lex(complet), lien_de_l_unite(separe, ox)]).
attendu(comparatif, en, [statut(partielle), lex_exact([taller])]).
attendu(comparatif_egal_au_lemme, en, [lex(complet)]).
attendu(superlatif, en, [statut(partielle), lex_exact([tallest])]).
attendu(d3, en, [lex(complet)]).
attendu(d3_neg, en, [lex_exact([each])]).
attendu(d3_lim, en, [lex(complet)]).
attendu(parenthese, en, [statut(partielle), parenthese([on])]).
attendu(parenthese_portee, en, [statut(partielle), lex(complet), pas_parenthese, lien_de_l_unite(separe, female)]).
attendu(parenthese_non_exigee, en, [statut(compilee), lex(complet), str(complet)]).
attendu(exclusion, en, [statut(partielle), raison(lex, exclusion_non_representee)]).
attendu(residuel, en, [statut(partielle), raison(lex, residuel_non_represente)]).
attendu(sans_marque, en, [statut(compilee), lex(complet), str(complet)]).
% corrigé : FDEF-4, C5 : contexte_coupe/3 est un détecteur, pas une raison ; « ses mots passent alors au reste », et la raison du reste
% est mot_non_porte (FDEF-1, point 4). La première version attendait à tort une raison contexte_coupe.
attendu(contexte, en, [statut(partielle), lex_exact([tools])]).
attendu(contexte_absent, en, [statut(compilee), lex(complet), pas_raison(contexte_coupe)]).
% limite : sans mot plein avant « : », C5 ne s'applique pas ; l'article et la ponctuation restent dispensés (FDEF-1, point 1)
attendu(contexte_sans_mot_plein, en, [lex_non([hammer, the, ':']), pas_raison(contexte_coupe)]).
% § 14, FDEF-8 (v0.1 : compilee, hors_champ(biographie)) : « bishop » reste dans la notice, la fidélité n'est pas établie
attendu(individu, en, [statut(partielle), notice([bishop], [john, the, ',']), lex_non([bishop])]).
attendu(recit, en, [statut(partielle), notice([bishop], [john, the, ',']), lex_non([bishop])]).
% la partie propre réduite au nom reste complet (bilan des mots : facette lexicale ; la facette de structure n'est pas jugée)
attendu(individu, fr, [statut(compilee), lex(complet), pas_notice]).
attendu(recit, fr, [statut(compilee), lex(complet), pas_notice]).
attendu(eneas, en, [statut(compilee), lex(complet), pas_notice]).
attendu(notice_article, en, [statut(compilee), lex(complet), pas_notice]).
% subdivision d'un individu
attendu(notice_sous_individu, en, [statut(partielle), notice([fleeing, troy], [eneas]), lex_non([fleeing, troy])]).
% FDEF-8 ne vaut que pour la partie propre : le reste d'un aspect garde mot_non_porte
attendu(notice_aspect_seul, en, [statut(partielle), lex_perdus([each]), pas_notice]).
attendu(individu_avec_aspect, en, [statut(partielle), notice([bishop], [john, death]), lex_non([bishop, john]),
                                   lien_de_l_unite(separe, death)]).
% § 14, FDEF-9
attendu(membre_seul, en, [statut(partielle), nom_autre(['ORPHEUS'], 'ORPHEUS & EURYDICE')]).
attendu(membre_et_esperluette, en, [statut(partielle), nom_autre(['CASTOR', 'POLLUX'], 'CASTOR & POLLUX')]).
attendu(membre_and, en, [statut(partielle), nom_autre(['FAUNUS', 'FAUNA'], 'FAUNUS AND FAUNA')]).
attendu(membre_et, en, [statut(partielle), nom_autre(['BAUCIS', 'PHILEMON'], 'BAUCIS ET PHILEMON')]).
attendu(membre_recit, en, [statut(partielle), nom_autre(['THISBE'], 'PYRAMUS & THISBE')]).
attendu(groupe_numeral, en, [statut(partielle), nom_autre(['HORATII'], 'HORATII, THREE')]).
attendu(possesseur, en, [statut(partielle), nom_autre(['NIOBE'], 'NIOBE\'S DAUGHTERS')]).
attendu(epithete_omise, en, [statut(compilee), lex(complet), pas_nom_autre]).
attendu(titre_omis, en, [statut(compilee), lex(complet), pas_nom_autre]).
attendu(lettres_and, en, [statut(compilee), lex(complet), pas_nom_autre]).
% § 14, FDEF-10 : même traitement dans les deux langues
attendu(altere_adj, en, [statut(partielle), lex_exact([other])]).
attendu(altere_adj, fr, [statut(partielle), lex_exact([autre])]).
attendu(altere_absent, en, [statut(compilee), lex(complet), str(complet)]).
attendu(altere_absent, fr, [statut(compilee), lex(complet), str(complet)]).
attendu(altere_en_tete, en, [lex(complet)]).
attendu(altere_en_tete, fr, [lex(complet)]).
attendu(individu_avec_exclusion, en, [statut(partielle), raison(lex, exclusion_non_representee)]).
attendu(genre_avec_sujet, en, [statut(partielle), lex(complet), lien(portrait, woman)]).
attendu(genre_seul, en, [statut(compilee), lex(complet), str(complet)]).
attendu(genre_pluriel, en, [statut(compilee), lex(complet), str(complet)]).
attendu(heritage, en, [statut(partielle), lien_de_l_unite(separe, eneas)]).
attendu(heritage_sans_personne, en, [pas_lien_de(eneas), pas_lien_de(animal), pas_lien(torch, venus)]).
attendu(rubrique, en, [statut(non_prise_en_charge), raisons_du_statut([rubrique])]).
attendu(cle, en, [statut(non_prise_en_charge), raisons_du_statut([cle])]).
attendu(invalide, en, [statut(invalide), raisons_du_statut([alternative_vide])]).

verifier_cas(Id, L) :-
    montage(Id, N, _, _), !,
    resultat(R), index_ecrit(R, Termes),
    ligne(Termes, N, L, Ligne),
    once(attendu(Id, L, Items)),
    exclude(tenu(Ligne), Items, Faux),
    (   Faux == [] -> true
    ;   ( definition_ecrite(Termes, N, L, D) -> true ; D = aucune ),
        format(user_error, "~n  ~w ~w ~w : attendus non tenus ~q~n    ligne ~q~n    definition ~q~n", [Id, N, L, Faux, Ligne, D]),
        fail ).

:- begin_tests(fdef_montages).

test(cas, [forall(attendu(Id, L, _))]) :- verifier_cas(Id, L).

% FDEF-6, § 5 : les invariants de chaque ligne compilee ou partielle de tous les montages
test(facettes_ecrites_et_statut_coherent) :-
    resultat(R), index_ecrit(R, Termes),
    findall(N-L-Faute,
            ( member(statut(N, L, St, Rs), Termes), memberchk(St, [compilee, partielle]), member(definition(N, L, _), Termes),
              ligne(Termes, N, L, ligne(St, Rs, Lx, Sx)), faute_de_ligne(N, St, Rs, Lx, Sx, Faute) ),
            Fautes),
    ( Fautes == [] -> true ; format(user_error, "~n  ~q~n", [Fautes]), fail ).
% D1 (a), I8 : une définition déjà partielle garde ses raisons en tête, et reçoit les raisons de FDEF à la fin
test(deja_partielle_recoit_les_raisons_a_la_fin) :-
    resultat(R), index_ecrit(R, Termes),
    ligne(Termes, 'F9FD_dejap', en, ligne(partielle, Rs, Lx, Sx)),
    % hors d'assertion/1, qui défait les liaisons : Suite sert ensuite
    append([x_avant, y_avant], Suite, Rs),
    raisons(Lx, Sx, Facettes),
    assertion(Suite \== []), assertion(meme_ensemble(Suite, Facettes)).
test(deja_partielle_fidele_garde_ses_seules_raisons) :-
    resultat(R), index_ecrit(R, Termes),
    ligne(Termes, 'F9FD_dejac', en, L), assertion(L == ligne(partielle, [x_avant, y_avant], complet, complet)).

:- end_tests(fdef_montages).

meme_ensemble(A, B) :- sort(A, SA), sort(B, SB), SA =@= SB.
faute_de_ligne(N, _, _, Lx, _, facette_absente) :- Lx == absente, N \== '', !.
faute_de_ligne(_, _, _, Lx, Sx, facette_mal_formee(Lx, Sx)) :- \+ ( facette_bien_formee(Lx), facette_bien_formee(Sx) ), !.
faute_de_ligne(_, compilee, _, Lx, Sx, compilee_et_incomplete(Lx, Sx)) :- ( facette_incomplete(Lx) ; facette_incomplete(Sx) ), !.
faute_de_ligne(_, partielle, Rs, Lx, Sx, raison_de_facette_absente_du_statut(R)) :-
    member(F, [Lx, Sx]), F = perte(Fs), member(R, Fs), \+ memberchk(R, Rs), !.

% ================================================================================================================================
% FDEF-0 : la trace, la définition, les occurrences
% ================================================================================================================================

:- dynamic fd_clause_montage/1.
charger_montages(Lignes) :-
    forall(( member(L, Lignes), partie_de(L, partie(N, La, R, G, Net, Ms, Ph)) ),
           ( assertz(libelles_lus:partie(N, La, R, G, Net, Ms, Ph), Ref), assertz(fd_clause_montage(Ref)) )).
decharger_montages :- forall(retract(fd_clause_montage(R)), erase(R)).

preparer_en_processus :-
    findall(l(N, T, Ps), montage(_, N, T, Ps), Lignes),
    preparer_en_processus(Lignes).
preparer_en_processus(Lignes) :-
    doublures_communes,
    forall(member(l(N, T, _), Lignes), assertz(fd_type(N, T))),
    forall(fd_ancetre_de_montage(N1, A), assertz(fd_ancetre(N1, A))),
    forall(fd_notation_gabarit(N2, G), assertz(fd_gabarit(N2, G))),
    charger_montages(Lignes),
    abolish_all_tables.
nettoyer_en_processus :-
    retractall(fd_type(_, _)), retractall(fd_ancetre(_, _)), retractall(fd_gabarit(_, _)),
    decharger_montages, doublures_retirees.

% la définition que la trace redonne : les groupes, les alternatives et les unités, dans un ordre canonique (numérotation libre)
exige_de_la_trace(Trace, Groupes) :-
    findall((G-A)-U, member(u(G, A, U, _), Trace), Ps0), keysort(Ps0, Ps1), group_pairs_by_key(Ps1, ParAlt0),
    findall(G2-Us, ( member((G2-_)-Us0, ParAlt0), msort(Us0, Us) ), ParG0), keysort(ParG0, ParG), group_pairs_by_key(ParG, ParGroupe),
    findall(As, ( member(_-As0, ParGroupe), msort(As0, As) ), Groupes).
exige_canonique(def(_, Ex, _, _, _), Groupes) :-
    findall(As, ( member(un_de(As0), Ex), findall(A, ( member(A0, As0), msort(A0, A) ), As1), msort(As1, As) ), Groupes).
trace_egale_definition(D, T) :- exige_de_la_trace(T, G1), exige_canonique(D, G2), msort(G1, S1), msort(G2, S2), S1 == S2.

% les lignes (N, L) des montages dont definition/3 réussit
avec_definition(N, L, D) :-
    montage(_, N, _, Ps), setof(La, R^G^M^W^member(p(La, R, G, M, W), Ps), Ls), member(L, Ls),
    libelles_lus:partie(N, L, 1, _, _, _, _), definitions:definition(N, L, D).

% le mot d'une unité est-il l'un de ceux de ses occurrences (forme ou lemme, sans casse) ?
occurrence_porte(N, L, Os, U) :-
    nom_d_unite(U, Nom), atomic_list_concat(Morceaux, ' ', Nom),
    forall(member(M, Morceaux),
           ( member(o(R, P, I), Os), libelles_lus:partie(N, L, R, _, _, _, Ph), nth1(P, Ph, phrase(Ms)),
             memberchk(mot(I, F, Lm, _, _, _, _, _, _), Ms),
             ( ( X = F ; X = Lm ), downcase_atom(X, X1), sans_accents(X1, M1), sans_accents(M, M1) -> true ) )), !.

:- begin_tests(fdef0_trace, [setup(preparer_en_processus), cleanup(nettoyer_en_processus)]).

test(definition_tracee_rend_la_definition_et_une_trace_egale) :-
    findall(N-L-D, avec_definition(N, L, D), Lignes), assertion(Lignes \== []),
    findall(N-L-Faute,
            ( member(N-L-D, Lignes), faute_de_trace(N, L, D, Faute) ), Fautes),
    ( Fautes == [] -> true ; format(user_error, "~n  ~q~n", [Fautes]), fail ).
% les unités de la partie propre et des aspects portent des occurrences ; aucune occurrence n'est inventée
test(occurrences_d_origine) :-
    findall(f(N, L, U, Os),
            ( avec_definition(N, L, _), definitions:definition_tracee(N, L, _, T), member(u(_, _, U, O), T),
              occurrences_d_origine(O, Os), Os \== [], \+ occurrence_porte(N, L, Os, U) ),
            Fautes),
    ( Fautes == [] -> true ; format(user_error, "~n  ~q~n", [Fautes]), fail ).
test(unite_du_mot_porte_son_occurrence) :-
    definitions:definition_tracee('F9FD_cm3', en, _, T),
    assertion(( member(u(_, _, mot(woman), O1), T), occurrences_d_origine(O1, Os1), memberchk(o(1, 1, 1), Os1) )),
    assertion(( member(u(_, _, mot(child), O2), T), occurrences_d_origine(O2, Os2), memberchk(o(1, 1, 4), Os2) )).
test(unite_d_un_aspect_porte_sa_partie) :-
    definitions:definition_tracee('F9FD_lettreneg', en, _, T),
    assertion(( member(u(_, _, U, O), T), nom_d_unite(U, ox), occurrences_d_origine(O, Os), memberchk(o(2, 1, 1), Os) )).
test(unite_heritee) :-
    definitions:definition_tracee('F9FDH(TORCH)', en, _, T),
    assertion(( member(u(_, _, U, heritee), T), nom_d_unite(U, eneas) )).
test(unite_de_parenthese) :-
    definitions:definition_tracee('F9FD_parneg', en, _, T),
    assertion(( member(u(_, _, mot(female), O), T), O = parenthese(_) )).
% négatif : un mot écarté de la définition n'est dans aucune origine
test(mot_ecarte_sans_origine) :-
    definitions:definition_tracee('F9FD_cm1', en, _, T),
    assertion(\+ ( member(u(_, _, _, O), T), occurrences_d_origine(O, Os), member(o(1, 1, I), Os), I > 1 )).
% un mot repris par une ellipse garde son occurrence d'origine (« man with dog and cat » : « man » de l'alternative de « cat » est le mot 1)
test(mot_repris_par_ellipse) :-
    definitions:definition_tracee('F9FD_conjsa', en, _, T),
    findall(Os, ( member(u(_, _, mot(man), O), T), occurrences_d_origine(O, Os) ), Toutes),
    assertion(Toutes = [_, _|_]), assertion(forall(member(Os1, Toutes), Os1 == [o(1, 1, 1)])).
% cas limite : un nom en plusieurs mots porte toutes ses occurrences
test(nom_en_plusieurs_mots) :-
    definitions:definition_tracee('F9FD_interne', en, _, T),
    assertion(( member(u(_, _, nom([_|_]), O), T), occurrences_d_origine(O, Os), memberchk(o(1, 1, 1), Os), memberchk(o(1, 1, 2), Os) )).

:- end_tests(fdef0_trace).

faute_de_trace(N, L, D, Faute) :-
    (   catch(definitions:definition_tracee(N, L, D1, T), E, true)
    ->  (   nonvar(E) -> Faute = exception(E)
        ;   D1 \=@= D -> Faute = definition_differente(D1, D)
        ;   \+ trace_egale_definition(D, T) -> Faute = trace_differente(T, D) )
    ;   Faute = echec ).

% ================================================================================================================================
% FDEF-1, I3 : l'oracle indépendant du bilan lexical, et le générateur
% ================================================================================================================================

% La catégorie d'un mot d'après FDEF-1 : dispensé (fonction), porté (une occurrence dans l'origine d'une unité), marque de lien, reste.
% Les dispenses positionnelles (métalangage, exemple, contexte, personne) sont absentes du domaine généré.
dispense_par_fonction(Ms, mot(_, _, _, C, Tr, H, Dp, _, _)) :-
    (   ( C == 'PUNCT' ; Dp == punct ) -> true
    ;   memberchk('Polarity'='Neg', Tr) -> fail
    ;   C == 'DET', Dp == det, memberchk('PronType'='Art', Tr), \+ memberchk('Poss'='Yes', Tr) -> true
    ;   memberchk(Dp, [cc, aux, cop, expl]) -> true
    ;   memberchk(C, ['PRON', 'DET']), memberchk('PronType'='Rel', Tr) -> true
    ;   Dp == mark, memberchk(mot(H, _, _, _, _, _, D2, _, _), Ms), memberchk(D2, [ccomp, csubj, xcomp]) ).
marque_de_lien(Ms, Portes, mot(_, _, _, C, _, H, Dp, _, _)) :-
    ( C == 'ADP' ; Dp == case ; Dp == mark ),
    memberchk(mot(H, _, _, _, _, G, _, _, _), Ms), memberchk(H, Portes), G > 0, memberchk(G, Portes).
reste_oracle(Ms, Portes, Reste) :-
    findall(F, ( member(M, Ms), M = mot(I, F0, _, _, _, _, _, _, _),
                 \+ dispense_par_fonction(Ms, M), \+ memberchk(I, Portes), \+ marque_de_lien(Ms, Portes, M),
                 downcase_atom(F0, F) ), Rs0),
    msort(Rs0, Reste).

% la phrase générée : un nom racine, des compléments à adposition, des épithètes, des relatives, des articles, des mots que rien ne dispense
noms_g([zog, blim, quor, vash, nelt, korv, dran, plom, frib, glin]).
adjs_g([brask, trun, mell, sopp, vurt, kelm]).
preps_g([with, near, under, behind]).

% un nom g(Nom, Article, Epithete, Relative, Chaque, Parent, Prep)
generer(Ws) :-
    noms_g(Ns0), random_permutation(Ns0, [R|Ns]), adjs_g(As0), random_permutation(As0, As), preps_g(Ps0), random_permutation(Ps0, Ps),
    random_between(0, 2, Nb),
    groupes(Nb, 1, Ns, Ps, [g(R, _, 0, aucune)], Groupes0),
    avec_decorations(Groupes0, As, Groupes),
    ( random_between(1, 7, 1) -> Tete = after ; Tete = aucune ),
    ( random_between(1, 2, 1) -> Fin = point ; Fin = sans ),
    rendre(Groupes, Tete, Fin, Ws).
groupes(0, _, _, _, Acc, Acc) :- !.
groupes(K, I, [N|Ns], [P|Ps], Acc, G) :-
    random_between(1, I, Parent), I1 is I + 1, K1 is K - 1,
    append(Acc, [g(N, _, Parent, P)], Acc1), groupes(K1, I1, Ns, Ps, Acc1, G).
avec_decorations([], _, []).
avec_decorations([g(N, _, Par, P)|Gs], As0, [g(N, dec(Art, Chaque, Epi, Rel), Par, P)|Rs]) :-
    ( random_between(1, 2, 1) -> Art = oui, Chaque = non ; random_between(1, 6, 1) -> Art = non, Chaque = oui ; Art = non, Chaque = non ),
    ( random_between(1, 3, 1), As0 = [Epi|As1] -> true ; Epi = aucune, As1 = As0 ),
    ( random_between(1, 5, 1), As1 = [Rel|As2] -> true ; Rel = aucune, As2 = As1 ),
    avec_decorations(Gs, As2, Rs).

% le rendu : d'abord les places (numéros), puis les mots avec leurs têtes
rendre(Groupes, Tete, Fin, Ws) :-
    ( Tete == after -> D0 = 1 ; D0 = 0 ),
    places(Groupes, D0, Places),
    findall(W, ( Tete == after, nth1(1, Places, pl(HR, _)), ad(after, HR, W) ), W0),
    findall(Wsg, ( nth1(K, Groupes, G), nth1(K, Places, Pl), mots_du_groupe(G, Pl, Places, Wsg) ), Wss),
    append(Wss, W1),
    ( Fin == point -> Places = [pl(HR2, _)|_], ponct('.', HR2, Pt), W2 = [Pt] ; W2 = [] ),
    append([W0, W1, W2], Ws).
places([], _, []).
places([g(_, dec(Art, Chaque, Epi, Rel), Par, _)|Gs], D, [pl(H, D)|Pls]) :-
    ( Par == 0 -> NP = 0 ; NP = 1 ),
    ( Art == oui -> NA = 1 ; Chaque == oui -> NA = 1 ; NA = 0 ),
    ( Epi == aucune -> NE = 0 ; NE = 1 ),
    ( Rel == aucune -> NR = 0 ; NR = 3 ),
    H is D + NP + NA + NE + 1, D1 is H + NR, places(Gs, D1, Pls).
mots_du_groupe(g(N, dec(Art, Chaque, Epi, Rel), Par, P), pl(H, _), Places, Ws) :-
    ( Par == 0 -> Wp = [], Dep = root, G = 0 ; nth1(Par, Places, pl(G, _)), ad(P, H, Ap), Wp = [Ap], Dep = nmod ),
    ( Art == oui -> art(the, H, Wa0), Wa = [Wa0] ; Chaque == oui -> Wa = [w(each, each, 'DET', ['PronType'='Tot'], H, det)] ; Wa = [] ),
    ( Epi == aucune -> We = [] ; aj(Epi, H, We0), We = [We0] ),
    n(N, G, Dep, Wn),
    ( Rel == aucune -> Wr = []
    ;   H1 is H + 3, Wr = [w(which, which, 'PRON', ['PronType'='Rel'], H1, nsubj), w(is, be, 'AUX', [], H1, cop),
                           w(Rel, Rel, 'ADJ', [], H, 'acl:relcl')] ),
    append([Wp, Wa, We, [Wn], Wr], Ws).

graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE', T), atom_number(T, G0), integer(G0) -> G = G0
    ;   get_time(Now), G is truncate(Now * 1000) mod 1000000000 ).
graines(Gs) :- graine_variable(G), Gs = [20261231, G].

lignes_generees(G, K, Lignes) :-
    set_random(seed(G)),
    findall(l(N, classe, [p(en, 1, propre, [], Ws)]),
            ( between(1, K, I), format(atom(N), "F9FDG_~w_~w", [G, I]), generer(Ws) ), Lignes).

% les portés d'après la trace : les numéros des mots dont l'occurrence est dans une origine (partie 1, phrase 1)
portes(Trace, Is) :-
    findall(I, ( member(u(_, _, _, O), Trace), occurrences_d_origine(O, Os), member(o(1, 1, I), Os) ), Is0), sort(Is0, Is).

% les arcs de structure (FDEF-3) : de chaque mot porté à son premier ancêtre porté
premier_ancetre_porte(Ms, Portes, I, A) :-
    memberchk(mot(I, _, _, _, _, H, _, _, _), Ms), H > 0,
    ( memberchk(H, Portes) -> A = H ; premier_ancetre_porte(Ms, Portes, H, A) ).
arc(Ms, Portes, I-A) :- member(I, Portes), premier_ancetre_porte(Ms, Portes, I, A).
nom_au_mot(Ms, I, Nom) :- memberchk(mot(I, F, _, _, _, _, _, _, _), Ms), downcase_atom(F, Nom).
% un arc que rien ne peut avoir écrit : une épithète ou une relative ; un lien entre deux noms dont aucun n'est la tête principale ;
% un complément de la tête quand elle a une épithète (r non identifiable) ou quand aucun complement(r, Prép, _) n'est écrit
obligatoire(Ms, Portes, Cs, I-A) :-
    arc(Ms, Portes, I-A),
    memberchk(mot(I, _, _, C, _, _, Dp, _, _), Ms), memberchk(mot(A, _, _, _, _, HA, _, _, _), Ms),
    (   C == 'ADJ' -> true
    ;   Dp == nmod, HA > 0 -> true
    ;   Dp == nmod, member(mot(J, _, _, 'ADJ', _, A, _, _, _), Ms), memberchk(J, Portes) -> true
    ;   Dp == nmod, memberchk(mot(_, P, _, 'ADP', _, I, case, _, _), Ms), \+ memberchk(complement(r, P, _), Cs) ).

attendus_generes(N, attendu(Reste, Oblig, Arcs, Faute)) :-
    libelles_lus:partie(N, en, 1, _, _, _, [phrase(Ms)]),
    definitions:definition(N, en, D),
    definitions:definition_tracee(N, en, D1, T), !,
    ( D1 =@= D, trace_egale_definition(D, T) -> Faute = aucune ; Faute = trace ),
    portes(T, Portes),
    reste_oracle(Ms, Portes, Reste),
    D = def(_, _, _, Cs, _),
    findall(X-Y, ( arc(Ms, Portes, I-A), nom_au_mot(Ms, I, Nm1), nom_au_mot(Ms, A, Nm2), msort([Nm1, Nm2], [X, Y]) ), Arcs0),
    sort(Arcs0, Arcs),
    findall(X2-Y2, ( obligatoire(Ms, Portes, Cs, I2-A2), nom_au_mot(Ms, I2, M1), nom_au_mot(Ms, A2, M2), msort([M1, M2], [X2, Y2]) ), Ob0),
    sort(Ob0, Oblig).

% les écarts d'une ligne générée entre l'index et l'oracle
ecarts_generes(Termes, N, Ecarts) :-
    attendus_generes(N, attendu(Reste, Oblig, Arcs, Faute)),
    ligne(Termes, N, en, ligne(St, Rs, Lx, Sx)),
    findall(E, ecart(Reste, Oblig, Arcs, Faute, St, Rs, Lx, Sx, E), Ecarts).
ecart(_, _, _, trace, _, _, _, _, trace_differente_de_la_definition).
ecart(Reste, _, _, _, _, _, Lx, _, lexique(attendu(Reste), obtenu(Lx))) :-
    \+ ( Reste == [] -> Lx == complet ; Lx = perte(_), mots_perdus(Lx, Reste) ).
ecart(_, Oblig, _, _, _, _, _, Sx, lien_manque(X, Y, Sx)) :- member(X-Y, Oblig), \+ lien_entre(Sx, _, X, Y).
ecart(_, _, Arcs, _, _, _, _, Sx, lien_en_trop(X, Y)) :-
    liens(Sx, Ls), member(Lk, Ls), lien_de(Lk, _, A, B), msort([A, B], [X, Y]), \+ memberchk(X-Y, Arcs).
ecart(_, _, Arcs, _, _, _, _, Sx, structure_attendue_complete(Sx)) :- Arcs == [], Sx \== complet.
ecart(Reste, Oblig, _, _, St, _, _, _, statut(compilee)) :- St == compilee, ( Reste \== [] ; Oblig \== [] ).

generateur(G, K) :-
    format(user_error, "graine (fdef generateur) : ~w~n", [G]),
    lignes_generees(G, K, Lignes),
    commande(Lignes, [], R), index_ecrit(R, Termes),
    setup_call_cleanup(preparer_en_processus(Lignes),
        findall(N-Ws-Es,
                ( member(l(N, _, [p(_, _, _, _, Ws)]), Lignes), ecarts_generes(Termes, N, Es), Es \== [] ),
                Fautes),
        nettoyer_en_processus),
    (   Fautes == [] -> true
    ;   length(Fautes, NF), Fautes = [N1-W1-E1|_], findall(F, member(w(F, _, _, _, _, _), W1), Texte),
        format(user_error, "~n  graine ~w : ~d lignes en ecart ; premiere ~w « ~w » : ~q~n", [G, NF, N1, Texte, E1]), fail ).

:- begin_tests(fdef_generateur).

% le générateur lui-même : des restes et des arcs des deux sortes (garde de non-vacuité ; ne dépend pas de FDEF)
test(le_generateur_n_est_pas_vide) :-
    lignes_generees(20261231, 150, Lignes),
    setup_call_cleanup(preparer_en_processus(Lignes),
        findall(R-A, ( member(l(N, _, _), Lignes), libelles_lus:partie(N, en, 1, _, _, _, [phrase(Ms)]),
                       definitions:definition(N, en, def(_, Ex, _, _, _)),
                       findall(W, ( member(un_de(As), Ex), member(Al, As), member(mot(W), Al) ), Mots),
                       findall(I, ( member(mot(I, F, _, _, _, _, _, _, _), Ms), memberchk(F, Mots) ), Portes),
                       reste_oracle(Ms, Portes, R), findall(X, arc(Ms, Portes, X), A) ), L),
        nettoyer_en_processus),
    aggregate_all(count, member([_|_]-_, L), NR), aggregate_all(count, member([]-_, L), NV),
    aggregate_all(count, member(_-[_|_], L), NA), aggregate_all(count, member(_-[], L), NS),
    format(user_error, "generateur fdef : reste non vide ~d, vide ~d ; avec arcs ~d, sans ~d~n", [NR, NV, NA, NS]),
    assertion(NR > 20), assertion(NV > 20), assertion(NA > 50), assertion(NS > 10).
test(oracle_du_bilan_et_des_liens, [forall((graines(Gs), member(G, Gs)))]) :- generateur(G, 150).

:- end_tests(fdef_generateur).

% ================================================================================================================================
% § 14, FDEF-9 : préconditions des montages (la définition, qui ne change pas, admet bien le nom court) ; ne dépend pas de FDEF
% ================================================================================================================================

montage_admet('F9FDC(ORPHEUS & EURYDICE)', 'orpheus').
montage_admet('F9FDC(CASTOR & POLLUX)', 'castor').
montage_admet('F9FDC(FAUNUS AND FAUNA)', 'faunus').
montage_admet('F9FDC(BAUCIS ET PHILEMON)', 'baucis').
montage_admet('F9FDR(PYRAMUS & THISBE)', 'thisbe').
montage_admet('F9FDN(HORATII, THREE)', 'horatii').
montage_admet('F9FDP(NIOBE\'S DAUGHTERS)', 'niobe').
montage_admet('F9FDE(CATO THE YOUNGER)', 'cato').
montage_admet('F9FDE(KING ARTHUR)', 'arthur').
montage_admet('F9FDE(ALEXANDER THE GREAT)', 'alexander').

:- begin_tests(fdef9_montages, [setup(preparer_en_processus), cleanup(nettoyer_en_processus)]).

test(la_definition_admet_le_nom_court, [forall(montage_admet(N, K))]) :-
    (   definitions:definition(N, en, def(_, Ex, _, _, _)) -> true ; Ex = aucune ),
    (   is_list(Ex), member(un_de(As), Ex), member(Al, As), member(U, Al), U = nom(_), nom_d_unite(U, K) -> true
    ;   format(user_error, "~n  ~w : ~w n'est pas admis : ~q~n", [N, K, Ex]), fail ).

:- end_tests(fdef9_montages).

% ================================================================================================================================
% § 14, FDEF-10 : « other » comme « autre » : sur deux phrases parallèles, le mot anglais est perdu si et seulement si le français l'est.
% FDEF-10 vaut pour la partie propre ; en tête d'aspect, « other » / « autre » reste du métalangage dispensé. Quand la définition exige
% l'un et écarte l'autre (another / un autre), la différence est dans la définition, pas dans FDEF : on compare le traitement par FDEF.
% ================================================================================================================================
% alterite(Montage, MotAnglais, MotFrancais) : milieu de phrase (adjectif, déterminant), après un article, en tête d'aspect
alterite(altere_adj, other, autre).
alterite(altere_article, other, autres).
alterite(altere_en_tete, other, autres).

perdu(Termes, N, L, Mot, P) :-
    ligne(Termes, N, L, ligne(_, _, Lx, _)), Lx \== absente, mots_perdus(Lx, Ms), ( memberchk(Mot, Ms) -> P = oui ; P = non ).

:- begin_tests(fdef10_alterite).

test(meme_traitement_en_et_fr, [forall(alterite(Id, En, Fr))]) :-
    montage(Id, N, _, _), !,
    resultat(R), index_ecrit(R, Termes),
    perdu(Termes, N, en, En, Pe), perdu(Termes, N, fr, Fr, Pf),
    (   Pe == Pf -> true
    ;   ( definition_ecrite(Termes, N, en, De) -> true ; De = aucune ), ( definition_ecrite(Termes, N, fr, Df) -> true ; Df = aucune ),
        format(user_error, "~n  ~w : « ~w » perdu en : ~w ; « ~w » perdu fr : ~w~n    ~q~n    ~q~n", [Id, En, Pe, Fr, Pf, De, Df]), fail ).

% § 14, FDEF-10 avec FDEF-1 : ni « another » ni « autre » n'est dispensé ; celui que la définition porte est complet, celui qu'elle ne
% porte pas est nommé
test(ni_another_ni_autre_dispense, [forall(member(L-Mot, [en-another, fr-autre]))]) :-
    montage(altere_det, N, _, _), !,
    resultat(R), index_ecrit(R, Termes),
    ligne(Termes, N, L, ligne(_, _, Lx, _)),
    (   definition_ecrite(Termes, N, L, def(_, Ex, _, _, _)) -> true ; Ex = [] ),
    (   member(un_de(As), Ex), member(Al, As), member(U, Al), nom_d_unite(U, Mot) -> Porte = oui ; Porte = non ),
    (   Porte == oui, Lx == complet -> true
    ;   Porte == non, Lx \== absente, mots_perdus(Lx, Ms), memberchk(Mot, Ms) -> true
    ;   format(user_error, "~n  altere_det ~w « ~w » porte : ~w ; lexique : ~q~n", [L, Mot, Porte, Lx]), fail ).

:- end_tests(fdef10_alterite).

% ================================================================================================================================
% § 14, FDEF-8 : notices tirées au hasard ; l'attendu vient de la construction
% ================================================================================================================================
% piece(Nom, I, J, Jetons, Contenus) : jetons rattachés au nom (position 1), à partir de la position I ; J, la position suivante
piece(apposition(N), I, J, [w(',', ',', 'PUNCT', [], H, punct), w(the, the, 'DET', ['PronType'='Art'], H, det),
                             w(N, N, 'NOUN', ['Number'='Sing'], 1, appos)], [N]) :- H is I + 2, J is I + 3.
piece(appose_nu(N), I, J, [w(',', ',', 'PUNCT', [], H, punct), w(N, N, 'NOUN', ['Number'='Sing'], 1, appos)], [N]) :- H is I + 1, J is I + 2.
piece(verbe, I, J, [w(preaching, preach, 'VERB', ['VerbForm'='Ger'], 1, acl)], [preaching]) :- J is I + 1.
piece(adjectif, I, J, [w(holy, holy, 'ADJ', [], 1, amod)], [holy]) :- J is I + 1.
piece(point, I, J, [w('.', '.', 'PUNCT', [], 1, punct)], []) :- J is I + 1.
pieces([apposition(bishop), apposition(hermit), appose_nu(prophet), verbe, adjectif, point]).

assembler([], _, [], []).
assembler([P|Ps], I, Ws, Cs) :- piece(P, I, J, W, C), !, append(W, Ws1, Ws), append(C, Cs1, Cs), assembler(Ps, J, Ws1, Cs1).

notices_generees(G, K, Lignes, Attendus) :-
    set_random(seed(G)), pieces(Toutes),
    findall(l(N, T, [p(en, 1, propre, [], [w('John', 'John', 'PROPN', [], 0, root)|Ws])])-(N-Cs),
            ( between(1, K, I), format(atom(N), "F9FDN~w_~w(JOHN)", [G, I]),
              random_member(T, [individu, recit]), random_between(0, 2, Nb),
              random_permutation(Toutes, Perm), length(Choix, Nb), append(Choix, _, Perm),
              assembler(Choix, 2, Ws, Cs) ), Ps),
    pairs_keys_values(Ps, Lignes, Attendus).

notice_conforme(Termes, N-Contenus) :-
    ligne(Termes, N, en, L),
    (   Contenus == []
    ->  Items = [statut(compilee), lex(complet), pas_notice]
    ;   Items = [statut(partielle), notice(Contenus, ['John', the, ',']), lex_non(Contenus)] ),
    exclude(tenu(L), Items, []).

:- begin_tests(fdef8_generateur).

test(le_generateur_n_est_pas_vide) :-
    notices_generees(20261231, 40, _, As), include([_-C]>>(C == []), As, Vides), length(Vides, V),
    assertion(V > 5), assertion(V < 30).
test(un_reste_dans_la_notice_retire_compilee, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (fdef8, notices) : ~w~n", [G]),
    notices_generees(G, 40, Lignes, Attendus),
    commande(Lignes, [], R), index_ecrit(R, Termes),
    exclude(notice_conforme(Termes), Attendus, Fautes),
    (   Fautes == [] -> true
    ;   length(Fautes, NF), Fautes = [N1-C1|_], memberchk(l(N1, _, [p(_, _, _, _, Ws)]), Lignes),
        findall(F, member(w(F, _, _, _, _, _), Ws), Texte),
        ( ligne(Termes, N1, en, L1) -> true ; L1 = aucune ),
        format(user_error, "~n  graine ~w : ~d notices en ecart ; premiere « ~w » restes ~w : ~q~n", [G, NF, Texte, C1, L1]), fail ).

:- end_tests(fdef8_generateur).

% ================================================================================================================================
% I4, I7 : la requête n'entre pas dans FDEF ; deux constructions identiques
% ================================================================================================================================

lignes_fidelite(Termes, Ls) :-
    findall(K, ( member(fidelite(N, L, A, B), Termes), format(atom(K), "~q", [fidelite(N, L, A, B)]) ), Ls0), msort(Ls0, Ls).

:- begin_tests(fdef_independance).

test(la_requete_ne_change_pas_la_fidelite, [forall(member(Mode, [compilee_vide, echec_absorbe, autre_requete]))]) :-
    resultat(R1), index_ecrit(R1, T1), resultat(Mode, 1, R2), index_ecrit(R2, T2),
    lignes_fidelite(T1, F1), lignes_fidelite(T2, F2),
    assertion(F1 \== []),
    ( F1 == F2 -> true ; subtract(F1, F2, D1), subtract(F2, F1, D2), format(user_error, "~n  ~w : ~q~n  contre ~q~n", [Mode, D1, D2]), fail ).
% FDEF n'appelle jamais la compilation en requêtes (§ 4)
test(le_module_ne_nomme_pas_la_compilation_en_requetes) :-
    source_de_fdef(Termes),
    assertion(\+ ( member(T, Termes), sous_terme(X, T), nonvar(X), X = requetes_iconclass:G, nonvar(G), functor(G, compiler, _) )).
test(deux_constructions_memes_octets) :-
    resultat(non_prise, 1, R1), resultat(non_prise, 2, R2), index_ecrit(R1, T1), index_ecrit(R2, _),
    R1 = r(_, _, X1, _), R2 = r(_, _, X2, _), lignes_fidelite(T1, F1), assertion(F1 \== []), assertion(X1 == X2).

:- end_tests(fdef_independance).

% ================================================================================================================================
% FDEF-7 : examen impossible
% ================================================================================================================================

% injection(Id, Cle, Mode, Mots) : un montage au texte propre ; « temoin » n'a aucune injection
inj_montage(trace_tronquee, trace_tronquee, Ws) :- chien_et_chat(zzza, Ws).
inj_montage(trace_ajoutee, trace_ajoutee, Ws) :- chien_et_chat(zzzb, Ws).
inj_montage(trace_mot_change, trace_mot_change, Ws) :- chien_et_chat(zzzc, Ws).
inj_montage(definition_alteree, definition_alteree, Ws) :- chien_et_chat(zzzd, Ws).
inj_montage(lecteur_echoue, texte(zzze, lecteur_echoue), Ws) :- chien_et_chat(zzze, Ws).
inj_montage(lecteur_leve, texte(zzzf, lecteur_leve), Ws) :- chien_et_chat(zzzf, Ws).
inj_montage(bilan_leve, texte(zzzg, bilan_leve), Ws) :- chien_et_chat(zzzg, Ws).
inj_montage(bilan_echoue, texte(zzzh, bilan_echoue), Ws) :- chien_et_chat(zzzh, Ws).
inj_montage(c6_leve, c6_leve, Ws) :- chien_et_chat(zzzi, Ws).
inj_montage(c1_leve, c1_leve, [S, C, M]) :- n(zzzj, 0, root, S), cc(and, 3, C), n(moon, 1, conj, M).
inj_montage(c5_leve, texte(zzzk, c5_leve), [T, P, H]) :- n(zzzk, 0, root, T), ponct(':', 3, P), n(hammer, 1, appos, H).
inj_montage(temoin, aucune, Ws) :- chien_et_chat(zzzl, Ws).
% fidèle sans injection (« with » écrit, r identifiable)
chien_et_chat(X, [D, P, C]) :- n(X, 0, root, D), ad(with, 3, P), n(cat, 1, nmod, C).

notation_inj(Id, N) :- atom_concat('F9FDX_', Id, N).
lignes_inj(Lignes, Faits) :-
    findall(l(N, classe, [p(en, 1, propre, [], Ws)]), ( inj_montage(Id, _, Ws), notation_inj(Id, N) ), Lignes),
    findall(Fait, ( inj_montage(Id, Mode, _), fait_d_injection(Id, Mode, Fait) ), Faits).
fait_d_injection(_, texte(Cle, M), fd_injection_texte(Cle, M)) :- !.
fait_d_injection(Id, M, fd_injection(N, M)) :- M \== aucune, notation_inj(Id, N).

resultat_inj(R) :- fd_resultat(injections, R), !.
resultat_inj(R) :- lignes_inj(Lignes, Faits), commande(Lignes, Faits, R), assertz(fd_resultat(injections, R)).

% l'injection a-t-elle été atteinte ? (garde de non-vacuité)
atteinte(Err, Id) :-
    inj_montage(Id, Mode, _), ( Mode = texte(Cle, M) -> true ; notation_inj(Id, Cle), M = Mode ),
    format(string(Marque), "FD_INJECTION ~w", [Cle-M]), sub_string(Err, _, _, _, Marque), !.

verifier_impossible(Id) :-
    resultat_inj(R), index_ecrit(R, Termes), R = r(_, Err, _, _),
    notation_inj(Id, N),
    (   atteinte(Err, Id) -> true
    ;   format(user_error, "~n  FDEF-7 ~w : le point d'injection n'a pas ete atteint~n", [Id]), fail ),
    ligne(Termes, N, en, Ligne), Ligne = ligne(St, Rs, Lx, Sx),
    (   St == partielle, member(Ri, Rs), raison_impossible(Ri), ( Lx = impossible(_) -> true ; Sx = impossible(_) ) -> true
    ;   format(user_error, "~n  FDEF-7 ~w : examen impossible attendu, ligne ~q~n", [Id, Ligne]), fail ),
    assertion(sub_string(Err, _, _, _, N)).

% la définition écrite et la trace falsifiée : il y a au moins une falsification que l'écriture ne suit pas (sinon l'injection est vaine)
:- begin_tests(fdef7).

test(trace_falsifiee, [forall(member(Id, [trace_tronquee, trace_ajoutee, trace_mot_change, definition_alteree]))]) :-
    verifier_impossible(Id).
test(lecture_absente_ou_exception, [forall(member(Id, [lecteur_echoue, lecteur_leve, bilan_leve, bilan_echoue, c1_leve, c5_leve, c6_leve]))]) :-
    verifier_impossible(Id).
test(temoin_sans_injection_reste_compilee) :-
    resultat_inj(R), index_ecrit(R, Termes), notation_inj(temoin, N), ligne(Termes, N, en, L),
    assertion(L == ligne(compilee, [], complet, complet)).
test(resource_error_relancee) :-
    chien_et_chat(zzzr, Ws),
    commande([l('F9FDX_ressource', classe, [p(en, 1, propre, [], Ws)])], [fd_injection_texte(zzzr, lecteur_ressource)],
             r(Code, Err, Texte, _)),
    assertion(sub_string(Err, _, _, _, "FD_INJECTION")),
    assertion(Code \== 0), assertion(Texte == absent).

:- end_tests(fdef7).

% ================================================================================================================================
% Interface, D2 (projection débranchée), I6
% ================================================================================================================================

fichier_de_fdef(F) :- racine(R), directory_file_path(R, 'oedipamaas/socle/fidelite_definitions.pl', F).
source_de_fdef(Termes) :-
    fichier_de_fdef(F),
    (   exists_file(F) -> true ; format(user_error, "~n  fidelite_definitions.pl est absent~n", []), fail ),
    termes_du_fichier(F, Termes).
% les termes d'un fichier source (les commentaires sont retirés par la lecture) ; les opérateurs du fichier sont ceux par défaut
termes_du_fichier(F, Ts) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_source(S, Ts), close(S)).
lire_source(S, Ts) :-
    read_term(S, T, [syntax_errors(dec10), module(user)]),
    (   T == end_of_file -> Ts = [] ; Ts = [T|R], lire_source(S, R) ).
sous_terme(T, T).
sous_terme(X, T) :- compound(T), arg(_, T, A), sous_terme(X, A).

% le fichier charge-t-il le module projection ? (les commentaires ne comptent pas ; un autre nom ne compte pas)
charge_projection(Termes) :-
    member(T, Termes), sous_terme(X, T), nonvar(X), compound(X), X =.. [F|Args],
    memberchk(F, [use_module, ensure_loaded, consult, load_files, reexport, include, use_module_if]), Args = [A|_],
    sous_terme(Y, A), atom(Y), ( Y == projection -> true ; sub_atom(Y, _, _, 0, '/projection') -> true ; sub_atom(Y, _, _, 0, '/projection.pl') ), !.

fichier_de_production(F) :-
    racine(R), member(Sous, ['oedipamaas', 'outils']), directory_file_path(R, Sous, D),
    directory_member(D, F, [recursive(true), extensions([pl])]),
    \+ sub_atom(F, _, _, 0, '/outils/vertical/projeter.pl'),           % le prototype du 25/11 que la spécification cite (§ 1)
    \+ sub_atom(F, _, _, 0, '/socle/projection.pl').

:- begin_tests(fdef_interface).

test(module_et_interfaces) :-
    fichier_de_fdef(F), assertion(exists_file(F)),
    assertion(current_module(fidelite_definitions)),
    assertion(current_predicate(definitions:definition_tracee/4)),
    assertion(predicate_property(bilan_mots:bilan_par_couverture(_, _, _, _, _), exported)),
    assertion(predicate_property(bilan_mots:bilan_des_mots(_, _, _, _, _), exported)).
% D2 (a) : projection.pl n'est chargée par aucun module de production
test(projection_chargee_par_aucun_module_de_production) :-
    findall(F, ( fichier_de_production(F), termes_du_fichier(F, Ts), charge_projection(Ts) ), Fs),
    ( Fs == [] -> true ; format(user_error, "~n  chargent projection : ~q~n", [Fs]), fail ).
test(le_controle_voit_le_chargement_connu) :-                           % témoin positif : le prototype la charge
    racine(R), directory_file_path(R, 'outils/vertical/projeter.pl', F), termes_du_fichier(F, Ts), assertion(charge_projection(Ts)).
test(le_controle_ignore_les_noms_voisins) :-                            % cas limite
    assertion(\+ charge_projection([(:- use_module(socle(projection_1_3))), (p :- q(projection)), (:- use_module(projections))])),
    assertion(charge_projection([(:- use_module(socle(projection), [projeter/3]))])),
    assertion(charge_projection([(p :- load_files('/x/socle/projection.pl', []))])).
test(les_modules_de_la_chaine_ne_chargent_pas_projection) :-              % dans un processus neuf, dépendances comprises
    racine(R), directory_file_path(R, 'oedipamaas/socle/', S),
    findall(F, ( member(M, [oedipamaas, requetes_iconclass, fidelite, bilan_mots, definitions, compilation, fidelite_definitions]),
                 atomic_list_concat([S, M, '.pl'], F), exists_file(F) ), Fs),
    format(atom(But), "forall(member(F, ~q), use_module(F, [])), ( current_module(projection) -> halt(3) ; halt(0) )", [Fs]),
    process_create(path(swipl), ['-g', But, '-t', 'halt(4)'], [stdin(null), stdout(null), stderr(null), process(P)]),
    process_wait(P, Statut), assertion(Statut == exit(0)).
% I6 : ni liste de mots ni notation dans FDEF (FDEF-2 : aucune préposition n'est citée par la règle)
test(ni_preposition_ni_notation_dans_fdef) :-
    source_de_fdef(Termes),
    findall(A, ( member(T, Termes), sous_terme(A, T), atom(A),
                 ( memberchk(A, [without, with, sans, avec, against, contre, after, 'après', shadow, ombre])
                 ; re_match("^[0-9]{2}[A-Z]", A) ) ), As0),
    sort(As0, As), assertion(As == []).

:- end_tests(fdef_interface).

% ================================================================================================================================
% § 10 sur la base réelle (OEDIPAMAAS_BASE) : mini-base, commande réelle
% ================================================================================================================================

base(B) :- getenv('OEDIPAMAAS_BASE', B), B \== ''.
base_disponible :-
    (   base(B), directory_file_path(B, 'libelles_lus.pl', F), exists_file(F), directory_file_path(B, 'definitions_index.pl', G), exists_file(G)
    ->  true
    ;   format(user_error, "test_fidelite_definitions : SAUTÉ (groupe fdef_base) : OEDIPAMAAS_BASE absente ou sans libelles_lus.pl et definitions_index.pl~n", []),
        fail ).

% § 10 : cas(Notation, Langue, Attendus) ; inchangee = le statut et les raisons de la base d'avant le lot
cas_10('33A71', en, [inchangee, lex(complet), str(complet)]).
cas_10('41A345', fr, [inchangee, lex(complet), str(complet)]).
cas_10('11U', en, [inchangee, lex(complet), str(complet)]).
cas_10('46C2237', en, [inchangee, lex(complet), str(complet)]).
% § 14, FDEF-8 (v0.1 : inchangée, hors_champ(biographie)) : « the blacksmith and goldsmith Eloi , bishop of Noyon; » n'est pas réduit au nom
cas_10('11H(ELOI)', en, [raisons_d_avant_gardees, statut(partielle), notice_eloi]).
cas_10('31A2811', en, [statut(partielle), niee([shadow])]).
cas_10('31A2811', fr, [statut(partielle), niee([ombre])]).
cas_10('11F23', en, [statut(partielle), niee(['christ-child']), un_lien_non_porte]).
cas_10('71L13511', fr, [statut(partielle), lex_perdus([non])]).
cas_10('11B111', en, [statut(partielle), lex(complet), lien_pre(three, circle), lien_pre(concentric, circle), lien_separe_pre(trinit)]).
cas_10('11B111', fr, [statut(partielle), lex(complet), lien_pre(trois, cercle), lien_pre(concentrique, cercle), lien_separe_pre(trinit)]).
cas_10('11D511', en, [statut(partielle), lien_pre(bride, christ), lien_pre(soul, bride)]).
cas_10('11I12', en, [statut(partielle), raison(lex, exclusion_non_representee)]).
cas_10('92C48(TORCH)', en, [statut(partielle), un_lien_separe_avec(venus)]).
cas_10('44B1623', en, [raisons_d_avant_gardees, statut(partielle), lex_perdus([after])]).
cas_10('31A2523', en, [raisons_d_avant_gardees, statut(partielle), lex_perdus([against, each, other])]).
cas_10('71M64', fr, [raisons_d_avant_gardees, statut(partielle)]).

prefixe_unite(P, A) :- sub_atom(A, 0, _, _, P).
tenu_base(Ligne, Avant, Item) :- verifie_base(Item, Ligne, Avant), !.
verifie_base(inchangee, ligne(St, Rs, _, _), St0-Rs0) :- !, St == St0, Rs =@= Rs0.
verifie_base(raisons_d_avant_gardees, ligne(_, Rs, _, _), _-Rs0) :- !, length(Rs0, K), length(P, K), append(P, _, Rs), P =@= Rs0.
verifie_base(un_lien_non_porte, ligne(_, _, _, Sx), _) :- !, liens(Sx, [_|_]).
verifie_base(un_lien_separe_avec(U), ligne(_, _, _, Sx), _) :- !, once(lien_avec(Sx, separe, U, _)).
verifie_base(lien_pre(P, Q), ligne(_, _, _, Sx), _) :- !,
    liens(Sx, Ls), member(Lk, Ls), lien_de(Lk, _, A, B),
    ( prefixe_unite(P, A), prefixe_unite(Q, B) -> true ; prefixe_unite(Q, A), prefixe_unite(P, B) ), !.
verifie_base(lien_separe_pre(P), ligne(_, _, _, Sx), _) :- !,
    liens(Sx, Ls), member(Lk, Ls), lien_de(Lk, separe, A, B), ( prefixe_unite(P, A) -> true ; prefixe_unite(P, B) ), !.
verifie_base(niee(Us), ligne(_, _, Lx, Sx), _) :- !,
    raisons(Lx, Sx, Rs), findall(A, ( member(unite_niee_exigee(U0), Rs), member(U, U0), nom_d_unite(U, A) ), As),
    forall(member(U1, Us), memberchk(U1, As)).
verifie_base(notice_eloi, ligne(_, Rs, Lx, Sx), _) :- !,
    verifie_(notice([blacksmith, goldsmith, noyon], [eloi, the, and]), _, Rs, Lx, Sx).
verifie_base(Item, Ligne, _) :- verifie(Item, Ligne).

notations_10(Ns) :- findall(N, cas_10(N, _, _), Ns0), sort(Ns0, Ns).
retenue(Ns, N) :-
    member(C, Ns), ( sub_atom(C, 0, _, _, N) -> true ; sub_atom(N, B, _, 0, '(...)'), sub_atom(N, 0, B, _, P), sub_atom(C, 0, _, _, P) ), !.

% le libelles_lus réduit : les notations retenues, et toutes les formes françaises de la base (le lemme français en dépend) dans une partie 99
ecrire_libelles_reduits(Source, Cible, Ns) :-
    setup_call_cleanup(
        ( open(Source, read, E, [encoding(utf8)]), open(Cible, write, S, [encoding(utf8)]) ),
        ( format(S, ":- module(libelles_lus, [partie/7, type/2, aspect/3, analyseur_des_libelles/1]).~n:- encoding(utf8).~n", []),
          format(S, ":- discontiguous partie/7, type/2, aspect/3.~n", []),
          empty_assoc(F0), reduire(E, S, Ns, F0, Formes), assoc_to_keys(Formes, Fs),
          findall(mot(I, F, F, 'NOUN', [], 0, root, 0, 0), nth1(I, Fs, F), Mots),
          format(S, "~q.~n", [partie('F9FD_formes', fr, 99, gabarit, formes, [], [phrase(Mots)])]),
          format(S, "type('F9FD_formes', rubrique).~naspect('F9FD_formes', en, []).~n", []) ),
        ( close(E), close(S) )).
reduire(E, S, Ns, F0, F) :-
    read_term(E, T, []),
    (   T == end_of_file -> F = F0
    ;   T = (:- _) -> reduire(E, S, Ns, F0, F)
    ;   (   ( T = partie(N, _, _, _, _, _, _) ; T = type(N, _) ; T = aspect(N, _, _) ), retenue(Ns, N) -> format(S, "~q.~n", [T])
        ;   T = analyseur_des_libelles(_) -> format(S, "~q.~n", [T])
        ;   true ),
        (   T = partie(_, fr, _, _, _, _, Ph)
        ->  findall(W, ( member(phrase(Ms), Ph), member(mot(_, X, _, _, _, _, _, _, _), Ms), downcase_atom(X, W) ), Ws),
            foldl([W1, A0, A1]>>put_assoc(W1, A0, x, A1), Ws, F0, F1)
        ;   F1 = F0 ),
        reduire(E, S, Ns, F1, F)
    ).

resultat_base(R) :- fd_base_resultat(ok, R), !.
resultat_base(R) :-
    base(B), notations_10(Ns),
    tmp_file(fdef_base, D), make_directory(D),
    setup_call_cleanup(true,
        (   directory_files(B, Fs),
            forall(( member(F, Fs), F \== '.', F \== '..', \+ exclu(F) ),
                   ( directory_file_path(B, F, De), directory_file_path(D, F, Vers), link_file(De, Vers, symbolic) )),
            directory_file_path(B, 'libelles_lus.pl', Lus0), directory_file_path(D, 'libelles_lus.pl', Lus),
            ecrire_libelles_reduits(Lus0, Lus, Ns),
            racine(Racine), directory_file_path(Racine, 'outils/definitions/compiler_definitions.pl', Prog),
            lancer_swipl(D, [Prog, D], Code, Err),
            directory_file_path(D, 'definitions_index.pl', Index),
            ( exists_file(Index) -> read_file_to_string(Index, Texte, [encoding(utf8)]), lire_termes(Index, Ts) ; Texte = absent, Ts = [] ),
            R = r(Code, Err, Texte, Ts) ),
        delete_directory_and_contents(D)),
    statuts_d_avant(B, Ns),
    assertz(fd_base_resultat(ok, R)).
exclu(F) :- member(P, ['libelles_lus', 'definitions_index', 'requetes_index']), atom_concat(P, _, F), !.

% les statuts de la base (l'état d'avant le lot, lu par la spécification, § 1 et § 10)
statuts_d_avant(B, Ns) :-
    directory_file_path(B, 'definitions_index.pl', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), statuts_(S, Ns), close(S)).
statuts_(S, Ns) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   ( T = statut(N, L, St, Rs), memberchk(N, Ns) -> assertz(fd_index(avant10, N, L, St-Rs)) ; true ), statuts_(S, Ns) ).

verifier_10(N, L) :-
    resultat_base(R), index_ecrit(R, Termes),
    ligne(Termes, N, L, Ligne), once(fd_index(avant10, N, L, Avant)),
    once(cas_10(N, L, Items)),
    exclude(tenu_base(Ligne, Avant), Items, Faux),
    (   Faux == [] -> true
    ;   ( definition_ecrite(Termes, N, L, D) -> true ; D = aucune ),
        format(user_error, "~n  § 10 ~w ~w : attendus non tenus ~q~n    avant ~q~n    ligne ~q~n    definition ~q~n", [N, L, Faux, Avant, Ligne, D]),
        fail ).

% I1 et I8 entre le statut d'avant et celui d'après
retrait_pur(St0-Rs0, St-Rs) :-
    (   St0 == St -> true ; St0 == compilee, St == partielle ),
    length(Rs0, K), length(P, K), append(P, Suite, Rs), P =@= Rs0,
    ( St0 == partielle -> true ; St0 == compilee, St == partielle -> Suite \== [] ; Suite == [] ).

:- begin_tests(fdef_base, [condition(base_disponible)]).

test(cas_du_paragraphe_10, [forall(cas_10(N, L, _))]) :- verifier_10(N, L).
% I1, I8 et FDEF-7 sur les lignes des notations du § 10
test(retrait_pur_et_trace_sur_les_lignes_du_paragraphe_10) :-
    resultat_base(R), index_ecrit(R, Termes),
    findall(N-L-Avant-St-Rs, ( fd_index(avant10, N, L, Avant), member(statut(N, L, St, Rs), Termes), \+ retrait_pur(Avant, St-Rs) ), Fautes),
    ( Fautes == [] -> true ; format(user_error, "~n  I1/I8 : ~q~n", [Fautes]), fail ),
    aggregate_all(count, ( member(statut(_, _, _, Rs1), Termes), member(X, Rs1), raison_impossible(X) ), NI), assertion(NI == 0),
    aggregate_all(count, member(fidelite(_, _, _, _), Termes), NF), assertion(NF > 0).

:- end_tests(fdef_base).

% ================================================================================================================================
% L'index entier : I1, I2, I7, I8, trace égale à la définition (§ 11, point 1)
% ================================================================================================================================

variable_index(def_avant, 'OEDIPAMAAS_FDEF_DEF_AVANT').
variable_index(def_apres, 'OEDIPAMAAS_FDEF_DEF_APRES').
variable_index(def_apres_bis, 'OEDIPAMAAS_FDEF_DEF_APRES_BIS').
variable_index(req_avant, 'OEDIPAMAAS_FDEF_REQ_AVANT').
variable_index(req_apres, 'OEDIPAMAAS_FDEF_REQ_APRES').
donnee(K) :- variable_index(K, V), getenv(V, P), P \== ''.
chemin(K, P) :-
    variable_index(K, V),
    (   getenv(V, P), P \== '', exists_file(P) -> true
    ;   format(user_error, "test_fidelite_definitions : ~w absent ou sans fichier : le controle ECHOUE~n", [V]), fail ).
index_disponibles(Cles) :-
    (   member(K, Cles), donnee(K) -> true
    ;   findall(V, ( member(K2, Cles), variable_index(K2, V) ), Vs),
        format(user_error, "test_fidelite_definitions : SAUTÉ (groupe de l'index entier) : ~w non definies~n", [Vs]), fail ).

% les lignes textuelles d'un index qui commencent par l'un des préfixes
lignes_textuelles(F, Prefixes, Ls) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lignes_(S, Prefixes, Ls), close(S)).
lignes_(S, Ps, Ls) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> Ls = []
    ;   member(P, Ps), sub_string(L, 0, _, _, P) -> Ls = [L|R], lignes_(S, Ps, R)
    ;   lignes_(S, Ps, Ls) ).

charger_statuts(Cle) :-
    (   fd_index(Cle, _, _, _) -> true
    ;   chemin(Cle, F),
        setup_call_cleanup(open(F, read, S, [encoding(utf8)]), charger_(S, Cle), close(S)),
        assertion(fd_index(Cle, _, _, _)) ).
charger_(S, Cle) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   ( T = statut(N, L, St, Rs) -> assertz(fd_index(Cle, N, L, St-Rs))
        ; T = fidelite(N, L, A, B) -> atom_concat(Cle, '_fidelite', K), assertz(fd_index(K, N, L, A-B))
        ; true ),
        charger_(S, Cle) ).

:- begin_tests(fdef_index_entier, [condition(index_disponibles([def_avant, def_apres]))]).

test(definitions_et_sens_identiques_a_l_octet) :-                                    % I2
    chemin(def_avant, A), chemin(def_apres, B),
    lignes_textuelles(A, ["definition(", "sens("], L1), lignes_textuelles(B, ["definition(", "sens("], L2),
    assertion(L1 \== []), length(L1, K1), length(L2, K2), assertion(K1 == K2), assertion(L1 == L2).
test(retrait_pur_et_raisons_anterieures) :-                                          % I1, I8
    charger_statuts(def_avant), charger_statuts(def_apres),
    findall(N-L, ( fd_index(def_avant, N, L, A), \+ ( fd_index(def_apres, N, L, B), retrait_pur(A, B) ) ), Fautes),
    findall(N-L, ( fd_index(def_apres, N, L, _), \+ fd_index(def_avant, N, L, _) ), Neuves),
    length(Fautes, NF), length(Neuves, NN),
    ( NF =:= 0, NN =:= 0 -> true ; findall(X, limit(5, member(X, Fautes)), Ex), format(user_error, "~n  I1 : ~d fautes ~q ; ~d lignes neuves~n", [NF, Ex, NN]), fail ).
test(aucun_examen_impossible_trace_egale_a_la_definition) :-                          % § 11, point 1
    charger_statuts(def_apres),
    aggregate_all(count, ( fd_index(def_apres, _, _, _-Rs), member(R, Rs), raison_impossible(R) ), K),
    assertion(K == 0).
test(chaque_ligne_examinee_a_ses_facettes_coherentes) :-                             % FDEF-6
    charger_statuts(def_apres),
    findall(N-L-F, ( fd_index(def_apres, N, L, St-Rs), memberchk(St, [compilee, partielle]),
                     (   fd_index(def_apres_fidelite, N, L, Lx-Sx) -> faute_de_ligne(N, St, Rs, Lx, Sx, F) ; F = facette_absente ) ), Fs),
    length(Fs, K), ( K =:= 0 -> true ; findall(X, limit(5, member(X, Fs)), Ex), format(user_error, "~n  ~d fautes ~q~n", [K, Ex]), fail ).
test(deux_constructions_memes_octets, [condition(donnee(def_apres_bis))]) :-           % I7
    chemin(def_apres, A), chemin(def_apres_bis, B),
    read_file_to_string(A, X, [encoding(octet)]), read_file_to_string(B, Y, [encoding(octet)]), assertion(X == Y).

:- end_tests(fdef_index_entier).

:- begin_tests(fdef_index_requetes, [condition(index_disponibles([req_avant, req_apres]))]).

test(requetes_index_identique_a_l_octet) :-                                          % I2
    chemin(req_avant, A), chemin(req_apres, B),
    read_file_to_string(A, X, [encoding(octet)]), read_file_to_string(B, Y, [encoding(octet)]), assertion(X == Y).

:- end_tests(fdef_index_requetes).
