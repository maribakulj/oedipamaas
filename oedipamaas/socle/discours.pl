/*  Ce qu'une notice dit de l'œuvre sans le montrer (docs/DISCOURS_SUR_L_OEUVRE.md 1.4) : options de sûreté `discours` (D2 à D4)
    et `recit_passe` (D1) de OEDIPAMAAS_SURETE, désactivées par défaut et indépendantes.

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
    % D1 : le récit (l'expérience du passé narratif, avec les corrections de grammaire de pn_clause_passee/2)
    findall(A, ( interpretation:option_de_portee(recit_passe),
                 member(portee(A, represente), Fs0), memberchk(portee(A, non_ancre), Fr),
                 interpretation:pn_assertion_au_passe(Ts, Ents, Fs0, A) ), D1),
    % D2 et D3 : les noms retirés (entité, nom/4, propriétés) ; D1 à D3 cèdent devant une ancre
    findall(T, ( interpretation:option_de_portee(discours), member(T, Ts), ( praticien_nomme(Ts, La, T) ; objet_designe(Ts, La, T) ) ), Noms0),
    sort(Noms0, Noms),
    findall(A, ( member(T, Noms), assertion_du_nom(Ents, Fs0, T, A), memberchk(portee(A, non_ancre), Fr) ), D23),
    % D4 : la fiche technique ; les noms retirés de même, sans regarder l'ancrage
    findall(T, ( interpretation:option_de_portee(discours), fiche_technique(Ts, La, T) ), Fiches0),
    sort(Fiches0, Fiches),
    findall(A, ( member(T, Fiches), assertion_du_nom(Ents, Fs0, T, A) ), D4),
    append([D1, D23, D4], As0), sort(As0, As1),
    exclude(niee(Fs0), As1, As),
    maplist(hors_de_l_image(As), Fs0, Fs).

niee(Fs, A) :- memberchk(polarite(A, neg), Fs).

hors_de_l_image(As, portee(A, represente), portee(A, non_ancre)) :- ord_memberchk(A, As), !.
hors_de_l_image(_, F, F).

% retirer un nom (§ 1) : son entité (dont il est le jeton tête), les nom/4 et les propriétés de celle-ci
assertion_du_nom(Ents, Fs, T, A) :-
    member(ent(E, _, _, T, _), Ents),
    ( A = E ; member(nom(A, E, _, _), Fs) ; member(propriete(A, E, _, _), Fs) ).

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

% les mots sous lesquels un jeton est cherché : son lemme ; pour un nom commun, aussi sa forme en minuscules (§ 1 : l'analyseur donne « draw »
% pour lemme au nom « drawing »)
mots_lus(t(_, _, Fo, L, C, _, _, _, _, _), Ms) :-
    (   C == 'NOUN' -> lemme_et_forme(L, Fo, Ms) ; Ms = [L] ).
lemme_et_forme(L, Fo, Ms) :- downcase_atom(Fo, F), sort([L, F], Ms).

sens_lu(La, Ms, S) :- member(M, Ms), interpretation:sens_nominal(La, M, S).
dans_la_classe(La, Ms, Classe) :- sens_lu(La, Ms, S), classe_figuration(Classe, S), !.
dans_un_fichier(La, Ms, Fichiers) :- sens_lu(La, Ms, S), wordnet:lexfile(S, F), memberchk(F, Fichiers), !.

% un nom d'œuvre : de la classe oeuvre, sans aucun sens de personne ni de lieu. WordNet range la madone, l'idole, le nu et le paysage parmi
% les œuvres : « Vierge et Enfant », « Nu assis » et « Paysage avec un pont » disent le sujet
nomme_une_oeuvre(La, Ms) :-
    member(M, Ms), dans_la_classe(La, [M], oeuvre), \+ dans_un_fichier(La, [M], ['noun.person', 'noun.location']), !.

nom_commun(t(_, _, _, _, 'NOUN', _, _, _, _, _)).

% --- D2, le praticien nommé ------------------------------------------------------------------------------------------------

praticien_nomme(Ts, La, T) :-
    nom_commun(T), mots_lus(T, Ms), dans_la_classe(La, Ms, praticien),
    once(( interpretation:designe(Ts, T) ; possede(Ts, T) ; groupe_avec_un_nom_propre(Ts, T) )).

% designe/2 ne voit pas `nmod:poss` (enfant/5 compare la relation de base) : « His painter »
possede(Ts, t(S, I, _, _, _, _, _, _, _, _)) :- member(t(S, _, _, _, _, _, I, 'nmod:poss', _, _), Ts), !.

% apposition ou flat dans un sens ou dans l'autre, compound d'un nom propre (dans « A Paris painter », le nom propre est le complément) ; attribut d'un sujet nom propre ; complément en « as »,
% « comme », « en tant que » d'un verbe dont le sujet est un nom propre
groupe_avec_un_nom_propre(Ts, t(S, I, _, _, _, _, _, _, _, _)) :-
    interpretation:enfant(Ts, S, I, Rel, X), memberchk(Rel, [appos, flat]), interpretation:propre(X).
groupe_avec_un_nom_propre(Ts, t(S, _, _, _, _, _, H, R, _, _)) :-
    H > 0, interpretation:rel_de_base(R, RB), memberchk(RB, [appos, compound, flat]),
    interpretation:jeton(Ts, S, H, X), interpretation:propre(X).
groupe_avec_un_nom_propre(Ts, t(S, I, _, _, _, _, _, _, _, _)) :-
    interpretation:enfant(Ts, S, I, cop, _), sujet_nom_propre(Ts, S, I).
groupe_avec_un_nom_propre(Ts, t(S, I, _, _, _, _, H, _, _, _)) :-
    H > 0, en_qualite_de(Ts, S, I),
    interpretation:jeton(Ts, S, H, V), V = t(_, _, _, _, C, _, _, _, _, _), memberchk(C, ['VERB', 'AUX']),
    \+ interpretation:enfant(Ts, S, H, obj, _),               % « Anna paints her brother as a sculptor » : le modèle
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
    ;   d3_d(Ts, La, T), X = T
    ).

% D3-a : « this cup », « cette assiette », sauf si le lemme est déjà apparu avec un déterminant indéfini, ou si le nom a un sens de
% personne ou d'animal (« this dog » a aussi un sens d'objet)
d3_a(Ts, La, T) :-
    T = t(S, I, _, _, _, _, _, _, _, _),
    determinant(Ts, S, I, D), interpretation:trait(D, 'PronType', 'Dem'),
    mots_lus(T, Ms),
    dans_un_fichier(La, Ms, ['noun.artifact', 'noun.communication']),
    \+ dans_un_fichier(La, Ms, ['noun.person', 'noun.animal']),
    \+ deja_indefini(Ts, T), !.

deja_indefini(Ts, t(S, I, _, L, _, _, _, _, _, _)) :-
    member(P, Ts), P = t(SP, IP, _, L, 'NOUN', _, _, _, _, _), SP-IP @< S-I,
    determinant(Ts, SP, IP, D),
    ( interpretation:trait(D, 'Definite', 'Ind') ; interpretation:trait(D, 'PronType', 'Ind') ), !.

% D3-b : de la classe oeuvre, sujet défini ou possédé, ou précédé de « each » / « chaque »
d3_b(Ts, La, T) :-
    T = t(S, I, _, _, _, _, _, R, _, _),
    once(( chaque(Ts, S, I)
         ; interpretation:rel_de_base(R, nsubj), defini_ou_possede(Ts, S, I) )),
    mots_lus(T, Ms), nomme_une_oeuvre(La, Ms).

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
    candidat_objet(C), C = t(_, IC, _, _, _, _, _, _, _, _),
    \+ ( Rel == nmod, preposition_de_lieu(Ts, S, IC) ),
    mots_lus(C, Ms), nomme_une_oeuvre(La, Ms),
    ( X = C ; interpretation:enfant(Ts, S, IC, compound, X), candidat_objet(X) ).

preposition_de_lieu(Ts, S, I) :-
    interpretation:enfant(Ts, S, I, case, t(_, _, _, L, _, _, _, _, _, _)), interpretation:lieu_case(L), !.

% D3-d : les trois cas où la règle X2 (portees) donne à un nom la portée oeuvre hors de l'option doute, écrits ici non_ancre. Comme dans
% X2 (interpretation:portee_du_discours/3 et portee_nominale/3), le complément d'un style et l'auteur désigné, qui y reçoivent une autre
% portée, n'en sont pas
d3_d(Ts, La, T) :-
    \+ interpretation:complement_d_un_style(Ts, T),
    \+ ( interpretation:auteur_de_l_oeuvre(T), interpretation:designe(Ts, T) ),
    (   oeuvre_designee(Ts, La, T)
    ;   interpretation:sujet_d_une_figuration(Ts, T),               % « A woman shows a child a book » : une figure, non une image
        mots_lus(T, Ms),
        ( nomme_une_oeuvre(La, Ms) ; dans_un_fichier(La, Ms, ['noun.communication']) )   % « une affiche montre », « a poster shows »
    ;   interpretation:contenant_de_la_scene(Ts, T), interpretation:l_oeuvre_certaine(T)
    ), !.

% le lien doit être établi : un sens seulement possible de création fait du livre, de la colonne et des fruits des « œuvres » dans X2
oeuvre_designee(Ts, La, T) :-
    (   interpretation:l_oeuvre_certaine(T) -> true ; 
        T = t(_, _, _, _, _, _, _, R, _, _), \+ interpretation:rel_de_base(R, obj),       % « une femme ouvre la fenêtre »
        mots_lus(T, Ms), nomme_une_oeuvre(La, Ms) ),
    interpretation:designe(Ts, T),
    \+ interpretation:objet_d_une_action_de_figure(Ts, T).

% --- D4, la fiche technique ------------------------------------------------------------------------------------------------

% fiche_technique(+Ts, +La, -T) : T est un nom retiré d'une fiche technique : dans la liste, de l'une des deux classes
% matiere_ou_outil et oeuvre ; dans les compléments, de matiere_ou_outil seulement
fiche_technique(Ts, La, T) :-
    racine_de_fiche(Ts, Racine),
    liste_de_fiche(Ts, Racine, Liste),
    complements_de_fiche(Ts, Liste, Complements),
    append(Liste, Complements, Tous0), sort(Tous0, Tous),
    maplist(classer(La, Racine), Tous, Classes),
    pairs_keys_values(Paires, Tous, Classes),
    est_une_fiche(Racine, Liste, Paires),
    (   member(T, Liste), memberchk(T-c(M, O, _), Paires), ( M == true ; O == true )
    ;   member(T, Complements), memberchk(T-c(true, _, _), Paires)
    ).

% une phrase sans verbe conjugué hors d'une subordonnée ou d'une participiale (la racine exceptée, dont la catégorie est acceptée quelle
% qu'elle soit), dont la racine n'a ni sujet, ni objet, ni auxiliaire, ni déterminant, et n'est pas un nom de pont
racine_de_fiche(Ts, Racine) :-
    member(Racine, Ts), Racine = t(S, I, _, L, _, _, 0, _, _, _),
    \+ ( member(X, Ts), X = t(S, IX, _, _, CX, _, _, _, _, _), IX \== I, memberchk(CX, ['VERB', 'AUX']),
         interpretation:trait(X, 'VerbForm', 'Fin'), \+ subordonne(Ts, X, []) ),
    \+ ( member(t(S, _, _, _, _, _, I, R, _, _), Ts), interpretation:rel_de_base(R, RB),
         memberchk(RB, [nsubj, csubj, obj, iobj, aux]) ),
    \+ determinant(Ts, S, I, _),
    \+ interpretation:nom_de_pont(L).

% le jeton, ou l'une de ses têtes, est rattaché comme une proposition subordonnée ou participiale (le chemin des têtes est coupé s'il boucle)
subordonne(Ts, t(S, I, _, _, _, _, H, R, _, _), Vus) :-
    \+ memberchk(I, Vus),
    (   interpretation:rel_de_base(R, RB), memberchk(RB, [acl, advcl, ccomp, csubj, xcomp]) -> true
    ;   H > 0, interpretation:jeton(Ts, S, H, P), subordonne(Ts, P, [I|Vus])
    ).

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
% racine (« Fusain » en adjectif, « Lavis » en verbe), elle est cherchée sous son lemme et sa forme quelle que soit sa catégorie
classer(La, Racine, T, c(M, O, N)) :-
    (   T == Racine -> T = t(_, _, Fo, L, _, _, _, _, _, _), lemme_et_forme(L, Fo, Ms) ; mots_lus(T, Ms) ),
    ( sens_lu(La, Ms, _) -> N = false ; N = true ),
    ( dans_la_classe(La, Ms, matiere_ou_outil) -> M = true ; M = false ),
    ( nomme_une_oeuvre(La, Ms) -> O = true ; O = false ).

% la racine est de la classe oeuvre ; ou deux noms au moins de la liste et des compléments sont de la classe matiere_ou_outil
% (ou un seul avec un nom neutre), et au plus la moitié de la liste est hors des deux classes (un nom neutre l'est aussi : on retire moins)
est_une_fiche(Racine, Liste, Paires) :-
    memberchk(Racine-c(_, O, _), Paires),
    (   O == true -> true
    ;   aggregate_all(count, member(_-c(true, _, _), Paires), NM),
        ( NM >= 2 -> true ; NM =:= 1, memberchk(_-c(_, _, true), Paires) ),
        aggregate_all(count, ( member(X, Liste), memberchk(X-c(false, false, _), Paires) ), Hors),
        length(Liste, Long), 2 * Hors =< Long
    ).
