/*  Les comptes du pilote SEL, d'après la sortie de outils/sel/candidats_k.pl (spécification : sel_jeu/SPEC_OUTIL_CANDIDATS_K.md ; PROTOCOLE_SEL.md, § 4.4, L1) :

        swipl outils/sel/compter_candidats.pl OCCURRENCES.tsv CANDIDATS_DOSSIER SORTIE.json [--plafond N]

    OCCURRENCES.tsv : occurrences_candidates.tsv de l'étape 1 (colonnes occurrence, texte, langue, cat, lemme, …). Chaque occurrence est reliée à son triplet de mots_k.tsv
    (un triplet absent est une erreur : aucun compte amputé). Pour chaque occurrence, deux nombres de candidats :
        nœuds       les lignes de candidats_k.tsv du triplet (ce que K:sens/4 rend, sens ouverts et AAT compris) ;
        identifiants les identifiants de ressource distincts (le dédoublonnage de PROTOCOLE_SEL.md, § 4.3 / L2 : un synset sous un entier et sous ouvert(Id) compte une fois).
    Rien n'est exclu : le plafond (30 par défaut, L1) ne sert qu'à MESURER ce qu'il écarterait, par langue et par catégorie ; il est compté, jamais appliqué.
    Sortie : un JSON (comptes par langue et catégorie à 0, 1, 2 et plus ; distribution ; coût du plafond ; mots sans sens par statut de K).  */
:- initialization(main, main).
:- use_module(library(json)).
:- use_module(library(readutil)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(aggregate)).
:- use_module(library(assoc)).
:- encoding(utf8).

main :-
    set_stream(user_error, encoding(utf8)),
    current_prolog_flag(argv, Argv),
    catch(executer(Argv), error(E, _), ( format(user_error, "compter_candidats : erreur : ~q~n", [E]), halt(2) )).

refus(T) :- throw(error(T, _)).

executer(Argv) :-
    (   Argv = [Occ, Dossier, Sortie|Opts] -> true ; refus(usage_incorrect('swipl compter_candidats.pl OCCURRENCES.tsv CANDIDATS_DOSSIER SORTIE.json [--plafond N]')) ),
    (   Opts == [] -> Plafond = 30
    ;   Opts = ['--plafond', P], atom_number(P, Plafond), integer(Plafond), Plafond >= 1 -> true
    ;   refus(usage_incorrect(Opts)) ),
    (   exists_file(Sortie) -> refus(sortie_existante(Sortie)) ; true ),
    tsv(Occ, OccL), directory_file_path(Dossier, 'candidats_k.tsv', FC), tsv(FC, CandL), directory_file_path(Dossier, 'mots_k.tsv', FM), tsv(FM, MotsL),
    colonnes(Occ, OccL, [occurrence, langue, cat, lemme], Os),
    colonnes(FC, CandL, [langue, cat, lemme, identifiant, nature], Cs),
    colonnes(FM, MotsL, [langue, cat, lemme, n_sens, statut], Ms),
    triplets_ident(Cs, Idents), triplets_mots(Ms, Mots),
    findall(occ(L, C, Nn, Ni, St, Nat),
            ( member([_, L, C, W], Os), ( get_assoc(t(L, C, W), Mots, m(Nn, St)) -> true ; refus(triplet_absent_de_mots_k(L, C, W)) ),
              ( get_assoc(t(L, C, W), Idents, Is) -> sort(Is, IsU), length(IsU, Ni), natures(IsU, Nat) ; Ni = 0, Nat = [] ) ),
            Occs),
    (   Occs == [] -> refus(aucune_occurrence) ; true ),
    length(Occs, NOcc),
    findall(L, member(occ(L, _, _, _, _, _), Occs), Ls0), sort(Ls0, Langues),
    findall(C, member(occ(_, C, _, _, _, _), Occs), Cs0), sort(Cs0, Cats),
    strates(Langues, Cats, Strates),
    maplist(compter_strate(Occs, Plafond), Strates, Comptes),
    json_write_fichier(Sortie, _{ occurrences: NOcc, plafond: Plafond, occurrences_csv: Occ, candidats_dossier: Dossier,
                                  methode: "nœuds = lignes de K:sens/4 ; identifiants = identifiants de ressource distincts (L2) ; aucune occurrence exclue, le plafond est mesuré seulement",
                                  strates: Comptes }),
    format("~d occurrences : ~w~n", [NOcc, Sortie]).

% les strates : toutes (langue, cat), chaque langue (toutes cat), chaque cat (toutes langues), et l'ensemble
strates(Ls, Cs, Strates) :-
    findall(L-C, ( member(L, Ls), member(C, Cs) ), A),
    findall(L-toutes, member(L, Ls), B), findall(toutes-C, member(C, Cs), Cc),
    append([A, B, Cc, [toutes-toutes]], Strates).

compter_strate(Occs, Plafond, L-C, Dict) :-
    include(dans(L, C), Occs, Es), length(Es, N),
    atom_string(L, LS), atom_string(C, CS),
    (   N =:= 0 -> Dict = _{langue: LS, cat: CS, occurrences: 0}
    ;   findall(Ni, member(occ(_, _, _, Ni, _, _), Es), Nis), findall(Nn, member(occ(_, _, Nn, _, _, _), Es), Nns),
        partie(Es, Nis, Plafond, Dict0),
        distribution(Nis, DistI), distribution(Nns, DistN), classes(Nis, Plafond, Classes), classes_noeuds(Nns, Plafond, ClassesN),
        statuts_zero(Es, SZ), natures_plafond(Es, Plafond, NP), resume(Nis, ResI), resume(Nns, ResN),
        Dict = Dict0.put(_{langue: LS, cat: CS, occurrences: N, distribution_identifiants: DistI, distribution_noeuds: DistN,
                           classes_identifiants: Classes, classes_noeuds: ClassesN, statuts_des_occurrences_a_0: SZ,
                           resume_identifiants: ResI, resume_noeuds: ResN, natures_des_candidats_des_occurrences_au_dessus_du_plafond: NP}) ).

dans(L, C, occ(L1, C1, _, _, _, _)) :- ( L == toutes ; L == L1 ), ( C == toutes ; C == C1 ).

% 0, 1, 2 et plus (identifiants) ; 2 et plus de nœuds ; le plafond : > Plafond identifiants, et sa part des occurrences à 2 et plus (la population éligible avant plafond)
partie(Es, Nis, Plafond, _{a_0: A0, a_1: A1, a_2_et_plus: A2, a_2_et_plus_noeuds: A2n,
                              plafond: _{valeur: Plafond, occurrences_au_dessus_identifiants: Hi, part_des_occurrences: PartI, part_des_occurrences_a_2_et_plus: PartI2,
                                         occurrences_au_dessus_noeuds: Hn, part_des_occurrences_noeuds: PartN, part_des_occurrences_a_2_et_plus_noeuds: PartN2,
                                         eligibles_2_a_plafond_identifiants: El}}) :-
    length(Nis, N),
    aggregate_all(count, member(0, Nis), A0), aggregate_all(count, member(1, Nis), A1), aggregate_all(count, ( member(X, Nis), X >= 2 ), A2),
    aggregate_all(count, ( member(occ(_, _, Nn, _, _, _), Es), Nn >= 2 ), A2n),
    aggregate_all(count, ( member(X, Nis), X > Plafond ), Hi),
    aggregate_all(count, ( member(occ(_, _, Nn, _, _, _), Es), Nn > Plafond ), Hn),
    aggregate_all(count, ( member(X, Nis), X >= 2, X =< Plafond ), El),
    part(Hi, N, PartI), part(Hi, A2, PartI2), part(Hn, N, PartN), part(Hn, A2n, PartN2).

part(_, 0, null) :- !.
part(A, B, P) :- P is A / B.

distribution(Ns, Dict) :-
    msort(Ns, S), clumped_l(S, Ps),
    findall(KS-V, ( member(N-V, Ps), format(atom(KS), "~d", [N]) ), Kv), dict_pairs(Dict, d, Kv).
clumped_l([], []).
clumped_l([X|Xs], [X-N|Ps]) :- take_same(X, Xs, 1, N, Rest), clumped_l(Rest, Ps).
take_same(X, [X|Xs], N0, N, R) :- !, N1 is N0 + 1, take_same(X, Xs, N1, N, R).
take_same(_, R, N, N, R).

% les classes de PROTOCOLE_SEL.md, § 4.4 / § 9 : 2-3, 4-9, 10-plafond, au-delà du plafond
classes(Nis, Plafond, _{'0': C0, '1': C1, '2-3': C23, '4-9': C49, '10-plafond': C10, 'au_dela_du_plafond': Cp}) :-
    aggregate_all(count, member(0, Nis), C0), aggregate_all(count, member(1, Nis), C1),
    aggregate_all(count, ( member(X, Nis), X >= 2, X =< 3 ), C23), aggregate_all(count, ( member(X, Nis), X >= 4, X =< 9 ), C49),
    aggregate_all(count, ( member(X, Nis), X >= 10, X =< Plafond ), C10), aggregate_all(count, ( member(X, Nis), X > Plafond ), Cp).
classes_noeuds(Nns, Plafond, D) :- classes(Nns, Plafond, D).

resume(Ns, _{min: Min, mediane: Med, moyenne: Moy, maximum: Max, p90: P90, p99: P99}) :-
    msort(Ns, S), length(S, N), S = [Min|_], last(S, Max), sum_list(S, Sum), Moy is Sum / N,
    quantile(S, N, 0.5, Med), quantile(S, N, 0.9, P90), quantile(S, N, 0.99, P99).
quantile(S, N, Q, V) :- I is max(1, ceiling(Q * N)), nth1(I, S, V).

statuts_zero(Es, Dict) :-
    findall(St, member(occ(_, _, 0, _, St, _), Es), Ss0), msort(Ss0, Ss), clumped_l(Ss, Ps),
    findall(St-V, member(St-V, Ps), Kv), dict_pairs(Dict, s, Kv).

% parmi les occurrences au-dessus du plafond (identifiants) : combien de candidats de chaque nature (nombre de candidats distincts, toutes ces occurrences)
natures_plafond(Es, Plafond, Dict) :-
    findall(Nat, ( member(occ(_, _, _, Ni, _, Nats), Es), Ni > Plafond, member(Nat, Nats) ), Ns0), msort(Ns0, Ns), clumped_l(Ns, Ps),
    findall(N-V, member(N-V, Ps), Kv), dict_pairs(Dict, n, Kv).

% --- la lecture ---------------------------------------------------------------------------------------------------------------------------------
tsv(F, Lignes) :-
    (   exists_file(F) -> true ; refus(fichier_introuvable(F)) ),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), read_string(S, _, T), close(S)),
    split_string(T, "\n", "", Ls0), ( append(Ls, [""], Ls0) -> true ; refus(fichier_sans_fin_de_ligne(F)) ),
    maplist([L, Cs]>>split_string(L, "\t", "", Cs), Ls, Lignes).

% les valeurs sont des ATOMES (lemmes compris : jamais convertis en nombres) ; seule la colonne n_sens est lue comme un entier.
% Une ligne trop courte est un refus nommé ligne_trop_courte(Fichier, NumeroDeLigne) (l'en-tête est la ligne 1) : aucun compte amputé en silence.
colonnes(Fichier, Lignes0, Noms, Res) :-
    (   Lignes0 = [Entete|Lignes] -> true ; refus(fichier_vide(Fichier)) ),
    maplist(index_dans(Entete), Noms, Is),
    foldl(ligne_colonnes(Fichier, Noms, Is), Lignes, 2-Res0, _-[]),
    Res = Res0.
ligne_colonnes(Fichier, Noms, Is, L, N0-[Vs|T], N-T) :-
    N is N0 + 1,
    length(L, Long), max_list(Is, Max),
    (   Long >= Max -> true ; refus(ligne_trop_courte(Fichier, N0)) ),
    maplist(valeur_colonne(L), Noms, Is, Vs).
valeur_colonne(L, Nom, I, V) :-
    nth1(I, L, V0),
    (   Nom == n_sens -> ( number_string(V, V0), integer(V) -> true ; refus(n_sens_non_entier(V0)) )
    ;   atom_string(V, V0) ).
index_dans(Entete, Nom, I) :- atom_string(Nom, S), ( nth1(I, Entete, S) -> true ; refus(colonne_absente(Nom)) ).

triplets_ident(Cs, Assoc) :-
    findall(t(L, C, W)-Id, member([L, C, W, Id, _], Cs), Ps0), keysort(Ps0, Ps), group_pairs_by_key(Ps, Gs), list_to_assoc(Gs, Assoc).
% la nature d'un identifiant : wordnet (wn30:…), aat, ouvert_* selon candidats_k.tsv : les natures sont lues par triplet ci-dessous
triplets_mots(Ms, Assoc) :-
    findall(t(L, C, W)-m(N, St), member([L, C, W, N, St], Ms), Ps), list_to_assoc(Ps, Assoc).

% natures des identifiants distincts d'un triplet : par le préfixe de l'identifiant
natures(Ids, Nats) :- maplist(nature_id, Ids, Nats).
nature_id(Id, N) :- atom_concat('aat:', _, Id), !, N = aat.
nature_id(Id, N) :- atom_concat('wn30:', _, Id), !, N = wordnet.
nature_id(Id, N) :- atom_concat('http://kaiko.getalp.org/dbnary/', _, Id), !, N = dbnary.
nature_id(_, autre).

json_write_fichier(F, Dict) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), ( json_write_dict(S, Dict, [width(100)]), nl(S) ), close(S)).
