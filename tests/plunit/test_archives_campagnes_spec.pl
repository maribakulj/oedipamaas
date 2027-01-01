/*  Tests indépendants des outils d'archivage des campagnes (outils/archives/archiver_campagne.pl et verifier_campagne.pl),
    écrits d'après docs/ARCHIVAGE_CAMPAGNES.md (§ 1 à 7) seul. L'interface (arguments, format de la description, codes de sortie
    0 réussi / 1 refus ou écart / 2 usage, ligne « ECART [code] message ») vient des en-têtes des scripts ; aucune valeur
    attendue ne vient du code ni de ses sorties : les empreintes sont calculées ici avec sha256sum, les contenus de tar.xz lus
    avec tar et xz.

    Les campagnes sont synthétiques et vivent sous <ARCHIVES_SPEC_TRAVAIL ou le dossier temporaire du système>/
    oedipamaas_archives_spec/<pid>/ (jamais sous /home/user/donnees ni dans une branche de données). Le dossier est supprimé à la fin, sauf si ARCHIVES_SPEC_GARDER est défini.

    Les propriétés générales (déterminisme, détection de toute altération) tirent des campagnes au hasard avec une graine fixée
    (20261216) ; une autre graine se donne par la variable d'environnement ARCHIVES_SPEC_GRAINE, et la graine employée est
    écrite sur la sortie d'erreur pour reproduire un échec.

    Choix d'interprétation (ambiguïtés de la spécification, voir le rapport) :
      - « 2 Mo » vaut 2 097 152 octets (§ 3, précisé le 16/12) : ce fichier exact reste en clair ; les propriétés aléatoires évitent
        la zone entre 2 000 000 et 2 097 152 octets ;
      - la déclaration d'un protocole `sans_objet` dans la description se fait par sans_objet(protocole, Raison) sans terme
        protocole/2 ; dans le manifeste, par `"protocole": null` et une entrée {role: protocole, raison} de `sans_objet` (§ 3).  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(random)).
:- use_module(library(http/json)).
:- encoding(utf8).

:- dynamic dossier_tests/1, modele_pret/1.
:- prolog_load_context(directory, D), assertz(dossier_tests(D)).

% ---------------------------------------------------------------------------------------------------------------------
% l'environnement
% ---------------------------------------------------------------------------------------------------------------------

racine_travail(R) :-
    (   getenv('ARCHIVES_SPEC_TRAVAIL', B) -> true ; current_prolog_flag(tmp_dir, B) ),
    current_prolog_flag(pid, P),
    format(atom(R), '~w/oedipamaas_archives_spec/~w', [B, P]).

script(Nom, Chemin) :-
    dossier_tests(D),
    format(atom(Rel), '~w/../../outils/archives/~w', [D, Nom]),
    absolute_file_name(Rel, Chemin).

:- initialization(( racine_travail(R), make_directory_path(R) )).
:- at_halt(( getenv('ARCHIVES_SPEC_GARDER', _) -> true
           ; racine_travail(R), ( exists_directory(R) -> catch(delete_directory_and_contents(R), _, true) ; true ) )).

graine(S) :-
    (   getenv('ARCHIVES_SPEC_GRAINE', A), atom_number(A, S0) -> S = S0 ; S = 20261216 ).

:- initialization(( graine(S), format(user_error, "% archives_campagnes_spec : graine ~w~n", [S]) )).

nouveau_dossier(D) :-
    racine_travail(R),
    flag(archspec_compteur, N, N + 1),
    format(atom(D), '~w/t~d', [R, N]),
    make_directory_path(D).

% executer(+Exe, +Args, -Code, -Out, -Err)
executer(Exe, Args, Code, Out, Err) :-
    process_create(Exe, Args, [stdin(null), stdout(pipe(O)), stderr(pipe(E)), process(Pid),
                               environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8'])]),
    set_stream(O, encoding(utf8)), set_stream(E, encoding(utf8)),
    read_string(O, _, Out), read_string(E, _, Err),
    close(O), close(E),
    process_wait(Pid, exit(Code)).

swipl_script(Script, Args, Code, Out, Err) :-
    current_prolog_flag(executable, Exe),
    executer(Exe, [Script, '--'|Args], Code, Out, Err).

sh(Cmd) :-
    executer(path(sh), ['-c', Cmd], Code, _, Err),
    (   Code =:= 0 -> true ; throw(erreur_sh(Cmd, Code, Err)) ).

sha_fichier(F, Hex) :-
    executer(path(sha256sum), [F], 0, Out, _),
    sub_string(Out, 0, 64, _, S), atom_string(Hex, S).

sha_texte(Texte, Hex) :-
    tmp_file_stream(utf8, F, S), write(S, Texte), close(S),
    sha_fichier(F, Hex), delete_file(F).

% ---------------------------------------------------------------------------------------------------------------------
% la campagne de base
% ---------------------------------------------------------------------------------------------------------------------

commit('0123456789abcdef0123456789abcdef01234567').

roles_fichiers([population, echantillon, consignes, annotations, adjudications, resultats_bruts, mesures, scripts]).
roles_exiges([population, echantillon, consignes, annotations, adjudications, resultats_bruts, mesures, scripts,
              ressources, moteur]).

% source(Role, Chemin, Contenu)
source(population, 'population/unites.txt', "unité 1\nunité 2\nunité 3\n").
source(echantillon, 'echantillon/tirage.txt', "unité 2\nunité 3\n").
source(echantillon, 'echantillon/tirer.pl', "tirer :- true.\n").
source(consignes, 'consignes/guide.md', "Guide d'annotation : é à ç\n").
source(annotations, 'annotations/annotateur_1.jsonl', "{\"unite\":\"unité 2\",\"notation\":\"11H\"}\n").
source(annotations, 'annotations/annotateur_2.jsonl', "{\"unite\":\"unité 2\",\"notation\":\"11H(+1)\"}\n").
source(adjudications, 'adjudications/decisions.jsonl', "{\"unite\":\"unité 2\",\"decision\":\"11H\"}\n").
source(resultats_bruts, 'resultats/sorties_moteur.jsonl', "{\"unite\":\"unité 2\",\"sortie\":[\"11H\"]}\n").
source(mesures, 'mesures/chiffres.json', "{\"rappel\":0.5}\n").
source(scripts, 'scripts/calculer.pl', "calculer :- true.\n").

hex64a('aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa').
hex64b('bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb').

% base(-Termes, -Sources) : une campagne complète, sans rien d'exclu
base(Ts, Srcs) :-
    commit(C), hex64a(Ha), hex64b(Hb),
    Entete = [identifiant(campagne_test), date('2026-12-10'), objet("Campagne synthétique de test : é à ç"),
              protocole('docs/PROTOCOLE_TEST.md', C),
              moteur(C, ['OEDIPAMAAS_DELAI' = 30, 'OEDIPAMAAS_BUDGET' = 5000], 'claude/test'),
              ressource('Iconclass', '2025-01', Ha, 'CC0', true),
              ressource('DBnary', '20250101', Hb, 'CC BY-SA', false("regénérer avec le script de téléchargement"))],
    findall(fichier(P, R, 'CC0'), source(R, P, _), Fs),
    append(Entete, Fs, Ts),
    findall(P-Ct, source(_, P, Ct), Srcs).

est_moteur(moteur(_, _)).
est_moteur(moteur(_, _, _)).
est_ressource(ressource(_, _, _, _, _)).
est_fichier_role(R, fichier(_, R)).
est_fichier_role(R, fichier(_, R, _)).
est_fichier_role(R, fichier(_, R, _, _)).

sans_role(moteur, Ts0, Ts) :- !, exclude(est_moteur, Ts0, Ts).
sans_role(ressources, Ts0, Ts) :- !, exclude(est_ressource, Ts0, Ts).
sans_role(R, Ts0, Ts) :- exclude(est_fichier_role(R), Ts0, Ts).

sans_objet_role(R, Ts0, Ts) :-
    sans_role(R, Ts0, Ts1),
    append(Ts1, [sans_objet(R, "raison de test : rien à déclarer, é")], Ts).

remplacer_terme(Pred, Nouveau, Ts0, Ts) :-
    exclude(Pred, Ts0, Ts1), append(Ts1, Nouveau, Ts).

est_protocole(protocole(_, _)).
est_identifiant(identifiant(_)).
est_date(date(_)).

% ---------------------------------------------------------------------------------------------------------------------
% écrire les sources et la description, lancer l'archiveur et le vérificateur
% ---------------------------------------------------------------------------------------------------------------------

ecrire_contenu(F, taille(N, G)) :- !,
    findall(C, ( between(1, 1009, I), C is 33 + ((I * 7 + G * 13 + I * I) mod 90) ), Bloc0),
    Bloc = Bloc0,
    NB is N // 1009, Reste is N mod 1009,
    length(Prefixe, Reste), append(Prefixe, _, Bloc),
    setup_call_cleanup(open(F, write, S, [type(binary)]),
                       ( forall(between(1, NB, _), format(S, '~s', [Bloc])), format(S, '~s', [Prefixe]) ),
                       close(S)).
ecrire_contenu(F, octets(Codes)) :- !,
    setup_call_cleanup(open(F, write, S, [type(binary)]), format(S, '~s', [Codes]), close(S)).
ecrire_contenu(F, Texte) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), write(S, Texte), close(S)).

ecrire_source(Racine, Chemin-Contenu) :-
    atomic_list_concat([Racine, '/', Chemin], F),
    file_directory_name(F, D), make_directory_path(D),
    ecrire_contenu(F, Contenu).

ecrire_description(F, Ts) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                       forall(member(T, Ts), ( write_term(S, T, [quoted(true)]), write(S, '.\n') )),
                       close(S)).

% preparer(+W, +Termes, +Sources) : W/src, W/desc.pl, W/p
preparer(W, Ts, Srcs) :-
    atom_concat(W, '/src', Src), make_directory_path(Src),
    forall(member(S, Srcs), ecrire_source(Src, S)),
    atom_concat(W, '/desc.pl', Desc), ecrire_description(Desc, Ts),
    atom_concat(W, '/p', P), make_directory_path(P).

% archiver(+W, +Options, -Res) ; Res = res(Code, Out, Err, Dest)
% Options : dest(D) (défaut W/p/sortie), interdites(ListeHex) (défaut : pas d'option en ligne de commande)
archiver(W, Opts, res(Code, Out, Err, Dest)) :-
    (   memberchk(dest(Dest), Opts) -> true ; atom_concat(W, '/p/sortie', Dest) ),
    atomic_list_concat([W, '/desc.pl'], Desc), atomic_list_concat([W, '/src'], Src),
    script('archiver_campagne.pl', Script),
    (   memberchk(interdites(L), Opts)
    ->  atomic_list_concat([W, '/interdites.txt'], IF), ecrire_interdites(IF, L),
        Args = [Desc, Src, Dest, '--empreintes-interdites', IF]
    ;   Args = [Desc, Src, Dest] ),
    swipl_script(Script, Args, Code, Out, Err).

ecrire_interdites(F, L) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), forall(member(H, L), format(S, "~w~n", [H])), close(S)).

campagne(W, Ts, Srcs, Opts, Res) :-
    nouveau_dossier(W), preparer(W, Ts, Srcs), archiver(W, Opts, Res).

campagne_base(W, Res) :- base(Ts, Srcs), campagne(W, Ts, Srcs, [], Res).

% verifier(+Dossier, +Options, -Ver) ; Ver = ver(Code, Out, Err, Ecarts)
verifier(Dossier, Opts, ver(Code, Out, Err, Ecarts)) :-
    script('verifier_campagne.pl', Script),
    (   memberchk(interdites(L), Opts)
    ->  nouveau_dossier(T), atom_concat(T, '/interdites.txt', IF), ecrire_interdites(IF, L),
        Args = [Dossier, '--empreintes-interdites', IF]
    ;   Args = [Dossier] ),
    swipl_script(Script, Args, Code, Out, Err),
    split_string(Out, "\n", "", Lignes),
    include(ligne_ecart, Lignes, Ecarts).

ligne_ecart(Ligne) :- sub_string(Ligne, 0, _, _, "ECART").

% ---------------------------------------------------------------------------------------------------------------------
% constats communs
% ---------------------------------------------------------------------------------------------------------------------

% attendre_succes(+Res) : code 0
attendre_succes(res(Code, Out, Err, Dest)) :-
    (   Code =:= 0 -> true ; throw(attendu_succes(Code, Out, Err)) ),
    atom_concat(Dest, '/CAMPAGNE.json', M), assertion(exists_file(M)).

% attendre_refus(+Res, +W, +Motif) : code 1, message qui porte le motif (nom du refus, en-tête de archives_construction.pl)
attendre_refus(Res, W, Motif) :-
    Res = res(_, _, Err, _), attendre_refus(Res, W),
    (   sub_string(Err, _, _, _, Motif) -> true ; throw(motif_attendu(Motif, Err)) ).

% attendre_refus(+Res, +W) : code 1, message, rien d'écrit à la destination ni à côté
attendre_refus(res(Code, Out, Err, Dest), W) :-
    (   Code =:= 1 -> true ; throw(attendu_refus(Code, Out, Err)) ),
    assertion(Err \== ""),
    assertion(\+ exists_directory(Dest)),
    assertion(\+ exists_file(Dest)),
    atom_concat(W, '/p', Parent),
    directory_files(Parent, Fs), subtract(Fs, ['.', '..'], Reste),
    assertion(Reste == []).

lire_manifeste(Dest, M) :-
    atom_concat(Dest, '/CAMPAGNE.json', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), json_read_dict(S, M), close(S)).

ecrire_manifeste(Dest, M) :-
    atom_concat(Dest, '/CAMPAGNE.json', F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), json_write_dict(S, M, [width(0)]), close(S)).

modifier_manifeste(Dest, Goal) :-
    lire_manifeste(Dest, M0), call(Goal, M0, M), ecrire_manifeste(Dest, M).

txt(V, S) :- text_to_string(V, S).

fichiers_du_role(M, Role, Fs) :-
    get_dict(fichiers, M, L), atom_string(Role, RS),
    include({RS}/[F]>>( get_dict(role, F, V), txt(V, RS) ), L, Fs).

entree_chemin(M, Chemin, F) :-
    get_dict(fichiers, M, L), atom_string(Chemin, CS),
    member(F, L), get_dict(chemin, F, V), txt(V, CS), !.

sans_objet_roles(M, Roles) :-
    get_dict(sans_objet, M, L),
    maplist([E, R]>>( get_dict(role, E, V), txt(V, R) ), L, Roles).

% tous les fichiers d'un dossier, chemins relatifs triés
fichiers_dossier(D, Rels) :-
    atom_concat(D, '/', Prefixe), atom_length(Prefixe, LP),
    findall(R, ( directory_member(D, F, [recursive(true), file_type(regular)]), sub_atom(F, LP, _, 0, R) ), Rels0),
    sort(Rels0, Rels).

ligne_ecart_mentionne(Ecarts, Aiguille) :-
    member(L, Ecarts), sub_string(L, _, _, _, Aiguille), !.

% copie d'un dossier d'archive (pour altérer sans toucher le modèle)
copier_dossier(De, Vers) :-
    file_directory_name(Vers, P), make_directory_path(P),
    sh_copie(De, Vers).
sh_copie(De, Vers) :- format(atom(Cmd), 'cp -a ~w ~w', [De, Vers]), sh(Cmd).

% le modèle : une archive intacte avec un gros fichier (en tar.xz) et un exclu, construite une fois
modele(Dest) :-
    (   modele_pret(Dest) -> true
    ;   base(Ts0, Srcs0),
        append(Ts0, [fichier('resultats/gros.jsonl', resultats_bruts, 'CC0'),
                     exclu('sources/article_tiers.pdf', "PDF tiers, licence non vérifiée", "télécharger chez l'éditeur")], Ts),
        append(Srcs0, ['resultats/gros.jsonl'-taille(2097153, 3), 'sources/article_tiers.pdf'-"%PDF-fictif\n"], Srcs),
        campagne(_, Ts, Srcs, [], Res),
        attendre_succes(Res), Res = res(_, _, _, Dest),
        assertz(modele_pret(Dest)) ).

% une copie intacte du modèle : Copie est le dossier d'archive
copie_modele(Copie) :-
    modele(Dest), nouveau_dossier(W), atom_concat(W, '/archive', Copie), copier_dossier(Dest, Copie).

% altération d'un octet d'un fichier (décalage Offset, modulo la taille)
alterer_octet(F, Offset) :-
    read_file_to_codes(F, Cs, [type(binary)]),
    length(Cs, N), N > 0,
    I is Offset mod N,
    nth0(I, Cs, B, Reste), B2 is B xor 85, nth0(I, Cs2, B2, Reste),
    setup_call_cleanup(open(F, write, S, [type(binary)]), format(S, '~s', [Cs2]), close(S)).

% altération d'un octet d'un membre d'un tar.xz (le tar est reconstruit avec les mêmes options déterministes)
alterer_membre(Archive, Membre, Offset) :-
    nouveau_dossier(T),
    atom_concat(T, '/x', X), make_directory_path(X),
    atom_concat(T, '/liste.txt', Liste), atom_concat(T, '/nouveau.tar.xz', Nouveau),
    format(atom(C1), 'tar -xJf ~w -C ~w && tar -tJf ~w > ~w', [Archive, X, Archive, Liste]),
    sh(C1),
    atomic_list_concat([X, '/', Membre], F), alterer_octet(F, Offset),
    format(atom(C2), 'tar -C ~w --no-recursion --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner -cf - -T ~w | xz -9 -T1 > ~w && mv ~w ~w',
           [X, Liste, Nouveau, Nouveau, Archive]),
    sh(C2).

archive_de_forme(Dest, Forme, Archive) :-
    txt(Forme, S), sub_string(S, 0, _, A, "archive:"), sub_string(S, 8, A, 0, Nom),
    atomic_list_concat([Dest, '/', Nom], Archive).

% ---------------------------------------------------------------------------------------------------------------------
% rôles exigés (§ 2, § 3)
% ---------------------------------------------------------------------------------------------------------------------
:- begin_tests(roles_exiges, [setup(true)]).

test(base_acceptee) :-
    campagne_base(_, Res), attendre_succes(Res).

test(role_absent_refuse, [forall(user:roles_exiges_pour_test(R))]) :-
    base(Ts0, Srcs), sans_role(R, Ts0, Ts),
    campagne(W, Ts, Srcs, [], Res), attendre_refus(Res, W, "role_exige_absent").

test(role_sans_objet_accepte, [forall(user:roles_exiges_pour_test(R))]) :-
    base(Ts0, Srcs), sans_objet_role(R, Ts0, Ts),
    campagne(_, Ts, Srcs, [], Res), attendre_succes(Res),
    Res = res(_, _, _, Dest), lire_manifeste(Dest, M),
    sans_objet_roles(M, Roles), atom_string(R, RS),
    assertion(memberchk(RS, Roles)),
    get_dict(sans_objet, M, L),
    member(E, L), get_dict(role, E, V), txt(V, RS), !,
    get_dict(raison, E, Raison), txt(Raison, RaisonS),
    assertion(sub_string(RaisonS, _, _, _, "raison de test : rien à déclarer, é")).

test(role_fourni_et_sans_objet_refuse, [forall(user:roles_exiges_pour_test(R))]) :-
    base(Ts0, Srcs), append(Ts0, [sans_objet(R, "déclaré à tort")], Ts),
    campagne(W, Ts, Srcs, [], Res), attendre_refus(Res, W, "role_contradictoire").

test(sans_objet_raison_vide_refuse, [forall(user:roles_exiges_pour_test(R))]) :-
    % « avec une raison, jamais en silence » (§ 2)
    base(Ts0, Srcs), sans_role(R, Ts0, Ts1), append(Ts1, [sans_objet(R, "")], Ts),
    campagne(W, Ts, Srcs, [], Res), attendre_refus(Res, W).

test(role_sans_objet_manifeste_sans_fichier, [forall(user:roles_exiges_pour_test(R))]) :-
    base(Ts0, Srcs), sans_objet_role(R, Ts0, Ts),
    campagne(_, Ts, Srcs, [], Res), attendre_succes(Res),
    Res = res(_, _, _, Dest), lire_manifeste(Dest, M),
    fichiers_du_role(M, R, Fs), assertion(Fs == []).

test(manifeste_sans_objet_vide_sinon) :-
    campagne_base(_, Res), attendre_succes(Res),
    Res = res(_, _, _, Dest), lire_manifeste(Dest, M),
    get_dict(sans_objet, M, L), assertion(L == []).

test(moteur_commit_invalide_refuse, [forall(member(C, ['0123456789abcdef0123456789abcdef0123456',
                                                        '0123456789abcdef0123456789abcdef012345678',
                                                        '0123456789abcdef0123456789abcdef0123456g']))]) :-
    % « le commit du moteur (40 caractères) » (§ 2) : 39, 41 caractères, un caractère non hexadécimal
    base(Ts0, Srcs), exclude(est_moteur, Ts0, Ts1), append(Ts1, [moteur(C, ['A' = 1], 'b')], Ts),
    campagne(W, Ts, Srcs, [], Res), attendre_refus(Res, W, "commit_invalide").

test(fichier_source_absent_refuse) :-
    base(Ts0, Srcs), append(Ts0, [fichier('mesures/fantome.json', mesures, 'CC0')], Ts),
    campagne(W, Ts, Srcs, [], Res), attendre_refus(Res, W, "source_absente").

:- end_tests(roles_exiges).

roles_exiges_pour_test(R) :- roles_exiges(L), member(R, L).

% ---------------------------------------------------------------------------------------------------------------------
% le protocole (§ 3)
% ---------------------------------------------------------------------------------------------------------------------
:- begin_tests(protocole).

test(protocole_absent_refuse) :-
    % « Le protocole est exigé » : ni protocole ni sans_objet(protocole, _)
    base(Ts0, Srcs), exclude(est_protocole, Ts0, Ts),
    campagne(W, Ts, Srcs, [], Res), attendre_refus(Res, W).

test(protocole_sans_objet_avec_consignes_accepte) :-
    base(Ts0, Srcs), exclude(est_protocole, Ts0, Ts1),
    append(Ts1, [sans_objet(protocole, "campagne antérieure au 16/12, sans protocole écrit séparément")], Ts),
    campagne(_, Ts, Srcs, [], Res), attendre_succes(Res),
    Res = res(_, _, _, Dest), lire_manifeste(Dest, M),
    sans_objet_roles(M, Roles), assertion(memberchk("protocole", Roles)),
    % § 3 : un protocole sans objet s'écrit "protocole": null dans le manifeste
    assertion(get_dict(protocole, M, null)),
    fichiers_du_role(M, consignes, Fs), assertion(Fs \== []).

test(protocole_sans_objet_sans_consignes_refuse) :-
    base(Ts0, Srcs), exclude(est_protocole, Ts0, Ts1), sans_role(consignes, Ts1, Ts2),
    append(Ts2, [sans_objet(protocole, "campagne antérieure")], Ts),
    campagne(W, Ts, Srcs, [], Res), attendre_refus(Res, W, "protocole_sans_consignes").

test(protocole_sans_objet_sans_consignes_motif_consignes) :-
    % le refus doit viser les consignes, pas une autre cause : on exige que le message les nomme
    base(Ts0, Srcs), exclude(est_protocole, Ts0, Ts1), sans_role(consignes, Ts1, Ts2),
    append(Ts2, [sans_objet(protocole, "campagne antérieure")], Ts),
    campagne(_, Ts, Srcs, [], res(Code, _, Err, _)),
    assertion(Code =:= 1),
    assertion(sub_string(Err, _, _, _, "consignes")).

test(protocole_sans_objet_et_consignes_sans_objet_refuse) :-
    base(Ts0, Srcs), exclude(est_protocole, Ts0, Ts1), sans_objet_role(consignes, Ts1, Ts2),
    append(Ts2, [sans_objet(protocole, "campagne antérieure")], Ts),
    campagne(W, Ts, Srcs, [], Res), attendre_refus(Res, W, "protocole_sans_consignes").

test(protocole_et_sans_objet_protocole_refuse) :-
    % un rôle ne peut pas être à la fois fourni et sans_objet
    base(Ts0, Srcs), append(Ts0, [sans_objet(protocole, "à tort")], Ts),
    campagne(W, Ts, Srcs, [], Res), attendre_refus(Res, W, "role_contradictoire").

test(protocole_manifeste) :-
    campagne_base(_, Res), attendre_succes(Res),
    Res = res(_, _, _, Dest), lire_manifeste(Dest, M),
    get_dict(protocole, M, P),
    get_dict(chemin, P, C), txt(C, CS), assertion(CS == "docs/PROTOCOLE_TEST.md"),
    get_dict(commit, P, K), txt(K, KS), assertion(KS == "0123456789abcdef0123456789abcdef01234567").

:- end_tests(protocole).

% ---------------------------------------------------------------------------------------------------------------------
% le manifeste (§ 3)
% ---------------------------------------------------------------------------------------------------------------------
:- begin_tests(manifeste).

test(champs_generaux) :-
    campagne_base(_, Res), attendre_succes(Res),
    Res = res(_, _, _, Dest), lire_manifeste(Dest, M),
    forall(member(K, [identifiant, date, objet, protocole, moteur, ressources, fichiers, exclus, cloisonnement, verification, sans_objet]),
           assertion(get_dict(K, M, _))),
    get_dict(identifiant, M, I), txt(I, IS), assertion(IS == "campagne_test"),
    get_dict(date, M, D), txt(D, DS), assertion(DS == "2026-12-10"),
    get_dict(objet, M, O), txt(O, OS), assertion(OS == "Campagne synthétique de test : é à ç").

test(moteur) :-
    campagne_base(_, Res), attendre_succes(Res),
    Res = res(_, _, _, Dest), lire_manifeste(Dest, M),
    get_dict(moteur, M, Mo),
    get_dict(commit, Mo, C), txt(C, CS), assertion(CS == "0123456789abcdef0123456789abcdef01234567"),
    get_dict(branche, Mo, B), txt(B, BS), assertion(BS == "claude/test"),
    get_dict(variables, Mo, Vs),
    get_dict('OEDIPAMAAS_DELAI', Vs, V1), format(string(S1), "~w", [V1]), assertion(S1 == "30"),
    get_dict('OEDIPAMAAS_BUDGET', Vs, V2), format(string(S2), "~w", [V2]), assertion(S2 == "5000").

test(ressources) :-
    campagne_base(_, Res), attendre_succes(Res),
    Res = res(_, _, _, Dest), lire_manifeste(Dest, M),
    get_dict(ressources, M, Rs), assertion(length(Rs, 2)),
    member(R1, Rs), get_dict(nom, R1, N1), txt(N1, "Iconclass"), !,
    get_dict(version, R1, V1), txt(V1, V1S), assertion(V1S == "2025-01"),
    get_dict(licence, R1, L1), txt(L1, L1S), assertion(L1S == "CC0"),
    get_dict(archivee, R1, A1), assertion(A1 == true),
    hex64a(Ha), get_dict(empreinte, R1, E1), txt(E1, E1S), atom_string(Ha, HaS), assertion(E1S == HaS),
    member(R2, Rs), get_dict(nom, R2, N2), txt(N2, "DBnary"), !,
    get_dict(archivee, R2, A2), assertion(A2 == false),
    get_dict(recette, R2, Rec), txt(Rec, RecS), assertion(RecS == "regénérer avec le script de téléchargement").

test(fichiers_entrees) :-
    campagne_base(_, Res), attendre_succes(Res),
    Res = res(_, _, _, Dest), lire_manifeste(Dest, M),
    get_dict(fichiers, M, Fs),
    findall(P, source(_, P, _), Sources), length(Sources, NS), length(Fs, NF), assertion(NF =:= NS),
    forall(member(F, Fs),
           ( forall(member(K, [chemin, role, taille, sha256, licence, forme]), assertion(get_dict(K, F, _))),
             get_dict(forme, F, Fo), txt(Fo, FoS), assertion(FoS == "clair"),
             get_dict(licence, F, L), txt(L, LS), assertion(LS == "CC0"),
             get_dict(sha256, F, H), txt(H, HS), assertion(string_length(HS, 64)),
             get_dict(chemin, F, Ch), atomic_list_concat([Dest, '/', Ch], Fichier),
             assertion(exists_file(Fichier)),
             size_file(Fichier, Taille), get_dict(taille, F, T), assertion(T =:= Taille),
             sha_fichier(Fichier, Sha), atom_string(Sha, ShaS), assertion(HS == ShaS) )).

test(chemin_et_role_des_fichiers) :-
    campagne_base(_, Res), attendre_succes(Res),
    Res = res(_, _, _, Dest), lire_manifeste(Dest, M),
    forall(source(Role, P, _),
           ( fichiers_du_role(M, Role, Fs),
             assertion(( member(F, Fs), get_dict(chemin, F, C), txt(C, CS), sub_string(CS, _, _, 0, P0), atom_string(P, P0) )) )).

test(sha256_source_egal_au_manifeste) :-
    % l'empreinte du manifeste est calculée sur les octets d'origine
    base(Ts, Srcs), campagne(W, Ts, Srcs, [], Res), attendre_succes(Res),
    Res = res(_, _, _, Dest), lire_manifeste(Dest, M),
    forall(source(Role, P, _),
           ( atomic_list_concat([W, '/src/', P], F), sha_fichier(F, H), atom_string(H, HS),
             fichiers_du_role(M, Role, Fs),
             assertion(( member(E, Fs), get_dict(chemin, E, C), txt(C, CS), sub_string(CS, _, _, 0, _),
                         get_dict(sha256, E, S), txt(S, HS) )) )).

test(ligne_de_bilan_donne_empreinte_du_manifeste) :-
    campagne_base(_, res(Code, Out, _, Dest)), assertion(Code =:= 0),
    atom_concat(Dest, '/CAMPAGNE.json', F), sha_fichier(F, H), atom_string(H, HS),
    assertion(sub_string(Out, _, _, _, HS)).

test(date_verification_est_la_date_declaree) :-
    base(Ts0, Srcs), append(Ts0, [date_archivage('2026-12-12')], Ts),
    campagne(_, Ts, Srcs, [], Res), attendre_succes(Res),
    Res = res(_, _, _, Dest), lire_manifeste(Dest, M),
    get_dict(verification, M, V), get_dict(date, V, D), txt(D, DS), assertion(DS == "2026-12-12"),
    assertion(get_dict(resultat, V, _)).

test(date_verification_par_defaut_date_de_campagne_pas_aujourdhui) :-
    % la date de la campagne (2026-12-10) n'est pas celle du jour d'exécution
    campagne_base(_, Res), attendre_succes(Res),
    Res = res(_, _, _, Dest), lire_manifeste(Dest, M),
    get_dict(verification, M, V), get_dict(date, V, D), txt(D, DS),
    get_time(Now), format_time(string(Aujourdhui), '%Y-%m-%d', Now),
    assertion(Aujourdhui \== "2026-12-10"),
    assertion(DS == "2026-12-10").

test(utf8_objet_et_raison_conserves) :-
    base(Ts0, Srcs), sans_objet_role(adjudications, Ts0, Ts),
    campagne(_, Ts, Srcs, [], Res), attendre_succes(Res),
    Res = res(_, _, _, Dest), lire_manifeste(Dest, M),
    get_dict(objet, M, O), txt(O, OS), assertion(sub_string(OS, _, _, _, "é à ç")).

:- end_tests(manifeste).

% ---------------------------------------------------------------------------------------------------------------------
% formes : clair (<= 2 Mo) ou tar.xz (au-delà) (§ 2, § 6)
% ---------------------------------------------------------------------------------------------------------------------
:- begin_tests(formes).

forme_de(Taille, Forme, Etat) :-
    base(Ts0, Srcs0), append(Ts0, [fichier('resultats/pivot.bin', resultats_bruts, 'CC0')], Ts),
    append(Srcs0, ['resultats/pivot.bin'-taille(Taille, 1)], Srcs),
    campagne(W, Ts, Srcs, [], res(Code, Out, Err, Dest)),
    (   Code =:= 0
    ->  lire_manifeste(Dest, M), fichiers_du_role(M, resultats_bruts, Fs),
        member(F, Fs), get_dict(chemin, F, C), txt(C, CS), sub_string(CS, _, _, 0, "pivot.bin"), !,
        get_dict(forme, F, Fo), txt(Fo, Forme), get_dict(taille, F, T),
        Etat = ok(W, Dest, CS, T)
    ;   throw(echec_archivage(Code, Out, Err)) ).

test(frontiere_exacte_2_Mo_en_clair) :-
    forme_de(2097152, Forme, ok(_, Dest, Chemin, T)),
    assertion(Forme == "clair"), assertion(T =:= 2097152),
    atomic_list_concat([Dest, '/', Chemin], F), assertion(exists_file(F)), size_file(F, Taille), assertion(Taille =:= 2097152).

test(un_octet_au_dela_en_tar_xz) :-
    forme_de(2097153, Forme, ok(W, Dest, Chemin, T)),
    assertion(sub_string(Forme, 0, _, _, "archive:")),
    assertion(T =:= 2097153),
    atomic_list_concat([Dest, '/', Chemin], F), assertion(\+ exists_file(F)),
    archive_de_forme(Dest, Forme, Archive), assertion(exists_file(Archive)),
    assertion(sub_atom(Archive, _, _, 0, '.tar.xz')),
    % le membre porte le chemin du manifeste et son empreinte est celle de la source
    format(atom(Cmd), 'tar -xJf ~w -C ~w ~w', [Archive, W, Chemin]), sh(Cmd),
    atomic_list_concat([W, '/', Chemin], Extrait), sha_fichier(Extrait, H1),
    atomic_list_concat([W, '/src/resultats/pivot.bin'], Source), sha_fichier(Source, H2),
    assertion(H1 == H2).

test(fichier_vide_en_clair) :-
    forme_de(0, Forme, ok(_, _, _, T)), assertion(Forme == "clair"), assertion(T =:= 0).

test(un_octet_en_clair) :-
    forme_de(1, Forme, ok(_, _, _, _)), assertion(Forme == "clair").

test(sous_toutes_les_lectures_de_2_Mo_en_clair) :-
    forme_de(1990000, Forme, _), assertion(Forme == "clair").

test(au_dela_de_toutes_les_lectures_de_2_Mo_en_archive) :-
    forme_de(2200000, Forme, _), assertion(sub_string(Forme, 0, _, _, "archive:")).

test(tar_xz_options_deterministes) :-
    forme_de(2200000, Forme, ok(_, Dest, _, _)),
    archive_de_forme(Dest, Forme, Archive),
    executer(path(tar), ['--numeric-owner', '-tvJf', Archive], 0, Out, _),
    assertion(sub_string(Out, _, _, _, " 0/0 ")),
    assertion(sub_string(Out, _, _, _, "1970-01-01")).

test(tar_xz_un_seul_fichier_par_role_les_autres_en_clair) :-
    % un gros fichier n'entraîne pas les petits du même rôle dans l'archive
    base(Ts0, Srcs0), append(Ts0, [fichier('resultats/gros.bin', resultats_bruts, 'CC0')], Ts),
    append(Srcs0, ['resultats/gros.bin'-taille(2200000, 2)], Srcs),
    campagne(_, Ts, Srcs, [], Res), attendre_succes(Res),
    Res = res(_, _, _, Dest), lire_manifeste(Dest, M),
    fichiers_du_role(M, resultats_bruts, Fs), assertion(length(Fs, 2)),
    forall(member(F, Fs),
           ( get_dict(chemin, F, C), txt(C, CS), get_dict(forme, F, Fo), txt(Fo, FoS),
             (   sub_string(CS, _, _, 0, "gros.bin") -> assertion(sub_string(FoS, 0, _, _, "archive:"))
             ;   assertion(FoS == "clair") ) )).

:- end_tests(formes).

% ---------------------------------------------------------------------------------------------------------------------
% déterminisme (§ 3, § 6)
% ---------------------------------------------------------------------------------------------------------------------
:- begin_tests(determinisme).

empreintes_arbre(D, Paires) :-
    fichiers_dossier(D, Rels),
    findall(R-H, ( member(R, Rels), atomic_list_concat([D, '/', R], F), sha_fichier(F, H) ), Paires).

alterer_dates_et_droits(Src) :-
    format(atom(C1), "find ~w -type f -exec touch -d '2001-02-03 04:05:06' {} + && find ~w -type f -exec chmod 600 {} + && chmod -R go-rwx ~w", [Src, Src, Src]),
    sh(C1).

test(deux_archivages_octets_identiques) :-
    base(Ts0, Srcs0), append(Ts0, [fichier('resultats/gros.jsonl', resultats_bruts, 'CC0')], Ts),
    append(Srcs0, ['resultats/gros.jsonl'-taille(2200000, 5)], Srcs),
    nouveau_dossier(W), preparer(W, Ts, Srcs),
    atom_concat(W, '/p1/s', D1), atom_concat(W, '/p2/s', D2),
    archiver(W, [dest(D1)], R1), attendre_succes(R1),
    atom_concat(W, '/src', Src), alterer_dates_et_droits(Src),
    sh_pause,
    archiver(W, [dest(D2)], R2), attendre_succes(R2),
    empreintes_arbre(D1, P1), empreintes_arbre(D2, P2),
    assertion(P1 == P2),
    assertion(P1 \== []),
    % le manifeste et au moins une archive y figurent
    assertion(memberchk('CAMPAGNE.json'-_, P1)),
    assertion(( member(R-_, P1), sub_atom(R, _, _, 0, '.tar.xz') )),
    R1 = res(_, Out1, _, _), R2 = res(_, Out2, _, _),
    % la ligne de bilan cite l'empreinte du manifeste, la même aux deux fois
    ligne_sha(Out1, L1), ligne_sha(Out2, L2), assertion(L1 == L2).

ligne_sha(Out, L) :-
    split_string(Out, "\n", "", Ls),
    member(L, Ls), sub_string(L, _, _, _, "SHA-256 du manifeste"), !.

sh_pause :- sleep(1.1).

test(deux_archivages_sources_copiees_ailleurs) :-
    % mêmes octets de sources, autre racine, autres dates et droits
    base(Ts, Srcs), nouveau_dossier(W1), preparer(W1, Ts, Srcs), nouveau_dossier(W2), preparer(W2, Ts, Srcs),
    atom_concat(W2, '/src', Src2), alterer_dates_et_droits(Src2),
    atom_concat(W1, '/p/s', D1), atom_concat(W2, '/p/s', D2),
    archiver(W1, [dest(D1)], R1), attendre_succes(R1),
    archiver(W2, [dest(D2)], R2), attendre_succes(R2),
    empreintes_arbre(D1, P1), empreintes_arbre(D2, P2),
    assertion(P1 == P2).

test(manifeste_ne_depend_pas_de_l_heure) :-
    base(Ts, Srcs), nouveau_dossier(W), preparer(W, Ts, Srcs),
    atom_concat(W, '/p1/s', D1), atom_concat(W, '/p2/s', D2),
    archiver(W, [dest(D1)], R1), attendre_succes(R1),
    sleep(2),
    archiver(W, [dest(D2)], R2), attendre_succes(R2),
    atom_concat(D1, '/CAMPAGNE.json', M1), atom_concat(D2, '/CAMPAGNE.json', M2),
    read_file_to_codes(M1, C1, [type(binary)]), read_file_to_codes(M2, C2, [type(binary)]),
    assertion(C1 == C2).

test(ordre_des_termes_de_description_sans_effet) :-
    % la description est un ensemble : l'ordre des fichiers ne change pas les octets
    base(Ts, Srcs), reverse(Ts, TsR),
    nouveau_dossier(W1), preparer(W1, Ts, Srcs), nouveau_dossier(W2), preparer(W2, TsR, Srcs),
    atom_concat(W1, '/p/s', D1), atom_concat(W2, '/p/s', D2),
    archiver(W1, [dest(D1)], R1), attendre_succes(R1),
    archiver(W2, [dest(D2)], R2), attendre_succes(R2),
    empreintes_arbre(D1, P1), empreintes_arbre(D2, P2),
    assertion(P1 == P2).

test(contenu_different_donne_manifeste_different) :-
    % négatif : un octet de source différent change le manifeste
    base(Ts, Srcs), select('mesures/chiffres.json'-_, Srcs, Srcs1), Srcs2 = ['mesures/chiffres.json'-"{\"rappel\":0.6}\n"|Srcs1],
    nouveau_dossier(W1), preparer(W1, Ts, Srcs), nouveau_dossier(W2), preparer(W2, Ts, Srcs2),
    atom_concat(W1, '/p/s', D1), atom_concat(W2, '/p/s', D2),
    archiver(W1, [dest(D1)], R1), attendre_succes(R1),
    archiver(W2, [dest(D2)], R2), attendre_succes(R2),
    atom_concat(D1, '/CAMPAGNE.json', M1), atom_concat(D2, '/CAMPAGNE.json', M2),
    sha_fichier(M1, H1), sha_fichier(M2, H2), assertion(H1 \== H2).

:- end_tests(determinisme).

% ---------------------------------------------------------------------------------------------------------------------
% licences et exclusions (§ 4)
% ---------------------------------------------------------------------------------------------------------------------
:- begin_tests(licences).

test(fichier_sans_licence_refuse_fichier2) :-
    base(Ts0, Srcs), append(Ts0, [fichier('mesures/autre.json', mesures)], Ts0b),
    append(Srcs, ['mesures/autre.json'-"{}\n"], Srcs1),
    campagne(W, Ts0b, Srcs1, [], Res), attendre_refus(Res, W, "licence_absente").

test(fichier_licence_vide_refuse, [forall(member(L, ["", '']))]) :-
    base(Ts0, Srcs), append(Ts0, [fichier('mesures/autre.json', mesures, L)], Ts),
    campagne(W, Ts, ['mesures/autre.json'-"{}\n"|Srcs], [], Res), attendre_refus(Res, W, "licence_absente").

test(licence_tierce_non_verifiee_refusee) :-
    base(Ts0, Srcs), append(Ts0, [fichier('mesures/tiers.txt', mesures, tiers_non_verifiee)], Ts),
    campagne(W, Ts, ['mesures/tiers.txt'-"copie tierce\n"|Srcs], [], Res), attendre_refus(Res, W, "licence_tiers_non_verifiee").

test(licence_tierce_non_verifiee_refusee_dans_fichier4) :-
    base(Ts0, Srcs), append(Ts0, [fichier('mesures/tiers.txt', mesures, tiers_non_verifiee, [])], Ts),
    campagne(W, Ts, ['mesures/tiers.txt'-"copie tierce\n"|Srcs], [], Res), attendre_refus(Res, W, "licence_tiers_non_verifiee").

test(licences_derivees_acceptees_et_inscrites, [forall(member(L, ['CC0', 'CC BY-SA', 'CeCILL-C']))]) :-
    base(Ts0, Srcs), append(Ts0, [fichier('mesures/derive.txt', mesures, L)], Ts),
    campagne(_, Ts, ['mesures/derive.txt'-"dérivé\n"|Srcs], [], Res), attendre_succes(Res),
    Res = res(_, _, _, Dest), lire_manifeste(Dest, M),
    fichiers_du_role(M, mesures, Fs),
    atom_string(L, LS),
    assertion(( member(F, Fs), get_dict(chemin, F, C), txt(C, CS), sub_string(CS, _, _, 0, "derive.txt"),
                get_dict(licence, F, V), txt(V, LS) )).

test(exclu_dans_exclus_avec_empreinte_recette_motif) :-
    base(Ts0, Srcs), Contenu = "%PDF-1.4 article tiers fictif\n",
    append(Ts0, [exclu('sources/article_tiers.pdf', "PDF tiers, licence non vérifiée", "télécharger depuis la page de l'éditeur")], Ts),
    campagne(W, Ts, ['sources/article_tiers.pdf'-Contenu|Srcs], [], Res), attendre_succes(Res),
    Res = res(_, _, _, Dest), lire_manifeste(Dest, M),
    atomic_list_concat([W, '/src/sources/article_tiers.pdf'], Source), sha_fichier(Source, H), atom_string(H, HS),
    get_dict(exclus, M, Ex), assertion(length(Ex, 1)),
    Ex = [E],
    get_dict(chemin, E, C), txt(C, CS), assertion(CS == "sources/article_tiers.pdf"),
    get_dict(sha256, E, S), txt(S, SS), assertion(SS == HS),
    get_dict(motif, E, Mo), txt(Mo, MoS), assertion(MoS == "PDF tiers, licence non vérifiée"),
    get_dict(recette, E, Re), txt(Re, ReS), assertion(ReS == "télécharger depuis la page de l'éditeur"),
    % l'exclu ne figure pas dans les fichiers et n'est copié nulle part
    get_dict(fichiers, M, Fs),
    assertion(\+ ( member(F, Fs), get_dict(sha256, F, X), txt(X, HS) )),
    fichiers_dossier(Dest, Rels),
    assertion(\+ ( member(R, Rels), atomic_list_concat([Dest, '/', R], Fich), \+ sub_atom(R, _, _, 0, '.tar.xz'),
                   sha_fichier(Fich, H2), H2 == H )),
    assertion(\+ ( member(R, Rels), sub_atom(R, _, _, _, article_tiers) )).

test(sans_exclu_exclus_vide) :-
    campagne_base(_, Res), attendre_succes(Res),
    Res = res(_, _, _, Dest), lire_manifeste(Dest, M),
    get_dict(exclus, M, Ex), assertion(Ex == []).

test(exclu_sha256_declare_faux_refuse) :-
    base(Ts0, Srcs),
    append(Ts0, [exclu('sources/article_tiers.pdf', "PDF tiers", "recette", [sha256('0000000000000000000000000000000000000000000000000000000000000000')])], Ts),
    campagne(W, Ts, ['sources/article_tiers.pdf'-"contenu\n"|Srcs], [], Res), attendre_refus(Res, W, "sha256_different").

test(fichier_sha256_declare_faux_refuse) :-
    base(Ts0, Srcs), exclude(est_fichier_role(mesures), Ts0, Ts1),
    append(Ts1, [fichier('mesures/chiffres.json', mesures, 'CC0', [sha256('0000000000000000000000000000000000000000000000000000000000000000')])], Ts),
    campagne(W, Ts, Srcs, [], Res), attendre_refus(Res, W, "sha256_different").

test(fichier_sha256_declare_juste_accepte) :-
    base(Ts0, Srcs), exclude(est_fichier_role(mesures), Ts0, Ts1),
    sha_texte("{\"rappel\":0.5}\n", H),
    append(Ts1, [fichier('mesures/chiffres.json', mesures, 'CC0', [sha256(H)])], Ts),
    campagne(_, Ts, Srcs, [], Res), attendre_succes(Res).

:- end_tests(licences).

% ---------------------------------------------------------------------------------------------------------------------
% cloisonnement (§ 5)
% ---------------------------------------------------------------------------------------------------------------------

fragment_interdit(banc_scelle).
fragment_interdit(banc_qualif).
fragment_interdit(reference_autorisee).
fragment_interdit(qualification_independante).
fragment_interdit('oedipamaas-qualif-wt').

chemin_cloisonne(F, dossier, Chemin) :- format(atom(Chemin), 'jeux/~w/donnees.txt', [F]).
chemin_cloisonne(F, nom, Chemin) :- format(atom(Chemin), 'jeux/copie_~w.txt', [F]).
chemin_cloisonne(F, suffixe, Chemin) :- format(atom(Chemin), 'jeux/~w2/donnees.txt', [F]).

cas_cloisonne(F-Pos) :- fragment_interdit(F), member(Pos, [dossier, nom, suffixe]).

:- begin_tests(cloisonnement).

test(chemin_cloisonne_refuse, [forall(user:cas_cloisonne(F-Pos))]) :-
    % le fichier n'existe pas : le contrôle de chemin doit refuser avant de lire quoi que ce soit
    chemin_cloisonne(F, Pos, Chemin),
    base(Ts0, Srcs), append(Ts0, [fichier(Chemin, scripts, 'CC0')], Ts),
    campagne(W, Ts, Srcs, [], res(Code, _, Err, Dest)),
    assertion(Code =:= 1),
    assertion(sub_string(Err, _, _, _, "cloisonn")),
    assertion(\+ exists_directory(Dest)),
    atom_concat(W, '/p', Parent), directory_files(Parent, Fs), subtract(Fs, ['.', '..'], Reste), assertion(Reste == []).

test(chemin_cloisonne_refuse_dans_un_exclu, [forall(user:fragment_interdit(F))]) :-
    format(atom(Chemin), 'jeux/~w/article.pdf', [F]),
    base(Ts0, Srcs), append(Ts0, [exclu(Chemin, "tiers", "recette")], Ts),
    campagne(W, Ts, Srcs, [], res(Code, _, Err, Dest)),
    assertion(Code =:= 1),
    assertion(Err \== ""),
    assertion(\+ exists_directory(Dest)),
    atom_concat(W, '/p', Parent), directory_files(Parent, Fs), subtract(Fs, ['.', '..'], Reste), assertion(Reste == []).

test(chemin_voisin_non_cloisonne_accepte) :-
    % négatif : des mots proches (« banc », « qualif », « scelle ») ne sont pas des fragments interdits
    base(Ts0, Srcs0), Autres = ['mesures/banc_sec.txt', 'mesures/qualif.txt', 'mesures/reference.txt', 'mesures/independante.txt',
                                 'mesures/lecture_scelle.txt', 'mesures/scelle.txt', 'mesures/banc_scel.txt'],
    findall(fichier(P, mesures, 'CC0'), member(P, Autres), Fs),
    findall(P-"autre\n", member(P, Autres), Ss),
    append(Ts0, Fs, Ts), append(Srcs0, Ss, Srcs),
    campagne(_, Ts, Srcs, [], Res), attendre_succes(Res).

test(sceaux_de_l_adjudication_acceptes, [forall(member(N, ['SCELLE_PREMIERE.sha256', 'SCELLE', 'GROUPES_EXCLUS_SCELLE.txt']))]) :-
    atomic_list_concat(['adjudications/', N], Chemin),
    base(Ts0, Srcs0), append(Ts0, [fichier(Chemin, adjudications, 'CC0')], Ts),
    campagne(_, Ts, [Chemin-"empreinte de lecture première\n"|Srcs0], [], Res), attendre_succes(Res),
    Res = res(_, _, _, Dest), lire_manifeste(Dest, M),
    fichiers_du_role(M, adjudications, Fs),
    assertion(( member(F, Fs), get_dict(chemin, F, C), txt(C, CS), atom_string(N, NS), sub_string(CS, _, _, 0, NS) )).

test(sceaux_dans_un_dossier_scelle_accepte) :-
    % « Le contrôle ne porte donc pas sur le mot scelle seul »
    base(Ts0, Srcs0),
    Chs = ['adjudications/lecture_scelle/SCELLE_PREMIERE.sha256', 'adjudications/scelle/GROUPES_EXCLUS_SCELLE.txt'],
    findall(fichier(C, adjudications, 'CC0'), member(C, Chs), Fs),
    findall(C-"x\n", member(C, Chs), Ss),
    append(Ts0, Fs, Ts), append(Srcs0, Ss, Srcs),
    campagne(_, Ts, Srcs, [], Res), attendre_succes(Res).

test(manifeste_declare_cloisonnement_de_developpement) :-
    campagne_base(_, Res), attendre_succes(Res),
    Res = res(_, _, _, Dest), lire_manifeste(Dest, M),
    get_dict(cloisonnement, M, C),
    get_dict(scelle, C, S), assertion(S == false),
    get_dict(lu, C, L), assertion(L == []).

test(controle_chemin_sans_liste) :-
    campagne_base(_, Res), attendre_succes(Res),
    Res = res(_, _, _, Dest), lire_manifeste(Dest, M),
    get_dict(cloisonnement, M, C), get_dict(controle, C, K), txt(K, KS), assertion(KS == "chemin").

test(controle_chemin_et_empreintes_avec_liste) :-
    base(Ts, Srcs), campagne(_, Ts, Srcs, [interdites(['1111111111111111111111111111111111111111111111111111111111111111'])], Res),
    attendre_succes(Res),
    Res = res(_, _, _, Dest), lire_manifeste(Dest, M),
    get_dict(cloisonnement, M, C), get_dict(controle, C, K), txt(K, KS), assertion(KS == "chemin+empreintes").

test(liste_d_empreintes_interdites_fournie_mais_vide_refusee) :-
    % § 3 : « Une liste fournie mais vide est refusée, avec une erreur » ; rien n'est écrit
    base(Ts, Srcs), nouveau_dossier(W), preparer(W, Ts, Srcs),
    archiver(W, [interdites([])], res(Code, _, Err, Dest)),
    assertion(Code =\= 0), assertion(Err \== ""),
    assertion(\+ exists_directory(Dest)),
    atom_concat(W, '/p', Parent), directory_files(Parent, Fs), subtract(Fs, ['.', '..'], Reste), assertion(Reste == []).

test(empreinte_interdite_refusee_quel_que_soit_le_chemin, [forall(member(P, ['mesures/chiffres.json', 'mesures/renomme_sans_rapport.txt', 'scripts/a/b/c/autre_nom.pl']))]) :-
    Contenu = "contenu d'un fichier d'un jeu cloisonné fictif\n",
    sha_texte(Contenu, H),
    base(Ts0, Srcs0), exclude(est_fichier_role(mesures), Ts0, Ts1), exclude(est_fichier_role(scripts), Ts1, Ts2),
    Ts3 = [fichier('mesures/m.json', mesures, 'CC0'), fichier(P, scripts, 'CC0')|Ts2],
    append(Srcs0, ['mesures/m.json'-"{}\n", P-Contenu], Srcs),
    campagne(W, Ts3, Srcs, [interdites(['1111111111111111111111111111111111111111111111111111111111111111', H])], Res),
    attendre_refus(Res, W, "empreinte_interdite").

test(empreinte_interdite_non_listee_acceptee) :-
    % négatif : même fichier, liste qui ne le contient pas
    Contenu = "contenu d'un fichier ordinaire\n",
    base(Ts0, Srcs0), exclude(est_fichier_role(scripts), Ts0, Ts1),
    Ts = [fichier('scripts/s.pl', scripts, 'CC0')|Ts1], Srcs = ['scripts/s.pl'-Contenu|Srcs0],
    campagne(_, Ts, Srcs, [interdites(['2222222222222222222222222222222222222222222222222222222222222222'])], Res),
    attendre_succes(Res).

test(empreinte_interdite_sans_liste_acceptee_controle_chemin) :-
    % sans la liste, le même fichier passe, et le manifeste déclare le contrôle par chemin seul
    Contenu = "contenu d'un fichier d'un jeu cloisonné fictif\n",
    base(Ts0, Srcs0), exclude(est_fichier_role(scripts), Ts0, Ts1),
    Ts = [fichier('scripts/s.pl', scripts, 'CC0')|Ts1], Srcs = ['scripts/s.pl'-Contenu|Srcs0],
    campagne(_, Ts, Srcs, [], Res), attendre_succes(Res),
    Res = res(_, _, _, Dest), lire_manifeste(Dest, M),
    get_dict(cloisonnement, M, C), get_dict(controle, C, K), txt(K, KS), assertion(KS == "chemin").

test(empreinte_interdite_d_un_gros_fichier_refusee) :-
    % le fichier irait en tar.xz : l'empreinte contrôlée est celle du fichier, pas de l'archive
    nouveau_dossier(T), atom_concat(T, '/gros.bin', G), ecrire_contenu(G, taille(2200000, 9)), sha_fichier(G, H),
    base(Ts0, Srcs0), Ts = [fichier('resultats/gros.bin', resultats_bruts, 'CC0')|Ts0],
    Srcs = ['resultats/gros.bin'-taille(2200000, 9)|Srcs0],
    campagne(W, Ts, Srcs, [interdites([H])], Res), attendre_refus(Res, W, "empreinte_interdite").

test(empreinte_interdite_d_un_fichier_dans_les_sceaux_refusee_aussi) :-
    % un sceau de l'adjudication est archivé, sauf si son empreinte est interdite
    Contenu = "sceau fictif\n", sha_texte(Contenu, H),
    base(Ts0, Srcs0), Ts = [fichier('adjudications/SCELLE', adjudications, 'CC0')|Ts0],
    Srcs = ['adjudications/SCELLE'-Contenu|Srcs0],
    campagne(W, Ts, Srcs, [interdites([H])], Res), attendre_refus(Res, W, "empreinte_interdite").

:- end_tests(cloisonnement).

% ---------------------------------------------------------------------------------------------------------------------
% atomicité (§ 6)
% ---------------------------------------------------------------------------------------------------------------------
:- begin_tests(atomicite).

test(refus_ne_cree_pas_la_destination_ni_ses_parents) :-
    base(Ts0, Srcs), sans_role(population, Ts0, Ts),
    nouveau_dossier(W), preparer(W, Ts, Srcs),
    atomic_list_concat([W, '/profond/a/b/sortie'], Dest),
    archiver(W, [dest(Dest)], res(Code, _, Err, _)),
    assertion(Code =:= 1), assertion(Err \== ""),
    assertion(\+ exists_directory(Dest)),
    atomic_list_concat([W, '/profond'], Premier),
    (   exists_directory(Premier) -> directory_files(Premier, Fs), subtract(Fs, ['.', '..'], R), assertion(R == []) ; true ).

test(refus_tardif_ne_laisse_rien, [forall(member(Cas, [licence, sha, cloisonne, source, role]))]) :-
    % différentes causes de refus, dont certaines ne se découvrent qu'après lecture des fichiers (le gros fichier précède)
    base(Ts0, Srcs0),
    Gros = fichier('resultats/gros.bin', resultats_bruts, 'CC0'),
    cas_refus(Cas, Ts0, Srcs0, Gros, Ts, Srcs),
    motif_cas(Cas, Motif),
    campagne(W, Ts, Srcs, [], Res), attendre_refus(Res, W, Motif).

test(succes_dans_destination_vide_existante) :-
    base(Ts, Srcs), nouveau_dossier(W), preparer(W, Ts, Srcs),
    atomic_list_concat([W, '/p/vide'], Dest), make_directory(Dest),
    archiver(W, [dest(Dest)], Res), attendre_succes(Res).

test(destination_non_vide_refusee_et_intacte) :-
    base(Ts, Srcs), nouveau_dossier(W), preparer(W, Ts, Srcs),
    atomic_list_concat([W, '/p/occupe'], Dest), make_directory(Dest),
    atomic_list_concat([Dest, '/precieux.txt'], F), ecrire_contenu(F, "ne pas toucher\n"),
    archiver(W, [dest(Dest)], res(Code, _, Err, _)),
    assertion(Code =:= 1), assertion(Err \== ""),
    directory_files(Dest, Fs), subtract(Fs, ['.', '..'], R), assertion(R == ['precieux.txt']),
    read_file_to_string(F, S, [encoding(utf8)]), assertion(S == "ne pas toucher\n").

test(usage_sans_argument_code_2) :-
    script('archiver_campagne.pl', Script), swipl_script(Script, [], Code, _, Err),
    assertion(Code =:= 2), assertion(Err \== "").

test(description_absente_refusee) :-
    nouveau_dossier(W), atom_concat(W, '/p', P), make_directory_path(P), atom_concat(W, '/src', S), make_directory_path(S),
    atom_concat(P, '/sortie', Dest), atom_concat(W, '/nexiste_pas.pl', D),
    script('archiver_campagne.pl', Script), swipl_script(Script, [D, S, Dest], Code, _, Err),
    assertion(Code =:= 1), assertion(Err \== ""), assertion(\+ exists_directory(Dest)).

:- end_tests(atomicite).

motif_cas(licence, "licence_tiers_non_verifiee").
motif_cas(sha, "sha256_different").
motif_cas(cloisonne, "chemin_cloisonne").
motif_cas(source, "source_absente").
motif_cas(role, "role_exige_absent").

cas_refus(licence, Ts0, Srcs0, Gros, [Gros, fichier('mesures/sl.txt', mesures, tiers_non_verifiee)|Ts0],
          ['resultats/gros.bin'-taille(2200000, 4), 'mesures/sl.txt'-"x\n"|Srcs0]).
cas_refus(sha, Ts0, Srcs0, Gros,
          [Gros, fichier('mesures/sl.txt', mesures, 'CC0', [sha256('0000000000000000000000000000000000000000000000000000000000000000')])|Ts0],
          ['resultats/gros.bin'-taille(2200000, 4), 'mesures/sl.txt'-"x\n"|Srcs0]).
cas_refus(cloisonne, Ts0, Srcs0, Gros, [Gros, fichier('jeux/banc_scelle/x.txt', mesures, 'CC0')|Ts0],
          ['resultats/gros.bin'-taille(2200000, 4)|Srcs0]).
cas_refus(source, Ts0, Srcs0, Gros, [Gros, fichier('mesures/fantome.txt', mesures, 'CC0')|Ts0],
          ['resultats/gros.bin'-taille(2200000, 4)|Srcs0]).
cas_refus(role, Ts0, Srcs0, Gros, [Gros|Ts], ['resultats/gros.bin'-taille(2200000, 4)|Srcs0]) :-
    sans_role(consignes, Ts0, Ts).

% ---------------------------------------------------------------------------------------------------------------------
% le vérificateur (§ 6)
% ---------------------------------------------------------------------------------------------------------------------
:- begin_tests(verificateur).

test(archive_intacte_code_0_aucun_ecart) :-
    modele(Dest), verifier(Dest, [], ver(Code, Out, _, Ecarts)),
    assertion(Code =:= 0), assertion(Ecarts == []), assertion(Out \== "").

test(archive_intacte_deux_fois_meme_resultat) :-
    modele(Dest), verifier(Dest, [], V1), verifier(Dest, [], V2), assertion(V1 == V2).

test(octet_altere_en_clair) :-
    copie_modele(A), fichier_de(A, "unites.txt", F), alterer_octet(F, 3),
    verifier(A, [], ver(Code, _, _, Ecarts)),
    assertion(Code =:= 1), assertion(ligne_ecart_mentionne(Ecarts, "unites.txt")).

test(octet_altere_dans_un_membre_d_archive) :-
    copie_modele(A), archive_du_gros(A, Arch, Membre), alterer_membre(Arch, Membre, 123456),
    verifier(A, [], ver(Code, _, _, Ecarts)),
    assertion(Code =:= 1), assertion(ligne_ecart_mentionne(Ecarts, "gros.jsonl")).

test(fichier_manquant) :-
    copie_modele(A), fichier_de(A, "guide.md", F), delete_file(F),
    verifier(A, [], ver(Code, _, _, Ecarts)),
    assertion(Code =:= 1), assertion(ligne_ecart_mentionne(Ecarts, "guide.md")).

test(archive_manquante) :-
    copie_modele(A), archive_du_gros(A, F, _), delete_file(F),
    verifier(A, [], ver(Code, _, _, Ecarts)),
    assertion(Code =:= 1), assertion(Ecarts \== []).

test(fichier_en_trop) :-
    copie_modele(A), intrus_de(A, F), ecrire_contenu(F, "intrus\n"),
    verifier(A, [], ver(Code, _, _, Ecarts)),
    assertion(Code =:= 1), assertion(ligne_ecart_mentionne(Ecarts, "intrus.txt")).

test(sha256_faux_dans_le_manifeste) :-
    copie_modele(A),
    modifier_manifeste(A, remplacer_sha("chiffres.json", "0000000000000000000000000000000000000000000000000000000000000000")),
    verifier(A, [], ver(Code, _, _, Ecarts)),
    assertion(Code =:= 1), assertion(ligne_ecart_mentionne(Ecarts, "chiffres.json")).

test(taille_fausse_dans_le_manifeste) :-
    copie_modele(A), modifier_manifeste(A, remplacer_champ("chiffres.json", taille, 999999)),
    verifier(A, [], ver(Code, _, _, Ecarts)),
    assertion(Code =:= 1), assertion(ligne_ecart_mentionne(Ecarts, "chiffres.json")).

test(liste_complete_des_ecarts) :-
    % cinq défauts à la fois : le vérificateur les donne tous, pas seulement le premier
    copie_modele(A),
    fichier_de(A, "unites.txt", F1), alterer_octet(F1, 1),
    fichier_de(A, "guide.md", F2), delete_file(F2),
    intrus_de(A, F3), ecrire_contenu(F3, "intrus\n"),
    modifier_manifeste(A, remplacer_sha("chiffres.json", "0000000000000000000000000000000000000000000000000000000000000000")),
    archive_du_gros(A, Arch, Membre), alterer_membre(Arch, Membre, 99),
    verifier(A, [], ver(Code, _, _, Ecarts)),
    assertion(Code =:= 1),
    length(Ecarts, N), assertion(N >= 5),
    forall(member(Nom, ["unites.txt", "guide.md", "intrus.txt", "chiffres.json", "gros.jsonl"]),
           assertion(ligne_ecart_mentionne(Ecarts, Nom))).

test(le_dossier_n_est_pas_modifie_par_la_verification) :-
    copie_modele(A), fichier_de(A, "unites.txt", F), alterer_octet(F, 3),
    intrus_de(A, F3), ecrire_contenu(F3, "intrus\n"),
    empreintes_dossier(A, Avant), verifier(A, [], _), empreintes_dossier(A, Apres),
    assertion(Avant == Apres).

test(manifeste_absent_sortie_non_nulle) :-
    nouveau_dossier(W), atom_concat(W, '/vide', D), make_directory_path(D),
    verifier(D, [], ver(Code, _, _, _)), assertion(Code =\= 0).

test(manifeste_illisible_sortie_non_nulle) :-
    nouveau_dossier(W), atom_concat(W, '/c', D), make_directory_path(D),
    atom_concat(D, '/CAMPAGNE.json', M), ecrire_contenu(M, "{ pas du json"),
    verifier(D, [], ver(Code, _, _, _)), assertion(Code =\= 0).

test(usage_sans_argument_code_2) :-
    script('verifier_campagne.pl', Script), swipl_script(Script, [], Code, _, _), assertion(Code =:= 2).

test(role_retire_du_manifeste_et_du_disque) :-
    copie_modele(A),
    modifier_manifeste(A, retirer_role(consignes)),
    atomic_list_concat([A, '/consignes'], D), delete_directory_and_contents(D),
    verifier(A, [], ver(Code, _, _, Ecarts)),
    assertion(Code =:= 1), assertion(ligne_ecart_mentionne(Ecarts, "consignes")).

test(role_declare_sans_objet_et_present_est_un_ecart) :-
    copie_modele(A),
    modifier_manifeste(A, ajouter_sans_objet(population, "à tort")),
    verifier(A, [], ver(Code, _, _, Ecarts)),
    assertion(Code =:= 1), assertion(ligne_ecart_mentionne(Ecarts, "population")).

test(role_retire_mais_declare_sans_objet_est_conforme) :-
    copie_modele(A),
    modifier_manifeste(A, [M0, M]>>( retirer_role(adjudications, M0, M1), ajouter_sans_objet(adjudications, "aucun désaccord", M1, M) )),
    atomic_list_concat([A, '/adjudications'], D), delete_directory_and_contents(D),
    verifier(A, [], ver(Code, Out, _, Ecarts)),
    (   Code =:= 0 -> true ; throw(attendu_conforme(Code, Out, Ecarts)) ).

test(licence_absente_dans_le_manifeste) :-
    copie_modele(A), modifier_manifeste(A, remplacer_champ("chiffres.json", licence, "")),
    verifier(A, [], ver(Code, _, _, Ecarts)),
    assertion(Code =:= 1), assertion(Ecarts \== []).

test(licence_tierce_non_verifiee_dans_le_manifeste) :-
    copie_modele(A), modifier_manifeste(A, remplacer_champ("chiffres.json", licence, "tiers_non_verifiee")),
    verifier(A, [], ver(Code, _, _, Ecarts)),
    assertion(Code =:= 1), assertion(Ecarts \== []).

test(chemin_cloisonne_dans_le_manifeste) :-
    % le fichier est déplacé avec son chemin : seul le cloisonnement est en cause
    copie_modele(A),
    fichier_de(A, "chiffres.json", F),
    atomic_list_concat([A, '/mesures/jeux/banc_qualif'], D), make_directory_path(D),
    atomic_list_concat([D, '/chiffres.json'], F2), rename_file(F, F2),
    modifier_manifeste(A, remplacer_champ("chiffres.json", chemin, "mesures/jeux/banc_qualif/chiffres.json")),
    verifier(A, [], ver(Code, _, _, Ecarts)),
    assertion(Code =:= 1), assertion(Ecarts \== []).

test(scelle_vrai_dans_le_manifeste_est_un_ecart) :-
    % une campagne de développement déclare scelle: false
    copie_modele(A), modifier_manifeste(A, [M0, M]>>( get_dict(cloisonnement, M0, C0), put_dict(scelle, C0, true, C), put_dict(cloisonnement, M0, C, M) )),
    verifier(A, [], ver(Code, _, _, Ecarts)),
    assertion(Code =:= 1), assertion(Ecarts \== []).

test(empreinte_interdite_dans_une_archive_intacte) :-
    copie_modele(A), fichier_de(A, "unites.txt", F), sha_fichier(F, H),
    verifier(A, [interdites([H])], ver(Code, _, _, Ecarts)),
    assertion(Code =:= 1), assertion(Ecarts \== []).

test(empreinte_interdite_d_un_membre_d_archive) :-
    copie_modele(A), archive_du_gros(A, Arch, Membre),
    nouveau_dossier(W), format(atom(Cmd), 'tar -xJf ~w -C ~w', [Arch, W]), sh(Cmd),
    atomic_list_concat([W, '/', Membre], F), sha_fichier(F, H),
    verifier(A, [interdites([H])], ver(Code, _, _, Ecarts)),
    assertion(Code =:= 1), assertion(Ecarts \== []).

test(liste_d_empreintes_interdites_fournie_mais_vide_refusee_par_le_verificateur) :-
    % même règle pour le vérificateur : une erreur, pas un « aucun écart »
    copie_modele(A), verifier(A, [interdites([])], ver(Code, Out, Err, _)),
    assertion(Code =\= 0), assertion(\+ sub_string(Out, _, _, _, "aucun écart")), assertion((Out \== "" ; Err \== "")).

test(empreinte_non_interdite_dans_une_archive_intacte) :-
    copie_modele(A),
    verifier(A, [interdites(['3333333333333333333333333333333333333333333333333333333333333333'])], ver(Code, _, _, Ecarts)),
    assertion(Code =:= 0), assertion(Ecarts == []).

test(protocole_absent_sans_sans_objet_est_un_ecart) :-
    copie_modele(A), modifier_manifeste(A, [M0, M]>>put_dict(protocole, M0, null, M)),
    verifier(A, [], ver(Code, _, _, Ecarts)),
    assertion(Code =:= 1), assertion(Ecarts \== []).

test(protocole_sans_objet_avec_consignes_conforme) :-
    copie_modele(A),
    modifier_manifeste(A, [M0, M]>>( put_dict(protocole, M0, null, M1), ajouter_sans_objet(protocole, "campagne antérieure", M1, M) )),
    verifier(A, [], ver(Code, Out, _, Ecarts)),
    (   Code =:= 0 -> true ; throw(attendu_conforme(Code, Out, Ecarts)) ).

test(protocole_sans_objet_sans_consignes_est_un_ecart) :-
    copie_modele(A),
    modifier_manifeste(A, [M0, M]>>( put_dict(protocole, M0, null, M1), ajouter_sans_objet(protocole, "campagne antérieure", M1, M2),
                                      retirer_role(consignes, M2, M) )),
    atomic_list_concat([A, '/consignes'], D), delete_directory_and_contents(D),
    verifier(A, [], ver(Code, _, _, Ecarts)),
    assertion(Code =:= 1), assertion(Ecarts \== []).

:- end_tests(verificateur).

empreintes_dossier(D, Paires) :-
    fichiers_dossier(D, Rels),
    findall(R-H-T, ( member(R, Rels), atomic_list_concat([D, '/', R], F), sha_fichier(F, H), time_file(F, T) ), Paires).

% transformations de manifeste
remplacer_sha(Base, Hex, M0, M) :- remplacer_champ(Base, sha256, Hex, M0, M).
remplacer_champ(Base, K, V, M0, M) :-
    get_dict(fichiers, M0, L0),
    maplist(champ_si_chemin(Base, K, V), L0, L),
    put_dict(fichiers, M0, L, M).
champ_si_chemin(Base, K, V, F0, F) :-
    get_dict(chemin, F0, C), txt(C, CS),
    (   sub_string(CS, _, _, 0, Base) -> put_dict(K, F0, V, F) ; F = F0 ).

% chemin_de(+Archive, +Base, -Chemin) : le chemin du manifeste du fichier dont le chemin se termine par Base
chemin_de(A, Base, Chemin) :-
    lire_manifeste(A, M), get_dict(fichiers, M, L),
    member(F, L), get_dict(chemin, F, C), txt(C, Chemin), sub_string(Chemin, _, _, 0, Base), !.
fichier_de(A, Base, Path) :- chemin_de(A, Base, C), atomic_list_concat([A, '/', C], Path).
intrus_de(A, F) :- fichier_de(A, "unites.txt", U), file_directory_name(U, Dd), atomic_list_concat([Dd, '/intrus.txt'], F).
% l'archive tar.xz qui porte gros.jsonl et le nom du membre (le chemin du manifeste)
archive_du_gros(A, Archive, Membre) :-
    lire_manifeste(A, M), get_dict(fichiers, M, L),
    member(F, L), get_dict(chemin, F, C), txt(C, Membre0), sub_string(Membre0, _, _, 0, "gros.jsonl"), !,
    get_dict(forme, F, Fo), archive_de_forme(A, Fo, Archive), atom_string(Membre, Membre0).
retirer_role(R, M0, M) :-
    get_dict(fichiers, M0, L0), atom_string(R, RS),
    exclude({RS}/[F]>>( get_dict(role, F, V), txt(V, RS) ), L0, L),
    put_dict(fichiers, M0, L, M).
ajouter_sans_objet(R, Raison, M0, M) :-
    get_dict(sans_objet, M0, L0), atom_string(R, RS),
    append(L0, [_{role: RS, raison: Raison}], L),
    put_dict(sans_objet, M0, L, M).

% ---------------------------------------------------------------------------------------------------------------------
% propriétés générales sur des campagnes tirées au hasard (graine fixée, ou ARCHIVES_SPEC_GRAINE)
% ---------------------------------------------------------------------------------------------------------------------

est_terme_fichier(fichier(_, _, _)).

% un contenu d'octets arbitraires (0 à 255)
octets_aleatoires(N, Codes) :- length(Codes, N), maplist([C]>>random_between(0, 255, C), Codes).

taille_aleatoire(grand, T) :- random_between(0, 1000, K), T is 2097153 + K.
taille_aleatoire(moyen, T) :- random_between(1900000, 1999999, T).
taille_aleatoire(petit, T) :- random_between(0, 5000, T).

% campagne_aleatoire(-Termes, -Sources, -Tailles) ; Tailles : liste Role/Chemin-Taille
campagne_aleatoire(Ts, Srcs, Infos) :-
    base(Ts0, _), exclude(est_terme_fichier, Ts0, Entete),
    roles_fichiers(Rs),
    findall(R-I, ( member(R, Rs), random_between(1, 3, K), between(1, K, I) ), Slots),
    length(Slots, NS),
    random_between(1, NS, IGrand), random_between(1, NS, IMoyen0),
    (   IMoyen0 =:= IGrand -> IMoyen is (IGrand mod NS) + 1 ; IMoyen = IMoyen0 ),
    random_between(0, 2, Pg), random_between(0, 1, Pm),
    findall(F-S-Cl-Contenu,
            ( nth1(Pos, Slots, R-I),
              ( Pos =:= IGrand, Pg > 0 -> Cl = grand ; Pos =:= IMoyen, Pm > 0 -> Cl = moyen ; Cl = petit ),
              taille_aleatoire(Cl, S),
              format(atom(F), '~w/f~d.dat', [R, I]),
              (   S =< 20000 -> octets_aleatoires(S, Cs), Contenu = octets(Cs)
              ;   random_between(0, 50, G), Contenu = taille(S, G) ) ),
            Dets),
    findall(fichier(F, R, 'CC0'), ( member(F-_-_-_, Dets), atomic_list_concat([R|_], '/', F) ), Fs),
    append(Entete, Fs, Ts),
    findall(F-Contenu, member(F-_-_-Contenu, Dets), Srcs),
    findall(F-(S-Cl), member(F-S-Cl-_, Dets), Infos).

forme_attendue(grand, archive).
forme_attendue(moyen, clair).
forme_attendue(petit, clair).

entree_du_chemin(M, F, E) :-
    get_dict(fichiers, M, L), atom_string(F, FS),
    member(E, L), get_dict(chemin, E, C), txt(C, CS), sub_string(CS, _, _, 0, FS), !.

:- begin_tests(proprietes).

test(propriete_determinisme_et_formes_sur_campagnes_aleatoires) :-
    graine(S0), S is S0 + 1, set_random(seed(S)),
    forall(between(1, 3, _),
           ( campagne_aleatoire(Ts, Srcs, Infos),
             nouveau_dossier(W), preparer(W, Ts, Srcs),
             atom_concat(W, '/p1/s', D1), atom_concat(W, '/p2/s', D2),
             archiver(W, [dest(D1)], R1), attendre_succes(R1),
             random_between(946684800, 1700000000, Date),
             random_member(Mode, [600, 644, 755]),
             atom_concat(W, '/src', Src),
             format(atom(C1), "find ~w -type f -exec touch -d @~w {} + && find ~w -type f -exec chmod ~w {} +", [Src, Date, Src, Mode]),
             sh(C1),
             archiver(W, [dest(D2)], R2), attendre_succes(R2),
             empreintes_arbre_rel(D1, P1), empreintes_arbre_rel(D2, P2),
             assertion(P1 == P2),
             lire_manifeste(D1, M),
             forall(member(F-(Taille-Cl), Infos),
                    ( entree_du_chemin(M, F, E), get_dict(taille, E, T), assertion(T =:= Taille),
                      get_dict(forme, E, Fo), txt(Fo, FoS), forme_attendue(Cl, Att),
                      (   Att == clair -> assertion(FoS == "clair") ; assertion(sub_string(FoS, 0, _, _, "archive:")) ) )),
             verifier(D1, [], ver(Code, _, _, Ecarts)),
             (   Code =:= 0, Ecarts == [] -> true ; throw(verification_inattendue(W, Code, Ecarts)) ) )).

test(propriete_toute_alteration_est_detectee) :-
    graine(S0), S is S0 + 2, set_random(seed(S)),
    forall(between(1, 4, _),
           ( campagne_aleatoire(Ts, Srcs, Infos),
             nouveau_dossier(W), preparer(W, Ts, Srcs),
             atom_concat(W, '/p/s', D), archiver(W, [dest(D)], R), attendre_succes(R),
             lire_manifeste(D, M),
             findall(F, ( member(F-(T-_), Infos), T > 0 ), Candidats),
             Candidats \== [],
             random_member(Cible, Candidats),
             random_between(0, 100000000, Offset),
             entree_du_chemin(M, Cible, E), get_dict(forme, E, Fo), get_dict(chemin, E, Ch), txt(Ch, ChS),
             (   txt(Fo, "clair") -> atomic_list_concat([D, '/', ChS], Fichier), alterer_octet(Fichier, Offset)
             ;   archive_de_forme(D, Fo, Arch), atom_string(Membre, ChS), alterer_membre(Arch, Membre, Offset) ),
             verifier(D, [], ver(Code, _, _, Ecarts)),
             assertion(Code =:= 1),
             assertion(ligne_ecart_mentionne(Ecarts, Cible)) )).

:- end_tests(proprietes).

empreintes_arbre_rel(D, Paires) :-
    fichiers_dossier(D, Rels),
    findall(R-H, ( member(R, Rels), atomic_list_concat([D, '/', R], F), sha_fichier(F, H) ), Paires).
