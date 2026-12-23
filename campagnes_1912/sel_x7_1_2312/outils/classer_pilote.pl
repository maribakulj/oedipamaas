/*  Le classement des sens candidats des pilotes SEL, pour le diagnostic X7.1 (spécification : docs/mesures/SEL_X7_1_DIAGNOSTIC.md, § 2 et § 6).

        swipl classer_pilote.pl --depot=DIR --base=DIR --sortie=FICHIER CLE.tsv...

    Script de campagne, rangé avec ses données hors du dépôt : il appelle preference:cle_candidat/4, que
    docs/POLITIQUE_PREFERENCE.md (§ 4.2, un seul point d'appel) réserve, dans le code du dépôt, au noyau.

    --depot    racine du dépôt oedipamaas (obligatoire, sans défaut) : DIR/oedipamaas/socle/preference.pl est chargé ; le
               manifeste inscrit le commit de ce dépôt et son état (propre | modifie, d'après git status --porcelain).
    --base     dossier de la base qui contient l'index des rangs de sens (rangs_sens.pl et son empreinte), préparé par
               preference:preparer_politique(rang_traduction_cumule, DIR, _) : l'index refusé par le code chargé est une erreur ;
               un index servi par dérogation (OEDIPAMAAS_INDEX_PERIME) est refusé aussi.
    CLE.tsv    une ligne par couple (occurrence, sens) ; colonnes lues : occurrence, sens, langue (fr|en), cat (n|a|v|r), lemme,
               noeud_k (le nœud K en write_canonical, lu comme un terme), fondement (attestee | postulat | hypothese:…).
               Les autres colonnes sont ignorées.

    Trois ordres totaux, projetés sur l'occurrence (§ 2), L n'étant pas simulé :
        B2    (clé, ordre standard du nœud) ; la clé est celle de preference:cle_candidat/4 pour un candidat à chemin(W, [S0]),
              sans hypothèse et avec L = 0 ;
        B2-f  (fondement 0/1, clé, ordre standard du nœud), 0 si attesté, 1 sinon (indicatif) ;
        B3    l'ordre standard du nœud.

    Sorties : FICHIER (TSV, dans l'ordre des lignes d'entrée), MANIFESTE.json et SHA256SUMS dans le même dossier. Aucune des trois
    ne doit exister. Aucune exception n'est rattrapée : toute anomalie arrête l'outil.  */
:- initialization(main, main).
:- use_module(library(json)).
:- use_module(library(crypto)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(aggregate)).
:- use_module(library(error)).
:- encoding(utf8).

colonnes_sortie([occurrence, sens, langue, cat, lemme, noeud_k, fondement, cle_b2, rang_b2, rang_b2f, rang_b3,
                 tete_b2, tete_b2f, tete_b3, groupe_tete_b2, taille_groupe_tete_b2]).

main(Argv) :-
    set_stream(user_output, encoding(utf8)), set_stream(user_error, encoding(utf8)),
    arguments(Argv, Depot, Base, Sortie, Cles),
    charger_moteur(Depot),
    sorties_neuves(Sortie, FManifeste, FSommes),
    maplist(lire_cle, Cles, Entrees, Listes), append(Listes, Couples),
    controler_couples(Couples),
    controler_registre,
    preparer_politique(rang_traduction_cumule, Base, Description),
    must_be(dict, Description.index),
    (   get_dict(perime, Description.index, Marque)
    ->  throw(error(permission_error(servir, index_perime, Marque), context(classer_pilote, 'aucune dérogation')))
    ;   true
    ),
    directory_file_path(Base, 'rangs_sens.pl', FIndex), sha256(FIndex, ShaIndex),
    code_du_depot(Depot, Code),
    classer(Couples, Lignes),
    comptes(Lignes, Comptes),
    % tout ce qui peut échouer est calculé avant la première écriture
    file_directory_name(Sortie, Dossier), make_directory_path(Dossier),
    ecrire_tsv(Sortie, Lignes),
    sha256(Sortie, ShaSortie),
    length(Lignes, NL),
    get_time(T), format_time(string(Date), '%FT%T%:z', T),
    current_prolog_flag(version, Version),
    Manifeste = _{ specification: "docs/mesures/SEL_X7_1_DIAGNOSTIC.md",
                   code: Code,
                   entrees: Entrees,
                   index: _{chemin: FIndex, sha256: ShaIndex},
                   preparer_politique: Description,
                   sortie: _{chemin: Sortie, sha256: ShaSortie, lignes: NL},
                   comptes: Comptes,
                   swi_prolog: Version,
                   date: Date },
    setup_call_cleanup(open(FManifeste, write, S, [encoding(utf8), newline(posix)]),
                       ( json_write_dict(S, Manifeste, [width(0)]), nl(S) ), close(S)),
    ecrire_sommes(FSommes, [Sortie, FManifeste]),
    format("~d couples : ~w~n", [NL, Sortie]),
    atom_json_dict(Texte, Comptes, [width(0)]),
    format("~w~n", [Texte]).

% --- les arguments ----------------------------------------------------------------------------------------------------------------
arguments(Argv, Depot, Base, Sortie, Cles) :-
    partition([A]>>sub_atom(A, 0, _, _, '--'), Argv, Options, Fichiers),
    maplist(option_nommee, Options, Paires),
    (   msort(Paires, [base-Base0, depot-Depot0, sortie-Sortie0]), Depot0 \== '', Base0 \== '', Sortie0 \== '', Fichiers = [_|_]
    ->  true
    ;   throw(error(syntax_error(usage_incorrect(Argv)),
                    context(classer_pilote, 'swipl classer_pilote.pl --depot=DIR --base=DIR --sortie=FICHIER CLE.tsv...')))
    ),
    absolute_file_name(Depot0, Depot, [file_type(directory), access(read)]),
    absolute_file_name(Base0, Base, [file_type(directory), access(read)]),
    absolute_file_name(Sortie0, Sortie),
    maplist([F, A]>>absolute_file_name(F, A, [access(read)]), Fichiers, Cles),
    (   sort(Cles, U), length(U, N), length(Cles, N) -> true ; domain_error(fichiers_cle_distincts, Cles) ).

option_nommee(A, Nom-Valeur) :-
    member(Nom, [depot, base, sortie]), atomic_list_concat(['--', Nom, '='], Prefixe), atom_concat(Prefixe, Valeur, A), !.
option_nommee(A, _) :- domain_error(option_de_classer_pilote, A).

% le module preference du dépôt donné, et de lui seul
charger_moteur(Depot) :-
    directory_file_path(Depot, 'oedipamaas/socle/preference.pl', Fichier0),
    absolute_file_name(Fichier0, Fichier, [access(read)]),
    use_module(Fichier, [controler_registre/0, preparer_politique/3, cle_candidat/4]).

sorties_neuves(Sortie, FManifeste, FSommes) :-
    file_directory_name(Sortie, Dossier),
    directory_file_path(Dossier, 'MANIFESTE.json', FManifeste),
    directory_file_path(Dossier, 'SHA256SUMS', FSommes),
    (   member(F, [Sortie, FManifeste, FSommes]), ( exists_file(F) ; exists_directory(F) )
    ->  permission_error(ecraser, fichier_de_sortie, F)
    ;   true
    ).

% --- l'entrée ---------------------------------------------------------------------------------------------------------------------
% c(Occurrence, Sens, Langue, Cat, Lemme, TexteDuNoeud, Noeud, Fondement01)
lire_cle(Fichier, _{chemin: Fichier, sha256: Sha, couples: NC, occurrences: NO}, Couples) :-
    sha256(Fichier, Sha),
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), read_string(S, _, Texte), close(S)),
    split_string(Texte, "\n", "", Lignes0),
    (   append(Lignes1, [""], Lignes0) -> true ; domain_error(tsv_avec_fin_de_ligne, Fichier) ),
    (   Lignes1 = [Entete|Lignes], Lignes \== [] -> true ; domain_error(tsv_non_vide, Fichier) ),
    split_string(Entete, "\t", "", Noms0), maplist([S0, A]>>atom_string(A, S0), Noms0, Noms),
    (   is_set(Noms) -> true ; domain_error(en_tete_sans_doublon, Fichier-Noms) ),
    maplist(position(Fichier, Noms), [occurrence, sens, langue, cat, lemme, noeud_k, fondement], Positions),
    length(Noms, NN),
    foldl(lire_ligne(Fichier, NN, Positions), Lignes, Couples, 2, _),
    length(Couples, NC),
    findall(O, member(c(O, _, _, _, _, _, _, _), Couples), Os0), sort(Os0, Os), length(Os, NO).

position(Fichier, Noms, Nom, I) :-
    (   nth1(I, Noms, Nom) -> true ; existence_error(colonne, Fichier-Nom) ).

lire_ligne(Fichier, NN, Positions, Ligne, c(Occ, Sens, Langue, Cat, Lemme, TexteNoeud, Noeud, F01), N, N1) :-
    N1 is N + 1,
    split_string(Ligne, "\t", "", Champs),
    (   length(Champs, NN) -> true ; domain_error(nombre_de_champs(NN), Fichier-ligne(N)) ),
    maplist(champ(Champs), Positions, Valeurs),
    (   member("", Valeurs) -> domain_error(champ_non_vide, Fichier-ligne(N)) ; true ),
    Valeurs = [OccS, SensS, LangueS, CatS, LemmeS, TexteNoeud, FondS],
    maplist([S, A]>>atom_string(A, S), [OccS, SensS, LangueS, CatS, LemmeS], [Occ, Sens, Langue, Cat, Lemme]),
    must_be(oneof([fr, en]), Langue),
    must_be(oneof([n, a, v, r]), Cat),
    term_string(Noeud, TexteNoeud),
    must_be(ground, Noeud),
    fondement_01(FondS, F01).

champ(Champs, I, V) :- nth1(I, Champs, V).

fondement_01("attestee", 0) :- !.
fondement_01("postulat", 1) :- !.
fondement_01(S, 1) :- string_concat("hypothese:", Nature, S), Nature \== "", !.
fondement_01(S, _) :- domain_error(fondement, S).

% un couple est unique ; une occurrence a une seule langue, catégorie et un seul lemme ; ses nœuds sont distincts (ordres totaux)
controler_couples(Couples) :-
    (   Couples == [] -> domain_error(ensemble_de_couples_non_vide, Couples) ; true ),
    findall(O-S, member(c(O, S, _, _, _, _, _, _), Couples), OS), sans_doublon(couple, OS),
    findall(O-N, member(c(O, _, _, _, _, _, N, _), Couples), ON), sans_doublon(noeud_par_occurrence, ON),
    findall(O-t(L, C, W), member(c(O, _, L, C, W, _, _, _), Couples), OT0), sort(OT0, OT),
    pairs_keys(OT, Os), sans_doublon(occurrence_a_un_seul_triplet, Os).

sans_doublon(Quoi, Liste) :-
    msort(Liste, Triee),
    (   append(_, [X, Y|_], Triee), X == Y -> domain_error(sans_doublon(Quoi), X) ; true ).

% --- le classement ----------------------------------------------------------------------------------------------------------------
% l(Couple, Cle, RangB2, RangB2f, RangB3, GroupeTete, TailleGroupe), dans l'ordre des couples lus
classer(Couples, Lignes) :-
    maplist(cle_du_couple, Couples, Paires),
    findall(O-P, ( member(P, Paires), P = c(O, _, _, _, _, _, _, _)-_ ), OP0),
    keysort(OP0, OP), group_pairs_by_key(OP, Groupes),
    maplist(classer_occurrence, Groupes, ParOccurrence),
    append(ParOccurrence, Classees0), list_to_assoc(Classees0, Assoc),
    maplist(ligne_du_couple(Assoc), Paires, Lignes),
    length(Couples, N), length(Lignes, N).

ligne_du_couple(Assoc, c(O, S, _, _, _, _, _, _)-_, Ligne) :- get_assoc(O-S, Assoc, Ligne).

cle_du_couple(Couple, Couple-Cle) :-
    Couple = c(_, _, Langue, Cat, Lemme, _, Noeud, _),
    atome_de_categorie(Cat, Noeud, Atome),
    cle_candidat(rang_traduction_cumule, ctx(Langue, Langue), candidat(Atome, appui(_, _, _, chemin(Lemme, [Noeud])), [], 0), Cle).

atome_de_categorie(n, S0, type(x, S0)).
atome_de_categorie(a, S0, propriete(x, S0)).
atome_de_categorie(v, S0, evenement(x, S0)).
atome_de_categorie(r, S0, relation(S0, x, y)).

classer_occurrence(_-Paires, Lignes) :-
    findall(k(Cle, N)-S, member(c(_, S, _, _, _, _, N, _)-Cle, Paires), B2),
    findall(k(F, Cle, N)-S, member(c(_, S, _, _, _, _, N, F)-Cle, Paires), B2f),
    findall(N-S, member(c(_, S, _, _, _, _, N, _)-_, Paires), B3),
    rangs(B2, R2), rangs(B2f, R2f), rangs(B3, R3),
    keysort(B2, [k(CleTete, _)-_|_]),
    aggregate_all(count, ( member(_-Cle, Paires), Cle == CleTete ), Taille),
    findall((O-S)-l(C, Cle, I2, I2f, I3, Groupe, Taille),
            ( member(C-Cle, Paires), C = c(O, S, _, _, _, _, _, _),
              memberchk(S-I2, R2), memberchk(S-I2f, R2f), memberchk(S-I3, R3),
              ( Cle == CleTete -> Groupe = oui ; Groupe = non ) ),
            Lignes).

% les rangs 1..n des sens, d'après leurs clés d'ordre (distinctes : les nœuds d'une occurrence le sont)
rangs(Cles, SensRangs) :-
    keysort(Cles, Triees), pairs_values(Triees, Sens),
    findall(S-I, nth1(I, Sens, S), SensRangs).

tete(1, oui) :- !.
tete(_, non).

% --- les comptes ------------------------------------------------------------------------------------------------------------------
comptes(Lignes, _{couples: NC, occurrences: NO, par_langue: ParLangue}) :-
    length(Lignes, NC),
    findall(O, member(l(c(O, _, _, _, _, _, _, _), _, _, _, _, _, _), Lignes), Os0), sort(Os0, Os), length(Os, NO),
    findall(L, member(l(c(_, _, L, _, _, _, _, _), _, _, _, _, _, _), Lignes), Ls0), sort(Ls0, Langues),
    maplist(comptes_langue(Lignes), Langues, Paires),
    dict_pairs(ParLangue, langues, Paires).

comptes_langue(Lignes, L, L-_{couples: NC, occurrences: NO, couples_r_1_0: N10, part_couples_r_1_0: Part,
                               distribution_taille_groupe_tete_b2: Distribution,
                               occurrences_tete_b2_differente_de_tete_b3: ND}) :-
    include(de_la_langue(L), Lignes, DeL),
    length(DeL, NC),
    aggregate_all(count, ( member(l(_, Cle, _, _, _, _, _), DeL), Cle == r(1, 0) ), N10),
    Part is N10 / NC,
    findall(T, member(l(_, _, 1, _, _, _, T), DeL), Tailles0), msort(Tailles0, Tailles),
    length(Tailles, NO),
    clumped(Tailles, Comptees),
    findall(K-V, ( member(T-V, Comptees), atom_number(K, T) ), KV), dict_pairs(Distribution, tailles, KV),
    % la tête B2 diffère de la tête B3 quand le sens de rang B2 1 n'est pas de rang B3 1
    aggregate_all(count, ( member(l(_, _, 1, _, I3, _, _), DeL), I3 =\= 1 ), ND).

de_la_langue(L, l(c(_, _, L1, _, _, _, _, _), _, _, _, _, _, _)) :- L1 == L.

% --- les sorties ------------------------------------------------------------------------------------------------------------------
ecrire_tsv(Fichier, Lignes) :-
    colonnes_sortie(Colonnes),
    setup_call_cleanup(
        open(Fichier, write, S, [encoding(utf8), newline(posix)]),
        ( atomic_list_concat(Colonnes, '\t', Entete), format(S, "~w~n", [Entete]),
          maplist(ecrire_ligne(S), Lignes) ),
        close(S)).

ecrire_ligne(S, l(c(O, Sens, L, Cat, W, TexteNoeud, _, F), Cle, I2, I2f, I3, Groupe, Taille)) :-
    tete(I2, T2), tete(I2f, T2f), tete(I3, T3),
    with_output_to(string(CleS), write_canonical(Cle)),
    Champs = [O, Sens, L, Cat, W, TexteNoeud, F, CleS, I2, I2f, I3, T2, T2f, T3, Groupe, Taille],
    atomic_list_concat(Champs, '\t', Ligne),
    format(S, "~w~n", [Ligne]).

ecrire_sommes(Fichier, Fichiers) :-
    setup_call_cleanup(
        open(Fichier, write, S, [encoding(utf8), newline(posix)]),
        forall(member(F, Fichiers), ( sha256(F, H), file_base_name(F, B), format(S, "~w  ~w~n", [H, B]) )),
        close(S)).

sha256(Fichier, Sha) :- crypto_file_hash(Fichier, Sha, [algorithm(sha256), encoding(octet)]).

% le commit et l'état du dépôt chargé, le fichier de l'outil et son empreinte ; git en échec est une erreur
code_du_depot(Depot, _{depot: Depot, commit: Commit, etat_depot: Etat, outil: Outil, sha256_outil: Sha}) :-
    source_file(code_du_depot(_, _), Outil), !,
    sha256(Outil, Sha),
    git(Depot, ['rev-parse', 'HEAD'], Commit),
    git(Depot, ['status', '--porcelain'], Statut),
    ( Statut == "" -> Etat = propre ; Etat = modifie ).

git(Dossier, Args, Sortie) :-
    setup_call_cleanup(
        process_create(path(git), ['-C', Dossier|Args], [stdout(pipe(O)), process(Pid)]),
        read_string(O, _, S0),
        close(O)),
    process_wait(Pid, Statut),
    (   Statut == exit(0) -> true ; throw(error(process_error(git, Statut), context(classer_pilote, Args))) ),
    split_string(S0, "", " \n", [Sortie]).
