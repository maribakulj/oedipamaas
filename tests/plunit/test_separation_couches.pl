:- encoding(utf8).
/*  SÉPARATION DES TROIS COUCHES : la figure (oedipamaas/socle/, avec k/ et regles/), le canal A⁻ des sujets déclarés (oedipamaas/sujets/,
    docs/CANAL_SUJETS.md) et le prototype narratif N (données seules, hors dépôt : /home/user/donnees/ressources/n_prototype/, SCHEMA.md).

    SPÉCIFICATION GARDÉE (décisions de la propriétaire) :
      (22/12) « Maintenir le canal des sujets déclarés et le prototype narratif comme composants distincts. Ne pas transférer
              automatiquement les faits entre ces couches. »
      (20/12) « La non-interférence de la sortie figurative principale reste stricte. Les relations entre les canaux doivent être
              représentées explicitement, sans transfert automatique des statuts. »
    Précisée par docs/CANAL_SUJETS.md : § 1 (processus distinct ; aucun transfert de statut, CR-LIENS ; le canal n'a besoin ni de K, ni de
    l'analyseur, ni du noyau), § 2 (le canal ne lit que id, langue et les déclarations ; « tout autre champ est ignoré »), § 5 (aucun statut
    des sujets n'est sur l'échelle de la figure ; aucun ne vaut etabli), § 7 (une correspondance ne change aucun statut) ; SCHEMA.md du
    prototype N (« aucun lien avec le moteur à ce stade »).

    Groupes : couche_n (aucun code ne nomme ni ne lit N ; aucun fait de N recopié) ; couche_dependances (aucun chargement entre la figure et
    le canal, dans les deux sens, sur TOUT oedipamaas/, sous-dossiers compris : complète le groupe `separation` de test_sujets_impl.pl, qui
    ne garde que socle/) ; couche_statuts (comportement : statuts de figure refusés par le canal, champs de figure ignorés à l'entrée, aucun
    statut transporté par les correspondances).

    Pas de recherche textuelle des mots de statut (etabli, conditionnel...) dans le canal : ses commentaires les nomment pour les exclure
    (« aucun ne vaut etabli ») ; une telle garde donnerait des faux positifs sans rien prouver. Le non-transfert est gardé par le
    comportement. Limite des recherches textuelles : un chemin assemblé à partir de morceaux (« n_ » + « prototype ») ou un parcours de tout
    ressources/ n'est pas vu.

    Ni base, ni UDPipe, ni donnée requise. Graine des générateurs : 20261222, ou OEDIPAMAAS_GRAINE. */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(readutil)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(pcre)).
:- use_module(library(crypto)).
:- use_module(library(json)).
:- use_module(library(prolog_xref)).
:- use_module('../../oedipamaas/sujets/schema_sujets', [valider_ligne/2]).

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).
racine(R) :- dossier_des_tests(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R).
sous_racine(Rel, P) :- racine(R), directory_file_path(R, Rel, P).

% --- outils ------------------------------------------------------------------------------------------------------------------------------
% tous les fichiers d'un dossier, sous-dossiers compris (hors caches de Python)
fichiers(D, Fs) :-
    findall(F, ( directory_member(D, F, [recursive(true), include_hidden(true), exclude_directory('__pycache__')]),
                 exists_file(F), \+ file_name_extension(_, pyc, F) ), Fs0),
    sort(Fs0, Fs).

dans(Dossier, F) :- atom_concat(Dossier, '/', P), sub_atom(F, 0, _, _, P).

% en octets : les motifs cherchés sont en ASCII
contenu_minuscule(F, S) :-
    setup_call_cleanup(open(F, read, I, [encoding(octet)]), read_string(I, _, S0), close(I)),
    string_lower(S0, S).

% ce qui, dans un fichier, désigne le prototype N : son dossier, ses fichiers, ou un identifiant de fait recopié (SCHEMA.md, colonne id)
motif_n(dossier, S) :- sub_string(S, _, _, _, "n_prototype").
motif_n(fichier_de_faits, S) :- sub_string(S, _, _, _, "faits.tsv").
motif_n(identifiant_de_fait, S) :-
    re_match("\\bn[0-9][0-9a-z()+.]*-(lsg1910|kjv1769|ovide_[a-z]+_[a-z]+[0-9]{4})-[0-9]{3}", S).

fautes_n(Dossier, Fautes) :-
    fichiers(Dossier, Fs),
    findall(F-M, ( member(F, Fs), contenu_minuscule(F, S), motif_n(M, S) ), Fautes).

% ce qui, dans un fichier hors du canal, nomme le canal
motif_canal(M) :- member(M, ["oedipamaas/sujets", "../sujets", "canal_sujets", "commande_sujets", "table_sujets", "protocole_sujets",
                             "calcul_correspondances", "schema_sujets"]).

% noms_du_canal(+Racine, -Fautes) : les fichiers de Racine/oedipamaas, hors sujets/, qui nomment le canal
noms_du_canal(R, Fautes) :-
    directory_file_path(R, oedipamaas, O), directory_file_path(O, sujets, Canal),
    fichiers(O, Fs),
    findall(F-M, ( member(F, Fs), \+ dans(Canal, F), contenu_minuscule(F, S), motif_canal(M), sub_string(S, _, _, _, M) ), Fautes).

% les fichiers que charge F : par les prédicats importés ET par les directives de chargement (un import vide, un fichier sans module, un
% include n'importent aucun prédicat). Signature : xref_uses_file(Source, Spec, Chemin). Le référenceur rend '<not_found>' pour un fichier
% qui n'est pas un module : la spécification est alors résolue ici, depuis le dossier de F.
charge(F, P) :- xref_defined(F, _, imported(P)).
charge(F, P) :- xref_uses_file(F, Spec, P0), ( P0 \== '<not_found>' -> P = P0 ; resoudre(F, Spec, P) ).

resoudre(F, Spec, P) :-
    file_directory_name(F, D),
    absolute_file_name(Spec, P, [file_type(prolog), access(read), relative_to(D), file_errors(fail), solutions(first)]).

chargements(F, Ps) :- xref_source(F, [silent(true)]), findall(P, charge(F, P), Ps0), sort(Ps0, Ps).

sources_pl(D, Fs) :- fichiers(D, Fs0), include([F]>>file_name_extension(_, pl, F), Fs0, Fs).

% figure_charge_le_canal(+Racine, -Fautes) : Fichier-Chargé, Fichier hors sujets/, Chargé dans sujets/
figure_charge_le_canal(R, Fautes) :-
    directory_file_path(R, oedipamaas, O), directory_file_path(O, sujets, Canal),
    sources_pl(O, Fs),
    findall(F-P, ( member(F, Fs), \+ dans(Canal, F), chargements(F, Ps), member(P, Ps), dans(Canal, P) ), Fautes).

% chemins relatifs du canal vers le reste du moteur, où qu'ils soient écrits (un consult dans un corps de clause n'est pas une directive)
motif_moteur(M) :- member(M, ["../socle", "../k/", "../regles"]).

chemins_vers_le_moteur(R, Fautes) :-
    directory_file_path(R, oedipamaas, O), directory_file_path(O, sujets, Canal),
    fichiers(Canal, Fs),
    findall(F-M, ( member(F, Fs), contenu_minuscule(F, S), motif_moteur(M), sub_string(S, _, _, _, M) ), Fautes).

% le_canal_charge_le_moteur(+Racine, -Fautes) : Fichier de sujets/ qui charge un fichier de oedipamaas/ hors de sujets/
le_canal_charge_le_moteur(R, Fautes) :-
    directory_file_path(R, oedipamaas, O), directory_file_path(O, sujets, Canal),
    sources_pl(Canal, Fs),
    findall(F-P, ( member(F, Fs), chargements(F, Ps), member(P, Ps), dans(O, P), \+ dans(Canal, P) ), Fautes).

ecrire_texte(F, T) :-
    file_directory_name(F, D), make_directory_path(D),
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]), write(O, T), close(O)).

lire_texte(F, S) :- setup_call_cleanup(open(F, read, I, [encoding(utf8)]), read_string(I, _, S), close(I)).

arbre_temporaire(Fichiers, D) :-
    tmp_file(separation, D), make_directory(D),
    forall(member(Rel-T, Fichiers), ( directory_file_path(D, Rel, F), ecrire_texte(F, T) )).

avec_arbre(Fichiers, D, But) :-
    setup_call_cleanup(arbre_temporaire(Fichiers, D), But, delete_directory_and_contents(D)).

% ===============================================================================================================================
:- begin_tests(couche_n).

% non-vacuité : la recherche parcourt bien les trois couches et les outils, sous-dossiers compris
test(la_recherche_parcourt_les_fichiers_attendus) :-
    sous_racine(oedipamaas, O), sous_racine(outils, Ou), fichiers(O, F1), fichiers(Ou, F2), append(F1, F2, Fs),
    forall(member(Rel, ['oedipamaas/socle/commande.pl', 'oedipamaas/sujets/commande_sujets.pl', 'oedipamaas/k/construire.pl',
                        'oedipamaas/k/configs/ci.pl', 'oedipamaas/moteur.py', 'outils/sujets/acquisition_wikidata.py',
                        'outils/ci/construire_base_ci.sh']),
           ( sous_racine(Rel, P), assertion(memberchk(P, Fs)) )).

test(aucun_fichier_du_moteur_ne_nomme_le_prototype_n) :-
    sous_racine(oedipamaas, D), fautes_n(D, Fautes), assertion(Fautes == []).

test(aucun_outil_ne_nomme_le_prototype_n) :-
    sous_racine(outils, D), fautes_n(D, Fautes), assertion(Fautes == []).

% négatif : la recherche voit un chemin, un chemin assemblé par os.path.join, un nom de fichier, un fait recopié, en sous-dossier
test(la_recherche_voit_chaque_forme_de_lecture_de_n) :-
    avec_arbre(['a.pl'-":- consult('/home/user/donnees/ressources/n_prototype/SCHEMA.md').\n",
                'k/configs/b.pl'-"source(n, 'ressources/N_Prototype').\n",
                'c.py'-"p = os.path.join('donnees', 'ressources', 'n_prototype')\n",
                'd.sh'-"cut -f6 faits.tsv\n",
                'e.pl'-"fait('N73D6-kjv1769-001', participant(christ)).\n",
                'f.tsv'-"N94P21-ovide_lat_magnus1892-012\t94P21\n"],
               D,
               ( fautes_n(D, Fautes),
                 findall(B-M, ( member(F-M, Fautes), file_base_name(F, B) ), BMs0), sort(BMs0, BMs),
                 assertion(BMs == ['a.pl'-dossier, 'b.pl'-dossier, 'c.py'-dossier, 'd.sh'-fichier_de_faits,
                                   'e.pl'-identifiant_de_fait, 'f.tsv'-identifiant_de_fait]) )).

% limite : parler du prototype narratif, d'un épisode ou d'un fait de récit n'est pas le lire
test(les_voisins_ne_sont_pas_des_fautes) :-
    avec_arbre(['a.pl'-"% le prototype narratif N reste distinct ; recit(E, V) ; N73D6 ; connaissance_non_attestee ; lsg1910\n",
                'b.py'-"prototype = 'narratif'; faits = 'faits_attestes.pl'\n"],
               D, ( fautes_n(D, Fautes), assertion(Fautes == []) )).

% « données seules hors dépôt, sans aucun code » (sauté si les données sont absentes : CI)
test(le_prototype_n_ne_contient_aucun_code,
     [condition(exists_directory('/home/user/donnees/ressources/n_prototype'))]) :-
    fichiers('/home/user/donnees/ressources/n_prototype', Fs), assertion(Fs \== []),
    include([F]>>( file_name_extension(_, E, F), memberchk(E, [pl, plt, pro, py, sh, so]) ), Fs, Code),
    assertion(Code == []).

:- end_tests(couche_n).

% ===============================================================================================================================
:- begin_tests(couche_dependances).

% non-vacuité : le détecteur voit les chargements réels de chaque côté
test(le_detecteur_voit_les_chargements_reels) :-
    sous_racine('oedipamaas/sujets/canal_sujets.pl', C), sous_racine('oedipamaas/sujets/designation.pl', Des),
    chargements(C, Ps), assertion(memberchk(Des, Ps)),
    sous_racine('oedipamaas/socle/commande.pl', Cmd), sous_racine('oedipamaas/socle', Socle),
    chargements(Cmd, Qs), assertion(( member(Q, Qs), dans(Socle, Q) )).

test(rien_hors_du_canal_ne_le_charge) :-
    racine(R), figure_charge_le_canal(R, Fautes), assertion(Fautes == []).

test(rien_hors_du_canal_ne_le_nomme) :-
    racine(R), noms_du_canal(R, Fautes), assertion(Fautes == []).

test(le_canal_ne_charge_rien_du_reste_du_moteur) :-
    racine(R), le_canal_charge_le_moteur(R, Fautes), assertion(Fautes == []).

test(le_canal_n_ecrit_aucun_chemin_vers_le_reste_du_moteur) :-
    racine(R), chemins_vers_le_moteur(R, Fautes), assertion(Fautes == []).

% à l'exécution : les modules du canal, chargés dans un processus neuf, n'entraînent aucun autre fichier de oedipamaas/ (transitivement)
test(a_l_execution_le_canal_ne_charge_que_le_canal) :-
    sous_racine(oedipamaas, O), directory_file_path(O, sujets, Canal), sources_pl(Canal, Fs0),
    exclude([F]>>( contenu_minuscule(F, S), sub_string(S, _, _, _, "initialization(main, main)") ), Fs0, Fs),
    assertion(Fs \== []),
    process_create(path(swipl),
                   [ '-q', '-g', 'current_prolog_flag(argv, A), maplist([F]>>load_files(F, []), A), forall(source_file(S), (write(S), nl))',
                     '-t', 'halt', '--' | Fs ],
                   [stdout(pipe(Out)), stderr(pipe(Err)), process(P), environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8'])]),
    read_string(Out, _, T), read_string(Err, _, E), close(Out), close(Err), process_wait(P, St),
    assertion(St == exit(0)), assertion(E == ""),
    split_string(T, "\n", "", Ls), maplist([L, A]>>atom_string(A, L), Ls, Charges),
    assertion(( member(C, Charges), dans(Canal, C) )),
    include({O, Canal}/[C]>>( dans(O, C), \+ dans(Canal, C) ), Charges, Intrus), assertion(Intrus == []).

% négatif : un import, un import vide, un fichier sans module, un include (dans les deux sens et depuis k/configs), un consult dans un corps
% de clause (par le texte) sont tous vus
test(chaque_forme_de_chargement_croise_est_vue) :-
    avec_arbre(['oedipamaas/sujets/m.pl'-":- module(m, [p/0]).\np.\n",
                'oedipamaas/sujets/donnees.pl'-"q(1).\n",
                'oedipamaas/sujets/x.pl'-":- use_module('../socle/s').\nr :- s.\n",
                'oedipamaas/sujets/y.pl'-":- consult('../regles/nu').\n",
                'oedipamaas/sujets/z.pl'-"v :- consult('../k/nu').\n",
                'oedipamaas/k/nu.pl'-"w(1).\n",
                'oedipamaas/regles/nu.pl'-"t(1).\n",
                'oedipamaas/socle/s.pl'-":- module(s, [s/0]).\ns.\n",
                'oedipamaas/socle/a.pl'-":- use_module('../sujets/m').\nu :- p.\n",
                'oedipamaas/socle/b.pl'-":- use_module('../sujets/m', []).\n",
                'oedipamaas/regles/c.pl'-":- ensure_loaded('../sujets/donnees').\n",
                'oedipamaas/k/configs/d.pl'-":- include('../../sujets/donnees').\n"],
               D,
               ( figure_charge_le_canal(D, F1), noms_de_base(F1, B1), assertion(B1 == ['a.pl', 'b.pl', 'c.pl', 'd.pl']),
                 le_canal_charge_le_moteur(D, F2), noms_de_base(F2, B2), assertion(B2 == ['x.pl', 'y.pl']),
                 chemins_vers_le_moteur(D, F4), noms_de_base(F4, B4), assertion(B4 == ['x.pl', 'y.pl', 'z.pl']),
                 noms_du_canal(D, F3), noms_de_base(F3, B3), assertion(B3 == ['a.pl', 'b.pl', 'c.pl', 'd.pl']) )).

% limite : un commentaire du canal qui nomme le socle pour l'exclure n'est pas un chargement ; les bibliothèques de SWI ne sont pas le moteur
test(un_commentaire_et_une_bibliotheque_ne_sont_pas_des_chargements) :-
    avec_arbre(['oedipamaas/sujets/m.pl'-"% aucun module de oedipamaas/socle/\n:- module(m, []).\n:- use_module(library(lists)).\n",
                'oedipamaas/socle/s.pl'-":- module(s, []).\n% les sujets d'une notation (sujets.pl) ne sont pas le canal\n"],
               D,
               ( figure_charge_le_canal(D, F1), assertion(F1 == []),
                 le_canal_charge_le_moteur(D, F2), assertion(F2 == []),
                 chemins_vers_le_moteur(D, F4), assertion(F4 == []),
                 noms_du_canal(D, F3), assertion(F3 == []) )).

:- end_tests(couche_dependances).

noms_de_base(Fautes, Bs) :- findall(B, ( member(F-_, Fautes), file_base_name(F, B) ), Bs0), sort(Bs0, Bs).

% ===============================================================================================================================
% Les statuts de la figure (docs/USAGES_SORTIE.md, § 3 ; docs/INTEGRATION_NOYAU.md, § 3 : liste fermée), plus les deux autres du
% vocabulaire du protocole (conditionnel_par_derivation, sans_suffisante).
statut_de_figure(S) :-
    member(S, ["etabli", "etablissable", "candidat", "conditionnel", "conditionnel_par_derivation", "contradictoire", "non_certifie",
               "suffisante_ecartee", "incomplet", "rejete_par_le_verificateur", "sans_suffisante", "suffisante_mal_formee"]).

% clés qui, dans une sortie de figure, portent un statut ou sa qualification (§ 3 du protocole)
cle_de_statut_de_figure(K) :- member(K, [statut, satisfaction, compilation, qualification, exploitabilite, exploitable, hypotheses]).

graine(G) :- ( getenv('OEDIPAMAAS_GRAINE', A), atom_number(A, G0), integer(G0) -> G = G0 ; G = 20261222 ).
semer :- graine(G), set_random(seed(G)), format(user_error, "separation_couches : graine ~d (OEDIPAMAAS_GRAINE)~n", [G]).

hexa("0123456789012345678901234567890123456789012345678901234567890123").

ligne_de_sujets(Doc, Statut, Notations, Ligne) :-
    hexa(H), format(string(Id), "~w/sujet/1", [Doc]),
    findall(_{source: "iconclass", id: N, langue: "fr", libelle: "l"}, member(N, Notations), Provs),
    Des = _{id: Id, declaration: "titre", chaine: "x", forme_normalisee: "x", statut: Statut, notations: Notations,
            provenance: Provs, regles: []},
    Ligne = _{canal: "sujets", protocole_sujets: "1.0", document: Doc, designations: [Des],
              versions: _{table: H, exclusions: H, regles: H}}.

% un code de figure avec un statut et une qualification tirés au hasard
code_de_figure(Notation, C) :-
    findall(S, statut_de_figure(S), Ss), random_member(St, Ss), random_member(B, [true, false]), random_member(V, ["V", "F", "B", "N"]),
    random_member(Comp, ["compilee", "partielle", "non_prise_en_charge"]),
    C = _{notation: Notation, satisfaction: _{statut: St, preuves: [_{belnap: V}]}, compilation: _{statut: Comp},
          qualification: _{famille_justifiee: B}, exploitabilite: _{exploitable: B, raison: St}, hypotheses: [_{nature: St}], complet: B}.

jsonl(F, Ls) :-
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]),
                       forall(member(L, Ls), ( json_write_dict(O, L, [width(0)]), nl(O) )), close(O)).

swipl_canal(Script, Args, Code, Err) :-
    racine(R), atomic_list_concat([R, '/oedipamaas/sujets/', Script], S),
    process_create(path(swipl), [S | Args], [stdout(null), stderr(pipe(E)), process(P), environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8'])]),
    read_string(E, _, Err), close(E), process_wait(P, exit(Code)).

% une table d'un seul libellé (§ 3 : libelle(Langue, Chaine, Notation)), avec son manifeste
table_minimale(D) :-
    directory_file_path(D, 'table_sujets.pl', F),
    ecrire_texte(F, "table_sujets_format('1').\nlibelle(fr, \"Judith et Holopherne\", '71U1').\n"),
    crypto_file_hash(F, Sha, [algorithm(sha256), encoding(octet)]),
    hexa(H),
    directory_file_path(D, 'table_sujets.manifeste.json', FM),
    jsonl(FM, [_{protocole_sujets: "1.0", type: "table_sujets", table: _{fichier: "table_sujets.pl", sha256: Sha},
                 exclusions: _{empreinte: H}, comptes: _{libelles_l1: 1, libelles_l2: 0}}]).

% canal(+Dir, +Nom, +Entrees, -Texte) : la sortie de la commande du canal, telle quelle
canal(D, Nom, Entrees, Texte) :-
    format(atom(E), '~w/~w.entree.jsonl', [D, Nom]), format(atom(S), '~w/~w.sortie.jsonl', [D, Nom]),
    jsonl(E, Entrees),
    swipl_canal('commande_sujets.pl', ['--entree', E, '--sortie', S, '--table', D], Code, Err),
    assertion(Code-Err == 0-""),
    lire_texte(S, Texte).

objets(Texte, Ds) :-
    split_string(Texte, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
    maplist([L, D]>>( atom_string(A, L), atom_json_dict(A, D, []) ), Ls, Ds).

champs_de_figure(Champs) :-
    random_between(0, 3, N), length(Cs, N),
    maplist([C]>>( random_member(Not, ["71U1", "71C131", "11H(JEROME)"]), code_de_figure(Not, C) ), Cs),
    findall(S, statut_de_figure(S), Ss), random_member(St, Ss),
    Champs = _{codes: Cs, statut: St, raisonneur: "noyau-0.4", recit: _{participant: "judith", statut: "connaissance_non_attestee"},
               designations: [_{statut: St, notations: ["71C131"]}], ecartes: []}.

avec_dossier(D, But) :-
    setup_call_cleanup(( tmp_file(statuts, D), make_directory(D) ), But, delete_directory_and_contents(D)).

% correspondances(+Dir, +Nom, +LignesFigure, +LignesSujets, -Texte)
correspondances(D, Nom, Figs, Suj, Texte) :-
    format(atom(F), '~w/~w.figure.jsonl', [D, Nom]), format(atom(S), '~w/~w.sujets.jsonl', [D, Nom]),
    format(atom(C), '~w/~w.corr.jsonl', [D, Nom]),
    jsonl(F, Figs), jsonl(S, Suj),
    lire_texte(F, F0), lire_texte(S, S0),
    swipl_canal('correspondances.pl', ['--figure', F, '--sujets', S, '--sortie', C], Code, Err),
    assertion(Code-Err == 0-""),
    lire_texte(F, F1), lire_texte(S, S1), assertion(F0 == F1), assertion(S0 == S1),     % aucune des deux couches n'est réécrite
    lire_texte(C, Texte).

% toutes les clés et toutes les chaînes d'une valeur JSON
dans_json(X, cle(K)) :- is_dict(X), dict_pairs(X, _, Ps), member(K-_, Ps).
dans_json(X, A) :- is_dict(X), !, dict_pairs(X, _, Ps), member(_-V, Ps), dans_json(V, A).
dans_json(X, A) :- is_list(X), !, member(V, X), dans_json(V, A).
dans_json(X, chaine(X)) :- string(X).

:- begin_tests(couche_statuts).

% § 5 : aucun statut des sujets n'est sur l'échelle de la figure
test(un_statut_du_canal_est_conforme) :-
    ligne_de_sujets("d", "designe_sous_hypothese(usage_conventionnel)", ["71U1"], L), valider_ligne(L, Es), assertion(Es == []).

test(aucun_statut_de_figure_n_est_admis_par_le_canal, [forall(statut_de_figure(S))]) :-
    ligne_de_sujets("d", S, ["71U1"], L), valider_ligne(L, Es), assertion(Es \== []).

% limite : ni un champ de figure ajouté à une désignation, ni un statut de figure glissé dans un terme du canal
test(ni_champ_ni_hypothese_de_figure_dans_une_designation) :-
    ligne_de_sujets("d", "designe_sous_hypothese(usage_conventionnel)", ["71U1"], L), get_dict(designations, L, [De]),
    forall(( cle_de_statut_de_figure(K), K \== statut ),
           ( put_dict(K, De, "etabli", De1), put_dict(designations, L, [De1], L1), valider_ligne(L1, Es), assertion(Es \== []) )),
    forall(member(S, ["designe_sous_hypothese(etabli)", "declare(etabli)", "ambigu(['71U1', '71U2'], [etabli])"]),
           ( ligne_de_sujets("d", S, ["71U1"], L2), valider_ligne(L2, Es2), assertion(Es2 \== []) )).

% § 2 : les codes, statuts et faits présents sur la ligne d'entrée sont ignorés ; la sortie est identique à l'octet
test(la_commande_du_canal_ignore_les_champs_de_figure_et_de_recit) :-
    semer,
    avec_dossier(D,
      ( table_minimale(D),
        findall(Id-T, ( between(1, 12, I), format(string(Id), "d~d", [I]), random_member(T, ["Judith et Holopherne", "Un paysage"]) ), Ps0),
        Ps = ["d0"-"Judith et Holopherne" | Ps0],
        findall(_{id: Id, langue: "fr", titre: T}, member(Id-T, Ps), Nus),
        maplist([Nu, Charge]>>( champs_de_figure(C), put_dict(C, Nu, Charge) ), Nus, Charges),
        canal(D, nu, Nus, T1), canal(D, charge, Charges, T2),
        assertion(T1 == T2),
        objets(T1, [O|_]), get_dict(designations, O, [Des]),                % non-vacuité : le canal désigne bien quelque chose
        get_dict(statut, Des, St), assertion(St == "designe_sous_hypothese(usage_conventionnel)"),
        get_dict(notations, Des, Ns), assertion(Ns == ["71U1"]) )).

% négatif : la comparaison est sensible à ce que le canal lit (la déclaration)
test(la_sortie_du_canal_depend_de_la_declaration) :-
    avec_dossier(D,
      ( table_minimale(D),
        canal(D, a, [_{id: "d", langue: "fr", titre: "Judith et Holopherne"}], T1),
        canal(D, b, [_{id: "d", langue: "fr", titre: "Un paysage"}], T2),
        assertion(T1 \== T2) )).

% limite : un code de figure etabli, sans déclaration, ne devient pas un sujet déclaré (aucun fait transféré)
test(sans_declaration_un_code_de_figure_ne_devient_pas_un_sujet) :-
    avec_dossier(D,
      ( table_minimale(D),
        C = _{notation: "71U1", satisfaction: _{statut: "etabli"}},
        canal(D, c, [_{id: "d", langue: "fr", codes: [C], recit: "Judith et Holopherne", description: "Judith et Holopherne",
                       texte: "Judith et Holopherne"}], T),
        objets(T, [O]), get_dict(designations, O, Designations), assertion(Designations == []) )).

% § 7, CR-LIENS : une correspondance relie sans porter ni changer un statut ; elle ne dépend d'aucun statut, d'aucun des deux côtés
test(les_correspondances_ne_portent_ni_ne_suivent_aucun_statut) :-
    semer,
    avec_dossier(D,
      ( findall(Doc, ( between(1, 10, I), format(string(Doc), "d~d", [I]) ), Docs),
        maplist([Doc, f(Doc, Ns)]>>( random_between(1, 3, K), length(Ns, K),
                                     maplist([N]>>random_member(N, ["71U1", "71U", "71U11", "25F23(LION)"]), Ns) ), Docs, Fs),
        Variante = {Fs}/[K, Figs, Suj]>>(
            maplist([f(Doc, Ns), L]>>( maplist(code_de_figure, Ns, Cs), L = _{protocole: "1.0", document: Doc, codes: Cs, erreur: null} ),
                    Fs, Figs),
            maplist({K}/[f(Doc, _), L]>>( nth0(K, ["designe_sous_hypothese(usage_conventionnel)", "declare(reference('genesis 22'))",
                                              "designe_sous_hypothese(usage_conventionnel, designation_partielle(prefixe_de_titre))"], S),
                                     ligne_de_sujets(Doc, S, ["71U1"], L) ), Fs, Suj) ),
        call(Variante, 0, F0, S0), correspondances(D, v0, F0, S0, T0),
        forall(between(1, 2, K), ( call(Variante, K, Fk, Sk), format(atom(Nom), 'v~d', [K]),
                                   correspondances(D, Nom, Fk, Sk, Tk), assertion(Tk == T0) )),
        objets(T0, Os), assertion(Os \== []),
        assertion(( member(M, Os), get_dict(relation, M, "meme_code") )),
        forall(( member(O, Os), dans_json(O, cle(K)) ), assertion(\+ cle_de_statut_de_figure(K))),
        forall(( member(O, Os), dans_json(O, chaine(V)) ),
               assertion(\+ ( statut_de_figure(V)
                            ; member(P, ["designe", "declare", "ambigu", "non_resolu"]), sub_string(V, 0, _, _, P) ))) )).

% négatif : la comparaison est sensible à ce que les correspondances lisent (la notation)
test(les_correspondances_dependent_des_notations) :-
    avec_dossier(D,
      ( ligne_de_sujets("d", "designe_sous_hypothese(usage_conventionnel)", ["71U1"], S),
        correspondances(D, a, [_{protocole: "1.0", document: "d", codes: [_{notation: "71U1"}], erreur: null}], [S], T1),
        correspondances(D, b, [_{protocole: "1.0", document: "d", codes: [_{notation: "94O21"}], erreur: null}], [S], T2),
        assertion(T1 \== T2) )).

% limite : un sujet non résolu face à un code etabli : sans rapport établi, et rien ne passe de l'un à l'autre
test(non_resolu_face_a_un_code_etabli) :-
    avec_dossier(D,
      ( ligne_de_sujets("d", "non_resolu", [], S),
        C = _{notation: "71U1", satisfaction: _{statut: "etabli"}, exploitabilite: _{exploitable: true}},
        correspondances(D, a, [_{protocole: "1.0", document: "d", codes: [C], erreur: null}], [S], T),
        objets(T, [O]), get_dict(relation, O, Relation), assertion(Relation == "sans_rapport_etabli"),
        assertion(\+ dans_json(O, chaine("etabli"))),
        forall(dans_json(O, cle(K)), assertion(\+ cle_de_statut_de_figure(K))) )).

:- end_tests(couche_statuts).
