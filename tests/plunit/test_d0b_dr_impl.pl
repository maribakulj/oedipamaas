/*  Tests de fumée de l'implémentation des lots D0-b (genres non descriptifs, mode strict ; docs/CHANTIER_R.md, § 4.1) et D-r (récit rapporté, § 4.2).
    Ils sont ceux de l'implémenteur : ils vérifient que le mécanisme est branché et ses invariants simples. Les tests d'ACCEPTATION (A1 à A5, R1 à R3)
    sont écrits à part, d'après la spécification.

    Groupes sans analyseur : une analyse en dépendances écrite à la main (comme tests/plunit/test_surete_lecteur.pl) passe par interpretation:interpreter/7.
    Groupe de bout en bout : la commande, sur la base de la CI (OEDIPAMAAS_CI_BASE), avec UDPipe (OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES) ; sinon SAUTÉ,
    avec un message sur la sortie d'erreur (OEDIPAMAAS_CI_CHAINE=1 : un prérequis absent est un échec).  */
:- use_module('../../oedipamaas/socle/interpretation').
:- use_module('../../oedipamaas/socle/marqueurs_recit').
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(process)).
:- use_module(library(json)).
:- use_module(library(readutil)).
:- encoding(utf8).

:- set_test_options([output(always)]).
:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).

% --- l'analyse écrite à la main -------------------------------------------------------------------------------------------
phrase_de(Texte, Ws, phrase(Ms)) :- mots(Ws, Texte, 1, 0, Ms).
mots([], _, _, _, []).
mots([w(Fo, Le, C, Tr, H, R)|Ws], Texte, I, P0, [mot(I, Fo, Le, C, Tr, H, R, D, F)|Ms]) :-
    sub_atom(Texte, D, L, _, Fo), D >= P0, !, F is D + L, I1 is I + 1, mots(Ws, Texte, I1, F, Ms).

lire(Options, Texte, Ws, Fs) :-
    phrase_de(Texte, Ws, P),
    unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'),
    once(interpretation:interpreter(Texte, en, description, 0, [P], Fs, Options)).

portee(Fs, E, P) :- memberchk(portee(E, P), Fs).

% « According to Vasari, the bishop holds a book. » (le marqueur est attaché au verbe : obl)
vasari(Ws) :- Ws = [w('According', accord, 'VERB', ['VerbForm'='Ger'], 3, case), w(to, to, 'ADP', [], 1, fixed),
                    w('Vasari', 'Vasari', 'PROPN', [], 7, obl), w(',', ',', 'PUNCT', [], 7, punct),
                    w(the, the, 'DET', ['Definite'='Def'], 6, det), w(bishop, bishop, 'NOUN', [], 7, nsubj),
                    w(holds, hold, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 9, det),
                    w(book, book, 'NOUN', [], 7, obj)].
% « The bishop holds a book according to Vasari. » : même marqueur, à droite
vasari_droite(Ws) :- Ws = [w('The', the, 'DET', ['Definite'='Def'], 2, det), w(bishop, bishop, 'NOUN', [], 3, nsubj),
                           w(holds, hold, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 5, det),
                           w(book, book, 'NOUN', [], 3, obj), w('according', accord, 'VERB', ['VerbForm'='Ger'], 8, case),
                           w(to, to, 'ADP', [], 6, fixed), w('Vasari', 'Vasari', 'PROPN', [], 3, obl)].
% « According to the inscription, the bishop holds a book. » : le contre-exemple (X désigne une partie de l'œuvre)
inscription(Ws) :- Ws = [w('According', accord, 'VERB', ['VerbForm'='Ger'], 4, case), w(to, to, 'ADP', [], 1, fixed),
                         w(the, the, 'DET', ['Definite'='Def'], 4, det), w(inscription, inscription, 'NOUN', [], 8, obl),
                         w(',', ',', 'PUNCT', [], 8, punct), w(the, the, 'DET', ['Definite'='Def'], 7, det),
                         w(bishop, bishop, 'NOUN', [], 8, nsubj), w(holds, hold, 'VERB', [], 0, root),
                         w(a, a, 'DET', ['Definite'='Ind'], 10, det), w(book, book, 'NOUN', [], 8, obj)].
% « The engraving after Rubens shows a lion. » : le marqueur est rattaché à un NOM (nmod) : aucune portée
gravure(Ws) :- Ws = [w('The', the, 'DET', ['Definite'='Def'], 2, det), w(engraving, engraving, 'NOUN', [], 7, nsubj),
                     w(after, after, 'ADP', [], 4, case), w('Rubens', 'Rubens', 'PROPN', [], 2, nmod),
                     w(shows, show, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 7, det),
                     w(lion, lion, 'NOUN', [], 5, obj)].
% « The painter places the figure. » : pour l'ancrage requis (le peintre est du monde réel)
peintre(Ws) :- Ws = [w('The', the, 'DET', ['Definite'='Def'], 2, det), w(painter, painter, 'NOUN', [], 3, nsubj),
                     w(places, place, 'VERB', [], 0, root), w(the, the, 'DET', ['Definite'='Def'], 5, det),
                     w(figure, figure, 'NOUN', [], 3, obj)].

:- begin_tests(d0b_ancrage).

test(table_des_genres) :-
    forall(member(G-S-A, [description-false-par_construction, description-true-par_construction,
                          cartel-false-requis, notice-false-requis, savant-false-requis, cartel-true-requis,
                          inconnu-false-par_construction, inconnu-true-requis]),
           ancrage_du_genre(G, S, A)),
    forall(member(G-S-A, [description-false-requis, notice-false-par_construction, inconnu-false-requis, inconnu-true-par_construction]),
           \+ ancrage_du_genre(G, S, A)).

test(genre_inconnu_de_la_table, [throws(error(domain_error(genre, titre), _))]) :- ancrage_du_genre(titre, false, _).
test(strict_non_booleen, [throws(error(type_error(boolean, oui), _))]) :- ancrage_du_genre(notice, oui, _).

% l'option ancrage(_) ne dépend pas de l'environnement : OEDIPAMAAS_REFONTE n'y change rien
test(ancrage_requis_par_l_option) :-
    peintre(Ws), T = 'The painter places the figure.',
    lire([ancrage(requis)], T, Ws, Fs), portee(Fs, e_1_2, non_ancre),                    % l'ancrage requis est la v1 : non_ancre sauf rattachement (amendement du 19/12)
    lire([ancrage(requis), variante_ancrage(v2)], T, Ws, Fv2), portee(Fv2, e_1_2, histoire),   % la v2 (mondes.pl) : réglage de comparaison, demandé par l'option
    lire([ancrage(par_construction)], T, Ws, F0), portee(F0, e_1_2, represente),
    setenv('OEDIPAMAAS_REFONTE', '1'),
    call_cleanup(( lire([ancrage(par_construction)], T, Ws, F1), portee(F1, e_1_2, represente) ), unsetenv('OEDIPAMAAS_REFONTE')).
% sans option, le lecteur est celui d'avant : l'ancrage requis ne vient que de OEDIPAMAAS_REFONTE=1
test(sans_option_le_lecteur_est_celui_d_avant) :-
    peintre(Ws), T = 'The painter places the figure.',
    phrase_de(T, Ws, P), unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'),
    once(interpretation:interpreter(T, en, notice, 0, [P], F0)), portee(F0, e_1_2, represente),
    setenv('OEDIPAMAAS_REFONTE', '1'),
    call_cleanup(( once(interpretation:interpreter(T, en, notice, 0, [P], F1)), portee(F1, e_1_2, histoire),
                   once(interpretation:interpreter(T, en, description, 0, [P], F2)), portee(F2, e_1_2, represente) ),
                 unsetenv('OEDIPAMAAS_REFONTE')).
% le même texte, par interpreter/6 et par interpreter/7 sans option : identique
test(interpreter_6_est_interpreter_7_sans_option) :-
    vasari(Ws), T = 'According to Vasari, the bishop holds a book.', phrase_de(T, Ws, P),
    unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'),
    interpretation:interpreter(T, en, description, 0, [P], F6), interpretation:interpreter(T, en, description, 0, [P], F7, []),
    F6 == F7.

:- end_tests(d0b_ancrage).

:- begin_tests(dr_recit).

test(la_liste_m_est_controlee) :- marqueurs_recit:controler_m([]).
test(empreinte_de_m) :-
    marqueurs_recit:empreinte_m(H), atom_length(H, 64), marqueurs_recit:empreinte_m(H2), H == H2,
    marqueurs_recit:descripteur_m(D), get_dict(version, D, 1), get_dict(empreinte, D, E), sub_string(E, 0, 7, _, "sha256:").
test(chaque_marqueur_a_exemple_et_contre_exemple) :-
    forall(marqueurs_recit:marqueur(_, _, _, _, Ex, Ce), ( string(Ex), Ex \== "", string(Ce), Ce \== "" )),
    forall(member(P, ["Gravure d'après Rubens.", "Les personnages sont disposés selon un axe diagonal.", "According to the inscription, the painting dates from 1603."]),
           marqueurs_recit:contre_exemple(_, P, _)).

test(selon_une_source_a_gauche) :-
    vasari(Ws), T = 'According to Vasari, the bishop holds a book.',
    lire([recit_rapporte(true)], T, Ws, Fs),
    forall(member(A, [e_1_3, e_1_6, e_1_9, v_1_7, n_e_1_3]), ( portee(Fs, A, source), memberchk(enonciateur(A, cite('Vasari')), Fs) )),
    \+ memberchk(portee(_, represente), Fs),
    lire([], T, Ws, F0), portee(F0, v_1_7, represente), memberchk(enonciateur(v_1_7, auteur), F0).
test(selon_une_source_a_droite) :-
    vasari_droite(Ws), T = 'The bishop holds a book according to Vasari.',
    lire([recit_rapporte(true)], T, Ws, Fs),
    forall(member(A, [e_1_2, e_1_5, v_1_3]), ( portee(Fs, A, source), memberchk(enonciateur(A, cite('Vasari')), Fs) )).
test(contre_exemple_inscription) :-
    inscription(Ws), T = 'According to the inscription, the bishop holds a book.',
    lire([recit_rapporte(true)], T, Ws, Fs), lire([], T, Ws, F0), Fs == F0,
    portee(Fs, v_1_8, represente).
test(un_marqueur_rattache_a_un_nom_n_ouvre_aucune_portee) :-
    gravure(Ws), T = 'The engraving after Rubens shows a lion.',
    lire([recit_rapporte(true)], T, Ws, Fs), lire([], T, Ws, F0), Fs == F0.
% « In the story of Jonas, a whale swallows the prophet. » : l'analyse fait de « whale » la racine, et de « story » un oblique (obl) de la racine : la racine est le prédicat
test(un_oblique_de_la_racine_ouvre_la_portee) :-
    T = 'In the story of Jonas, a whale swallows the prophet.',
    Ws = [w('In', in, 'ADP', [], 3, case), w(the, the, 'DET', ['Definite'='Def'], 3, det), w(story, story, 'NOUN', [], 7, obl),
          w(of, of, 'ADP', [], 5, case), w('Jonas', 'Jonas', 'PROPN', [], 3, nmod), w(',', ',', 'PUNCT', [], 3, punct),
          w(whale, whale, 'NOUN', [], 0, root), w(swallows, swallow, 'ADJ', [], 7, amod), w(the, the, 'DET', ['Definite'='Def'], 10, det),
          w(prophet, prophet, 'NOUN', [], 7, appos)],
    lire([recit_rapporte(true)], T, Ws, Fs), \+ memberchk(portee(_, represente), Fs), memberchk(enonciateur(_, cite('Jonas')), Fs).
% « Engraving after Rubens. » : un nom racine avec un complément du nom (nmod) : aucune portée
test(un_nom_racine_avec_nmod_n_ouvre_aucune_portee) :-
    T = 'Engraving after Rubens.',
    Ws = [w('Engraving', engraving, 'NOUN', [], 0, root), w(after, after, 'ADP', [], 3, case), w('Rubens', 'Rubens', 'PROPN', [], 1, nmod),
          w('.', '.', 'PUNCT', [], 1, punct)],
    lire([recit_rapporte(true)], T, Ws, Fs), lire([], T, Ws, F0), Fs == F0.
% « According to the book of Tobit, an angel guides the boy. » : « book » est une source avec un nom propre pour complément
test(le_livre_de_tobit_est_une_source) :-
    T = 'According to the book of Tobit, an angel guides the boy.',
    Ws = [w('According', accord, 'VERB', ['VerbForm'='Ger'], 4, case), w(to, to, 'ADP', [], 1, fixed), w(the, the, 'DET', ['Definite'='Def'], 4, det),
          w(book, book, 'NOUN', [], 10, obl), w(of, of, 'ADP', [], 6, case), w('Tobit', 'Tobit', 'PROPN', [], 4, nmod), w(',', ',', 'PUNCT', [], 10, punct),
          w(an, a, 'DET', ['Definite'='Ind'], 9, det), w(angel, angel, 'NOUN', [], 10, nsubj), w(guides, guide, 'VERB', [], 0, root),
          w(the, the, 'DET', ['Definite'='Def'], 12, det), w(boy, boy, 'NOUN', [], 10, obj)],
    lire([recit_rapporte(true)], T, Ws, Fs), \+ memberchk(portee(_, represente), Fs), memberchk(enonciateur(_, cite('Tobit')), Fs).
% « the book » seul (sans nom propre) n'est pas une source : « according to the book, the man reads » reste figuré
test(le_livre_seul_n_est_pas_une_source) :-
    T = 'According to the book, the man reads.',
    Ws = [w('According', accord, 'VERB', ['VerbForm'='Ger'], 4, case), w(to, to, 'ADP', [], 1, fixed), w(the, the, 'DET', ['Definite'='Def'], 4, det),
          w(book, book, 'NOUN', [], 8, obl), w(',', ',', 'PUNCT', [], 8, punct), w(the, the, 'DET', ['Definite'='Def'], 7, det),
          w(man, man, 'NOUN', [], 8, nsubj), w(reads, read, 'VERB', [], 0, root)],
    lire([recit_rapporte(true)], T, Ws, Fs), lire([], T, Ws, F0), Fs == F0.
% « The legend tells Saint Martin cuts his cloak. » : la spécification écrit « the legend tells (that) » : « that » est facultatif ; l'analyse prend « tells » pour un nom
test(verbe_de_recit_sans_that) :-
    T = 'The legend tells Saint Martin cuts his cloak.',
    Ws = [w('The', the, 'DET', ['Definite'='Def'], 3, det), w(legend, legend, 'NOUN', [], 3, compound), w(tells, tell, 'NOUN', [], 6, nsubj),
          w('Saint', 'Saint', 'PROPN', [], 3, appos), w('Martin', 'Martin', 'PROPN', [], 4, flat), w(cuts, cut, 'VERB', [], 0, root),
          w(his, he, 'PRON', [], 8, 'nmod:poss'), w(cloak, cloak, 'NOUN', [], 6, obj), w('.', '.', 'PUNCT', [], 6, punct)],
    lire([recit_rapporte(true)], T, Ws, Fs), \+ memberchk(portee(_, represente), Fs), memberchk(enonciateur(_, cite(recit_non_nomme)), Fs).
% « The painter tells the model to turn her head. » : le sujet n'est pas un nom de récit : aucune portée
test(un_verbe_de_recit_sans_sujet_de_recit_n_ouvre_aucune_portee) :-
    T = 'The painter tells the model to turn her head.',
    Ws = [w('The', the, 'DET', ['Definite'='Def'], 2, det), w(painter, painter, 'NOUN', [], 3, nsubj), w(tells, tell, 'VERB', [], 0, root),
          w(the, the, 'DET', ['Definite'='Def'], 5, det), w(model, model, 'NOUN', [], 3, obj), w(to, to, 'PART', [], 7, mark),
          w(turn, turn, 'VERB', [], 3, xcomp), w(her, she, 'PRON', [], 9, 'nmod:poss'), w(head, head, 'NOUN', [], 7, obj), w('.', '.', 'PUNCT', [], 3, punct)],
    lire([recit_rapporte(true)], T, Ws, Fs), lire([], T, Ws, F0), Fs == F0.
test(sans_option_aucun_changement) :-
    vasari(Ws), T = 'According to Vasari, the bishop holds a book.',
    lire([], T, Ws, F0), lire([recit_rapporte(false)], T, Ws, F1), F0 == F1, portee(F0, v_1_7, represente).
test(saillance_retiree_pour_une_source) :-
    vasari(Ws), T = 'According to Vasari, the bishop holds a book.',
    lire([recit_rapporte(true), ancrage(requis)], T, Ws, Fs),
    \+ ( memberchk(saillance(E, _), Fs), portee(Fs, E, source) ), !.
test(deterministe) :-
    vasari(Ws), T = 'According to Vasari, the bishop holds a book.',
    lire([recit_rapporte(true)], T, Ws, F1), lire([recit_rapporte(true)], T, Ws, F2), F1 == F2.
% les assertions de portée source n'appuient rien : qualifie/5 n'accepte que represente (et oeuvre) : vérifié sur le source
test(qualifie_exige_represente) :-
    dossier_des_tests(D), directory_file_path(D, '../../oedipamaas/socle/satisfaction.pl', P0), absolute_file_name(P0, P),
    read_file_to_string(P, S, []),
    sub_string(S, _, _, _, "qualifie(M, A, Pol, Ctx, Q) :-"),
    \+ sub_string(S, _, _, _, "qualifie(M, E, pos, source"), \+ sub_string(S, _, _, _, "qualifie(M, A, pos, source"), !.

:- end_tests(dr_recit).

% --- de bout en bout ------------------------------------------------------------------------------------------------------

prerequis_manquants(Ms) :-
    findall(V, ( member(V, ['OEDIPAMAAS_CI_BASE', 'OEDIPAMAAS_UDPIPE', 'OEDIPAMAAS_MODELES']), \+ getenv(V, _) ), Ms).
groupe_voulu(Groupe) :-
    prerequis_manquants(Ms),
    (   Ms == [] -> true
    ;   getenv('OEDIPAMAAS_CI_CHAINE', '1') -> throw(error(existence_error(prerequis, Ms), _))
    ;   format(user_error, "test_d0b_dr_impl (~w) : SAUTÉ (~w ; OEDIPAMAAS_CI_CHAINE=1 absente)~n", [Groupe, Ms]), fail
    ).

commande(Args, Lignes) :-
    dossier_des_tests(D), directory_file_path(D, '../../oedipamaas/socle/commande.pl', C0), absolute_file_name(C0, C),
    getenv('OEDIPAMAAS_CI_BASE', Base),
    process_create(path(swipl), [C, '--base', Base|Args], [stdout(pipe(Out)), stderr(null), process(Pid),
                                                        environment(['LC_ALL'='C.UTF-8'])]),
    set_stream(Out, encoding(utf8)),
    read_string(Out, _, S), close(Out), process_wait(Pid, _),
    split_string(S, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
    maplist([L, J]>>( open_string(L, St), json_read_dict(St, J) ), Ls, Lignes).

:- begin_tests(d0b_commande, [condition(groupe_voulu(d0b_commande))]).

test(lecture_par_genre_et_strict) :-
    forall(member(G-Strict-Anc, [notice-[]-"requis", description-[]-"par_construction", inconnu-[]-"par_construction",
                                 inconnu-['--strict']-"requis", cartel-[]-"requis", savant-[]-"requis"]),
           (   append(['--texte', 'Un lion couché.', '--genre', G, '--langue', fr], Strict, Args),
               commande(Args, [L]),
               L.protocole == "1.5", L.erreur == null,
               L.lecture.ancrage == Anc, atom_string(G, GS), L.lecture.genre == GS,
               ( Strict == [] -> Sv = false ; Sv = true ), L.lecture.strict == Sv,
               protocole:valider_sortie(L, [])
           )).
test(l_option_du_document_l_emporte, [setup(tmp_file(jsonl, F)), cleanup(delete_file(F))]) :-
    setup_call_cleanup(open(F, write, S),
        ( format(S, '{"id": "a", "texte": "Un lion couché.", "langue": "fr", "genre": "inconnu", "options": {"strict": false}}~n', []),
          format(S, '{"id": "b", "texte": "Un lion couché.", "langue": "fr", "genre": "inconnu"}~n', []),
          format(S, '{"id": "c", "texte": "Un lion couché.", "langue": "fr", "genre": "notice", "options": {"strict": true}}~n', []) ),
        close(S)),
    tmp_file(jsonl, Sortie),
    commande(['--entree', F, '--sortie', Sortie, '--strict'], _),
    setup_call_cleanup(open(Sortie, read, I, [encoding(utf8)]), lire_lignes(I, [A, B, C]), close(I)),
    A.lecture = _{genre: "inconnu", ancrage: "par_construction", strict: false},
    B.lecture = _{genre: "inconnu", ancrage: "requis", strict: true},
    C.lecture = _{genre: "notice", ancrage: "requis", strict: true},
    file_name_extension(Racine, _, Sortie), atom_concat(Racine, '.manifeste.json', FM),
    setup_call_cleanup(open(FM, read, M, [encoding(utf8)]), json_read_dict(M, Man), close(M)),
    Man.documents_par_ancrage = _{requis: 2, par_construction: 1}, Man.protocole == "1.5",
    protocole:valider_manifeste(Man, []),
    delete_file(Sortie), delete_file(FM).
test(le_validateur_refuse) :-
    commande(['--texte', 'Un lion couché.', '--genre', notice, '--langue', fr], [L]),
    protocole:valider_sortie(L, []),
    del_dict(lecture, L, _, SansLecture), protocole:valider_sortie(SansLecture, [_|_]),
    L1 = L.put(lecture, L.lecture.put(ancrage, "par_construction")), protocole:valider_sortie(L1, [_|_]),
    L2 = L.put(lecture, L.lecture.put(genre, "titre")), protocole:valider_sortie(L2, [_|_]),
    L3 = L.put(lecture, L.lecture.put(extra, 1)), protocole:valider_sortie(L3, [_|_]),
    L4 = L.put(protocole, "1.4"), protocole:valider_sortie(L4, [_|_]).
test(strict_refuse_avec_la_baseline) :-
    dossier_des_tests(D), directory_file_path(D, '../../oedipamaas/socle/commande.pl', C0), absolute_file_name(C0, C),
    getenv('OEDIPAMAAS_CI_BASE', Base),
    process_create(path(swipl), [C, '--base', Base, '--texte', 'x', '--raisonneur', 'historique-t1t2', '--strict'],
                   [stdout(null), stderr(null), process(Pid), environment(['LC_ALL'='C.UTF-8'])]),
    process_wait(Pid, exit(2)).

lire_lignes(I, Ls) :-
    read_line_to_string(I, X),
    (   X == end_of_file -> Ls = []
    ;   Ls = [J|R], open_string(X, S), json_read_dict(S, J), lire_lignes(I, R)
    ).

:- end_tests(d0b_commande).
