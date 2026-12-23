/*  PR-2a : la distribution des alternatives des classes Iconclass (SPEC_OU_DISTRIBUE.md v0.2 ;
    docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 12). Une classe est lue comme un « ou » de ses segments ; quand un segment
    n'est que le complément d'une tête énoncée dans un autre (« peinture du corps ou du visage »), la tête n'est pas recopiée et la
    branche est plus générale que l'énoncé. On lit l'arbre du libellé entier :
      - tête à distribuer : H, gouverneur du premier conjoint C1 (nmod, obl, amod, acl, « with/avec ») dont C2 est le conj ; ou,
        C2 étant conj de H, H dont un complément C1 porte exactement le même marqueur que C2 (E1 ; « des » exclu). La branche de C2
        reçoit les atomes de H et la relation qui lie H à C1 dans la branche de C1, reportée sur C2 ;
      - abstention (coordination_non_resolue, ligne partielle, aucune recopie sur la ligne) : complément partagé porté par la
        dernière tête ; marqueur différent ou absent (E1) ; préposition propre à C2 autre que celle de C1 ; H conjoint ou sous
        négation ; relation de H à C1 non lue (jamais un type, une propriété ni un meme seuls) ; « ou/and » sans conj ;
      - lemme douteux (E2, français) : une branche réduite à un nom pluriel dont le lemme n'est ni la forme ni le singulier
        régulier est retirée (alternative_lemme_douteux(Forme)).
    La règle ne fait qu'ajouter des conditions à une branche, en retirer une, ou ajouter une raison : appliquée APRÈS la décision
    de statut, elle ne rend jamais compilee une ligne qui ne l'était pas. La nécessaire n'est pas touchée.

    alternatives(+L, +Mots, +Segments0, +Segments, +Alternatives, -Reformulation)
        Mots          l'analyse du libellé entier ; Segments0 les segments avant la reprise de contexte, Segments après
        Alternatives  [Conditions-Raisons-Segment] (requetes_iconclass:compiler_/7)
        Reformulation aucune | reformulation(Branches, Raisons) : Branches les listes de conditions retenues ([] : plus de branche)
    reformuler(+Reformulation, +Statut0, +Raisons0, +Suff0, +Nec0, -Statut, -Raisons, -Suff, -Nec)
*/
:- module(distribution_classe, [ alternatives/6, reformuler/9 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(yall)).
:- use_module(requetes, []).
:- use_module(definitions, []).
:- use_module(fidelite, []).

alternatives(L, Ms, Ss0, Ss, Alts, Ref) :-
    must_be(oneof([en, fr]), L), must_be(list, Ms), must_be(list, Alts),
    length(Ss0, Len), length(Ss, Len),                  % la reprise de contexte garde les segments un pour un
    findall(P, paire(Ms, Ss0, P), Ps),
    findall(A, ( member(P, Ps), action(Ms, P, A) ), As0),
    ( Ps == [], sans_conj(Ms, Ss0) -> As = [abstention|As0] ; As = As0 ),
    maplist(conditions_du_segment(Alts), Ss, Bs0),
    (   memberchk(abstention, As) -> Bs1 = Bs0, Abs = oui
    ;   foldl(distribuer(Bs0), As, Bs0-non, Bs2-Abs),
        ( Abs == oui -> Bs1 = Bs0 ; Bs1 = Bs2 )
    ),
    retirer_douteuses(L, Ss, Bs1, Bs, Formes),     % E2 juge le segment de la branche (segments_complets, reprise comprise)
    (   Abs == oui -> maplist(fidelite:terme_du_segment, Ss, Termes), Rc = [coordination_non_resolue(Termes)] ; Rc = [] ),
    findall(alternative_lemme_douteux(F), member(F, Formes), Rl),
    append(Rc, Rl, Rs),
    exclude(==(aucune), Bs, Branches), exclude(==(aucune), Bs0, Branches0),
    (   Rs == [], Branches == Branches0 -> Ref = aucune ; Ref = reformulation(Branches, Rs) ).

conditions_du_segment(Alts, S, B) :- ( member(Cs-_-S2, Alts), S2 == S -> B = Cs ; B = aucune ).

% --- l'arbre ----------------------------------------------------------------------------------------------------------------

indice(mot(I, _, _, _, _, _, _, _, _), I).
categorie(mot(_, _, _, C, _, _, _, _, _), C).
forme(mot(_, F0, _, _, _, _, _, _, _), F) :- downcase_atom(F0, F1), ( F1 == 'd’' -> F = 'd\'' ; F = F1 ).
gouverneur(mot(_, _, _, _, _, H, _, _, _), H).
relation_de(mot(_, _, _, _, _, _, D, _, _), R) :- atomic_list_concat([R|_], ':', D).

mot_d_indice(Ms, I, M) :- member(M, Ms), indice(M, I), !.
fils(Ms, P, E) :- indice(P, I), member(E, Ms), gouverneur(E, I).
segment_de(Ss, M, K) :- indice(M, I), nth1(K, Ss, S), member(X, S), indice(X, I), !.
premier_conjoint(Ms, M, P) :-
    ( relation_de(M, conj), gouverneur(M, H), mot_d_indice(Ms, H, Q) -> premier_conjoint(Ms, Q, P) ; P = M ).

% le marqueur (préposition ou article contracté) qui introduit M
marqueur(Ms, M, W) :-
    fils(Ms, M, E), relation_de(E, R), memberchk(R, [case, det]), forme(E, W),
    memberchk(W, [of, de, du, des, 'd\'', with, avec, en]), !.
complement(Ms, H, C) :- fils(Ms, H, C), relation_de(C, R), memberchk(R, [nmod, obl, appos]), marqueur(Ms, C, _).

% deux conjoints (le premier, C1 ; un autre, C2) dans deux segments différents
paire(Ms, Ss, p(C1, C2, K1, K2)) :-
    member(C2, Ms), relation_de(C2, conj), categorie(C2, Cat), \+ memberchk(Cat, ['DET', 'ADP', 'CCONJ', 'PUNCT', 'SYM']),
    premier_conjoint(Ms, C2, C1), segment_de(Ss, C1, K1), segment_de(Ss, C2, K2), K1 \== K2.

% action(+Mots, +Paire, -Action) : abstention, ou d(H, C1, C2, K1, K2) (H à recopier, avec sa relation à C1, sur C2) ; aucune
% action quand les deux conjoints sont des têtes autonomes
action(Ms, p(C1, C2, _, _), abstention) :- complement_partage(Ms, C1, C2), !.
action(Ms, p(C1, C2, K1, K2), A) :-
    gouverneur(C1, I), I > 0, dependant(Ms, C1), !,
    mot_d_indice(Ms, I, H),
    (   ( relation_de(H, conj) ; nie(Ms, C2) ; nie(Ms, C1) ; autre_preposition(Ms, C1, C2) ) -> A = abstention
    ;   A = d(H, C1, C2, K1, K2)
    ).
action(Ms, p(H, C2, K1, K2), A) :-                      % E1 : C2 est conj de H, H a un complément avant C2
    indice(C2, I2), findall(C, ( complement(Ms, H, C), indice(C, I), I < I2 ), Cs), Cs \== [],
    (   marqueur(Ms, C2, W), W \== des, include(a_le_marqueur(Ms, W), Cs, [C1]), \+ nie(Ms, C2), \+ nie(Ms, C1)
    ->  A = d(H, C1, C2, K1, K2)
    ;   A = abstention
    ).

dependant(_, C1) :- relation_de(C1, R), memberchk(R, [nmod, obl, amod, acl]), !.
dependant(Ms, C1) :- marqueur(Ms, C1, W), memberchk(W, [with, avec]).
a_le_marqueur(Ms, W, C) :- marqueur(Ms, C, W).

% la dernière tête porte un complément que la première n'a pas (ou l'arbre rattache à la première un complément qui suit la
% dernière : « symboles et préfigurations du Christ »)
complement_partage(Ms, C1, C2) :-
    (   complement(Ms, C2, _), \+ complement(Ms, C1, _) -> true
    ;   indice(C2, I2), complement(Ms, C1, X), indice(X, Ix), Ix > I2
    ).

% C2 a sa propre préposition, qui n'est pas celle de C1 : « la même relation » n'est pas la sienne
autre_preposition(Ms, C1, C2) :-
    preposition(Ms, C2, W2), \+ preposition(Ms, C1, W2).
preposition(Ms, M, W) :-
    fils(Ms, M, E), relation_de(E, R), forme(E, F),
    ( R == case ; R == det, memberchk(F, [du, des]) ), famille_de(F, W).
famille_de(F, W) :- ( memberchk(F, [de, du, des, 'd\'']) -> W = de ; W = F ).

nie(Ms, M) :-
    (   fils(Ms, M, E), forme(E, F), memberchk(F, [not, no, without, neither, nor, non, sans, ni, pas]) -> true
    ;   gouverneur(M, I), I > 0, mot_d_indice(Ms, I, H), nie(Ms, H)
    ).

% un « ou » ou un « et » écrit, aucun conj entre les segments, et une tête qui a un complément
sans_conj(Ms, Ss) :-
    Ss = [_, _|_], member(M, Ms), forme(M, F), memberchk(F, [or, ou, and, et, '&']), \+ segment_de(Ss, M, _),
    member(H, Ms), complement(Ms, H, _), !.

% --- la recopie ----------------------------------------------------------------------------------------------------------------

variable_de(B, M, v(V)) :-
    indice(M, I), member(E, ['e_1_', 'v_1_']), atom_concat(E, I, V),
    member(C, B), arg(_, C, X), X == v(V), !.

distribuer(Bs0, d(H, C1, C2, K1, K2), Bs-Abs0, Bs1-Abs) :-
    nth1(K1, Bs0, B1), nth1(K2, Bs, B2),
    (   B2 == aucune -> Bs1 = Bs, Abs = Abs0                    % la branche de C2 n'est pas dans l'union
    ;   B1 \== aucune, variable_de(B1, H, Vh), atomes_recopies(B1, B2, Vh, C1, C2, Tete)
    ->  append(Tete, B2, B3), sans_distincts(B3, B4), list_to_set(B4, B5),
        distinctions(B5, Ds), append(B5, Ds, B6),
        nth1(K2, Bs, _, Reste), nth1(K2, Bs1, B6, Reste), Abs = Abs0
    ;   Bs1 = Bs, Abs = oui
    ).

% les atomes de la tête et la relation qui la lie à C1, reportée sur C2 ; échec si cette relation n'est pas lue
atomes_recopies(B1, B2, Vh, C1, C2, Tete) :-
    findall(A, ( member(A, B1), unaire(A, Vh) ), Us0),
    (   categorie(C1, 'ADJ'), relation_de(C1, amod)     % la relation de H à un adjectif est une propriété
    ->  lemme_du_mot(C1, P1), selectchk(propriete(Vh, P1), Us0, Us),
        lemme_du_mot(C2, P2), append(Us, [propriete(Vh, P2)], Tete)
    ;   variable_de(B1, C1, Vx), variable_de(B2, C2, Vy), Vy \== Vh,
        findall(A, ( member(A0, B1), lien(A0, Vh, Vx, Vy, A) ), Liens), Liens \== [],
        append(Us0, Liens, Tete)
    ).
unaire(type(V, _), W) :- V == W.
unaire(propriete(V, _), W) :- V == W.
unaire(nom(V, _), W) :- V == W.
unaire(evenement(V, _), W) :- V == W.
lemme_du_mot(M, P) :- definitions:lemme(M, P0), downcase_atom(P0, P).
lien(relation(A, R, B), H, X, Y, relation(A2, R, B2)) :- paire_de(A, B, H, X, Y, A2, B2).
lien(role(A, R, B), H, X, Y, role(A2, R, B2)) :- paire_de(A, B, H, X, Y, A2, B2).
paire_de(A, B, H, X, Y, A2, B2) :- ( A == H, B == X -> A2 = H, B2 = Y ; A == X, B == H, A2 = Y, B2 = H ).

sans_distincts(B0, B) :- exclude([C]>>( C = distincts(_, _) ), B0, B).
distinctions(Cs, Ds) :-
    findall(distincts(X, Y), ( member(nom(X, [K1]), Cs), member(nom(Y, [K2]), Cs), X @< Y, K1 \== K2 ), Ds).

% --- le lemme douteux (E2) ----------------------------------------------------------------------------------------------------

retirer_douteuses(en, _, Bs, Bs, []).
retirer_douteuses(fr, Ss, Bs0, Bs, Formes) :-
    maplist(retirer_douteuse, Ss, Bs0, Bs, Fs), exclude(==(aucune), Fs, Formes).
retirer_douteuse(S, B0, B, F) :-
    (   B0 \== aucune, pluriel_seul(S, M), forme(M, Fm), lemme_de_la_branche(B0, M, Lm), Lm \== Fm, \+ singulier_regulier(Fm, Lm)
    ->  B = aucune, F = Fm
    ;   B = B0, F = aucune
    ).
pluriel_seul(S, M) :-
    exclude([X]>>( categorie(X, C), memberchk(C, ['DET', 'ADP', 'CCONJ', 'PUNCT', 'SYM']) ), S, [M]),
    M = mot(_, _, _, 'NOUN', Traits, _, _, _, _), memberchk('Number'='Plur', Traits).
% le lemme que la requête emploie pour ce mot ; à défaut (aucun atome), celui de la définition
lemme_de_la_branche(B, M, L) :-
    (   variable_de(B, M, V), member(C, B), ( C = type(V0, L0) ; C = evenement(V0, L0) ), V0 == V -> L = L0
    ;   lemme_du_mot(M, L)
    ).
singulier_regulier(F, L) :- member(S, [s, x]), atom_concat(L, S, F), !.

% --- la requête et le statut ---------------------------------------------------------------------------------------------------

% reformuler/9 : appliqué après la décision de statut. La nécessaire reste ; sans branche, ni l'une ni l'autre requête.
reformuler(aucune, St, Rs, S, N, St, Rs, S, N) :- !.
reformuler(reformulation(Bs, Nouvelles), St0, Rs0, requete(Id, F0), N0, St, Rs, S, N) :-
    exclude(deja_dite(Rs0), Nouvelles, Rn), append(Rs0, Rn, Rs),
    (   Bs == [] -> St = non_prise_en_charge, S = aucune, N = aucune
    ;   ( St0 == compilee, Rn \== [] -> St = partielle ; St = St0 ),
        maplist(et_ou_un, Bs, Fs), remplacer_union(F0, Fs, F), S = requete(Id, F), N = N0,
        ( requetes:bien_formee(S, []) -> true ; throw(error(domain_error(requete_bien_formee, S), context(distribution_classe:reformuler/9, _))) )
    ).
deja_dite(Rs, coordination_non_resolue(_)) :- memberchk(coordination_non_resolue(_), Rs).
et_ou_un([A], A) :- !.
et_ou_un(As, et(As)).
% l'union de la requête (seule, ou en tête d'une conjonction avec les aspects d'un gabarit) est remplacée
remplacer_union(ou(_), Fs, F) :- !, union_de(Fs, F).
remplacer_union(et([ou(_)|Gs]), Fs, et([F|Gs])) :- !, union_de(Fs, F).
remplacer_union(F0, _, _) :- throw(error(domain_error(union_a_reformuler, F0), context(distribution_classe:reformuler/9, _))).
union_de(Fs0, F) :- sort(Fs0, Fs), ( Fs = [F] -> true ; F = ou(Fs) ).
