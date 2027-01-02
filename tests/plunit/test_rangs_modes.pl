:- encoding(utf8).
/*  Deux modes de la sortie à deux rangs : opérationnel et exploratoire (protocole 1.8, Révision 9 de la spécification, 26/12).
    Tests écrits d'après la spécification seule, indépendamment de l'implémentation :
      - SPEC.md d'orchestration « propositions en deux rangs », « Révision 9 » : M1 (la commande écrit versions.second_rang
        d'après le manifeste du K chargé), M2 (le validateur), M3 (la fusion), précisées par la « Révision 9 bis » :
        "non_calcule" exige la règle 0.2 et cache, "passage_unique" la règle 0.2 et visible_marque, autre règle / terme absent /
        pas de K donnent "sans_objet", valeur inconnue : erreur ; "interrompu" pour un document d'une fusion avec passe 2 qui n'a
        pas reçu son rang 2 ;
      - « Révision 9 ter » : R1, le validateur refuse "calcule" sur un document dont `interruption` ou `erreur` est non nulle ou
        dont `complet` est faux ; R2, un K de règle 0.2 sans terme pivot_rang_2 déclare "non_calcule" ("sans_objet" reste pour
        une autre règle de pivot, l'absence de terme de règle, ou pas de K) ;
      - docs/USAGES_SORTIE.md § 3 et § 3 bis de main (les règles 1.7, les contrôles de la fusion).

    INTERFACES : protocole:versions_protocole/1, version_protocole/1, valider_sortie/2 ; format_k:empreinte_terme/2 ;
    swipl outils/sortie/fusion_rangs.pl --passe1 S1 --k1 K1 [--passe2 S2 --k2 K2] --sortie F --rapport R (codes 0, 1, 2) ;
    swipl oedipamaas/socle/commande.pl --base B --k K [--k-essai] --texte T ; swipl oedipamaas/k/construire.pl.
    Les NOMS des erreurs fusion_rangs(...) viennent de l'exécution de l'outil (la SPEC dit « erreur nommée » sans les fixer) ;
    les codes de sortie et les valeurs attendues viennent de la SPEC.

    CE QUE LA SPEC NE FIXE PAS :
      - la valeur sur une ligne en erreur produite par la commande (versions.k_rangs y vaut null) : non testée ;
      - le manifeste du lot (versions.second_rang) : non testé.

    Exécution :
      cd tests/plunit && LANG=C.UTF-8 OEDIPAMAAS_RACINE=/chemin OEDIPAMAAS_INDEX_PERIME=accepter swipl -g run_tests -t halt test_rangs_modes.pl
    Graine : OEDIPAMAAS_GRAINE_MODES (défaut 20261226) ; nombre de cas : OEDIPAMAAS_CAS_MODES (défaut 2000).

    Le groupe modes_commande (M1) construit des K jouets avec la configuration de la CI (tests/donnees_ci) et exécute la commande.
    Il demande OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES et une base complète : OEDIPAMAAS_BASE_MODES, sinon OEDIPAMAAS_BASE si elle
    contient requetes_index.pl, sinon /mnt/project-files/base_ref_2612/base ; la base retenue est écrite sur la sortie d'erreur.
    La base n'est jamais modifiée : la commande reçoit un dossier de liens symboliques. Sans ces prérequis : « SAUTÉ, NON
    RÉUSSI » sur la sortie d'erreur.  */

:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(yall)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(readutil)).
:- use_module(library(json)).
:- use_module(library(aggregate)).

:- dynamic dossier_des_tests/1.
:- prolog_load_context(directory, D), assertz(dossier_des_tests(D)).

racine_testee(R) :-
    (   getenv('OEDIPAMAAS_RACINE', R0) -> true ; dossier_des_tests(D), atom_concat(D, '/../..', R0) ),
    absolute_file_name(R0, R, [file_type(directory), access(read)]).
sous_racine(Rel, F) :-
    racine_testee(R), atomic_list_concat([R, '/', Rel], F),
    ( exists_file(F) -> true ; throw(error(existence_error(code_teste, F), _)) ).

:- sous_racine('oedipamaas/socle/protocole.pl', F), use_module(F).
:- sous_racine('oedipamaas/k/format_k.pl', F), use_module(F, [empreinte_terme/2]).
:- racine_testee(R), format(user_error, "test_rangs_modes : code testé sous ~w~n", [R]).

graine(G) :- ( getenv('OEDIPAMAAS_GRAINE_MODES', A), atom_number(A, G) -> true ; G = 20261226 ).
nombre_de_cas(N) :- ( getenv('OEDIPAMAAS_CAS_MODES', A), atom_number(A, N) -> true ; N = 2000 ).
un_de(L, X) :- random_member(X, L).
echec_du_cas(G, I, Quoi) :- format(user_error, "graine ~w, cas ~w : ~q~n", [G, I, Quoi]), fail.

contient(S, P) :- once(sub_string(S, _, _, _, P)).

% ------------------------------------------------------------------------------------------------------------------
% Les documents, écrits à la main (INTEGRATION_NOYAU § 3, USAGES_SORTIE § 3 et § 4)

fx_t1t2([ _{code: "modalite", disponible: false, detail: "non fournie"},
          _{code: "alternative", disponible: false, detail: "non fournie"},
          _{code: "portee", disponible: false, detail: "non fournie"},
          _{code: "ambigu", disponible: false, detail: "non fournie"} ]).

% preuve(+Verdict, +Rang)
preuve(Hs, V-R, _{ referents: _{x: "e_1"}, belnap: "V", derivation: _{positive: true, negative: false},
                   certification: _{positive: false, negative: false}, verificateur: V, hypotheses: Hs,
                   terme: "chose_decrite(e_1)", appui_lexical: "mot_egal_type", rang: R }).

% code(+Notation, +Sorte, +RangDuCode, +ListeDe(Verdict-Rang), -Code) : un conditionnel sous une hypothèse de connaissance
% (non certifié, non exploitable), exploratoire s'il a une preuve acceptée, hors_usage sinon.
code(N, RangCode, VRs, C) :-
    fx_t1t2(T),
    H = _{nature: "connaissance_non_attestee", contenu: "connaissance(inclus(a,b))", fait: "inclus(a,b)",
          provenance: "prov_k([rel(r2a)],[])", conditions: "conditions(fr,p)"},
    Req = _{code: "hypothese_requise", disponible: true, detail: _{hypotheses: ["h"]}},
    maplist(preuve([H]), VRs, Ps),
    ( memberchk("accepte"-_, VRs) -> Cl = "exploratoire", AL = "mot_egal_type", St = "conditionnel"
    ; Cl = "hors_usage", AL = null, St = "candidat" ),
    C = _{ notation: N,
           satisfaction: _{statut: St, preuves: Ps, necessaire: true, necessaire_etat: "calculee"},
           compilation: _{statut: "compilee", raisons: []},
           qualification: _{k: "k-04", famille_justifiee: false, connaissances_non_attestees: ["inclus(a,b)"],
                            connaissances_contestees: [], postulats: []},
           exploitabilite: _{exploitable: false, raison: "raison d'essai"},
           hypotheses: [H], complet: true, complet_diagnostic: true,
           raisons_non_etablissement: [Req|T],
           usage: _{classe: Cl, appui_lexical: AL, raison: "règle du § 3", nature: "presentation", rang: RangCode} }.

% les sortes de code : r1 / r2 (acceptée de rang 1 / 2), mixte (rang 1 avec aussi une acceptée de rang 2), r2_rejetee (code de
% rang 1 avec une preuve rejetée de rang 2), r2_nu (code de rang 2 sans preuve acceptée : admis dans une fusion seulement)
sorte(r1, N, C) :- code(N, 1, ["accepte"-1], C).
sorte(r2, N, C) :- code(N, 2, ["accepte"-2], C).
sorte(mixte, N, C) :- code(N, 1, ["accepte"-2, "accepte"-1], C).
sorte(r2_rejetee, N, C) :- code(N, 1, ["accepte"-1, "rejete"-2], C).
sorte(nu1, N, C) :- code(N, 1, ["non_verifie"-1], C).
sorte(r2_nu, N, C) :- code(N, 2, ["non_verifie"-2], C).

% ce qui porte un rang 2 (code ou preuve)
porte_du_rang_2(r2). porte_du_rang_2(mixte). porte_du_rang_2(r2_rejetee). porte_du_rang_2(r2_nu).

codes_de(Sortes, Cs) :-
    length(Sortes, N), length(Ns0, N), append(Ns0, _, ["1A", "2B", "3C", "4D"]),
    % B4 : les codes de rang 1 précèdent ceux de rang 2
    partition([S]>>memberchk(S, [r2, r2_nu]), Sortes, R2, R1), append(R1, R2, Ordonnees),
    maplist(sorte, Ordonnees, Ns0, Cs).

version_k_texte(H, S) :-
    format(string(S), "k_essai ; noyau 0.4 ; specification 0.3 ; mode(attestees_seules) ; perimetre(p) ; usage(normal) ; empreinte(~w)", [H]).

versions_16(V) :-
    atom_codes(Z, "0000000000000000000000000000000000000000000000000000000000000000"), atom_concat('sha256:', Z, E0),
    atom_string(E0, E),
    V = _{ moteur: "1.1.0", noyau: "0.4", regles: "sha256:ab", base: "iconclass x", k: "k-04", analyseur: "udpipe 1.4",
           reglages: _{refonte: false, genre_par_defaut: "inconnu", surete: [], budget: 300000, delai_ms: 30000, garde_ms: 65000,
                       delai_doux: "noyau"},
           k_mode: _{mode: "attestees_seules", options: [], usage: "normal"}, langues: _{texte: "fr", requete: "fr"},
           marqueurs_recit: _{version: 1, empreinte: E} }.

% versions(+Second, +Rangs) : Second = absent | valeur ; Rangs = sans | nul | chaine
versions_de(Second, Rangs, V) :-
    versions_16(V0), put_dict(k_rangs, V0, "publies", V1),
    ( Second == absent -> V2 = V1 ; put_dict(second_rang, V1, Second, V2) ),
    rangs_de_versions(Rangs, V2, V).
rangs_de_versions(sans, V, V).
rangs_de_versions(nul, V0, V) :- put_dict(rangs, V0, _{passe_1: "k-a", passe_2: null, necessaires_interrompues_rang_2: 0}, V).
rangs_de_versions(chaine, V0, V) :- put_dict(rangs, V0, _{passe_1: "k-a", passe_2: "k-b", necessaires_interrompues_rang_2: 0}, V).

document(P, Versions, Codes,
    _{ protocole: P, document: "d1", raisonneur: "noyau-0.4", qualification: "noyau 0.4, non qualifié pour la production ; aucune famille justifiée",
       versions: Versions, complet: true, codes: Codes, ecartes: [], diagnostic: null,
       couts_ms: _{lecture: 1, compilation: 1, indexation: 1, raisonnement: 1, verification: 1},
       interruption: null, erreur: null, complet_diagnostic: true, interruption_diagnostique: null,
       lecture: _{genre: "description", ancrage: "par_construction", strict: false, marqueurs_sans_portee: 0} }).

doc18(Second, Rangs, Sortes, D) :- versions_de(Second, Rangs, V), codes_de(Sortes, Cs), document("1.8", V, Cs, D).
doc17(Rangs, Sortes, D) :- versions_de(absent, Rangs, V), codes_de(Sortes, Cs), document("1.7", V, Cs, D).

accepte(D) :- valider_sortie(D, Es), sans_erreur(Es).
% au plus cinq erreurs écrites ; l'assertion porte sur leur nombre
sans_erreur(Es) :-
    length(Es, N), ( N =:= 0 -> true ; premieres(Es, P), format(user_error, "refus inattendu (~d erreurs) : ~q~n", [N, P]) ),
    assertion(N == 0).
premieres(Es, P) :- length(Es, N), K is min(N, 5), length(P, K), append(P, _, Es).
% refusé, avec une erreur sur versions ou sur les codes selon le Prefixe du chemin
sous_chemin(Es, Prefixe) :- member(erreur(Ch, _), Es), format(atom(A), "~w", [Ch]), sub_atom(A, 0, _, _, Prefixe), !.
refuse(D, Prefixe) :-
    valider_sortie(D, Es), assertion(Es \== []),
    ( Es == [] -> true ; sous_chemin(Es, Prefixe) -> true
    ; premieres(Es, P), format(user_error, "erreurs hors du chemin ~w : ~q~n", [Prefixe, P]), assertion(chemin_attendu) ).
chemin_attendu :- fail.

valeurs(["non_calcule", "passage_unique", "sans_objet", "calcule", "interrompu"]).
% M2 : les combinaisons conformes de (valeur, versions.rangs) pour des codes de rang 1
forme_conforme("non_calcule", sans).
forme_conforme("non_calcule", nul).
forme_conforme("passage_unique", sans).
forme_conforme("sans_objet", sans).
forme_conforme("calcule", chaine).
forme_conforme("interrompu", chaine).

% l'état du document (9 ter, R1)
etat_du_document(complet, D, D).
etat_du_document(interrompu, D0, D) :- interrompue(D0, D).
etat_du_document(incomplet, D0, D) :- put_dict(_{complet: false, ecartes: null}, D0, D).   % interruption et erreur nulles
etat_du_document(en_erreur, D0, D) :- en_erreur(D0, D).

% ------------------------------------------------------------------------------------------------------------------
:- begin_tests(modes_validateur).

test(la_commande_ecrit_la_1_11) :- version_protocole(V), assertion(V == "1.11").
test(versions_acceptees) :-
    versions_protocole(Vs), assertion(Vs == ["1.0", "1.1", "1.2", "1.3", "1.4", "1.5", "1.6", "1.7", "1.8", "1.9", "1.10", "1.11"]).

% positif : chaque forme conforme, avec et sans code
test(forme_conforme_acceptee, [forall(( forme_conforme(V, R), member(S, [[], [r1], [r1, nu1]]) ))]) :-
    doc18(V, R, S, D), accepte(D).

% positif : le second rang est admis en passage unique et dans une fusion avec passe 2
test(rang_2_admis_en_passage_unique, [forall(member(S, [[r2], [r1, r2], [mixte], [r2_rejetee]]))]) :-
    doc18("passage_unique", sans, S, D), accepte(D).
test(rang_2_admis_dans_une_fusion_calculee, [forall(member(S, [[r2], [r1, r2], [mixte], [r2_rejetee], [r2_nu], [r1, r2_nu]]))]) :-
    doc18("calcule", chaine, S, D), accepte(D).

test(rang_2_nu_refuse_dans_un_document_interrompu) :-
    doc18("calcule", chaine, [r2_nu], T), accepte(T),
    doc18("interrompu", chaine, [r2_nu], D), refuse(D, '').

% champ absent
test(champ_absent_refuse, [forall(member(R, [sans, nul, chaine]))]) :- doc18(absent, R, [r1], D), refuse(D, 'versions').
test(champ_absent_refuse_document_sans_code) :- doc18(absent, sans, [], D), refuse(D, 'versions').

% hors du domaine
test(valeur_hors_ensemble_refusee,
     [forall(( member(V, ["", "inconnu", "Non_calcule", "calculé", "calcule ", "non calcule", "publies", null, true, 1,
                          ["calcule"]]),
               member(R, [sans, chaine]) ))]) :-
    doc18(V, R, [r1], D), refuse(D, 'versions').

% "calcule" <=> versions.rangs avec passe_2 non nulle
test(calcule_sans_versions_rangs_refuse, [forall(member(S, [[], [r1], [r2]]))]) :-
    doc18("calcule", sans, S, D), refuse(D, 'versions').
test(calcule_avec_passe_2_nulle_refuse, [forall(member(S, [[], [r1]]))]) :-
    doc18("calcule", nul, S, D), refuse(D, 'versions').
test(passe_2_non_nulle_sans_calcule_refusee,
     [forall(( member(V, ["non_calcule", "passage_unique", "sans_objet"]), member(S, [[], [r1]]) ))]) :-
    doc18(V, chaine, S, D), refuse(D, 'versions').
% limite : "passage_unique" et "sans_objet" vont sans versions.rangs, même à passe_2 nulle
test(passage_unique_et_sans_objet_refusent_versions_rangs, [forall(member(V, ["passage_unique", "sans_objet"]))]) :-
    doc18(V, nul, [r1], D), refuse(D, 'versions').

% 9 bis : "interrompu" n'est admis que dans un document fusionné avec passe_2 non nulle (positif : forme_conforme)
test(interrompu_hors_fusion_a_deux_passes_refuse, [forall(( member(R, [sans, nul]), member(S, [[], [r1], [r1, nu1]]) ))]) :-
    doc18("interrompu", chaine, S, T), accepte(T),
    doc18("interrompu", R, S, D), refuse(D, 'versions').
% limite : un document sans rang 2 n'est pas forcément interrompu lui-même (l'autre passe a pu l'être)
test(interrompu_sur_un_document_interrompu_admis) :-
    doc18("interrompu", chaine, [r1], D0),
    put_dict(_{complet: false, ecartes: null, interruption: _{cause: "delai", phase: "satisfaction"}}, D0, D), accepte(D).

% 9 ter, R1 : "calcule" exige interruption et erreur nulles et complet vrai. Témoin : le même document déclaré "interrompu"
% est accepté, le refus tient donc à la seule valeur "calcule".
test(calcule_sur_un_document_non_complet_refuse,
     [forall(( member(E, [interrompu, en_erreur]), member(S, [[], [r1], [r1, nu1]]) ))]) :-
    doc18("calcule", chaine, S, C), accepte(C),
    doc18("interrompu", chaine, S, T0), etat_du_document(E, T0, T), accepte(T),
    doc18("calcule", chaine, S, D0), etat_du_document(E, D0, D), refuse(D, '').
% avec du second rang : témoin, le même document complet
test(calcule_avec_rang_2_sur_un_document_non_complet_refuse,
     [forall(member(S, [[r2], [r1, mixte], [r2_nu]]))]) :-
    doc18("calcule", chaine, S, T), accepte(T),
    interrompue(T, D), refuse(D, '').
% `complet` faux sans interruption ni erreur : un tel document est déjà refusé quelle que soit la valeur (un document
% incomplet dit pourquoi, INTEGRATION_NOYAU) ; il n'y a donc pas de témoin accepté pour ce seul membre de R1
test(complet_faux_sans_interruption_ni_erreur_refuse,
     [forall(( member(V-R, ["calcule"-chaine, "interrompu"-chaine, "non_calcule"-nul]), member(S, [[], [r1]]) ))]) :-
    doc18(V, R, S, T), accepte(T),
    etat_du_document(incomplet, T, D), refuse(D, '').
% limite : R1 ne porte pas sur le calcul diagnostique ; complet, sans interruption ni erreur, il reste "calcule"
test(calcule_avec_diagnostic_interrompu_admis, [forall(member(S, [[], [r1], [r2]]))]) :-
    doc18("calcule", chaine, S, D0),
    I = _{complet_diagnostic: false, interruption_diagnostique: _{cause: "delai", necessaires_interrompues: 1}},
    doc18("passage_unique", sans, S, T0), put_dict(I, T0, T), accepte(T),
    put_dict(I, D0, D), accepte(D).

% "non_calcule", "sans_objet" et "interrompu" : aucun code ni aucune preuve de rang 2 (témoin : le même en passage unique)
test(rang_2_refuse_sans_second_rang,
     [forall(( member(V-R, ["non_calcule"-sans, "non_calcule"-nul, "sans_objet"-sans, "interrompu"-chaine]),
               member(S, [[r2], [r1, r2], [mixte], [r1, mixte], [r2_rejetee]]) ))]) :-
    doc18("passage_unique", sans, S, T), accepte(T),
    doc18(V, R, S, D), refuse(D, '').

% une preuve d'avant interruption est une preuve : même règle
avec_preuves_avant_interruption(Rang, D0, D) :-
    preuve([], "non_verifie"-Rang, P),
    put_dict(_{complet: false, ecartes: null, interruption: _{cause: "delai", phase: "satisfaction"},
               diagnostic: _{sans_suffisante: null, preuves_avant_interruption:
                   [ _{notation: "9Z", mention: "calcul incomplet : d'autres solutions, peut-être sans hypothèse, n'ont pas été cherchées",
                       preuves: [P]} ]}}, D0, D).
sans_rang_2("non_calcule", sans).
sans_rang_2("sans_objet", sans).
sans_rang_2("interrompu", chaine).
test(preuve_de_rang_1_avant_interruption_admise, [forall(sans_rang_2(V, R))]) :-
    doc18(V, R, [r1], D0), avec_preuves_avant_interruption(1, D0, D), accepte(D).
test(preuve_de_rang_2_avant_interruption_refusee, [forall(sans_rang_2(V, R))]) :-
    doc18("passage_unique", sans, [r1], T0), avec_preuves_avant_interruption(2, T0, T), accepte(T),
    doc18(V, R, [r1], D0), avec_preuves_avant_interruption(2, D0, D), refuse(D, '').

% la 1.8 est la 1.7 plus le champ : les règles 1.7 valent toujours
test(regle_1_7_usage_rang_obligatoire) :-
    doc18("non_calcule", sans, [r1], D0), D0.codes = [C0], get_dict(usage, C0, U0), del_dict(rang, U0, _, U),
    put_dict(usage, C0, U, C), put_dict(codes, D0, [C], D), refuse(D, 'codes/1/').
test(regle_1_7_k_rangs_obligatoire) :-
    doc18("non_calcule", sans, [r1], D0), get_dict(versions, D0, V0), del_dict(k_rangs, V0, _, V),
    put_dict(versions, D0, V, D), refuse(D, 'versions').
test(regle_1_7_rang_2_sans_acceptee_refuse_en_passage_unique) :-
    doc18("passage_unique", sans, [r2_nu], D), refuse(D, 'codes/1/').

% 1.0 à 1.7 inchangées : la 1.7 valide reste valide ; le champ y est refusé (schéma fermé)
test(ligne_1_7_valide_reste_valide,
     [forall(member(R-S, [sans-[], sans-[r1], sans-[r2], sans-[r1, mixte], nul-[r1], chaine-[r1, r2, r2_nu]]))]) :-
    doc17(R, S, D), accepte(D).
test(champ_refuse_en_1_7, [forall(( valeurs(Vs), member(V, Vs), member(R, [sans, nul, chaine]) ))]) :-
    doc17(R, [r1], T), accepte(T),
    get_dict(versions, T, V0), put_dict(second_rang, V0, V, V1), put_dict(versions, T, V1, D), refuse(D, 'versions').

code_16_de(C0, C) :-
    get_dict(usage, C0, U0), del_dict(rang, U0, _, U), put_dict(usage, C0, U, C1),
    get_dict(satisfaction, C1, S0), get_dict(preuves, S0, Ps0), maplist([P0, P]>>del_dict(rang, P0, _, P), Ps0, Ps),
    put_dict(preuves, S0, Ps, S), put_dict(satisfaction, C1, S, C).
doc16(D) :-
    versions_16(V), codes_de([r1], Cs0), maplist(code_16_de, Cs0, Cs), document("1.6", V, Cs, D).
test(champ_refuse_en_1_6, [forall(( valeurs(Vs), member(V, Vs) ))]) :-
    doc16(T), accepte(T),
    get_dict(versions, T, V0), put_dict(second_rang, V0, V, V1), put_dict(versions, T, V1, D), refuse(D, 'versions').
% 1.0 à 1.5 : formes plus anciennes ; contrôle par différence : le champ ajoute une erreur qui le nomme
nomme_second_rang(E) :- format(string(S), "~q", [E]), contient(S, "second_rang").
test(champ_refuse_de_la_1_0_a_la_1_5, [forall(member(P, ["1.0", "1.1", "1.2", "1.3", "1.4", "1.5"]))]) :-
    versions_16(V0), put_dict(second_rang, V0, "non_calcule", V1),
    document(P, V0, [], T), document(P, V1, [], D),
    valider_sortie(T, E0), valider_sortie(D, E1),
    assertion(\+ ( member(E, E0), nomme_second_rang(E) )),
    assertion(( member(E, E1), nomme_second_rang(E) )).

:- end_tests(modes_validateur).

% ------------------------------------------------------------------------------------------------------------------
% M2 sur des combinaisons tirées au hasard ; l'oracle est écrit d'après M2 (précisée par 9 bis et 9 ter R1), C1 et R2
:- begin_tests(modes_validateur_generatif).

test(le_validateur_suit_m2) :-
    graine(G), set_random(seed(G)), nombre_de_cas(N),
    numlist(1, N, Is), maplist(un_cas(G), Is, Obs),
    % le tirage n'est pas vide de sens : chaque valeur a été acceptée au moins une fois, et il y a des refus
    ( N >= 1000
    ->  forall(( valeurs(Vs), member(V, Vs) ), assertion(memberchk(accepte-V, Obs))),
        assertion(memberchk(refuse-_, Obs)),
        % R1 a été exercée : un refus qui ne tient qu'à l'état du document
        assertion(memberchk(refuse_r1-"calcule", Obs))
    ; true ).

un_cas(G, I, Obs-Second) :-
    un_de(["1.8", "1.8", "1.8", "1.7"], P),
    un_de([absent, "non_calcule", "passage_unique", "sans_objet", "calcule", "interrompu", "autre", null], Second),
    un_de([sans, sans, nul, chaine, chaine], Rangs),
    random_between(0, 3, Nc), length(Sortes, Nc),
    un_de([[r1, nu1], [r1, nu1, r2, mixte, r2_rejetee, r2_nu]], Palette),
    maplist(un_de(Palette), Sortes),
    un_de([complet, complet, complet, interrompu, incomplet, en_erreur], Etat),
    % un document en erreur n'a aucun code
    ( Etat == en_erreur -> Effectives = [] ; Effectives = Sortes ),
    attendu(P, Second, Rangs, Effectives, Etat, Att),
    versions_de(Second, Rangs, V), codes_de(Sortes, Cs), document(P, V, Cs, D0), etat_du_document(Etat, D0, D),
    valider_sortie(D, Es), ( Es == [] -> Vu = accepte ; Vu = refuse ),
    ( Att == refuse_r1 -> Voulu = refuse, Obs = refuse_r1 ; Voulu = Att, Obs = Vu ),
    ( Voulu == Vu -> true ; echec_du_cas(G, I, cas(P, second(Second), rangs(Rangs), Effectives, etat(Etat), attendu(Att), Es)) ).

attendu(P, Second, Rangs, Sortes, Etat, Att) :-
    (   ( Etat == incomplet ; \+ conforme(P, Second, Rangs, Sortes) ) -> Att = refuse
    ;   Second == "calcule", Etat \== complet -> Att = refuse_r1
    ;   Att = accepte ).
% 1.7 : pas de champ ; un rang 2 sans preuve acceptée n'est admis que dans un document fusionné (versions.rangs)
conforme("1.7", absent, Rangs, Sortes) :- ( memberchk(r2_nu, Sortes) -> Rangs \== sans ; true ).
conforme("1.8", Second, Rangs, Sortes) :-
    valeurs(Vs), memberchk(Second, Vs),
    ( memberchk(Second, ["calcule", "interrompu"]) -> Rangs == chaine
    ; Second == "non_calcule" -> memberchk(Rangs, [sans, nul])
    ; Rangs == sans ),
    ( memberchk(Second, ["non_calcule", "sans_objet", "interrompu"]) -> \+ ( member(S, Sortes), porte_du_rang_2(S) ) ; true ),
    ( memberchk(r2_nu, Sortes) -> Rangs \== sans ; true ).

:- end_tests(modes_validateur_generatif).

% ------------------------------------------------------------------------------------------------------------------
% La fusion (M3) : des sorties JSONL jouettes et des manifestes jouets, un processus par cas

manifeste(P, T, H) :-
    ( P == 1 -> R2 = cache ; R2 = visible_marque ),
    Corps = [ version_specification('0.3'), mode(attestees_seules), usage(normal),
              k_nomme(k_essai, [], [], [], p, attestees_seules),
              regle_pivot_dbnary(pivot_sens_a_sens_0_2), pivot_rang_2(R2), comptes(essai, P) ],
    empreinte_terme(Corps, H), append(Corps, [empreinte_k(H)], T).

% ligne(+Passe, +Second, +Id, +Sortes, -Doc) : la ligne 1.8 d'une passe
ligne(P, Second, Id, Sortes, D) :-
    manifeste(P, _, H), version_k_texte(H, K),
    versions_de(Second, sans, V0), put_dict(k, V0, K, V),
    codes_de(Sortes, Cs), document("1.8", V, Cs, D0), put_dict(document, D0, Id, D).
% passe 2 : 1A (présent en passe 1, ignoré) puis deux codes nouveaux de rang 2
ligne2(Second, Id, D) :-
    ligne(2, Second, Id, [r1], D0), sorte(r2, "3C", C), sorte(r2, "4D", E), D0.codes = [A],
    put_dict(codes, D0, [C, A, E], D).
ligne1(Second, Id, D) :- ligne(1, Second, Id, [r1, nu1], D).

interrompue(D0, D) :- put_dict(_{complet: false, ecartes: null, interruption: _{cause: "delai", phase: "satisfaction"}}, D0, D).
en_erreur(D0, D) :-
    del_dict(lecture, D0, _, D1),
    put_dict(_{complet: false, complet_diagnostic: false, codes: [], ecartes: null,
               erreur: _{code: "delai_depasse", champ: null, message: "délai dépassé"}}, D1, D).

ecrire_jsonl(F, Ds) :-
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]),
                       forall(member(D, Ds), ( json_write_dict(O, D, [width(0)]), nl(O) )), close(O)).
lire_jsonl(F, Ds) :-
    read_file_to_string(F, T, [encoding(utf8)]),
    split_string(T, "\n", "", L0), exclude(==(""), L0, L),
    maplist([S, D]>>atom_json_dict(S, D, []), L, Ds).
ecrire_manifeste(Dir, P) :-
    make_directory(Dir), manifeste(P, T, _), directory_file_path(Dir, 'manifeste.pl', F),
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]),
                       forall(member(X, T), format(O, "~q.~n", [X])), close(O)).

avec_dossier(Dossier, Goal) :-
    setup_call_cleanup(( tmp_file(rangs_modes, Dossier), make_directory(Dossier) ), Goal,
                       delete_directory_and_contents(Dossier)).

lancer_outil(Args, Code, Err) :-
    sous_racine('outils/sortie/fusion_rangs.pl', Outil), current_prolog_flag(executable, Swipl),
    process_create(Swipl, [Outil|Args], [stdin(null), stdout(null), stderr(pipe(S)), process(Pid), environment(['LANG'='C.UTF-8'])]),
    call_cleanup(( set_stream(S, encoding(utf8)), read_string(S, _, Err) ), close(S)),
    process_wait(Pid, Statut), ( Statut = exit(Code) -> true ; Code = Statut ).

% fusion(+Lignes1, +Lignes2OuAucune, -ok(Docs) | refus(Code, Err, SortiePresente))
fusion(Ds1, Ds2, Res) :- fusion(Ds1, Ds2, 1-2, Res).
fusion(Ds1, Ds2, M1-M2, Res) :- avec_dossier(Dos, fusion_dans(Dos, Ds1, Ds2, M1-M2, Res)).
fusion_dans(Dos, Ds1, Ds2, M1-M2, Res) :-
    directory_file_path(Dos, 's1.jsonl', F1), directory_file_path(Dos, 's2.jsonl', F2),
    directory_file_path(Dos, k1, K1), directory_file_path(Dos, k2, K2),
    directory_file_path(Dos, 'f.jsonl', F), directory_file_path(Dos, 'r.json', R),
    ecrire_jsonl(F1, Ds1), ecrire_manifeste(K1, M1),
    ( Ds2 == aucune -> A2 = [] ; ecrire_jsonl(F2, Ds2), ecrire_manifeste(K2, M2), A2 = ['--passe2', F2, '--k2', K2] ),
    append([['--passe1', F1, '--k1', K1], A2, ['--sortie', F, '--rapport', R]], Args),
    lancer_outil(Args, Code, Err),
    (   Code == 0 -> lire_jsonl(F, Fs), Res = ok(Fs)
    ;   ( exists_file(F) -> Presente = true ; Presente = false ), Res = refus(Code, Err, Presente) ).

fusion_ok(Ds1, Ds2, Fs) :-
    fusion(Ds1, Ds2, Res),
    ( Res = ok(Fs) -> true ; format(user_error, "fusion refusée : ~q~n", [Res]), assertion(Res = ok(_)), fail ).

erreur_de_fusion(Err, E) :-
    once(sub_string(Err, B, L, _, "fusion_rangs : ")), D is B + L, sub_string(Err, D, _, 0, R),
    split_string(R, "\n", "", [Ligne|_]), term_string(E, Ligne).

% refus : code 1, aucune sortie, l'erreur nommée Attendu
refus(Ds1, Ds2, Attendu) :-
    fusion(Ds1, Ds2, Res),
    assertion(Res = refus(1, _, false)),
    (   Res = refus(_, Err, _)
    ->  (   erreur_de_fusion(Err, E), subsumes_term(Attendu, E) -> true
        ;   format(user_error, "erreur attendue : ~q~nobservée : ~w~n", [Attendu, Err]), assertion(erreur_nommee) )
    ;   true ).
erreur_nommee :- fail.

conforme_doc(D) :- valider_sortie(D, Es), sans_erreur(Es).
notation_rang(C, N-R) :- get_dict(notation, C, N), get_dict(usage, C, U), get_dict(rang, U, R).
rangs_de_doc(D, Rs) :- maplist(notation_rang, D.codes, Rs).

% M3 : l'erreur pour un mode inattendu (nom relevé à l'exécution de l'outil) ; la passe, la valeur lue et la valeur attendue par M3
erreur_de_mode(Passe, Valeur, second_rang_inattendu(Passe, _, second_rang(Valeur), attendu(A))) :- mode_attendu(Passe, A).
mode_attendu(passe_1, "non_calcule").
mode_attendu(passe_2, "passage_unique").

alterer(aucune, D, D).
alterer(interrompue, D0, D) :- interrompue(D0, D).
alterer(en_erreur, D0, D) :- en_erreur(D0, D).

:- begin_tests(modes_fusion).

% témoin : les lignes jouettes sont conformes au validateur
test(temoin_lignes_conformes, [forall(member(V1-V2, ["non_calcule"-"passage_unique"]))]) :-
    ligne1(V1, "d1", A), ligne2(V2, "d1", B), conforme_doc(A), conforme_doc(B).

% positif : "calcule" avec passe 2
test(avec_passe_2_calcule) :-
    ligne1("non_calcule", "d1", A1), ligne1("non_calcule", "d2", A2),
    ligne2("passage_unique", "d1", B1), ligne2("passage_unique", "d2", B2),
    fusion_ok([A1, A2], [B1, B2], Fs), assertion(length(Fs, 2)),
    manifeste(2, _, H2), version_k_texte(H2, K2),
    forall(member(F, Fs),
           ( assertion(F.protocole == "1.8"), assertion(F.versions.second_rang == "calcule"),
             assertion(F.versions.rangs.passe_2 == K2),
             rangs_de_doc(F, Rs), assertion(Rs == ["1A"-1, "2B"-1, "3C"-2, "4D"-2]), conforme_doc(F) )).

% positif : "non_calcule" sans passe 2, passe_2 nulle, tous les codes de rang 1
test(sans_passe_2_non_calcule) :-
    ligne1("non_calcule", "d1", A), fusion_ok([A], aucune, [F]),
    assertion(F.protocole == "1.8"), assertion(F.versions.second_rang == "non_calcule"),
    assertion(F.versions.rangs.passe_2 == null),
    rangs_de_doc(F, Rs), assertion(Rs == ["1A"-1, "2B"-1]), conforme_doc(F).

% limites : document sans code ; passe 2 sans code nouveau ("calcule" même sans rang 2)
test(documents_sans_code_nouveau) :-
    ligne(1, "non_calcule", "d1", [], A1), ligne(2, "passage_unique", "d1", [], B1),
    ligne1("non_calcule", "d2", A2), ligne(2, "passage_unique", "d2", [r1], B2),
    fusion_ok([A1, A2], [B1, B2], [F1, F2]),
    assertion(F1.codes == []), assertion(F1.versions.second_rang == "calcule"), conforme_doc(F1),
    rangs_de_doc(F2, Rs), assertion(Rs == ["1A"-1, "2B"-1]),
    assertion(F2.versions.second_rang == "calcule"), conforme_doc(F2).

% 9 bis : le document interrompu ou en erreur dans une passe reçoit "interrompu" et aucun rang 2 ; témoin : le document complet
% de la même fusion reçoit "calcule" et son rang 2
aucun_rang_2(F) :-
    forall(member(C, F.codes),
           ( assertion(C.usage.rang == 1), forall(member(P, C.satisfaction.preuves), assertion(P.rang == 1)) )),
    ( get_dict(diagnostic, F, Diag), is_dict(Diag), get_dict(preuves_avant_interruption, Diag, L)
    ->  forall(( member(E, L), member(P, E.preuves) ), assertion(P.rang == 1))
    ; true ).

test(document_sans_rang_2_interrompu_temoin_calcule,
     [forall(( member(A1-A2, [interrompue-aucune, aucune-interrompue, en_erreur-aucune, aucune-en_erreur,
                              interrompue-interrompue, en_erreur-interrompue]),
               member(Ordre, [fautif_en_premier, temoin_en_premier]) ))]) :-
    ligne1("non_calcule", "d1", X0), ligne2("passage_unique", "d1", Y0), alterer(A1, X0, X), alterer(A2, Y0, Y),
    ligne1("non_calcule", "d2", T1), ligne2("passage_unique", "d2", T2),
    maplist(conforme_doc, [X, Y, T1, T2]),
    ( Ordre == fautif_en_premier -> S1 = [X, T1], S2 = [Y, T2] ; S1 = [T1, X], S2 = [T2, Y] ),
    fusion_ok(S1, S2, Fs),
    assertion(length(Fs, 2)),
    once(( member(F, Fs), F.document == "d1" )), once(( member(T, Fs), T.document == "d2" )),
    assertion(F.versions.second_rang == "interrompu"), aucun_rang_2(F), conforme_doc(F),
    assertion(T.versions.second_rang == "calcule"),
    rangs_de_doc(T, Rs), assertion(Rs == ["1A"-1, "2B"-1, "3C"-2, "4D"-2]), conforme_doc(T).

% limite : sans passe 2, un document interrompu ou en erreur reste "non_calcule" ("interrompu" exige une passe 2)
test(sans_passe_2_un_document_interrompu_reste_non_calcule, [forall(member(A, [interrompue, en_erreur]))]) :-
    ligne1("non_calcule", "d1", X0), alterer(A, X0, X), conforme_doc(X),
    fusion_ok([X], aucune, [F]), assertion(F.versions.second_rang == "non_calcule"), aucun_rang_2(F), conforme_doc(F).

% négatifs : la passe 1 est "non_calcule" (le témoin avec "non_calcule" est accepté)
test(passe_1_d_un_autre_mode_refusee,
     [forall(( member(V, ["passage_unique", "sans_objet"]), member(Avec, [oui, non]) ))]) :-
    ligne1("non_calcule", "d1", T), ligne2("passage_unique", "d1", B),
    ( Avec == oui -> S2 = [B] ; S2 = aucune ),
    fusion_ok([T], S2, _),
    ligne1(V, "d1", A), conforme_doc(A), erreur_de_mode(passe_1, V, E), refus([A], S2, E).

test(passe_2_d_un_autre_mode_refusee, [forall(member(V, ["non_calcule", "sans_objet"]))]) :-
    ligne1("non_calcule", "d1", A), ligne(2, "passage_unique", "d1", [r1], T), fusion_ok([A], [T], _),
    ligne(2, V, "d1", [r1], B), conforme_doc(B), erreur_de_mode(passe_2, V, E), refus([A], [B], E).

% limites : la ligne fautive est la seconde ; la ligne fautive est interrompue
test(mode_fautif_au_second_document, [forall(member(Passe, [1, 2]))]) :-
    ligne1("non_calcule", "d1", A1), ligne2("passage_unique", "d1", B1),
    (   Passe == 1
    ->  ligne1("passage_unique", "d2", A2), ligne2("passage_unique", "d2", B2), erreur_de_mode(passe_1, "passage_unique", E)
    ;   ligne1("non_calcule", "d2", A2), ligne(2, "non_calcule", "d2", [r1], B2), erreur_de_mode(passe_2, "non_calcule", E) ),
    refus([A1, A2], [B1, B2], E).
test(mode_fautif_sur_un_document_interrompu) :-
    ligne1("non_calcule", "d1", A), ligne(2, "non_calcule", "d1", [r1], B0), interrompue(B0, B), conforme_doc(B),
    erreur_de_mode(passe_2, "non_calcule", E), refus([A], [B], E).

% les entrées sont en 1.8
ligne_1_7(P, Id, D) :-
    ligne(P, absent, Id, [r1], D0), put_dict(protocole, D0, "1.7", D).
test(entree_1_7_refusee, [forall(member(Passe, [1, 2, seule]))]) :-
    ligne1("non_calcule", "d1", A), ligne(2, "passage_unique", "d1", [r1], B),
    (   Passe == 1 -> ligne_1_7(1, "d1", X), conforme_doc(X), S1 = [X], S2 = [B], NP = passe_1
    ;   Passe == 2 -> ligne_1_7(2, "d1", X), conforme_doc(X), S1 = [A], S2 = [X], NP = passe_2
    ;   ligne_1_7(1, "d1", X), conforme_doc(X), S1 = [X], S2 = aucune, NP = passe_1 ),
    refus(S1, S2, ligne_hors_protocole_1_8_du_noyau(NP, 1)).
% une ligne 1.8 sans le champ n'est pas conforme : refusée, jamais prise pour "non_calcule" par défaut
test(entree_sans_le_champ_refusee, [forall(member(Passe, [1, 2]))]) :-
    ligne1("non_calcule", "d1", A), ligne(2, "passage_unique", "d1", [r1], B),
    (   Passe == 1 -> ligne1(absent, "d1", X), S1 = [X], S2 = [B], NP = passe_1
    ;   ligne(2, absent, "d1", [r1], X), S1 = [A], S2 = [X], NP = passe_2 ),
    refus(S1, S2, ligne_non_conforme(NP, 1, _)).

% un document déjà fusionné ("calcule") n'est pas une entrée
test(sortie_de_fusion_refusee_en_entree, [forall(( member(Passe, [1, 2]), member(Alt, [aucune, interrompue]) ))]) :-
    ligne1("non_calcule", "d1", A), ligne2("passage_unique", "d1", B), alterer(Alt, B, BA),
    fusion_ok([A], [BA], [F]),
    ( Passe == 1 -> S1 = [F], S2 = [B], NP = passe_1 ; S1 = [A], S2 = [F], NP = passe_2 ),
    refus(S1, S2, passe_deja_fusionnee(NP, 1)).

% « tous les contrôles des révisions 6 à 8 restent » : deux d'entre eux, sur des lignes 1.8
test(manifestes_inverses_toujours_refuses) :-
    ligne1("non_calcule", "d1", A), ligne2("passage_unique", "d1", B),
    fusion([A], [B], 2-1, Res), assertion(Res = refus(1, _, false)),
    ( Res = refus(_, Err, _), erreur_de_fusion(Err, E) -> assertion(subsumes_term(manifeste_inattendu(passe_1, _, _, _), E))
    ; assertion(erreur_nommee) ).
test(code_nouveau_de_rang_1_toujours_refuse) :-
    ligne1("non_calcule", "d1", A), ligne(2, "passage_unique", "d1", [r1], B0), sorte(r1, "7G", C), put_dict(codes, B0, [C], B),
    conforme_doc(B), refus([A], [B], code_absent_de_la_passe_1_sans_usage_rang_2("d1", "7G", _)).

:- end_tests(modes_fusion).

:- begin_tests(modes_fusion_generative).

% les modes et l'état (complet, interrompu, en erreur) de chaque document dans chaque passe, tirés au hasard. Accepté ssi passe 1
% "non_calcule" et, si elle existe, passe 2 "passage_unique" ; alors, par document : "interrompu" sans rang 2 s'il n'est pas
% complet dans les deux passes, sinon "calcule" avec son rang 2 ; "non_calcule" sans passe 2
test(la_fusion_suit_m3) :-
    graine(G), set_random(seed(G)), nombre_de_cas(N0), N is max(80, N0 // 25),
    numlist(1, N, Is), maplist(un_cas_de_fusion(G), Is, Obs),
    ( N >= 80
    ->  assertion(memberchk(accepte(_), Obs)), assertion(memberchk(refuse, Obs)),
        % au moins une fusion mêle un document "interrompu" et un témoin "calcule"
        assertion(( member(accepte(Vs), Obs), memberchk("interrompu", Vs), memberchk("calcule", Vs) ))
    ; true ).

un_cas_de_fusion(G, I, Obs) :-
    random_between(1, 3, Nd), numlist(1, Nd, Js),
    un_de([oui, oui, non], Avec),
    maplist(paire_au_hasard, Js, Paires), maplist([p(A0, _, _, _, _), A0]>>true, Paires, As),
    maplist([p(_, B0, _, _, _), B0]>>true, Paires, Bs),
    maplist([p(_, _, X0, _, _), X0]>>true, Paires, M1s), maplist([p(_, _, _, Y0, _), Y0]>>true, Paires, M2s),
    maplist([p(_, _, _, _, E0), E0]>>true, Paires, Etats),
    ( Avec == oui -> S2 = Bs ; S2 = aucune ),
    (   forall(member(M, M1s), M == "non_calcule"), ( Avec == non -> true ; forall(member(M, M2s), M == "passage_unique") )
    ->  maplist(second_attendu(Avec), Etats, Vs), Obs = accepte(Vs) ; Obs = refuse ),
    fusion(As, S2, Res),
    (   Obs = accepte(Vs), Res = ok(Fs), length(Fs, Nd), maplist(doc_attendu, Vs, Fs)
    ->  true
    ;   Obs == refuse, Res = refus(1, Err, false), erreur_de_fusion(Err, second_rang_inattendu(_, _, _, _))
    ->  true
    ;   echec_du_cas(G, I, fusion(passe1(M1s), passe2(Avec, M2s), etats(Etats), attendu(Obs), observe(Res))) ).

second_attendu(non, _, "non_calcule").
second_attendu(oui, aucune-aucune, "calcule") :- !.
second_attendu(oui, _, "interrompu").

doc_attendu(V, F) :-
    F.protocole == "1.8", F.versions.second_rang == V, valider_sortie(F, []),
    rangs_de_doc(F, Rs), findall(R, member(_-R, Rs), L),
    ( V == "calcule" -> memberchk(2, L) ; \+ memberchk(2, L) ).

paire_au_hasard(J, p(A, B, M1, M2, E1-E2)) :-
    format(string(Id), "d~w", [J]),
    un_de(["non_calcule", "non_calcule", "non_calcule", "non_calcule", "non_calcule", "non_calcule", "non_calcule",
           "non_calcule", "passage_unique", "sans_objet"], M1),
    un_de(["passage_unique", "passage_unique", "passage_unique", "passage_unique", "passage_unique", "passage_unique",
           "passage_unique", "passage_unique", "non_calcule", "sans_objet"], M2),
    un_de([aucune, aucune, aucune, aucune, interrompue, en_erreur], E1),
    un_de([aucune, aucune, aucune, aucune, interrompue, en_erreur], E2),
    ligne1(M1, Id, A0),
    % une ligne de rang 2 n'est conforme qu'en passage unique
    ( M2 == "passage_unique" -> ligne2(M2, Id, B0) ; ligne(2, M2, Id, [r1], B0) ),
    alterer(E1, A0, A), alterer(E2, B0, B).

:- end_tests(modes_fusion_generative).

% ------------------------------------------------------------------------------------------------------------------
% M1 : la commande, de bout en bout, sur des K jouets (configuration de la CI, tests/donnees_ci)

base_complete(B) :- forall(member(F, ['requetes_index.pl', 'iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']),
                           ( directory_file_path(B, F, P), exists_file(P) )).
base_des_modes(B) :- getenv('OEDIPAMAAS_BASE_MODES', B), !.
base_des_modes(B) :- getenv('OEDIPAMAAS_BASE', B), base_complete(B), !.
base_des_modes('/mnt/project-files/base_ref_2612/base').

commande_possible :- getenv('OEDIPAMAAS_UDPIPE', _), getenv('OEDIPAMAAS_MODELES', _), base_des_modes(B), base_complete(B).
% écrit au chargement : plunit retient la sortie des conditions
annoncer_m1 :-
    (   commande_possible, base_des_modes(B)
    ->  format(user_error, "test_rangs_modes : M1 sur la base ~w~n", [B])
    ;   format(user_error, "test_rangs_modes : groupe modes_commande SAUTÉ, NON RÉUSSI (base complète, UDPipe ou modèles absents)~n", []) ).
:- annoncer_m1.

:- dynamic travail/1, base_liee/1, k_construit/2, resultat/2.

preparer_commande :-
    tmp_file(modes_commande, T), make_directory(T), assertz(travail(T)),
    base_des_modes(B), directory_file_path(T, base, L), make_directory(L),
    directory_files(B, Fs),
    forall(( member(F, Fs), \+ memberchk(F, ['.', '..']) ),
           ( directory_file_path(B, F, Src), directory_file_path(L, F, Dst), link_file(Src, Dst, symbolic) )),
    assertz(base_liee(L)).
nettoyer_commande :-
    retractall(k_construit(_, _)), retractall(resultat(_, _)), retractall(base_liee(_)),
    forall(retract(travail(T)), delete_directory_and_contents(T)).

% le jugement j_db_lion1_lion vise un couple de rang 2 sous la règle 0.2 (PIVOT_SENS_A_SENS § 3 bis) : retiré de la copie
sans_jugement_lion(S0, S) :-
    sub_string(S0, Av, _, _, "jugement(j_db_lion1_lion,"), !,
    sub_string(S0, 0, Av, _, Debut), sub_string(S0, Av, _, 0, Reste),
    sub_string(Reste, B, L, _, "[])."), !, F is B + L, sub_string(Reste, F, _, 0, Fin),
    string_concat(Debut, Fin, S).
ecrire_texte(F, S) :- setup_call_cleanup(open(F, write, W, [encoding(utf8)]), format(W, "~s", [S]), close(W)).

config_de(regle_0_1, "", false).
config_de(cache, "config(regle_pivot_dbnary, pivot_sens_a_sens_0_2).\nconfig(pivot_rang_2, cache).\n", true).
config_de(marque, "config(regle_pivot_dbnary, pivot_sens_a_sens_0_2).\nconfig(pivot_rang_2, visible_marque).\n", true).

% les quatre états de chacun des deux termes (M1 précisée par la 9 bis)
etat_regle(regle_0_1). etat_regle(regle_0_2). etat_regle(regle_absente). etat_regle(regle_inconnue).
etat_rang_2(cache). etat_rang_2(visible_marque). etat_rang_2(rang_absent). etat_rang_2(rang_inconnu).
terme_de(regle_0_1, [regle_pivot_dbnary(pivot_traduction_anglaise_0_1)]).
terme_de(regle_0_2, [regle_pivot_dbnary(pivot_sens_a_sens_0_2)]).
terme_de(regle_absente, []).
terme_de(regle_inconnue, [regle_pivot_dbnary(regle_non_prevue)]).
terme_de(cache, [pivot_rang_2(cache)]).
terme_de(visible_marque, [pivot_rang_2(visible_marque)]).
terme_de(rang_absent, []).
terme_de(rang_inconnu, [pivot_rang_2(valeur_non_prevue)]).

% l'oracle de M1 + 9 bis + 9 ter R2 : une valeur inconnue d'un des deux termes reste une erreur
attendu_m1(Regle, Rang2, erreur) :- ( Regle == regle_inconnue ; Rang2 == rang_inconnu ), !.
attendu_m1(regle_0_2, cache, "non_calcule") :- !.
attendu_m1(regle_0_2, rang_absent, "non_calcule") :- !.
attendu_m1(regle_0_2, visible_marque, "passage_unique") :- !.
attendu_m1(_, _, "sans_objet").

construire_k(Nom, D) :- k_construit(Nom, D), !.
construire_k(t(Regle, Rang2), D) :- !, k_retouche(Regle, Rang2, D).
construire_k(Nom, D) :-
    config_de(Nom, Ajout, SansLion), travail(T), racine_testee(R),
    atomic_list_concat([T, '/cfg_', Nom], C), make_directory(C),
    directory_file_path(C, 'ci.pl', Cfg), directory_file_path(C, 'jugements_ci.pl', J),
    sous_racine('oedipamaas/k/configs/ci.pl', C0), sous_racine('oedipamaas/k/configs/jugements_ci.pl', J0),
    read_file_to_string(C0, S0, [encoding(utf8)]), string_concat(S0, Ajout, S), ecrire_texte(Cfg, S),
    read_file_to_string(J0, SJ0, [encoding(utf8)]), ( SansLion == true -> sans_jugement_lion(SJ0, SJ) ; SJ = SJ0 ),
    ecrire_texte(J, SJ),
    atomic_list_concat([T, '/k_', Nom], D), sous_racine('oedipamaas/k/construire.pl', Constr),
    process_create(path(swipl), [Constr, '--config', Cfg, '--sortie', D],
                   [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
    set_stream(E, encoding(utf8)), read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
    process_wait(Pid, Statut),
    ( Statut == exit(0) -> true ; throw(error(construction_de_k(Nom, Statut, Err), _)) ),
    assertz(k_construit(Nom, D)).

% le K `cache` (règle 0.2) dont le manifeste est retouché puis re-scellé (k.pl inchangé) : chacun des deux termes remplacé,
% retiré (un K antérieur) ou de valeur inconnue
k_retouche(Regle, Rang2, D) :-
    construire_k(cache, D0), travail(T), atomic_list_concat([T, '/k_', Regle, '_', Rang2], D), copy_directory(D0, D),
    directory_file_path(D, 'manifeste.pl', FM),
    setup_call_cleanup(open(FM, read, I, [encoding(utf8)]), lire_termes(I, M0), close(I)),
    once(append(Corps0, [empreinte_k(_)], M0)),
    assertion(memberchk(regle_pivot_dbnary(pivot_sens_a_sens_0_2), Corps0)),
    assertion(memberchk(pivot_rang_2(cache), Corps0)),
    terme_de(Regle, TR), terme_de(Rang2, T2),
    maplist({TR, T2}/[X, Ys]>>( X = regle_pivot_dbnary(_) -> Ys = TR ; X = pivot_rang_2(_) -> Ys = T2 ; Ys = [X] ),
            Corps0, Listes),
    append(Listes, Corps),
    empreinte_terme(Corps, H), append(Corps, [empreinte_k(H)], M),
    setup_call_cleanup(open(FM, write, W, [encoding(utf8)]), forall(member(X, M), format(W, "~q.~n", [X])), close(W)),
    assertz(k_construit(t(Regle, Rang2), D)).
lire_termes(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|R], lire_termes(S, R) ).

manifeste_du_k(Nom, M) :-
    once(construire_k(Nom, D)), directory_file_path(D, 'manifeste.pl', FM),
    setup_call_cleanup(open(FM, read, I, [encoding(utf8)]), lire_termes(I, M), close(I)).

commande(Args, res(Code, Out, Err)) :-
    sous_racine('oedipamaas/socle/commande.pl', Cmd), racine_testee(R), base_liee(B),
    setup_call_cleanup(
        process_create(path(swipl), [Cmd, '--base', B|Args],
                       [stdout(pipe(O)), stderr(pipe(E)), process(Pid), cwd(R), environment(['LANG'='C.UTF-8'])]),
        ( set_stream(O, encoding(utf8)), set_stream(E, encoding(utf8)),
          read_string(O, _, Out), read_string(E, _, Err), process_wait(Pid, S) ),
        ( close(O), close(E) )),
    ( S = exit(Code) -> true ; Code = S ).

texte('Un lion couché près d\'une table.').

% sortie(+Cas, -Resultat), mémorisé
sortie(Cas, R) :- resultat(Cas, R), !.
sortie(Cas, R) :- arguments(Cas, A), texte(T), append(A, ['--texte', T], Args), commande(Args, R), assertz(resultat(Cas, R)).
arguments(k(Nom), ['--k', D, '--k-essai']) :- construire_k(Nom, D).
arguments(historique, ['--k', historique]).
arguments(sans_option_k, []).
arguments(baseline, ['--raisonneur', 'historique-t1t2']).

document_de(Cas, Doc) :-
    sortie(Cas, res(Code, Out, Err)),
    ( Code == 0 -> true ; format(user_error, "~w : code ~w~n~w~n", [Cas, Code, Err]) ),
    assertion(Code == 0),
    split_string(Out, "\n", "", [L|_]), atom_json_dict(L, Doc, []).

mode_ecrit(Cas, Attendu) :-
    document_de(Cas, D), assertion(D.protocole == "1.11"), assertion(D.erreur == null),
    ( get_dict(second_rang, D.versions, V) -> true ; V = absent ),
    assertion(V == Attendu), conforme_doc(D).

:- begin_tests(modes_commande, [condition(commande_possible), setup(preparer_commande), cleanup(nettoyer_commande)]).

% le jeu d'essai est ce qu'il prétend être
test(les_manifestes_des_k_jouets) :-
    manifeste_du_k(cache, C), manifeste_du_k(marque, M), manifeste_du_k(regle_0_1, V),
    manifeste_du_k(t(regle_0_2, rang_absent), S), manifeste_du_k(t(regle_absente, cache), R),
    assertion(memberchk(regle_pivot_dbnary(pivot_sens_a_sens_0_2), C)), assertion(memberchk(pivot_rang_2(cache), C)),
    assertion(memberchk(regle_pivot_dbnary(pivot_sens_a_sens_0_2), M)), assertion(memberchk(pivot_rang_2(visible_marque), M)),
    assertion(memberchk(regle_pivot_dbnary(pivot_traduction_anglaise_0_1), V)), assertion(memberchk(pivot_rang_2(cache), V)),
    assertion(\+ memberchk(pivot_rang_2(_), S)), assertion(\+ memberchk(regle_pivot_dbnary(_), R)).

% K construits par construire.pl
test(k_en_cache_non_calcule) :- mode_ecrit(k(cache), "non_calcule").
test(k_visible_marque_passage_unique) :- mode_ecrit(k(marque), "passage_unique").
% 9 bis : sous la règle 0.1, qui écrit aussi pivot_rang_2(cache), il n'y a pas de second rang
test(k_de_regle_0_1_qui_declare_cache_sans_objet) :- mode_ecrit(k(regle_0_1), "sans_objet").
test(k_historique_sans_objet) :- mode_ecrit(historique, "sans_objet").
test(sans_option_k_sans_objet) :- mode_ecrit(sans_option_k, "sans_objet").
test(baseline_sans_k_sans_objet) :- mode_ecrit(baseline, "sans_objet").

% 9 ter, R2 : positif (0.2 sans terme pivot_rang_2), négatif (0.1 sans terme), limite (aucun terme des deux)
test(k_0_2_sans_terme_pivot_rang_2_non_calcule) :- mode_ecrit(k(t(regle_0_2, rang_absent)), "non_calcule").
test(k_0_1_sans_terme_pivot_rang_2_sans_objet) :- mode_ecrit(k(t(regle_0_1, rang_absent)), "sans_objet").
test(k_sans_aucun_terme_de_pivot_sans_objet) :- mode_ecrit(k(t(regle_absente, rang_absent)), "sans_objet").

% les seize combinaisons des deux termes (exhaustif, sans tirage) : 0.2 sans terme pivot_rang_2 => "non_calcule" ; autre
% règle ou règle absente => "sans_objet" ; valeur inconnue => erreur, jamais un repli
test(table_des_deux_termes, [forall(( etat_regle(Regle), etat_rang_2(Rang2) ))]) :-
    attendu_m1(Regle, Rang2, Att),
    ( Att == erreur -> mode_en_erreur(Regle, Rang2) ; mode_ecrit(k(t(Regle, Rang2)), Att) ).

mode_en_erreur(Regle, Rang2) :-
    once(sortie(k(t(Regle, Rang2)), res(Code, Out, Err))),
    assertion(Code \== 0),
    assertion(\+ ( valeurs(Vs), member(V, Vs), format(string(A), "\"second_rang\":\"~w\"", [V]), contient(Out, A) )),
    % l'erreur désigne le terme ou la valeur en cause
    findall(P, cause(Regle, Rang2, P), Ps),
    (   member(P, Ps), ( contient(Err, P) ; contient(Out, P) ) -> true
    ;   format(user_error, "échec sans citer la cause ~w : ~w~n~w~n", [Ps, Out, Err]), assertion(cite_la_cause) ).
cause(regle_inconnue, _, "regle_pivot_dbnary").
cause(regle_inconnue, _, "regle_non_prevue").
cause(_, rang_inconnu, "pivot_rang_2").
cause(_, rang_inconnu, "valeur_non_prevue").
cite_la_cause :- fail.

:- end_tests(modes_commande).
