/*  Le protocole JSON/JSONL 1.0 et 1.1 et son validateur (oedipamaas/socle/protocole.pl).

    PROTOCOLE 1.1 (NOYAU 0.4, tranche 1) : le raisonneur noyau-0.4, versions.k_mode et versions.langues, les hypothèses
    {nature, contenu} aux six natures (fait, provenance, conditions pour une connaissance), les listes de la qualification
    d'un code et ses postulats, diagnostic.preuves_avant_interruption (Q3). La sortie 1.0 de noyau-0.3 reste valide : les
    fixtures 1.0 de ce fichier sont conservées telles quelles (la ligne de base) ; les fixtures 1.1 en sont dérivées plus bas.

    SPÉCIFICATION : docs/INTEGRATION_NOYAU.md (version 0.2), § 3 (le protocole, « La forme fait foi », les quatre
    dimensions, les raisons de non-établissement, les coûts par phase) et § 5 (« le validateur de schéma accepte toutes
    les sorties, et refuse des sorties mutées »). Les valeurs attendues viennent de là : la sortie conforme est écrite
    ici à la main, d'après l'exemple de § 3 ; aucune n'est tirée de la sortie du moteur.

    FORME (§ 3, « La forme fait foi ») : `statut` dans `satisfaction`, `exploitable` dans `exploitabilite`, jamais au
    niveau du code ; les preuves dans `satisfaction.preuves` ; `couts_ms` : les cinq phases du document.

    INTERFACE du validateur : protocole:valider_sortie(+Dict, -Erreurs) : [] si le document est conforme, sinon une liste
    de erreur(Champ, Message), Champ le chemin du champ en cause (par exemple 'codes/1/satisfaction/statut', les index
    de liste comptés à partir de 0). « En nommant le champ » : un test de mutation attend que Champ soit le chemin du
    champ muté (ou, quand deux champs portent une même règle de cohérence, l'un des deux, nommés dans le test).

    MUTATIONS : chacune part du document conforme (qu'un test positif vérifie accepté) et n'en change qu'une chose.
    Elles portent sur le second code, pour que le validateur ne s'arrête pas au premier.

    ENTRÉE : la commande (swipl commande.pl), lancée comme processus : une ligne fautive (id absent, nul ou objet ; ligne
    qui n'est pas du JSON ; texte absent ; langue, genre ou protocole inconnus) donne une `erreur` {code, champ, message}
    pour ce document et le lot continue ; une option inconnue donne le code 2. Le lot demande UDPipe et la base
    (OEDIPAMAAS_BASE, OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES) ; sinon il est sauté. Le code 2 n'en demande aucun.

    GÉNÉRATIF. Les mutations de champ manquant sont énumérées (pas tirées). La propriété générale « toute suppression
    d'un champ obligatoire est refusée » tire un chemin au hasard parmi eux : graine fixe (20261129), ou
    OEDIPAMAAS_GRAINE_PROTOCOLE ; un échec écrit la graine et le chemin.  */
:- use_module('../../oedipamaas/socle/protocole').
:- use_module('../../oedipamaas/socle/oedipamaas').
:- use_module('../../oedipamaas/socle/sortie_noyau').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(json)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(random)).
:- use_module(library(filesex)).
:- use_module(library(yall)).
:- encoding(utf8).

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).

% ------------------------------------------------------------------------------------------------------------------
% l'interface du validateur : le seul endroit qui la connaît

valide(Doc, Erreurs) :- protocole:valider_sortie(Doc, Erreurs).

refuse(Doc, Erreurs) :- valide(Doc, Erreurs), Erreurs \== [].

% chemin(+Liste, -Atome) : [codes, 1, satisfaction, statut] -> 'codes/2/satisfaction/statut'. Les listes de mutation de ce
% fichier comptent les index à partir de 0 (comme les dicts et nth0) ; les chemins du validateur comptent les éléments
% d'une liste à partir de 1 (§ 3, « La forme fait foi » : `codes/1` est le premier code) : décalage de 1, à un seul endroit.
base_index_des_chemins(1).
chemin(L, A) :-
    base_index_des_chemins(B), maplist(decaler(B), L, L1), atomic_list_concat(L1, '/', A).
decaler(B, X, Y) :- ( integer(X) -> Y is X + B ; Y = X ).

% nomme(+Erreurs, +Chemin) : une erreur au moins a pour Champ ce chemin (liste de clés, ou atome)
nomme(Erreurs, Chemin) :-
    ( is_list(Chemin) -> chemin(Chemin, A) ; A = Chemin ),
    member(erreur(C, _), Erreurs), format(atom(CA), "~w", [C]), CA == A, !.

% nomme_un_de(+Erreurs, +Chemins) : l'un des chemins est nommé (deux champs portent une même règle de cohérence)
nomme_un_de(Erreurs, Chemins) :- member(C, Chemins), nomme(Erreurs, C), !.

% ------------------------------------------------------------------------------------------------------------------
% le document conforme, écrit d'après l'exemple de § 3

code_etablissable(_{ notation: "25F23(LION)",
                     satisfaction: _{ statut: "etablissable",
                                      preuves: [ _{ referents: _{x: "e_1"}, belnap: "V",
                                                    derivation: _{positive: true, negative: false},
                                                    certification: _{positive: true, negative: false},
                                                    verificateur: "accepte",
                                                    hypotheses: [],
                                                    terme: "chose_decrite(e_1)" } ],
                                      necessaire: true },
                     compilation: _{statut: "compilee", raisons: []},
                     qualification: _{k: "k-1", famille_justifiee: false, connaissances_non_attestees: null, connaissances_contestees: null},
                     exploitabilite: _{exploitable: false, raison: "établissable, non établi"},
                     hypotheses: [],
                     complet: true,
                     raisons_non_etablissement:
                         [ _{code: "appui_manquant", disponible: true, detail: _{atomes: ["entite(e_1, lion)"]}},
                           _{code: "modalite", disponible: false, detail: "non fournie par le noyau 0.3"},
                           _{code: "alternative", disponible: false, detail: "non fournie par le noyau 0.3"},
                           _{code: "portee", disponible: false, detail: "non fournie par le noyau 0.3"},
                           _{code: "ambigu", disponible: false, detail: "non fournie par le noyau 0.3"} ] }).

code_conditionnel(_{ notation: "41A711",
                     satisfaction: _{ statut: "conditionnel",
                                      preuves: [ _{ referents: _{x: "e_2"}, belnap: "V",
                                                    derivation: _{positive: true, negative: false},
                                                    certification: _{positive: false, negative: false},
                                                    verificateur: "accepte",
                                                    hypotheses: [ _{nature: "sens_suppose", contenu: "table est un meuble"} ],
                                                    terme: "hypothese(e_2)" } ],
                                      necessaire: null },
                     compilation: _{statut: "compilee", raisons: []},
                     qualification: _{k: "k-1", famille_justifiee: false,
                                      connaissances_non_attestees: null, connaissances_contestees: null},
                     exploitabilite: _{exploitable: false, raison: "conditionnel"},
                     hypotheses: [ _{nature: "sens_suppose", contenu: "table est un meuble"} ],
                     complet: true,
                     raisons_non_etablissement:
                         [ _{code: "hypothese_requise", disponible: true, detail: _{hypotheses: ["sens_suppose : table est un meuble"]}},
                           _{code: "modalite", disponible: false, detail: "non fournie par le noyau 0.3"},
                           _{code: "alternative", disponible: false, detail: "non fournie par le noyau 0.3"},
                           _{code: "portee", disponible: false, detail: "non fournie par le noyau 0.3"},
                           _{code: "ambigu", disponible: false, detail: "non fournie par le noyau 0.3"} ] }).

% les quatre raisons que T1/T2 donnait et que le noyau ne fournit pas (§ 3) : toujours `disponible: false`
mes_raisons_t1t2([ _{code: "modalite", disponible: false, detail: "non fournie par le noyau 0.3"},
               _{code: "alternative", disponible: false, detail: "non fournie par le noyau 0.3"},
               _{code: "portee", disponible: false, detail: "non fournie par le noyau 0.3"},
               _{code: "ambigu", disponible: false, detail: "non fournie par le noyau 0.3"} ]).

ecart(_{notation: "25F23(LION)", portee: "substitution", referents: _{x: "e_3"}, fondements: ["fondement-1"]}).

versions(_{ moteur: "1.1.0", noyau: "0.3", regles: "sha256:ab", base: "iconclass x ; wordnet 3.0", k: "k-1",
            analyseur: "udpipe 1.4",
            reglages: _{refonte: false, genre_par_defaut: "inconnu", surete: [], budget: 300000, delai_ms: 30000, garde_ms: 65000, delai_doux: "noyau"} }).

couts(_{lecture: 12, compilation: 3, indexation: 4, raisonnement: 50, verification: 7}).

doc_conforme(Doc) :-
    code_etablissable(C1), code_conditionnel(C2), ecart(E), versions(V), couts(Cs),
    Doc = _{ protocole: "1.0", document: "d1", raisonneur: "noyau-0.3",
             qualification: "noyau 0.3, non qualifié pour la production ; aucune famille justifiée",
             versions: V, complet: true, codes: [C1, C2], ecartes: [E], diagnostic: null, couts_ms: Cs, interruption: null, erreur: null }.

% ------------------------------------------------------------------------------------------------------------------
% le document 1.1 (noyau-0.4), écrit à la main d'après NOYAU 0.4 (§ 2 : les six natures ; § 7 : k_mode, qualification) : le même
% document que le 1.0, avec les ajouts de la 1.1 ; le premier code est un établissable, le second un conditionnel dont l'hypothèse
% est de nature lecture_sens ; aucune connaissance non attestée n'y est employée (les listes de la qualification sont vides)
code_etablissable_1_1(C) :-
    code_etablissable(C0),
    q11(C0.qualification, Q),
    C = C0.put(_{qualification: Q}).
code_conditionnel_1_1(C) :-
    code_conditionnel(C0),
    q11(C0.qualification, Q),
    H = _{nature: "lecture_sens", contenu: "sens_suppose(o,w,t)"},
    C1 = C0.put(_{qualification: Q, hypotheses: [H]}),
    S1 = C1.satisfaction, nth0(0, S1.preuves, P0), P1 = P0.put(hypotheses, [H]),
    S2 = S1.put(preuves, [P1]),
    C = C1.put(satisfaction, S2).
q11(Q0, Q) :- Q = Q0.put(_{connaissances_non_attestees: [], connaissances_contestees: [], postulats: []}).

doc_conforme_1_1(Doc) :-
    code_etablissable_1_1(C1), code_conditionnel_1_1(C2), ecart(E), couts(Cs),
    versions(V0),
    V = V0.put(_{noyau: "0.4", k: "k-04", k_mode: _{mode: "attestees_seules", options: [], usage: "normal"},
                 langues: _{texte: "fr", requete: "fr"}}),
    Doc = _{ protocole: "1.1", document: "d1", raisonneur: "noyau-0.4",
             qualification: "noyau 0.4, non qualifié pour la production ; aucune famille justifiée",
             versions: V, complet: true, codes: [C1, C2], ecartes: [E], diagnostic: null, couts_ms: Cs, interruption: null, erreur: null }.

% (la mention exigée par Q3, telle que le contrat la donne, est mention_q3/1, plus bas)

% ------------------------------------------------------------------------------------------------------------------
% les mutations : des chemins dans le document (clés, et index de liste à partir de 0)

maj([K], V, D0, D) :- !, ( is_dict(D0) -> put_dict(K, D0, V, D) ; set_nth(K, D0, V, D) ).
maj([K|Ks], V, D0, D) :- get_in(K, D0, X0), maj(Ks, V, X0, X), ( is_dict(D0) -> put_dict(K, D0, X, D) ; set_nth(K, D0, X, D) ).
sup([K], D0, D) :- !, del_dict(K, D0, _, D).
sup([K|Ks], D0, D) :- get_in(K, D0, X0), sup(Ks, X0, X), ( is_dict(D0) -> put_dict(K, D0, X, D) ; set_nth(K, D0, X, D) ).
get_in(K, D, X) :- ( is_dict(D) -> get_dict(K, D, X) ; nth0(K, D, X) ).
set_nth(I, L0, X, L) :- length(P, I), append(P, [_|S], L0), append(P, [X|S], L).

% F-27 (protocole 1.3) : un document dont les codes sortent de la traduction (sortie_noyau.pl), qui écrit désormais les champs 1.3, est un document 1.3 :
% le champ de version, les deux champs du document (complétude diagnostique vraie : aucune nécessaire interrompue) et, pour chaque code écrit à la main
% qui ne les a pas, complet_diagnostic et satisfaction.necessaire_etat (« absente » si necessaire est null, « calculee » sinon)
en_1_3(D0, D) :-
    maj([protocole], "1.3", D0, D1), maj([complet_diagnostic], true, D1, D2), maj([interruption_diagnostique], null, D2, D3),
    get_dict(codes, D3, Cs0), maplist(code_en_1_3, Cs0, Cs), maj([codes], Cs, D3, D).
code_en_1_3(C0, C) :-
    (   get_dict(complet_diagnostic, C0, _) -> C1 = C0 ; put_dict(complet_diagnostic, C0, true, C1) ),
    get_dict(satisfaction, C1, S0),
    (   get_dict(necessaire_etat, S0, _) -> C = C1
    ;   get_dict(necessaire, S0, Ne), ( Ne == null -> Et = "absente" ; Et = "calculee" ),
        put_dict(necessaire_etat, S0, Et, S), put_dict(satisfaction, C1, S, C)
    ).

% protocole 1.8 (deux modes ; la traduction écrit usage.rang et le rang des preuves depuis la 1.7) : le document qui la porte est un document 1.8 : la 1.3
% (en_1_3/2) plus lecture, versions.marqueurs_recit, versions.k_rangs (l'adaptateur ne publie pas rang_relation/2 : « absents ») et
% versions.second_rang (l'adaptateur n'a pas de manifeste : « sans_objet ») ; les codes
% écrits à la main qui n'ont pas de rang reçoivent le rang 1
en_1_8(D0, D) :-
    en_1_3(D0, D1), maj([protocole], "1.8", D1, D2),
    format(string(Zeros), "~`0t~64|", []), string_concat("sha256:", Zeros, E),
    Vs = D2.versions.put(_{marqueurs_recit: _{version: 1, empreinte: E}, k_rangs: "absents", second_rang: "sans_objet"}),
    get_dict(codes, D2, Cs0), maplist(code_en_1_7, Cs0, Cs),
    D = D2.put(_{versions: Vs, codes: Cs, lecture: _{genre: "description", ancrage: "par_construction", strict: false, marqueurs_sans_portee: 0}}).
code_en_1_7(C0, C) :-
    get_dict(usage, C0, U0), ( get_dict(rang, U0, _) -> U = U0 ; U = U0.put(rang, 1) ),
    get_dict(satisfaction, C0, S0), get_dict(preuves, S0, Ps0),
    findall(P, ( member(P0, Ps0), ( get_dict(rang, P0, _) -> P = P0 ; P = P0.put(rang, 1) ) ), Ps),
    C = C0.put(_{usage: U, satisfaction: S0.put(preuves, Ps)}).

muter(Op, Doc) :- doc_conforme(Doc0), ( Op = maj(P, V) -> maj(P, V, Doc0, Doc) ; Op = sup(P) -> sup(P, Doc0, Doc) ).

% un document interrompu : `complet` faux au niveau du document et des codes ; aucun code exploitable ; le premier
% porte la raison budget_interrompu
doc_interrompu(Doc) :- doc_conforme(D0), interrompre(D0, Doc).
doc_interrompu_1_1(Doc) :- doc_conforme_1_1(D0), interrompre(D0, Doc).

interrompre(D0, Doc) :-
    maj([complet], false, D0, D1a), maj([interruption], _{cause: "delai", phase: "satisfaction"}, D1a, D1b), maj([ecartes], null, D1b, D1),
    maj([codes, 0, complet], false, D1, D2),
    maj([codes, 0, exploitabilite], _{exploitable: false, raison: "document interrompu"}, D2, D3),
    mes_raisons_t1t2(T), Interrompu = _{code: "budget_interrompu", disponible: true, detail: _{delai_ms: 1}},
    maj([codes, 0, raisons_non_etablissement], [Interrompu|T], D3, D4),
    maj([codes, 1, complet], false, D4, D5),
    code_conditionnel(C2), nth0(0, C2.raisons_non_etablissement, HypReq),    % un conditionnel garde hypothese_requise
    maj([codes, 1, raisons_non_etablissement], [Interrompu, HypReq|T], D5, D6),
    maj([codes, 1, exploitabilite], _{exploitable: false, raison: "document interrompu"}, D6, Doc).

% une ligne d'erreur (§ 3, « La forme fait foi ») : erreur {code, champ, message}, les autres champs absents
doc_erreur(_{protocole: "1.0", document: "d9", erreur: _{code: "id_manquant", champ: "id", message: "id absent"}}).

% ------------------------------------------------------------------------------------------------------------------
% un `etabli` conforme (§ 3 : preuve certifiée, aucune hypothèse, famille justifiée, compilation `compilee`)
etabli(C) :-
    code_etablissable(C0), mes_raisons_vides(C0, C1),
    put_dict(satisfaction, C1, C1.satisfaction.put(statut, "etabli"), C2),
    put_dict(qualification, C2, C2.qualification.put(famille_justifiee, true), C3),
    put_dict(exploitabilite, C3, _{exploitable: true, raison: "établi, complet, compilé"}, C).
mes_raisons_vides(C0, C) :- put_dict(raisons_non_etablissement, C0, [], C).

doc_avec_etabli(Doc) :-
    doc_conforme(D0), etabli(E), maj([codes, 0], E, D0, D1),
    maj([qualification], "noyau 0.3, non qualifié pour la production", D1, Doc).


:- begin_tests(valide_la_sortie).

test(conforme_est_acceptee) :-
    doc_conforme(D), valide(D, Es), assertion(Es == []).

test(conforme_avec_diagnostic_est_acceptee) :-       % E4 : le diagnostic, sur demande
    doc_conforme(D0), maj([diagnostic], _{sans_suffisante: ["25F23(CHEVAL)"]}, D0, D),
    valide(D, Es), assertion(Es == []).

test(conforme_sans_code_est_acceptee) :-             % limite : un texte sans code
    doc_conforme(D0), maj([codes], [], D0, D1), maj([ecartes], [], D1, D),
    valide(D1, Es1), valide(D, Es), assertion(Es1 == []), assertion(Es == []).

test(conforme_interrompu_est_acceptee) :-            % E5 : un document interrompu, complet faux partout
    doc_interrompu(D), valide(D, Es), assertion(Es == []).

% QUESTION (spécification) : § 3 ne dit pas qu'un `etablissable` n'est jamais exploitable ; le validateur le refuse
% ("seul un code établi est exploitable"). Le document conforme ne le contredit pas : aucun code n'y est exploitable,
% et aucun `etabli` n'existe dans la sortie du noyau 0.3 (§ 1, point 5).
test(conditionnel_non_exploitable_est_accepte) :-    % E3
    doc_conforme(D), nth0(1, D.codes, C),
    assertion(C.satisfaction.statut == "conditionnel"), assertion(C.exploitabilite.exploitable == false),
    valide(D, Es), assertion(Es == []).

test(identifiant_entier_est_accepte) :-              % § 3 : « une chaîne ou un entier »
    doc_conforme(D0), maj([document], 7, D0, D), valide(D, Es), assertion(Es == []).

test(ligne_d_erreur_est_acceptee) :-                 % § 3 : les autres champs du document sont alors absents ou nuls
    doc_erreur(D), valide(D, Es), assertion(Es == []).

:- end_tests(valide_la_sortie).

% ------------------------------------------------------------------------------------------------------------------
:- begin_tests(refuse_les_sorties_mutees).

% un champ manquant : pour chaque champ obligatoire, la sortie est refusée et l'erreur nomme le champ (son chemin)
champ_obligatoire([protocole]).
champ_obligatoire([document]).
champ_obligatoire([raisonneur]).
champ_obligatoire([qualification]).            % E9
champ_obligatoire([versions]).
champ_obligatoire([complet]).                  % E5
champ_obligatoire([codes]).
champ_obligatoire([ecartes]).
champ_obligatoire([couts_ms]).
champ_obligatoire([versions, reglages]).       % E10
champ_obligatoire([versions, reglages, budget]).
champ_obligatoire([codes, 1, notation]).
champ_obligatoire([codes, 1, complet]).
champ_obligatoire([codes, 1, hypotheses]).
champ_obligatoire([codes, 1, satisfaction, statut]).
champ_obligatoire([codes, 1, satisfaction, preuves]).
champ_obligatoire([codes, 1, exploitabilite, exploitable]).
champ_obligatoire([codes, 1, raisons_non_etablissement]).
champ_obligatoire([ecartes, 0, notation]).
champ_obligatoire([ecartes, 0, referents]).
champ_obligatoire([ecartes, 0, fondements]).

test(champ_manquant, [forall(champ_obligatoire(P))]) :-
    muter(sup(P), D), refuse(D, Es), assertion(nomme(Es, P)).

% § 3 (deuxième précision) : un code `etabli` a une preuve dont la certification positive est vraie, aucune hypothèse et
% `qualification.famille_justifiee` vraie (I3) ; sinon l'erreur nomme codes/N/satisfaction/statut. Un `etabli` conforme :
test(etabli_conforme_est_accepte) :-                           % limite positive : les trois conditions, exploitable
    doc_avec_etabli(D), valide(D, Es), assertion(Es == []).

test(etablissable_presente_comme_etabli) :-                    % le cas du contrat : famille_justifiee reste fausse
    doc_conforme(D0), maj([codes, 0, satisfaction, statut], "etabli", D0, D1),
    maj([codes, 0, raisons_non_etablissement], [], D1, D),
    refuse(D, Es), assertion(nomme(Es, [codes, 0, satisfaction, statut])).

test(etabli_sans_famille_justifiee) :-
    doc_avec_etabli(D0), maj([codes, 0, qualification, famille_justifiee], false, D0, D),
    refuse(D, Es), assertion(nomme(Es, [codes, 0, satisfaction, statut])).

test(etabli_sans_preuve_certifiee) :-
    doc_avec_etabli(D0), maj([codes, 0, satisfaction, preuves, 0, certification, positive], false, D0, D),
    refuse(D, Es), assertion(nomme(Es, [codes, 0, satisfaction, statut])).

test(etabli_avec_hypothese) :-
    doc_avec_etabli(D0), maj([codes, 0, hypotheses], [_{nature: "sens_suppose", contenu: "x"}], D0, D),
    refuse(D, Es), assertion(nomme(Es, [codes, 0, satisfaction, statut])).

test(conditionnel_presente_comme_etabli) :-
    muter(maj([codes, 1, satisfaction, statut], "etabli"), D),
    refuse(D, Es), assertion(nomme(Es, [codes, 1, satisfaction, statut])).

test(exploitable_sur_un_etablissable) :-                       % § 3 : exploitable seulement si etabli
    muter(maj([codes, 0, exploitabilite, exploitable], true), D),
    refuse(D, Es), assertion(nomme_un_de(Es, [[codes, 0, exploitabilite, exploitable], [codes, 0, satisfaction, statut]])).

test(exploitable_sur_un_etabli_incomplet) :-                   % § 3 : exploitable seulement si complet et compilé
    doc_avec_etabli(D0), maj([codes, 0, complet], false, D0, D),
    refuse(D, Es), assertion(Es \== []).

test(exploitable_sur_un_etabli_non_compile) :-
    doc_avec_etabli(D0), maj([codes, 0, compilation, statut], "partielle", D0, D),
    refuse(D, Es), assertion(nomme_un_de(Es, [[codes, 0, exploitabilite, exploitable], [codes, 0, compilation, statut]])).

test(exploitabilite_vraie_sur_un_conditionnel) :-
    muter(maj([codes, 1, exploitabilite, exploitable], true), D),
    refuse(D, Es),
    assertion(nomme_un_de(Es, [[codes, 1, exploitabilite, exploitable], [codes, 1, satisfaction, statut]])).

test(exploitable_non_booleen) :-
    muter(maj([codes, 1, exploitabilite, exploitable], "oui"), D),
    refuse(D, Es), assertion(nomme(Es, [codes, 1, exploitabilite, exploitable])).

test(exploitabilite_vraie_dans_un_document_incomplet) :-       % § 3 : un document incomplet n'est jamais exploitable
    doc_interrompu(D0), maj([codes, 1, exploitabilite, exploitable], true, D0, D),
    refuse(D, Es), assertion(nomme_un_de(Es, [[codes, 1, exploitabilite, exploitable], [complet]])).

test(complet_vrai_sur_un_document_interrompu) :-
    doc_interrompu(D0), maj([complet], true, D0, D),
    refuse(D, Es), assertion(nomme_un_de(Es, [[complet], [codes, 0, complet], [codes, 1, complet]])).

test(complet_faux_sur_un_code_d_un_document_complet) :-        % § 3 : un code complet: false rend le document incomplet
    muter(maj([codes, 1, complet], false), D),
    refuse(D, Es), assertion(nomme_un_de(Es, [[complet], [codes, 1, complet]])).

test(budget_interrompu_dans_un_document_complet) :-            % § 3 : une raison budget_interrompu rend le document incomplet
    muter(maj([codes, 1, raisons_non_etablissement],
              [ _{code: "budget_interrompu", disponible: true, detail: _{budget: 1}} ]), D),
    refuse(D, Es), assertion(nomme_un_de(Es, [[complet], [codes, 1, complet], [codes, 1, raisons_non_etablissement],
                                [codes, 1, raisons_non_etablissement, 0, code]])).

test(complet_non_booleen) :-
    muter(maj([complet], "oui"), D), refuse(D, Es), assertion(nomme(Es, [complet])).

% les raisons du second code : [0] la raison fournie (hypothese_requise), [1..4] modalite, alternative, portee, ambigu
test(raison_non_disponible_sans_disponible_faux, [forall(member(I, [1, 2, 3, 4]))]) :-
    muter(maj([codes, 1, raisons_non_etablissement, I, disponible], true), D),
    refuse(D, Es), assertion(nomme(Es, [codes, 1, raisons_non_etablissement, I, disponible])).

test(raison_non_disponible_sans_champ_disponible) :-
    muter(sup([codes, 1, raisons_non_etablissement, 1, disponible]), D),
    refuse(D, Es), assertion(nomme(Es, [codes, 1, raisons_non_etablissement, 1, disponible])).

test(raison_fournie_declaree_indisponible, [forall(member(C0, [sans_suffisante, appui_manquant, contradiction, hypothese_requise]))]) :-
    % négatif symétrique : une raison que le noyau fournit n'est pas « non disponible »
    atom_string(C0, C),
    muter(maj([codes, 1, raisons_non_etablissement, 0],
              _{code: C, disponible: false, detail: "non fournie par le noyau 0.3"}), D),
    refuse(D, Es), assertion(nomme(Es, [codes, 1, raisons_non_etablissement, 0, disponible])).

test(raison_inventee) :-                                       % « aucune raison n'est reconstruite » : vocabulaire fermé
    muter(maj([codes, 1, raisons_non_etablissement, 0, code], "probablement_faux"), D),
    refuse(D, Es), assertion(nomme(Es, [codes, 1, raisons_non_etablissement, 0, code])).

test(raison_disponible_sans_detail) :-
    muter(sup([codes, 1, raisons_non_etablissement, 0, detail]), D),
    refuse(D, Es), assertion(nomme(Es, [codes, 1, raisons_non_etablissement, 0, detail])).

test(refutation_sans_portee) :-
    muter(sup([ecartes, 0, portee]), D), refuse(D, Es), assertion(nomme(Es, [ecartes, 0, portee])).

test(refutation_portee_vide) :-                                % limite
    muter(maj([ecartes, 0, portee], ""), D), refuse(D, Es), assertion(nomme(Es, [ecartes, 0, portee])).

test(dimension_absente, [forall(member(Dim, [satisfaction, compilation, qualification, exploitabilite]))]) :-
    muter(sup([codes, 1, Dim]), D), refuse(D, Es), assertion(nomme(Es, [codes, 1, Dim])).

test(dimension_absente_sur_le_premier_code, [forall(member(Dim, [satisfaction, compilation, qualification, exploitabilite]))]) :-
    muter(sup([codes, 0, Dim]), D), refuse(D, Es), assertion(nomme(Es, [codes, 0, Dim])).

test(version_de_protocole_fausse, [forall(member(V, ["2.0", "0.9", "", "1", 1.0, 1]))]) :-
    muter(maj([protocole], V), D), refuse(D, Es), assertion(nomme(Es, [protocole])).

test(raisonneur_inconnu) :-                                    % § 3 : le vocabulaire des raisonneurs
    muter(maj([raisonneur], "noyau-0.2"), D), refuse(D, Es), assertion(nomme(Es, [raisonneur])).

test(compilation_hors_vocabulaire) :-                          % § 3 : compilee, partielle ou non_prise_en_charge
    muter(maj([codes, 1, compilation, statut], "excellente"), D),
    refuse(D, Es), assertion(nomme(Es, [codes, 1, compilation, statut])).

test(hypothese_de_nature_inconnue) :-                          % § 3 : le vocabulaire des natures d'hypothèses
    muter(maj([codes, 1, hypotheses, 0, nature], "intuition"), D),
    refuse(D, Es), assertion(nomme(Es, [codes, 1, hypotheses, 0, nature])).

test(couts_ms_sans_phase, [forall(member(P, [lecture, compilation, indexation, raisonnement, verification]))]) :-
    muter(sup([couts_ms, P]), D), refuse(D, Es), assertion(nomme(Es, [couts_ms, P])).

test(erreur_sans_champ_obligatoire, [forall(member(K, [code, champ, message]))]) :-
    doc_erreur(D0), sup([erreur, K], D0, D), refuse(D, Es), assertion(nomme(Es, [erreur, K])).

% la propriété générale : supprimer un champ obligatoire tiré au hasard est toujours refusé, et nommé
graine(G) :- ( getenv('OEDIPAMAAS_GRAINE_PROTOCOLE', A), atom_number(A, G) -> true ; G = 20261129 ).

test(general_aucun_champ_obligatoire_ne_manque_sans_erreur) :-
    graine(G), set_random(seed(G)),
    findall(P, champ_obligatoire(P), Ps), length(Ps, N),
    forall(between(1, 40, _),
           ( random_between(1, N, I), nth1(I, Ps, P), muter(sup(P), D),
             (   refuse(D, Es), nomme(Es, P) -> true
             ;   format(user_error, "graine ~w : chemin ~q non refusé ou non nommé~n", [G, P]), fail ) )).

:- end_tests(refuse_les_sorties_mutees).

% ------------------------------------------------------------------------------------------------------------------
% la troisième et la quatrième précisions de § 3 (revue de sûreté, revue de code)

codes_d_entree([id_manquant, id_invalide, texte_absent, champ_invalide, protocole_inconnu, ligne_illisible]).
codes_de_traitement([analyse_impossible, assertions_invalides, delai_depasse, erreur_historique, erreur_interne,
                     sortie_non_conforme]).

doc_erreur_code(Code, Doc) :-
    doc_erreur(D0), atom_string(Code, S), maj([erreur, code], S, D0, D1),
    (   Code == delai_depasse -> maj([erreur, champ], null, D1, Doc) ; Doc = D1 ).

% un document de la baseline : l'ancienne sortie enveloppée, ses trois listes dans `historique`, rien dans `codes`
doc_baseline(_{ protocole: "1.0", document: "b1", raisonneur: "historique-t1t2", qualification: "baseline historique",
                versions: V, complet: true, codes: [], ecartes: [], diagnostic: null, couts_ms: Cs, interruption: null,
                erreur: null, historique: _{etablis: [], candidats: [], contredits: []} }) :-
    versions(V), couts(Cs).

% un code rejeté par le vérificateur : ses preuves sont restituées avec leur certification (4e précision)
code_rejete(C) :-
    code_etablissable(C0), mes_raisons_t1t2(T),
    put_dict(satisfaction, C0, C0.satisfaction.put(statut, "rejete_par_le_verificateur"), C1a),
    maj([satisfaction, preuves, 0, verificateur], "rejete", C1a, C1b),             % une preuve rejetée : C+ faux, verdict restitué
    maj([satisfaction, preuves, 0, certification, positive], false, C1b, C1),
    put_dict(raisons_non_etablissement, C1, T, C).

:- begin_tests(precisions_acceptees).

test(delai_interrompu_garde_ses_codes) :-
    % 4e précision : un document interrompu par le délai garde ce qu'il a calculé ; chaque code garde son `complet`
    doc_conforme(D0), maj([complet], false, D0, D1),
    maj([interruption], _{cause: "delai", phase: "satisfaction"}, D1, D2),
    maj([codes, 0, complet], true, D2, D3),                       % le premier code est complet
    maj([codes, 1, complet], false, D3, D4), mes_raisons_t1t2(T),
    code_conditionnel(C2), nth0(0, C2.raisons_non_etablissement, HypReq),
    maj([codes, 1, raisons_non_etablissement],
        [ _{code: "budget_interrompu", disponible: true, detail: _{delai_ms: 1}}, HypReq | T ], D4, D),
    valide(D, Es), assertion(Es == []).

% 4e précision : interrompu pendant la lecture, `codes` vaut [] ; 5e précision : `ecartes` et `diagnostic.sans_suffisante`, non
% calculés, valent null (et non [])
doc_interrompu_en_lecture(Doc) :-
    doc_conforme(D0), maj([complet], false, D0, D1), maj([codes], [], D1, D2), maj([ecartes], null, D2, D3),
    maj([diagnostic], _{sans_suffisante: null}, D3, D4),
    maj([interruption], _{cause: "delai", phase: "lecture"}, D4, Doc).

test(interrompu_pendant_la_lecture_a_zero_code) :-
    doc_interrompu_en_lecture(D), get_dict(codes, D, Cs), assertion(Cs == []),
    valide(D, Es), assertion(Es == []).

test(interrompu_pendant_la_lecture_avec_ecartes_vide_est_refuse) :-
    doc_interrompu_en_lecture(D0), maj([ecartes], [], D0, D),
    refuse(D, Es), assertion(nomme(Es, [ecartes])).

test(interrompu_pendant_la_lecture_avec_sans_suffisante_vide_est_refuse) :-
    doc_interrompu_en_lecture(D0), maj([diagnostic], _{sans_suffisante: []}, D0, D),
    refuse(D, Es), assertion(nomme(Es, [diagnostic, sans_suffisante])).

test(interruption_toutes_les_phases, [forall(member(P, ["lecture", "compilation", "satisfaction", "verification", "traduction"]))]) :-
    doc_interrompu(D0), maj([interruption, phase], P, D0, D), valide(D, Es), assertion(Es == []).

test(interruption_toutes_les_causes, [forall(member(C, ["delai", "budget"]))]) :-
    doc_interrompu(D0), maj([interruption, cause], C, D0, D), valide(D, Es), assertion(Es == []).

test(erreur_delai_depasse_sans_codes_est_acceptee) :-          % la garde dure : erreur delai_depasse, sans codes
    doc_erreur_code(delai_depasse, D0), maj([complet], false, D0, D1), maj([codes], [], D1, D),
    valide(D, Es), assertion(Es == []).

test(erreur_avec_codes_nuls_est_acceptee) :-                   % limite : codes nul plutôt que vide
    doc_erreur_code(delai_depasse, D0), maj([complet], false, D0, D1), maj([codes], null, D1, D),
    valide(D, Es), assertion(Es == []).

test(codes_d_erreur_d_entree, [forall(( codes_d_entree(L), member(C, L) ))]) :-
    doc_erreur_code(C, D), valide(D, Es), assertion(Es == []).

test(codes_d_erreur_de_traitement, [forall(( codes_de_traitement(L), member(C, L) ))]) :-
    doc_erreur_code(C, D), valide(D, Es), assertion(Es == []).

test(baseline_est_acceptee) :-
    doc_baseline(D), valide(D, Es), assertion(Es == []).

test(code_rejete_avec_preuves_est_accepte) :-
    doc_conforme(D0), code_rejete(C), maj([codes, 0], C, D0, D), valide(D, Es), assertion(Es == []).

test(reglages_par_defaut) :-                                   % 4e précision : delai 30000, budget 300000, garde 2d+5000
    doc_conforme(D), R = D.versions.reglages,
    assertion(R.delai_ms == 30000), assertion(R.budget == 300000), assertion(R.garde_ms =:= 2 * R.delai_ms + 5000),
    valide(D, Es), assertion(Es == []).

test(reglages_d_un_delai_explicite) :-
    doc_conforme(D0), maj([versions, reglages, delai_ms], 1000, D0, D1),
    maj([versions, reglages, garde_ms], 7000, D1, D), valide(D, Es), assertion(Es == []).

% l'index accepté par dérogation (OEDIPAMAAS_INDEX_PERIME=accepter) : versions.reglages.index_perime, facultatif, une chaîne non vide
test(index_perime_est_facultatif) :-
    doc_conforme(D), \+ get_dict(index_perime, D.versions.reglages, _), valide(D, Es), assertion(Es == []).

test(index_perime_chaine_est_accepte) :-
    doc_conforme(D0), maj([versions, reglages, index_perime], "accepté malgré : sans_empreinte_de_code", D0, D),
    valide(D, Es), assertion(Es == []).

test(index_perime_vide_ou_non_chaine_est_refuse, [forall(member(X, ["", true, 1, null]))]) :-
    doc_conforme(D0), maj([versions, reglages, index_perime], X, D0, D),
    refuse(D, Es), assertion(nomme(Es, [versions, reglages, index_perime])).

test(necessaire_null_est_accepte) :-                           % 4e précision : null quand la requête n'a pas de condition nécessaire
    doc_conforme(D), get_dict(codes, D, [_, C2]), get_dict(satisfaction, C2, Sa), get_dict(necessaire, Sa, Ne),
    assertion(Ne == null), valide(D, Es), assertion(Es == []).

test(necessaire_vrai_et_faux_sont_acceptes, [forall(member(B, [true, false]))]) :-
    muter(maj([codes, 1, satisfaction, necessaire], B), D), valide(D, Es), assertion(Es == []).

test(connaissances_listes_sont_acceptees_hors_noyau_0_3) :-    % limite : seul « noyau 0.3 » dit null ; une liste reste une liste
    doc_conforme(D0), maj([codes, 1, qualification, connaissances_non_attestees], ["a"], D0, D1),
    maj([codes, 1, qualification, connaissances_contestees], ["b"], D1, D),
    valide(D, Es), assertion(Es == []).

% 5e précision : `necessaire` a trois valeurs ; chaque preuve porte le verdict du vérificateur
test(verificateur_toutes_les_valeurs, [forall(member(V, ["accepte", "rejete", "non_verifie"]))]) :-
    % `rejete` et `non_verifie` : C+ faux (seul `accepte` permet C+ vrai)
    muter(maj([codes, 1, satisfaction, preuves, 0, verificateur], V), D), valide(D, Es), assertion(Es == []).

test(preuve_rejetee_restituee_avec_son_verdict) :-
    doc_conforme(D0), code_rejete(C), maj([codes, 0], C, D0, D),
    get_dict(codes, D, [C0|_]), get_dict(satisfaction, C0, S0), get_dict(preuves, S0, [P|_]),
    get_dict(verificateur, P, V), assertion(V == "rejete"),
    get_dict(certification, P, Ce), get_dict(positive, Ce, Pos), assertion(Pos == false),
    valide(D, Es), assertion(Es == []).

test(portee_substitution_est_acceptee) :-
    doc_conforme(D), get_dict(ecartes, D, [E]), get_dict(portee, E, P), assertion(P == "substitution"),
    valide(D, Es), assertion(Es == []).

test(document_interrompu_a_null_pour_les_listes_non_calculees) :-
    doc_interrompu(D0), get_dict(ecartes, D0, Ec), assertion(Ec == null),
    maj([diagnostic], _{sans_suffisante: null}, D0, D), valide(D, Es), assertion(Es == []).

test(delai_depasse_a_un_champ_nul) :-
    doc_erreur_code(delai_depasse, D), get_dict(erreur, D, E), get_dict(champ, E, Ch), assertion(Ch == null),
    valide(D, Es), assertion(Es == []).

test(delai_doux_declare) :-
    doc_conforme(D), get_dict(versions, D, V), get_dict(reglages, V, R), get_dict(delai_doux, R, X),
    assertion(X == "noyau"), valide(D, Es), assertion(Es == []).     % le délai doux est transmis au noyau (INTEGRATION_NOYAU, 5e précision)

test(delai_doux_aucun_pour_la_baseline) :-                     % la baseline n'a pas de délai doux : interruption dure
    doc_conforme(D0), maj([versions, reglages, delai_doux], "aucun", D0, D), valide(D, Es), assertion(Es == []).

:- end_tests(precisions_acceptees).

:- begin_tests(precisions_refusees).

% le schéma est fermé : tout champ hors de la forme est refusé, au document comme au code, et nommé
champ_en_trop([etablis], etablis).
champ_en_trop([contredits], contredits).
champ_en_trop([extra], extra).
champ_en_trop([codes, 0, statut], statut).
champ_en_trop([codes, 0, exploitable], exploitable).
champ_en_trop([codes, 1, preuves], preuves).
champ_en_trop([codes, 1, extra], extra).
champ_en_trop([codes, 1, satisfaction, extra], extra).
champ_en_trop([codes, 1, exploitabilite, extra], extra).
champ_en_trop([codes, 1, satisfaction, preuves, 0, extra], extra).
champ_en_trop([ecartes, 0, extra], extra).
champ_en_trop([codes, 1, raisons_non_etablissement, 0, extra], extra).

test(champ_en_trop, [forall(champ_en_trop(P, _))]) :-
    muter(maj(P, "x"), D), refuse(D, Es), assertion(nomme(Es, P)).

test(historique_dans_un_document_du_noyau) :-                  % réservé à la baseline
    muter(maj([historique], _{etablis: [], candidats: [], contredits: []}), D),
    refuse(D, Es), assertion(nomme(Es, [historique])).

% un document sans erreur a complet, qualification et raisonneur non nuls
test(champ_nul_dans_un_document_sans_erreur, [forall(member(K, [complet, qualification, raisonneur]))]) :-
    muter(maj([K], null), D), refuse(D, Es), assertion(nomme(Es, [K])).

test(document_en_erreur_avec_des_codes) :-
    doc_erreur_code(delai_depasse, D0), doc_conforme(C), maj([codes], C.codes, D0, D),
    refuse(D, Es), assertion(nomme(Es, [codes])).

% la cohérence des preuves
test(certification_vraie_sans_derivation) :-
    muter(maj([codes, 0, satisfaction, preuves, 0, derivation, positive], false), D),
    refuse(D, Es),
    assertion(nomme_un_de(Es, [[codes, 0, satisfaction, preuves, 0, derivation, positive],
                               [codes, 0, satisfaction, preuves, 0, certification, positive]])).

test(certification_vraie_sans_belnap_v, [forall(member(B, ["F", "B", "N"]))]) :-
    muter(maj([codes, 0, satisfaction, preuves, 0, belnap], B), D),
    refuse(D, Es),
    assertion(nomme_un_de(Es, [[codes, 0, satisfaction, preuves, 0, belnap],
                               [codes, 0, satisfaction, preuves, 0, certification, positive]])).

test(belnap_hors_vocabulaire) :-
    muter(maj([codes, 0, satisfaction, preuves, 0, belnap], "X"), D),
    refuse(D, Es), assertion(nomme(Es, [codes, 0, satisfaction, preuves, 0, belnap])).

test(conditionnel_avec_certification_positive_vraie) :-       % un conditionnel : certification positive fausse partout
    muter(maj([codes, 1, satisfaction, preuves, 0, certification, positive], true), D),
    refuse(D, Es),
    assertion(nomme_un_de(Es, [[codes, 1, satisfaction, preuves, 0, certification, positive],
                               [codes, 1, satisfaction, statut]])).

test(conditionnel_sans_hypotheses) :-
    muter(maj([codes, 1, hypotheses], []), D),
    refuse(D, Es), assertion(nomme_un_de(Es, [[codes, 1, hypotheses], [codes, 1, satisfaction, statut]])).

test(etabli_avec_compilation_partielle, [forall(member(Cp, ["partielle", "non_prise_en_charge"]))]) :-
    doc_avec_etabli(D0), maj([codes, 0, compilation, statut], Cp, D0, D),
    refuse(D, Es), assertion(nomme_un_de(Es, [[codes, 0, satisfaction, statut], [codes, 0, compilation, statut]])).

test(preuve_sans_ses_hypotheses) :-                            % chaque preuve garde ses propres hypothèses
    muter(sup([codes, 1, satisfaction, preuves, 0, hypotheses]), D),
    refuse(D, Es), assertion(nomme(Es, [codes, 1, satisfaction, preuves, 0, hypotheses])).

test(hypothese_d_une_preuve_absente_du_code) :-                % le code porte la réunion des hypothèses de ses preuves
    muter(maj([codes, 1, hypotheses], [ _{nature: "distinction_supposee", contenu: "autre"} ]), D),
    refuse(D, Es), assertion(nomme_un_de(Es, [[codes, 1, hypotheses], [codes, 1, satisfaction, preuves, 0, hypotheses]])).

test(hypothese_du_code_absente_de_toutes_les_preuves) :-
    muter(maj([codes, 1, satisfaction, preuves, 0, hypotheses], []), D),
    refuse(D, Es), assertion(nomme_un_de(Es, [[codes, 1, hypotheses], [codes, 1, satisfaction, preuves, 0, hypotheses]])).

test(necessaire_non_booleen) :-
    muter(maj([codes, 1, satisfaction, necessaire], "oui"), D),
    refuse(D, Es), assertion(nomme(Es, [codes, 1, satisfaction, necessaire])).

% les connaissances que le noyau 0.3 ne sait pas dire sont `null`, et non `[]`
test(connaissances_vides_au_lieu_de_null, [forall(member(K, [connaissances_non_attestees, connaissances_contestees]))]) :-
    muter(maj([codes, 1, qualification, K], []), D),
    refuse(D, Es), assertion(nomme(Es, [codes, 1, qualification, K])).

% les preuves d'un code rejeté par le vérificateur sont restituées
test(code_rejete_sans_preuves) :-
    doc_conforme(D0), code_rejete(C0),
    put_dict(satisfaction, C0, C0.satisfaction.put(preuves, []), C),
    maj([codes, 0], C, D0, D), refuse(D, Es), assertion(nomme(Es, [codes, 0, satisfaction, preuves])).

% le délai
test(garde_ms_incoherente) :-                                  % garde = 2 * delai_ms + 5000
    muter(maj([versions, reglages, garde_ms], 1000), D),
    refuse(D, Es), assertion(nomme(Es, [versions, reglages, garde_ms])).

test(reglage_manquant, [forall(member(K, [budget, delai_ms, garde_ms]))]) :-
    muter(sup([versions, reglages, K]), D), refuse(D, Es), assertion(nomme(Es, [versions, reglages, K])).

test(interruption_cause_inconnue) :-
    doc_interrompu(D0), maj([interruption, cause], "memoire", D0, D),
    refuse(D, Es), assertion(nomme(Es, [interruption, cause])).

test(interruption_phase_inconnue) :-
    doc_interrompu(D0), maj([interruption, phase], "ecriture", D0, D),
    refuse(D, Es), assertion(nomme(Es, [interruption, phase])).

test(interruption_dans_un_document_complet) :-                 % « le document dit pourquoi il est incomplet »
    muter(maj([interruption], _{cause: "delai", phase: "lecture"}), D),
    refuse(D, Es), assertion(nomme_un_de(Es, [[interruption], [complet]])).

test(interruption_sans_phase) :-
    doc_interrompu(D0), sup([interruption, phase], D0, D),
    refuse(D, Es), assertion(nomme(Es, [interruption, phase])).

% les deux listes fermées de codes d'erreur : on vérifie le code
code_hors_liste(langue_inconnue).
code_hors_liste(genre_inconnu).
code_hors_liste(option_invalide).
code_hors_liste(erreur).
code_hors_liste('').

test(code_d_erreur_hors_liste, [forall(code_hors_liste(C))]) :-
    doc_erreur_code(C, D), refuse(D, Es), assertion(nomme(Es, [erreur, code])).

test(erreur_champ_non_chaine) :-
    doc_erreur(D0), maj([erreur, champ], 7, D0, D), refuse(D, Es), assertion(nomme(Es, [erreur, champ])).

% les mutants vus acceptés à tort par la revue (C7)
test(baseline_sans_historique) :-
    doc_baseline(D0), sup([historique], D0, D), refuse(D, Es), assertion(nomme(Es, [historique])).

test(baseline_historique_non_objet) :-
    doc_baseline(D0), maj([historique], "x", D0, D), refuse(D, Es), assertion(nomme(Es, [historique])).

test(baseline_historique_sans_liste, [forall(member(K, [etablis, candidats, contredits]))]) :-
    doc_baseline(D0), sup([historique, K], D0, D), refuse(D, Es), assertion(nomme(Es, [historique, K])).

test(baseline_historique_liste_non_liste) :-
    doc_baseline(D0), maj([historique, etablis], "x", D0, D), refuse(D, Es), assertion(nomme(Es, [historique, etablis])).

test(refutation_sans_fondements) :-                            % ecartes : « chacune avec sa portée et ses fondements »
    muter(maj([ecartes, 0, fondements], []), D), refuse(D, Es), assertion(nomme(Es, [ecartes, 0, fondements])).

test(statut_incomplet_avec_complet_vrai) :-                    % un code `incomplet` est interrompu : complet faux
    muter(maj([codes, 1, satisfaction, statut], "incomplet"), D),
    refuse(D, Es), assertion(nomme_un_de(Es, [[codes, 1, complet], [codes, 1, satisfaction, statut]])).

test(conditionnel_sans_hypotheses_mais_avec_la_raison) :-      % le mutant : la raison hypothese_requise est là, les hypothèses non
    muter(maj([codes, 1, hypotheses], []), D0),
    maj([codes, 1, satisfaction, preuves, 0, hypotheses], [], D0, D),
    refuse(D, Es), assertion(nomme_un_de(Es, [[codes, 1, hypotheses], [codes, 1, satisfaction, statut]])).

% 5e précision
test(verificateur_absent) :-
    muter(sup([codes, 1, satisfaction, preuves, 0, verificateur]), D),
    refuse(D, Es), assertion(nomme(Es, [codes, 1, satisfaction, preuves, 0, verificateur])).

test(verificateur_hors_vocabulaire, [forall(member(V, ["ok", "accepté", "", "inconnu"]))]) :-
    muter(maj([codes, 1, satisfaction, preuves, 0, verificateur], V), D),
    refuse(D, Es), assertion(nomme(Es, [codes, 1, satisfaction, preuves, 0, verificateur])).

test(certification_vraie_sans_verdict_accepte, [forall(member(V, ["rejete", "non_verifie"]))]) :-
    muter(maj([codes, 0, satisfaction, preuves, 0, verificateur], V), D),        % la preuve du premier code a C+ vrai
    refuse(D, Es),
    assertion(nomme_un_de(Es, [[codes, 0, satisfaction, preuves, 0, verificateur],
                               [codes, 0, satisfaction, preuves, 0, certification, positive]])).

test(preuve_c_moins_vraie_dans_un_code) :-                     % L6 : une réfutation va dans ecartes, jamais dans les preuves d'un code
    muter(maj([codes, 1, satisfaction, preuves, 0, certification, negative], true), D),
    refuse(D, Es),
    assertion(nomme_un_de(Es, [[codes, 1, satisfaction, preuves, 0, certification, negative], [codes, 1, satisfaction, preuves]])).

test(portee_de_ecartes_autre_que_substitution, [forall(member(P, ["notation", "oeuvre", "globale"]))]) :-
    muter(maj([ecartes, 0, portee], P), D), refuse(D, Es), assertion(nomme(Es, [ecartes, 0, portee])).

test(un_code_en_double) :-                                     % E6 : une seule fois par document
    doc_conforme(D0), get_dict(codes, D0, [C1|Reste]),
    maj([codes], [C1, C1|Reste], D0, D),
    refuse(D, Es), assertion(nomme_un_de(Es, [[codes, 1, notation], [codes, 0, notation], [codes]])).

test(un_code_en_double_meme_notation_autres_champs) :-         % limite : seule la notation se répète
    muter(maj([codes, 1, notation], "25F23(LION)"), D),
    refuse(D, Es), assertion(nomme_un_de(Es, [[codes, 1, notation], [codes, 0, notation], [codes]])).

test(delai_depasse_avec_un_champ_non_nul) :-
    doc_erreur_code(delai_depasse, D0), maj([erreur, champ], "id", D0, D),
    refuse(D, Es), assertion(nomme(Es, [erreur, champ])).

test(interrompu_avec_ecartes_vide_au_lieu_de_null) :-          % « null, et non [] » pour ce qu'il n'a pas pu calculer
    doc_interrompu(D0), maj([ecartes], [], D0, D), refuse(D, Es), assertion(nomme(Es, [ecartes])).

test(interrompu_avec_sans_suffisante_vide) :-
    doc_interrompu(D0), maj([diagnostic], _{sans_suffisante: []}, D0, D),
    refuse(D, Es), assertion(nomme(Es, [diagnostic, sans_suffisante])).

test(ecartes_null_dans_un_document_complet) :-                 % null dit « non calculé » : contradictoire avec un document complet
    muter(maj([ecartes], null), D), refuse(D, Es), assertion(nomme(Es, [ecartes])).

test(delai_doux_absent) :-
    muter(sup([versions, reglages, delai_doux]), D),
    refuse(D, Es), assertion(nomme(Es, [versions, reglages, delai_doux])).

% (ancien nom : delai_doux_autre_que_l_enveloppe ; le vocabulaire fermé est maintenant {noyau, aucun}, la valeur « temps_s »
% reste refusée)
test(delai_doux_autre_que_le_noyau) :-
    muter(maj([versions, reglages, delai_doux], "temps_s"), D),
    refuse(D, Es), assertion(nomme(Es, [versions, reglages, delai_doux])).

test(delai_doux_ancienne_enveloppe_refusee) :-                 % la valeur d'avant le délai transmis au noyau n'est plus du vocabulaire
    muter(maj([versions, reglages, delai_doux], "enveloppe_resoudre_une"), D),
    refuse(D, Es), assertion(nomme(Es, [versions, reglages, delai_doux])).

test(necessaire_texte_du_noyau) :-                             % trois valeurs : true, false, null ; pas le statut du noyau en texte
    muter(maj([codes, 1, satisfaction, necessaire], "incomplet"), D),
    refuse(D, Es), assertion(nomme(Es, [codes, 1, satisfaction, necessaire])).

:- end_tests(precisions_refusees).



% ------------------------------------------------------------------------------------------------------------------
% le protocole 1.1 (NOYAU 0.4, tranche 1) : acceptation de la sortie conforme, de la ligne de base 1.0, refus des mutations

nature_1_1(lecture_sens). nature_1_1(inventaire_non_exhaustif). nature_1_1(connaissance_non_attestee).
nature_1_1(connaissance_contestee). nature_1_1(identite). nature_1_1(designation).

doc_baseline_1_1(Doc) :-
    doc_baseline(D0), maj([protocole], "1.1", D0, D1),
    maj([versions, k_mode], null, D1, D2), maj([versions, langues], null, D2, Doc0), Doc = Doc0.

% maj_1_1(+Liste, +Doc, -Doc) : un document 1.1 dont le code 2 (index 1) a l'hypothèse H, au niveau du code et de sa preuve
avec_hypothese(H, D0, D) :-
    maj([codes, 1, hypotheses], [H], D0, D1), maj([codes, 1, satisfaction, preuves, 0, hypotheses], [H], D1, D).

connaissance(Nature, H) :-
    atom_string(Nature, N),
    H = _{nature: N, contenu: "connaissance(f1,p1,c1)", fait: "f1", provenance: "p1", conditions: "c1"}.

% un document 1.1 dont le code 2 emploie la connaissance de la nature donnée (liste de sa qualification renseignée)
doc_avec_connaissance(Nature, Doc) :-
    doc_conforme_1_1(D0), connaissance(Nature, H), avec_hypothese(H, D0, D1),
    ( Nature == connaissance_non_attestee -> Cle = connaissances_non_attestees ; Cle = connaissances_contestees ),
    maj([codes, 1, qualification, Cle], ["f1"], D1, Doc).

% un code établi, 1.1 (sans hypothèse ; ses listes vides)
doc_avec_etabli_1_1(Doc) :-
    doc_conforme_1_1(D0), etabli(E0), q11(E0.qualification, Q), E = E0.put(qualification, Q),
    maj([codes, 0], E, D0, Doc).

mention_q3("calcul incomplet : d'autres solutions, peut-être sans hypothèse, n'ont pas été cherchées").

% une entrée de diagnostic.preuves_avant_interruption : les preuves trouvées avant l'interruption d'une requête, vérifiées
entree_avant_interruption(Entree) :-
    code_conditionnel_1_1(C), S = C.satisfaction, once(nth0(0, S.preuves, P)), mention_q3(M),
    Entree = _{notation: "41A711", mention: M, preuves: [P]}.

:- begin_tests(protocole_1_1).

test(conforme_1_1_est_acceptee) :-
    doc_conforme_1_1(D), valide(D, Es), assertion(Es == []).

% limite : la sortie 1.0 de noyau-0.3 reste valide (la ligne de base de la comparaison avec 0.3)
test(sortie_1_0_de_noyau_0_3_reste_valide) :-
    doc_conforme(D), assertion(D.protocole == "1.0"), assertion(D.raisonneur == "noyau-0.3"),
    valide(D, Es), assertion(Es == []).

test(baseline_1_1_est_acceptee) :-                             % k_mode et langues : null (la baseline n'a ni K ni langue de requête)
    doc_baseline_1_1(D), valide(D, Es), assertion(Es == []).

test(ligne_d_erreur_1_1_est_acceptee) :-                       % une ligne d'erreur peut ne pas dire k_mode ni langues
    doc_erreur(D0), maj([protocole], "1.1", D0, D), valide(D, Es), assertion(Es == []).

test(six_natures_d_hypothese, [forall(nature_1_1(N))]) :-
    doc_conforme_1_1(D0), atom_string(N, S),
    maj([codes, 1, hypotheses, 0, nature], S, D0, D1),
    maj([codes, 1, satisfaction, preuves, 0, hypotheses, 0, nature], S, D1, D),
    valide(D, Es), assertion(Es == []).

test(connaissance_complete_acceptee, [forall(member(N, [connaissance_non_attestee, connaissance_contestee]))]) :-
    doc_avec_connaissance(N, D), valide(D, Es), assertion(Es == []).

test(etabli_1_1_est_accepte) :-
    doc_avec_etabli_1_1(D), valide(D, Es), assertion(Es == []).

test(k_compile_et_k_historique_acceptes,
     [forall(member(M-O-U, [attestees_seules-[]-normal, complet-[]-normal, historique-[]-normal,
                            historique-["exhaustivite(convention_d30)", "wolf(convention_d30)"]-normal,
                            attestees_seules-[]-tests, complet-[]-tests]))]) :-
    doc_conforme_1_1(D0), atom_string(M, MS), atom_string(U, US),
    maj([versions, k_mode], _{mode: MS, options: O, usage: US}, D0, D),
    valide(D, Es), assertion(Es == []).

test(preuves_avant_interruption_dans_un_document_interrompu) :-
    doc_interrompu_1_1(D0), entree_avant_interruption(E),
    maj([diagnostic], _{sans_suffisante: null, preuves_avant_interruption: [E]}, D0, D),
    valide(D, Es), assertion(Es == []).

test(preuves_avant_interruption_indisponibles_dans_un_document_interrompu) :-   % null : le moteur ne les expose pas
    doc_interrompu_1_1(D0),
    maj([diagnostic], _{sans_suffisante: null, preuves_avant_interruption: null}, D0, D),
    valide(D, Es), assertion(Es == []).

test(preuves_avant_interruption_vides_dans_un_document_complet) :-
    doc_conforme_1_1(D0),
    maj([diagnostic], _{sans_suffisante: [], preuves_avant_interruption: []}, D0, D),
    valide(D, Es), assertion(Es == []).

% --- les refus ---

test(version_inconnue) :-
    doc_conforme_1_1(D0), maj([protocole], "1.9", D0, D), refuse(D, Es), assertion(nomme(Es, [protocole])).    % protocole 1.8 (deux modes) : la 1.8 est connue, la 1.9 est la première inconnue

test(raisonneur_noyau_0_3_avec_protocole_1_1) :-
    doc_conforme_1_1(D0), maj([raisonneur], "noyau-0.3", D0, D), refuse(D, Es), assertion(nomme(Es, [raisonneur])).

test(raisonneur_noyau_0_4_avec_protocole_1_0) :-
    doc_conforme(D0), maj([raisonneur], "noyau-0.4", D0, D), refuse(D, Es), assertion(nomme(Es, [raisonneur])).

champ_obligatoire_1_1([versions, k_mode]).
champ_obligatoire_1_1([versions, langues]).
champ_obligatoire_1_1([versions, k_mode, mode]).
champ_obligatoire_1_1([versions, k_mode, options]).
champ_obligatoire_1_1([versions, k_mode, usage]).
champ_obligatoire_1_1([versions, langues, texte]).
champ_obligatoire_1_1([versions, langues, requete]).
champ_obligatoire_1_1([codes, 1, qualification, postulats]).
champ_obligatoire_1_1([codes, 1, qualification, connaissances_non_attestees]).
champ_obligatoire_1_1([codes, 1, qualification, connaissances_contestees]).

test(champ_manquant_1_1, [forall(champ_obligatoire_1_1(P))]) :-
    doc_conforme_1_1(D0), sup(P, D0, D), refuse(D, Es), assertion(nomme(Es, P)).

test(k_mode_nul_avec_le_noyau) :-
    doc_conforme_1_1(D0), maj([versions, k_mode], null, D0, D), refuse(D, Es), assertion(nomme(Es, [versions, k_mode])).

test(k_mode_non_nul_avec_la_baseline) :-
    doc_baseline_1_1(D0), maj([versions, k_mode], _{mode: "historique", options: [], usage: "normal"}, D0, D),
    refuse(D, Es), assertion(nomme(Es, [versions, k_mode])).

test(langues_non_nulles_avec_la_baseline) :-
    doc_baseline_1_1(D0), maj([versions, langues], _{texte: "fr", requete: "fr"}, D0, D),
    refuse(D, Es), assertion(nomme(Es, [versions, langues])).

test(mode_de_k_hors_vocabulaire) :-
    doc_conforme_1_1(D0), maj([versions, k_mode, mode], "tout", D0, D), refuse(D, Es),
    assertion(nomme(Es, [versions, k_mode, mode])).

test(usage_de_k_hors_vocabulaire) :-
    doc_conforme_1_1(D0), maj([versions, k_mode, usage], "essai", D0, D), refuse(D, Es),
    assertion(nomme(Es, [versions, k_mode, usage])).

test(k_compile_avec_options, [forall(member(M, ["attestees_seules", "complet"]))]) :-   % un K compilé n'a pas d'option
    doc_conforme_1_1(D0), maj([versions, k_mode], _{mode: M, options: ["exhaustivite(convention_d30)"], usage: "normal"}, D0, D),
    refuse(D, Es), assertion(nomme(Es, [versions, k_mode, options])).

test(k_historique_n_est_pas_un_k_d_essai) :-
    doc_conforme_1_1(D0), maj([versions, k_mode], _{mode: "historique", options: [], usage: "tests"}, D0, D),
    refuse(D, Es), assertion(nomme(Es, [versions, k_mode, usage])).

test(k_mode_champ_inconnu) :-                                  % schéma fermé
    doc_conforme_1_1(D0), maj([versions, k_mode, convention], "d30", D0, D), refuse(D, Es),
    assertion(nomme(Es, [versions, k_mode, convention])).

test(langue_du_texte_inconnue) :-
    doc_conforme_1_1(D0), maj([versions, langues, texte], "de", D0, D), refuse(D, Es),
    assertion(nomme(Es, [versions, langues, texte])).

test(langue_de_requete_inconnue) :-
    doc_conforme_1_1(D0), maj([versions, langues, requete], "xx", D0, D), refuse(D, Es),
    assertion(nomme(Es, [versions, langues, requete])).

test(nature_de_la_1_0_refusee_en_1_1, [forall(member(N, ["sens_suppose", "connaissance_non_attestee_1_0", "autre"]))]) :-
    doc_conforme_1_1(D0), maj([codes, 1, hypotheses, 0, nature], N, D0, D),
    refuse(D, Es), assertion(nomme(Es, [codes, 1, hypotheses, 0, nature])).

test(nature_de_la_1_1_refusee_en_1_0, [forall(nature_1_1(N))]) :-    % le vocabulaire de la 1.0 reste celui de la 1.0
    atom_string(N, S), doc_conforme(D0), maj([codes, 1, hypotheses, 0, nature], S, D0, D),
    refuse(D, Es), assertion(nomme(Es, [codes, 1, hypotheses, 0, nature])).

test(fait_sans_provenance) :-
    doc_avec_connaissance(connaissance_non_attestee, D0), sup([codes, 1, hypotheses, 0, provenance], D0, D1),
    sup([codes, 1, satisfaction, preuves, 0, hypotheses, 0, provenance], D1, D),
    refuse(D, Es), assertion(nomme_un_de(Es, [[codes, 1, hypotheses, 0, provenance], [codes, 1, hypotheses, 0]])).

test(fait_sur_une_hypothese_de_lecture) :-                     % fait, provenance, conditions : seulement une hypothèse de connaissance
    doc_conforme_1_1(D0), connaissance(connaissance_non_attestee, H0), H = H0.put(nature, "lecture_sens"),
    avec_hypothese(H, D0, D), refuse(D, Es), assertion(nomme(Es, [codes, 1, hypotheses, 0, fait])).

test(fait_hors_de_la_liste_de_sa_nature, [forall(member(N, [connaissance_non_attestee, connaissance_contestee]))]) :-
    doc_avec_connaissance(N, D0),
    ( N == connaissance_non_attestee -> L = connaissances_non_attestees ; L = connaissances_contestees ),
    maj([codes, 1, qualification, L], [], D0, D), refuse(D, Es), assertion(nomme(Es, [codes, 1, qualification])).

test(entree_de_liste_sans_hypothese) :-                        % une connaissance « employée » que nulle hypothèse du code n'a
    muter_1_1(maj([codes, 1, qualification, connaissances_non_attestees], ["zz"]), D),
    refuse(D, Es), assertion(nomme(Es, [codes, 1, qualification, connaissances_non_attestees])).

test(liste_de_qualification_nulle_en_1_1, [forall(member(K, [connaissances_non_attestees, connaissances_contestees]))]) :-
    muter_1_1(maj([codes, 1, qualification, K], null), D), refuse(D, Es), assertion(nomme(Es, [codes, 1, qualification, K])).

test(liste_de_qualification_nulle_reste_valide_en_1_0) :-      % null : l'indisponible de noyau-0.3
    doc_conforme(D0), maj([codes, 1, qualification, connaissances_non_attestees], null, D0, D),
    valide(D, Es), assertion(Es == []).

test(postulats_non_liste) :-
    muter_1_1(maj([codes, 1, qualification, postulats], "p"), D), refuse(D, Es),
    assertion(nomme(Es, [codes, 1, qualification, postulats])).

test(postulats_doublon) :-
    muter_1_1(maj([codes, 1, qualification, postulats], ["p", "p"]), D), refuse(D, Es),
    assertion(nomme(Es, [codes, 1, qualification, postulats, 1])).

test(postulats_dans_un_document_1_0) :-                        % champ de la 1.1 seulement
    doc_conforme(D0), maj([codes, 1, qualification, postulats], [], D0, D), refuse(D, Es),
    assertion(nomme(Es, [codes, 1, qualification, postulats])).

test(k_d_essai_rend_un_code_exploitable) :-                    % usage tests : aucun code exploitable (jugements d'essai)
    doc_avec_etabli_1_1(D0), maj([versions, k_mode, usage], "tests", D0, D),
    refuse(D, Es), assertion(nomme(Es, [codes, 0, exploitabilite, exploitable])).

test(k_d_essai_sans_code_exploitable_est_accepte) :-
    doc_avec_etabli_1_1(D0), maj([versions, k_mode, usage], "tests", D0, D1),
    maj([codes, 0, exploitabilite], _{exploitable: false, raison: "K d'essai : jugements non validés"}, D1, D),
    valide(D, Es), assertion(Es == []).

% Q3
test(preuves_avant_interruption_manquantes_en_1_1) :-
    doc_conforme_1_1(D0), maj([diagnostic], _{sans_suffisante: []}, D0, D),
    refuse(D, Es), assertion(nomme_un_de(Es, [[diagnostic, preuves_avant_interruption], [diagnostic]])).

test(preuves_avant_interruption_dans_un_diagnostic_1_0) :-
    doc_conforme(D0), maj([diagnostic], _{sans_suffisante: [], preuves_avant_interruption: []}, D0, D),
    refuse(D, Es), assertion(nomme_un_de(Es, [[diagnostic, preuves_avant_interruption], [diagnostic]])).

test(preuves_avant_interruption_dans_un_document_complet) :-   % rien n'a été interrompu
    doc_conforme_1_1(D0), entree_avant_interruption(E),
    maj([diagnostic], _{sans_suffisante: [], preuves_avant_interruption: [E]}, D0, D),
    refuse(D, Es), assertion(nomme(Es, [diagnostic, preuves_avant_interruption])).

test(preuves_avant_interruption_nulles_dans_un_document_complet) :-
    doc_conforme_1_1(D0), maj([diagnostic], _{sans_suffisante: [], preuves_avant_interruption: null}, D0, D),
    refuse(D, Es), assertion(nomme(Es, [diagnostic, preuves_avant_interruption])).

test(preuves_avant_interruption_sans_la_mention) :-
    doc_interrompu_1_1(D0), entree_avant_interruption(E0), E = E0.put(mention, "des preuves"),
    maj([diagnostic], _{sans_suffisante: null, preuves_avant_interruption: [E]}, D0, D),
    refuse(D, Es), assertion(nomme(Es, [diagnostic, preuves_avant_interruption, 0, mention])).

test(preuves_avant_interruption_entree_sans_mention) :-
    doc_interrompu_1_1(D0), entree_avant_interruption(E0), del_dict(mention, E0, _, E),
    maj([diagnostic], _{sans_suffisante: null, preuves_avant_interruption: [E]}, D0, D),
    refuse(D, Es), assertion(nomme(Es, [diagnostic, preuves_avant_interruption, 0, mention])).

test(preuves_avant_interruption_entree_sans_preuve) :-
    doc_interrompu_1_1(D0), entree_avant_interruption(E0), E = E0.put(preuves, []),
    maj([diagnostic], _{sans_suffisante: null, preuves_avant_interruption: [E]}, D0, D),
    refuse(D, Es), assertion(nomme(Es, [diagnostic, preuves_avant_interruption, 0, preuves])).

test(preuves_avant_interruption_hors_de_codes) :-              % une preuve avant interruption n'est pas un code : pas de champ de statut
    doc_interrompu_1_1(D0), entree_avant_interruption(E0), E = E0.put(statut, "conditionnel"),
    maj([diagnostic], _{sans_suffisante: null, preuves_avant_interruption: [E]}, D0, D),
    refuse(D, Es), assertion(nomme(Es, [diagnostic, preuves_avant_interruption, 0, statut])).

:- end_tests(protocole_1_1).

muter_1_1(Op, Doc) :- doc_conforme_1_1(Doc0), ( Op = maj(P, V) -> maj(P, V, Doc0, Doc) ; Op = sup(P) -> sup(P, Doc0, Doc) ).

% ------------------------------------------------------------------------------------------------------------------
% le code de sortie (4e précision) : oedipamaas:code_de_sortie(+Lignes, -Code)
% « le code de sortie vaut 1 dès qu'un document est en `sortie_non_conforme` ou en `erreur_interne`, en mode `--texte`
% comme en lot » ; 0 sinon (2 est réservé aux erreurs d'usage, qui n'ont pas de ligne)

ligne_avec_erreur(Code, _{protocole: "1.0", document: "d", erreur: _{code: Code, champ: null, message: "m"}}).

:- begin_tests(code_de_sortie).

test(un_pour_chaque_code_de_la_liste, [forall(member(C, ["erreur_interne", "sortie_non_conforme"]))]) :-
    ligne_avec_erreur(C, L), oedipamaas:code_de_sortie([L], Code), assertion(Code == 1).

test(zero_pour_les_autres_codes_d_erreur, [forall(( codes_d_entree(E), codes_de_traitement(T), append(E, T, L0),
                                                    member(A, L0), \+ memberchk(A, [erreur_interne, sortie_non_conforme]) ))]) :-
    atom_string(A, C), ligne_avec_erreur(C, L), oedipamaas:code_de_sortie([L], Code), assertion(Code == 0).

test(zero_sans_erreur) :-
    doc_conforme(D), oedipamaas:code_de_sortie([D], Code), assertion(Code == 0).

test(zero_sans_document) :-                                    % limite
    oedipamaas:code_de_sortie([], Code), assertion(Code == 0).

test(un_document_en_erreur_dans_un_lot_donne_un) :-
    doc_conforme(D), ligne_avec_erreur("sortie_non_conforme", L), ligne_avec_erreur("id_manquant", L2),
    oedipamaas:code_de_sortie([D, L2, L, D], Code), assertion(Code == 1).

test(un_lot_d_erreurs_d_entree_donne_zero) :-
    ligne_avec_erreur("id_manquant", L1), ligne_avec_erreur("delai_depasse", L2), ligne_avec_erreur("analyse_impossible", L3),
    oedipamaas:code_de_sortie([L1, L2, L3], Code), assertion(Code == 0).

test(relecture_json_donne_le_meme_code) :-                     % les lignes peuvent être des dicts relus du JSON
    ligne_avec_erreur("erreur_interne", L), with_output_to(string(S), json_write_dict(current_output, L, [width(0)])),
    atom_json_dict(S, L2, []), oedipamaas:code_de_sortie([L2], Code), assertion(Code == 1).

:- end_tests(code_de_sortie).

% ------------------------------------------------------------------------------------------------------------------
% sortie_noyau sur un terme du noyau fabriqué : un code `rejete_par_le_verificateur` et ses preuves (4e précision : « les
% preuves sont restituées comme les autres, avec leur certification »). Le terme est écrit ici d'après le format de
% codage.pl (code(Notation, Statut, Detail, annexe(Complet, Necessaire)), Detail : la liste des preuves du noyau,
% preuve(_, _, _, Sigma, _, Hypotheses)) ; la notation est tirée de l'index des requêtes compilées de la base.

configure_base :- getenv('OEDIPAMAAS_BASE', _).

preparer_noyau :-
    base(B), oedipamaas:charger_noyau(B),
    oedipamaas:choisir_k(_{}, _),                % le K historique par son adaptateur (sans convention) : le module de la traduction
    once(requetes_index:requete_compilee(N, fr, _, _, _, compilee, _, _)),
    retractall(notation_d_essai(_)), assertz(notation_d_essai(N)).
:- dynamic notation_d_essai/1.

% noyau 0.4 : une hypothèse est hyp(Nature, Contenu) (NOYAU 0.4, § 2) ; l'ancienne forme sens_suppose(un_sens) est refusée par la
% traduction (test hypothese_a_l_ancienne_forme_refusee)
terme_rejete(N, code(N, rejete_par_le_verificateur, [P1, P2], annexe(complet, etablie))) :-
    P1 = preuve(p1, [noyau(n), connaissances(c), graphe(g), langues(fr, fr)], r, [v(x)-e_1], [], []),
    P2 = preuve(p2, [noyau(n), connaissances(c), graphe(g), langues(fr, fr)], r, [v(x)-e_2], [],
                [hyp(lecture_sens, sens_suppose(o, w, t))]).

traduit(Terme, J, Res) :-
    kctx_de(adaptateur_historique, "normal", KC),
    sortie_noyau:codes_vers_json(fr, reglage(300000, 30000, []), [Terme], KC, Res),
    Res = sortie(Js, _, _, _), Js = [J].

:- begin_tests(sortie_noyau_rejete, [condition(configure_base), setup(preparer_noyau)]).

% lire(+Dict, +Chemin, -Valeur) : sans notation fonctionnelle (qui s'évalue avant le but qui la contient)
lire(D, [], D) :- !.
lire(D, [K|Ks], V) :- get_dict(K, D, X), lire(X, Ks, V).

test(un_code_rejete_garde_son_statut_et_ses_preuves) :-
    notation_d_essai(N), terme_rejete(N, T), traduit(T, J, _),
    lire(J, [satisfaction, statut], St), assertion(St == "rejete_par_le_verificateur"),
    lire(J, [satisfaction, preuves], Ps), assertion(length(Ps, 2)),
    forall(member(P, Ps),
           ( lire(P, [certification], Ce), assertion(is_dict(Ce)),
             lire(Ce, [positive], CP), assertion(( CP == true ; CP == false )),
             lire(Ce, [negative], CN), assertion(( CN == true ; CN == false )),
             lire(P, [derivation], De), assertion(is_dict(De)), lire(P, [belnap], B), assertion(string(B)),
             assertion(get_dict(hypotheses, P, _)), assertion(get_dict(referents, P, _)), assertion(get_dict(terme, P, _)) )).

test(les_hypotheses_d_une_preuve_rejetee_sont_restituees) :-
    notation_d_essai(N), terme_rejete(N, T), traduit(T, J, _),
    lire(J, [satisfaction, preuves], Ps), nth0(1, Ps, P2),
    lire(P2, [hypotheses], Hs2), assertion(length(Hs2, 1)),
    Hs2 = [H], lire(H, [nature], Nat), assertion(Nat == "lecture_sens"),
    lire(H, [contenu], Ct), assertion(Ct == "sens_suppose(o,w,t)"),
    lire(J, [hypotheses], Hc), assertion(length(Hc, 1)).

test(un_code_rejete_a_une_preuve_rejetee_avec_c_plus_faux) :-
    % 5e précision : chaque preuve porte son verdict ; C+ vrai exige `accepte` ; une preuve rejetée a C+ faux et reste
    % restituée. Le code est rejeté : au moins une de ses preuves ne l'est pas `accepte`.
    notation_d_essai(N), terme_rejete(N, T), traduit(T, J, _),
    lire(J, [satisfaction, preuves], Ps),
    forall(member(P, Ps),
           ( lire(P, [verificateur], V), assertion(memberchk(V, ["accepte", "rejete", "non_verifie"])),
             lire(P, [certification, positive], CP),
             (   CP == true -> assertion(V == "accepte") ; true ),
             (   V == "accepte" -> true ; assertion(CP == false) ),
             lire(P, [certification, negative], CN), assertion(CN == false) )),
    assertion(( member(P, Ps), lire(P, [verificateur], V), V \== "accepte" )).

test(un_code_rejete_n_est_pas_exploitable) :-
    notation_d_essai(N), terme_rejete(N, T), traduit(T, J, _),
    lire(J, [exploitabilite, exploitable], Ex), assertion(Ex == false).

test(le_document_du_code_rejete_est_conforme_au_validateur) :-
    notation_d_essai(N), terme_rejete(N, T), traduit(T, J, sortie(_, Ecartes, _, Complet)),
    doc_conforme_1_1(D00), maj([codes], [J], D00, D0a), en_1_8(D0a, D0), maj([ecartes], Ecartes, D0, D2),
    maj([complet], Complet, D2, D),
    valide(D, Es), assertion(Es == []).

test(le_terme_sans_preuves_n_est_pas_traduit_en_silence) :-    % négatif : un détail qui n'est pas une liste de preuves est une erreur
    notation_d_essai(N), kctx_de(adaptateur_historique, "normal", KC),
    catch(sortie_noyau:codes_vers_json(fr, reglage(300000, 30000, []),
                                       [code(N, rejete_par_le_verificateur, pas_une_liste, annexe(complet, etablie))], KC, _),
          error(type_error(_, _), _), Erreur = oui),
    assertion(Erreur == oui).

:- end_tests(sortie_noyau_rejete).

% ------------------------------------------------------------------------------------------------------------------
% sortie_noyau, version 1.1 : les hypothèses {nature, contenu}, la qualification, les verdicts, les preuves avant interruption

vs_preuve(P) :- P = preuve(_, [noyau(n), connaissances(c), graphe(g), langues(fr, fr)], r, _, [], _).

terme_conditionnel(N, Hyp, code(N, conditionnel, [P], annexe(complet, etablie_sous_hypotheses))) :-
    P = preuve(p3, [noyau(n), connaissances(c), graphe(g), langues(fr, fr)], r, [v(x)-e_3], [], [Hyp]).

verdict(P, V, H-V) :- variant_sha1(P, H).

:- begin_tests(sortie_noyau_1_1, [condition(configure_base), setup(preparer_noyau)]).

test(hypothese_a_l_ancienne_forme_refusee) :-                  % pas de repli : sens_suppose(_) seul n'est plus une hypothèse
    notation_d_essai(N), kctx_de(adaptateur_historique, "normal", KC),
    T = code(N, conditionnel, [preuve(p, [noyau(n), connaissances(c), graphe(g), langues(fr, fr)], r, [v(x)-e], [], [sens_suppose(un_sens)])],
             annexe(complet, etablie_sous_hypotheses)),
    catch(sortie_noyau:codes_vers_json(fr, reglage(300000, 30000, []), [T], KC, _), error(domain_error(D, _), _), Err = D),
    assertion(Err == hypothese_du_noyau_0_4).

test(nature_hors_de_la_liste_refusee) :-
    notation_d_essai(N), kctx_de(adaptateur_historique, "normal", KC),
    terme_conditionnel(N, hyp(inventee, x), T),
    catch(sortie_noyau:codes_vers_json(fr, reglage(300000, 30000, []), [T], KC, _), error(domain_error(D, _), _), Err = D),
    assertion(Err == nature_d_hypothese).

test(les_six_natures_sont_traduites, [forall(nature_1_1(Nat))]) :-
    notation_d_essai(N), kctx_de(adaptateur_historique, "normal", KC),
    ( memberchk(Nat, [connaissance_non_attestee, connaissance_contestee]) -> Ct = connaissance(f1, p1, c1) ; Ct = x(1) ),
    terme_conditionnel(N, hyp(Nat, Ct), T),
    sortie_noyau:codes_vers_json(fr, reglage(300000, 30000, []), [T], KC, sortie([J], _, _, _)),
    atom_string(Nat, S), [H0] = J.hypotheses, assertion(H0.nature == S), assertion(string(H0.contenu)),
    assertion(J.satisfaction.statut == "conditionnel").

test(une_hypothese_de_connaissance_dit_fait_provenance_conditions) :-
    notation_d_essai(N), kctx_de(adaptateur_historique, "normal", KC),
    terme_conditionnel(N, hyp(connaissance_non_attestee, connaissance(sens(fr, n, lion, 1), prov(a), [cond(b)])), T),
    sortie_noyau:codes_vers_json(fr, reglage(300000, 30000, []), [T], KC, sortie([J], _, _, Complet)),
    [H] = J.hypotheses,
    assertion(H.nature == "connaissance_non_attestee"),
    assertion(H.fait == "sens(fr,n,lion,1)"), assertion(H.provenance == "prov(a)"), assertion(H.conditions == "[cond(b)]"),
    assertion(J.qualification.connaissances_non_attestees == ["sens(fr,n,lion,1)"]),
    assertion(J.qualification.connaissances_contestees == []),
    assertion(J.qualification.postulats == []),
    doc_conforme_1_1(D00), maj([codes], [J], D00, D0a), en_1_8(D0a, D0), maj([ecartes], [], D0, D2), maj([complet], Complet, D2, D),
    valide(D, Es), assertion(Es == []).

test(une_hypothese_de_lecture_n_ajoute_rien_a_la_qualification) :-
    notation_d_essai(N), kctx_de(adaptateur_historique, "normal", KC),
    terme_conditionnel(N, hyp(lecture_sens, sens_suppose(o, w, t)), T),
    sortie_noyau:codes_vers_json(fr, reglage(300000, 30000, []), [T], KC, sortie([J], _, _, _)),
    [H] = J.hypotheses, assertion(\+ get_dict(fait, H, _)),
    assertion(J.qualification.connaissances_non_attestees == []), assertion(J.qualification.connaissances_contestees == []).

test(un_k_d_essai_n_est_jamais_exploitable) :-
    sortie_noyau:exploitabilite(etabli, [], compilee, true, true, "tests", X),
    assertion(X.exploitable == false), assertion(sub_string(X.raison, _, _, _, "essai")).

test(le_meme_etabli_est_exploitable_avec_un_k_normal) :-       % contrôle négatif du test précédent : seul l'usage change
    sortie_noyau:exploitabilite(etabli, [], compilee, true, true, "normal", X),
    assertion(X.exploitable == true).

% --- la vérification non commencée : un code incomplet, non un code rejeté ---
test(preuve_non_verifiee_apres_l_echeance_donne_un_code_incomplet) :-
    notation_d_essai(N), terme_rejete(N, T), kctx_de(adaptateur_historique, "normal", KC),
    T = code(_, _, [P1, P2], _), verdict(P1, "accepte", V1), verdict(P2, "non_verifie", V2),
    sortie_noyau:codes_vers_json(fr, reglage(300000, 30000, [], [V1, V2]), [T], KC, sortie([J], _, _, Complet)),
    assertion(J.satisfaction.statut == "incomplet"),
    assertion(Complet == false), assertion(J.complet == false),
    % 1.3 (SPEC F-27 § 4, exception de reclasser/3) : le code reclassé parce que sa vérification n'a pas été commencée garde sa
    % nécessaire telle que calculée (elle ne dépend pas de la vérification) ; ici, Q_n établie au terme d'un calcul complet
    assertion(J.satisfaction.necessaire == true), assertion(J.satisfaction.necessaire_etat == "calculee"),
    assertion(J.exploitabilite.exploitable == false),
    findall(Vd, ( member(Pj, J.satisfaction.preuves), Vd = Pj.verificateur ), Vs), assertion(Vs == ["accepte", "non_verifie"]),
    % C+ : vrai pour la preuve acceptée sans hypothèse, faux pour la preuve non vérifiée (jamais certifiée sans verdict)
    findall(Cp, ( member(Pj, J.satisfaction.preuves), Cp = Pj.certification.positive ), Cps), assertion(Cps == [true, false]),
    ( member(R, J.raisons_non_etablissement), R.code == "budget_interrompu"
    -> assertion(R.detail.phase == "verification") ; assertion(fail) ),
    % le second code du document écrit à la main est un conditionnel incomplet, preuve acceptée de classe mot_egal_type (aucun appui
    % lexical) : usage exploratoire (règle 3 de USAGES_SORTIE, le code n'étant pas complet)
    doc_interrompu_1_1(D00),
    maj([codes, 1, usage], _{classe: "exploratoire", appui_lexical: "mot_egal_type", raison: "règle 3 : statut conditionnel, au moins une preuve acceptée",
                             nature: "presentation"}, D00, D0b),
    maj([codes, 1, satisfaction, preuves, 0, appui_lexical], "mot_egal_type", D0b, D0c), maj([codes, 0], J, D0c, D0d), en_1_8(D0d, D0),
    D = D0,
    valide(D, Es), assertion(Es == []).

test(une_preuve_rejetee_garde_le_code_rejete) :-               % contrôle négatif : un verdict « rejete » prime sur les non vérifiées
    notation_d_essai(N), terme_rejete(N, T), kctx_de(adaptateur_historique, "normal", KC),
    T = code(_, _, [P1, P2], _), verdict(P1, "rejete", V1), verdict(P2, "non_verifie", V2),
    sortie_noyau:codes_vers_json(fr, reglage(300000, 30000, [], [V1, V2]), [T], KC, sortie([J], _, _, _)),
    assertion(J.satisfaction.statut == "rejete_par_le_verificateur").

test(sans_verdict_noté_le_code_reste_rejete) :-                % aucun verdict noté : la traduction ne conclut pas à l'interruption
    notation_d_essai(N), terme_rejete(N, T), kctx_de(adaptateur_historique, "normal", KC),
    sortie_noyau:codes_vers_json(fr, reglage(300000, 30000, [], []), [T], KC, sortie([J], _, _, _)),
    assertion(J.satisfaction.statut == "rejete_par_le_verificateur").

% --- Q3 ---
test(les_preuves_avant_interruption_portent_la_mention_et_leurs_verdicts) :-
    notation_d_essai(N), terme_conditionnel(N, hyp(lecture_sens, sens_suppose(o, w, t)), code(_, _, [P], _)),
    verdict(P, "accepte", V), mention_q3(M),
    sortie_noyau:preuves_avant_interruption_json([V], [pi(N, [P])], [E]),
    format(string(NS), "~w", [N]),
    assertion(E.notation == NS), assertion(E.mention == M), assertion(length(E.preuves, 1)),
    [PJ] = E.preuves, assertion(PJ.verificateur == "accepte"), assertion(length(PJ.hypotheses, 1)),
    assertion(\+ get_dict(statut, E, _)).

test(une_preuve_avant_interruption_sans_verdict_est_non_verifiee) :-
    notation_d_essai(N), terme_conditionnel(N, hyp(lecture_sens, sens_suppose(o, w, t)), code(_, _, [P], _)),
    sortie_noyau:preuves_avant_interruption_json([], [pi(N, [P])], [E]),
    [PJ] = E.preuves, assertion(PJ.verificateur == "non_verifie"), assertion(PJ.certification.positive == false).

test(une_entree_sans_preuve_est_refusee) :-
    notation_d_essai(N),
    catch(sortie_noyau:preuves_avant_interruption_json([], [pi(N, [])], _), error(domain_error(preuves, _), _), Err = oui),
    assertion(Err == oui).

test(aucune_preuve_avant_interruption) :-
    sortie_noyau:preuves_avant_interruption_json([], [], J), assertion(J == []).

:- end_tests(sortie_noyau_1_1).

% ------------------------------------------------------------------------------------------------------------------
% l'entrée : la commande, lancée comme processus

racine(R) :- dossier_des_tests(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R).

commande(Args, Exit, Out, Err) :-
    racine(R), directory_file_path(R, 'oedipamaas/socle/commande.pl', Cmd),
    setup_call_cleanup(
        process_create(path(swipl), [Cmd|Args],
                       [stdout(pipe(O)), stderr(pipe(E)), process(Pid), cwd(R), environment(['LANG'='C.UTF-8'])]),
        ( read_string(O, _, Out), read_string(E, _, Err), process_wait(Pid, S) ),
        ( close(O), close(E) )),
    ( S = exit(Exit) -> true ; Exit = S ).

configure :- getenv('OEDIPAMAAS_BASE', _), getenv('OEDIPAMAAS_UDPIPE', _), getenv('OEDIPAMAAS_MODELES', _).

base(B) :- ( getenv('OEDIPAMAAS_BASE', B) -> true ; B = '/nonexistent' ).

:- begin_tests(options_de_la_commande).

test(option_inconnue_donne_le_code_2, [forall(member(O, [['--inconnue', '1'], ['--budjet', '5'], ['-z']]))]) :-
    base(B), append(['--base', B, '--texte', 'x'], O, Args),
    commande(Args, Exit, Out, Err),
    assertion(Exit == 2),
    assertion(\+ sub_string(Err, _, _, _, "Unhandled")),
    assertion(\+ sub_string(Err, _, _, _, "raised exception")),
    assertion(\+ sub_string(Err, _, _, _, "user:main")),             % § 1, défaut 9 : plus d'exception brute
    assertion(\+ sub_string(Err, _, _, _, "[Thread main]")),
    assertion(Out == "").

test(option_inconnue_apres_les_options_valides) :-             % limite : l'option fautive n'est pas la première
    base(B), commande(['--base', B, '--texte', 'x', '--langue', 'fr', '--inconnue'], Exit, _, _),
    assertion(Exit == 2).

test(sans_base_donne_le_code_2) :-                             % existant : --base est requis ; ne change pas
    commande(['--texte', 'x'], Exit, _, _), assertion(Exit == 2).

:- end_tests(options_de_la_commande).

lire_lignes(F, Ls) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_toutes(S, Ls), close(S)).
lire_toutes(S, Ls) :-
    read_line_to_string(S, L),
    ( L == end_of_file -> Ls = [] ; L == "" -> lire_toutes(S, Ls) ; Ls = [L|R], lire_toutes(S, R) ).

:- dynamic lot_sortie/1.

% le lot : des documents (numérotés 1.. dans l'ordre de la sortie) et des lignes vides (`vide`), qui ne sont pas des documents
lot_entree([ doc('{"id": "a", "texte": "Un lion couché près d\'une table.", "langue": "fr"}'),
             doc('{"texte": "Un lion couché près d\'une table.", "langue": "fr"}'),
             vide(''),
             doc('{"id": "c", "texte": "A lion beside a table.", "langue": "en"}'),
             doc('ceci n\'est pas du JSON'),
             doc('{"id": "e5", "langue": "fr"}'),
             vide('   '),
             doc('{"id": null, "texte": "Un lion.", "langue": "fr"}'),
             doc('{"id": {"x": 1}, "texte": "Un lion.", "langue": "fr"}'),
             doc('{"id": 0, "texte": "A lion beside a table.", "langue": "en"}'),
             doc('{"id": "l9", "texte": "Un lion.", "langue": "de"}'),
             doc('{"id": "g10", "texte": "Un lion.", "langue": "fr", "genre": "bizarre"}'),
             doc('{"id": "p11", "texte": "Un lion.", "langue": "fr", "protocole": "2.0"}'),
             doc('{"id": "z", "texte": "A lion beside a table.", "langue": "en", "protocole": "1.0", "genre": "cartel"}'),
             doc('{"id": "", "texte": "Un lion.", "langue": "fr"}'),
             doc('{"id": "o14", "texte": "Un lion.", "langue": "fr", "options": {"budget": 0}}'),
             doc('{"id": "o15", "texte": "Un lion.", "langue": "fr", "options": {"zzz": 1}}'),
             doc('{"id": "n16", "texte": "Un lion.", "langue": "fr", "protocole": "1.1"}'),
             vide('\t') ]).
nombre_de_vides(3).
% attendu, d'après § 3 (3e et 4e précisions) : une ligne de sortie par document, dans l'ordre (les lignes vides n'en donnent
% aucune) ; une erreur {code, champ, message} pour les documents fautifs, avec le code (liste fermée) et le champ en cause
% quand la spécification les désigne. Document 5 : texte absent ; 4 : ligne non JSON (le champ n'est pas désigné).
% ligne_fautive(NumeroDeDocument, CodesAdmis, Champ)
ligne_fautive(2, [id_manquant], id).
ligne_fautive(4, [ligne_illisible], _).
ligne_fautive(5, [texte_absent], texte).
ligne_fautive(6, [id_manquant, id_invalide], id).        % « un id absent, nul ou objet » : manquant ou invalide
ligne_fautive(7, [id_invalide], id).
ligne_fautive(9, [champ_invalide], langue).
ligne_fautive(10, [champ_invalide], genre).
ligne_fautive(11, [protocole_inconnu], protocole).
ligne_fautive(13, [id_invalide], id).                    % 4e précision : « un id vide ("") est id_invalide »
ligne_fautive(14, [champ_invalide], 'options.budget').
ligne_fautive(15, [champ_invalide], 'options.zzz').
ligne_valide(1, "a").  ligne_valide(3, "c").  ligne_valide(8, 0).  ligne_valide(12, "z").
ligne_valide(16, "n16").                                  % la version 1.1 est admise en entrée (comme la 1.0, ligne 12)

preparer_lot :-
    retractall(lot_sortie(_)),
    lot_entree(Ls), tmp_file(protocole, Tmp), atom_concat(Tmp, '.entree.jsonl', E), atom_concat(Tmp, '.sortie.jsonl', S),
    atom_concat(Tmp, '.sortie.manifeste.json', M),
    setup_call_cleanup(open(E, write, O, [encoding(utf8)]), forall(member(L, Ls), ( arg(1, L, T), format(O, "~w~n", [T]) )), close(O)),
    base(B), commande(['--base', B, '--entree', E, '--sortie', S], Exit, _, Err),
    (   Exit == 0 -> true ; format(user_error, "la commande a rendu ~w :~n~w~n", [Exit, Err]) ),
    (   exists_file(S) -> lire_lignes(S, Ss) ; Ss = [] ),
    (   exists_file(M) -> setup_call_cleanup(open(M, read, SM, [encoding(utf8)]), json_read_dict(SM, Man), close(SM)) ; Man = _{} ),
    assertz(lot_sortie(_{exit: Exit, lignes: Ss, manifeste: Man})).

sortie_json(I, D) :-
    lot_sortie(R), nth1(I, R.lignes, L), atom_json_dict(L, D, []).

nombre_de_documents(N) :- lot_entree(Ls), findall(x, member(doc(_), Ls), Xs), length(Xs, N).

:- begin_tests(entree_fautive, [condition(configure), setup(preparer_lot)]).

test(le_lot_continue_apres_une_ligne_fautive) :-
    lot_sortie(R), nombre_de_documents(N),
    assertion(R.exit == 0), length(R.lignes, M), assertion(M == N).

test(ligne_vide_n_est_pas_un_document) :-                      % 4e précision : aucune ligne de sortie ; manifeste.lignes_vides
    lot_sortie(R), nombre_de_vides(V), nombre_de_documents(N),
    assertion(get_dict(lignes_vides, R.manifeste, V)),
    assertion(R.manifeste.documents == N).

test(le_manifeste_compte_les_erreurs) :-
    lot_sortie(R), aggregate_all(count, ligne_fautive(_, _, _), NF),
    assertion(R.manifeste.erreurs == NF).

test(ligne_fautive_donne_une_erreur_pour_ce_document, [forall(ligne_fautive(I, _, _))]) :-
    sortie_json(I, D), assertion(get_dict(erreur, D, _)), get_dict(erreur, D, E), assertion(is_dict(E)).

test(l_erreur_est_code_champ_message, [forall(ligne_fautive(I, _, _))]) :-
    sortie_json(I, D), E = D.erreur,
    assertion(string(E.code)), assertion(E.code \== ""), assertion(string(E.message)), assertion(E.message \== ""),
    assertion(get_dict(champ, E, _)).

test(l_erreur_a_le_code_attendu, [forall(ligne_fautive(I, Codes, _))]) :-    % le code, pas seulement le champ
    sortie_json(I, D), atom_string(C, D.erreur.code), assertion(memberchk(C, Codes)).

test(le_code_d_erreur_d_entree_est_de_la_liste_fermee, [forall(ligne_fautive(I, _, _))]) :-
    sortie_json(I, D), atom_string(C, D.erreur.code), codes_d_entree(L), assertion(memberchk(C, L)).

test(l_erreur_nomme_le_champ_en_cause, [forall(( ligne_fautive(I, _, Ch), nonvar(Ch) ))]) :-
    sortie_json(I, D), atom_string(Ch, ChS), assertion(D.erreur.champ == ChS).

test(une_ligne_en_erreur_n_a_pas_de_codes, [forall(ligne_fautive(I, _, _))]) :-
    sortie_json(I, D), ( get_dict(codes, D, C) -> assertion(( C == null ; C == [] )) ; true ).

test(ligne_valide_n_est_pas_arretee_par_les_fautives, [forall(ligne_valide(I, Id))]) :-
    % la commande écrit la version 1.8 du protocole (deux modes), quelle que soit la version déclarée par la ligne d'entrée (1.0 à 1.8)
    sortie_json(I, D), assertion(D.erreur == null), assertion(D.protocole == "1.8"), assertion(is_list(D.codes)),
    ( Id == 0 -> assertion(( D.document == 0 ; D.document == "0" )) ; assertion(D.document == Id) ).

test(les_documents_valides_du_lot_sont_conformes, [forall(ligne_valide(I, _))]) :-
    sortie_json(I, D), valide(D, Es), assertion(Es == []).

test(les_lignes_en_erreur_sont_conformes_au_validateur, [forall(ligne_fautive(I, _, _))]) :-
    sortie_json(I, D), valide(D, Es), assertion(Es == []).

:- end_tests(entree_fautive).
