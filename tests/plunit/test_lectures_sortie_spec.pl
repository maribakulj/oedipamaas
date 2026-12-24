/*  TESTS DU FORMAT DE SORTIE vers l'étape 2.

    SPÉCIFICATION. SPEC_ETAPE1.md v0.4 : § 13, E5 (format exact : fichier lectures_index.pl par base ; lectures_empreinte/2,
    lecture_site/5, lecture_fait/5 avec Mots = [mot(Site, Lemme, Upos, Langue, Fonction, Parent)], lecture_exclu/4, lecture_prefere/4,
    lecture_statut/4) ; § 9 ; § 12 ; § 2 (identifiant de mot stable : partie, phrase, rang) ; § 13, E2 (conventions de
    l'adaptateur) ; docs/PRINCIPES_INTERPRETATION.md § 3.1 (noms des principes).

    NON TESTÉ : quand une tête est « reprise du parent » dans un libellé elliptique (la spécification ne dit pas quels libellés le
    sont) ; seules la forme de Parent et la valeur aucun sur des libellés qui ne reprennent rien sont vérifiées.

    Demandent OEDIPAMAAS_BASE. Le dernier groupe vérifie le lectures_index.pl de la base, s'il existe.  */
:- encoding(utf8).
:- use_module(lectures_base).
:- use_module(lectures_interface).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- use_module(library(pcre)).
:- use_module(library(aggregate)).
:- use_module(library(ordsets)).

hote('31A515').

sing(['Number'='Sing']).
cas(red_hat, en, [w(red, red, 'ADJ', [], 2, amod), w(hat, hat, 'NOUN', S, 0, root)]) :- sing(S).
cas(horse_and_rider, en, [w(horse, horse, 'NOUN', S, 0, root), w(and, and, 'CCONJ', [], 3, cc),
                          w(rider, rider, 'NOUN', S, 1, conj)]) :- sing(S).
cas(horse_or_rider, en, [w(horse, horse, 'NOUN', S, 0, root), w(or, or, 'CCONJ', [], 3, cc),
                         w(rider, rider, 'NOUN', S, 1, conj)]) :- sing(S).
cas(insects_butterfly, en, [w(insects, insect, 'NOUN', ['Number'='Plur'], 0, root), w(':', ':', 'PUNCT', [], 3, punct),
                            w(butterfly, butterfly, 'NOUN', S, 1, appos)]) :- sing(S).

% le fichier de sortie d'une lecture construite
fichier(Cas, L, Ts) :-
    charger_la_base, hote(N), cas(Cas, L, Ws), !,
    avec_lectures([lecture(N, L, Ws)], termes_sortie([N-L], Ts)).

sites(ligne(_, _, _, _, _, _, Ss, _), Ss).
% les mots décrits du rang R de la partie propre
du_mot(Ts, R, mot(site(1, 1, R), Lm, U, L, F, P)) :-
    member(lecture_fait(_, _, _, _, Ms), Ts), member(mot(site(1, 1, R), Lm, U, L, F, P), Ms).

% --- la forme de chaque terme (E5) ---
langue(en). langue(fr).
identifiant(site(P, Ph, R)) :- integer(P), integer(Ph), integer(R).
contexte(C) :- is_list(C), forall(member(X, C), ( X = (S=_), identifiant(S) )), msort(C, C).
upos(U) :- memberchk(U, ['ADJ', 'ADP', 'ADV', 'AUX', 'CCONJ', 'DET', 'INTJ', 'NOUN', 'NUM', 'PART', 'PRON', 'PROPN', 'PUNCT',
                         'SCONJ', 'SYM', 'VERB', 'X']).
mot_decrit(N, L, mot(S, Lm, U, L, F, P)) :-
    identifiant(S), atom(Lm), Lm \== '', upos(U), memberchk(F, [tete, modifieur, classifieur]),
    ( P == aucun -> true ; P = mot(NP, SP), atom(NP), NP \== N, identifiant(SP) ).
dimension(D) :- memberchk(D, [structure, coordination, portee, voix, argument, relation, antecedent, sens, designe]).
% PRINCIPES § 3.1, les conventions déclarées (§ 13, E2, E3) et la diathèse (SPEC § 2)
principe(P) :- memberchk(P, [categorie, accord, cadre, selection, semblables, arbre, autre_langue, identite_dite, convention,
                             diathese]).
justification(justif(P, _, _)) :- principe(P).
sha(X) :- ( atom(X) ; string(X) ), re_match("^[0-9a-f]{64}$", X).

bien_forme(lectures_empreinte(C, E)) :- sha(C), sha(E).
bien_forme(lecture_site(N, L, S, D, Vs)) :- atom(N), langue(L), identifiant(S), dimension(D), is_list(Vs), Vs \== [],
    sort(Vs, Vs1), same_length(Vs, Vs1).
bien_forme(lecture_fait(N, L, C, A, Ms)) :- atom(N), langue(L), contexte(C), ground(A), Ms = [_|_], maplist(mot_decrit(N, L), Ms).
bien_forme(lecture_exclu(N, L, C, J)) :- atom(N), langue(L), contexte(C), justification(J).
bien_forme(lecture_prefere(N, L, C, J)) :- atom(N), langue(L), contexte(C), justification(J).
bien_forme(lecture_statut(N, L, St, Rs)) :- atom(N), langue(L), memberchk(St, [compilee, partielle, non_prise_en_charge]),
    is_list(Rs).

verifier_termes(Ts) :-
    exclude([T]>>( ground(T), bien_forme(T) ), Ts, Mauvais),
    assertion(Mauvais == []),
    assertion(aggregate_all(count, member(lectures_empreinte(_, _), Ts), 1)),
    % chaque Site=Valeur d'un contexte est déclaré par un lecture_site de la ligne
    findall(k(N, L, S, V), ( member(lecture_site(N, L, S, _, Vs), Ts), member(V, Vs) ), D0), sort(D0, Declares),
    findall(k(N, L, S, V),
            ( ( member(lecture_fait(N, L, C, _, _), Ts) ; member(lecture_exclu(N, L, C, _), Ts)
              ; member(lecture_prefere(N, L, C, _), Ts) ), member(S=V, C) ), U0), sort(U0, Utilises),
    assertion(ord_subset(Utilises, Declares)),
    % une ligne, un statut ; un site, un lecture_site
    findall(N-L, member(lecture_statut(N, L, _, _), Ts), Ls0), msort(Ls0, Ls1), sort(Ls0, Ls2), assertion(Ls1 == Ls2),
    findall(N-L-S-D, member(lecture_site(N, L, S, D, _), Ts), Si0), msort(Si0, Si1), sort(Si0, Si2), assertion(Si1 == Si2),
    findall(N-L, ( member(T, Ts), functor(T, F, _), memberchk(F, [lecture_site, lecture_fait, lecture_exclu, lecture_prefere]),
                   arg(1, T, N), arg(2, T, L) ), A0), sort(A0, Avec),
    assertion(ord_subset(Avec, Ls2)).

:- begin_tests(lectures_sortie, [condition(base_disponible)]).

test(positif_format_exact_des_lignes_reelles) :-
    charger_la_base, termes_sortie(['31A515'-fr, '31A515'-en], Ts), verifier_termes(Ts),
    findall(N-L, member(lecture_statut(N, L, _, _), Ts), Ls0), msort(Ls0, Ls),
    assertion(Ls == ['31A515'-en, '31A515'-fr]),
    assertion(member(lecture_site('31A515', fr, _, _, [_, _|_]), Ts)),
    assertion(member(lecture_fait('31A515', fr, [_|_], _, _), Ts)).

test(positif_chaque_atome_de_la_suffisante_est_decrit) :-
    charger_la_base, requetes_iconclass:compiler('31A515', fr, compilation(_, _, _, S, _, _, _, _)),
    termes_sortie(['31A515'-fr], Ts), atomes_formule(S, Fs),
    findall(A, ( member(lecture_fait(_, _, _, F, _), Ts), atomes_formule(F, As), member(A, As) ), Decrits),
    forall(member(F, Fs), assertion(( member(D, Decrits), D =@= F ))).

test(positif_mot_lemme_et_categorie_sont_ceux_de_l_analyse) :-
    charger_la_base, termes_sortie(['31A515'-fr], Ts),
    libelles_lus:partie('31A515', fr, 1, _, _, _, [phrase(Ms)]),
    forall(du_mot(Ts, R, mot(_, Lm1, C, Lg, _, _)),
           ( memberchk(mot(R, _, Lm, U, _, _, _, _, _), Ms), assertion(C == U), assertion(Lg == fr),
             downcase_atom(Lm, D), downcase_atom(Lm1, D1), assertion(D1 == D) )),
    assertion(du_mot(Ts, 1, _)), assertion(du_mot(Ts, 6, _)).        % peinture et visage

test(positif_le_statut_est_celui_de_la_compilation) :-
    charger_la_base, requetes_iconclass:compiler('31A515', fr, compilation(_, _, _, S, Ne, St, _, _)),
    termes_sortie(['31A515'-fr], Ts),
    assertion(memberchk(lecture_statut('31A515', fr, St, _), Ts)),
    sortie_de('31A515', fr, ligne(N, L, St1, _, S1, Ne1, _, _)),
    assertion(N-L == '31A515'-fr), assertion(St1 == St),
    ( S = requete(_, F) -> true ; F = S ), ( S1 = requete(_, F1) -> true ; F1 = S1 ),
    assertion(( F1 == F ; meme_requete(fr, F, F1, oui) )), assertion(( Ne == aucune -> Ne1 == aucune ; Ne1 \== aucune )).

test(positif_sites_et_options_de_sortie_ligne) :-
    charger_la_base, sortie_de('31A515', fr, Ligne), sites(Ligne, Ss),
    assertion(Ss \== []),
    assertion(( member(site(site(1, 1, _), _, Restantes, _), Ss), Restantes = [_, _|_] )),
    forall(member(site(Id, Dim, R, E), Ss),
           ( assertion(identifiant(Id)), assertion(dimension(Dim)), assertion(is_list(R)), assertion(is_list(E)),
             findall(V, member(option(V, _), R), Vs), sort(Vs, Vs1), assertion(same_length(Vs, Vs1)),
             forall(member(Ec, E), assertion(( Ec = ecartee(_, _, J), justification(J), ground(Ec) ))) )).

test(negatif_un_libelle_sans_coordination_n_a_pas_de_site) :-
    fichier(red_hat, L, Ts), verifier_termes(Ts),
    assertion(memberchk(lecture_statut(_, L, _, _), Ts)),
    assertion(\+ member(lecture_site(_, _, _, _, _), Ts)), assertion(\+ member(lecture_exclu(_, _, _, _), Ts)),
    assertion(forall(member(lecture_fait(_, _, C, _, _), Ts), C == [])),
    sortie_de_cas(red_hat, Ligne), sites(Ligne, Ss), assertion(Ss == []).

test(positif_modifieur_et_tete) :-
    fichier(red_hat, _, Ts), verifier_termes(Ts),
    findall(F, du_mot(Ts, 1, mot(_, _, _, _, F, _)), F1), findall(F, du_mot(Ts, 2, mot(_, _, _, _, F, _)), F2),
    assertion(F1 = [_|_]), assertion(F2 = [_|_]),
    forall(member(F, F1), assertion(F == modifieur)), forall(member(F, F2), assertion(F == tete)).

test(negatif_sans_reprise_du_parent_parent_vaut_aucun) :-
    fichier(red_hat, _, Ts),
    assertion(du_mot(Ts, 2, _)),
    forall(du_mot(Ts, _, mot(_, _, _, _, _, P)), assertion(P == aucun)).

test(limite_x_deux_points_y_le_classifieur) :-
    fichier(insects_butterfly, _, Ts), verifier_termes(Ts),
    forall(du_mot(Ts, 1, mot(_, _, _, _, F, _)), assertion(F == classifieur)),
    assertion(du_mot(Ts, 3, _)),
    forall(du_mot(Ts, 3, mot(_, _, _, _, G, _)), assertion(G \== classifieur)).

% § 12 et § 13 : rien n'est écarté par P2 ni par l'accord ; dans une classe, ce qui est écarté l'est par la convention déclarée
test(positif_classe_and_exclusion_par_convention_seulement) :-
    fichier(horse_and_rider, L, Ts), verifier_termes(Ts),
    assertion(member(lecture_exclu(_, L, _, justif(convention, adaptateur_iconclass, declaree)), Ts)),
    forall(member(lecture_exclu(_, _, _, J), Ts), assertion(J == justif(convention, adaptateur_iconclass, declaree))).

test(negatif_aucune_exclusion_semblables_ni_accord) :-
    forall(member(Cas, [horse_and_rider, horse_or_rider]),
           ( fichier(Cas, _, Ts), verifier_termes(Ts),
             forall(member(lecture_exclu(_, _, _, justif(P, _, _)), Ts), assertion(\+ memberchk(P, [semblables, accord]))) )).

test(positif_fichier_clos_et_deterministe) :-
    charger_la_base, Lignes = ['31A515'-fr, '31A515'-en],
    tmp_file_stream(text, F1, S1), close(S1), tmp_file_stream(text, F2, S2), close(S2),
    ecrire_fichier_sortie(F1, Lignes), ecrire_fichier_sortie(F2, Lignes),
    read_file_to_string(F1, C1, [encoding(utf8)]), read_file_to_string(F2, C2, [encoding(utf8)]),
    assertion(C1 == C2),
    delete_file(F1), delete_file(F2).

test(limite_empreinte_du_code_independante_des_lignes_demandees) :-
    charger_la_base, termes_sortie(['31A515'-fr], T1), termes_sortie(['31A515'-en], T2),
    once(member(lectures_empreinte(C1, E1), T1)), once(member(lectures_empreinte(C2, E2), T2)),
    assertion(sha(C1)), assertion(sha(E1)), assertion(C1 == C2), assertion(sha(E2)),
    assertion(C1 \== E1).

:- end_tests(lectures_sortie).

% le fichier écrit avec la base, s'il y est
index_de_la_base(F) :-
    base_disponible, getenv('OEDIPAMAAS_BASE', B), directory_file_path(B, 'lectures_index.pl', F), exists_file(F).
:- initialization(( index_de_la_base(_) -> true
                  ; format(user_error, "test_lectures_sortie_spec : pas de lectures_index.pl dans la base : groupe SAUTE~n", []) )).

:- begin_tests(lectures_index_de_la_base, [condition(index_de_la_base(_))]).

test(format_exact_du_fichier_de_la_base) :-
    index_de_la_base(F), termes_du_fichier(F, Ts), assertion(member(lecture_statut(_, _, _, _), Ts)), verifier_termes(Ts).

:- end_tests(lectures_index_de_la_base).

sortie_de_cas(Cas, Ligne) :-
    charger_la_base, hote(N), cas(Cas, L, Ws), !,
    avec_lectures([lecture(N, L, Ws)], sortie_de(N, L, Ligne)).
