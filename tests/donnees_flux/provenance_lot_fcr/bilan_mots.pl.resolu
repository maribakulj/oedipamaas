/*  Le bilan des mots d'un libellé : chaque mot de la lecture est DISPENSÉ de représentation, REPRÉSENTÉ par la suffisante, ou dans le
    RESTE (FCR ; SPEC_COMPLEMENT_NON_REPRESENTE.md v0.3 du 30/12 ; docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 13).

    Le principe : un mot n'est dispensé de représentation que par SA FONCTION DANS L'ARBRE (étiquette, traits, relation de dépendance de
    l'analyseur), jamais par sa forme ni par sa classe de cause (I2, I3). La liste des dispenses par la fonction est FERMÉE. Ce module ne
    consulte aucune liste de mots fermés (sujets:ferme/2 et definitions:mot_ferme/1 n'y servent pas). Deux exceptions, déclarées par la
    spécification : le métalangage de l'adaptateur, dispensé en tête de libellé seulement (D4), et l'adverbe de fréquence que la
    ressource déclare (necessaire_separee:frequence/2, D1).

        bilan_des_mots(+Langue, +Type, +Phrases, +Atomes, -Bilan)
          Phrases  la lecture que le compilateur lit (requetes_iconclass:lecture_corrigee/3)
          Atomes   les atomes de la suffisante FINALE
          Bilan    une entrée mot(P, I, Forme, Categorie) par mot de la lecture, dans l'ordre : le bilan est total (I3)
        reste_non_represente(+Langue, +Type, +Phrases, +Atomes, -Mots)
          les formes du texte (telles que l'analyseur les donne) des mots du reste, dans l'ordre du libellé, répétitions comprises.
          Le bilan ne dépend pas des autres raisons de la ligne : un mot du reste qu'une autre raison nomme aussi (non_couvert,
          metalangage) est dans Mots comme les autres ; un mot dispensé ou représenté n'y est pas, même nommé ailleurs.

    Categorie :
      dispense(Classe)
          positionnelles (l'adaptateur Iconclass) :
            contexte_avant_deux_points    type classe : avant le dernier « : » (definitions:defini/2 ne lit pas ces mots ; C5 en juge)
            exemple                       un segment « e.g. » (requetes_iconclass:ids_d_exemples/2 : les segments que le compilateur écarte)
            metalangage_en_tete           D4 : le métalangage en tête de ce qui est lu (après des déterminants ou de la ponctuation seuls)
          (un titre cité n'est dispensé par rien : il est nommé s'il n'est pas représenté)
          par la fonction (classes fermées de UD ; liste fermée) :
            ponctuation                   PUNCT ou relation punct
            article                       DET avec PronType=Art ; jamais un possessif
            coordination                  cc
            auxiliaire, copule            aux, cop
            subordonnant_completive       mark sous ccomp, csubj ou xcomp
            expletif                      expl (les réfléchis que l'analyseur rattache ainsi)
            relatif                       PRON ou DET avec PronType=Rel
          choix de la spécification :
            frequence                     D1 : advmod de fréquence déclaré par la ressource
      represente(Comment)
            variable   le mot porte la variable d'une entité ou d'un événement de la suffisante (e_P_I, v_P_I)
            atome      un atome porte le mot (requetes_iconclass:couvert_etendu/5, la couverture de C2)
            relation   une adposition en case, ou une locution prépositive (tête en case ou mark) : la relation qu'elle introduit est
                       dans la suffisante (une relation de même préposition vers la variable de son complément, un rôle de ce
                       complément, ou une identité). Aucune autre adposition n'est couverte par un rôle de son gouverneur, et un mot en mark
                       ne l'est pas non plus par le nom d'une relation (elle appartient à une autre occurrence)
            compose    une adposition : un même terme porte l'adposition et son complément (« mal de tête », un nom en plusieurs mots)
      reste(Classe)
            negation, particule, complement_pronominal, adposition, mot(Etiquette)

    Une unité (dépendants fixed, flat, goeswith d'une tête) est d'un seul tenant : elle prend la catégorie de sa tête (représentée si sa
    TÊTE l'est), et tous ses mots sont nommés si elle est dans le reste. Une locution prépositive (unité fixed ou flat dont la tête est en
    case ou mark) n'est représentée que par la relation qu'elle introduit. Les dispenses positionnelles se lisent mot par mot.

    Ce module ne change rien : fidelite:corriger_complements/2 en fait une raison. Il appelle requetes_iconclass (qualifié, sans
    import : requetes_iconclass importe fidelite, qui importe ce module).

    LIMITES : la partie 1 du libellé seulement (les parties de gabarit et de « ~ » ne sont pas dans la lecture reçue) ; les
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
type_hors_champ(gabarit, d2).                       % la branche gabarit ne lit pas le libellé (D2, hors du périmètre)
type_hors_champ(individu, biographie).              % la biographie d'un individu est facultative (FONDEMENTS § 3)
type_hors_champ(recit, biographie).

reste_non_represente(L, Type, Ph, Atomes, Mots) :-
    bilan_des_mots(L, Type, Ph, Atomes, Bilan),
    findall(F, member(mot(_, _, F, reste(_)), Bilan), Mots).

bilan_des_mots(L, Type, Ph, Atomes, Bilan) :-
    must_be(oneof([en, fr]), L), must_be(atom, Type), must_be(list, Ph), must_be(list, Atomes),
    b_setval(definitions_langue, L),                                % la langue du lemme (definitions:lemme/3)
    findall(Entrees, ( nth1(P, Ph, phrase(Ms)), bilan_de_la_phrase(ctx(L, Type, Ph, Atomes), P, Ms, Entrees) ), Parts),
    append(Parts, Bilan).

bilan_de_la_phrase(Ctx, P, Ms, Entrees) :-
    Ctx = ctx(_, Type, _, _),
    dispenses_positionnelles(Type, P, Ms, Positions),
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
    ;   unite_representee(Ctx, P, Ms, Paires, M, Comment) -> Cat = represente(Comment)
    ;   adverbe_de_frequence(Ctx, M) -> Cat = dispense(frequence)
    ;   classe_du_reste(Ms, M, Classe), Cat = reste(Classe)
    ).

% une unité est représentée si sa TÊTE l'est ; une locution prépositive ne l'est que par la relation qu'elle introduit
unite_representee(Ctx, P, Ms, Paires, M, Comment) :-
    (   locution_prepositive(Ms, Paires, M)
    ->  Ctx = ctx(L, _, _, Atomes), adposition_representee(L, P, Ms, M, Atomes, Comment)
    ;   represente(Ctx, P, Ms, M, Comment)
    ).

% une tête en case ou mark qui a un membre fixed ou flat (« en tant que », « alors que », « according to »)
locution_prepositive(Ms, Paires, mot(T, _, _, _, _, _, D, _, _)) :-
    base(D, B), memberchk(B, [case, mark]),
    member(mot(I, _, _, _, _, _, Di, _, _)-T, Paires), I \== T, base(Di, Bi), memberchk(Bi, [fixed, flat]),
    memberchk(mot(I, _, _, _, _, _, _, _, _), Ms), !.

% --- les dispenses positionnelles de l'adaptateur ---------------------------------------------------------------------

dispenses_positionnelles(Type, P, Ms, Positions) :-
    contexte(Type, P, Ms, Ctx),
    requetes_iconclass:ids_d_exemples(Ms, Exs),
    ( P == 1 -> metalangage_en_tete(Ms, Ctx, Meta) ; Meta = [] ),
    findall(I-C, ( member(mot(I, _, _, _, _, _, _, _, _), Ms),
                   (   memberchk(I, Ctx) -> C = contexte_avant_deux_points
                   ;   memberchk(I, Exs) -> C = exemple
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

fonction_dispensee(_, mot(_, _, _, C, _, _, D, _, _), ponctuation) :-
    ( C == 'PUNCT' ; base(D, punct) ), !.
fonction_dispensee(Ms, mot(_, _, _, C, Tr, H, D, _, _), Classe) :-
    \+ memberchk('Polarity'='Neg', Tr),                             % une négation n'est d'aucune classe dispensée
    base(D, B),
    (   C == 'DET', article(Tr) -> Classe = article
    ;   B == cc -> Classe = coordination
    ;   B == aux -> Classe = auxiliaire
    ;   B == cop -> Classe = copule
    ;   B == mark, completive(Ms, H) -> Classe = subordonnant_completive
    ;   B == expl -> Classe = expletif
    ;   memberchk(C, ['PRON', 'DET']), memberchk('PronType'='Rel', Tr) -> Classe = relatif
    ), !.

article(Tr) :-                                                      % le déterminant possessif n'est pas un article
    memberchk('PronType'='Art', Tr), \+ memberchk('Poss'='Yes', Tr).

completive(Ms, H) :- tete_de(Ms, H, mot(_, _, _, _, _, _, D, _, _)), base(D, B), memberchk(B, [ccomp, csubj, xcomp]).

% --- la représentation ------------------------------------------------------------------------------------------------

represente(ctx(L, _, Ph, Atomes), P, Ms, M, Comment) :-
    (   adposition(M)
    ->  adposition_representee(L, P, Ms, M, Atomes, Comment)        % une adposition n'est couverte QUE par une relation ou un composé
    ;   M = mot(I, _, _, _, _, _, _, _, _), variable_du_mot(Atomes, P, I) -> Comment = variable
    ;   definitions:lemme(L, M, W), atomes_porteurs(M, Atomes, As), requetes_iconclass:couvert_etendu(L, Ph, As, M, W) -> Comment = atome
    ).

% un mot en mark (hors complétive, déjà dispensé) n'est pas couvert par le nom d'une relation : la couverture par la relation est réservée à case (la relation
% de même préposition appartient à une autre occurrence)
atomes_porteurs(mot(_, _, _, _, _, _, D, _, _), Atomes, As) :-
    (   base(D, mark) -> exclude(relation_atome, Atomes, As) ; As = Atomes ).
relation_atome(relation(_, _, _)).

adposition(mot(_, _, _, C, _, _, D, _, _)) :-
    ( C == 'ADP' ; base(D, case) ), D \== 'compound:prt', \+ base(D, mark), !.

variable_du_mot(Atomes, P, I) :-
    member(A, Atomes), arg(_, A, T), T = v(V), fidelite:position_de_variable(V, P, I), !.

% la couverture par la relation est réservée à case, et à mark pour la locution prépositive (adposition/1 écarte tout autre mark) : un « de » det ou un
% « à » advmod n'est pas couvert par le rôle de son gouverneur
adposition_representee(L, P, Ms, M, Atomes, Comment) :-
    M = mot(_, _, _, _, _, H, D, _, _), tete_de(Ms, H, Co),
    formes(L, M, Wm),
    (   base(D, B), memberchk(B, [case, mark]), relation_introduite(Atomes, P, H, Wm) -> Comment = relation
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

% --- le choix D1 ------------------------------------------------------------------------------------------------------

adverbe_de_frequence(ctx(L, _, _, _), mot(_, F, _, _, _, _, D, _, _)) :-
    base(D, advmod), necessaire_separee:frequence(L, Fs), downcase_atom(F, W), memberchk(W, Fs), !.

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
sous_complement_pronominal(Ms, mot(_, _, _, _, _, H, _, _, _)) :-
    tete_de(Ms, H, Mh),
    (   Mh = mot(_, _, _, _, _, _, D, _, _), tete_pronominale(Mh), position_de_complement(D) -> true
    ;   sous_complement_pronominal(Ms, Mh)
    ).

% les relations d'un complément (un argument ou un modifieur nominal), sous-types compris
position_de_complement(D) :- D \== 'nmod:poss', base(D, B), memberchk(B, [nmod, obl, obj, iobj, conj, appos]).
