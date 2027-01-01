:- encoding(utf8).
/*  Campagne A, lot A2 : le harnais d'exécution des instances (SPEC_CAMPAGNE_A.md, § 7 ligne A2).

    ksa_executer(+Instance, -Res)
        Exécute une instance (ksa_instances.pl) : le K de la couche I (ksa_k.pl) est construit dans un module temporaire, puis
          noyau       satisfaction:satisfaire/5                          (le noyau optimisé)
          vue         satisfaction:solutions_classees/5                  (la vue que la référence doit reproduire)
          reference   satisfaction_reference:vue_reference/5 et statut_reference/5
          verificateur verificateur:verifier/6 sur chaque preuve rendue par le noyau
          sortie      codage:coder/5 (sur un index d'une ligne, installé le temps de l'appel) puis sortie_noyau:codes_vers_json/5,
                      avec KCtx = kctx(K, Version, Usage), Usage = "tests" (AFF-1) sauf option usage("normal")
        Res = res{ id, cas, mode, bilan, etapes, anomalies }
          bilan      ok | erreur_prevue(Etape, Erreur) | erreur(Etape, Erreur) | saute(Raison)
          etapes     [Etape-Resultat] ; Resultat : ok(Resume) | exc(Terme) | echec
          anomalies  [A, …] : constats que le harnais NE JUGE PAS (le lot A7 les arbitre) : vues_noyau_reference_differentes,
                     statuts_noyau_reference_differents, preuve_non_acceptee(V), preuve_sans_verdict
        Le harnais ne lit aucun attendu : il vérifie seulement que l'instance s'exécute. Une exception est classée « erreur_prevue » si le
        cas annonce une erreur parmi ses attendus (instance.erreur_prevue), sinon « erreur » ; elle n'est jamais avalée.
        Sauts, comptés et dits (jamais silencieux) : un interrupteur d'INC-6 (inc(_) : le noyau n'a pas d'interrupteur, ce sont ceux de
        l'oracle O1) ; une politique à index (rang_traduction_cumule : l'index des rangs n'est pas dans le dépôt ; elle s'exécute si la
        variable OEDIPAMAAS_BASE donne une base qui le contient, preference:preparer_politique/3).
        La politique « prefere_n2 » (un témoin adverse du banc, comme t_cl_prefere_n2 de test_preference_classe.pl) est enregistrée dans
        preference:politique/3 le temps de ksa_avec_politiques/1, jamais ailleurs.

    ksa_executer_tout(+Instances, -Resultats)  ksa_resume(+Resultats, -Resume)  (comptes par bilan, par anomalie)  */
:- module(ksa_harnais, [ ksa_executer/2, ksa_executer/3, ksa_executer_tout/2, ksa_resume/2, ksa_avec_politiques/1,
                         ksa_graphe_de/3, ksa_politique_executable/2 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(aggregate)).
:- use_module('../../../oedipamaas/socle/satisfaction', []).
:- use_module('../../../oedipamaas/socle/satisfaction_reference', []).
:- use_module('../../../oedipamaas/socle/verificateur', []).
:- use_module('../../../oedipamaas/socle/sortie_noyau', []).
:- use_module('../../../oedipamaas/socle/codage', []).
:- use_module('../familles_d_essai', []).
:- use_module('../libelles_d_essai', [libelle_d_essai/2]).
:- use_module('../../../oedipamaas/socle/preference', []).
:- use_module(ksa_k).

:- dynamic requetes_index:requete_compilee/8.
:- meta_predicate ksa_avec_politiques(0).

% =====================================================================================================================
% Le graphe (même construction que t_harnais:graphe_de/3, recopiée pour ne pas charger les cas de NOYAU 0.4 ; un test les compare)
% =====================================================================================================================

ksa_graphe_de(LT, Fs0, G) :-
    exclude(marqueur, Fs0, Fs1), include(marqueur, Fs0, Ms),
    findall(A, ( member(F, Fs1), identifiant(F, A) ), As),
    findall(Q, ( member(A, As), qualificatif(A, Ms, Q) ), Qs),
    findall(passage(P, 0, 1), ( member(F, Fs1), identifiant(F, _), arg(_, F, P), atom(P), sub_atom(P, 0, 2, _, p_) ), Ps0),
    sort(Ps0, Ps), append([[texte("x"), doc(LT, inconnu)], Fs1, Qs, Ps], G).
marqueur(neg(_)). marqueur(mod(_, _)). marqueur(por(_, _)). marqueur(enon(_, _)).
identifiant(entite(A, _, _), A). identifiant(nom(A, _, _, _), A). identifiant(propriete(A, _, _, _), A).
identifiant(evenement(A, _, _), A). identifiant(relation(A, _, _, _, _), A).
qualificatif(A, Ms, polarite(A, Po)) :- ( memberchk(neg(A), Ms) -> Po = neg ; Po = pos ).
qualificatif(A, Ms, modalite(A, M)) :- ( memberchk(mod(A, M), Ms) -> true ; M = affirme ).
qualificatif(A, Ms, portee(A, P)) :- ( memberchk(por(A, P), Ms) -> true ; P = represente ).
qualificatif(A, Ms, enonciateur(A, Q)) :- ( memberchk(enon(A, Q), Ms) -> true ; Q = auteur ).

% =====================================================================================================================
% Les politiques de préférence
% =====================================================================================================================

% la politique adverse « prefere_n2 » (comme t_cl_prefere_n2) : enregistrée le temps du but
ksa_avec_politiques(But) :-
    setup_call_cleanup(enregistrer_politiques, once(But), retirer_politiques).
enregistrer_politiques :-
    retirer_politiques,
    assertz(preference:politique(prefere_n2, 1, aucune)),
    assertz(( preference:cle_candidat(prefere_n2, _, candidat(_, appui(O, _, _, _), _, _), C) :- ( O == n2 -> C = 0 ; C = 1 ) )).
retirer_politiques :-
    retractall(preference:politique(prefere_n2, _, _)),
    retractall(preference:cle_candidat(prefere_n2, _, _, _)).

% ksa_politique_executable(+Nom, -Verdict) : oui | non(Raison)
ksa_politique_executable(historique, oui) :- !.
ksa_politique_executable(Nom, V) :-
    (   preference:politique(Nom, _, Index)
    ->  (   Index == aucune -> V = oui
        ;   getenv('OEDIPAMAAS_BASE', Base), Base \== ''
        ->  catch(( preference:preparer_politique(Nom, Base, _) -> V = oui ; V = non(preparation_echouee) ),
                  error(Terme, _), ( functor(Terme, F, _), V = non(preparation_impossible(F)) ))
        ;   V = non(index_absent(Index)) )
    ;   V = non(politique_inconnue(Nom)) ).

% =====================================================================================================================
% L'exécution
% =====================================================================================================================

ksa_executer(Inst, Res) :- ksa_executer(Inst, [], Res).

% Options : usage("tests" | "normal") (défaut "tests")
ksa_executer(Inst, Opts, Res) :-
    get_dict(id, Inst, Id), get_dict(cas, Inst, Cas), get_dict(mode, Inst, Mode),
    get_dict(inc, Inst, Inc), get_dict(politique, Inst, Pol),
    ksa_avec_politiques(( Inc \== none
                        ->  saute(Id, Cas, Mode, inc(Inc), Res)
                        ;   ksa_politique_executable(Pol, non(R))
                        ->  saute(Id, Cas, Mode, politique(Pol, R), Res)
                        ;   executer(Inst, Opts, Res)
                        )).

saute(Id, Cas, Mode, Raison, res{id: Id, cas: Cas, mode: Mode, bilan: saute(Raison), etapes: [], anomalies: []}).

executer(Inst, Opts, res{id: Id, cas: Cas, mode: Mode, bilan: Bilan, etapes: Etapes, anomalies: Anoms}) :-
    get_dict(id, Inst, Id), get_dict(cas, Inst, Cas), get_dict(mode, Inst, Mode), get_dict(marques, Inst, Marques),
    get_dict(source, Inst, Source),
    (   Source == ksa1 -> KOpts = [prov(ksa_cas:ksa_prov), prov_conteste(ksa_cas:ksa_prov_conteste)] ; KOpts = [] ),
    setup_call_cleanup(true,
                       ksa_k:ksa_k_temporaire(Id, Mode, Marques, KOpts, ksa_harnais:corps(Inst, Opts, Etapes)),
                       satisfaction:oublier_tables),
    get_dict(erreur_prevue, Inst, Prevue),
    bilan(Etapes, Prevue, Bilan),
    anomalies(Etapes, Anoms).

% les étapes : chaque but est exécuté, et son exception ou son échec est consigné
corps(Inst, Opts, Etapes, K) :-
    get_dict(lt, Inst, LT), get_dict(lq, Inst, LQ), get_dict(graphe, Inst, G0), get_dict(requete, Inst, Q),
    get_dict(politique, Inst, Pol), get_dict(cas, Inst, Cas),
    ksa_graphe_de(LT, G0, G),
    ( Pol == historique -> PrefOpts = [] ; PrefOpts = [preference(Pol)] ),
    ( memberchk(usage(U), Opts) -> Usage = U ; Usage = "tests" ),
    etape(noyau, ksa_harnais:appel_noyau(K, G, Q, LQ, PrefOpts), RNoyau),
    etape(vue, ksa_harnais:appel_vue(K, G, Q, LQ, PrefOpts), RVue),
    etape(reference, ksa_harnais:appel_reference(K, G, Q, LQ), RRef),
    etape(verificateur, ksa_harnais:appel_verificateur(K, G, Q, LQ, RNoyau), RVer),
    etape(sortie, ksa_harnais:appel_sortie(K, G, Q, LQ, Cas, PrefOpts, Usage), RSortie),
    Etapes = [noyau-RNoyau, vue-RVue, reference-RRef, verificateur-RVer, sortie-RSortie].

:- meta_predicate etape(+, 1, -).
etape(Nom, But, Res) :-
    (   catch(( call(But, Out) -> Res0 = ok(Out) ; Res0 = echec ), E, Res0 = exc(E)) -> true ; Res0 = echec ),
    Nom = Nom, Res = Res0.

% --- le noyau ---------------------------------------------------------------------------------------------------------------
appel_noyau(K, G, Q, LQ, PrefOpts, noyau(Statut, NPreuves, Complet, Hs, Preuves)) :-
    satisfaction:satisfaire(K, G, Q, [langue_requete(LQ)|PrefOpts], resultat(Statut, Els, Complet)),
    include([P]>>( P = preuve(_, _, _, _, _, _) ), Els, Preuves),
    length(Preuves, NPreuves),
    findall(H, ( member(preuve(_, _, _, _, _, H), Preuves) ), Hs).

appel_vue(K, G, Q, LQ, PrefOpts, vue(V)) :-
    satisfaction:solutions_classees(K, G, Q, [langue_requete(LQ)|PrefOpts], V).

appel_reference(K, G, Q, LQ, reference(V, S)) :-
    satisfaction_reference:vue_reference(K, G, Q, [langue_requete(LQ)], V),
    satisfaction_reference:statut_reference(K, G, Q, [langue_requete(LQ)], S).

% chaque preuve du noyau est soumise au vérificateur ; son verdict est consigné tel quel
appel_verificateur(K, G, Q, LQ, RNoyau, verdicts(Vs)) :-
    (   RNoyau = ok(noyau(_, _, _, _, Preuves)) -> true ; Preuves = [] ),
    findall(V, ( member(P, Preuves), verificateur:verifier(K, G, Q, LQ, P, V) ), Vs).

% --- la sortie : codage:coder/5 sur un index d'une ligne, puis codes_vers_json/5 ------------------------------------------------
appel_sortie(K, G, Q, LQ, Cas, PrefOpts, Usage, sortie(Codes, NEcartes, Complet)) :-
    Q = requete(_, F),
    setup_call_cleanup(installer_index(Cas, LQ, F, Sauve),
                       sortie_(K, G, LQ, Cas, PrefOpts, Usage, Codes, NEcartes, Complet),
                       retablir_index(Sauve)).

sortie_(K, G, LQ, _Cas, PrefOpts, Usage, Codes, NEcartes, Complet) :-
    codage:coder(LQ, G, exhaustif, [k(K), normaliser(non)|PrefOpts], R),
    findall(H-"accepte", ( member(code(_, S, Det, _), R), memberchk(S, [etabli, etablissable, candidat, conditionnel]),
                           member(P, Det), P = preuve(_, _, _, _, _, _), variant_sha1(P, H) ), Vs),
    sortie_noyau:kctx_de(K, Usage, KC),
    sortie_noyau:codes_vers_json(LQ, reglage(300000, 30000, [], Vs), R, KC, sortie(Js, Ecartes, _, Complet)),
    length(Ecartes, NEcartes),
    findall(c(Notation, Statut, Postulats, Exploitable, Raison),
            ( member(J, Js), get_dict(notation, J, Notation),
              get_dict(satisfaction, J, Sat), get_dict(statut, Sat, Statut),
              get_dict(qualification, J, Qual), get_dict(postulats, Qual, Postulats),
              get_dict(exploitabilite, J, Expl), get_dict(exploitable, Expl, Exploitable), get_dict(raison, Expl, Raison) ),
            Codes).

% l'index du processus est remplacé par une ligne le temps de l'appel, puis rétabli ; la famille de la ligne est justifiée le temps de l'appel
installer_index(Cas, LQ, F, sauve(Index, Familles)) :-
    findall(r(A, B, C, D, E, St, Rs, Fa), requetes_index:requete_compilee(A, B, C, D, E, St, Rs, Fa), Index),
    findall(Fs, codage:familles_justifiees(Fs), Familles),
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    familles_d_essai:famille_de_l_index(classe, F, Famille),
    assertz(requetes_index:requete_compilee(Cas, LQ, classe, requete(Cas, F), aucune, compilee, [], Famille)),
    libelle_d_essai(Cas, LQ),
    retractall(codage:familles_justifiees(_)), familles_d_essai:approuver_les_requetes,
    codage:reindexer.
retablir_index(sauve(Index, Familles)) :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    forall(member(r(A, B, C, D, E, St, Rs, Fa), Index), assertz(requetes_index:requete_compilee(A, B, C, D, E, St, Rs, Fa))),
    retractall(codage:familles_justifiees(_)),
    forall(member(Fs, Familles), assertz(codage:familles_justifiees(Fs))),
    codage:reindexer.

% =====================================================================================================================
% Le bilan et les constats
% =====================================================================================================================

bilan(Etapes, Prevue, Bilan) :-
    (   member(Nom-Res, Etapes), ( Res = exc(E), Err = E ; Res == echec, Err = echec )
    ->  (   Prevue == true -> Bilan = erreur_prevue(Nom, Err) ; Bilan = erreur(Nom, Err) )
    ;   Bilan = ok ).

anomalies(Etapes, Anoms) :-
    findall(A, anomalie(Etapes, A), Anoms0), sort(Anoms0, Anoms).
anomalie(Etapes, vues_noyau_reference_differentes) :-
    memberchk(vue-ok(vue(V1)), Etapes), memberchk(reference-ok(reference(V2, _)), Etapes), V1 \== V2.
anomalie(Etapes, statuts_noyau_reference_differents(S1, S2)) :-
    memberchk(noyau-ok(noyau(S1, _, _, _, _)), Etapes), memberchk(reference-ok(reference(_, S2)), Etapes), S1 \== S2.
anomalie(Etapes, preuve_non_acceptee(V)) :-
    memberchk(verificateur-ok(verdicts(Vs)), Etapes), member(V, Vs), V \== accepte.

% =====================================================================================================================
% Les exécutions en série
% =====================================================================================================================

ksa_executer_tout(Insts, Resultats) :- maplist(ksa_executer, Insts, Resultats).

% ksa_resume(+Resultats, -Resume) : Resume = resume(N, Bilans, Anomalies) ; Bilans : [Genre-Nombre], Anomalies : [Genre-Nombre]
ksa_resume(Rs, resume(N, Bilans, Anoms)) :-
    length(Rs, N),
    findall(G, ( member(R, Rs), get_dict(bilan, R, B), genre_bilan(B, G) ), Gs0), msort(Gs0, Gs),
    compte(Gs, Bilans),
    findall(G, ( member(R, Rs), get_dict(anomalies, R, As), member(A, As), functor(A, G, _) ), Gs1), msort(Gs1, Gs2),
    compte(Gs2, Anoms).
genre_bilan(ok, ok).
genre_bilan(erreur_prevue(_, _), erreur_prevue).
genre_bilan(erreur(_, _), erreur).
genre_bilan(saute(R), saute(G)) :- functor(R, G, _).
compte([], []).
compte([G|Gs], [G-N|T]) :- take_while(G, Gs, N0, Rest), N is N0 + 1, compte(Rest, T).
take_while(G, [G1|Gs], N, Rest) :- G1 == G, !, take_while(G, Gs, N0, Rest), N is N0 + 1.
take_while(_, Gs, 0, Gs).
