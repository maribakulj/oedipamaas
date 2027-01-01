/*  De quoi parle l'appui d'un code (docs/ETIQUETTE_APPUI.md 1.3) : option de sûreté `etiquettes` de OEDIPAMAAS_SURETE, désactivée
    par défaut. Rien n'est retiré et aucune assertion n'est écrite : les étiquettes sortent à part, aucun composant du raisonnement
    ne les lit.

    Les noms reconnus sont ceux de D2, D3 et D4 (discours.pl, ses prédicats repris tels quels) ; les doutes du § 2 les font passer
    à indetermine. Les classes de sens sont des synsets racines de la ressource k/figuration_lexique.pl ; la classe lexicale du
    nom de l'œuvre est dans k/etiquette_lexique.pl.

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
:- use_module('../k/etiquette_lexique', [nom_de_l_oeuvre/2]).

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
                   valeur_de_l_objet(Ts, La, Fs, Designes, Fiches, T, A, [R], V) ), D3),
    findall(A-V, ( member(T, Fiches), assertion_posee(Ents, Fs, T, A),
                   valeur_de_l_objet(Ts, La, Fs, Designes, Fiches, T, A, ['D4'], V) ), D4),
    append([D2, D3, D4], Paires0),
    sort(Paires0, Paires),
    group_pairs_by_key(Paires, Groupes),
    maplist(etiquette_de_l_assertion, Groupes, Etiquettes0),
    coreferences(Ents, Fs, Etiquettes0, Etiquettes).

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

% D3 et D4 donnent oeuvre, sauf ce que les doutes du § 2 rendent douteux ; ils se cumulent
valeur_de_l_objet(Ts, La, Fs, Designes, Fiches, T, A, RegleD, Valeur-Regles) :-
    findall(E, doute(E, Ts, La, Designes, Fiches, T, RegleD), Doutes0),
    (   composant_sans_oeuvre(Ts, La, Fs, T, A) -> Doutes1 = ['E-complement'|Doutes0] ; Doutes1 = Doutes0 ),
    sort(Doutes1, Doutes),
    ( Doutes == [] -> Valeur = oeuvre ; Valeur = indetermine ),
    append(RegleD, Doutes, Regles).

% E-pluriel : un nom au pluriel que seules D3-b ou D3-d reconnaissent
doute('E-pluriel', _, _, Designes, Fiches, T, [Regle]) :-
    memberchk(Regle, ['D3-b', 'D3-d']),
    \+ memberchk(T, Fiches),
    interpretation:trait(T, 'Number', 'Plur'),
    \+ ( member(T-R, Designes), \+ memberchk(R, ['D3-b', 'D3-d']) ).
% E-sens : un nom reconnu par D3-a ou D3-d qui n'est pas un nom d'œuvre (D4 y échappe : la fiche désigne l'œuvre)
doute('E-sens', _, La, _, Fiches, T, [Regle]) :-
    memberchk(Regle, ['D3-a', 'D3-d']),
    \+ memberchk(T, Fiches),
    \+ nom_d_oeuvre(La, T).
% E-complement : un composé reconnu par D3-c, ou par D4 sous un nom d'œuvre, qui n'est pas un nom d'œuvre ; un complément en
% « of » / « de » d'un nom d'œuvre, ou un nom qui en dépend
doute('E-complement', Ts, La, Designes, Fiches, T, _) :-
    (   memberchk(T-'D3-c', Designes), \+ nom_d_oeuvre(La, T) -> true
    ;   memberchk(T, Fiches), composant_d_une_oeuvre(Ts, La, T) -> true
    ;   dans_un_complement(Ts, La, T, [])
    ).
% E-reprise : un nom défini ou démonstratif dont le lemme est déjà apparu avec un déterminant indéfini
doute('E-reprise', Ts, _, _, _, T, _) :-
    defini_ou_demonstratif(Ts, T),
    once(( discours:deja_indefini(Ts, T) ; deja_compte(Ts, T) )).

% le même lemme déjà apparu avec un numéral (« two paintings »)
deja_compte(Ts, t(S, I, _, L, _, _, _, _, _, _)) :-
    member(t(SP, IP, _, L, 'NOUN', _, _, _, _, _), Ts), SP-IP @< S-I,
    member(t(SP, _, _, _, 'NUM', _, IP, R, _, _), Ts), interpretation:rel_de_base(R, nummod).

% un nom d'œuvre : il nomme une œuvre (D3-b), ou a un lien lexical certain avec la création, la représentation ou l'art (X2), ou
% est le nom même de l'œuvre. La catégorie n'est pas regardée : l'analyseur se trompe sur la racine d'une fiche (« Buste » adverbe)
nom_d_oeuvre(La, t(_, _, Fo, L, _, _, _, _, _, _)) :-
    lemme_forme_et_singulier(L, Fo, Mots),
    once(( discours:nomme_une_oeuvre(La, Mots)
         ; interpretation:ancre_de_l_oeuvre(La, A), interpretation:lien_lexical_certain(La, L, A)
         ; member(M, Mots), nom_de_l_oeuvre(La, M) )).

% un composé sous un nom d'œuvre qui n'est pas lui-même un nom d'œuvre (« flower drawings »)
composant_d_une_oeuvre(Ts, La, t(S, I, Fo, L, C, Tr, H, R, De, Fi)) :-
    M = t(S, I, Fo, L, C, Tr, H, R, De, Fi),
    H > 0, interpretation:jeton(Ts, S, H, Tete),
    composant(La, M), nom_d_oeuvre(La, Tete), \+ nom_d_oeuvre(La, M).

composant(_, t(_, _, _, _, _, _, _, R, _, _)) :- interpretation:rel_de_base(R, compound), !.
% l'analyseur fait d'un nom anglais qui en précède un autre une épithète (« Flower drawings ») : un mot qui est un nom et
% n'est pas un adjectif pour WordNet
composant(en, t(_, _, _, L, C, _, _, R, _, _)) :-
    memberchk(C, ['ADJ', 'NOUN', 'PROPN']), interpretation:rel_de_base(R, amod),
    downcase_atom(L, Lm),
    once(wordnet:s(_, _, Lm, n, _, _)),
    \+ ( wordnet:s(_, _, Lm, Type, _, _), memberchk(Type, [a, s]) ).

% le même doute pour la propriété que le lecteur tire d'un tel composé du nom
composant_sans_oeuvre(Ts, La, Fs, t(S, I, _, _, _, _, _, _, _, _), A) :-
    memberchk(propriete(A, _, _, passage_de(M)), Fs),
    M = t(S, _, _, _, _, _, I, _, _, _),
    composant_d_une_oeuvre(Ts, La, M).

% le jeton, ou l'une de ses têtes, est complément en « of » / « de » d'un nom d'œuvre (le chemin des têtes est coupé s'il boucle)
dans_un_complement(Ts, La, T, Vus) :-
    T = t(S, I, _, _, _, _, H, _, _, _),
    H > 0, \+ memberchk(I, Vus),
    interpretation:jeton(Ts, S, H, Tete),
    (   complement_en_de(Ts, T), nom_d_oeuvre(La, Tete) -> true
    ;   dans_un_complement(Ts, La, Tete, [I|Vus])
    ).

% `obl` aussi : l'analyseur y met le complément d'une racine qu'il prend pour un verbe ou un adverbe (« Buste du sculpteur »)
complement_en_de(Ts, t(S, I, _, _, _, _, H, R, _, _)) :-
    (   interpretation:rel_de_base(R, nmod) -> R \== 'nmod:poss'
    ;   interpretation:rel_de_base(R, obl),
        interpretation:jeton(Ts, S, H, t(_, _, _, _, C, _, _, _, _, _)), \+ memberchk(C, ['VERB', 'AUX'])
    ),
    interpretation:enfant(Ts, S, I, case, t(_, _, Fo, L, _, _, _, _, _, _)),
    downcase_atom(Fo, F), downcase_atom(L, Lm),
    ( preposition_de(F) -> true ; preposition_de(Lm) ), !.

preposition_de(M) :- memberchk(M, [of, de, 'd\'', 'd’', du, des]).

defini_ou_demonstratif(Ts, t(S, I, _, _, _, _, _, _, _, _)) :-
    interpretation:enfant(Ts, S, I, det, D), D = t(_, _, Fo, _, _, _, _, _, _, _), downcase_atom(Fo, F),
    (   interpretation:trait(D, 'Definite', 'Def') -> true
    ;   interpretation:trait(D, 'PronType', 'Dem') -> true
    ;   memberchk(F, [the, this, that, these, those, le, la, les, 'l\'', 'l’', ce, cet, cette, ces])
    ), !.

% Conflit : oeuvre et mention sur une même assertion font indetermine
etiquette_de_l_assertion(A-Paires, etiquette(A, Valeur, Regles)) :-
    pairs_keys_values(Paires, Valeurs0, ListesDeRegles),
    sort(Valeurs0, Valeurs),
    ( Valeurs = [Valeur] -> true ; Valeur = indetermine ),
    append(ListesDeRegles, Regles0),
    sort(Regles0, Regles).

% --- E-coref ------------------------------------------------------------------------------------------------------------------

% le noyau ne garde qu'un appui par atome et par référent (les classes de coref/2) : si une entité du même référent, autre
% qu'un nom propre, n'a pas d'étiquette (ou en a une autre), elle pourrait seule appuyer le code sans qu'aucune preuve le montre
coreferences(Ents, Fs, Etiquettes0, Etiquettes) :-
    findall(E-V, ( member(etiquette(A, V, _), Etiquettes0), entite_de_l_assertion(Ents, Fs, A, E) ), Valeurs0),
    sort(Valeurs0, Valeurs),
    maplist(coreference(Ents, Fs, Valeurs), Etiquettes0, Etiquettes).

coreference(Ents, Fs, Valeurs, etiquette(A, V, R), etiquette(A, V1, R1)) :-
    (   entite_de_l_assertion(Ents, Fs, A, E), autre_du_referent(Fs, E, E2), \+ nommee_par_un_nom_propre(Ents, E2),
        \+ meme_etiquette(Valeurs, E2, V)
    ->  V1 = indetermine, ord_add_element(R, 'E-coref', R1)
    ;   V1 = V, R1 = R
    ).

meme_etiquette(Valeurs, E, V) :-
    findall(W, member(E-W, Valeurs), Ws), Ws \== [], \+ ( member(W, Ws), W \== V ).

entite_de_l_assertion(Ents, Fs, A, E) :-
    (   memberchk(ent(A, _, _, _, _), Ents) -> E = A
    ;   memberchk(nom(A, E, _, _), Fs) -> true
    ;   memberchk(propriete(A, E, _, _), Fs)
    ).

% un nom propre sans titre ne compte pas comme autre entité (la fermeture passe quand même par lui) ; un titre (« Saint Luc »)
% peut appuyer un code à lui seul
nommee_par_un_nom_propre(Ents, E) :- memberchk(ent(E, nom_propre, _, _, _), Ents).

autre_du_referent(Fs, E, E2) :-
    referent(Fs, [E], [E], Es), member(E2, Es), E2 \== E.

referent(_, [], Vus, Vus).
referent(Fs, [X|Xs], Vus, Es) :-
    findall(Y, ( ( member(coref(X, Y), Fs) ; member(coref(Y, X), Fs) ), \+ memberchk(Y, Vus) ), Ys0),
    sort(Ys0, Ys),
    append(Vus, Ys, Vus1), append(Xs, Ys, Xs1),
    referent(Fs, Xs1, Vus1, Es).

% --- E-sujet : un signe qu'un praticien est figuré ----------------------------------------------------------------------------

valeur_du_praticien(_, _, [], _, mention-['D2']) :- !.
valeur_du_praticien(Ts, La, Praticiens, Titres, Valeur) :-
    (   signe_de_figure(Ts, La, Praticiens, Titres) -> Valeur = indetermine-['D2', 'E-sujet'] ; Valeur = mention-['D2'] ).

signe_de_figure(Ts, La, Praticiens, Titres) :-
    (   s1_autoportrait(Ts, La)
    ;   s2_portrait(Ts, La, Praticiens)
    ;   s3_figuration(Ts, La)
    ;   s4_titre(Ts, La, Praticiens, Titres)
    ;   s5_indefini(Ts, La)
    ;   s6_attribut_ou_appose(Ts, Praticiens)
    ), !.

% un nom de praticien : un nom commun de la classe praticien, reconnu ou non par D2
nom_de_praticien(La, P) :-
    discours:nom_commun(P), discours:mots_lus(P, Ms), discours:dans_la_classe(La, Ms, praticien).

% S1
s1_autoportrait(Ts, La) :- member(T, Ts), nom_de_la_classe(Ts, La, T, autoportrait).

% S2 : un portrait, ou un nom d'œuvre, dont un complément est un nom de praticien, ou partage un nom propre avec le groupe d'un
% nom de D2 ; pour le portrait tout complément compte, pour un autre nom d'œuvre le seul complément en « of » / « de »
s2_portrait(Ts, La, Praticiens) :-
    member(T, Ts),
    (   nom_de_la_classe(Ts, La, T, portrait), complement_du_portrait(Ts, T, C)
    ;   complement_en_de_de(Ts, T, C), nom_d_oeuvre(La, T)
    ),
    (   ( N = C ; sous_noms(Ts, [flat, compound, appos], C, N) ), nom_de_praticien(La, N)
    ;   noms_propres_du_complement(Ts, C, Ns), mots_des_jetons(Ns, Ms),
        member(P, Praticiens), groupe(Ts, P, G), mots_des_jetons(G, Mg), ord_intersect(Ms, Mg)
    ).

complement_en_de_de(Ts, t(S, I, _, _, _, _, _, _, _, _), C) :-
    interpretation:enfant(Ts, S, I, Rel, C0), memberchk(Rel, [nmod, obl]), complement_en_de(Ts, C0),
    soi_ou_conjoint(Ts, C0, C).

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

% S3 : un nom de praticien objet ou attribut d'un verbe de figuration ; un tel verbe (ou present / présenter) à objet réfléchi ;
% un nom de praticien sujet d'un verbe dont l'objet direct est un réfléchi anglais en -self
s3_figuration(Ts, La) :-
    (   member(P, Ts), nom_de_praticien(La, P), objet_ou_attribut(Ts, P)
    ;   member(V, Ts), verbe_a_se_montrer(V), objet_reflechi(Ts, V)
    ;   member(P, Ts), nom_de_praticien(La, P), sujet_d_un_reflechi(Ts, P)
    ).

sujet_d_un_reflechi(Ts, T) :-
    T = t(S, I, _, _, _, _, H, R, _, _),
    H > 0,
    (   interpretation:rel_de_base(R, nsubj), R \== 'nsubj:pass',
        interpretation:enfant(Ts, S, H, obj, X), reflechi_en_self(X) -> true
    ;   interpretation:rel_de_base(R, conj), interpretation:jeton(Ts, S, H, Tete), Tete = t(_, IT, _, _, _, _, _, _, _, _),
        IT \== I, sujet_d_un_reflechi(Ts, Tete)
    ).

reflechi_en_self(t(_, _, Fo, _, 'PRON', _, _, _, _, _)) :-
    downcase_atom(Fo, F), ( sub_atom(F, _, _, 0, self) -> true ; sub_atom(F, _, _, 0, selves) ).

verbe_de_figuration(t(_, _, _, L, 'VERB', _, _, _, _, _)) :- interpretation:verbe_de_figuration(L).

% « he presents himself as » est l'exemple de la spécification, et « present » n'est pas un verbe de figuration de X2 : il
% n'est compté qu'avec un objet réfléchi
verbe_a_se_montrer(V) :- verbe_de_figuration(V), !.
verbe_a_se_montrer(t(_, _, _, L, 'VERB', _, _, _, _, _)) :- memberchk(L, [present, présenter]).

% le réfléchi au trait ou à la forme
objet_reflechi(Ts, t(S, I, _, _, _, _, _, _, _, _)) :-
    interpretation:enfant(Ts, S, I, Rel, X), memberchk(Rel, [obj, iobj, expl]),
    ( interpretation:pn_reflechi(X) -> true ; reflechi_en_self(X) ).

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

% S4 : le titre déclaré contient un nom propre du groupe d'un nom de D2, ou un mot des classes autoportrait ou portrait. Le titre
% n'est pas analysé : ses mots sont comparés tels quels (et sans un « s » ou un « x » final)
s4_titre(Ts, La, Praticiens, Titres) :-
    member(Titre, Titres),
    (   mots_compares(Titre, Mt),
        member(P, Praticiens), groupe(Ts, P, G), mots_des_jetons(G, Mg), ord_intersect(Mt, Mg)
    ;   mot_du_titre(Titre, M), langue_du_titre(La, Lt),
        member(Classe, [autoportrait, portrait]), discours:dans_la_classe(Lt, [M], Classe)
    ).

% la langue du titre n'est pas connue : celle de la notice, et l'anglais (WordNet est toujours chargé)
langue_du_titre(La, La).
langue_du_titre(La, en) :- La \== en.

% les mots du titre en minuscules, accents gardés : le mot à trait d'union entier, sans ses traits, et ses parties
mot_du_titre(Titre, Mot) :-
    string_lower(Titre, Min), string_codes(Min, Cs0),
    maplist(lettre_trait_ou_blanc, Cs0, Cs), atom_codes(A, Cs),
    atomic_list_concat(Blocs, ' ', A), member(Bloc, Blocs), Bloc \== '',
    atomic_list_concat(Parties, '-', Bloc),
    (   Forme = Bloc ; atomic_list_concat(Parties, Forme) ; member(Forme, Parties) ),
    Forme \== '',
    ( Mot = Forme ; sans_pluriel(Forme, Mot) ).

lettre_trait_ou_blanc(C, R) :- ( ( code_type(C, alpha) ; C == 0'- ) -> R = C ; R = 0' ).

sans_pluriel(F, M) :- member(Fin, [s, x]), atom_concat(M, Fin, F), M \== ''.

% S5 : un nom de praticien introduit par un déterminant indéfini, qui n'est ni attribut, ni apposé, ni complément en « as » / « comme »
s5_indefini(Ts, La) :-
    member(P, Ts), nom_de_praticien(La, P),
    P = t(S, I, _, _, _, _, _, R, _, _),
    indefini(Ts, S, I),
    \+ interpretation:enfant(Ts, S, I, cop, _),
    \+ interpretation:rel_de_base(R, appos),
    \+ discours:en_qualite_de(Ts, S, I).

indefini(Ts, S, I) :-
    interpretation:enfant(Ts, S, I, det, D), D = t(_, _, Fo, _, _, _, _, _, _, _), downcase_atom(Fo, F),
    (   interpretation:trait(D, 'Definite', 'Ind') -> true
    ;   interpretation:trait(D, 'PronType', 'Ind') -> true
    ;   memberchk(F, [a, an, un, une])
    ), !.

% S6 : un nom de D2 attribut d'un sujet nom commun, ou apposé d'un nom commun (ses conjoints de même)
s6_attribut_ou_appose(Ts, Praticiens) :-
    member(P, Praticiens), soi_ou_premier_conjoint(Ts, P, Q), attribut_ou_appose(Ts, Q), !.

soi_ou_premier_conjoint(_, P, P).
soi_ou_premier_conjoint(Ts, t(S, _, _, _, _, _, H, R, _, _), Tete) :-
    H > 0, interpretation:rel_de_base(R, conj), interpretation:jeton(Ts, S, H, Tete).

attribut_ou_appose(Ts, t(S, I, _, _, _, _, H, R, _, _)) :-
    (   interpretation:enfant(Ts, S, I, cop, _),
        interpretation:enfant(Ts, S, I, nsubj, X), discours:nom_commun(X) -> true
    ;   H > 0, interpretation:rel_de_base(R, appos),
        interpretation:jeton(Ts, S, H, Tete), discours:nom_commun(Tete)
    ).

% --- Les mots -----------------------------------------------------------------------------------------------------------------

% les classes des signes, sur les noms communs et propres : le lemme et la forme en minuscules, et le mot à trait d'union que
% l'analyseur a séparé (« Self - portrait »)
nom_de_la_classe(Ts, La, T, Classe) :-
    T = t(_, _, _, _, C, _, _, _, _, _), memberchk(C, ['NOUN', 'PROPN']),
    mots_du_nom(Ts, T, Ms),
    discours:dans_la_classe(La, Ms, Classe), !.

% le lemme et la forme en minuscules, et leur singulier : l'analyseur laisse parfois le pluriel au lemme d'un mot en tête de phrase
% (« Photographs of the artist. »)
lemme_forme_et_singulier(L, Fo, Mots) :-
    downcase_atom(L, Lm), downcase_atom(Fo, F),
    findall(M, ( member(B, [Lm, F]), ( M = B ; sans_pluriel(B, M) ) ), Ms),
    sort(Ms, Mots).

mots_du_nom(Ts, T, Mots) :-
    T = t(_, _, Fo, L, _, _, _, _, _, _),
    lemme_forme_et_singulier(L, Fo, Simples),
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

etiquette_du_code(ParPreuve, _{etiquette: E, regles: Regles, version: "1.3"}) :-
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
