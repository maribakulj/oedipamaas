/*  La portée, phrases marquées 0.12 de docs/PORTEE_NEGATION_MODALITE.md, et classes de docs/LEXIQUE_LECTURE.md 1.5, sur
    les ASSERTIONS. Tests écrits d'après la spécification seule, avant d'avoir le code qui les satisfait ; les arbres sont
    ceux d'UDPipe (donnees_portee/arbres_012.pl) ou faits à la main par le générateur. Les codes : test_portee_codes.pl.

    - § « Le sujet et les conjoints » : « un conj qui a son propre sujet ou sa propre copule est une proposition
      coordonnée [...] : il n'appartient pas au groupe, I-b ne le touche pas, et il est lu comme un prédicat à part, avec
      son propre sujet, selon I-a, I-b ou la lecture actuelle » ; « un conjoint qui porte lui-même un mot de négation de
      I-b [...] est nié comme le groupe, même s'il est introduit par un mot de correction ».
    - § I-a : un sujet à det de la classe negation_det : aucune coréférence, I-b s'applique au groupe.
    - § III : le sujet « et chacun de ses conj » ; le partitif « de », « d' ».
    - LEXIQUE_LECTURE 1.5 : un aux de la classe auxiliaire_du_temps ne rend pas la construction modale.

    SANS OBJET (l'arbre d'UDPipe ne permet pas le cas ; rien n'est attendu, rien n'est compté comme réussi) :
    « This figure is not Saint George, his companion is Saint Michael » (George en conj de Saint, Michael en flat de
    George : Michael est dans la grappe de George) ; en anglais, une coordination de sujets dont le PREMIER est une
    œuvre (« The engraving and the woman show a lion » : racine nominale, le verbe en conj), de deux personnes à
    déterminant, et « sans objet » (« The engraving and the drawing depict in the room » : depict en NOUN).  */
:- use_module(aide_portee).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- encoding(utf8).

:- dynamic k_avant/1.
installer :- preparer_mini_k(A), assertz(k_avant(A)).
ranger :- retract(k_avant(A)), restaurer_mini_k(A).

% --- accesseurs -------------------------------------------------------------------------------------------------------

mot_es(_, _, aucun, []) :- !.
mot_es(Fs, Id, Mot, Es) :- entites_du_mot(Fs, Id, Mot, Es).

% verifie(+Contexte, :But) : l'échec d'une assertion porte le contexte (cas, option)
:- meta_predicate verifie(+, 0).
verifie(Contexte, But) :- ( \+ \+ But -> true ; assertion(Contexte == non_tenu(But)) ).

sans_lien(Fs, Contexte, As, Bs) :-
    forall(( member(A, As), member(B, Bs), A \== B ), verifie(Contexte, \+ lies(Fs, A, B))).
avec_lien(Fs, Contexte, As, Bs) :-
    verifie(Contexte, ( member(A, As), member(B, Bs), lies(Fs, A, B) )).

affirmes(Fs, Contexte, Es) :-
    forall(member(E, Es), ( qualif(Fs, E, Q), assertion(Contexte-Q == Contexte-q(pos, affirme, represente)) )).

% I-b : modalité seule ; « une assertion déjà niée le reste » : niée sans l'option, elle garde ses qualificatifs
non_affirmes(F0, Fs, Contexte, Es) :-
    assertion(Contexte-Es \== Contexte-[]),
    forall(( member(E, Es), assertion_de(Fs, E, Cle, A) ),
           ( qualif(Fs, A, q(Pol, Mod, Por)),
             (   assertion_de(F0, E, Cle, A0), qualif(F0, A0, q(neg, Mod0, Por0))
             ->  assertion(Contexte-Cle-q(Pol, Mod, Por) == Contexte-Cle-q(neg, Mod0, Por0))
             ;   assertion(Contexte-Cle-Mod == Contexte-Cle-non_affirme) ) )).
assertion_de(Fs, E, entite(E), E) :- memberchk(entite(E, _, _), Fs).
assertion_de(Fs, E, nom(E, N), A) :- member(nom(A, E, N, _), Fs).
assertion_de(Fs, E, propriete(E, P), A) :- member(propriete(A, E, P, _), Fs).

% la propriété tirée du titre du groupe est hors de cette comparaison : I-e la retire quand le groupe est attribut
memes_qualifs(F0, Fs, Contexte, Es) :-
    forall(( member(E, Es), assertion_de(F0, E, Cle, A0), \+ ( Cle = propriete(_, P), lemme_de_titre(P) ) ),
           ( verifie(Contexte-Cle, assertion_de(Fs, E, Cle, _)),
             (   assertion_de(Fs, E, Cle, A)
             ->  qualif(F0, A0, Q0), qualif(Fs, A, Q), assertion(Contexte-Cle-Q == Contexte-Cle-Q0)
             ;   true ) )).

% I-e : sous l'option, aucun titre non nié quand le groupe est attribut
lemme_de_titre(saint). lemme_de_titre(sainte). lemme_de_titre(saindre). lemme_de_titre('Saint').
titre_non_nie(Fs, E-P) :- member(propriete(A, E, P, _), Fs), lemme_de_titre(P), \+ memberchk(polarite(A, neg), Fs).
titre_non_nie(Fs, E-P) :- member(evenement(E, P, _), Fs), lemme_de_titre(P), \+ memberchk(polarite(E, neg), Fs).

option_i(identites).
option_i(deux).
option_iii(oeuvre).
option_iii(deux).

% =====================================================================================================================
% 1. La proposition coordonnée
% =====================================================================================================================

% coord(Id, Sujet1, Groupe1, Sujet2, Groupe2, Polarite2) ; « aucun » : sujet pronom, sans entité
coord(coord_virg_fr, personnage, ['Georges'], compagnon, ['Michel'],     affirme).
coord(coord_et_fr,   personnage, ['Georges'], femme,     ['Marguerite'], affirme).
coord(coord_pt_fr,   aucun,      ['Georges'], femme,     ['Marguerite'], affirme).
coord(coord_mais_fr, personnage, ['Georges'], femme,     ['Marguerite'], affirme).
coord(coord_marg_fr, personnage, ['Georges'], femme,     ['Marguerite'], affirme).
coord(coord_neg2_fr, personnage, ['Georges'], compagnon, ['Michel'],     nie).
coord(coord_et_en,   aucun,      ['George'],  woman,     ['Margaret'],   affirme).
coord(coord_et2_en,  figure,     ['George'],  woman,     ['Margaret'],   affirme).
coord(coord_mais_en, figure,     ['George'],  woman,     ['Margaret'],   affirme).
coord(coord_neg2_en, figure,     ['George'],  woman,     ['Margaret'],   nie).
coord(virg2_en,      aucun,      ['George'],  companion, ['Michael'],    affirme).
coord(virg3_en,      figure,     ['George'],  companion, ['Michael'],    affirme).
coord(virg4_en,      figure,     ['George'],  man,       ['Michael'],    affirme).

lire_coord(O, Id, F0, Fs, S1, G1, S2, G2, Pol) :-
    coord(Id, M1, Mg1, M2, Mg2, Pol),
    lire(sans, Id, F0), lire(O, Id, Fs),
    mot_es(Fs, Id, M1, S1), entites_du_groupe(Fs, Id, Mg1, G1),
    mot_es(Fs, Id, M2, S2), entites_du_groupe(Fs, Id, Mg2, G2).

:- begin_tests(portee012_proposition_coordonnee, [setup(installer), cleanup(ranger)]).

% la première proposition reste niée (I-b), son sujet affirmé (I-c)
test(premier_groupe_nie, [forall(( coord(Id, _, _, _, _, _), option_i(O) ))]) :-
    lire_coord(O, Id, F0, Fs, S1, G1, _, _, _),
    non_affirmes(F0, Fs, Id-O, G1), sans_lien(Fs, Id-O, S1, G1), affirmes(Fs, Id-O, S1).
% la seconde proposition affirmée : ses personnages restent affirmés et elle reçoit sa propre coréférence (I-a)
test(seconde_proposition_affirmee, [forall(( coord(Id, _, _, _, _, affirme), option_i(O) ))]) :-
    lire_coord(O, Id, _, Fs, _, _, S2, G2, _),
    affirmes(Fs, Id-O, S2), affirmes(Fs, Id-O, G2),
    forall(( member(E, G2), ( noms_de(Fs, E, As) ; proprietes_de(Fs, E, As) ), member(A, As) ),
           ( qualif(Fs, A, q(_, Mod, _)), assertion(Id-A-Mod \== Id-A-non_affirme) )),
    avec_lien(Fs, Id-O, S2, G2).
% négative : la seconde proposition a sa propre négation : I-b avec son propre sujet
test(seconde_proposition_niee, [forall(( coord(Id, _, _, _, _, nie), option_i(O) ))]) :-
    lire_coord(O, Id, F0, Fs, _, _, S2, G2, _),
    non_affirmes(F0, Fs, Id-O, G2), sans_lien(Fs, Id-O, S2, G2), affirmes(Fs, Id-O, S2).
% aucune coréférence entre les deux propositions (« pas de coref(personnage, Marguerite) »)
test(aucune_coreference_croisee, [forall(( coord(Id, _, _, _, _, _), option_i(O) ))]) :-
    lire_coord(O, Id, _, Fs, S1, G1, S2, G2, _),
    append(S1, G1, Un), append(S2, G2, Deux), sans_lien(Fs, Id-O, Un, Deux).

% témoins positifs : les deux propositions affirmées, et la seconde phrase seule
test(temoin_deux_affirmees, [forall(option_i(O))]) :-
    lire(O, coord_aff_fr, Fs),
    entites_du_mot(Fs, coord_aff_fr, personnage, S1), entites_du_mot(Fs, coord_aff_fr, 'Georges', G1),
    entites_du_mot(Fs, coord_aff_fr, compagnon, S2), entites_du_mot(Fs, coord_aff_fr, 'Michel', G2),
    affirmes(Fs, O, G1), affirmes(Fs, O, G2), avec_lien(Fs, O, S1, G1), avec_lien(Fs, O, S2, G2),
    append(S1, G1, Un), append(S2, G2, Deux), sans_lien(Fs, O, Un, Deux).
test(temoin_deux_affirmees_en, [forall(option_i(O))]) :-
    lire(O, coord_aff_en, Fs),
    entites_du_mot(Fs, coord_aff_en, 'George', G1),
    entites_du_mot(Fs, coord_aff_en, woman, S2), entites_du_mot(Fs, coord_aff_en, 'Margaret', G2),
    affirmes(Fs, O, G1), affirmes(Fs, O, G2), avec_lien(Fs, O, S2, G2),
    append(S2, G2, Deux), sans_lien(Fs, O, G1, Deux).
test(temoin_phrase_seule, [forall(( member(Id-S-G, [marg_seule_fr-femme-'Marguerite', marg_seule_en-woman-'Margaret',
                                                    michel_seul_fr-compagnon-'Michel',
                                                    michel_seul_en-companion-'Michael']),
                                    option_i(O) ))]) :-
    lire(O, Id, Fs), entites_du_mot(Fs, Id, S, Ss), entites_du_mot(Fs, Id, G, Gs),
    affirmes(Fs, Id-O, Gs), avec_lien(Fs, Id-O, Ss, Gs).

% limite : la proposition coordonnée a sa copule mais pas de sujet (« but is Saint Michael ») : I-b ne la touche pas.
% En français, la copule du conjoint est en aux:pass : la spécification écrit « ni cop propre » ; on n'attend que ce qui
% vaut dans les deux lectures (Michel affirmé), rien sur la coréférence
test(copule_propre_sans_sujet_en, [forall(option_i(O))]) :-
    lire(sans, coord_cop_en, F0), lire(O, coord_cop_en, Fs),
    entites_du_mot(Fs, coord_cop_en, 'Michael', Ms), entites_du_mot(Fs, coord_cop_en, 'George', Gs),
    entites_du_mot(Fs, coord_cop_en, figure, Ss),
    memes_qualifs(F0, Fs, O, Ms), affirmes(Fs, O, Ms),
    non_affirmes(F0, Fs, O, Gs), sans_lien(Fs, O, Ss, Gs), sans_lien(Fs, O, Gs, Ms).
test(copule_propre_sans_sujet_fr, [forall(option_i(O))]) :-
    lire(sans, coord_cop_fr, F0), lire(O, coord_cop_fr, Fs),
    entites_du_mot(Fs, coord_cop_fr, 'Michel', Ms), entites_du_mot(Fs, coord_cop_fr, 'Georges', Gs),
    affirmes(Fs, O, Ms), non_affirmes(F0, Fs, O, Gs), sans_lien(Fs, O, Gs, Ms).
% limite : la proposition coordonnée a un sujet pronom (« c'est saint Michel »), sans entité
test(sujet_pronom_de_la_seconde, [forall(option_i(O))]) :-
    lire(sans, coord_cop2_fr, F0), lire(O, coord_cop2_fr, Fs),
    entites_du_mot(Fs, coord_cop2_fr, 'Michel', Ms), entites_du_mot(Fs, coord_cop2_fr, 'Georges', Gs),
    entites_du_mot(Fs, coord_cop2_fr, personnage, Ss),
    affirmes(Fs, O, Ms), sans_lien(Fs, O, Ss, Ms), non_affirmes(F0, Fs, O, Gs), sans_lien(Fs, O, Ss, Gs).

:- end_tests(portee012_proposition_coordonnee).

% =====================================================================================================================
% 2. Le conjoint qui porte sa propre négation
% =====================================================================================================================

% conjoint_nie(Id, Sujet, MotsNies)
conjoint_nie(either_en,   figure,     ['George', 'Michael']).
conjoint_nie(either2_en,  figure,     ['George', 'Michael']).
conjoint_nie(either3_en,  aucun,      ['George', 'Michael']).
conjoint_nie(nonplus_fr,  personnage, ['Georges', 'Michel']).
conjoint_nie(nonplus2_fr, personnage, ['Georges', 'Michel']).
conjoint_nie(nonplus3_fr, personnage, ['Georges', 'Michel']).     % limite : avec son propre sujet « il »

:- begin_tests(portee012_conjoint_nie, [setup(installer), cleanup(ranger)]).

test(les_deux_non_affirmes, [forall(( conjoint_nie(Id, _, Mots), option_i(O) ))]) :-
    lire(sans, Id, F0), lire(O, Id, Fs),
    forall(member(M, Mots), ( entites_du_mot(Fs, Id, M, Es), non_affirmes(F0, Fs, Id-O-M, Es) )).
test(aucune_coreference, [forall(( conjoint_nie(Id, Su, Mots), Su \== aucun, option_i(O) ))]) :-
    lire(O, Id, Fs), entites_du_mot(Fs, Id, Su, Ss), entites_du_groupe(Fs, Id, Mots, Gs),
    sans_lien(Fs, Id-O, Ss, Gs), affirmes(Fs, Id-O, Ss).
% témoin positif : le même « mais » sans négation propre garde Michel affirmé et lui donne la coréférence
test(temoin_mais_sans_negation, [forall(option_i(O))]) :-
    lire(O, mais_fr, Fs), entites_du_mot(Fs, mais_fr, 'Michel', Ms), entites_du_mot(Fs, mais_fr, personnage, Ss),
    affirmes(Fs, O, Ms), avec_lien(Fs, O, Ss, Ms).

:- end_tests(portee012_conjoint_nie).

% =====================================================================================================================
% 3. Le sujet à déterminant négatif
% =====================================================================================================================

aucun_sujet(aucunp_fr,   personnage, ['Georges']).
aucun_sujet(aucunp_en,   figure,     ['George']).
aucun_sujet(nulp_fr,     personnage, ['Georges']).
aucun_sujet(neitherp_en, figure,     ['George']).
aucun_sujet(aucunr_fr,   personnage, [roi, 'David']).            % limite : deux entités au groupe
aucun_sujet(aucunr_en,   figure,     ['David']).

:- begin_tests(portee012_sujet_negatif, [setup(installer), cleanup(ranger)]).

test(aucune_coreference, [forall(( aucun_sujet(Id, Su, Mots), option_i(O) ))]) :-
    lire(O, Id, Fs), entites_du_mot(Fs, Id, Su, Ss), entites_du_groupe(Fs, Id, Mots, Gs),
    sans_lien(Fs, Id-O, Ss, Gs),
    forall(member(S, Ss), verifie(Id-O-S, ( \+ member(coref(S, _), Fs), \+ member(coref(_, S), Fs) ))).
test(groupe_non_affirme, [forall(( aucun_sujet(Id, _, Mots), option_i(O) ))]) :-
    lire(sans, Id, F0), lire(O, Id, Fs), entites_du_groupe(Fs, Id, Mots, Gs),
    non_affirmes(F0, Fs, Id-O, Gs).
% I-c : le sujet garde ses qualificatifs ; I-e : aucun titre affirmé
test(sujet_inchange_et_pas_de_titre, [forall(( aucun_sujet(Id, Su, _), option_i(O) ))]) :-
    lire(sans, Id, F0), lire(O, Id, Fs), entites_du_mot(Fs, Id, Su, Ss), memes_qualifs(F0, Fs, Id-O, Ss),
    findall(T, titre_non_nie(Fs, T), L), assertion(Id-O-L == Id-O-[]).
% limite : « aucune » sur un autre nom que le sujet (« qui n'a aucune arme ») n'empêche pas I-a
test(determinant_negatif_hors_du_sujet, [forall(( member(Id-Su-Qui, [autre_aucun2_fr-personnage-'Georges',
                                                                    autre_aucun2_en-figure-'George']),
                                                  option_i(O) ))]) :-
    lire(O, Id, Fs), entites_du_mot(Fs, Id, Su, Ss), entites_du_mot(Fs, Id, Qui, Gs),
    affirmes(Fs, Id-O, Gs), avec_lien(Fs, Id-O, Ss, Gs).

:- end_tests(portee012_sujet_negatif).

% =====================================================================================================================
% 4. III : les conjoints du sujet, et le partitif « d' »
% =====================================================================================================================

% sujets(Id, MotsOeuvres, MotsAutres, Objet)
sujets(coords3_fr, [gravure, dessin], [], lion).
sujets(coords3_en, [engraving, drawing], [], lion).
sujets(coords4_fr, [tableau, gravure], [], lion).
sujets(coords4_en, [painting, engraving], [], lion).
sujets(coords5_fr, [tableau, gravure, dessin], [], lion).
sujets(coords5_en, [painting, engraving, drawing], [], lion).
sujets(coordm_fr,  [gravure], [femme], lion).
sujets(coordm2_fr, [gravure], [femme], lion).           % limite : la tête du sujet ne passe pas la garde, le conj oui
sujets(coordm4_en, [engraving], [woman], lion).
sujets(coordneg_fr, [gravure, tableau], [], lion).
sujets(coordneg_en, [engraving, painting], [], lion).

% non_ancre, sauf assertion niée par la lecture de base, qui n'est pas réécrite (« elle ne réécrit aucune assertion niée »)
passe_non_ancre(F0, Fs, Contexte, S) :-
    forall(( assertion_de(F0, S, Cle, A0), qualif(F0, A0, q(Pol0, Mod0, Por0)), assertion_de(Fs, S, Cle, A),
             qualif(Fs, A, Q) ),
           (   Pol0 == neg
           ->  assertion(Contexte-Cle-Q == Contexte-Cle-q(neg, Mod0, Por0))
           ;   assertion(Contexte-Cle-Q == Contexte-Cle-q(pos, Mod0, non_ancre)) )).

:- begin_tests(portee012_oeuvres_coordonnees, [setup(installer), cleanup(ranger)]).

test(chaque_sujet_oeuvre_non_ancre, [forall(( sujets(Id, Os, _, _), option_iii(O) ))]) :-
    lire(sans, Id, F0), lire(O, Id, Fs),
    forall(member(M, Os),
           ( entites_du_mot(Fs, Id, M, Es), forall(member(E, Es), passe_non_ancre(F0, Fs, Id-O-M, E)) )).
test(les_autres_sujets_et_l_objet_inchanges, [forall(( sujets(Id, Os, Autres, Obj), option_iii(O) ))]) :-
    lire(sans, Id, F0), lire(O, Id, Fs),
    forall(member(M, [Obj|Autres]), ( entites_du_mot(Fs, Id, M, Es), memes_qualifs(F0, Fs, Id-O-M, Es) )),
    entites_du_mot(Fs, Id, Obj, Objs), entites_du_groupe(Fs, Id, Os, Ss), sans_lien(Fs, Id-O, Ss, Objs),
    forall(member(portee(A, oeuvre), Fs), verifie(Id-O-A, memberchk(portee(A, oeuvre), F0))).
% le témoin n'est pas vide : sans l'option, les sujets affirmatifs sont figurés
test(sans_option_figures_lecture_actuelle, [forall(( sujets(Id, Os, _, _), \+ memberchk(Id, [coordneg_fr, coordneg_en]) ))]) :-
    lire(sans, Id, F0), entites_du_groupe(F0, Id, Os, Ss), affirmes(F0, Id, Ss).
% négatifs : pas d'œuvre parmi les sujets, pas d'objet, passif
test(sorties_identiques, [forall(( member(Id, [coordp_fr, n6_en, coordsans_fr, coordpas_fr, coordpas_en]),
                                   option_iii(O) ))]) :-
    nom_sans(O, Sans), lire(Sans, Id, F0), lire(O, Id, Fs),
    subtract(F0, Fs, Moins), subtract(Fs, F0, Plus), assertion(Id-O-Moins-Plus == Id-O-[]-[]).
nom_sans(oeuvre, sans).
nom_sans(deux, identites).

% « d' » : le tableau n'est ni nié ni appuyant, l'objet reste nié ; hors de III, la lecture actuelle reste
test(partitif_d, [forall(( member(Id-Su-Obj, [partd_fr-tableau-ange, partd2_fr-gravure-arbre]), option_iii(O) ))]) :-
    lire(O, Id, Fs), entites_du_mot(Fs, Id, Su, Ss), entites_du_mot(Fs, Id, Obj, Os),
    forall(member(S, Ss), ( qualif(Fs, S, q(Pol, _, Por)), assertion(Id-O-Pol-Por == Id-O-pos-non_ancre) )),
    forall(member(E, Os), ( qualif(Fs, E, q(PolO, _, _)), assertion(Id-O-PolO == Id-O-neg) )).
test(partitif_d_sujet_hors_de_iii, [forall(option_iii(O))]) :-
    nom_sans(O, Sans), lire(Sans, partd3_fr, F0), lire(O, partd3_fr, Fs),
    entites_du_mot(F0, partd3_fr, femme, Es), memes_qualifs(F0, Fs, O, Es).

:- end_tests(portee012_oeuvres_coordonnees).

% =====================================================================================================================
% 5. L'auxiliaire du temps (LEXIQUE_LECTURE 1.5)
% =====================================================================================================================

temps_affirme(temps_fr, personnage, 'Georges').
temps_affirme(temps_en, figure, 'George').
temps_nie(tempsneg_fr, personnage, 'Georges').
temps_nie(tempsneg_en, figure, 'George').
temps_nie(tempsnp_fr, personnage, 'Georges').
temps_nie(tempsnp_en, figure, 'George').

:- begin_tests(portee012_auxiliaire_du_temps, [setup(installer), cleanup(ranger)]).

test(passe_compose_affirme, [forall(( temps_affirme(Id, Su, Qui), option_i(O) ))]) :-
    lire(O, Id, Fs), entites_du_mot(Fs, Id, Su, Ss), entites_du_mot(Fs, Id, Qui, Gs),
    affirmes(Fs, Id-O, Gs), avec_lien(Fs, Id-O, Ss, Gs).
test(passe_compose_nie, [forall(( temps_nie(Id, Su, Qui), option_i(O) ))]) :-
    lire(sans, Id, F0), lire(O, Id, Fs), entites_du_mot(Fs, Id, Su, Ss), entites_du_mot(Fs, Id, Qui, Gs),
    non_affirmes(F0, Fs, Id-O, Gs), sans_lien(Fs, Id-O, Ss, Gs).
% limite : un modal devant l'auxiliaire du temps (« may have been », « peut avoir été ») reste hors de I-a
test(modal_et_temps_rien_d_ajoute, [forall(( member(Id, [tempsmod_fr, tempsmod_en]), option_i(O) ))]) :-
    lire(sans, Id, F0), lire(O, Id, Fs),
    paires_coref(F0, P0), paires_coref(Fs, P), subtract(P, P0, Aj), assertion(Id-O-Aj == Id-O-[]).

:- end_tests(portee012_auxiliaire_du_temps).

:- use_module('../../oedipamaas/socle/assertions', []).
:- begin_tests(portee012_valides, [setup(installer), cleanup(ranger)]).
test(assertions_valides, [forall(( member(Id, [coord_et_fr, coord_et_en, either_en, aucunp_fr, coords3_fr, partd_fr,
                                               temps_fr]),
                                   member(O, [identites, oeuvre, deux]) ))]) :-
    lire(O, Id, Fs), assertions:valider(Fs, Err), assertion(Id-O-Err == Id-O-[]).
:- end_tests(portee012_valides).

% =====================================================================================================================
% 6. Le générateur (analyses faites à la main), graine fixée et graine variable OEDIPAMAAS_GRAINE_PORTEE
% =====================================================================================================================

% --- phrases : listes de w(Forme, Lemme, Catégorie, Traits, Tête, Relation), têtes désignées par des étiquettes -------

% Chaque jeton est j(Etiquette, Forme, Lemme, Categorie, EtiquetteDeTete, Relation) ; numeroter/3 pose les indices
numeroter(Js, Ws) :-
    findall(E, member(j(E, _, _, _, _, _), Js), Es),
    maplist(numero(Es), Js, Ws).
numero(Es, j(_, F, L, C, H, R), w(F, L, C, [], I, R)) :-
    ( H == racine -> I = 0 ; once(nth1(I, Es, H)) ).

texte_de(Ws, Texte) :-
    maplist([w(F, _, _, _, _, _), F]>>true, Ws, Fs), atomic_list_concat(Fs, ' ', A), atom_string(A, Texte).

lire_w(Os, La, Ws, Texte, Fs) :-
    texte_de(Ws, Texte), phrase_main(Ws, Texte, 0, _, P), lire_analyse(Os, La, description-par_construction, Texte, [P], Fs).

es_de(Fs, Texte, Mot, Es) :-
    atom_length(Mot, L),
    findall(E, ( sub_atom(Texte, D, L, B, Mot), Fin is D + L, B >= 0,
                 ( D =:= 0 -> true ; D1 is D - 1, sub_atom(Texte, D1, 1, _, ' ') ),
                 ( sub_atom(Texte, Fin, 1, _, C) -> C == ' ' ; true ),
                 member(entite(E, _, Pa), Fs), memberchk(passage(Pa, D2, F2), Fs), D2 < Fin, D < F2 ), Es0),
    sort(Es0, Es).

exige(Contexte, But) :-
    (   \+ \+ call(But) -> true ; throw(error(propriete_violee(Contexte), _)) ).

sujet_fr(personnage, 'Ce').   sujet_fr(compagnon, 'Son').   sujet_fr(femme, 'La').   sujet_fr(homme, 'Cet').
sujet_en(figure, 'This').     sujet_en(companion, 'His').   sujet_en(woman, 'The').  sujet_en(man, 'The').
saint_de(fr, saint, 'Georges'). saint_de(fr, sainte, 'Marguerite'). saint_de(fr, saint, 'Michel').
saint_de(fr, sainte, 'Catherine'). saint_de(fr, saint, 'Antoine').
saint_de(en, 'Saint', 'George'). saint_de(en, 'Saint', 'Margaret'). saint_de(en, 'Saint', 'Michael').
saint_de(en, 'Saint', 'Catherine'). saint_de(en, 'Saint', 'Anthony').

paire(La, T1, N1, T2, N2) :-
    findall(T-N, saint_de(La, T, N), L), random_permutation(L, [T1-N1, T2-N2|_]).
sujets_distincts(La, S1, S2) :-                                  % chacun : Déterminant-Nom
    ( La == fr -> findall(D-S, sujet_fr(S, D), L) ; findall(D-S, sujet_en(S, D), L) ),
    random_permutation(L, [S1, S2|_]).

% une proposition « sujet [ne] est [pas] saint N » ; P : l'étiquette du titre ; H : sa tête ; R : sa relation
proposition(fr, K, D-S, Neg, Forme, T-N, H-R, Js) :-
    ( Forme == passif -> RS = 'nsubj:pass', RC = 'aux:pass', CT = 'VERB', RN = xcomp ; RS = nsubj, RC = cop, CT = 'ADJ',
      RN = 'flat:name' ),
    ( Neg == nie -> A = [j(ne(K), ne, ne, 'ADV', p(K), advmod)], B = [j(pas(K), pas, pas, 'ADV', p(K), advmod)]
    ; A = [], B = [] ),
    append([[j(det(K), D, D, 'DET', s(K), det), j(s(K), S, S, 'NOUN', p(K), RS)], A,
            [j(c(K), est, 'être', 'AUX', p(K), RC)], B,
            [j(p(K), T, T, CT, H, R), j(n(K), N, N, 'PROPN', p(K), RN)]], Js).
proposition(en, K, D-S, Neg, _, T-N, H-R, Js) :-
    ( Neg == nie -> B = [j(pas(K), not, not, 'PART', p(K), advmod)] ; B = [] ),
    append([[j(det(K), D, D, 'DET', s(K), det), j(s(K), S, S, 'NOUN', p(K), nsubj), j(c(K), is, be, 'AUX', p(K), cop)],
            B, [j(p(K), T, T, 'PROPN', H, R), j(n(K), N, N, 'PROPN', p(K), flat)]], Js).

% --- A. deux propositions coordonnées, chacune avec son sujet ---------------------------------------------------------

tirer_coord(c(La, Lien, Neg1, Neg2, Forme2, S1, S2, G1, G2)) :-
    random_member(La, [fr, en]),
    random_member(Lien, [virgule, et, mais]),
    random_member(Neg1, [nie, nie, affirme]), random_member(Neg2, [affirme, nie]),
    random_member(Forme2, [copule, passif]),
    sujets_distincts(La, S1, S2),
    paire(La, T1, N1, T2, N2), G1 = T1-N1, G2 = T2-N2.

coord_mots(c(La, Lien, Neg1, Neg2, Forme2, S1, S2, G1, G2), Ws) :-
    proposition(La, 1, S1, Neg1, copule, G1, racine-root, J1),
    proposition(La, 2, S2, Neg2, Forme2, G2, p(1)-conj, J2),
    lien(La, Lien, L),
    append([J1, L, J2, [j(point, '.', '.', 'PUNCT', p(1), punct)]], Js), numeroter(Js, Ws).
lien(_, virgule, [j(virg, ',', ',', 'PUNCT', p(2), punct)]) :- !.
lien(fr, et, [j(cc, et, et, 'CCONJ', p(2), cc)]) :- !.
lien(en, et, [j(cc, and, and, 'CCONJ', p(2), cc)]) :- !.
lien(fr, mais, [j(cc, mais, mais, 'CCONJ', p(2), cc)]) :- !.
lien(en, mais, [j(cc, but, but, 'CCONJ', p(2), cc)]).

verifier_coord(C) :-
    C = c(La, _, Neg1, Neg2, _, _-S1, _-S2, _-N1, _-N2), coord_mots(C, Ws),
    lire_w([], La, Ws, T, F0),
    lire_w([identites], La, Ws, T, Fs),
    es_de(Fs, T, S1, Ss1), es_de(Fs, T, S2, Ss2), es_de(Fs, T, N1, Gs1), es_de(Fs, T, N2, Gs2),
    exige(C-T-presence, ( Ss1 \== [], Ss2 \== [], Gs1 \== [], Gs2 \== [] )),
    forall(member(Neg-Ss-Gs, [Neg1-Ss1-Gs1, Neg2-Ss2-Gs2]),
           ( verifier_predicat(C-T, Neg, F0, Fs, Ss, Gs),
             forall(member(S, Ss), exige(C-T-sujet(S), figuree(Fs, S))) )),
    append(Ss1, Gs1, Un), append(Ss2, Gs2, Deux),
    forall(( member(A, Un), member(B, Deux) ), exige(C-T-croisee(A, B), \+ lies(Fs, A, B))).

verifier_predicat(Ctx, affirme, _, Fs, Ss, Gs) :-
    forall(member(G, Gs), exige(Ctx-affirme(G), qualif(Fs, G, q(pos, affirme, represente)))),
    exige(Ctx-coref, ( member(S, Ss), member(G2, Gs), lies(Fs, S, G2) )).
verifier_predicat(Ctx, nie, F0, Fs, Ss, Gs) :-
    forall(member(G, Gs),
           ( qualif(F0, G, q(P0, M0, _)), qualif(Fs, G, q(_, M, _)),
             ( ( P0 == neg ; M0 \== affirme ) -> Att = M0 ; Att = non_affirme ),
             exige(Ctx-non_affirme(G, M), M == Att),
             forall(member(S, Ss), exige(Ctx-coref_niee(S, G), \+ lies(Fs, S, G))) )).

% --- B. le conjoint introduit par « mais » : avec sa propre négation, il est nié ; sans elle, affirmé -----------------

tirer_conj(j(La, Neg2, Suite, Virgule, S, G1, G2)) :-
    random_member(La, [fr, en]),
    random_member(Neg2, [nie, affirme]),
    ( Neg2 == nie -> random_member(Suite, [sans_suite, suite]) ; Suite = sans_suite ),
    random_member(Virgule, [oui, non]),
    sujets_distincts(La, S, _), paire(La, T1, N1, T2, N2), G1 = T1-N1, G2 = T2-N2.

conj_mots(j(La, Neg2, Suite, Virgule, S, G1, T2-N2), Ws) :-
    proposition(La, 1, S, nie, copule, G1, racine-root, J1),
    ( Virgule == oui -> V = [j(virg, ',', ',', 'PUNCT', p(2), punct)] ; V = [] ),
    ( La == fr -> Mais = mais, Not = pas, CatNot = 'ADV', RN = 'flat:name' ; Mais = but, Not = not, CatNot = 'PART', RN = flat ),
    ( Neg2 == nie -> Ng = [j(neg2, Not, Not, CatNot, p(2), advmod)] ; Ng = [] ),
    (   Suite == suite
    ->  ( La == fr -> Fin = [j(non, non, non, 'ADV', p(2), advmod), j(plus, plus, plus, 'ADV', non, fixed)]
        ;   Fin = [j(either, either, either, 'ADV', p(2), advmod)] )
    ;   Fin = [] ),
    append([J1, V, [j(cc, Mais, Mais, 'CCONJ', p(2), cc)], Ng,
            [j(p(2), T2, T2, 'PROPN', p(1), conj), j(n(2), N2, N2, 'PROPN', p(2), RN)], Fin,
            [j(point, '.', '.', 'PUNCT', p(1), punct)]], Js),
    numeroter(Js, Ws).

verifier_conj(C) :-
    C = j(La, Neg2, _, _, _-S, _-N1, _-N2), conj_mots(C, Ws),
    lire_w([], La, Ws, T, F0), lire_w([identites], La, Ws, T, Fs),
    es_de(Fs, T, S, Ss), es_de(Fs, T, N1, Gs1), es_de(Fs, T, N2, Gs2),
    exige(C-T-presence, ( Ss \== [], Gs1 \== [], Gs2 \== [] )),
    verifier_predicat(C-T, nie, F0, Fs, Ss, Gs1),
    verifier_predicat(C-T, Neg2, F0, Fs, Ss, Gs2).

% --- C. le déterminant du sujet ---------------------------------------------------------------------------------------

det_sujet(fr, negatif, 'Aucun'). det_sujet(fr, negatif, 'Nul').  det_sujet(fr, positif, 'Ce'). det_sujet(fr, positif, 'Le').
det_sujet(en, negatif, 'No').    det_sujet(en, negatif, 'Neither').
det_sujet(en, positif, 'This').  det_sujet(en, positif, 'The').

tirer_det(d(La, Sorte, D, S, G)) :-
    random_member(La, [fr, en]), random_member(Sorte, [negatif, positif]),
    findall(X, det_sujet(La, Sorte, X), Ds), random_member(D, Ds),
    ( La == fr -> S = personnage ; S = figure ),
    findall(T-N, ( saint_de(La, T, N), T \== sainte ), L), random_member(G, L).

det_mots(d(La, Sorte, D, S, T-N), Ws) :-
    ( La == fr -> Et = est, L = 'être', RN = 'flat:name', C = 'ADJ' ; Et = is, L = be, RN = flat, C = 'PROPN' ),
    downcase_atom(D, LD),
    ( La == fr, Sorte == negatif -> Ne = [j(ne, 'n\'', ne, 'ADV', p, advmod)] ; Ne = [] ),
    append([[j(det, D, LD, 'DET', s, det), j(s, S, S, 'NOUN', p, nsubj)], Ne,
            [j(c, Et, L, 'AUX', p, cop), j(p, T, T, C, racine, root), j(n, N, N, 'PROPN', p, RN),
             j(point, '.', '.', 'PUNCT', p, punct)]], Js),
    numeroter(Js, Ws).

verifier_det(C) :-
    C = d(La, Sorte, _, S, _-N), det_mots(C, Ws),
    lire_w([], La, Ws, T, F0), lire_w([identites], La, Ws, T, Fs),
    es_de(Fs, T, S, Ss), es_de(Fs, T, N, Gs),
    exige(C-T-presence, ( Ss \== [], Gs \== [] )),
    ( Sorte == negatif -> Neg = nie ; Neg = affirme ),
    verifier_predicat(C-T, Neg, F0, Fs, Ss, Gs),
    forall(member(X, Ss), ( qualif(F0, X, Q0), qualif(Fs, X, Q), exige(C-T-sujet_inchange(Q0, Q), Q == Q0) )).

% --- D. III sur des sujets coordonnés ---------------------------------------------------------------------------------

% nom_iii(Langue, Nom, Genre du déterminant, oeuvre | autre) : « figure » en français n'a pas de sens de personne (perte
% déclarée), en anglais il en a un
nom_iii(fr, tableau, 'Le', oeuvre).  nom_iii(fr, gravure, 'La', oeuvre).  nom_iii(fr, dessin, 'Le', oeuvre).
nom_iii(fr, figure, 'La', oeuvre).   nom_iii(fr, femme, 'La', autre).     nom_iii(fr, homme, 'Cet', autre).
nom_iii(en, painting, 'The', oeuvre). nom_iii(en, engraving, 'The', oeuvre). nom_iii(en, drawing, 'The', oeuvre).
nom_iii(en, figure, 'The', autre).    nom_iii(en, woman, 'The', autre).      nom_iii(en, man, 'The', autre).

tirer_iii(s(La, Sujets, Neg, Obj)) :-
    random_member(La, [fr, en]),
    findall(N-D-G, nom_iii(La, N, D, G), L), random_permutation(L, P),
    random_member(K, [2, 2, 3]), length(Sujets, K), append(Sujets, _, P),
    ( La == fr -> random_member(Neg, [aucune, nie, partitif_de, 'partitif_d']) ; random_member(Neg, [aucune, nie]) ),
    ( La == en -> random_member(Obj, [lion, ship, book])
    ; Neg == 'partitif_d' -> random_member(Obj, [ange, arbre])
    ;   random_member(Obj, [lion, livre, navire]) ).

iii_mots(s(La, [N1-D1-_|Autres], Neg, Obj), Ws) :-
    length(Autres, KA),
    findall(Js, ( nth1(I, Autres, N-D-_), conjoint_iii(La, I, KA, N, D, Js) ), Jss), append(Jss, JAutres),
    verbe_iii(La, Neg, Obj, JV),
    append([[j(det0, D1, D1, 'DET', s, det), j(s, N1, N1, 'NOUN', v, nsubj)], JAutres, JV], Js0),
    numeroter(Js0, Ws).
conjoint_iii(La, I, K, N, D, [Sep, j(det(I), D, D, 'DET', s(I), det), j(s(I), N, N, 'NOUN', s, conj)]) :-
    ( I < K -> Sep = j(sep(I), ',', ',', 'PUNCT', s(I), punct)
    ; La == fr -> Sep = j(sep(I), et, et, 'CCONJ', s(I), cc)
    ;   Sep = j(sep(I), and, and, 'CCONJ', s(I), cc) ).
verbe_iii(fr, aucune, Obj, [j(v, 'représentent', 'représenter', 'VERB', racine, root), j(d, un, un, 'DET', o, det),
                            j(o, Obj, Obj, 'NOUN', v, obj)]) :- !.
verbe_iii(fr, nie, Obj, [j(ne, ne, ne, 'ADV', v, advmod), j(v, 'représentent', 'représenter', 'VERB', racine, root),
                         j(pas, pas, pas, 'ADV', v, advmod), j(d, un, un, 'DET', o, det),
                         j(o, Obj, Obj, 'NOUN', v, obj)]) :- !.
verbe_iii(fr, Part, Obj, [j(ne, ne, ne, 'ADV', v, advmod), j(v, 'représentent', 'représenter', 'VERB', racine, root),
                          j(pas, pas, pas, 'ADV', v, advmod), j(de, F, de, 'ADP', o, case),
                          j(o, Obj, Obj, 'NOUN', v, 'obl:arg')]) :-
    !, ( Part == partitif_de -> F = de ; F = 'd\'' ).
verbe_iii(en, aucune, Obj, [j(v, depict, depict, 'VERB', racine, root), j(d, a, a, 'DET', o, det),
                            j(o, Obj, Obj, 'NOUN', v, obj)]).
verbe_iii(en, nie, Obj, [j(aux, do, do, 'AUX', v, aux), j(not, not, not, 'PART', v, advmod),
                         j(v, depict, depict, 'VERB', racine, root), j(d, a, a, 'DET', o, det),
                         j(o, Obj, Obj, 'NOUN', v, obj)]).

verifier_oeuvres(C) :-
    C = s(La, Sujets, _, Obj), iii_mots(C, Ws),
    lire_w([], La, Ws, T, F0), lire_w([oeuvre_sujet], La, Ws, T, Fs),
    forall(member(N-_-G, Sujets),
           ( es_de(Fs, T, N, Es), exige(C-T-presence(N), Es = [_|_]),
             forall(member(E, Es),
                    ( qualif(F0, E, q(P0, M0, Po0)), qualif(Fs, E, q(P, M, Po)),
                      (   G == autre -> exige(C-T-autre(N, P-M-Po), P-M-Po == P0-M0-Po0)
                      ;   C = s(_, _, Neg, _), memberchk(Neg, [partitif_de, 'partitif_d'])
                      ->  exige(C-T-partitif(N, P-Po), P-Po == pos-non_ancre)
                      ;   P0 == neg -> exige(C-T-nie_garde(N, P-M-Po), P-M-Po == P0-M0-Po0)
                      ;   exige(C-T-oeuvre(N, P-M-Po), P-M-Po == pos-M0-non_ancre) ) )) )),
    es_de(Fs, T, Obj, Os), exige(C-T-objet, Os = [_|_]),
    forall(member(O, Os), ( qualif(F0, O, Q0), qualif(Fs, O, Q), exige(C-T-objet(Q0, Q), Q == Q0) )),
    exige(C-T-oeuvre_jamais, \+ ( member(portee(A, oeuvre), Fs), \+ memberchk(portee(A, oeuvre), F0) )).

:- begin_tests(portee012_generateur, [setup(installer), cleanup(ranger)]).

graine(fixee, G) :- graine_fixee(G).
graine(variable, G) :- graine_variable(G).

test(propositions, [forall(graine(Nom, G))]) :-
    format(user_error, "générateur 0.12, propositions : graine ~w = ~w~n", [Nom, G]),
    set_random(seed(G)), forall(between(1, 200, _), ( tirer_coord(C), verifier_coord(C) )).
test(conjoints, [forall(graine(_, G))]) :-
    set_random(seed(G)), forall(between(1, 120, _), ( tirer_conj(C), verifier_conj(C) )).
test(determinant_du_sujet, [forall(graine(_, G))]) :-
    set_random(seed(G)), forall(between(1, 80, _), ( tirer_det(C), verifier_det(C) )).
test(oeuvres_coordonnees, [forall(graine(_, G))]) :-
    set_random(seed(G)), forall(between(1, 200, _), ( tirer_iii(C), verifier_oeuvres(C) )).
% les tirages couvrent bien les cas : deux négations, deux formes ; conjoint nié et affirmé ; partitif « d' » et mélange
test(tirages_non_vides, [forall(graine(_, G))]) :-
    set_random(seed(G)),
    findall(La-N1-N2-F, ( between(1, 200, _), tirer_coord(c(La, _, N1, N2, F, _, _, _, _)) ), L0), sort(L0, L),
    forall(( member(La, [fr, en]), member(N2, [affirme, nie]) ), assertion(memberchk(La-nie-N2-_, L))),
    assertion(memberchk(fr-nie-affirme-passif, L)),
    findall(La3-N3, ( between(1, 120, _), tirer_conj(j(La3, N3, _, _, _, _, _)) ), C0), sort(C0, Cj),
    assertion(Cj == [en-affirme, en-nie, fr-affirme, fr-nie]),
    findall(La4-S4, ( between(1, 80, _), tirer_det(d(La4, S4, _, _, _)) ), D0), sort(D0, Ds),
    assertion(Ds == [en-negatif, en-positif, fr-negatif, fr-positif]),
    findall(Q, ( between(1, 200, _), tirer_iii(s(fr, Su, Neg, _)),
                 ( Q = Neg ; member(_-_-autre, Su), member(_-_-oeuvre, Su), Q = melange ) ), Q0),
    sort(Q0, Qs), assertion(Qs == [aucune, melange, nie, partitif_d, partitif_de]).

:- end_tests(portee012_generateur).
