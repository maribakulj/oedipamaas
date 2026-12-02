/*  Le protocole JSON/JSONL, version 1.0 (docs/INTEGRATION_NOYAU.md, § 3) : l'entrée d'un document, et le validateur de
    schéma de la sortie. Le module ne dépend ni du lecteur ni du noyau : il ne lit que des dicts (json_read_dict).

    lire_entree(+Dict, -Resultat, +GenreParDefaut)
        Resultat : ok(Doc) (Doc : _{id, texte|titre|description, langue, genre, options}, langue et genre en atomes,
                   les options en dict avec budget, delai_ms, diagnostic éventuels)
                   erreur(Code, Champ, Message) pour une ligne fautive (l'entrée est refusée, le lot continue)
        Les six codes d'entrée (liste fermée) : ligne_illisible, protocole_inconnu, id_manquant, id_invalide, texte_absent,
        champ_invalide. Une langue, un genre ou une option invalide est champ_invalide, de champ « langue », « genre » ou
        « options.CLE » ; un id vide est id_invalide. Les champs inconnus de l'entrée sont ignorés (semver : un champ ajouté
        ne casse pas un lecteur 1.0) ; les options inconnues sont refusées.

    valider_sortie(+Dict, -Erreurs)
        Erreurs : [] si le document est conforme, sinon la liste complète des erreur(Champ, Message). Champ est le chemin
        du champ en cause, séparé par « / », les éléments d'une liste numérotés à partir de 1 : 'codes/1/satisfaction/statut'.
        Le document est le JSON relu (chaînes en chaînes, true, false et null en atomes). Le schéma est fermé : tout champ
        hors de la forme est refusé, à chaque niveau.
    valider_manifeste(+Dict, -Erreurs)   le manifeste d'un lot (même forme d'erreurs)

    Le validateur contrôle la présence et le type de chaque champ, les vocabulaires (dont les deux listes fermées de codes
    d'erreur), et les règles de cohérence du § 3 : statut et preuves, hypothèses (celles de chaque preuve, et leur réunion au
    niveau du code), exploitabilité, complétude et interruption, raisons de non-établissement, réfutations, historique.
*/
:- module(protocole, [ version_protocole/1,
                       lire_entree/3,
                       valider_sortie/2,
                       valider_manifeste/2,
                       statuts_noyau/1,
                       statuts_compilation/1,
                       raisonneurs/1,
                       raisons_fournies/1,
                       raisons_t1t2/1,
                       natures_hypotheses/1,
                       phases_couts/1,
                       phases_interruption/1,
                       causes_interruption/1,
                       codes_d_erreur_d_entree/1,
                       codes_d_erreur_de_traitement/1,
                       genres/1,
                       langues/1,
                       delai_par_defaut/1,
                       garde_ms/2
                     ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).

version_protocole("1.0").

% les réglages par défaut (4e précision) : aucune valeur par défaut n'est « sans borne » ; la garde dure vaut le double du
% délai plus 5 000 ms
delai_par_defaut(30000).
garde_ms(Delai, Garde) :- Garde is 2 * Delai + 5000.

% --- Les vocabulaires --------------------------------------------------------------------------------------------------

statuts_noyau([etabli, etablissable, candidat, conditionnel, conditionnel_par_derivation, contradictoire, non_certifie,
               suffisante_ecartee, incomplet, rejete_par_le_verificateur, sans_suffisante, suffisante_mal_formee]).
statuts_compilation([compilee, partielle, non_prise_en_charge]).
raisonneurs(["noyau-0.3", "historique-t1t2"]).
% les raisons que le noyau fournit, dans l'ordre où la sortie les donne ; celles que T1/T2 donnait et que le noyau ne
% fournit pas
raisons_fournies([sans_suffisante, appui_manquant, hypothese_requise, contradiction, non_certifiable, refutation_locale,
                  budget_interrompu, compilation_partielle]).
raisons_t1t2([modalite, alternative, portee, ambigu]).
natures_hypotheses([distinction_supposee, sens_suppose, negation_autre_sens]).
phases_couts([lecture, compilation, indexation, raisonnement, verification]).
phases_interruption([lecture, compilation, satisfaction, verification, traduction]).
causes_interruption([delai, budget]).
genres([titre, cartel, notice, description, savant, inconnu]).
langues([fr, en]).

% les deux listes fermées de codes d'erreur (4e précision)
codes_d_erreur_d_entree([id_manquant, id_invalide, texte_absent, champ_invalide, protocole_inconnu, ligne_illisible]).
codes_d_erreur_de_traitement([analyse_impossible, assertions_invalides, delai_depasse, erreur_historique, erreur_interne,
                              sortie_non_conforme]).
codes_d_erreur(Cs) :-
    codes_d_erreur_d_entree(A), codes_d_erreur_de_traitement(B), append(A, B, Cs).

statuts_avec_preuves([etabli, etablissable, candidat, conditionnel, conditionnel_par_derivation,
                      rejete_par_le_verificateur]).
belnap(["N", "V", "F", "B"]).

% --- L'entrée ----------------------------------------------------------------------------------------------------------

lire_entree(D, R, GenreDefaut) :-
    (   is_dict(D) -> ( entree_(D, GenreDefaut, R0) -> R = R0 ; R = erreur(champ_invalide, '', "entrée non lisible") )
    ;   R = erreur(ligne_illisible, '', "la ligne n'est pas un objet JSON")
    ).

entree_(D, GenreDefaut, R) :-
    (   get_dict(protocole, D, P), P \== null, P \== "1.0"
    ->  R = erreur(protocole_inconnu, protocole, "version du protocole inconnue (attendu : \"1.0\")")
    ;   \+ ( get_dict(id, D, Id0), Id0 \== null )
    ->  R = erreur(id_manquant, id, "id absent ou nul")
    ;   get_dict(id, D, Id), \+ id_valide(Id)
    ->  R = erreur(id_invalide, id, "id : une chaîne non vide ou un entier est attendu")
    ;   champ_texte_invalide(D, Ch)
    ->  R = erreur(champ_invalide, Ch, "chaîne attendue")
    ;   \+ texte_present(D)
    ->  R = erreur(texte_absent, texte, "aucun texte : texte, ou titre et description")
    ;   get_dict(langue, D, L0), L0 \== null, \+ ( string(L0), atom_string(L, L0), langues(Ls), memberchk(L, Ls) )
    ->  R = erreur(champ_invalide, langue, "langue inconnue (fr ou en)")
    ;   get_dict(genre, D, G0), G0 \== null, \+ ( string(G0), atom_string(G, G0), genres(Gs), memberchk(G, Gs) )
    ->  R = erreur(champ_invalide, genre, "genre inconnu (titre, cartel, notice, description, savant, inconnu)")
    ;   options_(D, Os, Ch, Msg), Os == erreur
    ->  R = erreur(champ_invalide, Ch, Msg)
    ;   get_dict(id, D, Id),
        ( get_dict(langue, D, Ls0), Ls0 \== null -> atom_string(La, Ls0) ; La = fr ),
        ( get_dict(genre, D, Gs0), Gs0 \== null -> atom_string(Ge, Gs0) ; Ge = GenreDefaut ),
        options_(D, Os, _, _),
        findall(K-V, ( member(K, [texte, titre, description]), get_dict(K, D, V), V \== null ), Ts),
        dict_pairs(Textes, t, Ts),
        R = ok(Textes.put(_{id: Id, langue: La, genre: Ge, options: Os}))
    ).

id_valide(Id) :- integer(Id), !.
id_valide(Id) :- string(Id), Id \== "".

champ_texte_invalide(D, Ch) :- member(Ch, [texte, titre, description]), get_dict(Ch, D, V), V \== null, \+ string(V), !.

texte_present(D) :-
    member(K, [texte, titre, description]), get_dict(K, D, V), string(V), split_string(V, "", " \t\r\n", [S]), S \== "", !.

% les options : un dict (budget, delai_ms entiers >= 1, diagnostic booléen) ; une option inconnue est refusée, avec le
% champ « options.CLE »
options_(D, Os, Ch, Msg) :-
    (   get_dict(options, D, O), O \== null
    ->  (   \+ is_dict(O) -> Os = erreur, Ch = options, Msg = "objet attendu"
        ;   get_dict(K, O, _), \+ memberchk(K, [budget, delai_ms, diagnostic])
        ->  Os = erreur, atom_concat('options.', K, Ch), Msg = "option inconnue (budget, delai_ms, diagnostic)"
        ;   member(K, [budget, delai_ms]), get_dict(K, O, V), V \== null, \+ ( integer(V), V >= 1 )
        ->  Os = erreur, atom_concat('options.', K, Ch), Msg = "entier >= 1 attendu"
        ;   get_dict(diagnostic, O, B), B \== null, \+ memberchk(B, [true, false])
        ->  Os = erreur, Ch = 'options.diagnostic', Msg = "booléen attendu"
        ;   findall(K-V, ( member(K, [budget, delai_ms, diagnostic]), get_dict(K, O, V), V \== null ), Ps),
            dict_pairs(Os, o, Ps)
        )
    ;   dict_pairs(Os, o, [])
    ), !.

% --- Le validateur : des contrôles qui engendrent chacun leurs erreurs ---------------------------------------------------

valider_sortie(D, Es) :-
    findall(E, racine(D, E), Es0), dedoublonner(Es0, Es).
valider_manifeste(D, Es) :-
    findall(E, manifeste(D, E), Es0), dedoublonner(Es0, Es).

dedoublonner([], []).
dedoublonner([X|Xs], [X|Ys]) :- exclude(==(X), Xs, Zs), dedoublonner(Zs, Ys).

% le chemin d'un enfant
sous('', K, K) :- !.
sous(Ch, K, C) :- atomic_list_concat([Ch, '/', K], C).

err(Ch, Msg, erreur(Ch, Msg)).

% objet(Ch, V, Obligatoires, Facultatifs, E) : V est un objet fermé : ses clés sont celles-ci, et rien d'autre
objet(Ch, V, Obl, Fac, E) :-
    (   \+ is_dict(V) -> err(Ch, "objet attendu", E)
    ;   member(K, Obl), \+ get_dict(K, V, _), sous(Ch, K, C), err(C, "champ obligatoire absent", E)
    ;   get_dict(K, V, _), \+ memberchk(K, Obl), \+ memberchk(K, Fac), sous(Ch, K, C), err(C, "champ hors de la forme", E)
    ).

% enfant(Ch, V, K, Pred, E) : le contrôle Pred(Chemin, Valeur, E) du champ K de V, s'il est présent
enfant(Ch, V, K, Pred, E) :-
    is_dict(V), get_dict(K, V, X), sous(Ch, K, C), call(Pred, C, X, E).

% --- Les types ---------------------------------------------------------------------------------------------------------

t_chaine(Ch, X, E) :- \+ ( string(X), X \== "" ), err(Ch, "chaîne non vide attendue", E).
t_chaine_ou_vide(Ch, X, E) :- \+ string(X), err(Ch, "chaîne attendue", E).
t_chaine_ou_nul(Ch, X, E) :- X \== null, \+ ( string(X), X \== "" ), err(Ch, "chaîne non vide ou null attendue", E).
t_bool(Ch, X, E) :- \+ memberchk(X, [true, false]), err(Ch, "booléen attendu", E).
t_entier_pos(Ch, X, E) :- \+ ( integer(X), X >= 1 ), err(Ch, "entier >= 1 attendu", E).
t_nombre(Ch, X, E) :- \+ ( number(X), X >= 0 ), err(Ch, "nombre >= 0 attendu", E).
t_nombre_ou_nul(Ch, X, E) :- X \== null, \+ ( number(X), X >= 0 ), err(Ch, "nombre >= 0 ou null attendu", E).
t_liste(Pred, Ch, X, E) :-
    (   \+ is_list(X) -> err(Ch, "liste attendue", E)
    ;   nth1(I, X, Xi), sous(Ch, I, C), call(Pred, C, Xi, E)
    ).
t_liste_chaines(Ch, X, E) :- t_liste(t_chaine_ou_vide, Ch, X, E).
t_liste_chaines_non_vide(Ch, X, E) :-
    (   X == [] -> err(Ch, "liste non vide attendue", E) ; t_liste_chaines(Ch, X, E) ).
nul_ou(Pred, Ch, X, E) :- X \== null, call(Pred, Ch, X, E).
% null n'est admis que dans une ligne d'erreur : un document sans erreur a ce champ
sauf_erreur(D, Pred, Ch, X, E) :-
    (   get_dict(erreur, D, null) -> call(Pred, Ch, X, E)
    ;   X == null -> fail
    ;   call(Pred, Ch, X, E)
    ).
t_vocabulaire(Voc, Ch, X, E) :-
    \+ ( string(X), atom_string(A, X), memberchk(A, Voc) ), err(Ch, "valeur hors vocabulaire", E).
t_vocabulaire_chaines(Voc, Ch, X, E) :-
    \+ memberchk(X, Voc), err(Ch, "valeur hors vocabulaire", E).

% --- Le document -------------------------------------------------------------------------------------------------------

champs_du_document([protocole, document, raisonneur, qualification, versions, complet, interruption, codes, ecartes,
                    diagnostic, couts_ms, erreur, historique]).

racine(D, E) :- \+ is_dict(D), err('', "objet attendu", E).
racine(D, E) :-
    is_dict(D),
    (   get_dict(erreur, D, Er), Er \== null
    ->  Obl = [protocole, document, erreur]            % une ligne d'erreur : le reste est absent ou nul
    ;   Obl = [protocole, document, raisonneur, qualification, versions, complet, interruption, codes, ecartes, diagnostic,
               couts_ms, erreur]
    ),
    champs_du_document(Tous), subtract(Tous, Obl, Fac),
    objet('', D, Obl, Fac, E).
racine(D, E) :- is_dict(D), enfant('', D, protocole, c_protocole, E).
racine(D, E) :- is_dict(D), enfant('', D, document, c_document(D), E).
racine(D, E) :-
    is_dict(D),
    enfant('', D, raisonneur, sauf_erreur(D, t_vocabulaire_chaines(["noyau-0.3", "historique-t1t2"])), E).
racine(D, E) :- is_dict(D), enfant('', D, qualification, sauf_erreur(D, c_qualification(D)), E).
racine(D, E) :- is_dict(D), enfant('', D, versions, sauf_erreur(D, c_versions(D)), E).
racine(D, E) :- is_dict(D), enfant('', D, complet, c_complet(D), E).
racine(D, E) :- is_dict(D), enfant('', D, interruption, nul_ou(c_interruption), E).
racine(D, E) :- is_dict(D), enfant('', D, erreur, c_erreur, E).
racine(D, E) :- is_dict(D), enfant('', D, codes, sauf_erreur(D, c_codes(D)), E).
racine(D, E) :- is_dict(D), enfant('', D, ecartes, sauf_erreur(D, c_ecartes(D)), E).
racine(D, E) :- is_dict(D), enfant('', D, diagnostic, c_diagnostic(D), E).
racine(D, E) :- is_dict(D), enfant('', D, couts_ms, sauf_erreur(D, c_couts(D)), E).
racine(D, E) :- is_dict(D), enfant('', D, historique, c_historique(D), E).
racine(D, E) :- is_dict(D), \+ get_dict(historique, D, _), absence_d_historique(D, E).
racine(D, E) :- is_dict(D), coherence_document(D, E).

absence_d_historique(D, E) :-
    get_dict(erreur, D, null), get_dict(raisonneur, D, "historique-t1t2"),
    err(historique, "champ obligatoire absent (raisonneur historique)", E).

c_protocole(Ch, X, E) :- X \== "1.0", err(Ch, "version du protocole : \"1.0\" attendue", E).

% document : l'id de l'entrée ; null seulement avec une erreur (une ligne illisible n'a pas d'id)
c_document(D, Ch, X, E) :-
    (   X == null -> ( get_dict(erreur, D, Err), Err \== null -> fail ; err(Ch, "null sans erreur", E) )
    ;   \+ ( integer(X) ; string(X), X \== "" ), err(Ch, "chaîne ou entier attendu", E)
    ).

% un document sans erreur a complet, qualification et raisonneur non nuls ; un document en erreur n'est jamais complet
c_complet(D, Ch, X, E) :-
    (   get_dict(erreur, D, null) -> t_bool(Ch, X, E)
    ;   X == null -> fail
    ;   X == true -> err(Ch, "un document en erreur n'est pas complet", E)
    ;   t_bool(Ch, X, E)
    ).

c_qualification(D, Ch, X, E) :-
    (   \+ ( string(X), X \== "" ) -> err(Ch, "chaîne non vide attendue (E9)", E)
    ;   get_dict(raisonneur, D, "historique-t1t2"), \+ sub_string(X, 0, _, _, "baseline historique")
    ->  err(Ch, "le chemin historique porte « baseline historique », puis ses limites déclarées", E)
    ;   get_dict(raisonneur, D, "noyau-0.3"), \+ sub_string(X, _, _, _, "non qualifié pour la production")
    ->  err(Ch, "le noyau se dit « non qualifié pour la production »", E)
    ).

c_versions(_, Ch, V, E) :- objet(Ch, V, [moteur, noyau, regles, base, k, analyseur, reglages], [], E).
c_versions(_, Ch, V, E) :- enfant(Ch, V, moteur, t_chaine, E).
c_versions(_, Ch, V, E) :- enfant(Ch, V, regles, t_chaine, E).
c_versions(_, Ch, V, E) :- enfant(Ch, V, base, t_chaine, E).
c_versions(_, Ch, V, E) :- enfant(Ch, V, analyseur, t_chaine, E).
c_versions(D, Ch, V, E) :- member(K, [noyau, k]), enfant(Ch, V, K, versions_noyau(D), E).
c_versions(_, Ch, V, E) :- enfant(Ch, V, reglages, c_reglages, E).

versions_noyau(D, Ch, X, E) :-
    (   get_dict(raisonneur, D, "historique-t1t2") -> t_chaine_ou_nul(Ch, X, E)
    ;   t_chaine(Ch, X, E)
    ).

% les réglages : le délai, le budget et la garde sont toujours donnés ; la garde vaut 2 * delai_ms + 5000 (4e précision) ;
% les autres réglages qui changent la sortie (E10) sont facultatifs
c_reglages(Ch, R, E) :-
    objet(Ch, R, [refonte, genre_par_defaut, surete, budget, delai_ms, garde_ms, delai_doux], [ancrage, sans_sens, sens_en], E).
c_reglages(Ch, R, E) :- enfant(Ch, R, delai_doux, c_delai_doux, E).
c_reglages(Ch, R, E) :- enfant(Ch, R, refonte, t_bool, E).
c_reglages(Ch, R, E) :- enfant(Ch, R, genre_par_defaut, genre_ch, E).
c_reglages(Ch, R, E) :- enfant(Ch, R, surete, t_liste_chaines, E).
c_reglages(Ch, R, E) :- enfant(Ch, R, budget, t_entier_pos, E).
c_reglages(Ch, R, E) :- enfant(Ch, R, delai_ms, t_entier_pos, E).
c_reglages(Ch, R, E) :- enfant(Ch, R, garde_ms, t_entier_pos, E).
c_reglages(Ch, R, E) :-
    is_dict(R), get_dict(delai_ms, R, Dl), integer(Dl), Dl >= 1, get_dict(garde_ms, R, G), integer(G),
    garde_ms(Dl, Attendue), G =\= Attendue, sous(Ch, garde_ms, C),
    format(string(M), "la garde vaut 2 * delai_ms + 5000 (~w attendu)", [Attendue]), err(C, M, E).
c_reglages(Ch, R, E) :- enfant(Ch, R, ancrage, t_chaine, E).
c_reglages(Ch, R, E) :- enfant(Ch, R, sans_sens, t_bool, E).
c_reglages(Ch, R, E) :- enfant(Ch, R, sens_en, t_chaine, E).
genre_ch(Ch, X, E) :- genres(Gs), t_vocabulaire(Gs, Ch, X, E).
% le délai doux : l'enveloppe de satisfaction:resoudre_une/5 (noyau), ou aucun (la baseline : interruption dure)
c_delai_doux(Ch, X, E) :- t_vocabulaire_chaines(["enveloppe_resoudre_une", "aucun"], Ch, X, E).

c_interruption(Ch, X, E) :-
    (   objet(Ch, X, [cause, phase], [], E)
    ;   enfant(Ch, X, cause, c_cause, E)
    ;   enfant(Ch, X, phase, c_phase, E)
    ).
c_cause(Ch, X, E) :- causes_interruption(Cs), t_vocabulaire(Cs, Ch, X, E).
c_phase(Ch, X, E) :- phases_interruption(Ps), t_vocabulaire(Ps, Ch, X, E).

c_erreur(Ch, X, E) :-
    X \== null,
    (   objet(Ch, X, [code, champ, message], [], E)
    ;   enfant(Ch, X, code, c_code_erreur, E)
    ;   enfant(Ch, X, champ, t_chaine_ou_nul, E)
    ;   enfant(Ch, X, message, t_chaine, E)
    ;   noeud(X, code, "delai_depasse"), noeud(X, champ, Cp), Cp \== null,
        sous(Ch, champ, Cc), err(Cc, "pour delai_depasse, le champ de l'erreur est nul", E)
    ).
c_code_erreur(Ch, X, E) :- codes_d_erreur(Cs), t_vocabulaire(Cs, Ch, X, E).

c_diagnostic(D, Ch, X, E) :-
    X \== null,
    (   objet(Ch, X, [sans_suffisante], [], E)
    ;   enfant(Ch, X, sans_suffisante, sans_suffisante_ou_nul(D), E)
    ).
% ce qu'un document interrompu n'a pas pu calculer est null, et non [] (5e précision)
sans_suffisante_ou_nul(D, Ch, X, E) :-
    (   X == null -> ( \+ interrompu(D) -> err(Ch, "null seulement dans un document interrompu", E) ; fail )
    ;   X == [], interrompu(D) -> err(Ch, "un document interrompu n'a pas pu calculer sans_suffisante : null, et non [] (5e précision)", E)
    ;   t_liste_chaines(Ch, X, E)
    ).
interrompu(D) :- noeud(D, interruption, I), I \== null.

c_couts(D, Ch, X, E) :-
    phases_couts(Ps),
    (   objet(Ch, X, Ps, [autres], E)
    ;   member(P, [autres|Ps]), enfant(Ch, X, P, cout_phase(D), E)
    ).
% un coût est un nombre en millisecondes ; null seulement pour une phase que le chemin historique n'a pas
cout_phase(D, Ch, X, E) :-
    (   get_dict(raisonneur, D, "historique-t1t2") -> t_nombre_ou_nul(Ch, X, E) ; t_nombre(Ch, X, E) ).

% la baseline : ses trois listes, telles que l'ancienne commande les écrivait (ou son erreur)
c_historique(D, Ch, X, E) :-
    (   get_dict(raisonneur, D, "noyau-0.3") -> err(Ch, "champ réservé au raisonneur historique", E)
    ;   \+ is_dict(X) -> err(Ch, "objet attendu", E)
    ;   get_dict(erreur, X, _) -> fail
    ;   member(K, [etablis, candidats, contredits]),
        (   \+ get_dict(K, X, _) -> sous(Ch, K, C), err(C, "champ obligatoire absent", E)
        ;   get_dict(K, X, L), \+ is_list(L) -> sous(Ch, K, C), err(C, "liste attendue", E)
        )
    ).

% --- Les codes ---------------------------------------------------------------------------------------------------------

% un document en erreur n'a aucun code : codes absent, null ou vide
c_codes(D, Ch, X, E) :-
    (   X == null -> fail
    ;   \+ is_list(X) -> err(Ch, "liste attendue", E)
    ;   get_dict(erreur, D, Er), Er \== null, X \== [] -> err(Ch, "un document en erreur n'a aucun code", E)
    ;   get_dict(raisonneur, D, "historique-t1t2"), X \== [] -> err(Ch, "le chemin historique laisse codes vide", E)
    ;   nth1(I, X, C), sous(Ch, I, Ci), un_code(Ci, C, E)
    ;   nth1(I, X, C), noeud(C, notation, N), nth1(J, X, C2), J < I, noeud(C2, notation, N),
        sous(Ch, I, Ci), sous(Ci, notation, Cn), err(Cn, "un code apparaît une seule fois par document (E6)", E)
    ).

un_code(Ch, C, E) :- objet(Ch, C, [notation, satisfaction, compilation, qualification, exploitabilite, hypotheses, complet,
                                   raisons_non_etablissement], [], E).
un_code(Ch, C, E) :- enfant(Ch, C, notation, t_chaine, E).
un_code(Ch, C, E) :- enfant(Ch, C, satisfaction, c_satisfaction, E).
un_code(Ch, C, E) :- enfant(Ch, C, compilation, c_compilation, E).
un_code(Ch, C, E) :- enfant(Ch, C, qualification, c_qualification_code, E).
un_code(Ch, C, E) :- enfant(Ch, C, exploitabilite, c_exploitabilite, E).
un_code(Ch, C, E) :- enfant(Ch, C, hypotheses, t_liste(c_hypothese), E).
un_code(Ch, C, E) :- enfant(Ch, C, complet, t_bool, E).
un_code(Ch, C, E) :- enfant(Ch, C, raisons_non_etablissement, t_liste(c_raison), E).
un_code(Ch, C, E) :- coherence_code(Ch, C, E).

c_satisfaction(Ch, S, E) :- objet(Ch, S, [statut, necessaire, preuves], [], E).
c_satisfaction(Ch, S, E) :- enfant(Ch, S, statut, c_statut, E).
% la condition nécessaire : booléen, ou null quand la requête n'en a pas (sans objet)
c_satisfaction(Ch, S, E) :- enfant(Ch, S, necessaire, nul_ou(t_bool), E).
c_satisfaction(Ch, S, E) :- enfant(Ch, S, preuves, t_liste(c_preuve), E).
c_statut(Ch, X, E) :- statuts_noyau(Ss), t_vocabulaire(Ss, Ch, X, E).

c_preuve(Ch, P, E) :- objet(Ch, P, [referents, belnap, derivation, certification, verificateur, hypotheses, terme], [], E).
c_preuve(Ch, P, E) :- enfant(Ch, P, verificateur, c_verdict, E).
c_preuve(Ch, P, E) :- enfant(Ch, P, referents, c_referents, E).
c_preuve(Ch, P, E) :- enfant(Ch, P, belnap, c_belnap, E).
c_preuve(Ch, P, E) :- enfant(Ch, P, derivation, c_signes, E).
c_preuve(Ch, P, E) :- enfant(Ch, P, certification, c_signes, E).
c_preuve(Ch, P, E) :- enfant(Ch, P, hypotheses, t_liste(c_hypothese), E).
c_preuve(Ch, P, E) :- enfant(Ch, P, terme, t_chaine, E).
% une certification positive vraie suppose une dérivation positive vraie et la valeur V
c_preuve(Ch, P, E) :-
    noeud(P, certification, Ce), noeud(Ce, positive, true),
    (   noeud(P, derivation, De), noeud(De, positive, Dp), Dp \== true
    ->  Motif = "une certification positive vraie suppose une dérivation positive vraie"
    ;   noeud(P, belnap, B), B \== "V"
    ->  Motif = "une certification positive vraie suppose la valeur de Belnap V"
    ),
    sous(Ch, 'certification/positive', C), err(C, Motif, E).
% le verdict du vérificateur de la preuve (5e précision) : certification.positive vrai exige « accepte » ; une preuve rejetée
% a C+ faux ; une preuve de code n'est jamais une réfutation (C- vrai : L6)
c_preuve(Ch, P, E) :-
    noeud(P, certification, Ce), noeud(Ce, positive, true), noeud(P, verificateur, V), V \== "accepte",
    sous(Ch, 'certification/positive', C), err(C, "une certification positive vraie exige verificateur: accepte", E).
c_preuve(Ch, P, E) :-
    noeud(P, certification, Ce), noeud(Ce, negative, true),
    sous(Ch, 'certification/negative', C),
    err(C, "une réfutation va dans ecartes, jamais dans les preuves d'un code (L6)", E).
c_verdict(Ch, X, E) :- t_vocabulaire_chaines(["accepte", "rejete", "non_verifie"], Ch, X, E).
c_belnap(Ch, X, E) :- belnap(Bs), t_vocabulaire_chaines(Bs, Ch, X, E).
c_signes(Ch, X, E) :-
    (   objet(Ch, X, [positive, negative], [], E)
    ;   enfant(Ch, X, positive, t_bool, E)
    ;   enfant(Ch, X, negative, t_bool, E)
    ).
c_referents(Ch, X, E) :-
    (   \+ is_dict(X) -> err(Ch, "objet attendu", E)
    ;   get_dict(K, X, V), \+ string(V), sous(Ch, K, C), err(C, "chaîne attendue", E)
    ).

c_compilation(Ch, C, E) :- objet(Ch, C, [statut, raisons], [], E).
c_compilation(Ch, C, E) :- enfant(Ch, C, statut, c_statut_compilation, E).
c_compilation(Ch, C, E) :- enfant(Ch, C, raisons, t_liste_chaines, E).
c_statut_compilation(Ch, X, E) :- statuts_compilation(Ss), t_vocabulaire(Ss, Ch, X, E).

% ce que le noyau 0.3 ne sait pas dire est « null » (indisponible), et non une liste vide : une liste vide dirait « rien de
% non attesté »
c_qualification_code(Ch, Q, E) :-
    objet(Ch, Q, [k, famille_justifiee, connaissances_non_attestees, connaissances_contestees], [], E).
c_qualification_code(Ch, Q, E) :- enfant(Ch, Q, k, t_chaine, E).
c_qualification_code(Ch, Q, E) :- enfant(Ch, Q, famille_justifiee, t_bool, E).
c_qualification_code(Ch, Q, E) :- enfant(Ch, Q, connaissances_non_attestees, nul_ou(t_liste_chaines_non_vide), E).
c_qualification_code(Ch, Q, E) :- enfant(Ch, Q, connaissances_contestees, nul_ou(t_liste_chaines_non_vide), E).

c_exploitabilite(Ch, X, E) :- objet(Ch, X, [exploitable, raison], [], E).
c_exploitabilite(Ch, X, E) :- enfant(Ch, X, exploitable, t_bool, E).
c_exploitabilite(Ch, X, E) :- enfant(Ch, X, raison, t_chaine, E).

c_hypothese(Ch, H, E) :- objet(Ch, H, [nature, contenu], [], E).
c_hypothese(Ch, H, E) :- enfant(Ch, H, nature, c_nature, E).
c_hypothese(Ch, H, E) :- enfant(Ch, H, contenu, t_chaine, E).
c_nature(Ch, X, E) :- natures_hypotheses(Ns), t_vocabulaire(Ns, Ch, X, E).

c_raison(Ch, R, E) :- objet(Ch, R, [code, disponible, detail], [], E).
c_raison(Ch, R, E) :- enfant(Ch, R, code, c_code_raison, E).
c_raison(Ch, R, E) :- enfant(Ch, R, disponible, t_bool, E).
c_raison(Ch, R, E) :-
    is_dict(R), get_dict(code, R, Co), get_dict(disponible, R, Disp), get_dict(detail, R, Det),
    sous(Ch, detail, Cd), c_detail(Co, Disp, Det, Cd, E).
c_raison(Ch, R, E) :-       % une raison de T1/T2 n'est jamais disponible
    is_dict(R), get_dict(code, R, Co), string(Co), atom_string(A, Co), raisons_t1t2(Ts), memberchk(A, Ts),
    get_dict(disponible, R, Disp), Disp \== false, sous(Ch, disponible, Cd),
    err(Cd, "une raison de T1/T2 que le noyau ne fournit pas a disponible: false", E).
c_code_raison(Ch, X, E) :-
    raisons_fournies(F), raisons_t1t2(T), append(F, T, Vs), t_vocabulaire(Vs, Ch, X, E).

% disponible: vrai, un detail (un objet ou un texte non vide) ; faux, une explication
c_detail(_, true, Det, Ch, E) :-
    (   Det == null ; Det == "" ; is_dict(Det), dict_pairs(Det, _, []) ; is_list(Det), Det == [] ),
    err(Ch, "une raison disponible a un detail", E).
c_detail(_, false, Det, Ch, E) :- \+ ( string(Det), Det \== "" ), err(Ch, "une raison non disponible s'explique par un texte", E).

% --- Les réfutations -----------------------------------------------------------------------------------------------------

c_ecartes(D, Ch, X, E) :-
    (   X == null -> ( get_dict(erreur, D, null), \+ interrompu(D) -> err(Ch, "null seulement dans un document interrompu", E) ; fail )
    ;   X == [], interrompu(D), get_dict(erreur, D, null) -> err(Ch, "un document interrompu n'a pas pu calculer ecartes : null, et non [] (5e précision)", E)
    ;   \+ is_list(X) -> err(Ch, "liste attendue", E)
    ;   get_dict(erreur, D, Er), Er \== null, X \== [] -> err(Ch, "un document en erreur n'a aucune réfutation", E)
    ;   get_dict(raisonneur, D, "historique-t1t2"), X \== [] -> err(Ch, "le chemin historique n'a pas de réfutation", E)
    ;   nth1(I, X, Ec), sous(Ch, I, Ci), un_ecarte(Ci, Ec, E)
    ).
un_ecarte(Ch, X, E) :- objet(Ch, X, [notation, portee, referents, fondements], [], E).
un_ecarte(Ch, X, E) :- enfant(Ch, X, notation, t_chaine, E).
un_ecarte(Ch, X, E) :- enfant(Ch, X, portee, c_portee, E).          % la portée n'est jamais vide (D31)
un_ecarte(Ch, X, E) :- enfant(Ch, X, referents, c_referents, E).
un_ecarte(Ch, X, E) :- enfant(Ch, X, fondements, t_liste_chaines_non_vide, E).   % chaque réfutation a ses fondements

% avec le noyau 0.3, la portée d'une réfutation est la substitution : il n'a pas de réfutation de la notation (D31)
c_portee(Ch, X, E) :- X \== "substitution", err(Ch, "la portée d'une réfutation vaut « substitution » avec le noyau 0.3", E).

% --- La cohérence ------------------------------------------------------------------------------------------------------------

noeud(D, K, V) :- is_dict(D), get_dict(K, D, V).
statut_du_code(C, S) :- noeud(C, satisfaction, Sa), noeud(Sa, statut, S0), string(S0), atom_string(S, S0).
liste_de(C, K, L) :- ( noeud(C, K, L0), is_list(L0) -> L = L0 ; L = [] ).
preuves_du(C, Ps) :- ( noeud(C, satisfaction, Sa), noeud(Sa, preuves, Ps0), is_list(Ps0) -> Ps = Ps0 ; Ps = [] ).
raisons_du(C, Rs) :-
    findall(A-Disp, ( liste_de(C, raisons_non_etablissement, L), member(R, L), noeud(R, code, S), string(S), atom_string(A, S),
                      ( noeud(R, disponible, Disp) -> true ; Disp = absent ) ), Rs).
compilation_du(C, S) :- ( noeud(C, compilation, Co), noeud(Co, statut, S0), string(S0) -> atom_string(S, S0) ; S = inconnue ).
% la réunion des hypothèses des preuves
hypotheses_des_preuves(C, Hs) :-
    preuves_du(C, Ps),
    findall(N-Ct, ( member(P, Ps), noeud(P, hypotheses, L), is_list(L), member(H, L), noeud(H, nature, N), noeud(H, contenu, Ct) ),
            Hs0), sort(Hs0, Hs).

coherence_code(Ch, C, E) :-
    statut_du_code(C, S),
    (   coherence_etabli(Ch, C, S, E)
    ;   coherence_statut(Ch, C, S, E)
    ;   coherence_hypotheses(Ch, C, E)
    ;   coherence_exploitabilite(Ch, C, S, E)
    ;   coherence_raisons(Ch, C, S, E)
    ).

% un code établi : une preuve à certification positive vraie, aucune hypothèse, une famille justifiée (I3 : établi ⇒ famille
% justifiée), une compilation « compilee » ; sinon l'erreur nomme le statut
coherence_etabli(Ch, C, etabli, E) :-
    preuves_du(C, Ps), liste_de(C, hypotheses, Hs), compilation_du(C, Cs),
    (   \+ ( member(P, Ps), noeud(P, certification, Ce), noeud(Ce, positive, true) )
    ->  Motif = "un code établi a au moins une preuve à certification positive vraie"
    ;   Hs \== [] -> Motif = "un code établi n'a aucune hypothèse"
    ;   \+ ( noeud(C, qualification, Q), noeud(Q, famille_justifiee, true) )
    ->  Motif = "un code établi a une famille justifiée (I3)"
    ;   Cs \== compilee, Cs \== inconnue -> Motif = "un code établi a une compilation « compilee »"
    ),
    sous(Ch, 'satisfaction/statut', P1), err(P1, Motif, E).

% les statuts qui portent des preuves en ont ; un conditionnel a des hypothèses et aucune certification positive vraie ;
% un code incomplet n'est pas complet
coherence_statut(Ch, C, S, E) :-
    preuves_du(C, Ps), liste_de(C, hypotheses, Hs), statuts_avec_preuves(Sp),
    (   S \== etabli, memberchk(S, Sp), Ps == []
    ->  sous(Ch, 'satisfaction/preuves', P), err(P, "un code de ce statut a au moins une preuve", E)
    ;   S == rejete_par_le_verificateur,
        \+ ( member(Pr, Ps), noeud(Pr, verificateur, V), V \== "accepte" )
    ->  sous(Ch, 'satisfaction/statut', P),
        err(P, "un code rejeté par le vérificateur a une preuve dont le verdict n'est pas « accepte »", E)
    ;   memberchk(S, [conditionnel, conditionnel_par_derivation]), Hs == []
    ->  sous(Ch, 'satisfaction/statut', P), err(P, "un code conditionnel a des hypothèses", E)
    ;   memberchk(S, [conditionnel, conditionnel_par_derivation]),
        nth1(I, Ps, Pr), noeud(Pr, certification, Ce), noeud(Ce, positive, true)
    ->  atomic_list_concat([Ch, 'satisfaction/preuves', I, 'certification/positive'], '/', P),
        err(P, "un conditionnel n'a aucune certification positive vraie", E)
    ;   S == incomplet, noeud(C, complet, B), B \== false
    ->  sous(Ch, complet, P), err(P, "un code incomplet a complet: false", E)
    ).

% chaque preuve garde ses hypothèses, et le code porte leur réunion
coherence_hypotheses(Ch, C, E) :-
    preuves_du(C, Ps), Ps \== [],
    findall(N-Ct, ( liste_de(C, hypotheses, L), member(H, L), noeud(H, nature, N), noeud(H, contenu, Ct) ), Hs0), sort(Hs0, Hs),
    hypotheses_des_preuves(C, Hp),
    Hs \== Hp,
    sous(Ch, hypotheses, P),
    err(P, "les hypothèses du code sont la réunion de celles de ses preuves", E).

% l'exploitabilité : il faut un code établi, complet, de compilation « compilee » ; un conditionnel ne l'est jamais
coherence_exploitabilite(Ch, C, S, E) :-
    noeud(C, exploitabilite, X), noeud(X, exploitable, true),
    liste_de(C, hypotheses, Hs), compilation_du(C, Cs), noeud(C, complet, B),
    (   S \== etabli -> Motif = "seul un code établi est exploitable (un conditionnel, un établissable ne le sont jamais)"
    ;   B \== true -> Motif = "un code incomplet n'est pas exploitable"
    ;   memberchk(Cs, [partielle, non_prise_en_charge]) -> Motif = "une compilation partielle n'est pas exploitable"
    ;   Hs \== [] -> Motif = "un code sous hypothèse n'est pas exploitable"
    ),
    sous(Ch, 'exploitabilite/exploitable', P), err(P, Motif, E).

% les raisons de non-établissement : les quatre raisons de T1/T2, non disponibles, sur tout code non établi ; un code
% incomplet porte budget_interrompu, un conditionnel hypothese_requise
coherence_raisons(Ch, C, S, E) :-
    raisons_du(C, Rs), sous(Ch, raisons_non_etablissement, P), raisons_t1t2(T1),
    (   S \== etabli, member(R, T1), \+ memberchk(R-false, Rs)
    ->  format(string(M), "la raison ~w (T1/T2) figure sur tout code non établi, non disponible", [R]), err(P, M, E)
    ;   S == etabli, member(R, T1), memberchk(R-_, Rs)
    ->  format(string(M), "un code établi n'a pas la raison ~w", [R]), err(P, M, E)
    ;   noeud(C, complet, false), \+ memberchk(budget_interrompu-true, Rs)
    ->  err(P, "un code complet: false porte la raison budget_interrompu", E)
    ;   memberchk(S, [conditionnel, conditionnel_par_derivation]), \+ memberchk(hypothese_requise-true, Rs)
    ->  err(P, "un code conditionnel porte la raison hypothese_requise", E)
    ;   select(R-_, Rs, Reste), memberchk(R-_, Reste)
    ->  format(string(M), "la raison ~w figure deux fois", [R]), err(P, M, E)
    ).
coherence_raisons(Ch, C, _, E) :-       % une raison que le noyau fournit a toujours disponible: true quand elle figure
    raisons_fournies(Fs), liste_de(C, raisons_non_etablissement, L), nth1(I, L, R),
    noeud(R, code, S), string(S), atom_string(A, S), memberchk(A, Fs), noeud(R, disponible, Disp), Disp \== true,
    atomic_list_concat([Ch, raisons_non_etablissement, I, disponible], '/', P),
    format(string(M), "la raison ~w que fournit le noyau a disponible: true", [A]), err(P, M, E).

% la cohérence d'ensemble : un document en erreur ou qui contient un code incomplet n'est pas complet ; un document
% incomplet dit pourquoi (interruption) et n'a aucun code exploitable ; une interruption pendant la lecture n'a pas de code
coherence_document(D, E) :-
    noeud(D, complet, true),
    (   noeud(D, erreur, Err), Err \== null
    ->  E = erreur(complet, "un document en erreur n'est pas complet")
    ;   noeud(D, codes, Cs), is_list(Cs), nth1(I, Cs, C), noeud(C, complet, false)
    ->  atomic_list_concat([codes, I, complet], '/', P), err(P, "un code incomplet rend le document incomplet", E)
    ;   noeud(D, codes, Cs), is_list(Cs), nth1(I, Cs, C),
        liste_de(C, raisons_non_etablissement, Rs), member(R, Rs), noeud(R, code, "budget_interrompu")
    ->  atomic_list_concat([codes, I, raisons_non_etablissement], '/', P),
        err(P, "une raison budget_interrompu rend le document incomplet", E)
    ;   noeud(D, interruption, I0), I0 \== null
    ->  err(interruption, "un document complet n'a pas d'interruption", E)
    ).
coherence_document(D, E) :-
    noeud(D, complet, false), noeud(D, erreur, null), noeud(D, interruption, null),
    err(interruption, "un document incomplet dit pourquoi : interruption {cause, phase}", E).
coherence_document(D, E) :-
    noeud(D, complet, false), noeud(D, codes, Cs), is_list(Cs),
    nth1(I, Cs, C), noeud(C, exploitabilite, X), noeud(X, exploitable, true),
    atomic_list_concat([codes, I, 'exploitabilite/exploitable'], '/', P),
    err(P, "un document incomplet n'a aucun code exploitable", E).

% --- Le manifeste ------------------------------------------------------------------------------------------------------------

manifeste(D, E) :-
    objet('', D, [protocole, raisonneur, versions, entree, documents, erreurs, incomplets, lignes_vides, codes, duree_s,
                  couts_ms, sha256_sortie], [], E).
manifeste(D, E) :- enfant('', D, protocole, c_protocole, E).
manifeste(D, E) :- enfant('', D, raisonneur, t_vocabulaire_chaines(["noyau-0.3", "historique-t1t2"]), E).
manifeste(D, E) :- enfant('', D, versions, c_versions(D), E).
manifeste(D, E) :- enfant('', D, entree, t_chaine, E).
manifeste(D, E) :- member(K, [documents, erreurs, incomplets, lignes_vides]), enfant('', D, K, entier_positif_ou_nul, E).
manifeste(D, E) :- enfant('', D, codes, c_comptes, E).
manifeste(D, E) :- enfant('', D, duree_s, t_nombre, E).
manifeste(D, E) :- enfant('', D, sha256_sortie, t_chaine, E).
manifeste(D, E) :- enfant('', D, couts_ms, c_couts_manifeste, E).
manifeste(D, E) :-
    noeud(D, documents, N), noeud(D, erreurs, Ne), integer(N), integer(Ne), Ne > N,
    err(erreurs, "plus d'erreurs que de documents", E).
manifeste(D, E) :-
    noeud(D, documents, N), noeud(D, incomplets, Ni), integer(N), integer(Ni), Ni > N,
    err(incomplets, "plus d'incomplets que de documents", E).
entier_positif_ou_nul(Ch, X, E) :- \+ ( integer(X), X >= 0 ), err(Ch, "entier >= 0 attendu", E).
c_comptes(Ch, X, E) :-
    (   \+ is_dict(X) -> err(Ch, "objet attendu", E)
    ;   get_dict(K, X, V), sous(Ch, K, C),
        (   \+ ( statuts_noyau(Ss), atom_string(A, K), memberchk(A, Ss) ) -> err(C, "statut inconnu du noyau", E)
        ;   entier_positif_ou_nul(C, V, E)
        )
    ).
c_couts_manifeste(Ch, X, E) :-
    phases_couts(Ps),
    (   objet(Ch, X, [chargement|Ps], [], E)
    ;   enfant(Ch, X, chargement, t_nombre, E)
    ;   member(P, Ps), enfant(Ch, X, P, c_agregat, E)
    ).
c_agregat(Ch, X, E) :-
    X \== null,
    (   objet(Ch, X, [somme, moyenne, mediane, max], [documents], E)
    ;   member(K, [somme, moyenne, mediane, max]), enfant(Ch, X, K, t_nombre, E)
    ).
