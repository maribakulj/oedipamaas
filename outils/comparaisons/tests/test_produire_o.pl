:- encoding(utf8).
/*  Tests plunit de outils/comparaisons/produire_o.pl (lanceur : lancé en sous-processus, sur un petit corpus écrit pour le test).
    Attendus écrits d'après FORMAT_SORTIE.md et le § 2.1 du protocole, avant l'outil. Chaque test fabrique son propre dossier (setup) et le supprime
    (cleanup) : aucun ne dépend d'un autre ni de l'ordre d'exécution.
        swipl -g run_tests -t halt outils/comparaisons/tests/test_produire_o.pl  */
:- use_module(library(plunit)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(readutil)).
:- use_module(library(json)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module('../../preference/rangs_construction').
:- use_module('../../../oedipamaas/socle/empreinte_code').

:- dynamic ici/1.
:- prolog_load_context(directory, D), assertz(ici(D)).

% un corpus : 3 textes (fr 1 positif complet, fr 1 indetermine interrompu, en 2 indetermine complet) ; univers : A1, B2, C3, D4 (E5 hors univers)
% score = (7 - niveau)*10^8 + (9999 - hypotheses)*10^4 + preuves (score_ordinal.pl) ; sans a_pref_rang, les niveaux possibles sont 1, 3, 5, 6
ecrire(F, Ls) :- setup_call_cleanup(open(F, write, S, [encoding(utf8)]), forall(member(L, Ls), format(S, "~s~n", [L])), close(S)).

couple(L, F, G, N, St, Ex, S1, H, P, Cl, Ce, Json) :-
    format(string(Json), '{"langue":"~w","fiche":~d,"type_de_texte":"~w","notation":"~w","statut":"~w","exploitable":~w,"s1_b2":~w,"nombre_hypotheses":~d,"nombre_preuves":~d,"classe_d_usage":"~w","certifie":~w}',
           [L, F, G, N, St, Ex, S1, H, P, Cl, Ce]).
% avec le champ a_pref_rang (true, false ou null)
couple_pref(L, F, G, N, St, Ex, S1, H, P, Cl, Ce, Rg, Json) :-
    format(string(Json), '{"langue":"~w","fiche":~d,"type_de_texte":"~w","notation":"~w","statut":"~w","exploitable":~w,"s1_b2":~w,"nombre_hypotheses":~d,"nombre_preuves":~d,"classe_d_usage":"~w","certifie":~w,"a_pref_rang":~w}',
           [L, F, G, N, St, Ex, S1, H, P, Cl, Ce, Rg]).

texte(L, K, G, Statut, Json) :-
    (   Statut == complet
    ->  format(string(Json), '{"langue":"~w","k":~d,"g":"~w","v":{"statut":"conditionnel","temps":1.5},"mesure":{"lecture":{"mur":0.5,"cpu":0.25,"inferences":1},"codage":{"mur":1.0,"cpu":0.75,"inferences":2},"total_mur":1.5,"assertions":3}}', [L, K, G])
    ;   format(string(Json), '{"langue":"~w","k":~d,"g":"~w","v":{"statut":"interrompu","interruption":"mur","phase":"codage","temps":300.5},"mesure":{"lecture":{"mur":0.5,"cpu":0.25,"inferences":1},"codage":null,"total_mur":300.5,"assertions":null}}', [L, K, G])
    ).

donnees_couples([
    [fr, 1, positif, 'D4', conditionnel, false, false, 3, 1, exploratoire, false],
    [fr, 1, positif, 'A1', conditionnel, false, true, 1, 2, appui_lexical_direct, false],
    [fr, 1, positif, 'B2', conditionnel, false, true, 1, 5, appui_lexical_direct, false],
    [fr, 1, positif, 'C3', conditionnel, true, false, 2, 1, exploratoire, true],
    [fr, 1, positif, 'E5', conditionnel, false, false, 1, 1, exploratoire, false],
    [en, 2, indetermine, 'B2', conditionnel, false, false, 1, 1, exploratoire, false],
    [en, 2, indetermine, 'A1', conditionnel, false, false, 1, 1, exploratoire, false]]).

fabriquer(Dir) :-
    tmp_file(produire_o_test, Dir), make_directory_path(Dir),
    directory_file_path(Dir, 'couples.jsonl', FC), directory_file_path(Dir, 'candidats.jsonl', FK), directory_file_path(Dir, 'codage_preuves.jsonl', FP),
    directory_file_path(Dir, 'univers.txt', FU),
    donnees_couples(Cs),
    findall(J, ( member([L, F, G, N, St, Ex, S1, H, P, Cl, Ce], Cs), couple(L, F, G, N, St, Ex, S1, H, P, Cl, Ce, J) ), Js),
    ecrire(FC, Js), ecrire(FK, []),
    texte(fr, 1, positif, complet, T1), texte(fr, 1, indetermine, interrompu, T2), texte(en, 2, indetermine, complet, T3),
    ecrire(FP, [T3, T1, T2]),
    ecrire(FU, ["A1", "B2", "C3", "D4"]).

% un dossier d'exécution libre : Couples (JSON), Textes [texte(L,K,G,Statut)], Univers (liste de chaînes)
fabriquer_libre(Dir, Couples, Textes, Univers) :-
    tmp_file(produire_o_test, Dir), make_directory_path(Dir),
    directory_file_path(Dir, 'couples.jsonl', FC), directory_file_path(Dir, 'candidats.jsonl', FK), directory_file_path(Dir, 'codage_preuves.jsonl', FP),
    directory_file_path(Dir, 'univers.txt', FU),
    ecrire(FC, Couples), ecrire(FK, []),
    findall(J, ( member(texte(L, K, G, St), Textes), texte(L, K, G, St, J) ), Js), ecrire(FP, Js),
    ecrire(FU, Univers).

nettoyer(Dir) :- ( exists_directory(Dir) -> delete_directory_and_contents(Dir) ; true ).

lancer(Dir, Extra, Code) :- lancer(Dir, Extra, Code, _).
lancer(Dir, Extra, Code, Err) :-
    ici(T), directory_file_path(T, '../produire_o.pl', Script0), absolute_file_name(Script0, Script),
    directory_file_path(Dir, 'univers.txt', U), directory_file_path(Dir, 'O', Pre),
    format(atom(A1), '--run=~w', [Dir]), format(atom(A2), '--univers=~w', [U]), format(atom(A3), '--sortie=~w', [Pre]),
    append([Script, '--', A1, A2, A3, '--version=abc+123456789012'], Extra, Args),
    process_create(path(swipl), Args, [stderr(pipe(E)), stdout(null), process(P)]),
    read_string(E, _, Err), close(E), process_wait(P, exit(Code)).

lire(Dir, Nom, Ds) :-
    directory_file_path(Dir, Nom, F), read_file_to_string(F, Str, [encoding(utf8)]),
    split_string(Str, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
    maplist([L, D]>>( open_string(L, S), json_read_dict(S, D) ), Ls, Ds).

ligne_ordre(D, [La, F, G, N, R]) :- get_dict(langue, D, L0), atom_string(La, L0), get_dict(fiche, D, F), get_dict(type_de_texte, D, G), get_dict(notation, D, N), get_dict(rang, D, R).
niveau_score(D, [Nv, Sc]) :- get_dict(details, D, Dt), get_dict(niveau, Dt, Nv), get_dict(score, D, Sc).
est_fr(D) :- get_dict(langue, D, "fr").
ligne_texte(D, [La, F, G, E, N]) :- get_dict(langue, D, L0), atom_string(La, L0), get_dict(fiche, D, F), get_dict(type_de_texte, D, G), get_dict(etat, D, E), get_dict(nombre_couples, D, N).

% --- le corpus standard (3 textes, 7 couples) : chaque test le fabrique, le produit et le supprime ----------------------------------------------

produit(Dir) :- fabriquer(Dir), lancer(Dir, [], 0).

:- begin_tests(produire_o, [cleanup(supprimer_la_base_des_rangs)]).

test(production, [setup(fabriquer(Dir)), cleanup(nettoyer(Dir)), true(Code == 0)]) :- lancer(Dir, [], Code).

% ordre attendu : textes (en,2,indetermine) puis (fr,1,positif) ; dans fr 1 positif : C3 (niveau 1), puis niveau 3 : B2 (1 hyp, 5 preuves), A1 (1 hyp, 2 preuves), puis niveau 6 : D4 ; E5 hors univers
test(ordre_exact, [setup(produit(Dir)), cleanup(nettoyer(Dir)),
                   true(Ls == [[en, 2, "indetermine", "A1", 1], [en, 2, "indetermine", "B2", 2],
                              [fr, 1, "positif", "C3", 1], [fr, 1, "positif", "B2", 2], [fr, 1, "positif", "A1", 3], [fr, 1, "positif", "D4", 4]])]) :-
    lire(Dir, 'O.jsonl', Ds),
    maplist(ligne_ordre, Ds, Ls).
test(score_et_niveau_du_texte_fr, [setup(produit(Dir)), cleanup(nettoyer(Dir)), true(Ss == [[1, 699970001], [3, 499980005], [3, 499980002], [6, 199960001]])]) :-
    lire(Dir, 'O.jsonl', Ds), include(est_fr, Ds, Fr),
    maplist(niveau_score, Fr, Ss).
test(champs_des_details, [setup(produit(Dir)), cleanup(nettoyer(Dir)), true(Ks == [certifie, classe_d_usage, exploitable, niveau, nombre_hypotheses, nombre_preuves, s1_b2, statut])]) :-
    lire(Dir, 'O.jsonl', [D|_]), dict_pairs(D.details, _, Ps), pairs_keys(Ps, Ks).
test(version_et_systeme, [setup(produit(Dir)), cleanup(nettoyer(Dir)), true(V-S == "abc+123456789012"-"O")]) :- lire(Dir, 'O.jsonl', [D|_]), V = D.version, S = D.systeme.
test(hors_univers_ecrit_a_part, [setup(produit(Dir)), cleanup(nettoyer(Dir)), true(N == "E5")]) :- lire(Dir, 'O.hors_univers.jsonl', [D]), N = D.notation.
test(textes_compagnon, [setup(produit(Dir)), cleanup(nettoyer(Dir)),
                        true(Es == [[en, 2, "indetermine", "complet", 2], [fr, 1, "indetermine", "interrompu", 0], [fr, 1, "positif", "complet", 4]])]) :-
    lire(Dir, 'O.textes.jsonl', Ds),
    maplist(ligne_texte, Ds, Es).
test(temps_cpu_mur, [setup(produit(Dir)), cleanup(nettoyer(Dir)), true(T == [1.0, 1.5])]) :- lire(Dir, 'O.textes.jsonl', [D|_]), T = [D.temps_cpu, D.temps_mur].
test(texte_interrompu_dit_pourquoi, [setup(produit(Dir)), cleanup(nettoyer(Dir)), true(I-P == "mur"-"codage")]) :-
    lire(Dir, 'O.textes.jsonl', Ds), member(D, Ds), D.etat == "interrompu", !, I = D.interruption, P = D.phase.
test(resume, [setup(produit(Dir)), cleanup(nettoyer(Dir)), true(C == 6-1)]) :- lire(Dir, 'O.resume.json', [R]), C = R.couples_ecrits-R.couples_hors_univers.
test(aucun_fichier_temporaire_ne_reste, [setup(produit(Dir)), cleanup(nettoyer(Dir)), true(Tmp == [])]) :-
    directory_files(Dir, Fs), findall(F, ( member(F, Fs), file_name_extension(_, tmp, F) ), Tmp).

test(candidat_refuse, [setup(fabriquer(Dir)), cleanup(nettoyer(Dir)), true((Code \== 0, sub_string(Err, _, _, _, "aucun_candidat_ni_etablissable_attendu")))]) :-
    directory_file_path(Dir, 'candidats.jsonl', FK),
    couple(fr, 1, positif, 'A1', candidat, false, false, 1, 1, exploratoire, false, J), ecrire(FK, [J]),
    lancer(Dir, [], Code, Err).
test(texte_attendu_absent, [setup(fabriquer(Dir)), cleanup(nettoyer(Dir)), true((Code \== 0, sub_string(Err, _, _, _, "textes_attendus")))]) :-
    directory_file_path(Dir, 'attendus.json', FA), ecrire(FA, ['[{"k":1,"langue":"fr","notation":"A1","positif":"x","negatif":"y","indetermine":"z"}]']),
    format(atom(Opt), '--attendus=~w', [FA]), lancer(Dir, [Opt], Code, Err).
test(couple_d_un_texte_interrompu_refuse, [setup(fabriquer(Dir)), cleanup(nettoyer(Dir)), true((Code \== 0, sub_string(Err, _, _, _, "couple_d_un_texte_non_complet")))]) :-
    directory_file_path(Dir, 'couples.jsonl', FC),
    couple(fr, 1, indetermine, 'A1', conditionnel, false, false, 1, 1, exploratoire, false, J), append_ligne(FC, J),
    lancer(Dir, [], Code, Err).

% un couple en double : l'erreur est levée AVANT toute écriture ; aucun O.jsonl (même tronqué), aucun temporaire
test(couple_en_double_echoue_sans_rien_ecrire, [setup(fabriquer(Dir)), cleanup(nettoyer(Dir)),
                                               true((Code \== 0, sub_string(Err, _, _, _, "notations_distinctes_dans_un_texte"), Fs == []))]) :-
    directory_file_path(Dir, 'couples.jsonl', FC),
    couple(fr, 1, positif, 'A1', conditionnel, false, true, 1, 2, appui_lexical_direct, false, J), append_ligne(FC, J),
    lancer(Dir, [], Code, Err),
    directory_files(Dir, Tous), findall(F, ( member(F, Tous), sub_atom(F, 0, _, _, 'O.') ), Fs).

% un couple en double après une production réussie : l'ancien O.jsonl est intact, octet pour octet
test(couple_en_double_laisse_l_ancien_o_intact, [setup(produit(Dir)), cleanup(nettoyer(Dir)), true((Code \== 0, Avant == Apres))]) :-
    directory_file_path(Dir, 'O.jsonl', FO), read_file_to_string(FO, Avant, [encoding(utf8)]),
    directory_file_path(Dir, 'couples.jsonl', FC),
    couple(fr, 1, positif, 'A1', conditionnel, false, true, 1, 2, appui_lexical_direct, false, J), append_ligne(FC, J),
    lancer(Dir, [], Code, _),
    read_file_to_string(FO, Apres, [encoding(utf8)]).

% le hors_univers d'une exécution précédente ne survit pas à une exécution sans hors-univers
test(hors_univers_perime_supprime, [setup(produit(Dir)), cleanup(nettoyer(Dir)), true((Existait == true, Existe == false, Hors == 0))]) :-
    directory_file_path(Dir, 'O.hors_univers.jsonl', FH), ( exists_file(FH) -> Existait = true ; Existait = false ),
    donnees_couples(Cs), findall(J, ( member([L, F, G, N, St, Ex, S1, H, P, Cl, Ce], Cs), N \== 'E5', couple(L, F, G, N, St, Ex, S1, H, P, Cl, Ce, J) ), Js),
    directory_file_path(Dir, 'couples.jsonl', FC), ecrire(FC, Js),
    lancer(Dir, [], 0),
    ( exists_file(FH) -> Existe = true ; Existe = false ),
    lire(Dir, 'O.resume.json', [R]), Hors = R.couples_hors_univers.

% un texte complet sans aucun couple : une ligne compagnon à 0, rien dans O.jsonl pour lui
cs_sans_couple([C1]) :- couple(fr, 1, positif, 'A1', conditionnel, false, false, 1, 1, exploratoire, false, C1).
test(texte_complet_sans_couple, [setup(( cs_sans_couple(Cs), fabriquer_libre(Dir, Cs, [texte(fr, 1, positif, complet), texte(fr, 2, positif, complet)], ["A1"]) )),
                                cleanup(nettoyer(Dir)), true((Os == [[fr, 1, "positif", "A1", 1]], Ts == [[fr, 1, "positif", "complet", 1], [fr, 2, "positif", "complet", 0]]))]) :-
    lancer(Dir, [], 0),
    lire(Dir, 'O.jsonl', Ds), maplist(ligne_ordre, Ds, Os),
    lire(Dir, 'O.textes.jsonl', Dt), maplist(ligne_texte, Dt, Ts).

% un statut etabli, sans a_pref_rang : niveau 5, (7 - 5)*10^8 + (9999 - 0)*10^4 + 1
cs_etabli([C1, C2]) :-
    couple(fr, 1, positif, 'A1', conditionnel, false, false, 1, 1, exploratoire, false, C2),
    couple(fr, 1, positif, 'B2', etabli, false, false, 0, 1, exploratoire, true, C1).
test(statut_etabli_niveau_5, [setup(( cs_etabli(Cs), fabriquer_libre(Dir, Cs, [texte(fr, 1, positif, complet)], ["A1", "B2"]) )), cleanup(nettoyer(Dir)),
                              true(Ss == [[5, 299990001, "etabli"], [6, 199980001, "conditionnel"]])]) :-
    lancer(Dir, [], 0),
    lire(Dir, 'O.jsonl', Ds), findall([Nv, Sc, St], ( member(D, Ds), niveau_score(D, [Nv, Sc]), St = D.details.statut ), Ss).

% --pref=true : a_pref_rang est lu (true, false, null) et écrit dans les détails ; niveaux 1, 2, 3, 4, 5, 6
% notation, statut, exploitable, s1_b2, a_pref_rang : un niveau chacun, dans un ordre de saisie mélangé
cs_pref(Cs) :-
    Specs = [['F6', conditionnel, false, false, false], ['D4', conditionnel, false, false, true], ['A1', conditionnel, true, false, false],
             ['C3', conditionnel, false, true, null], ['E5', etabli, false, false, false], ['B2', conditionnel, false, true, true]],
    findall(J, ( member([N, St, Ex, S1, Rg], Specs), couple_pref(fr, 1, positif, N, St, Ex, S1, 1, 1, exploratoire, false, Rg, J) ), Cs).
test(pref_vrai_six_niveaux, [setup(( cs_pref(Cs), fabriquer_libre(Dir, Cs, [texte(fr, 1, positif, complet)], ["A1", "B2", "C3", "D4", "E5", "F6"]) )),
                             cleanup(nettoyer(Dir)),
                             true((Ls == [[1, "A1", false], [2, "B2", true], [3, "C3", null], [4, "D4", true], [5, "E5", false], [6, "F6", false]],
                                   Pref == true))]) :-
    lancer(Dir, ['--pref=true'], 0),
    lire(Dir, 'O.jsonl', Ds),
    findall([Nv, N, Rg], ( member(D, Ds), niveau_score(D, [Nv, _]), N = D.notation, Rg = D.details.a_pref_rang ), Ls),
    lire(Dir, 'O.resume.json', [R]), Pref = R.pref_disponible.

% --pref=true : un couple sans a_pref_rang est une erreur (jamais un repli)
test(pref_vrai_sans_a_pref_rang_est_une_erreur, [setup(fabriquer(Dir)), cleanup(nettoyer(Dir)), true((Code \== 0, sub_string(Err, _, _, _, "a_pref_rang")))]) :-
    lancer(Dir, ['--pref=true'], Code, Err).

% --- --run-pref / --base-pref : a_pref_rang calculé à partir du rejeu des mêmes textes sous rang_traduction_cumule (rang_premiere_preuve.pl) -------------
% Un index des rangs minuscule, sur des ressources inventées : « flibber », sens 00000200 de rang 1, sens 00000100 de rang 2 (index.sense) ; la base et
% l'index sont construits par le code du dépôt (empreinte du code contrôlée), une fois pour le fichier.

ecrire_texte(Chemin, Texte) :-
    file_directory_name(Chemin, Dir), make_directory_path(Dir),
    setup_call_cleanup(open(Chemin, write, S, [encoding(utf8)]), format(S, "~w", [Texte]), close(S)).
ecrire_bz2(Chemin, Texte) :-
    file_name_extension(Brut, bz2, Chemin), ecrire_texte(Brut, Texte),
    process_create(path(bzip2), ['-f', '-q', Brut], [process(P)]), process_wait(P, exit(0)).

ressource(wn, 'data.noun', "  1 Echantillon invente.\n00000100 03 n 01 flibber 0 000 | premier synset\n00000200 03 n 01 flibber 0 000 | second synset\n").
ressource(wn, 'data.verb', "  1 Echantillon invente.\n00000300 29 v 01 glorp 0 000 | verbe\n").
ressource(wn, 'data.adj', "  1 Echantillon invente.\n00000400 00 a 01 zorgon 0 000 | adjectif\n").
ressource(wn, 'data.adv', "  1 Echantillon invente.\n00000500 02 r 01 vite 0 000 | adverbe\n").
ressource(wn, 'index.sense', "flibber%1:03:00:: 00000200 1 5\nflibber%1:03:00:: 00000100 2 3\nglorp%2:29:00:: 00000300 1 2\nzorgon%3:00:00:: 00000400 1 0\nvite%4:02:00:: 00000500 1 0\n").
ressource(dbnary, 'fr_dbnary_ontolex.ttl.bz2', "@prefix dbnary: <http://kaiko.getalp.org/dbnary#> .\n@prefix dbn-fra: <http://kaiko.getalp.org/dbnary/fra/> .\n@prefix lexinfo: <http://www.lexinfo.net/ontology/2.0/lexinfo#> .\n@prefix lexvo: <http://lexvo.org/id/iso639-3/> .\n@prefix ontolex: <http://www.w3.org/ns/lemon/ontolex#> .\n@prefix rdfs: <http://www.w3.org/2000/01/rdf-schema#> .\n\ndbn-fra:machin__nom__1 a ontolex:LexicalEntry, ontolex:Word ;\n    rdfs:label \"machin\"@fr ;\n    lexinfo:partOfSpeech lexinfo:noun ;\n    ontolex:sense dbn-fra:__ws_1_machin__nom__1 .\n\ndbn-fra:__tr_eng_1_machin__nom__1 a dbnary:Translation ;\n    dbnary:isTranslationOf dbn-fra:machin__nom__1 ;\n    dbnary:targetLanguage lexvo:eng ;\n    dbnary:writtenForm \"flibber\"@en .\n").
ressource(dbnary, 'fr_dbnary_lime.ttl.bz2', "@prefix dbnary: <http://kaiko.getalp.org/dbnary#> .\n@prefix dcterms: <http://purl.org/dc/terms/> .\n@prefix lime: <http://www.w3.org/ns/lemon/lime#> .\n@prefix xsd: <http://www.w3.org/2001/XMLSchema#> .\n\n<http://kaiko.getalp.org/dbnary/fra/> a lime:Lexicon ;\n    dbnary:wiktionaryDumpVersion \"20261101\" ;\n    dcterms:created \"2026-11-11\"^^xsd:date ;\n    dcterms:modified \"2026-11-11\"^^xsd:date .\n").

:- dynamic base_des_rangs/1.
supprimer_la_base_des_rangs :- forall(retract(base_des_rangs(B)), ( file_directory_name(B, D), delete_directory_and_contents(D) )).
base_indexee(Base) :- base_des_rangs(Base), !.
base_indexee(Base) :-
    tmp_file(produire_o_rangs, Dir), make_directory_path(Dir),
    directory_file_path(Dir, wn, Wn), directory_file_path(Dir, dbnary, Db), directory_file_path(Dir, base, Base), make_directory_path(Base),
    findall(F-H, ( ressource(G, Nom, T), ( G == wn -> D = Wn ; D = Db ), directory_file_path(D, Nom, F),
                   ( file_name_extension(_, bz2, Nom) -> ecrire_bz2(F, T) ; ecrire_texte(F, T) ), sha256_fichier(F, H) ), FHs),
    findall(config(empreinte_declaree, d(F, H)), member(F-H, FHs), Emp),
    Cfg = [ config(wordnet_version, '3.0'), config(wordnet_dossier, Wn),
            config(wordnet_fichiers, [f(n, 'data.noun'), f(v, 'data.verb'), f(a, 'data.adj'), f(r, 'data.adv')]),
            config(wordnet_index_sense, 'index.sense'), config(dbnary_dossier, Db), config(dbnary_version, 'extraction essai du dump 20261101'),
            config(dbnary_telechargement, '2026-11-28'), config(dbnary_ontolex, 'fr_dbnary_ontolex.ttl.bz2'),
            config(dbnary_lime, 'fr_dbnary_lime.ttl.bz2') | Emp ],
    rangs_construction:construire_index(Cfg, Base, [comptes(_)]),
    assertz(base_des_rangs(Base)).

% le rejeu sous la politique : les codes du corpus standard, leur première preuve ; rang 1 : sens 100000200 ; rang 2 : 100000100 ; aucun appui : []
appui_json(S0, J) :- format(string(J), '{"lt":"en","cat":"n","w":"flibber","t":"t","k":"p","s0":"~w","o":"o1"}', [S0]).
code_json(N, NP, Appuis, J) :-
    maplist(appui_json, Appuis, As), atomic_list_concat(As, ',', Ja),
    numlist(1, NP, Is), findall(x, member(_, Is), Xs), atomic_list_concat(Xs, '","', Jx),
    format(string(J), '{"n":"~w","ps":["~w"],"ordre":[{"i":1,"sigma":"s","j":[~w],"x":0}]}', [N, Jx, Ja]).

texte_pref(L, K, G, Statut, Codes, J) :-
    maplist([c(N, NP, A), C]>>code_json(N, NP, A, C), Codes, Cs), atomic_list_concat(Cs, ',', Jc),
    format(string(J), '{"langue":"~w","k":~d,"g":"~w","v":{"statut":"~w"},"conditionnels":[~w],"autres":[]}', [L, K, G, Statut, Jc]).

% Fr : statut du texte fr 1 positif sous la politique
textes_pref(Fr, [T1, T2, T3]) :-
    ( Fr == "interrompu" -> Codes = [] ; Codes = [c('D4', 1, ['100000200']), c('A1', 2, ['100000200', '100000100']), c('B2', 5, ['100000200']),
                                                  c('C3', 1, ['100000200']), c('E5', 1, ['100000999'])] ),
    texte_pref(fr, 1, positif, Fr, Codes, T1), texte_pref(fr, 1, indetermine, "interrompu", [], T2),
    texte_pref(en, 2, indetermine, "conditionnel", [c('B2', 1, []), c('A1', 1, ['100000999'])], T3).

% Dir : le corpus standard ; Dir/pref : le rejeu sous la politique ; Base : la base indexée. Politique, Sha : ce que dit passe_rejeu.json
fabriquer_pref(Dir, Base, Fr, Politique, Sha0) :-
    base_indexee(Base), fabriquer(Dir),
    directory_file_path(Dir, pref, P), make_directory_path(P),
    textes_pref(Fr, Ts), directory_file_path(P, 'codage_preuves.jsonl', FP), ecrire(FP, Ts),
    ( Sha0 == index -> directory_file_path(Base, 'rangs_sens.pl', I), sha256_fichier(I, Sha) ; Sha = Sha0 ),
    format(string(Passe), '{"preference":{"politique":"~w","version":1,"index":{"sha256":"~w"}}}', [Politique, Sha]),
    directory_file_path(P, 'passe_rejeu.json', FR), ecrire(FR, [Passe]).

options_pref(Dir, Base, [A, B]) :-
    directory_file_path(Dir, pref, P), format(atom(A), '--run-pref=~w', [P]), format(atom(B), '--base-pref=~w', [Base]).

ligne_pref(D, [La, N, Nv, Rg]) :- get_dict(langue, D, L0), atom_string(La, L0), get_dict(notation, D, N), get_dict(details, D, Dt), get_dict(niveau, Dt, Nv), get_dict(a_pref_rang, Dt, Rg).

% attendus du § 2.1 : C3 exploitable (1) ; B2 vue (c) et rang 1 (2) ; A1 vue (c), un appui de rang 2 (3) ; D4 rang 1 sans vue (c) (4) ;
% en : B2 (aucun appui lexical : null) et A1 (sens sans rang : false) au niveau 6 ; même nombre d'hypothèses et de preuves : la notation départage
test(rejeu_sous_la_politique_niveaux_2_et_4,
     [setup(fabriquer_pref(Dir, Base, "conditionnel", rang_traduction_cumule, index)), cleanup(nettoyer(Dir)),
      true((Ls == [[en, "A1", 6, false], [en, "B2", 6, null], [fr, "C3", 1, true], [fr, "B2", 2, true], [fr, "A1", 3, false], [fr, "D4", 4, true]],
            Pd == true, NT == []))]) :-
    options_pref(Dir, Base, Os), lancer(Dir, Os, 0),
    lire(Dir, 'O.jsonl', Ds), maplist(ligne_pref, Ds, Ls),
    lire(Dir, 'O.resume.json', [R]), Pd = R.pref_disponible, NT = R.textes_non_termines_sous_la_politique.

test(bilan_des_valeurs_et_raisons,
     [setup(fabriquer_pref(Dir, Base, "conditionnel", rang_traduction_cumule, index)), cleanup(nettoyer(Dir)),
      true((P1 == [false-2, null-1, true-3],
            P2 == [appui_sans_rang-1, sans_appui_lexical-1, tous_de_rang_1-3, un_appui_de_rang_superieur_a_1-1], ND == 0))]) :-
    options_pref(Dir, Base, Os), lancer(Dir, Os, 0),
    lire(Dir, 'O.resume.json', [R]), dict_pairs(R.a_pref_rang, _, P1), dict_pairs(R.raisons_a_pref_rang, _, P2),
    ND = R.nombre_preuves_differents_sous_la_politique.

test(texte_non_termine_sous_la_politique_signale,
     [setup(fabriquer_pref(Dir, Base, "interrompu", rang_traduction_cumule, index)), cleanup(nettoyer(Dir)),
      true((Rgs == [null, null, null, null], NT == ["fr|1|positif"], sub_string(Err, _, _, _, "SIGNALE : 1 textes termines")))]) :-
    options_pref(Dir, Base, Os), lancer(Dir, Os, 0, Err),
    lire(Dir, 'O.jsonl', Ds), include(est_fr, Ds, Fr), findall(Rg, ( member(D, Fr), ligne_pref(D, [_, _, _, Rg]) ), Rgs),
    lire(Dir, 'O.resume.json', [R]), NT = R.textes_non_termines_sous_la_politique.

test(rejeu_sous_une_autre_politique_refuse,
     [setup(fabriquer_pref(Dir, Base, "conditionnel", historique, index)), cleanup(nettoyer(Dir)),
      true((Code \== 0, sub_string(Err, _, _, _, "rejeu_sous_rang_traduction_cumule"), Existe == false))]) :-
    options_pref(Dir, Base, Os), lancer(Dir, Os, Code, Err),
    directory_file_path(Dir, 'O.jsonl', FO), ( exists_file(FO) -> Existe = true ; Existe = false ).

test(autre_index_que_celui_du_rejeu_refuse,
     [setup(fabriquer_pref(Dir, Base, "conditionnel", rang_traduction_cumule, "0000")), cleanup(nettoyer(Dir)),
      true((Code \== 0, sub_string(Err, _, _, _, "meme_index_des_rangs")))]) :-
    options_pref(Dir, Base, Os), lancer(Dir, Os, Code, Err).

test(run_pref_sans_base_pref_refuse,
     [setup(fabriquer_pref(Dir, Base, "conditionnel", rang_traduction_cumule, index)), cleanup(nettoyer(Dir)),
      true((Code \== 0, sub_string(Err, _, _, _, "options_run_pref_base_pref_pref")))]) :-
    options_pref(Dir, Base, [A, _]), lancer(Dir, [A], Code, Err).

test(run_pref_avec_pref_false_refuse,
     [setup(fabriquer_pref(Dir, Base, "conditionnel", rang_traduction_cumule, index)), cleanup(nettoyer(Dir)),
      true((Code \== 0, sub_string(Err, _, _, _, "options_run_pref_base_pref_pref")))]) :-
    options_pref(Dir, Base, Os), lancer(Dir, ['--pref=false'|Os], Code, Err).

append_ligne(F, L) :- setup_call_cleanup(open(F, append, S, [encoding(utf8)]), format(S, "~s~n", [L]), close(S)).

:- end_tests(produire_o).
