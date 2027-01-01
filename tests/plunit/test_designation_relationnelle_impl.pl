/*  La désignation relationnelle (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md) : tests d'implémentation du MOTEUR, écrits
    d'après les §§ 6 à 9. Les contre-modèles c1 à c10 de la relecture, sous un K écrit ici (le harnais de NOYAU 0.4), avec
    leurs jumeaux positifs. Sans base, sauf le dernier groupe (le lecteur et la compilation), qui demande OEDIPAMAAS_BASE et
    l'analyseur UDPipe (OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES) ; sans eux, il est sauté, avec un message.

        cd tests/plunit && swipl -g run_tests -t halt test_designation_relationnelle_impl.pl
*/
:- encoding(utf8).
:- use_module('donnees_noyau04/t_harnais').
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/requetes', []).
:- use_module('../../oedipamaas/socle/assertions', []).
:- use_module('../../oedipamaas/socle/inclusion', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(aggregate)).

% --- les requêtes ------------------------------------------------------------------------------------------------------

ks_noe(['NOAH\'S SONS', 'SONS OF NOAH']).

% la branche anglaise d'une notation : le nombre, la tête, les clés de la notation et du possesseur
branche(Nb, Tete, Tetes, Ks, KsX, relationnelle(v(p), r(Nb, Tete, Tetes, Ks), v(dr_x1),
        [type(v(p), Tete), ou([relation(v(p), '\'s', v(dr_x1)), relation(v(p), '\'', v(dr_x1)), relation(v(p), of, v(dr_x1))]),
         nom(v(dr_x1), KsX)])).
q_nom(Ks, requete(q, nom(v(p), Ks))).
q_ou(Nb, Tete, Ks, KsX, requete(q, ou([nom(v(p), Ks), B]))) :- branche(Nb, Tete, [Tete], Ks, KsX, B).
q_noe(Q) :- ks_noe(Ks), q_ou(pluriel, son, Ks, ['NOAH'], Q).

% --- les K (NOYAU 0.4, sous le harnais) ----------------------------------------------------------------------------------

k(clos, [ att(sens(en, n, son, c_son)), att(exhaustif(sens(en, n, son))),
          att(designe(en, 'NOAH', i_noah)), att(exhaustif(designe(en, 'NOAH'))),
          att(designe(en, 'NOAH\'S SONS', i_ns)), att(exhaustif(designe(en, 'NOAH\'S SONS'))),
          att(designe(en, 'SONS OF NOAH', i_ns)), att(exhaustif(designe(en, 'SONS OF NOAH'))) ]).
k(ouvert, [ att(sens(en, n, son, c_son)), att(designe(en, 'NOAH', i_noah)), att(designe(en, 'NOAH\'S SONS', i_ns)) ]).
k(ham, Fs) :-
    k(clos, F0),
    append(F0, [ att(designe(en, 'HAM', i_ham)), att(exhaustif(designe(en, 'HAM'))), att(distincts(i_ham, i_ns, bible)) ], Fs).
k(mere, [ att(sens(en, n, 'mother-in-law', c_mil)), att(exhaustif(sens(en, n, 'mother-in-law'))),
          att(sens(en, n, mother, c_mother)), att(exhaustif(sens(en, n, mother))), att(inclus(c_mil, c_mother)),
          att(designe(en, 'DION', i_dion)), att(exhaustif(designe(en, 'DION'))) ]).

% « ex-wife » a le sens de « wife » : seul le préfixe écarte (§ 14, B-2), pas le lien de sens
k(epouse, [ att(sens(en, n, wife, c_wife)), att(exhaustif(sens(en, n, wife))),
            att(sens(en, n, 'ex-wife', c_wife)), att(exhaustif(sens(en, n, 'ex-wife'))),
            att(sens(en, n, 'Ex-Wife', c_wife)), att(exhaustif(sens(en, n, 'Ex-Wife'))),
            att(designe(en, 'DION', i_dion)), att(exhaustif(designe(en, 'DION'))) ]).

% § 14, D-1. ouvert_deux : les deux formes désignent les fils, sans exhaustivité ; une_cle : « SONS OF NOAH » sans
% désignation connue ; alias_conteste : « Noe » mène à Noé par un alias contesté, et Noé est lié aux fils par un alias
% attesté (INC-4 : sous l'alias contesté tenu pour certain, le nom « Noe » nié sur les fils devient une négation certaine)
k(ouvert_deux, Fs) :- k(ouvert, F0), append(F0, [att(designe(en, 'SONS OF NOAH', i_ns))], Fs).
k(une_cle, [ att(sens(en, n, son, c_son)), att(exhaustif(sens(en, n, son))),
             att(designe(en, 'NOAH', i_noah)), att(exhaustif(designe(en, 'NOAH'))),
             att(designe(en, 'NOAH\'S SONS', i_ns)), att(exhaustif(designe(en, 'NOAH\'S SONS'))) ]).
k(alias_conteste, Fs) :-
    k(clos, F0),
    append(F0, [ att(designe(en, 'NOE', i_noe)), att(exhaustif(designe(en, 'NOE'))),
                 cont(alias(i_noe, i_noah)), att(alias(i_noah, i_ns)) ], Fs).

k(marque_ouverte, Fs) :- k(clos, F0), append(F0, [att(sens(en, r, of, c_of))], Fs).
k(marque_close, Fs) :- k(marque_ouverte, F0), append(F0, [att(exhaustif(sens(en, r, of)))], Fs).

kmod(Nom, M) :- k(Nom, Fs), atom_concat(m_dr_, Nom, M), ( current_module(M) -> true ; reconstruire_k(M, Nom, complet, Fs) ).

% --- les graphes ---------------------------------------------------------------------------------------------------------

% « the sons of Noah » et ses traits
fils([ entite(e1, son, p_1), entite(e2, homme, p_2), nom(n2, e2, 'Noah', p_3), relation(r1, e1, of, e2, p_4),
       nombre_grammatical(e1, pluriel), determination(e1, defini) ]).
graphe(Faits, G) :- graphe_de(en, Faits, G).
avec(Extra, G) :- fils(F0), append(F0, Extra, F), graphe(F, G).
sans(Modele, Extra, G) :- fils(F0), exclude(subsumes_term(Modele), F0, F1), append(F1, Extra, F), graphe(F, G).

statut(K, G, Q, LQ, S) :- resultat(K, G, Q, LQ, S, _).
resultat(K, G, Q, LQ, S, Els) :-
    satisfaction:oublier_tables,
    findall(S0-E0, satisfaction:satisfaire(K, G, Q, [langue_requete(LQ)], resultat(S0, E0, complet)), Rs),
    assertion(Rs = [_]), Rs = [S-Els].
hyps(Els, Hs) :- findall(Hs0, member(preuve(_, _, _, _, _, Hs0), Els), Hss), assertion(Hss = [_]), Hss = [Hs].
relationnelle_dans(Hs) :- memberchk(hyp(designation, designation_relationnelle_supposee(_, _, _, _)), Hs).

:- begin_tests(dr_requetes).

test(bien_formee) :- q_noe(requete(_, F)), requetes:bien_formee(requete(q, F), Es), assertion(Es == []).
test(atomes_et_chemins) :-
    q_noe(requete(_, F)), requetes:atomes(F, As), pairs_keys(As, Cs), length(As, N),
    assertion(N == 6), assertion(Cs == [[1], [2, 1], [2, 2, 1], [2, 2, 2], [2, 2, 3], [2, 3]]),
    requetes:sous_formule(F, [2, 3], A), assertion(A = nom(v(dr_x1), ['NOAH'])).
test(selection_de_la_branche, all(N == [1, 3, 3, 3])) :-
    q_noe(requete(_, F)), requetes:selection(F, Sel), length(Sel, N).
test(variable_de_branche_partagee) :-
    branche(pluriel, son, [son], ['A'], ['B'], B),
    F = et([ou([nom(v(p), ['A']), B]), type(v(dr_x1), son)]),
    requetes:bien_formee(requete(q, F), Es), assertion(memberchk(variable_de_branche_partagee(v(dr_x1)), Es)).
% § 9, G : deux branches au même X sont mal formées, même identiques
test(deux_branches_au_meme_x, forall(member(Autre, [son, daughter]))) :-
    branche(pluriel, son, [son], ['A'], ['B'], B1), branche(pluriel, Autre, [Autre], ['A'], ['B'], B2),
    F = ou([nom(v(p), ['A']), B1, B2]),
    requetes:bien_formee(requete(q, F), Es), assertion(memberchk(variable_de_branche_partagee(v(dr_x1)), Es)).
test(forme_refusee) :-
    F = ou([nom(v(p), ['A']),
            relationnelle(v(p), r(pluriel, son, [son], ['A']), v(x), [type(v(p), daughter), relation(v(p), of, v(x)),
                                                                       nom(v(x), ['B'])])]),
    requetes:bien_formee(requete(q, F), Es), assertion(memberchk(forme(_), Es)).

:- end_tests(dr_requetes).

:- begin_tests(dr_moteur).

% c1, D-R2 : sous un K clos, la branche n'est pas certifiée
test(c1_k_clos) :-
    kmod(clos, K), avec([], G), q_noe(Q), resultat(K, G, Q, en, S, Els), assertion(S == etablie_sous_hypotheses),
    hyps(Els, Hs),
    ks_noe(Ks),
    assertion(Hs == [hyp(designation, designation_relationnelle_supposee(e1, son, n2, Ks))]).
test(c1_nom_seul) :- kmod(clos, K), avec([], G), ks_noe(Ks), q_nom(Ks, Q), statut(K, G, Q, en, S), assertion(S == inconnue).
test(c2_k_ouvert) :-
    kmod(ouvert, K), avec([], G), q_noe(Q), resultat(K, G, Q, en, S, Els), assertion(S == etablie_sous_hypotheses),
    hyps(Els, Hs), assertion(relationnelle_dans(Hs)).
% monotonie (D-R4) : un certifiable par le nom reste certifié avec la branche
test(monotonie) :-
    kmod(clos, K), avec([nom(n1, e1, 'sons of Noah', p_5)], G), ks_noe(Ks), q_nom(Ks, QA), q_noe(Q),
    statut(K, G, QA, en, SA), statut(K, G, Q, en, S), assertion(SA == etablie), assertion(S == etablie).
% c3 (D-R3) : la réfutation de la seule branche du nom devient inconnue
test(c3_refutation_du_nom_seul) :-
    kmod(clos, K), graphe([entite(e1, son, p_1), nom(n1, e1, 'noah\'s sons', p_5), neg(n1)], G), ks_noe(Ks), q_nom(Ks, QA),
    q_noe(Q), statut(K, G, QA, en, SA), assertion(SA == ecartee), statut(K, G, Q, en, S), assertion(S == inconnue).
% c4 (D-R2) : la tête porte un nom certainement distinct de ceux de la notation ; jumeau : sans ce nom
test(c4_nom_porte_distinct) :-
    kmod(ham, K), avec([entite(e3, homme, p_5), nom(n3, e3, 'Ham', p_6), coref(e1, e3)], G), q_noe(Q),
    statut(K, G, Q, en, S), assertion(S == inconnue).
test(c4_jumeau) :-
    kmod(ham, K), avec([entite(e3, homme, p_5), coref(e1, e3)], G), q_noe(Q),
    statut(K, G, Q, en, S), assertion(S == etablie_sous_hypotheses).
% c5 (P-7) : le possesseur coordonné ne désigne pas ; jumeau : sans coordination
test(c5_coordination) :-
    kmod(clos, K), avec([entite(e4, homme, p_6), nom(n4, e4, 'Lot', p_7), coordonne(e2)], G), q_noe(Q),
    statut(K, G, Q, en, S), assertion(S == inconnue).
% c6 (D-R3) : un nom du possesseur affirmé et nié
test(c6_contradiction_sur_x) :-
    kmod(clos, K), avec([nom(n5, e2, 'Noah', p_9), neg(n5)], G), q_noe(Q),
    statut(K, G, Q, en, S), assertion(memberchk(S, [non_certifiee, contradictoire])).
% c9 (P-6, portée) : « the wife of Noah's son » : le fils est complément d'un nom de personne ; jumeau : une autre relation
% (§ 9 : tete_personne(e5) ajouté au graphe, que le lecteur écrit pour « wife »)
test(c9_portee) :-
    kmod(clos, K), avec([entite(e5, wife, p_8), relation(r3, e5, of, e1, p_9), tete_personne(e5)], G), q_noe(Q),
    statut(K, G, Q, en, S), assertion(S == inconnue).
test(c9_jumeau) :-
    kmod(clos, K), avec([entite(e5, portrait, p_8), relation(r3, e1, before, e5, p_9)], G), q_noe(Q),
    statut(K, G, Q, en, S), assertion(S == etablie_sous_hypotheses).
% c10 (P-2) : entre langues, la branche est inerte
test(c10_langues) :-
    kmod(clos, K),
    graphe_de(fr, [ entite(e1, son, p_1), entite(e2, homme, p_2), nom(n2, e2, 'Noah', p_3), relation(r1, e1, of, e2, p_4),
                    nombre_grammatical(e1, pluriel), determination(e1, defini) ], G),
    q_noe(Q), statut(K, G, Q, en, S), assertion(S == inconnue).
test(marque_hors_de_la_langue) :-
    kmod(clos, K), sans(relation(_, _, _, _, _), [relation(r1, e1, from, e2, p_4)], G), q_noe(Q),
    statut(K, G, Q, en, S), assertion(S == inconnue).

% P-5 : le pluriel défini ; chaque condition retirée annule la branche
test(p5_singulier) :-
    kmod(clos, K), sans(nombre_grammatical(_, _), [nombre_grammatical(e1, singulier)], G), q_noe(Q),
    statut(K, G, Q, en, S), assertion(S == inconnue).
test(p5_nombre_inconnu) :-
    kmod(clos, K), sans(nombre_grammatical(_, _), [], G), q_noe(Q), statut(K, G, Q, en, S), assertion(S == inconnue).
test(p5_sans_determinant) :-
    kmod(clos, K), sans(determination(_, _), [], G), q_noe(Q), statut(K, G, Q, en, S), assertion(S == inconnue).
test(p5_genitif) :-
    kmod(clos, K), sans(determination(_, _), [determination(e1, genitif)], G), q_noe(Q),
    statut(K, G, Q, en, S), assertion(S == etablie_sous_hypotheses).
% P-5 amendé (§ 8, Q-1) : la définitude décide ; un numéral ne retire pas la désignation (tour 1 : inconnue)
test(p5_numeral) :-
    kmod(clos, K), avec([quantification(e1, numeral)], G), q_noe(Q), statut(K, G, Q, en, S),
    assertion(S == etablie_sous_hypotheses).
test(p5_numeral_sans_definitude) :-
    kmod(clos, K), sans(determination(_, _), [quantification(e1, numeral)], G), q_noe(Q), statut(K, G, Q, en, S),
    assertion(S == inconnue).
test(p5_numeral_partitif) :-
    kmod(clos, K), avec([quantification(e1, numeral), quantification(e1, partitif)], G), q_noe(Q), statut(K, G, Q, en, S),
    assertion(S == inconnue).
test(p5_partitif) :-
    kmod(clos, K), avec([quantification(e1, partitif)], G), q_noe(Q), statut(K, G, Q, en, S), assertion(S == inconnue).
test(p5_notation_au_singulier) :-
    kmod(clos, K), sans(nombre_grammatical(_, _), [nombre_grammatical(e1, singulier)], G), ks_noe(Ks),
    q_ou(singulier, son, Ks, ['NOAH'], Q), statut(K, G, Q, en, S), assertion(S == etablie_sous_hypotheses).
test(p5_notation_au_singulier_partitif) :-
    kmod(clos, K),
    sans(nombre_grammatical(_, _), [nombre_grammatical(e1, singulier), quantification(e1, partitif)], G), ks_noe(Ks),
    q_ou(singulier, son, Ks, ['NOAH'], Q), statut(K, G, Q, en, S), assertion(S == inconnue).

% D-R6 : le même synset (un hyponyme ne désigne pas) et les modifieurs non subsectifs
dion(Tete, G) :-
    graphe([ entite(e1, Tete, p_1), entite(e2, homme, p_2), nom(n2, e2, 'Dion', p_3), relation(r1, e1, of, e2, p_4),
             nombre_grammatical(e1, singulier), determination(e1, defini) ], G).
q_mere(Q) :- q_ou(singulier, mother, ['DION\'S MOTHER'], ['DION'], Q).
test(meme_synset) :- kmod(mere, K), dion(mother, G), q_mere(Q), statut(K, G, Q, en, S), assertion(S == etablie_sous_hypotheses).
test(hyponyme) :- kmod(mere, K), dion('mother-in-law', G), q_mere(Q), statut(K, G, Q, en, S), assertion(S == inconnue).
test(modifieur_du_lecteur) :-
    kmod(clos, K), avec([modifieur_non_subsectif(e1)], G), q_noe(Q), statut(K, G, Q, en, S), assertion(S == inconnue).
test(propriete_non_subsective) :-
    kmod(clos, K), avec([propriete(a1, e1, adoptive, p_1)], G), q_noe(Q), statut(K, G, Q, en, S), assertion(S == inconnue).
test(propriete_subsective) :-
    kmod(clos, K), avec([propriete(a1, e1, young, p_1)], G), q_noe(Q), statut(K, G, Q, en, S),
    assertion(S == etablie_sous_hypotheses).

% § 14, B-2 : le mot d'une propriété est comparé en minuscules, et le préfixe « ex- » écarte comme « former » ; jumeau :
% une propriété subsective à majuscule
test(b2_propriete_casse_et_prefixe,
     forall(member(W, ['Former', 'Adoptive', 'FORMER', 'ex-royal', 'Ex-King']))) :-
    kmod(clos, K), avec([propriete(a1, e1, W, p_1)], G), q_noe(Q), statut(K, G, Q, en, S), assertion(S == inconnue).
test(b2_propriete_jumeau, forall(member(W, ['Young', 'exiled', 'expert']))) :-
    kmod(clos, K), avec([propriete(a1, e1, W, p_1)], G), q_noe(Q), statut(K, G, Q, en, S),
    assertion(S == etablie_sous_hypotheses).
% le préfixe d'un nom : « ex-wife » (la tête), « Ex-Wife » ; jumeau : « wife »
q_epouse(Q) :- q_ou(singulier, wife, ['DION\'S WIFE'], ['DION'], Q).
test(b2_nom_prefixe, forall(member(T, ['ex-wife', 'Ex-Wife']))) :-
    kmod(epouse, K), dion(T, G), q_epouse(Q), statut(K, G, Q, en, S), assertion(S == inconnue).
test(b2_nom_jumeau) :-
    kmod(epouse, K), dion(wife, G), q_epouse(Q), statut(K, G, Q, en, S), assertion(S == etablie_sous_hypotheses).
% le même préfixe sur le nom d'un coréférent de la tête (§ 9, E)
test(b2_nom_d_un_coreferent) :-
    kmod(clos, K), avec([entite(e3, 'ex-son', p_5), coref(e1, e3)], G), q_noe(Q),
    statut(K, G, Q, en, S), assertion(S == inconnue).
% le prédicat commun (ressources_designation) : un nom n'est écarté que par le préfixe, jamais par la classe fermée
test(b2_predicat_commun_oui,
     forall(member(S-L-W, [propriete-en-'Former', propriete-en-'So-Called', propriete-en-'ex-royal', propriete-fr-'PRÉTENDU',
                           nom-en-'Ex-wife', nom-fr-'ex-épouse']))) :-
    assertion(ressources_designation:mot_non_subsectif(S, L, W)).
test(b2_predicat_commun_non,
     forall(member(S-L-W, [nom-en-former, nom-en-ex, nom-fr-faux, propriete-en-young, propriete-en-exiled, nom-en-wife]))) :-
    assertion(\+ ressources_designation:mot_non_subsectif(S, L, W)).

% § 14, D-1 (a) : le nom de la notation nié sur la tête, comme la prémisse de nom(p, Ks). K clos : la négation est
% certaine pour chaque clé, la branche est exclue (inconnue, comme c3) ; jumeau : c1 sans le nom nié
nie(Nom, Extra, G) :- avec([nom(n1, e1, Nom, p_5), neg(n1)|Extra], G).
test(d1_nie_certain) :-
    kmod(clos, K), nie('noah\'s sons', [], G), q_noe(Q), statut(K, G, Q, en, S), assertion(S == inconnue).
% la branche contradictoire de Noé (affirmé et nié) laisse la réfutation de main
test(d1_nie_certain_branche_contradictoire) :-
    kmod(clos, K), nie('noah\'s sons', [nom(n5, e2, 'Noah', p_9), neg(n5)], G), q_noe(Q),
    statut(K, G, Q, en, S), assertion(S == ecartee).
% K ouvert : la négation est seulement possible ; l'hypothèse s'ajoute, sur la prémisse nom(p, Ks) ; jumeau : sans le nom nié
test(d1_nie_possible) :-
    kmod(ouvert_deux, K), nie('noah\'s sons', [], G), q_noe(Q), resultat(K, G, Q, en, S, Els),
    assertion(S == etablie_sous_hypotheses), hyps(Els, Hs), ks_noe(Ks),
    assertion(memberchk(hyp(designation, negation_autre_designation(nom(e1, Ks))), Hs)), assertion(relationnelle_dans(Hs)).
test(d1_nie_possible_jumeau) :-
    kmod(ouvert_deux, K), avec([], G), q_noe(Q), resultat(K, G, Q, en, _, Els), hyps(Els, Hs),
    assertion(\+ memberchk(hyp(_, negation_autre_designation(_)), Hs)).
% un nom nié sans rapport avec la notation ne change rien
test(d1_nom_nie_sans_rapport) :-
    kmod(ham, K), nie('Ham', [], G), q_noe(Q), resultat(K, G, Q, en, S, Els), assertion(S == etablie_sous_hypotheses),
    hyps(Els, Hs), assertion(\+ memberchk(hyp(_, negation_autre_designation(_)), Hs)).
% la liste des clés est une disjonction : la clé niée ne porte pas la prémisse, une clé que rien ne nie la porte
test(d1_une_cle_libre) :-
    kmod(une_cle, K), nie('noah\'s sons', [], G), q_noe(Q), resultat(K, G, Q, en, S, Els),
    assertion(S == etablie_sous_hypotheses), hyps(Els, Hs),
    assertion(\+ memberchk(hyp(_, negation_autre_designation(_)), Hs)).
% INC-4 : la preuve de branche tient pour certain l'alias contesté de « Noe » ; le nom « Noe » nié sur les fils est alors
% une négation certaine : aucune preuve par la branche ; jumeau : sans le nom nié, elle porte ce fait en hypothèse
noe(Extra, G) :- sans(nom(n2, _, _, _), [nom(n2, e2, 'Noe', p_3)|Extra], G).
par_la_branche(K, G, Hs) :-
    q_noe(Q), resultat(K, G, Q, en, _, Els), member(preuve(_, _, _, _, _, Hs), Els), relationnelle_dans(Hs).
test(d1_inc4) :-
    kmod(alias_conteste, K), noe([nom(n1, e1, 'Noe', p_5), neg(n1)], G),
    findall(Hs, par_la_branche(K, G, Hs), Hss), assertion(Hss == []).
test(d1_inc4_jumeau) :-
    kmod(alias_conteste, K), noe([], G), findall(Hs, par_la_branche(K, G, Hs), Hss), assertion(Hss = [_|_]),
    assertion(( member(Hs, Hss), memberchk(hyp(_, connaissance(alias(i_noe, i_noah), _, _)), Hs) )).

% § 14, mineurs : une assertion de nom porte au plus un nom_sans_titre (contrat) ; jumeau : un seul
erreurs_sans_titre(Extra, Es) :-
    avec(Extra, G), assertions:valider(G, Es0), include([E]>>(E = nom_sans_titre(_, _)), Es0, Es).
test(nom_sans_titre_unique) :-
    erreurs_sans_titre([nom_sans_titre(n2, 'Noah'), nom_sans_titre(n2, 'Ham')], Es),
    assertion(Es == [nom_sans_titre(n2, plusieurs(2))]).
test(nom_sans_titre_unique_jumeau) :- erreurs_sans_titre([nom_sans_titre(n2, 'Noah')], Es), assertion(Es == []).

% § 14, mineurs : inclusion connaît relationnelle/4. La branche n'établit rien (D-R2) : ou([A, B]) et A sont équivalentes ;
% la branche seule n'a aucun cas
test(inclusion_de_la_branche) :-
    kmod(clos, K), ks_noe(Ks), q_nom(Ks, QA), q_noe(Q),
    once(inclusion:comparer(K, aucune, Q, QA, [langue_requete(en)], V1)), assertion(V1 == equivalentes),
    once(inclusion:comparer(K, aucune, QA, Q, [langue_requete(en)], V2)), assertion(V2 == equivalentes).
test(inclusion_de_la_branche_seule) :-
    kmod(clos, K), ks_noe(Ks), q_nom(Ks, QA), branche(pluriel, son, [son], Ks, ['NOAH'], B),
    inclusion:inclusion(K, aucune, requete(q, B), QA, [langue_requete(en)], R),
    assertion(R == indetermine(aucun_cas_certifiable)).

% la modalité de la tête suit les règles existantes
test(tete_possible) :-
    kmod(clos, K), avec([mod(e1, possible)], G), q_noe(Q), statut(K, G, Q, en, S), assertion(S == inconnue).
% N1 : la branche ne produit ni réfutation ni rejet
test(n1_relation_niee) :-
    kmod(clos, K), avec([neg(r1)], G), q_noe(Q), statut(K, G, Q, en, S), assertion(S == inconnue).

% P-6 amendé (§ 8, Q-2) : le relatum peut n'être que mentionné, pour ses deux atomes (nom et relation) ; la tête doit être
% présente, et aucun atome hors de la branche ne reçoit l'exception (tour 1 : inconnue, la relation demandait x présent)
mentionne_x([por(e2, source), por(n2, source)]).
test(p6_relatum_mentionne) :-
    kmod(clos, K), mentionne_x(X), avec(X, G), q_noe(Q), resultat(K, G, Q, en, S, Els),
    assertion(S == etablie_sous_hypotheses), hyps(Els, Hs), assertion(relationnelle_dans(Hs)).
test(p6_tete_seulement_mentionnee) :-
    kmod(clos, K), avec([por(e1, source)], G), q_noe(Q), statut(K, G, Q, en, S), assertion(S == inconnue).
test(p6_relatum_nie_ou_possible, forall(member(F, [neg(e2), mod(e2, possible), neg(n2)]))) :-
    kmod(clos, K), avec([F], G), q_noe(Q), statut(K, G, Q, en, S), assertion(S == inconnue).
test(p6_pas_d_exception_hors_de_la_branche, forall(member(A, [nom(v(x), ['NOAH']),
                                                              et([type(v(p), son), relation(v(p), of, v(x))])]))) :-
    kmod(clos, K), mentionne_x(X), avec(X, G), statut(K, G, requete(q, A), en, S), assertion(S == inconnue).

% la clé du nom sans titre (D-R7)
test(nom_sans_titre) :-
    kmod(clos, K),
    sans(nom(n2, _, _, _), [nom(n2, e2, 'Patriarch Noah', p_3), nom_sans_titre(n2, 'Noah')], G), q_noe(Q),
    statut(K, G, Q, en, S), assertion(S == etablie_sous_hypotheses).
test(nom_avec_prenom) :-
    kmod(clos, K), sans(nom(n2, _, _, _), [nom(n2, e2, 'Rose Noah', p_3)], G), q_noe(Q),
    statut(K, G, Q, en, S), assertion(S == inconnue).

% § 9, P-6 amendé : une œuvre qui gouverne n'écarte pas (« a painting of the sons of Noah »)
test(p6_oeuvre_n_ecarte_pas) :-
    kmod(clos, K), avec([entite(e5, painting, p_8), relation(r3, e5, of, e1, p_9)], G), q_noe(Q),
    statut(K, G, Q, en, S), assertion(S == etablie_sous_hypotheses).
% § 10 (E) : la tête gouvernante se lit sur ses coréférents (e5 n'est pas un nom de personne, e6, coréférent, l'est),
% dans les deux sens de la coréférence ; jumeaux : sans le trait, ou sans la coréférence, rien n'est écarté
test(p6_personne_par_un_coreferent, forall(member(C, [coref(e5, e6), coref(e6, e5)]))) :-
    gouvernante_coreferente([C, tete_personne(e6)], inconnue).
test(p6_coreferent_sans_trait) :- gouvernante_coreferente([coref(e5, e6)], etablie_sous_hypotheses).
test(p6_trait_hors_de_la_classe) :- gouvernante_coreferente([tete_personne(e6)], etablie_sous_hypotheses).
gouvernante_coreferente(Faits, Attendu) :-
    kmod(clos, K),
    avec([entite(e5, figure, p_8), entite(e6, woman, p_8), relation(r3, e5, of, e1, p_9)|Faits], G), q_noe(Q),
    statut(K, G, Q, en, S), assertion(S == Attendu).

% § 9, B et I : quelles que soient la polarité de la relation et la présence de l'entité qui gouverne
test(p6_personne_quelle_que_soit_la_relation,
     forall(member(F, [neg(r3), mod(r3, possible), neg(e5), por(e5, source), mod(e5, possible)]))) :-
    kmod(clos, K), avec([entite(e5, wife, p_8), relation(r3, e5, of, e1, p_9), tete_personne(e5), F], G), q_noe(Q),
    statut(K, G, Q, en, S), assertion(S == inconnue).

% § 9, A : la marque suit les règles ordinaires des sens ; un sens de « of » inventorié sans exhaustivité : sens_inventorie ;
% avec exhaustivité : pas d'hypothèse de sens sur la relation
test(a_marque_inventoriee_non_exhaustive) :-
    kmod(marque_ouverte, K), avec([], G), q_noe(Q), resultat(K, G, Q, en, S, Els), assertion(S == etablie_sous_hypotheses),
    hyps(Els, Hs), assertion(memberchk(hyp(inventaire_non_exhaustif, sens_inventorie(r1, of)), Hs)).
test(a_marque_exhaustive) :-
    kmod(marque_close, K), avec([], G), q_noe(Q), resultat(K, G, Q, en, S, Els), assertion(S == etablie_sous_hypotheses),
    hyps(Els, Hs), assertion(\+ memberchk(hyp(_, sens_inventorie(_, of)), Hs)).

% § 9, H : x nommé, quelle que soit sa portée (celle du porteur et celle de l'assertion de nom)
test(h_toute_portee, forall(member(P, [represente, source, autre_oeuvre, histoire, non_ancre, oeuvre]))) :- % § 10 : oeuvre
    kmod(clos, K), avec([por(e2, P), por(n2, P)], G), q_noe(Q), statut(K, G, Q, en, S),
    assertion(S == etablie_sous_hypotheses).
% § 9, D : l'énonciateur du porteur suit la règle ordinaire : un porteur qu'une autre source seule dit là ne donne pas un
% appui de l'auteur ; jumeau : l'énonciateur du porteur est l'auteur
test(d_porteur_d_une_autre_source) :-
    kmod(clos, K), avec([enon(e2, cite(catalogue))], G), q_noe(Q), statut(K, G, Q, en, S),
    assertion(S \== etablie_sous_hypotheses).
test(d_porteur_mentionne_d_une_autre_source) :-
    kmod(clos, K), avec([por(e2, source), enon(e2, cite(catalogue))], G), q_noe(Q), statut(K, G, Q, en, S),
    assertion(S \== etablie_sous_hypotheses).

% § 9, E : la classe fermée se lit sur les coréférents de la tête
test(e_modifieur_d_un_coreferent,
     forall(member(F, [modifieur_non_subsectif(e3), propriete(a1, e3, adoptive, p_1)]))) :-
    kmod(clos, K), avec([entite(e3, homme, p_5), coref(e1, e3), F], G), q_noe(Q),
    statut(K, G, Q, en, S), assertion(S == inconnue).

% § 9, G : deux relata de classes différentes valent une coordination, quelle que soit la polarité ; jumeau : deux relations
% vers la même classe
test(g_deux_relata, forall(member(F, [[], [neg(r5)]]))) :-
    kmod(clos, K),
    avec([entite(e6, homme, p_6), nom(n6, e6, 'Lot', p_7), relation(r5, e1, of, e6, p_8)|F], G), q_noe(Q),
    statut(K, G, Q, en, S), assertion(S == inconnue).
test(g_meme_relatum) :-
    kmod(clos, K), avec([entite(e6, homme, p_6), coref(e2, e6), relation(r5, e1, of, e6, p_8)], G), q_noe(Q),
    statut(K, G, Q, en, S), assertion(S == etablie_sous_hypotheses).

% § 9, C : le contrôle des noms de la tête lit le nom sans son titre ; jumeau : le même sous K qui ne les distingue pas
test(c_controle_sans_titre) :-
    kmod(ham, K),
    avec([entite(e3, homme, p_5), nom(n3, e3, 'Prince Ham', p_6), nom_sans_titre(n3, 'Ham'), coref(e1, e3)], G), q_noe(Q),
    statut(K, G, Q, en, S), assertion(S == inconnue).
% § 9, F : la forme d'origine est la forme sans titre : un nom nié « Noah » conteste la prémisse « Noah » lue dans
% « Patriarch Noah », de façon certaine ; jumeau : sans nom nié
test(f_forme_sans_titre) :-
    kmod(clos, K),
    sans(nom(n2, _, _, _), [nom(n2, e2, 'Patriarch Noah', p_3), nom_sans_titre(n2, 'Noah'),
                            nom(n7, e2, 'King Noah', p_9), nom_sans_titre(n7, 'Noah'), neg(n7)], G), q_noe(Q),
    statut(K, G, Q, en, S), assertion(S \== etablie_sous_hypotheses).

% le nom du possesseur se lit en entier (§§ 7.2 à 7.4 de R-P) : un nom qui continue ne désigne pas
test(nom_incomplet) :- kmod(clos, K), avec([nom_incomplet(n2)], G), q_noe(Q), statut(K, G, Q, en, S), assertion(S == inconnue).

% la vue rend les atomes de la requête, sans marque interne
test(vue_externe) :-
    kmod(clos, K), avec([], G), q_noe(Q), satisfaction:oublier_tables,
    satisfaction:solutions_classees(K, G, Q, [langue_requete(en)], vue(Cert, _, _, _)),
    Cert = [cert(sous_hypotheses(_), _, Sel)], length(Sel, N), assertion(N == 3),
    forall(member(_-A, Sel), assertion(requetes:atome(A))).

:- end_tests(dr_moteur).

% --- le lecteur et la compilation (avec la base) -------------------------------------------------------------------------

base(Base) :-
    getenv('OEDIPAMAAS_BASE', Base), Base \== '',
    atom_concat(Base, '/requetes_index.pl', RI), exists_file(RI),
    getenv('OEDIPAMAAS_UDPIPE', U), exists_file(U).
base_presente :-
    base(_) -> true
    ;   format(user_error, "dr_base sauté : OEDIPAMAAS_BASE (avec requetes_index.pl) ou OEDIPAMAAS_UDPIPE absent~n", []), fail.

charger :-
    base(Base),
    use_module('../../oedipamaas/socle/oedipamaas', []),
    oedipamaas:charger_noyau(Base),
    forall(member(F, ['/ressources.qlf', '/libelles_lus', '/definitions_index']), ( atom_concat(Base, F, C), load_files(C, []) )),
    use_module('../../oedipamaas/socle/designation_relationnelle', []).

% la commande demande les traits au lecteur
lire(L, T, Fs) :-
    base(Base), atom_string(T, TS), atom_string(L, LS),
    findall(F, oedipamaas:assertions_de_figure(Base, _{id: "x", texte: TS, langue: LS}, F), [Fs]).

% la phrase porte la relation et, pour la tête de la première relation, exactement ces traits
traits(L, T, Attendus) :-
    lire(L, T, Fs),
    findall(F, ( member(F, Fs), functor(F, N, _),
                 memberchk(N, [nombre_grammatical, determination, quantification, modifieur_non_subsectif, coordonne, nom_sans_titre,
                               nom_incomplet, tete_personne]) ),
            Ts0),
    maplist(sans_identifiant, Ts0, Ts1), msort(Ts1, Ts), msort(Attendus, A),
    assertion(Ts == A).
sans_identifiant(nombre_grammatical(_, N), nombre(N)).
sans_identifiant(determination(_, D), det(D)).
sans_identifiant(quantification(_, Q), q(Q)).
sans_identifiant(modifieur_non_subsectif(_), modifieur).
sans_identifiant(coordonne(_), coordonne).
sans_identifiant(nom_sans_titre(_, N), titre(N)).
sans_identifiant(nom_incomplet(_), incomplet).
sans_identifiant(tete_personne(_), personne).

phrase_lue(en, "The sons of Noah.", [nombre(pluriel), det(defini), personne]).
phrase_lue(en, "Noah's three sons.", [nombre(pluriel), det(genitif), q(numeral), personne]).
phrase_lue(en, "Two of Noah's sons.", [nombre(pluriel), det(genitif), q(partitif), personne]).
phrase_lue(en, "The sons of Noah and Lot.", [nombre(pluriel), det(defini), coordonne, personne]).
phrase_lue(en, "The wife of King Dion.", [nombre(singulier), det(defini), titre('Dion'), personne]).
phrase_lue(en, "Prophet Noah's sons.", [nombre(pluriel), det(genitif), titre('Noah'), personne]).
phrase_lue(en, "The adoptive son of Filippo.", [nombre(singulier), det(defini), modifieur, personne]).
phrase_lue(en, "The ex-wife of Dion.", [nombre(singulier), det(defini), modifieur, personne]).
phrase_lue(en, "The sons of Rose Noah.", [nombre(pluriel), det(defini), personne]).
% le nom continue après lui par une particule et un mot à majuscule : deux relations (la femme de Dion, Dion de Syracuse)
phrase_lue(en, "The wife of Dion of Syracuse.", [nombre(singulier), nombre(singulier), det(defini), incomplet, personne]).
% § 12, français : le premier rang WordNet des synsets nominaux de « fils » et de « martyr » est une personne
phrase_lue(fr, "Le fils de Filippe de Champaigne.", [nombre(singulier), det(defini), incomplet, personne]).   % sous le § 10 : sans personne
phrase_lue(fr, "Les cinq martyrs franciscains du Maroc.", [nombre(pluriel), det(defini), q(numeral), personne]).   % sous le § 10 : sans personne
phrase_lue(fr, "Deux des fils de Noé.", [nombre(pluriel), det(defini), q(partitif), personne]).   % sous le § 10 : sans personne
% « femme » et « fils » sont des noms de personne (la gouvernante de « fils » écarte FILIPPO'S SON)
phrase_lue(fr, "La femme du fils de Filippo.",
           [nombre(singulier), nombre(singulier), det(defini), det(defini), personne, personne]).
% § 9 : une œuvre n'est pas un nom de personne ; « wife » et « son » le sont
phrase_lue(en, "A painting of the daughters of Orion.",
           [nombre(singulier), nombre(pluriel), det(defini), personne]).
phrase_lue(en, "The wife of Noah's son.",
           [nombre(singulier), nombre(singulier), det(defini), det(genitif), personne, personne]).
% § 11 : le premier sens de « study » est une activité : pas un nom de personne (« daughters » l'est)
phrase_lue(en, "A study of the daughters of Orion.", [nombre(singulier), nombre(pluriel), det(defini), personne]).
% § 10 : le trait est écrit aussi sur le coréférent de la tête (apposition « a martyr », qui n'est la tête d'aucune
% relation) ; jumeau : une apposition qui n'est pas une personne
phrase_lue(en, "The wife of Noah's son, a martyr.",
           [nombre(singulier), nombre(singulier), det(defini), det(genitif), personne, personne, personne]).
phrase_lue(en, "The wife of Noah's son, a statue.",
           [nombre(singulier), nombre(singulier), det(defini), det(genitif), personne, personne]).

% I-P6 (§§ 7.2 à 7.4 de R-P), avec le vrai analyseur : quand le nom continue, X seul n'est jamais un nom lu en entier du
% relatum (il est lu avec sa suite, ou marqué nom_incomplet) ; les jumeaux sans suite le gardent
nom_continue(en, "The son of Filippo Lippi.", 'Filippo').
nom_continue(en, "The wife of Dion Boucicault.", 'Dion').
nom_continue(en, "The sons of Noah Webster.", 'Noah').
nom_continue(en, "The daughters of Orion Smith.", 'Orion').
nom_continue(en, "The wife of Dion of Syracuse.", 'Dion').
nom_continue(en, "The martyrs of Maroc City.", 'Maroc').
nom_continue(en, "The sons of Noah O'Brien.", 'Noah').
nom_continue(en, "John Dion's wife.", 'Dion').
nom_continue(en, "Lucius Cassius Dion's wife.", 'Dion').
nom_continue(en, "Swift, Lemuel Gulliver's Travels.", 'Gulliver').
nom_continue(en, "View of Young Noah's sons.", 'Noah').
nom_continue(fr, "Les filles d'Orion Dupont.", 'Orion').
nom_continue(fr, "Le fils de Filippo de la Tour.", 'Filippo').
nom_continue(fr, "Le fils de Filippo d'Orléans.", 'Filippo').
nom_continue(fr, "Les fils de Pierre Noé.", 'Noé').
nom_entier(en, "The son of Filippo.", 'Filippo').
nom_entier(en, "The sons of Noah, Webster.", 'Noah').
nom_entier(en, "King Dion's wife.", 'Dion').
nom_entier(en, "Young Noah's sons.", 'Noah').
nom_entier(en, "Filippo's son Filippino.", 'Filippo').
nom_entier(en, "Noah's sons Shem.", 'Noah').
nom_entier(en, "Prophet Noah's sons.", 'Noah').
nom_entier(fr, "Les filles d'Orion.", 'Orion').
% les noms du relatum lus en entier
noms_du_relatum(L, T, Ns) :-
    lire(L, T, Fs),
    findall(N, ( member(relation(_, _, _, E2, _), Fs), member(nom(A, E2, N0, _), Fs), \+ memberchk(nom_incomplet(A), Fs),
                 ( memberchk(nom_sans_titre(A, N1), Fs) -> N = N1 ; N = N0 ) ),
            Ns0),
    sort(Ns0, Ns).

compiler(N, L, F) :-
    atom_concat_base(RI), load_files(RI, []),
    findall(F0, requetes_index:requete_compilee(N, L, _, requete(_, F0), _, _, _, _), [F1]),
    ( F1 = ou([nom(V, Ks)|_]), F1 \= ou([nom(_, _), nom(_, _)|_]) -> Nom = nom(V, Ks) ; Nom = F1 ),
    designation_relationnelle:ajouter_branches(N, L, Nom, F).
atom_concat_base(RI) :- base(Base), atom_concat(Base, '/requetes_index', RI).

% § 11 : les exemples anglais de la spécification, sur WordNet : le premier sens nominal sous person.n.01, ou non
de_personne(L, W) :-
    b_setval(interpretation_langue, L), interpretation:nom_de_personne(t(1, 1, W, W, 'NOUN', _, 0, root, _, _)).

:- begin_tests(dr_base, [condition(base_presente), setup(charger)]).

test(nom_de_personne, forall(member(W, [wife, son, daughter, mother]))) :- assertion(de_personne(en, W)).
test(pas_un_nom_de_personne, forall(member(W, [study, figure, head, image, model, subject, painting, zzzz]))) :-
    assertion(\+ de_personne(en, W)).

% § 12, français : au moins un des synsets nominaux de premier rang (ex aequo : enfant, roi, maître, modèle, sujet)
test(nom_de_personne_fr, forall(member(W, [femme, fils, 'mère', fille, enfant, roi, 'maître', 'modèle', sujet]))) :-
    assertion(de_personne(fr, W)).
% « reine » : son premier rang est l'insecte ; limite déclarée, comme « queen »
test(pas_un_nom_de_personne_fr, forall(member(W, [reine, 'étude', figure, 'tête', image, portrait, porte, maison, zzzz]))) :-
    assertion(\+ de_personne(fr, W)).
test(queen, fail) :- de_personne(en, queen).
% § 12, défaut bloquant : seuls les synsets nominaux de WOLF sont lus (« porte » et « maison » en ont de verbaux, dont la
% hiérarchie de WordNet 3.0 a un cycle)
test(synsets_nominaux_seulement, forall(member(W, [porte, maison]))) :-
    aggregate_all(count, ( ressources:wolf(S, W), S // 100000000 =\= 1 ), NonNominaux), assertion(NonNominaux > 0),
    findall(S, interpretation:synset_du_mot(fr, W, S), Ss), assertion(Ss \== []),
    forall(member(S, Ss), assertion(S // 100000000 =:= 1)).
% non-régression : des compléments emboîtés se lisent (débordement de pile de 13334b76 à b130765c) ; deux relations au moins
test(complements_emboites, forall(member(L-T-N, [fr-"La porte de la maison de Noé."-2,
                                                 fr-"La porte de la maison du fils de Noé."-3,
                                                 en-"The door of the house of Noah."-2,
                                                 en-"The door of the house of Noah's son."-3]))) :-
    lire(L, T, Fs), aggregate_all(count, member(relation(_, _, _, _, _), Fs), Nr), assertion(Nr == N).

test(lecteur, forall(phrase_lue(L, T, A))) :- traits(L, T, A).
test(nom_qui_continue, forall(nom_continue(L, T, X))) :- noms_du_relatum(L, T, Ns), assertion(\+ memberchk(X, Ns)).
test(nom_entier, forall(nom_entier(L, T, X))) :- noms_du_relatum(L, T, Ns), assertion(memberchk(X, Ns)).
% la jonction de R-P3 est rétablie (§ 9, Q-3 retiré) : le référent de la tête reçoit le nom de la suite, et la branche
% s'y ajoute
test(jonction, forall(member(L-T-J, [en-"The sons of Noah."-'sons of Noah', en-"Noah's sons."-'Noah\'s sons',
                                     fr-"La femme de Dion."-'femme de Dion']))) :-
    lire(L, T, Fs), oedipamaas:options_de_lecture(ctx{genre: inconnu, strict: false}, doc{genre: inconnu}, _, Os),
    assertion(memberchk(noms_relationnels(true), Os)),
    findall(N, ( member(nom(_, E, N, _), Fs), memberchk(relation(_, E, _, _, _), Fs) ), Ns), assertion(Ns == [J]).
test(option_du_chemin_du_noyau) :-
    oedipamaas:options_de_lecture(ctx{genre: inconnu, strict: false}, doc{genre: inconnu}, _, Os),
    assertion(memberchk(designation_relationnelle(true), Os)).

test(compilation_en) :-
    compiler('11I62(NOAH\'S SONS)', en, F),
    F = ou([nom(v(p), _), relationnelle(v(p), r(Nb, Tete, _, _), _, [_, _, nom(_, KsX)])]),
    assertion(Nb == pluriel), assertion(Tete == son), assertion(KsX == ['NOAH']).
test(compilation_fr) :-
    compiler('98C(DION\'S WIFE)', fr, F),
    F = ou([_, relationnelle(_, r(Nb, Tete, Tetes, _), _, _)]),
    assertion(Nb == singulier), assertion(Tete == femme), assertion(Tetes == [wife]).
test(deverbaux) :-
    assertion(designation_relationnelle:deverbal(en, founder)),
    assertion(designation_relationnelle:deverbal(en, successor)),
    assertion(designation_relationnelle:deverbal(en, murderer)),
    forall(member(W, [martyr, father, mother, orphan, widow, son, wife, daughter, sister]),
           assertion(\+ designation_relationnelle:deverbal(en, W))).
test(nombre_de_la_tete) :-
    maplist(designation_relationnelle:nombre_de_la_tete, ['SONS', 'CHILDREN', 'MARTYRS', 'WIFE', 'SON'], Ns),
    assertion(Ns == [pluriel, pluriel, pluriel, singulier, singulier]).

:- end_tests(dr_base).
