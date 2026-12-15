:- encoding(utf8).
/*  NOYAU 0.4, TRANCHE 2 : individus et noms propres, côté MOTEUR (satisfaction.pl, codage.pl, inclusion.pl, sortie_noyau.pl) et côté K
    (compiler.pl, connaissances_k.pl, valider.pl, commun_k.pl, adaptateur_historique.pl). Les attendus viennent de docs/NOYAU_0_4.md, § 6 (le cœur : chaînes
    R1 et R2, « par la clé », monde ouvert), § 8 « Tranche 2 », § 1 (la primitive remplacée), § 2 (INC-5, INC-6), et des décisions de la propriétaire (06/12) :
    « les alias s'appliquent aux identifiants individuels seulement ; un individu nommé ne ferme pas le domaine. Le monde reste ouvert par défaut. Une fermeture
    doit reposer sur une information explicite et suffisante, conformément à D1. » Les cas sont ceux de donnees_noyau04/cas_0_4.pl (t2_01 à t2_08), jamais modifiés.

    Ce que ce fichier vérifie :
      cas_t2              les huit cas du contrat : statut et hypothèses attendus, hypothèses triées, résultat déterministe
      p6_p7               P6 : un lien par la clé ou par une chaîne non close ne va jamais sans designation_supposee ; P7 : une désignation close (R1) n'est sans
                          hypothèse que sous exhaustif(designe(LT, C)) certain
      sans_individus      un K sans individu : aucune conclusion par nom n'est sans hypothèse (E8, Q2)
      adaptateur          sans l'option : aucun individu ; avec individus(convention_cle) : la convention de 0.3, par postulat
      compilateur         designe_k tiré de individu/3 pour chaque langue ; alias_k et distincts_k sur identifiants, sans filtre par clé ambiguë ; fondements
      valider             INV-K1 (un fondement par fait), INV-C3 (designe_k), INV-K5 (aucun alias certain entre deux individus certainement distincts)
      k_charge            l'interface de K chargé (designe/3, alias/2, distincts/3, fondement/2) et un calcul du noyau dessus
      inclusion           K⁺ : `$cle:C` désigne exhaustivement `$ind:C`
      codage              l'index des noms par candidats (clés Kq d'un individu relié par alias)
      arbitrage           A, B, C, D, F, L, M (arbitrage de la tranche 2, 14/12) ; exhaustivite_designation : D, E (INV-K4 étendu, INV-X1, INV-X2)  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module('donnees_noyau04/t_harnais').
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/inclusion', []).
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module('../../oedipamaas/k/compiler', []).
:- use_module('../../oedipamaas/k/valider', []).
:- use_module('../../oedipamaas/k/connaissances_k', []).
:- use_module('../../oedipamaas/k/adaptateur_historique', []).
:- use_module('../../oedipamaas/k/commun_k', [controler_interface/3]).
:- use_module(connaissances_essai, []).

cas_t2([ t2_01_jesus_christ, t2_02_jesus_christ_alias_propose, t2_03_jesus_monde_ouvert, t2_04_pierre_plusieurs_individus,
         t2_05_cle_sans_individu, t2_06_david_goliath_distincts, t2_07_david_goliath_meme_refute, t2_08_abel_cain_meme_non_refute ]).
cas_t2_id(Id) :- cas_t2(Ids), member(Id, Ids).

% --- les liens et les hypothèses d'une preuve ------------------------------------------------------------------------------------------
liens_de_nom(preuve(_, _, _, _, Js, _), Ls) :- findall(L, ( member(j(_, nom(_, _), appui(_, _, _, L)), Js) ), Ls).
supposees(preuve(_, _, _, _, _, Hs), Ss) :- findall(C, member(hyp(designation, designation_supposee(_, C, _)), Hs), Ss).

% un K de test sans aucun individu : sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1, cle_de_nom/2 ; ni designe/3, ni alias/2, ni distincts/3
:- dynamic t2_vide:sens/4, t2_vide:concept/1, t2_vide:sous/2, t2_vide:inclus/2, t2_vide:exhaustif/1, t2_vide:fondement/2.
k_vide(t2_vide) :-
    (   current_predicate(t2_vide:cle_de_nom/2) -> true
    ;   assertz(t2_vide:perimetre(essai)), assertz(t2_vide:version('t2 sans individu')),
        assertz((t2_vide:cle_de_nom(N, C) :- upcase_atom(N, C)))
    ).

graphe_noms(LT, Noms, G) :-
    findall(F, ( nth1(I, Noms, N), I2 is 2 * I - 1, I3 is 2 * I,
                 atom_concat(e, I, E), atom_concat(n, I, Nid), atom_concat(p_, I2, P1), atom_concat(p_, I3, P2),
                 ( F = entite(E, homme, P1) ; F = nom(Nid, E, N, P2) ) ), Fs),
    t_harnais:graphe_de(LT, Fs, G).

% une assertion de nom, en une requête : le résultat
conclusion_nom(K, LT, LQ, Nom, Cle, Statut, Preuves) :-
    graphe_noms(LT, [Nom], G),
    satisfaction:satisfaire(K, G, requete(q, nom(v(x), [Cle])), [langue_requete(LQ)], resultat(Statut, Els, complet)),
    t_harnais:preuves_de(Els, Preuves).

:- begin_tests(cas_t2).

test(le_cas_donne_le_statut_et_les_hypotheses_du_contrat, [forall(cas_t2_id(Id))]) :-
    t_harnais:problemes_cas_optimise(Id, Pbs), Pbs == [].
test(les_hypotheses_sont_triees_sans_doublon_et_de_nature_admise, [forall(cas_t2_id(Id))]) :-
    t_harnais:problemes_cas_tri(Id, Pbs), Pbs == [].
test(le_resultat_est_deterministe_d_un_appel_a_l_autre, [forall(cas_t2_id(Id))]) :-
    t_harnais:preparer(Id, K, G, Q, _, LQ, _),
    satisfaction:oublier_tables, t_harnais:appeler_optimise(K, G, Q, LQ, R1),
    t_harnais:appeler_optimise(K, G, Q, LQ, R2),                   % avec les tables de session
    satisfaction:oublier_tables, t_harnais:appeler_optimise(K, G, Q, LQ, R3),
    R1 == R2, R2 == R3.
% § 6 : la chaîne canonique, et les trois formes de lien
test(r1_le_lien_est_une_designation_avec_ses_chaines) :-
    t_harnais:preparer(t2_01_jesus_christ, K, G, Q, _, LQ, _),
    t_harnais:appeler_optimise(K, G, Q, LQ, resultat(etablie, [P], complet)),
    liens_de_nom(P, [designation('JESUS', i_jesus, [[i_jesus, i_christ]])]).
test(r2_plusieurs_individus_le_lien_est_une_chaine_et_la_designation_est_supposee) :-
    t_harnais:preparer(t2_04_pierre_plusieurs_individus, K, G, Q, _, LQ, _),
    t_harnais:appeler_optimise(K, G, Q, LQ, resultat(etablie_sous_hypotheses, [P], complet)),
    liens_de_nom(P, [designation_chaine('PIERRE', [i_pierre_apotre])]), supposees(P, ['PIERRE']).
test(par_la_cle_le_lien_est_toujours_accompagne_de_designation_supposee) :-
    t_harnais:preparer(t2_05_cle_sans_individu, K, G, Q, _, LQ, _),
    t_harnais:appeler_optimise(K, G, Q, LQ, resultat(etablie_sous_hypotheses, [P], complet)),
    liens_de_nom(P, [designation_par_cle('TOBIE')]), supposees(P, ['TOBIE']).
% § 6 : la distinction documentaire certaine réfute meme ; elle donne (1,1) ; sa justification
test(la_distinction_documentaire_est_la_contrainte_de_la_preuve) :-
    t_harnais:preparer(t2_06_david_goliath_distincts, K, G, Q, _, LQ, _),
    t_harnais:appeler_optimise(K, G, Q, LQ, resultat(etablie, [preuve(_, _, _, _, Js, [])], complet)),
    % REQUALIFIÉ (B1, 14/12 : docs/NOYAU_0_4.md § 4 et § 6, forme documentaire(I1, I2, Src, Cles1, Cles2)). ANCIEN ATTENDU : contrainte(documentaire(i_david, i_goliath, bible)) (trois arguments).
    % Cles1 et Cles2 : les clés des noms admissibles de chaque classe (David : « DAVID » ; Goliath : « GOLIATH »), tirées du contrat.
    memberchk(j(_, distincts(v(x), v(y)), contrainte(documentaire(i_david, i_goliath, bible, ['DAVID'], ['GOLIATH']))), Js).

% P6 et P7 sur tous les cas : aucune clé égale ne vaut identité, le monde reste ouvert
test(p6_p7_un_lien_non_clos_va_avec_une_hypothese_de_designation, [forall(cas_t2_id(Id))]) :-
    t_harnais:preparer(Id, K, G, Q, LT, LQ, _),
    t_harnais:appeler_optimise(K, G, Q, LQ, resultat(_, Els, _)),
    t_harnais:preuves_de(Els, Ps),
    forall(( member(P, Ps), liens_de_nom(P, Ls), member(L, Ls) ),
           (   L = designation_par_cle(C) -> supposees(P, Ss), memberchk(C, Ss)
           ;   L = designation_chaine(C, _) -> supposees(P, Ss), memberchk(C, Ss)
           ;   L = designation(C, _, _) -> ( supposees(P, Ss), memberchk(C, Ss) ; K:exhaustif(designe(LT, C)) )
           )).

:- end_tests(cas_t2).

% --- un K sans individu : aucune conclusion par nom n'est sans hypothèse (E8, Q2) ----------------------------------------------------------
:- begin_tests(sans_individus).

test(un_nom_sans_individu_ne_conclut_que_sous_hypotheses) :-
    k_vide(K), conclusion_nom(K, fr, fr, tobie, 'TOBIE', Statut, Ps),
    Statut == etablie_sous_hypotheses, Ps = [P], liens_de_nom(P, [designation_par_cle('TOBIE')]), supposees(P, ['TOBIE']).
test(deux_noms_distincts_sans_individu_ne_refutent_pas_meme) :-
    k_vide(K), graphe_noms(en, [abel, cain], G),
    satisfaction:satisfaire(K, G, requete(q, et([nom(v(x), ['ABEL']), nom(v(y), ['CAIN']), meme(v(x), v(y))])), [langue_requete(en)], resultat(S, _, _)),
    S \== ecartee.
test(distincts_sans_individu_n_est_jamais_etabli_sans_hypothese) :-
    k_vide(K), graphe_noms(en, [abel, cain], G),
    satisfaction:satisfaire(K, G, requete(q, et([nom(v(x), ['ABEL']), nom(v(y), ['CAIN']), distincts(v(x), v(y))])), [langue_requete(en)], resultat(S, Els, _)),
    S == etablie_sous_hypotheses, t_harnais:preuves_de(Els, Ps), Ps \== [],
    forall(member(P, Ps), ( P = preuve(_, _, _, _, _, Hs), Hs \== [] )).

:- end_tests(sans_individus).

% --- l'adaptateur historique (NOYAU_0_4.md, § 8 : aucun individu ; option individus(convention_cle) pour la comparaison avec 0.3 seulement) ---------
:- begin_tests(adaptateur).

k_adapte(Os, K) :- adaptateur_historique:adapter(connaissances_essai, [langue(fr)|Os], K).

test(sans_l_option_aucun_individu_et_la_conclusion_par_nom_est_sous_hypotheses) :-
    k_adapte([], K),
    \+ K:designe(_, 'TOBIE', _), \+ K:alias(_, _), \+ K:distincts(_, _, _), \+ K:exhaustif(designe(_, _)),
    conclusion_nom(K, fr, fr, tobie, 'TOBIE', Statut, _), Statut == etablie_sous_hypotheses.
test(avec_la_convention_la_cle_est_l_individu_et_la_designation_est_close_par_postulat) :-
    k_adapte([individus(convention_cle)], K),
    K:designe(fr, 'TOBIE', I), I == cle('TOBIE'), K:exhaustif(designe(fr, 'TOBIE')),
    K:fondement(designe(fr, 'TOBIE', cle('TOBIE')), postulat('convention:cle_individu', _)),
    K:fondement(exhaustif(designe(fr, 'TOBIE')), postulat('convention:cle_individu', _)),
    conclusion_nom(K, fr, fr, tobie, 'TOBIE', Statut, [P]),
    Statut == etablie, liens_de_nom(P, [designation('TOBIE', cle('TOBIE'), [[cle('TOBIE')]])]).
test(avec_la_convention_les_alias_et_distinctions_de_k03_sont_relevees_sur_les_individus) :-
    k_adapte([individus(convention_cle)], K),
    K:alias(cle('JEROME'), cle('GIROLAMO')),
    K:distincts(cle('DAVID'), cle('GOLIATH'), 'source de test'),
    K:fondement(alias(cle('JEROME'), cle('GIROLAMO')), attestee(_)),
    conclusion_nom(K, fr, fr, jerome, 'GIROLAMO', Statut, _), Statut == etablie.
test(l_interface_de_l_adaptateur_tient_avec_la_convention) :-
    k_adapte([individus(convention_cle)], K),
    controler_interface(K, [fr-n-lion], Vs), Vs == [].
test(l_option_est_connue_et_la_version_la_porte, [nondet]) :-
    k_adapte([individus(convention_cle)], K), K:version(V), sub_atom(V, _, _, _, 'individus(convention_cle)').
test(une_option_inconnue_est_refusee) :-
    catch(adaptateur_historique:adapter(connaissances_essai, [langue(fr), individus(autre)], _), error(domain_error(option_de_l_adaptateur, _), _), true).

% INV-K5 sur l'interface (commun_k:controler_interface/3) : un K03 dont un alias et une distinction portent sur les mêmes clés, adapté avec la convention de clé
:- dynamic t2_k03_incoherent:sens/3, t2_k03_incoherent:sous/2, t2_k03_incoherent:inclus/2, t2_k03_incoherent:alias/2, t2_k03_incoherent:distincts_documentes/3.
k03_incoherent :-
    (   current_predicate(t2_k03_incoherent:cle_de_nom/2) -> true
    ;   assertz(t2_k03_incoherent:version('t2 incoherent')), assertz((t2_k03_incoherent:cle_de_nom(N, C) :- upcase_atom(N, C))),
        assertz(t2_k03_incoherent:alias('A', 'B')), assertz(t2_k03_incoherent:alias('B', 'C')),
        assertz(t2_k03_incoherent:distincts_documentes('A', 'C', 'source'))
    ).
test(inv_k5_un_alias_certain_entre_deux_individus_certainement_distincts_est_une_violation) :-
    k03_incoherent,
    adaptateur_historique:adapter(t2_k03_incoherent, [langue(fr), individus(convention_cle)], K),
    controler_interface(K, [], Vs),
    memberchk(violation('INV-K5', primaire, distincts(cle('A'), cle('C'), source), _), Vs).
test(inv_k5_sans_l_option_le_k_adapte_n_a_rien_a_controler) :-
    k03_incoherent,
    adaptateur_historique:adapter(t2_k03_incoherent, [langue(fr)], K),
    controler_interface(K, [], Vs), \+ memberchk(violation('INV-K5', _, _, _), Vs).

:- end_tests(adaptateur).

% --- le compilateur de K (NOYAU_0_4.md, § 1 et § 6) ---------------------------------------------------------------------------------------------
cfg_t2([k_nomme(k_essai, [], [attestee], [], iconographie, attestees_seules), config(pivot, wordnet30), config(perimetre_restreint, false)]).
termes_t2([ individu(i_jesus, 'redaction:essai', ['Jésus']), individu(i_christ, 'redaction:essai', ['Christ']), individu(i_pierre, 'redaction:essai', ['Pierre']),
            individu(i_paris_a, 'redaction:essai', ['Paris']), individu(i_paris_b, 'redaction:essai', ['Pâris']),
            relation_individus_k(b1, alias, i_jesus, i_christ, 'redaction:essai'),
            relation_individus_k(b2, distinction, i_jesus, i_pierre, 'redaction:essai'),
            relation_individus_k(b3, alias, i_paris_a, i_paris_b, 'redaction:essai'),
            relation(r1, alias, [i_jesus, i_christ], lecture, ressource_externe, prov(f1, bloc(b1), x)),
            relation(r2, distinction, [i_jesus, i_pierre], lecture, ressource_externe, prov(f1, bloc(b2), y)),
            relation(r3, alias, [i_paris_a, i_paris_b], lecture, ressource_externe, prov(f1, bloc(b3), z)),
            qualification(r1, attestee, normal, [j1], []), qualification(r2, attestee, normal, [j2], []), qualification(r3, attestee, normal, [j3], []),
            jugement(j1, r1, attestee, personne(rel), lecture, p, v, d, ju, []), jugement(j2, r2, attestee, personne(rel), lecture, p, v, d, ju, []),
            jugement(j3, r3, attestee, personne(rel), lecture, p, v, d, ju, []),
            fichier(f1, a, b, c, d) ]).
compile_t2(Termes, Compile) :- cfg_t2(C), compiler:compiler(C, Termes, Compile).
violations_t2(Termes, Compile, Vs) :- append(Termes, Compile, Tous), valider:verifier_c3_termes_lus(Tous, Vs).
violation_de(Vs, Regle) :- member(violation(Regle, _, _, _), Vs).

:- begin_tests(compilateur).

test(designe_est_tire_de_individu_pour_chaque_langue_du_k) :-
    termes_t2(T), compile_t2(T, K), protocole:langues(Ls),
    forall(member(L, Ls), memberchk(designe_k(L, 'JESUS', i_jesus, 'redaction:essai'), K)),
    findall(L, member(designe_k(L, 'CHRIST', i_christ, _), K), Ls1), msort(Ls1, Ls2), msort(Ls, Ls2).
test(chaque_designe_a_un_fondement_attestee_citant_l_individu) :-
    termes_t2(T), compile_t2(T, K),
    forall(member(designe_k(L, C, I, _), K),
           ( findall(F, member(fondement_k(designe(L, C, I), F), K), [attestee(prov_k([individu(I)], []))]) )).
test(alias_et_distincts_portent_sur_des_identifiants_avec_leur_fondement) :-
    termes_t2(T), compile_t2(T, K),
    memberchk(alias_k(i_jesus, i_christ, _, r1, _), K), memberchk(distincts_k(i_jesus, i_pierre, _, r2, _), K),
    findall(F, member(fondement_k(alias(i_jesus, i_christ), F), K), [attestee(prov_k([rel(r1)], [j1]))]),
    findall(F, member(fondement_k(distincts(i_jesus, i_pierre, 'redaction:essai'), F), K), [attestee(prov_k([rel(r2)], [j2]))]).
test(un_alias_entre_deux_individus_de_meme_cle_est_emis_la_cle_ambigue_n_est_qu_un_rapport) :-
    termes_t2(T), compile_t2(T, K),
    memberchk(alias_k(i_paris_a, i_paris_b, _, r3, _), K),
    memberchk(cle_ambigue_k('PARIS', [i_paris_a, i_paris_b], Causes), K), memberchk(individus_de_k, Causes).
test(le_k_compile_ne_viole_aucun_invariant) :-
    termes_t2(T), compile_t2(T, K), violations_t2(T, K, Vs), Vs == [].
test(designe_k_est_un_foncteur_compile) :-
    compiler:foncteurs_compiles(Fs), memberchk(designe_k/4, Fs).
test(le_resultat_de_la_compilation_est_deterministe) :-
    termes_t2(T), compile_t2(T, K1), compile_t2(T, K2), K1 == K2.
test(sans_individu_aucun_fait_de_tranche_2) :-
    cfg_t2(C), compiler:compiler(C, [], K),
    \+ ( member(F, K), functor(F, N, _), memberchk(N, [designe_k, alias_k, distincts_k, individu_k, cle_ambigue_k]) ).
% une relation non attestée n'est pas compilée (comme en tranche 1) : jamais perdue, comptée
test(un_alias_non_atteste_n_est_pas_compile, [nondet]) :-
    termes_t2(T0), select(qualification(r1, attestee, normal, [j1], []), T0, T1),
    compile_t2([qualification(r1, proposee, normal, [], [])|T1], K), \+ memberchk(alias_k(i_jesus, i_christ, _, _, _), K).

:- end_tests(compilateur).

% --- le validateur : INV-K1, INV-C3 (designe_k), INV-K5 ----------------------------------------------------------------------------------------
:- begin_tests(valider).

test(inv_k5_un_distincts_certain_entre_deux_identifiants_relies_par_alias_certains_est_refuse) :-
    termes_t2(T0), compile_t2(T0, K0),
    fait_distincts(i_jesus, i_christ, FaitD, FondD),            % jesus et christ sont alias (r1) : distincts les contredit
    T = T0, K = [FaitD, FondD|K0],
    violations_t2(T, K, Vs), violation_de(Vs, 'INV-K5').
test(inv_k5_la_chaine_d_alias_compte) :-
    termes_t2(T0), compile_t2(T0, K0),
    fait_alias(i_christ, i_pierre, FaitA, FondA),               % jesus ~ christ ~ pierre ; jesus distinct de pierre (r2) : INV-K5
    violations_t2(T0, [FaitA, FondA|K0], Vs), violation_de(Vs, 'INV-K5').
test(inv_k5_un_alias_hypothetique_n_est_pas_un_alias_certain) :-
    termes_t2(T0), compile_t2(T0, K0),
    fait_distincts(i_jesus, i_christ, FaitD, FondD),
    exclude([F]>>( F = fondement_k(alias(i_jesus, i_christ), _) ), K0, K1),
    K = [fondement_k(alias(i_jesus, i_christ), hypothese(connaissance_non_attestee, prov_k([rel(r1)], []), conditions(toutes, iconographie))), FaitD, FondD|K1],
    violations_t2(T0, K, Vs), \+ violation_de(Vs, 'INV-K5').
test(inv_k1_un_designe_sans_fondement_est_refuse) :-
    termes_t2(T0), compile_t2(T0, K0),
    exclude([F]>>( F = fondement_k(designe(fr, 'JESUS', i_jesus), _) ), K0, K),
    violations_t2(T0, K, Vs), violation_de(Vs, 'INV-K1').
test(inv_k1_un_fondement_de_designe_sans_fait_est_refuse) :-
    termes_t2(T0), compile_t2(T0, K0),
    violations_t2(T0, [fondement_k(designe(fr, 'JESUS', i_inconnu), attestee(prov_k([individu(i_inconnu)], [])))|K0], Vs), violation_de(Vs, 'INV-K1').
test(inv_c3_un_designe_d_un_individu_non_declare_est_refuse) :-
    termes_t2(T0), compile_t2(T0, K0),
    violations_t2(T0, [designe_k(fr, 'X', i_inconnu, s), fondement_k(designe(fr, 'X', i_inconnu), attestee(prov_k([individu(i_inconnu)], [])))|K0], Vs),
    violation_de(Vs, 'INV-C3').
test(inv_c3_un_designe_d_une_cle_que_l_individu_ne_porte_pas_est_refuse) :-
    termes_t2(T0), compile_t2(T0, K0),
    violations_t2(T0, [designe_k(fr, 'AUTRE', i_jesus, s), fondement_k(designe(fr, 'AUTRE', i_jesus), attestee(prov_k([individu(i_jesus)], [])))|K0], Vs),
    violation_de(Vs, 'INV-C3').
test(inv_c3_un_alias_sur_d_autres_identifiants_que_sa_relation_est_refuse, [nondet]) :-
    termes_t2(T0), compile_t2(T0, K0),
    violations_t2(T0, [alias_k(i_jesus, i_pierre, 'redaction:essai', r1, prov(f1, bloc(b1), x)),
                       fondement_k(alias(i_jesus, i_pierre), attestee(prov_k([rel(r1)], [j1])))|K0], Vs),
    violation_de(Vs, 'INV-C3').

fait_distincts(I1, I2, distincts_k(I1, I2, 'redaction:essai', r2, prov(f1, bloc(b2), y)),
               fondement_k(distincts(I1, I2, 'redaction:essai'), attestee(prov_k([rel(r2)], [j2])))).
fait_alias(I1, I2, alias_k(I1, I2, 'redaction:essai', r1, prov(f1, bloc(b1), x)),
           fondement_k(alias(I1, I2), attestee(prov_k([rel(r1)], [j1])))).

:- end_tests(valider).

% --- K chargé : l'interface et un calcul du noyau dessus ------------------------------------------------------------------------------------
% K chargé sans passer par le disque : les faits compilés sont posés par le chargeur lui-même (connaissances_k:poser/1) ; l'état est vidé après
vider_k :-
    forall(member(P, [ n_sens(_, _, _, _), n_concept(_), n_exh(_, _, _), n_fond(_, _), n_inclus(_, _, _, _), n_designe(_, _, _), n_alias(_, _), n_distincts(_, _, _),
                       n_sans_appui(_, _, _, _, _, _), n_qualif(_, _, _), n_hdoc(_, _), n_dist_ind(_, _, _, _, _), n_ambigue(_, _, _), n_retenu(_, _, _, _, _),
                       n_lexique_partiel(_), k_perimetre(_), k_version(_), k_mode(_), k_usage(_), k_manifeste(_), dossier_charge(_) ]),
           retractall(connaissances_k:P)).
charger_faits_k(Compile) :-
    vider_k,
    forall(member(F, Compile), connaissances_k:poser(F)),
    assertz(connaissances_k:k_perimetre(iconographie)), assertz(connaissances_k:k_version('t2 essai')), assertz(connaissances_k:k_mode(attestees_seules)),
    assertz(connaissances_k:k_usage(tests)), assertz(connaissances_k:dossier_charge(essai_t2)).

:- begin_tests(k_charge, [setup(( termes_t2(T), compile_t2(T, K), charger_faits_k(K) )), cleanup(vider_k)]).

test(designe_alias_distincts_et_fondement, [nondet]) :-
    connaissances_k:designe(fr, 'JESUS', i_jesus), connaissances_k:designe(en, 'JESUS', i_jesus),
    connaissances_k:alias(i_jesus, i_christ), connaissances_k:distincts(i_jesus, i_pierre, 'redaction:essai'),
    findall(F, connaissances_k:fondement(designe(fr, 'JESUS', i_jesus), F), [attestee(_)]),
    findall(F, connaissances_k:fondement(alias(i_jesus, i_christ), F), [attestee(_)]),
    findall(F, connaissances_k:fondement(distincts(i_jesus, i_pierre, 'redaction:essai'), F), [attestee(_)]).
test(aucune_cle_n_a_d_alias_ni_de_distinction) :-
    \+ connaissances_k:alias('JESUS', _), \+ connaissances_k:distincts('JESUS', _, _), \+ connaissances_k:alias(_, 'CHRIST').
test(aucun_exhaustif_de_designe_n_est_compile) :-
    \+ connaissances_k:exhaustif(designe(_, _)).
test(l_interface_tient_inv_k1_pour_les_faits_de_tranche_2) :-
    controler_interface(connaissances_k, [], Vs), Vs == [].
% sans exhaustif(designe) compilé, la désignation reste supposée : un alias attesté ne suffit pas à fermer le domaine (P7, décision du 06/12)
test(le_noyau_conclut_par_la_chaine_d_alias_mais_sous_designation_supposee) :-
    conclusion_nom(connaissances_k, fr, en, jesus, 'CHRIST', Statut, [P]),
    Statut == etablie_sous_hypotheses, liens_de_nom(P, [designation('JESUS', i_jesus, [[i_jesus, i_christ]])]), supposees(P, ['JESUS']).
% § 6 : seule une distinction documentaire CERTAINE réfute meme ; elle demande des désignations certainement exhaustives, que K compilé ne déclare jamais
test(sans_designation_exhaustive_compilee_la_distinction_de_k_ne_refute_pas_meme) :-
    graphe_noms(fr, [jesus, pierre], G),
    satisfaction:satisfaire(connaissances_k, G, requete(q, et([nom(v(x), ['JESUS']), nom(v(y), ['PIERRE']), meme(v(x), v(y))])), [langue_requete(fr)], resultat(S, _, _)),
    S \== ecartee.

:- end_tests(k_charge).

% --- K⁺ de inclusion.pl : `$cle:C` désigne exhaustivement `$ind:C` (NOYAU_0_4.md, § 8) ---------------------------------------------------------------
:- begin_tests(inclusion).

k_adapte_plus(K) :-
    adaptateur_historique:adapter(connaissances_essai, [langue(fr), exhaustivite(convention_d30), wolf(convention_d30)], K04),
    inclusion:k_etendu(K04, K).

test(k_plus_designe_exhaustivement_l_individu_de_meme_cle) :-
    k_adapte_plus(K),
    K:designe(fr, 'DAVID', I), I == '$ind:DAVID', K:designe(en, C, '$ind:GOLIATH'), C == 'GOLIATH',
    K:exhaustif(designe(fr, 'DAVID')), K:fondement(designe(fr, 'DAVID', '$ind:DAVID'), attestee(prov(inclusion, noeud))),
    K:fondement(exhaustif(designe(fr, 'DAVID')), attestee(prov(inclusion, noeud))),
    \+ K:alias(_, _), \+ K:distincts(_, _, _).
test(un_nom_est_inclus_dans_la_liste_qui_le_contient, [nondet]) :-
    k_adapte_plus(K), inclusion:comparer(K, aucune, requete(a, nom(v(x), ['DAVID'])), requete(b, nom(v(x), ['DAVID', 'GOLIATH'])), [langue_requete(fr)], V),
    V == incluse.
test(deux_cles_differentes_ne_s_impliquent_pas, [nondet]) :-
    k_adapte_plus(K), inclusion:comparer(K, aucune, requete(a, nom(v(x), ['DAVID'])), requete(b, nom(v(x), ['GOLIATH'])), [langue_requete(fr)], V),
    V = incomparables(_, _).
test(un_nom_s_implique_lui_meme_sans_hypothese, [nondet]) :-
    k_adapte_plus(K), inclusion:comparer(K, aucune, requete(a, nom(v(x), ['DAVID'])), requete(b, nom(v(x), ['DAVID'])), [langue_requete(fr)], V),
    V == equivalentes.

:- end_tests(inclusion).

% --- l'index des noms par candidats (codage.pl) --------------------------------------------------------------------------------------------------
:- begin_tests(codage).

% LT : la langue du document (doc(LT, _)), LQ : celle des requêtes (l'argument L de cles_du_graphe/4)
cles_nom(K, LT, LQ, Nom, Cles) :-
    t_harnais:graphe_de(LT, [entite(e1, homme, p_1), nom(n1, e1, Nom, p_2)], G),
    codage:cles_du_graphe(K, LQ, G, Cs), findall(C, member(nom(C), Cs), Cles0), sort(Cles0, Cles).

% t2_01 : Jésus désigne i_jesus, alias i_christ : le nom du graphe a pour clés JESUS (la sienne) et CHRIST (celle d'un individu relié par alias)
test(les_cles_d_un_nom_sont_la_sienne_et_celles_des_individus_relies_par_alias) :-
    t_harnais:k_module(k2, complet, K), cles_nom(K, fr, en, jesus, Cles), Cles == ['CHRIST', 'JESUS'].
test(un_nom_sans_individu_n_a_que_sa_propre_cle) :-
    k_vide(K), cles_nom(K, fr, fr, tobie, Cles), Cles == ['TOBIE'].
test(deux_individus_de_meme_cle_donnent_les_cles_de_tous_les_deux) :-
    t_harnais:k_module(k2, complet, K), cles_nom(K, fr, en, pierre, Cles), Cles == ['PETER', 'PIERRE'].

:- end_tests(codage).

% =====================================================================================================================================================
% L'arbitrage de la tranche 2 (NOYAU_0_4.md, « Arbitrage de la tranche 2 (orchestrateur, 14/12) » et § 6 réécrit) : A (chaque clé), B (la prémisse d'un nom),
% C (INC-5, INC-6), D (la source de exhaustif(designe)), E (INV-K4 étendu), F (INV-K5 à la première utilisation), L (D26), M et formes (témoin, I0).
% Les attendus viennent du texte du contrat (et des cas écrits avant exécution par l'architecte formel), jamais de la sortie du moteur.
% =====================================================================================================================================================

% un K de test écrit à la main : Fs = [d(L, C, I, Fo), x(L, C, Fo), a(A, B, Fo), n(A, B, Src, Fo)] ; Fo : att | prop | post
fo_t2(att, attestee(prov(essai))).
fo_t2(prop, hypothese(connaissance_non_attestee, prov(essai), conditions(toutes, essai))).
fo_t2(post, postulat(p_essai, prov(essai))).
fait_t2(d(L, C, I, _), designe(L, C, I)).
fait_t2(x(L, C, _), exhaustif(designe(L, C))).
fait_t2(a(A, B, _), alias(A, B)).
fait_t2(n(A, B, S, _), distincts(A, B, S)).
fo_de_t2(d(_, _, _, Fo), Fo). fo_de_t2(x(_, _, Fo), Fo). fo_de_t2(a(_, _, Fo), Fo). fo_de_t2(n(_, _, _, Fo), Fo).
k_t2(Nom, Fs, M) :-
    atom_concat(t2arb_, Nom, M),
    (   current_predicate(M:cle_de_nom/2) -> true
    ;   forall(member(N/A, [sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, designe/3, alias/2, distincts/3]), dynamic(M:N/A)),
        assertz(M:perimetre(essai)), assertz(M:version(Nom)), assertz((M:cle_de_nom(X, C) :- upcase_atom(X, C))),
        forall(member(F, Fs), ( fait_t2(F, Fait), fo_de_t2(F, Fo), fo_t2(Fo, Fd), assertz(M:Fait), assertz(M:fondement(Fait, Fd)) ))
    ).
% Jésus et Christ (français), chacun clos, alias attesté ; Barabbas clos
k_jcb(M) :- k_t2(jcb, [d(fr, 'JESUS', i_jesus, att), x(fr, 'JESUS', att), d(fr, 'CHRIST', i_christ, att), x(fr, 'CHRIST', att), a(i_jesus, i_christ, att),
                       d(fr, 'BARABBAS', i_barabbas, att), x(fr, 'BARABBAS', att)], M).
k_jcb_prop(M) :- k_t2(jcb_prop, [d(fr, 'JESUS', i_jesus, att), x(fr, 'JESUS', att), d(fr, 'CHRIST', i_christ, att), x(fr, 'CHRIST', att), a(i_jesus, i_christ, prop),
                                 d(fr, 'BARABBAS', i_barabbas, att), x(fr, 'BARABBAS', att)], M).
k_dg_ouvert(M) :- k_t2(dg_ouvert, [d(en, 'DAVID', i_david, att), d(en, 'GOLIATH', i_goliath, att), n(i_david, i_goliath, bible, att)], M).

resultat_t2(K, LT, LQ, Fs, F, Statut, Preuves) :-
    t_harnais:graphe_de(LT, Fs, G),
    satisfaction:satisfaire(K, G, requete(q, F), [langue_requete(LQ)], resultat(Statut, Els, _)),
    t_harnais:preuves_de(Els, Preuves).
hyps_t2(Ps, Hs) :- findall(H, ( member(preuve(_, _, _, _, _, Hs0), Ps), member(H, Hs0) ), Hs1), sort(Hs1, Hs).

:- begin_tests(arbitrage).

% --- A : une liste de clés est une disjonction, sa négation demande que CHAQUE clé soit touchée -----------------------------------------------------------
test(a_une_clef_non_touchee_laisse_la_liste_intacte_d24) :-
    adaptateur_historique:adapter(connaissances_essai, [langue(fr), individus(convention_cle)], K),
    resultat_t2(K, fr, fr, [entite(e1, homme, p_1), nom(n1, e1, paul, p_2), nom(n2, e1, pierre, p_3), neg(n2)], nom(v(x), ['PIERRE', 'PAUL']), S, Ps),
    S == etablie, hyps_t2(Ps, []).
test(a_la_liste_et_la_disjonction_ont_le_meme_statut_et_les_memes_hypotheses) :-
    adaptateur_historique:adapter(connaissances_essai, [langue(en), individus(convention_cle)], K),
    Fs = [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3), neg(n2)],
    resultat_t2(K, en, en, Fs, nom(v(x), ['DAVID', 'GOLIATH']), S1, P1),
    resultat_t2(K, en, en, Fs, ou([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]), S2, P2),
    S1 == S2, S1 == etablie, hyps_t2(P1, H1), hyps_t2(P2, H2), H1 == H2.
test(a_sans_individu_l_appui_d_une_liste_passe_par_une_cle_et_ses_hypotheses_s_ecrivent_avec_elle, [nondet]) :-
    k_vide(K),
    resultat_t2(K, en, en, [entite(e1, homme, p_1), nom(n1, e1, trois, p_2), neg(n1), nom(n2, e1, deux, p_3)], nom(v(y), ['DEUX', 'TROIS']), S, Ps),
    S == etablie_sous_hypotheses, hyps_t2(Ps, Hs), Hs == [hyp(designation, designation_supposee(n2, 'DEUX', ['DEUX']))].

% --- B : la prémisse d'un appui de nom est l'atome nom(R, [C]) lu dans LT --------------------------------------------------------------------------------
% « Jésus ; pas Christ », K : Jésus = Christ, désignations closes : la prémisse nom(e1, [JESUS]) est niée de façon certaine
test(b_la_premisse_est_niee_certainement_par_un_nom_nie_que_k_dit_le_meme_individu) :-
    k_jcb(K), Fs = [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, christ, p_3), neg(n2)],
    resultat_t2(K, fr, fr, Fs, nom(v(x), ['JESUS', 'BARABBAS']), S1, _), S1 == non_certifiee,
    resultat_t2(K, fr, fr, Fs, ou([nom(v(x), ['JESUS']), nom(v(x), ['BARABBAS'])]), S2, _), S2 == non_certifiee,
    resultat_t2(K, fr, fr, Fs, nom(v(x), ['JESUS']), S3, _), S3 == contradictoire.
test(b_un_alias_seulement_propose_rend_la_premisse_possiblement_niee) :-
    k_jcb_prop(K), Fs = [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, christ, p_3), neg(n2)],
    resultat_t2(K, fr, fr, Fs, nom(v(x), ['JESUS', 'BARABBAS']), S, Ps),
    S == etablie_sous_hypotheses, hyps_t2(Ps, Hs), Hs == [hyp(designation, negation_autre_designation(nom(e1, ['JESUS'])))].
% la même clé sous une autre forme, désignation close : les deux formes désignent le même individu
test(b_la_meme_cle_close_sous_une_autre_forme_nie_certainement_la_premisse) :-
    k_jcb(K),
    resultat_t2(K, fr, fr, [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, 'Jesus', p_3), neg(n2)], nom(v(x), ['JESUS', 'BARABBAS']), S, _),
    S == non_certifiee.

% --- C : INC-5 sur le contenu des hypothèses, même occurrence comprise ; INC-6 par intersection des composantes ---------------------------------------------
test(c_inc5_deux_individus_sans_lien_pour_une_meme_classe_ne_sont_pas_certifiables) :-
    k_dg_ouvert(K),
    resultat_t2(K, en, en, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)], et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]), S, _),
    S == non_certifiee.
% INC-5 étendue à tous les appuis de nom (c4473a2) : deux désignations closes sur des individus sans lien, pour une même classe : jamais établie
test(c_inc5_etendue_deux_designations_closes_sans_lien_ne_sont_pas_certifiables) :-
    k_t2(inc5_clos, [d(en, 'AAA', i1, att), x(en, 'AAA', att), d(en, 'BBB', i2, att), x(en, 'BBB', att)], K),
    resultat_t2(K, en, en, [entite(e1, homme, p_1), nom(n1, e1, aaa, p_2), nom(n2, e1, bbb, p_3)], et([nom(v(x), ['AAA']), nom(v(x), ['BBB'])]), S, _),
    S == non_certifiee.
% limite : les mêmes désignations closes, mais reliées par un alias certain : un seul individu possible, établie sans hypothèse
test(c_inc5_etendue_designations_closes_reliees_par_alias_restent_etablies) :-
    k_t2(inc5_clos_alias, [d(en, 'AAA', i1, att), x(en, 'AAA', att), d(en, 'BBB', i2, att), x(en, 'BBB', att), a(i1, i2, att)], K),
    resultat_t2(K, en, en, [entite(e1, homme, p_1), nom(n1, e1, aaa, p_2), nom(n2, e1, bbb, p_3)], et([nom(v(x), ['AAA']), nom(v(x), ['BBB'])]), S, Ps),
    S == etablie, hyps_t2(Ps, []).
% une désignation close et une supposée sur des individus sans lien : non certifiable aussi (les candidats de l'appui non supposé comptent)
test(c_inc5_etendue_une_close_une_supposee_sans_lien_ne_sont_pas_certifiables) :-
    k_t2(inc5_mixte, [d(en, 'AAA', i1, att), x(en, 'AAA', att), d(en, 'BBB', i2, att)], K),
    resultat_t2(K, en, en, [entite(e1, homme, p_1), nom(n1, e1, aaa, p_2), nom(n2, e1, bbb, p_3)], et([nom(v(x), ['AAA']), nom(v(x), ['BBB'])]), S, _),
    S == non_certifiee.

% INC-6 (§ 6, « suite ») directement, sur la combinaison d'appuis : Comp(R) = intersection, sur les appuis de nom de R, des composantes d'alias de leurs candidats
% non vides ; un appui de la clé C par la clé d'atome C a pour candidats Dom(en, C). KsA, KsB : les clés des noms (et des atomes) des appuis de A et de B
inc6_t2(K, KsA, KsB, Violation) :-
    findall(nom(Id, E, N, p_1), ( member(E-Ks, [e1-KsA, e2-KsB]), nth1(I, Ks, Ke), downcase_atom(Ke, N), atomic_list_concat([n, E, I], Id) ), Noms),
    t_harnais:graphe_de(en, [entite(e1, homme, p_1), entite(e2, homme, p_2)|Noms], G),
    in_temporary_module(M, ( satisfaction:charger(M, G), satisfaction:poser_langues(M, [langue_requete(en)]) ),
        (   findall(r(nom(E, [Ke]), appui(Id, E, p_1, designation(Ke, x, [])), []),
                    ( member(E-Ks, [e1-KsA, e2-KsB]), nth1(I, Ks, Ke), atomic_list_concat([n, E, I], Id) ), Choix),
            (   satisfaction:inc6_violee(K, M, Choix, [], [e1-e2]) -> Violation = oui ; Violation = non )
        )).
k_inc6(M, Alias) :-
    atom_concat(inc6_, Alias, Nom),
    findall(a(i1, i2, att), Alias == avec_alias, As),
    k_t2(Nom, [d(en, 'K12', i1, att), d(en, 'K12', i2, att), d(en, 'K2', i2, att), d(en, 'K1', i1, att)|As], M).
% A suppose {i1, i2} puis {i2} ; B suppose {i2} : forcés sur i2 alors que la preuve les tient pour distincts (la réunion {i1, i2}+{i2} n'y verrait rien)
test(c_inc6_l_intersection_force_les_deux_classes_sur_le_meme_individu) :-
    k_inc6(K, sans_alias),
    inc6_t2(K, ['K12', 'K2'], ['K2'], V), V == oui.
test(c_inc6_une_intersection_vide_n_est_pas_une_violation) :-
    k_inc6(K, sans_alias),
    inc6_t2(K, ['K1', 'K2'], ['K2'], V), V == non.
test(c_inc6_deux_individus_distincts_sans_alias_ne_sont_pas_une_seule_composante) :-
    k_inc6(K, sans_alias), inc6_t2(K, ['K1'], ['K2'], V), V == non.
test(c_inc6_deux_individus_relies_par_alias_forment_une_seule_composante) :-
    k_inc6(K, avec_alias), inc6_t2(K, ['K1'], ['K2'], V), V == oui.

% --- D : sous une désignation exhaustive (d'une source déclarée), R1 est inconditionnelle -------------------------------------------------------------------
test(d_sous_exhaustif_designe_certain_la_designation_n_est_pas_supposee) :-
    k_jcb(K),
    resultat_t2(K, fr, fr, [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2)], nom(v(x), ['CHRIST']), S, Ps),
    S == etablie, hyps_t2(Ps, []), Ps = [P], liens_de_nom(P, [designation('JESUS', i_jesus, [[i_jesus, i_christ]])]).

% --- F : INV-K5 à la première utilisation d'un K, une fois par signature ------------------------------------------------------------------------------
k_inv_k5(M) :- k_t2(inv_k5, [d(en, 'A', i_a, att), d(en, 'B', i_b, att), a(i_a, i_b, att), n(i_a, i_b, src, att)], M).
test(f_un_k_qui_viole_inv_k5_est_refuse_a_chaque_appel_jamais_un_repli) :-
    k_inv_k5(K), t_harnais:graphe_de(en, [entite(e1, homme, p_1), nom(n1, e1, a, p_2)], G),
    forall(between(1, 2, _),
           catch(( satisfaction:satisfaire(K, G, requete(q, nom(v(x), ['A'])), [langue_requete(en)], _), fail ),
                 error(k_invalide(inv_k5(I1, I2)), _), ( memberchk(I1-I2, [i_a-i_b, i_b-i_a]) ))).
test(f_un_alias_seulement_propose_n_est_pas_une_violation) :-
    k_t2(inv_k5_prop, [d(en, 'A', i_a, att), d(en, 'B', i_b, att), a(i_a, i_b, prop), n(i_a, i_b, src, att)], K),
    t_harnais:graphe_de(en, [entite(e1, homme, p_1), nom(n1, e1, a, p_2)], G),
    satisfaction:satisfaire(K, G, requete(q, nom(v(x), ['A'])), [langue_requete(en)], resultat(_, _, _)).

% --- L : D26 de la distinction documentaire : les noms PORTÉS de l'une contre les candidats des noms ADMISSIBLES de l'autre -------------------------------------
k_d26(M) :- k_t2(d26, [d(en, 'AAA', i_a, att), x(en, 'AAA', att), d(en, 'BBB', i_b, att), x(en, 'BBB', att), n(i_a, i_b, s, att),
                       d(en, 'XXX', i_x, att), d(en, 'YYY', i_x, att)], M).
test(l_deux_noms_portes_non_admissibles_relies_n_empechent_pas_la_distinction_documentaire) :-
    k_d26(K),
    Fs = [entite(e1, homme, p_1), nom(n1, e1, aaa, p_2), nom(n2, e1, xxx, p_3), enon(n2, cite(etude)),
          entite(e2, homme, p_4), nom(n3, e2, bbb, p_5), nom(n4, e2, yyy, p_6), enon(n4, cite(etude))],
    resultat_t2(K, en, en, Fs, et([nom(v(x), ['AAA']), nom(v(y), ['BBB']), distincts(v(x), v(y))]), S, [P]),
    % REQUALIFIÉ (B1, 14/12, forme documentaire/5). ANCIEN ATTENDU : contrainte(documentaire(i_a, i_b, s)). Les clés des noms admissibles :
    % AAA (e1, de l'auteur) et BBB (e2) ; XXX et YYY sont cités par une étude : non admissibles (D50), donc absents des listes de clés.
    S == etablie, P = preuve(_, _, _, _, Js, _), memberchk(j(_, distincts(_, _), contrainte(documentaire(i_a, i_b, s, ['AAA'], ['BBB']))), Js).
test(l_un_nom_porte_relie_a_un_candidat_admissible_de_l_autre_l_empeche) :-
    k_t2(d26b, [d(en, 'AAA', i_a, att), x(en, 'AAA', att), d(en, 'BBB', i_b, att), x(en, 'BBB', att), n(i_a, i_b, s, att), d(en, 'ZZZ', i_a, att)], K),
    Fs = [entite(e1, homme, p_1), nom(n1, e1, aaa, p_2), entite(e2, homme, p_4), nom(n3, e2, bbb, p_5), nom(n4, e2, zzz, p_6), enon(n4, cite(etude))],
    resultat_t2(K, en, en, Fs, et([nom(v(x), ['AAA']), nom(v(y), ['BBB']), distincts(v(x), v(y))]), S, _),
    S \== etablie.

% --- M : le témoin documentaire = les plus petits candidats, la plus petite source certaine ------------------------------------------------------------
test(m_le_temoin_documentaire_est_le_plus_petit_couple_de_candidats_et_la_plus_petite_source) :-
    k_t2(temoin, [d(en, 'AAA', i_a2, att), d(en, 'AAA', i_a1, att), x(en, 'AAA', att), d(en, 'BBB', i_b, att), x(en, 'BBB', att),
                  n(i_a1, i_b, s2, att), n(i_a1, i_b, s1, att), n(i_a2, i_b, s3, att)], K),
    Fs = [entite(e1, homme, p_1), nom(n1, e1, aaa, p_2), entite(e2, homme, p_4), nom(n3, e2, bbb, p_5)],
    resultat_t2(K, en, en, Fs, et([nom(v(x), ['AAA']), nom(v(y), ['BBB']), distincts(v(x), v(y))]), S, [P]),
    % REQUALIFIÉ (B1, 14/12, forme documentaire/5). ANCIEN ATTENDU : contrainte(documentaire(i_a1, i_b, s1)). Clés : AAA (e1), BBB (e2).
    S == etablie, P = preuve(_, _, _, _, Js, _), memberchk(j(_, distincts(_, _), contrainte(documentaire(i_a1, i_b, s1, ['AAA'], ['BBB']))), Js).
% I0 : le plus petit individu de Dom(LT, C)
test(m_i0_est_le_plus_petit_individu_du_domaine) :-
    k_t2(i0, [d(en, 'AAA', i_b, att), d(en, 'AAA', i_a, att), x(en, 'AAA', att), d(en, 'QQQ', i_a, att), a(i_a, i_b, att)], K),
    resultat_t2(K, en, en, [entite(e1, homme, p_1), nom(n1, e1, aaa, p_2)], nom(v(x), ['QQQ']), S, [P]),
    S == etablie, liens_de_nom(P, [designation('AAA', i_a, [[i_a], [i_b, i_a]])]).

:- end_tests(arbitrage).

% --- D et E côté K : la source déclarée de exhaustif(designe), INV-X1, INV-X2 et INV-K4 étendu aux désignations ---------------------------------------------
termes_exhd([relation(rd1, exhaustivite_designation, [fr, 'JESUS', [i_jesus]], redaction, ressource_externe, prov(f1, bloc(bd1), w)),
             qualification(rd1, attestee, normal, [j4], []),
             jugement(j4, rd1, attestee, personne(rel), redaction, p, v, d, ju, [])|T]) :- termes_t2(T).
termes_exhd_faux([relation(rd1, exhaustivite_designation, [fr, 'JESUS', [i_jesus, i_pierre]], redaction, ressource_externe, prov(f1, bloc(bd1), w)),
                  qualification(rd1, attestee, normal, [j4], []),
                  jugement(j4, rd1, attestee, personne(rel), redaction, p, v, d, ju, [])|T]) :- termes_t2(T).

:- begin_tests(exhaustivite_designation).

test(aucune_source_declaree_aucun_exhaustif_de_designe_n_est_compile) :-
    termes_t2(T), compile_t2(T, K), \+ member(exhaustif_designe_k(_, _, _), K),
    \+ ( member(fondement_k(exhaustif(designe(_, _)), _), K) ).
test(une_relation_d_exhaustivite_attestee_dont_la_liste_egale_dom_est_compilee, [nondet]) :-
    termes_exhd(T), compile_t2(T, K),
    memberchk(exhaustif_designe_k(fr, 'JESUS', relation(rd1)), K),
    findall(F, member(fondement_k(exhaustif(designe(fr, 'JESUS')), F), K), [attestee(_)]),
    \+ memberchk(exhaustif_designe_k(en, 'JESUS', _), K).
test(une_liste_declaree_differente_de_dom_n_est_pas_compilee_inv_x2) :-
    termes_exhd_faux(T), compile_t2(T, K), \+ member(exhaustif_designe_k(_, _, _), K).
test(le_k_compile_avec_une_source_ne_viole_aucun_invariant) :-
    termes_exhd(T), compile_t2(T, K), violations_t2(T, K, Vs), Vs == [].
test(exhaustif_designe_k_est_un_foncteur_compile) :-
    compiler:foncteurs_compiles(Fs), memberchk(exhaustif_designe_k/3, Fs).
% INV-K4 étendu (E) : en attestees_seules, une clé dont un designe est retiré n'a aucun exhaustif(designe) visible
test(inv_k4_un_exhaustif_de_designe_visible_sur_une_cle_dont_un_designe_est_retire_est_refuse) :-
    termes_t2(T0), compile_t2(T0, K0),
    exclude([F]>>( F = designe_k(fr, 'JESUS', i_jesus, _) ; F = fondement_k(designe(fr, 'JESUS', i_jesus), _) ), K0, K1),
    violations_t2(T0, [exhaustif_designe_k(fr, 'JESUS', relation(rd1)),
                       fondement_k(exhaustif(designe(fr, 'JESUS')), attestee(prov_k([rel(rd1)], [])))|K1], Vs),
    violation_de(Vs, 'INV-K4').
test(inv_x2_un_exhaustif_de_designe_dont_la_relation_declare_une_autre_liste_est_refuse) :-
    termes_exhd_faux(T), compile_t2(T, K0),
    violations_t2(T, [exhaustif_designe_k(fr, 'JESUS', relation(rd1)),
                      fondement_k(exhaustif(designe(fr, 'JESUS')), attestee(prov_k([rel(rd1)], [j4])))|K0], Vs),
    violation_de(Vs, 'INV-X2').

:- end_tests(exhaustivite_designation).

:- begin_tests(k_charge_exhaustivite, [setup(( termes_exhd(T), compile_t2(T, K), charger_faits_k(K) )), cleanup(vider_k)]).

test(exhaustif_designe_et_son_fondement_sont_lus, [nondet]) :-
    connaissances_k:exhaustif(designe(fr, 'JESUS')), \+ connaissances_k:exhaustif(designe(en, 'JESUS')),
    findall(F, connaissances_k:fondement(exhaustif(designe(fr, 'JESUS')), F), [attestee(_)]).
test(l_interface_tient_avec_exhaustif_designe) :-
    controler_interface(connaissances_k, [], Vs), Vs == [].
% avec une désignation certainement exhaustive d'une source déclarée, la conclusion par la chaîne d'alias n'est plus sous designation_supposee
test(le_noyau_conclut_sans_hypothese_sous_une_designation_exhaustive_declaree, [nondet]) :-
    conclusion_nom(connaissances_k, fr, en, jesus, 'CHRIST', Statut, [P]),
    Statut == etablie, P = preuve(_, _, _, _, _, []).

:- end_tests(k_charge_exhaustivite).
