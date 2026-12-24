/*  TESTS DU FORMAT DE SORTIE vers l'étape 2.

    SPÉCIFICATION. SPEC_ETAPE1.md v0.3, § 9 (par notation et langue : les sites, leurs options restantes et écartées avec la contrainte,
    la suffisante, la nécessaire, le statut ; chaque atome porte l'identifiant de mot, le lemme, la catégorie, la langue) et § 12
    (faits Prolog, un fichier par base, avec empreinte du code et des entrées ; chaque atome porte aussi la fonction dans le libellé,
    tete, modifieur ou classifieur d'un « X : Y », et pour une tête reprise du parent l'identifiant du mot du parent) ; § 2
    (identifiant de mot stable : partie, phrase, rang). Le « format exact » n'est pas fixé par la spécification : la forme supposée
    est celle des hypothèses I6 et I7 de lectures_interface.pl.

    NON TESTÉ, faute de définition : quand une tête est « reprise du parent » (seule la forme aucun, sur des libellés qui ne reprennent
    rien, est vérifiée).

    Demandent OEDIPAMAAS_BASE.  */
:- encoding(utf8).
:- use_module(lectures_base).
:- use_module(lectures_interface).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(readutil)).

hote('31A515').

sing(['Number'='Sing']).
cas(red_hat, en, [w(red, red, 'ADJ', [], 2, amod), w(hat, hat, 'NOUN', S, 0, root)]) :- sing(S).
cas(horse_and_rider, en, [w(horse, horse, 'NOUN', S, 0, root), w(and, and, 'CCONJ', [], 3, cc),
                          w(rider, rider, 'NOUN', S, 1, conj)]) :- sing(S).
cas(insects_butterfly, en, [w(insects, insect, 'NOUN', ['Number'='Plur'], 0, root), w(':', ':', 'PUNCT', [], 3, punct),
                            w(butterfly, butterfly, 'NOUN', S, 1, appos)]) :- sing(S).

sortie(Cas, Ligne) :-
    charger_la_base, hote(N), cas(Cas, L, Ws), !,
    avec_lectures([lecture(N, L, Ws)], sortie_de(N, L, Ligne)).

atomes(ligne(_, _, _, _, _, _, _, As), As).
sites(ligne(_, _, _, _, _, _, Ss, _), Ss).
champ(atome(_, Cs), C) :- memberchk(C, Cs).
% les atomes (avec leurs champs) du mot de rang R de la partie propre
du_mot(As, R, A) :- member(A, As), champ(A, mot(mot(1, 1, R))).

champs_complets(L, A) :-
    champ(A, mot(mot(P, Ph, R))), integer(P), integer(Ph), integer(R),
    champ(A, lemme(Lm)), atom(Lm), Lm \== '',
    champ(A, categorie(C)), memberchk(C, ['ADJ', 'ADP', 'ADV', 'AUX', 'CCONJ', 'DET', 'INTJ', 'NOUN', 'NUM', 'PART', 'PRON',
                                          'PROPN', 'PUNCT', 'SCONJ', 'SYM', 'VERB', 'X']),
    champ(A, langue(L)),
    champ(A, fonction(F)), memberchk(F, [tete, modifieur, classifieur]),
    champ(A, parent(_)),
    A = atome(Formule, _), ground(Formule).

:- begin_tests(lectures_sortie, [condition(base_disponible)]).

test(positif_champs_de_chaque_atome) :-
    charger_la_base, sortie_de('31A515', fr, Ligne), Ligne = ligne(N, L, St, _, Suff, Nec, _, As),
    assertion(N-L == '31A515'-fr), assertion(memberchk(St, [compilee, partielle, non_prise_en_charge])),
    assertion(Suff \== aucune), assertion(Nec \== aucune), assertion(As \== []),
    forall(member(A, As), assertion(champs_complets(fr, A))),
    % chaque atome de la suffisante est décrit
    atomes_formule(Suff, Fs), findall(F, member(atome(F, _), As), Decrits),
    forall(member(F, Fs), assertion(memberchk(F, Decrits))).

test(positif_mot_lemme_et_categorie_sont_ceux_de_l_analyse) :-
    charger_la_base, sortie_de('31A515', fr, Ligne), atomes(Ligne, As),
    libelles_lus:partie('31A515', fr, 1, _, _, _, [phrase(Ms)]),
    forall(( member(A, As), champ(A, mot(mot(1, 1, R))) ),
           ( memberchk(mot(R, _, Lm, U, _, _, _, _, _), Ms), champ(A, lemme(Lm1)), champ(A, categorie(C)),
             assertion(C == U), downcase_atom(Lm, D), downcase_atom(Lm1, D1), assertion(D1 == D) )),
    assertion(du_mot(As, 1, _)), assertion(du_mot(As, 6, _)).        % peinture et visage

test(positif_la_ligne_dit_le_meme_statut_que_la_compilation) :-
    charger_la_base, requetes_iconclass:compiler('31A515', fr, compilation(_, _, _, S, Ne, St, _, _)),
    sortie_de('31A515', fr, ligne(_, _, St1, _, S1, Ne1, _, _)),
    assertion(St1 == St),
    ( S = requete(_, F) -> true ; F = S ), ( S1 = requete(_, F1) -> true ; F1 = S1 ),
    assertion(( F1 == F ; meme_requete(fr, F, F1, oui) )), assertion(( Ne == aucune -> Ne1 == aucune ; Ne1 \== aucune )).

test(positif_sites_et_options) :-
    charger_la_base, sortie_de('31A515', fr, Ligne), sites(Ligne, Ss),
    assertion(Ss \== []),
    assertion(( member(site(site(1, 1, _), _, Restantes, _), Ss), Restantes = [_, _|_] )),
    forall(member(site(Id, Dim, R, E), Ss),
           ( assertion(Id = site(_, _, _)), assertion(memberchk(Dim, [structure, coordination, portee, voix, argument, relation,
                                                                     antecedent, sens])),
             assertion(is_list(R)), assertion(is_list(E)),
             findall(V, member(option(V, _), R), Vs), sort(Vs, Vs1), assertion(same_length(Vs, Vs1)),
             forall(member(Ec, E), assertion(( Ec = ecartee(_, _, justif(_, _, _)), ground(Ec) ))) )).

test(negatif_un_libelle_sans_coordination_n_a_pas_de_site) :-
    sortie(red_hat, Ligne), sites(Ligne, Ss), assertion(Ss == []).

test(positif_modifieur_et_tete) :-
    sortie(red_hat, Ligne), atomes(Ligne, As), forall(member(A, As), assertion(champs_complets(en, A))),
    findall(F, ( du_mot(As, 1, A), champ(A, fonction(F)) ), F1), findall(F, ( du_mot(As, 2, A), champ(A, fonction(F)) ), F2),
    assertion(F1 = [_|_]), assertion(F2 = [_|_]),
    forall(member(F, F1), assertion(F == modifieur)), forall(member(F, F2), assertion(F == tete)).

test(negatif_sans_reprise_du_parent_pas_d_identifiant_de_parent) :-
    sortie(red_hat, Ligne), atomes(Ligne, As), forall(member(A, As), assertion(champ(A, parent(aucun)))).

test(limite_x_deux_points_y_le_classifieur) :-
    sortie(insects_butterfly, Ligne), atomes(Ligne, As),
    forall(du_mot(As, 1, A), assertion(champ(A, fonction(classifieur)))),
    assertion(du_mot(As, 3, _)),
    forall(du_mot(As, 3, A), assertion(\+ champ(A, fonction(classifieur)))).

test(limite_p2_rien_n_est_ecarte_l_indice_n_est_pas_applique) :-     % § 12 : exclusion_non_attestee jamais appliquée
    sortie(horse_and_rider, Ligne), sites(Ligne, Ss), assertion(Ss \== []),
    forall(member(site(_, _, _, E), Ss), assertion(E == [])).

test(positif_fichier_de_faits_clos_et_deterministe) :-
    charger_la_base, Lignes = ['31A515'-fr, '31A515'-en],
    tmp_file_stream(text, F1, S1), close(S1), tmp_file_stream(text, F2, S2), close(S2),
    ecrire_fichier_sortie(F1, Lignes), ecrire_fichier_sortie(F2, Lignes),
    setup_call_cleanup(open(F1, read, In, [encoding(utf8)]), lire(In, Ts), close(In)),
    assertion(Ts \== []), forall(member(T, Ts), assertion(ground(T))),
    read_file_to_string(F1, C1, [encoding(utf8)]), read_file_to_string(F2, C2, [encoding(utf8)]),
    assertion(C1 == C2),
    delete_file(F1), delete_file(F2).

test(positif_empreinte_du_code_et_des_entrees) :-
    charger_la_base, tmp_file_stream(text, F, S), close(S), ecrire_fichier_sortie(F, ['31A515'-fr]),
    empreintes_du_fichier(F, Shas0), sort(Shas0, Shas), length(Shas, N), assertion(N >= 2),
    getenv('OEDIPAMAAS_BASE', Base), directory_file_path(Base, 'libelles_lus.pl', Lib), sha256(Lib, H),
    assertion(memberchk(H, Shas)),                   % une entrée de la base, par son contenu
    delete_file(F).

:- end_tests(lectures_sortie).

lire(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|Ts1], lire(S, Ts1) ).

sha256(Fichier, H) :-
    setup_call_cleanup(process_create(path(sha256sum), [Fichier], [stdout(pipe(O))]), read_line_to_string(O, L), close(O)),
    sub_string(L, 0, 64, _, H0), atom_string(H, H0).
