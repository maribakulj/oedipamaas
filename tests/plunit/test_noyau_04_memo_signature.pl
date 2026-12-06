:- encoding(utf8).
/*  La mise en commun des calculs du moteur optimisé (satisfaction.pl) et la signature de K (docs/NOYAU_0_4.md, § 1.1 :
    « K:version/1 : la version (mode, périmètre et empreinte compris) » ; § 1.2 : le fondement de chaque fait visible ;
    § 3.4 : « une hypothèse de connaissance donne etablie_sous_hypotheses » ; § 3.1 à 3.3). Ce que l'on vérifie, d'après le
    contrat seul (le résultat attendu est écrit à la main, avant l'exécution) :
      (1) une table de session n'est valable que pour l'état de K où elle a été calculée : un K dont un fait change SANS que
          sa version change (un fait auxiliaire lu par la règle de fondement/2, ou une assertion / rétractation sur un fait
          de l'interface) donne au second appel le résultat du K modifié, comme sans table (memo(non)) ;
      (2) un K inchangé garde ses tables d'un appel à l'autre ;
      (3) une clé de table non close (catégorie libre de noeuds_de_type/5) n'écrit jamais d'entrée : le calcul seul, et
          aucun appel suivant n'en est altéré ; toute clé de toute table est close.
    Les K d'essai sont construits ici, à la main (les contre-exemples de la revue de sûreté).  */
:- use_module(donnees_noyau04/t_harnais).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module('../../oedipamaas/socle/satisfaction', []).

sat(K, G, Q, Opts, R) :- satisfaction:satisfaire(K, G, Q, [langue_requete(en)|Opts], R).
statut(K, G, Q, Opts, S) :- sat(K, G, Q, Opts, resultat(S, _, _)).

% « lion » (en, un sens c_lion) : sous/inclus c_lion -> c_felin ; la question : y a-t-il un félin ?
g_lion(G) :- graphe_de(en, [entite(e1, lion, p_1)], G).
q_felin(requete(q, type(v(x), feline))).

% --- K1 : fondement/2 est une règle sur un fait auxiliaire f_/2 (la forme de connaissances_k) ; version fixe --------------
poser_regle(K) :-
    dynamic(K:f_/2),
    forall(member(N/A, [sens/4, concept/1, sous/2, inclus/2, exhaustif/1, perimetre/1, version/1, cle_de_nom/2,
                        alias/2, distincts_documentes/3]),
           ( functor(H, N, A), dynamic(K:N/A), retractall(K:H) )),
    assertz(K:sens(en, n, lion, c_lion)), assertz(K:sens(en, n, feline, c_felin)),
    assertz(K:concept(c_lion)), assertz(K:concept(c_felin)),
    assertz(K:sous(c_lion, c_felin)), assertz(K:inclus(c_lion, c_felin)),
    assertz(K:exhaustif(sens(en, n, lion))), assertz(K:exhaustif(sens(en, n, feline))),
    assertz(K:perimetre(essai)), assertz(K:version(k_regle_v1)),
    assertz(K:(cle_de_nom(X, C) :- upcase_atom(X, C))),
    assertz(K:(alias(_, _) :- fail)), assertz(K:(distincts_documentes(_, _, _) :- fail)),
    assertz(K:(fondement(F, Fo) :- K:f_(F, Fo))).
% le pas lion -> félin est attesté (certain) ou seulement proposé (connaissance_non_attestee)
poser_pas(K, Etat) :-
    retractall(K:f_(_, _)),
    assertz(K:f_(sens(_, _, _, _), attestee(prov(essai)))), assertz(K:f_(exhaustif(_), attestee(prov(essai)))),
    (   Etat == attesté -> Fo = attestee(prov(essai))
    ;   Fo = hypothese(connaissance_non_attestee, prov(essai), conditions(toutes, essai))
    ),
    assertz(K:f_(inclus(c_lion, c_felin), Fo)).

% --- K2 : des faits dans les prédicats de l'interface ; version fixe --------------------------------------------------------
poser_faits(K) :-
    forall(member(N/A, [sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1,
                        cle_de_nom/2, alias/2, distincts_documentes/3]),
           ( functor(H, N, A), dynamic(K:N/A), retractall(K:H) )),
    assertz(K:sens(en, n, lion, c_lion)), assertz(K:sens(en, n, feline, c_felin)),
    assertz(K:concept(c_lion)), assertz(K:concept(c_felin)),
    assertz(K:sous(c_lion, c_felin)), assertz(K:inclus(c_lion, c_felin)),
    assertz(K:exhaustif(sens(en, n, lion))), assertz(K:exhaustif(sens(en, n, feline))),
    assertz(K:perimetre(essai)), assertz(K:version(k_faits_v1)),
    assertz(K:(cle_de_nom(X, C) :- upcase_atom(X, C))),
    assertz(K:(alias(_, _) :- fail)), assertz(K:(distincts_documentes(_, _, _) :- fail)),
    assertz(K:fondement(sens(_, _, _, _), attestee(prov(essai)))),
    assertz(K:fondement(exhaustif(_), attestee(prov(essai)))),
    assertz(K:fondement(inclus(c_lion, c_felin), attestee(prov(essai)))),
    assertz(K:fondement(sous(c_lion, c_felin), attestee(prov(essai)))).

% --- K3 : le contre-exemple de la revue pour une clé non close ---------------------------------------------------------
% w : un nom (c1) et un verbe (c2), inventaires certains ; lion : nom c1 ; le texte : « pas de lion »
k_categories(K) :-
    Fs = [att(sens(en, n, w, c1)), att(exhaustif(sens(en, n, w))), att(sens(en, v, w, c2)), att(exhaustif(sens(en, v, w))),
          att(sens(en, n, lion, c1)), att(exhaustif(sens(en, n, lion)))],
    reconstruire_k(K, categories, complet, Fs).
g_pas_de_lion(G) :- graphe_de(en, [entite(e1, lion, p_1), neg(e1)], G).
q_w(requete(q, type(v(x), w))).

:- begin_tests(noyau_04_memo_signature).

% (1a) la revue S2 : le pas change de fondement dans le fait auxiliaire, la version reste. Contrat § 3.2 et § 3.4 : un pas
% certain donne etablie ; un pas seulement proposé laisse l'hypothèse de connaissance, donc etablie_sous_hypotheses
test(k_regle_fait_auxiliaire_change_sans_version) :-
    K = k04_msig_regle, poser_regle(K), g_lion(G), q_felin(Q),
    satisfaction:oublier_tables,
    poser_pas(K, attesté),     statut(K, G, Q, [], S1),
    poser_pas(K, propose),     statut(K, G, Q, [], S2), statut(K, G, Q, [memo(non)], S2s),
    poser_pas(K, attesté),     statut(K, G, Q, [], S3),
    assertion(S1 == etablie), assertion(S2 == etablie_sous_hypotheses), assertion(S2s == etablie_sous_hypotheses),
    assertion(S3 == etablie),
    K:version(V), assertion(V == k_regle_v1).

% (1b) la même chose, avec la vue (solutions_classees) et la preuve : l'hypothèse de connaissance sur le pas apparaît
test(k_regle_la_preuve_porte_l_hypothese) :-
    K = k04_msig_regle_p, poser_regle(K), g_lion(G), q_felin(Q),
    satisfaction:oublier_tables,
    poser_pas(K, attesté), sat(K, G, Q, [], resultat(_, E1, _)),
    poser_pas(K, propose), sat(K, G, Q, [], resultat(_, E2, _)),
    preuves_de(E1, P1), preuves_de(E2, P2),
    assertion(P1 \== []), assertion(P2 \== []),
    forall(member(P, P1), ( hyps_de(P, Hs), assertion(Hs == []) )),
    forall(member(P, P2), ( hyps_de(P, Hs), assertion(member(hyp(connaissance_non_attestee, connaissance(inclus(c_lion, c_felin), _, _)), Hs)) )).

% (1c) assertz / retract sur l'interface entre deux appels, à version égale : le second appel lit le K modifié
% (contrat § 3.1 et § 3.2 : sans chemin de lion vers félin il n'y a aucun lien positif, donc inconnue ; le chemin rétabli, etablie)
test(assertz_retract_a_version_egale) :-
    K = k04_msig_faits, poser_faits(K), g_lion(G), q_felin(Q),
    satisfaction:oublier_tables,
    statut(K, G, Q, [], S1),
    retract(K:sous(c_lion, c_felin)), retract(K:inclus(c_lion, c_felin)),
    statut(K, G, Q, [], S2), statut(K, G, Q, [memo(non)], S2s),
    assertz(K:sous(c_lion, c_felin)), assertz(K:inclus(c_lion, c_felin)),
    statut(K, G, Q, [], S3),
    assertion(S1 == etablie), assertion(S2 == inconnue), assertion(S2s == inconnue), assertion(S3 == etablie),
    K:version(V), assertion(V == k_faits_v1).

% (1d) un fait de fondement retiré puis remplacé : l'ancien fondement ne survit pas dans la table des fondements
test(fondement_remplace_a_version_egale) :-
    K = k04_msig_fond, poser_faits(K), g_lion(G), q_felin(Q),
    satisfaction:oublier_tables,
    statut(K, G, Q, [], S1),
    retract(K:fondement(inclus(c_lion, c_felin), _)),
    assertz(K:fondement(inclus(c_lion, c_felin), hypothese(connaissance_non_attestee, prov(essai), conditions(toutes, essai)))),
    statut(K, G, Q, [], S2),
    assertion(S1 == etablie), assertion(S2 == etablie_sous_hypotheses).

% (1e) un fait ajouté : un second sens de lion (non attesté d'abord n'existe pas : l'inventaire certain devient faux)
% le contrat § 3.2 : R1 demande un chemin pour chaque sens ; un sens c_autre sans chemin ruine la couverture, reste la lecture
% supposée (R2) : etablie_sous_hypotheses (sens_suppose)
test(sens_ajoute_a_version_egale) :-
    K = k04_msig_sens, poser_faits(K), g_lion(G), q_felin(Q),
    satisfaction:oublier_tables,
    statut(K, G, Q, [], S1),
    assertz(K:sens(en, n, lion, c_autre)), assertz(K:concept(c_autre)),
    statut(K, G, Q, [], S2), statut(K, G, Q, [memo(non)], S2s),
    assertion(S1 == etablie), assertion(S2 == etablie_sous_hypotheses), assertion(S2s == S2).

% (2) un K inchangé garde sa signature et ses tables : le second appel ne les vide pas
test(k_inchange_garde_ses_tables) :-
    K = k04_msig_stable, poser_faits(K), g_lion(G), q_felin(Q),
    satisfaction:oublier_tables,
    statut(K, G, Q, [], S1),
    satisfaction:t_sig(K, Sig1), findall(C, satisfaction:t_pas(_, C, _), Cs1), findall(C, satisfaction:t_fond(_, C, _), Fs1),
    Cs1 \== [], Fs1 \== [],
    statut(K, G, Q, [], S2),
    satisfaction:t_sig(K, Sig2), findall(C, satisfaction:t_pas(_, C, _), Cs2), findall(C, satisfaction:t_fond(_, C, _), Fs2),
    assertion(S1 == S2), assertion(Sig1 == Sig2), assertion(Cs1 == Cs2), assertion(Fs1 == Fs2).

% (2b) la signature change quand un prédicat quelconque du module de K change, pas quand une table de K ou de K'
% est remplie
test(la_signature_suit_le_module_de_k) :-
    K = k04_msig_sig, poser_regle(K), poser_pas(K, attesté),
    satisfaction:signature_de_k(K, S0), satisfaction:signature_de_k(K, S0b),
    assertion(S0 == S0b),
    assertz(K:f_(exhaustif(_), attestee(prov(essai)))),
    satisfaction:signature_de_k(K, S1),
    assertion(S1 \== S0),
    dynamic(K:aux_nouveau/1), satisfaction:signature_de_k(K, S1b),    % un prédicat défini vide : le nombre change
    assertion(S1b \== S1),
    assertz(K:aux_nouveau(1)), satisfaction:signature_de_k(K, S2),
    assertion(S2 \== S1b),
    retract(K:aux_nouveau(1)), satisfaction:signature_de_k(K, S3),
    assertion(S3 \== S2).

% (3a) la revue S6 : noeuds_de_type/5 avec une catégorie libre n'écrit aucune table ; l'appel suivant, normal, est celui
% du calcul sans table. Contrat § 3.3 : lion et w (nom) ont le même sens c1, inventaires certains, faits attestés : la
% négation « pas de lion » est certaine et réfute « il y a un w » : ecartee
test(categorie_libre_n_ecrit_aucune_entree) :-
    K = k04_msig_cat, k_categories(K), g_pas_de_lion(G), q_w(Q),
    satisfaction:oublier_tables,
    statut(K, G, Q, [memo(non)], S0),
    satisfaction:noeuds_de_type(K, en, _Cat, w, _Ns),
    aggregate_all(count, satisfaction:t_noeuds(_, _, _), Nn),
    statut(K, G, Q, [], S1),
    assertion(S0 == ecartee), assertion(S1 == ecartee),
    % la catégorie nom : les nœuds du nom w sont {c1}, pas ceux du verbe, même après l'appel à catégorie libre
    satisfaction:noeuds_de_type(K, en, n, w, Nn1), satisfaction:noeuds_de_type(K, en, v, w, Nv1),
    assertion(Nn1 == [c1]), assertion(Nv1 == [c2]),
    assertion(Nn =:= 0).

% l'appel à catégorie libre rend le même résultat avec ou sans tables (le calcul seul), et l'ordre des appels est sans effet
test(categorie_libre_apres_categorie_close, [true(Nl1 == Nl2)]) :-
    K = k04_msig_cat2, k_categories(K),
    satisfaction:oublier_tables,
    satisfaction:noeuds_de_type(K, en, n, w, Nn), satisfaction:noeuds_de_type(K, en, _, w, Nl1),
    satisfaction:noeuds_de_type(K, en, v, w, Nv), satisfaction:noeuds_de_type(K, en, _, w, Nl2),
    assertion(Nn == [c1]), assertion(Nv == [c2]).

% (3b) toute clé de toute table de session est close, et son hachage est un entier : après des appels de toute sorte
test(les_cles_des_tables_sont_closes) :-
    satisfaction:oublier_tables,
    K1 = k04_msig_cat3, k_categories(K1), g_pas_de_lion(G1), q_w(Q1),
    statut(K1, G1, Q1, [], _),                          % la session de K1 est ouverte : ses entrées ne seront plus purgées
    satisfaction:noeuds_de_type(K1, en, _, w, _), satisfaction:noeuds_de_type(K1, en, n, w, _),
    statut(K1, G1, Q1, [], _), statut(K1, G1, Q1, [temps(0.0003)], _), statut(K1, G1, Q1, [budget(2)], _),
    K2 = k04_msig_faits3, poser_faits(K2), g_lion(G2), q_felin(Q2),
    statut(K2, G2, Q2, [], _),
    satisfaction:solutions_classees(K2, G2, Q2, [langue_requete(en)], _),
    findall(T-H-C, ( member(T, [t_fond, t_pas, t_dij, t_dij_ok, t_reach, t_reach_liste, t_reach_ok, t_sens, t_noeuds,
                                t_exh, t_liens, t_classe]),
                     Fait =.. [T, H, C, _], call(satisfaction:Fait),
                     ( \+ integer(H) ; \+ ground(C) ) ), Mal),
    assertion(Mal == []),
    aggregate_all(count, satisfaction:t_noeuds(_, _, _), Nn), assertion(Nn > 0).

:- end_tests(noyau_04_memo_signature).
