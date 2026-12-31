/*  Ce qu'une notice dit de l'œuvre sans le montrer (docs/DISCOURS_SUR_L_OEUVRE.md 1.0) : option de sûreté `discours` de
    OEDIPAMAAS_SURETE, désactivée par défaut.

    Des règles qui ne font que retirer : `portee represente` devient `portee non_ancre`, rien d'autre ; une assertion de polarité
    neg n'est pas touchée. D1 à D3 cèdent devant l'ancrage restreint (interpretation:ancrer_restreint/5), que l'appelant calcule
    une fois par texte et passe ici ; D4 n'y regarde pas. Les classes sont des synsets racines de la ressource
    k/figuration_lexique.pl ; les mots de grammaire sont ceux du lecteur (interpretation.pl) ou écrits ici.

    retirer_le_discours(+Ts, +Ents, +Fr, +Fs0, -Fs)
        Fr : les assertions d'avant l'ancrage passées par l'ancrage restreint ; Fs0 : les assertions finales.  */
:- module(discours, [ retirer_le_discours/5 ]).
:- encoding(utf8).
:- use_module(library(apply)).
:- use_module(library(aggregate)).
:- use_module(library(error)).
:- use_module(library(lists)).
:- use_module(library(ordsets)).
:- use_module(library(pairs)).
:- use_module('../k/figuration_lexique', [classe_figuration/2]).

retirer_le_discours(Ts, Ents, Fr, Fs0, Fs) :-
    must_be(list, Fr), must_be(list, Fs0),
    b_getval(interpretation_langue, La),
    verifier_ressources(La),
    % D1 : le récit (l'expérience du passé narratif, avec les deux corrections de grammaire de pn_clause_passee/2)
    findall(A, ( member(portee(A, represente), Fs0), memberchk(portee(A, non_ancre), Fr),
                 interpretation:pn_assertion_au_passe(Ts, Ents, Fs0, A) ), D1),
    % D2 et D3 : les noms retirés, avec leurs propriétés ; D1 à D3 cèdent devant une ancre
    findall(T, ( member(T, Ts), praticien_nomme(Ts, La, T) ; objet_designe(Ts, La, T) ), Noms0),
    sort(Noms0, Noms),
    findall(A, ( member(T, Noms), assertion_du_nom(Ents, Fs0, T, A), memberchk(portee(A, non_ancre), Fr) ), D23),
    % D4 : la fiche technique ; les noms seuls, sans regarder l'ancrage (un nom lu comme nom propre : aussi son assertion nom)
    findall(T, fiche_technique(Ts, La, T), Fiches0),
    sort(Fiches0, Fiches),
    findall(A, ( member(T, Fiches), member(ent(E, _, _, T, _), Ents), ( A = E ; member(nom(A, E, _, _), Fs0) ) ), D4),
    append([D1, D23, D4], As0), sort(As0, As1),
    exclude(niee(Fs0), As1, As),
    maplist(hors_de_l_image(As), Fs0, Fs).

niee(Fs, A) :- memberchk(polarite(A, neg), Fs).

hors_de_l_image(As, portee(A, represente), portee(A, non_ancre)) :- ord_memberchk(A, As), !.
hors_de_l_image(_, F, F).

% les assertions d'un nom : son entité (dont il est le jeton tête) et les propriétés de celle-ci
assertion_du_nom(Ents, Fs, T, A) :-
    member(ent(E, _, _, T, _), Ents),
    ( A = E ; member(propriete(A, E, _, _), Fs) ).

% les connaissances doivent être là : une classe vide ferait une règle sans effet, en silence
verifier_ressources(La) :-
    (   once(wordnet:s(_, _, _, _, _, _)) -> true
    ;   throw(error(existence_error(connaissances, wordnet), option_surete(discours)))
    ),
    (   La == fr, \+ once(ressources:wolf(_, _))
    ->  throw(error(existence_error(connaissances, wolf), option_surete(discours)))
    ;   true
    ).

% --- Les classes (un seul sens suffit : les règles ne font que retirer) ----------------------------------------------------

lemme_dans(La, L, Classe) :- interpretation:sens_nominal(La, L, S), classe_figuration(Classe, S), !.
artefact_ou_ecrit(La, L) :-
    interpretation:sens_nominal(La, L, S), wordnet:lexfile(S, F), memberchk(F, ['noun.artifact', 'noun.communication']), !.

nom_commun(t(_, _, _, _, 'NOUN', _, _, _, _, _)).

% --- D2, le praticien nommé ------------------------------------------------------------------------------------------------

praticien_nomme(Ts, La, T) :-
    nom_commun(T), T = t(_, _, _, L, _, _, _, _, _, _), lemme_dans(La, L, praticien),
    once(( interpretation:designe(Ts, T) ; groupe_avec_un_nom_propre(Ts, T) )).

% apposition, compound ou flat dans un sens ou dans l'autre ; attribut d'un sujet nom propre ; complément en « as »,
% « comme », « en tant que » d'un verbe dont le sujet est un nom propre
groupe_avec_un_nom_propre(Ts, t(S, I, _, _, _, _, _, _, _, _)) :-
    interpretation:enfant(Ts, S, I, Rel, X), memberchk(Rel, [appos, compound, flat]), interpretation:propre(X).
groupe_avec_un_nom_propre(Ts, t(S, _, _, _, _, _, H, R, _, _)) :-
    H > 0, interpretation:rel_de_base(R, RB), memberchk(RB, [appos, compound, flat]),
    interpretation:jeton(Ts, S, H, X), interpretation:propre(X).
groupe_avec_un_nom_propre(Ts, t(S, I, _, _, _, _, _, _, _, _)) :-
    interpretation:enfant(Ts, S, I, cop, _), sujet_nom_propre(Ts, S, I).
groupe_avec_un_nom_propre(Ts, t(S, I, _, _, _, _, H, _, _, _)) :-
    H > 0, en_qualite_de(Ts, S, I),
    interpretation:jeton(Ts, S, H, V), V = t(_, _, _, _, C, _, _, _, _, _), memberchk(C, ['VERB', 'AUX']),
    sujet_nom_propre(Ts, S, H).

sujet_nom_propre(Ts, S, I) :-
    interpretation:enfant(Ts, S, I, nsubj, X), interpretation:propre(X), !.

en_qualite_de(Ts, S, I) :-
    interpretation:enfant(Ts, S, I, Rel, C), memberchk(Rel, [case, mark]),
    C = t(_, IC, Fo, _, _, _, _, _, _, _), downcase_atom(Fo, F),
    (   memberchk(F, [as, comme]) -> true
    ;   F == en, interpretation:enfant(Ts, S, IC, fixed, Tant), Tant = t(_, _, FoT, _, _, _, _, _, _, _), downcase_atom(FoT, tant)
    ), !.

% --- D3, l'objet désigné ---------------------------------------------------------------------------------------------------

% un nom commun qui n'est pas un nom de pont
candidat_objet(T) :- nom_commun(T), T = t(_, _, _, L, _, _, _, _, _, _), \+ interpretation:nom_de_pont(L).

objet_designe(Ts, La, X) :-
    member(T, Ts), candidat_objet(T),
    (   ( d3_a(Ts, La, T) ; d3_b(Ts, La, T) )
    ->  ( X = T ; complement_d_oeuvre(Ts, La, T, X) )                 % D3-c
    ;   d3_d(Ts, T), X = T
    ).

% D3-a : « this cup », « cette assiette », sauf si le lemme est déjà apparu avec un déterminant indéfini
d3_a(Ts, La, T) :-
    T = t(S, I, _, L, _, _, _, _, _, _),
    determinant(Ts, S, I, D), interpretation:trait(D, 'PronType', 'Dem'),
    artefact_ou_ecrit(La, L),
    \+ deja_indefini(Ts, T), !.

deja_indefini(Ts, t(S, I, _, L, _, _, _, _, _, _)) :-
    member(P, Ts), P = t(SP, IP, _, L, 'NOUN', _, _, _, _, _), SP-IP @< S-I,
    determinant(Ts, SP, IP, D),
    ( interpretation:trait(D, 'Definite', 'Ind') ; interpretation:trait(D, 'PronType', 'Ind') ), !.

% D3-b : de la classe oeuvre, sujet défini ou possédé, ou précédé de « each » / « chaque »
d3_b(Ts, La, T) :-
    T = t(S, I, _, L, _, _, _, R, _, _),
    once(( chaque(Ts, S, I)
         ; interpretation:rel_de_base(R, nsubj), defini_ou_possede(Ts, S, I) )),
    lemme_dans(La, L, oeuvre).

determinant(Ts, S, I, D) :- interpretation:enfant(Ts, S, I, det, D).

chaque(Ts, S, I) :-
    determinant(Ts, S, I, t(_, _, Fo, L, _, _, _, _, _, _)), downcase_atom(Fo, F),
    ( memberchk(F, [each, chaque]) ; memberchk(L, [each, chaque]) ), !.

defini_ou_possede(Ts, S, I) :-
    determinant(Ts, S, I, D), D = t(_, _, _, L, _, _, _, _, _, _),
    (   interpretation:trait(D, 'Definite', 'Def')
    ;   interpretation:trait(D, 'Poss', 'Yes')
    ;   memberchk(L, [son, his, her, its, their])
    ), !.
defini_ou_possede(Ts, S, I) :-
    member(t(S, _, _, _, _, _, I, 'nmod:poss', _, _), Ts), !.

% D3-c : les compléments (nmod sans préposition de lieu, compound) de la classe oeuvre, et leurs compound
complement_d_oeuvre(Ts, La, t(S, I, _, _, _, _, _, _, _, _), X) :-
    interpretation:enfant(Ts, S, I, Rel, C), memberchk(Rel, [nmod, compound]),
    candidat_objet(C), C = t(_, IC, _, LC, _, _, _, _, _, _),
    \+ ( Rel == nmod, preposition_de_lieu(Ts, S, IC) ),
    lemme_dans(La, LC, oeuvre),
    ( X = C ; interpretation:enfant(Ts, S, IC, compound, X), candidat_objet(X) ).

preposition_de_lieu(Ts, S, I) :-
    interpretation:enfant(Ts, S, I, case, t(_, _, _, L, _, _, _, _, _, _)), interpretation:lieu_case(L), !.

% D3-d : l'œuvre désignée de la règle X2 (portees), écrite ici non_ancre
d3_d(Ts, T) :-
    (   interpretation:option_surete(certain) -> interpretation:l_oeuvre_certaine(T) ; interpretation:l_oeuvre(T) ),
    interpretation:designe(Ts, T),
    \+ interpretation:objet_d_une_action_de_figure(Ts, T), !.

% --- D4, la fiche technique ------------------------------------------------------------------------------------------------

% fiche_technique(+Ts, +La, -T) : T est un nom (de la liste ou des compléments) d'une fiche technique, et de l'une des deux
% classes matiere_ou_outil et oeuvre
fiche_technique(Ts, La, T) :-
    racine_de_fiche(Ts, Racine),
    liste_de_fiche(Ts, Racine, Liste),
    complements_de_fiche(Ts, Liste, Complements),
    append(Liste, Complements, Tous0), sort(Tous0, Tous),
    maplist(classer(La, Racine), Tous, Classes),
    pairs_keys_values(Paires, Tous, Classes),
    est_une_fiche(Racine, Liste, Paires),
    member(T-c(M, O, _), Paires), ( M == true ; O == true ).

% une phrase sans verbe conjugué (hors de la racine, dont la catégorie est acceptée quelle qu'elle soit), sans sujet, sans
% objet ni auxiliaire ; la racine n'a pas de déterminant et n'est pas un nom de pont
racine_de_fiche(Ts, Racine) :-
    member(Racine, Ts), Racine = t(S, I, _, L, _, _, 0, _, _, _),
    \+ ( member(X, Ts), X = t(S, IX, _, _, CX, _, _, _, _, _), IX \== I, memberchk(CX, ['VERB', 'AUX']),
         interpretation:trait(X, 'VerbForm', 'Fin') ),
    \+ ( member(t(S, _, _, _, _, _, _, R, _, _), Ts), interpretation:rel_de_base(R, RB),
         memberchk(RB, [nsubj, csubj, obj, iobj, aux]) ),
    \+ determinant(Ts, S, I, _),
    \+ interpretation:nom_de_pont(L).

% la liste : la racine et ses conj
liste_de_fiche(Ts, Racine, [Racine|Cs]) :-
    Racine = t(S, I, _, _, _, _, _, _, _, _),
    findall(C, interpretation:enfant(Ts, S, I, conj, C), Cs).

% les compléments : nmod, appos, compound, flat et obl nominaux de la liste, avec leurs conj et nmod
complements_de_fiche(Ts, Liste, Complements) :-
    findall(C, ( member(t(S, I, _, _, _, _, _, _, _, _), Liste),
                 interpretation:enfant(Ts, S, I, Rel, C), memberchk(Rel, [nmod, appos, compound, flat, obl]),
                 interpretation:nominal(C) ),
            Directs),
    findall(C2, ( member(t(S, I, _, _, _, _, _, _, _, _), Directs),
                  interpretation:enfant(Ts, S, I, Rel, C2), memberchk(Rel, [conj, nmod]), interpretation:nominal(C2) ),
            Seconds),
    append(Directs, Seconds, Cs0), sort(Cs0, Complements).

% c(Matiere, Oeuvre, Neutre) : un nom absent de la ressource est neutre. L'analyseur se trompant sur la catégorie de la
% racine (« Fusain » en adjectif, « Lavis » en verbe ou en nom propre), une racine qui n'est pas lue comme un nom commun et
% n'a pas de sens nominal sous son lemme est cherchée sous sa forme en minuscules.
classer(La, Racine, T, c(M, O, N)) :-
    T = t(_, _, Fo, L0, C, _, _, _, _, _),
    (   interpretation:sens_nominal(La, L0, _) -> L = L0, N = false
    ;   T == Racine, C \== 'NOUN', downcase_atom(Fo, F), interpretation:sens_nominal(La, F, _) -> L = F, N = false
    ;   L = L0, N = true
    ),
    ( lemme_dans(La, L, matiere_ou_outil) -> M = true ; M = false ),
    ( lemme_dans(La, L, oeuvre) -> O = true ; O = false ).

% la racine est de la classe oeuvre ; ou deux noms au moins de la liste et des compléments sont de la classe matiere_ou_outil
% (ou un seul avec un nom neutre), et au plus la moitié de la liste est hors des deux classes
est_une_fiche(Racine, Liste, Paires) :-
    memberchk(Racine-c(_, O, _), Paires),
    (   O == true -> true
    ;   aggregate_all(count, member(_-c(true, _, _), Paires), NM),
        ( NM >= 2 -> true ; NM =:= 1, memberchk(_-c(_, _, true), Paires) ),
        aggregate_all(count, ( member(X, Liste), memberchk(X-c(false, false, false), Paires) ), Hors),
        length(Liste, Long), 2 * Hors =< Long
    ).
