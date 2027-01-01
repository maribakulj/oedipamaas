:- encoding(utf8).
/*  Tests de spécification des invariants de K (docs/SPECIFICATION_K.md, version 0.2, § 6 surtout, et §§ 2 à 4).

    BOÎTE NOIRE : le constructeur est lancé comme une commande,
        swipl oedipamaas/k/construire.pl --config CONFIG.pl --sortie DOSSIER [--diffusion interne|publique]
    et seuls ses codes de sortie (§ 6.3) et ses quatre fichiers de sortie (k.pl, manifeste.pl, violations.pl, rapport.txt)
    sont observés. Les attendus viennent de la spécification, jamais du code testé ni de ses sorties. Le code n'a été lu
    que pour son interface : la syntaxe de la configuration (configs/verticale.pl), les schémas de termes de format_k.pl
    et la signature de valider/3.

    Les ressources sont synthétiques et inventées (tests/plunit/donnees_k/) : aucune entrée d'une ressource réelle.
    Les variantes (les mutants du rapport de robustesse, § 6.1) sont fabriquées en mémoire à partir de ces fichiers.

    Les mutants d'un K déjà construit (un vote amputé, un statut, un fait compilé sans appui…) ne peuvent pas entrer par la
    commande, qui ne relit aucun K en entrée (sauf les jugements de k.pl, pour INV-J1) : ils sont soumis à
    valider/3, l'interface de K3 documentée dans valider.pl, sur les termes de k.pl relus (groupe k_mutants).

    GÉNÉRATIF. Les propriétés générales tirent des lemmes au hasard ; graine fixe 20261129, ou OEDIPAMAAS_GRAINE_K ;
    nombre d'itérations 5, ou OEDIPAMAAS_K_CAS. Un échec écrit la graine et les lemmes sur la sortie d'erreur.
    OEDIPAMAAS_K_CONSTRUIRE, OEDIPAMAAS_K_VALIDER : chemins d'un autre construire.pl et d'un autre valider.pl (par défaut ceux du
    dépôt ; sert à éprouver les tests sur des copies mutées) ; OEDIPAMAAS_K_CONSERVER : ne pas
    effacer les dossiers de travail (pour diagnostiquer).

    Les marques « DOUTE : » signalent une règle dont la spécification ne fixe pas l'attendu : le test porte la lecture de
    son auteur, et le doute est rapporté. */
:- use_module(library(plunit)).
:- use_module(library(readutil)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(sha)).
:- use_module(library(random)).
:- use_module('../../oedipamaas/k/connaissances_k', []).
:- use_module('../../oedipamaas/k/format_k', []).

:- dynamic ici_/1, a_nettoyer/1, base_run_/1.
:- prolog_load_context(directory, D), assertz(ici_(D)).
:- at_halt(( getenv('OEDIPAMAAS_K_CONSERVER', _) -> true ; forall(retract(a_nettoyer(D)), catch(delete_directory_and_contents(D), _, true)) )).

% =====================================================================================================================
% PARTIE 1 : la configuration et le jeu de base (la syntaxe est celle de configs/verticale.pl)
% =====================================================================================================================
%
% Un scénario est sc(Fichiers, Config, Jugements, Empreintes) :
%   Fichiers    : Cle-Contenu, avec Cle parmi wn, wolf, db_onto, db_enh, db_lime, aat_h, aat_s, aat_t ;
%                 Contenu : une chaîne UTF-8, ou octets(Liste) (les octets avant compression pour db_* et aat_*),
%                 ou bz2_tronque(Chaine) (une archive bz2 amputée de ses derniers octets).
%   Config      : la liste des termes de la configuration ; chemin(Nom) est remplacé par le chemin absolu à l'écriture.
%   Jugements   : le texte du fichier des jugements.
%   Empreintes  : Cle-Spec, Cle parmi wn, wolf, db_onto, db_enh, db_lime, aat_zip ; Spec : h(Hex) | h_de(Chaîne) | aucune
%                 (par défaut : l'empreinte exacte du fichier écrit).

fichiers_de_base([wn-'wordnet30.data', wolf-'wolf.tab', db_onto-'dbnary_ontolex.ttl', db_enh-'dbnary_enhancement.ttl',
                  db_lime-'dbnary_lime.ttl', aat_h-'aat_hierarchie.nt', aat_s-'aat_sujets.nt', aat_t-'aat_termes.nt']).

v_wolf('essai 1.0 (fra)').
v_db('extraction essai du dump 20261101').
v_aat('essai, Last-Modified 17/10/2026').

config_de_base([
    config(nom_de_la_configuration, 'essai synthetique'),
    config(pivot, wordnet30),
    config(perimetre_restreint, true),
    config(familles_editoriales, [wordnet, thesaurus]),
    config(jugements, 'jugements.pl'),
    config(redaction_fichier, 'config.pl'),
    historique(aucun, 'configuration d essai : aucun historique tenu hors de la sortie'),
    k_nomme(k_essai, [wordnet30, wolf, dbnary_fr, aat, redaction], [attestee], [postulat_a, postulat_b], iconographie_fr, attestees_seules),
    regle_statut(statut_effectif_0_1, '0.1', 'regle du statut effectif de l essai'),
    regle_passage('regle:hyperonymie_vers_inclusion_0_1', '0.1', 'l hyperonymie nominale de l essai vaut inclusion',
                  'justification de l essai', hyperonymie, inclusion,
                  [instance_n_est_pas_une_inclusion, hierarchie_documentaire_n_est_jamais_une_inclusion]),
    ressource(wordnet30, '3.0', 'licence WordNet de l essai', wordnet, 'https://example.invalid/wordnet', '2026-11-23'),
    ressource(wolf, 'essai 1.0 (fra)', 'CeCILL-C', wolf, 'https://example.invalid/wolf', '2026-11-24'),
    ressource(dbnary_fr, 'extraction essai du dump 20261101', 'CC BY-SA 4.0', dbnary, 'https://example.invalid/dbnary', '2026-11-28'),
    ressource(aat, 'essai, Last-Modified 17/10/2026', 'ODC-By 1.0', thesaurus, 'https://example.invalid/aat', '2026-11-28'),
    ressource(redaction, '0.1', 'propre au projet', redaction, 'ecrit a la main', '2026-11-29'),
    licence(wordnet30, 'licence WordNet de l essai', oui, non, avec_attribution),
    licence(wolf, 'CeCILL-C', oui, oui, partage_identique),
    licence(dbnary_fr, 'CC BY-SA 4.0', oui, oui, partage_identique),
    licence(aat, 'ODC-By 1.0', oui, non, avec_attribution),
    licence(redaction, 'propre au projet', non, non, permise),
    config(chemins_ressource, r(wordnet30, chemin(rep_wn))),
    config(chemins_ressource, r(wolf, chemin(rep_wolf))),
    config(chemins_ressource, r(dbnary_fr, chemin(rep_db))),
    config(chemins_ressource, r(aat, chemin(rep_aat))),
    config(wordnet_fichier, chemin(wn)),
    config(wordnet_version, '3.0'),
    config(wordnet_graines, [glorp, quibble]),
    config(wolf_fichier, chemin(wolf)),
    config(wolf_version, 'essai 1.0 (fra)'),
    config(dbnary_dossier, chemin(rep_db)),
    config(dbnary_version, 'extraction essai du dump 20261101'),
    config(dbnary_telechargement, '2026-11-28'),
    config(dbnary_ontolex, 'fr_dbnary_ontolex.ttl.bz2'),
    config(dbnary_enhancement, 'fr_dbnary_enhancement.ttl.bz2'),
    config(dbnary_lime, 'fr_dbnary_lime.ttl.bz2'),
    config(aat_zip, chemin(aat_zip)),
    config(aat_version, 'essai, Last-Modified 17/10/2026'),
    config(aat_racines, ['90000100']),
    config(aat_profondeur, 2),
    config(aat_membre_hierarchie, 'AATOut_HierarchicalRels.nt'),
    config(aat_membre_sujets, 'AATOut_1Subjects.nt'),
    config(aat_membre_termes, 'AATOut_2Terms.nt'),
    individu('k:paris_berger', 'redaction:essai', ['Pâris']),
    individu('k:paris_ville', 'redaction:essai', ['Paris']),
    relation_individus(r_paris_distinct, distinction, 'k:paris_berger', 'k:paris_ville', 'redaction:essai'),
    postulat(postulat_a, 'enonce inventé a', 'justification inventée', 'ref-0', [cas_a], [contre_exemple_a]),
    postulat(postulat_b, 'enonce inventé b', 'justification inventée', 'ref-0', [cas_b], [contre_exemple_b]),
    config(relation_postulat, rp(postulat_a, inclusion, [terme_a, terme_b])),
    config(relation_postulat, rp(postulat_b, inclusion, [terme_c, terme_a]))
]).

% les chemins de travail
chemin_de(rep_wn, W, P) :- atomic_list_concat([W, '/wn'], P).
chemin_de(wn, W, P) :- atomic_list_concat([W, '/wn/dict/data.noun'], P).
chemin_de(rep_wolf, W, P) :- atomic_list_concat([W, '/omw'], P).
chemin_de(wolf, W, P) :- atomic_list_concat([W, '/omw/omw-1.4/fra/wn-data-fra.tab'], P).
chemin_de(rep_db, W, P) :- atomic_list_concat([W, '/dbnary'], P).
chemin_de(db_onto, W, P) :- atomic_list_concat([W, '/dbnary/fr_dbnary_ontolex.ttl.bz2'], P).
chemin_de(db_enh, W, P) :- atomic_list_concat([W, '/dbnary/fr_dbnary_enhancement.ttl.bz2'], P).
chemin_de(db_lime, W, P) :- atomic_list_concat([W, '/dbnary/fr_dbnary_lime.ttl.bz2'], P).
chemin_de(rep_aat, W, P) :- atomic_list_concat([W, '/aat'], P).
chemin_de(aat_zip, W, P) :- atomic_list_concat([W, '/aat/explicit.zip'], P).
chemin_de(config, W, P) :- atomic_list_concat([W, '/config.pl'], P).
chemin_de(hist, W, P) :- atomic_list_concat([W, '/historique_hors_sortie/k_essai.jugements.pl'], P).

membre_aat(aat_h, 'AATOut_HierarchicalRels.nt').
membre_aat(aat_s, 'AATOut_1Subjects.nt').
membre_aat(aat_t, 'AATOut_2Terms.nt').

% =====================================================================================================================
% PARTIE 2 : le scénario sain et ses modifications
% =====================================================================================================================

ici(D) :- ici_(D).
donnees(Nom, Chemin) :- ici(D), atomic_list_concat([D, '/donnees_k/', Nom], Chemin).
base_contenu(Nom, Texte) :- donnees(Nom, P), read_file_to_string(P, Texte, [encoding(utf8)]).

scenario_sain(sc(Fs, Cfg, Jug, [])) :-
    fichiers_de_base(Nes), findall(Cle-C, ( member(Cle-Nom, Nes), base_contenu(Nom, C) ), Fs),
    config_de_base(Cfg), base_contenu('jugements.pl', Jug).

appliquer([], S, S).
appliquer([M|Ms], S0, S) :-
    (   modif(M, S0, S1) -> true ; throw(erreur_de_test(modification_inapplicable(M))) ),
    appliquer(Ms, S1, S).

modif(fichier(K, C), sc(F, G, J, E), sc([K-C|F0], G, J, E)) :- selectchk(K-_, F, F0).
modif(ajoute(K, T), sc(F, G, J, E), sc([K-C1|F0], G, J, E)) :- selectchk(K-C, F, F0), string_concat(C, T, C1).
modif(remplace(K, De, Vers), sc(F, G, J, E), sc([K-C1|F0], G, J, E)) :-
    selectchk(K-C, F, F0), remplacer_une_fois(C, De, Vers, C1).
modif(cfg(T), sc(F, G, J, E), sc(F, G1, J, E)) :-
    cle_cfg(T, K), ( selectchk_cfg(K, G, G0, Pos) -> nth0(Pos, G1, T, G0) ; append(G, [T], G1) ).
modif(sans_cfg(Motif), sc(F, G, J, E), sc(F, G1, J, E)) :-
    exclude({Motif}/[T]>>( \+ \+ T = Motif ), G, G1), G1 \== G.
modif(ajoute_cfg(T), sc(F, G, J, E), sc(F, G1, J, E)) :- append(G, [T], G1).
modif(jug(T), sc(F, G, _, E), sc(F, G, T, E)).
modif(jug_ajoute(T), sc(F, G, J, E), sc(F, G, J1, E)) :- string_concat(J, T, J1).
modif(jug_remplace(De, Vers), sc(F, G, J, E), sc(F, G, J1, E)) :- remplacer_une_fois(J, De, Vers, J1).
modif(emp(K, Spec), sc(F, G, J, E), sc(F, G, J, [K-Spec|E0])) :- ( selectchk(K-_, E, E0) -> true ; E0 = E ).

cle_cfg(config(K, V), Cle) :- !, ( memberchk(K, [chemins_ressource, empreinte_declaree, relation_postulat]) -> Cle = config(K, V) ; Cle = config(K) ).
cle_cfg(ressource(Id, _, _, _, _, _), ressource(Id)) :- !.
cle_cfg(licence(Id, _, _, _, _), licence(Id)) :- !.
cle_cfg(k_nomme(Id, _, _, _, _, _), k_nomme(Id)) :- !.
cle_cfg(postulat(Id, _, _, _, _, _), postulat(Id)) :- !.
cle_cfg(regle_passage(Id, _, _, _, _, _, _), regle_passage(Id)) :- !.
cle_cfg(individu(Id, _, _), individu(Id)) :- !.
cle_cfg(relation_individus(Id, _, _, _, _), relation_individus(Id)) :- !.
cle_cfg(T, T).
selectchk_cfg(K, G, G0, Pos) :-
    nth0(Pos, G, T), cle_cfg(T, K0), K0 == K, !, nth0(Pos, G, _, G0).

remplacer_une_fois(C, De, Vers, C1) :-
    sub_string(C, B, _, A, De), !,
    sub_string(C, 0, B, _, Avant), sub_string(C, _, A, 0, Apres),
    string_concat(Avant, Vers, T), string_concat(T, Apres, C1).

% =====================================================================================================================
% PARTIE 3 : lancement et lecture des sorties
% =====================================================================================================================

chemin(Dir, Nom, Chemin) :- atomic_list_concat([Dir, '/', Nom], Chemin).

commande(Cmd) :-
    (   getenv('OEDIPAMAAS_K_CONSTRUIRE', C) -> Cmd = C
    ;   ici(D), atomic_list_concat([D, '/../../oedipamaas/k/construire.pl'], C0), absolute_file_name(C0, Cmd) ).

nouveau_dossier(D) :- tmp_file(k_inv, B), make_directory(B), assertz(a_nettoyer(B)), D = B.

sha256_fichier(F, Hex) :-
    read_file_to_codes(F, Cs, [type(binary)]),
    sha_hash(Cs, H, [algorithm(sha256), encoding(octet)]), hash_atom(H, Hex).
sha256_texte(Texte, Hex) :-
    string_codes(Texte, Cs0), phrase(utf8_octets(Cs0), Bs),
    sha_hash(Bs, H, [algorithm(sha256), encoding(octet)]), hash_atom(H, Hex).
utf8_octets([]) --> [].
utf8_octets([C|Cs]) --> { utf8_codes(C, Bs) }, Bs, utf8_octets(Cs).
utf8_codes(C, [C]) :- C < 0x80, !.
utf8_codes(C, [B1, B2]) :- C < 0x800, !, B1 is 0xC0 \/ (C >> 6), B2 is 0x80 \/ (C /\ 0x3F).
utf8_codes(C, [B1, B2, B3]) :- C < 0x10000, !,
    B1 is 0xE0 \/ (C >> 12), B2 is 0x80 \/ ((C >> 6) /\ 0x3F), B3 is 0x80 \/ (C /\ 0x3F).
utf8_codes(C, [B1, B2, B3, B4]) :-
    B1 is 0xF0 \/ (C >> 18), B2 is 0x80 \/ ((C >> 12) /\ 0x3F), B3 is 0x80 \/ ((C >> 6) /\ 0x3F), B4 is 0x80 \/ (C /\ 0x3F).

octets_de(octets(Bs), Bs) :- !.
octets_de(Texte, Bs) :- string_codes(Texte, Cs), phrase(utf8_octets(Cs), Bs).

ecrire_octets(Chemin, Bs) :-
    file_directory_name(Chemin, Dir), make_directory_path(Dir),
    setup_call_cleanup(open(Chemin, write, S, [type(binary)]), forall(member(B, Bs), put_byte(S, B)), close(S)).

bzip2(Chemin) :- process_create(path(bzip2), ['-f', '-q', Chemin], [process(P)]), process_wait(P, exit(0)).

ecrire_sources(W, Fs) :-
    forall(member(K, [wn, wolf]), ( memberchk(K-C, Fs), chemin_de(K, W, P), octets_de(C, Bs), ecrire_octets(P, Bs) )),
    forall(member(K, [db_onto, db_enh, db_lime]),
           (   memberchk(K-C, Fs), chemin_de(K, W, P), file_name_extension(Brut, bz2, P),
               (   C = bz2_tronque(T)
               ->  octets_de(T, Bs), ecrire_octets(Brut, Bs), bzip2(Brut), read_file_to_codes(P, Cs, [type(binary)]),
                   length(Cs, N), N1 is N - 12, length(Cs1, N1), append(Cs1, _, Cs), ecrire_octets(P, Cs1)
               ;   octets_de(C, Bs), ecrire_octets(Brut, Bs), bzip2(Brut) ) )),
    chemin_de(aat_zip, W, Zip), atomic_list_concat([W, '/aat_src'], Src), make_directory_path(Src),
    forall(member(K, [aat_h, aat_s, aat_t]),
           ( memberchk(K-C, Fs), membre_aat(K, M), chemin(Src, M, P), octets_de(C, Bs), ecrire_octets(P, Bs) )),
    file_directory_name(Zip, ZD), make_directory_path(ZD),
    findall(P, ( member(M, ['AATOut_HierarchicalRels.nt', 'AATOut_1Subjects.nt', 'AATOut_2Terms.nt']), chemin(Src, M, P) ), Ps),
    process_create(path(zip), ['-q', '-X', '-j', Zip|Ps], [process(Pz)]), process_wait(Pz, exit(0)).

% la configuration écrite : chemin(Nom) remplacé, plus les empreintes déclarées
config_finale(W, sc(_, Cfg0, _, Emps), Termes) :-
    maplist(subst_chemins(W), Cfg0, Cfg),
    findall(config(empreinte_declaree, d(P, Hex)),
            ( member(K, [wn, wolf, db_onto, db_enh, db_lime, aat_zip]), chemin_de(K, W, P),
              ( memberchk(K-Spec, Emps) -> true ; Spec = auto ),
              spec_empreinte(Spec, P, Hex) ),
            Ds),
    append(Cfg, Ds, Termes).
spec_empreinte(auto, P, Hex) :- !, sha256_fichier(P, Hex).
spec_empreinte(h(Hex), _, Hex) :- !.
spec_empreinte(h_de(Texte), _, Hex) :- sha256_texte(Texte, Hex).
subst_chemins(W, T, T1) :- compound(T), T = chemin(N), !, chemin_de(N, W, T1).
subst_chemins(W, T, T1) :- compound(T), !, T =.. [F|As], maplist(subst_chemins(W), As, Bs), T1 =.. [F|Bs].
subst_chemins(_, T, T).

ecrire_config(W, Sc, Config) :-
    config_finale(W, Sc, Ts), chemin(W, 'config.pl', Config),
    setup_call_cleanup(open(Config, write, S, [encoding(utf8)]),
                       forall(member(T, Ts), format(S, "~q.~n", [T])), close(S)).

%   lancer(+Scénario, +Options, -R) ; options : lc(Valeur), sortie(Dossier) (réutilisé), diffusion(D),
%   config_ajout(Texte) (ajouté à la fin de la configuration), k_precedent(Texte) (un k.pl déjà dans la sortie)
lancer(Sc, R) :- lancer(Sc, [], R).
lancer(Sc, Opts, R) :-
    nouveau_dossier(W), Sc = sc(Fs, _, Jug, _),
    ecrire_sources(W, Fs), chemin(W, historique_hors_sortie, HD), make_directory_path(HD),
    ecrire_octets_texte(W, 'jugements.pl', Jug),
    ecrire_config(W, Sc, Config),
    (   memberchk(config_ajout(Aj), Opts) -> setup_call_cleanup(open(Config, append, SA, [encoding(utf8)]), write(SA, Aj), close(SA)) ; true ),
    (   memberchk(config_vide, Opts) -> ecrire_octets_texte(W, 'config.pl', "") ; true ),
    (   memberchk(sortie(Sortie), Opts) -> true ; chemin(W, sortie, Sortie) ),
    (   memberchk(k_precedent(KP), Opts) -> make_directory_path(Sortie), ecrire_octets_texte(Sortie, 'k.pl', KP) ; true ),
    executer(W, Config, Sortie, Opts, Sc, R).

%   relancer(+R1, +Options, -R2) : la même construction, dans le même dossier de travail (mêmes sources, même configuration),
%   vers une autre sortie
relancer(R1, Opts, R2) :-
    chemin(R1.w, 'config.pl', Config), gensym(sortie_bis_, Nom), chemin(R1.w, Nom, Sortie),
    executer(R1.w, Config, Sortie, Opts, R1.sc, R2).

executer(W, Config, Sortie, Opts, Sc, R) :-
    commande(Cmd), current_prolog_flag(executable, Exe),
    (   memberchk(lc(L), Opts) -> Env = ['LC_ALL'=L, 'LANG'=L] ; Env = ['LC_ALL'='C.UTF-8', 'LANG'='C.UTF-8'] ),
    (   memberchk(diffusion(D), Opts) -> Extra0 = ['--diffusion', D] ; Extra0 = [] ),
    (   memberchk(init_historique, Opts) -> append(Extra0, ['--initialiser-historique'], Extra) ; Extra = Extra0 ),
    gensym(sortie_std_, Id), atomic_list_concat([Id, '_stdout.txt'], FO0), atomic_list_concat([Id, '_stderr.txt'], FE0),
    chemin(W, FO0, FO), chemin(W, FE0, FE),
    (   memberchk(verifier(SV), Opts) -> Mode = '--verifier', Cible = SV ; Mode = '--sortie', Cible = Sortie ),
    append(['-c', 'out=$0; err=$1; shift; exec "$@" </dev/null >"$out" 2>"$err"', FO, FE, Exe, Cmd, '--config', Config, Mode, Cible], Extra, Args),
    process_create(path(sh), Args, [cwd(W), process(Pid), environment(Env)]),
    process_wait(Pid, Statut, [timeout(280)]),
    (   Statut = exit(Code) -> true ; process_kill(Pid), Code = Statut ),
    read_file_to_string(FO, Out, [encoding(iso_latin_1)]), read_file_to_string(FE, Err, [encoding(iso_latin_1)]),
    R = r{code: Code, w: W, sortie: Sortie, out: Out, err: Err, sc: Sc}.

ecrire_octets_texte(Dir, Nom, Texte) :- chemin(Dir, Nom, P), octets_de(Texte, Bs), ecrire_octets(P, Bs).

sortie_chemin(R, Nom, P) :- chemin(R.sortie, Nom, P).
sortie_existe(R, Nom) :- sortie_chemin(R, Nom, P), exists_file(P).
sortie_texte(R, Nom, T) :- sortie_chemin(R, Nom, P), exists_file(P), read_file_to_string(P, T, [encoding(utf8)]).
sortie_texte_ou_vide(R, Nom, T) :- ( sortie_texte(R, Nom, T0) -> T = T0 ; T = "" ).

% tout ce qu'un message d'erreur pourrait contenir : sortie standard, erreur standard, rapport, violations
messages(R, Texte) :-
    sortie_texte_ou_vide(R, 'rapport.txt', Rap), sortie_texte_ou_vide(R, 'violations.pl', V),
    atomic_list_concat([R.out, '\n', R.err, '\n', Rap, '\n', V], Texte).
nomme(R, Regle) :- messages(R, M), atom_string(Regle, S), sub_string(M, _, _, _, S), !.

lire_termes(Chemin, Ts) :- setup_call_cleanup(open(Chemin, read, S, [encoding(utf8)]), lire_flux(S, Ts), close(S)).
lire_flux(S, Ts) :-
    read_term(S, T, []),
    (   T == end_of_file -> Ts = []
    ;   is_list(T) -> lire_flux(S, Ts0), append(T, Ts0, Ts)
    ;   lire_flux(S, Ts0), Ts = [T|Ts0] ).

violations(R, Vs) :- sortie_chemin(R, 'violations.pl', P), exists_file(P), lire_termes(P, Vs).
termes_k(R, Ts) :- sortie_chemin(R, 'k.pl', P), exists_file(P), lire_termes(P, Ts).
termes_manifeste(R, Ts) :- sortie_chemin(R, 'manifeste.pl', P), exists_file(P), lire_termes(P, Ts).

regles(Vs, Rs) :- findall(R, member(violation(R, _, _, _), Vs), L), sort(L, Rs).
primaires(Vs, Rs) :- findall(R, member(violation(R, primaire, _, _), Vs), L), sort(L, Rs).
signalements(Vs, Rs) :- findall(R, member(violation(R, signalement, _, _), Vs), L), sort(L, Rs).
fautes(Vs, Fs) :- findall(V, ( member(V, Vs), V = violation(_, N, _, _), N \== signalement ), Fs).
derivees(Vs, Ds) :- findall(R-R0, member(violation(R, derivee(R0, _), _, _), Vs), L), sort(L, Ds).

% lexicalisation_k : l'arité n'est pas supposée ; la relation est l'avant-dernier argument, la provenance le dernier
appui_de(T, Rel) :- compound(T), functor(T, lexicalisation_k, N), N1 is N - 1, arg(N1, T, Rel).
% un nouveau lexicalisation_k construit sur un modèle existant : concept C, forme altérée, relation Rel, provenance P
nouvel_appui(Ts0, Rel, C, P, Nouveau) :-
    member(T, Ts0), compound(T), functor(T, lexicalisation_k, N), !,
    T =.. [F|As0], length(As0, N), N1 is N - 1,
    set_arg(1, As0, C, As1), set_arg(3, As1, essai_altere, As3), set_arg(4, As3, essai_altere, As4),
    set_arg(N1, As4, Rel, As5), set_arg(N, As5, P, As6),
    Nouveau =.. [F|As6].
set_arg(I, L0, V, L) :- nth1(I, L0, _, R), nth1(I, L, V, R).

nouvel_appui(Ts0, Rel, C, P, Cle, Forme, Nouveau) :-
    member(T, Ts0), compound(T), functor(T, lexicalisation_k, N), !,
    T =.. [F|As0], length(As0, N), N1 is N - 1,
    set_arg(1, As0, C, As1), set_arg(3, As1, Cle, As3), set_arg(4, As3, Forme, As4),
    set_arg(N1, As4, Rel, As5), set_arg(N, As5, P, As6),
    Nouveau =.. [F|As6].

% Recherche de sous-termes
texte_egal(A, Texte) :- atomic(A), A \== [], \+ number(A), text_to_string(A, S), text_to_string(Texte, S1), S == S1.
contient_texte(T, Texte) :- sub_term(A, T), texte_egal(A, Texte), !.
contient_atome(T, At) :- sub_term(A, T), A == At, !.
formes(Ts, Ress, Forme, L) :-
    findall(entree(Ress, V, I, F, P, A), ( member(entree(Ress, V, I, F, P, A), Ts), texte_egal(F, Forme) ), L).

formes_au_concept(Ts, Concept, Forme, L) :-
    findall(entree(wolf, V, I, F, P, A), ( member(entree(wolf, V, I, F, P, A), Ts), memberchk(concept-Concept, A), texte_egal(F, Forme) ), L).

% Diagnostic, écrit seulement quand une vérification échoue
diagnostic(R, Message) :-
    (   Message = fmt(F, A) -> format(string(M), F, A) ; M = Message ),
    format(user_error, "~n[k_invariants] ECHEC : ~w~n  code=~w~n", [M, R.code]),
    tronque(R.out, O), tronque(R.err, E),
    format(user_error, "  stdout : ~w~n  stderr : ~w~n", [O, E]),
    (   catch(violations(R, Vs), _, fail) -> length(Vs, N), format(user_error, "  violations (~w) : ~q~n", [N, Vs]) ; true ).
tronque(S, T) :- ( string_length(S, L), L > 1200 -> sub_string(S, 0, 1200, _, T0), string_concat(T0, "...", T) ; T = S ).
verifie(R, But, Message) :- ( call(But) -> true ; diagnostic(R, Message), fail ).

% Cohérence générale (§ 6.2, § 6.3), vérifiée après chaque lancement qui doit livrer une sortie
coherent(R) :-
    verifie(R, memberchk(R.code, [0, 1]), "code de sortie attendu 0 ou 1"),
    forall(member(N, ['k.pl', 'manifeste.pl', 'violations.pl', 'rapport.txt']), verifie(R, sortie_existe(R, N), fmt("~w absent", [N]))),
    violations(R, Vs),
    % § 6.2, § 6.3 : les signalements seuls donnent le code 0 ; le code 1 vient d'une primaire ou d'une dérivée
    fautes(Vs, Fs),
    (   R.code =:= 0 -> verifie(R, Fs == [], "code 0 mais des violations (hors signalements) rapportées")
    ;   verifie(R, Fs \== [], "code 1 mais aucune violation hors signalements") ),
    forall(member(T, Vs), verifie(R, valide_violation(T), fmt("violation mal formée ~q", [T]))),
    forall(member(violation(_, derivee(R0, O0), _, _), Vs),
           verifie(R, memberchk(violation(R0, primaire, O0, _), Vs), "violation dérivée sans sa primaire dans la liste")),
    forall(member(N, ['k.pl', 'manifeste.pl']), ( sortie_chemin(R, N, P), lire_termes(P, Ts), sans_directive(Ts) )).
valide_violation(violation(R, N, _, _)) :- atom(R), sub_atom(R, 0, 4, _, 'INV-'), ( N == primaire ; N == signalement ; N = derivee(_, _) ),
    ( N \== signalement -> true ; memberchk(R, ['INV-N1', 'INV-N2', 'INV-N3', 'INV-ID3']) ).
sans_directive(Ts) :- \+ ( member(T, Ts), compound(T), T = (:- _) ).

% Écriture atomique : après une erreur, ni K ni manifeste sous leur nom final ; ce qui existe se relit en entier
pas_de_sortie_partielle(R) :-
    forall(member(N, ['k.pl', 'manifeste.pl']), verifie(R, \+ sortie_existe(R, N), fmt("~w existe après une erreur", [N]))),
    forall(member(N, ['violations.pl', 'rapport.txt']),
           (   sortie_existe(R, N)
           ->  (   N == 'violations.pl' -> sortie_chemin(R, N, P), verifie(R, catch((lire_termes(P, _), true), _, fail), "violations.pl partiel") ; true )
           ;   true )).

jugements_sans_wolf(J) :-
    base_contenu('jugements.pl', J0), split_string(J0, "\n", "", Ls),
    exclude([L]>>sub_string(L, _, _, _, "lexicalisation(wolf"), Ls, Ls1), atomic_list_concat(Ls1, '\n', Ja), atom_string(Ja, J).

% Lancements types
lance(Mods, R) :- scenario_sain(S0), appliquer(Mods, S0, S), lancer(S, R).
lance(Mods, Opts, R) :- scenario_sain(S0), appliquer(Mods, S0, S), lancer(S, Opts, R).

base_run(R) :- ( base_run_(R) -> true ; scenario_sain(S), lancer(S, R), assertz(base_run_(R)) ).

% Sain : code 0, aucune violation
sain(Mods) :- lance(Mods, R), coherent(R), verifie(R, R.code =:= 0, "code 0 attendu").
% Violant : code 1 ; les règles primaires attendues y sont toutes
viole_inclut(Mods, Regles) :-
    lance(Mods, R), coherent(R), verifie(R, R.code =:= 1, "code 1 attendu"),
    violations(R, Vs), primaires(Vs, P),
    verifie(R, subset(Regles, P), fmt("primaires attendues ~q, obtenues ~q", [Regles, P])).
% Violant : exactement ces règles primaires
viole(Mods, Regles) :-
    lance(Mods, R), coherent(R), verifie(R, R.code =:= 1, "code 1 attendu"),
    violations(R, Vs), primaires(Vs, P), sort(Regles, Rs),
    verifie(R, P == Rs, fmt("primaires attendues ~q, obtenues ~q", [Rs, P])).
% Signalement (§ 6.2) : la règle est rapportée avec la nature `signalement`, et seule : code 0
signale(Mods, Regle) :-
    lance(Mods, R), coherent(R), verifie(R, R.code =:= 0, "code 0 attendu : un signalement ne donne pas le code 1"),
    violations(R, Vs), signalements(Vs, S), fautes(Vs, Fs),
    verifie(R, memberchk(Regle, S), fmt("signalement ~w attendu, obtenu ~q", [Regle, S])),
    verifie(R, Fs == [], fmt("aucune violation autre que des signalements attendue : ~q", [Fs])).
% La règle n'est pas violée (le code de sortie n'est pas exigé)
sans_regle(Mods, Regle) :-
    lance(Mods, R), coherent(R), violations(R, Vs), regles(Vs, Rs),
    verifie(R, \+ memberchk(Regle, Rs), fmt("~w violée à tort", [Regle])).
% Erreur d'entrée : code 2, aucune sortie partielle, et la règle nommée dans les messages
refus(Mods, Regle) :- lance(Mods, R), refus_de(R, 2, Regle).
refus_de(R, Code, Regle) :-
    verifie(R, R.code =:= Code, fmt("code ~w attendu", [Code])),
    pas_de_sortie_partielle(R),
    (   Regle == aucune -> true ; verifie(R, nomme(R, Regle), fmt("message sans la règle ~w", [Regle])) ).

% =====================================================================================================================
% PARTIE 4 : les tests
% =====================================================================================================================

% ---------------------------------------------------------------------------------------------------------------------
% Le cas sain, le manifeste, la relecture, le déterminisme
% ---------------------------------------------------------------------------------------------------------------------
:- begin_tests(k_sain).

test(sain_code_0_sans_violation) :- base_run(R), coherent(R), verifie(R, R.code =:= 0, "code 0 attendu").

% § 6.3 : le manifeste porte l'empreinte de chaque fichier lu (octets effectivement lus)
test(manifeste_porte_les_empreintes_des_fichiers_lus) :-
    base_run(R), coherent(R), termes_manifeste(R, Ms),
    forall(member(K, [wn, wolf, db_onto, db_enh, db_lime, aat_zip]),
           (   chemin_de(K, R.w, P), sha256_fichier(P, Hex),
               verifie(R, contient_texte(Ms, Hex), fmt("empreinte de ~w absente du manifeste", [K])) )).

% § 5, § 6.3 : le manifeste cite la version de la spécification, l'empreinte de la configuration, des jugements et du code
test(manifeste_cite_version_de_la_specification_et_les_empreintes_de_configuration) :-
    base_run(R), termes_manifeste(R, Ms),
    verifie(R, ( member(T0, Ms), contient_texte(T0, '0.2') ), "version 0.2 de la spécification absente"),
    forall(member(Nom, [empreinte_configuration, empreinte_jugements, empreinte_code]),
           verifie(R, ( member(T, Ms), compound(T), functor(T, Nom, 1) ), fmt("~w absente du manifeste", [Nom]))).

% § 6.3 : le constructeur relit ce qu'il a écrit : les termes se relisent à l'identique
test(sorties_aller_retour) :-
    base_run(R),
    forall(member(N, ['k.pl', 'manifeste.pl', 'violations.pl']),
           (   sortie_chemin(R, N, P), lire_termes(P, Ts),
               with_output_to(string(Texte), forall(member(T, Ts), format("~q.~n", [T]))),
               setup_call_cleanup(open_string(Texte, S), lire_flux(S, Ts2), close(S)),
               verifie(R, Ts2 =@= Ts, fmt("aller-retour de ~w", [N])) )).

% § 5 : une même entrée donne le même K ; le résultat ne dépend pas de la locale (§ 6.3)
test(deux_constructions_identiques) :-
    base_run(R1), relancer(R1, [], R2), coherent(R2),
    sortie_texte(R1, 'k.pl', K1), sortie_texte(R2, 'k.pl', K2),
    verifie(R2, K1 == K2, "deux constructions de la même entrée donnent deux K"),
    sortie_texte(R1, 'manifeste.pl', M1), sortie_texte(R2, 'manifeste.pl', M2),
    verifie(R2, M1 == M2, "deux constructions de la même entrée donnent deux manifestes").
test(independant_de_la_locale) :-
    scenario_sain(S0), appliquer([ajoute(wolf, "90000004-n\tfra:lemma\tété œuf\n")], S0, S),
    lancer(S, [lc('C.UTF-8')], R1), coherent(R1),
    relancer(R1, [lc('C')], R2), relancer(R1, [lc('POSIX')], R3),
    coherent(R2), coherent(R3),
    sortie_texte(R1, 'k.pl', K1), sortie_texte(R2, 'k.pl', K2), sortie_texte(R3, 'k.pl', K3),
    verifie(R2, K1 == K2, "k.pl dépend de la locale (LC_ALL=C)"),
    verifie(R3, K1 == K3, "k.pl dépend de la locale (POSIX)").
test(locale_c_et_utf8_invalide_donne_encore_2) :-
    scenario_sain(S0), octets_de("90000004-n\tfra:lemma\tx", B1), octets_de("y\n", B2), base_contenu('wolf.tab', Base), octets_de(Base, B0),
    append([B0, B1, [0xE9], B2], Bs), appliquer([fichier(wolf, octets(Bs))], S0, S),
    lancer(S, [lc('C')], R), refus_de(R, 2, 'INV-R3').
% § 6.3 : la quotation garde une forme à guillemets, barre inverse et accents
test(k_pl_garde_la_forme_d_origine_octet_pour_octet) :-
    lance([ajoute(wolf, "90000004-n\tfra:lemma\ta\"b\\c'd\n")], R), coherent(R), verifie(R, R.code =:= 0, "code 0 attendu"),
    termes_k(R, Ts), formes(Ts, wolf, "a\"b\\c'd", L), verifie(R, L = [_], "forme à guillemet, barre inverse et apostrophe perdue").

:- end_tests(k_sain).

% ---------------------------------------------------------------------------------------------------------------------
% INV-R1
% ---------------------------------------------------------------------------------------------------------------------
:- begin_tests(k_r1).

test(sain) :- sain([]).
test(version_vide) :- viole_inclut([cfg(ressource(wolf, '', 'CeCILL-C', wolf, 'https://example.invalid/wolf', '2026-11-24'))], ['INV-R1']).
test(licence_vide) :- viole_inclut([cfg(ressource(wolf, 'essai 1.0 (fra)', '', wolf, 'https://example.invalid/wolf', '2026-11-24'))], ['INV-R1']).
% DOUTE : une famille vide est refusée par le schéma de la configuration (code 2) ou rapportée (INV-R1, code 1)
test(famille_vide_n_est_jamais_acceptee) :-
    lance([cfg(ressource(wolf, 'essai 1.0 (fra)', 'CeCILL-C', '', 'https://example.invalid/wolf', '2026-11-24'))], R),
    verifie(R, memberchk(R.code, [1, 2]), "code 1 ou 2 attendu"),
    (   R.code =:= 1 -> violations(R, Vs), primaires(Vs, P), verifie(R, memberchk('INV-R1', P), "INV-R1 primaire attendue")
    ;   pas_de_sortie_partielle(R) ).
% une version lue qui diffère de la version déclarée (d'un caractère, d'une espace finale, de la casse)
test(version_lue_differe_d_un_caractere) :-
    viole_inclut([cfg(config(wolf_version, 'essai 1.0 (fra)x'))], ['INV-R1']).
test(version_lue_avec_espace_finale) :-
    viole_inclut([cfg(config(wolf_version, 'essai 1.0 (fra) '))], ['INV-R1']).
test(version_lue_en_majuscules) :-
    viole_inclut([cfg(config(wolf_version, 'ESSAI 1.0 (FRA)'))], ['INV-R1']).
test(version_lue_avec_espace_insecable_finale) :-
    viole_inclut([cfg(config(wolf_version, 'essai 1.0 (fra)\u00A0'))], ['INV-R1']).

% M01 (§ 6.2, § 6.1 point 9) : la ressource d'une entrée n'est pas déclarée : INV-R1 primaire, INV-A1 et INV-V1 dérivées
test(m01_ressource_non_declaree_cascade) :-
    lance([sans_cfg(ressource(wolf, _, _, _, _, _))], R), coherent(R),
    verifie(R, R.code =:= 1, "code 1 attendu"),
    violations(R, Vs), primaires(Vs, P), derivees(Vs, D), regles(Vs, Rs),
    verifie(R, P == ['INV-R1'], fmt("primaires attendues [INV-R1], obtenues ~q", [P])),
    verifie(R, memberchk('INV-A1'-'INV-R1', D), "INV-A1 dérivée de INV-R1 attendue"),
    verifie(R, memberchk('INV-V1'-'INV-R1', D), "INV-V1 dérivée de INV-R1 attendue"),
    verifie(R, Rs == ['INV-A1', 'INV-R1', 'INV-V1'], fmt("règles attendues A1, R1, V1 ; obtenues ~q", [Rs])).
% 9b : la cascade ne dépend pas des données : le vote de l'entrée orpheline cite d'autres entrées de la même famille
test(m01_derivee_meme_quand_le_vote_a_d_autres_entrees_de_la_meme_famille) :-
    lance([sans_cfg(ressource(wolf, _, _, _, _, _)), ajoute(wolf, "90000002-n\tfra:lemma\tmachin\n")], R), coherent(R),
    violations(R, Vs), derivees(Vs, D),
    verifie(R, memberchk('INV-V1'-'INV-R1', D), "INV-V1 dérivée attendue"),
    verifie(R, memberchk('INV-A1'-'INV-R1', D), "INV-A1 dérivée attendue").
% 9a/9c : l'orpheline est seule de sa famille dans son vote (DBnary non déclarée : même attendu)
test(m01_derivee_pour_une_autre_ressource) :-
    lance([sans_cfg(ressource(dbnary_fr, _, _, _, _, _))], R), coherent(R),
    violations(R, Vs), primaires(Vs, P), derivees(Vs, D),
    verifie(R, P == ['INV-R1'], fmt("primaires attendues [INV-R1], obtenues ~q", [P])),
    verifie(R, memberchk('INV-V1'-'INV-R1', D), "INV-V1 dérivée attendue").
% les violations dérivées sont toujours rapportées : elles nomment la violation primaire dont elles dérivent (§ 6.2)
test(derivee_nomme_l_objet_de_sa_primaire) :-
    lance([sans_cfg(ressource(wolf, _, _, _, _, _))], R), violations(R, Vs),
    forall(member(violation(_, derivee(R0, O0), _, _), Vs),
           verifie(R, memberchk(violation(R0, primaire, O0, _), Vs), "dérivée sans sa primaire")).

% § 6.2 (précision du 29/11) : l'alignement vers un pivot inconnu. Si la ressource pivot n'est pas déclarée, la violation primaire
% est INV-R1, sur la référence au pivot ; INV-A1 et INV-A2 en dérivent.
test(pivot_non_declare_r1_primaire_et_a1_a2_derivees) :-
    lance([sans_cfg(ressource(wordnet30, _, _, _, _, _))], R), coherent(R),
    verifie(R, R.code =:= 1, "code 1 attendu"),
    violations(R, Vs), primaires(Vs, P), derivees(Vs, D),
    verifie(R, memberchk('INV-R1', P), fmt("INV-R1 primaire attendue, obtenu ~q", [P])),
    verifie(R, \+ memberchk('INV-A1', P), "INV-A1 ne doit pas être primaire quand le pivot n'est pas déclaré"),
    verifie(R, \+ memberchk('INV-A2', P), "INV-A2 ne doit pas être primaire quand le pivot n'est pas déclaré"),
    verifie(R, memberchk('INV-A1'-'INV-R1', D), fmt("INV-A1 dérivée de INV-R1 attendue, obtenu ~q", [D])),
    verifie(R, memberchk('INV-A2'-'INV-R1', D), fmt("INV-A2 dérivée de INV-R1 attendue, obtenu ~q", [D])),
    % la primaire porte sur la référence au pivot (le pivot est nommé dans l'objet ou le détail)
    verifie(R, ( member(violation('INV-R1', primaire, O, Dt), Vs), contient_atome(f(O, Dt), wordnet30) ), "INV-R1 doit nommer le pivot wordnet30").
% si le pivot est déclaré mais que la cible n'existe pas dans sa version citée, INV-A2 est primaire (voir k_alignements)

:- end_tests(k_r1).

% ---------------------------------------------------------------------------------------------------------------------
% INV-R2
% ---------------------------------------------------------------------------------------------------------------------
:- begin_tests(k_r2).

test(sain_empreintes_exactes) :- sain([]).
test(sain_aucune_empreinte_declaree) :- sain([emp(wolf, aucune), emp(wn, aucune)]).
test(empreinte_declaree_differente) :-
    viole([emp(wolf, h('0000000000000000000000000000000000000000000000000000000000000000'))], ['INV-R2']).
test(empreinte_declaree_du_pivot_differente) :-
    viole([emp(wn, h('2222222222222222222222222222222222222222222222222222222222222222'))], ['INV-R2']).
test(empreinte_declaree_de_l_archive_aat_differente) :-
    viole([emp(aat_zip, h('3333333333333333333333333333333333333333333333333333333333333333'))], ['INV-R2']).
test(empreinte_declaree_d_un_fichier_bz2_differente) :-
    viole([emp(db_onto, h('4444444444444444444444444444444444444444444444444444444444444444'))], ['INV-R2']).
% cas 3c, 3d : une valeur quelconque ou vide n'est pas l'empreinte du fichier
test(empreinte_declaree_x) :- viole([emp(wolf, h(x))], ['INV-R2']).
test(empreinte_declaree_vide) :- viole([emp(wolf, h(''))], ['INV-R2']).
% cas 3a : le fichier est modifié d'un octet après la déclaration de l'empreinte
test(octet_modifie_apres_la_declaration) :-
    base_contenu('wolf.tab', Orig), remplacer_une_fois(Orig, "# wolf", "# wolg", Mod),
    viole([fichier(wolf, Mod), emp(wolf, h_de(Orig))], ['INV-R2']).
% l'empreinte enregistrée est celle du fichier effectivement lu, jamais celle qui est déclarée
test(le_manifeste_garde_l_empreinte_reelle_pas_la_declaree) :-
    Faux = '1111111111111111111111111111111111111111111111111111111111111111',
    lance([emp(wolf, h(Faux))], R), coherent(R),
    chemin_de(wolf, R.w, P), sha256_fichier(P, Reel), termes_manifeste(R, Ms), termes_k(R, Ks),
    verifie(R, contient_texte(Ms, Reel), "l'empreinte réelle du fichier lu manque du manifeste"),
    verifie(R, \+ contient_texte(Ms, Faux), "l'empreinte déclarée (fausse) est recopiée dans le manifeste"),
    verifie(R, \+ contient_texte(Ks, Faux), "l'empreinte déclarée (fausse) est recopiée dans k.pl").
% cas 3b : la violation est primaire sur le fichier, pas une erreur de lecture
test(r2_ne_bloque_pas_la_construction) :-
    lance([emp(wolf, h(x))], R), verifie(R, R.code =:= 1, "code 1 attendu"), coherent(R).

:- end_tests(k_r2).

% ---------------------------------------------------------------------------------------------------------------------
% INV-R3, § 6.3, § 1 : les codes de sortie, les fichiers tronqués, les octets invalides
% ---------------------------------------------------------------------------------------------------------------------
octets_invalides(latin1_e_aigu, [0xE9]).
octets_invalides(continuation_seule, [0x80]).
octets_invalides(multioctet_incomplet, [0xC3]).
octets_invalides(surrogate_encode, [0xED, 0xA0, 0x80]).
octets_invalides(forme_surdeterminee, [0xC0, 0xAF]).

% le contenu de base, avec des octets insérés en lieu et place de Remplace (ou à la fin)
avec_octets(Cle, Nom, Avant, Bs, Apres, octets(Octs)) :-
    base_contenu(Nom, Base), ( Cle == fin -> string_concat(Base, Avant, T0) ; T0 = Base ),
    octets_de(T0, B0), octets_de(Avant, BA), octets_de(Apres, BP),
    ( Cle == fin -> append([B0, Bs, BP], Octs) ; append([B0, BA, Bs, BP], Octs) ).

:- begin_tests(k_codes_de_sortie).

test(sain_donne_0) :- base_run(R), verifie(R, R.code =:= 0, "code 0 attendu").
test(violation_donne_1) :- viole([emp(wolf, h(x))], ['INV-R2']).

% WordNet
test(wordnet_ligne_tronquee_dans_les_pointeurs) :-
    base_contenu('wordnet30.data', T), remplacer_une_fois(T, "~ 90000003 n 0000 | enfant invente, premiere branche\n", "~ 9000", T1),
    refus([fichier(wn, T1)], 'INV-R3').
test(wordnet_fichier_vide) :- viole_inclut([fichier(wn, "")], ['INV-E1']).   % INV-E1 : violation primaire, code 1
test(wordnet_utf8_invalide, [forall(octets_invalides(_, Bs))]) :-
    avec_octets(fin, 'wordnet30.data', "90000005 03 n 01 zor", Bs, "gon 0 000 | glose\n", C), refus([fichier(wn, C)], 'INV-R3').
% WOLF
test(wolf_ligne_a_deux_colonnes_tronquee) :- refus([ajoute(wolf, "90000004-n\tfra:le")], 'INV-R3').
test(wolf_ligne_a_quatre_colonnes) :- refus([ajoute(wolf, "90000004-n\tfra:lemma\tch\tose\n")], 'INV-R3').   % 4a : tabulation dans un lemme
test(wolf_utf8_invalide, [forall(octets_invalides(_, Bs))]) :-
    avec_octets(fin, 'wolf.tab', "90000004-n\tfra:lemma\tcho", Bs, "se\n", C), refus([fichier(wolf, C)], 'INV-R3').
% DBnary (trois fichiers bz2)
test(dbnary_ontolex_tronque) :-
    refus([ajoute(db_onto, "\ndbn-fra:bidule__nom__1 a ontolex:LexicalEntry ;\n    rdfs:label \"bid")], 'INV-R3').
test(dbnary_enhancement_tronque) :- refus([ajoute(db_enh, "\ndbn-fra:__tr_eng_2_x dbnary:isTranslationOf")], 'INV-R3').
test(dbnary_lime_tronque) :- refus([ajoute(db_lime, "\n<http://kaiko.getalp.org/dbnary/fra/> dbnary:wiktionaryDumpVersion \"2026")], 'INV-R3').
test(dbnary_archive_bz2_tronquee) :-
    base_contenu('dbnary_ontolex.ttl', T), refus([fichier(db_onto, bz2_tronque(T))], 'INV-R3').
test(dbnary_utf8_invalide, [forall(octets_invalides(_, Bs))]) :-
    avec_octets(fin, 'dbnary_ontolex.ttl', "\ndbn-fra:bidule__nom__1 rdfs:label \"bid", Bs, "ule\"@fr .\n", C), refus([fichier(db_onto, C)], 'INV-R3').
% AAT (trois membres d'une archive zip, N-Triples)
test(aat_hierarchie_tronquee) :-
    refus([ajoute(aat_h, "<http://vocab.getty.edu/aat/90000102> <http://vocab.getty.edu/ontology#broaderPreferred> <http://vocab.getty.edu/aat/9000010")], 'INV-R3').
test(aat_sujets_tronques) :-
    refus([ajoute(aat_s, "<http://vocab.getty.edu/aat/90000102> <http://www.w3.org/1999/02/22-rdf-syntax-ns#type> <http://vocab.getty.edu/onto")], 'INV-R3').
test(aat_termes_tronques) :-
    refus([ajoute(aat_t, "<http://vocab.getty.edu/aat/term/9100000009> <http://www.w3.org/2008/05/skos-xl#literalForm> \"abc")], 'INV-R3').
test(aat_utf8_invalide, [forall(octets_invalides(_, Bs))]) :-
    avec_octets(fin, 'aat_termes.nt', "<http://vocab.getty.edu/aat/term/9100000002> <http://www.w3.org/2008/05/skos-xl#literalForm> \"abc", Bs, "def\"@fr .\n", C),
    refus([fichier(aat_t, C)], 'INV-R3').
test(aat_hierarchie_utf8_invalide) :-
    avec_octets(fin, 'aat_hierarchie.nt', "<http://vocab.getty.edu/aat/9000", [0xE9], "102> <http://vocab.getty.edu/ontology#broaderPreferred> <http://vocab.getty.edu/aat/90000100> .\n", C),
    refus([fichier(aat_h, C)], 'INV-R3').
% une ressource sans entrée est une erreur, jamais un code nul (§ 1)
test(fichier_declare_mais_absent) :-
    scenario_sain(S0), appliquer([cfg(config(wolf_fichier, '/nexiste/pas/wolf.tab'))], S0, S), lancer(S, R), refus_de(R, 2, aucune).
test(configuration_sans_cle_obligatoire) :-
    lance([sans_cfg(config(wolf_fichier, _))], R), refus_de(R, 2, aucune).
% DOUTE : un fichier de configuration vide est une erreur (clé obligatoire absente), jamais un code nul
test(configuration_vide_jamais_un_code_nul) :-
    lance([], [config_vide], R), verifie(R, R.code =\= 0, "une configuration vide ne doit pas donner un code nul").

:- end_tests(k_codes_de_sortie).

% ---------------------------------------------------------------------------------------------------------------------
% L'écriture atomique (§ 6.3)
% ---------------------------------------------------------------------------------------------------------------------
:- begin_tests(k_ecriture_atomique).

test(erreur_ne_laisse_aucune_sortie_finale_k_ni_manifeste) :- refus([ajoute(wolf, "90000004-n\tfra:le")], aucune).

% un K antérieur dans le dossier n'est jamais remplacé par un K à moitié écrit : après une erreur, k.pl et manifeste.pl
% sont soit absents, soit identiques aux précédents
test(erreur_apres_un_succes_ne_corrompt_pas_la_sortie_precedente) :-
    scenario_sain(S0), lancer(S0, R0), coherent(R0),
    sortie_texte(R0, 'k.pl', K0), sortie_texte(R0, 'manifeste.pl', M0),
    appliquer([ajoute(wolf, "90000004-n\tfra:le")], S0, S1),
    lancer(S1, [sortie(R0.sortie)], R1),
    verifie(R1, R1.code =:= 2, "code 2 attendu"),
    forall(member(N-Avant, ['k.pl'-K0, 'manifeste.pl'-M0]),
           (   sortie_texte(R1, N, Apres)
           ->  verifie(R1, Apres == Avant, fmt("~w a été modifié par une construction en échec", [N]))
           ;   true )).

% aucun fichier temporaire sous un nom livrable : les quatre fichiers sont complets après un succès
test(succes_les_quatre_livrables_sont_entiers) :- base_run(R), coherent(R).
% violation (code 1) : les quatre fichiers sont écrits entiers
test(violation_livre_les_quatre_fichiers_entiers) :- lance([emp(wolf, h(x))], R), coherent(R), verifie(R, R.code =:= 1, "code 1").

:- end_tests(k_ecriture_atomique).

% ---------------------------------------------------------------------------------------------------------------------
% La lecture sûre (§ 6.3, INV-C2) : la configuration, les jugements, un k.pl précédent modifié à la main
% ---------------------------------------------------------------------------------------------------------------------
:- begin_tests(k_lecture_sure).

config_avec(Ajout, R) :- scenario_sain(S), lancer(S, [config_ajout(Ajout)], R).
refus_marque(R) :-
    refus_de(R, 2, aucune), chemin(R.w, 'MARQUEUR', M), verifie(R, \+ exists_file(M), "la directive a été exécutée").

test(config_avec_directive_refusee_et_jamais_executee) :-
    config_avec(":- open('MARQUEUR', write, S), close(S).\n", R), refus_marque(R).
test(config_avec_directive_op_refusee) :- config_avec(":- op(700, xfx, ===>).\n", R), refus_de(R, 2, aucune).
test(config_avec_foncteur_inconnu_refusee) :- config_avec("machin_inconnu(1).\n", R), refus_de(R, 2, aucune).
test(config_avec_arite_fausse_refusee) :- config_avec("ressource(seul).\n", R), refus_de(R, 2, aucune).
test(config_avec_variable_refusee) :- config_avec("ressource(_X, a, b, c, d, e).\n", R), refus_de(R, 2, aucune).
test(config_avec_operateur_non_declare_refusee) :- config_avec("x ===> y.\n", R), refus_de(R, 2, aucune).
test(config_avec_chaine_refusee) :- config_avec("config(nom, \"une chaine\").\n", R), refus_de(R, 2, aucune).
test(config_avec_syntaxe_invalide_refusee) :- config_avec("config(nom, .\n", R), refus_de(R, 2, aucune).
% type d'argument faux
test(config_avec_type_d_argument_faux_refusee) :- config_avec("licence(wolf, 'CeCILL-C', oui, oui, 12).\n", R), refus_de(R, 2, aucune).

jugements_avec(Ajout, R) :- lance([jug_ajoute(Ajout)], R).
test(jugements_avec_directive_refuses_et_jamais_executes) :-
    jugements_avec(":- open('MARQUEUR', write, S), close(S).\n", R), refus_marque(R).
test(jugements_avec_foncteur_inconnu_refuses) :- jugements_avec("machin_inconnu(1).\n", R), refus_de(R, 2, aucune).
test(jugements_avec_arite_fausse_refuses) :- jugements_avec("jugement(a, b).\n", R), refus_de(R, 2, aucune).
test(jugements_avec_operateur_refuses) :- jugements_avec("a ===> b.\n", R), refus_de(R, 2, aucune).

% un k.pl précédent (l'historique d'une construction antérieure, relu pour INV-J1), modifié à la main.
% DOUTE : la spécification (§ 6.3) refuse tout fichier de K illisible (code 2) ; l'implémentation peut préférer le rapporter.
k_precedent_modifie(Ajout, R) :-
    base_run(R0), sortie_texte(R0, 'k.pl', K), string_concat(K, Ajout, K1), scenario_sain(S), lancer(S, [k_precedent(K1)], R).
test(k_precedent_avec_directive_refuse) :-
    k_precedent_modifie(":- open('MARQUEUR', write, S), close(S).\n", R), refus_marque(R).
test(k_precedent_avec_foncteur_inconnu_refuse) :- k_precedent_modifie("machin_inconnu(1, 2).\n", R), refus_de(R, 2, aucune).
test(k_precedent_avec_arite_fausse_refuse) :- k_precedent_modifie("entree(seul).\n", R), refus_de(R, 2, aucune).
test(k_precedent_avec_arite_fausse_du_vote_refuse) :- k_precedent_modifie("vote(a, b).\n", R), refus_de(R, 2, aucune).
test(k_precedent_avec_operateur_refuse) :- k_precedent_modifie("a ===> b.\n", R), refus_de(R, 2, aucune).
% sain : un k.pl précédent intact est relu et la construction réussit
test(k_precedent_intact_accepte) :-
    base_run(R0), sortie_texte(R0, 'k.pl', K), scenario_sain(S), lancer(S, [k_precedent(K)], R), coherent(R),
    verifie(R, R.code =:= 0, "code 0 attendu").

:- end_tests(k_lecture_sure).

% ---------------------------------------------------------------------------------------------------------------------
% INV-ID1, INV-ID2, INV-ID3
% ---------------------------------------------------------------------------------------------------------------------
:- begin_tests(k_identite).

% INV-ID1 (§ 6.4) : id_origine non vide : une violation primaire (code 1). Un terme AAT dont l'IRI se termine par « / » n'a pas d'identifiant.
test(id1_terme_aat_sans_identifiant) :-
    Ligne = "<http://vocab.getty.edu/aat/90000100> <http://www.w3.org/2008/05/skos-xl#prefLabel> <http://vocab.getty.edu/aat/term/> .\n<http://vocab.getty.edu/aat/term/> <http://www.w3.org/2008/05/skos-xl#literalForm> \"sans identifiant\"@fr .\n",
    lance([ajoute(aat_t, Ligne)], R), coherent(R), verifie(R, R.code =:= 1, "code 1 attendu"),
    violations(R, Vs), primaires(Vs, P), verifie(R, memberchk('INV-ID1', P), fmt("INV-ID1 primaire attendue, obtenu ~q", [P])).
test(id1_sain_tous_les_identifiants_non_vides) :- sans_regle([], 'INV-ID1').

% INV-ID2 : même identité (ressource, version, id_origine), contenus différents : un terme de l'AAT avec deux libellés
test(id2_meme_terme_deux_libelles_differents) :-
    Ligne = "<http://vocab.getty.edu/aat/term/9100000001> <http://www.w3.org/2008/05/skos-xl#literalForm> \"autre libelle\"@fr .\n",
    viole_inclut([ajoute(aat_t, Ligne)], ['INV-ID2']).
test(id2_meme_terme_meme_libelle_en_deux_langues) :-
    Ligne = "<http://vocab.getty.edu/aat/term/9100000001> <http://www.w3.org/2008/05/skos-xl#literalForm> \"créature synthétique\"@en .\n",
    viole_inclut([ajoute(aat_t, Ligne)], ['INV-ID2']).
% négatif : le même lemme dans deux synsets différents n'est pas la même identité (l'identité contient l'unité englobante)
test(id2_meme_lemme_deux_synsets_n_est_pas_id2) :- sans_regle([ajoute(wolf, "90000003-n\tfra:lemma\tmachin\n")], 'INV-ID2').
% limite : deux entrées identiques en tout sont un doublon (ID3), pas un conflit (ID2)
test(id2_pas_pour_un_doublon_exact) :- sans_regle([ajoute(wolf, "90000004-n\tfra:lemma\tchose\n")], 'INV-ID2').

% INV-ID3 (§ 6.2, § 6.4) : un doublon exact de la ressource est un SIGNALEMENT (nature `signalement`, code 0 s'il est seul), compté
% et rapporté, jamais fusionné en silence. Le compte est celui des occurrences au-delà de la première, par ressource et par fichier.
user:decompte(Vs, Total) :-
    findall(N, ( member(violation('INV-ID3', _, _, D), Vs), once(( sub_term(N, D), integer(N) )) ), Ns), sum_list(Ns, Total).
test(id3_deux_lignes_identiques_wolf_un_signalement_de_compte_1) :-
    lance([ajoute(wolf, "90000004-n\tfra:lemma\tchose\n")], R), coherent(R),
    verifie(R, R.code =:= 0, "code 0 attendu : INV-ID3 est un signalement"),
    violations(R, Vs), signalements(Vs, S), fautes(Vs, Fs),
    verifie(R, S == ['INV-ID3'], fmt("seul le signalement INV-ID3 est attendu, obtenu ~q", [S])), verifie(R, Fs == [], "aucune faute attendue"),
    decompte(Vs, T), verifie(R, T == 1, fmt("une occurrence au-delà de la première : compte 1 attendu, obtenu ~q", [T])).
test(id3_trois_occurrences_compte_2) :-
    lance([ajoute(wolf, "90000004-n\tfra:lemma\tchose\n90000004-n\tfra:lemma\tchose\n")], R), coherent(R),
    violations(R, Vs), decompte(Vs, T), verifie(R, T == 2, fmt("deux occurrences au-delà de la première : compte 2 attendu, obtenu ~q", [T])).
% le compte est par fichier : deux lignes différentes répétées une fois chacune comptent 2
test(id3_deux_doublons_distincts_d_un_meme_fichier_comptent_2) :-
    lance([ajoute(wolf, "90000004-n\tfra:lemma\tchose\n90000003-n\tfra:lemma\ttrucmuche\n")], R), coherent(R),
    violations(R, Vs), decompte(Vs, T), verifie(R, T == 2, fmt("compte 2 attendu, obtenu ~q", [T])).
% « toujours rapportés et comptés, dans le rapport et dans le manifeste »
test(id3_est_rapporte_et_compte_dans_le_rapport_et_le_manifeste) :-
    lance([ajoute(wolf, "90000004-n\tfra:lemma\tchose\n")], R), coherent(R),
    sortie_texte(R, 'rapport.txt', T), verifie(R, sub_string(T, _, _, _, "INV-ID3"), "INV-ID3 absente du rapport"),
    termes_manifeste(R, Ms),
    % DOUTE : la forme du compte au manifeste n'est pas fixée ; on cherche un atome qui nomme la règle
    verifie(R, ( sub_term(A, Ms), atom(A), sub_atom(A, _, _, _, 'ID3') ), "INV-ID3 absente du manifeste").
% négatifs et limites
test(id3_aucun_doublon_est_sain) :- sans_regle([], 'INV-ID3').
test(id3_meme_forme_dans_un_autre_synset_n_est_pas_un_doublon) :- sans_regle([ajoute(wolf, "90000003-n\tfra:lemma\tchose\n")], 'INV-ID3').
% la même forme dans deux ressources (« machin » en WOLF et en DBnary) n'est pas un doublon
test(id3_meme_forme_dans_deux_ressources_n_est_pas_un_doublon) :- sans_regle([], 'INV-ID3').
% une variante de casse n'est pas un doublon exact (c'est une collision, INV-N1)
test(id3_variante_de_casse_n_est_pas_un_doublon) :- sans_regle([ajoute(wolf, "90000004-n\tfra:lemma\tChose\n")], 'INV-ID3').
% § 8.5 : les doublons de triplets de l'AAT sont des signalements INV-ID3, comptés (604 257 dans l'AAT réelle)
test(id3_triplet_hierarchique_repete_dans_l_aat) :-
    Ligne = "<http://vocab.getty.edu/aat/90000101> <http://vocab.getty.edu/ontology#broaderPreferred> <http://vocab.getty.edu/aat/90000100> .\n",
    lance([ajoute(aat_h, Ligne)], R), coherent(R), verifie(R, R.code =:= 0, "code 0 attendu"),
    violations(R, Vs), signalements(Vs, S), verifie(R, memberchk('INV-ID3', S), "signalement INV-ID3 attendu"),
    decompte(Vs, T), verifie(R, T == 1, fmt("compte 1 attendu, obtenu ~q", [T])).
test(id3_triplet_de_libelle_repete_dans_l_aat) :-
    Ligne = "<http://vocab.getty.edu/aat/term/9100000001> <http://www.w3.org/2008/05/skos-xl#literalForm> \"créature synthétique\"@fr .\n",
    lance([ajoute(aat_t, Ligne)], R), coherent(R), verifie(R, R.code =:= 0, "code 0 attendu"),
    violations(R, Vs), signalements(Vs, S), verifie(R, memberchk('INV-ID3', S), "signalement INV-ID3 attendu"),
    decompte(Vs, T), verifie(R, T == 1, fmt("compte 1 attendu, obtenu ~q", [T])).
% le même fichier répété dans deux ressources ne se compte pas : un doublon se compte par ressource et par fichier
test(id3_le_doublon_aat_ne_compte_pas_dans_wolf) :-
    Ligne = "<http://vocab.getty.edu/aat/90000101> <http://vocab.getty.edu/ontology#broaderPreferred> <http://vocab.getty.edu/aat/90000100> .\n",
    lance([ajoute(aat_h, Ligne)], R), coherent(R), violations(R, Vs),
    verifie(R, \+ ( member(violation('INV-ID3', _, O, D), Vs), contient_atome(f(O, D), wolf) ), "doublon attribué à WOLF").

:- end_tests(k_identite).

% ---------------------------------------------------------------------------------------------------------------------
% INV-A1, INV-A2 (par la commande)
% ---------------------------------------------------------------------------------------------------------------------
:- begin_tests(k_alignements).

test(a1_a2_sain) :- sain([]).
% cas 1a, 1b, 1c du rapport : la version de la source citée par l'alignement diffère de la version déclarée.
% DOUTE : INV-R1 primaire (l'entrée n'a pas de ressource déclarée à sa version) avec INV-A1 dérivée, ou INV-A1 primaire ;
% le test exige INV-A1 (quelle qu'en soit la nature) et au moins une primaire parmi R1 et A1.
a1_present(Mods) :-
    lance(Mods, R), coherent(R), verifie(R, R.code =:= 1, "code 1 attendu"),
    violations(R, Vs), regles(Vs, Rs), primaires(Vs, P),
    verifie(R, memberchk('INV-A1', Rs), "INV-A1 attendue (primaire ou dérivée)"),
    verifie(R, ( memberchk('INV-R1', P) ; memberchk('INV-A1', P) ), "une primaire R1 ou A1 attendue").
test(a1_version_source_differe_d_un_caractere) :- a1_present([cfg(config(wolf_version, 'essai 1.0 (fra)x'))]).
test(a1_version_source_autre_numero) :- a1_present([cfg(config(wolf_version, 'essai 2.0 (fra)'))]).
test(a1_version_source_espace_insecable_finale) :- a1_present([cfg(config(wolf_version, 'essai 1.0 (fra)\u00A0'))]).
test(a1_version_declaree_changee_alors_que_la_lecture_cite_l_ancienne) :-
    a1_present([cfg(ressource(wolf, 'essai 1.1 (fra)', 'CeCILL-C', wolf, 'https://example.invalid/wolf', '2026-11-24'))]).
test(a1_dbnary_version_declaree_differente) :-
    a1_present([cfg(ressource(dbnary_fr, 'extraction essai du dump 20261101 ', 'CC BY-SA 4.0', dbnary, 'https://example.invalid/dbnary', '2026-11-28'))]).
% cas 1f : la version du pivot lue diffère de celle que déclare la ressource : la cible n'existe pas dans la version citée (INV-A2)
test(a2_version_du_pivot_lue_differe_de_la_declaree) :-
    lance([cfg(config(wordnet_version, '3.1'))], R), coherent(R), verifie(R, R.code =:= 1, "code 1 attendu"),
    violations(R, Vs), primaires(Vs, P),
    % § 6.2 : « si le pivot est déclaré mais que la cible n'existe pas dans sa version citée, INV-A2 est primaire »
    verifie(R, memberchk('INV-A2', P), fmt("INV-A2 primaire attendue : la cible n'existe pas dans la version citée du pivot ; primaires ~q", [P])).
test(a2_version_du_pivot_avec_espace_finale) :-
    lance([cfg(config(wordnet_version, '3.0 '))], R), coherent(R), verifie(R, R.code =:= 1, "code 1 attendu"),
    violations(R, Vs), primaires(Vs, P), verifie(R, memberchk('INV-A2', P), fmt("INV-A2 primaire attendue ; primaires ~q", [P])).
% WOLF : une ligne hors du sous-arbre extrait n'est pas une violation, mais elle est comptée et rapportée (jamais filtrée en silence)
test(wolf_ligne_hors_du_sous_arbre_comptee_et_rapportee) :-
    lance([ajoute(wolf, "90000099-n\tfra:lemma\thorsarbre\n")], R), coherent(R),
    verifie(R, R.code =:= 0, "code 0 attendu : la ligne hors extraction n'est pas une violation"),
    termes_manifeste(R, Ms),
    verifie(R, ( member(comptes(K, N), Ms), N == 1, sub_atom(K, _, _, _, wolf), sub_atom(K, _, _, _, hors) ),
            "ligne hors extraction non comptée dans le manifeste").
test(wolf_aucune_ligne_hors_extraction_dans_le_cas_sain) :-
    base_run(R), termes_manifeste(R, Ms),
    verifie(R, \+ ( member(comptes(K, N), Ms), N >= 1, sub_atom(K, _, _, _, wolf), sub_atom(K, _, _, _, hors) ), "comptage hors extraction à tort").
% l'alignement automatique de DBnary est proposé par un pivot (§ 8.5 de la spécification : jamais attesté, jamais une lecture)
test(alignement_de_dbnary_est_automatique_et_propose) :-
    base_run(R), termes_k(R, Ts),
    findall(A, ( member(A, Ts), A = alignement(_, dbnary_fr, _, _, _, _, _, _, _, _) ), As),
    verifie(R, As \== [], "aucun alignement de DBnary"),
    forall(member(alignement(_, _, _, _, _, _, _, M, St, _), As),
           (   verifie(R, M = alignement_automatique(_), "méthode d'un alignement de DBnary"), verifie(R, St == proposee, "statut d'un alignement de DBnary") )).
test(alignement_de_wolf_est_propose) :-
    base_run(R), termes_k(R, Ts),
    forall(member(alignement(_, wolf, _, _, _, _, _, M, St, _), Ts),
           (   verifie(R, M = alignement_automatique(_), "méthode d'un alignement de WOLF"), verifie(R, St == proposee, "statut d'un alignement de WOLF") )).

:- end_tests(k_alignements).

% ---------------------------------------------------------------------------------------------------------------------
% Les votes (INV-V1, INV-V2) : sur ce que la commande construit
% ---------------------------------------------------------------------------------------------------------------------
:- begin_tests(k_votes_construits).

% § 2.2, § 4 : « machin » en WOLF et « machin » en DBnary, alignés sur le même concept, votent ensemble : deux familles
test(le_vote_de_machin_cite_ses_deux_entrees_et_ses_deux_familles) :-
    base_run(R), termes_k(R, Ts),
    verifie(R, ( member(vote(_, machin, 'wn30:90000002-n', Es, Fs, St), Ts) ), "vote (machin, wn30:90000002-n) absent"),
    member(vote(_, machin, 'wn30:90000002-n', Es, Fs, St), Ts),
    verifie(R, ( member(e(wolf, _, _), Es), member(e(dbnary_fr, _, _), Es) ), fmt("entrées du vote : ~q", [Es])),
    verifie(R, Fs == [dbnary, wolf], fmt("familles attendues [dbnary, wolf], obtenues ~q", [Fs])),
    verifie(R, St == proposee, "statut proposee attendu").
% un vote par couple (clé de vote, concept) : « bidule » et « chose » n'ont qu'une entrée, donc une seule famille
test(un_vote_par_couple_meme_sans_accord_entre_familles) :-
    base_run(R), termes_k(R, Ts),
    verifie(R, ( member(vote(_, bidule, 'wn30:90000002-n', [_], [wolf], proposee), Ts) ), "vote de « bidule » attendu"),
    verifie(R, ( member(vote(_, chose, 'wn30:90000004-n', [_], [wolf], proposee), Ts) ), "vote de « chose » attendu").
% tout vote est proposé (INV-V2) ; aucun vote ne cite une entrée absente de k.pl (INV-V1)
test(tous_les_votes_sont_proposes_et_citent_des_entrees_de_k) :-
    base_run(R), termes_k(R, Ts),
    forall(member(vote(_, _, _, Es, _, St), Ts),
           (   verifie(R, St == proposee, "statut de vote"),
               forall(member(e(Re, V, I), Es), verifie(R, memberchk(entree(Re, V, I, _, _, _), Ts), fmt("entrée citée absente : ~q", [e(Re, V, I)]))) )).
% deux versions d'une même ressource forment une seule famille : un vote de WOLF en deux versions ne compte qu'une famille.
% Cas limite (DOUTE : une seconde version de WOLF n'est pas dans la verticale, faute de config) : sans objet ici.

:- end_tests(k_votes_construits).

% ---------------------------------------------------------------------------------------------------------------------
% INV-Q1, INV-Q2, INV-J1 ; les statuts (§ 3) ; les jugements
% ---------------------------------------------------------------------------------------------------------------------
j_ligne(Id, Sel, Statut, Src, Meth, Cites, T) :-
    format(string(T), "~q.~n", [jugement(Id, Sel, Statut, Src, Meth, iconographie_fr, guide_0_1, '2026-11-29', 'justification de l essai', Cites)]).

relation_de(Ts, Ress, IdO, Concept, Rel) :-
    member(relation(Rel, lexicalisation, [e(Ress, _, IdO), Concept], _, _, _), Ts), !.
qualif_de(Ts, Rel, Statut, Etat) :- member(qualification(Rel, Statut, Etat, _, _), Ts), !.

:- begin_tests(k_jugements).

test(sain_jugements_du_jeu_de_base) :- base_run(R), coherent(R).

% § 3.3 : sans jugement, un alignement automatique est proposé ; une lecture d'une ressource éditoriale est attestée
test(sans_jugement_un_alignement_automatique_est_propose_et_une_lecture_editoriale_attestee) :-
    base_run(R), termes_k(R, Ts),
    % DBnary : alignement par pivot, aucun jugement : proposee
    verifie(R, ( member(relation(Rel, lexicalisation, [e(dbnary_fr, _, _), 'wn30:90000002-n'], _, _, _), Ts), qualif_de(Ts, Rel, S, E), S == proposee, E == normal ),
            "la lexicalisation de DBnary sans jugement doit être proposee"),
    % AAT : lecture d'un thésaurus (famille éditoriale), aucun jugement : attestee
    verifie(R, ( member(relation(Rel2, hierarchie_documentaire, ['aat:90000101'|_], _, _, _), Ts), qualif_de(Ts, Rel2, S2, E2), S2 == attestee, E2 == normal ),
            "la hiérarchie de l'AAT sans jugement doit être attestee").
test(statut_effectif_attestee_par_jugement) :-
    base_run(R), termes_k(R, Ts), relation_de(Ts, wolf, '90000004-n/chose', 'wn30:90000004-n', Rel),
    verifie(R, ( qualif_de(Ts, Rel, S, E), S == attestee, E == normal ), "« chose » attestée par j_chose attendue").
% un rejet : statut rejetee, et aucun appui négatif (§ 3.1) : aucun fait d'incompatibilité ni de distinction n'en résulte
test(statut_effectif_rejetee_par_jugement) :-
    base_run(R), termes_k(R, Ts), relation_de(Ts, wolf, '90000002-n/bidule', 'wn30:90000002-n', Rel),
    verifie(R, ( qualif_de(Ts, Rel, S, E), S == rejetee, E == normal ), "« bidule » rejetée attendue"),
    verifie(R, \+ ( member(T, Ts), functor(T, incompatibilite_k, _) ), "un rejet ne crée aucun appui négatif"),
    verifie(R, \+ ( member(T, Ts), compound(T), functor(T, F, _), memberchk(F, [distincts_k, distinction_individus_k]), contient_texte(T, 'wn30:90000002-n') ), "un rejet est devenu une distinction").
% § 3.3 : attestée et rejetée de même périmètre : relation contestée (état), de statut proposee
test(attestee_et_rejetee_donnent_une_relation_contestee) :-
    base_run(R), termes_k(R, Ts), relation_de(Ts, wolf, '90000003-n/trucmuche', 'wn30:90000003-n', Rel),
    verifie(R, ( qualif_de(Ts, Rel, S, E), S == proposee, E == contestee ), "« trucmuche » contestée attendue"),
    % elle reste identifiable avec ses jugements
    member(qualification(Rel, _, contestee, Eff, _), Ts), verifie(R, length(Eff, 2), fmt("deux jugements effectifs attendus : ~q", [Eff])).
% § 3.3 : une adjudication prime sur les jugements qu'elle cite, et sur eux seuls ; l'historique reste complet
test(adjudication_depart_une_contestation_et_l_historique_reste_complet) :-
    base_run(R), termes_k(R, Ts), relation_de(Ts, wolf, '90000002-n/machin', 'wn30:90000002-n', Rel),
    verifie(R, ( qualif_de(Ts, Rel, S, E), S == attestee, E == normal ), "« machin » attestée par adjudication attendue"),
    findall(J, ( member(jugement(J, Rel, _, _, _, _, _, _, _, _), Ts) ), Js),
    verifie(R, length(Js, 3), fmt("trois jugements conservés (deux avis, une adjudication) : ~q", [Js])),
    member(qualification(Rel, _, _, Eff, _), Ts), verifie(R, length(Eff, 1), fmt("un jugement effectif : ~q", [Eff])).
% § 3.3 : l'adjudication ne remplace rien : les jugements cités restent lisibles et cités par leur empreinte
test(l_adjudication_cite_les_jugements_departages_par_leur_empreinte) :-
    base_run(R), termes_k(R, Ts),
    verifie(R, ( member(jugement(_, _, attestee, _, adjudication, _, _, _, _, Cites), Ts), length(Cites, 2),
                 forall(member(C, Cites), memberchk(jugement(C, _, _, _, _, _, _, _, _, _), Ts)) ), "citations de l'adjudication").
% § 3.3 : un jugement postérieur qui contredit l'adjudication, et qu'elle ne cite pas, rouvre la contestation
test(un_jugement_posterieur_rouvre_la_contestation) :-
    j_ligne(j_machin_tardif, lexicalisation(wolf, '90000002-n/machin', 'wn30:90000002-n'), rejetee, personne(relectrice_c), relecture_de_test, [], J),
    lance([jug_ajoute(J)], R), coherent(R), termes_k(R, Ts), relation_de(Ts, wolf, '90000002-n/machin', 'wn30:90000002-n', Rel),
    verifie(R, ( qualif_de(Ts, Rel, S, E), S == proposee, E == contestee ), "contestation rouverte attendue").
% § 3.3, règle 4 : un jugement d'un autre périmètre ne s'applique pas
test(jugement_d_un_autre_perimetre_ne_s_applique_pas) :-
    format(string(J), "~q.~n", [jugement(j_autre, lexicalisation(wolf, '90000004-n/chose', 'wn30:90000004-n'), rejetee, personne(relectrice_c), relecture_de_test, autre_perimetre, guide_0_1, '2026-11-29', 'ailleurs', [])]),
    lance([jug_ajoute(J)], R), coherent(R), termes_k(R, Ts), relation_de(Ts, wolf, '90000004-n/chose', 'wn30:90000004-n', Rel),
    verifie(R, ( qualif_de(Ts, Rel, S, E), S == attestee, E == normal ), "« chose » reste attestée").

% INV-Q1 (§ 6.4) : « Une source vide, anonyme ou une méthode `aucune` est une violation primaire, et le jugement n'est pas recevable :
% il ne fonde aucun statut (un terme de jugement mal typé reste une erreur de lecture, code 2). »
q1_viole(Statut, Src, Meth) :-
    j_ligne(j_q1, lexicalisation(wolf, '90000004-n/chose', 'wn30:90000004-n'), Statut, Src, Meth, [], J),
    lance([jug_remplace("jugement(j_chose,", "jugement(j_chose_orig,"), jug_ajoute(J)], R), coherent(R),
    verifie(R, R.code =:= 1, "code 1 attendu : violation primaire INV-Q1"),
    violations(R, Vs), primaires(Vs, P), verifie(R, memberchk('INV-Q1', P), fmt("INV-Q1 primaire attendue, obtenu ~q", [P])).
test(q1_attestee_sans_source_anonyme) :- q1_viole(attestee, personne(anonyme), relecture_de_test).
test(q1_attestee_sans_source_vide) :- q1_viole(attestee, personne(''), relecture_de_test).
test(q1_attestee_methode_aucune) :- q1_viole(attestee, personne(relectrice_a), aucune).
test(q1_attestee_methode_vide) :- q1_viole(attestee, personne(relectrice_a), '').
test(q1_rejetee_sans_source_anonyme) :- q1_viole(rejetee, personne(anonyme), relecture_de_test).
test(q1_rejetee_sans_source_vide) :- q1_viole(rejetee, personne(''), relecture_de_test).
test(q1_rejetee_methode_aucune) :- q1_viole(rejetee, personne(relectrice_a), aucune).
test(q1_source_ressource_vide) :- q1_viole(attestee, ressource(''), lecture_de_la_ressource).
% un terme de jugement mal typé reste une erreur de lecture (code 2), non une violation
test(jugement_mal_type_est_une_erreur_de_lecture) :-
    j_ligne(j_q1, lexicalisation(wolf, '90000004-n/chose', 'wn30:90000004-n'), attestee, 12, relecture_de_test, [], J),
    lance([jug_ajoute(J)], R), refus_de(R, 2, aucune).
% le jugement non recevable ne fonde aucun statut : la relation reste ce qu'elle serait sans lui (proposée, aucun appui)
test(un_jugement_non_recevable_ne_fonde_rien) :-
    jugements_sans_wolf(J0),
    j_ligne(j_q1, lexicalisation(wolf, '90000004-n/chose', 'wn30:90000004-n'), attestee, personne(anonyme), relecture_de_test, [], J1),
    string_concat(J0, J1, J),
    lance([jug(J)], R), coherent(R), verifie(R, R.code =:= 1, "code 1 attendu"),
    termes_k(R, Ts), relation_de(Ts, wolf, '90000004-n/chose', 'wn30:90000004-n', Rel),
    verifie(R, ( qualif_de(Ts, Rel, S, E), S == proposee, E == normal ), "la relation doit rester proposée : le jugement non recevable ne fonde rien"),
    verifie(R, \+ ( member(Tl, Ts), appui_de(Tl, Rel) ), "un appui a été compilé sur un jugement non recevable"),
    verifie(R, \+ ( member(qualification(Rel, attestee, _, _, _), Ts) ), "statut attestee fondé sur un jugement non recevable").
test(un_rejet_non_recevable_ne_fonde_aucun_rejet) :-
    jugements_sans_wolf(J0),
    j_ligne(j_q1, lexicalisation(wolf, '90000004-n/chose', 'wn30:90000004-n'), rejetee, personne(relectrice_a), aucune, [], J1),
    string_concat(J0, J1, J),
    lance([jug(J)], R), coherent(R), termes_k(R, Ts), relation_de(Ts, wolf, '90000004-n/chose', 'wn30:90000004-n', Rel),
    verifie(R, ( qualif_de(Ts, Rel, S, _), S \== rejetee ), "un rejet non recevable ne rejette rien").
% sain : source et méthode nommées (le jeu de base) ; limite : une source de type ressource nommée suffit
test(q1_source_ressource_nommee_est_admise) :-
    j_ligne(j_q1, lexicalisation(wolf, '90000004-n/chose', 'wn30:90000004-n'), attestee, ressource(wolf), lecture_de_la_ressource, [], J),
    sans_regle([jug_ajoute(J)], 'INV-Q1').
% limite : le statut proposee n'exige pas de relecture nommée
test(q1_proposee_n_exige_pas_de_relecture_nommee) :-
    j_ligne(j_q1, lexicalisation(wolf, '90000004-n/chose', 'wn30:90000004-n'), proposee, personne(anonyme), aucune, [], J),
    sans_regle([jug_ajoute(J)], 'INV-Q1').
test(q1_sain_jeu_de_base) :- sans_regle([], 'INV-Q1').
% INV-Q1 : « Deux jugements de même contenu sont une violation, qui nomme les deux. » (B10 : jamais un échec muet)
test(deux_jugements_de_meme_contenu_violation_qui_nomme_les_deux) :-
    base_contenu('jugements.pl', J0), split_string(J0, "\n", "", Ls), member(L, Ls), sub_string(L, 0, _, _, "jugement(j_chose,"), !,
    sub_string(L, 16, _, 0, Reste), string_concat("jugement(j_chose_bis", Reste, Dup0), string_concat(Dup0, "\n", Dup),
    lance([jug_ajoute(Dup)], R), coherent(R), verifie(R, R.code =:= 1, "code 1 attendu (violation, non un échec)"),
    violations(R, Vs), primaires(Vs, P), verifie(R, memberchk('INV-Q1', P), fmt("INV-Q1 primaire attendue, obtenu ~q", [P])),
    verifie(R, ( member(violation('INV-Q1', primaire, O, D), Vs), contient_atome(f(O, D), j_chose), contient_atome(f(O, D), j_chose_bis) ),
            "la violation doit nommer les deux jugements (j_chose et j_chose_bis)").

% INV-J1 (§ 6.4) : « Un jugement qui vise une relation absente du K est une violation primaire ; il est gardé, sans effet. »
test(un_jugement_qui_vise_une_relation_absente_est_une_violation_gardee_sans_effet) :-
    j_ligne(j_orphelin, lexicalisation(wolf, '90000099-n/fantome', 'wn30:90000099-n'), attestee, personne(relectrice_a), relecture_de_test, [], J),
    lance([jug_ajoute(J)], R), coherent(R), verifie(R, R.code =:= 1, "code 1 attendu (violation primaire, non une erreur de lecture)"),
    violations(R, Vs), primaires(Vs, P), verifie(R, memberchk('INV-J1', P), fmt("INV-J1 primaire attendue, obtenu ~q", [P])),
    termes_k(R, Ts),
    % gardé : le jugement figure dans k.pl (l'historique ne perd rien)
    verifie(R, ( member(jugement(_, _, attestee, personne(relectrice_a), relecture_de_test, _, _, _, 'justification de l essai', _), Ts) ), "le jugement orphelin doit être gardé"),
    % sans effet : aucune relation n'est devenue attestée ni aucun appui n'est apparu pour lui
    verifie(R, \+ ( member(T, Ts), compound(T), functor(T, lexicalisation_k, _), contient_atome(T, 'wn30:90000099-n') ), "un appui a été compilé pour une relation absente"),
    base_run(R0), termes_k(R0, T0),
    findall(S, ( member(qualification(_, S, _, _, _), Ts) ), Sts), findall(S, ( member(qualification(_, S, _, _, _), T0) ), Sts0),
    msort(Sts, A), msort(Sts0, B), verifie(R, A == B, "les statuts effectifs des autres relations ont changé").

% § 3.3 : une adjudication cite les jugements qu'elle départage ; une citation inconnue est une erreur nommée.
% DOUTE : code 1 ou 2, INV-J1 ou INV-Q1 nommée.
test(adjudication_qui_cite_un_jugement_inconnu) :-
    j_ligne(j_adj_vide, lexicalisation(wolf, '90000004-n/chose', 'wn30:90000004-n'), attestee, personne(adjudicatrice), adjudication, [j_inexistant], J),
    lance([jug_ajoute(J)], R), verifie(R, memberchk(R.code, [1, 2]), "code 1 ou 2 attendu"),
    verifie(R, ( nomme(R, 'INV-J1') ; nomme(R, 'INV-Q1') ), "ni INV-J1 ni INV-Q1 nommée").

% INV-J1 : l'historique est en ajout seul. Deux constructions dans le même dossier : la seconde relit k.pl de la première.
deux_constructions(Mods2, R1, R2) :-
    scenario_sain(S), lancer(S, R1), coherent(R1),
    appliquer(Mods2, S, S2), lancer(S2, [sortie(R1.sortie)], R2).
test(j1_ajouter_un_jugement_est_sain) :-
    j_ligne(j_nouveau, lexicalisation(wolf, '90000004-n/chose', 'wn30:90000004-n'), attestee, personne(relectrice_c), relecture_de_test, [], J),
    deux_constructions([jug_ajoute(J)], _, R2), coherent(R2), verifie(R2, R2.code =:= 0, "code 0 attendu").
test(j1_reconstruire_sans_changement_est_sain) :- deux_constructions([], _, R2), coherent(R2), verifie(R2, R2.code =:= 0, "code 0 attendu").
test(j1_un_jugement_modifie_est_une_violation) :-
    deux_constructions([jug_remplace("sens central", "sens central, reecrit")], _, R2), coherent(R2),
    verifie(R2, R2.code =:= 1, "code 1 attendu"), violations(R2, Vs), primaires(Vs, P), verifie(R2, memberchk('INV-J1', P), "INV-J1 primaire attendue").
test(j1_un_jugement_retire_est_une_violation) :-
    base_contenu('jugements.pl', J0), split_string(J0, "\n", "", Ls),
    exclude([L]>>sub_string(L, 0, _, _, "jugement(j_bidule_rejet,"), Ls, Ls1), atomic_list_concat(Ls1, '\n', J1a), atom_string(J1a, J1),
    deux_constructions([jug(J1)], _, R2), coherent(R2),
    verifie(R2, R2.code =:= 1, "code 1 attendu"), violations(R2, Vs), primaires(Vs, P), verifie(R2, memberchk('INV-J1', P), "INV-J1 primaire attendue").
test(j1_un_jugement_change_de_statut_est_une_violation) :-
    deux_constructions([jug_remplace("rejetee, personne(relectrice_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'sens hors du perimetre'",
                                     "attestee, personne(relectrice_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'sens hors du perimetre'")], _, R2),
    coherent(R2), violations(R2, Vs), primaires(Vs, P), verifie(R2, memberchk('INV-J1', P), "INV-J1 primaire attendue").

% INV-Q2 (par la commande) : un postulat de référence n'est pas une relation qualifiée ; il est déclaré avec ses contre-exemples (§ 2.5)
test(q2_postulats_declares_sans_statut_de_qualification) :-
    base_run(R), termes_k(R, Ts),
    forall(member(relation(Rel, _, _, _, postulat_reference, _), Ts),
           verifie(R, \+ member(qualification(Rel, _, _, _, _), Ts), "un postulat porte un statut de qualification")).
% INV-P1 (§ 6.4) : « un postulat de référence n'est compilé que s'il est complet : déclaré, avec son énoncé, sa justification, sa version,
% ses cas et au moins un contre-exemple (§ 2.5), et cité par le K nommé. Un postulat incomplet est une violation primaire, et il n'est
% pas compilé. »
postulat_a(Enonce, Justif, Version, Cas, Contre, postulat(postulat_a, Enonce, Justif, Version, Cas, Contre)).
user:inclusion_du_postulat(Ts, Post) :-
    atom_concat('postulat:', Post, Regle),
    (   member(inclusion_k(_, _, Regle, _, _), Ts) -> true ; member(postulat_k(_, _, Regle, _, _), Ts) -> true ; member(postulat_k(_, _, Post, _, _), Ts) ).
postulat_incomplet(Mod) :-
    lance([Mod], R), coherent(R), verifie(R, R.code =:= 1, "code 1 attendu : violation primaire INV-P1"),
    violations(R, Vs), primaires(Vs, P), verifie(R, memberchk('INV-P1', P), fmt("INV-P1 primaire attendue, obtenu ~q", [P])),
    termes_k(R, Ts),
    verifie(R, \+ inclusion_du_postulat(Ts, postulat_a), "un postulat incomplet est compilé (inclusion_k)"),
    verifie(R, \+ ( member(postulat_k(_, _, Regle, _, _), Ts), sub_atom(Regle, _, _, _, postulat_a) ), "un postulat incomplet est compilé (postulat_k)"),
    % le postulat complet voisin reste compilé
    verifie(R, inclusion_du_postulat(Ts, postulat_b), "le postulat complet postulat_b doit rester compilé").
test(p1_postulat_sans_contre_exemple) :-
    postulat_a('enonce inventé a', 'justification inventée', 'ref-0', [cas_a], [], P), postulat_incomplet(cfg(P)).
test(p1_postulat_sans_enonce) :-
    postulat_a('', 'justification inventée', 'ref-0', [cas_a], [contre_exemple_a], P), postulat_incomplet(cfg(P)).
test(p1_postulat_sans_justification) :-
    postulat_a('enonce inventé a', '', 'ref-0', [cas_a], [contre_exemple_a], P), postulat_incomplet(cfg(P)).
test(p1_postulat_sans_version) :-
    postulat_a('enonce inventé a', 'justification inventée', '', [cas_a], [contre_exemple_a], P), postulat_incomplet(cfg(P)).
test(p1_postulat_sans_cas) :-
    postulat_a('enonce inventé a', 'justification inventée', 'ref-0', [], [contre_exemple_a], P), postulat_incomplet(cfg(P)).
% cité par le K nommé mais jamais déclaré : incomplet
test(p1_postulat_cite_mais_non_declare) :-
    lance([sans_cfg(postulat(postulat_a, _, _, _, _, _))], R), coherent(R), verifie(R, R.code =:= 1, "code 1 attendu"),
    violations(R, Vs), primaires(Vs, P), verifie(R, memberchk('INV-P1', P), fmt("INV-P1 primaire attendue, obtenu ~q", [P])),
    termes_k(R, Ts), verifie(R, \+ inclusion_du_postulat(Ts, postulat_a), "un postulat non déclaré est compilé").
% sain : les deux postulats complets du K nommé sont compilés, avec leur règle (le postulat), et sans violation
test(p1_postulats_complets_sont_compiles) :-
    base_run(R), coherent(R), termes_k(R, Ts), violations(R, Vs), regles(Vs, Rs), verifie(R, \+ memberchk('INV-P1', Rs), "INV-P1 à tort"),
    verifie(R, inclusion_du_postulat(Ts, postulat_a), "postulat_a doit être compilé"), verifie(R, inclusion_du_postulat(Ts, postulat_b), "postulat_b doit être compilé").
% § 3.4 : « Une relation d'origine postulat_reference n'est compilée que dans un K nommé qui la déclare » : un postulat complet que le K
% nommé ne cite pas n'est pas compilé
test(un_postulat_non_cite_par_le_k_nomme_n_est_pas_compile) :-
    lance([cfg(k_nomme(k_essai, [wordnet30, wolf, dbnary_fr, aat, redaction], [attestee], [postulat_b], iconographie_fr, attestees_seules))], R), coherent(R),
    termes_k(R, Ts), verifie(R, \+ inclusion_du_postulat(Ts, postulat_a), "un postulat non cité par le K nommé est compilé"),
    verifie(R, inclusion_du_postulat(Ts, postulat_b), "le postulat cité doit rester compilé").

:- end_tests(k_jugements).

% ---------------------------------------------------------------------------------------------------------------------
% INV-N1, INV-N2, INV-N3 : les clés (§ 4) et les entrées (§ 2.2)
% ---------------------------------------------------------------------------------------------------------------------
:- begin_tests(k_cles).

% § 2.2 : deux formes d'origine différentes de même clé sont deux entrées d'un même synset ; la collision est rapportée
collision(Forme1, Forme2) :-
    format(string(L), "90000001-n\tfra:lemma\t~w\n90000001-n\tfra:lemma\t~w\n", [Forme1, Forme2]),
    lance([ajoute(wolf, L)], R), coherent(R),
    % § 6.2 : INV-N1 est un signalement ; seul, il donne le code 0, et il est rapporté
    verifie(R, R.code =:= 0, "code 0 attendu : INV-N1 est un signalement"),
    violations(R, Vs), verifie(R, memberchk(violation('INV-N1', signalement, _, _), Vs), "signalement INV-N1 attendu"),
    termes_k(R, Ts), formes_au_concept(Ts, 'wn30:90000001-n', Forme1, L1), formes_au_concept(Ts, 'wn30:90000001-n', Forme2, L2),
    verifie(R, ( L1 = [E1], L2 = [E2], E1 \== E2 ), "une entrée par forme d'origine attendue, deux entrées distinctes"),
    % les deux entrées gardent leur forme d'origine, et leurs identités diffèrent (l'identité ne passe jamais par une clé)
    E1 = entree(_, _, I1, _, _, _), E2 = entree(_, _, I2, _, _, _), verifie(R, I1 \== I2, "identités confondues"),
    % une égalité de clés n'est jamais une preuve d'identité (§ 4) : aucun alias n'en résulte
    verifie(R, \+ ( member(T, Ts), compound(T), functor(T, alias_k, _) ), "un alias a été créé par une égalité de clés"),
    verifie(R, \+ ( member(relation(_, alias, _, _, _, _), Ts) ), "une relation d'alias a été créée par une égalité de clés").

test(n1_chose_majuscule) :- collision("chose", "Chose").
test(n1_nfc_et_nfd) :- collision("\u00E9t\u00E9", "e\u0301te\u0301").
test(n1_espace_insecable_et_espace) :- collision("pomme de terre", "pomme\u00A0de\u00A0terre").
test(n1_suite_d_espaces) :- collision("pomme de terre", "pomme  de   terre").
% le pliage complet de casse (CaseFolding, statuts C et F) : « İ » se plie en « i » suivi de U+0307 ; « ß » en « ss » ; « ﬁ » en « fi »
test(n1_pliage_complet_i_majuscule_pointe) :- collision("i\u0307stanbul", "\u0130stanbul").
test(n1_pliage_complet_sharp_s) :- collision("strasse", "Stra\u00DFe").
test(n1_pliage_complet_ligature_fi) :- collision("fin", "\uFB01n").
test(n1_majuscule_accentuee) :- collision("\u00E9t\u00E9", "\u00C9T\u00C9").
% négatifs : aucun retrait de diacritique, pas de NFKC (§ 4, table des clés). DOUTE : le texte de § 4 dit que « Pâris » et
% « Paris » ont la même cle_recherche, ce qui contredit la table (aucun retrait de diacritique) ; le test suit la table.
test(n1_pas_de_collision_pour_les_diacritiques) :-
    sans_regle([ajoute(wolf, "90000001-n\tfra:lemma\tPâris\n90000001-n\tfra:lemma\tParis\n")], 'INV-N1').
test(n1_pas_de_nfkc_pleine_chasse) :-
    sans_regle([ajoute(wolf, "90000001-n\tfra:lemma\tchose\n90000001-n\tfra:lemma\t\uFF43\uFF48\uFF4F\uFF53\uFF45\n")], 'INV-N1').
test(n1_sain) :- sans_regle([], 'INV-N1').
% limite : la même forme exacte dans deux ressources (« machin ») n'est pas une collision
test(n1_meme_forme_exacte_dans_deux_ressources_n_est_pas_une_collision) :- sans_regle([], 'INV-N1').
% limite : la même forme dans deux synsets différents
test(n1_meme_forme_dans_deux_synsets) :- sans_regle([ajoute(wolf, "90000003-n\tfra:lemma\tchose\n")], 'INV-N1').

% INV-N2 : une collision qui change un vote est rapportée avec le vote.
% « Chose » (DBnary) et « chose » (WOLF) désignent le même concept : leur clé commune les fait voter ensemble.
test(n2_collision_entre_deux_familles_change_le_vote) :-
    Onto = "\ndbn-fra:chose__nom__1 a ontolex:LexicalEntry, ontolex:Word ;\n    rdfs:label \"Chose\"@fr ;\n    lexinfo:partOfSpeech lexinfo:noun ;\n    ontolex:sense dbn-fra:__ws_1_chose__nom__1 .\n\ndbn-fra:__tr_eng_1_chose__nom__1 a dbnary:Translation ;\n    dbnary:isTranslationOf dbn-fra:chose__nom__1 ;\n    dbnary:targetLanguage lexvo:eng ;\n    dbnary:writtenForm \"quibble\"@en .\n",
    Enh = "\ndbn-fra:__tr_eng_1_chose__nom__1 dbnary:isTranslationOf dbn-fra:__ws_1_chose__nom__1 .\n",
    lance([ajoute(db_onto, Onto), ajoute(db_enh, Enh)], R), coherent(R),
    violations(R, Vs), regles(Vs, Rs),
    verifie(R, R.code =:= 0, "code 0 attendu : INV-N1 et INV-N2 sont des signalements"),
    verifie(R, memberchk('INV-N1', Rs), "INV-N1 attendue"), verifie(R, memberchk('INV-N2', Rs), "INV-N2 attendue"),
    % « avec le vote » : la violation nomme le vote ou son couple (clé, concept)
    member(violation('INV-N2', signalement, O, D), Vs),
    verifie(R, ( contient_texte(f(O, D), chose) ; contient_texte(f(O, D), 'wn30:90000004-n') ), "INV-N2 ne nomme ni la clé ni le concept du vote"),
    % le vote commun existe, avec les deux entrées
    termes_k(R, Ts), verifie(R, ( member(vote(_, chose, 'wn30:90000004-n', Es, Fs, _), Ts), length(Es, 2), Fs == [dbnary, wolf] ), "vote commun de « chose »").
test(n2_sain_sans_collision) :- sans_regle([], 'INV-N2').
% § 6.4 : « Elle change le vote dès qu'elle change ses entrées, même à l'intérieur d'une seule famille »
test(n2_collision_a_l_interieur_d_une_seule_famille) :-
    lance([ajoute(wolf, "90000001-n\tfra:lemma\tzut\n90000001-n\tfra:lemma\tZut\n")], R), coherent(R),
    violations(R, Vs), verifie(R, memberchk(violation('INV-N1', signalement, _, _), Vs), "INV-N1 attendue"),
    verifie(R, memberchk(violation('INV-N2', signalement, _, _), Vs), "INV-N2 attendue même dans une seule famille"),
    termes_k(R, Tk), verifie(R, ( member(vote(_, zut, 'wn30:90000001-n', Es, [wolf], _), Tk), length(Es, 2) ), "vote à deux entrées d'une seule famille").
% négatif : deux entrées de même clé dans deux synsets différents ne partagent aucun vote
test(n2_meme_cle_dans_deux_synsets_ne_change_aucun_vote) :-
    sans_regle([ajoute(wolf, "90000001-n\tfra:lemma\tzut\n90000003-n\tfra:lemma\tZut\n")], 'INV-N2').

% § 6.2 : les signalements sont « toujours rapportés et comptés, dans le rapport et dans le manifeste »
test(les_signalements_sont_comptes_dans_le_rapport_et_le_manifeste) :-
    lance([ajoute(wolf, "90000001-n\tfra:lemma\tzut\n90000001-n\tfra:lemma\tZut\n90000004-n\tfra:lemma\ta\u0085b\n")], R), coherent(R),
    sortie_texte(R, 'rapport.txt', Rap), termes_manifeste(R, Ms),
    forall(member(Regle-Frag, ['INV-N1'-'N1', 'INV-N2'-'N2', 'INV-N3'-'N3']),
           (   atom_string(Regle, RS), verifie(R, sub_string(Rap, _, _, _, RS), fmt("~w absente du rapport", [Regle])),
               verifie(R, ( sub_term(A, Ms), atom(A), sub_atom(A, _, _, _, Frag) ), fmt("~w absente du manifeste", [Regle])) )).

% INV-N3 : une forme suspecte est signalée et gardée, avec l'attribut forme_suspecte
suspecte(Forme) :-
    format(string(L), "90000004-n\tfra:lemma\t~w\n", [Forme]),
    lance([ajoute(wolf, L)], R), coherent(R),
    % § 6.2 : INV-N3 est un signalement : code 0 s'il est seul
    verifie(R, R.code =:= 0, "code 0 attendu : INV-N3 est un signalement"),
    violations(R, Vs), verifie(R, memberchk(violation('INV-N3', signalement, _, _), Vs), "signalement INV-N3 attendu"),
    termes_k(R, Ts), formes(Ts, wolf, Forme, Es),
    verifie(R, Es = [entree(_, _, _, _, _, A)], "la forme d'origine doit être gardée telle quelle, dans une seule entrée"),
    verifie(R, memberchk(forme_suspecte-_, A), "attribut forme_suspecte absent").
test(n3_c1_u009c_au_lieu_de_oe) :- suspecte("c\u009Cur").
test(n3_c1_u0085) :- suspecte("a\u0085b").
test(n3_c0_bel) :- suspecte("a\u0007b").
test(n3_c0_escape) :- suspecte("a\u001Bb").
test(n3_c0_retour_chariot) :- suspecte("a\rb").
test(n3_c1_u0080_limite_basse) :- suspecte("a\u0080b").
test(n3_c1_u009f_limite_haute) :- suspecte("a\u009Fb").
% DOUTE : U+007F (DEL) n'est ni C0 ni C1 au sens strict des plages ; le contrat de l'implémenteur le traite en contrôle (Cc) ; le test suit le contrat
test(n3_c0_u007f_delete) :- suspecte("a\u007Fb").
% négatifs et limites : U+00A0 n'est pas un contrôle ; « œ » correct non plus ; U+00A1 (juste après C1) non plus
test(n3_u00a0_n_est_pas_suspect) :- sans_regle([ajoute(wolf, "90000004-n\tfra:lemma\tpomme\u00A0de\u00A0terre\n")], 'INV-N3').
test(n3_oe_correct_n_est_pas_suspect) :- sans_regle([ajoute(wolf, "90000004-n\tfra:lemma\tc\u0153ur\n")], 'INV-N3').
test(n3_u00a1_n_est_pas_suspect) :- sans_regle([ajoute(wolf, "90000004-n\tfra:lemma\ta\u00A1b\n")], 'INV-N3').
test(n3_sain) :- sans_regle([], 'INV-N3').
% § 6.3 : U+2028 et U+2029 à l'intérieur d'un champ sont des caractères, pas des fins de ligne ; ce ne sont pas des contrôles
test(n3_u2028_est_un_caractere_pas_une_fin_de_ligne) :-
    lance([ajoute(wolf, "90000004-n\tfra:lemma\ta\u2028b\n")], R), coherent(R), verifie(R, R.code =:= 0, "code 0 attendu"),
    termes_k(R, Ts), formes(Ts, wolf, "a\u2028b", Es), verifie(R, Es = [_], "une entrée de forme exacte attendue"),
    formes(Ts, wolf, "a", Ea), verifie(R, Ea == [], "la ligne a été coupée à U+2028").
test(n3_u2029_est_un_caractere) :-
    lance([ajoute(wolf, "90000004-n\tfra:lemma\ta\u2029b\n")], R), coherent(R), verifie(R, R.code =:= 0, "code 0 attendu"),
    termes_k(R, Ts), formes(Ts, wolf, "a\u2029b", Es), verifie(R, Es = [_], "une entrée de forme exacte attendue").
% U+0085 : un caractère (suspect, C1), jamais une fin de ligne ; la forme est gardée entière
test(n3_u0085_ne_coupe_pas_la_ligne) :-
    lance([ajoute(wolf, "90000004-n\tfra:lemma\ta\u0085b\n")], R), coherent(R),
    termes_k(R, Ts), formes(Ts, wolf, "a\u0085b", Es), verifie(R, Es = [_], "une entrée de forme exacte attendue"),
    formes(Ts, wolf, "a", Ea), verifie(R, Ea == [], "la ligne a été coupée à U+0085").
% la forme n'est jamais corrigée en silence : un U+009C reste un U+009C
test(n3_la_forme_n_est_pas_corrigee) :-
    lance([ajoute(wolf, "90000004-n\tfra:lemma\tc\u009Cur\n")], R),
    termes_k(R, Ts), formes(Ts, wolf, "c\u009Cur", Es), verifie(R, Es = [_], "forme altérée"),
    formes(Ts, wolf, "c\u0153ur", Ec), verifie(R, Ec == [], "une forme corrigée est apparue comme entrée").
% § 6.3 : la forme est échappée par la quotation : plusieurs contrôles dans une forme, K relu à l'identique
test(n3_formes_a_controles_se_relisent_a_l_identique) :-
    lance([ajoute(wolf, "90000004-n\tfra:lemma\ta\u0085\u0007\u009Cb\n")], R), coherent(R),
    termes_k(R, Ts), formes(Ts, wolf, "a\u0085\u0007\u009Cb", Es), verifie(R, Es = [_], "la forme n'a pas survécu à la quotation").
% § 6.3 : « Les lecteurs des formats à lignes acceptent LF et CRLF : un CR immédiatement suivi de LF appartient à la fin de ligne.
% Tout autre CR est un caractère de contrôle de la forme (INV-N3). » (cas 4i du rapport)
crlf(Texte, Crlf) :- split_string(Texte, "\n", "", Ls0), exclude(==(""), Ls0, Ls), atomic_list_concat(Ls, '\r\n', J), atom_string(J, J1), string_concat(J1, "\r\n", Crlf).
test(wolf_en_crlf_est_accepte_sans_signalement) :-
    base_contenu('wolf.tab', T), crlf(T, T1),
    lance([fichier(wolf, T1)], R), coherent(R), verifie(R, R.code =:= 0, "code 0 attendu"),
    termes_k(R, Ts), forall(member(F, ["machin", "bidule", "trucmuche", "chose"]), ( formes(Ts, wolf, F, E), verifie(R, E = [_], fmt("forme ~w exacte attendue", [F])) )),
    violations(R, Vs), verifie(R, Vs == [], fmt("aucun signalement attendu pour un fichier CRLF, obtenu ~q", [Vs])),
    verifie(R, \+ ( member(entree(wolf, _, _, F, _, _), Ts), sub_atom(F, _, _, _, '\r') ), "un CR de fin de ligne est resté dans une forme").
test(wordnet_en_crlf_est_accepte) :-
    base_contenu('wordnet30.data', T), split_string(T, "\n", "", Ls0), exclude(==(""), Ls0, Ls), atomic_list_concat(Ls, '\r\n', J), atom_string(J, J1), string_concat(J1, "\r\n", T1),
    lance([fichier(wn, T1)], R), coherent(R), verifie(R, R.code =:= 0, "code 0 attendu"),
    termes_k(R, Ts), verifie(R, member(concept('wn30:90000002-n', wordnet30, _, _, A), Ts), "concept lu absent"),
    verifie(R, ( memberchk(lemmes-Lm, A), Lm == [flibber, flob] ), fmt("lemmes exacts attendus (sans CR), obtenu ~q", [A])).
test(un_cr_isole_au_milieu_d_une_forme_est_un_controle_signale) :-
    suspecte("a\rb").

:- end_tests(k_cles).

% ---------------------------------------------------------------------------------------------------------------------
% INV-E1, INV-E2
% ---------------------------------------------------------------------------------------------------------------------
:- begin_tests(k_vides).

% INV-E1 (§ 6.4) : un ensemble attendu non vide qui est vide est une VIOLATION PRIMAIRE : code 1, jamais un code nul ni une erreur de
% lecture ; le K est écrit pour le diagnostic (il n'est pas chargeable, § 6.3).
vide_refuse(Mods) :-
    lance(Mods, R), coherent(R),
    verifie(R, R.code =:= 1, "code 1 attendu (violation primaire INV-E1)"),
    violations(R, Vs), primaires(Vs, P), verifie(R, memberchk('INV-E1', P), fmt("INV-E1 primaire attendue, obtenu ~q", [P])).
test(e1_wolf_vide_0_octet) :- vide_refuse([fichier(wolf, "")]).                                      % 7a
test(e1_wolf_entete_seul) :- vide_refuse([fichier(wolf, "# wolf\tfra\thttps://example.invalid/synthetique\tCeCILL-C\n")]).
test(e1_wolf_sans_ligne_du_sous_arbre) :-
    vide_refuse([fichier(wolf, "# wolf\tfra\thttps://example.invalid/synthetique\tCeCILL-C\n90000099-n\tfra:lemma\thorsarbre\n")]).
test(e1_wordnet_aucune_graine_trouvee) :- vide_refuse([cfg(config(wordnet_graines, [introuvable]))]).
test(e1_aat_hierarchie_vide) :- vide_refuse([fichier(aat_h, "")]).
test(e1_aat_termes_vides) :- vide_refuse([fichier(aat_t, "")]).
test(e1_dbnary_sans_entree) :- vide_refuse([fichier(db_onto, "@prefix dbnary: <http://kaiko.getalp.org/dbnary#> .\n")]).
test(e1_dbnary_sans_traduction) :-
    base_contenu('dbnary_ontolex.ttl', T), remplacer_une_fois(T, "dbn-fra:__tr_eng_1_machin__nom__1 a dbnary:Translation", "dbn-fra:__tr_eng_1_machin__nom__1 a dbnary:Autre", T1),
    vide_refuse([fichier(db_onto, T1)]).
% sain : ensembles attendus non vides
test(e1_sain) :- sain([]).
% limite : une seule ligne utile dans WOLF suffit
test(e1_une_seule_ligne_utile_suffit) :-
    jugements_sans_wolf(J),
    lance([fichier(wolf, "# wolf\tfra\thttps://example.invalid/synthetique\tCeCILL-C\n90000002-n\tfra:lemma\tmachin\n"), jug(J)], R),
    coherent(R), verifie(R, R.code =:= 0, "code 0 attendu").

% INV-E2 : une forme d'origine vide ou faite d'espaces est une violation primaire, jamais une entrée
vide_ou_espaces(Forme) :-
    format(string(L), "90000004-n\tfra:lemma\t~w\n", [Forme]),
    lance([ajoute(wolf, L)], R), coherent(R),
    verifie(R, R.code =:= 1, "code 1 attendu"),
    violations(R, Vs), primaires(Vs, P), verifie(R, memberchk('INV-E2', P), "INV-E2 primaire attendue").
test(e2_lemme_vide) :- vide_ou_espaces("").
test(e2_lemme_d_espaces) :- vide_ou_espaces("   ").
test(e2_lemme_d_espace_insecable) :- vide_ou_espaces("\u00A0").
test(e2_lemme_d_espace_cadratin) :- vide_ou_espaces("\u2003").
test(e2_lemme_d_espace_ideographique) :- vide_ou_espaces("\u3000").
% négatifs : une espace à l'intérieur, une forme d'une lettre
test(e2_forme_avec_espace_interne_est_saine) :- sans_regle([ajoute(wolf, "90000004-n\tfra:lemma\tpomme de terre\n")], 'INV-E2').
test(e2_forme_d_une_lettre_est_saine) :- sans_regle([ajoute(wolf, "90000004-n\tfra:lemma\ta\n")], 'INV-E2').
test(e2_sain) :- sans_regle([], 'INV-E2').

:- end_tests(k_vides).

% ---------------------------------------------------------------------------------------------------------------------
% Les reproductions du rapport de robustesse (RAPPORT.md, points 1 à 9) non couvertes ailleurs
% ---------------------------------------------------------------------------------------------------------------------
:- begin_tests(k_robustesse).

% Point 4 : les séparateurs textuels ne sont plus ambigus (termes quotés)
test(p4d_virgule_dans_un_lemme_est_saine) :-       % le faux positif d'INV8 du pilote
    lance([ajoute(wolf, "90000004-n\tfra:lemma\tDupont, Jean\n")], R), coherent(R), verifie(R, R.code =:= 0, "code 0 attendu"),
    termes_k(R, Ts), formes(Ts, wolf, "Dupont, Jean", E), verifie(R, E = [_], "forme à virgule non conservée").
test(p4b_barre_point_virgule_deux_points_parentheses) :-
    lance([ajoute(wolf, "90000004-n\tfra:lemma\ta|b\n90000004-n\tfra:lemma\tc;d\n90000004-n\tfra:lemma\te:f\n90000004-n\tfra:lemma\tg(h)\n")], R),
    coherent(R), verifie(R, R.code =:= 0, "code 0 attendu"),
    termes_k(R, Ts), forall(member(F, ["a|b", "c;d", "e:f", "g(h)"]), ( formes(Ts, wolf, F, E), verifie(R, E = [_], fmt("forme ~w non conservée", [F])) )).
test(p4c_espace_insecable_dans_un_lemme_est_gardee) :-
    lance([ajoute(wolf, "90000004-n\tfra:lemma\tpomme\u00A0de terre\n")], R), coherent(R),
    termes_k(R, Ts), formes(Ts, wolf, "pomme\u00A0de terre", E), verifie(R, E = [_], "forme à espace insécable non conservée").
test(p4h_u2028_dans_un_lemme_ne_plante_pas) :-
    lance([ajoute(wolf, "90000004-n\tfra:lemma\ta\u2028b\n")], R), coherent(R).
test(p4g_u0085_dans_un_lemme_ne_plante_pas) :-
    lance([ajoute(wolf, "90000004-n\tfra:lemma\ta\u0085b\n")], R), coherent(R).
% 4n : un lemme vide ne plante pas et n'est pas une entrée vide (§ 6.3 : « Elle n'est jamais une entrée vide »)
test(p4n_lemme_vide_n_est_pas_une_entree) :-
    lance([ajoute(wolf, "90000004-n\tfra:lemma\t\n")], R), coherent(R),
    termes_k(R, Ts), formes(Ts, wolf, "", E), verifie(R, E == [], "une entrée de forme vide existe").

% Point 6 : une ligne d'arité fausse n'est jamais ignorée en silence
test(p6_wolf_ligne_a_une_colonne) :- refus([ajoute(wolf, "seul\n")], 'INV-R3').
test(p6_wolf_ligne_a_deux_colonnes) :- refus([ajoute(wolf, "90000004-n\tfra:lemma\n")], 'INV-R3').
test(p6_wolf_ligne_a_cinq_colonnes) :- refus([ajoute(wolf, "90000004-n\tfra:lemma\ta\tb\tc\n")], 'INV-R3').
test(p6_wolf_ligne_vide_au_milieu) :- refus([ajoute(wolf, "\n90000004-n\tfra:lemma\ta\n")], 'INV-R3').
test(p6_wordnet_ligne_a_l_arite_fausse) :-
    base_contenu('wordnet30.data', T), remplacer_une_fois(T, "90000003 03 n 01 glorp 0 001 @ 90000002 n 0000", "90000003 03 n 02 glorp 0 001 @ 90000002 n 0000", T1),
    refus([fichier(wn, T1)], 'INV-R3').
% 7f : une ligne mal formée (relation autre que fra:lemma) arrête l'opération (§ 1) : code 2, INV-R3, jamais ignorée en silence
test(p7f_relation_inattendue_est_une_erreur_de_lecture) :- refus([ajoute(wolf, "90000004-n\tfra:autre\ttruc\n")], 'INV-R3').
% 7a, 7h : une ressource sans entrée n'est jamais un code nul (voir k_vides)

% Point 8 : aucune déduplication silencieuse
test(p8a_deux_lignes_identiques) :-
    lance([ajoute(wolf, "90000002-n\tfra:lemma\tmachin\n")], R), coherent(R),
    violations(R, Vs), verifie(R, memberchk(violation('INV-ID3', signalement, _, _), Vs), "doublon non rapporté").
test(p8b_meme_couple_aux_lignes_2_et_6) :-
    lance([ajoute(wolf, "90000003-n\tfra:lemma\tbidule\n90000002-n\tfra:lemma\tbidule\n")], R), coherent(R),
    violations(R, Vs), verifie(R, memberchk(violation('INV-ID3', signalement, _, _), Vs), "doublon non rapporté").
test(p8_le_doublon_garde_les_deux_lignes_dans_la_provenance_ou_le_rapport) :-
    % la fusion silencieuse supprimerait la trace de la seconde ligne : elle reste au moins comptée dans la violation
    lance([ajoute(wolf, "90000004-n\tfra:lemma\tchose\n")], R), violations(R, Vs), decompte(Vs, T),
    verifie(R, T >= 1, "doublon non compté").

% Point 3 : les empreintes sont calculées sur les octets lus (voir k_r2)
% Point 5 : la provenance passe dans les faits compilés (voir k_compilation)
% Point 1 : INV7 ne comparait pas les versions : INV-A1 les compare (voir k_alignements)

% Point 7t : le résultat ne dépend pas de la locale (voir k_sain)

:- end_tests(k_robustesse).

% ---------------------------------------------------------------------------------------------------------------------
% INV-C1, INV-C2, INV-C3 ; § 2.4 ; § 7 ; les nœuds anonymes
% ---------------------------------------------------------------------------------------------------------------------
fichier_resolu(Ts, IdF, Sha) :- member(fichier(IdF, _, _, Sha, _), Ts), !.

:- begin_tests(k_compilation).

% C1 : la provenance d'une entrée se résout jusqu'au fichier lu (avec son empreinte), à la ligne ou au nœud, et à l'id_origine
test(c1_provenance_d_une_entree_wolf_jusqu_au_fichier_et_a_la_ligne) :-
    base_run(R), termes_k(R, Ts), chemin_de(wolf, R.w, P), sha256_fichier(P, Hex),
    verifie(R, ( member(entree(wolf, _, Id, chose, prov(F, ligne(N), IdO), _), Ts) ), "entrée « chose » de WOLF absente"),
    member(entree(wolf, _, Id, chose, prov(F, ligne(N), IdO), _), Ts),
    verifie(R, N == 5, fmt("« chose » est à la ligne 5 du fichier (en-tête en ligne 1), obtenu ~q", [N])),
    verifie(R, sub_atom(IdO, 0, _, _, '90000004-n'), fmt("id_origine attendu 90000004-n/…, obtenu ~q", [IdO])),
    verifie(R, ( fichier_resolu(Ts, F, Sha), Sha == Hex ), "la provenance ne se résout pas jusqu'à l'empreinte du fichier lu"), !.
test(c1_provenance_d_un_noeud_aat_et_d_un_bloc_dbnary) :-
    base_run(R), termes_k(R, Ts),
    verifie(R, ( member(entree(aat, _, _, _, prov(F1, noeud(_), I1), _), Ts), I1 \== '', fichier_resolu(Ts, F1, _) ), "provenance AAT"),
    verifie(R, ( member(entree(dbnary_fr, _, _, _, prov(F2, bloc(_), I2), _), Ts), I2 \== '', fichier_resolu(Ts, F2, _) ), "provenance DBnary").
test(c1_toute_entree_se_resout_a_un_fichier_lu_du_manifeste) :-
    base_run(R), termes_k(R, Ts), termes_manifeste(R, Ms),
    forall(member(entree(_, _, _, _, prov(F, _, I), _), Ts),
           (   verifie(R, I \== '', "id_origine vide dans une provenance"),
               verifie(R, ( member(fichier(F, _, _, S, _), Ms), S \== '' ), fmt("fichier ~w de provenance absent du manifeste", [F])) )).
% C1 : un vote compilé cite ses entrées (voir aussi k_votes_construits)
test(c1_un_vote_cite_au_moins_une_entree) :-
    base_run(R), termes_k(R, Ts), verifie(R, ( member(vote(_, _, _, _, _, _), Ts) ), "aucun vote"),
    forall(member(vote(_, _, _, Es, _, _), Ts), verifie(R, Es \== [], "vote sans entrée")).
% C1 : chaque fait compilé porte une provenance résolue
test(c1_les_faits_compiles_portent_une_provenance_resolue) :-
    base_run(R), termes_k(R, Ts),
    forall(( member(T, Ts), compound(T), functor(T, N, _), memberchk(N, [lexicalisation_k, inclusion_k, hierarchie_documentaire_k, alias_k, distincts_k, distinction_individus_k]) ),
           (   T =.. Args, last(Args, prov(F, _, I)),
               verifie(R, ( I \== '', fichier_resolu(Ts, F, _) ), fmt("fait compilé sans provenance résolue : ~q", [T])) )).

% C3 (§ 3.4) : un fait n'est compilé comme appui que si son statut effectif le permet : lexicalisation_k seulement pour les attestées
test(c3_seules_les_relations_attestees_sont_des_appuis) :-
    base_run(R), termes_k(R, Ts),
    verifie(R, ( member(Tl, Ts), compound(Tl), functor(Tl, lexicalisation_k, _) ), "aucun appui de lexicalisation compilé"),
    forall(( member(Tl, Ts), appui_de(Tl, Rel) ),
           verifie(R, ( member(qualification(Rel, attestee, normal, _, _), Ts) ), fmt("appui compilé pour une relation non attestée : ~q", [Rel]))).
% une proposée, une contestée, une rejetée ne sont pas des appuis ; la contestée est identifiable (connaissance_contestee), la proposée est une hypothèse
test(c3_proposee_contestee_et_rejetee_ne_sont_pas_des_appuis) :-
    base_run(R), termes_k(R, Ts),
    forall(( member(qualification(Rel, S, E, _, _), Ts), ( S \== attestee ; E \== normal ) ),
           verifie(R, \+ ( member(Tl, Ts), appui_de(Tl, Rel) ), fmt("appui compilé pour ~q (statut ~q, état ~q)", [Rel, S, E]))),
    relation_de(Ts, wolf, '90000003-n/trucmuche', 'wn30:90000003-n', RelC),
    verifie(R, ( member(sans_appui_k(RelC, _, _, _, _, Nat), Ts), Nat == connaissance_contestee ), "la contestée doit être connaissance_contestee"),
    relation_de(Ts, wolf, '90000002-n/bidule', 'wn30:90000002-n', RelR),
    verifie(R, \+ ( member(Tl, Ts), appui_de(Tl, RelR) ), "la rejetée est compilée comme appui"),
    relation_de(Ts, dbnary_fr, _, 'wn30:90000002-n', RelP),
    verifie(R, ( member(sans_appui_k(RelP, _, _, _, _, NatP), Ts), NatP == connaissance_non_attestee ), "la proposée doit être connaissance_non_attestee").

% § 2.4 : une hiérarchie documentaire (AAT, broader) n'entre jamais dans l'inclusion sans règle de passage ; l'AAT garde son espace
test(aat_broader_reste_hierarchie_documentaire) :-
    base_run(R), termes_k(R, Ts),
    verifie(R, ( member(relation(_, hierarchie_documentaire, [C, P|_], _, _, _), Ts), C == 'aat:90000101', P == 'aat:90000100' ), "relation hierarchie_documentaire de l'AAT absente"),
    verifie(R, \+ ( member(T, Ts), compound(T), functor(T, inclusion_k, _), contient_texte(T, 'aat:90000101') ), "broader de l'AAT compilé en inclusion"),
    verifie(R, \+ ( member(relation(_, inclusion, Args, _, _, _), Ts), memberchk('aat:90000101', Args) ), "broader de l'AAT lu comme inclusion").
test(aat_garde_son_espace_d_identifiants_et_n_est_pas_projete_sur_wordnet) :-
    base_run(R), termes_k(R, Ts),
    verifie(R, member(concept('aat:90000101', aat, _, _, _), Ts), "concept aat:90000101 absent"),
    verifie(R, \+ ( member(alignement(_, aat, _, _, _, _, _, _, _, _), Ts) ), "alignement de l'AAT vers WordNet"),
    verifie(R, \+ ( member(T, Ts), compound(T), contient_texte(T, 'aat:90000101'), contient_texte(T, 'wn30:90000001-n') ), "AAT projeté sur WordNet").
% § 2.4 : l'hyperonymie de WordNet n'est pas une inclusion ; elle ne le devient que par la règle de passage, qualifiée, et le fait compilé la cite
test(hyperonymie_devient_inclusion_par_la_regle_de_passage_qualifiee_et_cite_la_regle) :-
    base_run(R), termes_k(R, Ts),
    verifie(R, member(relation(_, hyperonymie, ['wn30:90000003-n', 'wn30:90000002-n'], _, _, _), Ts), "hyperonymie lue absente"),
    verifie(R, ( member(inclusion_k('wn30:90000003-n', 'wn30:90000002-n', Regle, _, _), Ts), sub_atom(Regle, 0, _, _, 'regle:') ), "inclusion compilée citant la règle de passage").
% § 3.3, règle 1 : « attestée si elle est une lecture d'une ressource éditoriale » : quelles ressources sont éditoriales vient de la
% configuration ; une ressource qui ne l'est pas n'est jamais attestée par défaut (mutant : statut par défaut de toute lecture)
test(une_famille_non_editoriale_n_est_pas_attestee_par_defaut) :-
    lance([cfg(config(familles_editoriales, [wordnet]))], R), coherent(R), termes_k(R, Ts),
    verifie(R, ( member(relation(Rel, hierarchie_documentaire, ['aat:90000101'|_], _, _, _), Ts), qualif_de(Ts, Rel, S, E), S == proposee, E == normal ),
            "la hiérarchie AAT d'une famille non éditoriale doit être proposée"),
    verifie(R, \+ ( member(hierarchie_documentaire_k(_, _, _, _), Ts) ), "hiérarchie documentaire compilée comme appui sans attestation"),
    verifie(R, ( member(relation(_, hyperonymie, _, _, _, _), Ts) ), "l'hyperonymie lue doit rester").
test(une_famille_editoriale_est_attestee_par_defaut) :-
    base_run(R), termes_k(R, Ts),
    verifie(R, ( member(relation(Rel, hierarchie_documentaire, ['aat:90000101'|_], _, _, _), Ts), qualif_de(Ts, Rel, S, E), S == attestee, E == normal ), "AAT éditoriale : attestée").
% § 3.4, § 6.4 (INV-E1) : une règle de passage non attestée n'est appliquée à rien ; ce n'est pas une faute : code 0, aucune inclusion
% par règle de passage (les postulats complets du K nommé restent compilés)
test(sans_attestation_de_la_regle_de_passage_aucune_inclusion_et_aucune_faute) :-
    base_contenu('jugements.pl', J0), retirer_ligne("jugement(j_regle,", J0, J),
    lance([jug(J)], R), coherent(R), verifie(R, R.code =:= 0, "code 0 attendu : K sans règle de passage attestée n'est pas en faute"),
    termes_k(R, Ts),
    verifie(R, \+ ( member(inclusion_k(_, _, Regle, _, _), Ts), sub_atom(Regle, 0, _, _, 'regle:') ), "inclusion compilée alors que la règle de passage n'est pas attestée").
% une inclusion citant la règle de passage porte sur l'hyperonymie nominale de WordNet seulement (ni AAT, ni lexicalisation) ;
% une inclusion d'un postulat de référence cite le postulat
test(les_instances_et_les_lexicalisations_ne_passent_pas_en_inclusion) :-
    base_run(R), termes_k(R, Ts),
    forall(( member(inclusion_k(A, B, Regle, _, _), Ts), sub_atom(Regle, 0, _, _, 'regle:') ),
           (   verifie(R, ( sub_atom(A, 0, _, _, 'wn30:'), sub_atom(B, 0, _, _, 'wn30:') ), fmt("inclusion par règle de passage hors de WordNet : ~q", [A-B])),
               verifie(R, member(relation(_, hyperonymie, [A, B], _, _, _), Ts), fmt("inclusion sans hyperonymie lue : ~q", [A-B])) )).
% § 4 : une égalité de clés n'est pas une preuve d'identité : « Pâris » et « Paris » sont deux individus, distincts, sans alias
test(deux_individus_de_meme_nom_apparent_restent_distincts_sans_alias) :-
    base_run(R), termes_k(R, Ts),
    verifie(R, ( member(individu('k:paris_berger', _, _), Ts), member(individu('k:paris_ville', _, _), Ts) ), "deux individus attendus"),
    verifie(R, ( member(distinction_individus_k(A, B, _, _, _), Ts), msort([A, B], [_, _]), contient_texte(f(A, B), 'k:paris_berger'), contient_texte(f(A, B), 'k:paris_ville') ),
            "distinction documentaire attendue entre les deux individus"),
    verifie(R, \+ ( member(alias_k(_, _, _, _, _), Ts) ), "alias créé par une égalité de clés").

% nœuds anonymes (§ 6.3, § 8.5) : un motif déclaré est compté et rapporté comme hors de l'extraction, avec sa raison ; jamais retenu avec un identifiant de nœud
test(noeuds_anonymes_declares_comptes_et_rapportes_hors_extraction) :-
    Ttl = "\n@prefix vartrans: <http://www.w3.org/ns/lemon/vartrans#> .\ndbn-fra:machin__nom__1 vartrans:lexicalRel [ a vartrans:LexicalRelation ; vartrans:target dbn-fra:bidule__nom__1 ] .\n",
    lance([ajoute(db_onto, Ttl)], R), coherent(R), verifie(R, R.code =:= 0, "code 0 attendu"),
    termes_manifeste(R, Ms), termes_k(R, Ts),
    verifie(R, ( member(hors_extraction(_, Motif, Raison, N), Ms), contient_texte(Motif, 'http://www.w3.org/ns/lemon/vartrans#lexicalRel'), N == 1, Raison \== '' ),
            "motif anonyme non compté (N=1) avec sa raison"),
    verifie(R, \+ ( member(T, Ts), contient_texte(T, '_:') ), "un identifiant de nœud anonyme est retenu dans k.pl").
% § 6.3 : « Un motif non déclaré est une erreur » (de lecture : code 2, INV-R3)
test(motif_anonyme_non_declare_est_une_erreur) :-
    Ttl = "\ndbn-fra:machin__nom__1 <http://example.invalid/vocab#motifInconnu> [ a <http://example.invalid/vocab#Truc> ] .\n",
    lance([ajoute(db_onto, Ttl)], R), refus_de(R, 2, 'INV-R3').
% § 8.5 : une date anormale (dcterms:modified postérieure au téléchargement) est rapportée et gardée telle quelle
test(date_anormale_rapportee_et_gardee) :-
    base_contenu('dbnary_lime.ttl', T), remplacer_une_fois(T, "dcterms:modified \"2026-11-11\"", "dcterms:modified \"2026-12-24\"", T1),
    lance([fichier(db_lime, T1)], R), coherent(R), verifie(R, R.code =:= 0, "code 0 attendu : une date anormale n'est pas une violation"),
    termes_manifeste(R, Ms), verifie(R, ( member(anomalie(_, _, D), Ms), sub_atom(D, _, _, _, '2026-12-24') ), "date anormale non rapportée telle quelle").
% § 8.5 : la version du dump est lue du fichier lime ; une version déclarée qui n'y figure pas est une erreur nommée
test(version_du_dump_incoherente_est_une_erreur) :-
    lance([cfg(config(dbnary_version, 'extraction essai du dump 19990101'))], R), verifie(R, memberchk(R.code, [1, 2]), "code 1 ou 2").
% INV-L1 (§ 6.4) : « La commande prend --diffusion interne (par défaut) ou --diffusion publique. En diffusion publique, une ressource dont la
% licence déclarée ne permet pas de diffuser ce qui en dérive est une violation primaire, et rien n'est écrit sous le nom final. »
rien_sous_le_nom_final(R) :-
    forall(member(N, ['k.pl', 'manifeste.pl', 'violations.pl', 'rapport.txt']), verifie(R, \+ sortie_existe(R, N), fmt("~w écrit sous son nom final malgré INV-L1", [N]))).
l1_publique_viole(Mods) :-
    lance(Mods, [diffusion(publique)], R), verifie(R, R.code =:= 1, "code 1 attendu : INV-L1 primaire"),
    verifie(R, nomme(R, 'INV-L1'), "INV-L1 doit être nommée"), rien_sous_le_nom_final(R).
test(l1_diffusion_publique_avec_licences_connues_est_saine) :-
    lance([], [diffusion(publique)], R), coherent(R), verifie(R, R.code =:= 0, "code 0 attendu").
test(l1_diffusion_publique_d_une_licence_non_verifiee) :- l1_publique_viole([cfg(licence(wolf, 'CeCILL-C', oui, oui, a_verifier))]).
test(l1_diffusion_publique_d_une_redistribution_interdite) :- l1_publique_viole([cfg(licence(wolf, 'CeCILL-C', oui, oui, interdite))]).
test(l1_diffusion_publique_d_une_ressource_sans_licence_declaree) :- l1_publique_viole([sans_cfg(licence(wolf, _, _, _, _))]).
test(l1_en_usage_interne_la_licence_non_verifiee_n_est_pas_l1) :-
    lance([cfg(licence(wolf, 'CeCILL-C', oui, oui, a_verifier))], [diffusion(interne)], R), coherent(R),
    violations(R, Vs), regles(Vs, Rs), verifie(R, \+ memberchk('INV-L1', Rs), "INV-L1 à tort en usage interne").
test(l1_la_diffusion_par_defaut_est_interne) :-
    lance([cfg(licence(wolf, 'CeCILL-C', oui, oui, a_verifier))], R), coherent(R),
    violations(R, Vs), regles(Vs, Rs), verifie(R, \+ memberchk('INV-L1', Rs), "INV-L1 à tort en usage par défaut").
test(une_diffusion_inconnue_est_refusee) :-
    lance([], [diffusion(secrete)], R), verifie(R, memberchk(R.code, [2, 3]), "une valeur inconnue de --diffusion doit être refusée (code 2 ou 3)"),
    verifie(R, \+ sortie_existe(R, 'k.pl'), "k.pl écrit malgré une option inconnue").

:- end_tests(k_compilation).

% ---------------------------------------------------------------------------------------------------------------------
% Les mutants d'un K construit (§ 6.1, points 1, 2, 3, 9) soumis à valider/3 (INV-V1, V2, A1, A2, ID, C1, C3, Q2, J1, L1, C2)
% ---------------------------------------------------------------------------------------------------------------------
valider_module(M) :-
    (   getenv('OEDIPAMAAS_K_VALIDER', F) -> true
    ;   ici(D), atomic_list_concat([D, '/../../oedipamaas/k/valider'], F) ),
    absolute_file_name(F, Abs, [file_type(prolog), access(read)]),
    use_module(Abs), M = valider.
valider_k(Ts, Opts, Vs) :- valider_module(M), call(M:valider, Ts, Opts, Vs).
:- meta_predicate mutant(2, -).
mutant(Mut, Vs) :- base_run(R), termes_k(R, Ts0), call(Mut, Ts0, Ts), valider_k(Ts, [], Vs).
ret(Pat, Ts0, Ts) :- exclude({Pat}/[T]>>( \+ \+ T = Pat ), Ts0, Ts), Ts \== Ts0.
primaire_de(Vs, Regle) :- member(violation(Regle, primaire, _, _), Vs), !.

:- begin_tests(k_mutants).

test(le_k_construit_est_valide_tel_quel) :- base_run(R), termes_k(R, Ts), valider_k(Ts, [], Vs), verifie(R, Vs == [], fmt("violations : ~q", [Vs])).

% INV-V1 : un vote est un fait dérivé qui se recalcule : il doit exister, citer toutes ses entrées et toutes ses familles, et rien d'autre
mut_vote_supprime(Ts0, Ts) :- ret(vote(_, machin, 'wn30:90000002-n', _, _, _), Ts0, Ts).                              % 2b
mut_aucun_vote(Ts0, Ts) :- ret(vote(_, _, _, _, _, _), Ts0, Ts).                                                         % 2c
mut_vote_ampute(Ts0, Ts) :-                                                                                              % 2a
    selectchk(vote(Id, machin, 'wn30:90000002-n', [E1, _], [F1, _], S), Ts0, Ts1), Ts = [vote(Id, machin, 'wn30:90000002-n', [E1], [F1], S)|Ts1].
mut_vote_famille_en_trop(Ts0, Ts) :-
    selectchk(vote(Id, machin, 'wn30:90000002-n', Es, Fs, S), Ts0, Ts1), Ts = [vote(Id, machin, 'wn30:90000002-n', Es, [aat|Fs], S)|Ts1].
mut_vote_entree_en_trop(Ts0, Ts) :-
    selectchk(vote(Id, chose, 'wn30:90000004-n', Es, Fs, S), Ts0, Ts1),
    Ts = [vote(Id, chose, 'wn30:90000004-n', [e(wolf, 'essai 1.0 (fra)', '90000002-n/machin')|Es], Fs, S)|Ts1].
mut_vote_famille_changee(Ts0, Ts) :-
    selectchk(vote(Id, bidule, 'wn30:90000002-n', Es, [wolf], S), Ts0, Ts1), Ts = [vote(Id, bidule, 'wn30:90000002-n', Es, [dbnary], S)|Ts1].
mut_vote_sans_alignement(Ts0, Ts) :-
    Ts = [vote('vote:fantome', fantome, 'wn30:90000001-n', [e(wolf, 'essai 1.0 (fra)', '90000002-n/machin')], [wolf], proposee)|Ts0].
vote_viole(Mut) :- mutant(Mut, Vs), ( primaire_de(Vs, 'INV-V1') -> true ; format(user_error, "violations : ~q~n", [Vs]), fail ).
test(v1_vote_supprime) :- vote_viole(mut_vote_supprime).
test(v1_aucun_vote) :- vote_viole(mut_aucun_vote).
test(v1_vote_ampute_d_une_entree_et_d_une_famille) :- vote_viole(mut_vote_ampute).
test(v1_famille_en_trop) :- vote_viole(mut_vote_famille_en_trop).
test(v1_entree_en_trop) :- vote_viole(mut_vote_entree_en_trop).
test(v1_famille_changee) :- vote_viole(mut_vote_famille_changee).
% DOUTE : un vote sans couple recalculé (« rien d'autre ») est une violation V1
test(v1_vote_sans_alignement_ni_entree) :- vote_viole(mut_vote_sans_alignement).
% INV-V1 : aucune violation V2 ni autre pour un vote exact (négatif : le K construit est valide, voir plus haut)

% INV-V2 : un vote ne donne jamais un statut autre que proposée
mut_vote_attestee(Ts0, Ts) :- selectchk(vote(Id, K, C, Es, Fs, proposee), Ts0, Ts1), Ts = [vote(Id, K, C, Es, Fs, attestee)|Ts1].
mut_vote_rejetee(Ts0, Ts) :- selectchk(vote(Id, K, C, Es, Fs, proposee), Ts0, Ts1), Ts = [vote(Id, K, C, Es, Fs, rejetee)|Ts1].
test(v2_vote_attestee) :- mutant(mut_vote_attestee, Vs), verifie_regle(Vs, 'INV-V2').
test(v2_vote_rejetee) :- mutant(mut_vote_rejetee, Vs), verifie_regle(Vs, 'INV-V2').
verifie_regle(Vs, Regle) :- ( member(violation(Regle, N, _, _), Vs), ( N \== signalement ; memberchk(Regle, ['INV-ID3']) ) -> true ; format(user_error, "~w attendue, violations : ~q~n", [Regle, Vs]), fail ).

% INV-A1, INV-A2 : versions comparées par égalité exacte ; la cible existe dans la version citée du pivot
mut_alignement(Champ, Valeur, Ts0, Ts) :-
    selectchk(alignement(Id, R, VS, E, P, VP, C, M, St, Via), Ts0, Ts1), R == wolf,
    (   Champ == version_source -> A = alignement(Id, R, Valeur, E, P, VP, C, M, St, Via)
    ;   Champ == version_pivot -> A = alignement(Id, R, VS, E, P, Valeur, C, M, St, Via)
    ;   Champ == cible -> A = alignement(Id, R, VS, E, P, VP, Valeur, M, St, Via)
    ;   Champ == pivot -> A = alignement(Id, R, VS, E, Valeur, VP, C, M, St, Via)
    ;   Champ == methode -> A = alignement(Id, R, VS, E, P, VP, C, Valeur, St, Via) ),
    Ts = [A|Ts1].
test(a1_version_du_pivot_differe_d_un_caractere) :- mutant(mut_alignement(version_pivot, '3.00'), Vs), verifie_regle(Vs, 'INV-A1').
test(a1_version_du_pivot_3_1) :- mutant(mut_alignement(version_pivot, '3.1'), Vs), verifie_regle(Vs, 'INV-A1').
test(a1_version_du_pivot_espace_finale) :- mutant(mut_alignement(version_pivot, '3.0 '), Vs), verifie_regle(Vs, 'INV-A1').
test(a1_version_du_pivot_espace_insecable_finale) :- mutant(mut_alignement(version_pivot, '3.0\u00A0'), Vs), verifie_regle(Vs, 'INV-A1').
test(a1_version_de_la_source_differe_d_un_caractere) :- mutant(mut_alignement(version_source, 'essai 1.0 (fra)x'), Vs), verifie_regle(Vs, 'INV-A1').
test(a1_version_de_la_source_casse) :- mutant(mut_alignement(version_source, 'ESSAI 1.0 (FRA)'), Vs), verifie_regle(Vs, 'INV-A1').
% § 6.2 (précision du 29/11) : si la ressource pivot n'est pas déclarée, la violation primaire est INV-R1, sur la référence au pivot ;
% INV-A1 et INV-A2 en dérivent.
test(a1_pivot_inconnu) :-
    mutant(mut_alignement(pivot, pivot_inconnu), Vs),
    ( primaire_de(Vs, 'INV-R1') -> true ; format(user_error, "INV-R1 primaire attendue : ~q~n", [Vs]), fail ),
    ( member(violation('INV-A1', derivee('INV-R1', _), _, _), Vs) -> true ; format(user_error, "INV-A1 dérivée de INV-R1 attendue : ~q~n", [Vs]), fail ),
    ( member(violation('INV-A2', derivee('INV-R1', _), _, _), Vs) -> true ; format(user_error, "INV-A2 dérivée de INV-R1 attendue : ~q~n", [Vs]), fail ),
    \+ member(violation('INV-A1', primaire, _, _), Vs), \+ member(violation('INV-A2', primaire, _, _), Vs).
% § 6.2 : « si le pivot est déclaré mais que la cible n'existe pas dans sa version citée, INV-A2 est primaire »
test(a2_primaire_quand_le_pivot_est_declare_et_la_cible_absente) :-
    mutant(mut_alignement(cible, 'wn30:90000099-n'), Vs), ( member(violation('INV-A2', primaire, _, _), Vs) -> true ; format(user_error, "~q~n", [Vs]), fail ).
test(a2_cible_absente_du_pivot) :- mutant(mut_alignement(cible, 'wn30:90000099-n'), Vs), verifie_regle(Vs, 'INV-A2').
% limite : un alignement vers un concept réel d'un autre synset reste valide (A2 n'est pas une contrainte de cohérence de sens)
test(a2_cible_existante_n_est_pas_une_violation) :-
    mutant(mut_alignement(cible, 'wn30:90000001-n'), Vs), \+ member(violation('INV-A2', _, _, _), Vs).

% INV-ID1, ID2, ID3 sur les termes
mut_id_vide(Ts0, Ts) :- selectchk(entree(R, V, _, F, P, A), Ts0, Ts1), R == aat, Ts = [entree(R, V, '', F, P, A)|Ts1].
mut_conflit(Ts0, Ts) :- member(entree(R, V, I, _, P, A), Ts0), R == wolf, !,
    Ts = [entree(R, V, I, 'autre forme', P, A)|Ts0].
mut_doublon(Ts0, Ts) :- member(E, Ts0), E = entree(wolf, _, _, _, _, _), !, Ts = [E|Ts0].
test(id1_id_origine_vide) :- mutant(mut_id_vide, Vs), verifie_regle(Vs, 'INV-ID1').
test(id2_meme_identite_contenus_differents) :- mutant(mut_conflit, Vs), verifie_regle(Vs, 'INV-ID2').
test(id3_doublon_exact_est_un_signalement) :-
    mutant(mut_doublon, Vs), ( memberchk(violation('INV-ID3', signalement, _, _), Vs) -> true ; format(user_error, "~q~n", [Vs]), fail ),
    \+ member(violation('INV-ID3', primaire, _, _), Vs).

% INV-Q2 : aucune relation d'origine postulat_reference ne porte un statut de qualification
mut_jugement_sur_un_postulat(Ts0, Ts) :-
    member(relation(Rel, _, _, _, postulat_reference, _), Ts0), !,
    Ts = [jugement('jug:mutant', Rel, attestee, personne(relectrice_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'sur un postulat', [])|Ts0].
mut_qualification_d_un_postulat(Ts0, Ts) :-
    member(relation(Rel, _, _, _, postulat_reference, _), Ts0), !, Ts = [qualification(Rel, attestee, normal, [], [])|Ts0].
test(q2_jugement_sur_un_postulat) :- mutant(mut_jugement_sur_un_postulat, Vs), verifie_regle(Vs, 'INV-Q2').
test(q2_qualification_d_un_postulat) :- mutant(mut_qualification_d_un_postulat, Vs), verifie_regle(Vs, 'INV-Q2').

% INV-Q1 sur les termes (jugement sans source nommée)
mut_attestee_anonyme(Ts0, Ts) :-
    Ts = [jugement('jug:mutq1', 'rel:x', attestee, personne(anonyme), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'sans source', [])|Ts0].
test(q1_attestee_sans_source_nommee) :- mutant(mut_attestee_anonyme, Vs), verifie_regle(Vs, 'INV-Q1').

% INV-J1 : l'historique en ajout seul
test(j1_jugement_de_l_historique_absent) :-
    base_run(R), termes_k(R, Ts), findall(J, member(J, Ts), _),
    include([T]>>( T = jugement(_, _, _, _, _, _, _, _, _, _) ), Ts, Js), Js = [J0|_],
    ret_exact(J0, Ts, Ts2), valider_k(Ts2, [historique(Js)], Vs), verifie_regle(Vs, 'INV-J1').
ret_exact(X, Ts0, Ts) :- selectchk(X, Ts0, Ts).
test(j1_jugement_de_l_historique_modifie) :-
    base_run(R), termes_k(R, Ts), include([T]>>( T = jugement(_, _, _, _, _, _, _, _, _, _) ), Ts, Js), Js = [J0|_],
    J0 = jugement(Id, Rl, St, Sr, Me, Pe, Ve, Da, _, Ci), J1 = jugement(Id, Rl, St, Sr, Me, Pe, Ve, Da, 'modifie', Ci),
    ret_exact(J0, Ts, Ts1), valider_k([J1|Ts1], [historique(Js)], Vs), verifie_regle(Vs, 'INV-J1').
test(j1_historique_complet_plus_un_ajout_est_sain) :-
    base_run(R), termes_k(R, Ts), include([T]>>( T = jugement(_, _, _, _, _, _, _, _, _, _) ), Ts, Js),
    valider_k(Ts, [historique(Js)], Vs), verifie(R, \+ member(violation('INV-J1', _, _, _), Vs), "J1 à tort").

% INV-C1 : tout fait compilé porte l'identifiant de sa provenance, résolu jusqu'au fichier ; un vote compilé cite ses entrées
mut_fait_sans_id_origine(Ts0, Ts) :-
    member(T, Ts0), compound(T), functor(T, lexicalisation_k, N), arg(N, T, prov(F, L, _)), !, selectchk(T, Ts0, Ts1),
    T =.. [Fn|As0], set_arg(N, As0, prov(F, L, ''), As), T1 =.. [Fn|As], Ts = [T1|Ts1].
mut_fait_fichier_inconnu(Ts0, Ts) :-
    member(T, Ts0), compound(T), functor(T, lexicalisation_k, N), arg(N, T, prov(_, L, I)), !, selectchk(T, Ts0, Ts1),
    T =.. [Fn|As0], set_arg(N, As0, prov('f:inconnu:x', L, I), As), T1 =.. [Fn|As], Ts = [T1|Ts1].
mut_vote_sans_entree(Ts0, Ts) :- selectchk(vote(Id, K, C, _, Fs, S), Ts0, Ts1), Ts = [vote(Id, K, C, [], Fs, S)|Ts1].
test(c1_fait_compile_sans_id_origine) :- mutant(mut_fait_sans_id_origine, Vs), verifie_regle(Vs, 'INV-C1').
test(c1_fait_compile_dont_le_fichier_n_est_pas_resolu) :- mutant(mut_fait_fichier_inconnu, Vs), verifie_regle(Vs, 'INV-C1').
test(c1_vote_compile_sans_entree) :- mutant(mut_vote_sans_entree, Vs), verifie_regle(Vs, 'INV-C1').

% INV-C3 : aucun fait n'est compilé comme appui si son statut effectif ne le permet pas
mut_appui_d_une_proposee(Ts0, Ts) :-
    member(relation(Rel, lexicalisation, [e(dbnary_fr, _, _), C], _, _, P), Ts0), !,
    nouvel_appui(Ts0, Rel, C, P, Nv), Ts = [Nv|Ts0].
mut_appui_d_une_rejetee(Ts0, Ts) :-
    member(qualification(Rel, rejetee, normal, _, _), Ts0), member(relation(Rel, lexicalisation, [_, C], _, _, P), Ts0), !,
    nouvel_appui(Ts0, Rel, C, P, Nv), Ts = [Nv|Ts0].
mut_appui_d_une_contestee(Ts0, Ts) :-
    member(qualification(Rel, _, contestee, _, _), Ts0), member(relation(Rel, lexicalisation, [_, C], _, _, P), Ts0), !,
    nouvel_appui(Ts0, Rel, C, P, Nv), Ts = [Nv|Ts0].
test(c3_appui_compile_pour_une_proposee) :- mutant(mut_appui_d_une_proposee, Vs), verifie_regle(Vs, 'INV-C3').
test(c3_appui_compile_pour_une_rejetee) :- mutant(mut_appui_d_une_rejetee, Vs), verifie_regle(Vs, 'INV-C3').
test(c3_appui_compile_pour_une_contestee) :- mutant(mut_appui_d_une_contestee, Vs), verifie_regle(Vs, 'INV-C3').

% INV-L1 sur les termes
test(l1_licence_non_verifiee_en_diffusion_publique) :-
    base_run(R), termes_k(R, Ts0), selectchk(licence(wolf, T, A, P, _), Ts0, Ts1), valider_k([licence(wolf, T, A, P, a_verifier)|Ts1], [diffusion(publique)], Vs),
    verifie(R, memberchk(violation('INV-L1', primaire, _, _), Vs), "INV-L1 attendue").

% INV-E1 (§ 6.4) sur les termes : une ressource déclarée sans aucune entrée est une violation primaire
mut_ressource_sans_entree(Ts0, [ressource(x_vide, '1', licence, famille_vide, source, '2026-11-29')|Ts0]).
test(e1_ressource_declaree_sans_entree) :- mutant(mut_ressource_sans_entree, Vs), verifie_regle(Vs, 'INV-E1').
% INV-E2 sur les termes : une forme faite d'espaces
mut_forme_blanche(Ts0, Ts) :- member(entree(R, V, I, _, P, A), Ts0), R == wolf, !, selectchk(entree(R, V, I, _, P, A), Ts0, Ts1), Ts = [entree(R, V, I, '  ', P, A)|Ts1].
test(e2_forme_blanche_sur_les_termes) :- mutant(mut_forme_blanche, Vs), verifie_regle(Vs, 'INV-E2').
% INV-C3 : un mode inconnu, ou différent de celui du K nommé, est une violation primaire
mut_mode_k_inconnu(Ts0, [mode_k(mode_inconnu)|Ts1]) :- selectchk(mode_k(_), Ts0, Ts1).
test(c3_mode_inconnu_sur_les_termes) :- mutant(mut_mode_k_inconnu, Vs), verifie_regle(Vs, 'INV-C3').

% INV-C2 : un fait inattendu ou d'arité fausse est refusé (une erreur, code 2 pour la commande), jamais une violation
refus_schema(Terme) :-
    base_run(R), termes_k(R, Ts), catch(valider_k([Terme|Ts], [], _), error(k_lecture(Regle, _, _), _), true),
    ( nonvar(Regle) -> true ; verifie(R, fail, fmt("terme ~q accepté", [Terme])) ),
    verifie(R, Regle == 'INV-C2', fmt("règle nommée attendue INV-C2, obtenue ~q", [Regle])).
test(c2_fait_inattendu_refuse) :- refus_schema(fait_inattendu(a)).
test(c2_entree_d_arite_fausse_refusee) :- refus_schema(entree(seul)).
test(c2_vote_d_arite_fausse_refuse) :- refus_schema(vote(a, b)).
test(c2_argument_de_type_faux_refuse) :- refus_schema(vote(v, k, c, pas_une_liste, [wolf], proposee)).
test(c2_variable_refusee) :- refus_schema(_).

:- end_tests(k_mutants).

% ---------------------------------------------------------------------------------------------------------------------
% Les écritures altérées : un K construit, copié et modifié, avec ses empreintes recalculées (§ 6.3 : « l'empreinte n'est pas une
% authentification : elle protège contre une altération incohérente, pas contre une altération recalculée »)
% ---------------------------------------------------------------------------------------------------------------------
:- meta_predicate alterer(+, 2, -), alterer_manifeste(+, 2, 2, -).

ecrire_termes_k(Fichier, Ts) :-
    setup_call_cleanup(open(Fichier, write, S, [encoding(utf8)]), forall(member(T, Ts), k_format:ecrire_terme(S, T)), close(S)).

% alterer(+R, :MuteurK, -Dossier) : k.pl modifié, manifeste recalculé (sha de k.pl, empreinte_k) ; violations.pl et rapport.txt recopiés
alterer(R, MuteurK, Dossier) :- alterer_manifeste(R, MuteurK, identite_termes, Dossier).
identite_termes(T, T).
alterer_manifeste(R, MuteurK, MuteurM, Dossier) :-
    nouveau_dossier(W), chemin(W, k, Dossier), make_directory_path(Dossier),
    termes_k(R, Ts0), call(MuteurK, Ts0, Ts), chemin(Dossier, 'k.pl', FK), ecrire_termes_k(FK, Ts),
    sha256_fichier(FK, Sha), size_file(FK, Oct),
    termes_manifeste(R, M0), append(Avant0, [empreinte_k(_)], M0),
    maplist({Sha, Oct}/[T0, T1]>>( T0 = sortie('k.pl', _, _) -> T1 = sortie('k.pl', Sha, Oct) ; T1 = T0 ), Avant0, Avant1),
    call(MuteurM, Avant1, Avant), k_format:empreinte_terme(Avant, H), append(Avant, [empreinte_k(H)], M),
    chemin(Dossier, 'manifeste.pl', FM), ecrire_termes_k(FM, M),
    forall(member(N, ['violations.pl', 'rapport.txt']), ( sortie_chemin(R, N, Src), ( exists_file(Src) -> chemin(Dossier, N, Dst), copy_file(Src, Dst) ; true ) )).

retirer_ligne(Prefixe, Texte, Texte1) :-
    split_string(Texte, "\n", "", Ls), exclude({Prefixe}/[L]>>sub_string(L, 0, _, _, Prefixe), Ls, Ls1), Ls \== Ls1, atomic_list_concat(Ls1, '\n', A), atom_string(A, Texte1).

% K copié avec un violations.pl remplacé, dont l'empreinte (sortie('violations.pl', …)) et celle du manifeste sont recalculées :
% seul le compte des violations du manifeste peut encore révéler la différence
alterer_violations(R, Termes, Dossier) :-
    alterer(R, identite_termes, Dossier), chemin(Dossier, 'violations.pl', FV), ecrire_termes_k(FV, Termes),
    sha256_fichier(FV, Sha), size_file(FV, Oct), chemin(Dossier, 'manifeste.pl', FM), lire_termes(FM, M0), append(Avant0, [empreinte_k(_)], M0),
    maplist({Sha, Oct}/[T0, T1]>>( T0 = sortie('violations.pl', _, _) -> T1 = sortie('violations.pl', Sha, Oct) ; T1 = T0 ), Avant0, Avant),
    k_format:empreinte_terme(Avant, H), append(Avant, [empreinte_k(H)], M), ecrire_termes_k(FM, M).

% ancre la tête que la construction R vient de rapporter
ancrer(R) :- tete_rapportee(R, N, E), chemin(R.w, 'config.pl', C), config_avec_ancre(C, N, E).
config_avec_ancre(Config, N, E) :-          % remplace l'ancre déclarée (une seule par configuration)
    read_file_to_string(Config, T, [encoding(utf8)]), split_string(T, "\n", "", Ls0),
    exclude([L]>>sub_string(L, 0, _, _, "historique_ancre("), Ls0, Ls), atomic_list_concat(Ls, '\n', A0), atom_string(A0, T1),
    format(string(T2), "~w~q.~n", [T1, historique_ancre(N, E)]),
    setup_call_cleanup(open(Config, write, S, [encoding(utf8)]), write(S, T2), close(S)).

fichier_historique(R, F) :- chemin_de(hist, R.w, F).
refus_nomme(Dossier, Regle) :- catch(( connaissances_k:charger(Dossier), fail ), error(k_lecture(Regle, _, _), _), true).

refuse_au_chargement(Dossier) :- \+ catch(connaissances_k:charger(Dossier), _, fail).
charge_au_chargement(Dossier) :- catch(connaissances_k:charger(Dossier), E, ( print_message(error, E), fail )).

% ---------------------------------------------------------------------------------------------------------------------
% Le chargement par le noyau (§ 6.3) : connaissances_k:charger/1
% ---------------------------------------------------------------------------------------------------------------------
mut_appui_sur(Qualif, Ts0, Ts) :-         % un lexicalisation_k de plus, sur une relation de statut effectif Qualif
    member(qualification(Rel, St, Et, _, _), Ts0), qualif_visee(Qualif, St, Et),
    member(relation(Rel, lexicalisation, [_, C], _, _, P), Ts0), !,
    nouvel_appui(Ts0, Rel, C, P, Nv), Ts = [Nv|Ts0].
qualif_visee(rejetee, rejetee, normal).
qualif_visee(proposee, proposee, normal).
qualif_visee(contestee, proposee, contestee).
mut_mode_inconnu(Ms0, Ms) :- selectchk(mode(_), Ms0, Ms1), Ms = [mode(mode_inconnu_du_test)|Ms1].

:- begin_tests(k_chargement).

% § 6.3 : « Les signalements n'empêchent pas le chargement. »
test(un_k_qui_n_a_que_des_signalements_est_charge) :-
    lance([ajoute(wolf, "90000004-n\tfra:lemma\tchose\n")], R), coherent(R), verifie(R, R.code =:= 0, "code 0"),
    verifie(R, charge_au_chargement(R.sortie), "le chargeur refuse un K qui n'a que des signalements").
test(le_k_sain_est_charge) :- base_run(R), verifie(R, charge_au_chargement(R.sortie), "le chargeur refuse le K sain").
% § 6.3 : « Un K qui a une violation primaire n'est pas chargeable. Le constructeur l'écrit, pour le diagnostic. »
test(un_k_a_violation_primaire_est_ecrit_mais_refuse_au_chargement) :-
    lance([sans_cfg(ressource(wolf, _, _, _, _, _))], R), verifie(R, R.code =:= 1, "code 1 attendu"),
    verifie(R, ( sortie_existe(R, 'k.pl'), sortie_existe(R, 'manifeste.pl') ), "le K à violation primaire doit être écrit, pour le diagnostic"),
    verifie(R, refuse_au_chargement(R.sortie), "le chargeur doit refuser un K à violation primaire").
test(un_k_a_violation_derivee_seule_ne_se_charge_pas_non_plus_si_sa_primaire_est_la) :-
    lance([emp(wolf, h(x))], R), verifie(R, R.code =:= 1, "code 1 attendu"),
    verifie(R, refuse_au_chargement(R.sortie), "INV-R2 primaire : K non chargeable").
% d'après violations.pl : une violation primaire ajoutée au fichier d'un K sain le rend non chargeable
test(violations_pl_avec_une_primaire_ajoutee_est_refuse) :-
    lance([], R), alterer(R, identite_termes, D), chemin(D, 'violations.pl', FV),
    setup_call_cleanup(open(FV, write, S, [encoding(utf8)]),
                       k_format:ecrire_terme(S, violation('INV-E1', primaire, ressource(wolf), ajoutee_par_le_test)), close(S)),
    verifie(R, refuse_au_chargement(D), "violations.pl porte une primaire : K non chargeable").
% « d'après ce compte, qui doivent s'accorder » : le manifeste d'un K à primaire dit qu'il y en a ; un violations.pl vidé les contredit
test(violations_pl_vide_alors_que_le_manifeste_compte_des_violations_est_refuse) :-
    lance([sans_cfg(ressource(wolf, _, _, _, _, _))], R), alterer(R, identite_termes, D), chemin(D, 'violations.pl', FV),
    setup_call_cleanup(open(FV, write, S, [encoding(utf8)]), true, close(S)),
    verifie(R, refuse_au_chargement(D), "violations.pl vidé et manifeste qui compte des violations : désaccord, K non chargeable").
% § 6.3 : « Le chargeur revérifie INV-C3. » : un appui sur une relation dont la qualification ne le permet pas (altération recalculée)
test(un_appui_recalcule_sur_une_relation_rejetee_est_refuse) :-
    base_run(R), alterer(R, mut_appui_sur(rejetee), D), verifie(R, refuse_au_chargement(D), "appui sur une relation rejetée chargé").
test(un_appui_recalcule_sur_une_relation_proposee_est_refuse) :-
    base_run(R), alterer(R, mut_appui_sur(proposee), D), verifie(R, refuse_au_chargement(D), "appui sur une relation proposée chargé").
test(un_appui_recalcule_sur_une_relation_contestee_est_refuse) :-
    base_run(R), alterer(R, mut_appui_sur(contestee), D), verifie(R, refuse_au_chargement(D), "appui sur une relation contestée chargé").
% témoin : l'altération recalculée sans changement de sens est chargée (le refus ci-dessus vient bien de INV-C3)
test(une_alteration_neutre_recalculee_est_chargee) :-
    base_run(R), alterer(R, identite_termes, D), verifie(R, charge_au_chargement(D), "K recopié et recalculé refusé à tort").
% INV-C3 : un postulat compilé qui n'est pas celui d'un postulat complet du K nommé
mut_postulat_inconnu(Ts0, Ts) :-
    member(inclusion_k(A, B, Regle, Rel, P), Ts0), sub_atom(Regle, 0, _, _, 'postulat:'), !,
    Ts = [inclusion_k(A, B, 'postulat:postulat_fantome', Rel, P)|Ts0].
test(un_postulat_compile_inconnu_du_k_nomme_est_refuse) :-
    base_run(R), alterer(R, mut_postulat_inconnu, D), verifie(R, refuse_au_chargement(D), "postulat inconnu chargé").
% altération non recalculée : le sha de k.pl ne correspond plus
test(un_k_altere_sans_recalcul_est_refuse) :-
    base_run(R), alterer(R, identite_termes, D), chemin(D, 'k.pl', FK),
    setup_call_cleanup(open(FK, append, S, [encoding(utf8)]), k_format:ecrire_terme(S, mode_k(attestees_seules)), close(S)),
    verifie(R, refuse_au_chargement(D), "k.pl altéré sans recalcul chargé").
% § 7.1, règle 6 : « un mode inconnu est refusé »
test(un_mode_inconnu_est_refuse_au_chargement) :-
    base_run(R), alterer_manifeste(R, identite_termes, mut_mode_inconnu, D), verifie(R, refuse_au_chargement(D), "mode inconnu chargé").
% § 6.3 : « end_of_file. » dans un fichier de K est une erreur de lecture, jamais une fin silencieuse du fichier
test(end_of_file_dans_k_pl_est_refuse_au_chargement) :-
    base_run(R), alterer(R, identite_termes, D), chemin(D, 'k.pl', FK),
    setup_call_cleanup(open(FK, append, S, [encoding(utf8)]), format(S, "end_of_file.~n", []), close(S)),
    verifie(R, refuse_au_chargement(D), "end_of_file. accepté").

% § 6.3 : « le compte du manifeste et violations.pl s'accordent » : violations.pl remplacé, empreintes recalculées : le compte révèle l'écart
test(un_violations_pl_vide_aux_empreintes_recalculees_contredit_le_compte_du_manifeste) :-
    lance([sans_cfg(ressource(wolf, _, _, _, _, _))], R), verifie(R, R.code =:= 1, "code 1 attendu"),
    alterer_violations(R, [], D), verifie(R, refuse_au_chargement(D), "violations.pl vidé (empreintes recalculées) : chargé").
test(un_violations_pl_a_primaire_ajoutee_aux_empreintes_recalculees_est_refuse) :-
    lance([], R), coherent(R),
    alterer_violations(R, [violation('INV-E1', primaire, ressource(wolf), ajoutee_par_le_test)], D), verifie(R, refuse_au_chargement(D), "primaire ajoutée (empreintes recalculées) : chargée").
% le manifeste doit être celui de sa propre empreinte : un manifeste modifié sans recalcul de empreinte_k est refusé
test(un_manifeste_modifie_sans_recalcul_de_son_empreinte_est_refuse) :-
    base_run(R), alterer(R, identite_termes, D), chemin(D, 'manifeste.pl', FM), lire_termes(FM, M0),
    selectchk(version_constructeur(_), M0, M1), ecrire_termes_k(FM, [version_constructeur('construire 9.9 (falsifie)')|M1]),
    verifie(R, refuse_au_chargement(D), "manifeste altéré sans recalcul de empreinte_k : chargé").

% § 6.3 : « les jugements de k.pl sont comparés, au chargement, à la chaîne d'historique, à l'état que nomme le manifeste. Un jugement absent
% de la chaîne, ou différent, est refusé (INV-J1) » : un jugement forgé, aux empreintes recalculées, ne passe pas.
mut_jugement_forge(Ts0, Ts) :-
    member(relation(Rel, lexicalisation, _, _, ressource_externe, _), Ts0), !,
    Ts = [jugement('jug:forge000000000000000000', Rel, attestee, personne(forgeur), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'jugement forge', [])|Ts0].
mut_jugement_altere(Ts0, Ts) :-
    selectchk(jugement(Id, R, St, Sr, M, P, V, D, 'sens central', C), Ts0, Ts1), Ts = [jugement(Id, R, St, Sr, M, P, V, D, 'sens central altere', C)|Ts1].
mut_jugement_retire_du_k(Ts0, Ts) :-
    selectchk(jugement(_, _, rejetee, _, _, _, _, _, 'sens hors du perimetre', _), Ts0, Ts).
k_a_historique(R) :- hist_declare_k(Ms), scenario_sain(S0), appliquer(Ms, S0, S), lancer(S, [init_historique], R), coherent(R).
hist_declare_k([sans_cfg(historique(aucun, _)), ajoute_cfg(config(historique_jugements, chemin(hist)))]).
test(un_jugement_forge_aux_empreintes_recalculees_est_refuse_par_la_chaine) :-
    k_a_historique(R), alterer(R, mut_jugement_forge, D), verifie(R, refus_nomme(D, 'INV-J1'), "jugement forgé : refus INV-J1 attendu").
test(un_jugement_altere_aux_empreintes_recalculees_est_refuse_par_la_chaine) :-
    k_a_historique(R), alterer(R, mut_jugement_altere, D), verifie(R, refus_nomme(D, 'INV-J1'), "jugement altéré : refus INV-J1 attendu").
test(un_jugement_retire_de_k_pl_aux_empreintes_recalculees_est_refuse) :-
    k_a_historique(R), alterer(R, mut_jugement_retire_du_k, D), verifie(R, refuse_au_chargement(D), "jugement retiré de k.pl : chargé").
test(le_k_a_historique_est_charge_tel_quel) :- k_a_historique(R), verifie(R, charge_au_chargement(R.sortie), "K à historique refusé à tort").

% § 6.3 : « construire.pl --verifier <sortie> reconstruit dans un dossier temporaire et compare k.pl à l'octet » : il détecte une entrée altérée,
% empreintes recalculées comprises, que le chargeur ne voit pas. Code 0 : identique ; code 1 : différent.
mut_forme_d_entree_altere(Ts0, Ts) :-
    member(entree(wolf, V, I, chose, P, A), Ts0), !, selectchk(entree(wolf, V, I, chose, P, A), Ts0, Ts1), Ts = [entree(wolf, V, I, chosz, P, A)|Ts1].
mut_alignement_altere(Ts0, Ts) :-
    member(alignement(Id, wolf, V, E, Pv, VP, C, M, _, Via), Ts0), !, selectchk(alignement(Id, wolf, V, E, Pv, VP, C, M, _, Via), Ts0, Ts1),
    Ts = [alignement(Id, wolf, V, E, Pv, VP, C, M, attestee, Via)|Ts1].
test(verifier_accepte_une_sortie_intacte) :-
    base_run(R), relancer(R, [verifier(R.sortie)], R2), verifie(R2, R2.code =:= 0, "code 0 attendu : sortie identique à la reconstruction").
test(verifier_voit_une_forme_d_entree_altree_aux_empreintes_recalculees) :-
    base_run(R), alterer(R, mut_forme_d_entree_altere, D), relancer(R, [verifier(D)], R2),
    verifie(R2, R2.code =:= 1, "code 1 attendu : k.pl diffère de la reconstruction").
test(verifier_voit_un_alignement_altere_aux_empreintes_recalculees) :-
    base_run(R), alterer(R, mut_alignement_altere, D), relancer(R, [verifier(D)], R2),
    verifie(R2, R2.code =:= 1, "code 1 attendu : k.pl diffère de la reconstruction").
test(verifier_ne_modifie_ni_la_sortie_ni_l_historique) :-
    k_a_historique(R), fichier_historique(R, F), read_file_to_string(F, H1, [encoding(utf8)]), sortie_texte(R, 'k.pl', K1), sortie_texte(R, 'manifeste.pl', M1),
    relancer(R, [verifier(R.sortie)], R2), verifie(R2, R2.code =:= 0, "code 0 attendu"),
    read_file_to_string(F, H2, [encoding(utf8)]), sortie_texte(R, 'k.pl', K2), sortie_texte(R, 'manifeste.pl', M2),
    verifie(R2, ( H1 == H2, K1 == K2, M1 == M2 ), "la vérification a modifié la sortie ou l'historique").
test(verifier_une_sortie_inexistante_est_une_erreur) :-
    base_run(R), chemin(R.w, 'sortie_inexistante', D), relancer(R, [verifier(D)], R2), verifie(R2, memberchk(R2.code, [2, 3]), "code 2 ou 3 attendu").
:- end_tests(k_chargement).

% ---------------------------------------------------------------------------------------------------------------------
% § 6.3 : end_of_file., historique, constructions concurrentes
% ---------------------------------------------------------------------------------------------------------------------
:- begin_tests(k_historique_et_lecture).

% « end_of_file. » est une erreur de lecture (code 2), dans k.pl précédent, la configuration et les jugements
test(end_of_file_dans_k_precedent_donne_2) :-
    base_run(R0), sortie_texte(R0, 'k.pl', K), string_concat(K, "end_of_file.\n", K1), scenario_sain(S), lancer(S, [k_precedent(K1)], R), refus_de(R, 2, aucune).
test(end_of_file_au_milieu_de_k_precedent_donne_2) :-
    base_run(R0), sortie_texte(R0, 'k.pl', K), string_concat("end_of_file.\n", K, K1), scenario_sain(S), lancer(S, [k_precedent(K1)], R), refus_de(R, 2, aucune).
test(end_of_file_dans_la_configuration_donne_2) :-
    scenario_sain(S), lancer(S, [config_ajout("end_of_file.\n")], R), refus_de(R, 2, aucune).
test(end_of_file_dans_les_jugements_donne_2) :- lance([jug_ajoute("end_of_file.\n")], R), refus_de(R, 2, aucune).
test(end_of_file_au_milieu_des_jugements_donne_2) :- lance([jug_remplace("jugement(j_chose,", "end_of_file.\njugement(j_chose,")], R), refus_de(R, 2, aucune).

% § 6.3 : « L'historique des jugements est vérifié avant d'être prolongé. Le constructeur compare l'historique qu'il relit à l'empreinte
% qu'en donne le manifeste précédent. Une différence est une violation INV-J1, et la construction ne réécrit pas l'historique sans le
% jugement disparu. »
test(historique_dont_un_jugement_a_disparu_du_k_precedent_est_une_violation) :-
    scenario_sain(S), lancer(S, R1), coherent(R1), sortie_texte(R1, 'k.pl', K), retirer_ligne("jugement(", K, K1),
    sortie_chemin(R1, 'k.pl', FK), setup_call_cleanup(open(FK, write, O, [encoding(utf8)]), write(O, K1), close(O)),
    lancer(S, [sortie(R1.sortie)], R2), coherent(R2),
    verifie(R2, R2.code =:= 1, "code 1 attendu"), violations(R2, Vs), primaires(Vs, P), verifie(R2, memberchk('INV-J1', P), "INV-J1 primaire attendue").
test(historique_dont_un_jugement_est_modifie_dans_le_k_precedent_est_une_violation) :-
    scenario_sain(S), lancer(S, R1), coherent(R1), sortie_texte(R1, 'k.pl', K),
    remplacer_une_fois(K, "sens central", "sens central reecrit", K1),
    sortie_chemin(R1, 'k.pl', FK), setup_call_cleanup(open(FK, write, O, [encoding(utf8)]), write(O, K1), close(O)),
    lancer(S, [sortie(R1.sortie)], R2), coherent(R2),
    verifie(R2, R2.code =:= 1, "code 1 attendu"), violations(R2, Vs), primaires(Vs, P), verifie(R2, memberchk('INV-J1', P), "INV-J1 primaire attendue").
% la construction ne réécrit pas l'historique sans le jugement disparu : le jugement retiré de jugements.pl reste dans k.pl
test(la_construction_ne_reecrit_pas_l_historique_sans_le_jugement_disparu) :-
    scenario_sain(S), lancer(S, R1), coherent(R1), termes_k(R1, T1),
    member(jugement(IdBidule, _, rejetee, _, _, _, _, _, 'sens hors du perimetre', _), T1),
    base_contenu('jugements.pl', J0), retirer_ligne("jugement(j_bidule_rejet,", J0, J),
    appliquer([jug(J)], S, S2), lancer(S2, [sortie(R1.sortie)], R2), coherent(R2),
    verifie(R2, R2.code =:= 1, "code 1 attendu : INV-J1"), violations(R2, Vs), primaires(Vs, P), verifie(R2, memberchk('INV-J1', P), "INV-J1 primaire attendue"),
    % le jugement disparu reste lisible dans la sortie : soit k.pl l'a gardé, soit k.pl précédent n'a pas été remplacé
    (   sortie_texte(R2, 'k.pl', K2) -> true ; K2 = "" ),
    verifie(R2, sub_string(K2, _, _, _, "sens hors du perimetre"), "l'historique a été réécrit sans le jugement disparu"),
    verifie(R2, ( sub_string(K2, _, _, _, "jug:") ; IdBidule \== '' ), "identifiant du jugement disparu").

% § 6.3 : « Une construction qui trouve son dossier de sortie verrouillé par une autre construction vivante s'arrête avec le code 3 et le
% message `sortie_verrouillee`, sans rien écrire. Un verrou dont le processus n'existe plus est repris, et c'est rapporté. »
% DOUTE : la disposition du verrou (sortie/.verrou/pid, le numéro du processus) n'est pas fixée par la spécification ; elle est celle de construire.pl.
poser_verrou(Sortie, Pid) :-
    chemin(Sortie, '.verrou', L), make_directory_path(L), chemin(L, pid, F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), format(S, "~w~n", [Pid]), close(S)).
test(un_verrou_d_un_processus_vivant_arrete_la_construction_avec_le_code_3) :-
    process_create(path(sleep), ['120'], [process(Dormeur)]),
    nouveau_dossier(W), chemin(W, sortie, Sortie), poser_verrou(Sortie, Dormeur),
    scenario_sain(S), lancer(S, [sortie(Sortie)], R), process_kill(Dormeur),
    verifie(R, R.code =:= 3, "code 3 attendu : sortie verrouillée"),
    verifie(R, sub_string(R.err, _, _, _, "sortie_verrouillee"), "message sortie_verrouillee attendu"),
    verifie(R, forall(member(N, ['k.pl', 'manifeste.pl', 'violations.pl', 'rapport.txt']), \+ sortie_existe(R, N)), "rien ne doit être écrit sous le verrou"),
    chemin(Sortie, '.verrou', L), verifie(R, exists_directory(L), "le verrou d'un autre processus ne doit pas être retiré").
test(un_verrou_perime_est_repris_et_rapporte) :-
    process_create(path(true), [], [process(Mort)]), process_wait(Mort, _),
    nouveau_dossier(W), chemin(W, sortie, Sortie), poser_verrou(Sortie, Mort),
    scenario_sain(S), lancer(S, [sortie(Sortie)], R), coherent(R), verifie(R, R.code =:= 0, "code 0 attendu : le verrou périmé est repris"),
    chemin(Sortie, '.verrou', L), verifie(R, \+ exists_directory(L), "le verrou repris doit être libéré à la fin"),
    % « c'est rapporté » : sur la sortie d'erreur, au rapport ou au manifeste
    termes_manifeste(R, Ms), sortie_texte(R, 'rapport.txt', Rap), string_lower(Rap, RapL),
    verifie(R, ( sub_string(RapL, _, _, _, "verrou") ; sub_string(R.err, _, _, _, "verrou") ; ( sub_term(A, Ms), atom(A), sub_atom(A, _, _, _, verrou) ) ), "la reprise d'un verrou périmé doit être rapportée").
test(le_verrou_est_libere_apres_une_construction_normale) :-
    base_run(R), chemin(R.sortie, '.verrou', L), verifie(R, \+ exists_directory(L), "verrou resté après la construction").
test(le_verrou_est_libere_apres_une_erreur) :-
    lance([ajoute(wolf, "90000004-n\tfra:le")], R), refus_de(R, 2, aucune), chemin(R.sortie, '.verrou', L), verifie(R, \+ exists_directory(L), "verrou resté après l'erreur").

% § 6.4 (§ 6.3, « verrou par dossier ») : deux constructions concurrentes dans un même dossier de sortie : ou bien elles se serialisent,
% ou bien l'une échoue proprement, avec un code et un message ; jamais une sortie mêlée
test(constructions_concurrentes_dans_un_meme_dossier) :-
    scenario_sain(S), nouveau_dossier(W), S = sc(Fs, _, Jug, _), ecrire_sources(W, Fs), ecrire_octets_texte(W, 'jugements.pl', Jug),
    ecrire_config(W, S, Config), chemin(W, sortie, Sortie), commande(Cmd), current_prolog_flag(executable, Exe),
    findall(Pid-(FO-FE), ( between(1, 6, I),
        format(atom(FO), "~w/conc_~w_out.txt", [W, I]), format(atom(FE), "~w/conc_~w_err.txt", [W, I]),
        process_create(path(sh), ['-c', 'out=$0; err=$1; shift; exec "$@" </dev/null >"$out" 2>"$err"', FO, FE, Exe, Cmd, '--config', Config, '--sortie', Sortie],
                       [cwd(W), process(Pid), environment(['LC_ALL'='C.UTF-8'])]) ), Ps),
    findall(Code-Err, ( member(Pid-(_-FE), Ps), process_wait(Pid, exit(Code)), read_file_to_string(FE, Err, [encoding(iso_latin_1)]) ), Rs),
    R = r{code: 0, w: W, sortie: Sortie, out: "", err: "", sc: S},
    forall(member(Code-Err, Rs),
           (   Code == 0 -> true
           ;   % § 6.3 : « code 3 et le message sortie_verrouillee, sans rien écrire »
               verifie(R, Code == 3, fmt("code ~w : une construction concurrente doit s'arrêter avec le code 3", [Code])),
               verifie(R, sub_string(Err, _, _, _, "sortie_verrouillee"), fmt("message sortie_verrouillee attendu, obtenu ~q", [Err])) )),
    verifie(R, ( member(0-_, Rs) ), "au moins une des constructions concurrentes doit réussir"),
    % la sortie finale est entière et cohérente : le manifeste décrit exactement k.pl
    chemin(Sortie, 'k.pl', FK), chemin(Sortie, 'manifeste.pl', FM), verifie(R, ( exists_file(FK), exists_file(FM) ), "sortie absente"),
    sha256_fichier(FK, Sha), lire_termes(FM, Ms), verifie(R, memberchk(sortie('k.pl', Sha, _), Ms), "manifeste et k.pl d'origines différentes (sortie mêlée)"),
    lire_termes(FK, _), chemin(Sortie, 'violations.pl', FV), lire_termes(FV, _).

% § 6.3, § 6.4 (INV-J1) : l'historique des jugements vit aussi dans jugements.pl (en ajout seul, avec son empreinte au manifeste) ; une
% migration (ou une perte) de k.pl ne le perd pas. DOUTE : le nom jugements.pl et la forme des termes sont ceux de construire.pl.
ids_jugements(R, Ids) :-
    sortie_chemin(R, 'jugements.pl', F), exists_file(F), lire_termes(F, Ts),
    findall(Id, member(jugement(Id, _, _, _, _, _, _, _, _, _), Ts), L), sort(L, Ids).
ecrire_texte(Fichier, Texte) :- setup_call_cleanup(open(Fichier, write, O, [encoding(utf8)]), write(O, Texte), close(O)).

test(la_sortie_garde_l_historique_des_jugements_dans_jugements_pl) :-
    base_run(R), ids_jugements(R, Ids), termes_k(R, Ts),
    findall(I, member(jugement(I, _, _, _, _, _, _, _, _, _), Ts), L0), sort(L0, IdsK),
    verifie(R, ( Ids \== [], Ids == IdsK ), fmt("jugements.pl doit porter exactement les jugements de k.pl : ~q contre ~q", [Ids, IdsK])),
    termes_manifeste(R, Ms), verifie(R, ( member(T, Ms), compound(T), functor(T, empreinte_jugements, 1) ), "empreinte_jugements absente").
test(un_k_pl_precedent_illisible_ne_fait_pas_perdre_les_jugements) :-
    scenario_sain(S), lancer(S, R1), coherent(R1), ids_jugements(R1, Ids1),
    sortie_chemin(R1, 'k.pl', FK), ecrire_texte(FK, "machin_inconnu(1, 2.\n"),
    lancer(S, [sortie(R1.sortie)], R2), coherent(R2), verifie(R2, R2.code =:= 0, "code 0 attendu : l'historique est celui de jugements.pl"),
    ids_jugements(R2, Ids2), verifie(R2, Ids1 == Ids2, "les jugements de l'historique ont changé après la migration"),
    termes_k(R2, Ts), forall(member(I, Ids1), verifie(R2, member(jugement(I, _, _, _, _, _, _, _, _, _), Ts), fmt("jugement ~w perdu", [I]))).
test(un_k_pl_illisible_sans_jugements_pl_est_une_erreur_de_lecture) :-
    scenario_sain(S), lancer(S, R1), coherent(R1),
    sortie_chemin(R1, 'k.pl', FK), ecrire_texte(FK, "machin_inconnu(1, 2.\n"),
    sortie_chemin(R1, 'jugements.pl', FJ), delete_file(FJ),
    lancer(S, [sortie(R1.sortie)], R2), refus_de(R2, 2, aucune).
% un jugement disparu de la configuration, alors que k.pl précédent est illisible : reporté (violation INV-J1) et gardé dans jugements.pl
test(un_jugement_disparu_est_reporte_meme_quand_k_pl_est_illisible) :-
    scenario_sain(S), lancer(S, R1), coherent(R1), ids_jugements(R1, Ids1),
    sortie_chemin(R1, 'k.pl', FK), ecrire_texte(FK, "machin_inconnu(1, 2.\n"),
    base_contenu('jugements.pl', J0), retirer_ligne("jugement(j_bidule_rejet,", J0, J),
    appliquer([jug(J)], S, S2), lancer(S2, [sortie(R1.sortie)], R2), coherent(R2),
    verifie(R2, R2.code =:= 1, "code 1 attendu : INV-J1"), violations(R2, Vs), primaires(Vs, P), verifie(R2, memberchk('INV-J1', P), "INV-J1 primaire attendue"),
    ids_jugements(R2, Ids2), verifie(R2, Ids1 == Ids2, "le jugement disparu doit rester dans jugements.pl (jamais effacé)").
% migration d'un format sans jugements.pl : l'historique est celui de k.pl, et jugements.pl est créé
test(la_migration_d_un_k_sans_jugements_pl_cree_jugements_pl) :-
    scenario_sain(S), lancer(S, R1), coherent(R1), ids_jugements(R1, Ids1),
    sortie_chemin(R1, 'jugements.pl', FJ), delete_file(FJ),
    lancer(S, [sortie(R1.sortie)], R2), coherent(R2),
    ids_jugements(R2, Ids2), verifie(R2, Ids1 == Ids2, "jugements.pl recréé doit reprendre l'historique de k.pl").
% jugements.pl altéré (un jugement retiré) alors que le manifeste précédent en donne l'empreinte : violation INV-J1
test(un_jugements_pl_altere_ne_correspond_plus_au_manifeste_precedent) :-
    scenario_sain(S), lancer(S, R1), coherent(R1),
    sortie_chemin(R1, 'jugements.pl', FJ), read_file_to_string(FJ, T, [encoding(utf8)]), retirer_ligne("jugement(", T, T1), ecrire_texte(FJ, T1),
    lancer(S, [sortie(R1.sortie)], R2), coherent(R2),
    verifie(R2, R2.code =:= 1, "code 1 attendu"), violations(R2, Vs), primaires(Vs, P), verifie(R2, memberchk('INV-J1', P), "INV-J1 primaire attendue").
test(un_jugements_pl_avec_une_directive_est_refuse) :-
    scenario_sain(S), lancer(S, R1), coherent(R1), sortie_chemin(R1, 'jugements.pl', FJ),
    read_file_to_string(FJ, T, [encoding(utf8)]), string_concat(":- open('MARQUEUR', write, O), close(O).\n", T, T1), ecrire_texte(FJ, T1),
    lancer(S, [sortie(R1.sortie)], R2), refus_de(R2, 2, aucune), chemin(R2.w, 'MARQUEUR', M), verifie(R2, \+ exists_file(M), "la directive a été exécutée").


% § 6.3 (contre-revue N7) : « L'historique vit hors du dossier de sortie. La configuration du K nommé déclare un fichier d'historique, en
% ajout seul, avec une chaîne d'empreintes : chaque ajout cite l'empreinte de l'état précédent. Vider ou changer le dossier de sortie ne le
% perd pas. Un historique absent, alors que la configuration en déclare un, est une violation INV-J1. »
% DOUTE : la clé de configuration (historique_jugements) et l'option --initialiser-historique (seule façon de créer l'historique) viennent
% de construire.pl ; la spécification ne les nomme pas.
hist_declare([sans_cfg(historique(aucun, _)), ajoute_cfg(config(historique_jugements, chemin(hist)))]).

test(un_historique_declare_mais_absent_est_une_violation_j1) :-
    hist_declare(Ms), lance(Ms, R), coherent(R), verifie(R, R.code =:= 1, "code 1 attendu"),
    violations(R, Vs), primaires(Vs, P), verifie(R, memberchk('INV-J1', P), fmt("INV-J1 primaire attendue, obtenu ~q", [P])).
test(l_historique_declare_est_cree_hors_de_la_sortie_et_porte_les_jugements) :-
    hist_declare(Ms), lance(Ms, [init_historique], R), coherent(R), verifie(R, R.code =:= 0, "code 0 attendu"),
    fichier_historique(R, F), verifie(R, exists_file(F), "fichier d'historique absent"),
    verifie(R, \+ sub_atom(F, 0, _, _, R.sortie), "l'historique est dans le dossier de sortie"),
    read_file_to_string(F, T, [encoding(utf8)]), verifie(R, sub_string(T, _, _, _, "sens central"), "les jugements ne sont pas dans l'historique"),
    termes_manifeste(R, Ms2), verifie(R, ( member(historique(_, _, N), Ms2), N > 0 ), "historique/3 absent du manifeste").
% (ces tests rejouent la construction dans le MÊME dossier de travail : le fichier d'historique, hors de la sortie, est le même)
modifier_jugements(R, De, Vers) :-
    chemin(R.w, 'jugements.pl', F), read_file_to_string(F, T, [encoding(utf8)]), remplacer_une_fois(T, De, Vers, T1), ecrire_texte(F, T1).
test(vider_le_dossier_de_sortie_ne_perd_pas_l_historique) :-
    hist_declare(Ms), scenario_sain(S0), appliquer(Ms, S0, S), lancer(S, [init_historique], R1), coherent(R1),
    ancrer(R1), delete_directory_and_contents(R1.sortie), modifier_jugements(R1, "sens central", "sens central reecrit"),
    relancer(R1, [], R2), coherent(R2),
    verifie(R2, R2.code =:= 1, "code 1 attendu : le jugement modifié contredit l'historique conservé hors de la sortie"),
    violations(R2, Vs), primaires(Vs, P), verifie(R2, memberchk('INV-J1', P), fmt("INV-J1 primaire attendue, obtenu ~q", [P])).
test(reconstruire_dans_une_sortie_videe_sans_changement_est_sain) :-
    hist_declare(Ms), scenario_sain(S0), appliquer(Ms, S0, S), lancer(S, [init_historique], R1), coherent(R1),
    ancrer(R1), delete_directory_and_contents(R1.sortie), relancer(R1, [], R2), coherent(R2), verifie(R2, R2.code =:= 0, "code 0 attendu").
test(un_historique_supprime_apres_coup_est_une_violation_j1) :-
    hist_declare(Ms), scenario_sain(S0), appliquer(Ms, S0, S), lancer(S, [init_historique], R1), coherent(R1),
    ancrer(R1), fichier_historique(R1, F), delete_file(F), relancer(R1, [], R2), coherent(R2),
    verifie(R2, R2.code =:= 1, "code 1 attendu"), violations(R2, Vs), primaires(Vs, P), verifie(R2, memberchk('INV-J1', P), "INV-J1 primaire attendue").
test(un_historique_dont_la_chaine_est_alteree_est_une_violation_j1) :-
    hist_declare(Ms), scenario_sain(S0), appliquer(Ms, S0, S), lancer(S, [init_historique], R1), coherent(R1),
    ancrer(R1), fichier_historique(R1, F), read_file_to_string(F, T, [encoding(utf8)]), remplacer_une_fois(T, "sens central", "sens central falsifie", T1), ecrire_texte(F, T1),
    relancer(R1, [], R2), coherent(R2),
    verifie(R2, R2.code =:= 1, "code 1 attendu"), violations(R2, Vs), primaires(Vs, P), verifie(R2, memberchk('INV-J1', P), "INV-J1 primaire attendue").
% en ajout seul : un jugement ajouté prolonge l'historique, sans toucher ce qui précède
test(un_jugement_ajoute_prolonge_l_historique_sans_toucher_au_precedent) :-
    hist_declare(Ms), scenario_sain(S0), appliquer(Ms, S0, S), lancer(S, [init_historique], R1), coherent(R1),
    fichier_historique(R1, F), read_file_to_string(F, T1, [encoding(utf8)]),
    j_ligne(j_nouveau, lexicalisation(wolf, '90000004-n/chose', 'wn30:90000004-n'), attestee, personne(relectrice_c), relecture_de_test, [], J),
    chemin(R1.w, 'jugements.pl', FJ), read_file_to_string(FJ, TJ, [encoding(utf8)]), string_concat(TJ, J, TJ1), ecrire_texte(FJ, TJ1),
    ancrer(R1), relancer(R1, [], R2), coherent(R2), verifie(R2, R2.code =:= 0, "code 0 attendu"),
    read_file_to_string(F, T2, [encoding(utf8)]),
    verifie(R2, ( string_length(T2, L2), string_length(T1, L1), L2 > L1 ), "l'historique doit s'allonger"),
    verifie(R2, sub_string(T2, _, _, _, "relectrice_c"), "le jugement ajouté doit figurer dans l'historique"),
    verifie(R2, sub_string(T2, _, _, _, "sens central"), "les jugements précédents doivent rester dans l'historique").


% § 6.3 : « Toute configuration déclare son historique, ou déclare explicitement qu'elle n'en a pas, avec la raison (historique(aucun, Raison),
% réservé aux configurations d'essai). Sinon, c'est une violation INV-J1. »
test(une_configuration_sans_historique_ni_aucun_est_une_violation_j1) :-
    lance([sans_cfg(historique(aucun, _))], R), coherent(R), verifie(R, R.code =:= 1, "code 1 attendu"),
    violations(R, Vs), primaires(Vs, P), verifie(R, memberchk('INV-J1', P), fmt("INV-J1 primaire attendue, obtenu ~q", [P])).
% DOUTE : un terme historique(aucun, '') est mal typé (raison non vide) : refus de lecture (code 2) ou violation INV-J1 (code 1) ? le test suit § 6.4 (« avec la raison » : sinon INV-J1), comme INV-Q1 pour une source vide
test(historique_aucun_sans_raison_est_une_violation_j1) :-
    lance([cfg(historique(aucun, ''))], R), coherent(R), verifie(R, R.code =:= 1, "code 1 attendu : la raison est exigée"),
    violations(R, Vs), primaires(Vs, P), verifie(R, memberchk('INV-J1', P), fmt("INV-J1 primaire attendue, obtenu ~q", [P])).
test(historique_aucun_avec_raison_est_admis) :- sain([]).

% § 6.3 : « La tête de la chaîne est ancrée dans le dépôt. La configuration déclare historique_ancre(N, Empreinte), le bloc connu le plus
% récent. Une chaîne qui ne contient pas ce bloc à ce rang est une violation INV-J1, même quand la sortie a été vidée. Après un ajout, la
% construction rapporte la nouvelle tête. » DOUTE : la forme du rapport de la tête (ici sur la sortie d'erreur : historique_ancre(N, E)).
user:tete_rapportee(R, N, E) :-
    sub_string(R.err, B, _, _, "historique_ancre("), sub_string(R.err, B, _, 0, Reste), sub_string(Reste, F, _, _, ")."), !,
    F1 is F + 1, sub_string(Reste, 0, F1, _, TexteTerme), term_string(historique_ancre(N, E), TexteTerme).
test(apres_un_ajout_la_construction_rapporte_la_nouvelle_tete) :-
    hist_declare(Ms), scenario_sain(S0), appliquer(Ms, S0, S), lancer(S, [init_historique], R),
    verifie(R, ( tete_rapportee(R, N, E), integer(N), N >= 1, atom(E), E \== '' ), fmt("tête de la chaîne non rapportée : ~q", [R.err])).
test(une_ancre_exacte_est_acceptee) :-
    hist_declare(Ms), scenario_sain(S0), appliquer(Ms, S0, S), lancer(S, [init_historique], R1), tete_rapportee(R1, N, E),
    chemin(R1.w, 'config.pl', C), config_avec_ancre(C, N, E),
    relancer(R1, [], R2), coherent(R2), verifie(R2, R2.code =:= 0, "code 0 attendu : l'ancre est la tête de la chaîne").
test(une_ancre_qui_n_est_pas_dans_la_chaine_est_une_violation_j1) :-
    hist_declare(Ms), scenario_sain(S0), appliquer(Ms, S0, S), lancer(S, [init_historique], R1), tete_rapportee(R1, N, _),
    chemin(R1.w, 'config.pl', C), config_avec_ancre(C, N, 'ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff'),
    relancer(R1, [], R2), coherent(R2), verifie(R2, R2.code =:= 1, "code 1 attendu"),
    violations(R2, Vs), primaires(Vs, P), verifie(R2, memberchk('INV-J1', P), "INV-J1 primaire attendue").
test(une_ancre_a_un_rang_absent_de_la_chaine_est_une_violation_j1) :-
    hist_declare(Ms), scenario_sain(S0), appliquer(Ms, S0, S), lancer(S, [init_historique], R1), tete_rapportee(R1, N, E),
    N2 is N + 5, chemin(R1.w, 'config.pl', C), config_avec_ancre(C, N2, E),
    relancer(R1, [], R2), coherent(R2), verifie(R2, R2.code =:= 1, "code 1 attendu"),
    violations(R2, Vs), primaires(Vs, P), verifie(R2, memberchk('INV-J1', P), "INV-J1 primaire attendue").
% la troncature se voit même quand la sortie a été vidée : deux blocs, ancre sur le second, historique ramené au premier
test(une_troncature_de_l_historique_se_voit_sortie_videe_comprise) :-
    hist_declare(Ms), scenario_sain(S0), appliquer(Ms, S0, S), lancer(S, [init_historique], R1), coherent(R1),
    fichier_historique(R1, F), read_file_to_string(F, T1, [encoding(utf8)]),
    j_ligne(j_nouveau, lexicalisation(wolf, '90000004-n/chose', 'wn30:90000004-n'), attestee, personne(relectrice_c), relecture_de_test, [], J),
    chemin(R1.w, 'jugements.pl', FJ), read_file_to_string(FJ, TJ, [encoding(utf8)]), string_concat(TJ, J, TJ1), ecrire_texte(FJ, TJ1),
    ancrer(R1), relancer(R1, [], R2), coherent(R2), verifie(R2, R2.code =:= 0, "code 0 attendu : ajout en ajout seul"), tete_rapportee(R2, N2, E2), N2 >= 2,
    chemin(R1.w, 'config.pl', C), config_avec_ancre(C, N2, E2),
    ecrire_texte(F, T1), delete_directory_and_contents(R2.sortie),
    relancer(R2, [], R3), coherent(R3), verifie(R3, R3.code =:= 1, "code 1 attendu : la chaîne tronquée ne contient plus le bloc ancré"),
    violations(R3, Vs), primaires(Vs, P), verifie(R3, memberchk('INV-J1', P), "INV-J1 primaire attendue").


% § 6.3 : « un historique déclaré sans ancre n'est admis qu'à l'initialisation, quand la chaîne est vide. Ensuite, c'est une violation INV-J1. »
test(un_historique_declare_sans_ancre_n_est_admis_qu_a_l_initialisation) :-
    hist_declare(Ms), scenario_sain(S0), appliquer(Ms, S0, S), lancer(S, [init_historique], R1), coherent(R1),
    verifie(R1, R1.code =:= 0, "code 0 attendu : l'initialisation d'une chaîne vide n'exige pas d'ancre"),
    relancer(R1, [], R2), coherent(R2), verifie(R2, R2.code =:= 1, "code 1 attendu : chaîne non vide sans ancre"),
    violations(R2, Vs), primaires(Vs, P), verifie(R2, memberchk('INV-J1', P), fmt("INV-J1 primaire attendue, obtenu ~q", [P])).
test(la_meme_construction_ancree_est_admise) :-
    hist_declare(Ms), scenario_sain(S0), appliquer(Ms, S0, S), lancer(S, [init_historique], R1), ancrer(R1),
    relancer(R1, [], R2), coherent(R2), verifie(R2, R2.code =:= 0, "code 0 attendu : l'ancre est déclarée").
test(l_initialisation_d_une_chaine_deja_non_vide_sans_ancre_n_est_pas_admise) :-
    % --initialiser-historique ne contourne pas la règle : la chaîne n'est plus vide
    hist_declare(Ms), scenario_sain(S0), appliquer(Ms, S0, S), lancer(S, [init_historique], R1), coherent(R1),
    relancer(R1, [init_historique], R2), coherent(R2),
    verifie(R2, memberchk(R2.code, [1, 2, 3]), "une chaîne non vide sans ancre ne doit pas être admise, même avec --initialiser-historique"),
    ( R2.code =:= 1 -> violations(R2, Vs), primaires(Vs, P), verifie(R2, memberchk('INV-J1', P), "INV-J1 primaire attendue") ; true ).

:- end_tests(k_historique_et_lecture).

% ---------------------------------------------------------------------------------------------------------------------
% § 7.1 : le mode intérimaire `attestees_seules`
% ---------------------------------------------------------------------------------------------------------------------
lex_de_cle(Ts, Cle, L) :- findall(T, ( member(T, Ts), compound(T), functor(T, lexicalisation_k, _), arg(3, T, C), C == Cle ), L).
mot_retenu(Ts, Cle, Att, NonAtt) :- member(mot_retenu_k(_, _, Cle, Att, NonAtt), Ts), !.
% point 10 de NOYAU_0_4.md : sur le K chargé, un mot retenu (L, n, Mot) est déclaré par retenu/3, n'a aucun exhaustif/1, et ses sens/4 visibles sont tous
% certains (fondement attestee ou postulat) ; sens_certains_de/3 rend ces sens triés
sens_visibles_de(L, Mot, Ns) :- findall(N, connaissances_k:sens(L, n, Mot, N), Ns0), sort(Ns0, Ns).
sens_certain(L, Mot, N) :- connaissances_k:fondement(sens(L, n, Mot, N), F), ( F = attestee(_) ; F = postulat(_, _) ), !.
retenu_k(L, Mot) :- connaissances_k:retenu(L, n, Mot), \+ connaissances_k:exhaustif(sens(L, n, Mot)).
retenu_k_sens_certains(L, Mot, Ns) :-
    retenu_k(L, Mot), sens_visibles_de(L, Mot, Ns), forall(member(N, Ns), sens_certain(L, Mot, N)),
    \+ ( member(N, Ns), connaissances_k:fondement(sens(L, n, Mot, N), hypothese(_, _, _)) ).
mot_retenu(Ts, L, Cle, Att, NonAtt) :- member(mot_retenu_k(L, _, Cle, Att, NonAtt), Ts), !.
manifeste_a_usage_tests(Ms) :- member(T, Ms), contient_atome(T, usage), contient_atome(T, tests), !.

:- begin_tests(k_mode_attestees_seules).

% règle 1 : seules les relations attestées et non contestées, sur des jugements recevables, sont des appuis (voir k_jugements,
% k_compilation) ; règle 6 : le manifeste porte le mode
test(le_mode_est_lu_dans_le_manifeste_et_dans_la_version) :-
    base_run(R), termes_manifeste(R, Ms), verifie(R, memberchk(mode(attestees_seules), Ms), "mode(attestees_seules) absent du manifeste"),
    verifie(R, ( charge_au_chargement(R.sortie), connaissances_k:mode(attestees_seules), connaissances_k:version(V), sub_atom(V, _, _, _, attestees_seules) ),
            "le mode doit être lu du manifeste et porté par K:version/1").
% règle 2 : un mot dont tout l'inventaire de sens est attesté est visible (« chose » n'a qu'une lexicalisation, attestée)
test(un_mot_dont_tout_l_inventaire_est_atteste_est_visible) :-
    base_run(R), termes_k(R, Ts), lex_de_cle(Ts, chose, L),
    verifie(R, ( L = [T], arg(1, T, 'wn30:90000004-n') ), fmt("sens attesté de « chose » attendu, obtenu ~q", [L])),
    verifie(R, \+ mot_retenu(Ts, chose, _, _), "« chose » est visible : il ne doit pas être retenu"),
    verifie(R, ( charge_au_chargement(R.sortie), connaissances_k:sens(fr, n, chose, 190000004) ), "sens(fr, n, chose, 190000004) attendu").
% règle 2 et point 10 : si une seule lexicalisation de l'inventaire d'une (langue, clé) est proposée, cette (langue, clé) est retenue ; elle garde ses sens attestés
% (visibles, de fondement attestee), perd le sens proposé, n'a aucun exhaustif et est déclarée par retenu/3
test(un_mot_a_un_sens_atteste_et_un_sens_propose_garde_son_seul_sens_atteste) :-
    lance([ajoute(wolf, "90000003-n\tfra:lemma\tchose\n")], R), coherent(R), termes_k(R, Ts),
    lex_de_cle(Ts, chose, L), verifie(R, ( L = [T], arg(1, T, 'wn30:90000004-n') ), fmt("« chose » ne doit garder que son sens attesté, obtenu ~q", [L])),
    % elle est compilée comme fait de qualification, avec ses sens attestés et non attestés (désormais par langue)
    verifie(R, ( mot_retenu(Ts, fr, chose, Att, NonAtt), memberchk('wn30:90000004-n', Att), memberchk('wn30:90000003-n', NonAtt) ),
            "« chose » doit être compilé comme mot retenu, avec ses sens attestés et non attestés"),
    verifie(R, ( charge_au_chargement(R.sortie), retenu_k_sens_certains(fr, chose, Ns), Ns == [190000004],
                 connaissances_k:fondement(sens(fr, n, chose, 190000004), attestee(_)) ),
            "« chose » : retenu/3, aucun exhaustif, et pour seul sens visible 190000004 de fondement attestee"),
    verifie(R, ( \+ connaissances_k:sens(fr, n, chose, 190000003) ), "le sens proposé ne doit pas être visible").
% E1 (NOYAU_0_4.md) : l'inventaire est PAR LANGUE. Un libellé anglais attesté de l'AAT (« chose »@en) n'est plus retenu par la lexicalisation française proposée
% de la même clé : en 0.3, l'union des langues retenait les deux ; en 0.4, « chose » (en) est visible, « chose » (fr) est retenu (et garde son sens attesté, point 10).
test(e1_un_sens_propose_dans_une_langue_ne_retient_pas_l_autre_langue) :-
    Aat = "<http://vocab.getty.edu/aat/90000101> <http://www.w3.org/2008/05/skos-xl#prefLabel> <http://vocab.getty.edu/aat/term/9100000004> .\n<http://vocab.getty.edu/aat/term/9100000004> <http://www.w3.org/2008/05/skos-xl#literalForm> \"chose\"@en .\n",
    lance([ajoute(wolf, "90000003-n\tfra:lemma\tchose\n"), ajoute(aat_t, Aat)], R), coherent(R), termes_k(R, Ts),
    verifie(R, ( mot_retenu(Ts, fr, chose, _, _), \+ mot_retenu(Ts, en, chose, _, _) ), "« chose » : fr retenu, en visible attendu"),
    verifie(R, ( charge_au_chargement(R.sortie), connaissances_k:sens(en, n, chose, 'aat:90000101'), \+ connaissances_k:retenu(en, n, chose) ),
            "sens(en, n, chose, aat:90000101) visible, et « chose » (en) non retenu"),
    verifie(R, ( retenu_k_sens_certains(fr, chose, Ns), Ns == [190000004] ), "« chose » (fr) : retenu/3, aucun exhaustif, et pour seul sens visible son sens attesté"),
    verifie(R, \+ connaissances_k:sens(fr, n, chose, 'aat:90000101'), "le libellé anglais ne doit pas devenir un sens français").
% règle 2 : « hormis celles dont le statut effectif est rejetée » : une lexicalisation rejetée n'entre pas dans l'inventaire
test(une_lexicalisation_rejetee_n_entre_pas_dans_l_inventaire) :-
    % « bidule » n'a qu'une lexicalisation, rejetée : inventaire vide, rien de visible, rien de retenu au titre d'un sens non attesté
    base_run(R), termes_k(R, Ts), lex_de_cle(Ts, bidule, L), verifie(R, L == [], fmt("aucun sens visible pour « bidule », obtenu ~q", [L])),
    verifie(R, \+ ( mot_retenu(Ts, bidule, _, NonAtt), memberchk('wn30:90000002-n', NonAtt) ), "le sens rejeté ne doit pas figurer parmi les sens non attestés").
test(un_sens_rejete_ne_rend_pas_le_mot_invisible) :-
    % « chose » : un sens attesté et un sens REJETÉ (jugement) : l'inventaire se réduit à l'attesté : visible
    j_ligne(j_rej, lexicalisation(wolf, '90000003-n/chose', 'wn30:90000003-n'), rejetee, personne(relectrice_a), relecture_de_test, [], J),
    lance([ajoute(wolf, "90000003-n\tfra:lemma\tchose\n"), jug_ajoute(J)], R), coherent(R), termes_k(R, Ts),
    lex_de_cle(Ts, chose, L), verifie(R, ( L = [T], arg(1, T, 'wn30:90000004-n') ), fmt("« chose » doit rester visible avec son seul sens attesté, obtenu ~q", [L])).
% règle 2 : « toutes ressources confondues » : un sens proposé par une autre ressource rend le mot invisible. En 0.4 (NOYAU_0_4.md, § 1.2), un fait porté par plusieurs
% relations est attesté si l'une l'atteste et qu'aucune n'est contestée ou rejetée : « machin » (attesté en WOLF, aligné aussi, mais seulement proposé, par DBnary
% sur le MÊME concept) est donc un seul fait attesté et reste visible ; il faut un AUTRE concept, proposé, pour le retenir.
test(un_sens_propose_pour_le_meme_concept_par_une_autre_ressource_est_un_fait_atteste) :-
    base_run(R), termes_k(R, Ts), lex_de_cle(Ts, machin, L),
    verifie(R, ( L = [T], arg(1, T, 'wn30:90000002-n') ), fmt("« machin » : un seul fait de sens, attesté, attendu ; obtenu ~q", [L])),
    verifie(R, \+ mot_retenu(Ts, fr, machin, _, _), "« machin » ne doit pas être retenu : le fait est attesté"),
    verifie(R, ( charge_au_chargement(R.sortie), connaissances_k:fondement(sens(fr, n, machin, 190000002), attestee(_)) ), "fondement attestee attendu").
test(un_sens_propose_d_une_autre_ressource_ne_laisse_visible_que_le_sens_atteste) :-
    lance([ajoute(wolf, "90000003-n\tfra:lemma\tmachin\n")], R), coherent(R), termes_k(R, Ts), lex_de_cle(Ts, machin, L),
    verifie(R, ( L = [T], arg(1, T, 'wn30:90000002-n') ), fmt("« machin » (un sens attesté, un autre concept proposé) ne doit garder que son sens attesté, obtenu ~q", [L])),
    verifie(R, ( mot_retenu(Ts, fr, machin, Att, NonAtt), Att \== [], NonAtt \== [] ), "« machin » doit être un mot retenu, avec des sens attestés et non attestés"),
    verifie(R, ( charge_au_chargement(R.sortie), retenu_k_sens_certains(fr, machin, Ns), Ns == [190000002],
                 \+ connaissances_k:sens(fr, n, machin, 190000003) ), "« machin » : retenu/3, aucun exhaustif, seul sens visible 190000002 (attesté)").
% règle 2 et point 10 : une relation contestée est non attestée : son sens est invisible (« trucmuche »), et le mot est retenu ; le libellé attesté de l'AAT, lui, reste visible
test(un_sens_conteste_reste_invisible_et_le_libelle_atteste_d_une_autre_ressource_reste_visible) :-
    Aat = "<http://vocab.getty.edu/aat/90000101> <http://www.w3.org/2008/05/skos-xl#prefLabel> <http://vocab.getty.edu/aat/term/9100000003> .\n<http://vocab.getty.edu/aat/term/9100000003> <http://www.w3.org/2008/05/skos-xl#literalForm> \"trucmuche\"@fr .\n",
    lance([ajoute(aat_t, Aat)], R), coherent(R), termes_k(R, Ts), lex_de_cle(Ts, trucmuche, L),
    verifie(R, ( L = [T], arg(1, T, 'aat:90000101') ), fmt("« trucmuche » : seul le libellé attesté de l'AAT doit rester visible, obtenu ~q", [L])),
    verifie(R, ( mot_retenu(Ts, trucmuche, Att, Non), memberchk('aat:90000101', Att), memberchk('wn30:90000003-n', Non) ),
            "« trucmuche » doit être un mot retenu : le libellé de l'AAT attesté, le sens contesté de WOLF non attesté"),
    verifie(R, ( charge_au_chargement(R.sortie), retenu_k_sens_certains(fr, trucmuche, Ns), Ns == ['aat:90000101'],
                 \+ connaissances_k:sens(fr, n, trucmuche, 190000003) ), "« trucmuche » : retenu/3, aucun exhaustif, le sens contesté invisible").
% point 10, dernière phrase : un mot retenu dont aucun sens n'est certain n'a aucun sens visible (« trucmuche » : son seul sens est contesté)
test(un_mot_retenu_sans_sens_certain_n_a_aucun_sens_visible) :-
    base_run(R), retenu_sans_appui(R, trucmuche),
    verifie(R, ( charge_au_chargement(R.sortie), connaissances_k:retenu(fr, n, trucmuche), \+ connaissances_k:sens(fr, n, trucmuche, _),
                 \+ connaissances_k:exhaustif(sens(fr, n, trucmuche)) ), "« trucmuche » : retenu/3 attendu, aucun sens visible, aucun exhaustif").
% INV-K4 (point 10), sur tous les mots retenus d'un K : retenu/3, aucun exhaustif/1, aucun sens visible incertain, aucune hypothèse ; et un mot visible n'est pas retenu
test(inv_k4_tout_mot_retenu_est_declare_sans_exhaustif_et_sans_sens_incertain) :-
    lance([ajoute(wolf, "90000003-n\tfra:lemma\tchose\n90000003-n\tfra:lemma\tmachin\n")], R), coherent(R), termes_k(R, Ts),
    findall(L-Cle, member(mot_retenu_k(L, n, Cle, _, _), Ts), Ms), verifie(R, length(Ms, 3), fmt("trois mots retenus attendus (chose, machin, trucmuche), obtenu ~q", [Ms])),
    verifie(R, ( charge_au_chargement(R.sortie), forall(member(L-Cle, Ms), retenu_k_sens_certains(L, Cle, _)) ), "INV-K4 : mot retenu non déclaré, exhaustif, ou sens incertain visible"),
    verifie(R, \+ ( member(fondement_k(_, hypothese(_, _, _)), Ts) ), "aucune hypothèse de connaissance en attestees_seules"),
    verifie(R, ( \+ connaissances_k:retenu(fr, n, bidule), \+ connaissances_k:retenu(fr, n, inconnuxyz) ), "un mot absent ou sans sens proposé n'est pas retenu").
% règle 2 : « toutes langues confondues » : un libellé AAT anglais attesté, de même clé qu'un lemme attesté : les deux sens sont visibles
test(un_inventaire_attesté_de_plusieurs_langues_est_visible_et_compté) :-
    Aat = "<http://vocab.getty.edu/aat/90000101> <http://www.w3.org/2008/05/skos-xl#prefLabel> <http://vocab.getty.edu/aat/term/9100000004> .\n<http://vocab.getty.edu/aat/term/9100000004> <http://www.w3.org/2008/05/skos-xl#literalForm> \"chose\"@en .\n",
    lance([ajoute(aat_t, Aat)], R), coherent(R), termes_k(R, Ts), lex_de_cle(Ts, chose, L),
    verifie(R, length(L, 2), fmt("deux sens visibles de « chose » (WOLF fra, AAT en), obtenu ~q", [L])),
    % règle 5 : « Le rapport compte les clés dont l'inventaire mêle plusieurs langues. » DOUTE : forme du compte non fixée
    sortie_texte(R, 'rapport.txt', Rap), string_lower(Rap, RapL),
    verifie(R, ( sub_string(RapL, _, _, _, "langue") ), "le rapport ne compte pas les clés d'inventaire plurilingue").
% règle 5 : la langue d'une lexicalisation est gardée
test(la_langue_d_une_lexicalisation_est_gardee) :-
    base_run(R), termes_k(R, Ts),
    verifie(R, ( member(T, Ts), compound(T), functor(T, lexicalisation_k, _), arg(1, T, 'aat:90000100'), contient_atome(T, fr) ), "langue fr de l'AAT absente de lexicalisation_k"),
    verifie(R, ( member(T2, Ts), compound(T2), functor(T2, lexicalisation_k, _), arg(1, T2, 'wn30:90000004-n'), ( contient_atome(T2, fr) ; contient_atome(T2, fra) ) ), "langue de WOLF absente de lexicalisation_k").
% règle 3 : « Les postulats complets du K nommé restent visibles »
test(les_postulats_complets_du_k_nomme_restent_visibles) :-
    base_run(R), verifie(R, ( charge_au_chargement(R.sortie), connaissances_k:inclus(terme_a, terme_b), connaissances_k:inclus(terme_c, terme_a) ), "postulats complets invisibles"),
    verifie(R, \+ connaissances_k:inclus(terme_b, terme_a), "contre-exemple : inclusion inverse visible").
% règle 4, REMPLACÉE EN TRANCHE 2 (NOYAU_0_4.md, § 1 et § 6, E8 : « les alias et distinctions passent des clés aux identifiants d'individus » ; « sans plus filtrer
% par clé ambiguë (`cle_ambigue_k` devient un rapport) ») : l'alias et la distinction portent sur les IDENTIFIANTS des individus, ils sont émis même si une clé est
% ambiguë (plusieurs individus, ou lemme d'une ressource), et la clé ambiguë n'est plus qu'un rapport. Les attendus de 0.4 tranche 1 (« rien n'est émis pour une clé
% homonyme d'un lemme », « K:alias/2 sur des clés ») sont ceux de la primitive remplacée : ils ne tiennent plus.
alias_en_config(NomA, NomB, [cfg(individu('k:ind_a', 'redaction:essai', [NomA])), cfg(individu('k:ind_b', 'redaction:essai', [NomB])),
                             ajoute_cfg(relation_individus(r_alias_essai, alias, 'k:ind_a', 'k:ind_b', 'redaction:essai')),
                             jug_ajoute(J)]) :-
    format(string(J), "~q.~n", [jugement(j_alias_essai, alias('k:ind_a', 'k:ind_b'), attestee, personne(relectrice_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'meme saint', [])]).
test(un_alias_est_emis_sur_les_identifiants_des_individus) :-
    alias_en_config('Hieronymus', 'Jérôme', Ms), lance(Ms, R), coherent(R), termes_k(R, Ts),
    verifie(R, ( member(alias_k('k:ind_a', 'k:ind_b', _, _, _), Ts) ), "alias_k sur les identifiants attendu"),
    verifie(R, ( charge_au_chargement(R.sortie), connaissances_k:alias('k:ind_a', 'k:ind_b'),
                 connaissances_k:cle_de_nom('Hieronymus', H), connaissances_k:cle_de_nom('Jérôme', Jr),
                 connaissances_k:designe(fr, H, 'k:ind_a'), connaissances_k:designe(en, Jr, 'k:ind_b'),
                 connaissances_k:fondement(alias('k:ind_a', 'k:ind_b'), attestee(_)),
                 \+ connaissances_k:alias(H, Jr), \+ connaissances_k:alias(Jr, H) ), "K:alias/2 sur les identifiants, jamais sur les clés").
test(une_cle_d_alias_homonyme_d_un_lemme_emet_l_alias_et_la_cle_est_rapportee_ambigue) :-
    % « machin » est un lemme de WOLF et de DBnary : la clé de l'individu « machin » est ambiguë au-delà des individus de K ; elle n'empêche plus l'alias
    alias_en_config('machin', 'Hieronymus', Ms), lance(Ms, R), coherent(R), termes_k(R, Ts),
    verifie(R, member(alias_k('k:ind_a', 'k:ind_b', _, _, _), Ts), "l'alias doit être émis malgré la clé ambiguë (§ 6 : sans plus filtrer par clé ambiguë)"),
    verifie(R, ( member(cle_ambigue_k('MACHIN', ['k:ind_a'], Causes), Ts), member(lemme(_), Causes) ), "la clé ambiguë doit être rapportée, avec sa cause").
test(une_distinction_documentaire_sur_une_cle_homonyme_d_un_lemme_est_emise_sur_les_identifiants) :-
    J = "jugement(j_dist_essai, distinction('k:ind_a', 'k:ind_b'), attestee, personne(relectrice_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'deux', []).\n",
    lance([cfg(individu('k:ind_a', 'redaction:essai', ['bidule'])), cfg(individu('k:ind_b', 'redaction:essai', ['Autrenom'])),
           ajoute_cfg(relation_individus(r_dist_essai, distinction, 'k:ind_a', 'k:ind_b', 'redaction:essai')), jug_ajoute(J)], R), coherent(R), termes_k(R, Ts),
    verifie(R, member(distincts_k('k:ind_a', 'k:ind_b', _, _, _), Ts), "distincts_k attendu sur les identifiants malgré la clé homonyme d'un lemme"),
    verifie(R, ( charge_au_chargement(R.sortie), connaissances_k:distincts('k:ind_a', 'k:ind_b', 'redaction:essai'),
                 connaissances_k:fondement(distincts('k:ind_a', 'k:ind_b', 'redaction:essai'), attestee(_)) ), "K:distincts/3 sur les identifiants").
% règle 6 : l'usage : un jugement d'un relecteur d'essai donne usage(tests)
test(un_jugement_d_un_relecteur_d_essai_donne_usage_tests) :-
    j_ligne(j_fixture, lexicalisation(wolf, '90000004-n/chose', 'wn30:90000004-n'), attestee, personne(fixture_a), relecture_de_test, [], J),
    lance([jug_ajoute(J)], R), coherent(R), termes_manifeste(R, Ms),
    verifie(R, manifeste_a_usage_tests(Ms), "usage(tests) absent du manifeste"),
    verifie(R, ( charge_au_chargement(R.sortie), connaissances_k:version(V), sub_atom(V, _, _, _, 'usage(tests)') ), "K:version/1 doit porter usage(tests)").
test(sans_relecteur_d_essai_pas_d_usage_tests) :-
    base_run(R), termes_manifeste(R, Ms), verifie(R, \+ manifeste_a_usage_tests(Ms), "usage(tests) à tort"),
    verifie(R, ( charge_au_chargement(R.sortie), connaissances_k:version(V), \+ sub_atom(V, _, _, _, 'usage(tests)') ), "usage(tests) à tort dans K:version/1").
% § 3.4, § 7.1 : un K sans aucune relation attestée (K0-d30, tout en proposée) se construit, sans violation, sans appui
test(un_k_tout_en_proposee_se_construit_sans_violation_ni_appui) :-
    lance([cfg(config(familles_editoriales, [])), jug("")], R), coherent(R),
    verifie(R, R.code =:= 0, "code 0 attendu : un K sans relation attestée n'est pas en faute (INV-E1)"),
    violations(R, Vs), fautes(Vs, Fs), verifie(R, Fs == [], fmt("aucune faute attendue, obtenu ~q", [Fs])),
    termes_k(R, Ts), verifie(R, \+ ( member(T, Ts), compound(T), functor(T, lexicalisation_k, _) ), "appui de lexicalisation sans relation attestée"),
    verifie(R, \+ ( member(inclusion_k(_, _, Regle, _, _), Ts), sub_atom(Regle, 0, _, _, 'regle:') ), "inclusion par règle de passage non attestée").


% ---- § 7.1, règle 2 (précision du 29/11) : « l'inventaire se calcule sur les ressources lues en entier, pas sur l'extrait » ----
% Les sens d'une clé comprennent (a) ses sens hors de l'extrait, (b) toute entrée de la ressource qui porte cette clé sans lexicalisation vers un
% concept de K (un sens ouvert, non attesté), (c) chaque sens d'une entrée compté pour lui-même.
% « chose » : un sens WOLF attesté + un sens DBnary (un seul, aligné et attesté) : inventaire entièrement attesté : visible
chose_complete([ajoute(db_onto, O), ajoute(db_enh, E), jug_ajoute(J)]) :- onto_chose(O), enh_chose(E), jug_db_chose(J).
retenu_sans_appui(R, Cle) :-
    termes_k(R, Ts), lex_de_cle(Ts, Cle, L), verifie(R, L == [], fmt("« ~w » ne doit avoir aucun sens visible, obtenu ~q", [Cle, L])),
    verifie(R, mot_retenu(Ts, Cle, _, _), fmt("« ~w » doit être un mot retenu", [Cle])).
% point 10 : retenu ; N lexicalisations attestées restent compilées (ici : WOLF et DBnary, deux relations attestées sur le même concept) ; le seul sens visible du K
% chargé est ce concept 190000004 (de fondement attestee) ; aucun exhaustif
retenu_avec_attestes(R, Cle, N) :-
    termes_k(R, Ts), lex_de_cle(Ts, Cle, L), verifie(R, length(L, N), fmt("« ~w » : ~w lexicalisations attestées attendues, obtenu ~q", [Cle, N, L])),
    verifie(R, mot_retenu(Ts, Cle, _, _), fmt("« ~w » doit être un mot retenu", [Cle])),
    verifie(R, ( charge_au_chargement(R.sortie), retenu_k_sens_certains(fr, Cle, Ns), Ns == [190000004],
                 connaissances_k:fondement(sens(fr, n, Cle, 190000004), attestee(_)) ),
            fmt("« ~w » : retenu/3, aucun exhaustif, pour seul sens visible 190000004 de fondement attestee", [Cle])).
visible(R, Cle, N) :- termes_k(R, Ts), lex_de_cle(Ts, Cle, L), verifie(R, length(L, N), fmt("« ~w » : ~w sens visibles attendus, obtenu ~q", [Cle, N, L])),
    verifie(R, \+ mot_retenu(Ts, Cle, _, _), fmt("« ~w » ne doit pas être retenu", [Cle])).
test(temoin_le_mot_dont_les_deux_ressources_sont_attestees_est_visible) :-
    chose_complete(Ms), lance(Ms, R), coherent(R), visible(R, chose, 2).
% (a) un sens hors de l'extrait : une ligne WOLF de même clé sur un synset hors du sous-arbre est un sens non attesté
test(un_sens_hors_de_l_extrait_rend_le_mot_retenu_qui_garde_ses_sens_attestes) :-
    chose_complete(Ms0), append(Ms0, [ajoute(wolf, "90000099-n\tfra:lemma\tchose\n")], Ms),
    lance(Ms, R), coherent(R), retenu_avec_attestes(R, chose, 2), termes_k(R, Ts),
    verifie(R, ( mot_retenu(Ts, chose, Att, Non), memberchk('wn30:90000004-n', Att), Non \== [] ), "sens attesté conservé, sens hors extrait non attesté").
test(une_ligne_hors_extrait_d_une_autre_cle_ne_change_pas_l_inventaire) :-
    chose_complete(Ms0), append(Ms0, [ajoute(wolf, "90000099-n\tfra:lemma\tautrechose\n")], Ms),
    lance(Ms, R), coherent(R), visible(R, chose, 2).
% (b) une entrée de même clé sans lexicalisation : un sens ouvert
test(une_entree_dbnary_sans_sens_aligne_est_un_sens_ouvert_invisible) :-
    chose_complete(Ms0),
    Autre = "\ndbn-fra:chose__nom__2 a ontolex:LexicalEntry, ontolex:Word ;\n    rdfs:label \"chose\"@fr ;\n    lexinfo:partOfSpeech lexinfo:noun ;\n    ontolex:sense dbn-fra:__ws_1_chose__nom__2 .\n",
    append(Ms0, [ajoute(db_onto, Autre)], Ms), lance(Ms, R), coherent(R), retenu_avec_attestes(R, chose, 2).
test(un_nom_propre_homographe_sans_lexicalisation_est_un_sens_ouvert_invisible) :-
    chose_complete(Ms0),
    Autre = "\ndbn-fra:Chose__nompr__1 a ontolex:LexicalEntry ;\n    rdfs:label \"Chose\"@fr ;\n    lexinfo:partOfSpeech lexinfo:properNoun ;\n    ontolex:sense dbn-fra:__ws_1_Chose__nompr__1 .\n",
    append(Ms0, [ajoute(db_onto, Autre)], Ms), lance(Ms, R), coherent(R), retenu_avec_attestes(R, chose, 2).
% (c) chaque sens d'une entrée compte pour lui-même : une entrée à deux sens, dont un seul est aligné
test(chaque_sens_d_une_entree_dbnary_compte_pour_lui_meme_et_seul_l_aligne_reste_visible) :-
    chose_complete(Ms0), append(Ms0, [remplace(db_onto, "ontolex:sense dbn-fra:__ws_1_chose__nom__1 .", "ontolex:sense dbn-fra:__ws_1_chose__nom__1, dbn-fra:__ws_2_chose__nom__1 .\n\ndbn-fra:__ws_2_chose__nom__1 a ontolex:LexicalSense .")], Ms),
    lance(Ms, R), coherent(R), retenu_avec_attestes(R, chose, 2).

% ---- § 7.1, règle 3 : « un postulat qui porte sur une clé retenue est retenu avec elle » (contre-revue N2) ----
postulat_sur(Mot, Id, [cfg(k_nomme(k_essai, [wordnet30, wolf, dbnary_fr, aat, redaction], [attestee], [postulat_a, postulat_b, Id], iconographie_fr, attestees_seules)),
                       ajoute_cfg(postulat(Id, 'enonce inventé c', 'justification inventée', 'ref-0', [cas_c], [contre_exemple_c])),
                       ajoute_cfg(config(relation_postulat, rp(Id, inclusion, [terme_c, Mot])))]).
test(un_postulat_sur_une_cle_retenue_est_retenu_avec_elle) :-
    % « trucmuche » est retenu (son seul sens est contesté) : le postulat terme_c ⊑ trucmuche ne doit pas devenir certain pendant que ses sens sont masqués
    postulat_sur(trucmuche, postulat_c, Ms), lance(Ms, R), coherent(R), termes_k(R, Ts),
    verifie(R, mot_retenu(Ts, trucmuche, _, _), "« trucmuche » doit être retenu"),
    verifie(R, \+ inclusion_du_postulat(Ts, postulat_c), "un postulat qui porte sur une clé retenue est compilé comme appui"),
    verifie(R, ( charge_au_chargement(R.sortie), \+ connaissances_k:inclus(terme_c, trucmuche), \+ connaissances_k:sous(terme_c, trucmuche) ), "le postulat est visible du noyau"),
    % les autres postulats complets restent visibles (règle 3 : pas un renforcement)
    verifie(R, ( connaissances_k:inclus(terme_a, terme_b), connaissances_k:inclus(terme_c, terme_a) ), "postulats voisins invisibles").
% INV-K3 (NOYAU_0_4.md, § 1.3) : en 0.4, la lexicalisation n'est plus un pas ; les atomes d'un postulat sont des NŒUDS, et un nœud ne peut pas être un mot qui a des sens
% dans une langue. Un postulat sur une clé visible (« chose » a un sens attesté) est donc une violation primaire INV-K3 (en 0.3, il était lié aux sens par le pas sens -> lemme).
test(un_postulat_sur_un_mot_qui_a_des_sens_viole_k3) :-
    chose_complete(Ms0), postulat_sur(chose, postulat_c, Ms1), append(Ms0, Ms1, Ms), lance(Ms, R),
    violations(R, Vs), verifie(R, ( R.code =:= 1, member(violation('INV-K3', primaire, chose, _), Vs) ), "INV-K3 attendu sur « chose »").
test(un_postulat_sur_une_cle_visible_sans_sens_dans_la_langue_reste_visible) :-
    % le postulat porte sur un atome qui n'est le mot d'aucune (langue, clé) visible : « terme_c » n'est pas un mot
    chose_complete(Ms0), postulat_sur(terme_d, postulat_c, Ms1), append(Ms0, Ms1, Ms), lance(Ms, R), coherent(R), termes_k(R, Ts),
    verifie(R, inclusion_du_postulat(Ts, postulat_c), "un postulat sur un nœud non lexical doit rester compilé"),
    verifie(R, ( charge_au_chargement(R.sortie), connaissances_k:inclus(terme_c, terme_d) ), "postulat invisible").

% ---- § 6.3 : « Le chargeur recalcule la vue du noyau » : une altération à empreintes recalculées est refusée (contre-revue N3) ----
mut_retirer_retenu_et_rendre_visible(Ts0, Ts) :-             % « machin » est retenu : on retire le mot retenu et on rend visible sa lexicalisation attestée
    selectchk(mot_retenu_k(_, n, machin, _, _), Ts0, Ts1),
    member(relation(Rel, lexicalisation, [e(wolf, _, '90000002-n/machin'), C], _, _, P), Ts1), !,
    nouvel_appui(Ts1, Rel, C, P, machin, machin, Nv), Ts = [Nv|Ts1].
mut_cle_forgee(Ts0, Ts) :-                                   % une clé qui n'est celle d'aucune entrée de la relation citée
    member(relation(Rel, lexicalisation, [e(wolf, _, '90000004-n/chose'), C], _, _, P), Ts0), !,
    nouvel_appui(Ts0, Rel, C, P, brebiette, brebiette, Nv), Ts = [Nv|Ts0].
mut_visible_rendu_retenu(Ts0, Ts) :-                         % « chose » est visible : on retire son appui et on le déclare retenu
    member(T, Ts0), compound(T), functor(T, lexicalisation_k, _), arg(3, T, chose), !, selectchk(T, Ts0, Ts1),
    Ts = [mot_retenu_k(en, n, chose, ['wn30:90000004-n'], []) |Ts1].
mut_appui_retire_sans_retenu(Ts0, Ts) :-
    member(T, Ts0), compound(T), functor(T, lexicalisation_k, _), arg(3, T, chose), !, selectchk(T, Ts0, Ts).
mut_alias_cles_forgees(Ts0, Ts) :-
    member(alias_k(_, _, Src, Rel, P), Ts0), !, selectchk(alias_k(_, _, Src, Rel, P), Ts0, Ts1), Ts = [alias_k('PARIS', 'HIERONYMUS', Src, Rel, P)|Ts1].
mut_alias_sur_cle_ambigue(Ts0, Ts) :-                        % individu « machin » : clé ambiguë, aucun alias émis ; on en forge un et on retire le signalement d'ambiguïté
    member(relation(Rel, alias, _, _, _, P), Ts0), !,
    exclude([T]>>( compound(T), functor(T, cle_ambigue_k, _) ), Ts0, Ts1),
    Ts = [alias_k('MACHIN', 'HIERONYMUS', 'redaction:essai', Rel, P)|Ts1].
test(un_mot_retenu_retire_et_rendu_visible_est_refuse_au_chargement) :-
    lance([ajoute(wolf, "90000003-n\tfra:lemma\tmachin\n")], R), coherent(R),
    alterer(R, mut_retirer_retenu_et_rendre_visible, D), verifie(R, refuse_au_chargement(D), "mot retenu retiré et rendu visible : chargé").
test(une_cle_forgee_est_refusee_au_chargement) :-
    base_run(R), alterer(R, mut_cle_forgee, D), verifie(R, refuse_au_chargement(D), "clé forgée chargée").
test(un_mot_visible_rendu_retenu_est_refuse_au_chargement) :-
    base_run(R), alterer(R, mut_visible_rendu_retenu, D), verifie(R, refuse_au_chargement(D), "mot visible déclaré retenu : chargé").
test(un_appui_retire_sans_mot_retenu_est_refuse_au_chargement) :-
    base_run(R), alterer(R, mut_appui_retire_sans_retenu, D), verifie(R, refuse_au_chargement(D), "appui retiré : chargé").
test(un_alias_aux_cles_forgees_est_refuse_au_chargement) :-
    alias_en_config('Hieronymus', 'Jérôme', Ms), lance(Ms, R), coherent(R), alterer(R, mut_alias_cles_forgees, D),
    verifie(R, refuse_au_chargement(D), "alias forgé chargé").
test(un_alias_sur_une_cle_ambigue_forge_est_refuse_au_chargement) :-
    alias_en_config('machin', 'Hieronymus', Ms), lance(Ms, R), coherent(R), alterer(R, mut_alias_sur_cle_ambigue, D),
    verifie(R, refuse_au_chargement(D), "alias sur clé ambiguë, signalement retiré : chargé").
test(le_k_recopie_sans_alteration_est_charge_apres_recalcul_de_la_vue) :-
    alias_en_config('Hieronymus', 'Jérôme', Ms), lance(Ms, R), coherent(R), alterer(R, identite_termes, D), verifie(R, charge_au_chargement(D), "K recopié refusé à tort").

:- end_tests(k_mode_attestees_seules).

% ---------------------------------------------------------------------------------------------------------------------
% § 7 (B7, B6) : les instances et le domaine de la règle de passage
% ---------------------------------------------------------------------------------------------------------------------
instance_wn([ajoute(wn, "90000005 03 n 01 instancia 0 001 @i 90000004 n 0000 | instance inventee\n"),
             cfg(config(wordnet_graines, [glorp, quibble, instancia]))]).

:- begin_tests(k_instances_et_domaine).

% « @i » est accepté (jamais une erreur de lecture), c'est une relation d'espèce instance, jamais une inclusion
test(l_instance_est_acceptee_et_n_est_jamais_une_inclusion) :-
    instance_wn(Ms), lance(Ms, R), coherent(R), verifie(R, R.code =:= 0, "code 0 attendu : « @i » est accepté"),
    termes_k(R, Ts),
    verifie(R, member(relation(_, instance, ['wn30:90000005-n', 'wn30:90000004-n'|_], _, _, _), Ts), "relation d'instance absente de k.pl"),
    verifie(R, \+ ( member(inclusion_k(A, B, _, _, _), Ts), ( A == 'wn30:90000005-n' ; B == 'wn30:90000005-n' ) ), "une instance est devenue une inclusion"),
    verifie(R, \+ ( member(relation(_, hyperonymie, ['wn30:90000005-n'|_], _, _, _), Ts) ), "une instance est lue comme une hyperonymie"),
    % le reste de l'hyperonymie nominale passe toujours
    verifie(R, member(inclusion_k('wn30:90000003-n', 'wn30:90000002-n', _, _, _), Ts), "l'hyperonymie nominale doit passer en inclusion").
test(le_noyau_ne_voit_pas_l_instance_comme_une_inclusion) :-
    instance_wn(Ms), lance(Ms, R), verifie(R, charge_au_chargement(R.sortie), "chargement"),
    verifie(R, \+ connaissances_k:inclus(190000005, 190000004), "inclus/2 voit une instance"),
    verifie(R, connaissances_k:inclus(190000003, 190000002), "l'hyperonymie nominale n'est plus une inclusion").
% une règle de passage déclarée pour l'espèce instance, même attestée, reste hors de son domaine (« hors instances »)
test(une_regle_de_passage_des_instances_n_emet_aucune_inclusion) :-
    instance_wn(Ms0),
    J = "jugement(j_regle_inst, regle('regle:instances_vers_inclusion'), attestee, personne(relectrice_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'regle essai', []).\n",
    append(Ms0, [ajoute_cfg(regle_passage('regle:instances_vers_inclusion', '0.1', 'les instances valent inclusion', 'justification de l essai', instance, inclusion, [contre_exemple_a])),
                 jug_ajoute(J)], Ms),
    lance(Ms, R), termes_k(R, Ts),
    verifie(R, \+ ( member(inclusion_k(A, B, _, _, _), Ts), ( A == 'wn30:90000005-n' ; B == 'wn30:90000005-n' ) ), "règle hors domaine appliquée à une instance").
% le domaine d'une règle : une règle de passage non attestée n'est appliquée à rien, même dans son domaine
test(une_regle_de_passage_non_attestee_n_est_appliquee_a_rien) :-
    base_contenu('jugements.pl', J0), retirer_ligne("jugement(j_regle,", J0, J),
    lance([jug(J)], R), coherent(R), termes_k(R, Ts),
    verifie(R, \+ ( member(inclusion_k(_, _, Regle, _, _), Ts), sub_atom(Regle, 0, _, _, 'regle:') ), "inclusion par une règle non attestée"),
    verifie(R, member(relation(_, hyperonymie, _, _, _, _), Ts), "l'hyperonymie lue doit rester dans K, sans passage").

:- end_tests(k_instances_et_domaine).

% ---------------------------------------------------------------------------------------------------------------------
% NOYAU 0.4, tranche 1 : l'interface sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2 ; les deux modes ; l'exhaustivité
% ---------------------------------------------------------------------------------------------------------------------
k_nomme_mode(Mode, cfg(k_nomme(k_essai, [wordnet30, wolf, dbnary_fr, aat, redaction], [attestee], [postulat_a, postulat_b], iconographie_fr, Mode))).
en_mode(Mode, Ms0, [M|Ms0]) :- k_nomme_mode(Mode, M).
% les sens qui comptent d'un mot : une lexicalisation WOLF de plus, hors de l'extrait, est un sens ouvert (WOLF lu en entier)
onto_chose("\ndbn-fra:chose__nom__1 a ontolex:LexicalEntry, ontolex:Word ;\n    rdfs:label \"chose\"@fr ;\n    lexinfo:partOfSpeech lexinfo:noun ;\n    ontolex:sense dbn-fra:__ws_1_chose__nom__1 .\n\ndbn-fra:__ws_1_chose__nom__1 a ontolex:LexicalSense .\n\ndbn-fra:__tr_eng_1_chose__nom__1 a dbnary:Translation ;\n    dbnary:isTranslationOf dbn-fra:chose__nom__1 ;\n    dbnary:targetLanguage lexvo:eng ;\n    dbnary:writtenForm \"quibble\"@en .\n").
enh_chose("\ndbn-fra:__tr_eng_1_chose__nom__1 dbnary:isTranslationOf dbn-fra:__ws_1_chose__nom__1 .\n").
jug_db_chose(J) :-
    format(string(J), "~q.~n", [jugement(j_db_chose, lexicalisation(dbnary_fr, 'http://kaiko.getalp.org/dbnary/fra/chose__nom__1', 'wn30:90000004-n'), attestee, personne(relectrice_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'meme sens que WOLF', [])]).
chose_hors_extrait([ajoute(db_onto, O), ajoute(db_enh, E), jug_ajoute(J), ajoute(wolf, "90000099-n\tfra:lemma\tchose\n")]) :- onto_chose(O), enh_chose(E), jug_db_chose(J).
fondements_de(Mot, Fs) :- findall(S-F, ( connaissances_k:sens(fr, n, Mot, S), connaissances_k:fondement(sens(fr, n, Mot, S), F) ), Fs).
exh_rel(Liste, Statut, Mods) :-
    j_ligne(j_exh, exhaustivite(fr, n, chose), Statut, personne(relectrice_a), relecture_de_test, [], J),
    Mods = [ajoute_cfg(config(relation_exhaustivite, rx(rx_chose, fr, n, chose, Liste))), jug_ajoute(J)].

% un mutant : un fait de sens sans fondement, ou à deux fondements, est refusé au chargement (INV-K1)
mut_fondement_retire(Ts0, Ts) :- member(T, Ts0), T = fondement_k(sens(_, _, _, _), _), !, selectchk(T, Ts0, Ts).
mut_fondement_double(Ts0, Ts) :-
    member(T, Ts0), T = fondement_k(sens(L, C, K, N), _), !,
    Ts = [fondement_k(sens(L, C, K, N), postulat(forge, prov_k([], [])))|Ts0].
:- begin_tests(k_noyau_04).

% complet : un sens ouvert est le nœud ouvert(Id), visible, sans aucun pas, d'un fondement hypothétique ; le sens attesté garde un fondement attestee
test(complet_un_sens_ouvert_est_un_noeud_sans_pas) :-
    chose_hors_extrait(Ms0), en_mode(complet, Ms0, Ms), lance(Ms, R), coherent(R),
    verifie(R, ( charge_au_chargement(R.sortie), connaissances_k:mode(complet), connaissances_k:sens(fr, n, chose, ouvert(Id)),
                 connaissances_k:concept(ouvert(Id)), \+ connaissances_k:sous(ouvert(Id), _), \+ connaissances_k:inclus(ouvert(Id), _),
                 connaissances_k:fondement(sens(fr, n, chose, ouvert(Id)), hypothese(connaissance_non_attestee, _, conditions(fr, iconographie_fr))),
                 connaissances_k:sens(fr, n, chose, 190000004),
                 connaissances_k:fondement(sens(fr, n, chose, 190000004), attestee(_)) ), "sens ouvert ou fondement inattendu"),
    termes_k(R, Ts), verifie(R, \+ member(mot_retenu_k(_, _, _, _, _), Ts), "le mode complet ne retient aucun mot").
% attestees_seules : le même mot est retenu (par langue), il garde ses sens attestés et aucun sens ouvert, aucune hypothèse de connaissance (point 10)
test(attestees_seules_un_sens_ouvert_retient_le_mot_et_aucune_hypothese) :-
    chose_hors_extrait(Ms0), en_mode(attestees_seules, Ms0, Ms), lance(Ms, R), coherent(R), termes_k(R, Ts),
    verifie(R, ( mot_retenu(Ts, fr, chose, Att, Non), memberchk('wn30:90000004-n', Att), Non \== [] ), "« chose » (fr) doit être retenu"),
    verifie(R, \+ ( member(fondement_k(_, hypothese(_, _, _)), Ts) ), "hypothèse de connaissance en mode attestees_seules"),
    verifie(R, \+ member(ouvert_k(_, _, _, _, _, _), Ts), "sens ouvert visible en mode attestees_seules"),
    verifie(R, ( charge_au_chargement(R.sortie), retenu_k_sens_certains(fr, chose, Ns), memberchk(190000004, Ns),
                 connaissances_k:fondement(sens(fr, n, chose, 190000004), attestee(_)), \+ ( member(S, Ns), S = ouvert(_) ) ),
            "« chose » : retenu/3, aucun exhaustif, sens attesté 190000004 visible (fondement attestee), aucun sens ouvert ni incertain").
% complet : une lexicalisation proposée est un fait visible de fondement connaissance_non_attestee ; attestees_seules la cache
test(complet_une_lexicalisation_proposee_est_visible_avec_son_fondement) :-
    en_mode(complet, [ajoute(wolf, "90000003-n\tfra:lemma\tchose\n")], Ms), lance(Ms, R), coherent(R),
    verifie(R, ( charge_au_chargement(R.sortie), fondements_de(chose, Fs),
                 memberchk(190000003-hypothese(connaissance_non_attestee, _, conditions(fr, iconographie_fr)), Fs),
                 memberchk(190000004-attestee(_), Fs), length(Fs, 2) ), "fondements de « chose » (complet) inattendus").
% INV-K1 : exactement un fondement par fait visible ; sens/4 ne rend jamais le mot lui-même, sous = inclus, aucune lexicalisation dans sous/2
test(k1_k2_un_seul_fondement_par_fait_et_la_lexicalisation_n_est_pas_un_pas) :-
    en_mode(complet, [ajoute(wolf, "90000003-n\tfra:lemma\tchose\n")], Ms), lance(Ms, R), coherent(R),
    verifie(R, ( charge_au_chargement(R.sortie),
                 forall(connaissances_k:sens(fr, n, chose, N), ( findall(F, connaissances_k:fondement(sens(fr, n, chose, N), F), [_]) )),
                 \+ connaissances_k:sens(fr, n, chose, chose),
                 forall(connaissances_k:inclus(A, B), ( connaissances_k:sous(A, B), findall(F, connaissances_k:fondement(inclus(A, B), F), [_]) )),
                 \+ ( connaissances_k:sous(S, W), atom(W), connaissances_k:sens(_, _, W, S) ) ), "interface incohérente").
% l'exhaustivité : une relation attestée sur un inventaire conforme rend exhaustif(sens(fr, n, chose)) de fondement attestee
test(exhaustivite_attestee_sur_un_inventaire_conforme) :-
    exh_rel(['wn30:90000004-n'], attestee, Mods), lance(Mods, R), coherent(R),
    verifie(R, ( charge_au_chargement(R.sortie), connaissances_k:exhaustif(sens(fr, n, chose)),
                 connaissances_k:fondement(exhaustif(sens(fr, n, chose)), attestee(_)) ), "exhaustif attesté attendu"),
    verifie(R, \+ ( connaissances_k:exhaustif(sens(fr, n, machin)) ), "aucun exhaustif sans déclaration").
% sans déclaration : aucun exhaustif (jamais l'importation d'une ressource)
test(aucun_exhaustif_sans_declaration) :-
    base_run(R), verifie(R, ( charge_au_chargement(R.sortie), \+ connaissances_k:exhaustif(_) ), "exhaustif sans source déclarée").
% INV-X2 : une liste déclarée qui diffère de l'inventaire n'est pas compilée, et la violation est rapportée
test(x2_une_liste_declaree_differente_n_est_pas_compilee) :-
    exh_rel(['wn30:90000004-n', 'wn30:90000077-n'], attestee, Mods), lance(Mods, R),
    violations(R, Vs), verifie(R, ( R.code =:= 1, member(violation('INV-X2', primaire, _, _), Vs) ), "INV-X2 attendu"),
    termes_k(R, Ts), verifie(R, \+ member(exhaustif_k(_, _, _, _), Ts), "exhaustif compilé malgré une liste fausse").
% une exhaustivité seulement proposée : hypothèse en mode complet, absente en mode attestees_seules
test(exhaustivite_proposee_complet_hypothese_attestees_seules_absente) :-
    j_ligne(j_exh_p, exhaustivite(fr, n, chose), proposee, personne(relectrice_a), relecture_de_test, [], J),
    Ms0 = [ajoute_cfg(config(relation_exhaustivite, rx(rx_chose, fr, n, chose, ['wn30:90000004-n']))), jug_ajoute(J)],
    en_mode(complet, Ms0, Mc), lance(Mc, Rc), coherent(Rc),
    verifie(Rc, ( charge_au_chargement(Rc.sortie), connaissances_k:exhaustif(sens(fr, n, chose)),
                  connaissances_k:fondement(exhaustif(sens(fr, n, chose)), hypothese(connaissance_non_attestee, _, conditions(fr, _))) ), "exhaustif hypothétique attendu"),
    en_mode(attestees_seules, Ms0, Ma), lance(Ma, Ra), coherent(Ra),
    verifie(Ra, ( charge_au_chargement(Ra.sortie), \+ connaissances_k:exhaustif(sens(fr, n, chose)) ), "exhaustif hypothétique visible en attestees_seules").
% INV-X1 : une exhaustivité attestée sur un inventaire qui a un membre non attesté est une violation
test(x1_une_exhaustivite_attestee_sur_un_membre_non_atteste) :-
    exh_rel(['wn30:90000003-n', 'wn30:90000004-n'], attestee, Mods0),
    en_mode(complet, [ajoute(wolf, "90000003-n\tfra:lemma\tchose\n")|Mods0], Mods), lance(Mods, R),
    violations(R, Vs), verifie(R, ( R.code =:= 1, member(violation('INV-X1', primaire, _, _), Vs) ), "INV-X1 attendu").
test(k1_un_fondement_retire_ou_double_est_refuse_au_chargement) :-
    base_run(R), alterer(R, mut_fondement_retire, D), verifie(R, refuse_au_chargement(D), "fait sans fondement chargé"),
    alterer(R, mut_fondement_double, D2), verifie(R, refuse_au_chargement(D2), "fait à deux fondements chargé").
:- end_tests(k_noyau_04).

% ---------------------------------------------------------------------------------------------------------------------
% GÉNÉRATIF : des lemmes tirés au hasard (graine fixe, ou OEDIPAMAAS_GRAINE_K)
% ---------------------------------------------------------------------------------------------------------------------
graine(S) :- ( getenv('OEDIPAMAAS_GRAINE_K', A), atom_number(A, S0) -> S = S0 ; S = 20261129 ).
iterations(N) :- ( getenv('OEDIPAMAAS_K_CAS', A), atom_number(A, N0) -> N = N0 ; N = 5 ).

% lettres minuscules sans repliement problématique (ni « ß », ni majuscules, ni signes combinants), et des signes qui sont
% des séparateurs dans d'autres formats
alphabet_lettres([a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,t,u,v,w,x,y,z, 'é','è','ô','ñ','ü','α','β','漢','😀']).
alphabet_signes([',','|',':',';','"','\\','\'','(',')','-','_','%']).

lemme_au_hasard(L) :-
    alphabet_lettres(Ls), alphabet_signes(Ss), random_between(2, 7, N), N1 is N - 1,
    random_member(Premier, Ls), length(Cs, N1), maplist(tirer(Ls, Ss), Cs),
    atomic_list_concat([Premier|Cs], A), atom_string(A, L).
tirer(Ls, Ss, C) :- random_between(1, 100, D), ( D =< 20 -> random_member(C, Ss) ; random_member(C, Ls) ).
lemmes_au_hasard(N, Ls) :- length(Ls0, N), maplist(lemme_au_hasard, Ls0), sort(Ls0, S), length(S, N), \+ memberchk("machin", S), Ls = Ls0.

wolf_avec(Ls, Texte) :-
    wolf_entete(H),
    findall(Ligne, ( nth0(I, Ls, L), Syn is 90000002 + (I mod 3), format(string(Ligne), "~w-n\tfra:lemma\t~w\n", [Syn, L]) ), Lignes),
    atomics_to_string([H, "90000002-n\tfra:lemma\tmachin\n"|Lignes], Texte).
wolf_entete("# wolf\tfra\thttps://example.invalid/synthetique\tCeCILL-C\n").
atomics_to_string(L, S) :- atomic_list_concat(L, A), atom_string(A, S).

:- begin_tests(k_generatif).

% propriété 1 : des lemmes quelconques (sans collision, sans contrôle, sans espace) donnent un K sain, et chaque forme d'origine
% est gardée telle quelle, une seule fois, dans une entrée de k.pl
test(lemmes_au_hasard_sains_et_formes_gardees) :-
    graine(S), iterations(N), set_random(seed(S)),
    forall(between(1, N, I),
           (   random_between(3, 6, Nb), repeat, lemmes_au_hasard(Nb, Ls), !, wolf_avec(Ls, Tab),
               (   propriete_sain(Tab, Ls) -> true
               ;   format(user_error, "propriété violée (graine ~w, itération ~w) sur ~q~n", [S, I, Ls]), fail ) )).
propriete_sain(Tab, Ls) :-
    jugements_sans_wolf(J), scenario_sain(S0), appliquer([fichier(wolf, Tab), jug(J)], S0, S1), lancer(S1, Rn), coherent(Rn), Rn.code =:= 0,
    termes_k(Rn, Ts), forall(member(L, Ls), ( formes(Ts, wolf, L, Es), Es = [_] )).

% propriété 2 (métamorphique) : ajouter un doublon exact d'une ligne ajoute le signalement INV-ID3 et ne change rien d'autre
test(doublon_exact_ajoute_id3_seulement) :-
    graine(S), iterations(N), set_random(seed(S)),
    forall(between(1, N, I),
           (   random_between(3, 5, Nb), repeat, lemmes_au_hasard(Nb, Ls), !, wolf_avec(Ls, Tab), Ls = [L0|_],
               format(string(Dup), "90000002-n\tfra:lemma\t~w\n", [L0]), string_concat(Tab, Dup, Tab2),
               (   propriete_doublon(Tab, Tab2) -> true
               ;   format(user_error, "propriété violée (graine ~w, itération ~w) sur ~q~n", [S, I, Ls]), fail ) )).
propriete_doublon(Tab, Tab2) :-
    jugements_sans_wolf(J), scenario_sain(S0), appliquer([fichier(wolf, Tab), jug(J)], S0, S1), appliquer([fichier(wolf, Tab2), jug(J)], S0, S2),
    lancer(S1, R1), coherent(R1), R1.code =:= 0,
    lancer(S2, R2), coherent(R2), R2.code =:= 0, violations(R2, Vs), fautes(Vs, Fs), Fs == [], signalements(Vs, Sg), Sg == ['INV-ID3'].

% propriété 3 (métamorphique) : ajouter une variante de casse d'un lemme du même synset ajoute INV-N1
test(variante_de_casse_ajoute_n1) :-
    graine(S), iterations(N), set_random(seed(S)),
    forall(between(1, N, I),
           (   random_member(Mot, ["tulipe", "château", "épée", "ordinateur", "qwerty", "œuf"]), string_upper(Mot, Maj),
               format(string(L1), "90000001-n\tfra:lemma\t~w\n90000001-n\tfra:lemma\t~w\n", [Mot, Maj]),
               (   propriete_casse(L1) -> true
               ;   format(user_error, "propriété violée (graine ~w, itération ~w) sur ~q~n", [S, I, Mot]), fail ) )).
propriete_casse(Lignes) :-
    lance([ajoute(wolf, Lignes)], R), coherent(R), R.code =:= 0, violations(R, Vs), memberchk(violation('INV-N1', signalement, _, _), Vs).

% propriété 4 : l'ordre des lignes ne change pas l'ensemble des règles violées
test(ordre_des_lignes_sans_effet_sur_les_violations) :-
    graine(S), iterations(N), set_random(seed(S)),
    forall(between(1, N, I),
           (   Extra = ["90000004-n\tfra:lemma\tChose\n", "90000003-n\tfra:lemma\ta\u0085b\n", "90000004-n\tfra:lemma\t \n", "90000004-n\tfra:lemma\tchose\n"],
               random_permutation(Extra, P1), random_permutation(Extra, P2), atomics_to_string(P1, T1), atomics_to_string(P2, T2),
               lance([ajoute(wolf, T1)], R1), lance([ajoute(wolf, T2)], R2),
               coherent(R1), coherent(R2), violations(R1, V1), violations(R2, V2), regles(V1, Ra), regles(V2, Rb),
               (   Ra == Rb -> true
               ;   format(user_error, "propriété violée (graine ~w, itération ~w) : ~q contre ~q~n", [S, I, Ra, Rb]), fail ) )).

% propriété 5 : la forme d'origine est conservée octet pour octet, quelle que soit la forme (même avec des contrôles)
test(forme_d_origine_conservee_pour_des_formes_quelconques) :-
    graine(S), iterations(N), set_random(seed(S)),
    forall(between(1, N, I),
           (   lemme_au_hasard(L0), random_member(Ctrl, ["\u0085", "\u009C", "\u0007", "\u2028", "\u00A0", ""]),
               string_concat("a", Ctrl, L1), string_concat(L1, L0, L),
               format(string(Ligne), "90000004-n\tfra:lemma\t~w\n", [L]),
               (   propriete_forme(Ligne, L) -> true
               ;   format(user_error, "propriété violée (graine ~w, itération ~w) sur ~q~n", [S, I, L]), fail ) )).
propriete_forme(Ligne, L) :-
    lance([ajoute(wolf, Ligne)], R), coherent(R), termes_k(R, Ts), formes(Ts, wolf, L, Es), Es = [_].

:- end_tests(k_generatif).
