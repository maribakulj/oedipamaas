:- encoding(utf8).
/*  Les tests d'acceptation S1 à S5 du canal A⁻ des sujets déclarés, et le jeu de témoins métaphoriques de X-norm.

    SPÉCIFICATION : docs/CANAL_SUJETS.md, §§ 1 à 8 (objet, entrée, table, normalisation déclarée, statuts, sortie,
    correspondances, critères S1 à S5 et X-norm). Les valeurs attendues viennent de ces énoncés, jamais de la sortie du
    canal : chaque entrée de test est écrite à la main et son résultat est tiré de la règle citée. Écrits avant
    l'implémentation (qui est faite par un autre agent) : tant que les trois commandes n'existent pas, les tests
    échouent, sans exception non maîtrisée.

    INTERFACES (imposées par le contrat de délégation) :
      swipl oedipamaas/sujets/commande_sujets.pl --entree E --sortie S [--table DOSSIER]   -> S (JSONL, § 6) et S.manifeste.json
      swipl oedipamaas/sujets/construire_table.pl --iconclass DOSSIER_ICONCLASS --wikidata EXTRAIT.jsonl --sortie DOSSIER
            (extrait JSONL : {qid, notation, langue, libelle, type: label|alias} ; écrit table_sujets.pl et
             table_sujets.manifeste.json dans DOSSIER)
      swipl oedipamaas/sujets/correspondances.pl --figure F --sujets S --sortie C

    DONNÉES (tests/plunit/donnees_sujets/) : un petit dossier iconclass-data synthétique (même disposition que
    /home/user/donnees/iconclass-data : txt/LANGUE/txt_LANGUE_*.txt, lignes NOTATION|libellé), son pendant « vide »
    (aucune notation des divisions retenues), un extrait Wikidata synthétique, des sorties de figure 1.5 écrites à la main
    (validées par protocole:valider_sortie) et des sorties de sujets écrites à la main (S5), le jeu de témoins
    métaphoriques (temoins_metaphoriques.jsonl) et son empreinte (EMPREINTE).

    LECTURES PRUDENTES (la spécification est muette ou ambiguë ; chaque choix est le plus prudent, voir le rapport) :
      - le statut sérialisé n'a pas de forme fixée (§ 6 : « terme du § 5 sérialisé ») : le test lit le texte du statut
        (chaîne, ou JSON compact) et le classe par ses mots (declare, ambigu, non_resolu, designation_partielle,
        designe_sous_hypothese, usage_conventionnel, nom_seul, prefixe_de_titre) ;
      - le format du fichier de correspondances n'est pas fixé (§ 7 : « écrit correspondance(...) ») : le lecteur accepte
        des termes Prolog correspondance/4 ou des lignes JSON dont les clés contiennent « fig », « suj », « relation » et
        « calcul » ; le rang d'un code de figure compte à partir de 1 (comme les chemins du protocole, § 3 de
        docs/INTEGRATION_NOYAU.md) ;
      - une déclaration qui ne désigne rien donne une entrée de statut non_resolu et de notations vides (§ 2 : seule la
        ligne sans déclaration a `designations: []`) ;
      - le champ `texte` n'est une déclaration que si `genre` vaut « titre » (le genre effectif ; sans `genre`, il n'est
        pas « titre ») ;
      - X0 (identité de sortie_fig) : comme tests/plunit/test_d0_titre.pl, la comparaison exclut `couts_ms` (durées en ms,
        seul champ qui varie d'une exécution à l'autre).

    GÉNÉRATIF : les propriétés P-A (bruit de normalisation : la même notation) et P-B (sous-chaîne, ajout de mots : aucune
    désignation) tirent leurs cas au hasard : graine fixe 20261220, ou OEDIPAMAAS_GRAINE (entier ; une valeur invalide est
    refusée, jamais remplacée) ; la graine employée est écrite sur la sortie d'erreur.

    Les tests de X0 sur la commande de figure demandent OEDIPAMAAS_BASE, OEDIPAMAAS_UDPIPE et OEDIPAMAAS_MODELES ; sans eux
    ils sont sautés (condition/1), avec un message.  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(readutil)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(sha)).
:- use_module(library(json)).
:- use_module(library(random)).
:- use_module(library(prolog_xref)).
:- use_module(library(yall)).
:- use_module('../../oedipamaas/socle/protocole', [valider_sortie/2]).

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).

% ------------------------------------------------------------------------------------------------------------------
% chemins, espace de travail, processus

racine(R) :- dossier_des_tests(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R).
donnees(Rel, P) :- dossier_des_tests(D), atomic_list_concat([D, '/donnees_sujets/', Rel], P0), absolute_file_name(P0, P).

:- dynamic espace_dir/1.
espace(E) :- espace_dir(E), !.
espace(E) :- tmp_file(sujets_acceptation, E0), make_directory_path(E0), assertz(espace_dir(E0)), E = E0.
nettoyer :- ( espace_dir(E), exists_directory(E) -> catch(delete_directory_and_contents(E), _, true) ; true ).
:- at_halt(nettoyer).

sous_espace(Prefixe, Dir) :-
    espace(E), flag(sujets_acceptation_n, N, N + 1),
    format(atom(Dir), '~w/~w_~d', [E, Prefixe, N]), make_directory_path(Dir).

env_propre(['LANG'='C.UTF-8', 'PATH'=P, 'HOME'=H]) :-
    ( getenv('PATH', P) -> true ; P = '/usr/bin:/bin' ),
    ( getenv('HOME', H) -> true ; H = '/tmp' ).

% lancer(+ScriptRelatifALaRacine, +Args, +EnvSupplementaire, -Exit, -Out, -Err) : un processus swipl, environnement réduit
% (aucune variable OEDIPAMAAS_* sauf celles qu'on passe), entrée standard vide, borné à 900 s
lancer(Script, _, _, script_absent, "", Err) :-
    racine(R), directory_file_path(R, Script, Cmd), \+ exists_file(Cmd), !,         % swipl rendrait 0 après avoir signalé le fichier absent
    format(string(Err), "script absent : ~w", [Cmd]).
lancer(Script, Args, EnvPlus, Exit, Out, Err) :-
    racine(R), directory_file_path(R, Script, Cmd),
    current_prolog_flag(executable, Swipl),
    env_propre(Env0), append(Env0, EnvPlus, Env),
    setup_call_cleanup(
        process_create(path(timeout), ['900', Swipl, Cmd|Args],
                       [stdin(null), stdout(pipe(O)), stderr(pipe(E)), process(Pid), cwd(R), env(Env)]),
        ( read_string(O, _, Out), read_string(E, _, Err), process_wait(Pid, S) ),
        ( close(O), close(E) )),
    ( S = exit(Exit) -> true ; Exit = S ).

canal(Entree, Sortie, Table, Exit, Out, Err) :-
    lancer('oedipamaas/sujets/commande_sujets.pl', ['--entree', Entree, '--sortie', Sortie, '--table', Table], [], Exit, Out, Err).

:- dynamic memo_v/2.
memo(Cle, _, V) :- memo_v(Cle, V0), !, V = V0.
memo(Cle, Goal, V) :- call(Goal, V0), assertz(memo_v(Cle, V0)), V = V0.

% ------------------------------------------------------------------------------------------------------------------
% JSON et JSONL

lire_json(Fichier, Dict) :-
    exists_file(Fichier),
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), json_read_dict(S, Dict), close(S)).

lire_jsonl(Fichier, Dicts) :-
    read_file_to_string(Fichier, Txt, [encoding(utf8)]),
    split_string(Txt, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
    maplist([L, D]>>setup_call_cleanup(open_string(L, S), json_read_dict(S, D), close(S)), Ls, Dicts).

ecrire_jsonl(Fichier, Dicts) :-
    setup_call_cleanup(open(Fichier, write, S, [encoding(utf8)]),
                       forall(member(D, Dicts), ( json_write_dict(S, D, [width(0)]), nl(S) )),
                       close(S)).

ecrire_lignes(Fichier, Lignes) :-
    setup_call_cleanup(open(Fichier, write, S, [encoding(utf8)]), forall(member(L, Lignes), format(S, "~w~n", [L])), close(S)).

sha_fichier(F, Hex) :- exists_file(F), setup_call_cleanup(open(F, read, S, [type(binary)]), ( read_stream_to_codes(S, Cs), sha_hash(Cs, H, [algorithm(sha256), encoding(octet)]), hash_atom(H, Hex) ), close(S)).

hash_dossier(Dir, Paires) :-
    findall(F-H, ( directory_member(Dir, F, [recursive(true), file_type(regular)]), sha_fichier(F, H) ), Ps),
    msort(Ps, Paires).

champ(D, K, V) :- ( is_dict(D), get_dict(K, D, V0) -> V = V0 ; V = '$absent' ).
texte_de(X, S) :- ( string(X) -> S = X ; atom(X) -> atom_string(X, S) ; format(string(S), "~w", [X]) ).

% ------------------------------------------------------------------------------------------------------------------
% les tables : construites par construire_table.pl, une fois chacune

sources(normale, Icon, Extrait) :- donnees('iconclass-data', Icon), donnees('extrait_wikidata.jsonl', Extrait).
sources(vide, Icon, Extrait) :- donnees('iconclass-data-vide', Icon), donnees('extrait_wikidata_vide.jsonl', Extrait).
% permutée : les mêmes sources, lignes en ordre inverse (notations.txt, dont l'ordre est la structure, est copié tel quel)
sources(permutee, Icon, Extrait) :-
    donnees('iconclass-data', Src), sous_espace(permutee_src, Dir), directory_file_path(Dir, 'iconclass-data', Icon),
    forall(directory_member(Src, F, [recursive(true), file_type(regular)]),
           ( relatif_a(Src, F, Rel), directory_file_path(Icon, Rel, G), file_directory_name(G, GD), make_directory_path(GD),
             (   file_base_name(F, 'notations.txt') -> copy_file(F, G)
             ;   lignes_de(F, Ls), reverse(Ls, Lr), ecrire_lignes(G, Lr) ) )),
    donnees('extrait_wikidata.jsonl', Ex0), lignes_de(Ex0, L1), reverse(L1, L2),
    directory_file_path(Dir, 'extrait.jsonl', Extrait), ecrire_lignes(Extrait, L2).
% mutée : l'élément Q9000001 change de notation (71C131 -> 71C127) dans l'extrait
sources(mutee, Icon, Extrait) :-
    donnees('iconclass-data', Icon), donnees('extrait_wikidata.jsonl', Ex0),
    lignes_de(Ex0, L1), maplist(muter_ligne, L1, L2),
    sous_espace(mutee_src, Dir), directory_file_path(Dir, 'extrait.jsonl', Extrait), ecrire_lignes(Extrait, L2).
sources(temoins, Icon, Extrait) :-
    donnees('iconclass-data-vide', Icon), extrait_des_temoins(Extrait).

muter_ligne(A, B) :-
    (   sub_string(A, _, _, _, "\"Q9000001\"")
    ->  atomic_list_concat(Ps, '"71C131"', A), atomic_list_concat(Ps, '"71C127"', B)
    ;   B = A ).
lignes_de(F, Ls) :- read_file_to_string(F, T, [encoding(utf8)]), split_string(T, "\n", "", L0), exclude(==(""), L0, Ls).

relatif_a(Base, F, Rel) :- atom_concat(Base, '/', Pre), atom_concat(Pre, Rel, F).

% extrait synthétique tiré des témoins : un élément par (langue, épisode visé), dont le libellé est le nom de l'épisode
extrait_des_temoins(Fichier) :-
    memo(extrait_temoins, calcul_extrait_temoins, Fichier).
calcul_extrait_temoins(Fichier) :-
    temoins(Ts),
    findall(L-E, ( member(T, Ts), get_dict(langue, T, L0), atom_string(L, L0), get_dict(episode_vise, T, E) ), Ps0),
    sort(Ps0, Ps),
    sous_espace(temoins_src, Dir), directory_file_path(Dir, 'extrait.jsonl', Fichier),
    findall(D, ( nth1(I, Ps, L-E), notation_temoin(I, N), format(string(Q), "Q80000~|~`0t~d~2+", [I]),
                 D = _{qid: Q, notation: N, langue: L, libelle: E, type: "label"} ), Ds),
    ecrire_jsonl(Fichier, Ds).
notation_temoin(I, N) :- format(atom(N), "71Z9~|~`0t~d~2+", [I]).

:- dynamic table_cache/3.
% table_dir(+Nom, -Dir, -Exit) : la table se construit au premier appel
table_dir(Nom, Dir, Exit) :- table_cache(Nom, Dir0, Exit0), !, Dir = Dir0, Exit = Exit0.
table_dir(Nom, Dir, Exit) :-
    sources(Nom, Icon, Extrait), sous_espace(Nom, Dir0),
    lancer('oedipamaas/sujets/construire_table.pl', ['--iconclass', Icon, '--wikidata', Extrait, '--sortie', Dir0], [], Exit0, Out, Err),
    assertz(table_cache(Nom, Dir0, Exit0)),
    ( Exit0 == 0 -> true ; format(user_error, "construire_table (~w) : code ~w~n~s~s~n", [Nom, Exit0, Out, Err]) ),
    Dir = Dir0, Exit = Exit0.
table_dir(Nom, Dir) :- table_dir(Nom, Dir, _).

% ------------------------------------------------------------------------------------------------------------------
% lancer le canal sur des documents

% analyser(+Docs, +NomDeTable, -R) : R = res{exit, lignes, manifeste, sortie, entree, out, err}
analyser(Docs, TableNom, R) :-
    table_dir(TableNom, TD),
    sous_espace(lot, Dir), directory_file_path(Dir, 'entree.jsonl', E), directory_file_path(Dir, 'sortie.jsonl', S),
    ecrire_jsonl(E, Docs),
    canal(E, S, TD, Exit, Out, Err),
    (   exists_file(S) -> catch(lire_jsonl(S, Ls), Ex, Ls = erreur_json(Ex)) ; Ls = absente ),
    atom_concat(S, '.manifeste.json', M),
    (   exists_file(M) -> catch(lire_json(M, Man), _, Man = illisible) ; Man = absent ),
    R = res{exit: Exit, lignes: Ls, manifeste: Man, sortie: S, fichier_manifeste: M, entree: E, out: Out, err: Err, table: TD}.

% ------------------------------------------------------------------------------------------------------------------
% lecture des désignations et des statuts

statut_texte(D, T) :-
    champ(D, statut, S),
    (   string(S) -> T = S
    ;   atom(S), S \== '$absent' -> atom_string(S, T)
    ;   S == '$absent' -> T = ""
    ;   with_output_to(string(T), json_write_dict(current_output, S, [width(0)]))
    ).

% la classe du statut (§ 5), lue sur le texte du statut ; `autre` si rien ne se reconnaît
classe(D, C) :-
    statut_texte(D, T),
    (   sub_string(T, _, _, _, "non_resolu") -> C = non_resolu
    ;   sub_string(T, _, _, _, "ambigu") -> C = ambigu
    ;   sub_string(T, _, _, _, "declare") -> C = declare
    ;   sub_string(T, _, _, _, "designation_partielle") -> C = partielle
    ;   sub_string(T, _, _, _, "designe_sous_hypothese") -> C = designe
    ;   C = autre
    ).
hypothese_usage(D) :- statut_texte(D, T), sub_string(T, _, _, _, "usage_conventionnel").
statut_contient(D, Mot) :- statut_texte(D, T), sub_string(T, _, _, _, Mot).

notations_de(D, Ns) :-
    champ(D, notations, L), ( is_list(L) -> maplist(texte_atome, L, Ns0), msort(Ns0, Ns) ; Ns = '$pas_une_liste' ).
provenances(D, Ps) :- champ(D, provenance, Ps0), ( is_list(Ps0) -> Ps = Ps0 ; Ps = [] ).
sources_de(D, Ss) :- provenances(D, Ps), findall(S, ( member(P, Ps), champ(P, source, S0), texte_de(S0, S) ), Ss0), sort(Ss0, Ss).
prov_texte(P, Cle, S) :- champ(P, Cle, V), texte_de(V, S).

% les désignations du document Id dans les lignes de R (ou `absent`)
designations_du(R, Id, Ds) :-
    (   is_list(R.lignes), member(L, R.lignes), champ(L, document, Id0), Id0 == Id
    ->  champ(L, designations, Ds0), ( is_list(Ds0) -> Ds = Ds0 ; Ds = absent )
    ;   Ds = absent
    ).

lot_regles(R) :- memo(lot_regles, [R0]>>( findall(Doc, cas_doc(_, Doc), Docs), analyser(Docs, normale, R0) ), R).

desigs(Nom, Ds) :- lot_regles(R), atom_string(Nom, Id), designations_du(R, Id, Ds).
designation_unique(Nom, D) :-
    desigs(Nom, Ds),
    assertion(is_list(Ds)),
    assertion(length(Ds, 1)),
    Ds = [D|_].

% attentes élémentaires
attend_designe(Nom, Notations, Forme) :-
    designation_unique(Nom, D),
    classe(D, C), assertion(C == designe),
    assertion(hypothese_usage(D)),
    notations_de(D, Ns), assertion(Ns == Notations),
    (   var(Forme) -> true ; champ(D, forme_normalisee, F), assertion(F == Forme) ).
attend_non_resolu(Nom, Forme) :-
    designation_unique(Nom, D),
    classe(D, C), assertion(C == non_resolu),
    notations_de(D, Ns), assertion(Ns == []),
    (   var(Forme) -> true ; champ(D, forme_normalisee, F), assertion(F == Forme) ).

% ------------------------------------------------------------------------------------------------------------------
% les déclarations d'essai (écrites à la main, § 4 : une règle, un exemple, un contre-exemple)

cas_decl(r1_casse, fr, titre, "LE SACRIFICE D'ISAAC").
cas_decl(r1_espaces, fr, titre, "Le   Sacrifice    d'Isaac").
cas_decl(r1_apos_2019, fr, titre, "Le Sacrifice d\x2019\Isaac").
cas_decl(r1_apos_02bc, fr, titre, "Le Sacrifice d\x2BC\Isaac").
cas_decl(r1_contre_apos_2018, fr, titre, "Le Sacrifice d\x2018\Isaac").
cas_decl(r1_contre_accent, fr, titre, "Le Sacrifice d'Isa\xE1\c").
cas_decl(r2_sans_article, fr, titre, "Sacrifice d'Isaac").
cas_decl(r2_l_apos_2019, fr, titre, "L\x2019\Annonciation").
cas_decl(r2_les, fr, titre, "Les attributs de Méduse").
cas_decl(r2_the, en, titre, "The Annunciation").
cas_decl(r2_en_sans_article, en, titre, "Annunciation").
cas_decl(r2_contre_un, fr, titre, "Un Sacrifice d'Isaac").
cas_decl(r2_contre_a, en, titre, "A Tower of Babel").
cas_decl(r3_vers, fr, titre, "Le Sacrifice d'Isaac, vers 1603").
cas_decl(r3_c, en, titre, "Sacrifice of Isaac, c. 1603").
cas_decl(r3_paren, fr, titre, "Le Sacrifice d'Isaac (1603)").
cas_decl(r3_ponct, fr, titre, "Le Sacrifice d'Isaac.").
cas_decl(r3_contre_date_initiale, fr, titre, "1603 : Le Sacrifice d'Isaac").
cas_decl(r4_ref_fr, fr, titre, "Le Sacrifice d'Isaac (Genèse 22)").
cas_decl(r4_ref_en, en, titre, "The Sacrifice of Isaac (Genesis 22)").
cas_decl(r4_ref_et_date, fr, titre, "Le Sacrifice d'Isaac (Genèse 22), vers 1603").
cas_decl(r4_ref_inconnue, fr, titre, "Le Sacrifice d'Isaac (Genèse 99)").
cas_decl(r4_ref_gn, fr, titre, "Le Sacrifice d'Isaac (Gn 22)").
cas_decl(r4_contre_non_ref, fr, titre, "Le Sacrifice d'Isaac (série de photographies)").
cas_decl(ref_sujet_genese, fr, sujet, "Genèse 22").
cas_decl(ref_sujet_gn, fr, sujet, "Gn 22").
cas_decl(ref_sujet_genesis_en, en, sujet, "Genesis 22").
cas_decl(ref_sujet_inconnue, fr, sujet, "Gn 99").
cas_decl(sans_ref_label_egal, fr, titre, "Le Sacrifice d'Isaac").
cas_decl(p_prefixe_fr, fr, titre, "Le Sacrifice d'Isaac par Abraham").
cas_decl(p_prefixe_en, en, titre, "The Sacrifice of Isaac by Abraham").
cas_decl(p_genitif, en, titre, "Isaac's Sacrifice").
cas_decl(p_sous_1, fr, titre, "Le Sacrifice").
cas_decl(p_sous_2, fr, titre, "Isaac").
cas_decl(p_medusa_fr, fr, titre, "Méduse").
cas_decl(p_medusa_en, en, titre, "Medusa").
cas_decl(p_babel, fr, titre, "Babel").
cas_decl(p_suffixe, fr, titre, "Photographie : Le Sacrifice d'Isaac").
cas_decl(p_nom_seul_fr, fr, titre, "Saint Jérôme").
cas_decl(p_nom_seul_en, en, titre, "Saint Jerome").
cas_decl(p_nom_ambigu, fr, titre, "Jérôme").
cas_decl(p_nom_complet, fr, titre, "Jérôme de Stridon").
cas_decl(p_episode_saint, fr, titre, "Saint Jérôme traduisant l'Ancien et le Nouveau Testament en latin (la Vulgate)").
cas_decl(d_ambigu_fr, fr, titre, "Le Jugement de Pâris").
cas_decl(d_ambigu_en, en, titre, "The Judgement of Paris").
cas_decl(d_deux_sources, en, titre, "Sacrifice of Isaac").
cas_decl(d_l2_seul, en, titre, "Binding of Isaac").
cas_decl(d_l2_alias_fr, fr, titre, "Ligature d'Isaac").
cas_decl(d_barbe, fr, titre, "La martyre Barbe").
cas_decl(d_barbara, en, titre, "The martyr Barbara").
cas_decl(d_europe, en, titre, "Jupiter's abduction of Europa").
cas_decl(d_socrate, fr, titre, "La mort de Socrate").
cas_decl(d_babel, fr, titre, "La Tour de Babel").
cas_decl(d_orphee, fr, titre, "Orphée et Eurydice").
cas_decl(d_samaritain, fr, titre, "Le bon Samaritain").
cas_decl(d_david, fr, titre, "David et Bethsabée").
cas_decl(d_flight, en, titre, "The flight into Egypt").
cas_decl(d_sans_titre, fr, titre, "Sans titre").
cas_decl(h_vierge, fr, titre, "La Vierge Marie").
cas_decl(h_paysage, fr, titre, "Paysage").
cas_decl(h_landscape, en, titre, "Landscape").
cas_decl(h_existence, en, titre, "Existence and Modes of Existence").
cas_decl(h_mode, en, titre, "Fashion, clothing").

% les documents dont la structure est l'objet du test (§ 2 : quelles déclarations, quels champs ignorés)
cas_struct(f_texte_titre, _{id: "f_texte_titre", langue: "fr", texte: "Le Sacrifice d'Isaac", genre: "titre"}).
cas_struct(f_texte_description, _{id: "f_texte_description", langue: "fr", texte: "Le Sacrifice d'Isaac", genre: "description"}).
cas_struct(f_texte_sans_genre, _{id: "f_texte_sans_genre", langue: "fr", texte: "Le Sacrifice d'Isaac"}).
cas_struct(f_description_ignoree, _{id: "f_description_ignoree", langue: "fr", description: "Le Sacrifice d'Isaac", titre: "Sans titre"}).
cas_struct(f_titre_et_sujet, _{id: "f_titre_et_sujet", langue: "fr", titre: "Le Sacrifice d'Isaac", sujet: "La Tour de Babel"}).
cas_struct(f_titre_et_texte_titre, _{id: "f_titre_et_texte_titre", langue: "fr", titre: "La Tour de Babel", texte: "Le Sacrifice d'Isaac", genre: "titre"}).
cas_struct(f_sans_declaration, _{id: "f_sans_declaration", langue: "fr", texte: "Un lion dort.", description: "Un lion dort."}).
cas_struct(f_champs_etrangers, _{id: "f_champs_etrangers", langue: "fr", titre: "Le Sacrifice d'Isaac", options: _{strict: true}, lecture: _{genre: "x"}, inconnu: [1, 2]}).
cas_struct(f_id_entier, _{id: 7, langue: "fr", titre: "La Tour de Babel"}).

cas_doc(Nom, Doc) :-
    cas_decl(Nom, L, Champ, Ch), atom_string(Nom, Id),
    put_dict(Champ, _{id: Id, langue: L}, Ch, Doc).
cas_doc(Nom, Doc) :- cas_struct(Nom, Doc).

% ==================================================================================================================
% LES TABLES (§ 3) : ce que construire_table.pl produit

:- begin_tests(table_sujets).

test(la_table_se_construit_et_s_ecrit_avec_son_manifeste) :-
    table_dir(normale, Dir, Exit), assertion(Exit == 0),
    directory_file_path(Dir, 'table_sujets.pl', T), directory_file_path(Dir, 'table_sujets.manifeste.json', M),
    assertion(exists_file(T)), assertion(exists_file(M)).

test(le_manifeste_est_du_json_et_porte_l_empreinte_de_la_table) :-
    table_dir(normale, Dir),
    directory_file_path(Dir, 'table_sujets.pl', T), directory_file_path(Dir, 'table_sujets.manifeste.json', M),
    assertion(catch(( lire_json(M, J), is_dict(J) ), _, fail)),
    assertion(exists_file(T)), assertion(exists_file(M)),
    sha_fichier(T, Hex), read_file_to_string(M, Txt, [encoding(utf8)]),
    assertion(sub_string(Txt, _, _, _, Hex)).

test(la_construction_est_deterministe) :-
    table_dir(normale, Dir),
    sources(normale, Icon, Extrait), sous_espace(table_bis, Bis),
    lancer('oedipamaas/sujets/construire_table.pl', ['--iconclass', Icon, '--wikidata', Extrait, '--sortie', Bis], [], Exit, _, _),
    assertion(Exit == 0),
    directory_file_path(Dir, 'table_sujets.pl', T1), directory_file_path(Bis, 'table_sujets.pl', T2),
    sha_fichier(T1, H1), sha_fichier(T2, H2), assertion(H1 == H2).

test(la_table_est_un_fichier_de_donnees_prolog_lisible) :-
    table_dir(normale, Dir), directory_file_path(Dir, 'table_sujets.pl', T),
    assertion(catch(lire_termes(T, Ts), _, fail)), lire_termes(T, Ts),
    assertion(Ts \== []).

% L1 : les libellés Iconclass des divisions retenues ; rien des autres (§ 3)
test(l1_garde_les_divisions_narratives_et_historiques) :-
    libelles_de_la_table(Ls),
    forall(member(N, ['71B42', '71C131', '71H7', '73A52', '73C861', '83(OVID, Metamorphoses II:833-875)', '92I7118', '94O21', '98B1',
                      '11H(JEROME)', '11H(JEROME)121', '11HH(BARBARA)']),
           ( assertion(member(_-N, Ls)) )).

test(l1_n_a_aucune_notation_hors_des_divisions) :-
    libelles_de_la_table(Ls), assertion(Ls \== []),
    forall(member(N, ['11F', '25H', '41D', '51A']), assertion(\+ member(_-N, Ls))).

test(l1_garde_le_libelle_dans_les_deux_langues) :-
    libelles_de_la_table(Ls),
    assertion(memberchk(fr-'71C131', Ls)), assertion(memberchk(en-'71C131', Ls)).

test(l2_entre_dans_la_table_avec_son_identifiant) :-
    table_dir(normale, Dir), directory_file_path(Dir, 'table_sujets.pl', T), assertion(exists_file(T)),
    read_file_to_string(T, Txt, [encoding(utf8)]),
    forall(member(Q, ["Q9000001", "Q9000002", "Q9000003"]), assertion(sub_string(Txt, _, _, _, Q))).

test(table_vide_se_construit_et_n_a_aucune_entree_utile) :-
    table_dir(vide, Dir, Exit), assertion(Exit == 0),
    directory_file_path(Dir, 'table_sujets.pl', T), assertion(exists_file(T)),
    lire_termes(T, Ts), assertion(\+ ( member(X, Ts), X = libelle(_, _, _) )).

test(les_empreintes_de_la_table_differentent_quand_la_table_differe) :-
    table_dir(normale, D1), table_dir(vide, D2),
    directory_file_path(D1, 'table_sujets.pl', T1), directory_file_path(D2, 'table_sujets.pl', T2),
    sha_fichier(T1, H1), sha_fichier(T2, H2), assertion(H1 \== H2).

:- end_tests(table_sujets).

lire_termes(Fichier, Termes) :-
    exists_file(Fichier),
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_tous(S, Termes), close(S)).
lire_tous(S, Ts) :- read_term(S, T, [module(user)]), ( T == end_of_file -> Ts = [] ; Ts = [T|R], lire_tous(S, R) ).

% les couples Langue-Notation des faits libelle/3 de la table normale
libelles_de_la_table(Ls) :-
    table_dir(normale, Dir), directory_file_path(Dir, 'table_sujets.pl', T),
    (   catch(lire_termes(T, Ts), _, fail)
    ->  findall(L-N, ( member(X, Ts), X = libelle(L0, _, N0), texte_atome(L0, L), texte_atome(N0, N) ), Ls)
    ;   Ls = []
    ).
texte_atome(X, A) :- ( atom(X) -> A = X ; string(X) -> atom_string(A, X) ; format(atom(A), "~w", [X]) ).

% ==================================================================================================================
% S1 : processus séparé, non-interférence (§ 1, § 8 S1)

:- begin_tests(s1_processus_separe).

% l'ensemble des fichiers que charge la commande de figure, par prolog_xref, transitivement
test(la_commande_de_figure_ne_charge_aucun_module_du_canal) :-
    racine(R), directory_file_path(R, 'oedipamaas/socle/commande.pl', Cmd),
    fermeture_des_imports(Cmd, Fichiers),
    length(Fichiers, N), assertion(N > 5),                       % l'analyse a bien suivi les imports
    directory_file_path(R, 'oedipamaas/sujets/', Canal),
    assertion(\+ ( member(F, Fichiers), sub_atom(F, 0, _, _, Canal) )).

test(le_texte_de_la_commande_de_figure_ne_nomme_aucun_fichier_du_canal) :-
    racine(R), directory_file_path(R, 'oedipamaas/socle/commande.pl', Cmd),
    fermeture_des_imports(Cmd, Fichiers),
    forall(member(F, Fichiers),
           ( code_sans_commentaires(F, Code),
             forall(member(Mot, ["oedipamaas/sujets", "../sujets/", "table_sujets", "commande_sujets", "construire_table.pl", "correspondances.pl"]),
                    assertion(\+ sub_string(Code, _, _, _, Mot)) ) )).

test(le_canal_ne_charge_ni_la_commande_de_figure_ni_l_analyseur_ni_le_noyau) :-
    racine(R), directory_file_path(R, 'oedipamaas/sujets/commande_sujets.pl', Cmd),
    assertion(exists_file(Cmd)),
    fermeture_des_imports(Cmd, Fichiers),
    forall(member(Interdit, ['commande.pl', 'oedipamaas.pl', 'udpipe.pl', 'satisfaction.pl', 'satisfaction_reference.pl', 'verificateur.pl',
                             'interpretation.pl', 'sortie_noyau.pl']),
           assertion(\+ ( member(F, Fichiers), file_base_name(F, Interdit) ))).

% le canal tourne sans base, sans UDPipe, sans variable OEDIPAMAAS_* : un processus qui n'a besoin de rien de la figure
test(le_canal_tourne_sans_base_ni_analyseur) :-
    Docs = [_{id: "s1_a", langue: "fr", titre: "La Tour de Babel"}],
    analyser(Docs, normale, R),
    assertion(R.exit == 0),
    assertion(is_list(R.lignes)), assertion(length(R.lignes, 1)).

test(le_canal_ne_modifie_ni_l_entree_ni_la_table_et_n_ecrit_que_sa_sortie) :-
    table_dir(normale, TD),
    sous_espace(ni, Dir), directory_file_path(Dir, 'entree.jsonl', E),
    ecrire_jsonl(E, [_{id: "s1_b", langue: "fr", titre: "Le Sacrifice d'Isaac", texte: "x", extra: 1}]),
    directory_file_path(Dir, 'sortie', SDir), make_directory_path(SDir), directory_file_path(SDir, 's.jsonl', S),
    hash_dossier(Dir, AvantE), hash_dossier(TD, AvantT),
    canal(E, S, TD, Exit, _, _), assertion(Exit == 0),
    hash_dossier(TD, ApresT), assertion(AvantT == ApresT),
    findall(F, directory_member(Dir, F, [recursive(true), file_type(regular)]), Fs0), msort(Fs0, Fs),
    atom_concat(S, '.manifeste.json', M),
    msort([E, S, M], Attendus), assertion(Fs == Attendus),
    forall(member(F-H, AvantE), ( sha_fichier(F, H1), assertion(H1 == H) )).

% table vide : toute déclaration est non résolue ; permutée : mêmes classes et mêmes notations ; mutée : la notation suit la table
test(table_vide_aucune_designation, [true(Tous == true)]) :-
    findall(Doc, ( member(Nom, [r1_casse, p_prefixe_fr, d_babel, d_ambigu_fr, d_l2_seul]), cas_doc(Nom, Doc) ), Docs),
    analyser(Docs, vide, R), assertion(R.exit == 0),
    assertion(is_list(R.lignes)),
    (   is_list(R.lignes), length(R.lignes, 5),
        forall(( member(L, R.lignes), champ(L, designations, Ds), member(D, Ds) ),
               ( classe(D, non_resolu), notations_de(D, []) ))
    ->  Tous = true ; Tous = false ).

test(table_permutee_memes_classes_et_memes_notations) :-
    lot_regles(R0), findall(Doc, cas_doc(_, Doc), Docs),
    analyser(Docs, permutee, R1), assertion(R1.exit == 0),
    assertion(is_list(R0.lignes)), assertion(is_list(R1.lignes)),
    resume(R0, M0), resume(R1, M1), assertion(M0 == M1), assertion(M0 \== []).

test(table_mutee_la_notation_suit_la_table) :-
    Doc = _{id: "s1_m", langue: "en", titre: "Binding of Isaac"},
    analyser([Doc], normale, R0), analyser([Doc], mutee, R1),
    assertion(R0.exit == 0), assertion(R1.exit == 0),
    designations_du(R0, "s1_m", [D0|_]), designations_du(R1, "s1_m", [D1|_]),
    notations_de(D0, N0), notations_de(D1, N1),
    assertion(N0 == ['71C131']), assertion(N1 == ['71C127']).

% X0 : la sortie de la commande de figure est la même, canal lancé ou non, table vide, permutée ou mutée
test(x0_sortie_de_figure_identique_canal_lance_ou_non, [condition(figure_executable), true(Egal == true)]) :-
    racine(_),
    Docs = [ _{id: "x0_a", langue: "fr", description: "Un lion couché dans l'herbe.", titre: "Le Sacrifice d'Isaac", sujet: "La Tour de Babel"},
             _{id: "x0_b", langue: "en", description: "A tower of bricks stands on a hill.", titre: "The Tower of Babel"} ],
    sous_espace(x0, Dir), directory_file_path(Dir, 'entree.jsonl', E), ecrire_jsonl(E, Docs),
    figure_normalisee(Dir, E, avant, Avant),
    forall(member(T, [vide, permutee, mutee, normale]),
           ( table_dir(T, TD), directory_file_path(Dir, 'canal.jsonl', S),
             canal(E, S, TD, Exit, _, _), assertion(Exit == 0), assertion(exists_file(S)) )),
    figure_normalisee(Dir, E, apres, Apres),
    assertion(is_list(Avant)), assertion(length(Avant, 2)),
    assertion(\+ ( member(L, Avant), ( get_dict(designations, L, _) ; get_dict(canal, L, _) ) )),
    ( Avant == Apres -> Egal = true ; Egal = false ).

:- end_tests(s1_processus_separe).

% le résumé d'un lot : pour chaque document, ses déclarations avec classe et notations
resume(R, M) :-
    (   is_list(R.lignes)
    ->  findall(Id-Decl-Cl-Ns, ( member(L, R.lignes), champ(L, document, Id), champ(L, designations, Ds), is_list(Ds),
                                 member(D, Ds), champ(D, declaration, Decl), classe(D, Cl), notations_de(D, Ns) ), M0),
        msort(M0, M)
    ;   M = []
    ).

figure_executable :-
    getenv('OEDIPAMAAS_BASE', B), getenv('OEDIPAMAAS_UDPIPE', _), getenv('OEDIPAMAAS_MODELES', _), exists_directory(B).

% la sortie de figure, sans couts_ms, relue comme dicts ; le noyau si la base a requetes_index.pl, sinon la baseline historique
% (déclaré sur la sortie d'erreur : la commande de figure du noyau refuse une base sans cet index)
figure_normalisee(Dir, E, Etiquette, Lignes) :-
    getenv('OEDIPAMAAS_BASE', B),
    format(atom(S), '~w/figure_~w.jsonl', [Dir, Etiquette]),
    directory_file_path(B, 'requetes_index.pl', Idx),
    (   exists_file(Idx) -> Mode = []
    ;   Mode = ['--raisonneur', 'historique-t1t2'],
        format(user_error, "X0 : base sans requetes_index.pl, la commande de figure tourne en baseline historique~n", [])
    ),
    getenv('OEDIPAMAAS_UDPIPE', U), getenv('OEDIPAMAAS_MODELES', M),
    append(['--base', B, '--entree', E, '--sortie', S], Mode, Args),
    lancer('oedipamaas/socle/commande.pl', Args, ['OEDIPAMAAS_BASE'=B, 'OEDIPAMAAS_UDPIPE'=U, 'OEDIPAMAAS_MODELES'=M], Exit, _, Err),
    (   Exit == 0, exists_file(S)
    ->  lire_jsonl(S, Ls0), maplist([L0, L]>>del_dict(couts_ms, L0, _, L), Ls0, Lignes)
    ;   format(user_error, "commande de figure : code ~w~n~s~n", [Exit, Err]), Lignes = echec(Exit)
    ).

% ------------------------------------------------------------------------------------------------------------------
% l'analyse statique des imports

fermeture_des_imports(Depart, Fichiers) :- fermeture([Depart], [], Fichiers).
fermeture([], Vus, Vus).
fermeture([F|Fs], Vus, Tous) :-
    (   memberchk(F, Vus) -> fermeture(Fs, Vus, Tous)
    ;   imports_directs(F, Ds), append(Fs, Ds, Fs1), fermeture(Fs1, [F|Vus], Tous)
    ).
imports_directs(F, Ds) :-
    (   exists_file(F)
    ->  catch(( xref_source(F, [silent(true)]),
                findall(P, ( xref_uses_file(F, _, P), atom(P), exists_file(P), dans_le_depot(P) ), Ps) ), _, Ps = []),
        sort(Ps, Ds)
    ;   Ds = []
    ).
dans_le_depot(P) :- racine(R), atom_concat(R, '/oedipamaas/', Pre), sub_atom(P, 0, _, _, Pre).

code_sans_commentaires(F, Code) :-
    read_file_to_string(F, Txt, [encoding(utf8)]),
    re_sans_blocs(Txt, T1), split_string(T1, "\n", "", Ls),
    maplist([L, L1]>>( sub_string(L, B, _, _, "%") -> sub_string(L, 0, B, _, L1) ; L1 = L ), Ls, Ls1),
    atomic_list_concat(Ls1, '\n', A), atom_string(A, Code).
re_sans_blocs(T0, T) :-
    (   sub_string(T0, B, _, _, "/*"), sub_string(T0, B2, _, _, "*/"), B2 > B
    ->  sub_string(T0, 0, B, _, Av), E is B2 + 2, sub_string(T0, E, _, 0, Ap), re_sans_blocs(Ap, T1), string_concat(Av, T1, T)
    ;   T = T0
    ).

% ==================================================================================================================
% S2 : les statuts (§ 5, § 8 S2)

:- begin_tests(s2_statuts).

% aucun `declare` sans référence : la déclaration qui n'est que le libellé n'est jamais `declare`, et tout `declare` de tout
% le lot a une référence (un chiffre) dans sa chaîne, des notations et une provenance
test(un_libelle_egal_sans_reference_n_est_pas_declare) :-
    designation_unique(sans_ref_label_egal, D),
    classe(D, C), assertion(C == designe),
    assertion(hypothese_usage(D)).

test(aucun_declare_sans_reference_dans_tout_le_lot) :-
    lot_regles(R), assertion(is_list(R.lignes)),
    forall(( member(L, R.lignes), champ(L, designations, Ds), is_list(Ds), member(D, Ds), classe(D, declare) ),
           ( champ(D, chaine, Ch), assertion(sub_string_chiffre(Ch)),
             notations_de(D, Ns), assertion(Ns \== []), provenances(D, Ps), assertion(Ps \== []) )),
    forall(( cas_doc(Nom, Doc), \+ get_dict(sujet, Doc, _), get_dict(titre, Doc, T), \+ sub_string_chiffre(T) ),
           ( desigs(Nom, Ds), assertion(\+ ( member(D, Ds), classe(D, declare) )) )).

test(la_reference_citee_donne_declare_avec_la_notation_de_l_episode) :-
    forall(member(Nom, [r4_ref_fr, r4_ref_en, r4_ref_et_date, ref_sujet_genese, ref_sujet_genesis_en]),
           ( designation_unique(Nom, D), classe(D, C), assertion(C == declare), notations_de(D, Ns), assertion(Ns == ['71C131']),
             provenances(D, Ps), assertion(Ps \== []) )).

% la table de références est déclarée : l'abréviation « Gn » des exemples du § 5
test(la_reference_abregee_gn_donne_declare) :-
    forall(member(Nom, [ref_sujet_gn, r4_ref_gn]),
           ( designation_unique(Nom, D), classe(D, C), assertion(C == declare), notations_de(D, Ns), assertion(Ns == ['71C131']) )).

% contre-exemple : une référence que la table ne connaît pas ne donne pas `declare`
test(une_reference_inconnue_ne_donne_pas_declare) :-
    designation_unique(ref_sujet_inconnue, D1), classe(D1, C1), assertion(C1 == non_resolu), notations_de(D1, N1), assertion(N1 == []),
    designation_unique(r4_ref_inconnue, D2), classe(D2, C2), assertion(C2 \== declare),
    notations_de(D2, N2), assertion(subset(N2, ['71C131'])).

% aucune désignation sans l'hypothèse usage_conventionnel ; jamais de statut `designe` nu, jamais `etabli`
test(toute_designation_porte_l_hypothese_et_aucun_statut_n_est_etabli) :-
    lot_regles(R), assertion(is_list(R.lignes)),
    forall(( member(L, R.lignes), champ(L, designations, Ds), is_list(Ds), member(D, Ds) ),
           ( statut_texte(D, T), assertion(T \== ""),
             assertion(\+ sub_string(T, _, _, _, "etabli")),
             assertion(T \== "designe"),
             classe(D, C), assertion(C \== autre),
             (   memberchk(C, [designe, partielle]) -> assertion(hypothese_usage(D)) ; true ) )).

test(la_designation_partielle_porte_l_hypothese_et_la_regle) :-
    forall(member(Nom, [p_prefixe_fr, p_prefixe_en]),
           ( designation_unique(Nom, D), classe(D, C), assertion(C == partielle), assertion(hypothese_usage(D)),
             assertion(statut_contient(D, "prefixe_de_titre")), notations_de(D, Ns), assertion(Ns == ['71C131']) )).

% nom_seul : désignation du personnage, jamais d'un épisode (§ 4) ; ici, Jérôme est le personnage, 11H(JEROME)121 un épisode
test(nom_seul_ne_designe_jamais_un_episode) :-
    forall(member(Nom, [p_nom_seul_fr, p_nom_seul_en, p_nom_ambigu]),
           ( desigs(Nom, Ds), assertion(is_list(Ds)),
             forall(member(D, Ds),
                    ( notations_de(D, Ns),
                      assertion(subset(Ns, ['11H(JEROME)', '11H(JEROME OF PRAGUE)'])),
                      assertion(\+ memberchk('11H(JEROME)121', Ns)),
                      (   statut_contient(D, "nom_seul") -> assertion(\+ ( member(N, Ns), \+ memberchk(N, ['11H(JEROME)', '11H(JEROME OF PRAGUE)']) )) ; true ),
                      classe(D, Cl), assertion(Cl \== declare) )) )).

test(le_nom_complet_de_l_alias_wikidata_designe_le_personnage) :-
    designation_unique(p_nom_complet, D),
    classe(D, C), assertion(C == designe), notations_de(D, Ns), assertion(Ns == ['11H(JEROME)']), assertion(hypothese_usage(D)),
    provenances(D, Ps),
    assertion(( member(P, Ps), prov_texte(P, source, "wikidata"), prov_texte(P, id, "Q9000002") )).

test(un_episode_de_saint_se_designe_par_son_libelle_entier) :-
    attend_designe(p_episode_saint, ['11H(JEROME)121'], _).

% ambigu : toutes les notations gardées, aucune choisie
test(ambigu_garde_toutes_les_notations_fr) :-
    designation_unique(d_ambigu_fr, D),
    classe(D, C), assertion(C == ambigu),
    notations_de(D, Ns), assertion(Ns == ['94C113', '97D5']),
    forall(member(N, ['94C113', '97D5']), assertion(statut_contient(D, N))).
test(ambigu_garde_toutes_les_notations_en) :-
    designation_unique(d_ambigu_en, D),
    classe(D, C), assertion(C == ambigu), notations_de(D, Ns), assertion(Ns == ['94C113', '97D5']).
test(ambigu_entre_deux_personnages_de_meme_prenom) :-
    designation_unique(p_nom_ambigu, D),
    classe(D, C), assertion(C == ambigu),
    notations_de(D, Ns), assertion(Ns == ['11H(JEROME OF PRAGUE)', '11H(JEROME)']).

% cas limite : une seule notation vue par deux sources n'est pas une ambiguïté
test(une_notation_deux_sources_n_est_pas_ambigue) :-
    designation_unique(d_deux_sources, D),
    classe(D, C), assertion(C == designe), notations_de(D, Ns), assertion(Ns == ['71C131']),
    sources_de(D, Ss), assertion(Ss == ["iconclass", "wikidata"]).

test(un_libelle_wikidata_seul_designe_avec_sa_provenance) :-
    designation_unique(d_l2_seul, D),
    classe(D, C), assertion(C == designe), notations_de(D, Ns), assertion(Ns == ['71C131']),
    provenances(D, Ps),
    assertion(( member(P, Ps), prov_texte(P, source, "wikidata"), prov_texte(P, id, "Q9000001"), prov_texte(P, langue, "en"),
                prov_texte(P, libelle, "Binding of Isaac") )).

% non_resolu : rien
test(hors_des_divisions_retenues_rien_n_est_designe) :-
    forall(member(Nom, [h_vierge, h_paysage, h_landscape, h_existence, h_mode]), attend_non_resolu(Nom, _)).
test(un_titre_sans_rapport_est_non_resolu) :- attend_non_resolu(d_sans_titre, "sans titre").

% pas d'accomplissement présumé : le statut d'une désignation ne dit jamais que l'événement est figuré
test(aucun_statut_ne_dit_l_evenement_figure) :-
    lot_regles(R), assertion(is_list(R.lignes)),
    forall(( member(L, R.lignes), champ(L, designations, Ds), is_list(Ds), member(D, Ds), statut_texte(D, T) ),
           forall(member(Mot, ["etabli", "accompli", "represente", "montre"]), assertion(\+ sub_string(T, _, _, _, Mot)))).

:- end_tests(s2_statuts).

sub_string_chiffre(Ch) :- texte_de(Ch, S), string_chars(S, Cs), member(C, Cs), char_type(C, digit(_)), !.

% ==================================================================================================================
% S3 : la normalisation (§ 4) : chaque règle a un test positif et un contre-exemple ; une sous-chaîne seule ne désigne rien

:- begin_tests(s3_normalisation).

% règle 1 : casse, espaces, apostrophes
test(r1_casse) :- attend_designe(r1_casse, ['71C131'], "sacrifice d'isaac").
test(r1_espaces_reduits) :- attend_designe(r1_espaces, ['71C131'], "sacrifice d'isaac").
test(r1_apostrophe_u2019) :- attend_designe(r1_apos_2019, ['71C131'], "sacrifice d'isaac").
test(r1_apostrophe_u02bc) :- attend_designe(r1_apos_02bc, ['71C131'], "sacrifice d'isaac").
test(r1_contre_exemple_autre_apostrophe_u2018) :- attend_non_resolu(r1_contre_apos_2018, _).
test(r1_contre_exemple_les_accents_ne_sont_pas_normalises) :- attend_non_resolu(r1_contre_accent, _).

% règle 2 : article initial facultatif (le, la, les, l', the)
test(r2_sans_article) :- attend_designe(r2_sans_article, ['71C131'], "sacrifice d'isaac").
test(r2_l_apostrophe_typographique) :- attend_designe(r2_l_apos_2019, ['73A52'], "annonciation").
test(r2_les) :- attend_designe(r2_les, ['92I7118'], "attributs de méduse").
test(r2_the) :- attend_designe(r2_the, ['73A52'], "annunciation").
test(r2_the_facultatif) :- attend_designe(r2_en_sans_article, ['73A52'], "annunciation").
test(r2_contre_exemple_un_n_est_pas_un_article_de_la_liste) :- attend_non_resolu(r2_contre_un, "un sacrifice d'isaac").
test(r2_contre_exemple_a_n_est_pas_un_article_de_la_liste) :- attend_non_resolu(r2_contre_a, "a tower of babel").

% règle 3 : date finale et ponctuation finale
test(r3_date_vers) :- attend_designe(r3_vers, ['71C131'], "sacrifice d'isaac").
test(r3_date_c) :- attend_designe(r3_c, ['71C131'], "sacrifice of isaac").
test(r3_date_entre_parentheses) :- attend_designe(r3_paren, ['71C131'], "sacrifice d'isaac").
test(r3_ponctuation_finale) :- attend_designe(r3_ponct, ['71C131'], "sacrifice d'isaac").
test(r3_contre_exemple_une_date_initiale_n_est_pas_retiree) :- attend_non_resolu(r3_contre_date_initiale, _).

% règle 4 : la parenthèse de référence finale est retirée de la forme et gardée à part
test(r4_reference_retiree_de_la_forme_fr) :-
    designation_unique(r4_ref_fr, D), champ(D, forme_normalisee, F), assertion(F == "sacrifice d'isaac").
test(r4_reference_retiree_de_la_forme_en) :-
    designation_unique(r4_ref_en, D), champ(D, forme_normalisee, F), assertion(F == "sacrifice of isaac").
test(r4_la_date_est_retiree_avant_la_reference_dans_l_ordre_du_paragraphe) :-
    designation_unique(r4_ref_et_date, D), champ(D, forme_normalisee, F), assertion(F == "sacrifice d'isaac").
test(r4_contre_exemple_une_parenthese_qui_n_est_pas_une_reference_reste) :-
    attend_non_resolu(r4_contre_non_ref, "sacrifice d'isaac (série de photographies)").

% la forme normalisée et les règles dites : les règles appliquées sont une liste ; non vide quand la déclaration a changé
test(les_regles_appliquees_sont_dites) :-
    forall(member(Nom, [r1_casse, r2_the, r3_vers, r4_ref_fr, r1_apos_2019]),
           ( designation_unique(Nom, D), champ(D, regles, Rs), assertion(is_list(Rs)), assertion(Rs \== []),
             forall(member(Rg, Rs), assertion(( string(Rg) ; atom(Rg) ))) )).

% § 4 : les sous-chaînes ne sont pas normalisées ; une sous-chaîne seule ne désigne rien
test(une_sous_chaine_seule_ne_designe_rien) :-
    forall(member(Nom, [p_sous_1, p_sous_2, p_babel, p_suffixe]), attend_non_resolu(Nom, _)).
test(contre_exemple_92I7118_une_recherche_de_sous_chaine_libre) :-
    forall(member(Nom, [p_medusa_fr, p_medusa_en]),
           ( designation_unique(Nom, D), notations_de(D, Ns), assertion(\+ memberchk('92I7118', Ns)),
             classe(D, C), assertion(C == non_resolu) )).
test(le_genitif_saxon_n_est_pas_normalise) :- attend_non_resolu(p_genitif, "isaac's sacrifice").

% les deux règles nommées de la désignation partielle
test(prefixe_de_titre_fr) :-
    designation_unique(p_prefixe_fr, D),
    classe(D, C), assertion(C == partielle), assertion(statut_contient(D, "prefixe_de_titre")),
    notations_de(D, Ns), assertion(Ns == ['71C131']),
    provenances(D, Ps), assertion(( member(P, Ps), prov_texte(P, source, "iconclass"), prov_texte(P, id, "71C131") )).
test(prefixe_de_titre_en) :-
    designation_unique(p_prefixe_en, D),
    classe(D, C), assertion(C == partielle), assertion(statut_contient(D, "prefixe_de_titre")),
    notations_de(D, Ns), assertion(Ns == ['71C131']).
test(le_complement_d_agent_n_est_pas_normalise_la_forme_garde_le_complement) :-
    designation_unique(p_prefixe_fr, D), champ(D, forme_normalisee, F), assertion(F == "sacrifice d'isaac par abraham").
test(la_regle_nommee_est_l_une_des_deux_du_paragraphe) :-
    lot_regles(R), assertion(is_list(R.lignes)),
    forall(( member(L, R.lignes), champ(L, designations, Ds), is_list(Ds), member(D, Ds), classe(D, partielle) ),
           assertion(( statut_contient(D, "prefixe_de_titre") ; statut_contient(D, "nom_seul") ))).

% les libellés de la table sont normalisés de la même façon (§ 4 : « à la déclaration et aux libellés de la table »)
test(un_libelle_de_la_table_a_apostrophe_typographique_se_designe_en_apostrophe_droite) :-
    attend_designe(d_europe, ['83(OVID, Metamorphoses II:833-875)'], _).
test(un_libelle_avec_reference_se_designe_sans_elle) :-
    forall(member(Nom, [d_samaritain, d_david]), ( designation_unique(Nom, D), classe(D, C), assertion(C == designe) )),
    designation_unique(d_samaritain, D1), notations_de(D1, N1), assertion(N1 == ['73C861']),
    designation_unique(d_david, D2), notations_de(D2, N2), assertion(N2 == ['71H7']).
test(des_libelles_des_divisions_9_8_et_11HH) :-
    attend_designe(d_socrate, ['98B1'], "mort de socrate"),
    attend_designe(d_orphee, ['94O21'], "orphée et eurydice"),
    attend_designe(d_babel, ['71B42'], "tour de babel"),
    attend_designe(d_barbe, ['11HH(BARBARA)'], "martyre barbe"),
    attend_designe(d_barbara, ['11HH(BARBARA)'], "martyr barbara"),
    attend_designe(d_flight, ['73B641'], "flight into egypt").
test(l2_alias_et_libelle_fr) :- attend_designe(d_l2_alias_fr, ['71C131'], "ligature d'isaac").

% tout libellé L1 des divisions retenues, déclaré tel quel, désigne sa notation (§ 5, ligne « égale un libellé de L1 »)
test(chaque_libelle_l1_se_designe_lui_meme) :-
    memo(lot_verbatim, lot_verbatim_calcul, R), assertion(is_list(R.lignes)),
    forall(( verbatim(Id, _Langue, N, in, _Ch) ),
           ( atom_string(Id, IdS), designations_du(R, IdS, Ds), assertion(is_list(Ds)), assertion(length(Ds, 1)), Ds = [D|_],
             classe(D, C), assertion(memberchk(C, [designe, declare, ambigu])),
             notations_de(D, Ns), assertion(memberchk(N, Ns)) )).
test(aucun_libelle_hors_des_divisions_ne_se_designe) :-
    memo(lot_verbatim, lot_verbatim_calcul, R), assertion(is_list(R.lignes)),
    forall(( verbatim(Id, _Langue, _N, out, _Ch) ),
           ( atom_string(Id, IdS), designations_du(R, IdS, Ds), assertion(is_list(Ds)), Ds = [D|_],
             classe(D, C), assertion(C == non_resolu) )).

:- end_tests(s3_normalisation).

% les libellés du dossier Iconclass d'essai, lus dans ses fichiers txt (disposition d'iconclass-data)
verbatim(Id, Langue, N, Zone, Ch) :-
    memo(verbatim_liste, verbatim_calcul, Ls), member(v(Id, Langue, N, Zone, Ch), Ls).
verbatim_calcul(Ls) :-
    donnees('iconclass-data/txt', Base),
    findall(v(Id, Lg, N, Zone, Ch),
            ( member(Lg, [fr, en]), directory_file_path(Base, Lg, Dl), directory_member(Dl, F, [extensions([txt])]),
              lignes_de(F, Lignes), nth1(I, Lignes, Ligne),
              split_string(Ligne, "|", "", [Ns|Rs]), Rs \== [], atomic_list_concat(Rs, '|', ChA), atom_string(ChA, Ch),
              atom_string(N, Ns), \+ memberchk(N, ['7', '9']),
              zone(N, Zone),
              file_base_name(F, Fb), format(atom(Id), "v_~w_~w_~d", [Lg, Fb, I]) ),
            Ls0), sort(Ls0, Ls).
zone(N, in) :- ( sub_atom(N, 0, _, _, '7') ; sub_atom(N, 0, _, _, '8') ; sub_atom(N, 0, _, _, '9') ; sub_atom(N, 0, _, _, '11H') ), !.
zone(_, out).
lot_verbatim_calcul(R) :-
    findall(_{id: IdS, langue: Lg, titre: Ch}, ( verbatim(Id, Lg, _, _, Ch), atom_string(Id, IdS) ), Docs),
    analyser(Docs, normale, R).

% ==================================================================================================================
% la propriété générale : bruit de normalisation (P-A), sous-chaîne ou mots ajoutés (P-B) ; graine fixe ou OEDIPAMAAS_GRAINE

:- begin_tests(s3_proprietes_generales).

% P-A : toute déclaration obtenue d'un libellé par les seules règles 1 à 3 désigne la même notation avec la même forme
test(p_a_le_bruit_de_normalisation_ne_change_pas_la_designation) :-
    graine(S), set_random(seed(S)),
    format(user_error, "s3_proprietes_generales P-A : graine ~d (OEDIPAMAAS_GRAINE)~n", [S]),
    findall(c(I, Base, Titre), ( between(1, 40, I), base_au_hasard(Base), bruit(Base, Titre) ), Cas),
    findall(_{id: Id, langue: Lg, titre: Titre}, ( member(c(I, b(Lg, _, _), Titre), Cas), format(string(Id), "pa_~d", [I]) ), Docs),
    analyser(Docs, normale, R), assertion(R.exit == 0), assertion(is_list(R.lignes)),
    forall(member(c(I, b(_, NF, N), Titre), Cas),
           ( format(string(Id), "pa_~d", [I]), designations_du(R, Id, Ds),
             assertion(Ds = [_]), Ds = [D|_],
             classe(D, Cl), notations_de(D, Ns), champ(D, forme_normalisee, F),
             assertion(Titre-Cl == Titre-designe), assertion(Titre-Ns == Titre-[N]), assertion(Titre-F == Titre-NF),
             assertion(hypothese_usage(D)) )).

% P-B : une sous-suite propre des mots, ou la déclaration avec un mot ajouté devant ou derrière, ne désigne rien
test(p_b_une_sous_chaine_ou_des_mots_ajoutes_ne_designent_rien) :-
    graine(S0), S is S0 + 1, set_random(seed(S)),
    format(user_error, "s3_proprietes_generales P-B : graine ~d (OEDIPAMAAS_GRAINE + 1)~n", [S]),
    findall(c(I, Lg, Titre), ( between(1, 40, I), base_au_hasard(Base), Base = b(Lg, _, _), contre(Base, Titre) ), Cas),
    findall(_{id: Id, langue: Lg, titre: Titre}, ( member(c(I, Lg, Titre), Cas), format(string(Id), "pb_~d", [I]) ), Docs),
    analyser(Docs, normale, R), assertion(R.exit == 0), assertion(is_list(R.lignes)),
    forall(member(c(I, _, Titre), Cas),
           ( format(string(Id), "pb_~d", [I]), designations_du(R, Id, Ds),
             assertion(Ds = [_]), Ds = [D|_],
             classe(D, Cl), notations_de(D, Ns),
             assertion(Titre-Cl == Titre-non_resolu), assertion(Titre-Ns == Titre-[]) )).

:- end_tests(s3_proprietes_generales).

graine(S) :-
    (   getenv('OEDIPAMAAS_GRAINE', A), A \== ''
    ->  ( atom_number(A, S0), integer(S0) -> S = S0 ; domain_error('OEDIPAMAAS_GRAINE : un entier', A) )   % pas de repli silencieux
    ;   S = 20261220
    ).

% b(Langue, FormeNormaliseeAttendue, Notation) : formes normales écrites à la main d'après les libellés de la table d'essai
bases([ b(fr, "sacrifice d'isaac", '71C131'), b(fr, "tour de babel", '71B42'), b(fr, "fuite en égypte", '73B641'),
        b(fr, "orphée et eurydice", '94O21'), b(fr, "bon samaritain", '73C861'), b(fr, "annonciation", '73A52'),
        b(fr, "mort de socrate", '98B1'),
        b(en, "tower of babel", '71B42'), b(en, "flight into egypt", '73B641'), b(en, "annunciation", '73A52'),
        b(en, "orpheus and eurydice", '94O21'), b(en, "good samaritan", '73C861') ]).
base_au_hasard(B) :- bases(Bs), random_member(B, Bs).

bruit(b(Lg, NF, _), Titre) :-
    split_string(NF, " ", "", Mots0), maplist(casse_au_hasard, Mots0, Mots1),
    joindre(Mots1, Corps), article_au_hasard(Lg, Art), suffixe_au_hasard(Suf),
    atomic_list_concat([Art, Corps, Suf], T0),
    apostrophe_au_hasard(T0, T1), atom_string(T1, Titre).

joindre([M], M) :- !.
joindre([M|Ms], R) :-
    joindre(Ms, R0), random_between(1, 3, K), length(Esp, K), maplist(=(' '), Esp), atomic_list_concat(Esp, E),
    atomic_list_concat([M, E, R0], R).

casse_au_hasard(M, M1) :-
    random_member(Op, [bas, haut, cap]),
    (   Op == bas -> string_lower(M, M1)
    ;   Op == haut -> string_upper(M, M1)
    ;   sub_string(M, 0, 1, _, F), sub_string(M, 1, _, 0, Rest), string_upper(F, FU), string_lower(Rest, RL), string_concat(FU, RL, M1)
    ).
article_au_hasard(fr, A) :- random_member(A, ['', '', 'Le ', 'La ', 'LES ', 'l\'', 'L\x2019\']).
article_au_hasard(en, A) :- random_member(A, ['', '', 'The ', 'the ', 'THE ']).
suffixe_au_hasard(S) :-
    random_between(1400, 2020, Y),
    random_member(F, [aucun, vers, c, paren, point]),
    (   F == aucun -> S = ''
    ;   F == vers -> format(atom(S), ', vers ~d', [Y])
    ;   F == c -> format(atom(S), ', c. ~d', [Y])
    ;   F == paren -> format(atom(S), ' (~d)', [Y])
    ;   S = '.'
    ).
apostrophe_au_hasard(T0, T) :-
    random_member(V, ['\'', '\'', '\x2019\', '\x2BC\']),
    atomic_list_concat(Ps, '\'', T0), atomic_list_concat(Ps, V, T).

% contre-exemples : une sous-suite propre contiguë des mots de la forme normale, ou un mot ajouté devant ou derrière
contre(b(Lg, NF, _), Titre) :-
    split_string(NF, " ", "", Mots), length(Mots, N),
    (   N >= 2 -> random_member(Op, [sous_suite, devant, derriere]) ; random_member(Op, [devant, derriere]) ),
    contre_(Op, Lg, Mots, N, T), atom_string(T, Titre).
contre_(sous_suite, _, Mots, N, T) :-
    Max1 is N - 1, random_between(1, Max1, Len), Reste is N - Len, random_between(0, Reste, Deb),
    length(Av, Deb), append(Av, R, Mots), length(Sub, Len), append(Sub, _, R), atomic_list_concat(Sub, ' ', T).
contre_(devant, Lg, Mots, _, T) :- mot_devant(Lg, W), atomic_list_concat([W|Mots], ' ', T).
contre_(derriere, Lg, Mots, _, T) :- mot_derriere(Lg, W), append(Mots, [W], Ms), atomic_list_concat(Ms, ' ', T).
mot_devant(fr, W) :- random_member(W, [notre, ma, grande, nouvelle, derniere]).
mot_devant(en, W) :- random_member(W, [our, my, big, new, last]).
mot_derriere(fr, W) :- random_member(W, [revisite, 'et moi', encore, 'sans fin']).
mot_derriere(en, W) :- random_member(W, [revisited, 'and me', again, 'without end']).

% ==================================================================================================================
% S4 : la sortie (§ 6, § 8 S4)

:- begin_tests(s4_sortie).

test(la_commande_s_acheve_sans_erreur_et_ecrit_la_sortie_et_le_manifeste) :-
    lot_regles(R), assertion(R.exit == 0), assertion(R.lignes \== absente),
    assertion(exists_file(R.sortie)), assertion(exists_file(R.fichier_manifeste)),
    assertion(\+ sub_string(R.err, _, _, _, "Unhandled")), assertion(\+ sub_string(R.err, _, _, _, "raised exception")).

test(une_ligne_par_document_dans_l_ordre_de_l_entree) :-
    lot_regles(R), assertion(is_list(R.lignes)),
    findall(Id, ( cas_doc(_, Doc), get_dict(id, Doc, Id0), texte_de(Id0, Id) ), Ids),
    findall(Id, ( member(L, R.lignes), champ(L, document, Id0), texte_de(Id0, Id) ), Ids2),
    assertion(Ids == Ids2).

test(le_schema_ferme_est_valide_sur_chaque_ligne) :-
    lot_regles(R), assertion(is_list(R.lignes)),
    forall(member(L, R.lignes), ( valide_ligne(L, Es), assertion(Es == []) )).

test(le_document_est_l_id_du_document_meme_entier) :-
    lot_regles(R), assertion(is_list(R.lignes)),
    assertion(( member(L, R.lignes), champ(L, document, Dc), Dc == 7,
                champ(L, designations, [D|_]), champ(D, id, Id), sub_string(Id, 0, _, _, "7/sujet/") )).
test(une_ligne_sans_declaration_a_des_designations_vides) :-
    forall(member(Nom, [f_texte_description, f_texte_sans_genre, f_sans_declaration]),
           ( desigs(Nom, Ds), assertion(Ds == []) )).

test(les_identifiants_sont_uniques_et_de_la_forme_document_sujet_n) :-
    lot_regles(R), assertion(is_list(R.lignes)),
    findall(Id, ( member(L, R.lignes), champ(L, designations, Ds), is_list(Ds), member(D, Ds), champ(D, id, Id) ), Ids),
    assertion(Ids \== []), sort(Ids, S), length(Ids, N), length(S, N2), assertion(N == N2),
    forall(( member(L, R.lignes), champ(L, document, Dc), texte_de(Dc, DcS), champ(L, designations, Ds), is_list(Ds), member(D, Ds) ),
           ( champ(D, id, Id), format(string(Pre), "~s/sujet/", [DcS]),
             assertion(( string_concat(Pre, Suf, Id), number_string(K, Suf), integer(K), K >= 0 )) )).

test(meme_lot_meme_sortie_a_l_octet) :-
    lot_regles(R0), findall(Doc, cas_doc(_, Doc), Docs),
    analyser(Docs, normale, R1), assertion(R1.exit == 0),
    sha_fichier(R0.sortie, H0), sha_fichier(R1.sortie, H1), assertion(H0 == H1).

test(le_resultat_d_un_document_ne_depend_pas_des_autres_ni_de_l_ordre) :-
    lot_regles(R0), findall(Doc, cas_doc(_, Doc), Docs0), reverse(Docs0, Docs),
    analyser(Docs, normale, R1), assertion(R1.exit == 0),
    assertion(is_list(R0.lignes)), assertion(is_list(R1.lignes)), is_list(R0.lignes), is_list(R1.lignes),
    msort(R0.lignes, S0), msort(R1.lignes, S1), assertion(S0 == S1).

test(provenance_non_vide_pour_toute_designation) :-
    lot_regles(R), assertion(is_list(R.lignes)),
    forall(( member(L, R.lignes), champ(L, designations, Ds), is_list(Ds), member(D, Ds), classe(D, C), C \== non_resolu ),
           ( provenances(D, Ps), assertion(Ps \== []), notations_de(D, Ns), assertion(Ns \== []) )).

test(la_provenance_garde_source_identifiant_langue_et_chaine_d_origine) :-
    designation_unique(r4_ref_fr, D), provenances(D, Ps),
    assertion(( member(P, Ps), prov_texte(P, source, "iconclass"), prov_texte(P, id, "71C131"), prov_texte(P, langue, "fr"),
                prov_texte(P, libelle, "le sacrifice d'Isaac (Genèse 22)") )),
    designation_unique(d_europe, D2), provenances(D2, Ps2),
    assertion(( member(P2, Ps2), prov_texte(P2, id, "83(OVID, Metamorphoses II:833-875)"), prov_texte(P2, langue, "en"),
                prov_texte(P2, libelle, Lib), sub_string(Lib, _, _, _, "Jupiter\x2019\s abduction of Europa") )).

test(la_chaine_est_la_declaration_telle_quelle) :-
    forall(member(Nom, [r1_casse, r1_espaces, r1_apos_2019, r3_vers, r4_ref_fr, p_prefixe_fr]),
           ( cas_doc(Nom, Doc), get_dict(titre, Doc, Ch), designation_unique(Nom, D), champ(D, chaine, Ch1), assertion(Ch1 == Ch) )).

test(les_declarations_lues_sont_titre_titre_texte_et_sujet) :-
    designation_unique(f_texte_titre, D1), champ(D1, declaration, K1), assertion(K1 == "titre_texte"),
    classe(D1, C1), assertion(C1 == designe), notations_de(D1, N1), assertion(N1 == ['71C131']),
    desigs(f_titre_et_sujet, Ds), assertion(length(Ds, 2)),
    findall(K-Ns, ( member(D, Ds), champ(D, declaration, K), notations_de(D, Ns) ), Ps0), msort(Ps0, Ps),
    assertion(Ps == ["sujet"-['71B42'], "titre"-['71C131']]),
    desigs(f_titre_et_texte_titre, Ds3), assertion(length(Ds3, 2)),
    findall(K3, ( member(D3, Ds3), champ(D3, declaration, K3) ), Ks3), msort(Ks3, K3s), assertion(K3s == ["titre", "titre_texte"]).

test(tout_autre_champ_est_ignore) :-
    designation_unique(f_description_ignoree, D), champ(D, declaration, K), assertion(K == "titre"), champ(D, chaine, Ch), assertion(Ch == "Sans titre"),
    designation_unique(f_champs_etrangers, E), designation_unique(sans_ref_label_egal, E0),
    forall(member(Cle, [forme_normalisee, statut, notations, regles]), ( champ(E, Cle, V1), champ(E0, Cle, V0), assertion(V1 == V0) )).

test(les_versions_sont_ecrites_sur_chaque_ligne_et_les_memes_dans_tout_le_lot) :-
    lot_regles(R), assertion(is_list(R.lignes)),
    findall(V, ( member(L, R.lignes), champ(L, versions, V) ), Vs), sort(Vs, S), assertion(length(S, 1)),
    S = [V1], forall(member(K, [table, exclusions, regles]), ( champ(V1, K, X), assertion(( string(X), X \== "" )) )).

test(l_empreinte_de_la_table_change_avec_la_table) :-
    Doc = _{id: "s4_v", langue: "fr", titre: "La Tour de Babel"},
    analyser([Doc], normale, R1), analyser([Doc], vide, R2),
    assertion(is_list(R1.lignes)), assertion(is_list(R2.lignes)),
    R1.lignes = [L1|_], R2.lignes = [L2|_],
    champ(L1, versions, V1), champ(L2, versions, V2), champ(V1, table, T1), champ(V2, table, T2),
    assertion(T1 \== T2),
    champ(V1, exclusions, E1), champ(V2, exclusions, E2), assertion(string(E1)), assertion(string(E2)),
    champ(V1, regles, G1), champ(V2, regles, G2), assertion(G1 == G2).

test(le_manifeste_de_lot_porte_les_comptes_par_statut_et_les_empreintes) :-
    lot_regles(R), Man = R.manifeste, assertion(is_dict(Man)),
    (   is_dict(Man)
    ->  with_output_to(string(Txt), json_write_dict(current_output, Man, [width(0)])),
        R.lignes = [L|_], champ(L, versions, V),
        forall(member(K, [table, exclusions, regles]), ( champ(V, K, E), assertion(sub_string(Txt, _, _, _, E)) )),
        findall(Cmp, ( designations_de_toutes(R, D), classe(D, Cl), Cmp = Cl ), Cl0), length(Cl0, NbDesig),
        assertion(( sous_dict_de_comptes(Man, Comptes), sum_values(Comptes, NbDesig), get_dict(non_resolu, Comptes, _) ))
    ;   true ).

test(une_table_inexistante_est_refusee_sans_ecrire_de_sortie) :-
    sous_espace(sans_table, Dir), directory_file_path(Dir, 'e.jsonl', E), directory_file_path(Dir, 's.jsonl', S),
    ecrire_jsonl(E, [_{id: "z", langue: "fr", titre: "La Tour de Babel"}]),
    directory_file_path(Dir, 'absente', T),
    canal(E, S, T, Exit, _, _),
    assertion(integer(Exit)), assertion(Exit \== 0), assertion(\+ exists_file(S)).

test(une_entree_inexistante_est_refusee) :-
    table_dir(normale, TD), sous_espace(sans_entree, Dir), directory_file_path(Dir, 's.jsonl', S), directory_file_path(Dir, 'absente.jsonl', E),
    canal(E, S, TD, Exit, _, _), assertion(integer(Exit)), assertion(Exit \== 0), assertion(\+ exists_file(S)).

% le validateur de la sortie de ce fichier de tests accepte le conforme et refuse les mutations (il n'est pas complaisant)
test(le_validateur_accepte_les_sorties_ecrites_a_la_main) :-
    donnees('sujets_s5.jsonl', F), lire_jsonl(F, Ls), assertion(Ls \== []),
    forall(member(L, Ls), ( valide_ligne(L, Es), assertion(Es == []) )).
test(le_validateur_refuse_les_mutations, [forall(mutation(Nom, Mut))]) :-
    donnees('sujets_s5.jsonl', F), lire_jsonl(F, [L|_]),
    call(Mut, L, M), valide_ligne(M, Es), assertion(Nom-Es \== Nom-[]).

:- end_tests(s4_sortie).

designations_de_toutes(R, D) :- member(L, R.lignes), champ(L, designations, Ds), is_list(Ds), member(D, Ds).
% un sous-objet du manifeste dont toutes les valeurs sont des entiers
sous_dict_de_comptes(Man, C) :- is_dict(Man), ( tout_entier(Man) -> C = Man ; get_dict(_, Man, V), sous_dict_de_comptes(V, C) ).
tout_entier(D) :- dict_pairs(D, _, Ps), Ps \== [], forall(member(_-V, Ps), integer(V)).
sum_values(D, S) :- dict_pairs(D, _, Ps), pairs_values(Ps, Vs), sum_list(Vs, S).

% les mutations du validateur
mutation(sans_cle, [L, M]>>del_dict(canal, L, _, M)).
mutation(cle_en_plus, [L, M]>>put_dict(extra, L, 1, M)).
mutation(mauvais_canal, [L, M]>>put_dict(canal, L, "figure", M)).
mutation(version_inconnue, [L, M]>>put_dict(protocole_sujets, L, "2.0", M)).
mutation(designation_sans_provenance, [L, M]>>( get_dict(designations, L, [D|Ds]), put_dict(provenance, D, [], D1), put_dict(designations, L, [D1|Ds], M) )).
mutation(declaration_inconnue, [L, M]>>( get_dict(designations, L, [D|Ds]), put_dict(declaration, D, "description", D1), put_dict(designations, L, [D1|Ds], M) )).
mutation(cle_en_plus_dans_la_provenance, [L, M]>>( get_dict(designations, L, [D|Ds]), get_dict(provenance, D, [P|Ps]), put_dict(x, P, 1, P1),
                                                  put_dict(provenance, D, [P1|Ps], D1), put_dict(designations, L, [D1|Ds], M) )).
mutation(versions_sans_cle, [L, M]>>( get_dict(versions, L, V), del_dict(table, V, _, V1), put_dict(versions, L, V1, M) )).
mutation(identifiant_hors_forme, [L, M]>>( get_dict(designations, L, [D|Ds]), put_dict(id, D, "autre", D1), put_dict(designations, L, [D1|Ds], M) )).
mutation(notations_pas_une_liste, [L, M]>>( get_dict(designations, L, [D|Ds]), put_dict(notations, D, "71C131", D1), put_dict(designations, L, [D1|Ds], M) )).

% le schéma fermé (§ 6)
cles_exactes(D, Attendues) :- dict_pairs(D, _, Ps), pairs_keys(Ps, Ks), msort(Ks, S1), msort(Attendues, S2), S1 == S2.

valide_ligne(L, Es) :- findall(E, erreur_ligne(L, E), Es).

erreur_ligne(L, E) :- \+ is_dict(L), !, E = pas_un_objet.
erreur_ligne(L, E) :-
    (   \+ cles_exactes(L, [canal, protocole_sujets, document, designations, versions]) -> E = cles_de_la_ligne
    ;   get_dict(canal, L, C), C \== "sujets", E = canal(C)
    ;   get_dict(protocole_sujets, L, P), P \== "1.0", E = protocole_sujets(P)
    ;   get_dict(document, L, Dc), \+ ( string(Dc) ; integer(Dc) ), E = document(Dc)
    ;   get_dict(designations, L, Ds), \+ is_list(Ds), E = designations_pas_une_liste
    ;   get_dict(designations, L, Ds), is_list(Ds), get_dict(document, L, Dc), member(D, Ds), erreur_designation(Dc, D, E)
    ;   get_dict(versions, L, V), erreur_versions(V, E)
    ).

erreur_versions(V, E) :-
    (   \+ is_dict(V) -> E = versions_pas_un_objet
    ;   \+ cles_exactes(V, [table, exclusions, regles]) -> E = cles_des_versions
    ;   member(K, [table, exclusions, regles]), get_dict(K, V, X), \+ ( string(X), X \== "" ), E = version_vide(K)
    ).

erreur_designation(Doc, D, E) :-
    (   \+ is_dict(D) -> E = designation_pas_un_objet
    ;   \+ cles_exactes(D, [id, declaration, chaine, forme_normalisee, statut, notations, provenance, regles]) -> E = cles_de_la_designation
    ;   get_dict(id, D, Id), \+ ( string(Id), format(string(Pre), "~w/sujet/", [Doc]), string_concat(Pre, Suf, Id), number_string(K, Suf), integer(K), K >= 0 ),
        E = identifiant(Id)
    ;   get_dict(declaration, D, K), \+ memberchk(K, ["titre", "titre_texte", "sujet"]), E = declaration(K)
    ;   member(Cle, [chaine, forme_normalisee]), get_dict(Cle, D, X), \+ string(X), E = pas_une_chaine(Cle)
    ;   get_dict(statut, D, S), \+ ( string(S) ; is_dict(S) ), E = statut_de_type_inattendu
    ;   statut_texte(D, T), T == "", E = statut_vide
    ;   get_dict(notations, D, Ns), \+ ( is_list(Ns), forall(member(N, Ns), string(N)) ), E = notations
    ;   get_dict(regles, D, Rs), \+ ( is_list(Rs), forall(member(R, Rs), string(R)) ), E = regles
    ;   get_dict(provenance, D, Ps), \+ is_list(Ps), E = provenance_pas_une_liste
    ;   get_dict(provenance, D, Ps), is_list(Ps), member(P, Ps), erreur_provenance(P, E)
    ;   classe(D, Cl), Cl \== non_resolu, get_dict(provenance, D, []), E = designation_sans_provenance
    ;   classe(D, Cl), Cl \== non_resolu, get_dict(notations, D, []), E = designation_sans_notation
    ;   classe(D, non_resolu), get_dict(notations, D, Ns2), Ns2 \== [], E = non_resolu_avec_notations
    ).

erreur_provenance(P, E) :-
    (   \+ is_dict(P) -> E = provenance_pas_un_objet
    ;   \+ cles_exactes(P, [source, id, langue, libelle]) -> E = cles_de_la_provenance
    ;   get_dict(source, P, S), \+ memberchk(S, ["iconclass", "wikidata"]), E = source(S)
    ;   get_dict(langue, P, Lg), \+ memberchk(Lg, ["fr", "en"]), E = langue(Lg)
    ;   member(K, [id, libelle]), get_dict(K, P, X), \+ ( string(X), X \== "" ), E = vide(K)
    ).

% ==================================================================================================================
% S5 : les correspondances (§ 7, § 8 S5)

:- begin_tests(s5_correspondances).

test(les_sorties_de_figure_ecrites_a_la_main_sont_du_protocole_1_5) :-
    donnees('figure_s5.jsonl', F), lire_jsonl(F, Ls), length(Ls, 4),
    forall(member(L, Ls), ( valider_sortie(L, Es), assertion(Es == []), assertion(L.protocole == "1.5") )).

test(la_commande_s_acheve_et_ecrit_le_fichier) :-
    corr_run(R), assertion(R.exit == 0), assertion(exists_file(R.sortie)), assertion(R.lignes \== illisible).

% les quatre relations, sur le lot construit à la main (docA : désignations 1 = 71C131, 2 = 11H(JEROME))
test(meme_code) :- relation_attendue("docA/fig/1", "docA/sujet/1", "meme_code").
test(code_plus_general_ancetre_direct) :- relation_attendue("docA/fig/2", "docA/sujet/1", "code_plus_general").
test(code_plus_general_ancetre_lointain) :- relation_attendue("docA/fig/7", "docA/sujet/1", "code_plus_general").
test(code_plus_specifique_descendant) :- relation_attendue("docA/fig/3", "docA/sujet/1", "code_plus_specifique").
test(code_plus_specifique_par_une_cle) :- relation_attendue("docA/fig/6", "docA/sujet/1", "code_plus_specifique").
test(code_plus_specifique_d_un_personnage) :- relation_attendue("docA/fig/9", "docA/sujet/2", "code_plus_specifique").
test(sans_rapport_etabli_notations_voisines) :- relation_attendue("docA/fig/4", "docA/sujet/1", "sans_rapport_etabli").
test(sans_rapport_etabli_autre_division) :- relation_attendue("docA/fig/5", "docA/sujet/1", "sans_rapport_etabli").
test(sans_rapport_etabli_un_nom_de_personnage_n_est_pas_un_prefixe_de_l_autre) :-
    relation_attendue("docA/fig/8", "docA/sujet/2", "sans_rapport_etabli"),
    relation_attendue("docA/fig/8", "docA/sujet/1", "sans_rapport_etabli").
test(le_calcul_est_ecrit_pour_chaque_correspondance) :-
    corr_run(R), assertion(is_list(R.rows)), assertion(R.rows \== []),
    forall(member(c(_, _, _, Calc), R.rows), assertion(Calc \== "")).

test(chaque_paire_code_designation_a_une_relation_et_une_seule_sur_docA) :-
    corr_run(R), assertion(is_list(R.rows)),
    forall(( between(1, 9, I), member(S, ["docA/sujet/1", "docA/sujet/2"]) ),
           ( format(string(F), "docA/fig/~d", [I]),
             findall(Rel, member(c(F, S, Rel, _), R.rows), Rels), assertion(Rels = [_]) )),
    assertion(\+ ( member(c(F2, _, _, _), R.rows), sub_string(F2, 0, _, _, "docA/"), \+ identifiant_fig_valide(F2, 9) )).

% une désignation ambiguë : toutes ses notations comptent ; une non résolue ne désigne rien
test(ambigu_la_relation_de_chaque_notation_est_calculee) :-
    corr_run(R), assertion(is_list(R.rows)),
    findall(Rel, member(c("docB/fig/1", "docB/sujet/2", Rel, _), R.rows), Rels),
    assertion(memberchk("code_plus_general", Rels)),
    assertion(\+ ( member(X, Rels), memberchk(X, ["meme_code", "code_plus_specifique"]) )),
    findall(Rel2, member(c("docB/fig/2", "docB/sujet/2", Rel2, _), R.rows), Rels2),
    assertion(\+ ( member(X2, Rels2), X2 \== "sans_rapport_etabli" )).
test(non_resolu_ne_designe_rien_donc_aucune_relation_de_rapport) :-
    corr_run(R), assertion(is_list(R.rows)),
    assertion(\+ ( member(c(_, "docB/sujet/1", Rel, _), R.rows), Rel \== "sans_rapport_etabli" )).
test(la_designation_simple_du_meme_lot) :-
    relation_attendue("docB/fig/2", "docB/sujet/3", "meme_code"),
    relation_attendue("docB/fig/1", "docB/sujet/3", "sans_rapport_etabli").

% même lot : même document ; un document sans l'autre ne donne rien
test(un_document_sans_sortie_de_sujets_ne_donne_rien) :-
    corr_run(R), assertion(is_list(R.rows)), assertion(\+ ( member(c(F, _, _, _), R.rows), sub_string(F, 0, _, _, "docC/") )).
test(un_document_sans_sortie_de_figure_ne_donne_rien) :-
    corr_run(R), assertion(is_list(R.rows)), assertion(\+ ( member(c(_, S, _, _), R.rows), sub_string(S, 0, _, _, "docD/") )).
test(une_figure_sans_code_ne_donne_rien) :-
    corr_run(R), assertion(is_list(R.rows)),
    assertion(\+ ( member(c(F, S, _, _), R.rows), ( sub_string(F, 0, _, _, "docE/") ; sub_string(S, 0, _, _, "docE/") ) )).

% aucune modification des fichiers d'entrée ; une correspondance ne change aucun statut
test(les_fichiers_d_entree_ne_sont_pas_modifies) :-
    corr_run(R), assertion(R.exit == 0), assertion(exists_file(R.sortie)), assertion(R.avant == R.apres).
test(la_sortie_ne_porte_aucun_statut_ni_aucun_changement_de_statut) :-
    corr_run(R), assertion(exists_file(R.sortie)), read_file_to_string(R.sortie, Txt, [encoding(utf8)]),
    forall(member(Mot, ["usage_conventionnel", "designe_sous_hypothese", "declare", "non_resolu"]), assertion(\+ sub_string(Txt, _, _, _, Mot))).
test(meme_lot_meme_sortie_a_l_octet) :-
    corr_run(R), donnees('figure_s5.jsonl', F), donnees('sujets_s5.jsonl', S),
    sous_espace(corr_bis, Dir), directory_file_path(Dir, 'c.out', C),
    lancer('oedipamaas/sujets/correspondances.pl', ['--figure', F, '--sujets', S, '--sortie', C], [], Exit, _, _),
    assertion(Exit == 0), sha_fichier(R.sortie, H0), sha_fichier(C, H1), assertion(H0 == H1).

test(un_fichier_de_figure_inexistant_est_refuse) :-
    donnees('sujets_s5.jsonl', S), sous_espace(corr_err, Dir), directory_file_path(Dir, 'absent.jsonl', F), directory_file_path(Dir, 'c.out', C),
    lancer('oedipamaas/sujets/correspondances.pl', ['--figure', F, '--sujets', S, '--sortie', C], [], Exit, _, _),
    assertion(integer(Exit)), assertion(Exit \== 0), assertion(\+ exists_file(C)).

:- end_tests(s5_correspondances).

identifiant_fig_valide(F, Max) :- sub_string(F, 0, _, _, "docA/fig/"), string_concat("docA/fig/", Suf, F), number_string(K, Suf), integer(K), K >= 1, K =< Max.

relation_attendue(Fig, Suj, Rel) :-
    corr_run(R), assertion(is_list(R.rows)),
    findall(X, member(c(Fig, Suj, X, _), R.rows), Xs),
    assertion(Xs == [Rel]).

corr_run(R) :- memo(corr_run, corr_run_calcul, R).
corr_run_calcul(R) :-
    donnees('figure_s5.jsonl', F), donnees('sujets_s5.jsonl', S),
    sous_espace(corr, Dir), directory_file_path(Dir, 'c.out', C),
    sha_fichier(F, HF), sha_fichier(S, HS),
    lancer('oedipamaas/sujets/correspondances.pl', ['--figure', F, '--sujets', S, '--sortie', C], [], Exit, Out, Err),
    sha_fichier(F, HF2), sha_fichier(S, HS2),
    (   exists_file(C) -> catch(lire_corr(C, Rows), _, Rows = illisible) ; Rows = absente ),
    R = res{exit: Exit, sortie: C, rows: Rows, lignes: Rows, out: Out, err: Err, avant: HF-HS, apres: HF2-HS2}.

% le fichier de correspondances : termes Prolog correspondance/4, ou lignes JSON (clés contenant fig, suj, relation, calcul)
lire_corr(Fichier, Rows) :-
    read_file_to_string(Fichier, Txt, [encoding(utf8)]),
    (   normalize_space(string(""), Txt) -> Rows = []
    ;   catch(termes_de_texte(Txt, Ts), _, fail), Ts \== [], forall(member(T, Ts), T = correspondance(_, _, _, _))
    ->  maplist([correspondance(A, B, C, Dd), c(A1, B1, C1, D1)]>>( texte_de(A, A1), texte_de(B, B1), texte_de(C, C1), calcul_texte(Dd, D1) ), Ts, Rows)
    ;   catch(lire_jsonl(Fichier, Ds), _, fail)
    ->  maplist(corr_json, Ds, Rows)
    ;   Rows = illisible
    ).
termes_de_texte(Txt, Ts) :- setup_call_cleanup(open_string(Txt, S), lire_tous(S, Ts), close(S)).
calcul_texte(X, S) :- ( string(X) -> S = X ; atom(X) -> atom_string(X, S) ; format(string(S), "~q", [X]) ).
corr_json(D, c(F, S, R, C)) :-
    dict_pairs(D, _, Ps),
    cle_contenant(Ps, "fig", F), cle_contenant(Ps, "suj", S), cle_contenant(Ps, "relation", R), cle_contenant(Ps, "calcul", C).
cle_contenant(Ps, Mot, V) :-
    (   member(K-V0, Ps), atom_string(K, KS), sub_string(KS, _, _, _, Mot) -> ( string(V0) -> V = V0 ; atom(V0) -> atom_string(V0, V) ; with_output_to(string(V), json_write_dict(current_output, V0, [width(0)])) )
    ;   V = "$absent"
    ).

% ==================================================================================================================
% X-norm : les témoins métaphoriques (§ 8) ; écrits avant l'implémentation et avant toute mesure

temoins(Ts) :- donnees('temoins_metaphoriques.jsonl', F), lire_jsonl(F, Ts).

:- begin_tests(x_norm_temoins).

test(le_jeu_compte_au_moins_vingt_quatre_temoins_en_fr_et_en) :-
    temoins(Ts), length(Ts, N), assertion(N >= 24),
    findall(L, ( member(T, Ts), get_dict(langue, T, L) ), Ls),
    include(==("fr"), Ls, Fr), include(==("en"), Ls, En),
    length(Fr, NF), length(En, NE), assertion(NF >= 10), assertion(NE >= 10), assertion(NF + NE =:= N).

test(chaque_temoin_dit_son_titre_sa_raison_et_l_episode_vise) :-
    temoins(Ts),
    forall(member(T, Ts),
           ( forall(member(K, [id, langue, titre, type_oeuvre, raison, episode_vise, forme, attendu]),
                    ( get_dict(K, T, V), assertion(( string(V), V \== "" )) )),
             get_dict(forme, T, Fm), assertion(memberchk(Fm, ["exacte", "normalisee", "partielle", "sous_chaine"])),
             get_dict(attendu, T, At), assertion(memberchk(At, ["designe", "partielle", "non_resolu"])),
             get_dict(raison, T, Ra), string_length(Ra, Lr), assertion(Lr >= 40) )).

test(les_identifiants_sont_uniques_et_les_titres_aussi) :-
    temoins(Ts), findall(I, ( member(T, Ts), get_dict(id, T, I) ), Is), sort(Is, S), length(Is, N), length(S, N2), assertion(N == N2),
    findall(Ti-L, ( member(T, Ts), get_dict(titre, T, Ti), get_dict(langue, T, L) ), Ps), sort(Ps, S2), length(Ps, N3), length(S2, N4), assertion(N3 == N4).

test(les_types_d_oeuvre_non_narratives_sont_couverts) :-
    temoins(Ts), findall(Ty, ( member(T, Ts), get_dict(type_oeuvre, T, Ty) ), Tys),
    forall(member(Fam, [["photographie", "photograph"], ["abstraction"], ["design"], ["nature morte", "still life"], ["roman", "novel"], ["film"]]),
           assertion(( member(Ty, Tys), memberchk(Ty, Fam) ))).

test(les_trois_formes_sont_representees) :-
    temoins(Ts), findall(F, ( member(T, Ts), get_dict(forme, T, F) ), Fs),
    forall(member(F, ["exacte", "normalisee", "partielle", "sous_chaine"]), assertion(memberchk(F, Fs))).

% l'empreinte écrite à la création : le jeu ne bouge pas après coup
test(l_empreinte_du_jeu_est_celle_du_fichier) :-
    donnees('EMPREINTE', E), read_file_to_string(E, Txt, [encoding(utf8)]),
    split_string(Txt, " \n", "", Parts), Parts = [Hex|_],
    donnees('temoins_metaphoriques.jsonl', F), sha_fichier(F, H), atom_string(H, HS), assertion(HS == Hex),
    assertion(sub_string(Txt, _, _, _, "temoins_metaphoriques.jsonl")).

% S2 sur les témoins, avec une table synthétique tirée des noms d'épisode du jeu (le canal peut désigner : le test n'est pas vide)
test(aucun_declare_et_aucune_designation_sans_hypothese_sur_un_temoin) :-
    temoins_resultat(R), assertion(is_list(R.lignes)),
    temoins(Ts),
    forall(member(T, Ts),
           ( get_dict(id, T, Id), designations_du(R, Id, Ds), assertion(is_list(Ds)), assertion(length(Ds, 1)), Ds = [D|_],
             classe(D, C), assertion(C \== declare), assertion(C \== autre),
             (   memberchk(C, [designe, partielle]) -> assertion(hypothese_usage(D)) ; true ) )).

test(les_temoins_dont_le_titre_est_le_libelle_designent_sous_hypothese) :-
    temoins_resultat(R), assertion(is_list(R.lignes)), temoins(Ts), notations_des_temoins(Nots),
    forall(( member(T, Ts), get_dict(attendu, T, "designe") ),
           ( get_dict(id, T, Id), designations_du(R, Id, [D|_]), classe(D, C), assertion(C == designe),
             get_dict(langue, T, L0), get_dict(episode_vise, T, E), atom_string(L, L0), memberchk(L-E-N, Nots),
             notations_de(D, Ns), assertion(Ns == [N]) )).

test(les_temoins_a_complement_d_agent_sont_des_designations_partielles) :-
    temoins_resultat(R), assertion(is_list(R.lignes)), temoins(Ts), notations_des_temoins(Nots),
    forall(( member(T, Ts), get_dict(attendu, T, "partielle") ),
           ( get_dict(id, T, Id), designations_du(R, Id, [D|_]), classe(D, C), assertion(C == partielle),
             assertion(statut_contient(D, "prefixe_de_titre")),
             get_dict(langue, T, L0), get_dict(episode_vise, T, E), atom_string(L, L0), memberchk(L-E-N, Nots),
             notations_de(D, Ns), assertion(Ns == [N]) )).

test(les_temoins_a_simple_sous_chaine_ne_designent_rien) :-
    temoins_resultat(R), assertion(is_list(R.lignes)), temoins(Ts),
    forall(( member(T, Ts), get_dict(attendu, T, "non_resolu") ),
           ( get_dict(id, T, Id), designations_du(R, Id, [D|_]), classe(D, C), assertion(C == non_resolu), notations_de(D, Ns), assertion(Ns == []) )).

:- end_tests(x_norm_temoins).

temoins_resultat(R) :- memo(temoins_resultat, temoins_resultat_calcul, R).
temoins_resultat_calcul(R) :-
    temoins(Ts),
    findall(_{id: Id, langue: L, titre: Ti}, ( member(T, Ts), get_dict(id, T, Id), get_dict(langue, T, L), get_dict(titre, T, Ti) ), Docs),
    analyser(Docs, temoins, R).
% (Langue-Episode-Notation) comme extrait_des_temoins/1 les a numérotés
notations_des_temoins(Nots) :-
    temoins(Ts),
    findall(L-E, ( member(T, Ts), get_dict(langue, T, L0), atom_string(L, L0), get_dict(episode_vise, T, E) ), Ps0), sort(Ps0, Ps),
    findall(L-E-N, ( nth1(I, Ps, L-E), notation_temoin(I, N) ), Nots).
