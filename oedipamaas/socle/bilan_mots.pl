/*  Le bilan des mots d'un libellé : chaque mot de la lecture est DISPENSÉ de représentation, REPRÉSENTÉ par la suffisante, ou dans le
    RESTE (FCR ; SPEC_COMPLEMENT_NON_REPRESENTE.md v0.9 du 01/01 ; docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 13).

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
            exemple                       un segment que le compilateur écarte (definitions:segment_exemple/1) et dont la marque est suivie
                                          de sa ponctuation (« e.g. », « ex. », « p. ex. », « example : ») ; « ex » sans point (« ex-voto »)
                                          n'introduit rien
            metalangage_en_tete           D4 : le métalangage en tête de ce qui est lu (après des déterminants ou de la ponctuation seuls)
          (un titre cité n'est dispensé par rien : il est nommé s'il n'est pas représenté)
          par la fonction (classes fermées de UD ; liste fermée) :
            ponctuation                   PUNCT ou relation punct
            article                       DET avec PronType=Art, dans sa fonction det seulement ; jamais un possessif. « au » en case suit
                                          la règle de case
            coordination                  cc
            auxiliaire, copule            aux, cop
            subordonnant_completive       mark sous ccomp, csubj ou xcomp, ou sous un conjoint d'un tel prédicat (v0.6)
            expletif                      expl (les réfléchis que l'analyseur rattache ainsi)
            relatif                       PRON ou DET avec PronType=Rel
          choix de la spécification :
            frequence                     D1 : advmod de fréquence déclaré par la ressource
      represente(Comment)
            variable   le mot porte la variable d'une entité ou d'un événement de la suffisante (e_P_I, v_P_I)
            atome      un atome DE SON OCCURRENCE porte le mot (requetes_iconclass:couvert_etendu/5, la couverture de C2) ; le nom d'une
                       relation ou d'un rôle (« de », « agent ») ne porte jamais aucun mot
            relation   une adposition en case : la relation qu'elle introduit est dans la suffisante, c'est-à-dire un atome qui relie son
                       complément à SON gouverneur (v0.8, M2) : un rôle du référent du gouverneur vers la variable du complément, une relation de même
                       préposition depuis ce référent, ou une identité entre les deux. Le référent du gouverneur est la variable du mot gouverneur ;
                       quand ce mot n'en a pas en propre (v0.8.1), c'est la variable de l'atome qui représente cette occurrence (un nom, ou un type
                       composé), si cet atome est unique ; sinon la lecture reste stricte. Le gouverneur d'un conjoint est celui du premier conjoint ;
                       un complément racine n'en a pas. Ni un rôle d'un autre événement, ni une relation depuis un autre mot, ne couvrent. Aucune
                       autre adposition n'est couverte par un rôle de son gouverneur
            lien       un mark non dispensé : un atome relie le mot qui le gouverne (le prédicat subordonné) à son gouverneur dans
                       l'arbre (relation ou rôle entre leurs deux variables, ou propriete du gouverneur qui porte ce mot). Jamais
                       par une identité meme, un rôle sans ce lien, ou un nom. Sous advcl ou acl, et pour une locution en mark,
                       c'est la SEULE voie ; un mark rattaché à un autre mot (nmod, obj…) l'est aussi par son propre atome (v0.6)
            compose    une adposition en case : un même terme porte l'adposition et son complément (« mal de tête », un nom en
                       plusieurs mots)
      reste(Classe)
            negation, particule, complement_pronominal, adposition, mot(Etiquette)

    LE DEGRÉ (v0.9, DEG) : une occurrence ADJ ou ADV avec Degree=Cmp ou Degree=Sup dont la forme (en minuscules) diffère du lemme
    (« later » de late, « lower » de low) dit une comparaison que le positif n'implique pas. Elle n'est REPRÉSENTÉE que si, de plus, un
    atome DE SON OCCURRENCE porte sa FORME : un nom, ou un terme dont les mots contiennent, à la suite, ceux de la forme (un composé
    « lower berth » ou la forme elle-même). La variable, le lemme, une relation ou un lien ne suffisent pas : elle est alors nommée (un
    membre d'une unité représentée par sa tête compris). La règle ne fait que retirer ; les dispenses ne changent pas, et une forme égale
    au lemme (« further », « most ») n'est pas concernée. Aucune liste de mots.

    L'OCCURRENCE (v0.4, v0.6) : un atome vient de l'occurrence d'un mot d'une phrase quand une de ses variables (e_P_I, v_P_I) est dans
    cette phrase et que ce mot est l'occurrence de l'un de ses termes (type, nom, propriété, événement) :
    * TERME COMPOSÉ (plusieurs morceaux : « two-wheeled », « coup de pied », un nom en plusieurs mots ; ou deux mots voisins écrits
      soudés, « trade mark » et trademark) que la phrase épelle : une suite de mots, dans l'ordre du texte, dont les formes, les lemmes
      ou les singuliers donnent les morceaux (la ponctuation et les déterminants intercalés sont passés). Le terme ne couvre QUE les mots
      de cette suite ; il ne couvre jamais un mot libre de même forme ailleurs. S'il y a plusieurs suites, c'est la première au rang
      ci-dessous.
    * TERME SIMPLE, ou composé que la phrase n'épelle pas : parmi les occurrences du même mot (même forme ou même lemme, les apostrophes
      et les guillemets ôtés, un mot à trait d'union restant entier ; non dispensées par leur position), ce mot est le premier au rang
      que voici, comme le compilateur bâtit ses atomes (interpretation.pl) : la distance dans l'arbre à la variable ; à distance égale,
      un descendant du mot de la variable avant un autre ; puis l'ordre du texte. Pour propriete(x, p), le mot de x vient APRÈS les
      autres (la propriété est dite par un dépendant de x, ou par le prédicat dont x est le sujet ; le mot de x dit le type).
    Un atome sans position dans la partie 1 (le nom hérité d'un ancêtre, nom(v(personne), …), un aspect a1_…, v(p)) ne vient d'aucune
    occurrence ; genre(W), sans variable, vaut pour la première occurrence du mot et pour elle seule.

    Une unité (dépendants fixed, flat, goeswith d'une tête) est d'un seul tenant : elle prend la catégorie de sa tête (représentée si sa
    TÊTE l'est), et tous ses mots sont nommés si elle est dans le reste. Exception (v0.8, M1 ; v0.8.1) : quand la tête est dispensée (par
    sa fonction, ou comme adverbe de fréquence, D1), la dispense ne passe qu'aux membres d'une classe que le principe dispense déjà :
    article (PronType=Art), relatif (PronType=Rel), PUNCT, ADP, CCONJ, SCONJ, AUX, PART, et le SYM « / » entre deux coordonnants (CCONJ) ;
    jamais à un membre qui nie (Polarity=Neg). Tout autre membre (plein, PRON ou DET d'une autre sorte, X, INTJ, autre SYM) est jugé seul
    (dispensé par sa propre fonction, représenté par sa propre occurrence, ou nommé). Une locution (unité fixed ou flat dont la tête est en case ou
    mark) n'est représentée que par la relation qu'elle introduit (case) ou par le lien (mark). Les dispenses positionnelles se lisent
    mot par mot.

    Ce module ne change rien : fidelite:corriger_complements/2 en fait une raison. Il appelle requetes_iconclass (qualifié, sans
    import : requetes_iconclass importe fidelite, qui importe ce module).

    LIMITES : la partie 1 du libellé seulement (les parties de gabarit et de « ~ » ne sont pas dans la lecture reçue) ; les
    types gabarit (D2), individu et recit (la biographie est facultative par la grammaire d'Iconclass, FONDEMENTS § 3) sont hors champ
    (type_hors_champ/1) ; l'occurrence d'un atome se déduit des positions de ses variables, de l'arbre et du texte, non d'une provenance écrite
    par le compilateur ; un mot qui porte la variable d'une entité est représenté même si aucun atome n'en porte la forme.  */
:- module(bilan_mots, [ bilan_des_mots/5, reste_non_represente/5, type_hors_champ/2, bilan_par_couverture/5 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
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
    % la langue du lemme (definitions:lemme/3) est posée par b_setval DANS le findall : son retour arrière, comme une exception, défait
    % l'affectation, et la valeur précédente (ou son absence) est rétablie dans tous les cas (v0.8, M4)
    findall(B, ( b_setval(definitions_langue, L), bilan_des_phrases(ctx(L, Type, Ph, Atomes), Ph, B) ), [Bilan]).

bilan_des_phrases(Ctx, Ph, Bilan) :-
    findall(Entrees, ( nth1(P, Ph, phrase(Ms)), bilan_de_la_phrase(Ctx, P, Ms, Entrees) ), Parts),
    append(Parts, Bilan).

bilan_de_la_phrase(Ctx, P, Ms, Entrees) :-
    Ctx = ctx(_, Type, _, _),
    dispenses_positionnelles(Type, P, Ms, Positions),
    lexique_de_la_phrase(Ctx, Ms, Lex),
    maplist(avec_tete_d_unite(Ms), Ms, Paires),
    findall(T, member(_-T, Paires), Ts0), sort(Ts0, Tetes),
    Occ = occ(P, Ms, Positions, Lex),
    maplist(categorie_d_unite(Ctx, Occ, Paires), Tetes, Cats),
    maplist(entree(Ctx, Occ, Cats), Paires, Entrees).

entree(Ctx, Occ, Cats, M-T, mot(P, I, F, Cat)) :-
    Occ = occ(P, Ms, Positions, _), M = mot(I, F, _, _, _, _, _, _, _),
    (   memberchk(I-Classe, Positions) -> Cat = dispense(Classe)
    ;   memberchk(T-CatU, Cats),
        (   I \== T, CatU = dispense(_), \+ herite_de_la_dispense(Ms, M) -> categorie_propre(Ctx, Occ, M, Cat)
        ;   I \== T, CatU = represente(_), \+ forme_de_degre_portee(Ctx, Occ, M) -> classe_du_reste(Ms, M, Classe1), Cat = reste(Classe1)
        ;   Cat = CatU )
    ).

% v0.8.1, M1 : le membre auquel la dispense de la tête de son unité passe : d'une classe que le principe dispense déjà, et qui ne nie pas
herite_de_la_dispense(Ms, mot(I, F, _, C, Tr, _, _, _, _)) :-
    \+ memberchk('Polarity'='Neg', Tr),
    (   memberchk(C, ['PUNCT', 'ADP', 'CCONJ', 'SCONJ', 'AUX', 'PART']) -> true
    ;   memberchk(C, ['PRON', 'DET']) -> ( article(Tr) -> true ; memberchk('PronType'='Rel', Tr) )
    ;   C == 'SYM', F == '/', coordonnant(Ms, I, -1), coordonnant(Ms, I, 1)
    ).
coordonnant(Ms, I, Ecart) :- J is I + Ecart, memberchk(mot(J, _, _, 'CCONJ', _, _, _, _, _), Ms).

% la catégorie du membre par lui-même : sa fonction, sa représentation (celle de son occurrence), sinon le reste
categorie_propre(Ctx, Occ, M, Cat) :-
    Occ = occ(_, Ms, _, _),
    (   fonction_dispensee(Ms, M, Classe) -> Cat = dispense(Classe)
    ;   represente(Ctx, Occ, M, Comment), forme_de_degre_portee(Ctx, Occ, M) -> Cat = represente(Comment)
    ;   adverbe_de_frequence(Ctx, M) -> Cat = dispense(frequence)
    ;   classe_du_reste(Ms, M, Classe), Cat = reste(Classe)
    ).

% bilan_par_couverture(+Langue, +Type, +Phrases, :Couverture, -Bilan) : le même bilan, la représentation étant jugée par l'appelant (FDEF,
% socle/fidelite_definitions.pl) : les dispenses (de position, de fonction, de fréquence, avec l'héritage M1 des unités) et la classe du
% reste sont celles de ce module ; il n'y a ni suffisante ni héritage de la représentation par unité. call(Couverture, P, Mots, Positions,
% Mot, Categorie) réussit si l'occurrence Mot de la phrase P est portée, marque de lien, ou suit une dispense : Categorie est alors donnée.
% FDEF-10 (SPEC_FIDELITE_DEFINITIONS.md, § 14) : ici seulement, et dans la partie propre (Type autre que aspect), un mot d'altérité
% (necessaire_separee:autre/2, les deux langues réunies) n'est dispensé ni comme métalangage en tête ni par sa fonction : « other » comme
% « autre ». En tête d'un aspect il reste du métalangage (il renvoie aux notations sœurs, comme « specific aspects »). bilan_des_mots/5 ne
% change pas.
:- meta_predicate bilan_par_couverture(+, +, +, 5, -).
bilan_par_couverture(L, Type, Ph, Couverture, Bilan) :-
    must_be(oneof([en, fr]), L), must_be(atom, Type), must_be(list, Ph),
    findall(B, ( b_setval(definitions_langue, L), phrases_par_couverture(ctx(L, Type, Ph, []), Ph, Couverture, B) ), [Bilan]).

phrases_par_couverture(Ctx, Ph, Couverture, Bilan) :-
    findall(P-Ms, nth1(P, Ph, phrase(Ms)), Phrases), same_length(Ph, Phrases),
    maplist(phrase_par_couverture(Ctx, Couverture), Phrases, Parts),
    append(Parts, Bilan).
phrase_par_couverture(Ctx, Couverture, P-Ms, Entrees) :-
    Ctx = ctx(_, Type, _, _),
    dispenses_positionnelles(Type, P, Ms, Positions0),
    (   Type == aspect -> Positions = Positions0 ; exclude(alterite_en_tete(Ms), Positions0, Positions) ),
    maplist(avec_tete_d_unite(Ms), Ms, Paires),
    maplist(entree_par_couverture(Ctx, Couverture, P, Ms, Positions), Paires, Entrees).
entree_par_couverture(Ctx, Couverture, P, Ms, Positions, M-T, mot(P, I, F, Cat)) :-
    Ctx = ctx(_, Type, _, _),
    M = mot(I, F, _, _, _, _, _, _, _),
    (   memberchk(I-Classe, Positions) -> Cat = dispense(Classe)
    ;   \+ ( Type \== aspect, alterite(F) ), fonction_dispensee(Ms, M, Classe) -> Cat = dispense(Classe)
    ;   I \== T, tete_dispensee(Ctx, Couverture, P, Ms, Positions, T, Classe), herite_de_la_dispense(Ms, M) -> Cat = dispense(Classe)
    ;   call(Couverture, P, Ms, Positions, M, Cat0) -> Cat = Cat0
    ;   adverbe_de_frequence(Ctx, M) -> Cat = dispense(frequence)
    ;   classe_du_reste(Ms, M, Classe), Cat = reste(Classe)
    ).
% un mot d'altérité (« other », « autre ») : le métalangage en tête ne le dispense pas
alterite(F) :-
    downcase_atom(F, W),
    once(( necessaire_separee:autre(_, Formes), memberchk(W, Formes) )).
alterite_en_tete(Ms, I-metalangage_en_tete) :- memberchk(mot(I, F, _, _, _, _, _, _, _), Ms), alterite(F).
tete_dispensee(Ctx, Couverture, P, Ms, Positions, T, Classe) :-
    tete_de(Ms, T, M),
    (   fonction_dispensee(Ms, M, Classe) -> true
    ;   \+ call(Couverture, P, Ms, Positions, M, _), adverbe_de_frequence(Ctx, M), Classe = frequence
    ).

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

categorie_d_unite(Ctx, Occ, Paires, T, T-Cat) :-
    Occ = occ(_, Ms, _, _), M = mot(T, _, _, _, _, _, _, _, _), memberchk(M, Ms),
    (   fonction_dispensee(Ms, M, Classe) -> Cat = dispense(Classe)
    ;   unite_representee(Ctx, Occ, Paires, M, Comment), forme_de_degre_portee(Ctx, Occ, M) -> Cat = represente(Comment)
    ;   adverbe_de_frequence(Ctx, M) -> Cat = dispense(frequence)
    ;   classe_du_reste(Ms, M, Classe), Cat = reste(Classe)
    ).

% une unité est représentée si sa TÊTE l'est ; une locution en case ne l'est que par la relation qu'elle introduit, une locution en mark
% que par le lien ; un mark rattaché à un autre mot l'est par le lien ou, comme tout mot, par son propre atome (v0.6)
unite_representee(Ctx, Occ, Paires, M, Comment) :-
    Occ = occ(_, Ms, _, _),
    (   mark_subordonnant(Ms, Paires, M)
    ->  lien_de_subordination(Ctx, Occ, M), Comment = lien
    ;   locution_prepositive(Ms, Paires, M)
    ->  adposition_representee(Ctx, Occ, M, Comment)
    ;   M = mot(_, _, _, _, _, _, D, _, _), base(D, mark), lien_de_subordination(Ctx, Occ, M)
    ->  Comment = lien
    ;   represente(Ctx, Occ, M, Comment)
    ).

% les mark que SEUL le lien couvre (v0.4, option (c)) : le mot seul dont le prédicat est sous advcl, acl ou une complétive (le mark d'une
% complétive, conjoints compris, est dispensé avant : liste fermée), un conjoint prenant la fonction du premier ; et toute locution en mark
% non dispensée. Un mark sous une autre fonction (nmod, obj, un nom propre pris pour un mark, une analyse fautive) suit unite_representee/5
mark_subordonnant(Ms, Paires, M) :-
    M = mot(_, _, _, _, _, H, D, _, _), base(D, mark),
    (   locution_prepositive(Ms, Paires, M) -> true
    ;   predicat_gouverne(Ms, H, mot(_, _, _, _, _, _, Dh, _, _)), base(Dh, B), memberchk(B, [advcl, acl, ccomp, csubj, xcomp])
    ).

% le mot qui porte la fonction du prédicat en H : H lui-même, ou le premier conjoint de la coordination dont H fait partie
% (le gouverneur d'un complément conjoint se lit de même : v0.8, M2). Un cycle de conj est une erreur, comme dans ancetres/4
predicat_gouverne(Ms, H, P) :- length(Ms, N), predicat_gouverne(Ms, N, H, P).
predicat_gouverne(Ms, N, H, P) :-
    tete_de(Ms, H, M), M = mot(_, _, _, _, _, H1, D, _, _),
    (   \+ base(D, conj) -> P = M
    ;   N > 0 -> N1 is N - 1, predicat_gouverne(Ms, N1, H1, P)
    ;   throw(error(domain_error(arbre_de_dependance, Ms), context(bilan_mots:predicat_gouverne/3, 'un cycle de conj')))
    ).

% une tête en case ou mark qui a un membre fixed ou flat (« en tant que », « alors que », « according to »)
locution_prepositive(Ms, Paires, mot(T, _, _, _, _, _, D, _, _)) :-
    base(D, B), memberchk(B, [case, mark]),
    member(mot(I, _, _, _, _, _, Di, _, _)-T, Paires), I \== T, base(Di, Bi), memberchk(Bi, [fixed, flat]),
    memberchk(mot(I, _, _, _, _, _, _, _, _), Ms), !.

% --- les dispenses positionnelles de l'adaptateur ---------------------------------------------------------------------

dispenses_positionnelles(Type, P, Ms, Positions) :-
    contexte(Type, P, Ms, Ctx),
    exemples(Ms, Exs),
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

% les exemples : les segments que le compilateur écarte (definitions:segment_exemple/1) ET dont la marque est SUIVIE DE SA PONCTUATION (v0.4 :
% « dispensés seulement si ») : definitions:segment_exemple/1 admet « ex » ou « example » sans rien après (« ex-voto »), une dispense par la forme (I2)
exemples(Ms, Ids) :-
    definitions:segments(Ms, Ss),
    findall(I, ( member(S, Ss), introduit_un_exemple(S), member(mot(I, _, _, _, _, _, _, _, _), S) ), Ids).

introduit_un_exemple(S) :-
    definitions:segment_exemple(S),
    findall(W, ( member(mot(_, F, _, _, _, _, _, _, _), S), downcase_atom(F, W) ), Fs),
    marque_ponctuee(Fs), !.

marque_ponctuee(['e.g.'|_]).
marque_ponctuee(['e', '.', 'g', P|_]) :- ponctuation_de_marque(P).
marque_ponctuee(['p', '.', 'ex', P|_]) :- ponctuation_de_marque(P).
marque_ponctuee([M, P|_]) :- memberchk(M, [eg, ex, example, exemple]), ponctuation_de_marque(P).
ponctuation_de_marque('.').
ponctuation_de_marque(':').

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
    (   C == 'DET', B == det, article(Tr) -> Classe = article
    ;   B == cc -> Classe = coordination
    ;   B == aux -> Classe = auxiliaire
    ;   B == cop -> Classe = copule
    ;   B == mark, completive(Ms, H) -> Classe = subordonnant_completive
    ;   B == expl -> Classe = expletif
    ;   memberchk(C, ['PRON', 'DET']), memberchk('PronType'='Rel', Tr) -> Classe = relatif
    ), !.

article(Tr) :-                                                      % le déterminant possessif n'est pas un article
    memberchk('PronType'='Art', Tr), \+ memberchk('Poss'='Yes', Tr).

% la complétive coordonnée garde sa fonction par conj : le mark est dispensé sur chaque conjoint (v0.6)
completive(Ms, H) :- predicat_gouverne(Ms, H, mot(_, _, _, _, _, _, D, _, _)), base(D, B), memberchk(B, [ccomp, csubj, xcomp]).

% --- la représentation ------------------------------------------------------------------------------------------------

represente(Ctx, Occ, M, Comment) :-
    Ctx = ctx(L, _, Ph, Atomes), Occ = occ(P, _, _, _),
    (   adposition(M)
    ->  adposition_representee(Ctx, Occ, M, Comment)        % une adposition n'est couverte QUE par une relation ou un composé
    ;   M = mot(I, _, _, _, _, _, _, _, _), variable_du_mot(Atomes, P, I) -> Comment = variable
    ;   definitions:lemme(L, M, W), atomes_de_l_occurrence(Ctx, Occ, M, As),
        requetes_iconclass:couvert_etendu(L, Ph, As, M, W) -> Comment = atome
    ).

% v0.9, DEG : vrai pour tout mot sauf une occurrence de degré synthétique dont aucun atome de son occurrence ne porte la FORME
forme_de_degre_portee(Ctx, Occ, M) :-
    Ctx = ctx(L, _, _, _),
    (   degre_synthetique(L, M) -> forme_portee(Ctx, Occ, M) ; true ).

degre_synthetique(L, M) :-
    M = mot(_, F, _, C, Tr, _, _, _, _), memberchk(C, ['ADJ', 'ADV']),
    ( memberchk('Degree'='Cmp', Tr) ; memberchk('Degree'='Sup', Tr) ), !,
    downcase_atom(F, Fm), definitions:lemme(L, M, W), Fm \== W.

% un terme d'un atome de l'occurrence (nom, type, propriété…, jamais le nom d'une relation ou d'un rôle) dont les mots contiennent, à la
% suite, ceux de la forme (comparés comme tous les mots : mots_du_terme/2)
forme_portee(Ctx, Occ, M) :-
    M = mot(_, F, _, _, _, _, _, _, _), mots_du_terme(F, Forme), Forme \== [],
    atomes_de_l_occurrence(Ctx, Occ, M, As),
    member(A, As), terme_de(A, T), mots_du_terme(T, Ws),
    append(_, Fin, Ws), append(Forme, _, Fin), !.

adposition(mot(_, _, _, C, _, _, D, _, _)) :-
    ( C == 'ADP' ; base(D, case) ), D \== 'compound:prt', \+ base(D, mark), !.

variable_du_mot(Atomes, P, I) :-
    member(A, Atomes), arg(_, A, T), T = v(V), fidelite:position_de_variable(V, P, I), !.

% la couverture par la relation est réservée à case : un « de » det ou un « à » advmod n'est pas couvert par le rôle de son gouverneur ;
% un mark ne passe jamais ici (unite_representee/5)
adposition_representee(Ctx, Occ, M, Comment) :-
    Ctx = ctx(L, _, _, Atomes), Occ = occ(P, Ms, _, _),
    M = mot(_, _, _, _, _, H, D, _, _), tete_de(Ms, H, Co),
    formes(L, M, Wm),
    (   base(D, case), predicat_gouverne(Ms, H, mot(_, _, _, _, _, G, _, _, _)), G > 0,
        referent_du_gouverneur(Ctx, Occ, G, Referent), relation_introduite(Atomes, P, Referent, H, Wm)
    ->  Comment = relation
    ;   atomes_de_l_occurrence(Ctx, Occ, Co, As), compose_commun(L, Occ, As, M, Co) -> Comment = compose
    ).

% le référent du gouverneur (au mot G) : la variable du mot (position(G)) ; quand le mot n'en a pas en propre (v0.8.1), la variable de l'atome
% qui représente cette occurrence (variable(V)), si cet atome est unique ; sinon la lecture stricte (aucune variable au mot : rien n'est couvert)
referent_du_gouverneur(Ctx, Occ, G, Referent) :-
    Ctx = ctx(_, _, _, Atomes), Occ = occ(P, Ms, _, _),
    (   \+ variable_du_mot(Atomes, P, G), tete_de(Ms, G, M), variable_de_l_atome_representant(Ctx, Occ, M, V)
    ->  Referent = variable(V)
    ;   Referent = position(G)
    ).
variable_de_l_atome_representant(Ctx, Occ, M, V) :-
    Ctx = ctx(L, _, Ph, _), Occ = occ(_, _, _, lex(_, Suites)),
    definitions:lemme(L, M, W), atomes_de_l_occurrence(Ctx, Occ, M, As),
    include(atome_representant(L, Ph, M, W, Suites), As, Representants0), sort(Representants0, [A]),
    arg(1, A, v(V)).
% un nom, ou un type composé (un terme que la phrase épelle en plusieurs mots), qui porte le mot (la couverture de represente/4)
atome_representant(L, Ph, M, W, Suites, A) :-
    (   A = nom(v(_), _) -> true ; A = type(v(_), K), atom(K), get_assoc(K, Suites, SK), SK \== [] ),
    requetes_iconclass:couvert_etendu(L, Ph, [A], M, W).

% la relation qu'une adposition en case introduit (v0.8, M2) : un atome qui relie le complément (au mot H) à SON gouverneur :
% un rôle du référent du gouverneur vers le complément, une relation de même préposition depuis ce référent vers le complément, ou une
% identité entre les deux (dans les deux sens)
relation_introduite(Atomes, P, Referent, H, Formes) :-
    member(A, Atomes),
    (   A = relation(v(X), R, v(Y)), atom(R), downcase_atom(R, Rm), memberchk(Rm, Formes)
    ;   A = role(v(X), _, v(Y))
    ;   A = meme(v(X), v(Y))
    ;   A = meme(v(Y), v(X))
    ),
    fidelite:position_de_variable(Y, P, H), au_referent(Referent, P, X), !.
au_referent(position(G), P, X) :- fidelite:position_de_variable(X, P, G).
au_referent(variable(V), _, X) :- X == V.

% le lien qu'un mark introduit (v0.4, option (c)) : un atome relie le prédicat subordonné (la tête H du mark) à son gouverneur G (la tête de H ;
% pour un conjoint, celle du premier conjoint) :
% une relation ou un rôle entre les deux variables, ou une propriete du gouverneur qui porte le mot du prédicat (« corne à boire »).
% Jamais meme, jamais un rôle ou une relation qui n'a qu'un des deux bouts
lien_de_subordination(Ctx, Occ, mot(_, _, _, _, _, H, _, _, _)) :-
    Ctx = ctx(L, _, Ph, Atomes), Occ = occ(P, Ms, _, _),
    tete_de(Ms, H, Sub), predicat_gouverne(Ms, H, mot(_, _, _, _, _, G, _, _, _)), G > 0,
    (   member(A, Atomes), ( A = relation(v(X), _, v(Y)) ; A = role(v(X), _, v(Y)) ),
        relie_positions(P, X, Y, H, G) -> true
    ;   definitions:lemme(L, Sub, W), atomes_de_l_occurrence(Ctx, Occ, Sub, As),
        member(propriete(v(Xg), Q), As), fidelite:position_de_variable(Xg, P, G),
        requetes_iconclass:couvert_etendu(L, Ph, [propriete(v(Xg), Q)], Sub, W) -> true
    ).
relie_positions(P, X, Y, H, G) :-
    fidelite:position_de_variable(X, P, I), fidelite:position_de_variable(Y, P, J),
    ( I == H, J == G -> true ; I == G, J == H ).

% --- l'occurrence d'un atome (v0.4) -----------------------------------------------------------------------------------

% les atomes qui peuvent porter le mot M de la phrase P : sans les noms de relation et de rôle ; ceux qui viennent de l'occurrence de M,
% réduits, pour un nom à plusieurs formes, à celles qui en viennent
atomes_de_l_occurrence(Ctx, Occ, M, As) :-
    Ctx = ctx(_, _, _, Atomes), Occ = occ(P, Ms, Positions, lex(Formes, Suites)),
    rivaux(Formes, Positions, M, Rivaux),
    convlist(atome_de_l_occurrence(oc(P, Ms, Suites, M, Rivaux)), Atomes, As).

atome_de_l_occurrence(oc(P, Ms, Suites, mot(I, _, _, _, _, _, _, _, _), Rivaux), A, A1) :-
    A \= relation(_, _, _), A \= role(_, _, _),
    (   A = genre(_) -> \+ ( member(J, Rivaux), J < I ), A1 = A              % sans variable : la première occurrence
    ;   positions_de_l_atome(A, P, Xs), Xs \== [],
        Oc = terme(Ms, Suites, A, Xs, I, Rivaux),
        (   A = nom(V, Ks)
        ->  include(terme_de_l_occurrence(Oc), Ks, Ks1), Ks1 \== [], A1 = nom(V, Ks1)
        ;   A =.. [_|Args], member(K, Args), atom(K), terme_de_l_occurrence(Oc, K) -> A1 = A
        )
    ).

% le terme K de l'atome A vient-il de l'occurrence du mot I ? Un composé épelé par la phrase ne couvre que les mots qui l'épellent
terme_de_l_occurrence(terme(Ms, Suites, A, Xs, I, Rivaux), K) :-
    get_assoc(K, Suites, SK),
    (   SK == []
    ->  rang(Ms, A, Xs, I, R), \+ ( member(J, Rivaux), rang(Ms, A, Xs, J, Rj), Rj @< R )
    ;   suite_la_plus_proche(Ms, A, Xs, SK, S), memberchk(I, S)
    ).

suite_la_plus_proche(Ms, A, Xs, Candidates, S) :-
    findall(R-S0, ( member(S0, Candidates), findall(Ri, ( member(J, S0), rang(Ms, A, Xs, J, Ri) ), Rs), min_member(R, Rs) ), RSs),
    msort(RSs, [_-S|_]).

% le lexique d'une phrase, calculé une fois : les formes de rivalité de chaque mot (I-Formes) et, pour chaque terme d'un atome, les
% suites de mots qui l'épellent (assoc Terme -> Suites)
lexique_de_la_phrase(ctx(L, _, _, Atomes), Ms, lex(Formes, Suites)) :-
    maplist(formes_de_rivalite(L), Ms, Formes),
    maplist(morceaux_du_mot(L), Ms, Morceaux),
    findall(K, ( member(A, Atomes), terme_de(A, K) ), Ks0), sort(Ks0, Ks),
    maplist(avec_ses_suites(Morceaux), Ks, Paires),
    list_to_assoc(Paires, Suites).
avec_ses_suites(Morceaux, K, K-Suites) :- suites_du_terme(Morceaux, K, Suites).

% les suites de mots de la phrase qui épellent un terme composé : plusieurs morceaux (un mot à trait d'union peut les porter tous), ou
% un seul morceau qu'aucun mot ne porte et que deux mots voisins écrivent soudé. [] : terme simple, ou composé que la phrase n'épelle pas
suites_du_terme(Morceaux, K, Suites) :-
    mots_du_terme(K, Ps),
    (   Ps = [_, _|_]
    ->  findall(S, ( append(_, Fin, Morceaux), Fin = [m(_, C, _)|_], \+ intercalaire(C), suite(Fin, Ps, S) ), Suites0), sort(Suites0, Suites)
    ;   Ps = [Soude], \+ ( member(m(_, _, Wss), Morceaux), memberchk([Soude], Wss) )
    ->  findall([I, J], ( nextto(m(I, _, Wi), m(J, _, Wj), Morceaux), member([P1], Wi), member([P2], Wj), atom_concat(P1, P2, Soude) ),
                Suites0),
        sort(Suites0, Suites)
    ;   Suites = []
    ).

% une suite épelle les morceaux Ps : chaque mot en porte un préfixe ; la ponctuation et un déterminant intercalés sont passés
suite([m(I, _, Wss)|Ms], Ps, [I|S]) :-
    member(Ws, Wss), append(Ws, Reste, Ps),
    ( Reste == [] -> S = [] ; apres(Ms, Reste, S) ).
apres([M|Ms], Ps, S) :-
    (   suite([M|Ms], Ps, S) -> true
    ;   M = m(_, C, _), intercalaire(C), apres(Ms, Ps, S)
    ).
intercalaire(C) :- memberchk(C, ['PUNCT', 'DET']).

% les morceaux qu'un mot peut porter : ceux de sa forme, de son lemme, ou du singulier ; chaque lecture est une liste
morceaux_du_mot(L, M, m(I, C, Wss)) :-
    M = mot(I, F, _, C, _, _, _, _, _), downcase_atom(F, Fm), definitions:lemme(L, M, W),
    findall(Ws, ( ( G = Fm ; G = W ; requetes_iconclass:singulier_de(L, Fm, G) ), mots_du_terme(G, Ws), Ws \== [] ), Wss0),
    sort(Wss0, Wss).

positions_de_l_atome(A, P, Xs) :-
    findall(X, ( arg(_, A, T), nonvar(T), T = v(V), fidelite:position_de_variable(V, P, X) ), Xs).

% le rang du mot I pour l'atome A de variables aux mots Xs : r(Soi, Distance, Direction, I), le plus petit est l'occurrence d'où vient l'atome
rang(Ms, A, Xs, I, r(Soi, D, Dir, I)) :-
    ( A = propriete(_, _), memberchk(I, Xs) -> Soi = 1 ; Soi = 0 ),
    findall(D0-Dir0, ( member(X, Xs), distance(Ms, I, X, D0, Dir0) ), DDs), msort(DDs, [D-Dir|_]).

% les autres occurrences du même mot dans la phrase (même forme ou même lemme), hors celles qu'une dispense positionnelle écarte
rivaux(Formes, Positions, mot(I, _, _, _, _, _, _, _, _), Is) :-
    memberchk(I-Fm, Formes),
    findall(J, ( member(J-F1, Formes), J \== I, \+ memberchk(J-_, Positions), meme_mot(Fm, F1) ), Is).
meme_mot(Fa, Fb) :- member(F, Fa), memberchk(F, Fb), !.
% apostrophes et guillemets ôtés (« 'Accipies' » est le mot « accipies ») ; un mot à trait d'union reste entier : il n'est pas une
% occurrence de ses parties (son terme composé les couvre, suites_du_terme/3)
formes_de_rivalite(L, M, I-Formes) :-
    M = mot(I, _, _, _, _, _, _, _, _), formes(L, M, Fs),
    findall(G, ( member(F, Fs), ( sub_atom(F, _, _, _, '-') -> G = F ; requetes_iconclass:mots_du_terme(F, Gs), member(G, Gs) ) ), Gs0),
    sort(Gs0, Formes).

% le nombre d'arcs de l'arbre entre le mot I et le mot X (la racine 0 comprise) ; Dir = 0 si I est X ou un de ses descendants, 1 sinon
distance(Ms, I, X, D, Dir) :-
    length(Ms, N), ancetres(Ms, N, I, As), ancetres(Ms, N, X, Bs),
    once(( nth0(Da, As, C), nth0(Db, Bs, C) )), D is Da + Db,
    ( Db =:= 0 -> Dir = 0 ; Dir = 1 ).
ancetres(_, _, 0, [0]) :- !.
ancetres(Ms, N, I, [I|As]) :-
    (   N > 0, memberchk(mot(I, _, _, _, _, H, _, _, _), Ms) -> N1 is N - 1, ancetres(Ms, N1, H, As)
    ;   throw(error(domain_error(arbre_de_dependance, Ms), context(bilan_mots:ancetres/4, 'une tête absente ou un cycle')))
    ).

% un même terme (type, nom, propriété…) porte un mot de l'adposition et un mot de son complément ; si la phrase épelle ce terme, les deux
% mots sont dans la même suite (le « d' » de « d'un coup de pied » n'est pas le « de » de 'coup de pied')
compose_commun(L, occ(_, _, _, lex(_, Suites)), Atomes, M, Co) :-
    M = mot(Im, _, _, _, _, _, _, _, _), Co = mot(Ic, _, _, _, _, _, _, _, _),
    formes(L, M, Fa), formes(L, Co, Fc),
    member(A, Atomes), terme_de(A, T), mots_du_terme(T, Ws),
    member(Wa, Fa), mots_du_terme(Wa, [Na]), memberchk(Na, Ws),           % « d' » : le mot « d » d'un nom « Pierre d'Alcantara »
    member(Wc, Fc), mots_du_terme(Wc, Pc), Pc \== [Na], subset(Pc, Ws), Pc \== [],
    get_assoc(T, Suites, ST),
    ( ST == [] -> true ; member(S, ST), memberchk(Im, S), memberchk(Ic, S) -> true ), !.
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
    ;   ( C == 'PRON' ; C == 'DET', \+ base(D, case) ) -> Classe = complement_pronominal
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
