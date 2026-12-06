/*  La sortie du noyau dans le protocole 1.0 (docs/INTEGRATION_NOYAU.md, § 3) : les codes de codage:coder/5, tels que le noyau
    les rend, en dicts JSON. Aucune logique de raisonnement : chaque champ est lu dans les structures du noyau (statut,
    détail, annexe, preuves) ou dans l'index des requêtes compilées (statut de compilation et ses raisons). Ce que le noyau
    ne fournit pas est dit « disponible: false », jamais reconstruit.

    codes_vers_json(+Langue, +Reglage, +Codes, +K, -Res)
        Reglage : reglage(Budget, DelaiMs, EnRetard[, Verdicts]) : Verdicts, les verdicts du vérificateur par preuve
                  (variant_sha1 de la preuve - "accepte" | "rejete"), notés par la commande autour de verificateur:verifier/5 ;
                  une preuve sans verdict noté est « non_verifie ». EnRetard, les notations dont une requête a été interrompue par le délai
                  du document (resultat(incomplet, [temps_depasse], incomplet) : l'échéance du noyau, relevée par la commande, oedipamaas.pl)
        Codes : [code(Notation, Statut, Detail, annexe(Complet, Necessaire))] (codage.pl)
        Res   : sortie(Codes, Ecartes, SansSuffisante, Complet)
                  Codes : les dicts du protocole, sans les codes « sans_suffisante » (E4 : ils ne sont pas des candidats ;
                  leurs notations vont dans SansSuffisante, que la commande n'écrit qu'avec l'option diagnostic)
                  Ecartes : les réfutations (E2), une par substitution réfutée
                  Complet : faux si le calcul de l'un des codes (sans_suffisante compris) s'est arrêté avant la fin
    Une preuve (preuve/6 du noyau) est une solution certifiable (docs/NOYAU.md, § 4.3 et § 4.4 ; définitions 1 et 2 de
    docs/INTERPRETATIONS_ADMISSIBLES.md) : de l'existence d'une preuve se déduisent, sans calcul, belnap = "V" (valeur
    (1,0)), derivation.positive = vrai (arbre positif), derivation.negative = faux (chaque atome sélectionné est vrai, (1,0)),
    certification.negative = faux (C- demande un arbre négatif, absent). certification.positive vaut « certifié sans
    hypothèse » : vrai si la liste des hypothèses de la preuve est vide, faux pour une conclusion sous hypothèses (statut
    conditionnel).

    Limites du noyau 0.3, qui ne sont pas celles de la commande (rien n'est reconstruit pour les combler) :
      - appui_manquant : donnée seulement pour le statut incomplet, dont le détail est partiel(Satisfaits, Manquants) ;
        codage:statut/9 jette ce détail pour sans_suffisante ; quand il n'est pas rendu, la raison est omise ;
      - non_certifiable : le détail est la liste des substitutions ; le noyau ne rend pas l'appui négatif connu, ce que
        dit detail.appui_negatif (disponible: false) ;
      - ecartes : seulement les réfutations du statut suffisante_ecartee (refutation/3) ; celles d'une condition
        nécessaire écartée ne sont pas dans le résultat de codage:coder/5 ;
      - qualification : K 0.3 ne porte aucun statut proposée, attestée ou rejetée : connaissances_non_attestees et
        connaissances_contestees valent null (indisponible), et non [] (qui dirait « rien de non attesté », alors qu'un
        sens_suppose peut reposer sur une connaissance non attestée) ;
      - satisfaction.necessaire (annexe du noyau : le statut de la condition nécessaire), trois valeurs : vrai si elle est
        établie (etablie, ou sous hypothèses) ; faux si elle n'est pas établie au terme d'un calcul complet (ecartee,
        contradictoire, non_certifiee, inconnue : un non-établissement, pas une réfutation) ; null si la requête n'en a pas
        (aucune : sans objet), si son calcul est incomplet (incomplet : D32, jamais de conclusion négative d'un calcul
        interrompu) ou si elle est mal formée (mal_formee : non calculée) ;
      - verificateur (par preuve) : le verdict de verificateur:verifier/5 noté par la commande : accepte ; rejete ; non_verifie
        (codage.pl s'arrête à la première preuve rejetée : les suivantes ne sont pas examinées). certification.positive
        est vrai si la preuve est sans hypothèse ET acceptée ; une preuve rejetée a C+ faux et reste restituée ;
      - une réfutation (ecartes) n'est jamais dans les preuves d'un code (L6) ; la portée vaut « substitution » ;
      - rejete_par_le_verificateur : les preuves rejetées sont restituées avec leur certification, comme les autres ;
        suffisante_mal_formee : les erreurs du compilateur ne sont pas restituées (aucune raison disponible) ;
      - modalite, alternative, portee, ambigu (T1/T2) : non fournies, disponible: false sur tout code non établi.
    Les statuts que le protocole 1.0 ne sait pas écrire (conditionnel_par_derivation, qui demande l'option derivations(oui),
    jamais donnée par la commande) lèvent une erreur : pas de repli silencieux.
*/
:- module(sortie_noyau, [ codes_vers_json/5, qualification_du_noyau/1, version_k/2 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(protocole).

% la qualification du document (E9) : dite à chaque sortie, avec le nombre de familles justifiées que lit codage.pl
qualification_du_noyau(Q) :-
    (   current_predicate(codage:familles_justifiees/1), codage:familles_justifiees(Fs), is_list(Fs), Fs \== []
    ->  length(Fs, N), format(string(F), "~d famille(s) justifiée(s)", [N])
    ;   F = "aucune famille justifiée"
    ),
    format(string(Q), "noyau 0.3, non qualifié pour la production ; ~s ; ecartes : seulement les réfutations des conditions suffisantes (codage.pl ne rend pas les autres : limite du noyau 0.3) ; un document interrompu (complet: false) dépend du temps, donc de la machine et du lot", [F]).

% la version de K d'une langue, et ce que K ne porte pas : un statut de qualification de ses connaissances
version_k(Langue, S) :-
    k_de(Langue, K), K:version(V),
    format(string(S), "~w (K 0.3 ne porte aucun statut de qualification : proposée, attestée, rejetée)", [V]).
k_de(en, connaissances_en).
k_de(fr, connaissances_fr).

codes_vers_json(Langue, Reglage, Codes, Kq, sortie(Js, Ecartes, SansSuff, Complet)) :-
    reglage_complet(Reglage, Reg),
    must_be(list, Codes),
    ( forall(member(C, Codes), C = code(_, _, _, annexe(_, _))) -> true ; domain_error(codes_du_noyau, Codes) ),
    findall(N, member(code(N, sans_suffisante, _, _), Codes), SansSuff0), sort(SansSuff0, SansSuffN),
    maplist([N, S]>>format(string(S), "~w", [N]), SansSuffN, SansSuff),
    (   forall(member(code(_, _, _, annexe(Co, _)), Codes), Co == complet) -> Complet = true ; Complet = false ),
    include(garder, Codes, Gardes),
    maplist(un_code(Langue, Reg, Complet, Kq), Gardes, Js),
    findall(E, ( member(code(N, suffisante_ecartee, Det, _), Codes), member(R, Det), un_ecarte(N, R, E) ), Ecartes).

garder(code(_, St, _, _)) :- St \== sans_suffisante.

% reglage(Budget, DelaiMs, EnRetard) ou reglage(Budget, DelaiMs, EnRetard, Verdicts) : Verdicts, les verdicts du vérificateur
% par preuve, [Empreinte-accepte|rejete] (l'empreinte est variant_sha1 de la preuve) ; sans eux, aucune preuve n'est vérifiée
reglage_complet(reglage(B, D, E), r(B, D, E, [])) :- !.
reglage_complet(reglage(B, D, E, Vs), r(B, D, E, Vs)) :- !.
reglage_complet(R, _) :- domain_error(reglage, R).

% --- Un code -----------------------------------------------------------------------------------------------------------

un_code(Langue, r(Budget, Delai, EnRetard, Verdicts), DocComplet, Kq, code(N, St, Det, annexe(Co, Ne)), J) :-
    ( St \== conditionnel_par_derivation -> true ; domain_error(statut_du_protocole_1_0, St) ),
    format(string(Notation), "~w", [N]),
    compilation(N, Langue, CompSt, CompRs, Famille),
    famille_justifiee(Famille, FJ),
    preuves_du_detail(St, Det, Ps),
    maplist(preuve_json(Verdicts), Ps, PJs),
    hypotheses_des_preuves(Ps, Hs),
    maplist(hypothese_json, Hs, HJs),
    ( Co == complet -> CodeComplet = true ; CodeComplet = false ),
    exploitabilite(St, HJs, CompSt, CodeComplet, DocComplet, Expl),
    ( memberchk(N, EnRetard) -> Interrompu = _{delai_ms: Delai} ; Interrompu = _{budget: Budget} ),
    raisons(St, Det, Co, CompSt, CompRs, Interrompu, HJs, Raisons),
    atom_string(St, StS), atom_string(CompSt, CompStS),
    necessaire(Ne, Nec),
    J = _{notation: Notation,
          satisfaction: _{statut: StS, necessaire: Nec, preuves: PJs},
          compilation: _{statut: CompStS, raisons: CompRs},
          qualification: _{k: Kq, famille_justifiee: FJ, connaissances_non_attestees: null, connaissances_contestees: null},
          exploitabilite: Expl,
          hypotheses: HJs,
          complet: CodeComplet,
          raisons_non_etablissement: Raisons}.

% satisfaction.necessaire, à trois valeurs (5e précision ; D32 : un calcul interrompu ne donne jamais de conclusion négative) :
%   true   la condition nécessaire est établie (etablie, ou sous hypothèses)
%   false  elle n'est pas établie au terme d'un calcul complet (ecartee, contradictoire, non_certifiee, inconnue) : un
%          non-établissement, pas une réfutation
%   null   la requête n'a pas de condition nécessaire (aucune), ou son calcul est incomplet (incomplet), ou elle est mal
%          formée (mal_formee : elle n'a pas été calculée)
necessaire(Ne, Nec) :-
    (   memberchk(Ne, [aucune, incomplet, mal_formee]) -> Nec = null
    ;   memberchk(Ne, [etablie, etablie_sous_hypotheses]) -> Nec = true
    ;   memberchk(Ne, [ecartee, contradictoire, non_certifiee, inconnue]) -> Nec = false
    ;   domain_error(statut_de_la_condition_necessaire, Ne)
    ).

% le statut de compilation de la requête, et ses raisons : lus dans l'index compilé (jamais recalculés)
compilation(N, L, St, Rs, Famille) :-
    (   requetes_index:requete_compilee(N, L, _, _, _, St, Rs0, Famille) -> true
    ;   existence_error(requete_compilee, N-L)
    ),
    maplist(terme_texte, Rs0, Rs).

% I3 : la famille de constructions de la requête est-elle justifiée ? codage.pl l'affirme (familles_justifiees/1), ou non
famille_justifiee(Famille, Bool) :-
    (   codage:famille_justifiee(Famille) -> Bool = true ; Bool = false ).

terme_texte(T, S) :- format(string(S), "~q", [T]).

% les preuves : pour les statuts qui en portent, Detail est la liste des preuves du noyau
preuves_du_detail(St, Det, Ps) :-
    (   memberchk(St, [etabli, etablissable, candidat, conditionnel, rejete_par_le_verificateur])
    ->  must_be(list, Det), ( forall(member(P, Det), P = preuve(_, _, _, _, _, _)) -> Ps = Det ; domain_error(preuves, Det) )
    ;   Ps = []
    ).

preuve_json(Verdicts, P, _{referents: Rf, belnap: "V",
                           derivation: _{positive: true, negative: false},
                           certification: _{positive: Pos, negative: false},
                           verificateur: Verif,
                           hypotheses: HJs,
                           terme: T}) :-
    P = preuve(_, _, _, Sigma, _, Hs),
    referents_json(Sigma, Rf),
    maplist(hypothese_json, Hs, HJs),
    % le verdict du vérificateur de cette preuve : accepte, rejete, ou non_verifie (le vérificateur ne l'a pas examinée :
    % codage.pl s'arrête à la première preuve rejetée) ; il vient des appels de verificateur:verifier/5, jamais d'une déduction
    variant_sha1(P, H),
    (   memberchk(H-Vd, Verdicts) -> Verif = Vd ; Verif = "non_verifie" ),
    % une preuve est une solution certifiable : valeur (1,0) ; C+ : certifiée sans hypothèse et acceptée par le
    % vérificateur (une preuve rejetée a C+ faux)
    ( Hs == [], Verif == "accepte" -> Pos = true ; Pos = false ),
    format(string(T), "~q", [P]).

referents_json(Sigma, Dict) :-
    findall(K-V, ( member(X-Val, Sigma), cle_variable(X, K), format(string(V), "~w", [Val]) ), Ps),
    dict_pairs(Dict, referents, Ps).
cle_variable(v(Nom), K) :- !, ( atom(Nom) -> K = Nom ; term_to_atom(Nom, K) ).
cle_variable(X, K) :- term_to_atom(X, K).

hypotheses_des_preuves(Ps, Hs) :-
    findall(H, ( member(preuve(_, _, _, _, _, L), Ps), member(H, L) ), Hs0), sort(Hs0, Hs).

hypothese_json(H, _{nature: Nature, contenu: C}) :-
    callable(H), functor(H, N, _),
    natures_hypotheses(Ns),
    ( memberchk(N, Ns) -> true ; domain_error(nature_d_hypothese, H) ),
    atom_string(N, Nature), format(string(C), "~q", [H]).

% --- L'exploitabilité (§ 3 : les quatre dimensions) ----------------------------------------------------------------------
% jamais exploitable : un statut autre qu'établi (un conditionnel, un établissable : la famille n'est pas justifiée), une
% hypothèse (K ne porte aucun statut : aucune n'est attestée), une compilation partielle, un code ou un document incomplet

exploitabilite(St, Hs, CompSt, CodeComplet, DocComplet, _{exploitable: Exp, raison: Raison}) :-
    (   memberchk(St, [conditionnel, conditionnel_par_derivation]) -> Exp = false, Raison = "conditionnel"
    ;   St == etablissable -> Exp = false, Raison = "etablissable : la famille de constructions n'est pas justifiée"
    ;   St \== etabli -> Exp = false, atom_string(St, Raison)
    ;   Hs \== [] -> Exp = false, Raison = "hypothèse non attestée"
    ;   CompSt \== compilee -> Exp = false, Raison = "compilation partielle"
    ;   CodeComplet == false -> Exp = false, Raison = "code incomplet"
    ;   DocComplet == false -> Exp = false, Raison = "document incomplet"
    ;   Exp = true, Raison = "etabli, complet, sans hypothèse, compilation complète"
    ).

% --- Les raisons de non-établissement ----------------------------------------------------------------------------------------
% un code établi n'en a aucune. Sinon : celles que le noyau fournit, lues dans ses structures, puis celles de T1/T2 qu'il
% ne fournit pas (E7), non disponibles. Un statut « établissable » n'a de raison listée que celles qui s'y appliquent
% (la famille non justifiée est dans le statut lui-même).

raisons(etabli, _, Co, _, _, Interrompu, _, Rs) :- !,
    (   Co == incomplet -> Rs = [_{code: "budget_interrompu", disponible: true, detail: Interrompu}] ; Rs = [] ).
raisons(St, Det, Co, CompSt, CompRs, Interrompu, Hs, Rs) :-
    findall(R, raison_fournie(St, Det, Co, CompSt, CompRs, Interrompu, Hs, R), Fournies),
    findall(_{code: Nom, disponible: false, detail: "non fournie par le noyau 0.3"},
            ( raisons_t1t2(Ts), member(T, Ts), atom_string(T, Nom) ), Indispo),
    append(Fournies, Indispo, Rs).

raison_fournie(St, _, _, _, _, _, _, R) :-
    St == sans_suffisante, R = _{code: "sans_suffisante", disponible: true, detail: _{statut: "sans_suffisante"}}.
% les atomes sans appui : seulement si le noyau les rend (partiel/2) ; sinon la raison n'est pas donnée
raison_fournie(incomplet, Det, _, _, _, _, _, R) :-
    Det = [partiel(_, Manq)],
    maplist(atome_manquant, Manq, As), R = _{code: "appui_manquant", disponible: true, detail: _{atomes: As}}.
raison_fournie(St, _, _, _, _, _, Hs, R) :-
    memberchk(St, [conditionnel, conditionnel_par_derivation]),
    findall(S, ( member(H, Hs), S = H.contenu ), Ss),
    R = _{code: "hypothese_requise", disponible: true, detail: _{hypotheses: Ss}}.
raison_fournie(contradictoire, Det, _, _, _, _, _, R) :-
    findall(_{referents: Rf, nature: Nat, atomes: As},
            ( member(contradictoire(S, Nature, Atomes), Det), referents_json(S, Rf), atom_string(Nature, Nat),
              findall(_{atome: A, positifs: Ps, negatifs: Ns},
                      ( member(At-Qp-Qn, Atomes), terme_texte(At, A),
                        maplist(terme_texte, Qp, Ps), maplist(terme_texte, Qn, Ns) ), As) ),
            Subs),
    Subs \== [],
    R = _{code: "contradiction", disponible: true, detail: _{substitutions: Subs}}.
raison_fournie(non_certifie, Det, _, _, _, _, _, R) :-
    findall(_{referents: Rf}, ( member(S, Det), referents_json(S, Rf) ), Subs),
    Subs \== [],
    R = _{code: "non_certifiable", disponible: true,
          detail: _{substitutions: Subs,
                    appui_negatif: _{disponible: false,
                                     detail: "le noyau ne rend que les substitutions non certifiables, pas l'appui négatif connu"}}}.
raison_fournie(suffisante_ecartee, Det, _, _, _, _, _, R) :-
    findall(_{referents: Rf, fondements: Fs}, ( member(refutation(S, _, Fd), Det), referents_json(S, Rf), maplist(terme_texte, Fd, Fs) ),
            Refs),
    Refs \== [],
    R = _{code: "refutation_locale", disponible: true, detail: _{refutations: Refs}}.
% le budget épuisé, ou le délai du document (le détail dit lequel)
raison_fournie(St, _, Co, _, _, Interrompu, _, R) :-
    ( St == incomplet -> true ; Co == incomplet ),
    R = _{code: "budget_interrompu", disponible: true, detail: Interrompu}.
raison_fournie(St, _, _, CompSt, CompRs, _, _, R) :-
    St \== etabli, CompSt \== compilee,
    atom_string(CompSt, CS),
    R = _{code: "compilation_partielle", disponible: true, detail: _{statut: CS, raisons: CompRs}}.

atome_manquant(_-A, S) :- !, terme_texte(A, S).
atome_manquant(A, S) :- terme_texte(A, S).

% --- Les réfutations --------------------------------------------------------------------------------------------------------------

un_ecarte(N, refutation(S, Portee, Fondements), _{notation: Notation, portee: P, referents: Rf, fondements: Fs}) :-
    format(string(Notation), "~w", [N]), format(string(P), "~w", [Portee]),
    referents_json(S, Rf), maplist(terme_texte, Fondements, Fs).
