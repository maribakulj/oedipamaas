/*  TESTS DE SPÉCIFICATION de la PR-2a sur la VRAIE BASE. Spécification : /home/user/donnees/etudes/ou_et_2312/pr2/SPEC_OU_DISTRIBUE.md (sha256 0fc04eb0…), § 2, § 3, § 4, § 6.
    Les règles de lecture (L1 à L8) et le contrôle sans base sont dans test_ou_distribue_spec.pl.

    Les attendus des lignes à distribuer viennent de la spécification. Les attendus « inchangé » et l'état « avant » du différentiel sont la sortie de main 6c866186, relevée AVANT
    la correction : écrite ci-dessous pour les lignes nommées, et dans un fichier de données (hors des branches de code) pour le périmètre.

    SANS OEDIPAMAAS_BASE, tout le fichier est SAUTÉ, avec un message. AVEC la base, un fichier « avant » absent fait ÉCHOUER le différentiel.

    VARIABLES : OEDIPAMAAS_BASE ; OEDIPAMAAS_OU_AVANT (défaut /home/user/donnees/etudes/ou_et_2312/pr2/avant_main_6c866186.pl). Toutes les lignes du fichier sont comparées
    (4 873 lignes au relevé du 23/12 ; quelques minutes).

    LE FICHIER « AVANT » se refait depuis un arbre de travail de main (jamais depuis la branche à tester) :
        LANG=C.UTF-8 swipl -g ecrire_avant -t halt tests/plunit/test_ou_distribue_spec_base.pl
    Il contient les classes dont Q_s est ou(...) et dont le libellé a un séparateur, et les scènes dont le libellé a « or/ou » (compiler/3, fr et en).  */
:- encoding(utf8).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/fidelite', []).
:- use_module('../../oedipamaas/socle/definitions', []).
:- use_module('../../oedipamaas/socle/interpretation', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- use_module(library(yall)).
:- use_module(library(aggregate)).

:- dynamic libelles_lus:partie/7.
:- dynamic base_chargee/0.

base_dir(B) :- getenv('OEDIPAMAAS_BASE', B), B \== ''.
:- initialization(( base_dir(_) -> true
                  ; format(user_error, "test_ou_distribue_spec_base : SAUTE : OEDIPAMAAS_BASE absente~n", []) )).
chemin_avant(F) :- ( getenv('OEDIPAMAAS_OU_AVANT', F0), F0 \== '' -> F = F0 ; F = '/home/user/donnees/etudes/ou_et_2312/pr2/avant_main_6c866186.pl' ).

charger_la_base :-
    (   base_chargee -> true
    ;   base_dir(B),
        oedipamaas:charger_base(B),
        forall(member(F, [ressources, libelles_lus]), charger_fichier(B, F)),
        fidelite:charger_registre_de_la_base(B),
        assertz(base_chargee)
    ).
charger_fichier(Base, F) :-
    (   atomic_list_concat([Base, '/', F, '.qlf'], Q), exists_file(Q) -> load_files(Q, [])
    ;   atomic_list_concat([Base, '/', F, '.pl'], P), exists_file(P) -> load_files(P, [])
    ;   throw(error(existence_error(fichier_de_la_base, F), _)) ).

compiler(N, L, c(T, S, Ne, St, Rs)) :- requetes_iconclass:compiler(N, L, compilation(N, L, T, S, Ne, St, Rs, _)), !.

% ================================================================================================================================
% Lire une requête
% ================================================================================================================================

branches(requete(_, ou(Bs)), Bs) :- !.
branches(requete(_, F), [F]).
atomes(et(As), Bs) :- !, maplist(atomes, As, Ls), append(Ls, Bs).
atomes(A, [A]).
branche_de(Bs, W, B) :- include({W}/[X]>>(atomes(X, As), memberchk(type(_, W), As)), Bs, [B]).
a_type(B, W) :- atomes(B, As), memberchk(type(_, W), As).
lie(B, H, R, C) :- atomes(B, As), member(type(V1, H), As), member(type(V2, C), As), member(relation(V1, R, V2), As), !.

canonique(requete(_, F0), requete(x, F)) :- !, canonique(F0, F).
canonique(et(As0), et(As)) :- !, maplist(canonique, As0, As1), msort(As1, As).
canonique(ou(As0), ou(As)) :- !, maplist(canonique, As0, As1), msort(As1, As).
canonique(X, X).
memes_requetes(A, B) :- canonique(A, CA), canonique(B, CB), CA == CB.

% la ligne est celle d'avant : type, Q_s, Q_n, statut, raisons
inchangee(N, L, c(T0, S0, N0, St0, Rs0)) :-
    compiler(N, L, c(T, S, Ne, St, Rs)),
    (   T == T0, memes_requetes(S0, S), memes_requetes(N0, Ne), St == St0, msort(Rs0, A), msort(Rs, B), A == B -> true
    ;   format(user_error, "~w ~w a change : ~q~n  attendu ~q~n", [N, L, c(T, S, Ne, St, Rs), c(T0, S0, N0, St0, Rs0)]), fail ).

% ================================================================================================================================
% Les lignes nommées
% ================================================================================================================================

:- begin_tests(ou_distribue_base_tete, [condition(base_dir(_)), setup(charger_la_base)]).

% § 6 : 31A515 « peinture du corps ou du visage » ; « Le visage d'un enfant. » ne doit plus suffire : toute branche exige la peinture
test('31A515_fr_distribue') :-
    compiler('31A515', fr, c(classe, S, _, _, _)), branches(S, Bs),
    assertion(length(Bs, 2)),
    branche_de(Bs, corps, B1), branche_de(Bs, visage, B2),
    assertion(( lie(B1, peinture, R, corps), lie(B2, peinture, R, visage) )).
% § 4 : la même ligne, Q_n identique
test('31A515_fr_necessaire_inchangee') :-
    compiler('31A515', fr, c(_, _, Ne, _, _)),
    assertion(memes_requetes(Ne, requete('31A515', ou([et([type(v(e_1_1), peinture), type(v(e_1_3), corps)]), type(v(e_1_6), visage)])))).
% anglais : partielle avant ; la relation « of » est recopiée ; pas compilee (§ 4)
test('31A515_en_distribue_et_reste_partielle') :-
    compiler('31A515', en, c(classe, S, _, St, _)), branches(S, Bs),
    branche_de(Bs, face, B2),
    assertion(lie(B2, painting, of, face)),
    assertion(St \== compilee).
% § 6 : « angel with sceptre and/or globe »
test('11G1922_distribue', [forall(member(L-H-Av, [en-angel-with, fr-ange-avec]))]) :-
    compiler('11G1922', L, c(classe, S, _, St, _)), branches(S, Bs),
    assertion(length(Bs, 2)),
    branche_de(Bs, sceptre, B1), branche_de(Bs, globe, B2),
    assertion(( lie(B1, H, Av, sceptre), lie(B2, H, Av, globe) )),
    assertion(\+ a_type(B2, sceptre)),
    assertion(St \== compilee).
% cas limite : le second conjoint est un nom propre (« statues of Christ or the Christ-child »)
test('11D6_en_nom_propre') :-
    compiler('11D6', en, c(classe, S, _, St, _)), branches(S, Bs),
    assertion(( member(B, Bs), atomes(B, As), member(nom(V2, ['CHRIST-CHILD']), As), member(type(V1, statue), As), memberchk(relation(V1, of, V2), As) )),
    assertion(St \== compilee).
% § 6 et § 3 : 11Q7441 « offices nocturnes, vigiles ou matines » : lemme douteux, partielle, les segments inchangés
test('11Q7441_fr_lemme_douteux') :-
    compiler('11Q7441', fr, c(classe, S, _, St, Rs)),
    assertion(St == partielle),
    assertion(( member(alternative_lemme_douteux(F), Rs), text_to_string(F, "matines") )),
    assertion(memes_requetes(S, requete('11Q7441', ou([et([type(v(e_1_1), office), propriete(v(e_1_1), nocturne)]), type(v(e_1_4), vigile), type(v(e_1_6), matin)])))).
% négatif / cas limite : en anglais, aucune tête à recopier ; la requête reste celle des segments
test('11Q7441_en_segments_inchanges') :-
    compiler('11Q7441', en, c(classe, S, _, St, _)),
    assertion(memes_requetes(S, requete('11Q7441', ou([et([type(v(e_1_2), office), propriete(v(e_1_2), nocturnal)]), type(v(e_1_4), vigil), type(v(e_1_6), matin)])))),
    assertion(St \== compilee).

:- end_tests(ou_distribue_base_tete).

% § 2 et § 6 : lignes qui ne changent pas. 93A1 (« banquets, feasts of the gods ») et 42A (« procréation, naissance et petite enfance ») sont des SCÈNES dans la base :
% le § 2 les exclut, donc rien n'y change (l'abstention du § 6 y est l'absence de recopie ; le cas « classe » est dans le fichier sans base). Attendus : main 6c866186.
ligne_inchangee('93A1', en, c(scene,
    requete('93A1', et([type(v(e_1_1), banquet), type(v(e_1_3), feast), type(v(e_1_6), god), relation(v(e_1_3), of, v(e_1_6))])),
    requete('93A1', et([type(v(e_1_1), banquet), type(v(e_1_3), feast), type(v(e_1_6), god)])),
    partielle, [non_lie([v(e_1_1), v(e_1_3)])])).
ligne_inchangee('93A1', fr, c(scene,
    requete('93A1', et([relation(v(e_1_3), de, v(e_1_5)), type(v(e_1_1), banquet), type(v(e_1_3), festin), type(v(e_1_5), dieu)])),
    requete('93A1', et([type(v(e_1_1), banquet), type(v(e_1_3), festin), type(v(e_1_5), dieu)])),
    partielle, [non_lie([v(e_1_3), v(e_1_1)])])).
ligne_inchangee('42A', fr, c(scene,
    requete('42A', et([type(v(e_1_1), 'procréation'), type(v(e_1_3), naissance), type(v(e_1_6), enfance), propriete(v(e_1_6), petit)])),
    requete('42A', et([type(v(e_1_1), 'procréation'), type(v(e_1_3), naissance), type(v(e_1_6), enfance)])),
    partielle, [non_lie([v(e_1_1), v(e_1_3), v(e_1_6)])])).
ligne_inchangee('42A', en, c(scene,
    requete('42A', et([type(v(e_1_1), procreation), type(v(e_1_3), birth), type(v(e_1_5), youth)])),
    requete('42A', et([type(v(e_1_1), procreation), type(v(e_1_3), birth), type(v(e_1_5), youth)])),
    partielle, [non_lie([v(e_1_1), v(e_1_3), v(e_1_5)]), parenthese_non_lue("early")])).
ligne_inchangee('46C189', fr, c(scene,
    requete('46C189', et([type(v(e_1_1), accident), type(v(e_1_4), neige), type(v(e_1_7), glace), relation(v(e_1_1), sur, v(e_1_4))])),
    requete('46C189', et([type(v(e_1_1), accident), ou([type(v(e_1_4), neige), type(v(e_1_7), glace)])])),
    partielle, [non_lie([v(e_1_1), v(e_1_7)])])).
ligne_inchangee('46C189', en, c(scene,
    requete('46C189', et([type(v(e_1_1), accident), type(v(e_1_3), snow), type(v(e_1_5), ice), relation(v(e_1_1), on, v(e_1_3))])),
    requete('46C189', et([type(v(e_1_1), accident), ou([type(v(e_1_3), snow), type(v(e_1_5), ice)])])),
    partielle, [non_lie([v(e_1_1), v(e_1_5)])])).

% la lecture, comme description d'oeuvre, du texte de 31A515 (analyse de la base)
lire_description(L, Fs) :-
    once(libelles_lus:partie('31A515', L, 1, _, Texte, _, Ph)),
    once(interpretation:interpreter(Texte, L, description, Ph, Fs)).

% § 6 : « le même texte comme description d'œuvre » : la lecture relevée sur main 6c866186 (elle porte, en français, une alternative peinture / visage ; le § 2 la laisse telle quelle)
description_avant(fr, [texte('peinture du corps ou du visage'), alternative(g_1_1, [e_1_1, e_1_6]), doc(fr, description),
    enonciateur(e_1_1, auteur), enonciateur(e_1_3, auteur), enonciateur(e_1_6, auteur),
    modalite(e_1_1, affirme), modalite(e_1_3, affirme), modalite(e_1_6, affirme),
    polarite(e_1_1, pos), polarite(e_1_3, pos), polarite(e_1_6, pos),
    portee(e_1_1, represente), portee(e_1_3, represente), portee(e_1_6, represente),
    entite(e_1_1, peinture, pn_1_1_1), entite(e_1_3, corps, pn_1_3_3), entite(e_1_6, visage, pn_1_6_6),
    passage(pn_1_1_1, 0, 8), passage(pn_1_3_3, 12, 17), passage(pn_1_6_6, 24, 30)]).
description_avant(en, [texte('painting of body or face'), alternative(g_1_3, [e_1_3, e_1_5]), doc(en, description),
    enonciateur(e_1_1, auteur), enonciateur(e_1_3, auteur), enonciateur(e_1_5, auteur), enonciateur(r_1_3, auteur),
    modalite(e_1_1, affirme), modalite(e_1_3, affirme), modalite(e_1_5, affirme), modalite(r_1_3, affirme),
    polarite(e_1_1, pos), polarite(e_1_3, pos), polarite(e_1_5, pos), polarite(r_1_3, pos),
    portee(e_1_1, represente), portee(e_1_3, represente), portee(e_1_5, represente), portee(r_1_3, represente),
    entite(e_1_1, painting, pn_1_1_1), entite(e_1_3, body, pn_1_3_3), entite(e_1_5, face, pn_1_5_5),
    passage(p_1_3, 12, 16), passage(pn_1_1_1, 0, 8), passage(pn_1_3_3, 12, 16), passage(pn_1_5_5, 20, 24),
    relation(r_1_3, e_1_1, of, e_1_3, p_1_3)]).
:- begin_tests(ou_distribue_base_inchange, [condition(base_dir(_)), setup(charger_la_base)]).

test(lignes_hors_portee_inchangees, [forall(ligne_inchangee(N, L, Av))]) :-
    assertion(inchangee(N, L, Av)).
test(description_inchangee, [forall(description_avant(L, Av))]) :-
    lire_description(L, Fs), msort(Fs, A), msort(Av, B), assertion(A == B).

:- end_tests(ou_distribue_base_inchange).

% ================================================================================================================================
% § 4 : le différentiel sur le périmètre
% ================================================================================================================================

abstrait(v(_), v) :- !.
abstrait(X, Y) :- compound(X), !, X =.. [F|As], maplist(abstrait, As, Bs), Y =.. [F|Bs].
abstrait(X, X).
contenue(B0, B) :- atomes(B0, A0), atomes(B, A), maplist(abstrait, A0, X0), maplist(abstrait, A, X), sous_multi(X0, X).
sous_multi([], _).
sous_multi([X|Xs], Ys) :- selectchk(X, Ys, Zs), sous_multi(Xs, Zs).

% les violations du § 2 et du § 4 d'une ligne : Av = l'état d'avant, Ap = l'état d'après
violation(c(T0, _, _, _, _), c(T, _, _, _, _), type_change(T0, T)) :- T0 \== T.
violation(c(_, _, _, St0, _), c(_, _, _, St, _), devenue_compilee(St0)) :- St0 \== compilee, St == compilee.
violation(c(scene, S0, N0, St0, Rs0), c(_, S, Ne, St, Rs), scene_changee) :-
    \+ ( memes_requetes(S0, S), memes_requetes(N0, Ne), St0 == St, msort(Rs0, A), msort(Rs, B), A == B ).
violation(c(classe, _, N0, _, _), c(_, _, Ne, _, _), necessaire_changee) :- \+ memes_requetes(N0, Ne).
violation(c(classe, S0, _, _, _), c(_, S, _, _, _), branche_plus_generale) :-
    \+ ( branches(S0, B0s), branches(S, Bs), length(B0s, K), length(Bs, K),
         forall(member(B0, B0s), ( member(B, Bs), contenue(B0, B) )),
         forall(member(B, Bs), ( member(B0, B0s), contenue(B0, B) )) ).

lire_avant(F, Ts) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_termes(S, Ts), close(S)).
lire_termes(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|R], lire_termes(S, R) ).

a_ou(N, L) :-
    libelles_lus:partie(N, L, 1, _, _, _, Ph), member(phrase(Ms), Ph), member(mot(_, F, _, _, _, _, _, _, _), Ms),
    downcase_atom(F, W), memberchk(W, [or, ou]), !.
a_separateur(N, L) :-
    libelles_lus:partie(N, L, 1, _, _, _, Ph), member(phrase(Ms), Ph), member(mot(_, F, _, _, _, _, _, _, _), Ms),
    downcase_atom(F, W), memberchk(W, [',', ';', and, or, et, ou, '&']), !.

differentiel(Lignes, Violations, Changees) :-
    findall(v(N, L, Vs)-Ch,
        ( member(avant(N, L, T0, St0, S0, N0, Rs0), Lignes),
          Av = c(T0, S0, N0, St0, Rs0),
          (   compiler(N, L, Ap) -> findall(V, violation(Av, Ap, V), Vs0), sort(Vs0, Vs), Ap = c(_, S, _, St, _),
              ( memes_requetes(S0, S), St == St0 -> Ch = non ; Ch = oui )
          ;   Vs = [compilation_en_echec], Ch = oui ) ),
        Rs),
    findall(N-L-Vs, ( member(v(N, L, Vs)-_, Rs), Vs \== [] ), Violations),
    aggregate_all(count, member(_-oui, Rs), Changees).

:- begin_tests(ou_distribue_base_differentiel, [condition(base_dir(_)), setup(charger_la_base)]).

% positif et négatif : sur toutes les lignes retenues, aucune violation (détail : les 20 premières et le compte par genre)
test(aucune_violation_sur_le_perimetre) :-
    chemin_avant(F),
    ( exists_file(F) -> true ; throw(error(existence_error(fichier_avant, F), _)) ),
    lire_avant(F, Ts), assertion(Ts \== []),
    differentiel(Ts, Vs, Changees),
    length(Ts, NC), length(Vs, NV),
    format(user_error, "differentiel PR-2a : ~d lignes comparees, ~d changees (Q_s ou statut), ~d en violation~n", [NC, Changees, NV]),
    (   Vs == [] -> true
    ;   findall(G, ( member(_-_-Gs, Vs), member(G, Gs) ), Genres0), msort(Genres0, Genres), clumped(Genres, Comptes),
        ( length(Tete, 20), append(Tete, _, Vs) -> true ; Tete = Vs ),
        format(user_error, "violations par genre : ~q~npremieres : ~q~n", [Comptes, Tete]) ),
    assertion(NV =:= 0).
% cas limite : le contrôle refuse une branche affaiblie, une scène changée, une nécessaire changée, une partielle devenue compilee
test(le_controle_n_est_pas_vide) :-
    S0 = requete(n, ou([et([type(v(a), x), type(v(b), y), relation(v(a), de, v(b))]), type(v(c), z)])),
    Av = c(classe, S0, S0, partielle, []),
    assertion(\+ violation(Av, Av, _)),
    S1 = requete(n, ou([type(v(b), y), type(v(c), z)])),
    assertion(violation(Av, c(classe, S1, S0, partielle, []), branche_plus_generale)),
    assertion(violation(Av, c(classe, S0, S1, partielle, []), necessaire_changee)),
    assertion(violation(Av, c(classe, S0, S0, compilee, []), devenue_compilee(partielle))),
    assertion(violation(c(scene, S0, S0, partielle, []), c(scene, S0, S0, partielle, [r]), scene_changee)).

:- end_tests(ou_distribue_base_differentiel).

% ================================================================================================================================
% Écrire le fichier « avant » (depuis main)
% ================================================================================================================================

ecrire_avant :-
    charger_la_base,
    chemin_avant(F),
    ( exists_file(F) -> throw(error(permission_error(remplacer, fichier_avant, F), _)) ; true ),
    findall(N-L, ( libelles_lus:partie(N, L, 1, _, _, _, _), memberchk(L, [en, fr]), a_separateur(N, L) ), Ps0), sort(Ps0, Ps),
    setup_call_cleanup(
        open(F, write, S, [encoding(utf8)]),
        forall(( member(N-L, Ps), once(definitions:type_libelle(N, T0)), ( T0 == classe -> true ; T0 == scene, a_ou(N, L) ) ),
               (   compiler(N, L, c(T, Su, Ne, St, Rs))
               ->  (   ( T == classe, Su = requete(_, ou(_)) ; T == scene, a_ou(N, L) )
                   ->  format(S, "~q.~n", [avant(N, L, T, St, Su, Ne, Rs)])
                   ;   true )
               ;   format(user_error, "compilation en echec : ~w ~w~n", [N, L]) )),
        close(S)).
