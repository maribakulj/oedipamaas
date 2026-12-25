:- encoding(utf8).
/*  X7.7, préférences de sélection (docs/ETUDE_SELECTION_CONTEXTUELLE.md, § 2.6 et § 5.3) : pour un nom argument d'un verbe,
    préférer les sens compatibles avec le type que les cadres de VerbNet attendent à sa position (docs/CADRES_VERBAUX.md).
    Une restriction de sélection PRÉFÈRE, elle n'exclut jamais (PRINCIPES_INTERPRETATION.md, § 3.2 : une personnification, une
    allégorie violent les restrictions sans que la lecture soit mal formée). Ce module ne lit aucune ressource : les jetons de
    l'analyse, les cadres, les rôles et la hiérarchie des sens lui sont donnés par l'appelant.

    Jetons d'une phrase : mot(I, Forme, Lemme, Cat, Traits, Tete, Relation, Debut, Fin), comme le rend udpipe:analyser/3.

    fonctions_d_argument(+Mots, +I, -Arguments)
        Les couples verbe(J, Participe) - Fonction du jeton I, d'après la table de diathèse (PRINCIPES_INTERPRETATION.md,
        § 4.1) : Fonction dans {sujet, objet, objet2, pp(Prep), a1_ou_a2}. Ensemble ordonné ; [] si I n'est l'argument
        d'aucun verbe. a1_ou_a2 (participe passé épithète) se résout avec la transitivité des cadres (resoudre_fonction/3).
    resoudre_fonction(+Fonction, +Transitivite, -Fonctions)
        Transitivite : transitifs | intransitifs | les_deux | aucun_cadre.
    restrictions_pour(+Fonction, +Cadres, +Roles, -Attendues)
        Cadres : la liste des liaisons (f(Fonction, role(Role, RestrictionsSyntaxiques)) et verbe), une par cadre ; Roles :
        Role-Restrictions de la classe. Attendues : les restrictions de sélection non vides des positions qui répondent à la
        fonction (ensemble ordonné).
    satisfait(+Restriction, :Type, -V)      V dans {vrai, inconnu, faux} (logique de Kleene) ; Type(Trait, V0) dit si le sens
        appartient au type (vrai, faux ou inconnu).
    cle_selection(+Attendues, :Type, -Cle)
        Cle = sel(0) compatible avec au moins une restriction attendue, sel(1) inconnu, sel(2) incompatible avec toutes ;
        sel(0) pour tous sans restriction attendue (abstention : clés égales).
    types_synsets(?Trait, ?Synsets)         la correspondance, écrite à la main et versionnée, des types de VerbNet vers
        WordNet 3.0 ; un trait absent (refl, plural, elongated, nonrigid, pointy) est inconnu.  */
:- module(contexte_selection, [ fonctions_d_argument/3, resoudre_fonction/3, restrictions_pour/4, satisfait/3,
                                cle_selection/3, types_synsets/2, version_types/1 ]).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(error)).
:- use_module(library(ordsets)).
:- use_module(library(yall)).

:- meta_predicate satisfait(+, 2, -), cle_selection(+, 2, -).

version_types('types_verbnet_wn30_1').

types_synsets(animate, ['wn30:00007846-n', 'wn30:00015388-n', 'wn30:09504135-n', 'wn30:09483738-n']).
types_synsets(int_control, ['wn30:00007846-n', 'wn30:00015388-n', 'wn30:09504135-n', 'wn30:09483738-n', 'wn30:08008335-n']).
types_synsets(human, ['wn30:00007846-n']).
types_synsets(animal, ['wn30:00015388-n']).
types_synsets(organization, ['wn30:08008335-n']).
types_synsets(concrete, ['wn30:00001930-n']).
types_synsets(abstract, ['wn30:00002137-n']).
types_synsets(location, ['wn30:00027167-n']).
types_synsets(region, ['wn30:08630039-n', 'wn30:08630985-n']).
types_synsets(solid, ['wn30:00002684-n', 'wn30:15046900-n']).
types_synsets(machine, ['wn30:03699975-n']).
types_synsets(communication, ['wn30:00033020-n']).
types_synsets(body_part, ['wn30:05220461-n']).
types_synsets(comestible, ['wn30:00021265-n', 'wn30:07555863-n']).
types_synsets(currency, ['wn30:13385913-n']).
types_synsets(vehicle, ['wn30:04524313-n']).
types_synsets(garment, ['wn30:03419014-n']).
types_synsets(substance, ['wn30:00019613-n']).
types_synsets(time, ['wn30:15113229-n']).
types_synsets(sound, ['wn30:04981139-n', 'wn30:11480930-n']).
types_synsets(force, ['wn30:11458624-n', 'wn30:11408559-n']).
types_synsets(eventive, ['wn30:00029378-n']).
types_synsets(biotic, ['wn30:00004475-n']).

% =====================================================================================================================
% La diathèse : quel argument d'un verbe un nom réalise (UD)
% =====================================================================================================================

fonctions_d_argument(Mots, I, Arguments) :-
    must_be(list, Mots),
    must_be(positive_integer, I),
    (   member(mot(I, _, _, _, _, _, _, _, _), Mots) -> true ; existence_error(jeton, I) ),
    findall(A, argument_de(Mots, I, A), As0),
    sort(As0, Arguments).

% le nom propre du jeton, ou de la tête d'une coordination (un coordonné prend la fonction du premier)
argument_de(Mots, I, A) :-
    porteur(Mots, I, J),
    argument_direct(Mots, J, A).

porteur(Mots, I, J) :-
    (   member(mot(I, _, _, _, _, H, R, _, _), Mots), relation_base(R, conj), H > 0
    ->  porteur(Mots, H, J)
    ;   J = I
    ).

% 1. une relation d'argument vers un verbe
argument_direct(Mots, I, verbe(V, non)-F) :-
    member(mot(I, _, _, _, _, V, R, _, _), Mots),
    V > 0, verbe(Mots, V),
    \+ relation_base(R, conj),
    fonction(Mots, V, I, R, F).
% 2. le nom modifié par un participe épithète (diathèse : passif réduit, participe présent)
argument_direct(Mots, I, verbe(V, oui)-F) :-
    member(mot(V, _, _, 'VERB', Traits, I, R, _, _), Mots),
    atom_concat(acl, Suite, R), \+ sub_atom(Suite, _, _, _, relcl),
    memberchk('VerbForm'='Part', Traits),
    (   memberchk('Tense'='Pres', Traits) -> F = sujet ; F = a1_ou_a2 ).
% 3. l'antécédent d'une relative prend la fonction du pronom relatif
argument_direct(Mots, I, verbe(V, non)-F) :-
    member(mot(V, _, _, 'VERB', _, I, R, _, _), Mots),
    atom_concat(acl, Suite, R), sub_atom(Suite, _, _, _, relcl),
    member(mot(P, _, _, 'PRON', Traits, V, RP, _, _), Mots),
    memberchk('PronType'='Rel', Traits),
    fonction(Mots, V, P, RP, F).

verbe(Mots, V) :- member(mot(V, _, _, 'VERB', _, _, _, _, _), Mots), !.

relation_base(R, B) :- atomic_list_concat([B|_], ':', R).

% fonction(+Mots, +Verbe, +Jeton, +Relation, -Fonction) : la position de surface de VerbNet que la diathèse donne
fonction(Mots, V, I, R, F) :-
    (   R == 'obl:agent' -> F = sujet
    ;   R == 'nsubj:pass' -> F = objet
    ;   relation_base(R, nsubj) -> ( passif(Mots, V) -> F = objet ; F = sujet )
    ;   relation_base(R, obj) -> ( enfant_de(Mots, V, iobj, _) -> F = objet2 ; F = objet )
    ;   relation_base(R, iobj) -> F = objet
    ;   relation_base(R, obl)
    ->  preposition(Mots, I, P),
        (   agentive(P), passif(Mots, V) -> member(F, [sujet, pp(P)]) ; F = pp(P) )
    ).

agentive(by).
agentive(par).

enfant_de(Mots, V, Base, C) :- member(mot(C, _, _, _, _, V, R, _, _), Mots), relation_base(R, Base), !.

passif(Mots, V) :-
    (   member(mot(V, _, _, _, Traits, _, _, _, _), Mots), memberchk('Voice'='Pass', Traits) -> true
    ;   member(mot(_, _, _, _, _, V, 'aux:pass', _, _), Mots) -> true
    ).

% la préposition : le lemme du fils « case » et de ses fils « fixed » (« out of »), en minuscules ; sans « case », aucune
preposition(Mots, I, P) :-
    member(mot(C, _, L, _, _, I, R, _, _), Mots), relation_base(R, case), !,
    findall(LF, member(mot(_, _, LF, _, _, C, fixed, _, _), Mots), Fs),
    atomic_list_concat([L|Fs], ' ', P0),
    downcase_atom(P0, P).

resoudre_fonction(a1_ou_a2, Transitivite, Fs) :- !,
    (   Transitivite == transitifs -> Fs = [objet]
    ;   Transitivite == intransitifs -> Fs = [sujet]
    ;   Transitivite == les_deux -> Fs = [objet, sujet]
    ;   Transitivite == aucun_cadre -> Fs = []
    ;   domain_error(transitivite, Transitivite)
    ).
resoudre_fonction(F, _, [F]).

% =====================================================================================================================
% Les restrictions attendues à une position
% =====================================================================================================================

% une position dont la restriction syntaxique dit une proposition est écartée (ce n'est pas un nom qui l'occupe)
proposition(Syn) :-
    sous_terme(r(+, X), Syn),
    \+ memberchk(X, [plural, refl, genitive, definite]), !.

sous_terme(T, T).
sous_terme(S, T) :- compound(T), T =.. [_|As], member(A, As), sous_terme(S, A).

restrictions_pour(Fonction, Cadres, Roles, Attendues) :-
    must_be(list, Cadres), must_be(list, Roles),
    findall(R,
            ( member(Liaison, Cadres),
              member(f(Pos, role(Role, Syn)), Liaison),
              repond(Fonction, Pos),
              \+ proposition(Syn),
              member(Role-R, Roles),
              non_vide(R) ),
            Rs0),
    sort(Rs0, Attendues).

non_vide(et(L)) :- L \== [].
non_vide(ou(L)) :- L \== [].
non_vide(r(_, _)).

repond(sujet, sujet).
repond(objet, objet).
repond(objet2, objet2).
repond(pp(P), pp(Spec)) :- prep_admise(Spec, P).

prep_admise(preps(Ps), P) :- !, ( memberchk(P, Ps) -> true ; memberchk(optionnelle(P), Ps) ).
prep_admise(classe(_), _) :- !.
prep_admise(quelconque, _) :- !.
prep_admise(Spec, _) :- domain_error(specification_de_preposition, Spec).

% =====================================================================================================================
% L'évaluation d'un sens
% =====================================================================================================================

satisfait(et(Rs), Type, V) :- !,
    maplist({Type}/[R, X]>>satisfait(R, Type, X), Rs, Xs),
    (   memberchk(faux, Xs) -> V = faux ; memberchk(inconnu, Xs) -> V = inconnu ; V = vrai ).
satisfait(ou(Rs), Type, V) :- !,
    maplist({Type}/[R, X]>>satisfait(R, Type, X), Rs, Xs),
    (   memberchk(vrai, Xs) -> V = vrai ; memberchk(inconnu, Xs) -> V = inconnu ; V = faux ).
satisfait(r(+, T), Type, V) :- !, call(Type, T, V), must_be(oneof([vrai, faux, inconnu]), V).
satisfait(r(-, T), Type, V) :- !, call(Type, T, V0), must_be(oneof([vrai, faux, inconnu]), V0), negation(V0, V).
satisfait(R, _, _) :- domain_error(restriction_de_selection, R).

negation(vrai, faux).
negation(faux, vrai).
negation(inconnu, inconnu).

cle_selection(Attendues, Type, sel(N)) :-
    must_be(list, Attendues),
    (   Attendues == [] -> N = 0
    ;   maplist({Type}/[R, X]>>satisfait(R, Type, X), Attendues, Xs),
        (   memberchk(vrai, Xs) -> N = 0 ; memberchk(inconnu, Xs) -> N = 1 ; N = 2 )
    ).
