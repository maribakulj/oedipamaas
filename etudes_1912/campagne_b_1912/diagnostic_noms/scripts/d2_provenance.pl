/*  D2 : d'où viennent les noms de chaque liste `nom(Ks)` compilée (definitions:conditions/7, clause `individu`).
    Le calcul REJOUE les cinq sources de cette clause, avec les prédicats du dépôt eux-mêmes (definitions:noms/2, nom_de_la_notation/2,
    noms_de_la_personne/3, nom_de_la_personne/3, autre_langue/3…), et étiquette chaque clé de sa (ses) source(s) :
        notation   le nom entre parenthèses de la notation (11H(JOSEPH) → JOSEPH)
        segment    un nom propre du premier segment du libellé (avant « : » ou « ; »), après le filtre noms_de_la_personne/3
        regle_un   ... gardé PARCE QU'il est le seul nom du segment (noms_de_la_personne(_, [K], [K]))
        regle_mot  ... gardé parce qu'il partage un mot de 4 lettres au moins avec le nom de la notation (meme_personne/2)
        variante   une variante entre parenthèses du libellé (« Denis (Dionysius) »)
        mot_cle    un mot clé d'Iconclass « Nom (rôle) »
        titre_st   ... gardé par la 1re clause de nom_de_la_personne/3 : le rôle est un titre de saint, SANS contrôle du nom
        mot_cle_mot ... gardé par la 2e clause (le mot clé contient tout le nom de la notation)
        autre_langue  les noms du premier segment / variantes de la même notation dans l'autre langue (filtrés)
    Contrôle interne : l'union rejouée doit être EXACTEMENT la liste stockée dans definitions_index (sinon erreur : aucun repli).

    swipl d2_provenance.pl BASE SORTIE_PROVENANCE.tsv [SORTIE_BRUTS.tsv]
      PROVENANCE : notation, langue, type, cle, sources
      BRUTS      : notation, langue, source, cle, gardee(oui|non)  (les noms du segment avant filtre, pour voir ce que le filtre écarte) */
:- initialization(main, main).
:- ( getenv('OEDIPAMAAS_DEPOT', R) -> true ; R = '/home/user/oedipamaas' ),
   atom_concat(R, '/oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(oedipamaas)).
:- use_module(socle(definitions)).
:- use_module(library(main)).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(error)).

main([Base, Sortie|Reste]) :-
    absolute_file_name(Base, B, [file_type(directory), access(read)]),
    oedipamaas:charger_base(B),
    forall(member(F, ['/libelles_lus', '/definitions_index']), ( atom_concat(B, F, C), use_module(C, []) )),
    nb_setval(rejouees, 0),
    ( Reste = [Bruts] -> true ; Bruts = none ),
    findall(N-L, ( distinct(N, libelles_lus:partie(N, _, 1, _, _, _, _)), member(L, [en, fr]) ), Ps0), sort(Ps0, Ps),
    open(Sortie, write, S), format(S, "notation\tlangue\ttype\tcle\tsources\n", []),
    ( Bruts == none -> SB = none ; open(Bruts, write, SB), format(SB, "notation\tlangue\tsource\tcle\tgardee\n", []) ),
    forall(member(N-L, Ps), traiter(N, L, S, SB)),
    close(S), ( SB == none -> true ; close(SB) ),
    nb_getval(rejouees, Nb), must_be(positive_integer, Nb), format(user_error, "listes de noms rejouées et contrôlées : ~d~n", [Nb]).

traiter(N, L, S, SB) :-
    definitions:type_libelle(N, Type), memberchk(Type, [individu, recit]),
    libelles_lus:partie(N, L, 1, _, _Net, Ms, Ph),
    b_setval(definitions_langue, L),
    definitions:conditions(Type, N, L, _, Ph, Ms, Cs), memberchk(nom(r, Ks3), Cs), is_list(Ks3), !,
    % rejouer
    definitions:mots(Ph, Ws), definitions:avant_deux_points(Ws, Ws0), definitions:premier_segment(Ws0, Ws1),
    definitions:nom_de_la_notation(N, Kn),
    definitions:noms(Ws1, Ks00), definitions:noms_de_la_personne(Kn, Ks00, Ks0),
    findall(K, ( member(variante(V), Ms), definitions:variante_propre(L, V), raisonnement:normaliser_nom(V, K) ), Vs),
    findall(K-Raison, ( member(L2, [en, fr]), iconclass:mot_cle(N, L2, Mc), sub_atom(Mc, _, _, _, ' ('),
                        sub_atom(Mc, 0, 1, _, Ini), char_type(Ini, upper(_)),
                        raisonnement:tete_mot_cle(Mc, Nom), raisonnement:normaliser_nom(Nom, K),
                        definitions:nom_de_la_personne(Mc, K, Kn), raison_mc(Mc, K, Kn, Raison) ), Kc0),
    findall(K, member(K-_, Kc0), Kc),
    append([Kn, Ks0, Vs, Kc], Ks1), sort(Ks1, Ks),
    definitions:autre_langue(N, L, Ka0), definitions:noms_de_la_personne(Kn, Ka0, Ka),
    append(Ks, Ka, Ks2), sort(Ks2, Ks3r),
    (   Ks3r == Ks3 -> true
    ;   throw(error(rejeu_different(N, L, Ks3r, Ks3), context(d2_provenance, 'le rejeu ne redonne pas la liste de conditions/7')))
    ),
    % le contrôle contre la liste STOCKÉE de l'index chargé
    (   definitions_index:definition(N, L, def(_, Ex, _, _, _)), memberchk(un_de([[nom(Stock)]]), Ex)
    ->  ( Stock == Ks3 -> true ; throw(error(stocke_different(N, L, Stock, Ks3), _)) )
    ;   true ),
    nb_getval(rejouees, Nr), Nr1 is Nr + 1, nb_setval(rejouees, Nr1),
    forall(member(K, Ks3),
           ( findall(Src, source(K, Kn, Ks00, Ks0, Vs, Kc0, Ka0, Ka, Src), Ss0), sort(Ss0, Ss),
             ( Ss == [] -> throw(error(cle_sans_source(N, L, K), _)) ; true ),
             atomic_list_concat(Ss, ',', SS),
             format(S, "~w\t~w\t~w\t~w\t~w\n", [N, L, Type, K, SS]) )),
    (   SB == none -> true
    ;   forall(member(K, Ks00), ( ( memberchk(K, Ks0) -> G = oui ; G = non ), format(SB, "~w\t~w\tsegment\t~w\t~w\n", [N, L, K, G]) )),
        forall(member(K, Ka0), ( ( memberchk(K, Ka) -> G = oui ; G = non ), format(SB, "~w\t~w\tautre_langue\t~w\t~w\n", [N, L, K, G]) ))
    ).
traiter(_, _, _, _).

raison_mc(Mc, _, _, titre_st) :- sub_atom(Mc, B, _, _, '('), sub_atom(Mc, B, _, 0, R0), downcase_atom(R0, R),
    re_match("^\\((st\\.?|ste\\.?|saint|sainte|san|santa|santo|sankt|sv\\.?|s\\.)\\)"/i, R), !.
raison_mc(_, K, [Kn], mot_cle_mot) :- atomic_list_concat(As, ' ', K), atomic_list_concat(Bs, ' ', Kn), subtract(Bs, As, []).

source(K, Kn, _, _, _, _, _, _, notation) :- memberchk(K, Kn).
source(K, _, _, Ks0, _, _, _, _, segment) :- memberchk(K, Ks0).
source(K, Kn, Ks00, Ks0, _, _, _, _, regle_un) :- memberchk(K, Ks0), Ks00 = [_], \+ memberchk(K, Kn).
source(K, Kn, Ks00, Ks0, _, _, _, _, regle_mot) :- memberchk(K, Ks0), Ks00 = [_, _|_], Kn = [Kb], definitions:meme_personne([Kb], K).
source(K, _, _, _, Vs, _, _, _, variante) :- memberchk(K, Vs).
source(K, _, _, _, _, Kc0, _, _, mot_cle) :- memberchk(K-_, Kc0).
source(K, _, _, _, _, Kc0, _, _, R) :- memberchk(K-R, Kc0).
source(K, _, _, _, _, _, _, Ka, autre_langue) :- memberchk(K, Ka).
