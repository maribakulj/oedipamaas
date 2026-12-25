:- encoding(utf8).
/*  La fusion des deux passes du protocole 1.7 (docs/USAGES_SORTIE.md, § 3 bis). Le rang d'un code est établi par construction :
    la passe 1 (la commande sur le K sans les sens de second rang) fait foi et ses codes sont de rang 1 ; la passe 2 (la commande sur
    le K marqué) n'apporte que les codes absents de la passe 1 pour le même document, de rang 2. Le rang est celui de la passe, que le
    code ait une preuve acceptée ou non (sans preuve acceptée, il est hors_usage, règle 4).

        swipl outils/sortie/fusion_rangs.pl --passe1 S1.jsonl [--passe2 S2.jsonl] --sortie F.jsonl --rapport R.json

    Sans --passe2, la sortie est la passe 1, chaque code de rang 1, avec versions.rangs.passe_2 = null.

    Aucun repli : chaque contrôle qui échoue est une erreur nommée fusion_rangs(Nom...) (code de sortie 1) et rien n'est écrit ;
    une erreur d'usage ou un fichier illisible donne le code 2. Les contrôles :
      - chaque ligne d'entrée est conforme au validateur, en protocole 1.7, raisonneur noyau-0.4, non déjà fusionnée ;
      - une passe n'est pas vide ; un identifiant de document n'y est pas répété ; un seul K par passe ;
      - les deux passes ont le même code, la même base et les mêmes réglages : protocole, raisonneur, qualification et versions hors
        K (k, k_mode, k_rangs, langues) ; le commit n'est pas écrit dans la sortie : versions.moteur, noyau et regles (l'empreinte
        des sources exécutées) le remplacent ;
      - le même corpus : les mêmes identifiants de document, et, pour un document sans erreur des deux côtés, la même langue, le même
        genre, le même ancrage, le même mode strict, la même déclaration et la même figure ;
      - avec une passe 2, aucune sortie filtrée par l'option usages (un code omis de la passe 1 passerait pour absent) ;
      - tout code de la passe 1 est de rang 1 ; tout code ajouté de la passe 2 qui a une preuve acceptée y a usage.rang = 2 (sans
        preuve acceptée, la fusion écrit usage.rang = 2 et le rapport compte le code à part) ;
      - chaque document fusionné est conforme au validateur 1.7.
    Un document interrompu (au sens décisionnel : interruption non nulle) ou en erreur dans l'une des passes garde les seuls codes
    de la passe 1 et figure au rapport (documents_sans_rang_2). Une nécessaire interrompue (complet_diagnostic) n'est pas une
    interruption : les codes ajoutés la portent, et le document fusionné la compte (complet_diagnostic, interruption_diagnostique).
    Mémoire : une sortie réelle dépasse la pile (quelques Mo par document). Les entrées sont lues deux fois : d'abord un résumé par
    ligne (les contrôles entre les passes), puis un document à la fois pour la fusion, écrite au fil de l'eau dans un fichier
    « .partiel », renommé après le dernier contrôle et supprimé sinon. */
:- module(fusion_rangs, [ fusionner/4 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(json)).
:- use_module(library(aggregate)).
:- use_module(library(ordsets)).
:- use_module(library(pairs)).
:- use_module(library(yall)).
:- use_module(library(readutil)).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle/protocole', P), use_module(P, [valider_sortie/2]).
:- initialization(main, main).

:- multifile prolog:message//1.
prolog:message(error(fusion_rangs(E), _)) --> [ 'fusion_rangs : ~q'-[E] ].

usage_de_la_commande('usage : swipl outils/sortie/fusion_rangs.pl --passe1 S1.jsonl [--passe2 S2.jsonl] --sortie F.jsonl --rapport R.json').

main :-
    set_stream(user_error, encoding(utf8)),
    current_prolog_flag(argv, Argv),
    (   options(Argv, Opts), memberchk(passe1-P1, Opts), memberchk(sortie-S, Opts), memberchk(rapport-R, Opts)
    ->  true
    ;   usage_de_la_commande(U), format(user_error, "~w~n", [U]), halt(2)
    ),
    ( memberchk(passe2-P2, Opts) -> true ; P2 = aucune ),
    catch(fusionner(P1, P2, S, R), error(fusion_rangs(E), C),
          ( print_message(error, error(fusion_rangs(E), C)), halt(1) )).

% les quatre options, chacune au plus une fois ; une autre forme échoue (message d'usage)
options(Argv, Opts) :-
    paires(Argv, Opts),
    pairs_keys(Opts, Ks), sort(Ks, Sans), same_length(Ks, Sans).
paires([], []).
paires([O, V|R], [N-V|Ps]) :-
    memberchk(O-N, ['--passe1'-passe1, '--passe2'-passe2, '--sortie'-sortie, '--rapport'-rapport]),
    paires(R, Ps).

erreur(E) :- throw(error(fusion_rangs(E), _)).

% fusionner(+Passe1, +Passe2OuAucune, +Sortie, +Rapport) : les chemins des fichiers ; Passe2 = aucune sans seconde passe
fusionner(F1, F2, Sortie, Rapport) :-
    must_be(atom, F1), must_be(atom, F2), must_be(atom, Sortie), must_be(atom, Rapport),
    resumer_passe(passe_1, F1, L1s),
    ( F2 == aucune -> L2s = aucune ; resumer_passe(passe_2, F2, L2s) ),
    controler(L1s, L2s),
    passe_de(L1s, K1),
    ( L2s == aucune -> K2 = null ; passe_de(L2s, K2) ),
    Rangs = _{passe_1: K1, passe_2: K2},
    atom_concat(Sortie, '.partiel', Partiel),
    catch(ecrire_la_fusion(F1, F2, Partiel, Rangs, L1s, L2s, Bilans), E,
          ( ( exists_file(Partiel) -> delete_file(Partiel) ; true ), throw(E) )),
    rename_file(Partiel, Sortie),
    aggregate_all(sum(A), member(b(A, _, _, _), Bilans), N1),
    aggregate_all(sum(B), member(b(_, B, _, _), Bilans), N2),
    aggregate_all(sum(C), member(b(_, _, C, _), Bilans), NS),
    findall(E, ( member(b(_, _, _, Es), Bilans), member(E, Es) ), Ecartes),
    length(L1s, N),
    ( F2 == aucune -> P2 = null ; atom_string(F2, P2) ),
    atom_string(F1, P1), atom_string(Sortie, SortieS),
    R = _{passe_1: P1, passe_2: P2, sortie: SortieS, versions_rangs: Rangs, documents: N, codes_rang_1: N1, codes_rang_2: N2,
          codes_rang_2_sans_preuve_acceptee: NS, documents_sans_rang_2: Ecartes},
    setup_call_cleanup(open(Rapport, write, O, [encoding(utf8)]), ( json_write_dict(O, R, [width(80)]), nl(O) ), close(O)).

% --- La lecture : chaque ligne est contrôlée à la frontière ------------------------------------------------------------

% resumer_passe(+Passe, +Fichier, -Resumes) : un résumé par ligne ; la ligne elle-même n'est pas gardée en mémoire
resumer_passe(Passe, F, Rs) :-
    setup_call_cleanup(open(F, read, I, [encoding(utf8)]), lire_lignes(I, Passe, 1, Rs), close(I)),
    ( Rs == [] -> erreur(passe_vide(Passe, F)) ; true ).

% findall/3 rend la mémoire de la ligne après son résumé
lire_lignes(I, Passe, N, Rs) :-
    findall(X, lire_une(I, Passe, N, X), [X0]),
    (   X0 == fin -> Rs = []
    ;   Rs = [X0|Reste], N1 is N + 1, lire_lignes(I, Passe, N1, Reste)
    ).

lire_une(I, Passe, N, X) :-
    stream_property(I, position(Pos)),
    read_line_to_string(I, S),
    (   S == end_of_file -> X = fin
    ;   ligne(Passe, N, S, L), resume(Pos, L, X)
    ).

ligne(Passe, N, S, L) :-
    (   catch(atom_json_dict(S, L, []), error(syntax_error(_), _), fail), is_dict(L) -> true
    ;   erreur(ligne_illisible(Passe, N))
    ),
    valider_sortie(L, Es),
    ( Es = [E|_] -> erreur(ligne_non_conforme(Passe, N, E)) ; true ),
    (   get_dict(protocole, L, "1.7"), get_dict(raisonneur, L, "noyau-0.4"), get_dict(versions, L, V), is_dict(V)
    ->  true
    ;   erreur(ligne_hors_protocole_1_7_du_noyau(Passe, N))
    ),
    ( get_dict(rangs, V, _) -> erreur(passe_deja_fusionnee(Passe, N)) ; true ).

% ce que les contrôles entre les passes lisent d'une ligne
resume(Pos, L, r{position: Pos, document: Id, hors_k: H, k: K, version: Version, filtree: Filtree, sans_erreur: SansErreur,
                 entrees: Entrees, non_rang_1: Non}) :-
    get_dict(document, L, Id),
    hors_k(L, H), k_de(L, K),
    get_dict(versions, L, V), get_dict(k, V, Version),
    ( get_dict(usages_filtres, L, _) -> Filtree = true ; Filtree = false ),
    ( get_dict(erreur, L, null) -> SansErreur = true ; SansErreur = false ),
    findall(Champ-X, ( member(Champ, [declarations, figure, lecture_genre, lecture_ancrage, lecture_strict, langues]),
                       entree(Champ, L, X) ), Entrees),
    codes_de(L, Cs),
    ( member(C, Cs), \+ rang(C, 1) -> get_dict(notation, C, Non) ; Non = aucun ).

% --- Les contrôles entre les passes ------------------------------------------------------------------------------------

controler(L1s, L2s) :-
    L1s = [Premiere|_], Ref = Premiere.hors_k,
    maplist(memes_reglages(passe_1, Ref), L1s),
    un_seul_k(passe_1, L1s),
    identifiants(passe_1, L1s, Ids1, Nuls1),
    maplist(codes_de_rang_1, L1s),
    (   L2s == aucune -> true
    ;   maplist(memes_reglages(passe_2, Ref), L2s),
        un_seul_k(passe_2, L2s),
        identifiants(passe_2, L2s, Ids2, Nuls2),
        (   Ids1 == Ids2, Nuls1 == Nuls2 -> true
        ;   ord_subtract(Ids1, Ids2, Seuls1), ord_subtract(Ids2, Ids1, Seuls2),
            erreur(corpus_different(seulement_passe_1(Seuls1), seulement_passe_2(Seuls2), sans_id(Nuls1, Nuls2)))
        ),
        maplist(non_filtree(passe_1), L1s),
        maplist(non_filtree(passe_2), L2s),
        maplist(meme_document(L2s), L1s)
    ).

% tout ce qui décrit le chemin hors K (la langue est par document : meme_document/2)
hors_k(L, H) :-
    get_dict(versions, L, V0),
    foldl(sans_cle, [k, k_mode, k_rangs, langues], V0, V),
    get_dict(qualification, L, Q), get_dict(protocole, L, P), get_dict(raisonneur, L, R),
    H = V.put(_{protocole: P, raisonneur: R, qualification: Q}).
sans_cle(K, D0, D) :- ( del_dict(K, D0, _, D1) -> D = D1 ; D = D0 ).

memes_reglages(Passe, Ref, Resume) :-
    H = Resume.hors_k,
    (   H == Ref -> true
    ;   dict_pairs(H, _, Ps), dict_pairs(Ref, _, Rs), pairs_keys(Ps, K1), pairs_keys(Rs, K2),
        append(K1, K2, Ks0), sort(Ks0, Ks),
        member(K, Ks), valeur(K, H, V), valeur(K, Ref, VRef), V \== VRef
    ->  erreur(passes_incompatibles(Passe, Resume.document, K, V, attendu(VRef)))
    ;   erreur(passes_incompatibles(Passe))
    ).
valeur(K, D, V) :- ( get_dict(K, D, V0) -> V = V0 ; V = absent ).

k_de(L, k(K, M, R)) :- get_dict(versions, L, V), valeur(k, V, K), valeur(k_mode, V, M), valeur(k_rangs, V, R).
un_seul_k(Passe, Ls) :-
    maplist([R, K]>>get_dict(k, R, K), Ls, Ks0), sort(Ks0, Ks),
    ( Ks = [_] -> true ; erreur(plusieurs_k_dans_une_passe(Passe, Ks)) ).
passe_de([R|_], K) :- get_dict(version, R, K).

% les identifiants (ordonnés, sans répétition : une répétition est une erreur) et le nombre de lignes sans identifiant (document null)
identifiants(Passe, Ls, Ids, Nuls) :-
    findall(Id, ( member(L, Ls), get_dict(document, L, Id), Id \== null ), Tous),
    msort(Tous, Tries),
    ( append(_, [X, Y|_], Tries), X == Y -> erreur(document_repete(Passe, X)) ; Ids = Tries ),
    length(Ls, N), length(Tous, M), Nuls is N - M.

non_filtree(Passe, R) :-
    ( get_dict(filtree, R, true) -> get_dict(document, R, Id), erreur(sortie_filtree_par_usages(Passe, Id)) ; true ).

% le résumé de la passe 2 du même document ; aucun pour une ligne sans identifiant (toujours en erreur)
jumelle(L2s, R1, R2) :-
    get_dict(document, R1, Id), Id \== null,
    member(R2, L2s), get_dict(document, R2, Id2), Id2 == Id, !.

meme_document(L2s, R1) :-
    (   jumelle(L2s, R1, R2), get_dict(sans_erreur, R1, true), get_dict(sans_erreur, R2, true)
    ->  get_dict(document, R1, Id), get_dict(entrees, R1, E1), get_dict(entrees, R2, E2),
        maplist(meme_entree(Id), E1, E2)
    ;   true
    ).
meme_entree(Id, Champ-V1, Champ-V2) :- ( V1 == V2 -> true ; erreur(document_different(Id, Champ, V1, V2)) ).
entree(declarations, L, V) :- !, valeur(declarations, L, V).
entree(figure, L, V) :- !, valeur(figure, L, V).
entree(langues, L, V) :- !, get_dict(versions, L, Vs), valeur(langues, Vs, V).
entree(Champ, L, V) :-
    atom_concat(lecture_, K, Champ),
    ( get_dict(lecture, L, Lec) -> valeur(K, Lec, V) ; V = absent ).

codes_de(L, Cs) :- ( get_dict(codes, L, Cs0), is_list(Cs0) -> Cs = Cs0 ; Cs = [] ).

codes_de_rang_1(R) :-
    (   get_dict(non_rang_1, R, aucun) -> true
    ;   erreur(passe_1_avec_code_de_rang_2(R.document, R.non_rang_1))
    ).
rang(C, R) :- get_dict(usage, C, U), get_dict(rang, U, R).

preuve_acceptee(C) :-
    get_dict(satisfaction, C, S), get_dict(preuves, S, Ps),
    member(P, Ps), get_dict(verificateur, P, "accepte"), !.

% --- La fusion ----------------------------------------------------------------------------------------------------------

% ecrire_la_fusion(+Passe1, +Passe2OuAucune, +Partiel, +Rangs, +Resumes1, +Resumes2, -Bilans) : une ligne écrite par ligne de la passe 1,
% dans l'ordre ; Bilans : par document, b(CodesDeRang1, CodesDeRang2, DontSansPreuveAcceptee, SansRang2)
ecrire_la_fusion(F1, F2, Partiel, Rangs, L1s, L2s, Bilans) :-
    setup_call_cleanup(
        ( open(F1, read, I1, [encoding(utf8)]), ( F2 == aucune -> I2 = aucune ; open(F2, read, I2, [encoding(utf8)]) ),
          open(Partiel, write, O, [encoding(utf8)]) ),
        maplist(fusionner_et_ecrire(I1, I2, O, Rangs, L2s), L1s, Bilans),
        ( close(O), close(I1), ( I2 == aucune -> true ; close(I2) ) )).

fusionner_et_ecrire(I1, I2, O, Rangs, L2s, R1, Bilan) :-
    findall(B, fusion_d_un_document(I1, I2, O, Rangs, L2s, R1, B), [Bilan]).

fusion_d_un_document(I1, I2, O, Rangs, L2s, R1, b(N1, N2, NS, Sans)) :-
    relire(I1, R1, L1),
    (   L2s \== aucune, jumelle(L2s, R1, R2) -> relire(I2, R2, L2) ; L2 = aucune ),
    fusionner_document(Rangs, I2, L1, L2, L, Sans),
    controler_fusion(L),
    codes_de(L, Cs),
    aggregate_all(count, ( member(C, Cs), rang(C, 1) ), N1),
    aggregate_all(count, ( member(C, Cs), rang(C, 2) ), N2),
    aggregate_all(count, ( member(C, Cs), rang(C, 2), \+ preuve_acceptee(C) ), NS),
    json_write_dict(O, L, [width(0)]), nl(O).

% la ligne déjà contrôlée, relue à sa position
relire(I, R, L) :-
    set_stream_position(I, R.position),
    read_line_to_string(I, S),
    atom_json_dict(S, L, []).

% fusionner_document(+Rangs, +FluxDePasse2, +LigneDePasse1, +LigneDePasse2, -Ligne, -SansRang2) : SansRang2 : [] ou [_{document, motifs}]
fusionner_document(Rangs, I2, L1, L2, L, Sans) :-
    get_dict(versions, L1, V),
    L0 = L1.put(versions, V.put(rangs, Rangs)),
    (   I2 == aucune -> L = L0, Sans = []
    ;   motifs(L1, L2, Motifs),
        (   Motifs == []
        ->  ( L2 == aucune -> erreur(ligne_sans_identifiant_ni_erreur) ; true ),
            ajouter_le_rang_2(L0, L2, L), Sans = []
        ;   get_dict(document, L1, Id), L = L0, Sans = [_{document: Id, motifs: Motifs}]
        )
    ).

% sans jumelle, la ligne est sans identifiant (document null : une ligne d'entrée illisible, en erreur)
motifs(L1, L2, Ms) :-
    findall(_{passe: P, motif: M}, ( member(P-L, ["passe_1"-L1, "passe_2"-L2]), L \== aucune, motif(L, M) ), Ms).
motif(L, M) :-
    (   \+ get_dict(erreur, L, null) -> M = "erreur"
    ;   \+ get_dict(interruption, L, null) -> M = "interrompu"
    ).

ajouter_le_rang_2(L0, L2, L) :-
    codes_de(L0, C1), codes_de(L2, C2),
    maplist([C, N]>>get_dict(notation, C, N), C1, N1),
    exclude(code_parmi(N1), C2, Ajout0),
    get_dict(document, L0, Id),
    maplist(de_rang_2(Id), Ajout0, Ajout),
    append(C1, Ajout, Codes),
    diagnostic_du_fusionne(L0.put(codes, Codes), L2, Ajout, L).
code_parmi(Notations, C) :- get_dict(notation, C, N), memberchk(N, Notations).

% E3 : un code absent de la passe 1 est de rang 2 (le rang est celui de la passe). S'il a une preuve acceptée, la passe 2 doit
% l'établir elle-même de rang 2 ; sinon la fusion écrit le rang (le calcul d'un passage unique donne 1 à un tel code)
de_rang_2(Id, C0, C) :-
    (   preuve_acceptee(C0)
    ->  (   rang(C0, 2) -> C = C0
        ;   get_dict(notation, C0, N), ( rang(C0, R) -> true ; R = absent ),
            erreur(code_absent_de_la_passe_1_sans_usage_rang_2(Id, N, R))
        )
    ;   get_dict(usage, C0, U), C = C0.put(usage, U.put(rang, 2))
    ).

% le document dit la complétude diagnostique de tous ses codes : les nécessaires interrompues des codes ajoutés s'y ajoutent
diagnostic_du_fusionne(L0, L2, Ajout, L) :-
    aggregate_all(count, ( member(C, Ajout), get_dict(complet_diagnostic, C, false) ), K),
    (   K =:= 0 -> L = L0
    ;   get_dict(interruption_diagnostique, L2, I2), get_dict(interruption_diagnostique, L0, I1),
        (   I1 == null -> N = K, C0 = I2.cause
        ;   N is I1.necessaires_interrompues + K, ( I2.cause == "delai" -> C0 = "delai" ; C0 = I1.cause )
        ),
        L = L0.put(_{complet_diagnostic: false, interruption_diagnostique: _{cause: C0, necessaires_interrompues: N}})
    ).

% le document fusionné, tel que le relira un client, passe le validateur 1.7
controler_fusion(L) :-
    with_output_to(string(S), ( current_output(O), json_write_dict(O, L, [width(0)]) )),
    atom_json_dict(S, L1, []),
    valider_sortie(L1, Es),
    ( Es = [E|_] -> get_dict(document, L, Id), erreur(fusion_non_conforme(Id, E)) ; true ).
