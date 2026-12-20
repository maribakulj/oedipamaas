/*  L'extraction des candidats de K pour le jeu de sélection contextuelle (SEL, X7.0) : pour chaque triplet (langue, catégorie, lemme),
    les nœuds que rend K:sens/4 (spécification : sel_jeu/SPEC_OUTIL_CANDIDATS_K.md ; unités : PROTOCOLE_SEL.md, § 4.3 ; docs/ETUDE_SELECTION_CONTEXTUELLE.md,
    § 4.2 et § 4.3), avec de quoi les identifier, les dédoublonner et les relier à leurs glosses.

        swipl outils/sel/candidats_k.pl MOTS.tsv SORTIE_DOSSIER --k DOSSIER_K [--k-essai] [--ecraser]
                                       [--base DOSSIER_BASE] [--alternatives ALTERNATIVES.jsonl]

    MOTS.tsv : en-tête `langue<TAB>cat<TAB>lemme`, UTF-8, un triplet distinct par ligne (langue fr|en, cat n|v|a, lemme non vide, lu comme un ATOME TEL QUEL :
    K:sens/4 calcule la clé). Un triplet mal formé ou répété arrête l'outil (code 2), sans sortie.
    --k DOSSIER_K est obligatoire : aucun repli vers l'adaptateur historique ni vers un autre K ; un K refusé (non chargeable, usage d'essai sans --k-essai) : code 2.
    --base : dossier de la base de l'état ; il n'est pas lu par K:sens/4, son empreinte (SHA-256 de ses fichiers) n'est que recopiée au manifeste.
    --alternatives : le contrôle de cohérence du § 5.3 de la spécification (alternatives.jsonl de l'état : champs w, cat, lq, alts[].s0) ; écrit
        controle_alternatives.json ; une absence est rapportée, jamais corrigée.
    SORTIE_DOSSIER doit être neuf (sauf --ecraser).

    Sorties : candidats_k.tsv, mots_k.tsv, MANIFESTE_candidats.json (voir la spécification, § 4). AUCUN filtrage : ni plafond, ni exclusion d'un sens ouvert, de l'AAT ou d'un
    statut (SEL.Q3) ; l'absence d'un sens n'est jamais sa négation. Le dédoublonnage des fiches est fait par le consommateur.

    Écarts et précisions par rapport à la spécification (à ratifier) :
      - candidats_k.tsv : une colonne finale `appuis` (les éléments de la provenance rendue par K:fondement/2, en write_canonical : les relations `rel('rel:…')` ou
        les sens ouverts `ouvert(Ressource, Id)`) ; elle n'est pas dans la liste de colonnes de la spécification ;
      - colonne `ressources` : les ressources que K:fondement/2 nomme (un sens ouvert : `ouvert(Ressource, Id)`) ; pour un nœud lexicalisé, la provenance ne cite que des
        identifiants de relations (`rel(…)`), dont la ressource n'est pas exposée par l'interface : `NA` (l'outil ne relit pas k.pl) ;
      - mots_k.tsv : trois colonnes finales (`retenu`, `lexique_partiel`, `statut`) qui distinguent un mot sans sens dans un K à lexique partiel d'un mot inconnu ;
      - `test` du manifeste vaut true quand le K porte usage(tests) (essai, accepté par --k-essai), false sinon.

    Précisions de mise en oeuvre (à ratifier dans la spécification) :
      - la colonne `appuis` est RÉSERVÉE À L'ANALYSE : c'est une provenance, que PROTOCOLE_SEL.md, § 5.1, interdit de montrer à un annotateur. Elle ne doit jamais
        figurer dans ce que voit un annotateur (pilote_tirer ne l'affiche pas) ; tout nouveau consommateur destiné à l'annotation doit l'écarter ;
      - les options --k-essai, --base et --alternatives ne sont pas prévues au § 3 de la spécification : --k-essai autorise un K d'usage d'essai (imposé par choix_k.pl) ;
        --base recopie l'empreinte de la base de l'état au manifeste ; --alternatives réalise le contrôle du § 5.3 ;
      - un refus (code 2) n'écrit rien : tout ce qui peut être refusé (triplets, K, base, alternatives, git, manifeste de K) l'est avant la première écriture ;
        --ecraser supprime d'abord les quatre fichiers connus de l'outil (aucun fichier périmé, notamment controle_alternatives.json) ; `ecraser` est au bloc `execution` du manifeste ;
      - les chemins du manifeste (k, mots_tsv, base, alternatives) sont absolus ;
      - git indisponible : `code.commit` vaut "git_indisponible" et `fichier_modifie_depuis_le_commit` null (avertissement sur la sortie d'erreur) ; l'outil ne refuse pas,
        l'empreinte `sha256_candidats_k_pl` désigne alors seule le code.
    Comportement de K observé (constat de revue, non corrigé : K n'est pas dans le périmètre de l'outil) : K:sens/4 rend 0 sens pour `arc en ciel` et `arc_en_ciel` et 5 pour
    `arc-en-ciel`, bien que la spécification lise `_` et `-` comme des espaces : la clé est calculée par cles_du_mot/2 de K. L'outil passe le lemme tel quel ; le consommateur ne doit pas
    supposer que des écritures voisines d'un même mot donnent les mêmes candidats.
    Lancer avec LC_ALL=C.UTF-8 (le chargement du socle l'exige). Mémoire : le K de E7 se charge avec un pic d'environ 6,6 Go (ulimit -v 9000000, une exécution à la fois).  */
:- initialization(main, main).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(oedipamaas)).
:- use_module(library(json)).
:- use_module(library(crypto)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module('../noyau/choix_k').
:- encoding(utf8).

version_outil('candidats_k 1.0').

main :-
    set_stream(user_output, encoding(utf8)), set_stream(user_error, encoding(utf8)),
    current_prolog_flag(argv, Argv),
    catch(executer(Argv), error(E, Ctx), echec(E, Ctx)).

echec(E, Ctx) :-
    format(user_error, "candidats_k : erreur : ~q~n", [E]),
    ( nonvar(Ctx), Ctx = context(_, Msg), nonvar(Msg) -> format(user_error, "  ~w~n", [Msg]) ; true ),
    halt(2).

refus(Terme) :- throw(error(Terme, _)).

executer(Argv) :-
    get_time(T0),
    (   Argv = [Mots, Sortie|Args] -> true
    ;   refus(usage_incorrect('swipl outils/sel/candidats_k.pl MOTS.tsv SORTIE_DOSSIER --k DOSSIER_K [--k-essai] [--ecraser] [--base DOSSIER] [--alternatives FICHIER]'))
    ),
    options_k(Args, Opts, Rest),
    options_propres(Rest, Propres),
    verifier_options(Opts),
    sortie_dossier_neuve(Sortie, Opts),
    lire_triplets(Mots, Triplets),
    % la base : refus (introuvable, vide) avant toute écriture
    (   get_dict(base, Propres, B)
    ->  (   exists_directory(B) -> empreinte_dossier(B, Base) ; refus(base_introuvable(B)) )
    ;   Base = null ),
    ( ( get_dict(alternatives, Propres, A), \+ exists_file(A) ) -> refus(alternatives_introuvable(A)) ; true ),
    % le chargement : refusé (code 2, avant toute écriture) si K n'est pas chargeable
    valider_et_choisir_k(Opts, KInfo), k_module(KInfo, K), k_mode_json(KInfo, Km),
    get_time(T1),
    extraire(K, Triplets, Rows, Mots_k),
    controler_fidelite(K, Triplets, Rows, Mots_k),
    get_time(T2),
    ( get_dict(alternatives, Propres, Alt) -> controle_alternatives(Alt, Triplets, Rows, Ctl) ; Ctl = aucun ),
    ecrire_sorties(Sortie, Mots, Opts, Base, K, Km, KInfo, Rows, Mots_k, Ctl, t(T0, T1, T2)),
    length(Triplets, NT), length(Rows, NR),
    format("~d triplets, ~d candidats : ~w~n", [NT, NR, Sortie]).

% --- les options -------------------------------------------------------------------------------------------------------------------
options_propres(Rest, Dict) :- options_propres_(Rest, Ps), dict_pairs(Dict, o, Ps).
options_propres_([], []).
options_propres_(['--base', V|R], [base-V|Ps]) :- !, options_propres_(R, Ps).
options_propres_(['--alternatives', V|R], [alternatives-V|Ps]) :- !, options_propres_(R, Ps).
options_propres_(R, _) :- refus(usage_incorrect(arguments_inconnus(R))).

verifier_options(Opts) :-
    (   get_dict(k, Opts, K) -> true ; refus(usage_incorrect('--k DOSSIER_K est obligatoire : aucun repli vers un autre K')) ),
    (   K == historique -> refus(usage_incorrect('--k historique : refusé (aucun repli vers l\'adaptateur historique)')) ; true ),
    (   get_dict(k_convention, Opts, _) -> refus(usage_incorrect('--k-convention : sans objet pour un K compilé')) ; true ).

% SORTIE_DOSSIER doit être neuf (comme sortie_neuve/2, pour un dossier)
sortie_dossier_neuve(Sortie, Opts) :-
    (   ( exists_directory(Sortie) ; exists_file(Sortie) ), \+ get_dict(ecraser, Opts, true)
    ->  throw(error(permission_error(ecraser, dossier_de_sortie, Sortie), context(_, 'le dossier existe : une sortie ancienne ne se réécrit pas ; choisir un nouveau dossier, ou --ecraser')))
    ;   true ),
    (   exists_file(Sortie) -> refus(sortie_est_un_fichier(Sortie)) ; true ).

% --- la lecture des triplets ---------------------------------------------------------------------------------------------------------
lire_triplets(Fichier, Triplets) :-
    (   exists_file(Fichier) -> true ; refus(mots_introuvable(Fichier)) ),
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), read_string(S, _, Texte), close(S)),
    split_string(Texte, "\n", "", Ls0),
    (   append(Ls1, [""], Ls0) -> true ; refus(mots_sans_fin_de_ligne(Fichier)) ),
    (   Ls1 = [Entete|Ls] -> true ; refus(mots_vide(Fichier)) ),
    (   Entete == "langue\tcat\tlemme" -> true ; refus(mots_entete_inattendu(Entete)) ),
    (   Ls == [] -> refus(mots_sans_triplet(Fichier)) ; true ),
    triplets_lignes(Ls, 2, Ts),
    msort(Ts, Tri), sort(Ts, TriU),
    (   length(Tri, N), length(TriU, N) -> true
    ;   findall(T, ( append(_, [T, T|_], Tri) ), [T1|_]), refus(triplet_repete(T1))
    ),
    Triplets = TriU.

triplets_lignes([], _, []).
triplets_lignes([L|Ls], N, [t(Lg, Cat, Lemme)|Ts]) :-
    split_string(L, "\t", "", Cs),
    (   Cs = [LgS, CatS, LemmeS] -> true ; refus(triplet_mal_forme(ligne(N), L)) ),
    atom_string(Lg, LgS), atom_string(Cat, CatS),
    (   memberchk(Lg, [fr, en]) -> true ; refus(triplet_mal_forme(ligne(N), langue_inconnue(LgS))) ),
    (   memberchk(Cat, [n, v, a]) -> true ; refus(triplet_mal_forme(ligne(N), categorie_inconnue(CatS))) ),
    (   LemmeS == "" -> refus(triplet_mal_forme(ligne(N), lemme_vide)) ; true ),
    string_codes(LemmeS, Codes),
    (   ( memberchk(0'\r, Codes) ; memberchk(0, Codes) ; memberchk(0xFFFD, Codes) )
    ->  refus(triplet_mal_forme(ligne(N), caractere_interdit(LemmeS))) ; true ),
    atom_string(Lemme, LemmeS),
    N1 is N + 1, triplets_lignes(Ls, N1, Ts).

% --- l'extraction : K:sens/4, rien d'autre --------------------------------------------------------------------------------------------
extraire(K, Triplets, Rows, Mots) :-
    findall(Mot-Rs, ( member(T, Triplets), mot_rows(K, T, Mot, Rs) ), Paires),
    pairs_keys_values(Paires, Mots, RowsListes), append(RowsListes, Rows).

mot_rows(K, t(L, Cat, Lemme), mot(L, Cat, Lemme, N, Retenu, Partiel, Statut), Rs) :-
    findall(Nd, K:sens(L, Cat, Lemme, Nd), Ns0), sort(Ns0, Ns),
    maplist(ligne(K, L, Cat, Lemme), Ns, Rs), length(Rs, N),
    (   K:retenu(L, Cat, Lemme) -> Retenu = oui ; Retenu = non ),
    (   K:lexique_partiel(L) -> Partiel = oui ; Partiel = non ),
    statut(N, Retenu, Partiel, Statut).

statut(N, _, _, avec_sens) :- N > 0, !.
statut(0, oui, _, retenu) :- !.
statut(0, _, oui, lexique_partiel) :- !.
statut(0, _, _, inconnu).

ligne(K, L, Cat, Lemme, Nd, c(L, Cat, Lemme, Noeud, Nature, Id, Fond, Ress, Appuis)) :-
    ecrit_canonique(Nd, Noeud),
    nature_et_id(Nd, Nature, Id),
    findall(F, K:fondement(sens(L, Cat, Lemme, Nd), F), Fs),
    (   Fs = [F0] -> true ; refus(fondement_non_unique(sens(L, Cat, Lemme, Nd), Fs)) ),
    fondement_texte(F0, Fond, Prov),
    ressources_et_appuis(Prov, Ress, Appuis).

ecrit_canonique(T, S) :- with_output_to(string(S), write_canonical(T)).

% nature et identifiant de ressource (spécification, § 4)
nature_et_id(N, wordnet, Id) :- integer(N), !,
    P is N // 100000000, Off is N mod 100000000,
    (   nth1(P, [n, v, a, r], Pos) -> true ; refus(noeud_entier_hors_convention(N)) ),
    format(atom(Off8), '~`0t~d~8|', [Off]),
    atomic_list_concat(['wn30:', Off8, -, Pos], Id),
    (   k_commun:noeud_wn(Id, N) -> true ; refus(identifiant_wordnet_non_inversible(N, Id)) ).
nature_et_id(ouvert(Id), Nature, Id) :- !,
    (   atom(Id) -> true ; refus(ouvert_sans_identifiant_atomique(Id)) ),
    (   atom_concat('wn30:', _, Id) -> Nature = ouvert_wordnet
    ;   atom_concat('http://kaiko.getalp.org/dbnary/', _, Id) -> Nature = ouvert_dbnary
    ;   Nature = ouvert_autre ).
nature_et_id(N, aat, N) :- atom(N), atom_concat('aat:', _, N), !.
nature_et_id(N, _, _) :- refus(noeud_de_nature_non_prevue(N)).

fondement_texte(attestee(P), attestee, P) :- !.
fondement_texte(postulat(_, P), postulat, P) :- !.
fondement_texte(hypothese(Nat, P, _), Texte, P) :- !, atom_concat('hypothese:', Nat, Texte).
fondement_texte(F, _, _) :- refus(fondement_de_forme_inconnue(F)).

% la provenance rendue par K:fondement/2 : prov_k(Items, Jugements). Les ressources ne sont connues que pour les sens ouverts, ouvert(Ressource, Id).
ressources_et_appuis(prov_k(Items, _), Ress, Appuis) :-
    ecrit_canonique(Items, Appuis),
    (   Items \== [], forall(member(I, Items), I = ouvert(_, _))
    ->  findall(R, member(ouvert(R, _), Items), Rs0), sort(Rs0, Rs), atomic_list_concat(Rs, '+', Ress)
    ;   Ress = 'NA' ).

% --- les contrôles --------------------------------------------------------------------------------------------------------------------
% fidélité (§ 5.1) : pour chaque triplet, l'ensemble des nœuds est exactement celui de K:sens/4 ; n_sens est le nombre de lignes du triplet
controler_fidelite(K, Triplets, Rows, Mots) :-
    forall(member(mot(L, Cat, Lemme, N, _, _, _), Mots),
           (   aggregate_all(count, member(c(L, Cat, Lemme, _, _, _, _, _, _), Rows), NL),
               findall(Nd, K:sens(L, Cat, Lemme, Nd), Ns0), sort(Ns0, Ns), length(Ns, NN),
               (   N =:= NL, N =:= NN -> true ; refus(n_sens_incoherent(L, Cat, Lemme, N, NL, NN)) ) )),
    length(Triplets, NT), length(Mots, NM),
    ( NT =:= NM -> true ; refus(triplets_perdus(NT, NM)) ).

controle_alternatives(Fichier, Triplets, Rows, ctl(Fichier, Sha, NEnr, NVerif, NRepli, Absences)) :-
    crypto_file_hash(Fichier, Sha, [algorithm(sha256), encoding(octet)]),
    % les nœuds de chaque triplet, sous leurs écritures `~w` (l'entier, l'atome, ouvert(Id) non quoté : la forme d'alternatives.jsonl)
    findall(t(L, Cat, Lemme)-S,
            ( member(c(L, Cat, Lemme, Noeud, _, _, _, _, _), Rows), term_string(Nd, Noeud), forme_w(Nd, S) ), Paires),
    list_to_assoc([], A0), foldl(ajouter_noeud, Paires, A0, Index),
    setup_call_cleanup(open(Fichier, read, In, [encoding(utf8)]), lire_jsonl(In, Recs), close(In)),
    findall(R, ( member(R, Recs), triplet_de(R, T), memberchk(T, Triplets) ), Dans),
    length(Dans, NEnr),
    findall(T-S0, ( member(R, Dans), triplet_de(R, T), member(Alt, R.alts), string_s0(Alt, S0) ), Vs0), sort(Vs0, Vs),
    partition([_-S0]>>sub_string(S0, 0, _, _, "mot("), Vs, Replis, AVerifier),
    length(Replis, NRepli), length(AVerifier, NVerif),
    findall(absence(L, Cat, Lemme, S0),
            ( member(t(L, Cat, Lemme)-S0, AVerifier),
              (   get_assoc(t(L, Cat, Lemme), Index, Set), memberchk(S0, Set) -> fail ; true ) ),
            Absences).

forme_w(Nd, S) :- format(string(S), "~w", [Nd]).
ajouter_noeud(T-S, A0, A) :- ( get_assoc(T, A0, Set0) -> true ; Set0 = [] ), put_assoc(T, A0, [S|Set0], A).
triplet_de(R, t(L, Cat, W)) :- atom_string(L, R.lq), atom_string(Cat, R.cat), atom_string(W, R.w).
string_s0(Alt, S0) :- ( string(Alt.s0) -> S0 = Alt.s0 ; format(string(S0), "~w", [Alt.s0]) ).
lire_jsonl(In, Recs) :-
    read_line_to_string(In, L),
    (   L == end_of_file -> Recs = []
    ;   L == "" -> lire_jsonl(In, Recs)
    ;   open_string(L, SS), json_read_dict(SS, R), close(SS), Recs = [R|Rs], lire_jsonl(In, Rs) ).

% --- les sorties -------------------------------------------------------------------------------------------------------------------------
ecrire_sorties(Sortie, MotsFichier, Opts, Base, K, Km, KInfo, Rows, Mots, Ctl, t(T0, T1, T2)) :-
    % tout ce qui peut être refusé est calculé AVANT la première écriture (code, manifeste de K, empreinte de MOTS.tsv ; la base l'est dans executer/1)
    crypto_file_hash(MotsFichier, ShaMots, [algorithm(sha256), encoding(octet)]),
    code_du_repo(Code),
    manifeste_k(K, Mk),
    directory_file_path(Sortie, 'candidats_k.tsv', FC),
    directory_file_path(Sortie, 'mots_k.tsv', FM),
    directory_file_path(Sortie, 'MANIFESTE_candidats.json', FJ),
    directory_file_path(Sortie, 'controle_alternatives.json', FA),
    ( exists_directory(Sortie) -> true ; make_directory_path(Sortie) ),
    % --ecraser : les quatre fichiers connus de l'outil sont supprimés d'abord, pour qu'aucun fichier périmé ne reste (controle_alternatives.json d'une exécution antérieure)
    forall(member(F0, [FC, FM, FJ, FA]), ( exists_file(F0) -> delete_file(F0) ; true )),
    setup_call_cleanup(open(FC, write, S1, [encoding(utf8), newline(posix)]), ecrire_candidats(S1, Rows), close(S1)),
    setup_call_cleanup(open(FM, write, S2, [encoding(utf8), newline(posix)]), ecrire_mots(S2, Mots), close(S2)),
    (   Ctl = ctl(Fa, ShaA, NEnr, NVerif, NRepli, Abs)
    ->  maplist([absence(L, C, Le, S0), _{langue: L, cat: C, lemme: Le, s0: S0}]>>true, Abs, AbsJ),
        length(Abs, NAbs),
        absolute_file_name(Fa, FaA), atom_string(FaA, FaS),
        setup_call_cleanup(open(FA, write, S4, [encoding(utf8), newline(posix)]),
                           ( json_write_dict(S4, _{alternatives: FaS, sha256: ShaA, enregistrements_du_jeu: NEnr, s0_verifies: NVerif,
                                                   repli_d20_ignores: NRepli, absences_n: NAbs, absences: AbsJ}, [width(0)]), nl(S4) ), close(S4))
    ;   NAbs = null, NVerif = null, NRepli = null, NEnr = null
    ),
    crypto_file_hash(FC, ShaC, [algorithm(sha256), encoding(octet)]), crypto_file_hash(FM, ShaM, [algorithm(sha256), encoding(octet)]),
    length(Rows, NR), length(Mots, NT),
    aggregate_all(count, member(mot(_, _, _, 0, _, _, _), Mots), N0),
    get_dict(usage, KInfo, Usage),
    ( Usage == "tests" -> Test = true ; Test = false ),
    get_time(T3), format_time(string(Date), '%FT%T%:z', T3),
    pic_memoire(Pic),
    Duree is T3 - T0, DChg is T1 - T0, DExt is T2 - T1,
    ( get_dict(ecraser, Opts, true) -> Ecr = true ; Ecr = false ),
    get_dict(k, Opts, Kdir0), absolute_file_name(Kdir0, KdirA), atom_string(KdirA, Kdir),
    absolute_file_name(MotsFichier, MotsA), atom_string(MotsA, MotsS),
    ( Ctl == aucun -> Fait = false ; Fait = true ),
    Manifeste = _{ test: Test,
                   outil: _{nom: "candidats_k", version: "1.0", specification: "sel_jeu/SPEC_OUTIL_CANDIDATS_K.md"},
                   code: Code,
                   k: _{ chemin: Kdir, empreinte_k: Mk.empreinte_k, empreinte_k_pl: Mk.empreinte_k_pl, version: Km.version, mode: Km.mode, usage: Km.usage,
                         module: Km.module },
                   base: Base,
                   entrees: _{mots_tsv: _{chemin: MotsS, sha256: ShaMots}},
                   sorties: _{candidats_k_tsv: _{sha256: ShaC, lignes: NR}, mots_k_tsv: _{sha256: ShaM, lignes: NT}},
                   comptes: _{triplets: NT, lignes_candidats: NR, triplets_a_0_sens: N0,
                              controle_alternatives: _{fait: Fait, enregistrements_du_jeu: NEnr, s0_verifies: NVerif, repli_d20_ignores: NRepli, absences: NAbs}},
                   colonne_ressources: "NA pour un nœud lexicalisé : la provenance de K:fondement/2 ne cite que des identifiants de relations ; la ressource d'un sens ouvert est celle d'ouvert(Ressource, Id)",
                   execution: _{ecraser: Ecr, date: Date, duree_s: Duree, duree_chargement_s: DChg, duree_extraction_s: DExt, pic_memoire_ko: Pic} },
    setup_call_cleanup(open(FJ, write, S3, [encoding(utf8), newline(posix)]), ( json_write_dict(S3, Manifeste, [width(0)]), nl(S3) ), close(S3)).

ecrire_candidats(S, Rows) :-
    format(S, "langue\tcat\tlemme\tnoeud\tnature\tidentifiant\tfondement\tressources\tappuis~n", []),
    forall(member(c(L, Cat, Le, Noeud, Nat, Id, Fo, Re, Ap), Rows),
           format(S, "~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w~n", [L, Cat, Le, Noeud, Nat, Id, Fo, Re, Ap])).

ecrire_mots(S, Mots) :-
    format(S, "langue\tcat\tlemme\tn_sens\tretenu\tlexique_partiel\tstatut~n", []),
    forall(member(mot(L, Cat, Le, N, Re, Pa, St), Mots), format(S, "~w\t~w\t~w\t~d\t~w\t~w\t~w~n", [L, Cat, Le, N, Re, Pa, St])).

manifeste_k(K, _{empreinte_k: H, empreinte_k_pl: Hk}) :-
    K:manifeste(M),
    (   memberchk(empreinte_k(H0), M) -> atom_string(H0, H) ; refus(manifeste_de_k_sans_empreinte) ),
    (   memberchk(sortie('k.pl', Hk0, _), M) -> atom_string(Hk0, Hk) ; Hk = "NA" ).

% le code : le commit du dépôt, l'état du fichier de l'outil (modifié ou non depuis ce commit), son empreinte
code_du_repo(_{commit: Commit, fichier_modifie_depuis_le_commit: Mod, sha256_candidats_k_pl: Sha}) :-
    source_file(main, F), file_directory_name(F, Dir),
    crypto_file_hash(F, Sha, [algorithm(sha256), encoding(octet)]),
    % git indisponible (absent, hors dépôt, échec) : le commit est marqué « git_indisponible » et l'état du fichier null, jamais « inconnu » ni « non modifié » ;
    % un avertissement va sur la sortie d'erreur ; l'empreinte sha256_candidats_k_pl désigne alors seule le code
    (   git(Dir, ['rev-parse', 'HEAD'], C0)
    ->  atom_string(C0, Commit),
        (   git(Dir, ['status', '--porcelain', '--', F], St)
        ->  ( St == '' -> Mod = false ; Mod = true )
        ;   Mod = null )
    ;   Commit = "git_indisponible", Mod = null,
        format(user_error, "candidats_k : avertissement : git indisponible, commit du code non renseigné au manifeste~n", []) ).

git(Dir, Args, Out) :-
    catch(( process_create(path(git), ['-C', Dir|Args], [stdout(pipe(O)), stderr(null), process(Pid)]),
            read_string(O, _, S0), close(O), process_wait(Pid, exit(0)),
            split_string(S0, "", " \n", [S1]), atom_string(Out, S1) ),
          _, fail), !.

% la base : SHA-256 des SHA-256 (chemin relatif, empreinte) de ses fichiers triés
empreinte_dossier(Dossier0, _{chemin: DS, fichiers: N, sha256: H, lue_par_l_outil: false}) :-
    absolute_file_name(Dossier0, Dossier, [file_type(directory)]),
    atom_concat(Dossier, '/', Pref), atom_length(Pref, LP),
    findall(Rel-Sha, ( directory_member(Dossier, F, [recursive(true), file_type(regular)]),
                       sub_atom(F, LP, _, 0, Rel), crypto_file_hash(F, Sha, [algorithm(sha256), encoding(octet)]) ), Ps0),
    msort(Ps0, Ps), length(Ps, N),
    (   N > 0 -> true ; refus(base_vide(Dossier)) ),
    findall(Ligne, ( member(R-S, Ps), format(string(Ligne), "~w\t~w\n", [R, S]) ), Ls), atomic_list_concat(Ls, Txt),
    crypto_data_hash(Txt, H, [algorithm(sha256), encoding(utf8)]),
    atom_string(Dossier, DS).

pic_memoire(Ko) :-
    (   catch(setup_call_cleanup(open('/proc/self/status', read, S), read_string(S, _, T), close(S)), _, fail),
        split_string(T, "\n", "", Ls), member(L, Ls), string_concat("VmHWM:", Rest, L),
        split_string(Rest, " ", " \t", Ps), member(P, Ps), number_string(Ko, P)
    ->  true
    ;   Ko = null ).
