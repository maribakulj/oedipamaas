/*  La désignation relationnelle (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md) : tests d'implémentation du MOTEUR, écrits
    d'après les §§ 6 et 7. Les contre-modèles c1 à c10 de la relecture, sous un K écrit ici (le harnais de NOYAU 0.4), avec
    leurs jumeaux positifs. Sans base, sauf le dernier groupe (le lecteur et la compilation), qui demande OEDIPAMAAS_BASE et
    l'analyseur UDPipe (OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES) ; sans eux, il est sauté, avec un message.

        cd tests/plunit && swipl -g run_tests -t halt test_designation_relationnelle_impl.pl
*/
:- encoding(utf8).
:- use_module('donnees_noyau04/t_harnais').
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/requetes', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).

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
% c9 (P-6, portée) : « the wife of Noah's son » : le fils est complément d'une autre entité ; jumeau : une autre relation
test(c9_portee) :-
    kmod(clos, K), avec([entite(e5, wife, p_8), relation(r3, e5, of, e1, p_9)], G), q_noe(Q),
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
                               nom_incomplet]) ),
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

phrase_lue(en, "The sons of Noah.", [nombre(pluriel), det(defini)]).
phrase_lue(en, "Noah's three sons.", [nombre(pluriel), det(genitif), q(numeral)]).
phrase_lue(en, "Two of Noah's sons.", [nombre(pluriel), det(genitif), q(partitif)]).
phrase_lue(en, "The sons of Noah and Lot.", [nombre(pluriel), det(defini), coordonne]).
phrase_lue(en, "The wife of King Dion.", [nombre(singulier), det(defini), titre('Dion')]).
phrase_lue(en, "Prophet Noah's sons.", [nombre(pluriel), det(genitif), titre('Noah')]).
phrase_lue(en, "The adoptive son of Filippo.", [nombre(singulier), det(defini), modifieur]).
phrase_lue(en, "The ex-wife of Dion.", [nombre(singulier), det(defini), modifieur]).
phrase_lue(en, "The sons of Rose Noah.", [nombre(pluriel), det(defini)]).
% le nom continue après lui par une particule et un mot à majuscule : deux relations (la femme de Dion, Dion de Syracuse)
phrase_lue(en, "The wife of Dion of Syracuse.", [nombre(singulier), nombre(singulier), det(defini), incomplet]).
phrase_lue(fr, "Le fils de Filippe de Champaigne.", [nombre(singulier), det(defini), incomplet]).
phrase_lue(fr, "Les cinq martyrs franciscains du Maroc.", [nombre(pluriel), det(defini), q(numeral)]).
phrase_lue(fr, "Deux des fils de Noé.", [nombre(pluriel), det(defini), q(partitif)]).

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

:- begin_tests(dr_base, [condition(base_presente), setup(charger)]).

test(lecteur, forall(phrase_lue(L, T, A))) :- traits(L, T, A).
test(nom_qui_continue, forall(nom_continue(L, T, X))) :- noms_du_relatum(L, T, Ns), assertion(\+ memberchk(X, Ns)).
test(nom_entier, forall(nom_entier(L, T, X))) :- noms_du_relatum(L, T, Ns), assertion(memberchk(X, Ns)).
% la jonction de R-P3 est retirée (§ 8, Q-3) : le référent de la tête ne reçoit plus le nom de la suite
test(pas_de_jonction, forall(member(L-T, [en-"The sons of Noah.", en-"Noah's sons.", fr-"La femme de Dion."]))) :-
    lire(L, T, Fs), oedipamaas:options_de_lecture(ctx{genre: inconnu, strict: false}, doc{genre: inconnu}, _, Os),
    assertion(\+ memberchk(noms_relationnels(_), Os)),
    findall(N, ( member(nom(_, E, N, _), Fs), memberchk(relation(_, E, _, _, _), Fs) ), Ns), assertion(Ns == []).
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
