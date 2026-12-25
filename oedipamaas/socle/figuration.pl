/*  Ce que le texte figure et ce qu'il ne fait que mentionner (docs/FIGURATION_ET_MENTION.md, 1.1) : le statut des entités (règles F1
    à F5) et la réécriture des qualificatifs `portee` et `modalite`, après les portées du discours, l'ancrage et le récit rapporté.
    Appelé par interpretation:interpreter/8 SEULEMENT avec l'option figuration(Regles).

    Le module ne nomme AUCUN mot plein : des relations UD, des classes fermées grammaticales (déterminants, prépositions,
    subordonnants, mots interrogatifs) et des appels à la ressource (oedipamaas/k/figuration_lexique.pl). Chaque règle retire un
    appui, elle n'en crée jamais : une portée autre que `represente` et une modalité autre qu'`affirme` ne sont jamais ramenées.
    (Réserve : `portee oeuvre` est la seule portée qu'un atome `genre(W)` accepte, satisfaction:appui_core ; docs, § 1.)

    Les statuts : oeuvre (portee oeuvre), mentionne (portee source), nie_ou_cache et suppose (modalite non_affirme). Une assertion niée
    (polarite neg) garde sa modalité : la négation grammaticale est déjà son statut (§ 1).

    Ce qui porte sur une ENTITÉ (son assertion, ses noms, ses propriétés) : F1, F2, F3 (partage du statut d'une tête), F4 (thème d'un
    prédicat de non-visibilité), F5. Ce qui porte sur une ZONE de la phrase (le sous-arbre d'un jeton : entités, noms, propriétés,
    événements et relations) : F3 (contenu d'un nom de texte, complément d'un verbe de communication), F4 (question, doute, relative
    libre).

    La trace : une liste de figuration(Assertion, Regle, StatutAvant, StatutApres), un terme par qualificatif réécrit (les entités,
    e_P_J, s'y comptent à part des noms n_, des propriétés q_, des événements v_ et des relations r_ : une entité passée à l'œuvre est
    un terme d'assertion e_ et de StatutApres oeuvre) ; StatutAvant est
    figure, nie_ou_cache (assertion niée), ou la portée ou la modalité d'avant si elle n'est pas celle par défaut.  */
:- module(figuration, [ regles_figuration/2,     % +Options, -Regles : les règles demandées ; échoue sans figuration(_)
                        figurer/7                % +Langue, +Regles, +Jetons, +Entites, +Faits0, -Faits, -Trace
                      ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module('../k/figuration_lexique').

% --- L'option ----------------------------------------------------------------------------------------------------------------

regle(f1). regle(f2). regle(f3). regle(f4). regle(f5).

regles_figuration(Options, Regles) :-
    findall(R, ( member(O, Options), nonvar(O), O = figuration(R) ), Rs0),
    Rs0 \== [],
    (   Rs0 = [Rs] -> true
    ;   throw(error(domain_error(option_figuration_unique, Rs0), context(figuration:regles_figuration/2, 'figuration(_) est donnée plusieurs fois')))
    ),
    must_be(list, Rs),
    forall(member(R, Rs), ( must_be(atom, R), ( regle(R) -> true ; domain_error(regle_figuration, R) ) )),
    sort(Rs, Regles).

% --- L'entrée ----------------------------------------------------------------------------------------------------------------

% c(Langue, Regles, Jetons, Entites, Faits0) : le contexte d'un document
figurer(_, [], _, _, Fs, Fs, []) :- !.
figurer(La, Regles, Ts, Ents, Fs0, Fs, Trace) :-
    must_be(oneof([en, fr]), La),
    verifier_k(La),
    C = c(La, Regles, Ts, Ents, Fs0),
    zones(C, Zones),                                       % z(S, I, Statut, Regle)
    sujets_de_representation(C, SujetsF1, ObjetsDuPont),
    themes_non_visibles(C, Caches),                        % e(E, nie_ou_cache, f4)
    (   memberchk(f1, Regles) -> findall(e(E, oeuvre, f1), member(E, SujetsF1), F1s) ; F1s = [] ),
    append(F1s, Caches, Directs),
    exceptes(C, Zones, Directs, Exceptes),
    partage(C, Zones, Directs, ObjetsDuPont, Exceptes, Partages),       % F2 et le partage de F3, jusqu'au point fixe
    append(Directs, Partages, Avant5),
    (   memberchk(f5, Regles) -> supposes(C, Zones, Avant5, Exceptes, F5s) ; F5s = [] ),
    append(Avant5, F5s, Statuts0), sort(Statuts0, Statuts),
    maplist(requalifier(C, Zones, Statuts), Fs0, Fs, Traces),
    append(Traces, Trace0), sort(Trace0, Trace).

% la ressource et K doivent être là : une classe vide ferait des règles sans effet, en silence
verifier_k(La) :-
    (   once(wordnet:s(_, _, _, _, _, _)) -> true
    ;   throw(error(existence_error(connaissances, wordnet), context(figuration:figurer/7, 'WordNet non chargé')))
    ),
    (   La == fr, \+ once(ressources:wolf(_, _))
    ->  throw(error(existence_error(connaissances, wolf), context(figuration:figurer/7, 'WOLF non chargé')))
    ;   true
    ).

% --- L'arbre -----------------------------------------------------------------------------------------------------------------

jeton(Ts, S, I, T) :- T = t(S, I, _, _, _, _, _, _, _, _), memberchk(T, Ts).
enfant(Ts, t(S, I, _, _, _, _, _, _, _, _), E) :- E = t(S, _, _, _, _, _, I, _, _, _), member(E, Ts).
enfant(Ts, T, Rel, E) :- enfant(Ts, T, E), rel(E, Rel).
tete(Ts, t(S, _, _, _, _, _, H, _, _, _), P) :- H > 0, jeton(Ts, S, H, P).

rel(t(_, _, _, _, _, _, _, R, _, _), B) :- ( sub_atom(R, Bef, _, _, ':') -> sub_atom(R, 0, Bef, _, B) ; B = R ).
rel_complete(t(_, _, _, _, _, _, _, R, _, _), R).
categorie(t(_, _, _, _, C, _, _, _, _, _), C).
lemme(t(_, _, _, L, _, _, _, _, _, _), L).
position(t(S, I, _, _, _, _, _, _, _, _), S, I).
trait(t(_, _, _, _, _, Tr, _, _, _, _), N, V) :- memberchk(N=V, Tr).
forme_basse(t(_, _, Fo, _, _, _, _, _, _, _), F) :- downcase_atom(Fo, F).

% le sous-arbre d'un jeton, lui compris
sous_arbre(Ts, T, Xs) :-
    T = t(S, _, _, _, _, _, _, _, _, _),
    findall(X, ( member(X, Ts), X = t(S, _, _, _, _, _, _, _, _, _), domine(Ts, T, X) ), Xs).
domine(_, A, B) :- position(A, S, I), position(B, S, I), !.
domine(Ts, A, B) :- tete(Ts, B, P), domine(Ts, A, P).

passif(Ts, V) :-
    (   trait(V, 'Voice', 'Pass') -> true
    ;   enfant(Ts, V, X), rel_complete(X, R), memberchk(R, ['aux:pass', 'nsubj:pass']) -> true
    ).

relative(T) :- rel_complete(T, R), sub_atom(R, _, _, _, relcl), !.

% l'entité d'un jeton ; un pronom relatif désigne le nom que la relative complète
entite(c(_, _, _, Ents, _), T, E) :-
    member(ent(E, _, _, _, Ms), Ents), memberchk(T, Ms), !.
referent(C, T, E) :-
    (   entite(C, T, E) -> true
    ;   antecedent(C, T, N), entite(C, N, E)
    ).
antecedent(c(_, _, Ts, _, _), T, N) :-
    categorie(T, 'PRON'), trait(T, 'PronType', 'Rel'),
    tete(Ts, T, V), rel(V, acl), tete(Ts, V, N).

% --- Les appels à la ressource -------------------------------------------------------------------------------------------------

% le mot d'un jeton dans K : pour un verbe à particule (`compound:prt`), le verbe à particule s'il est dans K
mot(C, T, Pos, W) :-
    C = c(La, _, Ts, _, _),
    lemme(T, L),
    (   Pos == v, enfant(Ts, T, P), rel_complete(P, 'compound:prt'), lemme(P, LP),
        atomic_list_concat([L, LP], ' ', L2), once(sens_du_mot(La, v, L2, _))
    ->  W = L2
    ;   W = L
    ).

sens_du_mot(en, n, W, S) :- wordnet:s(S, _, W, n, _, _).
sens_du_mot(en, v, W, S) :- wordnet:s(S, _, W, v, _, _).
sens_du_mot(en, a, W, S) :- member(T, [a, s]), wordnet:s(S, _, W, T, _, _).
sens_du_mot(fr, Pos, W, S) :- prefixe(Pos, P), ressources:wolf(S, W), S // 100000000 =:= P.
prefixe(n, 1). prefixe(v, 2). prefixe(a, 3).

sens(C, T, Pos, S) :- C = c(La, _, _, _, _), mot(C, T, Pos, W), sens_du_mot(La, Pos, W, S).

% la partie du discours interrogée dans K, selon la catégorie UD du jeton
pos_de('NOUN', n). pos_de('VERB', v). pos_de('AUX', v). pos_de('ADJ', a).

% il suffit d'un sens du jeton dans la classe (§ 2 ; docs/PRINCIPES_INTERPRETATION.md, § 3.4)
dans_la_classe(C, T, Classe) :-
    categorie(T, Cat), pos_de(Cat, Pos),
    once(( sens(C, T, Pos, S), classe_figuration(Classe, S) )).

nom_de(C, T, Classe) :- categorie(T, 'NOUN'), dans_la_classe(C, T, Classe).
verbe_de(C, T, Classe) :- categorie(T, 'VERB'), dans_la_classe(C, T, Classe).

nom_de_representation(C, T) :-
    categorie(T, 'NOUN'), once(( sens(C, T, n, S), representation_figuration(S) )).

% § 2, « Ordre et quantificateurs » : sans sens retenu, un mot n'est de la classe `texte` pour un retrait que si aucun de ses sens
% n'atteste une partie du corps, une représentation ou un contenant (la partie par méronymie dépend du complément : contenu_de_texte)
texte_pour_le_retrait(C, T) :-
    nom_de(C, T, texte),
    \+ partie_du_corps_possible(C, T),
    \+ nom_de_representation(C, T),
    \+ nom_de(C, T, contenant_ou_collection).

partie_du_corps_possible(C, T) :-
    categorie(T, 'NOUN'), once(( sens(C, T, n, S), partie_du_corps(S) )).

% F3 : TOUS les sens du verbe sont de communication (et il en a au moins un), et aucun n'est un prédicat de représentation : celui-là
% n'est jamais traité comme verbe de communication, ses objets restent figurés
verbe_de_communication_seule(C, T) :-
    categorie(T, 'VERB'),
    \+ dans_la_classe(C, T, representer),
    findall(S, sens(C, T, v, S), Ss), Ss \== [],
    forall(member(S, Ss), classe_figuration(communiquer, S)).

% --- F1 : le sujet d'un prédicat de représentation -------------------------------------------------------------------------------

% SujetsF1 : les entités de F1 ; ObjetsDuPont : les objets de ces prédicats, qui restent figurés. Le motif est reconnu que f1 soit
% demandée ou non : le pont existe indépendamment des règles actives
sujets_de_representation(C, Sujets, Objets) :-
    C = c(_, _, Ts, _, _),
    findall(E-V, ( member(V, Ts), verbe_de(C, V, representer), sujet_de(C, V, X), referent(C, X, E), peut_etre_l_oeuvre(C, E) ), EVs),
    findall(E, member(E-_, EVs), S0), sort(S0, Sujets),
    findall(O, ( member(_-V, EVs), enfant(Ts, V, obj, X), ( Y = X ; enfant(Ts, X, conj, Y) ), referent(C, Y, O) ), O0),
    sort(O0, Objets).

% un nom de la classe des supports et représentations qui n'est pas une personne nommée (ni un nom propre)
peut_etre_l_oeuvre(c(La, R, Ts, Ents, Fs), E) :-
    memberchk(ent(E, _, [], T, _), Ents),
    nom_de(c(La, R, Ts, Ents, Fs), T, support_ou_representation).

% le sujet d'un verbe actif : `nsubj` et ses conjoints ; le nom que complète un participe actif à objet ; le sujet du verbe coordonné
sujet_de(C, V, X) :-
    C = c(_, _, Ts, _, _),
    \+ passif(Ts, V),
    (   enfant(Ts, V, nsubj, Su)
    ->  ( X = Su ; enfant(Ts, Su, conj, X) )
    ;   rel(V, acl), \+ relative(V), enfant(Ts, V, obj, _)
    ->  tete(Ts, V, X)
    ;   rel(V, conj), tete(Ts, V, V0), categorie(V0, 'VERB'), sujet_de(C, V0, X)
    ).

% --- F4 : la non-visibilité ----------------------------------------------------------------------------------------------------

themes_non_visibles(C, Statuts) :-
    C = c(_, Regles, Ts, _, _),
    (   memberchk(f4, Regles)
    ->  findall(e(E, nie_ou_cache, f4),
                ( member(P, Ts), predicat_non_visible(C, P), theme(C, P, X0), ( X = X0 ; enfant(Ts, X0, conj, X) ), referent(C, X, E) ),
                S0), sort(S0, Statuts)
    ;   Statuts = []
    ).

predicat_non_visible(C, P) :-
    categorie(P, Cat), memberchk(Cat, ['VERB', 'ADJ']),
    (   dans_la_classe(C, P, non_visible) -> true ; participe_adjectival(P), verbe_du_participe(C, P, non_visible) ).

% un participe rangé parmi les adjectifs avec le lemme de son verbe (« hidden », lemme « hide ») : les sens du verbe
participe_adjectival(P) :-
    categorie(P, 'ADJ'), lemme(P, L), forme_basse(P, F), F \== L, \+ trait(P, 'Degree', 'Cmp'), \+ trait(P, 'Degree', 'Sup').
verbe_du_participe(C, P, Classe) :-
    once(( sens(C, P, v, S), classe_figuration(Classe, S) )).

% le thème (§ 2, F4) : le sujet d'un attribut, d'un passif ou d'un intransitif, l'objet d'un verbe actif, le nom modifié par
% l'adjectif ou le participe
theme(C, P, X) :-
    C = c(_, _, Ts, _, _),
    enfant(Ts, P, S), rel(S, nsubj), sujet_theme(Ts, P, S), X = S.
theme(C, P, X) :-                                   % épithète ou participe réduit : « a hidden key », « a key hidden in… »
    C = c(_, _, Ts, _, _),
    ( rel(P, amod) ; rel(P, acl), \+ relative(P) ),
    forme_de_theme(Ts, P), \+ trait(P, 'VerbForm', 'Inf'), tete(Ts, P, X).     % « a place to hide » ne cache pas le lieu
theme(C, P, X) :-                                   % attribut d'un verbe : « the face remains hidden »
    C = c(_, _, Ts, _, _),
    rel_complete(P, xcomp), forme_de_theme(Ts, P), tete(Ts, P, V),
    ( enfant(Ts, V, obj, X) -> true ; enfant(Ts, V, nsubj, X) ).
theme(C, P, X) :-                                   % objet d'un verbe actif (« she hides a coin ») ; un pronom réfléchi n'en est pas un
    C = c(_, _, Ts, _, _),
    categorie(P, 'VERB'), \+ passif(Ts, P),
    enfant(Ts, P, obj, X), \+ reflechi(X).
theme(C, P, X) :-                                   % coordonné intransitif, sujet partagé (« he stands and vanishes »)
    C = c(_, _, Ts, _, _),
    rel(P, conj), intransitif(Ts, P), \+ enfant(Ts, P, nsubj, _),
    tete(Ts, P, Q), categorie(Q, 'VERB'), enfant(Ts, Q, nsubj, X).
theme(C, P, X) :-                                   % participiale intransitive (« a man hiding behind a curtain »)
    C = c(_, _, Ts, _, _),
    rel(P, acl), \+ relative(P), intransitif(Ts, P), \+ enfant(Ts, P, nsubj, _),
    ( trait(P, 'Tense', 'Pres') -> true ; trait(P, 'VerbForm', 'Ger') ),
    \+ trait(P, 'VerbForm', 'Fin'),
    tete(Ts, P, X).
theme(C, P, X) :-                                   % apposé (« an inscription, illegible ») ou coordonné (« worn and illegible »)
    C = c(_, _, Ts, _, _),
    rel(P, R), memberchk(R, [conj, appos]), categorie(P, Cp), memberchk(Cp, ['ADJ', 'VERB']),
    \+ enfant(Ts, P, nsubj, _), forme_de_theme(Ts, P), tete(Ts, P, Q),
    (   categorie(Q, Cat), memberchk(Cat, ['VERB', 'ADJ']) -> theme(C, Q, X), \+ enfant(Ts, Q, obj, X)     % pas l'objet de Q
    ;   categorie(Q, 'NOUN') -> X = Q
    ).

sujet_theme(Ts, P, S) :-
    (   rel_complete(S, 'nsubj:pass') -> true
    ;   categorie(P, 'ADJ') -> true
    ;   enfant(Ts, P, cop, _) -> true
    ;   passif(Ts, P), \+ enfant(Ts, P, obj, _) -> true
    ;   intransitif(Ts, P)
    ).

% un verbe actif sans objet ni complétive (un pronom réfléchi ne compte pas : « il se cache »). Dans une relative sans relatif exprimé
% (« the coin she hides »), l'antécédent peut être l'objet manquant : on ne sait pas, rien n'est retiré du sujet
intransitif(Ts, V) :-
    categorie(V, 'VERB'), \+ passif(Ts, V),
    \+ ( enfant(Ts, V, X), rel(X, R), memberchk(R, [obj, iobj, ccomp]), \+ reflechi(X) ),
    \+ ( relative(V), \+ ( enfant(Ts, V, Y), trait(Y, 'PronType', 'Rel') ) ).

% un pronom réfléchi (classe fermée ; le modèle français ne pose pas le trait Reflex sur « se »)
reflechi(X) :- trait(X, 'Reflex', 'Yes'), !.
reflechi(X) :-
    categorie(X, 'PRON'), lemme(X, L), memberchk(L, [se, 's\'', 's’', himself, herself, itself, themselves, oneself]).

% un adjectif, ou un participe qui n'est ni présent, ni gérondif, ni fini, sans objet ni sujet propre
forme_de_theme(Ts, P) :-
    (   categorie(P, 'ADJ') -> true
    ;   \+ trait(P, 'Tense', 'Pres'), \+ trait(P, 'VerbForm', 'Ger'), \+ trait(P, 'VerbForm', 'Fin'),
        \+ enfant(Ts, P, obj, _), \+ enfant(Ts, P, nsubj, _)
    ).

% --- Les zones (F3, F4) --------------------------------------------------------------------------------------------------------

zones(C, Zones) :-
    C = c(_, Regles, Ts, _, _),
    findall(z(S, I, St, R),
            ( zone_de(C, Regles, Racine, St, R), sous_arbre(Ts, Racine, Xs), member(X, Xs), position(X, S, I) ),
            Z0),
    findall(z(S, I, mentionne, f3),                 % un pronom relatif objet : le nom qu'il reprend, seul
            ( memberchk(f3, Regles), objet_de_communication(C, P), antecedent(C, P, N), position(N, S, I) ),
            Z1),
    append(Z0, Z1, Z), sort(Z, Zones).

zone_de(C, Regles, T, mentionne, f3) :-             % le contenu d'un nom de texte
    memberchk(f3, Regles),
    C = c(_, _, Ts, _, _),
    member(T, Ts), contenu_de_texte(C, T).
zone_de(C, Regles, T, mentionne, f3) :-             % l'objet ou la complétive d'un verbe de communication
    memberchk(f3, Regles),
    objet_de_communication(C, T).
zone_de(C, Regles, T, nie_ou_cache, f4) :-          % question, doute, relative libre
    memberchk(f4, Regles),
    C = c(_, _, Ts, _, _),
    portee_de_question(Ts, T).

% le complément ou le modifieur nominal qui dit le contenu d'un nom de texte : composé, modifieur nominal, ou `nmod` introduit par
% « of », « about », « de » (jamais une préposition de lieu). Une attestation de partie, de représentation ou de contenant d'un seul
% sens de la tête l'emporte (§ 2, « Ordre et quantificateurs »)
contenu_de_texte(C, T) :-
    C = c(_, _, Ts, _, _),
    complement(Ts, T, H, Genre, Premier),
    dit_le_contenu(Ts, Genre, Premier),
    texte_pour_le_retrait(C, H),
    \+ partie(C, H, T).

dit_le_contenu(Ts, Genre, Premier) :-
    (   memberchk(Genre, [compose, amod_nom]) -> true
    ;   Genre == nmod,
        findall(P, preposition(Ts, Premier, P), Ps), Ps \== [],
        forall(member(P, Ps), de_contenu(P))
    ).
de_contenu(P) :- memberchk(P, [of, about, de, 'd\'', 'd’']).

objet_de_communication(C, X) :-
    C = c(_, _, Ts, _, _),
    member(V, Ts), verbe_de_communication_seule(C, V),
    enfant(Ts, V, X), rel_complete(X, R),
    (   memberchk(R, [obj, ccomp]) -> true
    ;   rel(X, obl), preposition(Ts, X, P), de_sujet(P)
    ).

de_sujet(P) :- memberchk(P, [about, de, 'd\'', 'd’']).
de_possession(P) :- memberchk(P, [of, de, 'd\'', 'd’']).
preposition(Ts, T, P) :- enfant(Ts, T, case, K), lemme(K, P).

% subordonnants et mots interrogatifs : des classes fermées
portee_de_question(Ts, V) :-                        % « whether » ; « if », « si » d'une interrogative indirecte (pas d'une condition)
    member(M, Ts), rel(M, Rm), memberchk(Rm, [mark, cc]), lemme(M, L),
    tete(Ts, M, V),
    (   L == whether -> true
    ;   memberchk(L, [if, si]), rel(V, Rv), memberchk(Rv, [ccomp, csubj, xcomp, acl]), \+ relative(V)
    ).
portee_de_question(Ts, R) :-                        % « whatever », « quoi que » : la relative libre
    member(M, Ts), libre(Ts, M),
    (   enfant(Ts, M, acl, _) -> R = M ; proposition(Ts, M, R) ).
portee_de_question(Ts, R) :-                        % « which », « lequel », « quel » interrogatifs (pas une relative à antécédent)
    member(M, Ts), lemme(M, L), memberchk(L, [which, lequel, quel]),
    \+ trait(M, 'PronType', 'Rel'),
    proposition(Ts, M, K), \+ relative(K),
    etendue_de_la_question(Ts, M, K, R).

% le mot interrogatif précède le verbe de sa proposition ; après lui (« she asks which saint »), la question est son seul syntagme
etendue_de_la_question(Ts, M, K, R) :-
    (   categorie(K, Cat), memberchk(Cat, ['VERB', 'AUX']), position(K, _, IK), position(M, _, IM), IM > IK
    ->  ( rel(M, det), tete(Ts, M, N) -> R = N ; R = M )
    ;   R = K
    ).

libre(_, M) :- lemme(M, whatever), !.
libre(Ts, M) :-
    lemme(M, quoi), position(M, S, I), J is I + 1, jeton(Ts, S, J, Q), forme_basse(Q, F), memberchk(F, [que, 'qu\'', 'qu’']).

% la proposition d'un jeton : le premier, en remontant, qui est un verbe, ou qui a une copule ou un sujet, ou la racine
proposition(Ts, T, P) :-
    (   categorie(T, Cat), memberchk(Cat, ['VERB', 'AUX']) -> P = T
    ;   enfant(Ts, T, X), rel(X, Rx), memberchk(Rx, [cop, nsubj]) -> P = T
    ;   tete(Ts, T, H) -> proposition(Ts, H, P)
    ;   P = T
    ).

% --- Les compléments du nom ------------------------------------------------------------------------------------------------------

% complement(+Ts, +T, -Tete, -Genre, -Premier) : T est un complément (ou un modifieur nominal) du jeton Tete ; Genre : possessif
% (nmod:poss), nmod, compose, amod_nom ; un conjoint d'un complément l'est au même titre, Premier : le premier de la coordination
% (celui qui porte la préposition)
complement(Ts, T, H, Genre, Premier) :-
    (   rel(T, conj)
    ->  tete(Ts, T, T0), complement(Ts, T0, H, Genre, Premier)
    ;   genre_de_complement(T, Genre), tete(Ts, T, H), Premier = T
    ).

genre_de_complement(T, G) :-
    rel_complete(T, R), rel(T, B),
    (   R == 'nmod:poss' -> G = possessif
    ;   B == nmod -> G = nmod
    ;   B == compound, R \== 'compound:prt' -> G = compose
    ;   B == amod, categorie(T, C), memberchk(C, ['NOUN', 'PROPN']) -> G = amod_nom
    ).

% le complément dit le sujet : « of », « de », composé, modifieur nominal (pas un possessif, pas un lieu, pas un accompagnement)
dit_le_sujet(Ts, Genre, Premier) :-
    (   memberchk(Genre, [compose, amod_nom]) -> true
    ;   Genre == nmod, preposition(Ts, Premier, P), de_possession(P)
    ).

% --- L'exception de la représentation (F3) ----------------------------------------------------------------------------------------

% Exceptes : les entités qui disent le sujet d'un nom de représentation figurée ou de l'œuvre. L'exception « ne s'applique pas aux noms
% de la classe texte » (F3) : ni à la tête, ni au complément (« une planche d'un manuel » : le manuel partage le statut de la planche)
exceptes(C, Zones, Directs, Es) :-
    C = c(_, _, Ts, Ents, _),
    findall(E, ( member(ent(E, _, _, T, _), Ents), complement(Ts, T, H, G, P), dit_le_sujet_figure(C, T, G, P),
                 representation_posee(C, Zones, Directs, H) ), Es0),
    sort(Es0, Es).

dit_le_sujet_figure(C, T, G, P) :-
    C = c(_, _, Ts, _, _),
    dit_le_sujet(Ts, G, P),
    \+ texte_pour_le_retrait(C, T).

representation_posee(C, Zones, Directs, H) :-
    C = c(_, _, _, _, Fs),
    nom_de_representation(C, H),
    position(H, S, I), \+ memberchk(z(S, I, _, _), Zones),
    (   entite(C, H, E)
    ->  \+ memberchk(e(E, nie_ou_cache, _), Directs),
        \+ memberchk(polarite(E, neg), Fs),
        memberchk(portee(E, Por), Fs), memberchk(Por, [represente, oeuvre])
    ;   true
    ).

% --- F2 et le partage du statut d'une tête (F3) ----------------------------------------------------------------------------------

% jusqu'au point fixe : F2 dépend des antécédents figurés, que le partage peut retirer ; les statuts ne font que s'ajouter
partage(C, Zones, Directs, Pont, Exceptes, Statuts) :-
    point_fixe(C, Zones, Directs, Pont, Exceptes, [], Statuts).

point_fixe(C, Zones, Directs, Pont, Exceptes, S0, S) :-
    append(Directs, S0, Connus),
    findall(X, nouveau_statut(C, Zones, Connus, Pont, Exceptes, X), Xs0), sort(Xs0, Xs),
    subtract(Xs, S0, Neufs),
    (   Neufs == [] -> S = S0
    ;   append(S0, Neufs, S1), point_fixe(C, Zones, Directs, Pont, Exceptes, S1, S)
    ).

nouveau_statut(C, Zones, Connus, Pont, Exceptes, e(E, nie_ou_cache, f2)) :-
    C = c(_, Regles, _, Ents, Fs),
    memberchk(f2, Regles),
    member(ent(E, Tete, _, T, _), Ents),
    ( nom_de(C, T, support_ou_representation) -> true ; nom_de(C, T, partie_de_l_oeuvre) ),
    defini(C, T),
    \+ memberchk(e(E, oeuvre, f1), Connus),           % F1 l'emporte : le sujet de représentation désigne l'œuvre
    \+ memberchk(portee(E, oeuvre), Fs),              % déjà l'œuvre
    \+ memberchk(E, Pont), \+ memberchk(E, Exceptes),
    \+ antecedent_figure(C, Zones, Connus, E, Tete, T).

nouveau_statut(C, _, Connus, Pont, Exceptes, e(E, Statut, f3)) :-
    C = c(_, Regles, Ts, Ents, Fs),
    memberchk(f3, Regles),
    member(ent(E, _, _, T, _), Ents),
    complement(Ts, T, H, _, _),
    entite(C, H, EH), EH \== E,
    \+ memberchk(E, Pont), \+ memberchk(E, Exceptes),
    statut_partage(Connus, Fs, EH, Statut).

statut_partage(Connus, Fs, E, oeuvre) :- ( memberchk(e(E, oeuvre, _), Connus) ; memberchk(portee(E, oeuvre), Fs) ).
statut_partage(Connus, _, E, nie_ou_cache) :- ( memberchk(e(E, nie_ou_cache, f2), Connus) ; memberchk(e(E, nie_ou_cache, f3), Connus) ).

% une mention antérieure de même lemme, posée comme figurée
antecedent_figure(C, Zones, Statuts, E, Tete, T) :-
    C = c(_, _, _, Ents, _),
    position(T, S, I),
    member(ent(E2, Tete, _, T2, _), Ents), E2 \== E,
    position(T2, S2, I2), S2-I2 @< S-I,
    posee(C, Zones, Statuts, E2), !.

% posée comme figurée : affirmée, représentée, sans statut ; un complément que F5 ne tient que par la coréférence ne pose rien
posee(C, Zones, Statuts, E) :-
    C = c(_, Regles, _, Ents, Fs),
    memberchk(portee(E, represente), Fs), memberchk(modalite(E, affirme), Fs), memberchk(polarite(E, pos), Fs),
    \+ memberchk(e(E, _, _), Statuts),
    memberchk(ent(E, _, _, T, _), Ents),
    position(T, S, I), \+ memberchk(z(S, I, _, _), Zones),
    \+ ( memberchk(f5, Regles), complement_qui_qualifie(C, T, H, G, P), \+ attestation(C, Zones, Statuts, T, H, G, P) ).

% F2 : un déterminant défini ou démonstratif, ou un possessif qui peut être celui de l'œuvre
defini(c(La, _, Ts, _, _), T) :-
    enfant(Ts, T, D), rel_complete(D, R),
    (   rel(D, det), determinant_defini(D) -> true
    ;   memberchk(R, [det, 'det:poss', 'nmod:poss']), possessif_de_l_oeuvre(La, D)
    ), !.

determinant_defini(D) :-
    \+ trait(D, 'Poss', 'Yes'),
    (   trait(D, 'Definite', 'Def') -> true
    ;   trait(D, 'PronType', 'Dem') -> true
    ;   forme_basse(D, F), memberchk(F, [the, this, that, these, those, le, la, les, 'l\'', 'l’', ce, cet, cette, ces])
    ).

% un possessif qui ne désigne pas une personne par sa forme : « its » ; « son », « sa », « ses » (ambigus en français)
possessif_de_l_oeuvre(en, D) :- forme_basse(D, its).
possessif_de_l_oeuvre(fr, D) :- forme_basse(D, F), memberchk(F, [son, sa, ses]).

% --- F5 : le complément de nom qui qualifie ---------------------------------------------------------------------------------------

% le complément en position de possesseur : `nmod:poss` (génitif compris), `nmod` introduit par « of » ou « de »
complement_qui_qualifie(c(_, _, Ts, _, _), T, H, G, P) :-
    complement(Ts, T, H, G, P),
    (   G == possessif -> true
    ;   G == nmod, preposition(Ts, P, Pr), de_possession(Pr)
    ).

% les attestations positives qui ne passent pas par la coréférence
attestation(C, Zones, Statuts, T, H, G, P) :-
    (   partie(C, H, T) -> true
    ;   dit_le_sujet_figure(C, T, G, P), representation_posee(C, Zones, Statuts, H) -> true
    ;   nom_de(C, H, contenant_ou_collection)
    ).

partie(C, H, T) :-
    categorie(H, 'NOUN'),
    (   sens(C, H, n, S), partie_du_corps(S) -> true
    ;   categorie(T, 'NOUN'), sens(C, H, n, SH), sens(C, T, n, ST), partie_figuration(SH, ST) -> true
    ).

supposes(C, Zones, Statuts, Exceptes, Supposes) :-
    C = c(_, _, _, Ents, _),
    findall(E, ( member(ent(E, _, _, T, _), Ents), \+ memberchk(E, Exceptes),
                 complement_qui_qualifie(C, T, H, G, P), \+ attestation(C, Zones, Statuts, T, H, G, P) ), Cands0),
    sort(Cands0, Candidats),
    findall(e(E, suppose, f5), ( member(E, Candidats), \+ coreferent_pose(C, Zones, Statuts, E) ), Supposes).

% coréférent d'une entité figurée par ailleurs : le lien du lecteur (copule, apposition), ou une autre mention de même nom, ou, sans
% nom, de même tête
coreferent_pose(C, Zones, Statuts, E) :-
    mentions_du_meme(C, E, E2), E2 \== E,
    posee(C, Zones, Statuts, E2), !.

mentions_du_meme(C, E, E2) :-
    classe_de_coreference(C, [E], Es), member(E2, Es).
mentions_du_meme(c(_, _, _, Ents, _), E, E2) :-
    memberchk(ent(E, Tete, Noms, _, _), Ents),
    member(ent(E2, Tete2, Noms2, _, _), Ents),
    (   Noms \== [] -> maplist(forme_basse, Noms, Fs), Noms2 \== [], maplist(forme_basse, Noms2, Fs)
    ;   Tete \== nom_propre, Tete2 == Tete
    ).

classe_de_coreference(C, Es0, Es) :-
    C = c(_, _, _, _, Fs),
    findall(Y, ( member(X, Es0), ( member(coref(X, Y), Fs) ; member(coref(Y, X), Fs) ), \+ memberchk(Y, Es0) ), Ys0),
    sort(Ys0, Ys),
    (   Ys == [] -> Es = Es0 ; append(Es0, Ys, Es1), classe_de_coreference(C, Es1, Es) ).

% --- La réécriture des qualificatifs -----------------------------------------------------------------------------------------------

requalifier(C, Zones, Statuts, portee(A, represente), portee(A, P), Trace) :- !,
    statuts_de(C, Zones, Statuts, A, Ss),
    (   memberchk(mentionne-R, Ss) -> P = source, tracer(C, A, R, mentionne, Trace)
    ;   memberchk(oeuvre-R, Ss) -> P = oeuvre, tracer(C, A, R, oeuvre, Trace)
    ;   P = represente, Trace = []
    ).
requalifier(C, Zones, Statuts, modalite(A, affirme), modalite(A, M), Trace) :- !,
    C = c(_, _, _, _, Fs),
    statuts_de(C, Zones, Statuts, A, Ss),
    (   memberchk(polarite(A, pos), Fs),
        ( memberchk(nie_ou_cache-R, Ss) -> St = nie_ou_cache ; memberchk(suppose-R, Ss) -> St = suppose )
    ->  M = non_affirme, tracer(C, A, R, St, Trace)
    ;   M = affirme, Trace = []
    ).
requalifier(_, _, _, F, F, []).

tracer(c(_, _, _, _, Fs), A, R, Apres, [figuration(A, R, Avant, Apres)]) :-
    (   memberchk(polarite(A, neg), Fs) -> Avant = nie_ou_cache
    ;   memberchk(portee(A, P), Fs), P \== represente -> Avant = P
    ;   memberchk(modalite(A, M), Fs), M \== affirme -> Avant = M
    ;   Avant = figure
    ).

% les Statut-Regle d'une assertion, dans l'ordre des règles (la première règle est celle que la trace nomme)
statuts_de(C, Zones, Statuts, A, Ss) :-
    cibles(C, A, Es, Ts),
    findall(R-St, ( member(E, Es), member(e(E, St, R), Statuts)
                  ; member(T, Ts), position(T, S, I), member(z(S, I, St, R), Zones) ), L0),
    sort(L0, L),
    findall(St-R, member(R-St, L), Ss).

% les entités et les jetons d'une assertion : l'entité, ses noms et ses propriétés suivent l'entité ; les événements et les relations
% gardent leurs qualificatifs, sauf dans une zone
cibles(c(_, _, _, Ents, _), A, [A], [T]) :- memberchk(ent(A, _, _, T, _), Ents), !.
cibles(c(_, _, _, Ents, Fs), A, [E], [T]) :- memberchk(nom(A, E, _, _), Fs), !, memberchk(ent(E, _, _, T, _), Ents).
cibles(c(_, _, _, Ents, Fs), A, [E], [T, TP]) :-
    memberchk(propriete(A, E, _, passage_de(TP)), Fs), !, memberchk(ent(E, _, _, T, _), Ents).
cibles(c(_, _, _, _, Fs), A, [], [T]) :- memberchk(evenement(A, _, passage_de(T)), Fs), !.
cibles(c(_, _, _, _, Fs), A, [], [T]) :- memberchk(relation(A, _, _, _, passage_de(T)), Fs), !.
cibles(_, A, _, _) :-                               % toute assertion qualifiée est l'une des précédentes : jamais un échec muet
    throw(error(existence_error(assertion_qualifiee, A), context(figuration:requalifier/6, 'assertion inconnue'))).
