/*  La commande publique du noyau 0.4, tranche 1 : ce qui se teste sans le moteur 0.4 (codage.pl et satisfaction.pl).

    SPÉCIFICATION : la tâche « commande publique et protocole 1.1 » de NOYAU 0.4, tranche 1, points 2, 4 et 5 :
      - 2 : `usage(tests)` est refusé (code d'erreur nommé, code de sortie 2) sauf avec --k-essai ;
      - 4 : la vérification bornée : passé le délai du document, plus aucune vérification ne commence ; une preuve non examinée
        a le verdict `non_verifie` ; un appel du vérificateur en cours n'est jamais interrompu ; la validation du graphe
        (assertions:valider/2) est mémorisée par l'empreinte du graphe, et le verdict est le même avec et sans mémo ;
      - 5 : requetes_index.pl se charge par son .qlf, placé dans le dossier de la base ; un .qlf périmé est régénéré, jamais
        utilisé en silence ; les 81 394 faits, dans le même ordre, avec la même empreinte, qu'on les charge de la source ou du .qlf.

    Les valeurs attendues viennent de ces énoncés. Les preuves viennent de la référence (satisfaction_reference.pl) sur les
    cas de tests/plunit/donnees_noyau04 : le vérificateur les accepte (test_verificateur_04.pl). Le point 5 sur la base réelle
    demande OEDIPAMAAS_BASE (requetes_index.pl) ; sans elle ce test est sauté, les autres tournent sur une base synthétique.

    Les tests qui demandent le moteur 0.4 (codage:coder/5 sur verifier/6 et sur le K choisi) sont dans tests/test_commande_noyau.py.  */
:- use_module('../../oedipamaas/socle/oedipamaas').
:- use_module('../../oedipamaas/socle/satisfaction_reference').
:- use_module('../../oedipamaas/socle/verificateur').
:- use_module('../../oedipamaas/socle/assertions').
:- use_module('donnees_noyau04/verif_harnais').
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module(adaptation_04, [k04/3]).
:- use_module(connaissances_essai, []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(aggregate)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(sha)).
:- use_module(library(yall)).
:- encoding(utf8).

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).

% ------------------------------------------------------------------------------------------------------------------
% les preuves d'un cas de la référence

preuve_du_cas(Id, K, G, Q, LQ, P) :-
    cas(Id, 1, _, Kn, Mode, LT, LQ, Fs, Q, _, _), k_du_cas(Kn, Mode, K), graphe_du_cas(LT, Fs, G),
    preuves_reference(K, G, Q, [langue_requete(LQ)], Ps), Ps = [P|_].

% les cas dont la référence rend une preuve établie (celle que le vérificateur accepte)
cas_etabli(Id) :- cas(Id, 1, _, _, _, _, _, _, _, attendu(St, _), _), memberchk(St, [etablie, etablie_sous_hypotheses]).

% un graphe que assertions:valider/2 refuse, avec sa preuve (l'empreinte du graphe recalculée : le contrôle visé est la validation)
graphe_invalide(Id, K, G2, Q, LQ, P3) :-
    preuve_du_cas(Id, K, G, Q, LQ, P), G2 = [machin_inconnu(x)|G],
    P = preuve(I, [N, C, graphe(_), L], R, S, Js, H), msort(G2, Gs), variant_sha1(Gs, Hh),
    P3 = preuve(I, [N, C, graphe(Hh), L], R, S, Js, H).

% ------------------------------------------------------------------------------------------------------------------
% le mémo de la validation du graphe (point 4)

:- begin_tests(memo_du_verificateur).

% le verdict est le même à froid (mémo vide), à chaud (le graphe y est) et sans mémo (vidé avant chaque appel)
test(meme_verdict_avec_et_sans_memo, [forall(cas_etabli(Id))]) :-
    preuve_du_cas(Id, K, G, Q, LQ, P),
    vider_memo_graphes, verifier(K, G, Q, LQ, P, Froid), taille_memo_graphes(N1),
    verifier(K, G, Q, LQ, P, Chaud),
    vider_memo_graphes, verifier(K, G, Q, LQ, P, SansMemo),
    % le contrat est l'égalité des verdicts ; que la preuve soit acceptée est le sujet de test_verificateur_04.pl (le verdict est
    % ici accepte ou rejete, jamais autre chose : voir la note de SYNTHESE sur c17 et c23 quand la commande est chargée)
    assertion(( Froid == accepte ; Froid = rejete(_) )),
    assertion(Chaud == Froid), assertion(SansMemo == Froid), assertion(N1 == 1).

test(meme_verdict_pour_un_graphe_invalide) :-
    cas_etabli(Id), !, graphe_invalide(Id, K, G, Q, LQ, P),
    vider_memo_graphes, verifier(K, G, Q, LQ, P, Froid), taille_memo_graphes(N1),
    verifier(K, G, Q, LQ, P, Chaud),                    % le refus est mémorisé lui aussi
    vider_memo_graphes, verifier(K, G, Q, LQ, P, SansMemo),
    assertion(Froid == rejete([graphe_invalide])), assertion(Chaud == Froid), assertion(SansMemo == Froid), assertion(N1 == 1).

test(le_graphe_n_est_valide_qu_une_fois) :-                   % ce que le mémo économise : la règle de assertions.pl n'est pas rejouée
    cas_etabli(Id), !, preuve_du_cas(Id, K, G, Q, LQ, P),
    nb_setval(compte_valider, 0),
    wrap_predicate(assertions:valider(_, _), compte_valider, W, ( nb_getval(compte_valider, C), C1 is C + 1, nb_setval(compte_valider, C1), call(W) )),
    setup_call_cleanup(true,
        ( vider_memo_graphes,
          verifier(K, G, Q, LQ, P, _), nb_getval(compte_valider, A),
          verifier(K, G, Q, LQ, P, _), verifier(K, G, Q, LQ, P, _), nb_getval(compte_valider, B) ),
        unwrap_predicate(assertions:valider/2, compte_valider)),
    assertion(A == 1), assertion(B == 1).

test(un_autre_graphe_n_herite_pas_du_verdict) :-               % le mémo est par graphe : un graphe valide puis un invalide
    cas_etabli(Id), !, preuve_du_cas(Id, K, G, Q, LQ, P), graphe_invalide(Id, K, G2, Q, LQ, P2),
    vider_memo_graphes,
    verifier(K, G, Q, LQ, P, V1), verifier(K, G2, Q, LQ, P2, V2), verifier(K, G, Q, LQ, P, V3), verifier(K, G2, Q, LQ, P2, V4),
    assertion(V1 == accepte), assertion(V2 == rejete([graphe_invalide])), assertion(V3 == accepte),
    assertion(V4 == rejete([graphe_invalide])), taille_memo_graphes(N), assertion(N == 2).

test(le_memo_est_borne) :-                                     % un lot ne le fait pas grossir : au plus 16 graphes
    vider_memo_graphes,
    forall(between(1, 40, I), ( G = [doc(fr, I)], ignore(verificateur:graphe_valide(G)) )),
    taille_memo_graphes(N), assertion(N =< 16), assertion(N >= 1).

test(vider_le_memo) :-
    cas_etabli(Id), !, preuve_du_cas(Id, K, G, Q, LQ, P), verifier(K, G, Q, LQ, P, _),
    vider_memo_graphes, taille_memo_graphes(N), assertion(N == 0).

:- end_tests(memo_du_verificateur).

% ------------------------------------------------------------------------------------------------------------------
% la vérification bornée (point 4) : oedipamaas:noter_verdict/3, posé en enveloppe de verificateur:verifier/6 comme dans la commande

verdict_note(P, V) :- variant_sha1(P, H), oedipamaas:verdict_preuve(H, V).

:- begin_tests(verification_bornee, [ setup(( oedipamaas:remettre_couts, oedipamaas:installer_verdicts )),
                                      cleanup(oedipamaas:retirer_verdicts) ]).

% l'échéance est passée : aucune vérification ne commence (le vérificateur n'est pas appelé), la preuve est notée non_verifie
test(apres_l_echeance_aucune_verification_ne_commence) :-
    cas_etabli(Id), !, preuve_du_cas(Id, K, G, Q, LQ, P),
    oedipamaas:remettre_couts, vider_memo_graphes,
    get_time(T), Passee is T - 1.0, nb_setval(verification_limite, Passee),
    (   verificateur:verifier(K, G, Q, LQ, P, accepte) -> Appel = reussi ; Appel = echoue ),
    taille_memo_graphes(N),                                 % le vérificateur, appelé, aurait validé (et mémorisé) le graphe
    verdict_note(P, V), nb_getval(verification_sautee, Sautee),
    assertion(Appel == echoue), assertion(N == 0), assertion(V == "non_verifie"), assertion(Sautee == true).

test(avant_l_echeance_la_preuve_est_verifiee) :-               % contrôle négatif du précédent : sans échéance passée, le vérificateur tourne
    cas_etabli(Id), !, preuve_du_cas(Id, K, G, Q, LQ, P),
    oedipamaas:remettre_couts, vider_memo_graphes,
    get_time(T), Future is T + 60.0, nb_setval(verification_limite, Future),
    verificateur:verifier(K, G, Q, LQ, P, accepte),
    taille_memo_graphes(N), verdict_note(P, V), nb_getval(verification_sautee, Sautee),
    assertion(N == 1), assertion(V == "accepte"), assertion(Sautee == false).

test(sans_echeance_la_preuve_est_verifiee) :-                  % hors d'un document (verification_limite = aucune) : jamais de saut
    cas_etabli(Id), !, preuve_du_cas(Id, K, G, Q, LQ, P),
    oedipamaas:remettre_couts, vider_memo_graphes,
    verificateur:verifier(K, G, Q, LQ, P, accepte), verdict_note(P, V),
    assertion(V == "accepte").

test(une_preuve_deja_acceptee_reste_acceptee_apres_l_echeance) :-    % le verdict déjà établi n'est pas perdu
    cas_etabli(Id), !, preuve_du_cas(Id, K, G, Q, LQ, P),
    oedipamaas:remettre_couts,
    get_time(T), Future is T + 60.0, nb_setval(verification_limite, Future),
    verificateur:verifier(K, G, Q, LQ, P, accepte),
    Passee is T - 1.0, nb_setval(verification_limite, Passee), vider_memo_graphes,
    verificateur:verifier(K, G, Q, LQ, P, accepte),         % réussit sans appeler le vérificateur
    taille_memo_graphes(N), verdict_note(P, V), nb_getval(verification_sautee, Sautee),
    assertion(N == 0), assertion(V == "accepte"), assertion(Sautee == false).

test(une_preuve_rejetee_reste_rejetee_apres_l_echeance) :-
    cas_etabli(Id), !, graphe_invalide(Id, K, G, Q, LQ, P),
    oedipamaas:remettre_couts,
    get_time(T), Future is T + 60.0, nb_setval(verification_limite, Future),
    \+ verificateur:verifier(K, G, Q, LQ, P, accepte),
    Passee is T - 1.0, nb_setval(verification_limite, Passee),
    \+ verificateur:verifier(K, G, Q, LQ, P, accepte),
    verdict_note(P, V), nb_getval(verification_sautee, Sautee),
    assertion(V == "rejete"), assertion(Sautee == false).

% Q3 : les preuves avant interruption suivent la même règle, sans exception : aucune vérification ne commence après l'échéance
% (pas de demi-durée en plus) ; elles sont alors rapportées « non_verifie ». Ces tests sont dans le groupe suivant
% (preuves_avant_interruption), qui fait tourner le vrai codage et le vrai prédicat codage:preuves_avant_interruption/1.

% un appel du vérificateur déjà commencé n'est JAMAIS interrompu : l'échéance passe pendant l'appel, qui va à son terme
test(un_appel_en_cours_n_est_jamais_interrompu) :-
    P = preuve(p_lent, [], r, [], [], []),
    oedipamaas:remettre_couts, get_time(T), Limite is T + 0.2, nb_setval(verification_limite, Limite),
    oedipamaas:noter_verdict(P, V, ( sleep(0.5), V = accepte )),    % l'échéance tombe pendant le sommeil
    assertion(V == accepte), verdict_note(P, Note), assertion(Note == "accepte"),
    nb_getval(verification_sautee, Sautee), assertion(Sautee == false),
    % la preuve suivante, après l'échéance, n'est pas commencée
    P2 = preuve(p_suivante, [], r, [], [], []), Appel = appel(non),
    (   oedipamaas:noter_verdict(P2, _, ( nb_setarg(1, Appel, oui) )) -> Suite = reussi ; Suite = echoue ),
    arg(1, Appel, A), verdict_note(P2, Note2),
    assertion(Suite == echoue), assertion(A == non), assertion(Note2 == "non_verifie").

test(un_appel_en_cours_qui_echoue_est_note_rejete) :-
    P = preuve(p_rejetee, [], r, [], [], []),
    oedipamaas:remettre_couts, get_time(T), Limite is T + 60.0, nb_setval(verification_limite, Limite),
    \+ oedipamaas:noter_verdict(P, _, fail), verdict_note(P, V), assertion(V == "rejete").

test(remettre_couts_efface_les_verdicts_et_l_echeance) :-
    P = preuve(p_x, [], r, [], [], []),
    get_time(T), Passee is T - 1.0, nb_setval(verification_limite, Passee),
    \+ oedipamaas:noter_verdict(P, _, true),
    oedipamaas:remettre_couts,
    assertion(\+ verdict_note(P, _)),
    nb_getval(verification_limite, L), assertion(L == aucune),
    nb_getval(verification_sautee, S), assertion(S == false).

:- end_tests(verification_bornee).

% ------------------------------------------------------------------------------------------------------------------
% NOYAU 0.4, Q3 : les preuves conditionnelles trouvées avant une interruption (docs/NOYAU_0_4.md, l. 21-24)
%
% SPÉCIFICATION : elles sont rendues dans diagnostic.preuves_avant_interruption, vérifiées, avec la mention « calcul incomplet »,
% hors de `codes`, de tout statut et de toute mesure de rappel ; le statut reste « incomplet » (D32). La vérification est bornée :
% aucune vérification ne commence après l'échéance du document, et une preuve non vérifiée reste « non_verifie ».
%
% Ces tests font tourner le vrai codage (codage:coder/5) et le vrai fournisseur codage:preuves_avant_interruption/1 : aucun
% prédicat n'est fabriqué. Le moteur n'a pas de point d'arrêt à une date donnée ; l'interruption est SIMULÉE de façon
% déterministe : une enveloppe de satisfaction:certifiable/5 (appelé une fois par solution certifiée) met l'échéance de la
% requête dans le passé juste après sa première solution sous hypothèses : le prochain appui examiné lève temps_depasse. Une
% échéance déjà passée à un point d'appui donné : la requête a certifié une solution entière, puis l'échéance tombe.
% L'index des requêtes est synthétique (deux requêtes) ; il remplace celui du processus le temps du test, et tout est rétabli
% ensuite (index, enveloppe, état du codage, tables du noyau, mémo des graphes).

index_q3_source(Fichier) :-
    tmp_file_stream(utf8, Fichier0, S0), close(S0), file_name_extension(Fichier0, pl, Fichier),
    rename_file(Fichier0, Fichier),
    setup_call_cleanup(open(Fichier, write, S, [encoding(utf8)]),
        ( format(S, ":- module(requetes_index, [requete_compilee/8]).~n", []),
          forall(entree_q3(N, Su),
                 format(S, "requete_compilee(~q, essai, classe, ~q, aucune, compilee, [], f).~n", [N, Su])) ),
        close(S)).
entree_q3('P', requete('P', type(v(x), fruit))).
entree_q3('Q', requete('Q', et([type(v(x), fruit), type(v(y), forme)]))).

installer_q3(Avant-Fichier) :-
    (   current_predicate(requetes_index:requete_compilee/8)
    ->  findall(f(A, B, C, D, E, F, G, H), requetes_index:requete_compilee(A, B, C, D, E, F, G, H), Avant)
    ;   Avant = aucun
    ),
    index_q3_source(Fichier),
    load_files(Fichier, [redefine_module(true), silent(true)]), retablir_codage.

% l'état que le codage et le noyau gardent d'un calcul : l'index des clés, l'index inverse des types, la liste des preuves
% avant interruption, les tables de K, le mémo des graphes du vérificateur
retablir_codage :-
    retractall(codage:cle(_, _, _)), retractall(codage:indexe),
    retractall(codage:inv_noeud(_, _, _, _)), retractall(codage:inv_pret(_, _, _)),
    retractall(codage:avant_interruption_(_)),
    satisfaction:oublier_tables, vider_memo_graphes.

retablir_q3(Avant-Fichier) :-
    unload_file(Fichier), delete_file(Fichier),
    (   Avant == aucun -> true
    ;   index_depuis_faits(Avant, F2), load_files(F2, [redefine_module(true), silent(true)]), delete_file(F2)
    ),
    retablir_codage.
index_depuis_faits(Fs, Fichier) :-
    tmp_file_stream(utf8, Fichier0, S0), close(S0), file_name_extension(Fichier0, pl, Fichier), rename_file(Fichier0, Fichier),
    setup_call_cleanup(open(Fichier, write, S, [encoding(utf8)]),
        ( format(S, ":- module(requetes_index, [requete_compilee/8]).~n", []),
          forall(member(F, Fs), ( F =.. [_|As], T =.. [requete_compilee|As], format(S, "~q.~n", [T]) )) ),
        close(S)).

index_du_processus(Fs) :-
    (   current_predicate(requetes_index:requete_compilee/8)
    ->  findall(f(A, B, C, D, E, F, G, H), requetes_index:requete_compilee(A, B, C, D, E, F, G, H), Fs)
    ;   Fs = aucun
    ).

avec_q3(Goal) :- setup_call_cleanup(installer_q3(Etat), once(Goal), retablir_q3(Etat)).

% « pomme » : un fruit ou un objet ; « poire » : un fruit ou une forme. Chaque solution de P et de Q est sous hypothèse de sens
graphe_q3(G) :-
    graphe_du_cas(fr, [entite(e1, pomme, p_1), entite(e2, pomme, p_2), entite(e3, poire, p_3), entite(e4, poire, p_4)], G).

% l'échéance simulée
avec_echeance_simulee(Goal) :-
    setup_call_cleanup(
        wrap_predicate(satisfaction:certifiable(_, M, _, _, Cl), echeance_q3, W,
                       ( call(W),
                         (   nonvar(Cl), Cl = sous_hypotheses(_)
                         ->  get_time(T), Passee is T - 1.0, retractall(M:echeance(_)), assertz(M:echeance(Passee))
                         ;   true
                         ))),
        once(Goal),
        unwrap_predicate(satisfaction:certifiable/5, echeance_q3)).

% un document interrompu : le calcul réel (échéance du document lointaine, puis simulée tombée), ses codes et ses preuves
document_interrompu(K, G, Codes, Liste) :-
    graphe_q3(G), k04(connaissances_essai, [fr, essai], K),
    get_time(T0), Loin is T0 + 3600.0,
    avec_echeance_simulee(codage:coder(essai, G, indexe, [k(K), normaliser(non), echeance(Loin)], Codes)),
    codage:preuves_avant_interruption(Liste).

:- begin_tests(preuves_avant_interruption, [ setup(( oedipamaas:remettre_couts, oedipamaas:installer_verdicts )),
                                            cleanup(oedipamaas:retirer_verdicts) ]).

% le fournisseur du moteur existe et rien ne le fabrique : il est exporté par codage, défini par lui (aucune clause dynamique d'essai)
test(le_fournisseur_est_celui_du_moteur) :-
    assertion(predicate_property(codage:preuves_avant_interruption(_), defined)),
    assertion(\+ predicate_property(codage:preuves_avant_interruption(_), dynamic)),
    assertion(\+ predicate_property(codage:preuves_avant_interruption(_), foreign)).

% BOUT EN BOUT, les quatre exigences de Q3 sur un document interrompu après des preuves conditionnelles
test(un_document_interrompu_rend_ses_preuves_conditionnelles_verifiees_hors_des_codes) :-
    avec_q3(( oedipamaas:remettre_couts, document_interrompu(K, G, Codes, Liste),
              get_time(T), Future is T + 60.0,
              oedipamaas:preuves_avant_interruption(K, essai, Codes, Future, Avant),
              findall(H-V, oedipamaas:verdict_preuve(H, V), Verdicts),
              sortie_noyau:preuves_avant_interruption_json(Verdicts, Avant, Json),
              Liste = [_, _],
              % 1. le statut est « incomplet » (D32), pour chaque notation interrompue, et le document est incomplet
              assertion(forall(member(code(_, S, _, annexe(C, _)), Codes), ( S == incomplet, C == incomplet ))),
              assertion(Codes = [code('P', _, _, _), code('Q', _, _, _)]),
              % 2. la preuve est dans le diagnostic : une entrée par notation, avec la mention « calcul incomplet »
              assertion(Avant = [pi('P', [_]), pi('Q', [_])]),
              assertion(Json = [_{notation: "P", mention: _, preuves: [_]}, _{notation: "Q", mention: _, preuves: [_]}]),
              sortie_noyau:mention_calcul_incomplet(Mention),
              assertion(forall(member(E, Json), get_dict(mention, E, Mention))),
              % 3. elle n'est ni dans les codes ni dans un statut : ni dans le détail d'un code, ni comme statut
              assertion(forall(member(pi(_, Ps), Avant),
                               forall(member(P, Ps), \+ sub_term(P, Codes)))),
              assertion(\+ ( member(code(_, S2, _, _), Codes), memberchk(S2, [etabli, etablissable, candidat, conditionnel]) )),
              % 4. elle est vérifiée : le vérificateur l'a acceptée (verdict noté « accepte »), et il l'accepte sur le graphe et la requête rendus
              assertion(forall(member(pi(_, Ps), Avant), forall(member(P, Ps), verdict_note(P, "accepte")))),
              assertion(forall(member(E, Json), ( get_dict(preuves, E, Pjs), forall(member(Pj, Pjs), get_dict(verificateur, Pj, "accepte")) ))),
              forall(member(interrompue(N, G1, Q1, Ps1), Liste),
                     ( assertion(G1 == G), forall(member(P, Ps1), assertion(verificateur:verifier(K, G1, Q1, essai, P, accepte))),
                       assertion(memberchk(N, ['P', 'Q'])) )) )).

test(une_preuve_avant_interruption_est_complete_jamais_partielle) :-
    avec_q3(( document_interrompu(_, _, _, Liste),
              memberchk(interrompue('Q', _, _, Ps), Liste),
              assertion(Ps = [_|_]),
              forall(member(P, Ps), assertion(P = preuve('Q', _, _, [v(x)-_, v(y)-_], [_, _], [_, _]))) )).

test(preuves_avant_interruption_apres_l_echeance_ne_sont_pas_verifiees) :-
    avec_q3(( document_interrompu(K, _, Codes, _),
              oedipamaas:remettre_couts, vider_memo_graphes,
              get_time(T), Passee is T - 0.001,                    % l'échéance vient de passer : pas de délai de grâce
              oedipamaas:preuves_avant_interruption(K, essai, Codes, Passee, Avant),
              taille_memo_graphes(N), nb_getval(verification_sautee, Sautee),
              assertion(Avant = [pi('P', [_]), pi('Q', [_])]),    % elles sont rendues, mais non vérifiées
              assertion(N == 0),                                  % le vérificateur, appelé, aurait validé (et mémorisé) le graphe
              assertion(forall(member(pi(_, Ps), Avant), forall(member(P, Ps), verdict_note(P, "non_verifie")))),
              assertion(Sautee == true) )).

test(preuves_avant_interruption_avant_l_echeance_sont_verifiees) :-   % contrôle négatif : l'échéance n'est pas passée
    avec_q3(( document_interrompu(K, _, Codes, _),
              oedipamaas:remettre_couts, vider_memo_graphes,
              get_time(T), Future is T + 60.0,
              oedipamaas:preuves_avant_interruption(K, essai, Codes, Future, Avant),
              taille_memo_graphes(N), nb_getval(verification_sautee, Sautee),
              assertion(Avant = [pi('P', [_]), pi('Q', [_])]),
              assertion(N == 1),                                  % un seul graphe validé, pour les deux notations
              assertion(forall(member(pi(_, Ps), Avant), forall(member(P, Ps), verdict_note(P, "accepte")))),
              assertion(Sautee == false) )).

test(preuves_avant_interruption_d_un_document_complet_sont_vides) :-
    avec_q3(( graphe_q3(G), k04(connaissances_essai, [fr, essai], K), oedipamaas:remettre_couts, get_time(T),
              Loin is T + 3600.0,
              codage:coder(essai, G, indexe, [k(K), normaliser(non), echeance(Loin)], Codes),
              assertion(forall(member(code(_, S, _, annexe(C, _)), Codes), ( S == conditionnel, C == complet ))),
              codage:preuves_avant_interruption(Liste), assertion(Liste == []),
              oedipamaas:preuves_avant_interruption(K, essai, Codes, T, Avant), assertion(Avant == []) )).

test(un_document_interrompu_sans_preuve_trouvee_a_une_liste_vide) :-   % l'échéance est passée avant la première solution
    avec_q3(( graphe_q3(G), k04(connaissances_essai, [fr, essai], K), oedipamaas:remettre_couts, get_time(T),
              Passee is T - 1.0,
              codage:coder(essai, G, indexe, [k(K), normaliser(non), echeance(Passee)], Codes),
              assertion(forall(member(code(_, S, [temps_depasse], annexe(incomplet, _)), Codes), S == incomplet)),
              assertion(Codes = [_, _]),
              codage:preuves_avant_interruption(Liste), assertion(Liste == []),
              oedipamaas:preuves_avant_interruption(K, essai, Codes, T, Avant), assertion(Avant == []) )).

test(un_budget_epuise_apres_une_preuve_conditionnelle_la_rend_aussi) :-   % interruption réelle, sans simulation
    avec_q3(( graphe_q3(G), k04(connaissances_essai, [fr, essai], K), oedipamaas:remettre_couts, get_time(T),
              Future is T + 60.0,
              codage:coder(essai, G, indexe, [k(K), normaliser(non), budget(1)], Codes),
              assertion(forall(member(code(_, S, _, annexe(incomplet, _)), Codes), S == incomplet)),
              assertion(\+ ( member(code(_, _, D, _), Codes), sub_term(preuve(_, _, _, _, _, _), D) )),
              oedipamaas:preuves_avant_interruption(K, essai, Codes, Future, Avant),
              assertion(Avant = [pi('P', [_])]),                  % Q n'a rien certifié avec un seul appui : rien à rendre pour elle
              assertion(forall(member(pi(_, Ps), Avant), forall(member(P, Ps), verdict_note(P, "accepte")))) )).

% aucun état global derrière les tests : ni l'enveloppe, ni l'index synthétique, ni la liste des preuves du codage
test(les_tests_ne_laissent_aucun_etat_global) :-
    assertion(\+ current_predicate_wrapper(satisfaction:certifiable(_, _, _, _, _), echeance_q3, _, _)),
    index_du_processus(Avant),
    avec_q3(document_interrompu(_, _, _, _)),
    index_du_processus(Apres),
    assertion(\+ current_predicate_wrapper(satisfaction:certifiable(_, _, _, _, _), echeance_q3, _, _)),
    assertion(Apres == Avant),                              % l'index du processus est celui d'avant (absent, ou ce qu'un autre groupe y a mis)
    assertion(\+ codage:avant_interruption_(_)),
    assertion(\+ codage:indexe),
    assertion(\+ codage:cle(_, _, _)),
    taille_memo_graphes(N), assertion(N == 0).

:- end_tests(preuves_avant_interruption).

% ------------------------------------------------------------------------------------------------------------------
% le .qlf de requetes_index.pl (point 5), sur une base synthétique

base_synthetique(Dir) :-
    tmp_file(base_qlf, Dir), make_directory(Dir),
    directory_file_path(Dir, 'requetes_index.pl', Src), ecrire_source(Src, 30, a).

% une source de 30 faits ; Marque change le contenu sans changer la taille quand elle a la même longueur
ecrire_source(Src, N, Marque) :-
    setup_call_cleanup(open(Src, write, S, [encoding(utf8)]),
        ( format(S, ":- module(requetes_index, [requete_compilee/8]).~n", []),
          format(S, ":- dynamic requete_compilee/8.~n", []),
          forall(between(1, N, I),
                 format(S, "requete_compilee('n~w', fr, ~w, 'é', c, compilee, [], classe/~w/[[propriete, type]]).~n", [I, Marque, I])) ),
        close(S)).

faits(Fs) :- findall(f(A, B, C, D, E, F, G, H), requetes_index:requete_compilee(A, B, C, D, E, F, G, H), Fs).

charge(Base, Statut) :- charger_requetes(Base, Statut), faits(Fs), nb_setval(derniers_faits, Fs).

touch(Fichier, Decalage) :-                     % la date du fichier : maintenant + Decalage secondes
    ( Decalage >= 0 -> format(atom(D), "now + ~w seconds", [Decalage]) ; Moins is -Decalage, format(atom(D), "now - ~w seconds", [Moins]) ),
    process_create(path(touch), ['-d', D, Fichier], []).
touch_comme(Fichier, Modele) :- process_create(path(touch), ['-r', Modele, Fichier], []).

lire_octets(F, Bs) :- setup_call_cleanup(open(F, read, S, [type(binary)]), read_stream_to_codes(S, Bs), close(S)).
ecrire_octets(F, Bs) :- setup_call_cleanup(open(F, write, S, [type(binary)]), forall(member(B, Bs), put_byte(S, B)), close(S)).

:- begin_tests(qlf_synthetique).

test(premier_chargement_ecrit_le_qlf_et_son_empreinte) :-
    base_synthetique(B), charger_requetes(B, St),
    assertion(St = regenere(qlf_absent)),
    directory_file_path(B, 'requetes_index.qlf', Q), directory_file_path(B, 'requetes_index.qlf.empreinte', E),
    assertion(exists_file(Q)), assertion(exists_file(E)), delete_directory_and_contents(B).

test(le_second_chargement_vient_du_qlf_avec_les_memes_faits_dans_le_meme_ordre) :-
    base_synthetique(B), charger_requetes(B, St1), faits(F1),
    charger_requetes(B, St2), faits(F2),
    assertion(St1 = regenere(_)), assertion(St2 == qlf), assertion(length(F1, 30)), assertion(F2 == F1),
    variant_sha1(F1, H1), variant_sha1(F2, H2), assertion(H1 == H2), delete_directory_and_contents(B).

test(le_chargement_de_la_source_donne_les_memes_faits_que_le_qlf) :-   % la source seule, sans .qlf : le contrôle indépendant
    base_synthetique(B), charger_requetes(B, _), charger_requetes(B, qlf), faits(Fq),
    directory_file_path(B, 'requetes_index.pl', Src), load_files(Src, [redefine_module(true)]), faits(Fs),
    assertion(Fq == Fs), delete_directory_and_contents(B).

test(source_plus_recente_que_le_qlf) :-
    % le .qlf est plus ancien que la source (le cas d'une source refaite après lui) : on vieillit le .qlf, la source garde sa date
    base_synthetique(B), charger_requetes(B, _), directory_file_path(B, 'requetes_index.qlf', Q), touch(Q, -3600),
    charger_requetes(B, St), assertion(St = regenere(plus_ancien_que_la_source)),
    charger_requetes(B, St2), assertion(St2 == qlf), delete_directory_and_contents(B).

test(source_modifiee_avec_une_date_ancienne) :-             % la date n'est pas celle de la création : l'empreinte la refuse même ancienne
    base_synthetique(B), charger_requetes(B, _), directory_file_path(B, 'requetes_index.pl', Src),
    ecrire_source(Src, 31, a), touch(Src, -3600),
    charger_requetes(B, St), assertion(St = regenere(_)), faits(Fs), assertion(length(Fs, 31)), delete_directory_and_contents(B).

test(source_modifiee_sans_changer_la_taille_ni_la_date, [true(St = regenere(source_modifiee(sha1)))]) :-
    % le contrôle de la source est toujours le sha1 de ses octets (aucun repli sur la taille ni la date) : une source modifiée qui
    % garde sa taille et sa date est vue
    base_synthetique(B), charger_requetes(B, _), directory_file_path(B, 'requetes_index.pl', Src),
    directory_file_path(B, 'modele_date', Mod), ecrire_octets(Mod, []), touch_comme(Mod, Src),
    ecrire_source(Src, 30, b), touch_comme(Src, Mod),
    size_file(Src, Taille0), directory_file_path(B, 'requetes_index.qlf', Q), time_file(Q, MQ), time_file(Src, MS),
    assertion(integer(Taille0)), assertion(MQ >= MS),            % le .qlf n'est pas plus ancien que la source : seule l'empreinte parle
    charger_requetes(B, St), faits(Fs), nth1(1, Fs, f(_, _, M, _, _, _, _, _)), assertion(M == b),
    delete_directory_and_contents(B).

test(source_identique_gardant_une_date_ancienne_reste_au_qlf) :-   % le contrôle est le contenu : la même source, même datée autrement
    base_synthetique(B), charger_requetes(B, _), directory_file_path(B, 'requetes_index.pl', Src), touch(Src, -3600),
    directory_file_path(B, 'requetes_index.qlf', Q), time_file(Src, MS), time_file(Q, MQ), assertion(MQ >= MS),
    charger_requetes(B, St), assertion(St == qlf), delete_directory_and_contents(B).

test(qlf_altere_taille) :-
    base_synthetique(B), charger_requetes(B, _), directory_file_path(B, 'requetes_index.qlf', Q),
    lire_octets(Q, Bs), append(Bs, [0], Bs1), ecrire_octets(Q, Bs1),
    charger_requetes(B, St), assertion(St = regenere(_)), charger_requetes(B, St2), assertion(St2 == qlf),
    delete_directory_and_contents(B).

test(qlf_altere_en_gardant_la_taille_et_la_date, [true(St = regenere(qlf_altere(sha256)))]) :-
    base_synthetique(B), charger_requetes(B, _), directory_file_path(B, 'requetes_index.qlf', Q),
    directory_file_path(B, 'modele_date', Mod), ecrire_octets(Mod, []), touch_comme(Mod, Q),
    lire_octets(Q, Bs), reverse(Bs, [L|R]), L1 is (L + 1) mod 256, reverse([L1|R], Bs1), ecrire_octets(Q, Bs1), touch_comme(Q, Mod),
    oedipamaas:charger_requetes(B, St, [empreintes(complet)]), delete_directory_and_contents(B).

test(empreinte_absente) :-
    base_synthetique(B), charger_requetes(B, _), directory_file_path(B, 'requetes_index.qlf.empreinte', E), delete_file(E),
    charger_requetes(B, St), assertion(St = regenere(empreinte_absente)), delete_directory_and_contents(B).

test(empreinte_illisible) :-
    base_synthetique(B), charger_requetes(B, _), directory_file_path(B, 'requetes_index.qlf.empreinte', E),
    setup_call_cleanup(open(E, write, S), format(S, "ceci n'est pas une empreinte.~n", []), close(S)),
    charger_requetes(B, St), assertion(St = regenere(empreinte_illisible)), delete_directory_and_contents(B).

test(qlf_absent_empreinte_presente) :-
    base_synthetique(B), charger_requetes(B, _), directory_file_path(B, 'requetes_index.qlf', Q), delete_file(Q),
    charger_requetes(B, St), assertion(St = regenere(qlf_absent)), delete_directory_and_contents(B).

test(base_plus_recente_que_le_qlf) :-                        % iconclass.qlf (ou wordnet, ressources) refait après le .qlf : le .qlf est périmé
    base_synthetique(B), charger_requetes(B, _), directory_file_path(B, 'iconclass.qlf', I), ecrire_octets(I, [0]),
    directory_file_path(B, 'requetes_index.qlf', Q), directory_file_path(B, 'requetes_index.pl', Src),
    touch(Src, -7200), touch(Q, -3600), touch(I, -60),         % la source, puis le .qlf, puis la base : le .qlf est plus ancien que la base seule
    charger_requetes(B, St), assertion(St = regenere(plus_ancien_que_la_base(_))), charger_requetes(B, St2), assertion(St2 == qlf),
    delete_directory_and_contents(B).

test(version_de_swipl_differente) :-
    base_synthetique(B), charger_requetes(B, _), directory_file_path(B, 'requetes_index.qlf.empreinte', E),
    setup_call_cleanup(open(E, read, S, [encoding(utf8)]), read_term(S, T, []), close(S)),
    T = qlf_requetes(2, A, B1, C, D, F, _), T2 = qlf_requetes(2, A, B1, C, D, F, 1),
    setup_call_cleanup(open(E, write, S2, [encoding(utf8)]), format(S2, "~q.~n", [T2]), close(S2)),
    charger_requetes(B, St), assertion(St = regenere(version_de_swipl(1, _))), delete_directory_and_contents(B).

test(source_absente_est_une_erreur_nommee, [throws(error(existence_error(file, _), _))]) :-
    tmp_file(base_vide, B), make_directory(B), charger_requetes(B, _).

test(le_qlf_est_dans_le_dossier_de_la_base_pas_dans_le_depot) :-
    base_synthetique(B), charger_requetes(B, _),
    directory_file_path(B, 'requetes_index.qlf', Q), assertion(exists_file(Q)),
    dossier_des_tests(D), directory_file_path(D, '../../oedipamaas/socle', Socle0), absolute_file_name(Socle0, Socle),
    directory_file_path(Socle, 'requetes_index.qlf', Dep), assertion(\+ exists_file(Dep)),
    delete_directory_and_contents(B).

:- end_tests(qlf_synthetique).

% ------------------------------------------------------------------------------------------------------------------
% le .qlf sur la base réelle : 81 394 faits, même ordre, même empreinte (contrat, point 5)

base_reelle(B) :- getenv('OEDIPAMAAS_BASE', B), directory_file_path(B, 'requetes_index.pl', S), exists_file(S).

% une copie de la base réelle réduite à la source (lien symbolique) : le .qlf s'écrit dans la copie, jamais dans la base
base_reelle_liee(Dir) :-
    base_reelle(B), tmp_file(base_reelle, Dir), make_directory(Dir),
    directory_file_path(B, 'requetes_index.pl', Src), directory_file_path(Dir, 'requetes_index.pl', Lien), link_file(Src, Lien, symbolic).

empreinte_des_faits(N, H) :- faits(Fs), length(Fs, N), variant_sha1(Fs, H).

:- begin_tests(qlf_base_reelle, [condition(base_reelle(_))]).

test(le_qlf_rend_les_81394_faits_dans_le_meme_ordre) :-
    base_reelle_liee(B),
    directory_file_path(B, 'requetes_index.pl', Src),
    load_files(Src, [redefine_module(true)]), faits(Fs), length(Fs, N0), variant_sha1(Fs, H0),     % la source, chargée seule
    charger_requetes(B, St1), empreinte_des_faits(N1, H1),
    charger_requetes(B, St2), faits(F2), length(F2, N2), variant_sha1(F2, H2),
    assertion(N0 == 81394), assertion(St1 = regenere(qlf_absent)), assertion(St2 == qlf),
    assertion(N1 == N0), assertion(N2 == N0), assertion(H1 == H0), assertion(H2 == H0), assertion(F2 == Fs),
    % le contrôle complet, sur les octets : le même verdict (qlf)
    oedipamaas:charger_requetes(B, St3, [empreintes(complet)]), assertion(St3 == qlf),
    delete_directory_and_contents(B).

test(base_plus_recente_le_qlf_est_regenere_et_les_faits_sont_les_memes) :-
    base_reelle_liee(B), charger_requetes(B, _), faits(F0),
    directory_file_path(B, 'requetes_index.qlf', Q), time_file(Q, MQ),
    % une base refaite après le .qlf : un iconclass.qlf plus récent dans le dossier de la copie
    directory_file_path(B, 'iconclass.qlf', I), ecrire_octets(I, [0]), Plus is MQ + 30, set_time_file(I, _, [modified(Plus)]),
    charger_requetes(B, St), faits(F1), length(F1, N1),
    assertion(St = regenere(plus_ancien_que_la_base(_))), assertion(N1 == 81394), assertion(F1 == F0),
    delete_directory_and_contents(B).

:- end_tests(qlf_base_reelle).

% ------------------------------------------------------------------------------------------------------------------
% la commande : un K d'essai (usage tests) est refusé sans --k-essai (point 2). La commande refuse avant de charger le noyau :
% ni UDPipe ni la base compilée n'y servent.

racine(R) :- dossier_des_tests(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R).

commande(Args, Exit, Out, Err) :-
    racine(R), directory_file_path(R, 'oedipamaas/socle/commande.pl', Cmd),
    setup_call_cleanup(
        process_create(path(swipl), [Cmd|Args],
                       [stdout(pipe(O)), stderr(pipe(E)), process(Pid), cwd(R), environment(['LANG'='C.UTF-8'])]),
        ( read_string(O, _, Out), read_string(E, _, Err), process_wait(Pid, S) ),
        ( close(O), close(E) )),
    ( S = exit(Exit) -> true ; Exit = S ).

base_de_la_commande(B) :- ( getenv('OEDIPAMAAS_BASE', B) -> true ; tmp_file(base_cmd, B), make_directory(B) ).

k_d_essai('/home/user/donnees/k/verticale_04_attestees').
k_d_essai('/home/user/donnees/k/verticale_04_complet').
k_d_essai_disponible :- k_d_essai(D), exists_directory(D).

:- begin_tests(k_d_essai_refuse, [condition(k_d_essai_disponible)]).

test(un_k_d_essai_est_refuse_sans_k_essai, [forall(( k_d_essai(D), exists_directory(D) ))]) :-
    base_de_la_commande(B),
    commande(['--base', B, '--k', D, '--texte', 'Un lion couché.'], Exit, Out, Err),
    assertion(Exit == 2),
    assertion(Out == ""),                                       % aucun document n'est écrit
    assertion(sub_string(Err, _, _, _, "k_d_essai_refuse")),    % le code d'erreur nommé
    assertion(sub_string(Err, _, _, _, "--k-essai")),           % et le moyen de l'accepter
    assertion(\+ sub_string(Err, _, _, _, "Unhandled")),
    assertion(\+ sub_string(Err, _, _, _, "raised exception")).

test(le_refus_vaut_en_lot, [forall(( k_d_essai(D), exists_directory(D) ))]) :-
    base_de_la_commande(B), tmp_file(lot_k, T), atom_concat(T, '.jsonl', E), atom_concat(T, '.sortie.jsonl', S),
    setup_call_cleanup(open(E, write, O, [encoding(utf8)]),
                       format(O, "{\"id\": \"a\", \"texte\": \"Un lion.\", \"langue\": \"fr\"}~n", []), close(O)),
    commande(['--base', B, '--k', D, '--entree', E, '--sortie', S], Exit, _, Err),
    assertion(Exit == 2), assertion(sub_string(Err, _, _, _, "k_d_essai_refuse")),
    assertion(\+ exists_file(S)).

test(k_essai_avec_le_k_historique_est_une_erreur_d_usage) :-
    base_de_la_commande(B),
    commande(['--base', B, '--k', 'historique', '--k-essai', '--texte', 'x'], Exit, Out, Err),
    assertion(Exit == 2), assertion(Out == ""), assertion(sub_string(Err, _, _, _, "--k-essai")).

test(k_convention_avec_un_k_compile_est_une_erreur_d_usage, [forall(( k_d_essai(D), exists_directory(D) ))]) :-
    base_de_la_commande(B),
    commande(['--base', B, '--k', D, '--k-convention', 'd30', '--k-essai', '--texte', 'x'], Exit, _, Err),
    assertion(Exit == 2), assertion(sub_string(Err, _, _, _, "--k-convention")).

test(k_convention_inconnue) :-
    base_de_la_commande(B), commande(['--base', B, '--k-convention', 'd31', '--texte', 'x'], Exit, _, Err),
    assertion(Exit == 2), assertion(sub_string(Err, _, _, _, "d30")).

test(k_inexistant) :-
    base_de_la_commande(B), commande(['--base', B, '--k', '/nonexistent/k', '--texte', 'x'], Exit, Out, Err),
    assertion(Exit == 2), assertion(Out == ""), assertion(sub_string(Err, _, _, _, "--k")).

test(la_baseline_n_a_pas_de_k) :-
    base_de_la_commande(B),
    commande(['--base', B, '--raisonneur', 'historique-t1t2', '--k', 'historique', '--texte', 'x'], Exit, _, Err),
    assertion(Exit == 2), assertion(sub_string(Err, _, _, _, "baseline")).

:- end_tests(k_d_essai_refuse).
