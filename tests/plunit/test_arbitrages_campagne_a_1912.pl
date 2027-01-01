:- encoding(utf8).
/*  Arbitrages du 19/12 sur la campagne A : Q-A3 (a), Q-A4 (a), Q-A2 (a).

    SPÉCIFICATION : /home/user/donnees/etudes/arbitrages_ca_1912/SPEC_QA2_QA3_QA4.md, § 1 (Q-A3 : R3-1 à R3-4), § 2 (Q-A4 : R4-1 à R4-3),
    § 3 (Q-A2 : R2-3) et § 4 (les tests). Les attendus viennent de ce texte et des attendus abstraits de la campagne A
    (tests/plunit/donnees_campagne_a/ksa_cas.pl : ksa_attend/3, ksa_cas/9, écrits avant toute exécution), jamais de la sortie testée.
    Ce que le fichier lit du code : les noms, les signatures et les formats (codage:coder/5, sortie_noyau:codes_vers_json/5 et kctx_de/3,
    protocole:valider_sortie/2, ksa_harnais:ksa_executer/3, ksa_k:ksa_k_temporaire/5).

    Les groupes :
      q_a4_cloture_postulee   R4-1, R4-2, R4-3 : les cinq cas de ksa_attend(q_a4, …) pour l'option (a), K d'usage « normal » forcé, en
                              `complet` puis en `attestees_seules` (R4-2 avant R2-3 : la raison « clôture postulée » l'emporte ; sans clôture
                              postulée, la raison est celle de R2-3)
      q_a3_postulats          R3-1, R3-2 : cp_02 (ksa_attend(q_a3, …)), CF-05 sans l'alias avec clôtures attestées (aucun postulat), postulée
                              (les deux), mixte, un postulat de `distincts` ou de `designe`, les huit combinaisons, un identifiant partagé,
                              l'égalité de ecartes[].fondements et de raisons_non_etablissement[refutation_locale]
      q_a3_erreur             R3-4 : une réfutation documentaire sans justification relevée avec un module de K est une domain_error ; avec
                              une version seule (sans module), le comportement antérieur est gardé
      q_a2_masquage           R2-3 : un code établi exploitable sous un K `complet` d'usage normal devient inexploitable en `attestees_seules`,
                              raison exacte ; un K sans mode déclaré : inchangé ; la version porte le mode (repli de la lecture du mode)
      protocole               le validateur accepte un document dont les fondements sont des chaînes « postulat(P) »

    CE QUI N'A PAS PU ÊTRE TESTÉ. La réfutation « documentaire interne » (R3-1 : `meme` sur UNE classe dont deux noms admissibles sont
    certainement distincts) avec une clôture postulée : sur tous les graphes essayés (un nom partagé par une entité ; deux entités reliées par
    coref/2), le noyau rend `contradictoire` (l'identité de la classe est établie, la distinction documentaire la contredit), jamais
    `suffisante_ecartee` : aucun code `suffisante_ecartee` à justification interne n'est constructible par le pipeline (voir RAPPORT).

    Un test qui échoue contre le moteur est un résultat : il ne s'ajuste pas.  */
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module(familles_d_essai, []).
:- use_module(libelles_d_essai, [libelle_d_essai/2]).
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(json)).
:- use_module(library(sha)).
:- use_module('campagne_a/ksa_k').
:- use_module('campagne_a/ksa_instances').
:- use_module('campagne_a/ksa_harnais').

:- set_test_options([output(on_failure)]).
:- dynamic requetes_index:requete_compilee/8.

% ================================================================================================================================
% Les outils
% ================================================================================================================================

% la chaîne de la raison d'après le mot ASCII des attendus abstraits (ksa_cas.pl est écrit sans accents)
raison_texte('cloture postulee', "clôture postulée").

raison_masquage("K en mode attestees_seules : information incertaine masquée (vérification en mode complet requise)").
raison_cloture("clôture postulée").

% l'instance d'un cas (id « Cas@Mode ») ; les marques, le graphe et la requête de l'instance
instance_du_cas(Cas, Mode, I) :-
    ksa_instances_du_cas(Cas, Is), member(I, Is), get_dict(mode, I, Mode), get_dict(k, I, KNom), get_dict(cas, I, Cas),
    ksa_cas:ksa_cas(Cas, _, KNom, _, _, _, _, _, _), !.

% l'exécution complète d'une instance (codage:coder/5 puis codes_vers_json/5), K d'usage « normal » : Js, Ecartes (JSON). Un index d'une ligne est
% installé le temps de l'appel (comme ksa_harnais), sa famille est justifiée : un code établi ne l'est pas sans cela.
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

% executer(+Marques, +Mode, +LT, +LQ, +Graphe0, +Formule, +Options, -Js, -Ecartes) : Options : modif(Closure) (appelée avec le module de K avant le calcul)
executer(Marques, Mode, LT, LQ, G0, F, Opts, Js, Ecartes) :-
    ksa_graphe_de(LT, G0, G),
    ksa_k_temporaire(essai_a1912, Mode, Marques, [], executer_(LQ, G, F, Opts, R)),
    R = Js-Ecartes.
executer_(LQ, G, F, Opts, Js-Ec, K) :-
    ( memberchk(modif(M), Opts) -> call(M, K) ; true ),
    setup_call_cleanup(installer_index(zz, LQ, F, Sv),
        (   codage:coder(LQ, G, exhaustif, [k(K), normaliser(non)], R),
            verdicts_de(R, Vs),
            sortie_noyau:kctx_de(K, "normal", KC),
            sortie_noyau:codes_vers_json(LQ, reglage(300000, 30000, [], Vs), R, KC, sortie(Js, Ec, _, _))
        ),
        retablir_index(Sv)).

% les verdicts du vérificateur, notés comme le fait la commande : chaque preuve d'un code qui en porte est acceptée
verdicts_de(R, Vs) :-
    findall(H-"accepte", ( member(code(_, S, Det, _), R), memberchk(S, [etabli, etablissable, candidat, conditionnel]),
                           member(P, Det), P = preuve(_, _, _, _, _, _), variant_sha1(P, H) ), Vs).

% retire mode/1 du module de K (le K n'en déclare aucun : adaptateur historique, format 0.3)
sans_mode(K) :- retractall(K:mode(_)), ( catch(abolish(K:mode/1), _, true) -> true ; true ).
% la version de K porte « mode(M) » (comme `K:version/1` d'un K compilé) et mode/1 est retiré
version_avec_mode(Mode, K) :- sans_mode(K), version_seule(Mode, K).
% la version porte « mode(M) », mode/1 est gardé
version_seule(Mode, K) :- retractall(K:version(_)), format(atom(V), "essai_a1912 ; mode(~w)", [Mode]), assertz(K:version(V)).

% l'exécution d'un cas de ksa_cas.pl, avec ses marques (éventuellement remplacées)
executer_cas(Cas, Mode, Js, Ec) :- instance_du_cas(Cas, Mode, I), executer_instance(I, [], Js, Ec).
executer_instance(I, Opts, Js, Ec) :-
    get_dict(marques, I, M), executer_marques(I, M, Opts, Js, Ec).
executer_marques(I, M, Opts, Js, Ec) :-
    get_dict(mode, I, Mode), get_dict(lt, I, LT), get_dict(lq, I, LQ), get_dict(graphe, I, G), get_dict(requete, I, requete(_, F)),
    executer(M, Mode, LT, LQ, G, F, Opts, Js, Ec).

val(D, [], D) :- !.
val(D, [K|Ks], V) :- is_dict(D), get_dict(K, D, X), val(X, Ks, V).

% les fondements de l'unique réfutation, côté ecartes et côté raisons_non_etablissement
fondements_ecartes(Ec, Fs) :- assertion(Ec = [_]), Ec = [E], val(E, [fondements], Fs).
fondements_raison(Js, Fs) :-
    assertion(Js = [_]), Js = [J], val(J, [raisons_non_etablissement], Rs),
    include([R]>>( get_dict(code, R, "refutation_locale") ), Rs, [Rl]),
    val(Rl, [detail, refutations], [Ref]), val(Ref, [fondements], Fs).
sans_postulat(Fs) :- \+ ( member(F, Fs), sub_string(F, _, _, _, "postulat(") ).
chaines_postulat(Ids, Ss) :- findall(S, ( member(Id, Ids), format(string(S), "postulat(~w)", [Id]) ), Ss0), sort(Ss0, Ss).

% ================================================================================================================================
:- begin_tests(q_a4_cloture_postulee).
% ================================================================================================================================

q_a4_cas([ca_03, f2_04, f7_01, cp_01, f4_03]).

% l'attendu abstrait de l'option (a), lu dans ksa_cas.pl
option_a(Id, Att) :- ksa_charger_cas, ksa_cas:ksa_attend(q_a4, Id, Opts), memberchk(option(a, Att), Opts).
% les postulats listés par la qualification du code, d'après le cas (attendu du statut `etablie`)
postulats_du_cas(Id, Ps) :-
    ksa_cas:ksa_cas(Id, _, _, _, _, _, _, As, _), member(attendu(_, etablie, _, Ps0, _, _), As), is_list(Ps0), !, msort(Ps0, Ps).

% le code établi d'un cas, sous un K d'usage « normal » forcé, avec sa liste de postulats
code_etabli(Id, Mode, Exploitable, Raison, Postulats) :-
    instance_du_cas(Id, Mode, I), ksa_executer(I, [usage("normal")], Res), get_dict(bilan, Res, B), assertion(B == ok),
    get_dict(etapes, Res, Es), memberchk(sortie-ok(sortie(Codes, _, _)), Es),
    atom_string(Id, IdS), assertion(Codes = [c(IdS, "etabli", _, _, _)]),
    Codes = [c(_, _, Ps, Exploitable, Raison)], msort(Ps, Postulats).

% l'option (a) : exploitable(false, 'cloture postulee') ou exploitable(true) : R4-1 en mode complet
test(option_a_en_mode_complet, [forall(member(Id, [ca_03, f2_04, f7_01, cp_01, f4_03]))]) :-
    option_a(Id, Att), code_etabli(Id, complet, Ex, Raison, Ps),
    (   Att = exploitable(false, Mot)
    ->  raison_texte(Mot, R), assertion(Id-Ex-Raison == Id-false-R)
    ;   Att = exploitable(true)
    ->  assertion(Id-Ex == Id-true)
    ),
    % « le code reste rendu en entier » : les postulats de la qualification sont ceux du cas (AFF-1), exploitable ou non
    postulats_du_cas(Id, PsAtt), assertion(Id-Ps == Id-PsAtt).

% R4-2 avant R2-3 : en attestees_seules, un code à clôture postulée garde la raison « clôture postulée » ; f4_03 (postulat de `distincts`
% seul, aucune clôture postulée) tombe sur la raison de R2-3
test(option_a_en_mode_attestees_seules, [forall(member(Id, [ca_03, f2_04, f7_01, cp_01, f4_03]))]) :-
    option_a(Id, Att), code_etabli(Id, attestees_seules, Ex, Raison, Ps),
    assertion(Id-Ex == Id-false),
    (   Att = exploitable(false, Mot)
    ->  raison_texte(Mot, R), assertion(Id-Raison == Id-R)
    ;   raison_masquage(R), assertion(Id-Raison == Id-R)
    ),
    postulats_du_cas(Id, PsAtt), assertion(Id-Ps == Id-PsAtt).

% R4-1 : la raison n'est ni « K d'essai », ni « hypothèse non attestée » ; c'est bien un code établi sans hypothèse
test(code_etabli_a_cloture_postulee_n_est_pas_certifie_en_usage, [forall(member(Id, [ca_03, f2_04, f7_01, cp_01]))]) :-
    instance_du_cas(Id, complet, I), executer_instance(I, [], Js, _), assertion(Js = [_]), Js = [J],
    val(J, [satisfaction, statut], St), val(J, [hypotheses], Hs), val(J, [exploitabilite, exploitable], Ex),
    val(J, [usage, classe], Cl), assertion(Id-St == Id-"etabli"), assertion(Hs == []), assertion(Ex == false),
    % R4-3 : `certifie` ⇔ `exploitable` (USAGES_SORTIE) : un code établi à clôture postulée n'est jamais `certifie`
    assertion(Id-Cl \== Id-"certifie").

% cas négatif de R4-1 : f4_03 (postulat de `distincts` seul) est exploitable en `complet`, et `certifie` en usage
test(postulat_de_distincts_seul_reste_exploitable_et_certifie) :-
    instance_du_cas(f4_03, complet, I), executer_instance(I, [], Js, _), Js = [J],
    val(J, [exploitabilite, exploitable], Ex), val(J, [usage, classe], Cl), val(J, [qualification, postulats], Ps),
    assertion(Ex == true), assertion(Cl == "certifie"), assertion(Ps == [p_dist_ej]).

% cas limite de R4-1 : le témoin sans aucun postulat (ca_02, clôture attestée) est exploitable, sa qualification ne liste aucun postulat
test(temoin_sans_postulat_exploitable_en_complet) :-
    instance_du_cas(ca_02, complet, I), ksa_executer(I, [usage("normal")], Res), get_dict(etapes, Res, Es),
    memberchk(sortie-ok(sortie([c(_, "etabli", Ps, Ex, Raison)], _, _)), Es),
    assertion(Ps == []), assertion(Ex == true), assertion(Raison == "etabli, complet, sans hypothèse, compilation complète").

% une clôture postulée par le LEXIQUE (exhaustif(sens(…)) fondé par un postulat) compte aussi (R4-1 : « clôture lexicale exhaustif(…) d'un sens ») ;
% le même K avec la clôture lexicale attestée : exploitable (K minimal écrit ici : un sens attesté, sa clôture postulée ou attestée).
test(cloture_lexicale_postulee_ou_attestee) :-
    ksa_charger_cas,
    Marques = [att(sens(fr,n,homme,c_homme), r_sh), post(p_lex, exhaustif(sens(fr,n,homme)), r_xh)],
    G = [entite(e1, homme, p_1)], F = et([type(v(x), homme)]),
    executer(Marques, complet, fr, fr, G, F, [], Js, _), assertion(Js = [_]), Js = [J],
    val(J, [satisfaction, statut], St), val(J, [exploitabilite, exploitable], Ex), val(J, [exploitabilite, raison], Ra),
    val(J, [qualification, postulats], Ps),
    assertion(St == "etabli"), assertion(Ps == [p_lex]),
    assertion(Ex-Ra == false-"clôture postulée"),
    % témoin : la même clôture lexicale attestée
    executer([att(sens(fr,n,homme,c_homme), r_sh), att(exhaustif(sens(fr,n,homme)), r_xh)], complet, fr, fr, G, F, [], Js1, _),
    Js1 = [J1], val(J1, [exploitabilite, exploitable], Ex1), val(J1, [qualification, postulats], Ps1),
    assertion(Ps1 == []), assertion(Ex1 == true).

% un postulat d'inclusion (« tenir ⇒ avec ») ne change rien : voir la spécification R4-1 ; vérifié par f4_03 ci-dessus (postulat de `distincts`)

:- end_tests(q_a4_cloture_postulee).

% ================================================================================================================================
:- begin_tests(q_a3_postulats).
% ================================================================================================================================

% les marques de cp_02 (K des clôtures postulées) et de CF-05 sans l'alias (K des clôtures attestées), modifiables
marques_cp02(M) :- ksa_marques_de_k(k_cp02, M).
marques_cf05(M) :- ksa_marques_de_k(k_cf05, M).
% le graphe et la requête de cp_02 et de cf_05 (les mêmes : g_david_goliath, q_meme_dg)
graphe_requete(G, F) :-
    instance_du_cas(cp_02, complet, I), get_dict(graphe, I, G), get_dict(requete, I, requete(_, F)).
lq_en(en).

% une exécution de la requête meme(DAVID, GOLIATH) avec des marques, dans un mode
refutation(Marques, Mode, Js, Ec) :- graphe_requete(G, F), executer(Marques, Mode, en, en, G, F, [], Js, Ec).

% le K de cp_02 dont chaque fondement (clôture de DAVID, clôture de GOLIATH, distincts) est un postulat (nom) ou attesté (att)
k_a_postulats(Fd, Fg, Fx, Marques) :-
    D = designe(en,'DAVID',i_d), G = designe(en,'GOLIATH',i_g),
    marque(Fd, p_clot_david, exhaustif(designe(en,'DAVID')), r_xd, M1),
    marque(Fg, p_clot_goliath, exhaustif(designe(en,'GOLIATH')), r_xg, M2),
    marque(Fx, p_dist_dg, distincts(i_d,i_g,bible), r_dgd, M3),
    Marques = [att(D, r_dd), att(G, r_dg), M1, M2, M3].
marque(post, Id, Fait, Ref, post(Id, Fait, Ref)).
marque(att, _, Fait, Ref, att(Fait, Ref)).

% --- ksa_attend(q_a3, cp_02, …) : R3-1, R3-2 ----------------------------------------------------------------------------------

test(cp_02_les_postulats_des_cloture_sont_affiches_dans_ecartes, [forall(member(Mode, [complet, attestees_seules]))]) :-
    ksa_charger_cas, ksa_cas:ksa_attend(q_a3, cp_02, [ecartes_identifie_postulats(Ids)]),
    executer_cas(cp_02, Mode, Js, Ec), assertion(Js = [_]), Js = [J], val(J, [satisfaction, statut], St),
    assertion(Mode-St == Mode-"suffisante_ecartee"),
    fondements_ecartes(Ec, Fs), chaines_postulat(Ids, Ps),
    % R3-2 : les fondements du noyau d'abord, puis les postulats triés, sans doublon
    append(["documentaire(bible)"], Ps, Att), assertion(Mode-Fs == Mode-Att),
    forall(member(Id, Ids), ( format(string(S), "postulat(~w)", [Id]), assertion(memberchk(S, Fs)) )).

% R3-2 : les deux listes restent égales entre elles
test(cp_02_ecartes_et_raison_refutation_locale_sont_egaux, [forall(member(Mode, [complet, attestees_seules]))]) :-
    executer_cas(cp_02, Mode, Js, Ec), fondements_ecartes(Ec, F1), fondements_raison(Js, F2), assertion(Mode-F1 == Mode-F2).

% R3-2 : le reste de l'entrée de ecartes est celui d'une réfutation ordinaire (notation, portée, référents)
test(cp_02_forme_de_l_entree_de_ecartes) :-
    executer_cas(cp_02, complet, _, [E]), val(E, [portee], P), val(E, [referents], R), val(E, [notation], N),
    assertion(P == "substitution"), assertion(is_dict(R)), assertion(string(N)).

% --- CF-05 sans l'alias : clôtures attestées, aucun postulat -----------------------------------------------------------------

test(cf_05_sans_alias_cloture_attestee_aucun_postulat, [forall(member(Mode, [complet, attestees_seules]))]) :-
    marques_cf05(M), refutation(M, Mode, Js, Ec),
    Js = [J], val(J, [satisfaction, statut], St), assertion(St == "suffisante_ecartee"),
    fondements_ecartes(Ec, F1), fondements_raison(Js, F2),
    assertion(Mode-F1 == Mode-["documentaire(bible)"]), assertion(sans_postulat(F1)), assertion(F1 == F2).

% la réfutation sans postulat est écrite à l'identique de la sortie d'avant les arbitrages : seul « documentaire(bible) » (aucun fondement ajouté)
test(cf_05_une_refutation_sans_postulat_est_ecrite_a_l_identique) :-
    marques_cf05(M), refutation(M, complet, _, [E]), val(E, [fondements], Fs), length(Fs, N), assertion(N == 1).

% --- clôtures postulées : les deux postulats ---------------------------------------------------------------------------------

test(cf_05_sans_alias_clotures_postulees_les_deux_postulats, [forall(member(Mode, [complet, attestees_seules]))]) :-
    marques_cp02(M), refutation(M, Mode, Js, Ec),
    fondements_ecartes(Ec, F1), fondements_raison(Js, F2),
    assertion(Mode-F1 == Mode-["documentaire(bible)", "postulat(p_clot_david)", "postulat(p_clot_goliath)"]), assertion(F1 == F2).

% le statut et le noyau sont ceux du cas attesté : ni statut, ni référents ne changent (« aucune conclusion, aucun statut, aucune preuve ne change »)
test(le_statut_et_les_referents_sont_ceux_du_cas_atteste) :-
    marques_cf05(Ma), refutation(Ma, complet, Jsa, [Ea]), marques_cp02(Mp), refutation(Mp, complet, Jsp, [Ep]),
    Jsa = [Ja], Jsp = [Jp],
    val(Ja, [satisfaction, statut], Sa), val(Jp, [satisfaction, statut], Sp), assertion(Sa == Sp),
    val(Ea, [referents], Ra), val(Ep, [referents], Rp), assertion(Ra =@= Rp),
    val(Ea, [portee], Pa), val(Ep, [portee], Pp), assertion(Pa == Pp),
    val(Ja, [satisfaction, preuves], Pra), val(Jp, [satisfaction, preuves], Prp), assertion(Pra == Prp).

% --- postulats seulement des faits dont dépend la réfutation documentaire (B1) -----------------------------------------------

% une seule clôture postulée : un seul postulat
test(une_seule_cloture_postulee) :-
    k_a_postulats(post, att, att, M), refutation(M, complet, _, Ec), fondements_ecartes(Ec, Fs),
    assertion(Fs == ["documentaire(bible)", "postulat(p_clot_david)"]).
test(l_autre_cloture_postulee) :-
    k_a_postulats(att, post, att, M), refutation(M, complet, _, Ec), fondements_ecartes(Ec, Fs),
    assertion(Fs == ["documentaire(bible)", "postulat(p_clot_goliath)"]).

% un témoin `distincts` postulé (B1 : « témoins distincts certains ») est un postulat de la réfutation
test(un_postulat_de_distincts_est_affiche) :-
    k_a_postulats(att, att, post, M), refutation(M, complet, _, Ec), fondements_ecartes(Ec, Fs),
    assertion(Fs == ["documentaire(bible)", "postulat(p_dist_dg)"]).

% les huit combinaisons (clôture David, clôture Goliath, distincts) : exactement les postulats des faits postulés
test(les_huit_combinaisons, [forall(( member(Fd, [att, post]), member(Fg, [att, post]), member(Fx, [att, post]) ))]) :-
    k_a_postulats(Fd, Fg, Fx, M), refutation(M, complet, Js, Ec),
    findall(Id, ( member(Fa-Id, [Fd-p_clot_david, Fg-p_clot_goliath, Fx-p_dist_dg]), Fa == post ), Ids),
    chaines_postulat(Ids, Ps), append(["documentaire(bible)"], Ps, Att),
    fondements_ecartes(Ec, Fs), assertion(Fd-Fg-Fx-Fs == Fd-Fg-Fx-Att),
    fondements_raison(Js, Fr), assertion(Fs == Fr).

% un même identifiant de postulat pour les deux clôtures : listé une seule fois (sans doublon)
test(un_identifiant_partage_n_est_liste_qu_une_fois) :-
    M = [att(designe(en,'DAVID',i_d), r_dd), att(designe(en,'GOLIATH',i_g), r_dg),
         post(p_clot, exhaustif(designe(en,'DAVID')), r_xd), post(p_clot, exhaustif(designe(en,'GOLIATH')), r_xg),
         att(distincts(i_d,i_g,bible), r_dgd)],
    refutation(M, complet, Js, Ec), fondements_ecartes(Ec, Fs), fondements_raison(Js, Fr),
    assertion(Fs == ["documentaire(bible)", "postulat(p_clot)"]), assertion(Fs == Fr).

% un `designe` postulé (le fait d'une désignation certaine) est un postulat de la réfutation (B1 : « leurs designe »)
test(un_designe_postule_est_affiche) :-
    % INV-X1 : une clôture attestée sur un `designe` postulé rend le K invalide ; la clôture de DAVID est donc postulée aussi (autre identifiant)
    M = [post(p_des_david, designe(en,'DAVID',i_d), r_dd), post(p_clot_david, exhaustif(designe(en,'DAVID')), r_xd),
         att(designe(en,'GOLIATH',i_g), r_dg), att(exhaustif(designe(en,'GOLIATH')), r_xg),
         att(distincts(i_d,i_g,bible), r_dgd)],
    refutation(M, complet, _, Ec), fondements_ecartes(Ec, Fs),
    assertion(Fs == ["documentaire(bible)", "postulat(p_clot_david)", "postulat(p_des_david)"]).

% cas limite : un postulat d'une autre forme dans le K (inclusion, hors des faits de la contrainte) n'est jamais affiché dans une réfutation
test(un_postulat_hors_des_faits_de_la_contrainte_n_est_pas_affiche) :-
    marques_cf05(M0), M = [post(p_hors, designe(en,'ZZZ',i_z), r_z)|M0],
    refutation(M, complet, _, Ec), fondements_ecartes(Ec, Fs),
    assertion(Fs == ["documentaire(bible)"]).

% R3-1 : « Les autres fondements (auteur, cite(S), texte, négation d'un atome) n'ont aucun postulat » : une réfutation par la négation de l'auteur
% d'un atome, dans un K à clôtures postulées, ne reçoit aucune chaîne « postulat( »
test(une_refutation_par_negation_d_atome_n_a_aucun_postulat) :-
    marques_cp02(M),
    G = [entite(e1, homme, p_1), neg(e1)], F = et([type(v(x), homme)]),
    executer(M, complet, en, en, G, F, [], Js, Ec),
    Js = [J], val(J, [satisfaction, statut], St), assertion(St \== "etabli"),
    forall(member(E, Ec), ( val(E, [fondements], Fs), assertion(sans_postulat(Fs)) )),
    forall(( member(R, [J]), val(R, [raisons_non_etablissement], Rs), member(Rr, Rs), get_dict(code, Rr, "refutation_locale"),
             val(Rr, [detail, refutations], Refs), member(Ref, Refs) ),
           ( val(Ref, [fondements], Fr), assertion(sans_postulat(Fr)) )).

:- end_tests(q_a3_postulats).

% ================================================================================================================================
:- begin_tests(q_a3_erreur).
% ================================================================================================================================

% R3-4 : une réfutation à fondement documentaire sans justification relevée, alors qu'un module de K est donné : une domain_error, jamais une liste
% vide de postulats. Le code est celui que rend le noyau pour cp_02, dont la notation est renommée : aucune justification n'a été relevée pour elle.
resultats_r34(Res) :-
    ksa_charger_cas, ksa_marques_de_k(k_cp02, M), ksa_cas:ksa_graphe(g_david_goliath, Gr), ksa_cas:ksa_requete(q_meme_dg, requete(_, F)),
    ksa_graphe_de(en, Gr, G),
    ksa_k_temporaire(essai_a1912_r34, complet, M, [], resultats_r34_(G, F, Res)).
resultats_r34_(G, F, r34(Erreur, EcartesSansModule), K) :-
    setup_call_cleanup(installer_index(zz, en, F, Sv),
        codage:coder(en, G, exhaustif, [k(K), normaliser(non)], R), retablir_index(Sv)),
    memberchk(code(_, suffisante_ecartee, Det, Ann), R),
    Renomme = code(inconnue_a_1912, suffisante_ecartee, Det, Ann),
    sortie_noyau:kctx_de(K, "normal", KC), KC = kctx(_, Version, _),
    % la notation renommée doit exister dans l'index (statut de compilation), mais le noyau n'a relevé aucune justification pour elle
    setup_call_cleanup(installer_index(inconnue_a_1912, en, F, Sv2),
        (   catch(( sortie_noyau:codes_vers_json(en, reglage(300000, 30000, [], []), [Renomme], KC, _), Erreur = aucune_erreur ), Erreur, true),
            sortie_noyau:codes_vers_json(en, reglage(300000, 30000, [], []), [Renomme], Version, sortie(_, EcartesSansModule, _, _)) ),
        retablir_index(Sv2)).

test(refutation_documentaire_sans_justification_avec_un_module_de_k_est_une_domain_error) :-
    resultats_r34(r34(E, _)),
    E = error(Formal, _), Formal = domain_error(D, _), assertion(atom(D)), assertion(D \== []).

test(avec_une_version_seule_le_comportement_anterieur_est_garde) :-
    resultats_r34(r34(_, [Ec])),
    val(Ec, [fondements], Fs), assertion(Fs == ["documentaire(bible)"]).

% cas limite : le code NON renommé (une justification a été relevée par le noyau) ne lève aucune erreur
test(avec_la_justification_relevee_aucune_erreur) :-
    executer_cas(cp_02, complet, Js, Ec), assertion(Js = [_]), assertion(Ec = [_]).

:- end_tests(q_a3_erreur).

% ================================================================================================================================
:- begin_tests(q_a2_masquage).
% ================================================================================================================================

% R2-3 : un code établi exploitable sous un K `complet` d'usage normal devient inexploitable en `attestees_seules`
test(un_code_etabli_exploitable_en_complet_devient_inexploitable_en_attestees_seules) :-
    code_ex(ca_02, complet, Ex1, R1), assertion(Ex1 == true), assertion(R1 == "etabli, complet, sans hypothèse, compilation complète"),
    code_ex(ca_02, attestees_seules, Ex2, R2),
    raison_masquage(Att), assertion(Ex2 == false), assertion(R2 == Att).

% le statut et les preuves ne changent pas, seule l'exploitabilité (le code reste rendu en entier)
test(le_code_masque_reste_rendu_en_entier) :-
    executer_cas(ca_02, complet, [Jc], _), executer_cas(ca_02, attestees_seules, [Ja], _),
    val(Jc, [satisfaction, statut], Sc), val(Ja, [satisfaction, statut], Sa), assertion(Sc == Sa),
    val(Jc, [qualification, postulats], Pc), val(Ja, [qualification, postulats], Pa), assertion(Pc == Pa),
    % les preuves : tout sauf le terme, qui porte la version de K (ksa(…, Mode)) et diffère donc d'un mode à l'autre
    val(Jc, [satisfaction, preuves], Prc0), val(Ja, [satisfaction, preuves], Pra0),
    maplist([P0, P]>>del_dict(terme, P0, _, P), Prc0, Prc), maplist([P0, P]>>del_dict(terme, P0, _, P), Pra0, Pra), assertion(Prc =@= Pra),
    val(Ja, [usage, classe], Cl), assertion(Cl \== "certifie").

% le cas qui motive Q-A2 : cf3_03 (CF3-03) est non_certifie en complet et établi en attestees_seules ; cet établi masqué n'est jamais exploitable
test(cf3_03_etabli_par_masquage_n_est_pas_exploitable) :-
    executer_cas(cf3_03, complet, [Jc], _), val(Jc, [satisfaction, statut], Sc), assertion(Sc == "non_certifie"),
    executer_cas(cf3_03, attestees_seules, [Ja], _), val(Ja, [satisfaction, statut], Sa), assertion(Sa == "etabli"),
    val(Ja, [exploitabilite, exploitable], Ex), val(Ja, [exploitabilite, raison], Ra), raison_masquage(Att),
    assertion(Ex == false), assertion(Ra == Att).

% un code NON établi garde sa raison de statut en attestees_seules (R2-3 ne s'applique qu'à un code établi sans hypothèse ni clôture postulée)
test(un_code_non_etabli_garde_sa_raison_de_statut) :-
    executer_cas(cp_02, attestees_seules, [J], _), val(J, [exploitabilite, raison], Ra), assertion(Ra == "suffisante_ecartee").

% un K sans mode déclaré : inchangé (le même K, dont mode/1 est retiré, rend le code exploitable)
test(un_k_sans_mode_declare_est_inchange, [forall(member(Mode, [complet, attestees_seules]))]) :-
    instance_du_cas(ca_02, Mode, I),
    executer_instance(I, [modif(user:sans_mode)], [J], _),
    val(J, [exploitabilite, exploitable], Ex), val(J, [exploitabilite, raison], Ra),
    assertion(Mode-Ex == Mode-true), assertion(Mode-Ra == Mode-"etabli, complet, sans hypothèse, compilation complète").

% repli de la lecture du mode : sans mode/1, la version de K « mode(attestees_seules) » masque ; « mode(complet) » ne masque pas
test(la_version_porte_le_mode_quand_le_k_n_a_pas_de_mode_1) :-
    instance_du_cas(ca_02, complet, I),
    executer_instance(I, [modif(user:version_avec_mode(attestees_seules))], [J], _),
    val(J, [exploitabilite, exploitable], Ex), val(J, [exploitabilite, raison], Ra), raison_masquage(Att),
    assertion(Ex == false), assertion(Ra == Att),
    executer_instance(I, [modif(user:version_avec_mode(complet))], [J1], _),
    val(J1, [exploitabilite, exploitable], Ex1), assertion(Ex1 == true).

% K:mode/1, quand il est défini, l'emporte sur la version (R2-3 : « par K:mode/1 si le module le définit, sinon dans la version »)
test(le_mode_du_module_l_emporte_sur_la_version) :-
    instance_du_cas(ca_02, attestees_seules, I),
    executer_instance(I, [modif(user:version_seule(complet))], [J], _),
    val(J, [exploitabilite, exploitable], Ex), assertion(Ex == false),
    % et réciproquement : mode/1 = complet, version « mode(attestees_seules) » : le module l'emporte, le code reste exploitable
    instance_du_cas(ca_02, complet, I1),
    executer_instance(I1, [modif(user:version_seule(attestees_seules))], [J1], _),
    val(J1, [exploitabilite, exploitable], Ex1), assertion(Ex1 == true).

% le mode du K de production est `complet` : un K `complet` n'est pas touché (le K de test du harnais déclare maintenant mode/1)
test(le_k_du_harnais_declare_son_mode, [forall(member(Mode, [complet, attestees_seules]))]) :-
    instance_du_cas(ca_02, Mode, I), get_dict(marques, I, M),
    ksa_k_temporaire(mode_a1912, Mode, M, [], {Mode}/[K]>>( assertion(K:mode(Mode)) )).

code_ex(Cas, Mode, Ex, Raison) :-
    instance_du_cas(Cas, Mode, I), executer_instance(I, [], [J], _),
    val(J, [exploitabilite, exploitable], Ex), val(J, [exploitabilite, raison], Raison).


:- end_tests(q_a2_masquage).

% ================================================================================================================================
:- begin_tests(protocole).
% ================================================================================================================================

% le validateur accepte un document dont une réfutation a des fondements « postulat(P) » (liste de chaînes non vide), côté ecartes et côté
% raisons_non_etablissement, y compris après l'aller-retour JSON
versions_a1912(_{moteur: "1.3.0", noyau: "0.4", regles: "sha256:ab", base: "iconclass x ; wordnet 3.0", k: "k-04", analyseur: "udpipe 1.4",
                 reglages: _{refonte: false, genre_par_defaut: "inconnu", surete: [], budget: 300000, delai_ms: 30000, garde_ms: 65000,
                             delai_doux: "noyau"},
                 k_mode: _{mode: "attestees_seules", options: [], usage: "normal"}, langues: _{texte: "en", requete: "en"}}).
couts_a1912(_{lecture: 12, compilation: 3, indexation: 4, raisonnement: 50, verification: 7}).

document_de(Js0, Ec, Doc) :-
    maplist(sans_rang_1_7, Js0, Js), versions_a1912(V), couts_a1912(Cs),
    Doc = _{protocole: "1.3", document: "d1", raisonneur: "noyau-0.4",
            qualification: "noyau 0.4, non qualifié pour la production ; une famille justifiée",
            versions: V, complet: true, complet_diagnostic: true, interruption: null, interruption_diagnostique: null,
            codes: Js, ecartes: Ec, diagnostic: null, couts_ms: Cs, erreur: null}.

% la 1.7 ajoute `usage.rang` et le `rang` des preuves (1 ici : ces K ne publient aucun second rang), hors de la forme des versions antérieures
sans_rang_1_7(C0, C) :-
    get_dict(usage, C0, U0), del_dict(rang, U0, R, U), assertion(R == 1),
    get_dict(satisfaction, C0, S0), get_dict(preuves, S0, Ps0), maplist(preuve_sans_rang_1_7, Ps0, Ps),
    C = C0.put(usage, U).put(satisfaction, S0.put(preuves, Ps)).
preuve_sans_rang_1_7(P0, P) :- del_dict(rang, P0, R, P), assertion(R == 1).

test(un_document_a_fondements_postulat_est_accepte, [forall(member(Mode, [complet, attestees_seules]))]) :-
    executer_cas(cp_02, Mode, Js, Ec), fondements_ecartes(Ec, Fs), assertion(memberchk("postulat(p_clot_david)", Fs)),
    document_de(Js, Ec, Doc), protocole:valider_sortie(Doc, Es), assertion(Mode-Es == Mode-[]),
    with_output_to(string(S), json_write_dict(current_output, Doc, [width(0)])), atom_json_dict(S, Doc1, []),
    protocole:valider_sortie(Doc1, Es1), assertion(Mode-Es1 == Mode-[]).

% négatif : les fondements restent une liste de chaînes NON VIDE ; un fondement qui n'est pas une chaîne, ou une liste vide, est refusé
test(un_fondement_vide_ou_non_chaine_est_refuse) :-
    executer_cas(cp_02, complet, Js, [E]), document_de(Js, [E], _),
    forall(member(Mauvais, [[], [1], ["documentaire(bible)", postulat(p)]]),
           ( put_dict(fondements, E, Mauvais, E1), document_de(Js, [E1], Doc), protocole:valider_sortie(Doc, Es), assertion(Mauvais-Es \== Mauvais-[]) )).

% un document sans postulat (CF-05 sans alias, clôtures attestées) est accepté comme avant (aucune sortie existante ne change)
test(un_document_sans_postulat_est_accepte) :-
    ksa_marques_de_k(k_cf05, M), instance_du_cas(cp_02, complet, I), get_dict(graphe, I, G), get_dict(requete, I, requete(_, F)),
    executer(M, complet, en, en, G, F, [], Js, Ec), document_de(Js, Ec, Doc), protocole:valider_sortie(Doc, Es), assertion(Es == []).

:- end_tests(protocole).
