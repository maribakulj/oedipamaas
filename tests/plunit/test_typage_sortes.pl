:- encoding(utf8).
/*  La table des sortes (docs/ETAPE2_SENS_LIBELLES.md, § 4.3 INV-S1 et INV-S2, § 4.6 statut axiome / indice, § 7.1).

    Les attendus viennent de la spécification. Le K est synthétique (module typ_ks) : des identifiants de concepts, des pas
    d'inclusion et des fichiers lexicographiques écrits à la main. La table réelle (sortes_wordnet30.pl) est lue comme donnée
    (sorte/2, lexfile_sorte/2, paire_declaree/3, paire_rejetee/3) pour le § 4.6, qui nomme les trois axiomes : personne /
    animal, personne / plante, animal / plante. */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module('aide_typage').
:- use_module('../../oedipamaas/k/sortes', []).

:- dynamic typ_ks:inc/2, typ_ks:lex/2, typ_ks:conc/1.

typ_ks:inclus_f(S, P, attestee(prov(essai, hyp))) :- typ_ks:inc(S, P).
typ_ks:lexfile_f(S, L, attestee(prov(essai, lexfile))) :- typ_ks:lex(S, L).
typ_ks:concept_f(S) :- typ_ks:conc(S).

vider_k :-
    retractall(typ_ks:inc(_, _)), retractall(typ_ks:lex(_, _)), retractall(typ_ks:conc(_)).

% un concept : son identifiant, ses hyperonymes directs, sa lexfile (aucune : 'sans')
concept(C, Parents, Lex) :-
    assertz(typ_ks:conc(C)),
    forall(member(P, Parents), assertz(typ_ks:inc(C, P))),
    ( Lex == sans -> true ; assertz(typ_ks:lex(C, Lex)) ).

options(O) :-
    O = [ inclus(typ_ks:inclus_f), lexfile(typ_ks:lexfile_f), concept(typ_ks:concept_f) ].

charger(Fichier) :- options(O), k_sortes:charger_table(Fichier, O).

% refusée : le chargement lève une erreur ou échoue
refusee(Fichier) :-
    \+ catch(charger(Fichier), E, ( print_message(informational, format("refus : ~q", [E])), fail )).

% ---- petite table synthétique : les sortes personne (1), animal (2), plante (3), substance (4)

% le format de la table réelle : paire_declaree(A, B, axiome | indice) ; seules les trois paires du § 4.6 sont des axiomes
statut_essai(A-B, S) :- ( est_axiome(A, B) -> S = axiome ; S = indice ).

table_essai(Paires, Fichier) :-
    dossier_temporaire(D),
    directory_file_path(D, 'table.pl', Fichier),
    findall(paire_declaree(A, B, S), ( member(A-B, Paires), statut_essai(A-B, S) ), Ps),
    append([ version_table('essai-1'),
             sorte(personne, 1), sorte(animal, 2), sorte(plante, 3), sorte(substance, 4),
             lexfile_sorte('noun.person', personne), lexfile_sorte('noun.animal', animal),
             lexfile_sorte('noun.plant', plante), lexfile_sorte('noun.substance', substance)
           ], Ps, Termes),
    ecrire_fichier(Fichier, Termes).

k_de_base :-
    vider_k,
    concept(1, [], 'noun.person'), concept(2, [], 'noun.animal'), concept(3, [], 'noun.plant'), concept(4, [], 'noun.substance'),
    % un pas d'inclusion hors des sortes : le chargeur refuse un K sans aucune inclusion (domaine « ensemble_non_vide »)
    concept(91, [], sans), concept(90, [91], sans).

% ---- la table réelle, avec un K synthétique construit d'après ses faits

table_reelle(F, Sortes, Lexfiles, Declarees, Rejetees) :-
    k_sortes:fichier_table_wordnet(F),
    lire_termes(F, Ts),
    findall(N-C, member(sorte(N, C), Ts), Sortes),
    findall(L-N, member(lexfile_sorte(L, N), Ts), Lexfiles),
    findall(A-B, member(paire_declaree(A, B, _), Ts), Declarees),
    findall(A-B, member(paire_rejetee(A, B, _), Ts), Rejetees).

lire_termes(F, Ts) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire(S, Ts), close(S)).
lire(S, Ts) :-
    read_term(S, T, []),
    ( T == end_of_file -> Ts = [] ; Ts = [T|R], lire(S, R) ).

lex_de_sorte(Lexfiles, N, Lex) :- ( member(Lex0-N, Lexfiles) -> Lex = Lex0 ; Lex = 'noun.object' ).

% un concept propre à chaque sorte (800000000 + rang), et un concept commun par paire rejetée (900000000 + rang)
k_de_la_table_reelle(Sortes, Lexfiles, Rejetees, Membres) :-
    vider_k,
    forall(member(N-C, Sortes), ( lex_de_sorte(Lexfiles, N, L), concept(C, [], L) )),
    findall(N-M, ( nth1(I, Sortes, N-C), M is 800000000 + I, lex_de_sorte(Lexfiles, N, L), concept(M, [C], L) ), Membres),
    forall(( nth1(J, Rejetees, A-B) ),
           ( X is 900000000 + J, memberchk(A-CA, Sortes), memberchk(B-CB, Sortes), concept(X, [CA, CB], sans) )).

charger_reelle(Declarees, Membres) :-
    table_reelle(F, Sortes, Lexfiles, Declarees, Rejetees),
    k_de_la_table_reelle(Sortes, Lexfiles, Rejetees, Membres),
    charger(F).

axiome(A, B) :- member(A-B, [animal-personne, plante-personne, animal-plante]).
est_axiome(A, B) :- ( axiome(A, B) -> true ; axiome(B, A) ).

% ======================================================================================================================
:- begin_tests(typage_inv_s1).

% positif : la table dont aucune paire déclarée n'a de concept commun se charge et exclut
test(table_saine_chargee) :-
    k_de_base, concept(10, [2], 'noun.animal'), concept(11, [3], 'noun.plant'),
    table_essai([animal-plante, animal-personne, plante-personne], F),
    assertion(charger(F)),
    assertion(k_sortes:disjoints(10, 11, _)).

% négatif (INV-S1) : un concept sous les deux sortes d'une paire déclarée, la table est refusée
test(concept_commun_direct_refuse) :-
    k_de_base, concept(10, [2, 3], sans),
    table_essai([animal-plante], F),
    assertion(refusee(F)),
    assertion(\+ k_sortes:disjoints(10, 10, _)).

% cas limite : le concept commun n'est sous les deux sortes que par clôture transitive
test(concept_commun_transitif_refuse) :-
    k_de_base, concept(10, [2], sans), concept(11, [10], sans), concept(12, [3], sans), concept(13, [11, 12], sans),
    table_essai([animal-plante], F),
    assertion(refusee(F)).

% cas limite : un concept commun entre deux sortes qui ne forment pas une paire déclarée ne gêne pas
test(commun_hors_paire_declaree_admis) :-
    k_de_base, concept(10, [3, 4], sans),
    table_essai([animal-plante], F),
    assertion(charger(F)).

% aucune table refusée ne sert ensuite : après un refus, la paire fautive n'exclut rien (à partir d'un module vide de paires)
test(table_refusee_n_exclut_pas) :-
    k_de_base, table_essai([], Vide), ignore(catch(charger(Vide), _, true)),
    concept(10, [2], 'noun.animal'), concept(11, [3], 'noun.plant'), concept(12, [2, 3], sans),
    table_essai([animal-plante], F),
    assertion(refusee(F)),
    assertion(\+ k_sortes:disjoints(10, 11, _)).

:- end_tests(typage_inv_s1).

:- begin_tests(typage_inv_s2).

% positif : sorte par la lexfile parmi les sortes de l'hyperonymie
test(coherent_concept_sain) :-
    k_de_base, concept(10, [2], 'noun.animal'),
    table_essai([animal-plante], F), charger(F),
    assertion(k_sortes:coherent(10)),
    assertion(k_sortes:appartient(10, animal)).

% négatif : le genévrier (§ 4.3, INV-S2) : lexfile noun.plant, hyperonymie vers la substance seulement ; il n'exclut rien
test(juniper_conteste_n_exclut_rien) :-
    k_de_base, concept(20, [4], 'noun.plant'), concept(21, [3], 'noun.plant'), concept(22, [2], 'noun.animal'),
    table_essai([animal-plante, animal-personne, plante-personne, plante-substance, animal-substance], F),
    charger(F),
    assertion(\+ k_sortes:coherent(20)),
    assertion(\+ k_sortes:appartient(20, substance)),
    assertion(\+ k_sortes:appartient(20, plante)),
    assertion(\+ k_sortes:disjoints(20, 21, _)),
    assertion(\+ k_sortes:disjoints(21, 20, _)),
    assertion(\+ k_sortes:disjoints(20, 22, _)).

% négatif (INV-S2) : une appartenance contestée face à un axiome : lexfile noun.plant, hyperonymie vers l'animal seulement
test(appartenance_contestee_face_a_un_axiome) :-
    k_de_base, concept(20, [2], 'noun.plant'), concept(21, [3], 'noun.plant'), concept(22, [2], 'noun.animal'),
    table_essai([animal-plante, animal-personne, plante-personne], F),
    charger(F),
    assertion(\+ k_sortes:coherent(20)),
    assertion(\+ k_sortes:disjoints(20, 21, _)),
    assertion(\+ k_sortes:disjoints(20, 22, _)),
    assertion(k_sortes:disjoints(22, 21, _)).

% cas limite : une lexfile sans sorte (noun.object) ne conteste rien (la condition porte sur la lexfile « quand elle en a une »)
test(lexfile_sans_sorte_ne_conteste_pas) :-
    k_de_base, concept(30, [2], 'noun.object'), concept(31, [3], 'noun.plant'),
    table_essai([animal-plante], F), charger(F),
    assertion(k_sortes:coherent(30)),
    assertion(k_sortes:disjoints(30, 31, _)).

% cas limite : la sorte de la lexfile n'est que l'une de plusieurs sortes par l'hyperonymie
test(lexfile_parmi_plusieurs_sortes) :-
    k_de_base, concept(40, [3, 4], 'noun.plant'),
    table_essai([animal-plante, animal-substance], F), charger(F),
    assertion(k_sortes:coherent(40)).

% INV-S2 au chargement : une sorte elle-même incohérente (le concept de « plante » rangé dans noun.animal) est refusée
test(sorte_incoherente_refusee) :-
    vider_k,
    concept(1, [], 'noun.person'), concept(2, [], 'noun.animal'), concept(3, [], 'noun.animal'), concept(4, [], 'noun.substance'),
    table_essai([animal-substance], F),
    assertion(refusee(F)).

% les prémisses d'une disjonction citent la paire, les pas d'inclusion et la lexfile de chacun (§ 4.3, « la preuve cite »)
test(premisses_de_la_disjonction) :-
    k_de_base, concept(10, [2], 'noun.animal'), concept(11, [3], 'noun.plant'),
    table_essai([animal-plante], F), charger(F),
    once(k_sortes:disjoints(10, 11, Ps)),
    assertion(( member(paire_disjointe(_, _)-_, Ps) )),
    assertion(( member(inclus(10, 2)-_, Ps), member(inclus(11, 3)-_, Ps) )),
    assertion(( member(lexfile(10, _)-_, Ps), member(lexfile(11, _)-_, Ps) )).

% la disjonction est symétrique, et ne tient pas d'un concept à lui-même (postulat de non-vacuité, § 4.3)
test(symetrie_et_irreflexivite) :-
    k_de_base, concept(10, [2], 'noun.animal'), concept(11, [3], 'noun.plant'),
    table_essai([animal-plante], F), charger(F),
    assertion(k_sortes:disjoints(10, 11, _)),
    assertion(k_sortes:disjoints(11, 10, _)),
    assertion(\+ k_sortes:disjoints(10, 10, _)).

:- end_tests(typage_inv_s2).

:- begin_tests(typage_statut_axiome_indice).

% positif (§ 4.6) : les trois axiomes excluent
test(les_trois_axiomes_excluent, [forall(axiome(A, B))]) :-
    charger_reelle(_, Membres),
    memberchk(A-MA, Membres), memberchk(B-MB, Membres),
    assertion(k_sortes:disjoints(MA, MB, _)),
    assertion(k_sortes:disjoints(MB, MA, _)).

% INV-S1 et INV-S2 restent exigés pour les axiomes (§ 4.6) : la table réelle se charge sur un K sans concept commun
test(les_axiomes_passent_inv_s1) :-
    charger_reelle(Declarees, _),
    assertion(forall(axiome(A, B), ( memberchk(A-B, Declarees) ; memberchk(B-A, Declarees) ))).

% négatif (§ 4.6) : une paire « indice » reste dans la table mais n'exclut jamais
test(les_indices_n_excluent_jamais) :-
    charger_reelle(Declarees, Membres),
    exclude([A-B]>>est_axiome(A, B), Declarees, Indices),
    assertion(Indices \== []),
    findall(A-B, ( member(A-B, Indices), memberchk(A-MA, Membres), memberchk(B-MB, Membres),
                   ( k_sortes:disjoints(MA, MB, _) ; k_sortes:disjoints(MB, MA, _) ) ), Fautives0),
    sort(Fautives0, Fautives),
    length(Fautives, NF), length(Indices, NI),
    (   Fautives == [] -> true
    ;   format(user_error, "~w paire(s) « indice » sur ~w excluent ; extrait : ~w~n", [NF, NI, Fautives]) ),
    assertion(Fautives == []).

% cas limite : un exemple minimal, animal / nourriture, et animal / artefact (la volaille et la figurine)
test(animal_nourriture_n_exclut_pas) :-
    charger_reelle(_, Membres),
    memberchk(animal-A, Membres), memberchk(nourriture-N, Membres),
    assertion(\+ k_sortes:disjoints(A, N, _)).

% négatif : la même règle sur une petite table : une paire « indice » ne disjoint rien, une paire axiome disjoint
test(indice_sur_petite_table) :-
    k_de_base, concept(10, [2], 'noun.animal'), concept(11, [3], 'noun.plant'), concept(12, [4], 'noun.substance'),
    table_essai([animal-plante, plante-substance, animal-substance], F), charger(F),
    assertion(k_sortes:disjoints(10, 11, _)),
    assertion(\+ k_sortes:disjoints(11, 12, _)),
    assertion(\+ k_sortes:disjoints(12, 11, _)),
    assertion(\+ k_sortes:disjoints(10, 12, _)).

:- end_tests(typage_statut_axiome_indice).

% ======================================================================================================================
% génératif : la disjonction égale sa définition (paire déclarée, appartenances par la clôture des inclusions, cohérence)
:- begin_tests(typage_sortes_generatif).

sorte_id(personne, 1). sorte_id(animal, 2). sorte_id(plante, 3). sorte_id(substance, 4).

sous_brut(C, C, _).
sous_brut(C, Sup, Vus) :- typ_ks:inc(C, P), \+ memberchk(P, Vus), sous_brut(P, Sup, [P|Vus]).

sortes_de(C, Ss) :- findall(S, ( sorte_id(S, Id), once(sous_brut(C, Id, [C])) ), Ss).
coherent_attendu(C) :-
    (   typ_ks:lex(C, L), member(L-S, ['noun.person'-personne, 'noun.animal'-animal, 'noun.plant'-plante, 'noun.substance'-substance])
    ->  sortes_de(C, Ss), memberchk(S, Ss) ; true ).

disjoints_attendu(A, B, Paires) :-
    coherent_attendu(A), coherent_attendu(B),
    sortes_de(A, SA), sortes_de(B, SB),
    member(X-Y, Paires), ( memberchk(X, SA), memberchk(Y, SB) ; memberchk(Y, SA), memberchk(X, SB) ), !.

tirer_concept(C, Precedents) :-
    findall(P, ( member(P, [1,2,3|Precedents]), random(R), R < 0.18 ), Ps),
    random_member(L, [sans, 'noun.animal', 'noun.plant', 'noun.person', 'noun.object']),
    concept(C, Ps, L).

tirer(Concepts) :-
    k_de_base,
    Concepts = [10,11,12,13,14,15,16],
    foldl([C, Vs, Vs1]>>(tirer_concept(C, Vs), append(Vs, [C], Vs1)), Concepts, [], _).

test(disjoints_egale_la_definition) :-
    graine(G), set_random(seed(G)), nombre_de_cas(200, N),
    Axiomes = [animal-plante, animal-personne, plante-personne],
    table_essai(Axiomes, F),
    flag(typ_refus, _, 0), flag(typ_disj, _, 0),
    forall(between(1, N, I),
           ( tirer(Cs),
             (   \+ ( member(C, [1,2,3|Cs]), member(X-Y, Axiomes), sortes_de(C, SC), memberchk(X, SC), memberchk(Y, SC) )
             ->  (   charger(F) -> true ; ( format(user_error, "graine ~w tirage ~w : table saine refusée~n", [G, I]), fail ) ),
                 forall(( member(A, [1,2,3|Cs]), member(B, [1,2,3|Cs]) ),
                        (   ( disjoints_attendu(A, B, Axiomes) -> Att = oui ; Att = non ),
                            ( k_sortes:disjoints(A, B, _) -> Obt = oui ; Obt = non ),
                            ( Att == oui -> flag(typ_disj, D, D + 1) ; true ),
                            (   Att == Obt -> true
                            ;   findall(C-Ps-L, (member(C, Cs), findall(P, typ_ks:inc(C, P), Ps), (typ_ks:lex(C, L) -> true ; L = sans)), K),
                                format(user_error, "graine ~w tirage ~w : disjoints(~w,~w) attendu ~w obtenu ~w ; K ~w~n",
                                       [G, I, A, B, Att, Obt, K]),
                                fail ) ))
             ;   % un concept est sous les deux sortes d'une paire déclarée : INV-S1 refuse
                 assertion(refusee(F)), flag(typ_refus, R, R + 1)
             ) )),
    % le générateur doit exercer les deux branches
    flag(typ_refus, NR, NR), flag(typ_disj, ND, ND),
    assertion(NR > 0), assertion(ND > 0).

:- end_tests(typage_sortes_generatif).
