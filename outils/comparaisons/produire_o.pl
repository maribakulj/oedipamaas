:- encoding(utf8).
/*  Production des fichiers O du banc comparatif (format commun : docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md, § 2 ; FORMAT_SORTIE.md) à partir d'une exécution du
    moteur normalisée (couples.jsonl, candidats.jsonl, codage_preuves.jsonl) : une ligne par couple (texte, notation) avec le score ordinal (score_ordinal.pl),
    et le fichier compagnon des textes.

    JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5) : Prolog, comme score_ordinal.pl (interface native du moteur, lecture des traces).

        swipl outils/comparaisons/produire_o.pl -- --run=DOSSIER --univers=UNIVERS_TOUT.txt --version=V --sortie=PREFIXE [--attendus=TEXTES.json]
                                                [--pref=true | --run-pref=DOSSIER_PREF --base-pref=BASE]

    DOSSIER   couples.jsonl, candidats.jsonl, codage_preuves.jsonl d'une exécution (rejeu de la phase B, normalisé)
    V         « <commit>+<sha256[:12] de la configuration> »
    PREFIXE   écrit PREFIXE.jsonl, PREFIXE.textes.jsonl, PREFIXE.resume.json (et PREFIXE.hors_univers.jsonl s'il y a lieu)
    --attendus  textes_c5.json : les textes non nuls attendus ; un texte attendu absent de l'exécution, ou l'inverse, est une erreur
    --pref=true       couples.jsonl porte déjà le champ a_pref_rang : il est lu et exigé (score_ordinal.pl, pref_disponible(true))
    --run-pref        le rejeu des MÊMES textes sous la politique rang_traduction_cumule (codage_preuves.jsonl avec le champ `ordre`, passe_rejeu.json) ;
    --base-pref       la base de ce rejeu (BASE/rangs_sens.pl, contrôlé par le moteur ; son sha256 doit être celui que dit le rejeu).
                      a_pref_rang est alors calculé (rang_premiere_preuve.pl) et pref_disponible(true) ; les couples ne doivent pas le porter déjà.
                      Les deux options vont ensemble et excluent --pref=false.

    Aucun repli : un fichier absent, un champ manquant, un texte inattendu, un code `candidat`/`etablissable` (la spécification ne dit pas comment les classer)
    arrêtent le programme avec une erreur. Une notation hors de l'univers n'est PAS écrite dans PREFIXE.jsonl : elle est écrite dans PREFIXE.hors_univers.jsonl,
    comptée dans le résumé et signalée sur la sortie d'erreur (FORMAT_SORTIE.md : « une erreur signalée »).

    ÉCRITURE ATOMIQUE : tout est calculé en mémoire avant la première écriture (un couple en double, un texte inattendu, un score hors bornes arrêtent le
    programme AVANT d'écrire quoi que ce soit) ; chaque fichier est ensuite écrit sous le nom PREFIXE.xxx.tmp puis renommé (un O.jsonl tronqué ne reste jamais
    sur le disque ; si l'écriture échoue, les fichiers temporaires sont supprimés et les anciens fichiers sont intacts). À chaque exécution réussie,
    PREFIXE.hors_univers.jsonl est écrit s'il y a des couples hors de l'univers et SUPPRIMÉ sinon : un fichier périmé d'une exécution précédente ne reste pas.  */
:- initialization(main, main).
:- use_module(library(main)).
:- use_module(library(json)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(pairs)).
:- use_module(library(error)).
:- use_module(library(option)).
:- use_module(library(readutil)).
:- prolog_load_context(directory, D), assertz(user:file_search_path(comparaisons, D)).
:- use_module(score_ordinal).
:- use_module(rang_premiere_preuve).

main(Argv) :-
    argv_options(Argv, [], Opts),
    forall(member(K, [run, univers, version, sortie]), ( Opt =.. [K, _], option(Opt, Opts) -> true ; existence_error(option, K) )),
    option(run(Run), Opts), option(univers(UFile), Opts), option(version(Version), Opts), option(sortie(Prefixe), Opts),
    source_des_rangs(Opts, Source, SO),
    produire(Run, UFile, Version, Prefixe, Opts, Source, SO).

% d'où vient a_pref_rang : aucune (absent) | des_couples (--pref=true) | rejeu(Dossier, Base)
source_des_rangs(Opts, Source, [pref_disponible(Dispo)]) :-
    ( option(run_pref(R), Opts) -> true ; R = aucun ),
    ( option(base_pref(B), Opts) -> true ; B = aucune ),
    ( option(pref(P), Opts) -> true ; P = absent ),
    (   R == aucun, B == aucune
    ->  ( P == true -> Source = des_couples, Dispo = true ; Source = aucune, Dispo = false )
    ;   R \== aucun, B \== aucune, P \== false
    ->  Source = rejeu(R, B), Dispo = true
    ;   domain_error(options_run_pref_base_pref_pref, [run_pref(R), base_pref(B), pref(P)]) ).

produire(Run, UFile, Version, Prefixe, Opts, Source, SO) :-
    atomic_list_concat([Run, '/couples.jsonl'], FC), atomic_list_concat([Run, '/candidats.jsonl'], FK),
    atomic_list_concat([Run, '/codage_preuves.jsonl'], FP),
    lire_jsonl(FK, Candidats),
    (   Candidats == [] -> true ; length(Candidats, NK), domain_error(aucun_candidat_ni_etablissable_attendu(NK), FK) ),
    lire_jsonl(FC, Couples0),
    lire_univers(UFile, Univers),
    textes_de_l_execution(FP, Textes),
    (   option(attendus(Att), Opts) -> verifier_attendus(Att, Textes) ; true ),
    verifier_textes_des_couples(Textes, Couples0),
    annoter_les_rangs(Source, Textes, Couples0, Couples, Pref),
    partition_univers(Univers, Couples, Dans, Hors),
    (   Hors == [] -> true
    ;   length(Hors, NH), format(user_error, "SIGNALE : ~d couples hors de l'univers (ecrits dans ~w.hors_univers.jsonl, pas dans ~w.jsonl)~n", [NH, Prefixe, Prefixe]) ),
    par_texte(Dans, Groupes),
    atomic_list_concat([Prefixe, '.jsonl'], FO), atomic_list_concat([Prefixe, '.textes.jsonl'], FT),
    atomic_list_concat([Prefixe, '.hors_univers.jsonl'], FH), atomic_list_concat([Prefixe, '.resume.json'], FR),
    sort_textes(Textes, TextesTries),
    lignes_o(Version, SO, TextesTries, Groupes, LignesO, Comptes),            % tout est calculé avant la première écriture
    lignes_textes(Version, TextesTries, Groupes, LignesT),
    resume(Comptes, Dans, Hors, TextesTries, SO, Res0),
    resume_des_rangs(Pref, Dans, Res0, Res),
    Fichiers = [FO-LignesO, FT-LignesT, FR-[Res]],
    (   Hors == [] -> Sorties = Fichiers ; Sorties = [FH-Hors|Fichiers] ),
    ecrire_atomique(Sorties),
    (   Hors == [], exists_file(FH) -> delete_file(FH) ; true ),             % jamais un hors_univers périmé
    format(user_error, "ecrit ~w (~d couples), ~w (~d textes)~n", [FO, Res.couples_ecrits, FT, Res.textes]).

% a_pref_rang calculé à partir du rejeu sous la politique : contrôle du rejeu et de l'index, puis annotation des couples
annoter_les_rangs(aucune, _, Cs, Cs, aucun).
annoter_les_rangs(des_couples, _, Cs, Cs, aucun).
annoter_les_rangs(rejeu(Dossier, Base0), Textes, Cs0, Cs, pref(Index, Bilan)) :-
    absolute_file_name(Base0, Base, [file_type(directory), access(read)]),
    atomic_list_concat([Dossier, '/passe_rejeu.json'], FPasse), atomic_list_concat([Dossier, '/codage_preuves.jsonl'], FP),
    preparer_index_rangs(Base, Index),
    controler_passe(FPasse, Index),
    textes_de_l_execution(FP, TextesPref),
    annoter_couples(Textes, Cs0, TextesPref, rang_du_moteur, Cs, Bilan),
    NT = Bilan.textes_non_termines_sous_la_politique,
    (   NT == [] -> true
    ;   length(NT, N), format(user_error, "SIGNALE : ~d textes termines par l'execution principale mais pas sous la politique (a_pref_rang null) : ~w~n", [N, NT]) ).

% le rejeu a bien été fait sous rang_traduction_cumule, avec l'index que ce programme lit
controler_passe(F, Index) :-
    (   exists_file(F) -> true ; existence_error(file, F) ),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, P), close(S)),
    (   get_dict(preference, P, Pref), get_dict(politique, Pref, Nom), Nom == "rang_traduction_cumule" -> true
    ;   domain_error(rejeu_sous_rang_traduction_cumule, F) ),
    (   get_dict(index, Pref, I), get_dict(sha256, I, Sha), Sha == Index.sha256 -> true
    ;   domain_error(meme_index_des_rangs_que_le_rejeu(Index.sha256), F) ).

% le bilan de a_pref_rang, sur les couples écrits dans O.jsonl
resume_des_rangs(aucun, _, Res, Res).
resume_des_rangs(pref(Index, Bilan), Dans, Res0, Res) :-
    compter(a_pref_rang, Dans, Valeurs), compter(raison_a_pref_rang, Dans, Raisons),
    Res = Res0.put(_{a_pref_rang: Valeurs, raisons_a_pref_rang: Raisons, index_des_rangs_sha256: Index.sha256,
                     textes_non_termines_sous_la_politique: Bilan.textes_non_termines_sous_la_politique,
                     nombre_preuves_differents_sous_la_politique: Bilan.nombre_preuves_differents}).

compter(Champ, Couples, Dict) :-
    findall(V, ( member(C, Couples), get_dict(Champ, C, V) ), Vs), msort(Vs, Vs1), clumped(Vs1, Cl),
    findall(K-N, ( member(V0-N, Cl), format(atom(K), "~w", [V0]) ), KNs), dict_pairs(Dict, c, KNs).

% ecrire_atomique(+[Fichier-Dicts]) : chaque fichier sous Fichier.tmp, puis tous renommés ; une erreur supprime les temporaires
ecrire_atomique(Sorties) :-
    maplist([F-_, F-T]>>atom_concat(F, '.tmp', T), Sorties, Paires),
    catch(( forall(member(F-Ds, Sorties), ( memberchk(F-T, Paires), ecrire_jsonl(T, Ds) )),
            forall(member(F-T, Paires), rename_file(T, F)) ),
          Err,
          ( forall(( member(_-T, Paires), exists_file(T) ), delete_file(T)), throw(Err) )).

% --- lecture ---------------------------------------------------------------------------------------------------------------
lire_jsonl(F, Ds) :-
    (   exists_file(F) -> true ; existence_error(file, F) ),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_lignes(S, Ds), close(S)).
lire_lignes(S, Ds) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> Ds = []
    ;   L == "" -> lire_lignes(S, Ds)
    ;   open_string(L, SL), json_read_dict(SL, D), close(SL), Ds = [D|Ds1], lire_lignes(S, Ds1)
    ).
ecrire_jsonl(F, Ds) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), forall(member(D, Ds), ( json_write_dict(S, D, [width(0)]), nl(S) )), close(S)).

lire_univers(F, Assoc) :-
    (   exists_file(F) -> true ; existence_error(file, F) ),
    read_file_to_string(F, Str, [encoding(utf8)]),
    split_string(Str, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
    (   Ls == [] -> domain_error(univers_non_vide, F) ; true ),
    findall(A-true, ( member(L, Ls), atom_string(A, L) ), Ps), list_to_assoc(Ps, Assoc).

% --- les textes de l'exécution : (Langue, Fiche, Type) -> enregistrement --------------------------------------------------
textes_de_l_execution(FP, Textes) :-
    lire_jsonl(FP, Rs),
    (   Rs == [] -> domain_error(execution_non_vide, FP) ; true ),
    maplist(texte_de, Rs, Textes0),
    pairs_keys(Textes0, Ks), sort(Ks, Ks1), length(Ks, N), length(Ks1, N1),
    (   N == N1 -> true ; domain_error(textes_distincts, FP) ),
    Textes = Textes0.
texte_de(R, t(L, F, G)-R) :- atom_string(L, R.langue), F = R.k, atom_string(G, R.g).

sort_textes(Textes, Tries) :-
    maplist([t(L, F, G)-R, k(L, F, G)-(t(L, F, G)-R)]>>true, Textes, Ks), msort(Ks, S), pairs_values(S, Tries).

verifier_attendus(Fichier, Textes) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), json_read_dict(S, Fiches), close(S)),
    findall(t(L, K, G), ( member(Fi, Fiches), atom_string(L, Fi.langue), K = Fi.k, member(G, [positif, negatif, indetermine]), get_dict(G, Fi, T), T \== null ), Att0),
    sort(Att0, Att), pairs_keys(Textes, Ks0), sort(Ks0, Ks),
    (   Att == Ks -> true
    ;   ord_subtract(Att, Ks, Man), ord_subtract(Ks, Att, Sur),
        domain_error(textes_attendus(manquants(Man), en_trop(Sur)), Fichier) ).

verifier_textes_des_couples(Textes, Couples) :-
    pairs_keys(Textes, Ks0), sort(Ks0, Ks),
    forall(member(C, Couples),
           (   atom_string(L, C.langue), atom_string(G, C.type_de_texte), K = t(L, C.fiche, G),
               (   memberchk(K, Ks) -> true ; domain_error(texte_inconnu_de_l_execution, K) ),
               memberchk(K-R, Textes),
               (   statut_texte(R, complet) -> true ; domain_error(couple_d_un_texte_non_complet, K) ) )).

% l'état d'un texte : complet | interrompu | erreur (le statut du codage de phase B : `v.statut`)
statut_texte(R, Etat) :-
    St = R.v.statut,
    (   memberchk(St, ["interrompu", "erreur"]) -> atom_string(Etat, St) ; Etat = complet ).

% --- univers et regroupement ---------------------------------------------------------------------------------------------
partition_univers(Univers, Couples, Dans, Hors) :-
    partition(dans_univers(Univers), Couples, Dans, Hors).

dans_univers(Univers, C) :- atom_string(A, C.notation), get_assoc(A, Univers, _).

par_texte(Couples, Groupes) :-
    findall(t(L, F, G)-C, ( member(C, Couples), atom_string(L, C.langue), F = C.fiche, atom_string(G, C.type_de_texte) ), Ps),
    keysort(Ps, Tries), group_pairs_by_key(Tries, Gs), list_to_assoc(Gs, Groupes).

% --- sorties -------------------------------------------------------------------------------------------------------------
% O.jsonl : triée par (langue, fiche, type_de_texte, rang) ; le type de texte dans l'ordre lexicographique (indetermine, negatif, positif), comme le lot 1
lignes_o(Version, SO, TextesTries, Groupes, Lignes, comptes(Pairs)) :-
    findall(NL-Niveau-Ligne,
            ( member(t(L, F, G)-_, TextesTries), get_assoc(t(L, F, G), Groupes, Cs0), classer_texte(Cs0, SO, Cl),
              member(Rg-C, Cl),
              details_ordinal(C, SO, D), Niveau = C.niveau,
              atom_string(La, C.langue), Tt = C.type_de_texte,
              Ligne = _{systeme: "O", version: Version, langue: La, fiche: C.fiche, type_de_texte: Tt, notation: C.notation, score: C.score, rang: Rg, details: D},
              NL = L-G ),
            Triplets),
    findall(NL-Niveau, member(NL-Niveau-_, Triplets), Pairs),
    findall(Ligne, member(_-_-Ligne, Triplets), Lignes).

lignes_textes(Version, TextesTries, Groupes, Lignes) :-
    findall(D,
            (   member(t(L, F, G)-R, TextesTries),
                statut_texte(R, Etat),
                (   get_assoc(t(L, F, G), Groupes, Cs) -> length(Cs, N) ; N = 0 ),
                temps(R, Cpu, Mur),
                D0 = _{systeme: "O", version: Version, langue: L, fiche: F, type_de_texte: G, etat: Etat, temps_cpu: Cpu, temps_mur: Mur, nombre_couples: N},
                (   Etat == complet -> D = D0
                ;   get_dict(interruption, R.v, I), get_dict(phase, R.v, P) -> D = D0.put(_{interruption: I, phase: P})
                ;   D = D0 ) ),
            Lignes).

% temps_cpu et temps_mur d'un texte : le champ `mesure` (A6) ; le temps de l'analyse UDPipe par lot de langue n'y est pas
temps(R, Cpu, Mur) :-
    (   get_dict(mesure, R, Me) -> true ; existence_error(champ_du_texte, mesure) ),
    Mur = Me.total_mur,
    Cl = Me.lecture.cpu,
    (   Me.codage == null -> Cc = 0 ; Cc = Me.codage.cpu ),
    Cpu is Cl + Cc.

% le résumé : comptes par niveau, par langue et type ; accord de la vue (c) (s1_b2) avec la classe d'usage appui_lexical_direct
resume(comptes(Pairs), Dans, Hors, TextesTries, SO, Res) :-
    length(Pairs, NE), length(Hors, NH), length(TextesTries, NT),
    findall(N, member(_-N, Pairs), Ns), msort(Ns, Ns1), clumped(Ns1, CNiv0),
    findall(K-V, ( member(K0, CNiv0), K0 = N0-V, format(atom(K), "niveau_~w", [N0]) ), CNiv1), dict_pairs(CNiv, c, CNiv1),
    findall(LG, ( member(L-G-_, Pairs), format(atom(LG), "~w|~w", [L, G]) ), LGs), msort(LGs, LGs1), clumped(LGs1, CLG0),
    dict_pairs(CLG, c, CLG0),
    aggregate_all(count, ( member(C, Dans), s1_sans_classe(C) ), D1),
    aggregate_all(count, ( member(C, Dans), classe_sans_s1(C) ), D2),
    aggregate_all(count, ( member(C, Dans), get_dict(exploitable, C, true) ), NEx),
    ( memberchk(pref_disponible(Pd), SO) -> true ; Pd = false ),
    Res = _{couples_ecrits: NE, couples_hors_univers: NH, textes: NT, par_niveau: CNiv, par_langue_type: CLG, pref_disponible: Pd,
            s1_b2_sans_classe_appui_lexical_direct: D1, classe_appui_lexical_direct_sans_s1_b2: D2, exploitables: NEx}.

s1_sans_classe(C) :- get_dict(s1_b2, C, true), get_dict(classe_d_usage, C, Cl), Cl \== "appui_lexical_direct".
classe_sans_s1(C) :- get_dict(s1_b2, C, false), get_dict(classe_d_usage, C, "appui_lexical_direct").
