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
% § 7 ter D5 : L2 ne garde que des notations de L1 ; l'extrait des témoins ne vaut donc que si L1 porte aussi ces notations (même libellé)
sources(temoins, Icon, Extrait) :-
    iconclass_des_temoins(Icon), extrait_des_temoins(Extrait).

% tables du § 7 ter (D1 à D11) : mêmes données synthétiques écrites à la main, voir la section « 7 ter » plus bas
sources(ter, Icon, Extrait) :- donnees('iconclass-data-7ter', Icon), donnees('extrait_wikidata_7ter.jsonl', Extrait).
sources(ter_sans_absentes, Icon, Extrait) :- donnees('iconclass-data-7ter', Icon), extrait_ter_filtre(['Q9100020', 'Q9100021', 'Q9100022'], Extrait).
sources(ter_classes, Icon, Extrait) :- sources(ter, Icon, Extrait).
sources(ter_classes_autre, Icon, Extrait) :- sources(ter, Icon, Extrait).
sources(ter_requete, Icon, Extrait) :- sources(ter, Icon, Extrait).
sources(ter_requete_bis, Icon, Extrait) :- sources(ter, Icon, Extrait).
% tables des décisions D12 à D16 : données synthétiques nouvelles (iconclass-data-d12d16, extrait_wikidata_d12d16.jsonl, classes_*_d12d16.json)
sources(dq, Icon, Extrait) :- donnees('iconclass-data-d12d16', Icon), donnees('extrait_wikidata_d12d16.jsonl', Extrait).
sources(dq_sujet, Icon, Extrait) :- sources(dq, Icon, Extrait).
sources(dq_sujet_oeuvre, Icon, Extrait) :- sources(dq, Icon, Extrait).
sources(dq_sans_deux_sans_p31, Icon, Extrait) :- donnees('iconclass-data-d12d16', Icon), extrait_dq_filtre(['Q9300002', 'Q9300003'], Extrait).
sources(dq_sans_deux_avec_p31, Icon, Extrait) :- donnees('iconclass-data-d12d16', Icon), extrait_dq_filtre(['Q9300004', 'Q9300006'], Extrait).
sources(dq_sans_un_absent_de_l1, Icon, Extrait) :- donnees('iconclass-data-d12d16', Icon), extrait_dq_filtre(['Q9300009'], Extrait).

args_table(ter_classes, ['--classes-oeuvre', F]) :- donnees('classes_oeuvre_7ter.json', F).
args_table(ter_classes_autre, ['--classes-oeuvre', F]) :- donnees('classes_oeuvre_autre_7ter.json', F).
args_table(ter_requete, ['--requete-extrait', F, '--date-extrait', '2026-12-19']) :- donnees('requete_extrait_7ter.rq', F).
args_table(ter_requete_bis, ['--requete-extrait', F, '--date-extrait', '2026-12-19']) :- donnees('requete_extrait_7ter_bis.rq', F).
args_table(dq_sujet, ['--classes-sujet', F]) :- donnees('classes_sujet_d12d16.json', F).
args_table(dq_sujet_oeuvre, ['--classes-sujet', F, '--classes-oeuvre', G]) :- donnees('classes_sujet_d12d16.json', F), donnees('classes_oeuvre_d12d16.json', G).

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
% dossier iconclass synthétique : une ligne L1 par (langue, épisode visé), la notation et le libellé étant ceux de l'extrait des témoins
iconclass_des_temoins(Icon) :- memo(iconclass_temoins, calcul_iconclass_temoins, Icon).
calcul_iconclass_temoins(Icon) :-
    temoins(Ts),
    findall(L-E, ( member(T, Ts), get_dict(langue, T, L0), atom_string(L, L0), get_dict(episode_vise, T, E) ), Ps0), sort(Ps0, Ps),
    sous_espace(temoins_icon, Dir), directory_file_path(Dir, 'iconclass-data', Icon),
    donnees('iconclass-data-vide/notations.txt', Nots), directory_file_path(Icon, 'notations.txt', NotsCopie),
    make_directory_path(Icon), copy_file(Nots, NotsCopie),
    forall(member(Lg, [fr, en]),
           ( format(atom(Sub), "~w/txt/~w", [Icon, Lg]), make_directory_path(Sub),
             format(atom(Fichier), "~w/txt_~w_5_6_7_8.txt", [Sub, Lg]),
             findall(Ligne, ( nth1(I, Ps, Lg-E), notation_temoin(I, N), format(string(Ligne), "~w|~w", [N, E]) ), Lignes),
             ecrire_lignes(Fichier, Lignes) )).
notation_temoin(I, N) :- format(atom(N), "71Z9~|~`0t~d~2+", [I]).

:- dynamic table_cache/3.
% table_dir(+Nom, -Dir, -Exit) : la table se construit au premier appel
table_dir(Nom, Dir, Exit) :- table_cache(Nom, Dir0, Exit0), !, Dir = Dir0, Exit = Exit0.
table_dir(Nom, Dir, Exit) :-
    sources(Nom, Icon, Extrait), sous_espace(Nom, Dir0),
    ( args_table(Nom, Plus) -> true ; Plus = [] ),
    append(['--iconclass', Icon, '--wikidata', Extrait, '--sortie', Dir0], Plus, ArgsT),
    lancer('oedipamaas/sujets/construire_table.pl', ArgsT, [], Exit0, Out, Err),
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

% l'identifiant cherché est celui que le document porte (une chaîne, ou l'entier de f_id_entier : la sortie le reprend tel quel) ;
% un document absent de la sortie, ou sans liste de désignations, fait échouer l'assertion (pas de repli silencieux)
id_du_cas(Nom, Id) :- ( once(cas_doc(Nom, Doc)), get_dict(id, Doc, Id0) -> Id = Id0 ; atom_string(Nom, Id) ).
desigs(Nom, Ds) :-
    lot_regles(R), id_du_cas(Nom, Id), designations_du(R, Id, Ds),
    assertion(is_list(Ds)).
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

% nom_seul : désignation du personnage, jamais d'un épisode (§ 4) ; ici, Jérôme est le personnage, 11H(JEROME)121 un épisode.
% CORRECTION (§ 7 ter, D1/D2) : l'ancienne version passait à vide (aucune désignation, ou un statut sans « nom_seul », ne faisait rien
% échouer). Chaque cas exige maintenant au moins une désignation, un statut précis et des notations de personnage non vides.
test(nom_seul_ne_designe_jamais_un_episode) :-
    forall(member(Nom, [p_nom_seul_fr, p_nom_seul_en, p_nom_ambigu]),
           ( desigs(Nom, Ds), assertion(is_list(Ds)), assertion(Ds \== []),
             forall(member(D, Ds),
                    ( notations_de(D, Ns),
                      assertion(Ns \== []),
                      assertion(subset(Ns, ['11H(JEROME)', '11H(JEROME OF PRAGUE)'])),
                      assertion(\+ memberchk('11H(JEROME)121', Ns)),
                      classe(D, Cl), assertion(memberchk(Cl, [partielle, ambigu])),
                      (   Cl == partielle -> assertion(statut_contient(D, "nom_seul")) ; true ) )) )).

% « Saint Jerome » (en) : la clé JEROME seule est égale (D2) ; aucun libellé anglais de la table ancienne n'est égal à « jerome » :
% nom_seul, sur 11H(JEROME) seul, avec l'hypothèse.
test(nom_seul_en_saint_jerome_est_nom_seul_sur_le_seul_personnage) :-
    designation_unique(p_nom_seul_en, D),
    classe(D, C), assertion(C == partielle), assertion(statut_contient(D, "nom_seul")), assertion(hypothese_usage(D)),
    notations_de(D, Ns), assertion(Ns == ['11H(JEROME)']).

% « Saint Jérôme » (fr) : la clé JEROME (accents ôtés, « saint » retiré) ; la table ancienne a aussi l'alias fr « Jérôme » commun à deux
% personnages. La spécification ne dit pas si l'alias L2 entre dans la comparaison de D2 : le résultat attendu est donc nom_seul sur 11H(JEROME)
% ou ambigu entre les deux personnages, jamais autre chose (voir le rapport ; le cas sans alias partagé est testé strictement dans la section 7 ter).
test(nom_seul_fr_saint_jerome_est_sur_le_personnage) :-
    designation_unique(p_nom_seul_fr, D),
    classe(D, C), assertion(memberchk(C, [partielle, ambigu])),
    notations_de(D, Ns), assertion(memberchk('11H(JEROME)', Ns)), assertion(subset(Ns, ['11H(JEROME)', '11H(JEROME OF PRAGUE)'])),
    (   C == partielle -> assertion(statut_contient(D, "nom_seul")), assertion(Ns == ['11H(JEROME)']) ; true ).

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

% ==================================================================================================================
% § 7 TER : les décisions D1 à D11 (docs/CANAL_SUJETS.md, § 7 ter). Les données sont synthétiques (donnees_sujets/iconclass-data-7ter,
% extrait_wikidata_7ter.jsonl, classes_oeuvre_*_7ter.json, requete_extrait_*_7ter*.rq) ; les valeurs attendues viennent des énoncés D1 à D11.
%
% LECTURES (la spécification est muette ; chacune est signalée au rapport) :
%   - un libellé égal à celui d'un seul personnage (non la clé) : statut `designe` ou `designation_partielle(nom_seul)` (D1 dit « nom_seul s'il y
%     en a une » mais § 5 / lectures retenues disent « se désigne comme tout libellé ») : les deux sont admis, avec exactement la notation du personnage ;
%   - une égalité avec la clé seule : `designe_sous_hypothese(usage_conventionnel,designation_partielle(nom_seul))` (blancs ignorés) ;
%   - les comptes du manifeste (D5, D6, D7, D11) n'ont pas de noms de clé fixés : le test compare un manifeste à un manifeste de référence où le
%     fait compté est absent, sur les feuilles numériques (entiers ; longueurs de listes) dont le chemin contient un mot de la famille nommée.

% l'extrait synthétique privé des éléments dont les QID sont donnés (la référence « sans les lignes exclues » de D5)
extrait_ter_filtre(Qids, Fichier) :- memo(extrait_ter_filtre(Qids), extrait_ter_filtre_calcul(Qids), Fichier).
extrait_ter_filtre_calcul(Qids, Fichier) :-
    donnees('extrait_wikidata_7ter.jsonl', Source), lignes_de(Source, Ls),
    exclude(ligne_de_l_un_des(Qids), Ls, Gardees),
    sous_espace(ter_filtre_src, Dir), directory_file_path(Dir, 'extrait.jsonl', Fichier), ecrire_lignes(Fichier, Gardees).

ligne_de_l_un_des(Qids, L) :- member(Q, Qids), format(string(Mot), "\"~w\"", [Q]), sub_string(L, _, _, _, Mot), !.

ter_decl(d1_madeleine_fr, fr, titre, "Marie Madeleine").
ter_decl(d1_madeleine_en, en, titre, "Mary Magdalene").
ter_decl(d1_madeleine_sujet, fr, sujet, "Marie Madeleine").
ter_decl(d1_cle_magdalene, en, titre, "Magdalene").
ter_decl(d1_antoine, fr, titre, "Antoine").
ter_decl(d1_anthony, en, titre, "Anthony").
ter_decl(d1_scene_seule, fr, titre, "La Tour de Babel").
ter_decl(d1_episode_saint_fr, fr, titre, "Saint Jérôme dans le désert").
ter_decl(d1_episode_saint_en, en, titre, "Saint Jerome in the desert").
ter_decl(d1_jerome_fr, fr, titre, "Jérôme").
ter_decl(d1_jerome_en, en, titre, "Jerome").
ter_decl(d1_jerome_prague, en, titre, "Jerome of Prague").
ter_decl(d2_saint_jerome_fr, fr, titre, "Saint Jérôme").
ter_decl(d2_saint_jerome_en, en, titre, "Saint Jerome").
ter_decl(d2_st, en, titre, "St Jerome").
ter_decl(d2_st_point, en, titre, "St. Jerome").
ter_decl(d2_sainte_barbara, en, titre, "Sainte Barbara").
ter_decl(d2_ste, en, titre, "Ste Barbara").
ter_decl(d2_majuscules, en, titre, "SAINT JEROME").
ter_decl(d2_sans_langue, sans, titre, "Saint Jerome").
ter_decl(d2_prague, en, titre, "Saint Jerome of Prague").
ter_decl(d2_san, en, titre, "San Jerome").
ter_decl(d2_santo, en, titre, "Santo Jerome").
ter_decl(d2_saint_seul, en, titre, "Saint").
ter_decl(d2_accent_babel, fr, titre, "Tour de Babél").
ter_decl(d2_saint_stridon, en, titre, "Saint Jerome of Stridon").
ter_decl(d2_saint_barbe, fr, titre, "Saint Barbe").
ter_decl(d3_titre_daniel, fr, titre, "Daniel 6").
ter_decl(d3_sujet_daniel, fr, sujet, "Daniel 6").
ter_decl(d3_sujet_daniel_en, en, sujet, "Daniel 6").
ter_decl(d3_titre_genese, fr, titre, "Genèse 22").
ter_decl(d3_titre_gn, en, titre, "Gn 22").
ter_decl(d3_sujet_genese, fr, sujet, "Genèse 22").
ter_decl(d3_titre_parenthese, fr, titre, "Daniel dans la fosse aux lions (Daniel 6)").
ter_decl(d4_babel_gn, fr, titre, "La Tour de Babel (Gn 22)").
ter_decl(d4_babel_genesis_en, en, titre, "The Tower of Babel (Genesis 22)").
ter_decl(d4_sujet_babel_gn, fr, sujet, "La Tour de Babel (Gn 22)").
ter_decl(d4_isaac_gn, fr, titre, "Le Sacrifice d'Isaac (Gn 22)").
ter_decl(d4_couteau_gn, fr, titre, "Abraham saisit le couteau pour tuer Isaac (Gn 22)").
ter_decl(d4_abraham_gn, fr, titre, "Abraham (Gn 22)").
ter_decl(d4_vide_gn, fr, titre, "(Gn 22)").
ter_decl(d9_paris, fr, titre, "LE jugement de Pâris").
ter_decl(d5_fantome_fr, fr, titre, "Épisode fantôme").
ter_decl(d5_fantome_en, en, titre, "Phantom episode").
ter_decl(d5_minuscule, fr, titre, "Isaac minuscule").
ter_decl(d5_modele, fr, titre, "Annonciation modèle").
ter_decl(d5_ligature, fr, titre, "Ligature d'Isaac").
ter_decl(d6_peinture, fr, titre, "Babel en peinture").
ter_decl(d6_peinte, fr, titre, "Babel peinte").
ter_decl(d6_nue, fr, titre, "Babel nue").
ter_decl(d6_mixte, fr, titre, "Babel mixte").
ter_decl(d6_en, en, titre, "Babel in paint").

ter_struct(d3_titre_texte_daniel, _{id: "d3_titre_texte_daniel", langue: "fr", texte: "Daniel 6", genre: "titre"}).

ter_doc(Nom, Doc) :-
    ter_decl(Nom, L, Champ, Ch), atom_string(Nom, Id),
    ( L == sans -> Base = _{id: Id} ; Base = _{id: Id, langue: L} ),
    put_dict(Champ, Base, Ch, Doc).
ter_doc(Nom, Doc) :- ter_struct(Nom, Doc).

lot_ter(Table, R) :- memo(lot_ter(Table), lot_ter_calcul(Table), R).
lot_ter_calcul(Table, R) :- findall(Doc, ter_doc(_, Doc), Docs), analyser(Docs, Table, R).

ter(Table, Nom, Ds) :- lot_ter(Table, R), atom_string(Nom, Id), designations_du(R, Id, Ds).
ter1(Table, Nom, D) :- ter(Table, Nom, Ds), assertion(is_list(Ds)), assertion(length(Ds, 1)), Ds = [D|_].

statut_compact(D, C) :- statut_texte(D, T), split_string(T, " \t\n", "", Ps), atomic_list_concat(Ps, A), atom_string(A, C).

% la forme canonique du § 7 bis, blancs ignorés
canon_nom_seul("designe_sous_hypothese(usage_conventionnel,designation_partielle(nom_seul))").
canon_designe("designe_sous_hypothese(usage_conventionnel)").

attend_nom_seul(Table, Nom, Ns) :-
    ter1(Table, Nom, D),
    statut_compact(D, C), canon_nom_seul(Canon), assertion(C == Canon),
    notations_de(D, N), assertion(N == Ns).
% un libellé de personnage (non la clé) : `designe` ou nom_seul, avec la seule notation du personnage
attend_personnage(Nom, Ns) :-
    ter1(ter, Nom, D),
    classe(D, C), assertion(memberchk(C, [designe, partielle])),
    assertion(hypothese_usage(D)),
    (   C == partielle -> assertion(statut_contient(D, "nom_seul")) ; true ),
    notations_de(D, N), assertion(N == Ns).
attend_non_resolu_ter(Table, Nom) :-
    ter1(Table, Nom, D), classe(D, C), assertion(C == non_resolu), notations_de(D, N), assertion(N == []).

% feuilles numériques d'un manifeste : Chemin-Valeur (entiers ; longueur des listes)
man_feuilles(M, Fs) :- findall(Ch-V, man_feuille(M, [], Ch, V), Fs).
man_feuille(D, Acc, Ch, V) :- is_dict(D), !, get_dict(K, D, X), man_feuille(X, [K|Acc], Ch, V).
man_feuille(L, Acc, Ch, V) :- is_list(L), !, length(L, V), chemin_texte(Acc, Ch).
man_feuille(I, Acc, Ch, I) :- integer(I), chemin_texte(Acc, Ch).
chemin_texte(Acc, Ch) :- reverse(Acc, R), atomic_list_concat(R, '/', A0), downcase_atom(A0, A), atom_string(A, Ch).
somme_filtre(Fs, Mots, S) :-
    findall(V, ( member(Ch-V, Fs), member(M, Mots), sub_string(Ch, _, _, _, M) ), Vs0), msort(Vs0, Vs), sum_list(Vs, S).
somme_hors(Fs, Mots, S) :-
    findall(Ch-V, ( member(Ch-V, Fs), \+ ( member(M, Mots), sub_string(Ch, _, _, _, M) ) ), Ps0), sort(Ps0, Ps),
    findall(V, member(_-V, Ps), Vs), sum_list(Vs, S).
man_texte(M, T) :- with_output_to(string(T), json_write_dict(current_output, M, [width(0)])).
man_table(Nom, M) :- table_dir(Nom, Dir, _), directory_file_path(Dir, 'table_sujets.manifeste.json', F), ( lire_json(F, M) -> true ; M = absent ).

:- begin_tests(ter_d1).

% D1 : un nom de personnage ne désigne jamais un épisode. « Marie Madeleine » est le libellé du personnage 11HH(MAGDALENE), de la scène 73D82 et de
% 11HH(MAGDALENE)5 (qui prolonge le personnage) : seul le personnage reste.
test(le_libelle_commun_a_un_personnage_et_a_une_scene_ne_donne_que_le_personnage_fr) :-
    attend_personnage(d1_madeleine_fr, ['11HH(MAGDALENE)']).
test(le_libelle_commun_a_un_personnage_et_a_une_scene_ne_donne_que_le_personnage_en) :-
    attend_personnage(d1_madeleine_en, ['11HH(MAGDALENE)']).
test(la_regle_vaut_aussi_pour_la_declaration_sujet) :-
    attend_personnage(d1_madeleine_sujet, ['11HH(MAGDALENE)']).
% la clé seule : nom_seul
test(la_cle_seule_donne_nom_seul_sur_le_personnage) :-
    attend_nom_seul(ter, d1_cle_magdalene, ['11HH(MAGDALENE)']).
test(jerome_seul_est_nom_seul_et_jamais_l_episode) :-
    attend_nom_seul(ter, d1_jerome_fr, ['11H(JEROME)']),
    attend_nom_seul(ter, d1_jerome_en, ['11H(JEROME)']).
test(la_cle_du_personnage_voisin_ne_prend_pas_l_autre_personnage) :-
    attend_nom_seul(ter, d1_jerome_prague, ['11H(JEROME OF PRAGUE)']).
% ambigu entre personnages : « Antoine » (alias L2 de deux personnages) est aussi le libellé de la scène 73D83, écartée
test(ambigu_entre_personnages_ecarte_la_scene_au_meme_libelle_fr) :-
    ter1(ter, d1_antoine, D), classe(D, C), assertion(C == ambigu),
    notations_de(D, Ns), assertion(Ns == ['11H(ANTHONY ABBOT)', '11H(ANTHONY OF PADUA)']).
test(ambigu_entre_personnages_ecarte_la_scene_au_meme_libelle_en) :-
    ter1(ter, d1_anthony, D), classe(D, C), assertion(C == ambigu),
    notations_de(D, Ns), assertion(Ns == ['11H(ANTHONY ABBOT)', '11H(ANTHONY OF PADUA)']).
% contre-exemples : sans nom de personnage la règle ne joue pas ; une scène seule, un épisode d'un saint, restent désignés
test(contre_exemple_une_scene_sans_personnage_reste_designee) :-
    ter1(ter, d1_scene_seule, D), classe(D, C), assertion(C == designe), notations_de(D, Ns), assertion(Ns == ['71B42']).
test(contre_exemple_un_episode_de_saint_a_libelle_entier_reste_designe) :-
    ter1(ter, d1_episode_saint_fr, D1), classe(D1, C1), assertion(C1 == designe),
    notations_de(D1, N1), assertion(N1 == ['11H(JEROME)121']), assertion(hypothese_usage(D1)),
    ter1(ter, d1_episode_saint_en, D2), classe(D2, C2), assertion(C2 == designe),
    notations_de(D2, N2), assertion(N2 == ['11H(JEROME)121']).
% propriété : sur tout le lot, un nom_seul ne porte que des notations de personnage (11H(...) ou 11HH(...), sans prolongement)
test(tout_nom_seul_du_lot_ne_porte_que_des_notations_de_personnage) :-
    lot_ter(ter, R), assertion(is_list(R.lignes)),
    findall(D, ( designations_de_toutes(R, D), statut_contient(D, "nom_seul") ), Nss), assertion(Nss \== []),
    forall(member(D, Nss),
           ( notations_de(D, Ns), assertion(Ns \== []),
             forall(member(N, Ns), assertion(personnage_pur(N))) )).

:- end_tests(ter_d1).

% 11H(NOM) ou 11HH(NOM) : une clé entre parenthèses, rien après
personnage_pur(N) :- atom_codes(N, Cs), phrase(personnage_pur_, Cs).
personnage_pur_ --> "11H", ( "H" ; [] ), "(", clef_nom, ")".
clef_nom --> [C], { C \== 0'(, C \== 0') }, clef_nom_reste.
clef_nom_reste --> [] ; [C], { C \== 0'(, C \== 0') }, clef_nom_reste.

:- begin_tests(ter_d2).

% D2 : « saint », « sainte », « st », « st. », « ste » retirés ; accents ôtés ; la clé JEROME (resp. BARBARA) est égale
test(saint_jerome_en_est_nom_seul_sur_la_cle) :- attend_nom_seul(ter, d2_saint_jerome_en, ['11H(JEROME)']).
test(saint_jerome_fr_est_nom_seul_sur_la_cle) :- attend_nom_seul(ter, d2_saint_jerome_fr, ['11H(JEROME)']).
test(st_et_st_point) :-
    attend_nom_seul(ter, d2_st, ['11H(JEROME)']), attend_nom_seul(ter, d2_st_point, ['11H(JEROME)']).
test(sainte_et_ste) :-
    attend_nom_seul(ter, d2_sainte_barbara, ['11HH(BARBARA)']), attend_nom_seul(ter, d2_ste, ['11HH(BARBARA)']).
test(la_casse_est_ignoree_avec_le_prefixe) :- attend_nom_seul(ter, d2_majuscules, ['11H(JEROME)']).
test(la_cle_longue_est_comparee_entiere) :- attend_nom_seul(ter, d2_prague, ['11H(JEROME OF PRAGUE)']).
% contre-exemples : un autre préfixe, le préfixe seul, un nom qui n'est pas une clé, les accents hors comparaison de personnage
test(contre_exemple_san_et_santo_ne_sont_pas_des_prefixes_de_la_liste) :-
    attend_non_resolu_ter(ter, d2_san), attend_non_resolu_ter(ter, d2_santo).
test(contre_exemple_le_prefixe_seul_ne_designe_rien) :- attend_non_resolu_ter(ter, d2_saint_seul).
test(contre_exemple_un_nom_qui_n_est_pas_une_cle_ne_designe_rien) :-
    attend_non_resolu_ter(ter, d2_saint_stridon), attend_non_resolu_ter(ter, d2_saint_barbe).
test(contre_exemple_les_accents_ne_sont_otes_que_pour_les_noms_de_personnage) :-
    attend_non_resolu_ter(ter, d2_accent_babel).
% provenance : source iconclass, la clé comme libellé et la notation comme identifiant ; langue de la déclaration, fr ou en
test(la_provenance_de_l_egalite_avec_la_cle_porte_la_langue_de_la_declaration) :-
    forall(member(Nom-Lg, [d2_saint_jerome_fr-"fr", d2_saint_jerome_en-"en", d2_st-"en", d1_jerome_fr-"fr"]),
           ( ter1(ter, Nom, D), provenances(D, Ps),
             assertion(( member(P, Ps), prov_texte(P, source, "iconclass"), prov_texte(P, id, "11H(JEROME)"),
                         prov_texte(P, langue, Lg), prov_texte(P, libelle, "JEROME") )) )).
test(sans_champ_langue_la_provenance_reste_fr_ou_en) :-
    attend_nom_seul(ter, d2_sans_langue, ['11H(JEROME)']),
    ter1(ter, d2_sans_langue, D), provenances(D, Ps), assertion(Ps \== []),
    forall(member(P, Ps), ( prov_texte(P, langue, L), assertion(memberchk(L, ["fr", "en"])) )).
% propriété : aucune provenance du lot n'a une autre langue, ni une autre source
test(aucune_provenance_du_lot_n_a_de_langue_ou_de_source_hors_du_schema) :-
    lot_ter(ter, R), assertion(is_list(R.lignes)),
    findall(P, ( designations_de_toutes(R, D), provenances(D, Ps), member(P, Ps) ), Pt), assertion(Pt \== []),
    forall(member(P, Pt),
           ( prov_texte(P, langue, L), assertion(memberchk(L, ["fr", "en"])),
             prov_texte(P, source, S), assertion(memberchk(S, ["iconclass", "wikidata"])) )),
    forall(member(L, R.lignes), ( valide_ligne(L, Es), assertion(Es == []) )).

% propriété générale (graine fixe 20261220 + 2, ou OEDIPAMAAS_GRAINE + 2 ; écrite sur la sortie d'erreur) : un préfixe de la liste de D2,
% dans une casse quelconque, devant le nom du personnage (avec ou sans accents), donne nom_seul sur ce personnage seul ; un autre
% préfixe, ou un mot ajouté derrière, ne donne rien
test(p_d2_prefixe_casse_et_accents_au_hasard) :-
    graine(S0), S is S0 + 2, set_random(seed(S)),
    format(user_error, "ter_d2 propriété : graine ~d (OEDIPAMAAS_GRAINE + 2)~n", [S]),
    findall(c(I, Lg, Titre, N),
            ( between(1, 30, I), random_member(Lg, [fr, en]), random_member(Nom-N, ['Jérôme'-'11H(JEROME)', 'Jerome'-'11H(JEROME)',
                'Barbara'-'11HH(BARBARA)', 'Magdalene'-'11HH(MAGDALENE)', 'Jerome of Prague'-'11H(JEROME OF PRAGUE)']),
              random_member(Pre, ['saint', 'sainte', 'st', 'st.', 'ste']), random_member(Op, [bas, haut, cap]),
              casse_prefixe(Op, Pre, Pre1), format(string(Titre), "~s ~s", [Pre1, Nom]) ), Cas),
    findall(c(I, Lg, Titre), ( between(1, 30, I), random_member(Lg, [fr, en]), random_member(Nom, ['Jerome', 'Barbara', 'Magdalene']),
                              random_member(Pre, ['san', 'santo', 'don', 'mister', 'doctor']),
                              random_member(Suf, ['', ' hieronymus', ' abbot']),
                              format(string(Titre), "~s ~s~s", [Pre, Nom, Suf]) ), Contre),
    findall(_{id: Id, langue: Lg, titre: T}, ( member(c(I, Lg, T, _), Cas), format(string(Id), "pd2_~d", [I]) ), Docs1),
    findall(_{id: Id, langue: Lg, titre: T}, ( member(c(I, Lg, T), Contre), format(string(Id), "pd2c_~d", [I]) ), Docs2),
    append(Docs1, Docs2, Docs), analyser(Docs, ter, R), assertion(R.exit == 0), assertion(is_list(R.lignes)),
    forall(member(c(I, _, T, N), Cas),
           ( format(string(Id), "pd2_~d", [I]), designations_du(R, Id, Ds), assertion(Ds = [_]), Ds = [D|_],
             statut_compact(D, C), canon_nom_seul(Canon), assertion(T-C == T-Canon),
             atom_string(NA, N), notations_de(D, Ns), assertion(T-Ns == T-[NA]) )),
    forall(member(c(I, _, T), Contre),
           ( format(string(Id), "pd2c_~d", [I]), designations_du(R, Id, Ds), assertion(Ds = [_]), Ds = [D|_],
             classe(D, C), notations_de(D, Ns), assertion(T-C == T-non_resolu), assertion(T-Ns == T-[]) )).

:- end_tests(ter_d2).

:- begin_tests(ter_d3).

% D3 : une référence nue ne vaut `declare` que dans la déclaration `sujet`
test(reference_nue_en_titre_n_est_pas_declare) :-
    attend_non_resolu_ter(ter, d3_titre_daniel),
    attend_non_resolu_ter(ter, d3_titre_genese),
    attend_non_resolu_ter(ter, d3_titre_gn).
test(reference_nue_en_titre_texte_n_est_pas_declare) :-
    ter1(ter, d3_titre_texte_daniel, D), champ(D, declaration, K), assertion(K == "titre_texte"),
    classe(D, C), assertion(C == non_resolu), notations_de(D, Ns), assertion(Ns == []).
test(reference_nue_en_sujet_est_declare) :-
    forall(member(Nom, [d3_sujet_daniel, d3_sujet_daniel_en]),
           ( ter1(ter, Nom, D), classe(D, C), assertion(C == declare), notations_de(D, Ns), assertion(Ns == ['71Q61']),
             provenances(D, Ps), assertion(Ps \== []) )),
    ter1(ter, d3_sujet_genese, D2), classe(D2, C2), assertion(C2 == declare), notations_de(D2, N2), assertion(N2 == ['71C131']).
% cas limite : la parenthèse de référence finale (règle 4) compte dans le titre
test(la_parenthese_de_reference_finale_compte_en_titre) :-
    ter1(ter, d3_titre_parenthese, D), classe(D, C), assertion(C == declare), notations_de(D, Ns), assertion(Ns == ['71Q61']).
% propriété : aucun `declare` du lot n'a une déclaration `titre` ou `titre_texte` sans parenthèse finale
test(aucun_declare_en_titre_sans_parenthese_de_reference) :-
    lot_ter(ter, R), assertion(is_list(R.lignes)),
    findall(D, ( designations_de_toutes(R, D), classe(D, declare), champ(D, declaration, K), memberchk(K, ["titre", "titre_texte"]) ), Ds),
    assertion(Ds \== []),
    forall(member(D, Ds), ( champ(D, chaine, Ch), assertion(sub_string(Ch, _, _, 0, ")")) )).

:- end_tests(ter_d3).

:- begin_tests(ter_d4_d9).

% D4 : conflit entre la référence et le libellé restant
test(la_tour_de_babel_avec_gn_22_n_est_pas_declare) :-
    forall(member(Nom, [d4_babel_gn, d4_babel_genesis_en, d4_sujet_babel_gn]),
           ( ter1(ter, Nom, D), classe(D, C), assertion(C == ambigu),
             notations_de(D, Ns), assertion(Ns == ['71B42', '71C131']) )).
% contre-exemples : forme restante égale, descendante, ou non désignante : `declare`
test(forme_restante_egale_a_la_notation_de_la_reference_est_declare) :-
    ter1(ter, d4_isaac_gn, D), classe(D, C), assertion(C == declare), notations_de(D, Ns), assertion(memberchk('71C131', Ns)).
test(forme_restante_descendante_est_compatible) :-
    ter1(ter, d4_couteau_gn, D), classe(D, C), assertion(C == declare),
    notations_de(D, Ns), assertion(Ns \== []), assertion(subset(Ns, ['71C131', '71C1313'])).
test(forme_restante_non_designante_est_declare) :-
    ter1(ter, d4_abraham_gn, D), classe(D, C), assertion(C == declare), notations_de(D, Ns), assertion(Ns == ['71C131']).
test(cas_limite_forme_restante_vide_est_declare) :-
    ter1(ter, d4_vide_gn, D), classe(D, C), assertion(C == declare), notations_de(D, Ns), assertion(Ns == ['71C131']).
% propriété : aucun `declare` du lot dont la forme restante désignerait seulement une autre branche (ici, aucune notation 71B42)
test(aucun_declare_du_lot_ne_porte_71B42) :-
    lot_ter(ter, R), assertion(is_list(R.lignes)),
    forall(( designations_de_toutes(R, D), classe(D, declare) ), ( notations_de(D, Ns), assertion(\+ memberchk('71B42', Ns)) )).

% D9 : `ambigu` garde son fondement : les règles appliquées et la référence lue
test(ambigu_de_conflit_garde_les_regles_appliquees) :-
    ter1(ter, d4_babel_gn, D), classe(D, C), assertion(C == ambigu),
    champ(D, regles, Rs), assertion(is_list(Rs)), assertion(Rs \== []).
test(ambigu_de_conflit_garde_la_reference_lue_dans_le_statut_ou_les_regles) :-
    forall(member(Nom, [d4_babel_gn, d4_babel_genesis_en, d4_sujet_babel_gn]),
           ( ter1(ter, Nom, D), classe(D, C), assertion(C == ambigu),
             statut_texte(D, St), champ(D, regles, Rs), with_output_to(string(RsT), print(Rs)),
             string_concat(St, RsT, T0), string_lower(T0, T),
             assertion(sub_string(T, _, _, _, "22")),
             assertion(( sub_string(T, _, _, _, "genesis") ; sub_string(T, _, _, _, "gn") )) )).
test(ambigu_sans_reference_garde_aussi_ses_regles) :-
    ter1(ter, d9_paris, D), classe(D, C), assertion(C == ambigu),
    notations_de(D, Ns), assertion(Ns == ['94C113', '97D5']),
    champ(D, regles, Rs), assertion(is_list(Rs)), assertion(Rs \== []),
    champ(D, forme_normalisee, F), assertion(F == "jugement de pâris").
% contre-exemple : une désignation sans parenthèse de référence ne porte pas de référence inventée
test(ambigu_sans_reference_ne_porte_pas_de_reference) :-
    ter1(ter, d9_paris, D), statut_texte(D, St), champ(D, regles, Rs), with_output_to(string(RsT), print(Rs)),
    string_concat(St, RsT, T0), string_lower(T0, T),
    assertion(\+ sub_string(T, _, _, _, "genesis")), assertion(\+ sub_string(T, _, _, _, "gn ")).

:- end_tests(ter_d4_d9).

:- begin_tests(ter_d5).

% D5 : L2 ne garde que des notations de L1 ; une ligne dont la notation est absente de L1, inconnue, en casse non canonique, ou un modèle (+...), est exclue et comptée
test(les_lignes_l2_a_notation_absente_de_l1_ne_designent_rien) :-
    forall(member(Nom, [d5_fantome_fr, d5_fantome_en, d5_minuscule, d5_modele]), attend_non_resolu_ter(ter, Nom)).
test(les_elements_exclus_n_entrent_pas_dans_la_table) :-
    table_dir(ter, Dir, Exit), assertion(Exit == 0),
    directory_file_path(Dir, 'table_sujets.pl', T), read_file_to_string(T, Txt, [encoding(utf8)]),
    forall(member(Q, ["Q9100020", "Q9100021", "Q9100022"]), assertion(\+ sub_string(Txt, _, _, _, Q))),
    forall(member(Ch, ["fantôme", "Phantom episode", "Isaac minuscule", "Annonciation modèle"]), assertion(\+ sub_string(Txt, _, _, _, Ch))).
% contre-exemple : une ligne L2 dont la notation est dans L1 est gardée
test(contre_exemple_une_ligne_l2_a_notation_de_l1_est_gardee) :-
    ter1(ter, d5_ligature, D), classe(D, C), assertion(C == designe), notations_de(D, Ns), assertion(Ns == ['71C131']),
    provenances(D, Ps), assertion(( member(P, Ps), prov_texte(P, source, "wikidata"), prov_texte(P, id, "Q9100023") )).
test(les_lignes_exclues_sont_comptees_au_manifeste) :-
    man_table(ter, M1), man_table(ter_sans_absentes, M0), assertion(is_dict(M1)), assertion(is_dict(M0)),
    man_feuilles(M1, F1), man_feuilles(M0, F0),
    Mots = ["exclu", "ignor", "rejet", "ecart", "écart", "refus", "absent", "motif"],
    somme_filtre(F1, Mots, S1), somme_filtre(F0, Mots, S0),
    D is S1 - S0, assertion(D >= 3).
% propriété : l'extrait sans les trois lignes donne la même table que l'extrait complet (les lignes exclues ne changent rien aux libellés gardés)
test(la_table_ne_depend_pas_des_lignes_exclues) :-
    table_dir(ter, D1), table_dir(ter_sans_absentes, D0),
    directory_file_path(D1, 'table_sujets.pl', T1), directory_file_path(D0, 'table_sujets.pl', T0),
    lire_termes(T1, Ts1), lire_termes(T0, Ts0), msort(Ts1, S1), msort(Ts0, S0), assertion(S1 == S0).

:- end_tests(ter_d5).

:- begin_tests(ter_d6).

% D6 : `--classes-oeuvre FICHIER` (JSON, clé `classes`, liste d'objets avec `qid`)
test(sans_l_option_la_liste_integree_exclut_la_peinture_et_garde_le_reste) :-
    attend_designe_ter(ter, d6_peinture, ['71B42']),
    attend_designe_ter(ter, d6_en, ['71B42']),
    attend_designe_ter(ter, d6_nue, ['71B42']),
    attend_designe_ter(ter, d6_mixte, ['71B42']),
    attend_non_resolu_ter(ter, d6_peinte).
test(avec_l_option_une_classe_qui_n_est_que_dans_le_fichier_exclut_l_element) :-
    attend_non_resolu_ter(ter_classes, d6_peinture),
    attend_non_resolu_ter(ter_classes, d6_en),                    % toutes les lignes de l'élément sont exclues, alias compris
    attend_non_resolu_ter(ter_classes, d6_mixte).                 % une seule de ses classes suffit
test(contre_exemple_un_element_sans_classe_reste_avec_l_option) :-
    attend_designe_ter(ter_classes, d6_nue, ['71B42']),
    attend_designe_ter(ter_classes, d1_scene_seule, ['71B42']).
test(contre_exemple_un_fichier_qui_ne_liste_pas_la_classe_ne_l_exclut_pas) :-
    attend_designe_ter(ter_classes_autre, d6_peinture, ['71B42']),
    attend_designe_ter(ter_classes_autre, d6_mixte, ['71B42']).
test(le_manifeste_ecrit_la_liste_integree_sans_l_option) :-
    man_table(ter, M), assertion(is_dict(M)), man_texte(M, T),
    assertion(sub_string(T, _, _, _, "liste intégrée")), assertion(sub_string(T, _, _, _, "P31 direct")).
test(le_manifeste_ecrit_le_fichier_son_empreinte_et_les_comptes_par_classe) :-
    man_table(ter_classes, M), assertion(is_dict(M)), man_texte(M, T),
    donnees('classes_oeuvre_7ter.json', F), sha_fichier(F, H),
    assertion(sub_string(T, _, _, _, "classes_oeuvre_7ter.json")),
    atom_string(H, HS), assertion(sub_string(T, _, _, _, HS)),
    assertion(compte_classe(M, "Q9100001")),
    % l'élément Q9100030 (2 lignes) et Q9100033 (1 ligne) : 2 éléments ou 3 lignes
    compte_classe_valeur(M, "Q9100001", N), assertion(memberchk(N, [2, 3])).
test(le_manifeste_sans_option_ne_cite_pas_le_fichier_de_classes) :-
    man_table(ter, M), man_texte(M, T), assertion(\+ sub_string(T, _, _, _, "classes_oeuvre_7ter.json")).
test(un_fichier_de_classes_absent_ou_illisible_est_refuse_sans_repli_silencieux) :-
    sources(ter, Icon, Extrait),
    sous_espace(classes_absent, D1), directory_file_path(D1, 'absent.json', Abs),
    lancer('oedipamaas/sujets/construire_table.pl', ['--iconclass', Icon, '--wikidata', Extrait, '--sortie', D1, '--classes-oeuvre', Abs], [], E1, _, _),
    assertion(integer(E1)), assertion(E1 \== 0),
    directory_file_path(D1, 'table_sujets.pl', T1), assertion(\+ exists_file(T1)),
    sous_espace(classes_illisible, D2), directory_file_path(D2, 'mauvais.json', Mauvais), ecrire_lignes(Mauvais, ["ceci n'est pas du JSON"]),
    lancer('oedipamaas/sujets/construire_table.pl', ['--iconclass', Icon, '--wikidata', Extrait, '--sortie', D2, '--classes-oeuvre', Mauvais], [], E2, _, _),
    assertion(integer(E2)), assertion(E2 \== 0),
    directory_file_path(D2, 'table_sujets.pl', T2), assertion(\+ exists_file(T2)).
test(un_fichier_de_classes_sans_la_cle_classes_est_refuse) :-
    sources(ter, Icon, Extrait),
    sous_espace(classes_sans_cle, D), directory_file_path(D, 'f.json', F), ecrire_lignes(F, ["{\"autre\": [{\"qid\": \"Q9100001\"}]}"]),
    lancer('oedipamaas/sujets/construire_table.pl', ['--iconclass', Icon, '--wikidata', Extrait, '--sortie', D, '--classes-oeuvre', F], [], E, _, _),
    assertion(integer(E)), assertion(E \== 0),
    directory_file_path(D, 'table_sujets.pl', T), assertion(\+ exists_file(T)).

:- end_tests(ter_d6).

attend_designe_ter(Table, Nom, Ns) :-
    ter1(Table, Nom, D), classe(D, C), assertion(C == designe), assertion(hypothese_usage(D)),
    notations_de(D, N), assertion(N == Ns).

% le compte d'une classe au manifeste : une clé de ce nom (valeur entière), ou un objet portant ce QID et un entier
compte_classe(M, Q) :- compte_classe_valeur(M, Q, _), !.
compte_classe_valeur(M, Q, N) :- atom_string(QA, Q), sous_terme(M, X), is_dict(X), get_dict(QA, X, N), integer(N), !.
compte_classe_valeur(M, Q, N) :-
    sous_terme(M, X), is_dict(X), get_dict(_, X, V), V == Q, get_dict(_, X, N), integer(N), !.
sous_terme(T, T).
sous_terme(D, S) :- is_dict(D), get_dict(_, D, V), sous_terme(V, S).
sous_terme(L, S) :- is_list(L), member(V, L), sous_terme(V, S).

:- begin_tests(ter_d7_d8_d10).

% -- D10 : hiérarchie, une notation suivie d'une seconde clé descend de la notation à une clé
test(d10_une_notation_a_seconde_cle_descend_de_la_notation_a_une_cle) :-
    d10_run(R), assertion(is_list(R.rows)),
    relation_d10(R, "docT/fig/1", "docT/sujet/1", "code_plus_specifique"),     % fig 25F23(LION)(+12), sujet 25F23(LION)
    relation_d10(R, "docT/fig/1", "docT/sujet/2", "meme_code"),
    relation_d10(R, "docT/fig/2", "docT/sujet/1", "meme_code"),
    relation_d10(R, "docT/fig/2", "docT/sujet/2", "code_plus_general"),          % sujet 25F23(LION)(+12) descend du code de figure 25F23(LION)
    relation_d10(R, "docT/fig/4", "docT/sujet/2", "code_plus_specifique").
test(d10_contre_exemple_une_cle_n_en_prefixe_pas_une_autre) :-
    d10_run(R), assertion(is_list(R.rows)),
    relation_d10(R, "docT/fig/3", "docT/sujet/1", "sans_rapport_etabli"),       % fig 25F23(LIONESS)
    relation_d10(R, "docT/fig/3", "docT/sujet/2", "sans_rapport_etabli").
test(d10_la_commande_s_acheve_et_les_entrees_sont_intactes) :-
    d10_run(R), assertion(R.exit == 0), assertion(R.avant == R.apres).

% -- D7 : deux lots sans document commun
test(d7_deux_lots_sans_document_commun_sont_refuses_code_2_rien_n_est_ecrit) :-
    donnees('figure_s5.jsonl', F),
    sous_espace(d7_disjoint, Dir), directory_file_path(Dir, 'sujets.jsonl', S), directory_file_path(Dir, 'c.out', C),
    atom_concat(C, '.manifeste.json', CM),
    ligne_sujets("docZ", ['71C131'], L), ecrire_jsonl(S, [L]),
    lancer('oedipamaas/sujets/correspondances.pl', ['--figure', F, '--sujets', S, '--sortie', C], [], Exit, _, _),
    assertion(Exit == 2), assertion(\+ exists_file(C)), assertion(\+ exists_file(CM)).
test(d7_contre_exemple_un_seul_document_commun_suffit) :-
    donnees('figure_s5.jsonl', F),
    sous_espace(d7_un_commun, Dir), directory_file_path(Dir, 'sujets.jsonl', S), directory_file_path(Dir, 'c.out', C),
    ligne_sujets("docZ", ['71C131'], L1), ligne_sujets("docA", ['71C131'], L2), ecrire_jsonl(S, [L1, L2]),
    lancer('oedipamaas/sujets/correspondances.pl', ['--figure', F, '--sujets', S, '--sortie', C], [], Exit, _, _),
    assertion(Exit == 0), assertion(exists_file(C)).
test(d7_les_figures_en_erreur_ou_sans_code_sont_comptees_au_manifeste) :-
    d7_lot(avec_erreurs, M1), d7_lot(sans_erreurs, M0), assertion(is_dict(M1)), assertion(is_dict(M0)),
    man_feuilles(M1, F1), man_feuilles(M0, F0),
    Mots = ["erreur", "sans_code", "sans code", "sans_notation", "sans_correspondance", "ignor", "exclu", "vide"],
    somme_filtre(F1, Mots, S1), somme_filtre(F0, Mots, S0),
    D is S1 - S0, assertion(D >= 2).
test(d7_une_figure_en_erreur_ou_sans_code_ne_donne_aucune_correspondance) :-
    d7_lot(avec_erreurs, _), memo(d7_rows(avec_erreurs), _, Rows), assertion(is_list(Rows)),
    assertion(\+ ( member(c(F, _, _, _), Rows), ( sub_string(F, 0, _, _, "docE/") ; sub_string(F, 0, _, _, "docF/") ) )),
    assertion(( member(c(F2, _, _, _), Rows), sub_string(F2, 0, _, _, "docA/") )).

% -- D8 : entrées protégées
test(d8_canal_sortie_egale_entree) :-
    d8_canal_prepare(E, S, TD, Dir), sha_fichier(E, H0),
    canal(E, E, TD, Exit, _, _), assertion(Exit == 2), sha_fichier(E, H1), assertion(H0 == H1), assertion(exists_directory(Dir)), assertion(\+ exists_file(S)).
test(d8_canal_sortie_par_un_lien_ou_un_chemin_detourne) :-
    d8_canal_prepare(E, S, TD, Dir), sha_fichier(E, H0),
    directory_file_path(Dir, 'lien.jsonl', Lien), link_file(E, Lien, symbolic),
    canal(E, Lien, TD, Exit1, _, _), assertion(Exit1 == 2), sha_fichier(E, H1), assertion(H0 == H1),
    format(atom(Detour), "~w/./~w", [Dir, 'entree.jsonl']),
    canal(E, Detour, TD, Exit2, _, _), assertion(Exit2 == 2), sha_fichier(E, H2), assertion(H0 == H2),
    canal(Lien, E, TD, Exit3, _, _), assertion(Exit3 == 2), sha_fichier(E, H3), assertion(H0 == H3),
    assertion(\+ exists_file(S)).
test(d8_canal_manifeste_de_sortie_egal_a_une_entree) :-
    table_dir(ter, TD), sous_espace(d8_canal_manifeste, Dir),
    directory_file_path(Dir, 'x.manifeste.json', E), directory_file_path(Dir, 'x', S),
    ecrire_jsonl(E, [_{id: "m", langue: "fr", titre: "La Tour de Babel"}]), sha_fichier(E, H0),
    canal(E, S, TD, Exit, _, _), assertion(Exit == 2), sha_fichier(E, H1), assertion(H0 == H1), assertion(\+ exists_file(S)).
test(d8_canal_sortie_egale_au_fichier_de_la_table) :-
    table_dir(ter, TD0), sous_espace(d8_canal_table, Dir), directory_file_path(Dir, 't', TD), copy_directory(TD0, TD),
    directory_file_path(TD, 'table_sujets.pl', Tab), sha_fichier(Tab, H0),
    directory_file_path(Dir, 'e.jsonl', E), ecrire_jsonl(E, [_{id: "m", langue: "fr", titre: "La Tour de Babel"}]),
    canal(E, Tab, TD, Exit, _, _), assertion(Exit == 2), sha_fichier(Tab, H1), assertion(H0 == H1).
test(d8_contre_exemple_des_chemins_distincts_sont_acceptes) :-
    d8_canal_prepare(E, S, TD, _), canal(E, S, TD, Exit, _, _), assertion(Exit == 0), assertion(exists_file(S)).
test(d8_construire_table_extrait_ecrase_par_la_sortie) :-
    sources(ter, Icon, Extrait), sous_espace(d8_table_extrait, Dir), directory_file_path(Dir, 'table_sujets.pl', Cible),
    copy_file(Extrait, Cible), sha_fichier(Cible, H0),
    lancer('oedipamaas/sujets/construire_table.pl', ['--iconclass', Icon, '--wikidata', Cible, '--sortie', Dir], [], Exit, _, _),
    assertion(Exit == 2), sha_fichier(Cible, H1), assertion(H0 == H1).
test(d8_construire_table_fichier_de_classes_ecrase_par_le_manifeste) :-
    sources(ter, Icon, Extrait), sous_espace(d8_table_classes, Dir), directory_file_path(Dir, 'table_sujets.manifeste.json', Cible),
    donnees('classes_oeuvre_7ter.json', Cl), copy_file(Cl, Cible), sha_fichier(Cible, H0),
    lancer('oedipamaas/sujets/construire_table.pl', ['--iconclass', Icon, '--wikidata', Extrait, '--sortie', Dir, '--classes-oeuvre', Cible], [], Exit, _, _),
    assertion(Exit == 2), sha_fichier(Cible, H1), assertion(H0 == H1).
test(d8_correspondances_sortie_egale_a_une_entree) :-
    donnees('figure_s5.jsonl', F0), donnees('sujets_s5.jsonl', S0), sous_espace(d8_corr, Dir),
    directory_file_path(Dir, 'f.jsonl', F), directory_file_path(Dir, 's.jsonl', S), copy_file(F0, F), copy_file(S0, S),
    sha_fichier(F, HF), sha_fichier(S, HS),
    lancer('oedipamaas/sujets/correspondances.pl', ['--figure', F, '--sujets', S, '--sortie', F], [], E1, _, _), assertion(E1 == 2),
    lancer('oedipamaas/sujets/correspondances.pl', ['--figure', F, '--sujets', S, '--sortie', S], [], E2, _, _), assertion(E2 == 2),
    directory_file_path(Dir, 'lien.out', Lien), link_file(S, Lien, symbolic),
    lancer('oedipamaas/sujets/correspondances.pl', ['--figure', F, '--sujets', S, '--sortie', Lien], [], E3, _, _), assertion(E3 == 2),
    sha_fichier(F, HF1), sha_fichier(S, HS1), assertion(HF == HF1), assertion(HS == HS1).
test(d8_correspondances_manifeste_de_sortie_egal_a_une_entree) :-
    donnees('figure_s5.jsonl', F0), donnees('sujets_s5.jsonl', S0), sous_espace(d8_corr_man, Dir),
    directory_file_path(Dir, 'c.out.manifeste.json', F), directory_file_path(Dir, 's.jsonl', S), directory_file_path(Dir, 'c.out', C),
    copy_file(F0, F), copy_file(S0, S), sha_fichier(F, HF),
    lancer('oedipamaas/sujets/correspondances.pl', ['--figure', F, '--sujets', S, '--sortie', C], [], E1, _, _),
    assertion(E1 == 2), sha_fichier(F, HF1), assertion(HF == HF1), assertion(\+ exists_file(C)).
test(d8_l_empreinte_d_entree_du_manifeste_est_celle_du_fichier_d_entree) :-
    lot_ter(ter, R), assertion(is_dict(R.manifeste)), man_texte(R.manifeste, T),
    sha_fichier(R.entree, H), atom_string(H, HS), assertion(sub_string(T, _, _, _, HS)).

:- end_tests(ter_d7_d8_d10).

d8_canal_prepare(E, S, TD, Dir) :-
    table_dir(ter, TD), sous_espace(d8_canal, Dir),
    directory_file_path(Dir, 'entree.jsonl', E), directory_file_path(Dir, 'sortie.jsonl', S),
    ecrire_jsonl(E, [_{id: "m", langue: "fr", titre: "La Tour de Babel"}]).

% lignes de sujets écrites à la main (schéma § 6)
ligne_sujets(Doc, Notations, L) :-
    findall(D, ( nth1(I, Notations, N), format(string(Id), "~s/sujet/~d", [Doc, I]),
                 nth1(I, ["titre", "titre_texte", "sujet"], Decl),     % au plus une désignation par sorte de déclaration (§ 6 : une par déclaration)
                 D = _{id: Id, declaration: Decl, chaine: N, forme_normalisee: N,
                       statut: "designe_sous_hypothese(usage_conventionnel)", notations: [N],
                       provenance: [_{source: "iconclass", id: N, langue: "fr", libelle: "libellé synthétique"}], regles: []} ), Ds),
    L = _{canal: "sujets", protocole_sujets: "1.0", document: Doc, designations: Ds,
          versions: _{table: "sha256:aaaa", exclusions: "sha256:bbbb", regles: "sha256:cccc"}}.

% une sortie de figure 1.5 construite sur docA de figure_s5.jsonl (la lecture n'utilise que `notation` des codes)
figure_depuis_doc_a(Id, Notations, Doc) :-
    donnees('figure_s5.jsonl', F), lire_jsonl(F, [A|_]), get_dict(codes, A, [C0|_]),
    findall(C, ( member(N, Notations), atom_string(N, NS), put_dict(notation, C0, NS, C) ), Cs),
    put_dict(_{document: Id, codes: Cs}, A, Doc).

d10_run(R) :- memo(d10_run, d10_run_calcul, R).
d10_run_calcul(R) :-
    figure_depuis_doc_a("docT", ['25F23(LION)(+12)', '25F23(LION)', '25F23(LIONESS)', '25F23(LION)(+12)(+3)'], Doc),
    valider_sortie(Doc, Es), assertion(Es == []),
    sous_espace(d10, Dir), directory_file_path(Dir, 'f.jsonl', F), directory_file_path(Dir, 's.jsonl', S), directory_file_path(Dir, 'c.out', C),
    ecrire_jsonl(F, [Doc]),
    ligne_sujets("docT", ['25F23(LION)', '25F23(LION)(+12)'], L), ecrire_jsonl(S, [L]),
    sha_fichier(F, HF), sha_fichier(S, HS),
    lancer('oedipamaas/sujets/correspondances.pl', ['--figure', F, '--sujets', S, '--sortie', C], [], Exit, Out, Err),
    sha_fichier(F, HF2), sha_fichier(S, HS2),
    (   exists_file(C) -> catch(lire_corr(C, Rows), _, Rows = illisible) ; Rows = absente ),
    R = res{exit: Exit, sortie: C, rows: Rows, out: Out, err: Err, avant: HF-HS, apres: HF2-HS2}.
relation_d10(R, Fig, Suj, Rel) :-
    findall(X, member(c(Fig, Suj, X, _), R.rows), Xs), assertion(Xs == [Rel]).

% D7 : un lot où docE n'a aucun code et docF est en erreur, contre le même lot où ils ont un code
d7_lot(Variante, Manifeste) :- memo(d7_man(Variante), d7_calcul(Variante), Manifeste).
d7_calcul(Variante, Manifeste) :-
    figure_depuis_doc_a("docA", ['71C131', '71C13'], DA),
    (   Variante == avec_erreurs
    ->  figure_depuis_doc_a("docE", [], DE), put_dict(codes, DE, [], DE1),
        DF = _{protocole: "1.5", document: "docF", erreur: _{code: "analyse_impossible", champ: "texte", message: "essai"}}
    ;   figure_depuis_doc_a("docE", ['71C131'], DE1), figure_depuis_doc_a("docF", ['71C131'], DF)
    ),
    forall(member(D, [DA, DE1, DF]), ( valider_sortie(D, Es), assertion(Es == []) )),
    sous_espace(d7, Dir), directory_file_path(Dir, 'f.jsonl', F), directory_file_path(Dir, 's.jsonl', S), directory_file_path(Dir, 'c.out', C),
    ecrire_jsonl(F, [DA, DE1, DF]),
    findall(L, ( member(Id, ["docA", "docE", "docF"]), ligne_sujets(Id, ['71C131'], L) ), Ls), ecrire_jsonl(S, Ls),
    lancer('oedipamaas/sujets/correspondances.pl', ['--figure', F, '--sujets', S, '--sortie', C], [], Exit, _, _),
    assertion(Exit == 0),
    (   exists_file(C) -> catch(lire_corr(C, Rows), _, Rows = illisible) ; Rows = absente ),
    assertz(memo_v(d7_rows(Variante), Rows)),
    atom_concat(C, '.manifeste.json', CM), ( exists_file(CM) -> lire_json(CM, Manifeste) ; Manifeste = absent ).

:- begin_tests(ter_d11).

% D11 : l'empreinte du fichier de requête de l'extrait au manifeste de table
test(le_manifeste_porte_l_empreinte_du_fichier_de_requete) :-
    man_table(ter_requete, M), assertion(is_dict(M)), man_texte(M, T),
    donnees('requete_extrait_7ter.rq', Q), sha_fichier(Q, H), atom_string(H, HS), assertion(sub_string(T, _, _, _, HS)),
    assertion(sub_string(T, _, _, _, "2026-12-19")).
test(l_empreinte_suit_le_contenu_du_fichier_de_requete) :-
    man_table(ter_requete, M1), man_table(ter_requete_bis, M2), man_texte(M1, T1), man_texte(M2, T2),
    donnees('requete_extrait_7ter.rq', Q1), donnees('requete_extrait_7ter_bis.rq', Q2),
    sha_fichier(Q1, H1), sha_fichier(Q2, H2), atom_string(H1, S1), atom_string(H2, S2), assertion(S1 \== S2),
    assertion(sub_string(T1, _, _, _, S1)), assertion(\+ sub_string(T1, _, _, _, S2)),
    assertion(sub_string(T2, _, _, _, S2)), assertion(\+ sub_string(T2, _, _, _, S1)).
% cas limite : sans l'option, l'absence est écrite explicitement (null), jamais remplacée par une valeur
test(sans_requete_ni_date_ni_defauts_le_manifeste_ecrit_null_et_aucune_liste_d_exclusion) :-
    man_table(ter, M), assertion(is_dict(M)), man_texte(M, T),
    assertion(( sous_terme(M, X), is_dict(X), get_dict(K, X, null), sub_atom(K, _, _, _, requete) )),
    assertion(( sous_terme(M, X2), is_dict(X2), get_dict(K2, X2, null), sub_atom(K2, _, _, _, date) )),
    assertion(sub_string(T, _, _, _, "aucune liste d'exclusion")).
test(contre_exemple_avec_requete_la_cle_n_est_pas_null) :-
    man_table(ter_requete, M),
    assertion(( sous_terme(M, X), is_dict(X), get_dict(K, X, V), sub_atom(K, _, _, _, requete), V \== null )).
% documents dont un texte est ignoré faute de genre : comptés au manifeste de lot
% (les deux lots ont les mêmes documents, titres et désignations : seul le compte des textes ignorés peut changer une feuille numérique)
test(les_documents_dont_le_texte_est_ignore_faute_de_genre_sont_comptes) :-
    d11_lot(ignores, M1), d11_lot(sans_texte, M0), assertion(is_dict(M1)), assertion(is_dict(M0)),
    man_feuilles(M1, F1), man_feuilles(M0, F0),
    somme_hors(F1, [], S1), somme_hors(F0, [], S0), D is S1 - S0, assertion(D >= 3).
% contre-exemple : un texte de genre « titre » est lu, il n'est pas compté comme ignoré
test(contre_exemple_un_texte_de_genre_titre_n_est_pas_ignore) :-
    d11_lot(titre, M2), d11_lot(sans_texte, M0), man_feuilles(M2, F2), man_feuilles(M0, F0),
    Mots = ["ignor", "sans_genre", "faute"],
    somme_filtre(F2, Mots, S2), somme_filtre(F0, Mots, S0), assertion(S2 == S0).

:- end_tests(ter_d11).

d11_lot(Variante, M) :- memo(d11(Variante), d11_calcul(Variante), M).
d11_calcul(Variante, M) :-
    findall(Doc, ( member(I, [1, 2, 3]), format(string(Id), "g~d", [I]), d11_doc(Variante, Id, Doc) ), Docs),
    analyser(Docs, ter, R), assertion(R.exit == 0), M = R.manifeste.
d11_doc(sans_texte, Id, _{id: Id, langue: "fr", titre: "La Tour de Babel"}).
d11_doc(ignores, Id, _{id: Id, langue: "fr", titre: "La Tour de Babel", texte: "Le Sacrifice d'Isaac"}).
d11_doc(titre, Id, _{id: Id, langue: "fr", titre: "La Tour de Babel", texte: "Le Sacrifice d'Isaac", genre: "titre"}).

casse_prefixe(bas, P, P1) :- string_lower(P, P1).
casse_prefixe(haut, P, P1) :- string_upper(P, P1).
casse_prefixe(cap, P, P1) :-
    sub_string(P, 0, 1, _, F), sub_string(P, 1, _, 0, R), string_upper(F, FU), string_concat(FU, R, P1).

% ==================================================================================================================
% § 7 TER, SUITE : les décisions D12 à D16 (docs/CANAL_SUJETS.md, § 7 ter). Données synthétiques nouvelles :
% donnees_sujets/iconclass-data-d12d16, extrait_wikidata_d12d16.jsonl, classes_sujet_d12d16.json, classes_oeuvre_d12d16.json.
% Les valeurs attendues viennent des énoncés D12 à D16 (et de D1, D2, D4, D5, D6, D9 qu'ils complètent), jamais de la sortie du canal.
%
% LECTURES (la spécification est muette ; chacune est signalée au rapport) :
%   - D12 : le « fondement » de l'ambigu (D9) n'a pas de forme fixée : le test lit le texte du statut et des règles (« nom_seul » ; la référence
%     par « acts » ou « actes » et son numéro) ;
%   - D13 : « par nom_seul avec la règle prefixe_de_titre notée » : le test lit « nom_seul » dans le statut et « prefixe_de_titre » dans le statut
%     ou les règles ; « ou rien » : non_resolu, notations vides ;
%   - D14 : les comptes du manifeste n'ont pas de noms de clé fixés : par différence de deux manifestes et mots-clés (comme pour D5, D7, D11) ; « le
%     manifeste le dit » (aucune règle positive) : une des formules « aucune règle positive », « sans règle positive », « pas de règle positive »,
%     ou une clé « classes_sujet » valant null ;
%   - D16 : le compte des éléments gardés sans P31 se lit par différence (mots-clés « sans_p31 », « sans_classe », ...) ; « .partiel » : tout fichier
%     du dossier de travail dont le nom contient « partiel » (dans la sortie ou à côté).

extrait_dq_filtre(Qids, Fichier) :- memo(extrait_dq_filtre(Qids), extrait_dq_filtre_calcul(Qids), Fichier).
extrait_dq_filtre_calcul(Qids, Fichier) :-
    donnees('extrait_wikidata_d12d16.jsonl', Source), lignes_de(Source, Ls),
    exclude(ligne_de_l_un_des(Qids), Ls, Gardees),
    sous_espace(dq_filtre_src, Dir), directory_file_path(Dir, 'extrait.jsonl', Fichier), ecrire_lignes(Fichier, Gardees).

dq_decl(d12_paul_ac_fr, fr, titre, "Saint Paul (Ac 9)").
dq_decl(d12_paul_acts_en, en, titre, "Saint Paul (Acts 9)").
dq_decl(d12_paul_actes_fr, fr, titre, "St Paul (Actes 9)").
dq_decl(d12_paul_sujet, fr, sujet, "Saint Paul (Ac 9)").
dq_decl(d12_paul_nu, fr, titre, "Paul (Ac 9)").
dq_decl(d12c_paul_sans_ref, fr, titre, "Saint Paul").
dq_decl(d12c_barnabas, en, titre, "Saint Barnabas (Ac 13)").
dq_decl(d12c_antoine, fr, titre, "Antoine").
dq_decl(d12c_babel_controle, fr, titre, "La Tour de Babel").
dq_decl(d13_helena_en, en, titre, "Helena by Rossetti").
dq_decl(d13_helena_fr, fr, titre, "Helena par Rossetti").
dq_decl(d13_luc_fr, fr, titre, "Saint Luc par Rubens").
dq_decl(d13_luke_en, en, titre, "Saint Luke by Rubens").
dq_decl(d13_magdalene_en, en, titre, "Mary Magdalene by Rossetti").
dq_decl(d13_madeleine_fr, fr, titre, "Marie Madeleine par Rossetti").
dq_decl(d13_helena_seule, en, titre, "Helena").
dq_decl(d13_babel_par, fr, titre, "La tour de Babel par Doré").
dq_decl(d13_babel_by, en, titre, "The Tower of Babel by Doré").
dq_decl(d13_isaac_par, fr, titre, "Le Sacrifice d'Isaac par Abraham").
dq_decl(d14_k1_fr, fr, titre, "Venue au monde du fils d'Abraham").
dq_decl(d14_k1_en, en, titre, "Coming into the world of Abraham's son").
dq_decl(d14_k2_sans_p31, fr, titre, "Épisode sans classe").
dq_decl(d14_k3_p31_vide, fr, titre, "Épisode à classes vides").
dq_decl(d14_k4_classe_etrangere, fr, titre, "Épisode d'une classe étrangère").
dq_decl(d14_k5_sujet_et_peinture, fr, titre, "Épisode sujet et peinture").
dq_decl(d14_k6_classes_melees, fr, titre, "Épisode à classes mêlées").
dq_decl(d14_k7_sujet_et_oeuvre_du_fichier, fr, titre, "Épisode sujet et œuvre du fichier").
dq_decl(d14_k8_sous_classe, fr, titre, "Épisode d'une sous-classe de sujet").
dq_decl(d15_act_fr, fr, titre, "Othello (Act 2)").
dq_decl(d15_act_en, en, titre, "Othello (Act 2)").
dq_decl(d15_act_maj, en, titre, "Othello (ACT 2)").
dq_decl(d15_act_sujet, fr, sujet, "Othello (Act 2)").
dq_decl(d15_act_nu_sujet, fr, sujet, "Act 2").
dq_decl(d15_acts_en, en, titre, "Othello (Acts 2)").
dq_decl(d15_ac_fr, fr, titre, "Othello (Ac 2)").
dq_decl(d15_actes_fr, fr, titre, "Othello (Actes 2)").
dq_decl(d15_acts_nu_sujet, en, sujet, "Acts 2").
dq_decl(d15_gn, fr, titre, "Othello (Gn 22)").

dq_doc(Nom, Doc) :- dq_decl(Nom, L, Champ, Ch), atom_string(Nom, Id), put_dict(Champ, _{id: Id, langue: L}, Ch, Doc).

% deux lots par table : les documents « d12_ » (la ligne en conflit de D12, dont le rejet entraînerait tout le lot) sont analysés à part des autres
lot_dq(Table, R) :- memo(lot_dq(Table), lot_dq_calcul(Table, autres), R).
lot_d12(Table, R) :- memo(lot_d12(Table), lot_dq_calcul(Table, d12), R).
doc_du_lot(d12, Doc) :- dq_doc(Nom, Doc), atom_concat('d12_', _, Nom).
doc_du_lot(autres, Doc) :- dq_doc(Nom, Doc), \+ atom_concat('d12_', _, Nom).
lot_dq_calcul(Table, Quel, R) :- findall(Doc, doc_du_lot(Quel, Doc), Docs), analyser(Docs, Table, R).
dq(Table, Nom, D) :-
    ( atom_concat('d12_', _, Nom) -> lot_d12(Table, R) ; lot_dq(Table, R) ),
    atom_string(Nom, Id), designations_du(R, Id, Ds),
    assertion(is_list(Ds)), assertion(length(Ds, 1)), Ds = [D|_].

dq_designe(Table, Nom, Ns) :-
    dq(Table, Nom, D), classe(D, C), assertion(C == designe), assertion(hypothese_usage(D)), notations_de(D, N), assertion(N == Ns).
dq_non_resolu(Table, Nom) :-
    dq(Table, Nom, D), classe(D, C), assertion(C == non_resolu), notations_de(D, N), assertion(N == []).
dq_declare(Table, Nom, Ns) :-
    dq(Table, Nom, D), classe(D, C), assertion(C == declare), notations_de(D, N), assertion(N == Ns).
dq_ambigu(Table, Nom, Ns) :-
    dq(Table, Nom, D), classe(D, C), assertion(C == ambigu), notations_de(D, N), assertion(N == Ns).

% texte du statut et des règles, en minuscules
fondement_texte(D, T) :-
    statut_texte(D, St), ( champ(D, regles, Rs), is_list(Rs) -> with_output_to(string(RsT), print(Rs)) ; RsT = "" ),
    string_concat(St, RsT, T0), string_lower(T0, T).

% ------------------------------------------------------------------------------------------------------------------
:- begin_tests(ter_d12).

% D12 : « Saint Paul (Ac 9) » : la forme restante désigne le personnage 11H(PAUL), la référence l'épisode 73C41 (sans rapport de hiérarchie) :
% l'ambigu (D4) est écrit, avec nom_seul et la référence dans son fondement ; le lot n'est pas rejeté
test(le_lot_n_est_pas_rejete_et_toutes_les_lignes_sont_ecrites) :-
    lot_d12(dq, R), assertion(R.exit == 0), assertion(is_list(R.lignes)),
    findall(Doc, ( dq_doc(Nom, Doc), atom_concat('d12_', _, Nom) ), Docs), length(Docs, N), length(R.lignes, N1), assertion(N1 == N),
    forall(member(L, R.lignes), ( valide_ligne(L, Es), assertion(Es == []) )).
test(saint_paul_ac_9_est_ambigu_sur_le_personnage_et_l_episode) :-
    forall(member(Nom, [d12_paul_ac_fr, d12_paul_acts_en, d12_paul_actes_fr, d12_paul_sujet, d12_paul_nu]),
           ( dq_ambigu(dq, Nom, ['11H(PAUL)', '73C41']),
             dq(dq, Nom, D), provenances(D, Ps), assertion(Ps \== []) )).
test(le_fondement_de_l_ambigu_garde_nom_seul_et_la_reference) :-
    forall(member(Nom, [d12_paul_ac_fr, d12_paul_acts_en, d12_paul_actes_fr, d12_paul_sujet, d12_paul_nu]),
           ( dq(dq, Nom, D), fondement_texte(D, T),
             assertion(sub_string(T, _, _, _, "nom_seul")),
             assertion(( sub_string(T, _, _, _, "acts") ; sub_string(T, _, _, _, "actes") )),
             assertion(sub_string(T, _, _, _, "9")) )).
test(l_ambigu_n_est_pas_un_declare_ni_un_statut_etabli) :-
    dq(dq, d12_paul_ac_fr, D), statut_texte(D, T), assertion(\+ sub_string(T, _, _, _, "declare")), assertion(\+ sub_string(T, _, _, _, "etabli")).
% contre-exemples
test(contre_exemple_une_reference_compatible_avec_le_personnage_reste_declare) :-
    dq(dq, d12c_barnabas, D), classe(D, C), assertion(C == declare),
    notations_de(D, Ns), assertion(memberchk('11H(BARNABAS)3', Ns)), assertion(subset(Ns, ['11H(BARNABAS)3', '11H(BARNABAS)'])).
test(contre_exemple_un_nom_seul_sans_reference_reste_un_nom_seul_de_personnage) :-
    dq(dq, d12c_paul_sans_ref, D), statut_compact(D, C), canon_nom_seul(Canon), assertion(C == Canon),
    notations_de(D, Ns), assertion(Ns == ['11H(PAUL)']).
test(contre_exemple_un_ambigu_reduit_a_nom_seul_ne_porte_que_des_personnages) :-
    dq(dq, d12c_antoine, D), classe(D, C), assertion(C == ambigu), notations_de(D, Ns),
    assertion(Ns == ['11H(ANTHONY ABBOT)', '11H(ANTHONY OF PADUA)']),
    forall(member(N, Ns), assertion(personnage_pur(N))).
% cas limite : le contrôle du lot (une désignation sans personnage) n'est pas touché
test(cas_limite_une_scene_du_meme_lot_reste_designee) :- dq_designe(dq, d12c_babel_controle, ['71B42']).
% propriété (graine fixe 20261220 + 4, ou OEDIPAMAAS_GRAINE + 4) : toute écriture de « saint Paul » (préfixe, casse) et de la référence
% Ac 9 donne le même ambigu, jamais un declare, et le lot est écrit
test(p_d12_variantes_au_hasard_donnent_le_meme_ambigu) :-
    graine(S0), S is S0 + 4, set_random(seed(S)),
    format(user_error, "ter_d12 propriété : graine ~d (OEDIPAMAAS_GRAINE + 4)~n", [S]),
    findall(c(I, Lg, Champ, Titre),
            ( between(1, 30, I), random_member(Lg, [fr, en]), random_member(Pre, ['saint ', 'Saint ', 'SAINT ', 'st ', 'St. ', '']),
              random_member(Ref, ['Ac 9', 'ac 9', 'Acts 9', 'ACTS 9', 'Actes 9', 'actes 9']), random_member(Champ, [titre, sujet]),
              random_member(Nom, ['Paul', 'paul', 'PAUL']), format(string(Titre), "~w~w (~w)", [Pre, Nom, Ref]) ), Cas),
    findall(D, ( member(c(I, Lg, Champ, T), Cas), format(string(Id), "pd12_~d", [I]), put_dict(Champ, _{id: Id, langue: Lg}, T, D) ), Docs),
    analyser(Docs, dq, R), assertion(R.exit == 0), assertion(is_list(R.lignes)), length(Cas, N), length(R.lignes, N1), assertion(N1 == N),
    forall(member(c(I, _, _, T), Cas),
           ( format(string(Id), "pd12_~d", [I]), designations_du(R, Id, Ds), assertion(Ds = [_]), Ds = [D|_],
             classe(D, C), assertion(T-C == T-ambigu), notations_de(D, Ns), assertion(T-Ns == T-['11H(PAUL)', '73C41']) )).

:- end_tests(ter_d12).

% ------------------------------------------------------------------------------------------------------------------
:- begin_tests(ter_d13).

% D13 : un segment que l'étape « personnage » reconnaît n'est jamais candidat à prefixe_de_titre : le personnage ou rien, jamais la scène
d13_attend(Nom, Perso, Scenes) :-
    dq(dq, Nom, D), notations_de(D, Ns),
    forall(member(S, Scenes), assertion(\+ memberchk(S, Ns))),
    assertion(( Ns == [] ; Ns == [Perso] )),
    (   Ns == []
    ->  classe(D, C), assertion(C == non_resolu)
    ;   assertion(statut_contient(D, "nom_seul")), assertion(hypothese_usage(D)),
        fondement_texte(D, T), assertion(sub_string(T, _, _, _, "prefixe_de_titre"))
    ).

test(helena_by_rossetti_ne_designe_jamais_la_scene) :-
    d13_attend(d13_helena_en, '11HH(HELENA)', ['73D91']),
    d13_attend(d13_helena_fr, '11HH(HELENA)', ['73D91']).
test(saint_luc_par_rubens_ne_designe_jamais_la_scene) :-
    d13_attend(d13_luc_fr, '11H(LUKE)', ['73D95']),
    d13_attend(d13_luke_en, '11H(LUKE)', ['73D95']).
test(un_libelle_commun_au_personnage_a_une_scene_et_a_un_prolongement_ne_garde_que_le_personnage) :-
    d13_attend(d13_magdalene_en, '11HH(MAGDALENE)', ['73D82', '11HH(MAGDALENE)5']),
    d13_attend(d13_madeleine_fr, '11HH(MAGDALENE)', ['73D82', '11HH(MAGDALENE)5']).
% contre-exemples : sans personnage reconnu, prefixe_de_titre vaut toujours ; le nom seul reste le personnage (D1) ; la scène seule reste désignée
test(contre_exemple_un_titre_d_episode_suivi_d_un_agent_reste_prefixe_de_titre) :-
    forall(member(Nom-N, [d13_babel_par-'71B42', d13_babel_by-'71B42', d13_isaac_par-'71C131']),
           ( dq(dq, Nom, D), classe(D, C), assertion(C == partielle), assertion(hypothese_usage(D)),
             assertion(statut_contient(D, "prefixe_de_titre")), notations_de(D, Ns), assertion(Ns == [N]) )).
test(contre_exemple_le_nom_seul_du_personnage_n_a_pas_change) :-
    dq(dq, d13_helena_seule, D), statut_compact(D, C), canon_nom_seul(Canon), assertion(C == Canon),
    notations_de(D, Ns), assertion(Ns == ['11HH(HELENA)']).
% propriété (graine fixe 20261220 + 5, ou OEDIPAMAAS_GRAINE + 5) : un nom de personnage suivi d'un connecteur et d'un nom d'agent ne donne
% jamais une notation de scène ni de prolongement ; un titre d'épisode suivi d'un agent désigne l'épisode
test(p_d13_personnage_et_agent_au_hasard) :-
    graine(S0), S is S0 + 5, set_random(seed(S)),
    format(user_error, "ter_d13 propriété : graine ~d (OEDIPAMAAS_GRAINE + 5)~n", [S]),
    Persos = [ en-'Helena'-'11HH(HELENA)'-['73D91'], fr-'Helena'-'11HH(HELENA)'-['73D91'],
               en-'Mary Magdalene'-'11HH(MAGDALENE)'-['73D82', '11HH(MAGDALENE)5'], fr-'Marie Madeleine'-'11HH(MAGDALENE)'-['73D82', '11HH(MAGDALENE)5'],
               en-'Saint Luke'-'11H(LUKE)'-['73D95'], fr-'Saint Luc'-'11H(LUKE)'-['73D95'], en-'St Luke'-'11H(LUKE)'-['73D95'] ],
    findall(c(I, Lg, Titre, P, Sc),
            ( between(1, 30, I), random_member(Lg-Nom-P-Sc, Persos), ( Lg == fr -> Con = par ; Con = by ),
              random_member(Ag, ['Rossetti', 'Rubens', 'Doré', 'Titian', 'Van Eyck']), format(string(Titre), "~w ~w ~w", [Nom, Con, Ag]) ), Cas),
    findall(_{id: Id, langue: Lg, titre: T}, ( member(c(I, Lg, T, _, _), Cas), format(string(Id), "pd13_~d", [I]) ), Docs1),
    findall(c(I, Titre, N),
            ( between(1, 10, I), random_member(Nom-N, ['La tour de Babel'-'71B42', 'Le Sacrifice d\'Isaac'-'71C131']),
              random_member(Ag, ['Rossetti', 'Rubens', 'Doré']), format(string(Titre), "~w par ~w", [Nom, Ag]) ), Ep),
    findall(_{id: Id, langue: "fr", titre: T}, ( member(c(I, T, _), Ep), format(string(Id), "pd13e_~d", [I]) ), Docs2),
    append(Docs1, Docs2, Docs), analyser(Docs, dq, R), assertion(R.exit == 0), assertion(is_list(R.lignes)),
    forall(member(c(I, _, T, P, Sc), Cas),
           ( format(string(Id), "pd13_~d", [I]), designations_du(R, Id, Ds), assertion(Ds = [_]), Ds = [D|_], notations_de(D, Ns),
             forall(member(S1, Sc), ( memberchk(S1, Ns) -> assertion(T-scene_designee(S1) == T-aucune_scene) ; true )),
             (   ( Ns == [] ; Ns == [P] ) -> true ; assertion(T-Ns == T-[P]) ) )),
    forall(member(c(I, T, N), Ep),
           ( format(string(Id), "pd13e_~d", [I]), designations_du(R, Id, Ds), assertion(Ds = [_]), Ds = [D|_],
             notations_de(D, Ns), assertion(T-Ns == T-[N]), assertion(statut_contient(D, "prefixe_de_titre")) )).

:- end_tests(ter_d13).

% ------------------------------------------------------------------------------------------------------------------
:- begin_tests(ter_d14).

% D14 : avec `--classes-sujet FICHIER`, L2 ne garde qu'un élément dont une classe P31 est dans la liste de sujets ; l'exclusion d'œuvre (D6) s'applique en plus
test(un_element_de_classe_de_sujet_est_garde) :-
    dq_designe(dq_sujet, d14_k1_fr, ['71C127']),
    dq_designe(dq_sujet, d14_k1_en, ['71C127']),
    dq_designe(dq_sujet, d14_k8_sous_classe, ['97D5']).             % classe Q9200102 : une sous-classe, listée par le fichier
test(un_element_a_une_classe_de_sujet_parmi_d_autres_est_garde) :-
    dq_designe(dq_sujet, d14_k6_classes_melees, ['71Q61']).
test(un_element_sans_p31_est_exclu) :-
    dq_non_resolu(dq_sujet, d14_k2_sans_p31),                         % aucune clé classes
    dq_non_resolu(dq_sujet, d14_k3_p31_vide).                         % classes : []
test(un_element_de_classe_ni_sujet_ni_oeuvre_est_exclu) :-
    dq_non_resolu(dq_sujet, d14_k4_classe_etrangere).
test(un_element_a_la_fois_sujet_et_oeuvre_est_exclu) :-
    dq_non_resolu(dq_sujet, d14_k5_sujet_et_peinture).               % Q9200101 (sujet) et Q3305213 (peinture, liste intégrée)
test(l_exclusion_par_les_classes_d_oeuvre_du_fichier_s_applique_en_plus) :-
    dq_designe(dq_sujet, d14_k7_sujet_et_oeuvre_du_fichier, ['94C113']),        % sans --classes-oeuvre : Q9200300 n'est pas une œuvre
    dq_non_resolu(dq_sujet_oeuvre, d14_k7_sujet_et_oeuvre_du_fichier),          % avec : exclu
    dq_designe(dq_sujet_oeuvre, d14_k1_fr, ['71C127']).                          % ce qui reste ne bouge pas
% contre-exemples : sans l'option aucune règle positive, donc rien n'est exclu faute de P31 ; l'exclusion d'œuvre garde son effet
test(sans_l_option_aucune_regle_positive_ne_s_applique) :-
    dq_designe(dq, d14_k2_sans_p31, ['71C127']),
    dq_designe(dq, d14_k3_p31_vide, ['71C127']),
    dq_designe(dq, d14_k4_classe_etrangere, ['71B42']),
    dq_designe(dq, d14_k6_classes_melees, ['71Q61']),
    dq_designe(dq, d14_k7_sujet_et_oeuvre_du_fichier, ['94C113']),
    dq_designe(dq, d14_k8_sous_classe, ['97D5']).
test(sans_l_option_l_exclusion_d_oeuvre_de_la_liste_integree_s_applique_encore) :-
    dq_non_resolu(dq, d14_k5_sujet_et_peinture).
% propriété : ce que la règle positive laisse est inclus dans ce que la table sans règle laisse (les libellés gardés avec l'option le sont aussi sans)
test(la_table_avec_regle_positive_est_incluse_dans_la_table_sans_regle) :-
    forall(( member(Nom, [d14_k1_fr, d14_k1_en, d14_k2_sans_p31, d14_k3_p31_vide, d14_k4_classe_etrangere, d14_k5_sujet_et_peinture,
                          d14_k6_classes_melees, d14_k7_sujet_et_oeuvre_du_fichier, d14_k8_sous_classe]),
             dq(dq_sujet, Nom, D1), classe(D1, designe) ),
           ( dq(dq, Nom, D0), classe(D0, C0), assertion(Nom-C0 == Nom-designe), notations_de(D1, N1), notations_de(D0, N0), assertion(Nom-N1 == Nom-N0) )).
% le manifeste : le fichier, son empreinte, les comptes ; sans l'option il dit qu'aucune règle positive ne s'applique
test(le_manifeste_ecrit_le_fichier_son_empreinte_et_les_comptes_par_classe) :-
    man_table(dq_sujet, M), assertion(is_dict(M)), man_texte(M, T),
    donnees('classes_sujet_d12d16.json', F), sha_fichier(F, H), atom_string(H, HS),
    assertion(sub_string(T, _, _, _, "classes_sujet_d12d16.json")), assertion(sub_string(T, _, _, _, HS)),
    assertion(compte_classe(M, "Q9200101")), assertion(compte_classe(M, "Q9200102")),
    compte_classe_valeur(M, "Q9200101", N), assertion(N >= 1).
test(le_manifeste_compte_les_elements_exclus_par_la_regle_positive) :-
    man_table(dq_sujet, M1), man_table(dq, M0), assertion(is_dict(M1)), assertion(is_dict(M0)),
    man_feuilles(M1, F1), man_feuilles(M0, F0),
    Mots = ["exclu", "ignor", "rejet", "ecart", "écart", "refus", "absent", "motif", "sans_p31", "sans p31"],
    somme_filtre(F1, Mots, S1), somme_filtre(F0, Mots, S0),
    D is S1 - S0, assertion(D >= 3).                                % k2, k3 (sans P31) et k4 (classe étrangère), une ligne chacun
test(le_manifeste_sans_l_option_dit_qu_aucune_regle_positive_ne_s_applique) :-
    man_table(dq, M), assertion(is_dict(M)), man_texte(M, T0), string_lower(T0, T),
    assertion(regle_positive_absente_dite(M, T)),
    assertion(\+ sub_string(T, _, _, _, "classes_sujet_d12d16.json")).
test(contre_exemple_le_manifeste_avec_l_option_ne_dit_pas_qu_aucune_regle_ne_s_applique) :-
    man_table(dq_sujet, M), man_texte(M, T0), string_lower(T0, T), assertion(\+ regle_positive_absente_dite(M, T)).
test(un_fichier_de_classes_de_sujet_absent_ou_illisible_est_refuse_sans_repli_silencieux) :-
    sources(dq, Icon, Extrait),
    sous_espace(d14_absent, D1), directory_file_path(D1, 'absent.json', Abs),
    lancer('oedipamaas/sujets/construire_table.pl', ['--iconclass', Icon, '--wikidata', Extrait, '--sortie', D1, '--classes-sujet', Abs], [], E1, _, _),
    assertion(integer(E1)), assertion(E1 \== 0),
    directory_file_path(D1, 'table_sujets.pl', T1), assertion(\+ exists_file(T1)),
    sous_espace(d14_illisible, D2), directory_file_path(D2, 'mauvais.json', Mauvais), ecrire_lignes(Mauvais, ["ceci n'est pas du JSON"]),
    lancer('oedipamaas/sujets/construire_table.pl', ['--iconclass', Icon, '--wikidata', Extrait, '--sortie', D2, '--classes-sujet', Mauvais], [], E2, _, _),
    assertion(integer(E2)), assertion(E2 \== 0),
    directory_file_path(D2, 'table_sujets.pl', T2), assertion(\+ exists_file(T2)).

:- end_tests(ter_d14).

regle_positive_absente_dite(M, T) :-
    (   member(Ph, ["aucune règle positive", "aucune regle positive", "sans règle positive", "sans regle positive",
                    "pas de règle positive", "pas de regle positive"]),
        sub_string(T, _, _, _, Ph)
    ->  true
    ;   sous_terme(M, X), is_dict(X), get_dict(K, X, null), sub_atom(K, _, _, _, classes_sujet)
    ).

% ------------------------------------------------------------------------------------------------------------------
:- begin_tests(ter_d15).

% D15 : `act` n'est plus une abréviation de référence ; `acts`, `ac` et les formes françaises restent (Pentecôte : Ac 2 -> 73C21)
test(othello_act_2_ne_donne_ni_declare_ni_ambigu_par_reference) :-
    forall(member(Nom, [d15_act_fr, d15_act_en, d15_act_maj, d15_act_sujet]),
           ( dq(dq, Nom, D), classe(D, C), assertion(Nom-C == Nom-non_resolu), notations_de(D, Ns), assertion(Nom-Ns == Nom-[]),
             statut_texte(D, T), assertion(\+ sub_string(T, _, _, _, "reference")) )).
test(act_2_nu_en_sujet_n_est_pas_une_reference) :-
    dq_non_resolu(dq, d15_act_nu_sujet).
test(othello_acts_2_et_les_autres_formes_restent_lues) :-
    forall(member(Nom, [d15_acts_en, d15_ac_fr, d15_actes_fr]), dq_declare(dq, Nom, ['73C21'])),
    forall(member(Nom, [d15_acts_en, d15_ac_fr, d15_actes_fr]),
           ( dq(dq, Nom, D), provenances(D, Ps), assertion(Ps \== []) )).
test(acts_2_nu_en_sujet_reste_une_reference) :-
    dq_declare(dq, d15_acts_nu_sujet, ['73C21']).
% contre-exemple : les autres abréviations ne bougent pas
test(contre_exemple_gn_reste_une_reference) :-
    dq_declare(dq, d15_gn, ['71C131']).
% cas limite : le lot qui contient « Act » est écrit en entier
test(cas_limite_le_lot_est_ecrit) :-
    lot_dq(dq, R), assertion(R.exit == 0).
% propriété (graine fixe 20261220 + 6, ou OEDIPAMAAS_GRAINE + 6) : « act » (toute casse) ne donne jamais un statut de référence ; acts, ac, actes oui,
% pour tout chapitre dont la table a un épisode, dans `titre` (entre parenthèses) et dans `sujet`
test(p_d15_act_au_hasard) :-
    graine(S0), S is S0 + 6, set_random(seed(S)),
    format(user_error, "ter_d15 propriété : graine ~d (OEDIPAMAAS_GRAINE + 6)~n", [S]),
    findall(c(I, Lg, Champ, Titre, Sens, Attendu),
            ( between(1, 40, I), random_member(Lg, [fr, en]), random_member(Nom, ['Othello', 'Hamlet', 'Macbeth', 'King Lear']),
              random_member(Chap-Attendu, [2-'73C21', 9-'73C41', 13-'11H(BARNABAS)3']),
              random_member(Ab-Sens, [act-non, 'Act'-non, 'ACT'-non, acts-oui, 'Acts'-oui, ac-oui, 'Ac'-oui, actes-oui, 'Actes'-oui]),
              random_member(Champ, [titre, sujet]), format(string(Titre), "~w (~w ~d)", [Nom, Ab, Chap]) ), Cas),
    findall(D, ( member(c(I, Lg, Champ, T, _, _), Cas), format(string(Id), "pd15_~d", [I]), put_dict(Champ, _{id: Id, langue: Lg}, T, D) ), Docs),
    analyser(Docs, dq, R), assertion(R.exit == 0), assertion(is_list(R.lignes)),
    forall(member(c(I, _, _, T, Sens, Att), Cas),
           ( format(string(Id), "pd15_~d", [I]), designations_du(R, Id, Ds), assertion(Ds = [_]), Ds = [D|_],
             classe(D, C), notations_de(D, Ns),
             (   Sens == non
             ->  assertion(T-C == T-non_resolu), assertion(T-Ns == T-[])
             ;   assertion(T-C == T-declare), assertion(T-Ns == T-[Att]) ) )).

:- end_tests(ter_d15).

% ------------------------------------------------------------------------------------------------------------------
:- begin_tests(ter_d16).

% une feuille compte les éléments GARDÉS sans P31 si son chemin contient « gard » et une des marques de l'absence de P31 (à ne pas confondre avec le compte
% des lignes de l'extrait sans classes, qui décrit l'extrait et non la table)
mots_sans_p31(["sans_p31", "sans p31", "sans_classe", "sans classe", "sans_instance", "sans_type", "sans type", "sansp31"]).
chemin_gardes_sans_p31(Ch) :- sub_string(Ch, _, _, _, "gard"), mots_sans_p31(Mots), member(Mo, Mots), sub_string(Ch, _, _, _, Mo), !.
compte_sans_p31(Table, S) :-
    man_table(Table, M), assertion(is_dict(M)), man_feuilles(M, Fs),
    findall(V, ( member(Ch-V, Fs), chemin_gardes_sans_p31(Ch) ), Vs), sum_list(Vs, S).

% D16 (R-e) : le manifeste de table compte les éléments gardés sans P31 (sans --classes-sujet). Le dq contient quatre éléments gardés sans P31 : les deux
% alias d'Antoine (Q9100010, Q9100011 : pas de clé classes), Q9300002 (pas de clé classes) et Q9300003 (classes vide) ; et un sans P31 exclu parce que sa
% notation est absente de L1 (Q9300009)
test(le_manifeste_compte_les_elements_gardes_sans_p31) :-
    compte_sans_p31(dq, S1), compte_sans_p31(dq_sans_deux_sans_p31, S0), D is S1 - S0, assertion(D == 2).
test(le_manifeste_porte_le_compte_absolu_des_elements_gardes_sans_p31) :-
    man_table(dq, M), man_feuilles(M, Fs), assertion(( member(Ch-V, Fs), chemin_gardes_sans_p31(Ch), V == 4 )).
% contre-exemples : un élément avec P31 ne compte pas ; un élément sans P31 exclu (notation absente de L1) ne compte pas
test(contre_exemple_les_elements_avec_p31_ne_changent_pas_le_compte) :-
    compte_sans_p31(dq, S1), compte_sans_p31(dq_sans_deux_avec_p31, S0), assertion(S1 == S0).
test(contre_exemple_un_element_sans_p31_exclu_ne_compte_pas_comme_garde) :-
    compte_sans_p31(dq, S1), compte_sans_p31(dq_sans_un_absent_de_l1, S0), assertion(S1 == S0).

% D16 (R-c) : un échec ne laisse aucun fichier `.partiel`
partiels_sous(Dir, Ps) :-
    findall(F, ( directory_member(Dir, F, [recursive(true)]), file_base_name(F, B), sub_atom(B, _, _, _, partiel) ), Ps).
% la détection elle-même (contre-exemple du contrôle) : un fichier .partiel déposé est vu
test(le_controle_voit_un_fichier_partiel) :-
    sous_espace(d16_controle, D), directory_file_path(D, 'x.partiel', P), ecrire_lignes(P, ["x"]),
    partiels_sous(D, Ps), assertion(Ps == [P]).

d16_extrait_fautif(Fichier, Variante) :-
    donnees('extrait_wikidata_d12d16.jsonl', Src), lignes_de(Src, Ls0),
    (   Variante == json_invalide -> append(Ls0, ["{ceci n'est pas du json"], Ls)
    ;   Variante == sans_qid -> append(Ls0, ["{\"notation\":\"71B42\",\"langue\":\"fr\",\"libelle\":\"X\",\"type\":\"label\"}"], Ls)
    ),
    ecrire_lignes(Fichier, Ls).

test(construire_table_apres_un_echec_ne_laisse_aucun_fichier_partiel) :-
    forall(member(V, [json_invalide, sans_qid]),
           ( sous_espace(d16_table, Dir), directory_file_path(Dir, 'in', In), make_directory_path(In),
             directory_file_path(In, 'extrait.jsonl', E), d16_extrait_fautif(E, V),
             directory_file_path(Dir, 'sortie', Out), make_directory_path(Out), sources(dq, Icon, _),
             lancer('oedipamaas/sujets/construire_table.pl', ['--iconclass', Icon, '--wikidata', E, '--sortie', Out], [], Exit, _, _),
             assertion(V-Exit \== V-0), assertion(integer(Exit)),
             partiels_sous(Dir, Ps), assertion(V-Ps == V-[]),
             directory_file_path(Out, 'table_sujets.pl', Tab), assertion(\+ exists_file(Tab)) )).
test(construire_table_apres_une_option_en_echec_ne_laisse_aucun_fichier_partiel) :-
    sources(dq, Icon, Extrait), sous_espace(d16_table_opt, Dir), directory_file_path(Dir, 'absent.json', Abs),
    directory_file_path(Dir, 'sortie', Out), make_directory_path(Out),
    lancer('oedipamaas/sujets/construire_table.pl', ['--iconclass', Icon, '--wikidata', Extrait, '--sortie', Out, '--classes-sujet', Abs], [], Exit, _, _),
    assertion(Exit \== 0), partiels_sous(Dir, Ps), assertion(Ps == []).
test(construire_table_apres_un_succes_ne_laisse_aucun_fichier_partiel) :-
    sources(dq, Icon, Extrait), sous_espace(d16_table_ok, Dir), directory_file_path(Dir, 'sortie', Out), make_directory_path(Out),
    lancer('oedipamaas/sujets/construire_table.pl', ['--iconclass', Icon, '--wikidata', Extrait, '--sortie', Out], [], Exit, _, _),
    assertion(Exit == 0), directory_file_path(Out, 'table_sujets.pl', Tab), assertion(exists_file(Tab)),
    partiels_sous(Dir, Ps), assertion(Ps == []).

d16_lot_canal(Variante, Dir, E, S) :-
    sous_espace(d16_canal, Dir), directory_file_path(Dir, 'entree.jsonl', E), directory_file_path(Dir, 'sortie.jsonl', S),
    Ls0 = ["{\"id\":\"a\",\"langue\":\"fr\",\"titre\":\"La Tour de Babel\"}", "{\"id\":\"b\",\"langue\":\"fr\",\"titre\":\"Le Sacrifice d'Isaac\"}",
           "{\"id\":\"c\",\"langue\":\"fr\",\"titre\":\"Saint Paul (Ac 9)\"}"],
    (   Variante == json_invalide -> append(Ls0, ["{ceci n'est pas du json"], Ls)
    ;   Variante == sans_id -> append(Ls0, ["{\"langue\":\"fr\",\"titre\":\"Paysage\"}"], Ls)
    ;   Variante == ok -> Ls = Ls0
    ),
    ecrire_lignes(E, Ls).

test(commande_sujets_apres_un_echec_ne_laisse_aucun_fichier_partiel) :-
    table_dir(dq, TD),
    forall(member(V, [json_invalide, sans_id]),
           ( d16_lot_canal(V, Dir, E, S), canal(E, S, TD, Exit, _, _),
             assertion(V-Exit == V-2), partiels_sous(Dir, Ps), assertion(V-Ps == V-[]),
             atom_concat(S, '.manifeste.json', M), assertion(\+ exists_file(S)), assertion(\+ exists_file(M)) )).
test(commande_sujets_apres_une_sortie_egale_a_l_entree_ne_laisse_aucun_fichier_partiel) :-
    table_dir(dq, TD), d16_lot_canal(ok, Dir, E, _), canal(E, E, TD, Exit, _, _), assertion(Exit == 2),
    partiels_sous(Dir, Ps), assertion(Ps == []).
test(commande_sujets_apres_un_succes_ne_laisse_aucun_fichier_partiel) :-
    table_dir(dq, TD), d16_lot_canal(ok, Dir, E, S), canal(E, S, TD, Exit, _, _), assertion(Exit == 0), assertion(exists_file(S)),
    partiels_sous(Dir, Ps), assertion(Ps == []).

d16_correspondances(Variante, Dir, Exit) :-
    donnees('figure_s5.jsonl', F0), donnees('sujets_s5.jsonl', S0),
    sous_espace(d16_corr, Dir), directory_file_path(Dir, 'f.jsonl', F), directory_file_path(Dir, 's.jsonl', S), directory_file_path(Dir, 'c.out', C),
    lignes_de(F0, FLs), lignes_de(S0, SLs),
    (   Variante == figure_fautive -> append(FLs, ["{ceci n'est pas du json"], FLs1), SLs1 = SLs
    ;   Variante == sujets_fautifs -> FLs1 = FLs, append(SLs, ["{ceci n'est pas du json"], SLs1)
    ;   Variante == sans_document_commun -> FLs1 = FLs, ligne_sujets("docZ", ['71C131'], L), ecrire_jsonl(S, [L]), SLs1 = a_ne_pas_reecrire
    ;   Variante == ok -> FLs1 = FLs, SLs1 = SLs
    ;   Variante == sortie_egale_a_une_entree -> FLs1 = FLs, SLs1 = SLs
    ),
    ecrire_lignes(F, FLs1), ( SLs1 == a_ne_pas_reecrire -> true ; ecrire_lignes(S, SLs1) ),
    (   Variante == sortie_egale_a_une_entree -> Sortie = S ; Sortie = C ),
    lancer('oedipamaas/sujets/correspondances.pl', ['--figure', F, '--sujets', S, '--sortie', Sortie], [], Exit, _, _).

test(correspondances_apres_un_echec_ne_laisse_aucun_fichier_partiel) :-
    forall(member(V, [figure_fautive, sujets_fautifs, sans_document_commun, sortie_egale_a_une_entree]),
           ( d16_correspondances(V, Dir, Exit), assertion(V-Exit \== V-0), assertion(integer(Exit)),
             partiels_sous(Dir, Ps), assertion(V-Ps == V-[]) )).
test(correspondances_apres_un_echec_n_ecrit_pas_la_sortie) :-
    forall(member(V, [figure_fautive, sujets_fautifs, sans_document_commun]),
           ( d16_correspondances(V, Dir, _), directory_file_path(Dir, 'c.out', C), atom_concat(C, '.manifeste.json', CM),
             ( exists_file(C) -> assertion(V-sortie_ecrite == V-aucune_sortie) ; true ),
             ( exists_file(CM) -> assertion(V-manifeste_ecrit == V-aucun_manifeste) ; true ) )).
test(correspondances_apres_un_succes_ne_laisse_aucun_fichier_partiel) :-
    d16_correspondances(ok, Dir, Exit), assertion(Exit == 0),
    directory_file_path(Dir, 'c.out', C), assertion(exists_file(C)),
    partiels_sous(Dir, Ps), assertion(Ps == []).

:- end_tests(ter_d16).
