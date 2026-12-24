:- encoding(utf8).
/*  Les cas d'une requête et le statut d'un code (docs/ETAPE2_SENS_LIBELLES.md, § 5.2, § 5.3, § 7.2 « exactitude des cas », § 1.3
    contre-modèle 41D262 ; docs/INTERPRETATIONS_ADMISSIBLES.md, § 3.5, définition 10). Interface : typage_cas (cas_de_requete/5,
    agreger/4), § 6.1. La ressource est un module de test (domaine/3, meme_point/3).

    Attendus : la table du § 5.2 et la définition 10, et une énumération exhaustive écrite ici (tous les cas de I_Δ). Le noyau n'est
    pas appelé : son statut local par cas est donné (§ 7.1 de la définition : etablie, etablie sous des hypothèses, écartée, écartée
    sous des hypothèses, contradictoire, non certifiée, inconnue, incomplet).

    Graine : OEDIPAMAAS_GRAINE_TYPAGE (20261224) ; tirages : OEDIPAMAAS_TYPAGE_CAS (600). */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(yall)).
:- use_module('aide_typage').
:- use_module('../../oedipamaas/typage/cas', []).

:- dynamic typ_src:domaine/3, typ_src:meme_point/3, ligne_vue/1.

source(Doms, Memes) :-
    retractall(typ_src:domaine(_, _, _)), retractall(typ_src:meme_point(_, _, _)),
    forall(member(P-R-E, Doms), assertz(typ_src:domaine(P, R, E))),
    forall(member(A-B, Memes), assertz(typ_src:meme_point(A, B, prefixe_herite(essai)))).

cas(Atomes, F, B, R) :- typage_cas:cas_de_requete(typ_src, Atomes, requete(q, F), B, R).
agreger(Rs, Cert, NF, S) :- typage_cas:agreger(Rs, Cert, NF, S).

certain([ sens(en, n, w, 1)-attestee(prov(essai, synset)), paire_disjointe(animal, plante)-postulat(essai, prov(essai, table)) ]).
incertain([ exhaustif(sens(en, n, w))-hypothese(connaissance_non_attestee, essai_k1, []),
            paire_disjointe(animal, plante)-postulat(essai, prov(essai, table)) ]).

% ---- la définition 10, sur une liste de statuts locaux (un par cas), « certain » = certificat certain et aucun point non fermé

positif(etablie). positif(etablie_sous_hypotheses(_)).
negatif(ecartee). negatif(ecartee_sous_hypotheses(_)).

attendu(Sts, Certain, Att) :-
    include(positif, Sts, Pos), include(negatif, Sts, Neg),
    length(Sts, N), length(Pos, NP), length(Neg, NN),
    (   memberchk(incomplet, Sts) -> Att = incomplet
    ;   NP > 0, NN > 0 -> Att = divergent
    ;   Certain == oui, maplist(==(etablie), Sts) -> Att = etabli
    ;   NP =:= N -> Att = conditionnel(totale)
    ;   NP > 0 -> Att = conditionnel(partielle)
    ;   Certain == oui, maplist(==(ecartee), Sts) -> Att = ecartee
    ;   NN =:= N -> Att = ecartee_sous_hypotheses(totale)
    ;   NN > 0 -> Att = ecartee_sous_hypotheses(partielle)
    ;   memberchk(contradictoire, Sts) -> Att = contradictoire
    ;   memberchk(non_certifiee, Sts) -> Att = non_certifie
    ;   Att = sans_suffisante ).

% la forme obtenue, ramenée à la même échelle
forme(divergent(_, _), divergent) :- !.
forme(conditionnel(totale, _), conditionnel(totale)) :- !.
forme(conditionnel(couverture(_), _), conditionnel(partielle)) :- !.
forme(ecartee_sous_hypotheses(totale, _), ecartee_sous_hypotheses(totale)) :- !.
forme(ecartee_sous_hypotheses(couverture(_), _), ecartee_sous_hypotheses(partielle)) :- !.
forme(S, S).

% un cas est dans le cylindre
dans_cylindre(Aff, Cyl) :- forall(member(choix(P, Vs), Cyl), ( memberchk(P-V, Aff), memberchk(V, Vs) )).

% la description par cylindres désigne exactement les cas du signe (« une description exacte »), chaque choix strict
couverture_exacte(couverture(Cyls), Cas, Positifs, Doms) :-
    findall(A, ( member(A, Cas), member(C, Cyls), dans_cylindre(A, C) ), As0), sort(As0, As),
    sort(Positifs, Ps),
    assertion(As == Ps),
    forall(( member(C, Cyls), member(choix(P, Vs), C) ),
           ( memberchk(P-R-_, Doms), assertion(( subset(Vs, R), \+ subset(R, Vs) )) )).

% ======================================================================================================================
:- begin_tests(typage_cas_requete).

test(tous_fixes_un_seul_cas) :-
    source([p1-[101]-fixe], []),
    cas([atome_point([], p1)], type(v(x), animal), 64, R),
    assertion(R = cas([cas([p1-101], requete(q, type(v(x), 101)))], [])).

test(point_ouvert_un_cas_par_valeur_en_ordre_standard) :-
    source([p1-[103, 101, 102]-ouvert], []),
    cas([atome_point([], p1)], type(v(x), fan), 64, cas(Cas, [])),
    findall(A, member(cas(A, _), Cas), As),
    assertion(As == [[p1-101], [p1-102], [p1-103]]),
    assertion(Cas = [cas(_, requete(q, type(v(x), 101)))|_]).

test(valeur_bot_sans_appel_au_noyau) :-
    source([p1-[101, bot]-ouvert], []),
    cas([atome_point([], p1)], type(v(x), fan), 64, cas(Cas, [])),
    assertion(memberchk(cas([p1-bot], sans_appui), Cas)),
    assertion(memberchk(cas([p1-101], requete(q, type(v(x), 101))), Cas)).

test(evenement_et_propriete_de_meme) :-
    source([p1-[201]-fixe, p2-[301]-fixe], []),
    cas([atome_point([1], p1), atome_point([2], p2)], et([evenement(v(e), courir), propriete(v(x), blanc)]), 64,
        cas([cas(_, requete(q, F))], [])),
    assertion(F == et([evenement(v(e), 201), propriete(v(x), 301)])).

% meme_point : ν(p) = ν(p'), deux cas et non quatre
test(meme_point_meme_valeur) :-
    source([p1-[101, 102]-ouvert, p2-[101, 102]-ouvert], [p1-p2]),
    cas([atome_point([1], p1), atome_point([2], p2)], et([type(v(x), w), type(v(y), w)]), 64, cas(Cas, [])),
    length(Cas, N), assertion(N == 2),
    forall(member(cas(A, _), Cas), ( memberchk(p1-V, A), assertion(memberchk(p2-V, A)) )).

test(point_vide_aucune_interpretation) :-
    source([p1-[]-vide, p2-[1, 2, 3]-ouvert], []),
    cas([atome_point([1], p1), atome_point([2], p2)], et([type(v(x), a), type(v(y), b)]), 64, R),
    assertion(R = aucune_interpretation(_)).

test(borne_des_cas_atteinte_pas_depassee) :-
    source([p1-[1, 2]-ouvert, p2-[3, 4]-ouvert], []),
    cas([atome_point([1], p1), atome_point([2], p2)], et([type(v(x), a), type(v(y), b)]), 4, R),
    assertion(R = cas([_, _, _, _], [])).

test(borne_des_cas_depassee_incomplet) :-
    source([p1-[1, 2]-ouvert, p2-[3, 4]-ouvert], []),
    cas([atome_point([1], p1), atome_point([2], p2)], et([type(v(x), a), type(v(y), b)]), 3, R),
    assertion(R = incomplet(borne_des_cas(3), 4)).

% un point absent de la ressource garde son lemme, pour diagnostic, et il est signalé
test(point_non_ferme) :-
    source([p1-[101]-fixe], []),
    cas([atome_point([1], p1), atome_point([2], p9)], et([type(v(x), a), type(v(y), b)]), 64, cas([cas(Aff, requete(q, F))], NF)),
    assertion(NF == [p9]), assertion(Aff == [p1-101]),
    assertion(F == et([type(v(x), 101), type(v(y), b)])).

:- end_tests(typage_cas_requete).

:- begin_tests(typage_cas_statut).

test(etabli_certificat_certain) :-
    certain(C), agreger([[p-1]-etablie, [p-2]-etablie], C, [], S), assertion(S == etabli).

% § 5.3 : une prémisse non certaine devient une hypothèse de sa nature ; pas d'etabli
test(certificat_incertain_conditionnel_total) :-
    incertain(C), agreger([[p-1]-etablie], C, [], S),
    assertion(S = conditionnel(totale, _)),
    S = conditionnel(_, Hs),
    assertion(memberchk(hyp(connaissance_non_attestee, connaissance(exhaustif(sens(en, n, w)), essai_k1, [])), Hs)).

test(sous_hypotheses_dans_un_cas) :-
    certain(C), agreger([[p-1]-etablie, [p-2]-etablie_sous_hypotheses([h_cas])], C, [], S),
    assertion(( S = conditionnel(totale, Hs), memberchk(h_cas, Hs) )).

test(un_positif_aucun_negatif_couverture_h) :-
    certain(C),
    agreger([[p-101]-etablie, [p-102]-inconnue, [p-103]-inconnue], C, [], S),
    assertion(S = conditionnel(couverture(_), _)),
    S = conditionnel(Cov, _),
    couverture_exacte(Cov, [[p-101], [p-102], [p-103]], [[p-101]], [p-[101, 102, 103]-ouvert]).

test(divergent_jamais_ecartee) :-
    certain(C), agreger([[p-1]-etablie, [p-2]-ecartee], C, [], S),
    assertion(S = divergent(_, _)).

test(incomplet_prime) :-
    certain(C), agreger([[p-1]-etablie, [p-2]-ecartee, [p-3]-incomplet], C, [], S),
    assertion(S == incomplet).

test(ecartee_certaine) :-
    certain(C), agreger([[p-1]-ecartee, [p-2]-ecartee], C, [], S), assertion(S == ecartee).

test(ecartee_incertaine) :-
    incertain(C), agreger([[p-1]-ecartee], C, [], S), assertion(S = ecartee_sous_hypotheses(totale, _)).

test(ecartee_partielle) :-
    certain(C), agreger([[p-1]-ecartee, [p-2]-inconnue], C, [], S),
    assertion(S = ecartee_sous_hypotheses(couverture(_), _)).

test(contradictoire_non_certifie_sans_suffisante) :-
    certain(C),
    agreger([[p-1]-contradictoire, [p-2]-inconnue], C, [], S1), assertion(S1 == contradictoire),
    agreger([[p-1]-non_certifiee, [p-2]-inconnue], C, [], S2), assertion(S2 == non_certifie),
    agreger([[p-1]-inconnue, [p-2]-inconnue], C, [], S3), assertion(S3 == sans_suffisante).

% point_non_ferme : au plus conditionnel (§ 5.2) ; la décision 3 retire l'union du lemme
test(point_non_ferme_jamais_etabli) :-
    certain(C), agreger([[p-1]-etablie], C, [p9], S),
    assertion(( S = conditionnel(_, Hs), member(H, Hs), sub_term(point_non_ferme(p9), H) )).

test(point_non_ferme_jamais_ecartee) :-
    certain(C), agreger([[p-1]-ecartee], C, [p9], S),
    assertion(S \== ecartee), assertion(S \== etabli).

% contre-modèle 41D262 (§ 1.3) : « fan » a trois sens, seul celui d'admirateur est satisfait : pas etabli, couverture h
test(contre_modele_41d262) :-
    source([pfan-[103320046, 110077593, 110639925]-inchange], []),
    cas([atome_point([], pfan)], type(v(e_1_1), fan), 64, cas(Cas, [])),
    maplist([cas(A, Q), A-S]>>( Q == requete(q, type(v(e_1_1), 110077593)) -> S = etablie ; S = inconnue ), Cas, Rs),
    certain(C), agreger(Rs, C, [], Statut),
    assertion(Statut \== etabli),
    assertion(( Statut = conditionnel(couverture(Cyls), _),
                Cyls = [[choix(pfan, [110077593])]] )).

:- end_tests(typage_cas_statut).

% ======================================================================================================================
% générateur : un ou deux points ouverts (§ 7.2), plus des points fixés ; l'oracle est l'énumération de tous les cas
:- begin_tests(typage_cas_exactitude).

tirer_domaine(I, P-R-E) :-
    atom_concat(p, I, P),
    random_between(1, 3, K),
    numlist(1, K, Ns), maplist({I}/[N, V]>>( V is I * 100 + N ), Ns, Vs0),
    ( random(Rb), Rb < 0.3 -> append(Vs0, [bot], R) ; R = Vs0 ),
    ( R = [_] -> E = fixe ; E = ouvert ).

tirer_statut(S) :-
    random_member(S0, [etablie, etablie, etablie_sous_hypotheses([h]), ecartee, ecartee_sous_hypotheses([h]),
                       contradictoire, non_certifiee, inconnue, inconnue, incomplet]),
    ( random(R), R < 0.5, S0 == incomplet -> S = etablie ; S = S0 ).

% de temps en temps un domaine homogène, pour atteindre toutes les lignes
tirer_statuts(N, Ss) :-
    random(R), length(Ss, N),
    (   R < 0.3 -> random_member(S, [etablie, ecartee, inconnue, contradictoire, non_certifiee]), maplist(=(S), Ss)
    ;   maplist([S]>>tirer_statut(S), Ss) ).

produit([], [[]]).
produit([P-R-_|Ds], Affs) :-
    produit(Ds, Reste),
    findall([P-V|A], ( member(V, R), member(A, Reste) ), Affs0), sort(Affs0, Affs).

test(statut_egal_a_la_definition_10) :-
    graine(G), set_random(seed(G)), nombre_de_cas(600, N),
    retractall(ligne_vue(_)),
    forall(between(1, N, I),
           ( random_between(1, 2, NP), numlist(1, NP, Is), maplist(tirer_domaine, Is, Doms),
             produit(Doms, Affs), length(Affs, NA),
             source(Doms, []),
             findall(atome_point([J], P), nth1(J, Doms, P-_-_), Atomes),
             findall(type(v(J), w), nth1(J, Doms, _), Fs),
             cas(Atomes, et(Fs), 64, cas(Cas, [])),
             findall(A, member(cas(A, _), Cas), As), sort(As, AsS), assertion(AsS == Affs),
             % chaque requête lit le concept de l'affectation ; bot : sans appui
             forall(member(cas(A, Q), Cas),
                    (   memberchk(_-bot, A) -> assertion(Q == sans_appui)
                    ;   findall(type(v(J), V), ( nth1(J, Doms, P-_-_), memberchk(P-V, A) ), Gs), assertion(Q == requete(q, et(Gs))) )),
             tirer_statuts(NA, Ss0),
             % un cas ⊥ est sans appui : le noyau n'est pas appelé, il est inconnu (§ 5.2)
             maplist([A, S0, A-S]>>( memberchk(_-bot, A) -> S = inconnue ; S = S0 ), Affs, Ss0, Rs),
             random_member(Cert, [certain, incertain]),
             ( Cert == certain -> certain(C), CO = oui ; incertain(C), CO = non ),
             pairs_values(Rs, Sts),
             attendu(Sts, CO, Att),
             agreger(Rs, C, [], Obt),
             forme(Obt, F),
             (   F == Att -> true
             ;   format(user_error, "graine ~w tirage ~w : ~w ~w attendu ~w obtenu ~w~n", [G, I, Rs, Cert, Att, Obt]), fail ),
             % jamais ecartee quand l'énumération dit divergent
             ( Att == divergent -> assertion(Obt \= ecartee_sous_hypotheses(_, _)), assertion(Obt \== ecartee) ; true ),
             % couverture exacte des cas du signe
             (   Obt = conditionnel(Cov, _), Cov \== totale
             ->  findall(A, ( member(A-S, Rs), positif(S) ), Pos), couverture_exacte(Cov, Affs, Pos, Doms)
             ;   Obt = ecartee_sous_hypotheses(Cov, _), Cov \== totale
             ->  findall(A, ( member(A-S, Rs), negatif(S) ), Neg), couverture_exacte(Cov, Affs, Neg, Doms)
             ;   true ),
             assertz(ligne_vue(Att)) )),
    findall(L, ligne_vue(L), Ls0), sort(Ls0, Lignes),
    % le générateur exerce toutes les lignes de la table
    assertion(subset([incomplet, divergent, etabli, conditionnel(totale), conditionnel(partielle), ecartee,
                      ecartee_sous_hypotheses(totale), ecartee_sous_hypotheses(partielle), contradictoire, non_certifie,
                      sans_suffisante], Lignes)).

:- end_tests(typage_cas_exactitude).
