/*  TESTS DE SPÉCIFICATION de la règle « état et attestation de chaque version d'un libellé » (option C de VER-26),
    écrits d'après SPEC_VERSIONS.md v0.1 du 31/12, § 1.1 à 1.6 (/home/user/donnees/versions_ver26_3112/), et l'interface
    convenue du module oedipamaas/socle/versions_libelle.pl. Écrits sans lire ce module ni les modifications de
    codage.pl ; les attendus ne viennent jamais du code testé. Aucune base : les faits (iconclass:libelle/3,
    defauts_ressource:defaut_ressource/4, requetes_index:requete_compilee/8) sont écrits ici, sur des notations et des
    langues fictives (aa, bb, cc) ou les langues de l'édition (fr, en, de), qui ne sont ici que des atomes.

    GROUPES (préfixe vl_).
      vl_langues      § 1.1  les langues viennent de iconclass:libelle/3
      vl_etats        § 1.1  les quatre états, leur priorité, le texte identique signalé
      vl_decision     § 1.3  seule, attestée, non établie
      vl_attestation  § 1.2  une langue, une signature ; l'exclusion
      vl_politique    § 1.2  vide par défaut ; entrées mal formées
      vl_plafond      § 1.4  seul etabli est plafonné
      vl_symetrie     § 1.6  permuter deux langues permute le résultat (graine)
      vl_monotonie    § 1.4  la règle ne peut que retirer des etabli (graine)
      vl_source       § 1.6  aucune langue nommée dans le module (commentaires exclus)
      vl_codage       § 1.4  de bout en bout, par codage:coder/5
      vl_sortie       § 1.4, A8  la raison écrite par la sortie est admise par le validateur du protocole
      vl_raisons      A5, A6     les raisons des versions s'ajoutent aux autres ; l'erreur sans cause reste
      vl_etat_du_registre A7     sans registre chargé ni absence déclarée, aucun statut etabli n'est examiné : erreur
      vl_registre     A7         oedipamaas:charger_noyau charge le registre de la base

    REVU d'après le § 3 (amendements v0.2, A1 à A8) : la politique porte
    version_attestee(Signature, L, notations(Ns), Qualification) (population figée) et version_exclue(N, L, Source) (A1) ; base sans langue : erreur (A2) ; notation sans libellé : non établie (A3) ; L_Q
    dans la liste quand elle fait défaut (A4) ; les raisons s'ajoutent (A5) ; l'erreur « établissable sans cause » reste
    (A6) ; registre chargé quand la politique des familles n'est pas vide (A7) ; vocabulaire du protocole (A8).
    CHOIX DE LECTURE : meme_texte liste les AUTRES langues ; le terme exact d'une Source n'est pas fixé : on demande qu'il
    contienne l'identifiant du défaut, ou la source de l'exclusion.

    GRAINE : OEDIPAMAAS_GRAINE_VERSIONS (défaut 20261231), écrite sur la sortie d'erreur.

    MUTANTS visés : M1 une version absente comptée contredite (vl_etats) ; M2 les versions non formalisées retirées de
    l'ensemble des versions qui bloquent (vl_decision, vl_codage) ; M3 une attestation valable pour toute langue
    (vl_attestation).  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(prolog_source)).
:- encoding(utf8).

:- dynamic iconclass:libelle/3.
:- dynamic defauts_ressource:defaut_ressource/4, defauts_ressource:defaut_ecarte/4.
:- dynamic requetes_index:requete_compilee/8.

:- use_module('../../oedipamaas/socle/versions_libelle').
:- use_module('../../oedipamaas/socle/signature_famille', [signature/3]).
:- use_module('../../oedipamaas/socle/codage').
:- use_module('../../oedipamaas/socle/requetes').
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module(connaissances_essai, []).
:- use_module(adaptation_04, [k04/3]).
:- use_module(inv_nec_relations, [k_de_test_fixe/1, k_de_test_cloture_attestee/1]).
:- use_module(libelles_d_essai, [declarer_sans_registre/0]).
:- use_module('../../oedipamaas/socle/alias_refutes', []).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module(library(filesex)).
:- use_module(library(prolog_wrap)).
:- consult(test_noyau_semantique).          % graphe_cas/2

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).

% la politique telle que le module la pose, avant qu'aucun test n'y touche
:- dynamic politique_au_chargement/1.
:- ( catch(versions_libelle:versions_attestees(_), E, true)
   ->  ( var(E) -> P = non_vide ; P = erreur(E) )
   ;   P = vide ),
   assertz(politique_au_chargement(P)).

% ================================================================================================================================
% Le monde d'essai
% ================================================================================================================================
% monde(Libelles, Defauts, Compilations, Entrees)
%   Libelles lib(N, L, Texte) ; Defauts def(N, L, Id) ; Compilations comp(N, L, Statut, Requete) ; Entrees : la politique

vider :-
    retractall(iconclass:libelle(_, _, _)),
    retractall(defauts_ressource:defaut_ressource(_, _, _, _)),
    retractall(defauts_ressource:defaut_ecarte(_, _, _, _)),
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    retractall(versions_libelle:versions_attestees(_)),
    retractall(codage:familles_justifiees(_)).

installer(monde(Libs, Defs, Comps, Entrees)) :-
    vider,
    forall(member(lib(N, L, T), Libs), assertz(iconclass:libelle(N, L, T))),
    forall(member(def(N, L, Id), Defs), assertz(defauts_ressource:defaut_ressource(N, L, Id, erreur_confirmee))),
    forall(member(comp(N, L, St, Q), Comps),
           assertz(requetes_index:requete_compilee(N, L, classe, Q, aucune, St, [], classe/1/[[type]]))),
    ( Entrees == [] -> true ; assertz(versions_libelle:versions_attestees(Entrees)) ),
    declarer_sans_registre.                                  % le monde d'essai n'a pas de registre des défauts, et le déclare

requete_type(N, Mot, requete(N, type(v(x), Mot))).
requete_autre(N, requete(N, et([type(v(x), arbre), propriete(v(x), vert)]))).
requete_z1(Q) :- requete_type('Z1', arbre, Q).

sig_type(S) :- requete_z1(Q), signature(classe, Q, S).
sig_autre(S) :- requete_autre('Z1', Q), signature(classe, Q, S).

% attestation(+Signature, +Langue, +Id, -Entree) ; une exclusion est une entrée à part : version_exclue(N, L, Source)
% la population est la notation du monde d'essai, Z1 ; attestation/5 la donne (la notation E1 du § 1.4)
attestation(S, L, Id, E) :- attestation(['Z1'], S, L, Id, E).
attestation(Ns, S, L, Id, version_attestee(S, L, notations(Ns), qualification(Id, '2026-12-31', 'docs/essai.md'))).
att(L, E) :- sig_type(S), atom_concat('Q-', L, Id), attestation(S, L, Id, E).

% simple(+Versions, +Defauts, +Entrees) : la notation Z1 ; Versions v(L, Texte, Statut), Statut : compilee | partielle |
% invalide | non_prise_en_charge | sans (aucune ligne compilée) ; Texte == absent : aucun libellé de Z1 en L (la langue
% reste dans l'édition par la notation TEMOIN)
simple(Vs, Defs, Entrees) :-
    requete_z1(Q),
    findall(lib('Z1', L, T), ( member(v(L, T, _), Vs), T \== absent ), Libs),
    findall(lib('TEMOIN', L, temoin), member(v(L, _, _), Vs), Temoins),
    append(Libs, Temoins, Libs1),
    findall(comp('Z1', L, St, Q), ( member(v(L, _, St), Vs), St \== sans ), Comps),
    findall(def('Z1', L, Id), member(L-Id, Defs), Ds),
    installer(monde(Libs1, Ds, Comps, Entrees)).

etats(Es) :- etats_des_versions('Z1', Es).
etat(L, E) :- etats(Es), memberchk(version(L, E, _), Es).
meme(L, Ms) :- etats(Es), memberchk(version(L, _, Ms0), Es), msort(Ms0, Ms).

decision(LQ, D) :- requete_z1(Q), decision_des_versions('Z1', LQ, classe, Q, D).

% une et une seule décision
decision_unique(LQ, D) :- findall(X, decision(LQ, X), Ds), assertion(Ds = [_]), Ds = [D].

non_etablie(D, Autres) :- D = versions_non_etablies(Ls), is_list(Ls), msort(Ls, Autres).

contient(Terme, Sous) :- sub_term(X, Terme), X == Sous, !.

% ================================================================================================================================
% § 1.1 les langues de l'édition
% ================================================================================================================================

:- begin_tests(vl_langues, [cleanup(vider)]).

test(les_langues_de_toutes_les_notations_sans_doublon) :-
    installer(monde([lib('Z1', aa, x), lib('Z1', bb, y), lib('Z2', aa, z), lib('Z3', zz, t)], [], [], [])),
    langues_de_l_edition(Ls), msort(Ls, S), assertion(S == [aa, bb, zz]).

test(une_langue_sans_libelle_n_est_pas_de_l_edition) :-
    requete_z1(Q),
    attestation(x, cc, a, _),
    installer(monde([lib('Z1', aa, x)], [def('Z1', bb, 'RES-1')], [comp('Z1', cc, compilee, Q)], [])),
    langues_de_l_edition(Ls), assertion(Ls == [aa]).

% A2 : une base sans aucune langue est une erreur, jamais une liste vide ni une décision
test(base_sans_langue_est_une_erreur, [error(existence_error(_, _))]) :-
    installer(monde([], [], [], [])),
    langues_de_l_edition(_).

test(base_sans_langue_ni_etats_ni_decision) :-
    installer(monde([], [], [], [])),
    catch(( etats(Es) -> R1 = etats(Es) ; R1 = echec ), error(E1, _), R1 = erreur(E1)),
    catch(( decision(aa, D) -> R2 = decision(D) ; R2 = echec ), error(E2, _), R2 = erreur(E2)),
    assertion(R1 = erreur(existence_error(_, _))), assertion(R2 = erreur(existence_error(_, _))).

% A3, A4 : une notation sans libellé dans aucune langue, dans une édition chargée
test(notation_sans_libelle_non_etablie, [forall(member(Att, [non, oui]))]) :-
    ( Att == oui -> att(aa, A), Es = [A] ; Es = [] ),
    simple([v(aa, absent, compilee), v(bb, absent, sans)], [], Es),
    decision_unique(aa, D), assertion(D == versions_non_etablies([aa-absente])).

test(l_edition_change_la_reponse_suit) :-
    installer(monde([lib('Z1', aa, x)], [], [], [])), langues_de_l_edition(L1), assertion(L1 == [aa]),
    installer(monde([lib('Z1', bb, x)], [], [], [])), langues_de_l_edition(L2), assertion(L2 == [bb]).

:- end_tests(vl_langues).

% ================================================================================================================================
% § 1.1 les états
% ================================================================================================================================

:- begin_tests(vl_etats, [cleanup(vider)]).

test(les_quatre_etats_liste_triee_une_entree_par_langue) :-
    simple([v(bb, deux, partielle), v(aa, un, compilee), v(dd, quatre, compilee), v(cc, absent, compilee)],
           [dd-'RES-9'], []),
    etats(Es),
    assertion(Es = [ version(aa, formalisee, []), version(bb, non_formalisee(partielle), []),
                     version(cc, absente, []), version(dd, contredite(_), []) ]),
    etat(dd, contredite(S)), assertion(ground(S)), assertion(contient(S, 'RES-9')).

test(absente_n_est_ni_contredite_ni_non_formalisee_meme_avec_defaut_et_compilation,
     [ forall(member(St, [compilee, partielle, sans])) ]) :-
    simple([v(aa, un, compilee), v(bb, absent, St)], [bb-'RES-2'], []),
    etat(bb, E), assertion(E == absente).

test(absente_exclue_reste_absente) :-
    att(bb, A),
    simple([v(aa, un, compilee), v(bb, absent, compilee)], [], [A, version_exclue('Z1', bb, src_excl)]),
    etat(bb, E), assertion(E == absente).

test(libelle_de_blancs_seuls_absent, [ forall(member(T, ['', ' ', '   ', '\t \n'])) ]) :-
    simple([v(aa, un, compilee), v(bb, T, compilee)], [bb-'RES-3'], []),
    etat(bb, E), assertion(E == absente).

test(un_caractere_entre_des_blancs_est_un_libelle) :-
    simple([v(aa, '  x  ', compilee)], [], []),
    etat(aa, E), assertion(E == formalisee).

test(un_libelle_vide_et_un_non_vide_la_version_est_presente) :-
    requete_z1(Q),
    installer(monde([lib('Z1', aa, ''), lib('Z1', aa, un)], [], [comp('Z1', aa, compilee, Q)], [])),
    etats(Es), assertion(Es = [version(aa, formalisee, _)]).

test(non_formalisee_porte_le_statut_de_compilation,
     [ forall(member(St, [partielle, invalide, non_prise_en_charge])) ]) :-
    simple([v(aa, un, St)], [], []),
    etat(aa, E), assertion(E == non_formalisee(St)).

test(non_formalisee_langue_sans_compilation) :-
    simple([v(aa, un, compilee), v(bb, deux, sans)], [], []),
    etat(bb, E), assertion(E == non_formalisee(langue_sans_compilation)).

test(sans_ligne_pour_cette_notation_dans_une_langue_compilee_ailleurs_jamais_formalisee) :-
    requete_type('Z2', arbre, Q2),
    installer(monde([lib('Z1', aa, un), lib('Z2', aa, autre)], [], [comp('Z2', aa, compilee, Q2)], [])),
    etat(aa, E), assertion(E = non_formalisee(_)).

test(la_compilation_d_une_autre_langue_ne_vaut_rien) :-
    simple([v(aa, un, compilee), v(bb, un, partielle)], [], []),
    etat(bb, E), assertion(E == non_formalisee(partielle)).

test(contredite_prime_sur_le_statut, [ forall(member(St, [compilee, partielle, invalide, sans])) ]) :-
    simple([v(aa, un, St)], [aa-'RES-4'], []),
    etat(aa, E), assertion(E = contredite(_)).

test(plusieurs_defauts_un_seul_etat) :-
    simple([v(aa, un, compilee)], [aa-'RES-4', aa-'RES-5'], []),
    etats(Es), assertion(Es = [version(aa, contredite(_), [])]).

test(le_defaut_d_une_autre_langue_ou_notation_ne_contredit_pas) :-
    requete_z1(Q),
    installer(monde([lib('Z1', aa, un), lib('Z1', bb, deux), lib('Z2', aa, un)],
                    [def('Z1', bb, 'RES-6'), def('Z2', aa, 'RES-7')], [comp('Z1', aa, compilee, Q)], [])),
    etat(aa, E), assertion(E == formalisee).

test(un_defaut_ecarte_n_est_pas_un_defaut_etabli) :-
    simple([v(aa, un, compilee)], [], []),
    assertz(defauts_ressource:defaut_ecarte('Z1', aa, 'RES-8', mot_commun)),
    etat(aa, E), assertion(E == formalisee).

% A1 : une exclusion vaut sans attestation, avec une attestation de sa signature ou d'une autre
test(exclusion_contredit_avec_sa_source_quelle_que_soit_la_signature,
     [ forall(member(Att, [aucune, meme_signature, autre_signature])) ]) :-
    (   Att == aucune -> Es = [] ; ( Att == meme_signature -> sig_type(S) ; sig_autre(S) ), attestation(S, aa, q, A), Es = [A] ),
    simple([v(aa, un, compilee), v(bb, deux, compilee)], [], [version_exclue('Z1', aa, src_excl)|Es]),
    etat(aa, E), assertion(E = contredite(_)), E = contredite(Src), assertion(contient(Src, src_excl)),
    etat(bb, Eb), assertion(Eb == formalisee),
    decision_unique(aa, D), assertion(D = versions_non_etablies(_)).

test(exclusion_d_une_autre_notation_sans_effet) :-
    simple([v(aa, un, compilee)], [], [version_exclue('Z2', aa, src_excl)]),
    etat(aa, E), assertion(E == formalisee).

test(exclusion_dans_une_autre_langue_sans_effet) :-
    simple([v(aa, un, compilee), v(bb, deux, compilee)], [], [version_exclue('Z1', bb, src_excl)]),
    etat(aa, E), assertion(E == formalisee).

% le texte identique : signalé, sans changer l'état
test(meme_texte_signale_les_autres_langues_de_texte_exactement_egal) :-
    simple([v(aa, 'Un texte', compilee), v(bb, 'Un texte', sans), v(cc, 'un texte', compilee),
            v(dd, 'Un texte ', compilee), v(ee, 'Un texte', compilee)], [], []),
    meme(aa, Ma), assertion(Ma == [bb, ee]),
    meme(bb, Mb), assertion(Mb == [aa, ee]),
    meme(cc, Mc), assertion(Mc == []),
    meme(dd, Md), assertion(Md == []).

test(meme_texte_ne_change_pas_l_etat) :-
    simple([v(aa, t, compilee), v(bb, t, sans), v(cc, t, compilee)], [cc-'RES-4'], []),
    etat(aa, Ea), etat(bb, Eb), etat(cc, Ec),
    assertion(Ea == formalisee), assertion(Eb == non_formalisee(langue_sans_compilation)),
    assertion(Ec = contredite(_)).

test(le_texte_d_une_autre_notation_ne_compte_pas) :-
    requete_z1(Q),
    installer(monde([lib('Z1', aa, un), lib('Z1', bb, deux), lib('Z2', bb, un)], [], [comp('Z1', aa, compilee, Q)], [])),
    meme(aa, M), assertion(M == []).

:- end_tests(vl_etats).

% ================================================================================================================================
% § 1.3 la décision
% ================================================================================================================================

:- begin_tests(vl_decision, [cleanup(vider)]).

test(seule_version_presente_et_formalisee) :-
    simple([v(aa, un, compilee), v(bb, absent, compilee), v(cc, ' ', sans)], [], []),
    decision_unique(aa, D), assertion(D == versions_etablies(seule)).

% le défaut d'une langue absente n'est pas une version présente
test(seule_malgre_un_defaut_sur_une_version_absente) :-
    simple([v(aa, un, compilee), v(bb, absent, compilee)], [bb-'RES-2'], []),
    decision_unique(aa, D), assertion(D == versions_etablies(seule)).

test(toute_autre_version_presente_bloque,
     [ forall(member(cas(St, Def, Attendu),
                     [ cas(compilee, [], formalisee),
                       cas(partielle, [], non_formalisee(partielle)),
                       cas(sans, [], non_formalisee(langue_sans_compilation)),
                       cas(compilee, [bb-'RES-4'], contredite(_)) ])) ]) :-
    simple([v(aa, un, compilee), v(bb, deux, St), v(cc, absent, compilee)], Def, []),
    decision_unique(aa, D),
    assertion(non_etablie(D, [_]) ), non_etablie(D, [bb-E]),
    assertion(subsumes_term(Attendu, E)),
    etat(bb, E2), assertion(E == E2).

test(chaque_autre_version_presente_est_listee_les_absentes_non) :-
    simple([v(aa, un, compilee), v(bb, deux, compilee), v(cc, trois, sans), v(dd, quatre, invalide),
            v(ee, absent, compilee)], [], []),
    decision_unique(aa, D),
    assertion(non_etablie(D, [bb-formalisee, cc-non_formalisee(langue_sans_compilation), dd-non_formalisee(invalide)])).

test(texte_identique_sans_effet_sur_la_decision) :-
    simple([v(aa, t, compilee), v(bb, t, compilee)], [], []), decision_unique(aa, D1),
    simple([v(aa, t, compilee), v(bb, u, compilee)], [], []), decision_unique(aa, D2),
    assertion(D1 == D2), assertion(non_etablie(D1, [bb-formalisee])).

test(texte_identique_ne_fait_pas_profiter_de_l_attestation_de_l_autre) :-
    att(bb, A),
    simple([v(aa, t, compilee), v(bb, t, compilee)], [], [A]),
    decision_unique(aa, D), assertion(D = versions_non_etablies(_)).

% L_Q défaillante : jamais établie, seule ou attestée
test(lq_contredite_jamais_etablie, [ forall(member(Att-Autre, [non-absent, oui-absent, non-deux, oui-deux])) ]) :-
    ( Att == oui -> att(aa, A), Es = [A] ; Es = [] ),
    simple([v(aa, un, compilee), v(bb, Autre, compilee)], [aa-'RES-4'], Es),
    decision_unique(aa, D), assertion(D = versions_non_etablies(_)), D = versions_non_etablies(Ls),
    assertion(memberchk(aa-contredite(_), Ls)).

test(lq_non_formalisee_jamais_etablie,
     [ forall(( member(St, [partielle, invalide, non_prise_en_charge, sans]), member(Att, [non, oui]) )) ]) :-
    ( Att == oui -> att(aa, A), Es = [A] ; Es = [] ),
    simple([v(aa, un, St)], [], Es),
    decision_unique(aa, D), assertion(D = versions_non_etablies([aa-non_formalisee(_)])).

test(lq_absente_ou_hors_edition_jamais_etablie, [ forall(member(LQ, [bb, zz])) ]) :-
    att(LQ, A),
    simple([v(aa, un, compilee), v(bb, absent, compilee)], [], [A]),
    decision_unique(LQ, D), assertion(D = versions_non_etablies(_)), D = versions_non_etablies(Ls),
    assertion(memberchk(LQ-absente, Ls)), assertion(memberchk(aa-formalisee, Ls)).

test(lq_defaillante_les_autres_versions_restent_listees) :-
    simple([v(aa, un, partielle), v(bb, deux, compilee), v(cc, absent, sans)], [], []),
    decision_unique(aa, versions_non_etablies(Ls0)), msort(Ls0, Ls),
    assertion(Ls == [aa-non_formalisee(partielle), bb-formalisee]).

% le sens d'appel : une décision établie demandée en entrée échoue quand la décision n'est pas établie
test(pas_de_decision_etablie_par_un_argument_lie) :-
    simple([v(aa, un, compilee), v(bb, deux, compilee)], [], []),
    assertion(\+ decision(aa, versions_etablies(_))).

:- end_tests(vl_decision).

% ================================================================================================================================
% § 1.2 l'attestation
% ================================================================================================================================

:- begin_tests(vl_attestation, [cleanup(vider)]).

test(lq_attestee_les_autres_ne_bloquent_plus_quel_que_soit_leur_etat) :-
    att(aa, A),
    simple([v(aa, un, compilee), v(bb, deux, compilee), v(cc, trois, sans), v(dd, quatre, partielle),
            v(ee, cinq, compilee)], [ee-'RES-4'], [A]),
    decision_unique(aa, D), assertion(D == versions_etablies(attestee('Q-aa'))).

test(lq_attestee_et_seule_la_decision_est_attestee) :-
    att(aa, A),
    simple([v(aa, un, compilee)], [], [A]),
    decision_unique(aa, D), assertion(D == versions_etablies(attestee('Q-aa'))).

test(l_attestation_ne_vaut_que_pour_sa_langue) :-
    att(aa, A),
    simple([v(aa, un, compilee), v(bb, deux, compilee)], [], [A]),
    decision_unique(aa, Da), assertion(Da == versions_etablies(attestee('Q-aa'))),
    decision_unique(bb, Db), assertion(non_etablie(Db, [aa-formalisee])).

test(l_attestation_d_une_langue_tierce_ne_couvre_pas) :-
    att(cc, A),
    simple([v(aa, un, compilee), v(bb, deux, compilee), v(cc, trois, compilee)], [], [A]),
    decision_unique(aa, D), assertion(D = versions_non_etablies(_)).

test(l_attestation_ne_vaut_que_pour_sa_signature) :-
    sig_autre(S), sig_type(S0), assertion(S \== S0),
    attestation(S, aa, 'Q-autre', A),
    simple([v(aa, un, compilee), v(bb, deux, compilee)], [], [A]),
    decision_unique(aa, D), assertion(D = versions_non_etablies(_)).

% la signature porte le type du libellé : la même formule sous un autre type n'est pas couverte
test(la_signature_porte_le_type_du_libelle) :-
    att(aa, A),
    simple([v(aa, un, compilee), v(bb, deux, compilee)], [], [A]),
    requete_z1(Q),
    decision_des_versions('Z1', aa, scene, Q, D), assertion(D = versions_non_etablies(_)).

% la signature abstrait les mots : une requête de même forme, d'un autre mot, est couverte
test(meme_signature_autre_mot_couvert) :-
    att(aa, A),
    requete_type('Z1', fleuve, Q),
    installer(monde([lib('Z1', aa, un), lib('Z1', bb, deux)], [], [comp('Z1', aa, compilee, Q)], [A])),
    decision_des_versions('Z1', aa, classe, Q, D), assertion(D == versions_etablies(attestee('Q-aa'))).

test(plusieurs_entrees_et_plusieurs_clauses_celle_qui_couvre_est_nommee) :-
    att(bb, B), sig_autre(S), attestation(S, aa, 'Q-autre', C), att(aa, A),
    simple([v(aa, un, compilee), v(bb, deux, compilee)], [], [B, C]),
    assertz(versions_libelle:versions_attestees([A])),
    decision_unique(aa, D), assertion(D == versions_etablies(attestee('Q-aa'))),
    decision_unique(bb, E), assertion(E == versions_etablies(attestee('Q-bb'))).

test(notation_exclue_non_couverte_et_contredite) :-
    att(aa, A),
    simple([v(aa, un, compilee), v(bb, deux, compilee)], [], [A, version_exclue('Z1', aa, src_excl)]),
    decision_unique(aa, D), assertion(D = versions_non_etablies(_)).

test(notation_exclue_et_seule_jamais_etablie) :-
    att(aa, A),
    simple([v(aa, un, compilee)], [], [A, version_exclue('Z1', aa, src_excl)]),
    decision_unique(aa, D), assertion(D = versions_non_etablies(_)).

% exclure est toujours sûr : quel que soit l'ordre des entrées, et avec plusieurs clauses
test(une_exclusion_l_emporte_sur_une_attestation_qui_couvre, [ forall(member(Ordre, [1, 2, clauses])) ]) :-
    att(aa, A), B = version_exclue('Z1', aa, src_excl),
    ( Ordre == 1 -> Es = [A, B] ; Ordre == 2 -> Es = [B, A] ; Es = [A] ),
    simple([v(aa, un, compilee), v(bb, deux, compilee)], [], Es),
    ( Ordre == clauses -> assertz(versions_libelle:versions_attestees([B])) ; true ),
    decision_unique(aa, D), assertion(D = versions_non_etablies(_)).

test(l_exclusion_d_une_autre_notation_ne_retire_rien) :-
    att(aa, A),
    simple([v(aa, un, compilee), v(bb, deux, compilee)], [],
           [A, version_exclue('Z2', aa, src_excl), version_exclue('Z1(+1)', aa, src2)]),
    decision_unique(aa, D), assertion(D == versions_etablies(attestee('Q-aa'))).

:- end_tests(vl_attestation).

% ================================================================================================================================
% § 1.2 la politique
% ================================================================================================================================

:- begin_tests(vl_politique, [cleanup(vider)]).

test(vide_par_defaut) :-
    politique_au_chargement(P), assertion(P == vide),
    assertion(predicate_property(versions_libelle:versions_attestees(_), dynamic)).

test(une_politique_d_une_liste_vide_vaut_politique_vide) :-
    simple([v(aa, un, compilee), v(bb, deux, compilee)], [], []),
    assertz(versions_libelle:versions_attestees([])),
    decision_unique(aa, D), assertion(D = versions_non_etablies(_)).

mauvaise(ancienne_forme_a_exclusions, versions_attestees([version_attestee(S, aa, [], Q)])) :- sig_type(S), qualif(Q).
mauvaise(attestation_sans_qualification, versions_attestees([version_attestee(S, aa)])) :- sig_type(S).
mauvaise(ancienne_forme_sans_population, versions_attestees([version_attestee(S, aa, Q)])) :- sig_type(S), qualif(Q).
mauvaise(entree_atome,           versions_attestees([n_importe_quoi])).
mauvaise(entree_variable,        versions_attestees([_])).
mauvaise(signature_atome,        versions_attestees([version_attestee(classe, aa, notations(['Z1']), Q)])) :- qualif(Q).
mauvaise(signature_non_canonique, versions_attestees([version_attestee("signature(classe,type(x,y))", aa, notations(['Z1']), Q)])) :- qualif(Q).
mauvaise(langue_libre,           versions_attestees([version_attestee(S, _, notations(['Z1']), Q)])) :- sig_type(S), qualif(Q).
mauvaise(langue_chaine,          versions_attestees([version_attestee(S, "aa", notations(['Z1']), Q)])) :- sig_type(S), qualif(Q).
mauvaise(qualification_arite,    versions_attestees([version_attestee(S, aa, notations(['Z1']), qualification(a, b))])) :- sig_type(S).
mauvaise(qualification_atome,    versions_attestees([version_attestee(S, aa, notations(['Z1']), mesure)])) :- sig_type(S).
mauvaise(qualification_id_libre, versions_attestees([version_attestee(S, aa, notations(['Z1']), qualification(_, d, r))])) :- sig_type(S).
mauvaise(exclusion_sans_source,  versions_attestees([version_exclue('Z1', aa)])).
mauvaise(exclusion_notation_libre,  versions_attestees([version_exclue(_, aa, src)])).
mauvaise(exclusion_notation_nombre, versions_attestees([version_exclue(12, aa, src)])).
mauvaise(exclusion_langue_libre,    versions_attestees([version_exclue('Z1', _, src)])).
mauvaise(exclusion_langue_chaine,   versions_attestees([version_exclue('Z1', "aa", src)])).
mauvaise(exclusion_source_libre,    versions_attestees([version_exclue('Z1', aa, _)])).
mauvaise(exclusion_source_vide,     versions_attestees([version_exclue('Z1', aa, '')])).
mauvaise(pas_une_liste,          versions_attestees(E)) :- att(aa, E).
% une entrée mal formée d'une autre langue que L_Q est aussi une erreur, à côté d'une entrée valide qui couvre
mauvaise(mal_formee_hors_sujet,  versions_attestees([A, version_exclue('Z2', bb)])) :- att(aa, A).

qualif(qualification(id, '2026-12-31', 'docs/essai.md')).

test(entree_mal_formee_est_une_erreur, [ forall(mauvaise(Nom, Clause)) ]) :-
    simple([v(aa, un, compilee), v(bb, deux, compilee)], [], []),
    assertz(versions_libelle:Clause),
    catch(( decision(aa, D) -> R = decision(D) ; R = echec ), error(E, _), R = erreur(E)),
    assertion((Nom-R) = (Nom-erreur(_))).

test(les_entrees_bien_formees_du_montage_ne_levent_rien) :-
    att(aa, A),
    simple([v(aa, un, compilee), v(bb, deux, compilee)], [], [A, version_exclue('Z2', aa, src)]),
    decision_unique(aa, D), assertion(D == versions_etablies(attestee('Q-aa'))).

:- end_tests(vl_politique).

% ================================================================================================================================
% § 1.4 le plafond
% ================================================================================================================================

statut_autre(S) :-
    member(S, [etablissable, candidat, conditionnel, conditionnel_par_derivation, rejete_par_le_verificateur, contradictoire,
               non_certifie, suffisante_ecartee, incomplet, sans_suffisante, suffisante_mal_formee]).
decision_ex(versions_etablies(seule)).
decision_ex(versions_etablies(attestee(id))).
decision_ex(versions_non_etablies([])).
decision_ex(versions_non_etablies([bb-formalisee])).

plafonds(D, S0, Ss) :- findall(S, plafond_des_versions(D, S0, S), Ss).

:- begin_tests(vl_plafond).

test(etabli_non_etabli_par_les_versions_devient_etablissable,
     [ forall(( decision_ex(D), D = versions_non_etablies(_) )) ]) :-
    plafonds(D, etabli, Ss), assertion(Ss == [etablissable]).

test(etabli_reste_etabli_quand_les_versions_sont_etablies, [ forall(( decision_ex(D), D = versions_etablies(_) )) ]) :-
    plafonds(D, etabli, Ss), assertion(Ss == [etabli]).

test(les_autres_statuts_sont_inchanges, [ forall(( decision_ex(D), statut_autre(S0) )) ]) :-
    plafonds(D, S0, Ss), assertion(Ss == [S0]).

test(pas_d_etabli_par_un_argument_lie) :-
    assertion(\+ plafond_des_versions(versions_non_etablies([bb-formalisee]), etabli, etabli)).

:- end_tests(vl_plafond).

% ================================================================================================================================
% Générateur : des mondes aléatoires sur la notation Z1
% ================================================================================================================================

graine(G) :-
    ( getenv('OEDIPAMAAS_GRAINE_VERSIONS', T), atom_number(T, G0), integer(G0) -> G = G0 ; G = 20261231 ).
semer(Nom) :-
    graine(G), format(user_error, "test_versions_libelle_spec, ~w : graine ~d (OEDIPAMAAS_GRAINE_VERSIONS)~n", [Nom, G]),
    set_random(seed(G)).

langue_gen(aa). langue_gen(bb). langue_gen(cc). langue_gen(fr). langue_gen(en).

chance(P) :- random(X), X < P.

% un monde g(Versions, Defauts, Entrees, LQ) ; LQ porte toujours un libellé (c'est par sa définition que le code est prouvé)
monde_gen(g(Vs, Defs, Es, LQ)) :-
    findall(L, langue_gen(L), Ls0), random_permutation(Ls0, Ls1), random_between(1, 5, K), length(Ls, K), append(Ls, _, Ls1),
    random_member(LQ, Ls),
    maplist(version_gen(LQ), Ls, Vs),
    findall(L-'RES-G', ( member(L, Ls), ( L == LQ -> chance(0.08) ; chance(0.15) ) ), Defs),
    random_between(0, 3, NE), length(Es, NE), maplist(entree_gen(LQ, Ls), Es).

version_gen(LQ, L, v(L, T, St)) :-
    (   L == LQ -> random_member(T, [un, deux, trois]) ; random_member(T, [un, deux, trois, absent, ' ', un, deux]) ),
    (   L == LQ, chance(0.75) -> St = compilee ; random_member(St, [compilee, compilee, partielle, invalide, sans]) ).

entree_gen(LQ, Ls, E) :-
    ( chance(0.7) -> L = LQ ; random_member(L, Ls) ),
    (   chance(0.75)
    ->  ( chance(0.8) -> sig_type(S) ; sig_autre(S) ),
        random_between(1, 1000000, I), atom_concat('Q-', I, Id), attestation(S, L, Id, E)
    ;   random_member(N, ['Z1', 'Z1', 'Z2']), E = version_exclue(N, L, src_g)
    ).

poser(g(Vs, Defs, Es, _)) :- simple(Vs, Defs, Es).

% un échec de decision_des_versions/5 est une erreur du test, jamais un essai écarté en silence
decider(M, D) :- M = g(_, _, _, LQ), poser(M), ( decision(LQ, D0) -> D = D0 ; throw(decision_en_echec(M)) ).

etablie(versions_etablies(_)).

% l'attendu du § 1.1 à 1.3 pour un monde engendré, sans rien lire du code : L_Q est formalisée si son libellé n'est pas
% blanc, sa définition compilée, sans défaut ni exclusion nommée par une attestation de sa langue et de sa signature
formalisee_certaine(g(Vs, Defs, Es, LQ)) :-
    memberchk(v(LQ, T, compilee), Vs), T \== absent, T \== ' ',
    \+ memberchk(LQ-_, Defs),
    \+ memberchk(version_exclue('Z1', LQ, _), Es).
autre_presente(g(Vs, _, _, LQ)) :- member(v(L, T, _), Vs), L \== LQ, T \== absent, T \== ' ', !.
couverte(g(_, _, Es, LQ)) :- sig_type(S), member(version_attestee(S, LQ, _, _), Es), !.

% ================================================================================================================================
% § 1.1 à 1.3 : propriété générale (oracle écrit ici d'après la spécification)
% ================================================================================================================================

:- begin_tests(vl_regle_generale, [cleanup(vider)]).

test(decision_conforme_a_la_regle_sur_des_mondes_engendres) :-
    semer(regle),
    findall(M-D-Att,
            ( between(1, 2400, _), monde_gen(M), attendu(M, Att), decider(M, D), \+ conforme(Att, D) ),
            Ecarts),
    length(Ecarts, NE),
    ( Ecarts = [E|_] -> format(user_error, "~d écarts ; le premier : ~q~n", [NE, E]) ; true ),
    assertion(NE == 0).

% l'attendu : attestée, seule, ou non établie avec les langues bloquantes (A4 : L_Q comprise quand elle fait défaut)
attendu(M, Att) :-
    (   formalisee_certaine(M), couverte(M) -> Att = attestee
    ;   formalisee_certaine(M), \+ autre_presente(M) -> Att = seule
    ;   M = g(Vs, _, _, LQ),
        findall(L, ( member(v(L, T, _), Vs), L \== LQ, T \== absent, T \== ' ' ), Autres),
        ( formalisee_certaine(M) -> Ls = Autres ; Ls = [LQ|Autres] ),
        msort(Ls, Tri), Att = non(Tri)
    ).
conforme(attestee, versions_etablies(attestee(_))).
conforme(seule, versions_etablies(seule)).
conforme(non(Ls), versions_non_etablies(Bs)) :- pairs_keys(Bs, K0), msort(K0, K), K == Ls.

test(politique_vide_jamais_etabli_quand_une_autre_version_est_presente_1000) :-
    semer(politique_vide),
    Compte = c(0),
    forall(between(1, 3000, _),
           (   monde_gen(g(Vs, Defs, _, LQ)), M = g(Vs, Defs, [], LQ), autre_presente(M)
           ->  decider(M, D), plafond_des_versions(D, etabli, S),
               assertion((M-D-S) = (_-versions_non_etablies(_)-etablissable)),
               arg(1, Compte, C0), C is C0 + 1, nb_setarg(1, Compte, C)
           ;   true
           )),
    arg(1, Compte, N), assertion(N >= 1000).

:- end_tests(vl_regle_generale).

% ================================================================================================================================
% § 1.6 la symétrie
% ================================================================================================================================

echange(A, B, T0, T) :-
    (   T0 == A -> T = B
    ;   T0 == B -> T = A
    ;   compound(T0) -> compound_name_arguments(T0, F, As0), maplist(echange(A, B), As0, As), compound_name_arguments(T, F, As)
    ;   T = T0
    ).

% la forme comparable d'un résultat : les listes dont l'ordre suit les noms de langue sont retriées
normal(etats(Es0), etats(Es)) :- !,
    maplist([version(L, E, M0), version(L, E, M)]>>msort(M0, M), Es0, Es1), msort(Es1, Es).
normal(versions_non_etablies(Ls0), versions_non_etablies(Ls)) :- !, msort(Ls0, Ls).
normal(D, D).

observer(M, etats(Es)-D) :- decider(M, D0), normal(D0, D), etats(Es0), normal(etats(Es0), etats(Es)).

:- begin_tests(vl_symetrie, [cleanup(vider)]).

test(permuter_deux_langues_permute_le_resultat_1500) :-
    semer(symetrie),
    Faux = c(0),
    forall(between(1, 1500, _),
           ( monde_gen(M), random_member(A-B, [aa-bb, aa-cc, bb-fr, fr-en, cc-en]),
             observer(M, O), echange(A, B, M, M2), observer(M2, O2),
             echange(A, B, O, O1), O1 = E1-D1, normal(E1, E1n), normal(D1, D1n),
             (   O2 == E1n-D1n -> true
             ;   arg(1, Faux, F0), F is F0 + 1, nb_setarg(1, Faux, F),
                 ( F =:= 1 -> format(user_error, "asymétrie ~w/~w : ~q~n donne ~q~n et ~q~n", [A, B, M, O, O2]) ; true )
             ) )),
    arg(1, Faux, N), assertion(N == 0).

% le témoin : la permutation n'est pas sans effet (le test ci-dessus ne serait pas vide de sens si L_Q ne bougeait pas)
test(la_permutation_change_bien_le_resultat) :-
    att(aa, A),
    M = g([v(aa, un, compilee), v(bb, deux, sans)], [], [A], aa),
    observer(M, _-D), assertion(D == versions_etablies(attestee('Q-aa'))),
    M2 = g([v(aa, un, compilee), v(bb, deux, sans)], [], [A], bb),
    observer(M2, _-D2), assertion(D2 = versions_non_etablies(_)).

:- end_tests(vl_symetrie).

% ================================================================================================================================
% La monotonie
% ================================================================================================================================

% operation(+Nom, +Monde0, -Monde)  (échoue quand elle ne s'applique pas)
operation(ajout_version, g(Vs0, Defs, Es, LQ), g(Vs, Defs, Es, LQ)) :-
    findall(L, ( member(L, [aa, bb, cc, fr, en, zz]), L \== LQ, \+ ( member(v(L, T, _), Vs0), T \== absent, T \== ' ' ) ), Ls),
    Ls \== [], random_member(L, Ls),
    random_member(Texte, [un, deux, trois]), random_member(St, [compilee, partielle, sans]),
    ( select(v(L, _, _), Vs0, R) -> true ; R = Vs0 ),
    Vs = [v(L, Texte, St)|R].
operation(ajout_exclusion, g(Vs, Defs, Es, LQ), g(Vs, Defs, [version_exclue(Not, L, src_m)|Es], LQ)) :-
    findall(L0, member(v(L0, _, _), Vs), Ls), random_member(L, Ls),
    random_member(Not, ['Z1', 'Z1', 'Z2']).
operation(ajout_defaut, g(Vs, Defs, Es, LQ), g(Vs, [L-'RES-M'|Defs], Es, LQ)) :-
    findall(L0, member(v(L0, _, _), Vs), Ls), random_member(L, Ls).
operation(retrait_attestation, g(Vs, Defs, Es0, LQ), g(Vs, Defs, Es, LQ)) :-
    findall(I, nth1(I, Es0, version_attestee(_, _, _, _)), Is), Is \== [], random_member(I, Is),
    nth1(I, Es0, _, Es).

monotone(Op, M0, M1) :-
    decider(M0, D0), decider(M1, D1),
    (   etablie(D1), \+ etablie(D0)
    ->  format(user_error, "monotonie (~w) : ~q~n -> ~q~n avant ~q, après ~q~n", [Op, M0, M1, D0, D1]), fail
    ;   true
    ).

essais(Op, Nombre, Violations, Depuis_etablie, Retires) :-
    findall(r(Ok, A, B),
            ( between(1, Nombre, _), essai_applicable(Op, M0, M1),
              decider(M0, D0), decider(M1, D1),
              ( etablie(D1), \+ etablie(D0) -> Ok = M0-M1 ; Ok = ok ),
              ( etablie(D0) -> A = 1 ; A = 0 ),
              ( etablie(D0), \+ etablie(D1) -> B = 1 ; B = 0 ) ),
            Rs),
    length(Rs, Nombre),
    findall(V, ( member(r(V, _, _), Rs), V \== ok ), Violations),
    aggregate_all(sum(A), member(r(_, A, _), Rs), Depuis_etablie),
    aggregate_all(sum(B), member(r(_, _, B), Rs), Retires).

essai_applicable(Op, M0, M1) :-
    repeat, monde_gen(M), operation(Op, M, M2), !, M0 = M, M1 = M2.

:- begin_tests(vl_monotonie, [cleanup(vider)]).

% au moins 1 000 essais par opération, graine fixe ; et l'essai n'est pas vide (des codes établis avant, certains retirés)
test(ne_cree_jamais_un_etabli,
     [ forall(member(Op, [ajout_version, ajout_exclusion, ajout_defaut, retrait_attestation])) ]) :-
    semer(Op),
    essais(Op, 1200, Vs, Avant, Retires),
    length(Vs, NV),
    ( Vs = [V|_] -> format(user_error, "~w : ~d violations ; la première : ~q~n", [Op, NV, V]) ; true ),
    assertion(NV == 0),
    assertion(Avant >= 100), assertion(Retires >= 20).

% le contre-exemple de la v0.1, clos par A1 : retirer l'attestation n'efface pas l'exclusion
test(retirer_l_attestation_n_efface_pas_l_exclusion) :-
    att(aa, A), B = version_exclue('Z1', aa, src_excl),
    M0 = g([v(aa, un, compilee)], [], [A, B], aa),
    M1 = g([v(aa, un, compilee)], [], [B], aa),
    assertion(monotone(retrait_attestation, M0, M1)),
    decider(M1, D), assertion(D = versions_non_etablies(_)).

:- end_tests(vl_monotonie).

% ================================================================================================================================
% § 1.6 aucune langue nommée dans le module
% ================================================================================================================================

code_de_langue(C) :-
    member(C, [cz, de, en, es, fi, fr, hu, it, jp, nl, pl, pt, zh, français, anglais, allemand, italien, french, english,
               german, italian]).

% les langues nommées dans les termes d'un flux (les commentaires ne sont pas des termes) : atomes et chaînes, foncteurs
% compris, et les noms de module ou de fichier en _fr / _en
langues_nommees(Flux, Trouvees, NbTermes) :-
    lire_termes(Flux, Ts),
    length(Ts, NbTermes),
    findall(C, ( member(T, Ts), sub_term(X, T), nom_cite(X, C) ), Cs0), sort(Cs0, Trouvees).
lire_termes(Flux, Ts) :-
    prolog_read_source_term(Flux, T, _, []),
    ( T == end_of_file -> Ts = [] ; Ts = [T|R], lire_termes(Flux, R) ).
nom_cite(X, C) :-
    (   atom(X) -> A = X ; string(X) -> atom_string(A, X) ; compound(X) -> compound_name_arity(X, A, _) ),
    (   code_de_langue(A) -> C = A
    ;   member(S, ['_fr', '_en']), atom_concat(_, S, A) -> C = A
    ).

:- begin_tests(vl_source).

test(aucune_langue_nommee_dans_le_module) :-
    dossier_des_tests(D), atom_concat(D, '/../../oedipamaas/socle/versions_libelle.pl', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), langues_nommees(S, T, N), close(S)),
    assertion(N > 3),
    assertion(T == []).

test(le_controle_voit_une_langue_nommee) :-
    setup_call_cleanup(open_string("langues([fr, en]). a(X) :- X = \"de\". :- use_module(connaissances_fr).", S),
                       langues_nommees(S, T, _), close(S)),
    assertion(T == [connaissances_fr, de, en, fr]).

test(le_controle_ignore_les_commentaires_et_les_variables) :-
    setup_call_cleanup(open_string("% fr en de\n/* \"it\" */\na(De, En) :- De = En. b('la langue de la requete').", S),
                       langues_nommees(S, T, _), close(S)),
    assertion(T == []).

:- end_tests(vl_source).

% ================================================================================================================================
% § 1.4 de bout en bout : codage:coder/5
% ================================================================================================================================
% La notation d'essai 'E1' : suffisante « un lion », compilée dans la langue fictive « essai » du document ; les autres
% versions n'ont pas de compilation. La famille est approuvée dans codage (signature exacte, langue de la requête).

q_e1(requete('E1', type(v(x), lion))).

monde_codage(Autres, St, Defs, Entrees) :-
    q_e1(Q),
    findall(lib('E1', L, T), member(L-T, [essai-'a lion'|Autres]), Libs),
    installer(monde(Libs, Defs, [comp('E1', essai, St, Q)], Entrees)),
    codage:reindexer.

approuver :- q_e1(Q), signature(classe, Q, S), assertz(codage:familles_justifiees([famille_justifiee(S, essai)])).

att_e1(E) :- q_e1(Q), signature(classe, Q, S), attestation(['E1'], S, essai, 'Q-e1', E).

coder_e1(Code) :-
    graphe_cas([entite(e1, lion, p_1)], G), k04(connaissances_essai, [fr, essai], K),
    coder(essai, G, indexe, [k(K), normaliser(non)], R),
    memberchk(code('E1', S, Detail, Annexe), R),
    Code = code('E1', S, Detail, Annexe).

statut_e1(S) :- coder_e1(code(_, S, _, _)).

% les langues des versions qui bloquent le code de E1 : codage:versions_bloquantes/3 est l'accès que la livraison donne aux
% raisons version_non_etablie(L) (le terme rendu par coder/5 ne les porte pas)
raisons_e1(Ls) :- codage:versions_bloquantes('E1', essai, Bs), pairs_keys(Bs, Ls0), msort(Ls0, Ls).

nettoyer_codage :- vider, codage:reindexer.

:- begin_tests(vl_codage, [cleanup(nettoyer_codage)]).

test(seule_version_famille_approuvee_etabli) :-
    monde_codage([], compilee, [], []), approuver,
    statut_e1(S), assertion(S == etabli),
    raisons_e1(Ls), assertion(Ls == []).

test(sans_attestation_une_autre_version_plafonne_avec_sa_raison) :-
    monde_codage([bb-'ein loewe', cc-' '], compilee, [], []), approuver,
    statut_e1(S), assertion(S == etablissable),
    raisons_e1(Ls), assertion(Ls == [bb]).

test(une_raison_par_version_bloquante) :-
    monde_codage([bb-x, cc-y], compilee, [], []), approuver,
    statut_e1(S), assertion(S == etablissable),
    raisons_e1(Ls), assertion(Ls == [bb, cc]).

test(avec_attestation_etabli_sans_raison) :-
    att_e1(A),
    monde_codage([bb-'ein loewe'], compilee, [], [A]), approuver,
    statut_e1(S), assertion(S == etabli),
    raisons_e1(Ls), assertion(Ls == []).

test(lq_defectueuse_jamais_etabli_meme_attestee) :-
    att_e1(A),
    monde_codage([], compilee, [def('E1', essai, 'RES-E')], [A]), approuver,
    statut_e1(S), assertion(S == etablissable),
    raisons_e1(Ls), assertion(Ls == [essai]).

test(notation_exclue_jamais_etabli, [ forall(member(Att, [oui, non])) ]) :-
    ( Att == oui -> att_e1(A), Es = [A] ; Es = [] ),
    monde_codage([], compilee, [], [version_exclue('E1', essai, src_excl)|Es]), approuver,
    statut_e1(S), assertion(S == etablissable).

% § 1.5 : l'attestation ne lève pas la justification de la famille
test(l_attestation_ne_justifie_pas_la_famille) :-
    att_e1(A),
    monde_codage([bb-x], compilee, [], [A]),
    statut_e1(S), assertion(S == etablissable).

test(une_compilation_partielle_reste_candidat) :-
    att_e1(A),
    monde_codage([bb-x], partielle, [], [A]), approuver,
    statut_e1(S), assertion(S == candidat).

:- end_tests(vl_codage).

% ================================================================================================================================
% § 1.4 la raison dans la sortie du protocole
% ================================================================================================================================
% Ajouté après lecture de l'interface : sortie_noyau:raison_des_versions/2 écrit la raison, protocole:c_raison/3 la valide
% (chaque solution de c_raison/3 est une erreur). La raison d'une sortie doit être admise par son protocole.

erreurs_de_raison(R, Es) :- findall(E, protocole:c_raison('r', R, E), Es).

:- begin_tests(vl_sortie).

test(la_raison_des_versions_est_admise_par_le_protocole) :-
    sortie_noyau:raison_des_versions([bb-formalisee], Rs), assertion(Rs = [_]), Rs = [R],
    erreurs_de_raison(R, Es), assertion(Es == []).

test(temoin_une_raison_connue_est_admise_une_raison_inconnue_refusee) :-
    erreurs_de_raison(_{code: "compilation_partielle", disponible: true, detail: _{statut: "partielle"}}, E1),
    assertion(E1 == []),
    erreurs_de_raison(_{code: "raison_inconnue", disponible: true, detail: _{statut: "x"}}, E2), assertion(E2 \== []).

test(aucune_version_bloquante_aucune_raison) :-
    sortie_noyau:raison_des_versions([], Rs), assertion(Rs == []).

:- end_tests(vl_sortie).

% ================================================================================================================================
% § 3, A5 et A6 : les raisons de la sortie
% ================================================================================================================================
% La notation E1 traduite par sortie_noyau:codes_vers_json/5. Chaque « autre cause » est d'abord constatée SANS version bloquante
% (le témoin), puis avec la version bb : les deux raisons doivent être dites (A5 : s'ajoute, ne remplace pas).

% cause(Nom, K, VersionDeK, Usage, RaisonsDeCompilation, TexteDeLaCause)
cause(cloture_postulee, fixe,     "essai 1",                        "normal", [], "clôture postulée").
cause(k_masque,         attestee, "essai 1 ; mode(attestees_seules)", "normal", [], "attestees_seules").
cause(usage_d_essai,    attestee, "essai 1",                        "tests",  [], "K d'essai").
cause(alias_refute,     attestee, "essai 1",                        "normal", [], "alias réfuté").
cause(renforcement,     attestee, "essai 1",                        "normal", [renforcee(r_essai)], "suffisante renforcée (r_essai)").

k_nomme(fixe, K) :- k_de_test_fixe(K).
k_nomme(attestee, K) :- k_de_test_cloture_attestee(K).

monde_sortie(Autres, Raisons) :-
    q_e1(Q),
    findall(lib('E1', L, T), member(L-T, [essai-'a lion'|Autres]), Libs),
    installer(monde(Libs, [], [], [])),
    assertz(requetes_index:requete_compilee('E1', essai, classe, Q, aucune, compilee, Raisons, classe/1/[[type]])),
    codage:reindexer, approuver.

% pour la cause « alias réfuté » : la qualification C_E est simulée (le cas réel est tenu par test_garde_alias_refutes.pl)
:- meta_predicate avec_cause(+, 0).
avec_cause(alias_refute, But) :- !,
    setup_call_cleanup(
        wrap_predicate(alias_refutes:qualification_alias_refutes(_, _, _, Q), vl_alias, _, Q = depend(1, "alias(a,b)")),
        But,
        unwrap_predicate(alias_refutes:qualification_alias_refutes/4, vl_alias)).
avec_cause(_, But) :- call(But).

coder_sortie(KNom, K, R) :-
    k_nomme(KNom, K), graphe_cas([entite(e1, lion, p_1)], G),
    coder(essai, G, indexe, [k(K), normaliser(non)], R).

traduire_sortie(K, VersionK, Usage, R, J) :-
    findall(H-"accepte", ( member(code(_, _, Det, _), R), member(P, Det), P = preuve(_, _, _, _, _, _), variant_sha1(P, H) ), Vs),
    sortie_noyau:codes_vers_json(essai, reglage(100000, 30000, [], Vs), R, kctx(K, VersionK, Usage), sortie(Js, _, _, _)),
    Js = [J].

json_e1(Cause, Autres, J) :-
    cause(Cause, KNom, V, Usage, Raisons, _),
    monde_sortie(Autres, Raisons),
    avec_cause(Cause, ( coder_sortie(KNom, K, R), traduire_sortie(K, V, Usage, R, J) )).

exploitabilite_de(J, Exp, Raison) :- get_dict(exploitabilite, J, E), get_dict(exploitable, E, Exp), get_dict(raison, E, Raison).
dit(Texte, Sous) :- once(sub_string(Texte, _, _, _, Sous)).
codes_des_raisons(J, Cs) :- get_dict(raisons_non_etablissement, J, Rs), findall(C, ( member(R, Rs), get_dict(code, R, C) ), Cs).

:- begin_tests(vl_raisons, [cleanup(nettoyer_codage)]).

% témoin : sans autre cause ni version bloquante, le code est exploitable
test(sans_cause_ni_version_bloquante_exploitable) :-
    monde_sortie([], []), coder_sortie(attestee, K, R), traduire_sortie(K, "essai 1", "normal", R, J),
    exploitabilite_de(J, Exp, Raison), assertion(Exp-Raison = true-_),
    codes_des_raisons(J, Cs), assertion(\+ memberchk("version_non_etablie", Cs)).

test(la_version_seule_bloque_et_se_dit) :-
    monde_sortie([bb-x, cc-y], []), coder_sortie(attestee, K, R), traduire_sortie(K, "essai 1", "normal", R, J),
    exploitabilite_de(J, Exp, Raison), assertion(Exp == false),
    assertion(dit(Raison, "version_non_etablie(bb)")), assertion(dit(Raison, "version_non_etablie(cc)")),
    assertion(\+ dit(Raison, "clôture postulée")), assertion(\+ dit(Raison, "alias réfuté")),
    codes_des_raisons(J, Cs), assertion(memberchk("version_non_etablie", Cs)),
    get_dict(raisons_non_etablissement, J, Rs),
    findall(E, ( member(Rz, Rs), protocole:c_raison('r', Rz, E) ), Erreurs), assertion(Erreurs == []).

test(la_raison_des_versions_s_ajoute_a_chaque_autre_cause,
     [ forall(cause(Cause, _, _, _, _, Texte)) ]) :-
    json_e1(Cause, [], J0), exploitabilite_de(J0, Exp0, R0),
    assertion(Cause-Exp0 == Cause-false), assertion(dit(R0, Texte)), assertion(\+ dit(R0, "version_non_etablie")),
    json_e1(Cause, [bb-x], J1), exploitabilite_de(J1, Exp1, R1),
    assertion(Cause-Exp1 == Cause-false),
    assertion((Cause-R1 = _-_, dit(R1, "version_non_etablie(bb)"))),
    assertion((Cause-R1 = _-_, dit(R1, Texte))),
    codes_des_raisons(J0, C0), codes_des_raisons(J1, C1),
    assertion(forall(member(C, C0), memberchk(C, C1))), assertion(memberchk("version_non_etablie", C1)).

% A6 : « établissable, famille justifiée, sans note de renfort » reste une erreur quand les versions sont établies
test(etablissable_sans_cause_est_toujours_une_erreur,
     [ error(domain_error(cause_du_plafond_etablissable, _)) ]) :-
    monde_sortie([], []), coder_sortie(attestee, K, [code(N, etabli, D, A)]),
    traduire_sortie(K, "essai 1", "normal", [code(N, etablissable, D, A)], _).

:- end_tests(vl_raisons).

% ================================================================================================================================
% § 3, A7 : l'état du registre des défauts doit être connu avant d'examiner un « etabli » (chargé, ou absence déclarée)
% ================================================================================================================================
% La politique posée après le chargement du noyau ne charge pas le registre : sans cette exigence, « aucun défaut lu » serait pris pour
% « aucun défaut », et un libellé contredit pourrait être établi.

registre_inconnu :-
    retractall(fidelite:registre_absent_declare),
    assertion(\+ catch(defauts_ressource:version_registre(_, _), error(existence_error(_, _), _), fail)).

:- begin_tests(vl_etat_du_registre, [cleanup(( nettoyer_codage, declarer_sans_registre ))]).

test(registre_inconnu_le_statut_etabli_est_refuse, [ error(existence_error(etat_du_registre_des_defauts, _), _) ]) :-
    monde_codage([], compilee, [], []), approuver, registre_inconnu,
    statut_e1(_).

% des faits de défaut sans le registre lui-même (version_registre/2) ne valent pas un registre chargé
test(registre_inconnu_des_faits_de_defaut_ne_suffisent_pas, [ error(existence_error(etat_du_registre_des_defauts, _), _) ]) :-
    monde_codage([], compilee, [def('E1', essai, 'RES-E')], []), approuver, registre_inconnu,
    statut_e1(_).

test(registre_inconnu_versions_bloquantes_est_refuse, [ error(existence_error(etat_du_registre_des_defauts, _), _) ]) :-
    monde_codage([], compilee, [], []), approuver, registre_inconnu,
    raisons_e1(_).

% le témoin : aucun « etabli » à examiner (famille non approuvée), rien n'est exigé
test(registre_inconnu_sans_famille_approuvee_rien_n_est_exige) :-
    monde_codage([], compilee, [], []), registre_inconnu,
    statut_e1(S), assertion(S == etablissable).

test(absence_declaree_le_statut_est_examine) :-
    monde_codage([], compilee, [], []), approuver, registre_inconnu, declarer_sans_registre,
    statut_e1(S), assertion(S == etabli).

:- end_tests(vl_etat_du_registre).

% ================================================================================================================================
% § 3, A7 : le registre des défauts de la base (en dernier : charger_noyau pose les mesures du processus)
% ================================================================================================================================
% Les contrôles de la base qui demandent une base compilée (chaîne de l'index, ressources, morphologie de WordNet) sont neutralisés ; le registre est un
% vrai fichier, lu par le chargeur de fidelite.pl.

registre_d_essai(":- module(defauts_ressource, [version_registre/2, defaut_ressource/4, defaut_ecarte/4, bilan_registre/1]).
:- dynamic defaut_ressource/4, defaut_ecarte/4.
version_registre('essai', 'essai').
defaut_ressource('E1', essai, 'RES-T', erreur_confirmee).
bilan_registre(bilan(1, 1, [erreur_confirmee-1], [])).
").

ecrire(Dossier, Nom, Texte) :-
    directory_file_path(Dossier, Nom, F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), write(S, Texte), close(S)).

base_d_essai(avec_registre, D) :- registre_d_essai(T), ecrire(D, 'defauts_ressource.pl', T).
base_d_essai(sans_registre, _).
base_d_essai(sans_registre_declare, D) :-
    ecrire(D, 'requetes_index.code.empreinte', 'code_produit(a, b, c, d, e, f, [sans_registre]).\n').

:- meta_predicate avec_base(+, -, 0).
avec_base(Quoi, D, But) :-
    setup_call_cleanup(
        ( tmp_file(vl_base, D), make_directory(D), base_d_essai(Quoi, D),
          wrap_predicate(oedipamaas:controler_index_requetes(_), vl_base, _, true),
          wrap_predicate(oedipamaas:charger_ressources(_), vl_base, _, true),
          wrap_predicate(oedipamaas:charger_morphologie_du_noyau, vl_base, _, true) ),
        But,
        ( unwrap_predicate(oedipamaas:controler_index_requetes/1, vl_base),
          unwrap_predicate(oedipamaas:charger_ressources/1, vl_base),
          unwrap_predicate(oedipamaas:charger_morphologie_du_noyau/0, vl_base),
          directory_file_path(D, 'defauts_ressource.pl', F),
          ( module_property(defauts_ressource, file(F)) -> unload_file(F) ; true ),
          delete_directory_and_contents(D) )).

defaut_charge :- catch(defauts_ressource:defaut_ressource('E1', essai, 'RES-T', _), error(existence_error(_, _), _), fail).

:- begin_tests(vl_registre, [cleanup(nettoyer_codage)]).

test(politique_vide_le_registre_n_est_pas_charge) :-
    monde_codage([], compilee, [], []),
    avec_base(avec_registre, D, ( oedipamaas:charger_noyau(D), assertion(\+ defaut_charge) )).

test(politique_vide_une_base_sans_registre_se_charge) :-
    monde_codage([], compilee, [], []),
    avec_base(sans_registre, D, oedipamaas:charger_noyau(D)).

test(politique_non_vide_le_registre_de_la_base_est_charge_et_bloque) :-
    monde_codage([], compilee, [], []), approuver,
    statut_e1(S0), assertion(S0 == etabli),                       % le témoin : sans le registre, le code est établi
    avec_base(avec_registre, D,
              ( oedipamaas:charger_noyau(D),
                assertion(defaut_charge),
                statut_e1(S1), assertion(S1 == etablissable),
                raisons_e1(Ls), assertion(Ls == [essai]) )).

test(politique_non_vide_base_sans_registre_ni_declaration_erreur, [ error(existence_error(_, _)) ]) :-
    monde_codage([], compilee, [], []), approuver,
    avec_base(sans_registre, D, oedipamaas:charger_noyau(D)).

test(politique_non_vide_base_sans_registre_declare_se_charge) :-
    monde_codage([], compilee, [], []), approuver,
    avec_base(sans_registre_declare, D, oedipamaas:charger_noyau(D)),
    statut_e1(S), assertion(S == etabli).

:- end_tests(vl_registre).
