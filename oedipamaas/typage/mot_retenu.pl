/*  Le mot retenu d'un point (docs/ETAPE2_SENS_LIBELLES.md, § 4.7, arbitrages après la contre-vérification) : la forme ou le
    lemme de chacun de ses jetons et, pour l'anglais, les formes de base de WordNet ; et les variantes de graphie qu'une
    lecture admet (§ 4.8). Module générique.

    Les formes de base anglaises (§ 4.8, précisions après la revue finale) sont l'union, sur les catégories n, v, a, r :
      - de toutes les listes d'exceptions (wordnet:exc/3, la transcription des listes .exc de dict, adverbes compris), telles
        quelles : une base qui n'a pas de sens dans K ne compte pas comme lecture (§ 4.8, « Variante sans entrée ») ;
      - de toutes les règles de détachement de morphy(7), la liste d'exceptions ne les excluant pas ; la base n'est rendue que
        si c'est un lemme de WordNet dans la catégorie (morphologie:forme_connue/2), à la graphie près (trait d'union ou
        espace, comme K la lit) ;
      - pour un nom en « ful », des mêmes bases de ce qui précède « ful », « ful » remis (morphy(7)).
    L'union est la définition prudente : ajouter une variante n'ajoute jamais de retrait.

    Suppose chargés WordNet et l'index de socle/morphologie.pl (oedipamaas:charger_morphologie) ; sinon l'appel échoue
    explicitement (procédure inconnue).

    formes_de_base(+Forme, -Bases)        les formes de base WordNet de la forme, triées, toutes catégories
    singulier_regulier(+Forme, -Singulier) le singulier régulier français : la forme sans son « s » ou son « x » final (§ 4.8) ;
                                          échoue si elle n'en a pas ou s'il ne reste rien
    mot_admis(+Langue, +Jetons, +Mot)     Jetons = [Forme-Lemme] ; Mot s'écrit par la suite d'une variante de chaque jeton
                                          (forme, lemme ou, en anglais, forme de base), à la casse, aux espaces et aux traits
                                          d'union près. Déterministe. Le mot retenu n'est jamais un singulier français
                                          reconstruit (l'adaptateur ne retient que la forme ou le lemme).  */
:- module(typage_mot_retenu, [ formes_de_base/2, singulier_regulier/2, mot_admis/3 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(error)).

detachement(n, s, '').    detachement(n, ses, s).  detachement(n, xes, x).  detachement(n, zes, z).
detachement(n, ches, ch). detachement(n, shes, sh). detachement(n, men, man). detachement(n, ies, y).
detachement(v, s, '').    detachement(v, ies, y).  detachement(v, es, e).   detachement(v, es, '').
detachement(v, ed, e).    detachement(v, ed, '').  detachement(v, ing, e).  detachement(v, ing, '').
detachement(a, er, '').   detachement(a, est, ''). detachement(a, er, e).   detachement(a, est, e).

formes_de_base(Forme, Bases) :-
    must_be(atom, Forme),
    downcase_atom(Forme, Mot),
    findall(B, ( member(Cat, [n, v, a, r]), forme_de_base(Cat, Mot, B) ), Bs),
    sort(Bs, Bases).

% l'union (§ 4.8) : les exceptions, les règles, et « -ful »
forme_de_base(Cat, Mot, Base) :-
    ( G = Mot ; graphie(Mot, G) ),
    wordnet:exc(Cat, G, Base).
forme_de_base(Cat, Mot, Base) :-
    detachement(Cat, Fin, Remplacement),
    atom_concat(Racine, Fin, Mot), Racine \== '',
    atom_concat(Racine, Remplacement, Base),
    forme_lue(Base, Cat).
forme_de_base(n, Mot, Base) :-
    atom_concat(Tronc, ful, Mot), Tronc \== '',
    forme_de_base(n, Tronc, B0),
    atom_concat(B0, ful, Base),
    ( forme_lue(B0, n) -> true ; forme_lue(Base, n) ).

singulier_regulier(Forme, Singulier) :-
    must_be(atom, Forme),
    ( atom_concat(S, s, Forme) -> true ; atom_concat(S, x, Forme) ),
    S \== '',
    Singulier = S.

% K lit un mot à trait d'union et le même mot à espaces (adaptateur_historique) : la base est un lemme sous l'une de ces
% graphies (« kitchen-utensils » a pour base « kitchen-utensil », lemme « kitchen utensil »)
forme_lue(Base, Cat) :-
    (   morphologie:forme_connue(Base, Cat) -> true
    ;   graphie(Base, G), morphologie:forme_connue(G, Cat)
    ->  true
    ).

graphie(W, G) :- sub_atom(W, _, _, _, '-'), atomic_list_concat(Ps, '-', W), atomic_list_concat(Ps, ' ', G).
graphie(W, G) :- sub_atom(W, _, _, _, ' '), atomic_list_concat(Ps, ' ', W), atomic_list_concat(Ps, '-', G).

mot_admis(Langue, Jetons, Mot) :-
    must_be(oneof([en, fr]), Langue), must_be(list, Jetons), must_be(atom, Mot),
    ecriture(Mot, E),
    ecrit_par(Jetons, Langue, E), !.

ecrit_par([], _, '').
ecrit_par([Forme-Lemme|Jetons], L, E) :-
    variante(L, Forme, Lemme, V), ecriture(V, EV), atom_concat(EV, Reste, E),
    ecrit_par(Jetons, L, Reste).

variante(_, Forme, _, Forme).
variante(_, _, Lemme, Lemme).
variante(en, Forme, _, Base) :- formes_de_base(Forme, Bases), member(Base, Bases).

% l'écriture comparée : en minuscules, sans espaces ni traits d'union
ecriture(A, E) :-
    downcase_atom(A, D),
    atomic_list_concat(P1, ' ', D), atomic_list_concat(P1, '', A1),
    atomic_list_concat(P2, '-', A1), atomic_list_concat(P2, '', E).
