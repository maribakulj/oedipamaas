/*  La portée, phrases marquées 0.13 de docs/PORTEE_NEGATION_MODALITE.md, § « Le sujet et les conjoints », sur les
    ASSERTIONS, sous l'option identites (seule, puis avec oeuvre_sujet). Tests écrits d'après la spécification seule ;
    les arbres sont ceux d'UDPipe (donnees_portee/arbres_013.pl, et coord_cop_* de arbres_012.pl) ou faits à la main
    par le générateur.

    - « Un conj qui a sa propre copule mais pas de sujet partage celui de P [...] : il est lu de même comme un prédicat
      à part, avec le sujet de P » (selon I-a, I-b ou la lecture actuelle) ; I-b : « le conjoint introduit par un mot
      de la classe correction [...] est affirmé, et c'est lui qui reçoit la coréférence ».
    - « Un membre du groupe qui porte sa propre négation [...] ne reçoit aucune coréférence, ni de I-a ni de la règle
      existante de l'apposition, et ses entités sont non_affirme. »
    - « La coréférence ne vise jamais qu'un seul groupe. Elle n'est pas émise [...] si plusieurs groupes affirmés sont
      coordonnés » : un prédicat coordonné qui partage le sujet est l'un de ces groupes.

    Les limites déclarées par la 0.13 (« Aucun des personnages », négation analysée en cc hors de negation_cc) n'ont
    aucun test : rien ne les fige. En particulier « Saint George, not Saint Michael » (not en cc chez UDPipe) n'est pas
    ici ; l'anglais est couvert par « and not » et « never », où la négation est un advmod.  */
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

:- meta_predicate verifie(+, 0).
verifie(Contexte, But) :- ( \+ \+ But -> true ; assertion(Contexte == non_tenu(But)) ).

sans_lien(Fs, Contexte, As, Bs) :-
    forall(( member(A, As), member(B, Bs), A \== B ), verifie(Contexte, \+ lies(Fs, A, B))).
avec_lien(Fs, Contexte, As, Bs) :-
    verifie(Contexte-As-Bs, ( member(A, As), member(B, Bs), lies(Fs, A, B) )).

affirmes(Fs, Contexte, Es) :-
    verifie(Contexte-entites, Es \== []),
    forall(member(E, Es), ( qualif(Fs, E, Q), assertion(Contexte-Q == Contexte-q(pos, affirme, represente)) )).

% modalité seule (I-b : « une assertion déjà niée le reste ») : entité, noms et propriétés
assertion_de(Fs, E, entite(E), E) :- memberchk(entite(E, _, _), Fs).
assertion_de(Fs, E, nom(E, N), A) :- member(nom(A, E, N, _), Fs).
assertion_de(Fs, E, propriete(E, P), A) :- member(propriete(A, E, P, _), Fs).

non_affirmes(F0, Fs, Contexte, Es) :-
    verifie(Contexte-entites, Es \== []),
    forall(( member(E, Es), assertion_de(Fs, E, Cle, A) ),
           ( qualif(Fs, A, q(Pol, Mod, Por)),
             (   assertion_de(F0, E, Cle, A0), qualif(F0, A0, q(neg, Mod0, Por0))
             ->  assertion(Contexte-Cle-q(Pol, Mod, Por) == Contexte-Cle-q(neg, Mod0, Por0))
             ;   assertion(Contexte-Cle-Mod == Contexte-Cle-non_affirme) ) )).

% aucun coref entre une entité de Es et une entité hors de Es : « aucune coréférence »
aucun_coref_vers(Fs, Contexte, Es) :-
    forall(( member(coref(X, Y), Fs), ( memberchk(X, Es), \+ memberchk(Y, Es) ; memberchk(Y, Es), \+ memberchk(X, Es) ) ),
           verifie(Contexte, fail-coref(X, Y))).

option_i(identites).
option_i(deux).

ents(_, _, aucun, []) :- !.
ents(Fs, Id, Mot, Es) :- entites_du_mot(Fs, Id, Mot, Es).

% =====================================================================================================================
% 1. Le prédicat coordonné à copule propre, sans sujet : il partage le sujet de P
% =====================================================================================================================

% deux_nies(Id, Sujet, Nom1, Nom2) : « is not X and is not Y »
deux_nies(cp_nini_en,  figure,     'George',     'Michael').
deux_nies(cp_nini2_en, figure,     'George',     'Michael').
deux_nies(cp_nini3_en, man,        'George',     'Michael').
deux_nies(cp_nini_fr,  personnage, 'Georges',    'Michel').
deux_nies(cp_nini3_fr, femme,      'Marguerite', 'Catherine').
deux_nies(cp_nini4_fr, personnage, 'Georges',    'Antoine').

% corrige(Id, Sujet, NomNie, NomAffirme) : « is not X but is Y »
corrige(coord_cop_fr, personnage, 'Georges',  'Michel').
corrige(coord_cop_en, figure,     'George',   'Michael').
corrige(cp_mais2_fr,  personnage, 'Georges',  'Antoine').
corrige(cp_mais2_en,  man,        'George',   'Michael').
corrige(cp_mais3_en,  woman,      'Margaret', 'Catherine').

:- begin_tests(portee013_predicat_coordonne, [setup(installer), cleanup(ranger)]).

test(second_nie_non_affirme, [forall(( deux_nies(Id, _, _, N2), option_i(O) ))]) :-
    lire(sans, Id, F0), lire(O, Id, Fs), entites_du_mot(Fs, Id, N2, E2), non_affirmes(F0, Fs, Id-O, E2).
test(second_nie_sans_coreference, [forall(( deux_nies(Id, S, N1, N2), option_i(O) ))]) :-
    lire(O, Id, Fs), entites_du_mot(Fs, Id, S, Ss), entites_du_mot(Fs, Id, N1, E1), entites_du_mot(Fs, Id, N2, E2),
    append(Ss, E1, Autres), sans_lien(Fs, Id-O, Autres, E2).
% le premier prédicat reste nié et le sujet affirmé (I-b, I-c)
test(premier_nie_et_sujet_affirme, [forall(( deux_nies(Id, S, N1, _), option_i(O) ))]) :-
    lire(sans, Id, F0), lire(O, Id, Fs), entites_du_mot(Fs, Id, S, Ss), entites_du_mot(Fs, Id, N1, E1),
    non_affirmes(F0, Fs, Id-O, E1), sans_lien(Fs, Id-O, Ss, E1), affirmes(Fs, Id-O, Ss).

test(corrige_affirme, [forall(( corrige(Id, _, _, N2), option_i(O) ))]) :-
    lire(O, Id, Fs), entites_du_mot(Fs, Id, N2, E2), affirmes(Fs, Id-O, E2).
test(corrige_coreferent, [forall(( corrige(Id, S, _, N2), option_i(O) ))]) :-
    lire(O, Id, Fs), entites_du_mot(Fs, Id, S, Ss), entites_du_mot(Fs, Id, N2, E2), avec_lien(Fs, Id-O, Ss, E2).
% négative : le nom nié ne rejoint ni le sujet ni le second prédicat
test(corrige_premier_nie, [forall(( corrige(Id, S, N1, N2), option_i(O) ))]) :-
    lire(sans, Id, F0), lire(O, Id, Fs),
    entites_du_mot(Fs, Id, S, Ss), entites_du_mot(Fs, Id, N1, E1), entites_du_mot(Fs, Id, N2, E2),
    non_affirmes(F0, Fs, Id-O, E1), append(Ss, E2, Autres), sans_lien(Fs, Id-O, Autres, E1),
    affirmes(Fs, Id-O, Ss).

% limite : le sujet partagé est un pronom, sans entité : Michel affirmé, aucune coréférence avec Georges
test(sujet_pronom, [forall(option_i(O))]) :-
    lire(sans, cp_pron_en, F0), lire(O, cp_pron_en, Fs),
    entites_du_mot(Fs, cp_pron_en, 'George', E1), entites_du_mot(Fs, cp_pron_en, 'Michael', E2),
    affirmes(Fs, O, E2), non_affirmes(F0, Fs, O, E1), sans_lien(Fs, O, E1, E2).

% témoins positifs : sans négation, le même attribut est affirmé et coréférent
test(temoin_affirme, [forall(( member(Id-S-N, [cp_seul_fr-personnage-'Michel', cp_seul_en-figure-'Michael']),
                               option_i(O) ))]) :-
    lire(O, Id, Fs), entites_du_mot(Fs, Id, S, Ss), entites_du_mot(Fs, Id, N, Es),
    affirmes(Fs, Id-O, Es), avec_lien(Fs, Id-O, Ss, Es).

:- end_tests(portee013_predicat_coordonne).

% deux_affirmes(Id, Sujet, Nom1, Nom2) : « is X and is Y », deux groupes affirmés coordonnés sur un même sujet
deux_affirmes(cp_deux_fr, personnage, 'Georges', 'Michel').
deux_affirmes(cp_deux_en, figure,     'George',  'Michael').

:- begin_tests(portee013_groupes_affirmes_coordonnes, [setup(installer), cleanup(ranger)]).

% positif : sans négation, le sujet et les deux groupes restent affirmés
test(deux_affirmes_affirmes, [forall(( deux_affirmes(Id, S, N1, N2), option_i(O) ))]) :-
    lire(O, Id, Fs), entites_du_mot(Fs, Id, S, Ss), entites_du_mot(Fs, Id, N1, E1), entites_du_mot(Fs, Id, N2, E2),
    affirmes(Fs, Id-O, Ss), affirmes(Fs, Id-O, E1), affirmes(Fs, Id-O, E2).
% négatif : aucune coréférence, ni du sujet vers l'un ou l'autre groupe, ni entre les deux groupes
test(deux_affirmes_sans_coreference, [forall(( deux_affirmes(Id, S, N1, N2), option_i(O) ))]) :-
    lire(O, Id, Fs), entites_du_mot(Fs, Id, S, Ss), entites_du_mot(Fs, Id, N1, E1), entites_du_mot(Fs, Id, N2, E2),
    sans_lien(Fs, Id-O-premier, Ss, E1), sans_lien(Fs, Id-O-second, Ss, E2), sans_lien(Fs, Id-O-entre, E1, E2).
% limite : un seul groupe affirmé (l'autre nié, ou pas d'autre) garde sa coréférence : corrige_coreferent et
% temoin_affirme ci-dessus.

:- end_tests(portee013_groupes_affirmes_coordonnes).

% =====================================================================================================================
% 2. Le membre du groupe qui porte sa propre négation : « saint Georges, pas saint Michel »
% =====================================================================================================================

% membre_nie(Id, Sujet, NomAffirme, NomNie)
membre_nie(mb_pas_fr,       personnage, 'Georges',  'Michel').
membre_nie(mb_jamais_fr,    personnage, 'Antoine',  'Georges').
membre_nie(mb_etpas_fr,     personnage, 'Georges',  'Michel').
membre_nie(mb_etpas4_fr,    personnage, 'Georges',  'Michel').
membre_nie(mb_etpas5_fr,    personnage, 'Michel',   'Antoine').
membre_nie(mb_etpas7_fr,    personnage, 'Georges',  'Michel').
membre_nie(mb_etpas8_fr,    homme,      'Antoine',  'Georges').
membre_nie(mb_etpas_en,     figure,     'George',   'Michael').
membre_nie(mb_etpas2_en,    woman,      'Margaret', 'Catherine').
membre_nie(mb_etpas3_en,    man,        'Anthony',  'George').
membre_nie(mb_etpas5_en,    figure,     'Michael',  'Anthony').
membre_nie(mb_and_never_en, figure,     'George',   'Michael').
membre_nie(mb_never_en,     figure,     'George',   'Michael').      % limite : UDPipe le lit en appos, et non en conj

:- begin_tests(portee013_membre_nie, [setup(installer), cleanup(ranger)]).

test(nie_non_affirme, [forall(( membre_nie(Id, _, _, N2), option_i(O) ))]) :-
    lire(sans, Id, F0), lire(O, Id, Fs), entites_du_mot(Fs, Id, N2, E2), non_affirmes(F0, Fs, Id-O, E2).
% ni de I-a (sujet), ni de la règle de l'apposition (avec le membre affirmé)
test(nie_sans_coreference, [forall(( membre_nie(Id, S, N1, N2), option_i(O) ))]) :-
    lire(O, Id, Fs), entites_du_mot(Fs, Id, S, Ss), entites_du_mot(Fs, Id, N1, E1), entites_du_mot(Fs, Id, N2, E2),
    append(Ss, E1, Autres), sans_lien(Fs, Id-O, Autres, E2).
% témoins positifs : le sujet et le membre non nié restent affirmés, et le sujet reçoit ce membre (I-a)
test(temoin_membre_affirme, [forall(( membre_nie(Id, S, N1, _), option_i(O) ))]) :-
    lire(O, Id, Fs), entites_du_mot(Fs, Id, S, Ss), entites_du_mot(Fs, Id, N1, E1),
    affirmes(Fs, Id-O, Ss), affirmes(Fs, Id-O, E1), avec_lien(Fs, Id-O, Ss, E1).
% limite : l'apposition sans négation ne rend rien non_affirme
test(temoin_apposition_sans_negation,
     [forall(( member(Id-N1-N2, [mb_sans_fr-'Georges'-'Michel', mb_sans_en-'George'-'Michael']), option_i(O) ))]) :-
    lire(O, Id, Fs), entites_du_mot(Fs, Id, N1, E1), entites_du_mot(Fs, Id, N2, E2),
    affirmes(Fs, Id-O, E1), affirmes(Fs, Id-O, E2).

:- end_tests(portee013_membre_nie).

% =====================================================================================================================
% 3. Le générateur (analyses faites à la main, dans la forme d'UDPipe), graine fixée et graine variable
%    OEDIPAMAAS_GRAINE_PORTEE
% =====================================================================================================================

% jetons j(Etiquette, Forme, Lemme, Categorie, EtiquetteDeTete, Relation)
numeroter(Js, Ws) :-
    findall(E, member(j(E, _, _, _, _, _), Js), Es),
    maplist(numero(Es), Js, Ws).
numero(Es, j(_, F, L, C, H, R), w(F, L, C, [], I, R)) :-
    ( H == racine -> I = 0 ; once(nth1(I, Es, H)) ).

texte_de(Ws, Texte) :-
    maplist([w(F, _, _, _, _, _), F]>>true, Ws, Fs), atomic_list_concat(Fs, ' ', A), atom_string(A, Texte).

lire_w(Os, La, Ws, Texte, Fs) :-
    phrase_main(Ws, Texte, 0, _, P), lire_analyse(Os, La, description-par_construction, Texte, [P], Fs).

es_de(Fs, Texte, Mot, Es) :-
    atom_length(Mot, L),
    findall(E, ( sub_atom(Texte, D, L, _, Mot), Fin is D + L,
                 ( D =:= 0 -> true ; D1 is D - 1, sub_atom(Texte, D1, 1, _, ' ') ),
                 ( sub_atom(Texte, Fin, 1, _, C) -> C == ' ' ; true ),
                 member(entite(E, _, Pa), Fs), memberchk(passage(Pa, D2, F2), Fs), D2 < Fin, D < F2 ), Es0),
    sort(Es0, Es).

% Sujet : nom(Determinant, Nom) ou pronom
sujet(fr, nom('Ce', personnage)). sujet(fr, nom('La', femme)). sujet(fr, nom('Cet', homme)). sujet(fr, pronom).
sujet(en, nom('This', figure)).   sujet(en, nom('The', woman)). sujet(en, nom('The', man)).  sujet(en, pronom).
saint_de(fr, saint, 'Georges'). saint_de(fr, sainte, 'Marguerite'). saint_de(fr, saint, 'Michel').
saint_de(fr, sainte, 'Catherine'). saint_de(fr, saint, 'Antoine').
saint_de(en, 'Saint', 'George'). saint_de(en, 'Saint', 'Margaret'). saint_de(en, 'Saint', 'Michael').
saint_de(en, 'Saint', 'Catherine'). saint_de(en, 'Saint', 'Anthony').
paire(La, T1, N1, T2, N2) :-
    findall(T-N, saint_de(La, T, N), L), random_permutation(L, [T1-N1, T2-N2|_]).

jetons_sujet(_, pronom, Cop, R, [j(s, F, L, 'PRON', p1, R)]) :- !, pronom(Cop, F, L).
jetons_sujet(_, nom(D, S), _, R, [j(det, D, D, 'DET', s, det), j(s, S, S, 'NOUN', p1, R)]).
pronom(fr, 'Ce', ce).
pronom(en, 'This', this).

% un prédicat « [ne] est [pas] saint N » ; K : 1 ou 2 ; H-R : la tête du titre et sa relation
predicat(fr, K, Forme, Neg, T-N, H-R, Lien, Js) :-
    etiquettes(K, P, Ne, C, Pas, Nm),
    ( Forme == passif -> RC = 'aux:pass', CT = 'VERB', RN = xcomp ; RC = cop, CT = 'ADJ', RN = 'flat:name' ),
    ( Neg == nie -> A = [j(Ne, ne, ne, 'ADV', P, advmod)], B = [j(Pas, pas, pas, 'ADV', P, advmod)] ; A = [], B = [] ),
    append([Lien, A, [j(C, est, 'être', 'AUX', P, RC)], B,
            [j(P, T, T, CT, H, R), j(Nm, N, N, 'PROPN', P, RN)]], Js).
% anglais : la tête est le titre (« Saint » racine, nom en flat) ou le nom (« Saint » en amod du nom)
predicat(en, K, Forme, Neg, T-N, H-R, Lien, Js) :-
    etiquettes(K, P, _, C, Pas, Nm),
    ( Neg == nie -> B = [j(Pas, not, not, 'PART', P, advmod)] ; B = [] ),
    ( Forme == titre
    -> Fin = [j(P, T, T, 'PROPN', H, R), j(Nm, N, N, 'PROPN', P, flat)]
    ;  Fin = [j(Nm, T, T, 'ADJ', P, amod), j(P, N, N, 'PROPN', H, R)] ),
    append([Lien, [j(C, is, be, 'AUX', P, cop)], B, Fin], Js).
etiquettes(1, p1, ne1, c1, pas1, n1).
etiquettes(2, p2, ne2, c2, pas2, n2).

forme(fr, F) :- random_member(F, [copule, passif]).
forme(en, F) :- random_member(F, [titre, nom]).

% -- 3 a. deux prédicats, un seul sujet : second = nie (« et n'est pas ») ou corrige (« mais est »)
tirer_cp(cp(La, Su, Second, Fo1, Fo2, T1-N1, T2-N2)) :-
    random_member(La, [fr, en]), findall(S, sujet(La, S), Ss), random_member(Su, Ss),
    random_member(Second, [nie, corrige]),
    ( La == fr -> random_member(Fo1, [copule, passif]) ; Fo1 = titre ),
    ( La == fr, Second == corrige -> Fo2 = passif ; forme(La, Fo2) ),
    paire(La, T1, N1, T2, N2).

phrase_cp(cp(La, Su, Second, Fo1, Fo2, S1, S2), Ws) :-
    ( Fo1 == passif -> RS = 'nsubj:pass' ; RS = nsubj ),
    jetons_sujet(La, Su, La, RS, Sj),
    coordonnant(La, Second, F, L), Lien = [j(cc, F, L, 'CCONJ', p2, cc)],
    ( Second == nie -> Neg2 = nie ; Neg2 = affirme ),
    predicat(La, 1, Fo1, nie, S1, racine-root, [], P1),
    predicat(La, 2, Fo2, Neg2, S2, p1-conj, Lien, P2),
    append([Sj, P1, P2, [j(pt, '.', '.', 'PUNCT', p1, punct)]], Js), numeroter(Js, Ws).
coordonnant(fr, nie, et, et).   coordonnant(fr, corrige, mais, mais).
coordonnant(en, nie, and, and). coordonnant(en, corrige, but, but).

verifier_cp(C) :-
    C = cp(La, Su, Second, _, _, _-N1, _-N2),
    phrase_cp(C, Ws), texte_de(Ws, T),
    lire_w([], La, Ws, T, F0),
    forall(option_i(O),
           ( options_de_nom(O, Os), lire_w(Os, La, Ws, T, Fs),
             es_de(Fs, T, N1, E1), es_de(Fs, T, N2, E2),
             ( Su = nom(_, S) -> es_de(Fs, T, S, Ss), affirmes(Fs, C-T-O-sujet, Ss) ; Ss = [] ),
             non_affirmes(F0, Fs, C-T-O-premier, E1),
             sans_lien(Fs, C-T-O-premier, Ss, E1), sans_lien(Fs, C-T-O-entre, E1, E2),
             (   Second == nie
             ->  non_affirmes(F0, Fs, C-T-O-second, E2), sans_lien(Fs, C-T-O-second, Ss, E2)
             ;   affirmes(Fs, C-T-O-second, E2),
                 ( Ss == [] -> true ; avec_lien(Fs, C-T-O-second, Ss, E2) ) ) )).

% -- 3 a bis. deux prédicats affirmés, un seul sujet (« est X et est Y ») : aucune coréférence
tirer_ca(ca(La, Su, Fo1, Fo2, T1-N1, T2-N2)) :-
    random_member(La, [fr, en]), findall(S, sujet(La, S), Ss), random_member(Su, Ss),
    forme(La, Fo1), forme(La, Fo2), paire(La, T1, N1, T2, N2).

phrase_ca(ca(La, Su, Fo1, Fo2, S1, S2), Ws) :-
    ( Fo1 == passif -> RS = 'nsubj:pass' ; RS = nsubj ),
    jetons_sujet(La, Su, La, RS, Sj),
    coordonnant(La, nie, F, L), Lien = [j(cc, F, L, 'CCONJ', p2, cc)],
    predicat(La, 1, Fo1, affirme, S1, racine-root, [], P1),
    predicat(La, 2, Fo2, affirme, S2, p1-conj, Lien, P2),
    append([Sj, P1, P2, [j(pt, '.', '.', 'PUNCT', p1, punct)]], Js), numeroter(Js, Ws).

verifier_ca(C) :-
    C = ca(La, Su, _, _, _-N1, _-N2),
    phrase_ca(C, Ws), texte_de(Ws, T),
    forall(option_i(O),
           ( options_de_nom(O, Os), lire_w(Os, La, Ws, T, Fs),
             es_de(Fs, T, N1, E1), es_de(Fs, T, N2, E2),
             ( Su = nom(_, S) -> es_de(Fs, T, S, Ss), affirmes(Fs, C-T-O-sujet, Ss) ; Ss = [] ),
             affirmes(Fs, C-T-O-premier, E1), affirmes(Fs, C-T-O-second, E2),
             sans_lien(Fs, C-T-O-premier, Ss, E1), sans_lien(Fs, C-T-O-second, Ss, E2),
             sans_lien(Fs, C-T-O-entre, E1, E2) )).

% -- 3 b. un membre du groupe, avec ou sans sa propre négation
%    fr : « Ce personnage est saint X [,] [et] pas|jamais saint Y » (conj, advmod) ; en : « and not », « never »
%    (« , not » est un cc chez UDPipe : limite déclarée, non tirée) ; adv = aucun : témoin, apposition sans négation
tirer_mb(mb(La, Su, Virgule, Et, Adv, T1-N1, T2-N2)) :-
    random_member(La, [fr, en]), findall(S, ( sujet(La, S), S \== pronom ), Ss), random_member(Su, Ss),
    random_member(Adv, [pas, jamais, aucun]), random_member(Virgule, [oui, non]), random_member(Et, [oui, non]),
    paire(La, T1, N1, T2, N2).

phrase_mb(mb(La, Su, Virgule, Et, Adv, T1-N1, T2-N2), Ws) :-
    jetons_sujet(La, Su, La, nsubj, Sj),
    ( La == fr
    -> P1 = [j(c1, est, 'être', 'AUX', p1, cop), j(p1, T1, T1, 'ADJ', racine, root), j(n1, N1, N1, 'PROPN', p1, 'flat:name')]
    ;  P1 = [j(c1, is, be, 'AUX', p1, cop), j(p1, T1, T1, 'PROPN', racine, root), j(n1, N1, N1, 'PROPN', p1, flat)] ),
    ( Virgule == oui, ( Adv == aucun ; La == en -> Et == oui ; true ) -> V = [j(v, ',', ',', 'PUNCT', p2, punct)]
    ; Adv == aucun -> V = [j(v, ',', ',', 'PUNCT', p2, punct)]
    ; V = [] ),
    second_membre(La, Et, Adv, T2, N2, P2),
    append([Sj, P1, V, P2, [j(pt, '.', '.', 'PUNCT', p1, punct)]], Js), numeroter(Js, Ws).
second_membre(fr, _, aucun, T, N, [j(p2, T, T, 'PROPN', p1, appos), j(n2, N, N, 'PROPN', p2, 'flat:name')]) :- !.
second_membre(en, _, aucun, T, N, [j(p2, T, T, 'PROPN', p1, appos), j(n2, N, N, 'PROPN', p2, flat)]) :- !.
second_membre(fr, Et, Adv, T, N, Js) :-
    ( Et == oui -> E = [j(cc, et, et, 'CCONJ', p2, cc)] ; E = [] ),
    append([E, [j(adv, Adv, Adv, 'ADV', p2, advmod), j(p2, T, T, 'VERB', p1, conj), j(n2, N, N, 'PROPN', p2, xcomp)]],
           Js).
second_membre(en, Et, Adv, T, N, Js) :-
    ( Adv == pas -> F = not, C = 'PART' ; F = never, C = 'ADV' ),
    ( ( Et == oui ; Adv == pas ) -> E = [j(cc, and, and, 'CCONJ', p2, cc)], R = conj ; E = [], R = appos ),
    append([E, [j(adv, F, F, C, p2, advmod), j(p2, T, T, 'PROPN', p1, R), j(n2, N, N, 'PROPN', p2, flat)]], Js).

verifier_mb(C) :-
    C = mb(La, nom(_, S), _, _, Adv, _-N1, _-N2),
    phrase_mb(C, Ws), texte_de(Ws, T),
    lire_w([], La, Ws, T, F0),
    forall(option_i(O),
           ( options_de_nom(O, Os), lire_w(Os, La, Ws, T, Fs),
             es_de(Fs, T, S, Ss), es_de(Fs, T, N1, E1), es_de(Fs, T, N2, E2),
             affirmes(Fs, C-T-O-sujet, Ss), affirmes(Fs, C-T-O-premier, E1),
             (   Adv == aucun
             ->  affirmes(Fs, C-T-O-apposition, E2)
             ;   non_affirmes(F0, Fs, C-T-O-nie, E2),
                 append(Ss, E1, Autres), sans_lien(Fs, C-T-O-nie, Autres, E2),
                 aucun_coref_vers_le_membre(Fs, C-T-O, Ss, E1, E2),
                 avec_lien(Fs, C-T-O-premier, Ss, E1) ) )).
% aucune paire coref directe entre le membre nié et le sujet ou le membre affirmé
aucun_coref_vers_le_membre(Fs, Contexte, Ss, E1, E2) :-
    append(Ss, E1, Autres),
    forall(( member(A, Autres), member(B, E2), A \== B ),
           verifie(Contexte, \+ ( member(coref(A, B), Fs) ; member(coref(B, A), Fs) ))).

:- begin_tests(portee013_generateur, [setup(installer), cleanup(ranger)]).

graine(fixee, G) :- graine_fixee(G).
graine(variable, G) :- graine_variable(G).

test(predicats_coordonnes, [forall(graine(Nom, G))]) :-
    format(user_error, "générateur 0.13, prédicats : graine ~w = ~w~n", [Nom, G]),
    set_random(seed(G)), forall(between(1, 150, _), ( tirer_cp(C), verifier_cp(C) )).
test(predicats_affirmes, [forall(graine(Nom, G))]) :-
    format(user_error, "générateur 0.13, prédicats affirmés : graine ~w = ~w~n", [Nom, G]),
    set_random(seed(G)), forall(between(1, 150, _), ( tirer_ca(C), verifier_ca(C) )).
test(membres_nies, [forall(graine(_, G))]) :-
    set_random(seed(G)), forall(between(1, 150, _), ( tirer_mb(C), verifier_mb(C) )).
test(tirages_non_vides, [forall(graine(_, G))]) :-
    set_random(seed(G)),
    findall(La-S-P, ( between(1, 150, _), tirer_cp(cp(La, Su, S, _, _, _, _)), ( Su == pronom -> P = pronom ; P = nom ) ),
            L0), sort(L0, L),
    forall(( member(La1, [fr, en]), member(S1, [nie, corrige]), member(P1, [nom, pronom]) ),
           assertion(memberchk(La1-S1-P1, L))),
    findall(La4-P4, ( between(1, 150, _), tirer_ca(ca(La4, Su4, _, _, _, _)),
                      ( Su4 == pronom -> P4 = pronom ; P4 = nom ) ), A0), sort(A0, As),
    assertion(As == [en-nom, en-pronom, fr-nom, fr-pronom]),
    findall(La2-A, ( between(1, 150, _), tirer_mb(mb(La2, _, _, _, A, _, _)) ), M0), sort(M0, M),
    forall(( member(La3, [fr, en]), member(A3, [pas, jamais, aucun]) ), assertion(memberchk(La3-A3, M))).

:- end_tests(portee013_generateur).
