/*  Le bilan des mots d'un libellé : chaque mot de la lecture est DISPENSÉ de représentation, REPRÉSENTÉ par la suffisante, ou dans le
    RESTE (FCR ; SPEC_COMPLEMENT_NON_REPRESENTE.md v0.1 du 30/12 ; docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 13).

    Le principe : un mot n'est dispensé de représentation que par SA FONCTION DANS L'ARBRE (étiquette, traits, relation de dépendance de
    l'analyseur), jamais par sa forme. Ce module ne consulte donc aucune liste de mots fermés (sujets:ferme/2 et
    definitions:mot_ferme/1 n'y servent pas). Deux exceptions, déclarées par la spécification : le métalangage de l'adaptateur, dispensé
    en tête de libellé seulement (D4), et l'adverbe de fréquence que la ressource déclare (necessaire_separee:frequence/2, D1).

        bilan_des_mots(+Langue, +Type, +Phrases, +Atomes, -Bilan)
          Phrases  la lecture que le compilateur lit (requetes_iconclass:lecture_corrigee/3)
          Atomes   les atomes de la suffisante FINALE
          Bilan    une entrée mot(P, I, Forme, Categorie) par mot de la lecture, dans l'ordre : le bilan est total (I3)
        reste_non_represente(+Langue, +Type, +Phrases, +Atomes, -Mots)
          les formes (en minuscules, dans l'ordre du libellé) des mots du reste.

    Categorie :
      dispense(Classe)
          positionnelles (l'adaptateur Iconclass) :
            contexte_avant_deux_points    type classe : avant le dernier « : » (definitions:defini/2 ne lit pas ces mots ; C5 en juge)
            exemple                       un segment « e.g. » (requetes_iconclass:ids_d_exemples/2 : les segments que le compilateur écarte)
            titre_cite                    le titre cité en tête (R1 : requetes_iconclass:ids_du_titre_cite/2)
            metalangage_en_tete           D4 : le métalangage en tête de ce qui est lu (après des déterminants ou de la ponctuation seuls)
          par la fonction (classes fermées de UD) :
            ponctuation                   PUNCT, relation punct, ou un jeton sans lettre ni chiffre
            article                       DET avec PronType=Art, ou avec Definite et sans PronType
            coordination                  cc
            auxiliaire, copule            aux, cop
            subordonnant_completive       mark sous ccomp, csubj ou xcomp
            expletif, reflechi            expl ; PRON avec Reflex=Yes (DIAGNOSTIC, § 2)
            relatif                       PRON ou DET avec PronType=Rel
          choix de la spécification :
            frequence                     D1 : advmod de fréquence déclaré par la ressource
            d3(possessif | pronom_hors_complement | determinant | subordonnant | mot_etranger)
                                          D3 : le palier 2 est mesuré, pas traité
      represente(Comment)
            variable   le mot porte la variable d'une entité ou d'un événement de la suffisante (e_P_I, v_P_I)
            atome      un atome porte le mot (requetes_iconclass:couvert_etendu/5, la couverture de C2)
            relation   une adposition : la relation qu'elle introduit est dans la suffisante (une relation de même préposition vers la
                       variable de son complément, un rôle de ce complément, ou une identité)
            compose    une adposition : un même terme porte l'adposition et son complément (« mal de tête », un nom en plusieurs mots)
      reste(Classe)
            negation, particule, complement_pronominal, adposition, mot(Etiquette)

    Une unité (dépendants fixed, flat, goeswith d'une tête) est d'un seul tenant : elle prend la catégorie de sa tête, et elle est
    représentée si l'un de ses membres l'est. Les dispenses positionnelles se lisent mot par mot.

    Ce module ne change rien : fidelite:corriger_complements/2 en fait une raison. Il appelle requetes_iconclass (qualifié, sans
    import : requetes_iconclass importe fidelite, qui importe ce module).

    LIMITES (v0.1) : la partie 1 du libellé seulement (les parties de gabarit et de « ~ » ne sont pas dans la lecture reçue) ; les
    types gabarit (D2), individu et recit (la biographie est facultative par la grammaire d'Iconclass, FONDEMENTS § 3) sont hors champ
    (type_hors_champ/1) ; un atome couvre un mot par ses termes, sans compter les occurrences (deux fois le même mot : une seule
    représentation suffit aux deux).  */
:- module(bilan_mots, [ bilan_des_mots/5, reste_non_represente/5, type_hors_champ/2 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(definitions, []).
:- use_module(necessaire_separee, []).
:- use_module(raisonnement, []).

% type_hors_champ(?Type, ?Motif) : les lignes dont le bilan n'est pas demandé
type_hors_champ(gabarit, d2).                       % la branche gabarit ne lit pas le libellé (D2, hors du périmètre de la v0.1)
type_hors_champ(individu, biographie).              % la biographie d'un individu est facultative (FONDEMENTS § 3)
type_hors_champ(recit, biographie).

reste_non_represente(L, Type, Ph, Atomes, Mots) :-
    bilan_des_mots(L, Type, Ph, Atomes, Bilan),
    findall(W, ( member(mot(_, _, F, reste(_)), Bilan), downcase_atom(F, W) ), Mots).

bilan_des_mots(L, Type, Ph, Atomes, Bilan) :-
    must_be(oneof([en, fr]), L), must_be(atom, Type), must_be(list, Ph), must_be(list, Atomes),
    b_setval(definitions_langue, L),                                % la langue du lemme (definitions:lemme/3)
    findall(Entrees, ( nth1(P, Ph, phrase(Ms)), bilan_de_la_phrase(ctx(L, Type, Ph, Atomes), P, Ms, Entrees) ), Parts),
    append(Parts, Bilan).

bilan_de_la_phrase(Ctx, P, Ms, Entrees) :-
    Ctx = ctx(_, Type, Ph, _),
    dispenses_positionnelles(Type, Ph, P, Ms, Positions),
    maplist(avec_tete_d_unite(Ms), Ms, Paires),
    findall(T, member(_-T, Paires), Ts0), sort(Ts0, Tetes),
    maplist(categorie_d_unite(Ctx, P, Ms, Paires), Tetes, Cats),
    maplist(entree(P, Positions, Cats), Paires, Entrees).

entree(P, Positions, Cats, M-T, mot(P, I, F, Cat)) :-
    M = mot(I, F, _, _, _, _, _, _, _),
    (   memberchk(I-Classe, Positions) -> Cat = dispense(Classe) ; memberchk(T-Cat, Cats) ).

% --- les unités (fixed, flat, goeswith) -------------------------------------------------------------------------------

avec_tete_d_unite(Ms, M, M-T) :- tete_d_unite(Ms, M, T).
tete_d_unite(Ms, M, T) :-
    M = mot(I, _, _, _, _, H, D, _, _),
    (   base(D, B), memberchk(B, [fixed, flat, goeswith]), tete_de(Ms, H, Mh)
    ->  tete_d_unite(Ms, Mh, T)
    ;   T = I
    ).

base(D, B) :- ( sub_atom(D, A, _, _, ':') -> sub_atom(D, 0, A, _, B) ; B = D ).
tete_de(Ms, H, M) :- H > 0, M = mot(H, _, _, _, _, _, _, _, _), memberchk(M, Ms).

categorie_d_unite(Ctx, P, Ms, Paires, T, T-Cat) :-
    M = mot(T, _, _, _, _, _, _, _, _), memberchk(M, Ms),
    (   fonction_dispensee(Ms, M, Classe) -> Cat = dispense(Classe)
    ;   member(Membre-T, Paires), represente(Ctx, P, Ms, Membre, Comment) -> Cat = represente(Comment)
    ;   choix_de_specification(Ctx, Ms, M, Classe) -> Cat = dispense(Classe)
    ;   classe_du_reste(Ms, M, Classe), Cat = reste(Classe)
    ).

% --- les dispenses positionnelles de l'adaptateur ---------------------------------------------------------------------

dispenses_positionnelles(Type, Ph, P, Ms, Positions) :-
    contexte(Type, P, Ms, Ctx),
    requetes_iconclass:ids_d_exemples(Ms, Exs),
    ( P == 1, Ph = [phrase(Mt)|_] -> requetes_iconclass:ids_du_titre_cite(Mt, Tit) ; Tit = [] ),
    ( P == 1 -> append(Ctx, Tit, Avant), metalangage_en_tete(Ms, Avant, Meta) ; Meta = [] ),
    findall(I-C, ( member(mot(I, _, _, _, _, _, _, _, _), Ms),
                   (   memberchk(I, Ctx) -> C = contexte_avant_deux_points
                   ;   memberchk(I, Exs) -> C = exemple
                   ;   memberchk(I, Tit) -> C = titre_cite
                   ;   memberchk(I, Meta) -> C = metalangage_en_tete
                   ) ),
            Positions).

% le contexte que la branche classe ne lit pas : tout ce qui précède le dernier « : » de la première phrase (definitions:defini/2)
contexte(classe, 1, Ms, Ids) :- !,
    definitions:defini(Ms, Lus),
    findall(I, ( member(M, Ms), \+ memberchk(M, Lus), arg(1, M, I) ), Ids).
contexte(_, _, _, []).

% D4 : le métalangage, seulement tant que rien d'autre qu'un déterminant ou de la ponctuation ne le précède dans ce qui est lu
metalangage_en_tete([], _, []).
metalangage_en_tete([M|Ms], Avant, Ids) :-
    M = mot(I, F, _, C, _, _, _, _, _),
    (   memberchk(I, Avant) -> metalangage_en_tete(Ms, Avant, Ids)
    ;   requetes_iconclass:metalangage_mot(F) -> Ids = [I|Ids1], metalangage_en_tete(Ms, Avant, Ids1)
    ;   memberchk(C, ['DET', 'PUNCT']) -> metalangage_en_tete(Ms, Avant, Ids)
    ;   Ids = []
    ).

% --- les dispenses par la fonction dans l'arbre -----------------------------------------------------------------------

fonction_dispensee(_, mot(_, F, _, C, _, _, D, _, _), ponctuation) :-
    ( C == 'PUNCT' ; base(D, punct) ; \+ lettre_ou_chiffre(F) ), !.
fonction_dispensee(Ms, mot(_, _, _, C, Tr, H, D, _, _), Classe) :-
    \+ memberchk('Polarity'='Neg', Tr),                             % une négation n'est d'aucune classe dispensée
    base(D, B),
    (   C == 'DET', article(Tr) -> Classe = article
    ;   B == cc -> Classe = coordination
    ;   B == aux -> Classe = auxiliaire
    ;   B == cop -> Classe = copule
    ;   B == mark, completive(Ms, H) -> Classe = subordonnant_completive
    ;   B == expl -> Classe = expletif
    ;   C == 'PRON', memberchk('Reflex'='Yes', Tr) -> Classe = reflechi
    ;   memberchk(C, ['PRON', 'DET']), memberchk('PronType'='Rel', Tr) -> Classe = relatif
    ), !.

lettre_ou_chiffre(F) :- atom_codes(F, Cs), member(X, Cs), code_type(X, alnum), !.

article(Tr) :-
    \+ memberchk('ExtPos'='PRON', Tr),
    (   memberchk('PronType'='Art', Tr) -> true
    ;   memberchk('Definite'=_, Tr), \+ memberchk('PronType'=_, Tr)
    ).

completive(Ms, H) :- tete_de(Ms, H, mot(_, _, _, _, _, _, D, _, _)), base(D, B), memberchk(B, [ccomp, csubj, xcomp]).

% --- la représentation ------------------------------------------------------------------------------------------------

represente(ctx(L, _, Ph, Atomes), P, Ms, M, Comment) :-
    (   adposition(M)
    ->  adposition_representee(L, P, Ms, M, Atomes, Comment)        % une adposition n'est couverte QUE par la relation qu'elle introduit
    ;   M = mot(I, _, _, _, _, _, _, _, _), variable_du_mot(Atomes, P, I) -> Comment = variable
    ;   definitions:lemme(L, M, W), requetes_iconclass:couvert_etendu(L, Ph, Atomes, M, W) -> Comment = atome
    ).

adposition(mot(_, _, _, C, _, _, D, _, _)) :-
    ( C == 'ADP' ; base(D, case) ), D \== 'compound:prt', \+ base(D, mark), !.

variable_du_mot(Atomes, P, I) :-
    member(A, Atomes), arg(_, A, T), T = v(V), fidelite:position_de_variable(V, P, I), !.

adposition_representee(L, P, Ms, M, Atomes, Comment) :-
    M = mot(_, _, _, _, _, H, _, _, _), tete_de(Ms, H, Co),
    formes(L, M, Wm),
    (   relation_introduite(Atomes, P, H, Wm) -> Comment = relation
    ;   formes(L, Co, Wc), compose_commun(Atomes, Wm, Wc) -> Comment = compose
    ).

relation_introduite(Atomes, P, H, Formes) :-
    member(A, Atomes),
    (   A = relation(_, R, v(V)), atom(R), downcase_atom(R, Rm), memberchk(Rm, Formes)
    ;   A = role(_, _, v(V))
    ;   A = meme(v(V), _)
    ;   A = meme(_, v(V))
    ),
    fidelite:position_de_variable(V, P, H), !.

% un même terme (type, nom, propriété…) porte un mot de l'adposition et un mot de son complément
compose_commun(Atomes, Fa, Fc) :-
    member(A, Atomes), terme_de(A, T), mots_du_terme(T, Ws),
    member(Wa, Fa), mots_du_terme(Wa, [Na]), memberchk(Na, Ws),           % « d' » : le mot « d » d'un nom « Pierre d'Alcantara »
    member(Wc, Fc), mots_du_terme(Wc, Pc), Pc \== [Na], subset(Pc, Ws), Pc \== [], !.
terme_de(nom(_, Ks), K) :- !, member(K, Ks).
terme_de(A, T) :- A \= relation(_, _, _), arg(_, A, T), atom(T).

mots_du_terme(T, Ws) :-
    requetes_iconclass:mots_du_terme(T, Ws0), maplist(normalise, Ws0, Ws).

normalise(W, N) :- ( raisonnement:normaliser_nom(W, N) -> true ; N = W ).

formes(L, M, Formes) :-
    M = mot(_, F, _, _, _, _, _, _, _), downcase_atom(F, Fm), definitions:lemme(L, M, W), sort([Fm, W], Formes).

% --- les choix D1 et D3 -----------------------------------------------------------------------------------------------

choix_de_specification(ctx(L, _, _, _), _, mot(_, F, _, _, _, _, D, _, _), frequence) :-    % D1
    base(D, advmod), necessaire_separee:frequence(L, Fs), downcase_atom(F, W), memberchk(W, Fs), !.
choix_de_specification(_, Ms, M, d3(Classe)) :-                                              % D3 : le palier 2
    M = mot(_, _, _, C, Tr, _, D, _, _),
    \+ memberchk('Polarity'='Neg', Tr), D \== 'compound:prt',
    palier_2(C, Tr, D, Ms, M, Classe), !.

palier_2(C, Tr, D, _, _, possessif) :-
    memberchk(C, ['PRON', 'DET']), ( memberchk('Poss'='Yes', Tr) ; D == 'nmod:poss' ; D == 'det:poss' ), !.
palier_2('PRON', _, _, Ms, M, pronom_hors_complement) :- !, \+ complement_pronominal(Ms, M).
palier_2('DET', Tr, D, Ms, M, determinant) :- !,
    \+ ( memberchk('ExtPos'='PRON', Tr), ( position_de_complement(D) -> true ; sous_complement_pronominal(Ms, M) ) ).
palier_2('SCONJ', _, D, _, _, subordonnant) :- \+ base(D, case), !.
palier_2(C, _, D, _, _, subordonnant) :- memberchk(C, ['ADP', 'PART']), base(D, mark), !.
palier_2('X', _, _, _, _, mot_etranger).

% --- la classe d'un mot du reste --------------------------------------------------------------------------------------

classe_du_reste(Ms, M, Classe) :-
    M = mot(_, _, _, C, Tr, H, D, _, _),
    (   memberchk('Polarity'='Neg', Tr) -> Classe = negation
    ;   D == 'compound:prt' -> Classe = particule
    ;   ( C == 'PRON' ; C == 'DET' ) -> Classe = complement_pronominal
    ;   sous_complement_pronominal(Ms, M) -> Classe = complement_pronominal
    ;   adposition(M)
    ->  ( tete_de(Ms, H, Co), tete_pronominale(Co) -> Classe = complement_pronominal ; Classe = adposition )
    ;   Classe = mot(C)
    ).

% une tête pronominale : un pronom (ni relatif ni réfléchi) ou un déterminant employé comme pronom (ExtPos=PRON)
tete_pronominale(mot(_, _, _, C, Tr, _, _, _, _)) :-
    (   C == 'PRON', \+ memberchk('PronType'='Rel', Tr), \+ memberchk('Reflex'='Yes', Tr)
    ;   C == 'DET', memberchk('ExtPos'='PRON', Tr)
    ), !.
complement_pronominal(Ms, M) :-
    M = mot(_, _, _, _, _, _, D, _, _),
    ( tete_pronominale(M), position_de_complement(D) -> true ; sous_complement_pronominal(Ms, M) ).
sous_complement_pronominal(Ms, mot(_, _, _, _, _, H, _, _, _)) :-
    tete_de(Ms, H, Mh),
    (   Mh = mot(_, _, _, _, _, _, D, _, _), tete_pronominale(Mh), position_de_complement(D) -> true
    ;   sous_complement_pronominal(Ms, Mh)
    ).

% les relations d'un complément (un argument ou un modifieur nominal), sous-types compris
position_de_complement(D) :- D \== 'nmod:poss', base(D, B), memberchk(B, [nmod, obl, obj, iobj, conj, appos]).
