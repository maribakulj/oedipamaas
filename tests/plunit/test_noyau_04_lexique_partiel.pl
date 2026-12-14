:- encoding(utf8).
/*  Le point 13 de NOYAU 0.4 (docs/NOYAU_0_4.md, « Corrections de l'orchestrateur », point 13, avec les points 9 et 10 et
    les § 3.1 à 3.3), écrit d'après le texte du contrat, pour le moteur optimisé (satisfaction.pl) :
      K:lexique_partiel(L) déclare que, dans la langue L, un mot sans sens/4 peut avoir des sens hors du périmètre de K.
      Sous lexique_partiel(L), le repli mot(L, W) d'un mot sans sens/4 est traité comme celui d'un mot retenu sans sens
      visible (point 9) : en R1, il ajoute sens_inventorie(O, W) ; une négation qui le touche est au plus possible par
      lecture (negation_autre_sens). Un K qui ne la définit pas vaut lexique_partiel vide : D20 est inchangé.
    Le K d'essai est construit avec le harnais de NOYAU 0.4 (t_harnais:construire_k/4), puis lexique_partiel/1 est ajouté.
    Le moteur de référence et le vérificateur sont traités ailleurs ; ils ne sont pas appelés ici.  */
:- use_module(donnees_noyau04/t_harnais).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module('../../oedipamaas/socle/satisfaction', []).

% le K d'essai : chat (en) a un sens attesté et un inventaire exhaustif ; lion (en et fr) n'a aucun sens/4 ;
% lexique_partiel(Ls) : les langues déclarées partielles (aucune : le K ne définit pas la primitive)
k_essai(Nom, Ls, K) :-
    atomic_list_concat([k04_p13, Nom], '_', K),
    (   current_module(K) -> true ; true ),
    construire_k(K, Nom, complet, [att(sens(en, n, cat, c_cat)), att(exhaustif(sens(en, n, cat)))]),
    (   Ls == aucune -> true
    ;   dynamic(K:lexique_partiel/1), forall(member(L, Ls), assertz(K:lexique_partiel(L)))
    ).

graphe(LT, Fs, G) :- graphe_de(LT, Fs, G).
sat(K, G, Q, LQ, Opts, R) :- satisfaction:satisfaire(K, G, Q, [langue_requete(LQ)|Opts], R).

un_lion([entite(e1, lion, p_1)]).
un_lion_pas_de_lion([entite(e1, lion, p_1), entite(e2, lion, p_2), neg(e2)]).
q_lion(requete(q, type(v(x), lion))).

:- begin_tests(noyau_04_lexique_partiel).

% sous lexique_partiel(en) : « a lion » n'est plus etablie, mais etablie_sous_hypotheses avec sens_inventorie
test(a_lion_sous_lexique_partiel) :-
    k_essai(a1, [en], K), un_lion(Fs), graphe(en, Fs, G), q_lion(Q),
    sat(K, G, Q, en, [], resultat(Statut, Els, _)),
    assertion(Statut == etablie_sous_hypotheses),
    preuves_de(Els, Ps), assertion(Ps \== []),
    forall(member(P, Ps), ( hyps_de(P, Hs),
                            assertion(Hs == [hyp(inventaire_non_exhaustif, sens_inventorie(e1, lion))]) )).

% « a lion … no lion » : la négation n'est pas certaine ; au plus possible par lecture ; aucune hypothèse de connaissance
test(a_lion_no_lion_sous_lexique_partiel) :-
    k_essai(a2, [en], K), un_lion_pas_de_lion(Fs), graphe(en, Fs, G), q_lion(Q),
    sat(K, G, Q, en, [], resultat(Statut, Els, _)),
    assertion(Statut == etablie_sous_hypotheses),
    preuves_de(Els, Ps), assertion(Ps \== []),
    forall(member(P, Ps),
           ( hyps_de(P, Hs),
             assertion(memberchk(hyp(inventaire_non_exhaustif, sens_inventorie(e1, lion)), Hs)),
             assertion(memberchk(hyp(lecture_sens, negation_autre_sens(en, type(e1, lion))), Hs)),
             assertion(\+ ( member(hyp(N, _), Hs), memberchk(N, [connaissance_non_attestee, connaissance_contestee,
                                                                   negation_non_etablie])) ),
             assertion(\+ ( member(hyp(lecture_sens, negation_non_etablie(_, _, _)), Hs) )) )).

% sans lexique_partiel : le repli D20 est inchangé
test(d20_inchange_sans_lexique_partiel) :-
    k_essai(a3, aucune, K), q_lion(Q),
    un_lion(F1), graphe(en, F1, G1),
    sat(K, G1, Q, en, [], resultat(S1, Els1, _)),
    assertion(S1 == etablie), preuves_de(Els1, Ps1),
    forall(member(P, Ps1), ( hyps_de(P, Hs), assertion(Hs == []) )),
    un_lion_pas_de_lion(F2), graphe(en, F2, G2),
    sat(K, G2, Q, en, [], resultat(S2, _, _)),
    assertion(S2 == contradictoire).

% la déclaration est par langue : lexique_partiel(fr) ne touche pas un texte anglais
test(d20_inchange_autre_langue) :-
    k_essai(a4, [fr], K), q_lion(Q),
    un_lion(F1), graphe(en, F1, G1),
    sat(K, G1, Q, en, [], resultat(S1, _, _)), assertion(S1 == etablie),
    un_lion_pas_de_lion(F2), graphe(en, F2, G2),
    sat(K, G2, Q, en, [], resultat(S2, _, _)), assertion(S2 == contradictoire).

% un mot qui a des sens/4 n'est pas touché : « cat » reste exhaustif et certain sous lexique_partiel(en)
test(mot_avec_sens_inchange) :-
    k_essai(a5, [en], K),
    graphe(en, [entite(e1, cat, p_1)], G), Q = requete(q, type(v(x), cat)),
    sat(K, G, Q, en, [], resultat(S, Els, _)),
    assertion(S == etablie), preuves_de(Els, Ps),
    forall(member(P, Ps), ( hyps_de(P, Hs), assertion(\+ memberchk(hyp(inventaire_non_exhaustif, _), Hs)) )).

% les tables par K tiennent compte de lexique_partiel : une déclaration ajoutée ou retirée sans changer le nom du module
% (ni la version) change le résultat, sans oublier_tables ; le résultat est celui sans mémo
test(tables_par_k_suivent_lexique_partiel) :-
    k_essai(a6, aucune, K), q_lion(Q), un_lion_pas_de_lion(Fs), graphe(en, Fs, G),
    satisfaction:oublier_tables,
    sat(K, G, Q, en, [], resultat(S0, _, _)), assertion(S0 == contradictoire),
    dynamic(K:lexique_partiel/1), assertz(K:lexique_partiel(en)),
    sat(K, G, Q, en, [], R1), R1 = resultat(S1, _, _), assertion(S1 == etablie_sous_hypotheses),
    sat(K, G, Q, en, [memo(non)], R1sans), assertion(R1sans == R1),
    retractall(K:lexique_partiel(_)),
    sat(K, G, Q, en, [], resultat(S2, _, _)), assertion(S2 == contradictoire),
    sat(K, G, Q, en, [memo(non)], resultat(S2b, _, _)), assertion(S2b == contradictoire).

% avec et sans mémo, le résultat est le même sous lexique_partiel
test(memo_sans_effet_sous_lexique_partiel) :-
    k_essai(a7, [en], K), q_lion(Q),
    forall(( un_lion(Fs) ; un_lion_pas_de_lion(Fs) ),
           ( graphe(en, Fs, G), satisfaction:oublier_tables,
             sat(K, G, Q, en, [memo(non)], R0), sat(K, G, Q, en, [], R1), sat(K, G, Q, en, [], R2),
             assertion(R1 == R0), assertion(R2 == R0) )).

:- end_tests(noyau_04_lexique_partiel).
