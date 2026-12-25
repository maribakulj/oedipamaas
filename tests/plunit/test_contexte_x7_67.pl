:- encoding(utf8).
/*  Les politiques X7.6 (cohérence), X7.7 (préférences de sélection) et « rôles et structure argumentative », d'après les
    spécifications : docs/ETUDE_SELECTION_CONTEXTUELLE.md, § 2.5, § 2.6, § 5.1 (invariants I1 ensemble inchangé, I2
    déterminisme, I6 abstention dite) ; docs/PRINCIPES_INTERPRETATION.md, § 3.2 (préférer, jamais exclure), § 3.4 (« il
    existe un sens »), § 4.1 (table de diathèse). Valeurs attendues calculées à la main ; données synthétiques, aucune
    ressource extérieure. yall est importé AVANT les modules : leurs lambdas sont alors compilées (une variable libre non
    déclarée d'une lambda compilée serait non liée à l'exécution).  */
:- use_module(library(plunit)).
:- use_module(library(yall)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module('../../oedipamaas/socle/contexte_classement').
:- use_module('../../oedipamaas/socle/contexte_coherence').
:- use_module('../../oedipamaas/socle/contexte_selection').
:- use_module('../../oedipamaas/socle/contexte_roles').
:- discontiguous ud/2, mot_type/2, ferm/2.

union_des_groupes(Gs, U) :- append(Gs, L), msort(L, U).
paires(Ids, Cles, Ps) :- maplist([I, K, I-K]>>true, Ids, Cles, Ps).

:- begin_tests(coherence).

% trois frères : le premier préfère a ; le deuxième, a et b à égalité ; le troisième, c
tetes([[a], [a, b], [c]]).

test(bonus_exact) :-
    tetes(T),
    bonus_coherence(a, T, A), bonus_coherence(b, T, B), bonus_coherence(c, T, C), bonus_coherence(d, T, D),
    rational(A), rational(B), A =:= 3 rdiv 2, B =:= 1 rdiv 2, C == 1, D == 0.

test(cle_ordonne_par_bonus_decroissant) :-
    tetes(T),
    findall(Id-K, ( member(Id, [d, c, b, a]), cle_coherence(Id, T, K) ), Ps),
    classer(Ps, Gs), assertion(Gs == [[a], [c], [b], [d]]).

test(sans_frere_abstention) :-
    findall(Id-K, ( member(Id, [a, b, c]), cle_coherence(Id, [], K) ), Ps),
    classer(Ps, Gs), assertion(abstention(Gs)), assertion(Gs == [[a, b, c]]).

test(aucun_retrait, [forall(between(1, 40, I))]) :-
    set_random(seed(I)),
    Ids = [a, b, c, d],
    findall(T, ( between(1, 5, _), random_permutation(Ids, P), random_between(1, 3, N), length(T0, N), append(T0, _, P), sort(T0, T) ), Ts),
    findall(Id-K, ( member(Id, Ids), cle_coherence(Id, Ts, K) ), Ps),
    classer(Ps, Gs), union_des_groupes(Gs, U), assertion(U == Ids).

test(ordre_des_freres_et_des_candidats_indifferent, [forall(between(1, 30, I))]) :-
    set_random(seed(I)),
    tetes(T), random_permutation(T, T2), Ids = [a, b, c, d], random_permutation(Ids, Ids2),
    findall(Id-K, ( member(Id, Ids), cle_coherence(Id, T, K) ), Ps1),
    findall(Id-K, ( member(Id, Ids2), cle_coherence(Id, T2, K) ), Ps2),
    classer(Ps1, G1), classer(Ps2, G2), assertion(G1 == G2).

test(deterministe, [nondet]) :-
    findall(K, cle_coherence(a, [[a], [b]], K), Ks), assertion(Ks = [_]).

% une première passe sans contexte donne à chaque frère le même classement : la seconde passe ne peut pas la changer
test(sur_une_premiere_passe_sans_contexte_le_resultat_est_la_premiere_passe) :-
    paires([a, b, c, d], [r(0, 2), r(0, 1), r(0, 1), r(1, 0)], B2),
    classer(B2, [Tete|_]),
    Freres = [Tete, Tete, Tete],
    findall(Id-K, ( member(Id-_, B2), cle_coherence(Id, Freres, K) ), Coh),
    composer(Coh, B2, C), classer(C, G), classer(B2, G2), assertion(G == G2).

test(tete_vide_refusee, [throws(error(domain_error(groupe_de_tete_non_vide, []), _))]) :- bonus_coherence(a, [[]], _).
test(doublon_refuse, [throws(error(domain_error(identifiants_distincts, _), _))]) :- bonus_coherence(a, [[a, a]], _).
test(tete_non_close_refusee, [throws(error(instantiation_error, _))]) :- bonus_coherence(a, [[a, _]], _).

:- end_tests(coherence).

% =====================================================================================================================
% X7.7 : la diathèse (§ 4.1), les restrictions (trois valeurs), les clés
% =====================================================================================================================

% « the angel holds a sword » : 2 sujet de 3, 5 objet de 3
actif([mot(1, the, the, 'DET', [], 2, det, 0, 3), mot(2, angel, angel, 'NOUN', [], 3, nsubj, 4, 9),
       mot(3, holds, hold, 'VERB', ['VerbForm'='Fin'], 0, root, 10, 15), mot(4, a, a, 'DET', [], 5, det, 16, 17),
       mot(5, sword, sword, 'NOUN', [], 3, obj, 18, 23)]).
% « the saint is crowned by angels »
passif_ex([mot(1, saint, saint, 'NOUN', [], 3, 'nsubj:pass', 0, 5), mot(2, is, be, 'AUX', [], 3, 'aux:pass', 6, 8),
           mot(3, crowned, crown, 'VERB', ['VerbForm'='Part'], 0, root, 9, 16), mot(4, by, by, 'ADP', [], 5, case, 17, 19),
           mot(5, angels, angel, 'NOUN', [], 3, 'obl:agent', 20, 26)]).
% « the woman who holds a mirror » : relative
relative_ex([mot(1, woman, woman, 'NOUN', [], 0, root, 0, 5), mot(2, who, who, 'PRON', ['PronType'='Rel'], 3, nsubj, 6, 9),
             mot(3, holds, hold, 'VERB', [], 1, 'acl:relcl', 10, 15), mot(4, mirror, mirror, 'NOUN', [], 3, obj, 16, 22)]).
% « a king and a queen kneel on the ground » : coordination et préposition
coordonnes([mot(1, king, king, 'NOUN', [], 5, nsubj, 0, 4), mot(2, and, and, 'CCONJ', [], 3, cc, 5, 8),
            mot(3, queen, queen, 'NOUN', [], 1, conj, 9, 14), mot(4, down, down, 'ADV', [], 5, advmod, 15, 19),
            mot(5, kneel, kneel, 'VERB', [], 0, root, 20, 25), mot(6, out, out, 'ADP', [], 8, case, 26, 29),
            mot(7, of, of, 'ADP', [], 6, fixed, 30, 32), mot(8, ground, ground, 'NOUN', [], 5, obl, 33, 39)]).

:- begin_tests(diathese).

test(actif_sujet_et_objet) :-
    actif(Ms), fonctions_d_argument(Ms, 2, A), fonctions_d_argument(Ms, 5, B),
    assertion(A == [verbe(3, non)-sujet]), assertion(B == [verbe(3, non)-objet]).

test(passif_sujet_est_objet_et_complement_d_agent_est_sujet) :-
    passif_ex(Ms), fonctions_d_argument(Ms, 1, A), fonctions_d_argument(Ms, 5, B),
    assertion(A == [verbe(3, non)-objet]), assertion(B == [verbe(3, non)-sujet]).

test(passif_reduit_le_nom_modifie_est_resolu_par_la_transitivite) :-
    ud(crowned_by, Ms), fonctions_d_argument(Ms, 2, A), assertion(A == [verbe(3, oui)-a1_ou_a2]),
    resoudre_fonction(a1_ou_a2, transitifs, F1), resoudre_fonction(a1_ou_a2, intransitifs, F2),
    resoudre_fonction(a1_ou_a2, les_deux, F3), resoudre_fonction(a1_ou_a2, aucun_cadre, F4),
    assertion(F1 == [objet]), assertion(F2 == [sujet]), assertion(F3 == [objet, sujet]), assertion(F4 == []).

% « by » après un participe passé sans auxiliaire (§ 4.2) : relation « by », et agent si le verbe a un cadre transitif.
% Jetons tels qu'UDPipe les rend : le participe n'a PAS Voice=Pass.
test(by_sous_passif_a_les_deux_lectures) :-
    ud(crowned_by, Ms), fonctions_d_argument(Ms, 5, B),
    assertion(B == [verbe(3, non)-a1_reduit, verbe(3, non)-pp(by)]),
    resoudre_fonction(a1_reduit, transitifs, F1), resoudre_fonction(a1_reduit, les_deux, F2),
    resoudre_fonction(a1_reduit, intransitifs, F3), resoudre_fonction(a1_reduit, aucun_cadre, F4),
    assertion([F1, F2, F3, F4] == [[sujet], [sujet], [], []]).

% le participe en -ing anglais est étiqueté VerbForm=Ger
test(participe_present_le_nom_est_sujet) :-
    ud(holding, Ms), fonctions_d_argument(Ms, 2, A), fonctions_d_argument(Ms, 5, B),
    assertion(A == [verbe(3, oui)-sujet]), assertion(B == [verbe(3, non)-objet]).

test(relative_l_antecedent_prend_la_fonction_du_pronom) :-
    relative_ex(Ms), fonctions_d_argument(Ms, 1, A), assertion(A == [verbe(3, non)-sujet]).

test(coordonne_prend_la_fonction_du_premier_et_preposition_multiple) :-
    coordonnes(Ms), fonctions_d_argument(Ms, 3, A), fonctions_d_argument(Ms, 8, B),
    assertion(A == [verbe(5, non)-sujet]), assertion(B == [verbe(5, non)-pp('out of')]).

test(nom_non_argument) :-
    actif(Ms), fonctions_d_argument(Ms, 4, A), assertion(A == []).

test(jeton_absent, [throws(error(existence_error(jeton, 99), _))]) :- actif(Ms), fonctions_d_argument(Ms, 99, _).

:- end_tests(diathese).

% =====================================================================================================================
% La diathèse sur de vraies sorties d'UDPipe 1.4 (english-ewt, french-gsd 2.5), copiées telles quelles
% =====================================================================================================================

% args(+Phrase, +Jeton, -Arguments)
args(P, I, A) :- ud(P, Ms), fonctions_d_argument(Ms, I, A).

:- begin_tests(diathese_udpipe).

test(francais_participe_present_et_agent) :-
    args(fr_tenant, 2, A), args(fr_couronnee, 7, B), args(fr_couronnee, 2, C),
    assertion(A == [verbe(3, oui)-sujet]), assertion(B == [verbe(3, non)-sujet]), assertion(C == [verbe(3, oui)-a1_ou_a2]).

test(participes_coordonnes_modifient_le_meme_nom) :-
    args(coord_participes, 2, A), args(coord_participes, 7, B),
    assertion(A == [verbe(3, oui)-sujet, verbe(5, oui)-sujet]), assertion(B == [verbe(5, non)-objet]).

% « crowned and adorned by angels » : le sujet et l'agent sont partagés
test(passifs_coordonnes_sujet_et_agent_partages) :-
    args(coord_passifs, 2, A), args(coord_passifs, 8, B),
    assertion(A == [verbe(4, non)-objet, verbe(6, non)-objet]),
    sort([verbe(4, non)-pp(by), verbe(4, non)-sujet, verbe(6, non)-sujet], Attendu), assertion(B == Attendu).

% « was stripped and beaten » : le second participe partage l'auxiliaire du premier
test(auxiliaire_passif_partage) :-
    args(coord_aux_partage, 2, A), args(coord_aux_partage, 8, B),
    assertion(A == [verbe(4, non)-objet, verbe(6, non)-objet]),
    sort([verbe(4, non)-pp(by), verbe(4, non)-sujet, verbe(6, non)-sujet], Attendu), assertion(B == Attendu).

test(relative_coordonnee_l_antecedent_est_sujet_des_deux) :-
    args(coord_relative, 2, A), args(coord_relative, 10, B),
    assertion(A == [verbe(4, non)-sujet, verbe(8, non)-sujet]), assertion(B == [verbe(8, non)-objet]).

test(actifs_coordonnes_sujet_partage) :-
    args(coord_actifs, 2, A), args(fr_coord_actifs, 2, B),
    assertion(A == [verbe(3, non)-sujet, verbe(5, non)-sujet]), assertion(B == [verbe(4, non)-sujet, verbe(7, non)-sujet]).

% UDPipe attache « par le Christ » au premier participe : agent du premier, et a1 partagé avec le second (§ 4.1), qui est un
% passif réduit (a1 seulement si un cadre est transitif)
test(participes_passes_coordonnes_en_francais) :-
    args(fr_coord_participes, 1, A), args(fr_coord_participes, 7, B),
    assertion(A == [verbe(2, oui)-a1_ou_a2, verbe(4, oui)-a1_ou_a2]),
    assertion(B == [verbe(2, non)-sujet, verbe(4, non)-a1_reduit]).

% voix mixtes (« is crowned and holds ») : le § 4.1 et la syntaxe divergent, aucune fonction ajoutée
test(voix_mixtes_aucun_partage) :-
    args(coord_voix_mixtes, 2, A), assertion(A == [verbe(4, non)-objet]).

test(le_nom_d_un_acte_n_est_pas_le_sujet_du_gerondif) :-
    args(acte_de, 2, A), assertion(A == []).

test(participes_amod) :-
    args(amod_passe, 3, A), args(amod_ing, 3, B),
    assertion(A == [verbe(2, oui)-a1_ou_a2]), assertion(B == [verbe(2, oui)-a1_ou_a2, verbe(4, oui)-sujet]).

% « has knelt by the altar » : participe avec auxiliaire actif, « by » n'est pas un agent
test(parfait_actif_by_reste_une_preposition) :-
    args(parfait, 7, A), assertion(A == [verbe(4, non)-pp(by)]).

% deux coordinations dans la phrase : l'agent du premier passif est aussi celui du second, même quand une coordination
% d'actifs vient avant (amendement, § 3 : « au passif, l'agent du premier est aussi celui du second »)
test(agent_partage_au_dela_de_la_premiere_coordination) :-
    args(deux_coordinations, 17, A), args(deux_coordinations, 11, B), args(deux_coordinations, 2, C),
    sort([verbe(13, non)-pp(by), verbe(13, non)-sujet, verbe(15, non)-sujet], Attendu), assertion(A == Attendu),
    assertion(B == [verbe(13, non)-objet, verbe(15, non)-objet]),
    assertion(C == [verbe(3, non)-sujet, verbe(5, non)-sujet]).

test(deterministe, [nondet]) :-
    ud(coord_passifs, Ms), findall(A, fonctions_d_argument(Ms, 8, A), As), assertion(As = [_]).

:- end_tests(diathese_udpipe).

:- begin_tests(pronoms_sujets).

test(sujet_actif_passif_et_neutre) :-
    ud(pronom_elle, A), sujets_pronoms(A, 2, P1), assertion(P1 == ['She'-a1]),
    ud(pronom_passif, B), sujets_pronoms(B, 3, P2), assertion(P2 == ['He'-a2]),
    ud(pronom_it, C), sujets_pronoms(C, 2, P3), assertion(P3 == ['It'-a1]).

test(pas_de_pronom_ni_relatif_ni_possessif) :-
    ud(coord_relative, Ms), sujets_pronoms(Ms, 4, P1), sujets_pronoms(Ms, 8, P2), assertion([P1, P2] == [[], []]),
    ud(coord_actifs, Ns), sujets_pronoms(Ns, 5, P3), assertion(P3 == []).

test(verbe_absent, [throws(error(existence_error(jeton, 99), _))]) :- ud(pronom_elle, Ms), sujets_pronoms(Ms, 99, _).

:- end_tests(pronoms_sujets).

% =====================================================================================================================
% X7.7 : une classe qui laisse la position libre la rend libre ; la table des types
% =====================================================================================================================

% une classe qui attend un objet animé, une autre dont l'objet est sans restriction, une sans objet
% dans une liaison, role(Nom, R) porte les restrictions SYNTAXIQUES ; les restrictions de sélection sont dans les rôles
classe_anime(c([[f(sujet, role('Agent', et([]))), verbe, f(objet, role('Theme', et([])))]],
              ['Agent'-et([]), 'Theme'-et([r(+, animate)])])).
classe_libre(c([[f(sujet, role('Agent', et([]))), verbe, f(objet, role('Theme', et([])))]], ['Agent'-et([]), 'Theme'-et([])])).
classe_intransitive(c([[f(sujet, role('Theme', et([]))), verbe]], ['Theme'-et([r(+, concrete)])])).

:- begin_tests(position_libre).

test(une_classe_libre_rend_la_position_libre) :-
    classe_anime(A), classe_libre(L),
    attentes_des_classes([objet], [A, L], X), attentes_des_classes([objet], [L, A], Y),
    assertion(X == libre), assertion(Y == libre).

test(un_cadre_libre_de_la_meme_classe_aussi) :-
    attentes_des_classes([objet], [c([[f(objet, role('A', et([])))], [f(objet, role('B', et([])))]],
                                     ['A'-et([r(+, animate)]), 'B'-et([])])], X),
    assertion(X == libre).

test(role_sans_declaration_est_libre) :-
    attentes_des_classes([objet], [c([[f(objet, role('?Absent', et([])))]], [])], X), assertion(X == libre).

test(position_absente_ou_propositionnelle_ne_libere_pas) :-
    classe_anime(A), classe_intransitive(I),
    attentes_des_classes([objet], [A, I], X), assertion(X == restreinte([et([r(+, animate)])])),
    attentes_des_classes([objet], [c([[f(objet, role('T', et([r(+, that_comp)])))]], ['T'-et([])]), A], Y),
    assertion(Y == restreinte([et([r(+, animate)])])),
    attentes_des_classes([objet], [I], Z), assertion(Z == restreinte([])),
    attentes_des_classes([objet], [], W), assertion(W == restreinte([])).

test(union_des_positions_et_des_verbes) :-
    unir_attentes([restreinte([b]), libre], A), unir_attentes([restreinte([b]), restreinte([a, b])], B), unir_attentes([], C),
    assertion(A == []), assertion(B == [a, b]), assertion(C == []).

test(attente_mal_formee, [throws(error(domain_error(attente, x), _))]) :- unir_attentes([x], _).

:- end_tests(position_libre).

% mot_type(+Exemple, -Synset) et ferm(+Synset, -Fermeture) : fermetures de WordNet 3.0 (hyperonymes @ et @i), copiées
type_wn(S, T, V) :- ferm(S, F), type_du_synset(F, T, V).

exemple(Restriction, Exemple, V) :- mot_type(Exemple, S), satisfait(Restriction, type_wn(S), V).

% les expressions de restriction distinctes des rôles de VerbNet 3.3 (cadres_0_3), copiées de cadres_verbaux.pl
expression_vn(E) :-
    member(E, [ et([r(+,abstract)]), et([r(+,animal)]), et([r(+,animate)]), et([r(+,animate),r(+,organization)]),
        et([r(+,biotic)]), et([r(+,biotic),r(+,solid)]), et([r(+,biotic),r(-,solid)]), et([r(+,body_part)]),
        et([r(+,comestible)]), et([r(+,comestible),r(+,solid)]), et([r(+,comestible),r(-,solid)]), et([r(+,communication)]),
        et([r(+,concrete)]), et([r(+,concrete),r(+,organization)]), et([r(+,concrete),r(+,plural)]),
        et([r(+,concrete),r(-,animate)]), et([r(+,currency)]), et([r(+,elongated)]), et([r(+,eventive)]),
        et([r(+,garment)]), et([r(+,human)]), et([r(+,int_control)]), et([r(+,location)]),
        et([r(+,location),r(-,region)]), et([r(+,nonrigid),r(+,elongated)]), et([r(+,organization)]), et([r(+,pointy)]),
        et([r(+,refl)]), et([r(+,solid)]), et([r(+,sound)]), et([r(+,time)]), et([r(+,vehicle)]), et([r(-,animate)]),
        et([r(-,location),r(-,region)]), et([r(-,region)]),
        ou([et([r(+,animate),r(+,organization)]),et([r(+,location),r(-,region)])]),
        ou([r(+,abstract),r(+,animate)]), ou([r(+,animate)]), ou([r(+,animate),et([r(+,location),r(-,region)])]),
        ou([r(+,animate),r(+,abstract)]), ou([r(+,animate),r(+,machine)]), ou([r(+,animate),r(+,organization)]),
        ou([r(+,animate),r(+,refl)]), ou([r(+,animate),r(+,vehicle)]), ou([r(+,body_part),r(+,concrete)]),
        ou([r(+,body_part),r(+,refl)]), ou([r(+,concrete),r(+,force)]), ou([r(+,concrete),r(+,organization)]),
        ou([r(+,human),r(+,organization)]), ou([r(+,int_control),r(+,organization)]),
        ou([r(+,substance),et([r(+,concrete),r(+,plural)])]) ]).

% sans correspondance dans WordNet (formes et nombre) : jamais « vrai », mais « inconnu » possible
sans_correspondance(et([r(+,concrete),r(+,plural)])).
sans_correspondance(et([r(+,elongated)])).
sans_correspondance(et([r(+,nonrigid),r(+,elongated)])).
sans_correspondance(et([r(+,pointy)])).
sans_correspondance(et([r(+,refl)])).
% contradictoires avec WordNet parce que VerbNet les écrit ainsi (organization, nœud séparé) : limite déclarée
insatisfiable_dans_verbnet(et([r(+,animate),r(+,organization)])).
insatisfiable_dans_verbnet(et([r(+,concrete),r(+,organization)])).

:- begin_tests(table_des_types).

test(les_comptes) :-
    findall(E, expression_vn(E), Es), sort(Es, S), length(Es, N), length(S, N), assertion(N == 51),
    findall(T, types_synsets(T, _), Ts), length(Ts, NT), assertion(NT == 22).

test(chaque_expression_de_verbnet_est_satisfiable, [forall(( expression_vn(E), \+ sans_correspondance(E),
                                                            \+ insatisfiable_dans_verbnet(E) ))]) :-
    assertion(once(exemple(E, _, vrai))).

test(sans_correspondance_inconnu_jamais_vrai, [forall(sans_correspondance(E))]) :-
    assertion(\+ exemple(E, _, vrai)), assertion(once(exemple(E, _, inconnu))).

test(limite_declaree, [forall(insatisfiable_dans_verbnet(E))]) :-
    assertion(\+ exemple(E, _, vrai)).

% la figure de VerbNet : un sous-type est satisfait => son type l'est
test(la_table_suit_la_hierarchie_de_verbnet, [forall(hierarchie_vn(Enfant, Parent))]) :-
    types_synsets(Enfant, Ss), assertion(Ss \== []),
    forall(member(X, Ss), assertion(( type_wn(X, Parent, V), V == vrai ))).

test(lieu_non_region_les_lieux_ordinaires,
     [forall(member(M, [church_building, garden, city, room, mountain, river]))]) :-
    exemple(et([r(+,location),r(-,region)]), M, V), assertion(V == vrai).

test(lieu_non_region_refuse_ce_qui_n_est_pas_un_lieu, [forall(member(M, [idea, money, noon]))]) :-
    exemple(et([r(+,location),r(-,region)]), M, V), assertion(V == faux).

test(exemples_par_type,
     [forall(member(M-T, [hat-garment, shoe-garment, hair-body_part, hand-animate, money-currency, dollar-currency,
                          bread-comestible, wine-comestible, bread-biotic, music-sound, noon-time, day-time, wind-force,
                          wind-int_control, computer-machine, ship-machine, sword-solid, water-substance,
                          angel-animate, woman-human]))]) :-
    exemple(r(+,T), M, V), assertion(V == vrai).

test(organisation_n_est_pas_int_control) :-
    exemple(r(+,int_control), church_institution, V), assertion(V == faux),
    exemple(r(+,organization), church_institution, W), assertion(W == vrai).

test(type_inconnu_de_verbnet_refuse, [throws(error(domain_error(type_de_verbnet, licorne), _))]) :-
    type_du_synset(['wn30:00001740-n'], licorne, _).

:- end_tests(table_des_types).

cadre_give([f(sujet, role('Agent', et([]))), verbe, f(objet, role('Theme', et([]))),
            f(pp(preps([to])), role('Recipient', et([])))]).
cadre_prop([f(sujet, role('Agent', et([]))), verbe, f(objet, role('Theme', et([r(+, that_comp)])))]).
roles_give(['Agent'-ou([r(+, animate), r(+, organization)]), 'Theme'-et([r(+, concrete)]), 'Recipient'-et([])]).

% un monde de sens : le type d'un sens (personne, épée, idée, sans synset)
type_de(personne, T, V) :- ( memberchk(T, [animate, human, concrete, int_control]) -> V = vrai ; memberchk(T, [refl, plural]) -> V = inconnu ; V = faux ).
type_de(epee, T, V) :- ( T == concrete -> V = vrai ; V = faux ).
type_de(idee, T, V) :- ( T == abstract -> V = vrai ; V = faux ).
type_de(sans_synset, _, inconnu).

:- begin_tests(selection).

test(restrictions_de_la_position_sans_les_roles_sans_restriction) :-
    cadre_give(C), roles_give(R),
    restrictions_pour(sujet, [C], R, A), restrictions_pour(objet, [C], R, B), restrictions_pour(pp(to), [C], R, T),
    restrictions_pour(pp(from), [C], R, F),
    assertion(A == [ou([r(+, animate), r(+, organization)])]), assertion(B == [et([r(+, concrete)])]),
    assertion(T == []), assertion(F == []).

test(une_position_propositionnelle_n_est_pas_un_nom) :-
    cadre_prop(C), roles_give(R), restrictions_pour(objet, [C], R, A), assertion(A == []).

test(prepositions_de_classe_et_quelconques) :-
    C = [f(pp(classe(et([r(+, loc)]))), role('Recipient', et([]))), f(pp(quelconque), role('Agent', et([])))],
    R = ['Recipient'-et([r(+, concrete)]), 'Agent'-et([r(+, animate)])],
    restrictions_pour(pp(near), [C], R, A), assertion(A == [et([r(+, animate)]), et([r(+, concrete)])]).

test(trois_valeurs) :-
    satisfait(et([r(+, animate), r(-, region)]), type_de(personne), V1),
    satisfait(r(-, animate), type_de(personne), V2),
    satisfait(et([r(+, animate), r(+, plural)]), type_de(personne), V3),
    satisfait(ou([r(+, organization), r(+, plural)]), type_de(personne), V4),
    satisfait(ou([r(+, animate), r(+, plural)]), type_de(personne), V5),
    satisfait(r(+, animate), type_de(sans_synset), V6),
    assertion([V1, V2, V3, V4, V5, V6] == [vrai, faux, inconnu, inconnu, vrai, inconnu]).

% une restriction d'animé préfère la personne, puis l'inconnu, puis le reste, et ne retire rien
test(cle_classe_sans_retirer) :-
    Att = [et([r(+, animate)])],
    findall(S-K, ( member(S, [epee, idee, personne, sans_synset]), cle_selection(Att, type_de(S), K) ), Ps),
    classer(Ps, Gs), assertion(Gs == [[personne], [sans_synset], [epee, idee]]),
    union_des_groupes(Gs, U), assertion(U == [epee, idee, personne, sans_synset]).

% une personnification : le seul sens abstrait reste candidat quand aucun sens ne satisfait la restriction
test(personnification_le_sens_abstrait_n_est_pas_exclu) :-
    Att = [et([r(+, animate)])],
    cle_selection(Att, type_de(idee), K), assertion(K == sel(2)),
    classer([idee-K], Gs), assertion(Gs == [[idee]]).

test(sans_attente_abstention) :-
    findall(S-K, ( member(S, [epee, idee, personne]), cle_selection([], type_de(S), K) ), Ps),
    classer(Ps, Gs), assertion(abstention(Gs)).

test(invariance_a_l_ordre, [forall(between(1, 20, I))]) :-
    set_random(seed(I)),
    Att0 = [et([r(+, animate)]), et([r(+, concrete)])], random_permutation(Att0, Att),
    random_permutation([epee, idee, personne, sans_synset], Ids),
    findall(S-K, ( member(S, Ids), cle_selection(Att, type_de(S), K) ), Ps),
    classer(Ps, Gs), assertion(Gs == [[epee, personne], [sans_synset], [idee]]).

test(deterministe, [nondet]) :-
    findall(K, cle_selection([et([r(+, animate)])], type_de(personne), K), Ks), assertion(Ks == [sel(0)]).

test(correspondance_des_types_bien_formee) :-
    findall(T, types_synsets(T, _), Ts), sort(Ts, S), length(Ts, N), length(S, N),
    forall(types_synsets(_, Ss),
           ( assertion(Ss = [_|_]), forall(member(X, Ss), assertion(re_match("^wn30:[0-9]{8}-n$", X))) )),
    assertion(\+ types_synsets(plural, _)), assertion(\+ types_synsets(refl, _)).

:- end_tests(selection).

% =====================================================================================================================
% rôles et structure argumentative
% =====================================================================================================================

intransitif(cadre(somebody, [])).
transitif(cadre(somebody, [objet(something)])).
chose(cadre(something, [])).
double(cadre(somebody, [objet(somebody), objet(something)])).
a_to(cadre(somebody, [objet(something), pp(to, somebody)])).
avec(cadre(somebody, [objet(somebody), pp(with, something)])).

:- begin_tests(roles).

test(valence) :-
    intransitif(I), transitif(T),
    assertion(cadre_compatible(I, present([somebody]), absent)),
    assertion(\+ cadre_compatible(I, present([somebody]), present([something]))),
    assertion(cadre_compatible(T, present([somebody]), present([something]))),
    assertion(\+ cadre_compatible(T, present([somebody]), absent)),
    assertion(cadre_compatible(T, absent, present([something]))).

test(sorte_du_sujet_par_il_existe) :-
    intransitif(I), chose(C),
    assertion(cadre_compatible(I, present([something, somebody]), absent)),   % « il existe un sens »
    assertion(\+ cadre_compatible(I, present([something]), absent)),
    assertion(cadre_compatible(C, present([something]), absent)),
    assertion(\+ cadre_compatible(C, present([somebody]), absent)).

test(cle_verbe_trois_rangs) :-
    intransitif(I), transitif(T),
    cle_verbe([I, T], present([somebody]), absent, K0), cle_verbe([], present([somebody]), absent, K1),
    cle_verbe([T], present([somebody]), absent, K2),
    assertion([K0, K1, K2] == [rv(0), rv(1), rv(2)]).

test(cle_verbe_ne_retire_rien_et_abstention) :-
    intransitif(I), transitif(T), chose(C),
    Senses = [s1-[I], s2-[T], s3-[], s4-[C]],
    findall(S-K, ( member(S-Cs, Senses), cle_verbe(Cs, present([somebody]), absent, K) ), Ps),
    classer(Ps, Gs), assertion(Gs == [[s1], [s3], [s2, s4]]), union_des_groupes(Gs, U), assertion(U == [s1, s2, s3, s4]),
    random_permutation(Ps, Ps2), classer(Ps2, G2), assertion(G2 == Gs).

test(sortes_attendues_par_position) :-
    double(D), a_to(A), avec(W), transitif(T), chose(C),
    sortes_attendues(agent, [T, C], S1), sortes_attendues(agent, [T], S2), sortes_attendues(patient, [T], S3),
    sortes_attendues(destinataire, [D, A], S4), sortes_attendues(instrument, [W], S5), sortes_attendues(lieu, [W], S6),
    assertion(S1 == [somebody, something]), assertion(S2 == [somebody]), assertion(S3 == [something]),
    assertion(S4 == [somebody]), assertion(S5 == [something]), assertion(S6 == []).

test(cle_nom) :-
    cle_nom([somebody], somebody, A), cle_nom([somebody], inconnu, B), cle_nom([somebody], something, C),
    cle_nom([somebody, something], something, D), cle_nom([], something, E),
    assertion([A, B, C, D, E] == [rn(0), rn(1), rn(2), rn(0), rn(0)]).

test(cadre_mal_forme_refuse, [throws(error(domain_error(sorte_de_cadre, x), _))]) :-
    cadre_compatible(cadre(x, []), present([somebody]), absent).

:- end_tests(roles).

% =====================================================================================================================
% Données : sorties d'UDPipe 1.4 (modèles UD 2.5) pour les phrases citées
% =====================================================================================================================

% An angel holding a sword.
ud(holding,
   [mot(1, 'An', a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 2, det, 0, 2),
    mot(2, angel, angel, 'NOUN', ['Number'='Sing'], 0, root, 3, 8),
    mot(3, holding, hold, 'VERB', ['VerbForm'='Ger'], 2, acl, 9, 16),
    mot(4, a, a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 5, det, 17, 18),
    mot(5, sword, sword, 'NOUN', ['Number'='Sing'], 3, obj, 19, 24),
    mot(6, '.', '.', 'PUNCT', [], 2, punct, 24, 25)]).
% A woman crowned by angels.
ud(crowned_by,
   [mot(1, 'A', a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 2, det, 0, 1),
    mot(2, woman, woman, 'NOUN', ['Number'='Sing'], 0, root, 2, 7),
    mot(3, crowned, crown, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 2, acl, 8, 15),
    mot(4, by, by, 'ADP', [], 5, case, 16, 18),
    mot(5, angels, angel, 'NOUN', ['Number'='Plur'], 3, obl, 19, 25),
    mot(6, '.', '.', 'PUNCT', [], 2, punct, 25, 26)]).
% A saint kneeling and holding a cross.
ud(coord_participes,
   [mot(1, 'A', a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 2, det, 0, 1),
    mot(2, saint, saint, 'NOUN', ['Number'='Sing'], 0, root, 2, 7),
    mot(3, kneeling, knee, 'VERB', ['VerbForm'='Ger'], 2, acl, 8, 16),
    mot(4, and, and, 'CCONJ', [], 5, cc, 17, 20),
    mot(5, holding, hold, 'VERB', ['VerbForm'='Ger'], 3, conj, 21, 28),
    mot(6, a, a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 7, det, 29, 30),
    mot(7, cross, cross, 'NOUN', ['Number'='Sing'], 5, obj, 31, 36),
    mot(8, '.', '.', 'PUNCT', [], 2, punct, 36, 37)]).
% The saint is crowned and adorned by angels.
ud(coord_passifs,
   [mot(1, 'The', the, 'DET', ['Definite'='Def', 'PronType'='Art'], 2, det, 0, 3),
    mot(2, saint, saint, 'NOUN', ['Number'='Sing'], 4, 'nsubj:pass', 4, 9),
    mot(3, is, be, 'AUX', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 4, 'aux:pass', 10, 12),
    mot(4, crowned, crown, 'VERB', ['Tense'='Past', 'VerbForm'='Part', 'Voice'='Pass'], 0, root, 13, 20),
    mot(5, and, and, 'CCONJ', [], 6, cc, 21, 24),
    mot(6, adorned, adorn, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 4, conj, 25, 32),
    mot(7, by, by, 'ADP', [], 8, case, 33, 35),
    mot(8, angels, angel, 'NOUN', ['Number'='Plur'], 4, obl, 36, 42),
    mot(9, '.', '.', 'PUNCT', [], 4, punct, 42, 43)]).
% The king stands and raises his sword, and the saint is crowned and adorned by angels.
ud(deux_coordinations,
   [mot(1, 'The', the, 'DET', ['Definite'='Def', 'PronType'='Art'], 2, det, 0, 3),
    mot(2, king, king, 'NOUN', ['Number'='Sing'], 3, nsubj, 4, 8),
    mot(3, stands, stand, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root, 9, 15),
    mot(4, and, and, 'CCONJ', [], 5, cc, 16, 19),
    mot(5, raises, raise, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 3, conj, 20, 26),
    mot(6, his, he, 'PRON', ['Gender'='Masc', 'Number'='Sing', 'Person'='3', 'Poss'='Yes', 'PronType'='Prs'], 7, 'nmod:poss', 27, 30),
    mot(7, sword, sword, 'NOUN', ['Number'='Sing'], 5, obj, 31, 36),
    mot(8, ',', ',', 'PUNCT', [], 13, punct, 36, 37),
    mot(9, and, and, 'CCONJ', [], 13, cc, 38, 41),
    mot(10, the, the, 'DET', ['Definite'='Def', 'PronType'='Art'], 11, det, 42, 45),
    mot(11, saint, saint, 'NOUN', ['Number'='Sing'], 13, 'nsubj:pass', 46, 51),
    mot(12, is, be, 'AUX', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 13, 'aux:pass', 52, 54),
    mot(13, crowned, crown, 'VERB', ['Tense'='Past', 'VerbForm'='Part', 'Voice'='Pass'], 3, conj, 55, 62),
    mot(14, and, and, 'CCONJ', [], 15, cc, 63, 66),
    mot(15, adorned, adorn, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 13, conj, 67, 74),
    mot(16, by, by, 'ADP', [], 17, case, 75, 77),
    mot(17, angels, angel, 'NOUN', ['Number'='Plur'], 13, obl, 78, 84),
    mot(18, '.', '.', 'PUNCT', [], 3, punct, 84, 85)]).
% The boy was stripped and beaten by soldiers.
ud(coord_aux_partage,
   [mot(1, 'The', the, 'DET', ['Definite'='Def', 'PronType'='Art'], 2, det, 0, 3),
    mot(2, boy, boy, 'NOUN', ['Number'='Sing'], 4, 'nsubj:pass', 4, 7),
    mot(3, was, be, 'AUX', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Past', 'VerbForm'='Fin'], 4, 'aux:pass', 8, 11),
    mot(4, stripped, stripp, 'VERB', ['Tense'='Past', 'VerbForm'='Part', 'Voice'='Pass'], 0, root, 12, 20),
    mot(5, and, and, 'CCONJ', [], 6, cc, 21, 24),
    mot(6, beaten, beat, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 4, conj, 25, 31),
    mot(7, by, by, 'ADP', [], 8, case, 32, 34),
    mot(8, soldiers, soldier, 'NOUN', ['Number'='Plur'], 4, obl, 35, 43),
    mot(9, '.', '.', 'PUNCT', [], 4, punct, 43, 44)]).
% The woman who holds a mirror and wears a crown.
ud(coord_relative,
   [mot(1, 'The', the, 'DET', ['Definite'='Def', 'PronType'='Art'], 2, det, 0, 3),
    mot(2, woman, woman, 'NOUN', ['Number'='Sing'], 0, root, 4, 9),
    mot(3, who, who, 'PRON', ['PronType'='Rel'], 4, nsubj, 10, 13),
    mot(4, holds, hold, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 2, 'acl:relcl', 14, 19),
    mot(5, a, a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 6, det, 20, 21),
    mot(6, mirror, mirror, 'NOUN', ['Number'='Sing'], 4, obj, 22, 28),
    mot(7, and, and, 'CCONJ', [], 8, cc, 29, 32),
    mot(8, wears, wear, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 4, conj, 33, 38),
    mot(9, a, a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 10, det, 39, 40),
    mot(10, crown, crown, 'NOUN', ['Number'='Sing'], 8, obj, 41, 46),
    mot(11, '.', '.', 'PUNCT', [], 2, punct, 46, 47)]).
% The king stands and raises his sword.
ud(coord_actifs,
   [mot(1, 'The', the, 'DET', ['Definite'='Def', 'PronType'='Art'], 2, det, 0, 3),
    mot(2, king, king, 'NOUN', ['Number'='Sing'], 3, nsubj, 4, 8),
    mot(3, stands, stand, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root, 9, 15),
    mot(4, and, and, 'CCONJ', [], 5, cc, 16, 19),
    mot(5, raises, raise, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 3, conj, 20, 26),
    mot(6, his, he, 'PRON', ['Gender'='Masc', 'Number'='Sing', 'Person'='3', 'Poss'='Yes', 'PronType'='Prs'], 7, 'nmod:poss', 27, 30),
    mot(7, sword, sword, 'NOUN', ['Number'='Sing'], 5, obj, 31, 36),
    mot(8, '.', '.', 'PUNCT', [], 3, punct, 36, 37)]).
% The queen is crowned and holds a sceptre.
ud(coord_voix_mixtes,
   [mot(1, 'The', the, 'DET', ['Definite'='Def', 'PronType'='Art'], 2, det, 0, 3),
    mot(2, queen, queen, 'NOUN', ['Number'='Sing'], 4, 'nsubj:pass', 4, 9),
    mot(3, is, be, 'AUX', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 4, 'aux:pass', 10, 12),
    mot(4, crowned, crown, 'VERB', ['Tense'='Past', 'VerbForm'='Part', 'Voice'='Pass'], 0, root, 13, 20),
    mot(5, and, and, 'CCONJ', [], 6, cc, 21, 24),
    mot(6, holds, hold, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 4, conj, 25, 30),
    mot(7, a, a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 8, det, 31, 32),
    mot(8, sceptre, sceptre, 'NOUN', ['Number'='Sing'], 6, obj, 33, 40),
    mot(9, '.', '.', 'PUNCT', [], 4, punct, 40, 41)]).
% The act of holding a cross.
ud(acte_de,
   [mot(1, 'The', the, 'DET', ['Definite'='Def', 'PronType'='Art'], 2, det, 0, 3),
    mot(2, act, act, 'NOUN', ['Number'='Sing'], 0, root, 4, 7),
    mot(3, of, of, 'SCONJ', [], 4, mark, 8, 10),
    mot(4, holding, hold, 'VERB', ['VerbForm'='Ger'], 2, acl, 11, 18),
    mot(5, a, a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 6, det, 19, 20),
    mot(6, cross, cross, 'NOUN', ['Number'='Sing'], 4, obj, 21, 26),
    mot(7, '.', '.', 'PUNCT', [], 2, punct, 26, 27)]).
% A winged child holding a torch.
ud(amod_ing,
   [mot(1, 'A', a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 3, det, 0, 1),
    mot(2, winged, win, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 3, amod, 2, 8),
    mot(3, child, child, 'NOUN', ['Number'='Sing'], 0, root, 9, 14),
    mot(4, holding, hold, 'VERB', ['VerbForm'='Ger'], 3, acl, 15, 22),
    mot(5, a, a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 6, det, 23, 24),
    mot(6, torch, torch, 'NOUN', ['Number'='Sing'], 4, obj, 25, 30),
    mot(7, '.', '.', 'PUNCT', [], 3, punct, 30, 31)]).
% A fallen angel.
ud(amod_passe,
   [mot(1, 'A', a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 3, det, 0, 1),
    mot(2, fallen, fall, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 3, amod, 2, 8),
    mot(3, angel, angel, 'NOUN', ['Number'='Sing'], 0, root, 9, 14),
    mot(4, '.', '.', 'PUNCT', [], 3, punct, 14, 15)]).
% A woman has knelt by the altar.
ud(parfait,
   [mot(1, 'A', a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 2, det, 0, 1),
    mot(2, woman, woman, 'NOUN', ['Number'='Sing'], 4, nsubj, 2, 7),
    mot(3, has, have, 'AUX', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 4, aux, 8, 11),
    mot(4, knelt, knelt, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 0, root, 12, 17),
    mot(5, by, by, 'ADP', [], 7, case, 18, 20),
    mot(6, the, the, 'DET', ['Definite'='Def', 'PronType'='Art'], 7, det, 21, 24),
    mot(7, altar, altar, 'NOUN', ['Number'='Sing'], 4, obl, 25, 30),
    mot(8, '.', '.', 'PUNCT', [], 4, punct, 30, 31)]).
% She holds a mirror.
ud(pronom_elle,
   [mot(1, 'She', she, 'PRON', ['Case'='Nom', 'Gender'='Fem', 'Number'='Sing', 'Person'='3', 'PronType'='Prs'], 2, nsubj, 0, 3),
    mot(2, holds, hold, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root, 4, 9),
    mot(3, a, a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 4, det, 10, 11),
    mot(4, mirror, mirror, 'NOUN', ['Number'='Sing'], 2, obj, 12, 18),
    mot(5, '.', '.', 'PUNCT', [], 2, punct, 18, 19)]).
% He was crowned by an angel.
ud(pronom_passif,
   [mot(1, 'He', he, 'PRON', ['Case'='Nom', 'Gender'='Masc', 'Number'='Sing', 'Person'='3', 'PronType'='Prs'], 3, 'nsubj:pass', 0, 2),
    mot(2, was, be, 'AUX', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Past', 'VerbForm'='Fin'], 3, 'aux:pass', 3, 6),
    mot(3, crowned, crown, 'VERB', ['Tense'='Past', 'VerbForm'='Part', 'Voice'='Pass'], 0, root, 7, 14),
    mot(4, by, by, 'ADP', [], 6, case, 15, 17),
    mot(5, an, a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 6, det, 18, 20),
    mot(6, angel, angel, 'NOUN', ['Number'='Sing'], 3, obl, 21, 26),
    mot(7, '.', '.', 'PUNCT', [], 3, punct, 26, 27)]).
% It stands on a rock.
ud(pronom_it,
   [mot(1, 'It', it, 'PRON', ['Case'='Nom', 'Gender'='Neut', 'Number'='Sing', 'Person'='3', 'PronType'='Prs'], 2, nsubj, 0, 2),
    mot(2, stands, stand, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root, 3, 9),
    mot(3, on, on, 'ADP', [], 5, case, 10, 12),
    mot(4, a, a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 5, det, 13, 14),
    mot(5, rock, rock, 'NOUN', ['Number'='Sing'], 2, obl, 15, 19),
    mot(6, '.', '.', 'PUNCT', [], 2, punct, 19, 20)]).
% Un ange tenant une épée.
ud(fr_tenant,
   [mot(1, 'Un', un, 'DET', ['Definite'='Ind', 'Gender'='Masc', 'Number'='Sing', 'PronType'='Art'], 2, det, 0, 2),
    mot(2, ange, ange, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 0, root, 3, 7),
    mot(3, tenant, tenir, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 2, acl, 8, 14),
    mot(4, une, un, 'DET', ['Definite'='Ind', 'Gender'='Fem', 'Number'='Sing', 'PronType'='Art'], 5, det, 15, 18),
    mot(5, épée, épée, 'NOUN', ['Gender'='Fem', 'Number'='Sing'], 3, obj, 19, 23),
    mot(6, '.', '.', 'PUNCT', [], 2, punct, 23, 24)]).
% Une femme couronnée par des anges.
ud(fr_couronnee,
   [mot(1, 'Une', un, 'DET', ['Definite'='Ind', 'Gender'='Fem', 'Number'='Sing', 'PronType'='Art'], 2, det, 0, 3),
    mot(2, femme, femme, 'NOUN', ['Gender'='Fem', 'Number'='Sing'], 0, root, 4, 9),
    mot(3, couronnée, couronner, 'VERB', ['Gender'='Fem', 'Number'='Sing', 'Tense'='Past', 'VerbForm'='Part'], 2, acl, 10, 19),
    mot(4, par, par, 'ADP', [], 7, case, 20, 23),
    mot(5, de, de, 'ADP', [], 7, case, 24, 27),
    mot(6, les, le, 'DET', ['Definite'='Def', 'Gender'='Masc', 'Number'='Plur', 'PronType'='Art'], 7, det, 24, 27),
    mot(7, anges, ange, 'NOUN', ['Gender'='Masc', 'Number'='Plur'], 3, 'obl:agent', 28, 33),
    mot(8, '.', '.', 'PUNCT', [], 2, punct, 33, 34)]).
% Saint aimé et couronné par le Christ.
ud(fr_coord_participes,
   [mot(1, 'Saint', saint, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 0, root, 0, 5),
    mot(2, aimé, aimer, 'VERB', ['Gender'='Masc', 'Number'='Sing', 'Tense'='Past', 'VerbForm'='Part'], 1, acl, 6, 10),
    mot(3, et, et, 'CCONJ', [], 4, cc, 11, 13),
    mot(4, couronné, couronner, 'VERB', ['Gender'='Masc', 'Number'='Sing', 'Tense'='Past', 'VerbForm'='Part'], 2, conj, 14, 22),
    mot(5, par, par, 'ADP', [], 7, case, 23, 26),
    mot(6, le, le, 'DET', ['Definite'='Def', 'Gender'='Masc', 'Number'='Sing', 'PronType'='Art'], 7, det, 27, 29),
    mot(7, 'Christ', 'Christ', 'PROPN', [], 2, 'obl:agent', 30, 36),
    mot(8, '.', '.', 'PUNCT', [], 1, punct, 36, 37)]).
% Le roi se tient debout et lève son épée.
ud(fr_coord_actifs,
   [mot(1, 'Le', le, 'DET', ['Definite'='Def', 'Gender'='Masc', 'Number'='Sing', 'PronType'='Art'], 2, det, 0, 2),
    mot(2, roi, roi, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 4, nsubj, 3, 6),
    mot(3, se, se, 'PRON', ['Person'='3', 'PronType'='Prs'], 4, 'expl:pass', 7, 9),
    mot(4, tient, tenir, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root, 10, 15),
    mot(5, debout, debout, 'ADV', [], 4, advmod, 16, 22),
    mot(6, et, et, 'CCONJ', [], 7, cc, 23, 25),
    mot(7, lève, lever, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 4, conj, 26, 30),
    mot(8, son, son, 'DET', ['Gender'='Fem', 'Number'='Sing', 'Poss'='Yes', 'PronType'='Prs'], 9, det, 31, 34),
    mot(9, épée, épée, 'NOUN', ['Gender'='Fem', 'Number'='Sing'], 7, obj, 35, 39),
    mot(10, '.', '.', 'PUNCT', [], 4, punct, 39, 40)]).

% =====================================================================================================================
% Données : fermetures par hyperonymie de WordNet 3.0 (data.noun, @ et @i) des synsets de la table et d'exemples
% =====================================================================================================================

% bread : bread
mot_type(bread, 'wn30:07679356-n').
% wine : wine
mot_type(wine, 'wn30:07891726-n').
% church_building : church
mot_type(church_building, 'wn30:03028079-n').
% garden : garden
mot_type(garden, 'wn30:03417345-n').
% city : city
mot_type(city, 'wn30:08540903-n').
% room : room
mot_type(room, 'wn30:04105893-n').
% mountain : mountain
mot_type(mountain, 'wn30:09359803-n').
% river : river
mot_type(river, 'wn30:09411430-n').
% hat : hat
mot_type(hat, 'wn30:03497657-n').
% shoe : shoe
mot_type(shoe, 'wn30:04199027-n').
% hair : hair
mot_type(hair, 'wn30:05254795-n').
% hand : hand
mot_type(hand, 'wn30:05564590-n').
% dollar : dollar
mot_type(dollar, 'wn30:13661273-n').
% money : money
mot_type(money, 'wn30:13384557-n').
% sword : sword
mot_type(sword, 'wn30:04373894-n').
% angel : angel
mot_type(angel, 'wn30:09538915-n').
% wind : wind
mot_type(wind, 'wn30:11525955-n').
% water : water
mot_type(water, 'wn30:14845743-n').
% party_event : party
mot_type(party_event, 'wn30:07447641-n').
% woman : woman
mot_type(woman, 'wn30:10787470-n').
% church_institution : church
mot_type(church_institution, 'wn30:08082602-n').
% noon : noon
mot_type(noon, 'wn30:15165490-n').
% day : day
mot_type(day, 'wn30:15155220-n').
% music : music
mot_type(music, 'wn30:07020895-n').
% horse : horse
mot_type(horse, 'wn30:02374451-n').
% computer : computer
mot_type(computer, 'wn30:03082979-n').
% ship : ship
mot_type(ship, 'wn30:04194289-n').
% idea : idea
mot_type(idea, 'wn30:05833840-n').
% family : family
mot_type(family, 'wn30:07970406-n').
ferm('wn30:00001930-n', ['wn30:00001740-n', 'wn30:00001930-n']).
ferm('wn30:00002137-n', ['wn30:00001740-n', 'wn30:00002137-n']).
ferm('wn30:00002684-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n']).
ferm('wn30:00004475-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n', 'wn30:00003553-n', 'wn30:00004258-n',
    'wn30:00004475-n']).
ferm('wn30:00007846-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n', 'wn30:00003553-n', 'wn30:00004258-n',
    'wn30:00004475-n', 'wn30:00007347-n', 'wn30:00007846-n']).
ferm('wn30:00015388-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n', 'wn30:00003553-n', 'wn30:00004258-n',
    'wn30:00004475-n', 'wn30:00015388-n']).
ferm('wn30:00020827-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00020827-n']).
ferm('wn30:00021265-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00020090-n', 'wn30:00020827-n', 'wn30:00021265-n']).
ferm('wn30:00027167-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n', 'wn30:00027167-n']).
ferm('wn30:00028270-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00024264-n', 'wn30:00028270-n']).
ferm('wn30:00029378-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00023100-n', 'wn30:00029378-n']).
ferm('wn30:00033020-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00033020-n']).
ferm('wn30:02374451-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n', 'wn30:00003553-n', 'wn30:00004258-n',
    'wn30:00004475-n', 'wn30:00015388-n', 'wn30:01466257-n', 'wn30:01471682-n', 'wn30:01861778-n', 'wn30:01886756-n',
    'wn30:02370806-n', 'wn30:02373336-n', 'wn30:02374149-n', 'wn30:02374451-n']).
ferm('wn30:03028079-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n', 'wn30:00003553-n', 'wn30:00021939-n',
    'wn30:02913152-n', 'wn30:03028079-n', 'wn30:03953416-n', 'wn30:04341686-n']).
ferm('wn30:03051540-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n', 'wn30:00003553-n', 'wn30:00021939-n',
    'wn30:03051540-n', 'wn30:03076708-n', 'wn30:03093574-n', 'wn30:03122748-n']).
ferm('wn30:03082979-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n', 'wn30:00003553-n', 'wn30:00021939-n',
    'wn30:03082979-n', 'wn30:03183080-n', 'wn30:03575240-n', 'wn30:03699975-n']).
ferm('wn30:03380867-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n', 'wn30:00003553-n', 'wn30:00021939-n',
    'wn30:03122748-n', 'wn30:03380867-n']).
ferm('wn30:03417345-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n', 'wn30:00027167-n', 'wn30:03417345-n',
    'wn30:08574314-n', 'wn30:08630985-n', 'wn30:08673395-n', 'wn30:08674739-n']).
ferm('wn30:03497657-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n', 'wn30:00003553-n', 'wn30:00021939-n',
    'wn30:03051540-n', 'wn30:03076708-n', 'wn30:03093574-n', 'wn30:03122748-n', 'wn30:03497657-n', 'wn30:03502509-n']).
ferm('wn30:03699975-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n', 'wn30:00003553-n', 'wn30:00021939-n',
    'wn30:03183080-n', 'wn30:03575240-n', 'wn30:03699975-n']).
ferm('wn30:04105893-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n', 'wn30:00003553-n', 'wn30:00021939-n',
    'wn30:02735688-n', 'wn30:04105893-n', 'wn30:04341686-n']).
ferm('wn30:04194289-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n', 'wn30:00003553-n', 'wn30:00021939-n',
    'wn30:03100490-n', 'wn30:03125870-n', 'wn30:03575240-n', 'wn30:04194289-n', 'wn30:04524313-n', 'wn30:04530566-n']).
ferm('wn30:04199027-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n', 'wn30:00003553-n', 'wn30:00021939-n',
    'wn30:03122748-n', 'wn30:03380867-n', 'wn30:04199027-n']).
ferm('wn30:04373894-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n', 'wn30:00003553-n', 'wn30:00021939-n',
    'wn30:03183080-n', 'wn30:03574816-n', 'wn30:03575240-n', 'wn30:04373894-n', 'wn30:04565375-n']).
ferm('wn30:04524313-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n', 'wn30:00003553-n', 'wn30:00021939-n',
    'wn30:03100490-n', 'wn30:03575240-n', 'wn30:04524313-n']).
ferm('wn30:04981139-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00024264-n', 'wn30:04916342-n', 'wn30:04981139-n',
    'wn30:04983122-n']).
ferm('wn30:05220461-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002452-n', 'wn30:05220461-n', 'wn30:09385911-n']).
ferm('wn30:05237755-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n', 'wn30:00003553-n', 'wn30:00019128-n',
    'wn30:05237755-n', 'wn30:09257949-n']).
ferm('wn30:05254795-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n', 'wn30:00003553-n', 'wn30:00019128-n',
    'wn30:05237755-n', 'wn30:05254795-n', 'wn30:09257949-n']).
ferm('wn30:05564590-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002452-n', 'wn30:05220461-n', 'wn30:05225090-n',
    'wn30:05564590-n', 'wn30:05566919-n', 'wn30:09385911-n']).
ferm('wn30:05625879-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00023100-n', 'wn30:00023271-n', 'wn30:05616246-n',
    'wn30:05624700-n', 'wn30:05625465-n', 'wn30:05625879-n']).
ferm('wn30:05718254-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00023100-n', 'wn30:00023271-n', 'wn30:05701363-n',
    'wn30:05701944-n', 'wn30:05708432-n', 'wn30:05712076-n', 'wn30:05718254-n']).
ferm('wn30:05833840-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00023100-n', 'wn30:00023271-n', 'wn30:05809192-n',
    'wn30:05833840-n']).
ferm('wn30:07020895-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00033020-n', 'wn30:07020895-n', 'wn30:07109019-n']).
ferm('wn30:07109019-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00033020-n', 'wn30:07109019-n']).
ferm('wn30:07371293-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00023100-n', 'wn30:00029378-n', 'wn30:07283608-n',
    'wn30:07371293-n']).
ferm('wn30:07447641-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00023100-n', 'wn30:00029378-n', 'wn30:07288639-n',
    'wn30:07447261-n', 'wn30:07447641-n']).
ferm('wn30:07555863-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00020827-n', 'wn30:07555863-n', 'wn30:15046900-n']).
ferm('wn30:07679356-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00020090-n', 'wn30:00020827-n', 'wn30:00021265-n',
    'wn30:07555863-n', 'wn30:07566340-n', 'wn30:07566863-n', 'wn30:07622061-n', 'wn30:07679356-n', 'wn30:15046900-n']).
ferm('wn30:07891726-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002137-n', 'wn30:00007347-n', 'wn30:00019613-n',
    'wn30:00020090-n', 'wn30:00020827-n', 'wn30:00021265-n', 'wn30:00031921-n', 'wn30:03247620-n', 'wn30:03248958-n',
    'wn30:07881800-n', 'wn30:07884567-n', 'wn30:07891726-n', 'wn30:13809207-n', 'wn30:14778436-n', 'wn30:14939900-n',
    'wn30:14940386-n']).
ferm('wn30:07942152-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00031264-n', 'wn30:07942152-n']).
ferm('wn30:07970406-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00031264-n', 'wn30:07950920-n', 'wn30:07969695-n',
    'wn30:07970406-n']).
ferm('wn30:07993929-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00031264-n', 'wn30:07941170-n', 'wn30:07993929-n']).
ferm('wn30:08008335-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00031264-n', 'wn30:07950920-n', 'wn30:08008335-n']).
ferm('wn30:08082602-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00031264-n', 'wn30:07950920-n', 'wn30:08008335-n',
    'wn30:08053576-n', 'wn30:08081668-n', 'wn30:08082602-n']).
ferm('wn30:08540903-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n', 'wn30:00027167-n', 'wn30:08491826-n',
    'wn30:08540903-n', 'wn30:08552138-n', 'wn30:08630985-n']).
ferm('wn30:09210604-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00020827-n', 'wn30:09210604-n', 'wn30:14877585-n',
    'wn30:14939445-n']).
ferm('wn30:09225146-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002452-n', 'wn30:09225146-n']).
ferm('wn30:09359803-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n', 'wn30:09287968-n', 'wn30:09359803-n',
    'wn30:09366317-n']).
ferm('wn30:09411430-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002452-n', 'wn30:09225146-n', 'wn30:09411430-n',
    'wn30:09448361-n']).
ferm('wn30:09483738-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00023100-n', 'wn30:00023271-n', 'wn30:05616246-n',
    'wn30:05624700-n', 'wn30:05625465-n', 'wn30:09483738-n']).
ferm('wn30:09504135-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00023100-n', 'wn30:00023271-n', 'wn30:05809192-n',
    'wn30:05941423-n', 'wn30:09504135-n']).
ferm('wn30:09538915-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00023100-n', 'wn30:00023271-n', 'wn30:05809192-n',
    'wn30:05941423-n', 'wn30:09504135-n', 'wn30:09538915-n']).
ferm('wn30:10787470-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n', 'wn30:00003553-n', 'wn30:00004258-n',
    'wn30:00004475-n', 'wn30:00007347-n', 'wn30:00007846-n', 'wn30:09605289-n', 'wn30:09619168-n', 'wn30:10787470-n']).
ferm('wn30:11408559-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00029677-n', 'wn30:00034213-n', 'wn30:11408559-n']).
ferm('wn30:11458624-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00029677-n', 'wn30:00034213-n', 'wn30:11408559-n',
    'wn30:11419404-n', 'wn30:11458624-n']).
ferm('wn30:11480930-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00029677-n', 'wn30:00034213-n', 'wn30:11408559-n',
    'wn30:11419404-n', 'wn30:11480698-n', 'wn30:11480930-n']).
ferm('wn30:11525955-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00029677-n', 'wn30:00034213-n', 'wn30:11408559-n',
    'wn30:11419404-n', 'wn30:11425580-n', 'wn30:11524662-n', 'wn30:11525955-n']).
ferm('wn30:13086908-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002684-n', 'wn30:00003553-n', 'wn30:00019128-n',
    'wn30:13086908-n']).
ferm('wn30:13250542-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00031921-n', 'wn30:00032613-n', 'wn30:13244109-n',
    'wn30:13250398-n', 'wn30:13250542-n']).
ferm('wn30:13331198-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00031921-n', 'wn30:00032613-n', 'wn30:13329641-n',
    'wn30:13331198-n']).
ferm('wn30:13384557-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00033615-n', 'wn30:07260623-n', 'wn30:13372961-n',
    'wn30:13384557-n', 'wn30:13577171-n']).
ferm('wn30:13385913-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00033615-n', 'wn30:07260623-n', 'wn30:13372961-n',
    'wn30:13385913-n', 'wn30:13577171-n']).
ferm('wn30:13604718-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00033615-n', 'wn30:13576101-n', 'wn30:13583724-n',
    'wn30:13604718-n']).
ferm('wn30:13661273-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00033615-n', 'wn30:13576101-n', 'wn30:13583724-n',
    'wn30:13604718-n', 'wn30:13661273-n']).
ferm('wn30:14845743-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00002137-n', 'wn30:00019613-n', 'wn30:00020827-n',
    'wn30:00031921-n', 'wn30:13809207-n', 'wn30:14580897-n', 'wn30:14618834-n', 'wn30:14806838-n', 'wn30:14818238-n',
    'wn30:14845743-n', 'wn30:14939445-n', 'wn30:14940100-n']).
ferm('wn30:15046900-n', ['wn30:00001740-n', 'wn30:00001930-n', 'wn30:00020827-n', 'wn30:15046900-n']).
ferm('wn30:15113229-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00033615-n', 'wn30:13575869-n', 'wn30:15113229-n']).
ferm('wn30:15129927-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00023100-n', 'wn30:00023271-n', 'wn30:05816287-n',
    'wn30:05816622-n', 'wn30:05816790-n', 'wn30:15129927-n']).
ferm('wn30:15154774-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00033615-n', 'wn30:15154774-n']).
ferm('wn30:15155220-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00033615-n', 'wn30:15154774-n', 'wn30:15155220-n']).
ferm('wn30:15165490-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00023100-n', 'wn30:00023271-n', 'wn30:05816287-n',
    'wn30:05816622-n', 'wn30:05816790-n', 'wn30:15129927-n', 'wn30:15165490-n', 'wn30:15228378-n']).
ferm('wn30:15180528-n', ['wn30:00001740-n', 'wn30:00002137-n', 'wn30:00033615-n', 'wn30:15180528-n']).
