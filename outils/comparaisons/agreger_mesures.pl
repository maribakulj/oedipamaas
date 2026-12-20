/*  Agrégation des mesures de performance (§ 4.8 du protocole du banc comparatif ; docs/MESURE_ETAPES.md).

        swipl outils/comparaisons/agreger_mesures.pl DOSSIER

    DOSSIER est celui que outils/comparaisons/mesurer_performances.sh a rempli (notice : MESURER_PERFORMANCES.md) :
      parametres.json            entree (le JSONL des textes), repetitions, machine, tarif et precision (facultatifs)
      serie_rN/                  la série de la répétition N : s.jsonl, s.mesures_etapes.jsonl, time.txt (/usr/bin/time -v)
      par_P/rN/proc_I/           P processus sur des tranches du même lot : mêmes fichiers ; par_P/rN/mur.txt (secondes)
      qlf_absent/                un lot sur une copie de la base sans requetes_index.qlf (régénéré au chargement)
      variantes/NOM_rN.jsonl     sorties de mesurer_variantes_codage.pl (NOM : indexe, exhaustif, memo_non)
      construction/NOM.time.txt  la construction chronométrée (base, k) ; construction/NOM.tailles.txt : « octets chemin »
    Écrit DOSSIER/rapport.json et DOSSIER/tableau.md. Ce qui n'a pas été mesuré est écrit « non_mesure » avec sa raison : aucun
    repli, aucune valeur inventée ; des fichiers incohérents lèvent une erreur.
    Le temps CPU d'un document est celui de son enregistrement « document » (lecteur, noyau, sélection, hors étapes) PLUS sa part de
    l'analyseur (cpu_prolog_s + cpu_enfants_s du lot de sa langue, divisé par le nombre de ses textes) ; de même pour le temps de mur.
    Un document interrompu (interruption, erreur) est compté à part et n'entre dans aucune médiane. Les médianes sont celles des
    répétitions de la médiane (ou du centile) de chaque répétition, avec leur étendue (minimum, maximum).
    Lecture en flux : s.jsonl (la sortie du moteur, plusieurs centaines de Mo pour 400 documents) est lu une ligne à la fois ; de chaque
    ligne on ne garde que ce que l'agrégation emploie (document, erreur, interruption, comptes de codes justifiés, établis, exploitables,
    classes d'usage), jamais les preuves. La comparaison série/parallèle compare, ligne à ligne, des empreintes (SHA-256 de la ligne
    sans couts_ms) sans garder les lignes. Les grandeurs et leurs définitions sont inchangées.
    On peut ne relancer que l'agrégation sur un dossier de mesures existant : swipl agreger_mesures.pl DOSSIER (ou, par le shell,
    mesurer_performances.sh --agreger-seulement DOSSIER).  */
:- if(\+ current_prolog_flag(agreger_mesures_sans_main, true)).    % le drapeau : charger le fichier sans lancer main (tests plunit)
:- initialization(main, main).
:- endif.
:- use_module(library(json)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(aggregate)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(pairs)).
:- use_module(library(error)).
:- use_module(library(assoc)).
:- use_module(library(sha)).
:- encoding(utf8).

main([Dossier0]) :- !,
    atom_string(Dossier, Dossier0),
    ( exists_directory(Dossier) -> true ; existence_error(directory, Dossier) ),
    lire_json(Dossier, 'parametres.json', Par),
    repetitions(Dossier, Reps),
    ( Reps == [] -> existence_error(serie, 'serie_r1') ; true ),
    maplist(serie(Dossier, Par), Reps, Series),
    section_temps(Series, Temps),
    section_etapes(Series, Etapes),
    section_debit(Series, Debit),
    section_memoire(Series, Memoire),
    section_compilation(Dossier, Compilation),
    section_parallele(Dossier, Series, Parallele),
    section_qlf(Dossier, Series, Qlf),
    section_variantes(Dossier, Variantes),
    section_rendement(Series, Par, Rendement),
    Rapport = _{machine: Par.machine, entree: Par.entree, repetitions: Par.repetitions, temps_par_document: Temps, debit_en_lot: Debit,
                memoire: Memoire, compilation_initiale: Compilation, cout_par_etape: Etapes, parallelisation: Parallele,
                qlf_contre_sources: Qlf, indexation_et_caches: Variantes, rendement_et_cout: Rendement},
    directory_file_path(Dossier, 'rapport.json', FR),
    setup_call_cleanup(open(FR, write, S, [encoding(utf8)]), json_write_dict(S, Rapport, [width(100)]), close(S)),
    directory_file_path(Dossier, 'tableau.md', FT),
    setup_call_cleanup(open(FT, write, S2, [encoding(utf8)]), tableau(S2, Rapport), close(S2)),
    format("rapport : ~w~ntableau : ~w~n", [FR, FT]).
main(_) :- format(user_error, "usage : swipl agreger_mesures.pl DOSSIER~n", []), halt(2).

% --- lecture ------------------------------------------------------------------------------------------------------------------

lire_json(Dossier, Nom, D) :-
    directory_file_path(Dossier, Nom, F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, D), close(S)).
lire_lignes_json(F, Ds) :-
    ( exists_file(F) -> true ; existence_error(file, F) ),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lignes(S, Ds), close(S)).
lignes(S, Ds) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> Ds = []
    ;   split_string(L, "", " \t", [""]) -> lignes(S, Ds)
    ;   atom_json_dict(L, D, []), Ds = [D|R], lignes(S, R)
    ).
% Lecture en flux, pour les fichiers volumineux : Pred(+Dict, +Acc0, -Acc) est appelé sur chaque ligne JSON non vide, l'une après
% l'autre ; seul l'accumulateur survit. Un échec de Pred lève une erreur (aucun échec masqué).
flux_json(F, Pred, A0, A) :-
    ( exists_file(F) -> true ; existence_error(file, F) ),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), flux_lignes(S, F, Pred, A0, A), close(S)).
flux_lignes(S, F, Pred, A0, A) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> A = A0
    ;   split_string(L, "", " \t", [""]) -> flux_lignes(S, F, Pred, A0, A)
    ;   atom_json_dict(L, D, []),
        (   call(Pred, D, A0, A1) -> true ; throw(error(echec_de_lecture(F), _)) ),
        flux_lignes(S, F, Pred, A1, A)
    ).

repetitions(Dossier, Reps) :-
    findall(N, ( directory_member(Dossier, F, [file_type(directory), matches('serie_r*')]), file_base_name(F, B),
                 atom_concat(serie_r, A, B), atom_number(A, N) ), Ns0),
    msort(Ns0, Reps).

% la sortie de /usr/bin/time -v : CPU (utilisateur + système), mur, pic de mémoire résidente
lire_time(F, _{cpu_s: Cpu, mur_s: Mur, rss_ko: Rss}) :-
    read_file_to_string(F, T, []), split_string(T, "\n", "\t ", Ls),
    champ(Ls, "User time (seconds):", U), champ(Ls, "System time (seconds):", Sy),
    (   champ_opt(Ls, "Maximum resident set size (kbytes):", Rss0) -> Rss = Rss0 ; Rss = null ),   % absent sans GNU time : dit, jamais inventé
    (   member(L, Ls), string_concat("Elapsed (wall clock) time (h:mm:ss or m:ss): ", E, L) -> true
    ;   existence_error(champ_time, elapsed)
    ),
    duree(E, Mur), Cpu is U + Sy.
champ(Ls, Pre, V) :-
    (   member(L, Ls), string_concat(Pre, R, L), split_string(R, "", " \t", [N]), number_string(V, N) -> true
    ;   existence_error(champ_time, Pre)
    ).
champ_opt(Ls, Pre, V) :- member(L, Ls), string_concat(Pre, R, L), split_string(R, "", " \t", [N]), number_string(V, N), !.
duree(S, Sec) :-
    split_string(S, ":", "", Ps), maplist(number_string, Ns, Ps),
    (   Ns = [M, X] -> Sec is M * 60 + X ; Ns = [H, M, X] -> Sec is H * 3600 + M * 60 + X ; domain_error(duree, S) ).

% --- une série (une répétition) --------------------------------------------------------------------------------------------------

% serie(+Dossier, +Parametres, +N, -serie(N, Docs, Lot))
serie(Dossier, Par, N, serie(N, Docs, Lot)) :-
    format(atom(Sd), "serie_r~d", [N]), directory_file_path(Dossier, Sd, D),
    directory_file_path(D, 's.jsonl', FS), directory_file_path(D, 's.mesures_etapes.jsonl', FM), directory_file_path(D, 'time.txt', FT),
    resumes_lignes(FS, Resumes, Nl), lire_lignes_json(FM, Mes), lire_time(FT, Time),
    entree_index(Par.entree, Index),
    findall(A, ( member(A, Mes), A.type == "analyseur", A.phase == "lot" ), Anas),
    findall(Doc, ( member(M, Mes), M.type == "document", document(M, Resumes, Anas, Index, Doc) ), Docs),
    length(Docs, Nd),
    ( Nl =:= Nd, Nd > 0 -> true ; throw(error(incoherent(lignes(Nl), documents(Nd)), _)) ),
    ( member(Ck, Mes), Ck.type == "chargement_k" -> true ; Ck = null ),
    ( member(Ch, Mes), Ch.type == "chargement" -> true ; Ch = null ),
    ( member(Lf, Mes), Lf.type == "lot_fin" -> true ; existence_error(lot_fin, FM) ),
    Lot = lot{time: Time, chargement_k: Ck, chargement: Ch, fin: Lf}.

% l'entrée du lot : Id-i(Langue, Genre)
entree_index(F, Index) :-
    lire_lignes_json(F, Ds),
    findall(Id-i(La, Ge), ( member(D, Ds), Id = D.id, ( get_dict(langue, D, La) -> true ; La = "inconnue" ),
                            ( get_dict(genre, D, Ge) -> true ; Ge = "inconnu" ) ), Index).

% les lignes de s.jsonl, lues en flux : assoc Id -> r(Interrompu, Justifiees, Etablis, Exploitables, Classes) de la première ligne de
% chaque document (seules les grandeurs employées sont gardées, jamais les preuves), et le nombre de lignes
resumes_lignes(F, Resumes, Nl) :-
    empty_assoc(A0),
    flux_json(F, resume_ligne, A0-0, Resumes-Nl).
resume_ligne(L, A0-N0, A-N) :-
    N is N0 + 1, Id = L.document,
    (   get_assoc(Id, A0, _) -> A = A0
    ;   ( ( L.erreur \== null ; L.interruption \== null ) -> Int = true ; Int = false ),
        (   is_list(L.codes)
        ->  aggregate_all(count, ( member(C, L.codes), justifie(C) ), Just),
            aggregate_all(count, ( member(C, L.codes), etabli(C) ), Etab),
            aggregate_all(count, ( member(C, L.codes), exploitable(C) ), Expl),
            findall(Cl-1, ( member(C, L.codes), exploitable(C), Cl = C.usage.classe ), Cls)
        ;   Just = 0, Etab = 0, Expl = 0, Cls = []
        ),
        put_assoc(Id, A0, r(Int, Just, Etab, Expl, Cls), A)
    ).

document(M, Resumes, Anas, Index, Doc) :-
    get_assoc(M.id, Resumes, r(Int, Just, Etab, Expl, Cls)),
    ( memberchk(M.id-i(La, Ge), Index) -> true ; La = "inconnue", Ge = "inconnu" ),
    (   member(A, Anas), A.langue == La, A.textes > 0
    ->  AnaP is A.cpu_prolog_s / A.textes, AnaE is A.cpu_enfants_s / A.textes, AnaM is A.mur_s / A.textes
    ;   AnaP = 0.0, AnaE = 0.0, AnaM = 0.0
    ),
    Cpu is M.cpu_s + AnaP + AnaE, Mur is M.mur_s + AnaM,
    Doc = d{id: M.id, langue: La, genre: Ge, cpu: Cpu, mur: Mur, inferences: M.inferences, interrompu: Int,
            etapes: M.etapes, sous: M.sous_etapes, hors: M.hors_etapes, ana_cpu_prolog: AnaP, ana_cpu_ext: AnaE,
            justifiees: Just, etablis: Etab, exploitables: Expl, classes: Cls}.
% justifiée : code conclu avec preuve vérifiée, de statut etabli ou conditionnel (les « couples conclus » de c5 et du
% banc, § 4.8 du protocole : « codes conclus avec preuve ») ; les etabli seuls sont comptés à part (etablis).
justifie(C) :- memberchk(C.satisfaction.statut, ["etabli", "conditionnel"]).
etabli(C) :- C.satisfaction.statut == "etabli".
exploitable(C) :- C.exploitabilite.exploitable == true.

lu(D) :- D.interrompu == false.
interrompu(D) :- D.interrompu == true.
de_langue(L, D) :- D.langue == L.
de_genre(G, D) :- D.genre == G.

% --- statistiques ----------------------------------------------------------------------------------------------------------------

mediane([], null) :- !.
mediane(L, M) :-
    msort(L, S), length(S, N), H is N // 2,
    ( N mod 2 =:= 1 -> nth0(H, S, M) ; H1 is H - 1, nth0(H1, S, A), nth0(H, S, B), M is (A + B) / 2 ).
% rang le plus proche (« nearest rank ») : le plus petit élément tel qu'une part P de l'effectif au moins lui soit inférieure ou égale
centile(_, [], null) :- !.
centile(P, L, V) :- msort(L, S), length(S, N), R is max(1, ceiling(P * N)), nth1(R, S, V).
maximum([], null) :- !.
maximum(L, M) :- max_list(L, M).
resume(L, _{n: N, mediane: Md, p95: P95, max: Mx}) :- length(L, N), mediane(L, Md), centile(0.95, L, P95), maximum(L, Mx).

% la médiane des répétitions, avec leur étendue
sur_repetitions(L, _{mediane: Md, min: Mn, max: Mx, valeurs: L}) :-
    mediane(L, Md), ( L == [] -> Mn = null, Mx = null ; min_list(L, Mn), max_list(L, Mx) ).

valeurs(Cle, Ds, Vs) :- findall(V, ( member(D, Ds), get_dict(Cle, D, V) ), Vs).
somme_cle(Cle, Ds, S) :- valeurs(Cle, Ds, Vs), sum_list(Vs, S).

% --- les sections ----------------------------------------------------------------------------------------------------------------

% les documents lus de chaque répétition
lus_par_serie(Series, Oks) :- findall(Ok, ( member(serie(_, Ds, _), Series), include(lu, Ds, Ok) ), Oks).

section_temps(Series, _{cpu_s: Cpu, mur_s: Mur, par_langue: ParL, par_genre: ParG, interrompus_par_repetition: Int,
                        documents_par_repetition: N}) :-
    Series = [serie(_, D0, _)|_], length(D0, N),
    lus_par_serie(Series, Oks),
    stats_rep(Oks, cpu, Cpu), stats_rep(Oks, mur, Mur),
    valeurs(langue, D0, Ls0), sort(Ls0, Ls),
    findall(La-S, ( member(L, Ls), filtre_rep(Oks, de_langue(L), Fs), stats_rep(Fs, cpu, S), atom_string(La, L) ), ParL0), dict_pairs(ParL, langue, ParL0),
    valeurs(genre, D0, Gs0), sort(Gs0, Gs),
    findall(Ga-S, ( member(G, Gs), filtre_rep(Oks, de_genre(G), Fs), stats_rep(Fs, cpu, S), atom_string(Ga, G) ), ParG0), dict_pairs(ParG, genre, ParG0),
    findall(I, ( member(serie(_, Ds, _), Series), include(interrompu, Ds, Ints), length(Ints, I) ), Int).

filtre_rep(Oks, Pred, Fs) :- findall(F, ( member(Ok, Oks), include(Pred, Ok, F) ), Fs).
stats_rep(Oks, Cle, _{mediane: Md, p95: P95, max: Mx}) :-
    findall(R, ( member(Ok, Oks), valeurs(Cle, Ok, Vs), resume(Vs, R) ), Rs),
    valeurs(mediane, Rs, Ms), valeurs(p95, Rs, Ps), valeurs(max, Rs, Xs),
    sur_repetitions(Ms, Md), sur_repetitions(Ps, P95), sur_repetitions(Xs, Mx).

% le coût d'un document par étape : CPU
valeur_etape(analyseur_prolog, D, D.ana_cpu_prolog).
valeur_etape(analyseur_externe, D, D.ana_cpu_ext).
valeur_etape(lecteur, D, D.etapes.lecteur.cpu_s).
valeur_etape(noyau, D, D.etapes.noyau.cpu_s).
valeur_etape(selection, D, D.etapes.selection.cpu_s).
valeur_etape(hors_etapes, D, D.hors.cpu_s).
valeur_etape(indexation, D, D.sous.indexation.cpu_s).
valeur_etape(raisonnement, D, D.sous.raisonnement.cpu_s).
valeur_etape(verification, D, D.sous.verification.cpu_s).
valeur_etape(ecriture, D, D.sous.ecriture.cpu_s).

etapes_principales([analyseur_prolog, analyseur_externe, lecteur, noyau, selection, hors_etapes]).
sous_etapes([indexation, raisonnement, verification, ecriture]).

% les valeurs d'une étape sur les documents lus d'une répétition
valeurs_etape(E, Ok, Vs) :- findall(V, ( member(D, Ok), valeur_etape(E, D, V) ), Vs).

section_etapes(Series, _{mediane_par_document_s: Med, somme_s: Som, part_du_cpu: Part, sous_etapes_comprises_dans: Inclusions, note: Note}) :-
    Note = "analyseur_externe : CPU des processus enfants (1/100 s) ; la preference est dans le noyau (raisonnement), docs/MESURE_ETAPES.md § 3 ; part_du_cpu : etapes principales seules",
    Inclusions = _{indexation: noyau, raisonnement: noyau, verification: noyau, ecriture: selection},
    lus_par_serie(Series, Oks),
    etapes_principales(P), sous_etapes(S), append(P, S, Tous),
    findall(E-M, ( member(E, Tous), findall(X, ( member(Ok, Oks), valeurs_etape(E, Ok, Vs), mediane(Vs, X) ), Xs), sur_repetitions(Xs, M) ), Med0),
    dict_pairs(Med, mediane, Med0),
    findall(E-T, ( member(E, Tous), findall(X, ( member(Ok, Oks), valeurs_etape(E, Ok, Vs), sum_list(Vs, X) ), Xs), sur_repetitions(Xs, T) ), Som0),
    dict_pairs(Som, somme, Som0),
    findall(E-X, ( member(E, P), get_dict(E, Som, T), X = T.mediane ), Tm),
    pairs_values(Tm, Vm), sum_list(Vm, Total),
    (   Total > 0
    ->  findall(E-Pc, ( member(E-X, Tm), Pc is X / Total ), Pp), dict_pairs(Part, part, Pp)
    ;   Part = null
    ).

section_debit(Series, _{en_regime_textes_par_heure_et_par_coeur: Reg, de_bout_en_bout_textes_par_heure_et_par_coeur: Bout, definition: Def}) :-
    Def = "en regime : textes lus / somme des CPU par document (analyseur compris), sans le chargement ; de bout en bout : textes lus / CPU (utilisateur + système, chronométré) du processus entier, chargement de K et de la base compris",
    lus_par_serie(Series, Oks),
    findall(R, ( member(Ok, Oks), length(Ok, N), somme_cle(cpu, Ok, C), C > 0, R is N / C * 3600 ), Rs), sur_repetitions(Rs, Reg),
    findall(R, ( member(serie(_, Ds, Lot), Series), include(lu, Ds, Ok), length(Ok, N), T = Lot.time.cpu_s, T > 0, R is N / T * 3600 ), Bs),
    sur_repetitions(Bs, Bout).

section_memoire(Series, _{pic_rss_ko_par_processus: Pic, au_repos_apres_chargement_ko: Repos, pic_selon_la_mesure_ko: PicLot}) :-
    findall(K, ( member(serie(_, _, Lot), Series), K = Lot.time.rss_ko, K \== null ), Ks),
    (   Ks == [] -> Pic = _{statut: non_mesure, raison: "GNU time absent : voir pic_selon_la_mesure_ko (VmHWM, /proc/self/status)"} ; sur_repetitions(Ks, Pic) ),
    findall(K, ( member(serie(_, _, Lot), Series), Lot.chargement \== null, K = Lot.chargement.memoire_kb.rss_au_repos ), Rs), sur_repetitions(Rs, Repos),
    findall(K, ( member(serie(_, _, Lot), Series), K = Lot.fin.memoire_kb.pic ), Ps), sur_repetitions(Ps, PicLot).

section_compilation(Dossier, Sec) :-
    directory_file_path(Dossier, construction, D),
    (   exists_directory(D)
    ->  findall(Nom-V, ( directory_member(D, F, [matches('*.time.txt')]), file_base_name(F, B), atom_concat(Nom, '.time.txt', B),
                         lire_time(F, T), tailles(D, Nom, Tl),
                         V = _{cpu_s: T.cpu_s, mur_s: T.mur_s, rss_ko: T.rss_ko, fichiers_produits: Tl} ), Ps),
        ( Ps == [] -> existence_error(construction, D) ; true ),
        dict_pairs(Sec, construction, Ps)
    ;   Sec = _{statut: non_mesure, raison: "aucune commande de construction donnee (--construction-base, --construction-k) : le cout du chargement est dans memoire et dans les enregistrements chargement_k et chargement"}
    ).
tailles(D, Nom, Tl) :-
    format(atom(F0), "~w.tailles.txt", [Nom]), directory_file_path(D, F0, F),
    (   exists_file(F)
    ->  read_file_to_string(F, T, []), split_string(T, "\n", " \t", Ls0), exclude(==(""), Ls0, Ls),
        findall(_{octets: O, chemin: P}, ( member(L, Ls), split_string(L, " \t", "", [Os|Ps]), atomic_list_concat(Ps, ' ', P), number_string(O, Os) ), Tl)
    ;   Tl = []
    ).

section_parallele(Dossier, Series, Sec) :-
    findall(P, ( directory_member(Dossier, F, [file_type(directory), matches('par_*')]), file_base_name(F, B),
                 atom_concat(par_, A, B), atom_number(A, P) ), Ps0),
    msort(Ps0, Ps),
    (   Ps == []
    ->  Sec = _{statut: non_mesure, raison: "bloc parallele non demande"}
    ;   Series = [serie(_, Ref, _)|_], length(Ref, NDocs),
        directory_file_path(Dossier, 'serie_r1/s.jsonl', FRef), empreintes_fichier(FRef, RefLignes),
        findall(P-S, ( member(P, Ps), parallele(Dossier, P, RefLignes, NDocs, S) ), Ss),
        % l'efficacité : débit / (débit à un processus × P)
        (   memberchk(1-S1, Ss), D1 = S1.debit_textes_par_heure.mediane, D1 \== null -> Deb1 = D1 ; Deb1 = null ),
        findall(P-S, ( member(P-S0, Ss), D = S0.debit_textes_par_heure.mediane,
                       ( ( Deb1 == null ; D == null ) -> E = null ; E is D / (Deb1 * P) ), S = S0.put(efficacite, E) ), Ss1),
        dict_pairs(Sec, par_nombre_de_processus, Ss1)
    ).
parallele(Dossier, P, RefLignes, NDocs,
          _{processus: P, documents: NDocs, mur_s: Mur, debit_textes_par_heure: Deb, mur_en_regime_s: Reg, identite_des_sorties: Id}) :-
    format(atom(Pd), "par_~d", [P]), directory_file_path(Dossier, Pd, D),
    findall(R, ( directory_member(D, F, [file_type(directory), matches('r*')]), file_base_name(F, B), atom_concat(r, A, B), atom_number(A, R) ), Rs0),
    msort(Rs0, Rs),
    ( Rs == [] -> existence_error(repetitions, D) ; true ),
    findall(r(M, Dd, Rg, I),
            ( member(R, Rs), format(atom(Rd), "r~d", [R]), directory_file_path(D, Rd, Dr), directory_file_path(Dr, 'mur.txt', Fm),
              read_file_to_string(Fm, Ts, []), split_string(Ts, "", " \n\t", [Ts1]), number_string(M, Ts1), M > 0,
              Dd is NDocs / M * 3600, mur_regime(Dr, Rg), identite(Dr, RefLignes, I) ), Rrs),
    findall(X, member(r(X, _, _, _), Rrs), Mur0), findall(X, member(r(_, X, _, _), Rrs), Deb0),
    findall(X, member(r(_, _, X, _), Rrs), Reg0), findall(X, member(r(_, _, _, X), Rrs), Ids),
    sur_repetitions(Mur0, Mur), sur_repetitions(Deb0, Deb), sur_repetitions(Reg0, Reg),
    (   forall(member(I, Ids), I == identiques) -> Id = identiques
    ;   findall(M, member(differentes(M), Ids), Ms), Id = _{statut: differentes, details: Ms}
    ).

% le mur du lot, chargement exclu : le plus long des lots des processus
mur_regime(Dr, Mur) :-
    findall(M, ( directory_member(Dr, Fp, [file_type(directory), matches('proc_*')]), directory_file_path(Fp, 's.mesures_etapes.jsonl', Fm),
                 lire_lignes_json(Fm, Ls), member(L, Ls), L.type == "lot_fin", M = L.mur_s ), Ms),
    ( Ms == [] -> existence_error(lot_fin, Dr) ; max_list(Ms, Mur) ).
% la sortie parallèle (les lignes de tous les processus, sans couts_ms, triées) contre celle de la série : comparées par empreinte,
% ligne à ligne en flux (RefLignes : les empreintes triées des lignes de la série), sans garder les lignes
identite(Dr, RefLignes, Res) :-
    findall(Fs, ( directory_member(Dr, Fp, [file_type(directory), matches('proc_*')]), directory_file_path(Fp, 's.jsonl', Fs) ), Fichiers),
    foldl(ajoute_empreintes, Fichiers, [], Ls1), msort(Ls1, Par),
    RefT = RefLignes,
    (   Par == RefT -> Res = identiques
    ;   length(Par, Np), length(RefT, Nr), subtract(Par, RefT, Autres),
        length(Autres, Na),
        format(string(Msg), "lignes paralleles : ~d ; lignes de la serie : ~d ; lignes paralleles absentes de la serie : ~d", [Np, Nr, Na]), Res = differentes(Msg)
    ).
ajoute_empreintes(F, A0, A) :- flux_json(F, empreinte_ligne, A0, A).
empreinte_ligne(L, A0, [H|A0]) :- empreinte(L, H).
% les empreintes triées de toutes les lignes d'un fichier (sans couts_ms)
empreintes_fichier(F, Hs) :- flux_json(F, empreinte_ligne, [], Hs0), msort(Hs0, Hs).
% l'empreinte d'une ligne : SHA-256 de son écriture canonique, sans couts_ms (les clés d'un dict sont ordonnées de façon
% déterministe dans le processus, et les deux côtés de la comparaison sont lus par le même processus)
empreinte(L, Hex) :-
    sans_couts(L, D),
    format(string(T), "~k", [D]),
    sha_hash(T, H, [algorithm(sha256), encoding(utf8)]), hash_atom(H, Hex).
sans_couts(L, D) :- ( del_dict(couts_ms, L, _, D) -> true ; D = L ).

section_qlf(Dossier, Series, Sec) :-
    directory_file_path(Dossier, qlf_absent, D),
    (   exists_directory(D)
    ->  directory_file_path(D, 's.mesures_etapes.jsonl', Fm), lire_lignes_json(Fm, Ms),
        ( member(Ch, Ms), Ch.type == "chargement" -> true ; existence_error(chargement, Fm) ),
        findall(X, ( member(serie(_, _, Lot), Series), Lot.chargement \== null, X = Lot.chargement.mur_s ), Murs),
        findall(X, ( member(serie(_, _, Lot), Series), Lot.chargement \== null, X = Lot.chargement.cpu_s ), Cpus),
        sur_repetitions(Murs, Mur), sur_repetitions(Cpus, Cpu),
        Sec = _{avec_qlf: _{chargement_mur_s: Mur, chargement_cpu_s: Cpu},
                sans_qlf_regenere: _{chargement_mur_s: Ch.mur_s, chargement_cpu_s: Ch.cpu_s},
                note: "sans qlf = requetes_index.qlf absent : la commande le regenere puis le charge (compilation + chargement) ; le chargement direct des sources n'existe pas dans la commande ; une seule mesure"}
    ;   Sec = _{statut: non_mesure, raison: "bloc qlf non demande"}
    ).

section_variantes(Dossier, Sec) :-
    directory_file_path(Dossier, variantes, D),
    (   exists_directory(D)
    ->  findall(Nom-S, ( member(Nom, [indexe, exhaustif, memo_non]), variante(D, Nom, S) ), Vs),
        (   memberchk(indexe-Bi, Vs), Bi \== absente -> Ref = Bi ; Ref = null ),
        findall(Nom-V, ( member(Nom-S, Vs), ( S == absente -> V = _{statut: non_mesure} ; ratio(Ref, S, V) ) ), Vs1),
        dict_pairs(Sec, variantes, Vs1)
    ;   Sec = _{statut: non_mesure, raison: "bloc des variantes non demande"}
    ).
variante(D, Nom, S) :-
    atom_concat(Nom, '_r', Pre),
    findall(L, ( directory_member(D, F, [matches('*.jsonl')]), file_base_name(F, B), atom_concat(Pre, _, B),
                 lire_lignes_json(F, Ls), member(L, Ls) ), Lignes),
    (   Lignes == [] -> S = absente
    ;   findall(C, ( member(L, Lignes), L.statut == "ok", C = L.cpu_s ), Cs),
        findall(I-E, ( member(L, Lignes), L.statut == "ok", I = L.id, E = L.empreinte ), Ie),
        aggregate_all(count, ( member(L, Lignes), L.statut == "delai" ), Nd),
        resume(Cs, R), S = v{cpu_s_par_document: R, interrompus_par_le_delai: Nd, empreintes: Ie}
    ).
ratio(null, S, _{cpu_s_par_document: S.cpu_s_par_document, interrompus_par_le_delai: S.interrompus_par_le_delai, rapport_cpu_au_defaut: null}) :- !.
ratio(Ref, S, V) :-
    Mr = Ref.cpu_s_par_document.mediane, Ms = S.cpu_s_par_document.mediane,
    ( ( Mr \== null, Ms \== null, Mr > 0 ) -> Rp is Ms / Mr ; Rp = null ),
    % les mêmes codes ? comparés (par empreinte) sur les documents terminés des deux côtés
    findall(I, ( member(I-E, S.empreintes), memberchk(I-E0, Ref.empreintes), E \== E0 ), Diff),
    findall(I, ( member(I-_, S.empreintes), memberchk(I-_, Ref.empreintes) ), Communs),
    length(Communs, Nc),
    V = _{cpu_s_par_document: S.cpu_s_par_document, interrompus_par_le_delai: S.interrompus_par_le_delai, rapport_cpu_au_defaut: Rp,
          documents_comparables: Nc, documents_aux_codes_differents: Diff}.

section_rendement(Series, Par, Sec) :-
    lus_par_serie(Series, Oks),
    findall(R, ( member(Ok, Oks), rendement(Ok, Par, R) ), Rs),
    valeurs(justifiees_par_heure_cpu, Rs, Js), valeurs(exploitables_par_heure_cpu, Rs, Es),
    sur_repetitions(Js, J), sur_repetitions(Es, E),
    Rs = [R0|_],
    ( get_dict(tarif, Par, Tar) -> true ; Tar = null ),
    ( get_dict(precision, Par, Pre) -> true ; Pre = null ),
    valeurs(cout_par_millier_exploitables, Rs, Cs),
    (   Tar == null
    ->  Cm = _{statut: non_mesure, raison: "aucun tarif donne (--tarif, --date-tarif)"}, Cmj = Cm
    ;   memberchk(null, Cs)
    ->  Cm = _{statut: non_mesure, raison: "aucune annotation exploitable dans une repetition : le cout d'un millier n'est pas defini"}, Cmj = Cm
    ;   sur_repetitions(Cs, Cm),
        (   Pre \== null, Pre > 0
        ->  findall(X, ( member(C, Cs), X is C / Pre ), Cj), sur_repetitions(Cj, Cmj)
        ;   Cmj = _{statut: non_mesure, raison: "precision de la vue (--precision, § 4.1) absente"}
        )
    ),
    Sec = _{annotations_justifiees_par_heure_cpu: J, annotations_exploitables_par_heure_cpu: E, cout_par_millier_exploitables: Cm,
            cout_par_millier_justes_estimees: Cmj, exploitables_par_classe_d_usage: R0.par_classe,
            parametres: _{tarif: Tar, precision: Pre},
            definition: "justifiee : code conclu, de statut etabli ou conditionnel (preuve verifiee) ; les etabli seuls sont comptes dans les documents (champ etablis) ; exploitable : exploitabilite.exploitable ; CPU : celui du document, analyseur compris, sans le chargement ; cout d'un millier = tarif x heures CPU par annotation x 1000 ; justes estimees = exploitables x precision"}.
rendement(Ok, Par, _{justifiees_par_heure_cpu: Jh, exploitables_par_heure_cpu: Eh, cout_par_millier_exploitables: Cm, par_classe: ParC}) :-
    somme_cle(cpu, Ok, Cpu), somme_cle(justifiees, Ok, J), somme_cle(exploitables, Ok, E),
    H is Cpu / 3600,
    ( H > 0 -> Jh is J / H, Eh is E / H ; Jh = null, Eh = null ),
    (   get_dict(tarif, Par, T), T \== null, E > 0 -> Cm is T * H / E * 1000 ; Cm = null ),
    findall(Cl, ( member(D, Ok), member(Cl-1, D.classes) ), Cls), msort(Cls, Cs),
    clumped_cles(Cs, ParC1), findall(Ca-N, ( member(C-N, ParC1), atom_string(Ca, C) ), ParC0), dict_pairs(ParC, classe, ParC0).
clumped_cles([], []).
clumped_cles([K|T], [K-N|R]) :- span_(K, T, 1, N, T1), clumped_cles(T1, R).
span_(K, [K1|T], N0, N, R) :- K1 == K, !, N1 is N0 + 1, span_(K, T, N1, N, R).
span_(_, T, N, N, T).

% --- le tableau lisible ---------------------------------------------------------------------------------------------------------

tableau(S, R) :-
    Tc = R.temps_par_document.cpu_s, Tm = R.temps_par_document.mur_s,
    format(S, "# Performances computationnelles (§ 4.8)~n~nMachine : ~p~n~nRépétitions : ~w ; documents par répétition : ~w ; interrompus : ~w~n~n",
           [R.machine, R.repetitions, R.temps_par_document.documents_par_repetition, R.temps_par_document.interrompus_par_repetition]),
    format(S, "## Temps par document (s ; médiane des répétitions)~n~n| | médiane | p95 | max |~n|---|---|---|---|~n", []),
    format(S, "| CPU | ~w | ~w | ~w |~n", [Tc.mediane.mediane, Tc.p95.mediane, Tc.max.mediane]),
    format(S, "| mur | ~w | ~w | ~w |~n~n", [Tm.mediane.mediane, Tm.p95.mediane, Tm.max.mediane]),
    format(S, "## Débit~n~n```~n~p~n```~n~n## Mémoire~n~n```~n~p~n```~n~n", [R.debit_en_lot, R.memoire]),
    format(S, "## Coût par étape~n~n```~n~p~n```~n~n", [R.cout_par_etape]),
    format(S, "## Compilation initiale~n~n```~n~p~n```~n~n## Parallélisation~n~n```~n~p~n```~n~n", [R.compilation_initiale, R.parallelisation]),
    format(S, "## qlf contre sources~n~n```~n~p~n```~n~n## Indexation et caches~n~n```~n~p~n```~n~n", [R.qlf_contre_sources, R.indexation_et_caches]),
    format(S, "## Rendement et coût~n~n```~n~p~n```~n", [R.rendement_et_cout]).
