/*  Tests d'implémentation des outils d'archivage des campagnes (outils/archives/, docs/ARCHIVAGE_CAMPAGNES.md) : dossiers
    synthétiques dans un répertoire temporaire, sans donnée du projet. Couvre la réussite, chaque refus (aucune écriture
    à moitié), l'altération d'un octet (en clair et dans une archive), le déterminisme (mêmes octets à chaque exécution,
    quels que soient les dates et les droits des sources), la découpe des archives, la liste d'empreintes interdites, les
    codes de sortie des deux scripts. Les tests d'après la spécification sont ailleurs (fichiers *_spec.pl).  */
:- use_module('../../outils/archives/archives_commun').
:- use_module('../../outils/archives/archives_construction').
:- use_module('../../outils/archives/archives_verification').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(process)).
:- use_module(library(json)).
:- encoding(utf8).

% ---------------------------------------------------------------------------------------------------------------------
% l'atelier : un dossier temporaire avec src/ (les sources synthétiques), desc.pl, et out/ (la sortie, absente au départ)
% ---------------------------------------------------------------------------------------------------------------------

p(Dir, Rel, F) :- directory_file_path(Dir, Rel, F).

creer_bac(Bac) :-
    tmp_file(archives_impl, Bac), make_directory(Bac),
    p(Bac, src, Src), make_directory(Src),
    ecrire(Src, 'pop/unites.txt', "unite_a\nunite_b\n"),
    ecrire(Src, 'ech/tirage.txt', "unite_b\n"),
    ecrire(Src, 'consignes/guide.md', "# Guide\nAnnoter.\n"),
    ecrire(Src, 'ann/annotateur_1.jsonl', "{\"u\":\"unite_b\"}\n"),
    ecrire(Src, 'res/sorties.jsonl', "{\"s\":1}\n"),
    ecrire(Src, 'mes/chiffres.json', "{\"n\":1}\n"),
    ecrire(Src, 'scr/calcul.pl', "calcul.\n"),
    ecrire(Src, 'tiers/article.pdf', "%PDF tiers"),
    ecrire_octets(Src, 'gros/sorties_brutes.bin', 2097153, 0'x).       % un octet de plus que le seuil

nettoyer_bac(Bac) :- ( exists_directory(Bac) -> delete_directory_and_contents(Bac) ; true ).

ecrire(Dir, Rel, Texte) :-
    p(Dir, Rel, F), file_directory_name(F, D), make_directory_path(D),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), write(S, Texte), close(S)).

ecrire_octets(Dir, Rel, N, Octet) :-
    p(Dir, Rel, F), file_directory_name(F, D), make_directory_path(D),
    setup_call_cleanup(open(F, write, S, [type(binary)]),
                       forall(between(1, N, I), ( B is (Octet + I // 4096) mod 256, put_byte(S, B) )), close(S)).

src(Bac, S) :- p(Bac, src, S).
out(Bac, O) :- p(Bac, out, O).
desc(Bac, D) :- p(Bac, 'desc.pl', D).

% description_base(-Termes) : une description complète et valide du bac
description_base([ identifiant(essai_1), date('2026-12-16'), objet("Essai synthétique"),
                   protocole('docs/PROTOCOLE.md', '0123456789abcdef0123456789abcdef01234567'),
                   moteur('abcdefabcdefabcdefabcdefabcdefabcdefabcd', ['DELAI'=30, 'BUDGET'="5"], main),
                   ressource('Iconclass', '2025', 'aaaa', 'CC0', true),
                   ressource('DBnary', '2025', 'bbbb', 'CC BY-SA', false("regénérer")),
                   fichier('pop/unites.txt', population, 'CC0'),
                   fichier('ech/tirage.txt', echantillon, 'CC0'),
                   fichier('consignes/guide.md', consignes, 'CC0'),
                   fichier('ann/annotateur_1.jsonl', annotations, 'CC0'),
                   fichier('res/sorties.jsonl', resultats_bruts, 'CC0'),
                   fichier('gros/sorties_brutes.bin', resultats_bruts, 'CC0'),
                   fichier('mes/chiffres.json', mesures, 'CC0'),
                   fichier('scr/calcul.pl', scripts, 'CC0'),
                   sans_objet(adjudications, "aucun désaccord"),
                   exclu('tiers/article.pdf', "PDF tiers", "à télécharger chez l'éditeur") ]).

ecrire_description(Bac, Termes) :-
    desc(Bac, F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                       forall(member(T, Termes), format(S, "~q.~n", [T])), close(S)).

% archiver(+Bac, +Termes, +Options) : écrit la description et construit out/
archiver(Bac, Termes, Opts) :-
    ecrire_description(Bac, Termes),
    desc(Bac, D), src(Bac, S), out(Bac, O),
    archiver_campagne(D, S, O, Opts).

archiver_base(Bac) :- description_base(Ts), archiver(Bac, Ts, []).

ecarts(Bac, Es) :- out(Bac, O), verifier_dossier(O, [], Es).
codes(Es, Cs) :- findall(C, member(ecart(C, _), Es), Cs0), sort(Cs0, Cs).

% refus(+Bac, +Termes, -Detail) : l'archivage est refusé ; le bac n'a gagné aucun fichier (rien d'écrit à moitié)
refus(Bac, Termes, Detail) :-
    directory_files(Bac, Avant0), msort(Avant0, Avant),
    catch(( archiver(Bac, Termes, []), Detail = reussi ), archivage_refuse(Detail), true),
    Detail \== reussi,
    directory_files(Bac, Apres0), msort(Apres0, Apres),
    exclude(==('desc.pl'), Apres, Apres1), exclude(==('desc.pl'), Avant, Avant1),
    assertion(Apres1 == Avant1).

avec(Ts0, Ajout, Ts) :- append(Ts0, Ajout, Ts).
sans(Ts0, Motif, Ts) :- exclude(==(Motif), Ts0, Ts), Ts0 \== Ts.

alterer_octet(Fichier, Pos) :-
    setup_call_cleanup(open(Fichier, read, R, [type(binary)]),
                       ( seek(R, Pos, bof, _), get_byte(R, B0) ), close(R)),
    B is (B0 + 1) mod 256,
    setup_call_cleanup(open(Fichier, update, S, [type(binary)]),
                       ( seek(S, Pos, bof, _), put_byte(S, B) ), close(S)).

manifeste_fichier(Bac, M) :- out(Bac, O), p(O, 'CAMPAGNE.json', M).
manifeste_remplacer(Bac, Ancien, Nouveau) :-
    manifeste_fichier(Bac, M),
    read_file_to_string(M, T, [encoding(utf8)]),
    (   sub_string(T, Av, _, Ap, Ancien) -> true ; throw(motif_absent(Ancien)) ),
    sub_string(T, 0, Av, _, Debut), sub_string(T, _, Ap, 0, Fin),
    string_concat(Debut, Nouveau, T1), string_concat(T1, Fin, T2),
    setup_call_cleanup(open(M, write, S, [encoding(utf8)]), write(S, T2), close(S)).

manifeste_dict(Bac, D) :-
    manifeste_fichier(Bac, M),
    setup_call_cleanup(open(M, read, S, [encoding(utf8)]), json_read_dict(S, D), close(S)).

% arbre(+Dossier, -Paires) : Chemin-SHA-256 de tous les fichiers, triés
arbre(Dir, Ps) :- arbre_(Dir, "", Ps0), msort(Ps0, Ps).
arbre_(Dir, Pre, Ps) :-
    directory_files(Dir, Ns0), exclude([N]>>memberchk(N, ['.', '..']), Ns0, Ns),
    findall(P, ( member(N, Ns), p(Dir, N, F), format(string(Rel), "~w~w", [Pre, N]),
                 (   exists_directory(F) -> format(string(Pre2), "~w/", [Rel]), arbre_(F, Pre2, P0), member(P, P0)
                 ;   sha256_fichier(F, H), P = Rel-H ) ), Ps).

lancer_cli(Script, Args, Code, Sortie, Erreur) :-
    atomic_list_concat(['../../outils/archives/', Script], S),
    process_create(path(swipl), [S, '--'|Args],
                   [ stdout(pipe(O)), stderr(pipe(E)), process(P), environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8']) ]),
    read_string(O, _, Sortie), read_string(E, _, Erreur), close(O), close(E),
    process_wait(P, exit(Code)).

message_texte(Terme, Txt) :-
    once(prolog:message(Terme, Lignes, [])),
    foldl([L, A0, A]>>( ( L = (F-Args) -> format(string(S), F, Args) ; L == nl -> S = "\n" ; format(string(S), "~w", [L]) ),
                         string_concat(A0, S, A) ), Lignes, "", Txt).

:- begin_tests(archives_impl).

% ---------------------------------------------------------------------------------------------------------------------
% la réussite
% ---------------------------------------------------------------------------------------------------------------------

test(reussite_complete_et_verifiee, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    archiver_base(Bac),
    ecarts(Bac, Es), assertion(Es == []),
    out(Bac, O),
    p(O, 'CAMPAGNE.json', M), assertion(exists_file(M)),
    p(O, 'population/pop/unites.txt', F), assertion(exists_file(F)),
    p(O, 'resultats_bruts.tar.xz', A), assertion(exists_file(A)),
    p(O, 'resultats_bruts/gros/sorties_brutes.bin', Gros), assertion(\+ exists_file(Gros)),
    p(O, 'tiers/article.pdf', Pdf), assertion(\+ exists_file(Pdf)),
    arbre(O, Arbre), pairs_keys(Arbre, Chemins),
    assertion(\+ ( member(C, Chemins), sub_string(C, _, _, _, "article") )).

test(manifeste_champs_et_formes, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    archiver_base(Bac),
    manifeste_dict(Bac, M),
    assertion(M.identifiant == "essai_1"),
    assertion(M.date == "2026-12-16"),
    assertion(M.protocole.commit == "0123456789abcdef0123456789abcdef01234567"),
    assertion(M.moteur.commit == "abcdefabcdefabcdefabcdefabcdefabcdefabcd"),
    assertion(M.moteur.variables.'DELAI' == "30"),
    assertion(M.moteur.branche == "main"),
    assertion(M.cloisonnement.controle == "chemin"),
    assertion(M.cloisonnement.lu == []),
    assertion(M.cloisonnement.scelle == false),
    assertion(M.verification.date == "2026-12-16"),
    assertion(M.verification.resultat == "ok"),
    assertion(length(M.sans_objet, 1)),
    assertion(M.sans_objet = [_]), nth0(0, M.sans_objet, SO),
    assertion(SO.role == "adjudications"), assertion(SO.raison == "aucun désaccord"),
    findall(N, ( member(R, M.ressources), N = R.nom ), Noms), assertion(Noms == ["DBnary", "Iconclass"]),
    findall(C-Fo, ( member(F, M.fichiers), C = F.chemin, Fo = F.forme ), Pairs),
    assertion(memberchk("resultats_bruts/gros/sorties_brutes.bin"-"archive:resultats_bruts.tar.xz", Pairs)),
    assertion(memberchk("resultats_bruts/res/sorties.jsonl"-"clair", Pairs)),
    pairs_keys(Pairs, Chemins), msort(Chemins, Tri), assertion(Chemins == Tri),
    assertion(length(M.exclus, 1)),
    [X] = M.exclus,
    assertion(X.chemin == "tiers/article.pdf"), assertion(string_length(X.sha256, 64)).

test(seuil_clair_exactement_2_mo, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    src(Bac, S), ecrire_octets(S, 'pile.bin', 2097152, 0'y),
    description_base(Ts0), avec(Ts0, [fichier('pile.bin', mesures, 'CC0')], Ts),
    archiver(Bac, Ts, []),
    manifeste_dict(Bac, M),
    member(F, M.fichiers), F.chemin == "mesures/pile.bin", !,
    assertion(F.forme == "clair"), assertion(F.taille == 2097152).

test(membres_d_archive_avec_chemin_du_role, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    archiver_base(Bac), out(Bac, O),
    p(O, 'resultats_bruts.tar.xz', A),
    sortie_de(tar, ['-tvJf', A], T),
    assertion(sub_string(T, _, _, _, "resultats_bruts/gros/sorties_brutes.bin")),
    assertion(sub_string(T, _, _, _, "0/0")),
    assertion(sub_string(T, _, _, _, "1970-01-01")).

test(exemple_de_description_est_accepte, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    % les fichiers nommés par l'exemple sont créés, puis l'exemple est archivé tel quel
    Ex = '../../outils/archives/exemple_description.pl',
    read_file_to_terms(Ex, Ts, [encoding(utf8)]),
    p(Bac, src_ex, S), make_directory(S),
    forall(( member(T, Ts), ( T = fichier(Pa, _, _) ; T = fichier(Pa, _, _, _) ; T = exclu(Pa, _, _) ) ),
           ( format(string(Contenu), "contenu de ~w~n", [Pa]), ecrire(S, Pa, Contenu) )),
    out(Bac, O),
    archiver_campagne(Ex, S, O, []),
    verifier_dossier(O, [], Es), assertion(Es == []).

test(mot_scelle_seul_non_refuse, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    % les sceaux de l'adjudication de développement sont archivés (docs/ARCHIVAGE_CAMPAGNES.md, § 5)
    src(Bac, S),
    ecrire(S, 'adj/SCELLE_PREMIERE.sha256', "abc\n"), ecrire(S, 'adj/SCELLE', "x\n"), ecrire(S, 'adj/GROUPES_EXCLUS_SCELLE.txt', "g\n"),
    description_base(Ts0), sans(Ts0, sans_objet(adjudications, "aucun désaccord"), Ts1),
    avec(Ts1, [ fichier('adj/SCELLE_PREMIERE.sha256', adjudications, 'CC0'), fichier('adj/SCELLE', adjudications, 'CC0'),
                fichier('adj/GROUPES_EXCLUS_SCELLE.txt', adjudications, 'CC0') ], Ts),
    archiver(Bac, Ts, []),
    ecarts(Bac, Es), assertion(Es == []).

% ---------------------------------------------------------------------------------------------------------------------
% les refus : exception nommée, rien d'écrit
% ---------------------------------------------------------------------------------------------------------------------

test(refus_role_exige_absent, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts0), sans(Ts0, fichier('mes/chiffres.json', mesures, 'CC0'), Ts),
    refus(Bac, Ts, D), assertion(D == role_exige_absent(mesures)).

test(refus_chaque_role_exige_absent, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    roles_exiges(Roles),
    forall(member(R, Roles),
           (   description_base(Ts0),
               exclude({R}/[T]>>( T = fichier(_, R, _) ; T = ressource(_, _, _, _, _), R == ressources
                            ; T = moteur(_, _, _), R == moteur ; T = sans_objet(R, _) ), Ts0, Ts),
               refus(Bac, Ts, D), assertion(D == role_exige_absent(R)) )).

test(refus_role_a_la_fois_rempli_et_sans_objet, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts0), avec(Ts0, [sans_objet(mesures, "x")], Ts),
    refus(Bac, Ts, D), assertion(D == role_contradictoire(mesures)).

test(sans_objet_sans_raison_refuse, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts0), sans(Ts0, sans_objet(adjudications, "aucun désaccord"), Ts1),
    avec(Ts1, [sans_objet(adjudications, "")], Ts),
    refus(Bac, Ts, D), assertion(D = description_invalide(_)).

test(protocole_sans_objet_avec_consignes, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts0), sans(Ts0, protocole('docs/PROTOCOLE.md', '0123456789abcdef0123456789abcdef01234567'), Ts1),
    avec(Ts1, [sans_objet(protocole, "campagne antérieure au 16/12, sans protocole écrit")], Ts),
    archiver(Bac, Ts, []),
    ecarts(Bac, Es), assertion(Es == []),
    manifeste_dict(Bac, M), assertion(M.protocole == null),
    findall(R, ( member(X, M.sans_objet), R = X.role ), Roles), msort(Roles, Tri),
    assertion(Tri == ["adjudications", "protocole"]).

test(refus_protocole_sans_objet_sans_consignes, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts0), sans(Ts0, protocole('docs/PROTOCOLE.md', '0123456789abcdef0123456789abcdef01234567'), Ts1),
    sans(Ts1, fichier('consignes/guide.md', consignes, 'CC0'), Ts2),
    avec(Ts2, [sans_objet(protocole, "antérieure"), sans_objet(consignes, "introuvables")], Ts),
    refus(Bac, Ts, D), assertion(D == protocole_sans_consignes).

test(refus_protocole_fourni_et_sans_objet, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts0), avec(Ts0, [sans_objet(protocole, "x")], Ts),
    refus(Bac, Ts, D), assertion(D == role_contradictoire(protocole)).

test(refus_protocole_ni_fourni_ni_sans_objet, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts0), sans(Ts0, protocole('docs/PROTOCOLE.md', '0123456789abcdef0123456789abcdef01234567'), Ts),
    refus(Bac, Ts, D), assertion(D = description_invalide(_)).

test(verifier_protocole_null_sans_declaration, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts0), sans(Ts0, protocole('docs/PROTOCOLE.md', '0123456789abcdef0123456789abcdef01234567'), Ts1),
    avec(Ts1, [sans_objet(protocole, "antérieure")], Ts),
    archiver(Bac, Ts, []),
    manifeste_remplacer(Bac, "\"role\": \"protocole\"", "\"role\": \"mesures\""),
    ecarts(Bac, Es), codes(Es, Cs), assertion(Cs == [role_contradictoire, role_exige_absent]).

test(refus_chemin_cloisonne, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    src(Bac, S),
    forall(member(Frag, [banc_scelle, reference_autorisee, qualification_independante, banc_qualif, 'oedipamaas-qualif-wt']),
           (   format(atom(Rel), "~w/donnees.txt", [Frag]), ecrire(S, Rel, "x\n"),
               description_base(Ts0), avec(Ts0, [fichier(Rel, mesures, 'CC0')], Ts),
               refus(Bac, Ts, D), assertion(D = chemin_cloisonne(_, Frag)) )).

test(refus_chemin_cloisonne_en_milieu_de_nom_et_en_exclu, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    src(Bac, S), ecrire(S, 'x/mon_banc_qualif2_extrait.txt', "x\n"),
    description_base(Ts0), avec(Ts0, [exclu('x/mon_banc_qualif2_extrait.txt', "m", "r")], Ts),
    refus(Bac, Ts, D), assertion(D = chemin_cloisonne(_, banc_qualif)).

test(refus_racine_dans_un_dossier_cloisonne, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    p(Bac, banc_qualif_x, Racine), make_directory(Racine),
    ecrire(Racine, 'a.txt', "x\n"),
    description_base(Ts0), avec(Ts0, [fichier('a.txt', mesures, 'CC0')], Ts),
    ecrire_description(Bac, Ts), desc(Bac, Desc), out(Bac, O),
    catch(archiver_campagne(Desc, Racine, O, []), archivage_refuse(D), true),
    assertion(D = chemin_cloisonne(_, banc_qualif)),
    assertion(\+ exists_directory(O)).

test(refus_chemin_hors_racine_ou_invalide, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts0),
    avec(Ts0, [fichier('/etc/hostname', mesures, 'CC0')], Ts1), refus(Bac, Ts1, D1), assertion(D1 = chemin_hors_racine(_, _)),
    avec(Ts0, [fichier('../autre.txt', mesures, 'CC0')], Ts2), refus(Bac, Ts2, D2), assertion(D2 = chemin_invalide(_)).

test(refus_fichier_sans_licence, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts0), sans(Ts0, fichier('mes/chiffres.json', mesures, 'CC0'), Ts1),
    avec(Ts1, [fichier('mes/chiffres.json', mesures, '')], Ts),
    refus(Bac, Ts, D), assertion(D == licence_absente("mes/chiffres.json")).

test(refus_fichier_sans_argument_licence, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts0), sans(Ts0, fichier('mes/chiffres.json', mesures, 'CC0'), Ts1),
    avec(Ts1, [fichier('mes/chiffres.json', mesures)], Ts),
    refus(Bac, Ts, D), assertion(D = licence_absente(_)).

test(refus_licence_tiers_non_verifiee_en_clair, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts0), sans(Ts0, fichier('mes/chiffres.json', mesures, 'CC0'), Ts1),
    avec(Ts1, [fichier('mes/chiffres.json', mesures, tiers_non_verifiee)], Ts),
    refus(Bac, Ts, D), assertion(D = licence_tiers_non_verifiee(_)).

test(refus_licence_tiers_non_verifiee_en_archive, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts0), sans(Ts0, fichier('gros/sorties_brutes.bin', resultats_bruts, 'CC0'), Ts1),
    avec(Ts1, [fichier('gros/sorties_brutes.bin', resultats_bruts, tiers_non_verifiee)], Ts),
    refus(Bac, Ts, D), assertion(D = licence_tiers_non_verifiee(_)).

test(refus_source_absente, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts0), avec(Ts0, [fichier('n_existe_pas.txt', mesures, 'CC0')], Ts),
    refus(Bac, Ts, D), assertion(D == source_absente("n_existe_pas.txt")).

test(refus_source_exclue_absente, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts0), avec(Ts0, [exclu('n_existe_pas.pdf', "m", "r")], Ts),
    refus(Bac, Ts, D), assertion(D = source_absente(_)).

test(refus_sha256_declare_different, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts0), sans(Ts0, fichier('mes/chiffres.json', mesures, 'CC0'), Ts1),
    Faux = '0000000000000000000000000000000000000000000000000000000000000000',
    avec(Ts1, [fichier('mes/chiffres.json', mesures, 'CC0', [sha256(Faux)])], Ts),
    refus(Bac, Ts, D), assertion(D = sha256_different("mes/chiffres.json", _, _)).

test(sha256_declare_exact_accepte, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    src(Bac, S), p(S, 'mes/chiffres.json', F), sha256_fichier(F, H0), atom_string(H, H0),
    description_base(Ts0), sans(Ts0, fichier('mes/chiffres.json', mesures, 'CC0'), Ts1),
    avec(Ts1, [fichier('mes/chiffres.json', mesures, 'CC0', [sha256(H)])], Ts),
    archiver(Bac, Ts, []), ecarts(Bac, Es), assertion(Es == []).

test(refus_sha256_declare_d_un_exclu, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    Faux = '1111111111111111111111111111111111111111111111111111111111111111',
    description_base(Ts0), sans(Ts0, exclu('tiers/article.pdf', "PDF tiers", "à télécharger chez l'éditeur"), Ts1),
    avec(Ts1, [exclu('tiers/article.pdf', "m", "r", [sha256(Faux)])], Ts),
    refus(Bac, Ts, D), assertion(D = sha256_different(_, _, _)).

test(refus_doublon_et_exclu_aussi_fichier, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts0),
    avec(Ts0, [fichier('mes/chiffres.json', mesures, 'CC0')], Ts1), refus(Bac, Ts1, D1), assertion(D1 = doublon(_)),
    avec(Ts0, [exclu('mes/chiffres.json', "m", "r")], Ts2), refus(Bac, Ts2, D2), assertion(D2 = doublon(_)).

test(refus_role_inconnu_commit_invalide_terme_inconnu, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts0),
    avec(Ts0, [fichier('mes/chiffres.json', fantaisie, 'CC0')], Ts1), refus(Bac, Ts1, D1), assertion(D1 == role_inconnu(fantaisie)),
    sans(Ts0, moteur('abcdefabcdefabcdefabcdefabcdefabcdefabcd', ['DELAI'=30, 'BUDGET'="5"], main), Ts2a),
    avec(Ts2a, [moteur(abc, [])], Ts2), refus(Bac, Ts2, D2), assertion(D2 = commit_invalide(moteur, _)),
    avec(Ts0, [bizarre(1)], Ts3), refus(Bac, Ts3, D3), assertion(D3 = description_invalide(_)).

test(refus_description_manquante_ou_incomplete, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    src(Bac, S), out(Bac, O), p(Bac, 'absente.pl', Abs),
    catch(archiver_campagne(Abs, S, O, []), archivage_refuse(D1), true), assertion(D1 = description_absente(_)),
    description_base(Ts0), sans(Ts0, objet("Essai synthétique"), Ts),
    refus(Bac, Ts, D2), assertion(D2 = description_invalide(_)).

test(refus_sortie_non_vide_et_sortie_vide_acceptee, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    out(Bac, O), make_directory(O), ecrire(O, 'deja.txt', "x"),
    description_base(Ts), ecrire_description(Bac, Ts), desc(Bac, D), src(Bac, S),
    catch(archiver_campagne(D, S, O, []), archivage_refuse(R), true), assertion(R = sortie_non_vide(_)),
    p(O, 'deja.txt', Deja), assertion(exists_file(Deja)),
    delete_file(Deja),
    archiver_campagne(D, S, O, []),
    ecarts(Bac, Es), assertion(Es == []).

test(sortie_dans_des_dossiers_a_creer_et_nettoyes_au_refus, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    p(Bac, 'a/b/campagne', Sortie),
    description_base(Ts0), sans(Ts0, fichier('mes/chiffres.json', mesures, 'CC0'), Ts), ecrire_description(Bac, Ts),
    desc(Bac, D), src(Bac, S),
    catch(archiver_campagne(D, S, Sortie, []), archivage_refuse(_), true),
    p(Bac, a, A), assertion(\+ exists_directory(A)),
    ecrire_description(Bac, Ts0),
    archiver_campagne(D, S, Sortie, []),
    verifier_dossier(Sortie, [], Es), assertion(Es == []).

test(refus_lien_symbolique_source, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    src(Bac, S), p(S, 'lien.txt', L), p(S, 'mes/chiffres.json', Cible),
    link_file(Cible, L, symbolic),
    description_base(Ts0), avec(Ts0, [fichier('lien.txt', mesures, 'CC0')], Ts),
    refus(Bac, Ts, D), assertion(D = lien_symbolique(_)).

test(refus_exclu_et_fichier_de_meme_contenu, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    % un exclu ne doit pas partir sous un autre nom : le dossier construit échoue à sa propre vérification
    src(Bac, S), ecrire(S, 'copie_pdf.txt', "%PDF tiers"),
    description_base(Ts0), avec(Ts0, [fichier('copie_pdf.txt', mesures, 'CC0')], Ts),
    refus(Bac, Ts, D), assertion(D = auto_verification_echouee(_)).

test(refus_empreinte_interdite, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    src(Bac, S), p(S, 'mes/chiffres.json', F), sha256_fichier(F, H),
    description_base(Ts), ecrire_description(Bac, Ts), desc(Bac, D), out(Bac, O),
    catch(archiver_campagne(D, S, O, [interdites([H])]), archivage_refuse(R), true),
    assertion(R = empreinte_interdite(_, H)),
    assertion(\+ exists_directory(O)).

test(les_refus_ont_un_message_en_francais, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts0), sans(Ts0, fichier('mes/chiffres.json', mesures, 'CC0'), Ts),
    refus(Bac, Ts, D),
    message_texte(archivage_refuse(D), Txt),
    assertion(sub_string(Txt, _, _, _, "Refus d'archivage [role_exige_absent]")),
    assertion(sub_string(Txt, _, _, _, "mesures")).

% ---------------------------------------------------------------------------------------------------------------------
% la vérification : chaque écart
% ---------------------------------------------------------------------------------------------------------------------

test(alteration_d_un_octet_en_clair, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    archiver_base(Bac), out(Bac, O),
    p(O, 'population/pop/unites.txt', F), alterer_octet(F, 3),
    ecarts(Bac, Es), codes(Es, Cs), assertion(Cs == [sha256_different]).

test(alteration_d_un_octet_dans_une_archive, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    archiver_base(Bac), out(Bac, O),
    p(O, 'resultats_bruts.tar.xz', A), p(Bac, 'tmp.tar', Tar),
    executer_vers_fichier(xz, ['-dc', A], Tar),
    alterer_octet(Tar, 1000),                                   % dans les données du premier membre (après l'en-tête de 512 octets)
    executer_vers_fichier(xz, ['-9', '-T1', '-c', Tar], A),
    ecarts(Bac, Es), codes(Es, Cs),
    assertion(Cs == [sha256_different]),
    assertion(( member(ecart(_, M), Es), sub_string(M, _, _, _, "resultats_bruts.tar.xz") )).

test(archive_corrompue_ou_absente, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    archiver_base(Bac), out(Bac, O),
    p(O, 'resultats_bruts.tar.xz', A), size_file(A, Taille), Milieu is Taille // 2, alterer_octet(A, Milieu),
    ecarts(Bac, Es1), codes(Es1, Cs1), assertion(memberchk(archive_illisible, Cs1)),
    delete_file(A),
    ecarts(Bac, Es2), codes(Es2, Cs2), assertion(memberchk(archive_absente, Cs2)).

test(fichier_en_clair_absent_et_fichier_non_declare, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    archiver_base(Bac), out(Bac, O),
    p(O, 'scripts/scr/calcul.pl', F), delete_file(F),
    ecrire(O, 'population/intrus.txt', "?"),
    ecarts(Bac, Es), codes(Es, Cs), assertion(Cs == [fichier_absent, fichier_non_declare]).

test(taille_alteree_au_manifeste, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    archiver_base(Bac),
    manifeste_remplacer(Bac, "\"taille\": 8", "\"taille\": 9"),         % le premier fichier de 8 octets
    ecarts(Bac, Es), codes(Es, Cs), assertion(Cs == [taille_differente]).

test(manifeste_absent_illisible, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    archiver_base(Bac), manifeste_fichier(Bac, M),
    setup_call_cleanup(open(M, write, S, [encoding(utf8)]), write(S, "{ pas du json"), close(S)),
    ecarts(Bac, Es1), codes(Es1, Cs1), assertion(Cs1 == [manifeste_illisible]),
    delete_file(M),
    ecarts(Bac, Es2), codes(Es2, Cs2), assertion(Cs2 == [manifeste_absent]).

test(role_retire_du_manifeste, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    archiver_base(Bac),
    manifeste_remplacer(Bac, "\"role\": \"adjudications\"", "\"role\": \"mesures\""),
    ecarts(Bac, Es), codes(Es, Cs), assertion(Cs == [role_contradictoire, role_exige_absent]).

test(licence_retiree_ou_tiers_non_verifiee_au_manifeste, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    archiver_base(Bac),
    manifeste_remplacer(Bac, "\"licence\": \"CC0\",\n      \"role\": \"annotations\"",
                             "\"licence\": \"tiers_non_verifiee\",\n      \"role\": \"annotations\""),
    manifeste_remplacer(Bac, "\"licence\": \"CC0\",\n      \"role\": \"consignes\"",
                             "\"licence\": \"\",\n      \"role\": \"consignes\""),
    ecarts(Bac, Es), codes(Es, Cs), assertion(Cs == [licence_absente, licence_tiers_non_verifiee]).

test(chemin_cloisonne_au_manifeste, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    archiver_base(Bac),
    manifeste_remplacer(Bac, "\"chemin\": \"tiers/article.pdf\"", "\"chemin\": \"tiers/reference_autorisee.pdf\""),
    ecarts(Bac, Es), codes(Es, Cs), assertion(Cs == [chemin_cloisonne]).

test(cloisonnement_scelle_declare, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    archiver_base(Bac),
    manifeste_remplacer(Bac, "\"scelle\": false", "\"scelle\": true"),
    ecarts(Bac, Es), codes(Es, Cs), assertion(Cs == [cloisonnement_scelle_declare]).

test(empreinte_interdite_au_verificateur, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    archiver_base(Bac), out(Bac, O),
    p(O, 'mesures/mes/chiffres.json', F), sha256_fichier(F, H),
    verifier_dossier(O, [interdites([H])], Es), codes(Es, Cs), assertion(Cs == [empreinte_interdite]).

test(un_exclu_retrouve_parmi_les_fichiers, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    archiver_base(Bac), manifeste_dict(Bac, M),
    [X] = M.exclus,
    member(F, M.fichiers), F.chemin == "mesures/mes/chiffres.json", !,
    manifeste_remplacer(Bac, F.sha256, X.sha256),
    ecarts(Bac, Es), codes(Es, Cs), assertion(memberchk(exclu_present_dans_archive, Cs)).

test(la_liste_des_ecarts_est_complete, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    archiver_base(Bac), out(Bac, O),
    p(O, 'population/pop/unites.txt', F1), alterer_octet(F1, 0),
    p(O, 'consignes/consignes/guide.md', F2), alterer_octet(F2, 0),
    ecrire(O, 'extra.txt', "x"),
    ecarts(Bac, Es),
    findall(C, member(ecart(C, _), Es), Tous), msort(Tous, Tri),
    assertion(Tri == [fichier_non_declare, sha256_different, sha256_different]).

% ---------------------------------------------------------------------------------------------------------------------
% le déterminisme
% ---------------------------------------------------------------------------------------------------------------------

test(determinisme_octet_par_octet, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts), ecrire_description(Bac, Ts), desc(Bac, D), src(Bac, S),
    p(Bac, out_a, A), p(Bac, out_b, B),
    archiver_campagne(D, S, A, []),
    % les sources changent de date et de droits, la racine de chemin : les octets de l'archive ne bougent pas
    p(S, 'gros/sorties_brutes.bin', G),
    process_create(path(touch), ['-d', '2001-02-03 04:05:06', G], []),
    process_create(path(chmod), ['600', G], []),
    p(Bac, src2, S2), process_create(path(cp), ['-a', S, S2], []),
    archiver_campagne(D, S2, B, []),
    arbre(A, PA), arbre(B, PB),
    assertion(PA == PB),
    assertion(length(PA, 9)).

% ---------------------------------------------------------------------------------------------------------------------
% la découpe des archives
% ---------------------------------------------------------------------------------------------------------------------

test(partitionner_respecte_le_maximum, []) :-
    archives_construction:partitionner([a-40, b-40, c-40, d-100, e-10], 100, Ps),
    assertion(Ps == [[a-40, b-40], [c-40], [d-100], [e-10]]).

test(partitionner_un_fichier_plus_grand_que_le_maximum_reste_seul, []) :-
    archives_construction:partitionner([a-500, b-10], 100, Ps),
    assertion(Ps == [[a-500], [b-10]]).

test(archives_decoupees, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    src(Bac, S),
    ecrire_octets(S, 'gros/b.bin', 2100000, 0'b), ecrire_octets(S, 'gros/c.bin', 2100000, 0'c),
    description_base(Ts0),
    avec(Ts0, [fichier('gros/b.bin', resultats_bruts, 'CC0'), fichier('gros/c.bin', resultats_bruts, 'CC0')], Ts),
    archiver(Bac, Ts, [max_archive(4300000)]),     % trois fichiers de ~2,1 Mo : deux dans la première archive, un dans la seconde
    out(Bac, O),
    p(O, 'resultats_bruts-01.tar.xz', A1), p(O, 'resultats_bruts-02.tar.xz', A2),
    p(O, 'resultats_bruts-03.tar.xz', A3), p(O, 'resultats_bruts.tar.xz', A0),
    assertion(exists_file(A1)), assertion(exists_file(A2)),
    assertion(\+ exists_file(A3)), assertion(\+ exists_file(A0)),
    ecarts(Bac, Es), assertion(Es == []).

% ---------------------------------------------------------------------------------------------------------------------
% le JSON et les utilitaires
% ---------------------------------------------------------------------------------------------------------------------

test(json_cles_triees_et_echappements, []) :-
    with_output_to(string(T), json_ecrire(current_output, obj(["b"-[1, "é\"\t\\", true], "a"-obj([]), "c"-[], "d"-null]))),
    assertion(T == "{\n  \"a\": {},\n  \"b\": [\n    1,\n    \"é\\\"\\t\\\\\",\n    true\n  ],\n  \"c\": [],\n  \"d\": null\n}\n").

test(json_cle_en_double_refusee, [throws(error(domain_error(_, _), _))]) :-
    with_output_to(string(_), json_ecrire(current_output, obj(["a"-1, "a"-2]))).

test(cloisonnement_fragments_de_la_liste_du_paragraphe_5, []) :-
    findall(F, fragment_cloisonne(F), Fs),
    assertion(Fs == [banc_scelle, reference_autorisee, qualification_independante, banc_qualif, 'oedipamaas-qualif-wt']),
    forall(member(F, Fs), ( format(atom(C), "x/~w/y", [F]), assertion(chemin_cloisonne(C, F)) )),
    assertion(chemin_cloisonne("x/BANC_QUALIF2/y", banc_qualif)),
    assertion(\+ chemin_cloisonne("x/SCELLE_PREMIERE.sha256", _)),
    assertion(\+ chemin_cloisonne("x/population/y", _)).

test(sha256_flux_egal_a_sha256sum, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    src(Bac, S), p(S, 'gros/sorties_brutes.bin', F),
    sha256_fichier(F, H),
    process_create(path(sha256sum), [F], [stdout(pipe(O))]), read_string(O, 64, Ref), close(O),
    assertion(H == Ref).

% ---------------------------------------------------------------------------------------------------------------------
% les scripts : codes de sortie
% ---------------------------------------------------------------------------------------------------------------------

test(scripts_archiver_puis_verifier_codes_0, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts), ecrire_description(Bac, Ts), desc(Bac, D), src(Bac, S), out(Bac, O),
    lancer_cli('archiver_campagne.pl', [D, S, O], C1, Sortie1, _),
    assertion(C1 == 0), assertion(sub_string(Sortie1, _, _, _, "SHA-256 du manifeste")),
    lancer_cli('verifier_campagne.pl', [O], C2, Sortie2, _),
    assertion(C2 == 0), assertion(sub_string(Sortie2, _, _, _, "aucun écart")).

test(script_verifier_code_1_et_liste_complete, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    archiver_base(Bac), out(Bac, O),
    p(O, 'population/pop/unites.txt', F), alterer_octet(F, 0), ecrire(O, 'extra.txt', "x"),
    lancer_cli('verifier_campagne.pl', [O], C, Sortie, _),
    assertion(C == 1),
    assertion(sub_string(Sortie, _, _, _, "ECART [sha256_different]")),
    assertion(sub_string(Sortie, _, _, _, "ECART [fichier_non_declare]")),
    assertion(sub_string(Sortie, _, _, _, "2 écart(s)")).

test(script_archiver_refus_code_1_message_francais, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts0), sans(Ts0, fichier('mes/chiffres.json', mesures, 'CC0'), Ts),
    ecrire_description(Bac, Ts), desc(Bac, D), src(Bac, S), out(Bac, O),
    lancer_cli('archiver_campagne.pl', [D, S, O], C, _, Err),
    assertion(C == 1), assertion(sub_string(Err, _, _, _, "role_exige_absent")),
    assertion(sub_string(Err, _, _, _, "mesures")),
    assertion(\+ exists_directory(O)).

test(scripts_usage_code_2, []) :-
    lancer_cli('archiver_campagne.pl', [seul], C1, _, _), assertion(C1 == 2),
    lancer_cli('verifier_campagne.pl', [], C2, _, _), assertion(C2 == 2).

test(scripts_empreintes_interdites_en_ligne_de_commande, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts), ecrire_description(Bac, Ts), desc(Bac, D), src(Bac, S), out(Bac, O),
    p(S, 'mes/chiffres.json', F), sha256_fichier(F, H),
    p(Bac, 'interdites.txt', L),
    setup_call_cleanup(open(L, write, St, [encoding(utf8)]), format(St, "# liste~n~w~n", [H]), close(St)),
    lancer_cli('archiver_campagne.pl', [D, S, O, '--empreintes-interdites', L], C, _, Err),
    assertion(C == 1), assertion(sub_string(Err, _, _, _, "empreinte_interdite")),
    assertion(\+ exists_directory(O)),
    ecrire(S, 'mes/chiffres.json', "autre contenu\n"),
    lancer_cli('archiver_campagne.pl', [D, S, O, '--empreintes-interdites', L], C2, _, _),
    assertion(C2 == 0),
    manifeste_dict(Bac, M), assertion(M.cloisonnement.controle == "chemin+empreintes"),
    lancer_cli('verifier_campagne.pl', [O, '--empreintes-interdites', L], C3, _, _), assertion(C3 == 0).

test(empreintes_interdites_vides_refusees, [setup(creer_bac(Bac)), cleanup(nettoyer_bac(Bac))]) :-
    description_base(Ts), ecrire_description(Bac, Ts), desc(Bac, D), src(Bac, S), out(Bac, O),
    p(Bac, 'vide.txt', L1), p(Bac, 'commentaires.txt', L2),
    ecrire(Bac, 'vide.txt', ""), ecrire(Bac, 'commentaires.txt', "# rien\n\n"),
    forall(member(L, [L1, L2]),
           (   lancer_cli('archiver_campagne.pl', [D, S, O, '--empreintes-interdites', L], C, _, Err),
               assertion(C == 1), assertion(sub_string(Err, _, _, _, "empreintes_interdites_vides")),
               assertion(\+ exists_directory(O)),
               lancer_cli('verifier_campagne.pl', [O, '--empreintes-interdites', L], C2, _, Err2),
               assertion(C2 == 2), assertion(sub_string(Err2, _, _, _, "empreintes_interdites_vides")) )),
    catch(charger_empreintes_interdites(L1, _), archivage_refuse(R), true),
    assertion(R = empreintes_interdites_vides(_)).

:- end_tests(archives_impl).
