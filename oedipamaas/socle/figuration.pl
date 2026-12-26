/*  Ce que le texte figure et ce qu'il ne fait que mentionner (docs/FIGURATION_ET_MENTION.md, 1.5) : le statut des entités (règles F1
    à F5) et la réécriture des qualificatifs `portee` et `modalite`, après les portées du discours, l'ancrage et le récit rapporté.
    Appelé par interpretation:interpreter/8 SEULEMENT avec l'option figuration(Regles).

    Le module ne nomme AUCUN mot plein : des relations UD, des classes fermées grammaticales (déterminants, prépositions,
    subordonnants, mots interrogatifs) et des appels à la ressource (oedipamaas/k/figuration_lexique.pl). Chaque règle retire un
    appui, elle n'en crée jamais, ni de contenu ni d'œuvre (§ 1, I-RETRAIT) : les seules réécritures sont `portee represente` en
    `source` ou `non_ancre`, et `modalite affirme` en `non_affirme`. Le module n'écrit jamais `represente` ni `oeuvre`, et ne
    touche ni la polarité ni l'énonciateur ; une portée autre que `represente` et une modalité autre qu'`affirme` sont conservées.
    Une assertion niée (polarite neg) n'est réécrite par aucune règle, ni en portée ni en modalité : un appui négatif fonde une
    réfutation, et le retirer pourrait lever une contradiction. La trace n'en dit rien.

    Les statuts : oeuvre (portee non_ancre : seul le lecteur de base pose `portee oeuvre`, la seule qu'un atome `genre(W)` accepte,
    satisfaction:appui_core), mentionne (portee source), nie_ou_cache et suppose (modalite non_affirme). En interne (partage de F3,
    ancrage et antécédents de F2), le statut reste nommé oeuvre : seule l'écriture du qualificatif change. Une entité niée peut
    recevoir un statut en interne et le partager avec ses compléments (F3) ; seules ses assertions niées restent inchangées.

    Ce qui porte sur une ENTITÉ (son assertion, ses noms, ses propriétés) : F1, F2, F3 (partage du statut d'une tête), F4 (thème d'un
    prédicat de non-visibilité), F5. Ce qui porte sur une ZONE de la phrase (le sous-arbre d'un jeton : entités, noms, propriétés,
    événements et relations) : F3 (contenu d'un nom de texte, complément d'un verbe de communication), F4 (question, doute, relative
    libre).

    La trace : une liste de figuration(Assertion, Regle, StatutAvant, StatutApres), un terme par qualificatif réécrit (les entités,
    e_P_J, s'y comptent à part des noms n_, des propriétés q_, des événements v_ et des relations r_ : une entité passée à l'œuvre est
    un terme d'assertion e_ et de StatutApres oeuvre) ; StatutAvant est
    figure, ou la portée ou la modalité d'avant si elle n'est pas celle par défaut.  */
:- module(figuration, [ regles_figuration/2,     % +Options, -Regles : les règles demandées ; échoue sans figuration(_)
                        figurer/7                % +Langue, +Regles, +Jetons, +Entites, +Faits0, -Faits, -Trace
                      ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(assoc)).
:- use_module(library(pairs)).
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

% c(Langue, Regles, Arbre, Entites, Faits) : le contexte d'un document, indexé une fois (le coût par jeton ne dépend pas de la
% longueur du texte) : Arbre = a(Jetons, ParPosition, Enfants) ; Entites = en(Liste, ParIdentifiant, ParMembre, ParTete, ParNoms) ;
% Faits = fs(ParAssertion, Coreferences)
figurer(_, [], _, _, Fs, Fs, []) :- !.
figurer(La, Regles, Ts, Ents, Fs0, Fs, Trace) :-
    must_be(oneof([en, fr]), La),
    verifier_k(La),
    indexer_jetons(Ts, Arbre),
    indexer_entites(Ents, IxEnts),
    indexer_faits(Fs0, IxFs),
    C = c(La, Regles, Arbre, IxEnts, IxFs),
    zones(C, Zones0),
    indexer_zones(Zones0, Zones),                                       % z(S, I, Statut, Regle)
    sujets_de_representation(C, SujetsF1, ObjetsDuPont),
    themes_non_visibles(C, Caches),                        % e(E, nie_ou_cache, f4)
    (   memberchk(f1, Regles) -> findall(e(E, oeuvre, f1), member(E, SujetsF1), F1s) ; F1s = [] ),
    append(F1s, Caches, Directs),
    indexer_statuts(Directs, IxDirects),
    exceptes(C, Zones, IxDirects, Exceptes),
    partage(C, Zones, Directs, ObjetsDuPont, Exceptes, Partages),       % F2 et le partage de F3, jusqu'au point fixe
    append(Directs, Partages, Avant5),
    indexer_statuts(Avant5, IxAvant5),
    (   memberchk(f5, Regles) -> supposes(C, Zones, IxAvant5, Exceptes, F5s) ; F5s = [] ),
    append(Avant5, F5s, Statuts0), sort(Statuts0, Statuts1),
    indexer_statuts(Statuts1, Statuts),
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

% --- Les index ---------------------------------------------------------------------------------------------------------------

indexer_jetons(Ts, a(Ts, ParPosition, Enfants)) :-
    findall((S-I)-T, ( member(T, Ts), T = t(S, I, _, _, _, _, _, _, _, _) ), P0),
    list_to_assoc(P0, ParPosition),                       % deux jetons à la même position sont refusés (erreur)
    findall((S-H)-T, ( member(T, Ts), T = t(S, _, _, _, _, _, H, _, _, _), H > 0 ), E0),
    grouper(E0, Enfants).

% grouper(+Paires, -Assoc) : clé -> valeurs, dans leur ordre d'arrivée
grouper(Paires, Assoc) :-
    keysort(Paires, Triees), group_pairs_by_key(Triees, Groupes), list_to_assoc(Groupes, Assoc).

indexer_entites(Ents, en(Ents, ParE, ParMembre, ParTete, ParNoms)) :-
    findall(E-X, ( member(X, Ents), X = ent(E, _, _, _, _) ), P0), premiers(P0, ParE),
    findall((S-I)-E, ( member(ent(E, _, _, _, Ms), Ents), member(t(S, I, _, _, _, _, _, _, _, _), Ms) ), M0), premiers(M0, ParMembre),
    findall(Tete-E, member(ent(E, Tete, _, _, _), Ents), T0), grouper(T0, ParTete),
    findall(Fs-E, ( member(ent(E, _, Noms, _, _), Ents), Noms \== [], maplist(forme_basse, Noms, Fs) ), N0), grouper(N0, ParNoms).

% premiers(+Paires, -Assoc) : la première valeur de chaque clé
premiers(Paires, Assoc) :-
    keysort(Paires, Triees), group_pairs_by_key(Triees, Groupes),
    findall(K-V, member(K-[V|_], Groupes), Ps), list_to_assoc(Ps, Assoc).

indexer_faits(Fs, fs(ParA, Coref)) :-
    findall(A-F, ( member(F, Fs), assertion_indexee(F, A) ), P0), grouper(P0, ParA),
    findall(X-Y, ( member(coref(U, V), Fs), ( X = U, Y = V ; X = V, Y = U ) ), C0), grouper(C0, Coref).

assertion_indexee(F, A) :-
    F =.. [N, A|_],
    memberchk(N, [portee, modalite, polarite, nom, propriete, evenement, relation]).

indexer_statuts(Statuts, Assoc) :-
    findall(E-(St-R), member(e(E, St, R), Statuts), P), grouper(P, Assoc).
indexer_zones(Zones, Assoc) :-
    findall((S-I)-(St-R), member(z(S, I, St, R), Zones), P), grouper(P, Assoc).

a_statut(Statuts, E, St, R) :- get_assoc(E, Statuts, L), member(St-R, L).
en_zone(Zones, S, I) :- get_assoc(S-I, Zones, _).

% un fait d'une assertion (portee, modalite, polarite, nom…), l'assertion étant connue
fait(c(_, _, _, _, fs(ParA, _)), F) :-
    arg(1, F, A), get_assoc(A, ParA, L), memberchk(F, L).

% --- L'arbre -----------------------------------------------------------------------------------------------------------------

jeton(a(_, ParPosition, _), S, I, T) :- get_assoc(S-I, ParPosition, T).
noeud(a(Ts, _, _), T) :- member(T, Ts).
enfant(a(_, _, Enfants), t(S, I, _, _, _, _, _, _, _, _), E) :-
    get_assoc(S-I, Enfants, Es), member(E, Es).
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
sous_arbre(Ts, T, X) :- ( X = T ; enfant(Ts, T, K), sous_arbre(Ts, K, X) ).

passif(Ts, V) :-
    (   trait(V, 'Voice', 'Pass') -> true
    ;   enfant(Ts, V, X), rel_complete(X, R), memberchk(R, ['aux:pass', 'nsubj:pass']) -> true
    ).

relative(T) :- rel_complete(T, R), sub_atom(R, _, _, _, relcl), !.

% l'entité d'un jeton ; un pronom relatif désigne le nom que la relative complète
entite(c(_, _, _, en(_, _, ParMembre, _, _), _), t(S, I, _, _, _, _, _, _, _, _), E) :-
    get_assoc(S-I, ParMembre, E).

% l'entité d'identifiant E : ent(E, Tete, Noms, Jeton, Membres)
ent(c(_, _, _, en(_, ParE, _, _, _), _), ent(E, Tete, Noms, T, Ms)) :-
    ( nonvar(E) -> get_assoc(E, ParE, ent(E, Tete, Noms, T, Ms)) ; assoc_to_values(ParE, Vs), member(ent(E, Tete, Noms, T, Ms), Vs) ).
entites(c(_, _, _, en(Ents, _, _, _, _), _), Ents).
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

% § 2, « Ordre et quantificateurs » (1.4) : un retrait par la classe d'un mot exige que TOUS les sens du mot dans sa catégorie
% soient de la classe (la lecture ne retient pas de sens : il n'y en a pas d'autre critère) ; un mot sans aucun sens n'en est pas
tous_les_sens(Sens, Classe) :-
    Sens \== [], forall(member(S, Sens), classe_figuration(Classe, S)).

sens_de(C, T, Pos, Sens) :- findall(S, sens(C, T, Pos, S), Sens).

% une attestation positive d'un seul sens l'emporte toujours : partie du corps, représentation, contenant (la partie par
% méronymie dépend du complément : contenu_de_texte)
texte_pour_le_retrait(C, T) :-
    categorie(T, 'NOUN'), sens_de(C, T, n, Ss), tous_les_sens(Ss, texte),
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
    sens_de(C, T, v, Ss), tous_les_sens(Ss, communiquer).

% --- F1 : le sujet d'un prédicat de représentation -------------------------------------------------------------------------------

% SujetsF1 : les entités de F1 ; ObjetsDuPont : les objets de ces prédicats, qui restent figurés. Le motif est reconnu que f1 soit
% demandée ou non : le pont existe indépendamment des règles actives
sujets_de_representation(C, Sujets, Objets) :-
    C = c(_, _, Ts, _, _),
    findall(E-V, ( noeud(Ts, V), verbe_de(C, V, representer), sujet_de(C, V, X), referent(C, X, E), peut_etre_l_oeuvre(C, E) ), EVs),
    findall(E, member(E-_, EVs), S0), sort(S0, Sujets),
    findall(O, ( member(_-V, EVs), enfant(Ts, V, obj, X), ( Y = X ; enfant(Ts, X, conj, Y) ), referent(C, Y, O) ), O0),
    sort(O0, Objets).

% un nom de la classe des supports et représentations qui n'est pas une personne nommée (ni un nom propre)
peut_etre_l_oeuvre(C, E) :-
    ent(C, ent(E, _, [], T, _)),
    nom_de(C, T, support_ou_representation).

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
                ( noeud(Ts, P), predicat_non_visible(C, P), theme(C, P, X0), ( X = X0 ; enfant(Ts, X0, conj, X) ), referent(C, X, E) ),
                S0), sort(S0, Statuts)
    ;   Statuts = []
    ).

% (1.4) tous les sens du mot dans sa catégorie : verbe, les sens du verbe (particule comprise) ; adjectif, les sens d'adjectif du
% lemme, sinon de la forme (un participe rangé adjectif avec le lemme de son verbe : « hidden », lemme « hide » ; « lost », lemme
% « lose »), sinon, la forme n'ayant aucun sens d'adjectif, les sens du verbe
predicat_non_visible(C, P) :-
    categorie(P, 'VERB'), sens_de(C, P, v, Ss), tous_les_sens(Ss, non_visible).
predicat_non_visible(C, P) :-
    categorie(P, 'ADJ'), sens_adjectif(C, P, Ss), tous_les_sens(Ss, non_visible).

sens_adjectif(C, P, Ss) :-
    sens_de(C, P, a, S1),
    (   S1 \== [] -> Ss = S1
    ;   participe_adjectival(P)
    ->  C = c(La, _, _, _, _), forme_basse(P, F), findall(S, sens_du_mot(La, a, F, S), S2),
        ( S2 \== [] -> Ss = S2 ; sens_de(C, P, v, Ss) )
    ;   Ss = []
    ).

participe_adjectival(P) :-
    categorie(P, 'ADJ'), lemme(P, L), forme_basse(P, F), F \== L, \+ trait(P, 'Degree', 'Cmp'), \+ trait(P, 'Degree', 'Sup').

% le thème (§ 2, F4) : le sujet d'un attribut ou d'un passif, l'objet d'un verbe actif, le nom modifié par l'adjectif ou le
% participe. Le sujet d'un intransitif fini n'en est pas (1.2) ; le passif est celui que pose l'analyse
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
theme(C, P, X) :-                                   % passif ou attribut coordonné, sujet partagé (« he stands and is hidden »)
    C = c(_, _, Ts, _, _),
    rel(P, conj), \+ enfant(Ts, P, nsubj, _),
    ( passif(Ts, P), \+ enfant(Ts, P, obj, _) -> true ; enfant(Ts, P, cop, _) ),
    tete(Ts, P, Q), enfant(Ts, Q, nsubj, X).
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
    ;   passif(Ts, P), \+ enfant(Ts, P, obj, _)
    ).

% un verbe actif sans objet ni complétive (un pronom réfléchi ne compte pas : « il se cache »), pour la participiale
intransitif(Ts, V) :-
    categorie(V, 'VERB'), \+ passif(Ts, V),
    \+ ( enfant(Ts, V, X), rel(X, R), memberchk(R, [obj, iobj, ccomp]), \+ reflechi(X) ).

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
            ( zone_de(C, Regles, Racine, St, R), sous_arbre(Ts, Racine, X), position(X, S, I) ),
            Z0),
    findall(z(S, I, mentionne, f3),                 % un pronom relatif objet : le nom qu'il reprend, seul
            ( memberchk(f3, Regles), objet_de_communication(C, P), antecedent(C, P, N), position(N, S, I) ),
            Z1),
    append(Z0, Z1, Z), sort(Z, Zones).

zone_de(C, Regles, T, mentionne, f3) :-             % le contenu d'un nom de texte
    memberchk(f3, Regles),
    C = c(_, _, Ts, _, _),
    noeud(Ts, T), contenu_de_texte(C, T).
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
    noeud(Ts, V), verbe_de_communication_seule(C, V),
    enfant(Ts, V, X), rel_complete(X, R),
    (   memberchk(R, [obj, ccomp]) -> true
    ;   rel(X, obl), preposition(Ts, X, P), de_sujet(P)
    ).

de_sujet(P) :- memberchk(P, [about, de, 'd\'', 'd’']).
de_possession(P) :- memberchk(P, [of, de, 'd\'', 'd’']).
preposition(Ts, T, P) :- enfant(Ts, T, case, K), lemme(K, P).

% subordonnants et mots interrogatifs : des classes fermées
portee_de_question(Ts, V) :-                        % « whether » ; « if », « si » d'une interrogative indirecte (pas d'une condition)
    noeud(Ts, M), rel(M, Rm), memberchk(Rm, [mark, cc]), lemme(M, L),
    tete(Ts, M, V),
    (   L == whether -> true
    ;   memberchk(L, [if, si]), rel(V, Rv), memberchk(Rv, [ccomp, csubj, xcomp, acl]), \+ relative(V)
    ).
portee_de_question(Ts, R) :-                        % « whatever », « quoi que » : la relative libre
    noeud(Ts, M), libre(Ts, M),
    (   enfant(Ts, M, acl, _) -> R = M ; proposition(Ts, M, R) ).
portee_de_question(Ts, R) :-                        % « which », « lequel », « quel » interrogatifs (pas une relative à antécédent)
    noeud(Ts, M), lemme(M, L), memberchk(L, [which, lequel, quel]),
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

% complement_de(+Ts, +H, -T, -Genre, -Premier) : les compléments de H (le même rapport que complement/5, pris par la tête)
complement_de(Ts, H, T, Genre, Premier) :-
    enfant(Ts, H, Premier), \+ rel(Premier, conj), genre_de_complement(Premier, Genre),
    conjoint_de(Ts, Premier, T).
conjoint_de(_, T, T).
conjoint_de(Ts, T0, T) :- enfant(Ts, T0, conj, T1), conjoint_de(Ts, T1, T).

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
    C = c(_, _, Ts, _, _),
    entites(C, Ents),
    findall(E, ( member(ent(E, _, _, T, _), Ents), complement(Ts, T, H, G, P), dit_le_sujet_figure(C, T, G, P),
                 representation_posee(C, Zones, Directs, H) ), Es0),
    sort(Es0, Es).

dit_le_sujet_figure(C, T, G, P) :-
    C = c(_, _, Ts, _, _),
    dit_le_sujet(Ts, G, P),
    \+ texte_pour_le_retrait(C, T).

representation_posee(C, Zones, Directs, H) :-
    nom_de_representation(C, H),
    position(H, S, I), \+ en_zone(Zones, S, I),
    (   entite(C, H, E)
    ->  \+ a_statut(Directs, E, nie_ou_cache, _),
        \+ fait(C, polarite(E, neg)),
        fait(C, portee(E, Por)), memberchk(Por, [represente, oeuvre])
    ;   true
    ).

% --- F2 et le partage du statut d'une tête (F3) ----------------------------------------------------------------------------------

% jusqu'au point fixe : F2 dépend des antécédents figurés, que le partage peut retirer ; les statuts ne font que s'ajouter
partage(C, Zones, Directs, Pont, Exceptes, Statuts) :-
    point_fixe(C, Zones, Directs, Pont, Exceptes, [], Statuts).

point_fixe(C, Zones, Directs, Pont, Exceptes, S0, S) :-
    append(Directs, S0, Connus0),
    indexer_statuts(Connus0, Connus),
    findall(X, nouveau_statut(C, Zones, Connus, Pont, Exceptes, X), Xs0), sort(Xs0, Xs),
    sort(S0, T0), ord_subtract(Xs, T0, Neufs),
    (   Neufs == [] -> S = S0
    ;   append(S0, Neufs, S1), point_fixe(C, Zones, Directs, Pont, Exceptes, S1, S)
    ).

nouveau_statut(C, Zones, Connus, Pont, Exceptes, e(E, nie_ou_cache, f2)) :-
    C = c(_, Regles, _, _, _),
    memberchk(f2, Regles),
    entites(C, Ents),
    member(ent(E, Tete, _, T, _), Ents),
    ( nom_de(C, T, support_ou_representation) -> true ; nom_de(C, T, partie_de_l_oeuvre) ),
    defini(C, T),
    \+ a_statut(Connus, E, oeuvre, f1),                % F1 l'emporte : le sujet de représentation désigne l'œuvre
    \+ fait(C, portee(E, oeuvre)),                     % déjà l'œuvre
    \+ memberchk(E, Pont), \+ memberchk(E, Exceptes),
    \+ ancre_dans_la_scene(C, Connus, T),
    \+ antecedent_figure(C, Zones, Connus, E, Tete, T).

nouveau_statut(C, _, Connus, Pont, Exceptes, e(E, Statut, f3)) :-
    C = c(_, Regles, Ts, _, _),
    memberchk(f3, Regles),
    entites(C, Ents),
    member(ent(E, _, _, T, _), Ents),
    complement(Ts, T, H, _, _),
    entite(C, H, EH), EH \== E,
    \+ memberchk(E, Pont), \+ memberchk(E, Exceptes),
    statut_partage(C, Connus, EH, Statut).

statut_partage(C, Connus, E, oeuvre) :- ( a_statut(Connus, E, oeuvre, _) -> true ; fait(C, portee(E, oeuvre)) ).
statut_partage(_, Connus, E, nie_ou_cache) :- ( a_statut(Connus, E, nie_ou_cache, f2) -> true ; a_statut(Connus, E, nie_ou_cache, f3) ).

% F2 (1.4) : un défini que son complément de nom (« of », « de », génitif) ancre dans la scène n'est pas un pont vers l'œuvre
% (« le bord de l'eau ») ; le complément qui désigne lui-même l'œuvre (statut œuvre, ou pont de F2) dans la même lecture n'ancre
% pas (« the lower edge of the panel ») ; la classe lexicale n'y suffit pas. La portée oeuvre que le lecteur donne à certains mots
% quel que soit le déterminant (« panel ») ne compte que sous un défini : un indéfini est figuré (« the margin of a panel »)
ancre_dans_la_scene(C, Connus, T) :-
    C = c(_, _, Ts, _, _),
    complement_de(Ts, T, X, G, P),
    complement_de_possession(Ts, G, P),
    nom(X),
    \+ designe_l_oeuvre(C, Connus, X), !.

designe_l_oeuvre(C, Connus, X) :-
    entite(C, X, E),
    (   fait(C, portee(E, oeuvre)), defini(C, X) -> true
    ;   a_statut(Connus, E, oeuvre, _) -> true
    ;   a_statut(Connus, E, nie_ou_cache, f2)
    ).

% une mention antérieure de même lemme, posée comme figurée
antecedent_figure(C, Zones, Statuts, E, Tete, T) :-
    C = c(_, _, _, en(_, _, _, ParTete, _), _),
    position(T, S, I),
    get_assoc(Tete, ParTete, Es),
    member(E2, Es), E2 \== E,
    ent(C, ent(E2, _, _, T2, _)),
    position(T2, S2, I2), S2-I2 @< S-I,
    posee(C, Zones, Statuts, E2), !.

% posée comme figurée : affirmée, représentée, sans statut ; un complément que F5 ne tient que par la coréférence ne pose rien
posee(C, Zones, Statuts, E) :-
    C = c(_, Regles, _, _, _),
    fait(C, portee(E, represente)), fait(C, modalite(E, affirme)), fait(C, polarite(E, pos)),
    \+ a_statut(Statuts, E, _, _),
    ent(C, ent(E, _, _, T, _)),
    position(T, S, I), \+ en_zone(Zones, S, I),
    \+ ( memberchk(f5, Regles), complement_qui_qualifie(C, T, H, G, P), \+ attestation(C, Zones, Statuts, T, H, G, P) ).

% F2 : un déterminant défini ou démonstratif, ou le possessif « its » (les possessifs français ne marquent pas l'humain)
defini(c(La, _, Ts, _, _), T) :-
    enfant(Ts, T, D), rel_complete(D, R),
    (   rel(D, det), determinant_defini(D) -> true
    ;   memberchk(R, [det, 'det:poss', 'nmod:poss']), La == en, forme_basse(D, its)
    ), !.

determinant_defini(D) :-
    \+ trait(D, 'Poss', 'Yes'),
    (   trait(D, 'Definite', 'Def') -> true
    ;   trait(D, 'PronType', 'Dem') -> true
    ;   forme_basse(D, F), memberchk(F, [the, this, that, these, those, le, la, les, 'l\'', 'l’', ce, cet, cette, ces])
    ).

% --- F5 : le complément de nom qui qualifie ---------------------------------------------------------------------------------------

% le complément en position de possesseur : `nmod:poss` (génitif compris), `nmod` introduit par « of » ou « de »
complement_de_possession(Ts, G, P) :-
    (   G == possessif -> true
    ;   G == nmod, preposition(Ts, P, Pr), de_possession(Pr)
    ).

% un nom (§ 2, F5 (1.4)) : NOUN ou PROPN, jamais un pronom ni un numéral
nom(T) :- categorie(T, Cat), memberchk(Cat, ['NOUN', 'PROPN']).

% F5 : un nom en position de complément d'un nom
complement_qui_qualifie(c(_, _, Ts, _, _), T, H, G, P) :-
    nom(T),
    complement(Ts, T, H, G, P),
    nom(H),
    complement_de_possession(Ts, G, P).

% les attestations positives qui ne passent pas par la coréférence
attestation(C, Zones, Statuts, T, H, G, P) :-
    (   partie(C, H, T) -> true
    ;   dit_le_sujet_figure(C, T, G, P), representation_posee(C, Zones, Statuts, H) -> true
    ;   evenement(C, H) -> true
    ;   nom_de(C, H, contenant_ou_collection)
    ).

partie(C, H, T) :-
    categorie(H, 'NOUN'),
    (   sens(C, H, n, S), partie_du_corps(S) -> true
    ;   categorie(T, 'NOUN'), sens(C, H, n, SH), sens(C, T, n, ST), partie_figuration(SH, ST) -> true
    ).

% la tête est un nom d'action ou d'événement : son complément en est un argument (1.4, nominalisations)
evenement(C, H) :-
    nom(H), once(( sens(C, H, n, S), evenement_figuration(S) )).

% F5 ne s'ajoute pas à un statut déjà posé (F1 à F4, portée ou modalité d'avant, zone) : seule une entité encore `represente` et
% `affirme` est candidate
encore_figure(C, Zones, Statuts, E, T) :-
    fait(C, portee(E, represente)), fait(C, modalite(E, affirme)),
    \+ a_statut(Statuts, E, _, _),
    position(T, S, I), \+ en_zone(Zones, S, I).

supposes(C, Zones, Statuts, Exceptes, Supposes) :-
    entites(C, Ents),
    findall(E, ( member(ent(E, _, _, T, _), Ents), \+ memberchk(E, Exceptes), encore_figure(C, Zones, Statuts, E, T),
                 complement_qui_qualifie(C, T, H, G, P), \+ attestation(C, Zones, Statuts, T, H, G, P) ), Cands0),
    sort(Cands0, Candidats),
    findall(e(E, suppose, f5), ( member(E, Candidats), \+ coreferent_pose(C, Zones, Statuts, E) ), Supposes).

% coréférent d'une entité figurée par ailleurs : le lien du lecteur (copule, apposition), ou une autre mention de même nom propre,
% ou de même lemme de tête (titre compris : « the chair of saint Jerome … the saint sings »)
coreferent_pose(C, Zones, Statuts, E) :-
    mentions_du_meme(C, E, E2), E2 \== E,
    posee(C, Zones, Statuts, E2), !.

mentions_du_meme(C, E, E2) :-
    classe_de_coreference(C, [E], Es), member(E2, Es).
mentions_du_meme(C, E, E2) :-
    C = c(_, _, _, en(_, _, _, ParTete, ParNoms), _),
    ent(C, ent(E, Tete, Noms, _, _)),
    (   Noms \== [], maplist(forme_basse, Noms, Fs), get_assoc(Fs, ParNoms, Es), member(E2, Es)
    ;   Tete \== nom_propre, get_assoc(Tete, ParTete, Es), member(E2, Es)
    ).

classe_de_coreference(C, Es0, Es) :-
    C = c(_, _, _, _, fs(_, Coref)),
    findall(Y, ( member(X, Es0), get_assoc(X, Coref, Ys1), member(Y, Ys1), \+ memberchk(Y, Es0) ), Ys0),
    sort(Ys0, Ys),
    (   Ys == [] -> Es = Es0 ; append(Es0, Ys, Es1), classe_de_coreference(C, Es1, Es) ).

% --- La réécriture des qualificatifs -----------------------------------------------------------------------------------------------

% (1.5) une assertion niée n'est réécrite par aucune règle (§ 1, « Le sens de la prudence ») : rien dans la trace
requalifier(C, _, _, F, F, []) :-
    ( F = portee(A, _) -> true ; F = modalite(A, _) ),
    fait(C, polarite(A, neg)), !.
requalifier(C, Zones, Statuts, portee(A, represente), portee(A, P), Trace) :- !,
    statuts_de(C, Zones, Statuts, A, Ss),
    (   memberchk(mentionne-R, Ss) -> P = source, tracer(C, A, R, mentionne, Trace)
    ;   memberchk(oeuvre-R, Ss) -> P = non_ancre, tracer(C, A, R, oeuvre, Trace)     % 1.5 : la trace garde le motif oeuvre
    ;   P = represente, Trace = []
    ).
requalifier(C, Zones, Statuts, modalite(A, affirme), modalite(A, M), Trace) :- !,
    statuts_de(C, Zones, Statuts, A, Ss),
    (   ( memberchk(nie_ou_cache-R, Ss) -> St = nie_ou_cache ; memberchk(suppose-R, Ss) -> St = suppose )
    ->  M = non_affirme, tracer(C, A, R, St, Trace)
    ;   M = affirme, Trace = []
    ).
requalifier(_, _, _, F, F, []).

tracer(C, A, R, Apres, [figuration(A, R, Avant, Apres)]) :-
    (   fait(C, portee(A, P)), P \== represente -> Avant = P
    ;   fait(C, modalite(A, M)), M \== affirme -> Avant = M
    ;   Avant = figure
    ).

% les Statut-Regle d'une assertion, dans l'ordre des règles (la première règle est celle que la trace nomme)
statuts_de(C, Zones, Statuts, A, Ss) :-
    cibles(C, A, Es, Ts),
    findall(R-St, ( member(E, Es), a_statut(Statuts, E, St, R)
                  ; member(T, Ts), position(T, S, I), get_assoc(S-I, Zones, L1), member(St-R, L1) ), L0),
    sort(L0, L),
    findall(St-R, member(R-St, L), Ss).

% les entités et les jetons d'une assertion : l'entité, ses noms et ses propriétés suivent l'entité ; les événements et les relations
% gardent leurs qualificatifs, sauf dans une zone
cibles(C, A, [A], [T]) :- ent(C, ent(A, _, _, T, _)), !.
cibles(C, A, [E], [T]) :- fait(C, nom(A, E, _, _)), !, ent(C, ent(E, _, _, T, _)).
cibles(C, A, [E], [T, TP]) :-
    fait(C, propriete(A, E, _, passage_de(TP))), !, ent(C, ent(E, _, _, T, _)).
cibles(C, A, [], [T]) :- fait(C, evenement(A, _, passage_de(T))), !.
cibles(C, A, [], [T]) :- fait(C, relation(A, _, _, _, passage_de(T))), !.
cibles(_, A, _, _) :-                               % toute assertion qualifiée est l'une des précédentes : jamais un échec muet
    throw(error(existence_error(assertion_qualifiee, A), context(figuration:requalifier/6, 'assertion inconnue'))).
