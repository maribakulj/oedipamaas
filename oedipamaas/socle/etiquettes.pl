/*  De quoi parle l'appui d'un code (docs/ETIQUETTE_APPUI.md 1.2) : option de sûreté `etiquettes` de OEDIPAMAAS_SURETE, désactivée
    par défaut. Rien n'est retiré et aucune assertion n'est écrite : les étiquettes sortent à part, aucun composant du raisonnement
    ne les lit.

    Les noms reconnus sont ceux de D2, D3 et D4 (discours.pl, ses prédicats repris tels quels) ; s'y ajoutent les signes qu'un
    praticien est figuré (E-sujet). Les classes sont des synsets racines de la ressource k/figuration_lexique.pl.

    etiqueter_les_appuis(+Ts, +Ents, +Fr, +Fs, +Titres, -Etiquettes)
        Fr : les assertions d'avant l'ancrage passées par l'ancrage restreint ; Fs : les assertions d'avant le retrait de discours ;
        Titres : les titres déclarés, jamais analysés (on compare leurs mots). Etiquettes : liste triée de
        etiquette(Assertion, Valeur, Regles), une au plus par assertion ; Valeur : oeuvre | mention | indetermine.
    etiquette_du_code(+ParPreuve, -Champ)
        ParPreuve : pour chaque preuve acceptée d'un code, la liste Valeur-Regles de ses témoins étiquetés ; Champ : le champ
        `perimetre_appui` du code ; échoue si le code n'en a pas (§ 3).  */
:- module(etiquettes, [ etiqueter_les_appuis/6, etiquette_du_code/2 ]).
:- encoding(utf8).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(lists)).
:- use_module(library(ordsets)).
:- use_module(library(pairs)).
:- use_module(library(unicode)).
:- use_module(discours, []).

etiqueter_les_appuis(Ts, Ents, Fr, Fs, Titres, Etiquettes) :-
    must_be(list, Ts), must_be(list, Ents), must_be(list, Fr), must_be(list, Fs),
    must_be(list(string), Titres),
    b_getval(interpretation_langue, La),
    verifier_ressources(La),
    % D2 : le praticien nommé ; il cède devant une ancre
    findall(T, ( member(T, Ts), discours:praticien_nomme(Ts, La, T) ), Praticiens0),
    sort(Praticiens0, Praticiens),
    valeur_du_praticien(Ts, La, Praticiens, Titres, ValeurD2),
    findall(A-ValeurD2, ( member(T, Praticiens), assertion_posee(Ents, Fs, T, A), sans_ancre(Fr, A) ), D2),
    % D3 et D4 : l'objet désigné, qui cède devant une ancre, et la fiche technique, qui n'y regarde pas
    findall(T-R, nom_designe(Ts, La, T, R), Designes0),
    sort(Designes0, Designes),
    findall(T, discours:fiche_technique(Ts, La, T), Fiches0),
    sort(Fiches0, Fiches),
    findall(A-V, ( member(T-R, Designes), assertion_posee(Ents, Fs, T, A), sans_ancre(Fr, A),
                   valeur_de_l_objet(La, Designes, Fiches, T, R, V) ), D3),
    findall(A-(oeuvre-['D4']), ( member(T, Fiches), assertion_posee(Ents, Fs, T, A) ), D4),
    append([D2, D3, D4], Paires0),
    sort(Paires0, Paires),
    group_pairs_by_key(Paires, Groupes),
    maplist(etiquette_de_l_assertion, Groupes, Etiquettes).

% les connaissances doivent être là : une classe vide ferait une étiquette manquante, en silence (mêmes conditions que discours)
verifier_ressources(La) :-
    (   once(wordnet:s(_, _, _, _, _, _)) -> true
    ;   throw(error(existence_error(connaissances, wordnet), option_surete(etiquettes)))
    ),
    (   La == fr, \+ once(ressources:wolf(_, _))
    ->  throw(error(existence_error(connaissances, wolf), option_surete(etiquettes)))
    ;   true
    ).

% les assertions d'un nom (§ 2 : entité, nom/4, propriétés) qui peuvent être étiquetées : de portée represente, non niées
assertion_posee(Ents, Fs, T, A) :-
    discours:assertion_du_nom(Ents, Fs, T, A),
    memberchk(portee(A, represente), Fs),
    \+ memberchk(polarite(A, neg), Fs).

sans_ancre(Fr, A) :- memberchk(portee(A, non_ancre), Fr).

% --- D3, avec sa règle --------------------------------------------------------------------------------------------------------

% la même marche que discours:objet_designe/3, qui ne dit pas sa règle
nom_designe(Ts, La, X, Regle) :-
    member(T, Ts), discours:candidat_objet(T),
    (   ( discours:d3_a(Ts, La, T), R = 'D3-a' ; discours:d3_b(Ts, La, T), R = 'D3-b' )
    ->  ( X = T, Regle = R ; discours:complement_d_oeuvre(Ts, La, T, X), Regle = 'D3-c' )
    ;   discours:d3_d(Ts, La, T), X = T, Regle = 'D3-d'
    ).

% D3 donne oeuvre, sauf ce que E-pluriel et E-sens rendent douteux ; un nom que D4 reconnaît aussi y échappe
valeur_de_l_objet(La, Designes, Fiches, T, Regle, Valeur-[Regle|Doutes]) :-
    (   memberchk(T, Fiches) -> Doutes = []
    ;   findall(E, doute(E, La, Designes, T, Regle), Doutes)
    ),
    ( Doutes == [] -> Valeur = oeuvre ; Valeur = indetermine ).

% E-pluriel : un nom au pluriel que seules D3-b ou D3-d reconnaissent
doute('E-pluriel', _, Designes, T, Regle) :-
    memberchk(Regle, ['D3-b', 'D3-d']),
    interpretation:trait(T, 'Number', 'Plur'),
    \+ ( member(T-R, Designes), \+ memberchk(R, ['D3-b', 'D3-d']) ).
% E-sens : un nom qui a un sens d'artefact ou d'écrit sans nommer une œuvre (D3-b et D3-c l'exigent déjà)
doute('E-sens', La, _, T, Regle) :-
    memberchk(Regle, ['D3-a', 'D3-d']),
    \+ interpretation:l_oeuvre_certaine(T),
    \+ ( discours:mots_lus(T, Ms), discours:nomme_une_oeuvre(La, Ms) ).

% Conflit : oeuvre et mention sur une même assertion font indetermine
etiquette_de_l_assertion(A-Paires, etiquette(A, Valeur, Regles)) :-
    pairs_keys_values(Paires, Valeurs0, ListesDeRegles),
    sort(Valeurs0, Valeurs),
    ( Valeurs = [Valeur] -> true ; Valeur = indetermine ),
    append(ListesDeRegles, Regles0),
    sort(Regles0, Regles).

% --- E-sujet : un signe qu'un praticien est figuré ----------------------------------------------------------------------------

valeur_du_praticien(_, _, [], _, mention-['D2']) :- !.
valeur_du_praticien(Ts, La, Praticiens, Titres, Valeur) :-
    (   signe_de_figure(Ts, La, Praticiens, Titres) -> Valeur = indetermine-['D2', 'E-sujet'] ; Valeur = mention-['D2'] ).

signe_de_figure(Ts, La, Praticiens, Titres) :-
    (   s1_autoportrait(Ts, La)
    ;   s2_portrait(Ts, La, Praticiens)
    ;   s3_figuration(Ts, La)
    ;   s4_titre(Ts, Praticiens, Titres)
    ), !.

% S1
s1_autoportrait(Ts, La) :- member(T, Ts), nom_de_la_classe(Ts, La, T, autoportrait).

% S2 : un portrait dont un complément est un nom de D2, ou partage un nom propre avec le groupe d'un nom de D2
s2_portrait(Ts, La, Praticiens) :-
    member(T, Ts), nom_de_la_classe(Ts, La, T, portrait),
    complement_du_portrait(Ts, T, C),
    (   memberchk(C, Praticiens)
    ;   noms_propres_du_complement(Ts, C, Ns), mots_des_jetons(Ns, Ms),
        member(P, Praticiens), groupe(Ts, P, G), mots_des_jetons(G, Mg), ord_intersect(Ms, Mg)
    ).

% nmod (nmod:poss compris : la relation de base), compound, appos, flat, et leurs conjoints
complement_du_portrait(Ts, t(S, I, _, _, _, _, _, _, _, _), C) :-
    interpretation:enfant(Ts, S, I, Rel, C0), memberchk(Rel, [nmod, compound, appos, flat]),
    soi_ou_conjoint(Ts, C0, C).
soi_ou_conjoint(_, C, C).
soi_ou_conjoint(Ts, t(S, I, _, _, _, _, _, _, _, _), C) :-
    interpretation:enfant(Ts, S, I, conj, C0), soi_ou_conjoint(Ts, C0, C).

noms_propres_du_complement(Ts, C, Noms) :-
    findall(N, ( sous_noms(Ts, [flat, compound, appos], C, N), interpretation:propre(N) ), Ns0),
    ( interpretation:propre(C) -> Ns1 = [C|Ns0] ; Ns1 = Ns0 ),
    sort(Ns1, Noms).

sous_noms(Ts, Rels, t(S, I, _, _, _, _, _, _, _, _), N) :-
    interpretation:enfant(Ts, S, I, Rel, C), memberchk(Rel, Rels),
    ( N = C ; sous_noms(Ts, Rels, C, N) ).

% le groupe d'un nom de D2 : les noms propres que D2 lui rattache, avec leurs flat et compound (le nom de D2 exclu)
groupe(Ts, P, Groupe) :-
    findall(N, nom_du_groupe(Ts, P, N), Ns),
    sort(Ns, Groupe).

nom_du_groupe(Ts, P, N) :-
    rattache(Ts, P, R),
    ( N = R ; sous_noms_sans(Ts, P, R, N) ).

sous_noms_sans(Ts, P, t(S, I, _, _, _, _, _, _, _, _), N) :-
    interpretation:enfant(Ts, S, I, Rel, C), memberchk(Rel, [flat, compound]), C \== P,
    ( N = C ; sous_noms_sans(Ts, P, C, N) ).

% les rattachements de discours:groupe_avec_un_nom_propre/2, avec le nom propre
rattache(Ts, t(S, I, _, _, _, _, _, _, _, _), X) :-
    interpretation:enfant(Ts, S, I, Rel, X), memberchk(Rel, [appos, flat]), interpretation:propre(X).
rattache(Ts, t(S, _, _, _, _, _, H, R, _, _), X) :-
    H > 0, interpretation:rel_de_base(R, RB), memberchk(RB, [appos, compound, flat]),
    interpretation:jeton(Ts, S, H, X), interpretation:propre(X).
rattache(Ts, t(S, I, _, _, _, _, _, _, _, _), X) :-
    interpretation:enfant(Ts, S, I, cop, _),
    interpretation:enfant(Ts, S, I, nsubj, X), interpretation:propre(X).
rattache(Ts, t(S, I, _, _, _, _, H, _, _, _), X) :-
    H > 0, discours:en_qualite_de(Ts, S, I),
    interpretation:jeton(Ts, S, H, V), V = t(_, _, _, _, C, _, _, _, _, _), memberchk(C, ['VERB', 'AUX']),
    \+ interpretation:enfant(Ts, S, H, obj, _),
    interpretation:enfant(Ts, S, H, nsubj, X), interpretation:propre(X).

% S3 : un nom de praticien, reconnu ou non par D2, objet ou attribut d'un verbe de figuration, ou un tel verbe à objet réfléchi
s3_figuration(Ts, La) :-
    (   member(P, Ts), discours:nom_commun(P), objet_ou_attribut(Ts, P),
        discours:mots_lus(P, Ms), discours:dans_la_classe(La, Ms, praticien)
    ;   member(V, Ts), verbe_a_se_montrer(V), objet_reflechi(Ts, V)
    ).

verbe_de_figuration(t(_, _, _, L, 'VERB', _, _, _, _, _)) :- interpretation:verbe_de_figuration(L).

% « he presents himself as » est l'exemple de la spécification, et « present » n'est pas un verbe de figuration de X2 : il
% n'est compté qu'avec un objet réfléchi
verbe_a_se_montrer(V) :- verbe_de_figuration(V), !.
verbe_a_se_montrer(t(_, _, _, L, 'VERB', _, _, _, _, _)) :- memberchk(L, [present, présenter]).

objet_reflechi(Ts, t(S, I, _, _, _, _, _, _, _, _)) :-
    interpretation:enfant(Ts, S, I, Rel, X), memberchk(Rel, [obj, iobj, expl]),
    interpretation:pn_reflechi(X).

objet_ou_attribut(Ts, T) :-
    (   objet_de_figuration(Ts, T) -> true
    ;   attribut_de_figuration(Ts, T) -> true
    ;   participe_de_figuration(Ts, T) -> true
    % l'apposé, le membre d'un nom en plusieurs mots ou le conjoint d'un objet l'est aussi
    ;   meme_place(Ts, T, Tete), objet_ou_attribut(Ts, Tete)
    ).

meme_place(Ts, t(S, _, _, _, _, _, H, R, _, _), Tete) :-
    H > 0, interpretation:rel_de_base(R, RB), interpretation:jeton(Ts, S, H, Tete),
    (   memberchk(RB, [appos, flat, conj]) -> true
    ;   RB == compound, interpretation:propre(Tete)
    ).

% objet direct, ou sujet d'un passif (« the artist is depicted »)
objet_de_figuration(Ts, t(S, _, _, _, _, _, H, R, _, _)) :-
    H > 0, ( R == 'nsubj:pass' -> true ; interpretation:rel_de_base(R, obj) ),
    interpretation:jeton(Ts, S, H, V), verbe_de_figuration(V).

% xcomp, ou complément en « as », « comme », « en tant que », « en » du verbe ou de son objet
attribut_de_figuration(Ts, T) :-
    T = t(S, I, _, _, _, _, H, R, _, _), H > 0, interpretation:jeton(Ts, S, H, G),
    (   interpretation:rel_de_base(R, xcomp), verbe_de_figuration(G) -> true
    ;   ( discours:en_qualite_de(Ts, S, I) -> true ; preposition_en(Ts, S, I) ),
        ( verbe_de_figuration(G) -> true ; objet_de_figuration(Ts, G) )
    ).

preposition_en(Ts, S, I) :-
    interpretation:enfant(Ts, S, I, case, t(_, _, Fo, _, _, _, _, _, _, _)), downcase_atom(Fo, en), !.

% « the painter shown at his easel », « the sculptor who is depicted » : le nom complété par un participe passé sans objet, ou
% par une relative passive, du verbe de figuration
participe_de_figuration(Ts, t(S, I, _, _, _, _, _, _, _, _)) :-
    interpretation:enfant(Ts, S, I, acl, V), verbe_de_figuration(V),
    V = t(_, IV, _, _, _, _, _, _, _, _),
    (   interpretation:trait(V, 'VerbForm', 'Part'), interpretation:trait(V, 'Tense', 'Past'),
        \+ interpretation:enfant(Ts, S, IV, obj, _)
    ->  true
    ;   interpretation:enfant(Ts, S, IV, nsubj, X), X = t(_, _, _, _, _, _, _, 'nsubj:pass', _, _),
        interpretation:trait(X, 'PronType', 'Rel')
    ).

% S4 : le titre déclaré contient un nom propre du groupe d'un nom de D2
s4_titre(Ts, Praticiens, Titres) :-
    member(Titre, Titres), mots_compares(Titre, Mt),
    member(P, Praticiens), groupe(Ts, P, G), mots_des_jetons(G, Mg), ord_intersect(Mt, Mg).

% --- Les mots -----------------------------------------------------------------------------------------------------------------

% les classes des signes, sur les noms communs et propres : le lemme et la forme en minuscules, et le mot à trait d'union que
% l'analyseur a séparé (« Self - portrait »)
nom_de_la_classe(Ts, La, T, Classe) :-
    T = t(_, _, _, _, C, _, _, _, _, _), memberchk(C, ['NOUN', 'PROPN']),
    mots_du_nom(Ts, T, Ms),
    discours:dans_la_classe(La, Ms, Classe), !.

mots_du_nom(Ts, T, Mots) :-
    T = t(_, _, Fo, L, _, _, _, _, _, _),
    downcase_atom(L, Lm), downcase_atom(Fo, F),
    sort([Lm, F], Simples),
    findall(M, ( member(B, Simples), variante(Ts, T, B, M) ), Variantes),
    append(Simples, Variantes, Tous),
    sort(Tous, Mots).

% « a-b » et « ab » quand a est séparé de b par un trait d'union ou le complète en composé ; et « auto-portrait » sans trait
variante(Ts, T, B, M) :-
    premiere_partie(Ts, T, A),
    ( atomic_list_concat([A, B], '-', M) ; atom_concat(A, B, M) ).
variante(_, _, B, M) :-
    atomic_list_concat(Ps, '-', B), Ps = [_, _|_], atomic_list_concat(Ps, M).

premiere_partie(Ts, t(S, I, _, _, _, _, _, _, _, _), A) :-
    J is I - 1,
    interpretation:jeton(Ts, S, J, P), P = t(_, _, Fo, _, _, _, H, R, _, _),
    (   Fo == '-'
    ->  K is I - 2, interpretation:jeton(Ts, S, K, Q), Q = t(_, _, FoQ, _, _, _, _, _, _, _), downcase_atom(FoQ, A)
    ;   H == I, interpretation:rel_de_base(R, compound), downcase_atom(Fo, A)
    ).

% la comparaison des noms : sur les formes, sans casse ni accents, pour les mots d'au moins trois lettres
mots_des_jetons(Jetons, Mots) :-
    findall(M, ( member(t(_, _, Fo, _, _, _, _, _, _, _), Jetons), mots_compares(Fo, Ms), member(M, Ms) ), Ms0),
    sort(Ms0, Mots).

mots_compares(Texte, Mots) :-
    unicode_nfd(Texte, D),
    atom_codes(D, Cs0),
    exclude(accent_combinant, Cs0, Cs1),
    maplist(lettre_ou_blanc, Cs1, Cs),
    atom_codes(A, Cs),
    atomic_list_concat(Parties, ' ', A),
    findall(M, ( member(P, Parties), atom_length(P, N), N >= 3, downcase_atom(P, M) ), Ms),
    sort(Ms, Mots).

accent_combinant(C) :- C >= 0x0300, C =< 0x036F.
lettre_ou_blanc(C, R) :- ( code_type(C, alpha) -> R = C ; R = 0' ).

% --- L'étiquette d'un code (§ 3) ----------------------------------------------------------------------------------------------

etiquette_du_code(ParPreuve, _{etiquette: E, regles: Regles, version: "1.0"}) :-
    must_be(list(list), ParPreuve),
    ParPreuve \== [],
    \+ memberchk([], ParPreuve),                             % une preuve sans étiquette : le code n'en a pas
    append(ParPreuve, Temoins),
    pairs_keys_values(Temoins, Valeurs0, ListesDeRegles),
    sort(Valeurs0, Valeurs),
    ( Valeurs = [V] -> true ; V = indetermine ),
    atom_string(V, E),
    append(ListesDeRegles, Regles0),
    sort(Regles0, Regles1),
    maplist(atom_string, Regles1, Regles).
