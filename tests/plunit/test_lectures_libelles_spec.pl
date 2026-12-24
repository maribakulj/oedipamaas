/*  TESTS DE COMPORTEMENT de l'étape 1 sur des libellés (réels et construits), et invariants métamorphiques.

    SPÉCIFICATION. SPEC_ETAPE1.md v0.3 (§ 3 à § 7 ; § 11 A1 à A7 et § 12 priment) ; REVUE_FORMELLE.md (§ 3.4 : 31A515 devient
    partielle ; § 4.3 ; § 6, R4, R8) ; docs/PRINCIPES_INTERPRETATION.md § 3. Les attendus viennent de ces textes, jamais du code
    testé ni de ses sorties. Le code n'a servi qu'à lire des interfaces (compiler/3, compiler_avec_voisins/3, libelles_lus:partie/7).

    POINT D'ENTRÉE supposé : requetes_iconclass:compiler(N, L, C) (l'étude : les lectures s'insèrent dans compiler_/7). Les tests P5
    qui regardent les options passent aussi par l'interface de l'étape 2 (lectures_interface.pl, I6).

    GROUPES (tous demandent OEDIPAMAAS_BASE)
      lectures_coordination   31A515 (réel) ; lectures construites sur la notation d'accueil 31A515 (classe) : G2, G1 (et son
                              invariant : le rattachement choisi par l'analyseur ne change rien), « sceptre and/or globe »,
                              « horse and rider » (P2 n'exclut rien), conjoints verbaux (A6)
      lectures_p5             pronoms et possessifs sans antécédent sous des ancêtres qui nomment des personnes
      lectures_metamorphique  (OEDIPAMAAS_INDEX_AVANT_ETAPE1 aussi) une ligne sans site reste identique ; aucune ligne compilee
                              avant ne reçoit une suffisante plus permissive sans raison et statut partielle (inclusion.pl,
                              « indetermine » compte comme un échec) ; la nécessaire reste projetée (A5) ; jamais invalide
    GRAINES : 20261224 (fixe) et OEDIPAMAAS_GRAINE ; taille des échantillons : OEDIPAMAAS_N_ETAPE1 (défaut 100 ; les lignes compilee
    avant et coordonnées sont toutes vérifiées).

    HYPOTHÈSE H-G (P5 « genre attesté ») : en français, le trait UD Gender du nom propre dans le libellé de l'ancêtre (« Suzanne »,
    Gender=Fem, 71P41) compte comme attestation. La spécification ne dit pas quelle source atteste le genre d'une personne.  */
:- encoding(utf8).
:- use_module(lectures_base).
:- use_module(lectures_interface).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).

% ================================================================================================================================
% Les lectures construites : w(Forme, Lemme, UPOS, Traits, Tete, Relation)
% ================================================================================================================================

hote_classe('31A515').           % une classe sans personne héritée
hote_scene('71E1135').           % une scène sans personne héritée (la notation d'accueil du lot 2)

sing(['Number'='Sing']).

cas(peinture_du_visage, fr, [w(peinture, peinture, 'NOUN', ['Number'='Sing'], 0, root), w(du, du, 'DET', [], 3, det),
                             w(visage, visage, 'NOUN', ['Number'='Sing'], 1, nmod)]).
cas(red_hat_and_coat, en, [w(red, red, 'ADJ', [], 2, amod), w(hat, hat, 'NOUN', S, 0, root), w(and, and, 'CCONJ', [], 4, cc),
                           w(coat, coat, 'NOUN', S, 2, conj)]) :- sing(S).
cas(head_of_man_and_horse(Attache), en,
    [w(head, head, 'NOUN', S, 0, root), w(of, of, 'ADP', [], 4, case), w(a, a, 'DET', [], 4, det), w(man, man, 'NOUN', S, 1, nmod),
     w(and, and, 'CCONJ', [], 7, cc), w(a, a, 'DET', [], 7, det), w(horse, horse, 'NOUN', S, T, conj)]) :-
    sing(S), ( Attache == man, T = 4 ; Attache == head, T = 1 ).
cas(angel_sceptre_globe, en, [w(angel, angel, 'NOUN', S, 0, root), w(with, with, 'ADP', [], 3, case),
                              w(sceptre, sceptre, 'NOUN', S, 1, nmod), w('and/or', 'and/or', 'CCONJ', [], 5, cc),
                              w(globe, globe, 'NOUN', S, 3, conj)]) :- sing(S).
cas(horse_and(X), en, [w(horse, horse, 'NOUN', S, 0, root), w(and, and, 'CCONJ', [], 3, cc), w(X, X, 'NOUN', S, 1, conj)]) :- sing(S).
cas(man_kneeling_praying, en, [w(man, man, 'NOUN', S, 0, root), w(kneeling, kneel, 'VERB', ['VerbForm'='Ger'], 1, acl),
                               w(',', ',', 'PUNCT', [], 4, punct), w(praying, pray, 'VERB', ['VerbForm'='Ger'], 2, conj)]) :- sing(S).

% P5
cas(weeping_for_his_death, en, [w(weeping, weep, 'VERB', ['VerbForm'='Ger'], 0, root), w(for, for, 'ADP', [], 4, case),
    w(his, his, 'PRON', ['Case'='Gen', 'Gender'='Masc', 'Number'='Sing', 'Person'='3', 'Poss'='Yes', 'PronType'='Prs'], 4, 'nmod:poss'),
    w(death, death, 'NOUN', ['Number'='Sing'], 1, obl)]).
cas(tearing_their_clothes, en, [w(tearing, tear, 'VERB', ['VerbForm'='Ger'], 0, root),
    w(their, their, 'PRON', ['Case'='Gen', 'Number'='Plur', 'Person'='3', 'Poss'='Yes', 'PronType'='Prs'], 3, 'nmod:poss'),
    w(clothes, clothes, 'NOUN', ['Number'='Plur'], 1, obj)]).
cas(bathing_with_her_child, en, [w(bathing, bathe, 'VERB', ['VerbForm'='Ger'], 0, root), w(with, with, 'ADP', [], 4, case),
    w(her, her, 'PRON', ['Case'='Gen', 'Gender'='Fem', 'Number'='Sing', 'Person'='3', 'Poss'='Yes', 'PronType'='Prs'], 4, 'nmod:poss'),
    w(child, child, 'NOUN', ['Number'='Sing'], 1, obl)]).
cas(pleurant_son_deuil, fr, [w(pleurant, pleurer, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 0, root),
    w(son, son, 'DET', ['Number'='Sing', 'Number[psor]'='Sing', 'Person[psor]'='3', 'Poss'='Yes', 'PronType'='Prs'], 3, det),
    w(deuil, deuil, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 1, obj)]).
cas(il_se_promene, fr, [w(il, il, 'PRON', ['Gender'='Masc', 'Number'='Sing', 'Person'='3', 'PronType'='Prs'], 3, nsubj),
    w(se, se, 'PRON', ['Person'='3', 'PronType'='Prs', 'Reflex'='Yes'], 3, 'expl:pv'),
    w(promène, promener, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root),
    w(au, au, 'ADP', [], 5, case), w(jardin, jardin, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 3, obl)]).
cas(son_jardin, fr, [w(promenade, promenade, 'NOUN', ['Gender'='Fem', 'Number'='Sing'], 0, root), w(dans, dans, 'ADP', [], 4, case),
    w(son, son, 'DET', ['Number'='Sing', 'Number[psor]'='Sing', 'Person[psor]'='3', 'Poss'='Yes', 'PronType'='Prs'], 4, det),
    w(jardin, jardin, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 1, nmod)]).

% compile(+Hote, +Cas, -Compilation) : la lecture construite est mise à la place de la partie propre de l'hôte
compile_cas(N, Cas, compilation(N, L, T, S, Ne, St, Rs, F)) :-
    charger_la_base, cas(Cas, L, Ws), !,
    avec_lectures([lecture(N, L, Ws)], requetes_iconclass:compiler(N, L, compilation(N, L, T, S, Ne, St, Rs, F))).
classe(Cas, C) :- hote_classe(N), compile_cas(N, Cas, C).

formule(requete(_, F), F).
statut(compilation(_, _, _, _, _, St, _, _), St).
suffisante(compilation(_, _, _, S, _, _, _, _), F) :- formule(S, F).
raisons(compilation(_, _, _, _, _, _, Rs, _), Rs).

desaccord(C) :- raisons(C, Rs), memberchk(lectures_en_desaccord(site(1, 1, _)), Rs).

% non_etablie_par(+L, +Graphe, +Suff) : ce que dit Graphe (une requête) ne suffit pas à établir la suffisante
non_etablie_par(L, Graphe, Suff) :- inclus_dans(L, Graphe, Suff, R), R = non(_).

bien_formees(compilation(_, _, _, S, Ne, St, _, _)) :-
    St \== invalide, ( S == aucune -> true ; bien_formee_formule(S) ), ( Ne == aucune -> true ; bien_formee_formule(Ne) ).

sans_variable_evenement_dans_les_contraintes(F) :-
    atomes_formule(F, As),
    \+ ( member(C, As), ( C = meme(X, Y) ; C = distincts(X, Y) ), ( evenement_var(As, X) ; evenement_var(As, Y) ) ).
evenement_var(As, V) :- memberchk(evenement(V, _), As).

% ================================================================================================================================
% Coordination
% ================================================================================================================================

:- begin_tests(lectures_coordination, [condition(base_disponible)]).

test(a515_fr_peinture_du_corps_ou_du_visage_n_est_plus_compilee_avec_la_lecture_faible) :-
    charger_la_base, requetes_iconclass:compiler('31A515', fr, C), suffisante(C, S),
    statut(C, St), assertion(St == partielle), assertion(desaccord(C)),
    % la lecture faible (un visage, sans peinture) n'établit pas la suffisante
    assertion(non_etablie_par(fr, type(v(b), visage), S)), assertion(bien_formees(C)).

test(a515_en_painting_of_body_or_face) :-
    charger_la_base, requetes_iconclass:compiler('31A515', en, C), suffisante(C, S),
    statut(C, St), assertion(St == partielle), assertion(non_etablie_par(en, type(v(b), face), S)).

test(temoin_sans_coordination_reste_compilee) :-
    classe(peinture_du_visage, C), statut(C, St), assertion(St == compilee), raisons(C, Rs),
    assertion(\+ memberchk(lectures_en_desaccord(_), Rs)), assertion(\+ memberchk(aucune_lecture_admissible(_), Rs)).

test(g2_modifieur_distribuable) :-
    classe(red_hat_and_coat, C), statut(C, St), assertion(St == partielle), assertion(desaccord(C)),
    suffisante(C, S), assertion(non_etablie_par(en, type(v(b), coat), S)), assertion(bien_formees(C)).

test(g1_portee_les_deux_partenaires) :-
    classe(head_of_man_and_horse(man), C), statut(C, St), assertion(St == partielle), assertion(desaccord(C)),
    suffisante(C, S), assertion(non_etablie_par(en, type(v(z), horse), S)), assertion(bien_formees(C)).

test(g1_invariant_le_rattachement_de_l_analyseur_ne_change_rien) :-   % G1 : les partenaires sont la chaîne droite
    classe(head_of_man_and_horse(man), C1), classe(head_of_man_and_horse(head), C2),
    statut(C1, St1), statut(C2, St2), assertion(St1 == St2),
    suffisante(C1, S1), suffisante(C2, S2), meme_requete(en, S1, S2, R), assertion(R == oui).

test(g2_cas_d_ecole_sceptre_and_or_globe) :-
    classe(angel_sceptre_globe, C), statut(C, St), assertion(St == partielle), assertion(desaccord(C)),
    suffisante(C, S), assertion(non_etablie_par(en, type(v(z), globe), S)), assertion(bien_formees(C)).

test(p2_horse_and_rider_rien_n_est_exclu) :-                     % A4 et § 12 : aucune exclusion
    classe(horse_and(rider), C), raisons(C, Rs), suffisante(C, S),
    assertion(\+ memberchk(aucune_lecture_admissible(_), Rs)),
    assertion(type_dans(S, horse)), assertion(type_dans(S, rider)), assertion(bien_formees(C)).

test(p2_invariant_meme_traitement_que_des_conjoints_de_meme_fichier) :-   % « horse and dog » : même fichier lexicographique
    classe(horse_and(rider), C1), classe(horse_and(dog), C2),
    suffisante(C1, S1), suffisante(C2, S2), renommer(rider, dog, S1, S1r), assertion(S1r =@= S2),
    raisons(C1, R1), raisons(C2, R2), include(raison_de_lecture, R1, L1), include(raison_de_lecture, R2, L2),
    assertion(L1 == L2).

test(limite_conjoints_verbaux_ni_meme_ni_distincts) :-           % A6, R4 : jamais invalide
    hote_scene(N), compile_cas(N, man_kneeling_praying, C),
    statut(C, St), assertion(St \== invalide), assertion(bien_formees(C)),
    ( suffisante(C, S) -> assertion(sans_variable_evenement_dans_les_contraintes(S)) ; true ).

:- end_tests(lectures_coordination).

renommer(X, Y, X, Y) :- !.
renommer(X, Y, T, T1) :- compound(T), !, T =.. [F|As], maplist(renommer(X, Y), As, As1), T1 =.. [F|As1].
renommer(_, _, T, T).
raison_de_lecture(lectures_en_desaccord(_)).
raison_de_lecture(aucune_lecture_admissible(_)).
raison_de_lecture(trop_de_lectures(_)).

% ================================================================================================================================
% P5 : l'arbre comme discours
% ================================================================================================================================

% le site d'antécédent : un site dont une option (restante ou écartée) porte un nom de personne
antecedent(N, L, Cas, Restantes, Ecartees) :-
    charger_la_base, cas(Cas, L, Ws), !,
    avec_lectures([lecture(N, L, Ws)], sortie_de(N, L, ligne(_, _, _, _, _, _, Sites, _))),
    findall(R-E, ( member(site(_, antecedent, R, E), Sites) ), Ps),
    Ps \== [],
    findall(O, ( member(R-_, Ps), member(O, R) ), Restantes), findall(O, ( member(_-E, Ps), member(O, E) ), Ecartees).
nomme_dans_option(option(_, Fs), Nom) :- member(F, Fs), nom_dans(F, Nom), !.
nomme_dans_ecartee(ecartee(_, Fs, _), Nom) :- member(F, Fs), nom_dans(F, Nom), !.
principe_accord(justif(P, _, _)) :- memberchk(P, [accord, p5]).     % la SPEC § 2 et PRINCIPES § 3.1 nomment différemment

:- begin_tests(lectures_p5, [condition(base_disponible)]).

test(tous_les_ancetres_compatibles_sont_gardes_la_proximite_n_ecarte_rien) :-   % 71H332 : Saul (proche) et David
    compile_cas('71H332', weeping_for_his_death, C), suffisante(C, S),
    assertion(nom_dans(S, 'SAUL')), assertion(nom_dans(S, 'DAVID')), assertion(bien_formees(C)).

test(deux_personnes_feminines_gardees) :-                        % 92C39211 : Callisto (proche) et Diane
    compile_cas('92C39211', bathing_with_her_child, C), suffisante(C, S),
    assertion(nom_dans(S, 'CALLISTO')), assertion(nom_dans(S, 'DIANA')).

test(accord_en_nombre_atteste_exclut_tout_et_le_dit) :-         % « their » exclut un antécédent singulier (§ 5) ; A2
    compile_cas('71H332', tearing_their_clothes, C), statut(C, St), raisons(C, Rs),
    assertion(St == partielle), assertion(memberchk(aucune_lecture_admissible(_), Rs)), assertion(bien_formees(C)).

test(possessif_francais_n_accorde_pas_avec_le_possesseur) :-     % « son » s'accorde avec le possédé : aucune exclusion
    compile_cas('71H332', pleurant_son_deuil, C), suffisante(C, S), raisons(C, Rs),
    assertion(nom_dans(S, 'SAUL')), assertion(nom_dans(S, 'DAVID')),
    assertion(\+ memberchk(aucune_lecture_admissible(_), Rs)).

test(sortie_possessif_francais_aucune_option_ecartee) :-
    antecedent('71P411', fr, son_jardin, Restantes, Ecartees),
    assertion(( member(O, Restantes), nomme_dans_option(O, 'SUZANNE') )),
    assertion(\+ ( member(E, Ecartees), E = ecartee(_, _, J), principe_accord(J) )).

test(sortie_genre_atteste_ecarte_avec_sa_justification) :-      % H-G : « il » exclut « Suzanne » (Gender=Fem)
    antecedent('71P411', fr, il_se_promene, Restantes, Ecartees),
    assertion(\+ ( member(O, Restantes), nomme_dans_option(O, 'SUZANNE') )),
    assertion(( member(E, Ecartees), nomme_dans_ecartee(E, 'SUZANNE'), E = ecartee(_, _, J), principe_accord(J) )).

:- end_tests(lectures_p5).

% ================================================================================================================================
% Invariants métamorphiques
% ================================================================================================================================

graine_fixe(20261224).
:- dynamic graine_tiree/1.
graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE', A), atom_number(A, G0), integer(G0) -> G = G0
    ;   get_time(T), G is truncate(T * 1000) mod 1000000007 ).
:- initialization(( graine_variable(G), retractall(graine_tiree(_)), assertz(graine_tiree(G)),
                    format(user_error, "test_lectures_libelles_spec : graines 20261224 (fixe) et ~d (OEDIPAMAAS_GRAINE)~n", [G]) )).

taille(N) :- ( getenv('OEDIPAMAAS_N_ETAPE1', A), atom_number(A, N0), integer(N0), N0 > 0 -> N = N0 ; N = 100 ).

% les marques d'un site du premier incrément (ou qui en approchent) : coordination, virgule, pronom, possessif, deux-points
marque_de_site(mot(_, F, _, U, Tr, _, R, _, _)) :-
    (   memberchk(R, [conj, cc]) -> true
    ;   U == 'CCONJ' -> true
    ;   memberchk('Poss'='Yes', Tr) -> true
    ;   memberchk('PronType'='Prs', Tr) -> true
    ;   memberchk(F, [',', ';', ':', '&', '/', and, or, et, ou]) ).
sans_site(N) :-
    forall(libelles_lus:partie(N, _, _, _, _, _, Ph),
           \+ ( member(phrase(Ms), Ph), member(M, Ms), marque_de_site(M) )).
coordonnee(N, L) :- libelles_lus:partie(N, L, _, _, _, _, Ph), member(phrase(Ms), Ph), member(mot(_, _, _, _, _, _, conj, _, _), Ms), !.

echantillon(Graine, N, L0, L) :- set_random(seed(Graine)), random_permutation(L0, P), ( length(L, N), append(L, _, P) -> true ; L = P ).

population(sans_site, Ls) :- findall(N-L, ( ancien(N, L, T, S, _, _, _, _), S \== aucune, memberchk(T, [scene, classe]), sans_site(N) ), Ls).
population(compilee_coordonnee, Ls) :-
    findall(N-L, ( ancien(N, L, T, S, _, compilee, _, _), S \== aucune, memberchk(T, [scene, classe]), coordonnee(N, L) ), Ls).
population(compilee_quelconque, Ls) :- findall(N-L, ( ancien(N, L, _, S, _, compilee, _, _), S \== aucune ), Ls).

% les lignes compilee avant qui portent une coordination sont peu nombreuses (249 sur la base d'avant) : toutes sont vérifiées
lignes(Pop, Graine, Ls) :-
    charger_la_base, charger_avant, population(Pop, P), P \== [],
    ( Pop == compilee_coordonnee -> Ls = P ; taille(N), echantillon(Graine, N, P, Ls) ).

% les raisons qui dépendent d'autres lignes (C8, C9) : une ligne sans site peut les gagner ou les perdre
raison_d_ensemble(collision_de_soeurs(_)).
raison_d_ensemble(divergence_des_langues).

identique(N-L) :-
    ancien(N, L, T, S, Ne, St, Rs, _),
    (   requetes_iconclass:compiler_avec_voisins(N, L, compilation(N, L, T1, S1, Ne1, St1, Rs1, _)) -> true ; fail ),
    T1 == T, S1 =@= S, Ne1 =@= Ne,
    exclude(raison_d_ensemble, Rs, A), exclude(raison_d_ensemble, Rs1, B), sort(A, As), sort(B, Bs), As == Bs,
    % le statut n'est comparé que si aucune raison d'ensemble n'est en jeu d'un côté ou de l'autre
    ( ( Rs \== A ; Rs1 \== B ) -> true ; St1 == St ).

% pas plus permissive (§ 7) : compilee => la nouvelle implique l'ancienne (indetermine = échec) ; partielle => une raison nommée
note(R) :- renforcement:note_de_compilation(R).
pas_plus_permissive(N-L, Verdict) :-
    ancien(N, L, _, requete(_, Fa), _, compilee, _, _),
    requetes_iconclass:compiler(N, L, compilation(N, L, _, S, _, St, Rs, _)),
    (   St == compilee
    ->  S = requete(_, F),
        ( F == Fa -> R = oui ; inclus_dans(L, F, Fa, R) ),
        ( R == oui -> Verdict = gardee ; Verdict = violation(compilee_non_incluse(R, S)) )
    ;   St == partielle
    ->  ( exclude(note, Rs, [_|_]) -> Verdict = devenue_partielle ; Verdict = violation(partielle_sans_raison) )
    ;   St == non_prise_en_charge, S == aucune, Rs \== []
    ->  Verdict = devenue_non_prise_en_charge
    ;   Verdict = violation(statut(St, Rs))
    ).

verifier_population(Pop, Graine) :-
    lignes(Pop, Graine, Ls),
    findall(K-V, ( member(K, Ls), ( catch(pas_plus_permissive(K, V), E, V = violation(exception(E))) -> true ; V = violation(echec) ) ), Vs),
    findall(K-V, ( member(K-V, Vs), V = violation(_) ), Viol),
    aggregate_all(count, member(_-devenue_partielle, Vs), Np), aggregate_all(count, member(_-gardee, Vs), Ng),
    length(Vs, Nt), length(Viol, Nv),
    format(user_error, "pas_plus_permissive ~w, graine ~d : ~d lignes, ~d gardees, ~d devenues partielles, ~d violations~n",
           [Pop, Graine, Nt, Ng, Np, Nv]),
    forall(limit(5, member(X, Viol)), format(user_error, "  ~q~n", [X])),
    Viol == [].

necessaire_projetee(N-L) :-
    requetes_iconclass:compiler(N, L, compilation(N, L, _, S, Ne, St, _, _)),
    St \== invalide,
    ( S == aucune -> true ; bien_formee_formule(S) ),
    ( Ne == aucune -> true
    ; bien_formee_formule(Ne), atomes_formule(Ne, As), forall(member(A, As), ( functor(A, F, _), memberchk(F, [type, nom, genre, evenement]) )) ).

:- begin_tests(lectures_metamorphique, [condition(avant_disponible)]).

test(une_ligne_sans_site_reste_identique_graine_fixe) :-
    graine_fixe(G), lignes(sans_site, G, Ls), exclude(identique, Ls, Ecarts),
    length(Ls, Nt), length(Ecarts, Ne), format(user_error, "lignes sans site : ~d, ecarts : ~d ~q~n", [Nt, Ne, Ecarts]),
    assertion(Ecarts == []).

test(une_ligne_sans_site_reste_identique_graine_variable) :-
    graine_tiree(G), lignes(sans_site, G, Ls), exclude(identique, Ls, Ecarts), assertion(Ecarts == []).

test(pas_plus_permissive_lignes_coordonnees_toutes) :-
    graine_fixe(G), assertion(verifier_population(compilee_coordonnee, G)).

test(pas_plus_permissive_echantillon_graine_fixe) :-
    graine_fixe(G), assertion(verifier_population(compilee_quelconque, G)).

test(pas_plus_permissive_echantillon_graine_variable) :-
    graine_tiree(G), assertion(verifier_population(compilee_quelconque, G)).

test(necessaire_toujours_projetee_et_jamais_invalide) :-
    graine_tiree(G), lignes(compilee_coordonnee, G, Ls), exclude(necessaire_projetee, Ls, Ecarts), assertion(Ecarts == []).

:- end_tests(lectures_metamorphique).
