:- encoding(utf8).
/*  Le harnais de NOYAU 0.4 (docs/NOYAU_0_4.md ; décrit en tête de cas_0_4.pl), écrit d'après le contrat seul, avant
    l'implémentation. Partagé par tests/plunit/test_noyau_04.pl (les cas, les mutations) et
    tests/plunit/test_noyau_04_proprietes.pl (les propriétés générées).

    Interfaces SUPPOSÉES de l'implémentation (le contrat ne les écrit pas toutes) ; chacune est isolée dans un seul
    prédicat de la section « Les appels », pour qu'une divergence se corrige à un seul endroit :
      satisfaction:satisfaire(+K, +G, +Q, +[langue_requete(LQ)], -resultat(Statut, Elements, Complet))        (§ 3.1)
      satisfaction:solutions_classees(+K, +G, +Q, +[langue_requete(LQ)], -Vue)             (arité 5 : le contrat dit « /4 » pour la vue,
                                                                                            mais LQ doit y entrer ; Vue = vue(Cert, Cs, NCs, Fs))
      satisfaction_reference:vue_reference(+K, +G, +Q, +[langue_requete(LQ)], -Vue)        (de même, arité 5)
      satisfaction_reference:statut_reference(+K, +G, +Q, +[langue_requete(LQ)], -Statut)  (de même, arité 5)
      verificateur:verifier(+K, +G, +Q, +LQ, +Preuve, -accepte | rejete(Raisons))          (§ 5)
      satisfaction:empreinte(+G, -H)                                                       (inchangé depuis 0.3 : empreinte du graphe)
      preuve(Id, [noyau('noyau 0.4'), connaissances(Vk), graphe(H), langues(LT, LQ)], Regime, Sigma, Js, Hs)   (§ 4)
      Cert = cert(vraie | sous_hypotheses(Hs), Sigma, Selection), Hs = liste triée de hyp(Nature, Contenu)
*/
:- module(t_harnais, [ cas_tranche_1/1, cas_donnees/2, preparer/7, k_module/3, construire_k/4, graphe_de/3,
                       faits_de/2, visibles/3, appeler_optimise/5, vue_optimisee/5, vue_de_reference/5,
                       statut_de_reference/5, verifier_preuve/6, preuves_de/2, hyps_de/2,
                       problemes_cas_optimise/2, problemes_cas_reference/2, problemes_cas_vues/2,
                       problemes_cas_verifie/2, problemes_cas_tri/2,
                       mutations_tranche_1/1, problemes_mutation/2, appliquer_mutation/6,
                       problemes_invariants_k/2, signaler/2, versions_de/5,
                       certain/1, classer_exception/2, avec_exceptions/2, preuve_manuelle/2, problemes_application/2, reconstruire_k/4 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module('../../../oedipamaas/socle/satisfaction').
:- use_module('../../../oedipamaas/socle/satisfaction_reference').
:- use_module('../../../oedipamaas/socle/verificateur').

:- multifile k04/2, k04_variante/4, cas04/11, mutation04/4.
:- discontiguous k04/2, k04_variante/4, cas04/11, mutation04/4.
:- load_files('cas_0_4.pl', [encoding(utf8), silent(true)]).     % k04/2, k04_variante/4, cas04/11, mutation04/4
:- load_files('t_cas_en_plus.pl', [encoding(utf8), silent(true)]).   % les cas ajoutés par l'ingénieur de tests

% =================================================================================================================
% Les cas
% =================================================================================================================

% Seule la tranche 1 est testée ici (le contrat, § 8 : la tranche 2 est implémentée plus tard) ; les cas de tranche 2
% restent dans cas_0_4.pl, intacts.
cas_tranche_1(Id) :- cas04(Id, 1, _, _, _, _, _, _, _, _, _).
cas_donnees(Id, c(Id, KNom, Mode, LT, LQ, Faits, Q, Att)) :-
    cas04(Id, _, _, KNom, Mode, LT, LQ, Faits, Q, Att, _).

preparer(Id, K, G, Q, LT, LQ, Att) :-
    cas04(Id, _, _, KNom, Mode, LT, LQ, Faits, Q, Att, _),
    k_module(KNom, Mode, K), graphe_de(LT, Faits, G).

% =================================================================================================================
% Le K de test (cas_0_4.pl, en-tête, point 1)
% =================================================================================================================

% les faits d'un K nommé : une base, ou une variante (les faits de la base, moins ceux à retirer, plus ceux à ajouter)
faits_de(Nom, Faits) :- k04(Nom, Faits), !.
faits_de(Nom, Faits) :-
    k04_variante(Nom, Base, Retirer, Ajouter), faits_de(Base, F0),
    subtract(F0, Retirer, F1), append(F1, Ajouter, Faits).

fait_f(att(F), F). fait_f(prop(F), F). fait_f(cont(F), F). fait_f(post(_, F), F).
certain_f(att(_)). certain_f(post(_, _)).

% la langue d'un fait, ou toutes
langue_fait(sens(L, _, _, _), L) :- !.
langue_fait(exhaustif(sens(L, _, _)), L) :- !.
langue_fait(designe(L, _, _), L) :- !.
langue_fait(exhaustif(designe(L, _)), L) :- !.
langue_fait(_, toutes).

fondement_de(att(_), _, attestee(prov(essai))).
fondement_de(prop(_), F, hypothese(connaissance_non_attestee, prov(essai), conditions(L, essai))) :- langue_fait(F, L).
fondement_de(cont(_), F, hypothese(connaissance_contestee, prov(essai, [j_essai_1, j_essai_2]), conditions(L, essai))) :-
    langue_fait(F, L).
fondement_de(post(I, _), _, postulat(I, prov(essai))).

% les faits visibles selon le mode (docs/NOYAU_0_4.md, point 10 des corrections, § 1.4 : un mot retenu, c'est-à-dire dont un
% fait sens non certain est retiré, GARDE ses sens certains (att, post) et perd ses sens incertains (prop, cont) ainsi que
% tout exhaustif ; il est déclaré retenu/3 ; un inclus non certain retiré retire son sous)
visibles(complet, Fs, Fs).
% INV-K4 étendu aux désignations (docs/NOYAU_0_4.md, § 6, arbitrage de la tranche 2, point E) : une clé (L, Cle) dont un fait
% designe(L, Cle, I) non certain est retiré GARDE ses designe certains et n'a AUCUN exhaustif(designe(L, Cle)) visible, même certain
% (une clôture sur un domaine amputé rendrait le mode conservateur plus fort que `complet`)
visibles(attestees_seules, Fs, Vis) :-
    findall(L-C-W, ( member(E, Fs), \+ certain_f(E), fait_f(E, sens(L, C, W, _)) ), R0), sort(R0, Retenus),
    findall(L-C, ( member(E, Fs), \+ certain_f(E), fait_f(E, designe(L, C, _)) ), A0), sort(A0, Amputees),
    findall(E, ( member(E, Fs), certain_f(E), fait_f(E, F), \+ exhaustif_retenu(F, Retenus), \+ exhaustif_amputee(F, Amputees) ), Vis).
exhaustif_retenu(exhaustif(sens(L, C, W)), Retenus) :- memberchk(L-C-W, Retenus).
exhaustif_amputee(exhaustif(designe(L, C)), Amputees) :- memberchk(L-C, Amputees).

% le module de K pour un K nommé et un mode (créé une fois)
k_module(Nom, Mode, M) :-
    atomic_list_concat([k04, Nom, Mode], '_', M),
    (   current_module(M) -> true
    ;   faits_de(Nom, Fs), construire_k(M, Nom, Mode, Fs)
    ).

% (re)construit un module de K : ses clauses précédentes sont effacées
reconstruire_k(M, Nom, Mode, Fs) :-
    (   current_module(M)
    ->  forall(member(N/A, [sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1,
                            cle_de_nom/2, alias/2, distincts_documentes/3, designe/3, distincts/3, retenu/3, lexique_partiel/1]),
               ( functor(H, N, A), catch(retractall(M:H), _, true) ))
    ;   true
    ),
    construire_k(M, Nom, Mode, Fs).

% une entrée `lexique_partiel(L)` d'une liste de faits (docs/NOYAU_0_4.md, point 13 ; cas_0_4.pl, en-tête, point 1) n'est pas un fait
% de connaissance : elle déclare K:lexique_partiel(L), pour les deux modes, et n'entre ni dans les sens, ni dans les fondements
separer_lexique([], [], []).
separer_lexique([E|Es], Ls, Fs) :-
    (   E = lexique_partiel(L) -> Ls = [L|Ls1], Fs = Fs1 ; Ls = Ls1, Fs = [E|Fs1] ),
    separer_lexique(Es, Ls1, Fs1).

construire_k(M, Nom, Mode, Fs0) :-
    separer_lexique(Fs0, Lexiques, Fs),
    visibles(Mode, Fs, Vis),
    forall(member(N/A, [sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1,
                        cle_de_nom/2, alias/2, distincts_documentes/3, designe/3, distincts/3, retenu/3, lexique_partiel/1]),
           dynamic(M:N/A)),
    assertz(M:perimetre(essai)),
    assertz(M:version(essai_0_4(Nom, Mode))),
    assertz(M:(cle_de_nom(X, C) :- upcase_atom(X, C))),
    forall(member(E, Vis), enregistrer(M, E)),
    findall(N, ( member(E, Vis), fait_f(E, F), noeud_de(F, N) ), Ns0), sort(Ns0, Ns),
    forall(member(N, Ns), assertz(M:concept(N))),
    % K:retenu(L, Cat, Mot) : vide en complet ; en attestees_seules, chaque (L, Cat, Mot) retenu (point 9 des corrections)
    forall(retenus(Mode, Fs, L-C-W), assertz(M:retenu(L, C, W))),
    % K:lexique_partiel(L) : une clause par langue déclarée (aucune sans déclaration : `lexique_partiel` vide)
    forall(member(L, Lexiques), assertz(M:lexique_partiel(L))).

% les mots retenus : ceux dont un fait sens non certain est retiré du mode attestees_seules (aucun en complet)
retenus(attestees_seules, Fs, L-C-W) :-
    findall(R, ( member(E, Fs), \+ certain_f(E), fait_f(E, sens(L0, C0, W0, _)), R = L0-C0-W0 ), R0),
    sort(R0, Rs), member(L-C-W, Rs).

enregistrer(M, E) :-
    fait_f(E, F), fondement_de(E, F, Fo),
    assertz(M:F), assertz(M:fondement(F, Fo)),
    (   F = inclus(A, B) -> assertz(M:sous(A, B)), assertz(M:fondement(sous(A, B), Fo)) ; true ).

noeud_de(sens(_, _, _, N), N).
noeud_de(sous(A, _), A). noeud_de(sous(_, B), B).
noeud_de(inclus(A, _), A). noeud_de(inclus(_, B), B).

% =================================================================================================================
% Le graphe (comme tests/plunit/test_noyau_semantique.pl, avec la langue du texte)
% =================================================================================================================

graphe_de(LT, Fs0, G) :-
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

% =================================================================================================================
% Les appels (les interfaces supposées sont ici, et ici seulement)
% =================================================================================================================

appeler_optimise(K, G, Q, LQ, R) :- satisfaction:satisfaire(K, G, Q, [langue_requete(LQ)], R).
vue_optimisee(K, G, Q, LQ, V) :- satisfaction:solutions_classees(K, G, Q, [langue_requete(LQ)], V).
vue_de_reference(K, G, Q, LQ, V) :- satisfaction_reference:vue_reference(K, G, Q, [langue_requete(LQ)], V).
statut_de_reference(K, G, Q, LQ, S) :- satisfaction_reference:statut_reference(K, G, Q, [langue_requete(LQ)], S).
verifier_preuve(K, G, Q, LQ, P, V) :- verificateur:verifier(K, G, Q, LQ, P, V).

preuves_de(Els, Ps) :- include([P]>>( P = preuve(_, _, _, _, _, _) ), Els, Ps).
hyps_de(preuve(_, _, _, _, _, Hs), Hs).

% =================================================================================================================
% Les cas : ce qui est vérifié, comme liste de problèmes (une exception d'appel est un problème nommé, jamais un abandon)
% =================================================================================================================

certain(Fo) :- ( Fo = attestee(_) ; Fo = postulat(_, _) ), !.

% une exception : la classe de l'échec (un appel qui n'existe pas encore, ou une erreur de l'implémentation)
classer_exception(error(existence_error(procedure, PI), _), appel_inexistant(PI)) :- !.
classer_exception(error(E, _), erreur(E)) :- !.
classer_exception(E, erreur(E)).

avec_exceptions(But, Pbs) :-
    catch(But, E, ( classer_exception(E, C), Pbs = [exception(C)] )), !.
avec_exceptions(_, [echec_inattendu]).

signaler(Nom, Pbs) :-
    length(Pbs, N),
    (   N =:= 0 -> true
    ;   format(user_error, "~w : ~d écart(s)~n", [Nom, N]),
        forall(( nth1(I, Pbs, P), I =< 6 ), format(user_error, "  ~q~n", [P]))
    ).

% 1. le moteur optimisé : statut, hypothèses (l'unique solution certifiable), vérification des preuves
problemes_cas_optimise(Id, Pbs) :-
    avec_exceptions(pb_optimise(Id, Pbs), Pbs).
pb_optimise(Id, Pbs) :-
    preparer(Id, K, G, Q, _, LQ, Att),
    appeler_optimise(K, G, Q, LQ, resultat(S, Els, Complet)),
    Att = attendu(SA, HA),
    findall(P, ( S \== SA, P = statut(attendu(SA), obtenu(S)) ), P1),
    findall(P, ( Complet \== complet, P = pas_complet(Complet) ), P2),
    (   memberchk(SA, [etablie, etablie_sous_hypotheses]), S == SA
    ->  preuves_de(Els, Ps),
        sort(HA, HAs),
        findall(P, ( Ps == [], P = aucune_preuve ), P3),
        findall(P, ( member(Pr, Ps), hyps_de(Pr, Hs), Hs \== HAs, P = hypotheses(attendues(HAs), obtenues(Hs)) ), P4)
    ;   P3 = [], P4 = []
    ),
    append([P1, P2, P3, P4], Pbs).

% 2. le moteur de référence : le statut
problemes_cas_reference(Id, Pbs) :- avec_exceptions(pb_reference(Id, Pbs), Pbs).
pb_reference(Id, Pbs) :-
    preparer(Id, K, G, Q, _, LQ, attendu(SA, HA)),
    vue_de_reference(K, G, Q, LQ, vue(Cert, _, _, _)),
    statut_de_reference(K, G, Q, LQ, S),
    findall(P, ( S \== SA, P = statut(attendu(SA), obtenu(S)) ), P1),
    (   memberchk(SA, [etablie, etablie_sous_hypotheses]), S == SA
    ->  sort(HA, HAs),
        findall(P, ( Cert \= [_], P = pas_une_seule_solution(Cert) ), P2),
        findall(P, ( Cert = [cert(Cl, _, _)], classe_hyps(Cl, Hs), Hs \== HAs, P = hypotheses(attendues(HAs), obtenues(Hs)) ), P3)
    ;   P2 = [], P3 = []
    ),
    append([P1, P2, P3], Pbs).
classe_hyps(vraie, []).
classe_hyps(sous_hypotheses(Hs), Hs).

% 3. la même vue pour les deux moteurs
problemes_cas_vues(Id, Pbs) :- avec_exceptions(pb_vues(Id, Pbs), Pbs).
pb_vues(Id, Pbs) :-
    preparer(Id, K, G, Q, _, LQ, _),
    vue_optimisee(K, G, Q, LQ, V1), vue_de_reference(K, G, Q, LQ, V2),
    (   V1 == V2 -> Pbs = [] ; Pbs = [vues_differentes(optimise(V1), reference(V2))] ).

% 4. chaque preuve rendue est acceptée par le vérificateur
problemes_cas_verifie(Id, Pbs) :- avec_exceptions(pb_verifie(Id, Pbs), Pbs).
pb_verifie(Id, Pbs) :-
    preparer(Id, K, G, Q, _, LQ, _),
    appeler_optimise(K, G, Q, LQ, resultat(_, Els, _)), preuves_de(Els, Ps),
    findall(P, ( member(Pr, Ps), verifier_preuve(K, G, Q, LQ, Pr, V), V \== accepte, P = non_acceptee(V) ), Pbs).

% 5. les hypothèses d'une preuve sont triées, sans doublon, de la forme hyp(Nature, Contenu), de nature de la liste fermée (§ 2, V1)
problemes_cas_tri(Id, Pbs) :- avec_exceptions(pb_tri(Id, Pbs), Pbs).
pb_tri(Id, Pbs) :-
    preparer(Id, K, G, Q, _, LQ, _),
    appeler_optimise(K, G, Q, LQ, resultat(_, Els, _)), preuves_de(Els, Ps),
    findall(P, ( member(Pr, Ps), hyps_de(Pr, Hs), mal_formees(Hs, P) ), Pbs).
natures([lecture_sens, inventaire_non_exhaustif, connaissance_non_attestee, connaissance_contestee, identite, designation]).
mal_formees(Hs, P) :- sort(Hs, S), S \== Hs, P = pas_triees(Hs).
mal_formees(Hs, P) :- natures(Ns), member(H, Hs), ( H = hyp(N, _) -> \+ memberchk(N, Ns), P = nature_hors_liste(H) ; P = forme(H) ).

% les versions d'une preuve forgée
versions_de(K, G, LT, LQ, Vs) :-
    K:version(Vk), satisfaction:empreinte(G, H),
    Vs = [noyau('noyau 0.4'), connaissances(Vk), graphe(H), langues(LT, LQ)].

% =================================================================================================================
% Les invariants de K (INV-K1, K2, K3, K4, X1) vérifiés sur les K de test eux-mêmes : ils ne dépendent d'aucune implémentation
% =================================================================================================================

problemes_invariants_k(K, Pbs) :-
    findall(P, ( visible(K, F), findall(Fo, K:fondement(F, Fo), Fos), Fos \= [_], P = inv_k1(F, Fos) ), P1),
    findall(inv_k2(A, B), ( K:inclus(A, B), \+ K:sous(A, B) ), P2),
    findall(inv_k3(A), ( K:concept(A), K:sens(_, _, A, _) ), P3),
    findall(inv_x1(F), ( K:exhaustif(F), K:fondement(exhaustif(F), Fo), certain(Fo), F = sens(L, C, W),
                         K:sens(L, C, W, N), K:fondement(sens(L, C, W, N), Fn), \+ certain(Fn) ), P4),
    findall(inv_x2(F), ( K:exhaustif(F), F = sens(L, C, W), \+ K:sens(L, C, W, _) ), P5),
    % INV-K4 (point 10) : un mot retenu n'a aucun exhaustif, et ses sens visibles sont tous certains
    findall(inv_k4(exhaustif(F)), ( K:retenu(L, C, W), F = sens(L, C, W), K:exhaustif(F) ), P6),
    findall(inv_k4(sens(L, C, W, N)), ( K:retenu(L, C, W), K:sens(L, C, W, N), K:fondement(sens(L, C, W, N), Fn), \+ certain(Fn) ), P7),
    append([P1, P2, P3, P4, P5, P6, P7], Pbs).
visible(K, F) :- ( K:sens(L, C, W, N), F = sens(L, C, W, N) ; K:sous(A, B), F = sous(A, B) ;
                   K:inclus(A, B), F = inclus(A, B) ; K:exhaustif(I), F = exhaustif(I) ).

% =================================================================================================================
% Le banc de mutations (cas_0_4.pl, en-tête, point 4 ; contrat § 5)
% =================================================================================================================

% les mutations du contrat (celles de la tranche 1), puis les nôtres (contrat § 5, chaque point de la liste)
mutations_tranche_1(Ms) :-
    findall(m(Id, Cas, Alt, Ctl), ( mutation04(Id, Cas, Alt, Ctl), cas04(Cas, 1, _, _, _, _, _, _, _, _, _) ), M1),
    findall(m(Id, Cas, Alt, Ctl), mutation_en_plus(Id, Cas, Alt, Ctl), M2),
    append(M1, M2, Ms).

% Ajouts de l'ingénieur de tests (chacun suit un point de la liste du § 5). Contrôles : les noms du § 5.
%   hypothèse retirée au début / à la fin d'une chaîne (le milieu est m01)
mutation_en_plus(x01, c05_lion_francais_complet, retirer_hypothese(connaissance_non_attestee), hypotheses).
mutation_en_plus(x02, c31_lexicalisation_proposee_cote_requete, retirer_hypothese(connaissance_non_attestee), hypotheses).
%   nature changée en lecture_sens ; (non_attestee <-> contestee, sur une négation et sur un fait contesté)
mutation_en_plus(x03, c19_basilic_pas_propose_au_milieu, changer_nature(connaissance_non_attestee, lecture_sens), hypotheses).
mutation_en_plus(x04, c23_negation_incertaine_touche_positif, changer_nature(connaissance_non_attestee, connaissance_contestee), hypotheses).
mutation_en_plus(x05, c21_griffon_pas_conteste, changer_nature(connaissance_contestee, connaissance_non_attestee), fondements).
%   un pas non certain remplacé par un pas inventé
mutation_en_plus(x06, c19_basilic_pas_propose_au_milieu,
                 remplacer_lien(couverture(basilisk, c_basilic, [[c_basilic, c_reptile_fabuleux, c_monstre]])), liens).
%   un fait d'une autre langue
mutation_en_plus(x07, c05_lion_francais_complet,
                 remplacer_hypothese(hyp(connaissance_non_attestee, connaissance(sens(en,n,lion,c_lion), prov(essai), conditions(en, essai)))),
                 fondements).
%   langues/2 changée, côté texte
mutation_en_plus(x08, c04_lion_anglais_polyseme, changer_langues(langues(en, en), langues(fr, en)), langues).
%   une hypothèse de lecture retirée
mutation_en_plus(x09, c14_dragon_sens_atteste, retirer_hypothese(lecture_sens), hypotheses).
%   une exhaustivité proposée dont l'hypothèse est retirée
mutation_en_plus(x10, c03_panthere_exhaustivite_proposee, retirer_hypothese(connaissance_non_attestee), hypotheses).
%   une hypothèse en trop (G2 : l'ensemble est égal, aucune en trop)
mutation_en_plus(x11, c15_dragon_sens_propose,
                 ajouter_hypothese(hyp(connaissance_non_attestee, connaissance(sens(fr,n,agneau,c_agneau_viande), prov(essai), conditions(fr, essai)))),
                 hypotheses).
%   un sens_suppose en trop sur une preuve de lien certain
mutation_en_plus(x12, c01_lionne_exhaustive, ajouter_hypothese(hyp(lecture_sens, sens_suppose(e1, lioness, feline))), hypotheses).
%   un sens_inventorie en trop, sur une exhaustivité déclarée
mutation_en_plus(x13, c01_lionne_exhaustive, ajouter_hypothese(hyp(inventaire_non_exhaustif, sens_inventorie(e1, lioness))), hypotheses).
%   conditions changées sur une exhaustivité proposée
mutation_en_plus(x14, c03_panthere_exhaustivite_proposee,
                 changer_conditions(conditions(en, essai), conditions(fr, essai)), fondements).
%   provenance changée sur un fait contesté (les jugements qui se contredisent)
mutation_en_plus(x15, c21_griffon_pas_conteste,
                 changer_provenance(prov(essai, [j_essai_1, j_essai_2]), prov(essai, [j_essai_1])), fondements).
%   une couverture à un seul sens réécrite en chemin + sens_suppose
mutation_en_plus(x16, c01_lionne_exhaustive,
                 et([remplacer_lien(chemin(lioness, [c_lionne, c_lion, c_felin])),
                     ajouter_hypothese(hyp(lecture_sens, sens_suppose(e1, lioness, feline)))]), liens).

% le contrôle attendu doit figurer parmi les raisons de rejet
problemes_mutation(m(Id, Cas, Alt, Ctl), Pbs) :-
    avec_exceptions(pb_mutation(Id, Cas, Alt, Ctl, Pbs), Pbs).
pb_mutation(Id, Cas, Alt, Ctl, Pbs) :-
    preparer(Cas, K, G, Q, LT, LQ, _),
    appeler_optimise(K, G, Q, LQ, resultat(_, Els, _)), preuves_de(Els, Ps0),
    (   Ps0 \== [] -> Ps = Ps0
    ;   Alt = forger_preuve(_, _) -> Ps = [aucune]          % une preuve forgée n'a pas besoin d'une preuve de base
    ;   Ps = []
    ),
    (   Ps == [] -> Pbs = [mutation(Id, pas_de_preuve_a_alterer(Cas))]
    ;   findall(P, ( member(Pr0, Ps), pb_une_preuve(Id, Cas, Alt, Ctl, K, G, Q, LT, LQ, Pr0, P) ), Pbs)
    ).
pb_une_preuve(Id, Cas, Alt, Ctl, K0, G, Q, LT, LQ, Pr0, P) :-
    appliquer_mutation(Alt, Cas-K0-G-Q-(LT-LQ), Pr0, K, Pr, Rien),
    (   Rien == sans_effet -> P = mutation(Id, sans_effet)
    ;   verifier_preuve(K, G, Q, LQ, Pr, V),
        (   V = rejete(Rs), memberchk(Ctl, Rs) -> fail
        ;   V = rejete(Rs) -> P = mutation(Id, raison_attendue(Ctl), raisons(Rs))
        ;   P = mutation(Id, acceptee_a_tort)
        )
    ).

% appliquer_mutation(+Alteration, +Contexte, +PreuveDeBase, -K, -Preuve, -Signal)
appliquer_mutation(verifier_avec_mode(Mode), _-_-_-_-_, P, K, P, _) :- !,   % la preuve est inchangée, K change de mode
    P = preuve(_, [_, connaissances(Vk), _, _], _, _, _, _), Vk = essai_0_4(Nom, _), k_module(Nom, Mode, K).
appliquer_mutation(verifier_sans_lexique_partiel, Cas-_-_-_-_, P, K, P, _) :- !,   % la preuve est inchangée, K perd lexique_partiel/1
    k_sans_lexique_partiel(Cas, K).
appliquer_mutation(forger_preuve(Js, Hs), _-K-G-Q-(LT-LQ), P0, K, P, _) :- !,
    (   P0 = preuve(Id, Vs, Rg, _, _, _) -> true
    ;   Id = forgee, versions_de(K, G, LT, LQ, Vs), Rg = figuration
    ),
    sigma_du_cas(Q, S), sort(Hs, Hs1), P = preuve(Id, Vs, Rg, S, Js, Hs1).
appliquer_mutation(Alt, _-K-_-_-_, P0, K, P, Signal) :-
    muter(Alt, P0, P), ( P == P0 -> Signal = sans_effet ; true ).

% le K du cas, mêmes faits, même version (essai_0_4(Nom, Mode)), mais sans ses entrées lexique_partiel(L) : seul K:lexique_partiel/1 diffère
k_sans_lexique_partiel(Cas, M) :-
    cas04(Cas, _, _, KNom, Mode, _, _, _, _, _, _),
    atomic_list_concat([k04_sans_lexique, KNom, Mode], '_', M),
    (   current_module(M) -> true
    ;   faits_de(KNom, Fs0), separer_lexique(Fs0, _, Fs), construire_k(M, KNom, Mode, Fs)
    ).

% x = e1, y = e2 (cas_0_4.pl, en-tête, point 4)
sigma_du_cas(requete(_, F), S) :-
    findall(N, sous_var(F, N), Ns0), sort(Ns0, Ns), include([N]>>memberchk(N, [x, y]), Ns, Ns1),
    maplist([N, v(N)-E]>>( N == x -> E = e1 ; E = e2 ), Ns1, S).
sous_var(T, N) :- T = v(N), !.
sous_var(T, N) :- compound(T), T =.. [_|As], member(A, As), sous_var(A, N).

muter(et(As), P0, P) :- !, foldl([A, P1, P2]>>muter(A, P1, P2), As, P0, P).
muter(retirer_hypothese(Nat), preuve(I, V, R, S, Js, Hs), preuve(I, V, R, S, Js, Hs1)) :-
    selectchk(hyp(Nat, _), Hs, Hs1), !.
muter(changer_nature(N1, N2), preuve(I, V, R, S, Js, Hs), preuve(I, V, R, S, Js, Hs2)) :-
    selectchk(hyp(N1, C), Hs, Hs1), !, sort([hyp(N2, C)|Hs1], Hs2).
muter(changer_provenance(P1, P2), preuve(I, V, R, S, Js, Hs), preuve(I, V, R, S, Js, Hs2)) :-
    selectchk(hyp(N, connaissance(F, P1, C)), Hs, Hs1), !, sort([hyp(N, connaissance(F, P2, C))|Hs1], Hs2).
muter(changer_conditions(C1, C2), preuve(I, V, R, S, Js, Hs), preuve(I, V, R, S, Js, Hs2)) :-
    selectchk(hyp(N, connaissance(F, P, C1)), Hs, Hs1), !, sort([hyp(N, connaissance(F, P, C2))|Hs1], Hs2).
muter(ajouter_hypothese(H), preuve(I, V, R, S, Js, Hs), preuve(I, V, R, S, Js, Hs1)) :- !, sort([H|Hs], Hs1).
muter(remplacer_hypothese(H), preuve(I, V, R, S, Js, Hs), preuve(I, V, R, S, Js, Hs2)) :-
    H = hyp(_, Cont), functor(Cont, Fn, Ar), functor(Modele, Fn, Ar),
    selectchk(hyp(_, Modele), Hs, Hs1), !, sort([H|Hs1], Hs2).
muter(remplacer_lien(L), preuve(I, V, R, S, Js, Hs), preuve(I, V, R, S, Js2, Hs)) :-
    select(j(C, A, appui(X, E, Pa, L0)), Js, j(C, A, appui(X, E, Pa, L)), Js2), lien_de_sens(L0), !.
muter(changer_langues(L1, L2), preuve(I, V, R, S, Js, Hs), preuve(I, V2, R, S, Js, Hs)) :-
    memberchk(L1, V), !, substituer(V, L1, L2, V2).
muter(_, P, P).       % une altération qui ne s'applique pas : signalée « sans effet », jamais acceptée en silence
substituer([], _, _, []).
substituer([X|Xs], A, B, [Y|Ys]) :- ( X == A -> Y = B ; Y = X ), substituer(Xs, A, B, Ys).
lien_de_sens(couverture(_, _, _)). lien_de_sens(chemin(_, _)).

% =================================================================================================================
% Contre-épreuve du harnais : des preuves écrites à la main d'après le contrat (§ 3.2, § 4) pour les cas que les
% mutations altèrent, et vérification que chaque altération s'applique (« sans effet » = défaut du banc, pas du moteur)
% =================================================================================================================

preuve_manuelle(Cas, preuve(q, Vs, figuration, [v(x)-e1], [j([], type(v(x), T), appui(e1, e1, p_1, Lien))], Hs)) :-
    manuelle(Cas, T, Lien, Hs),
    cas04(Cas, _, _, KNom, Mode, LT, LQ, Faits, Q, _, _),
    k_module(KNom, Mode, K), graphe_de(LT, Faits, G), Q = requete(q, _),
    versions_de(K, G, LT, LQ, Vs).
connaiss(Fait, L, hyp(connaissance_non_attestee, connaissance(Fait, prov(essai), conditions(L, essai)))).
manuelle(c01_lionne_exhaustive, feline, couverture(lioness, c_lionne, [[c_lionne, c_lion, c_felin]]), []).
manuelle(c02_tigresse_inventaire_ouvert, feline, couverture(tigress, c_tigresse, [[c_tigresse, c_felin]]),
         [hyp(inventaire_non_exhaustif, sens_inventorie(e1, tigress))]).
manuelle(c03_panthere_exhaustivite_proposee, feline, couverture(panther, c_panthere, [[c_panthere, c_felin]]), [H]) :-
    connaiss(exhaustif(sens(en, n, panther)), en, H).
manuelle(c04_lion_anglais_polyseme, feline, chemin(lion, [c_lion, c_felin]), [hyp(lecture_sens, sens_suppose(e1, lion, feline))]).
manuelle(c05_lion_francais_complet, felin, couverture(lion, c_lion, [[c_lion, c_felin]]), Hs) :-
    connaiss(sens(fr, n, lion, c_lion), fr, H), Hs = [H, hyp(inventaire_non_exhaustif, sens_inventorie(e1, lion))].
manuelle(c14_dragon_sens_atteste, monstre, chemin(dragon, [c_dragon_monstre, c_monstre]), [hyp(lecture_sens, sens_suppose(e1, dragon, monstre))]).
manuelle(c15_dragon_sens_propose, soldat, chemin(dragon, [c_dragon_soldat, c_soldat]), [H, hyp(lecture_sens, sens_suppose(e1, dragon, soldat))]) :-
    connaiss(sens(fr, n, dragon, c_dragon_soldat), fr, H).
manuelle(c17_agneau_negation_incertaine, agnelet, couverture(agnelet, c_agnelet, [[c_agnelet]]),
         [hyp(lecture_sens, negation_autre_sens(fr, type(e1, agnelet)))]).
manuelle(c19_basilic_pas_propose_au_milieu, monster,
         couverture(basilisk, c_basilic, [[c_basilic, c_reptile_fabuleux, c_dragon_monstre, c_monstre]]), [H]) :-
    connaiss(inclus(c_reptile_fabuleux, c_dragon_monstre), toutes, H).
manuelle(c21_griffon_pas_conteste, monster, couverture(griffin, c_griffon, [[c_griffon, c_monstre]]),
         [hyp(connaissance_contestee, connaissance(inclus(c_griffon, c_monstre), prov(essai, [j_essai_1, j_essai_2]), conditions(toutes, essai)))]).
manuelle(c23_negation_incertaine_touche_positif, wyvern, couverture(wyvern, c_wyvern, [[c_wyvern]]),
         [hyp(connaissance_non_attestee, negation_non_etablie(en, type(e1, wyvern), [inclus(c_wyvern, c_dragon_monstre)]))]).
% les cas de l'audit de sûreté (corrections 7 et 9) : la preuve correcte, d'après le contrat (§ 3.2, § 3.3, point 9)
manuelle(aud7_a1_negation_sens_propose, lioness, couverture(lioness, c_lionne, [[c_lionne]]),
         [hyp(connaissance_non_attestee, negation_non_etablie(en, type(e1, lioness), [sens(en,n,beast,c_lionne)]))]).
manuelle(aud7_a2_negation_sens_conteste, lioness, couverture(lioness, c_lionne, [[c_lionne]]),
         [hyp(connaissance_contestee, negation_non_etablie(en, type(e1, lioness), [sens(en,n,beast,c_felin)]))]).
manuelle(aud9_bat_seul_retenu, bat, couverture(bat, mot(fr, bat), [[mot(fr, bat)]]),
         [hyp(inventaire_non_exhaustif, sens_inventorie(e1, bat))]).
manuelle(aud9_un_bat_pas_de_bat_retenu, bat, couverture(bat, mot(fr, bat), [[mot(fr, bat)]]),
         [hyp(inventaire_non_exhaustif, sens_inventorie(e1, bat)), hyp(lecture_sens, negation_autre_sens(fr, type(e1, bat)))]).
% point 10 : bat retenu garde son sens attesté c_chauve_souris : le lien est une couverture par ce sens, avec sens_inventorie
manuelle(aud10_bat_sens_atteste_appui, mammifere, couverture(bat, c_chauve_souris, [[c_chauve_souris, c_mammifere]]),
         [hyp(inventaire_non_exhaustif, sens_inventorie(e1, bat))]).
manuelle(aud10_bat_sens_atteste_meme_noeud, bat, couverture(bat, c_chauve_souris, [[c_chauve_souris]]),
         [hyp(inventaire_non_exhaustif, sens_inventorie(e1, bat))]).
manuelle(aud10_un_bat_pas_de_bat_sens_atteste, bat, couverture(bat, c_chauve_souris, [[c_chauve_souris]]),
         [hyp(inventaire_non_exhaustif, sens_inventorie(e1, bat)), hyp(lecture_sens, negation_autre_sens(fr, type(e1, bat)))]).
% point 13 : un mot sans sens/4 sous lexique_partiel(L) prend le repli mot(L, W) NON exhaustif : couverture, sens_inventorie ;
% la négation d'un tel mot, possible par lecture, ajoute negation_autre_sens ; sans lexique_partiel : D20, aucune hypothèse
manuelle(p13_lion_seul_lexique_partiel_en, lion, couverture(lion, mot(en, lion), [[mot(en, lion)]]),
         [hyp(inventaire_non_exhaustif, sens_inventorie(e1, lion))]).
manuelle(p13_lion_pas_de_lion_lexique_partiel_en, lion, couverture(lion, mot(en, lion), [[mot(en, lion)]]),
         [hyp(inventaire_non_exhaustif, sens_inventorie(e1, lion)), hyp(lecture_sens, negation_autre_sens(en, type(e1, lion)))]).
manuelle(p13_lexique_partiel_fr_texte_francais_seul, lion, couverture(lion, mot(fr, lion), [[mot(fr, lion)]]),
         [hyp(inventaire_non_exhaustif, sens_inventorie(e1, lion))]).
manuelle(p13_lion_seul_sans_lexique_partiel, lion, couverture(lion, mot(en, lion), [[mot(en, lion)]]), []).
manuelle(aud9_bat_seul_sans_retenu, bat, couverture(bat, mot(fr, bat), [[mot(fr, bat)]]), []).
manuelle(c28_chat_couverture, feline, couverture(cat, c_chat, [[c_chat, c_felin], [c_felin]]), []).
manuelle(c31_lexicalisation_proposee_cote_requete, lion, couverture(lioness, c_lionne, [[c_lionne, c_lion]]), [H]) :-
    connaiss(sens(fr, n, lion, c_lion), fr, H).

% les altérations qui changent K (la preuve reste celle du cas)
altere_le_k(verifier_avec_mode(_)).
altere_le_k(verifier_sans_lexique_partiel).

% chaque mutation dont le cas a une preuve manuelle s'applique, change la preuve (ou le K)
problemes_application(m(Id, Cas, Alt, _), Pbs) :-
    (   preuve_manuelle(Cas, P0)
    ->  preparer(Cas, K0, G, Q, LT, LQ, _),
        catch(( appliquer_mutation(Alt, Cas-K0-G-Q-(LT-LQ), P0, K, P, Sig),
                (   Sig == sans_effet -> Pbs = [mutation(Id, sans_effet)]
                ;   \+ altere_le_k(Alt), P == P0 -> Pbs = [mutation(Id, preuve_inchangee)]
                ;   altere_le_k(Alt), K == K0 -> Pbs = [mutation(Id, k_inchange)]
                ;   Pbs = []
                ) ),
              E, Pbs = [mutation(Id, exception(E))])
    ;   Alt = forger_preuve(_, _) -> Pbs = []
    ;   Pbs = [mutation(Id, pas_de_preuve_manuelle(Cas))]
    ).
