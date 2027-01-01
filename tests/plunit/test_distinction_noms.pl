/*  TESTS DE SPÉCIFICATION de DIS : deux noms dits identiques ne sont pas dits distincts.

    SPÉCIFICATION. SPEC_DISTINCTION.md v0.1 (01/01), SHA-256
    b2efe509a5f4f29b169782fcf55120ad78771600d5c4b0329a20fa0d5b075375 (/home/user/donnees/etudes/distinction_0101/).

      DIS  distincts(X, Y) n'est pas posé quand X et Y sont dans la même classe de la fermeture réflexive, symétrique et transitive des
           `meme` de la même alternative. Tous les autres `distincts` restent, y compris entre un nom hors de la classe et chacun des
           membres de la classe. `meme` ne change pas. La nécessaire, les statuts et les raisons ne changent pas.
      D-1  aucune suffisante n'exige `meme` et `distincts` d'un même couple, à la fermeture près.
      D-2  seules ces lignes changent, et seulement par le retrait de `distincts` entre membres d'une même classe.

    ATTENDUS. D'après la spécification, sur des analyses et des faits écrits à la main ; jamais d'après les sorties du code testé. Le code
    n'a été lu que pour ses interfaces : interpretation:interpreter/5 (arbre vers faits), requetes_iconclass:graphe_requete/5 (faits vers
    conditions, là où `distincts` est posé) et compiler/3.

    CE QUE LE FICHIER NE DÉCIDE PAS : l'ordre des conditions ; les raisons ; l'énumération lue à tort en apposition (« Peter, Paul » :
    risque à mesurer, D-3, lecture humaine) ; un `distincts` et un `meme` posés par deux alternatives différentes du lecteur puis réunis
    dans une même conjonction (l'index les compte : ils seraient un écart à D-1).

    MONTAGE. Sans OEDIPAMAAS_BASE, la morphologie (WordNet) est remplacée par une doublure déclarée : wordnet:s/6 et wordnet:exc/3 vides.
    Avec la base, la vraie morphologie est chargée, et le groupe dis_reel compile des libellés de la base. La satisfiabilité est jugée par
    le noyau (satisfaction:satisfaire/5) sur un K et des graphes écrits ici.

    ENVIRONNEMENT
      OEDIPAMAAS_BASE               base compilée (libelles_lus) ; absente : dis_reel et dis_reel_option SAUTÉS ; incomplète : échec.
      OEDIPAMAAS_INDEX_DIS          requetes_index.pl entier produit avec DIS ; absent : dis_index SAUTÉ.
      OEDIPAMAAS_INDEX_DIS_AVANT    le même sans DIS (même code, même base), pour D-2 ; absent : dis_index_diff SAUTÉ.
      OEDIPAMAAS_GRAINE             graine variable du générateur (défaut : horloge) ; la graine fixée est 20270102.
    UN TEST QUI ÉCHOUE est un résultat : il ne s'affaiblit pas (rôle : ingénieur de tests).  */
:- encoding(utf8).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/interpretation', []).
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/sujets', []).
:- use_module('../../oedipamaas/socle/coordination_classes', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(prolog_wrap)).

:- dynamic libelles_lus:partie/7.
:- dynamic dis_base_chargee/0, dis_doublure/1, dis_avant/3, dis_apres/3.

% ================================================================================================================================
% La morphologie, la base
% ================================================================================================================================

dis_base(B) :- getenv('OEDIPAMAAS_BASE', B), B \== ''.
base_donnee :- dis_base(_).
index_donne :- getenv('OEDIPAMAAS_INDEX_DIS', P), P \== ''.
index_avant_donne :- index_donne, getenv('OEDIPAMAAS_INDEX_DIS_AVANT', P), P \== ''.

:- initialization(annoncer).
annoncer :-
    (   base_donnee -> true
    ;   format(user_error, "test_distinction_noms : groupe dis_reel SAUTE : OEDIPAMAAS_BASE absente (11C1 et 73B831 non mesures)~n", []),
        format(user_error, "test_distinction_noms : groupe dis_reel_option SAUTE : OEDIPAMAAS_BASE absente (coordination avec l'option non mesuree)~n", [])
    ),
    (   index_donne -> true
    ;   format(user_error, "test_distinction_noms : groupe dis_index SAUTE : OEDIPAMAAS_INDEX_DIS absent (D-1 sur l'index entier non mesure)~n", [])
    ),
    (   index_avant_donne -> true
    ;   format(user_error, "test_distinction_noms : groupe dis_index_diff SAUTE : OEDIPAMAAS_INDEX_DIS_AVANT absent (D-2 non mesure)~n", [])
    ).

charger_la_base :-
    (   dis_base_chargee -> true
    ;   dis_base(B),
        oedipamaas:charger_base(B),
        directory_file_path(B, 'ressources.qlf', R), load_files(R, []),
        directory_file_path(B, 'libelles_lus.pl', Corpus), load_files(Corpus, []),
        assertz(dis_base_chargee)
    ).

% les arbres écrits à la main se jouent avec la doublure, que OEDIPAMAAS_BASE soit posé ou non : leurs attendus ne dépendent pas d'un
% lexique réel. La base n'est chargée que par les groupes dis_reel, placés après.
morphologie_en_place :-
    (   dis_base_chargee -> true
    ;   dynamic([wordnet:s/6, wordnet:exc/3]),
        wrap_predicate(sujets:morphologie_exigee, dism, _, true),
        assertz(morphologie:lemmes(_, _, []), R1),
        assertz((morphologie:tous_lemmes(W, Ws) :- Ws = [W]), R2),
        assertz(dis_doublure(R1)), assertz(dis_doublure(R2))
    ).
morphologie_retiree :-
    ignore(unwrap_predicate(sujets:morphologie_exigee/0, dism)),
    forall(retract(dis_doublure(R)), erase(R)).

% ================================================================================================================================
% Arbre écrit à la main -> faits du lecteur -> conditions de la requête
% ================================================================================================================================

% w(Forme, Upos, Tete, Dep) ; lemme = forme
mots_lus(Ws, Texte, Ms) :- mots_lus(Ws, 1, 0, Fs, Ms), atomic_list_concat(Fs, Texte).
mots_lus([], _, _, [], []).
mots_lus([w(F, U, H, D)|Ws], I, Prec, [Txt|Fs], [mot(I, F, Lm, U, Tr, H, D, Deb, Fin)|Ms]) :-
    ( U == 'PROPN' -> Lm = F, Tr = ['Number'='Sing'] ; U == 'DET' -> Lm = F, Tr = ['PronType'='Art'] ; Lm = F, Tr = [] ),
    ( I == 1 -> Deb = 0, Txt = F ; Deb is Prec + 1, atom_concat(' ', F, Txt) ),
    atom_length(F, Len), Fin is Deb + Len, I1 is I + 1,
    mots_lus(Ws, I1, Fin, Fs, Ms).

conditions(Ws, Cs) :-
    mots_lus(Ws, Texte, Ms), Ph = [phrase(Ms)],
    interpretation:interpreter(Texte, en, description, Ph, Fs),
    b_setval(definitions_langue, en),
    requetes_iconclass:graphe_requete(Fs, Ph, all, Cs, _), !.

% l'arbre : « God the Father » et ses variantes ; les noms aux positions 1, 3, 5
arbre(god_the_father, [w('God', 'PROPN', 0, root), w(the, 'DET', 3, det), w('Father', 'PROPN', 1, appos)]).
arbre(john_the_baptist, [w('John', 'PROPN', 0, root), w(the, 'DET', 3, det), w('Baptist', 'PROPN', 1, appos)]).
% chaîne : God <- Father <- Son (meme(1,3), meme(3,5) ; la fermeture donne 1 et 5)
arbre(chaine, [w('God', 'PROPN', 0, root), w(the, 'DET', 3, det), w('Father', 'PROPN', 1, appos), w(the, 'DET', 5, det),
               w('Son', 'PROPN', 3, appos)]).
% deux appositions à la même tête : 3 et 5 par symétrie et transitivité
arbre(deux_appositions, [w('God', 'PROPN', 0, root), w(the, 'DET', 3, det), w('Father', 'PROPN', 1, appos), w(the, 'DET', 5, det),
                         w('Son', 'PROPN', 1, appos)]).
% un nom hors de la classe
arbre(hors_classe, [w('God', 'PROPN', 0, root), w(the, 'DET', 3, det), w('Father', 'PROPN', 1, appos), w(and, 'CCONJ', 5, cc),
                    w('Mary', 'PROPN', 1, conj)]).
% deux classes
arbre(deux_classes, [w('God', 'PROPN', 0, root), w(the, 'DET', 3, det), w('Father', 'PROPN', 1, appos), w(and, 'CCONJ', 5, cc),
                     w('John', 'PROPN', 1, conj), w(the, 'DET', 7, det), w('Baptist', 'PROPN', 5, appos)]).
% aucune apposition
arbre(sans_meme, [w('Peter', 'PROPN', 0, root), w(and, 'CCONJ', 3, cc), w('Paul', 'PROPN', 1, conj)]).
arbre(sans_meme_trois, [w('Peter', 'PROPN', 0, root), w(with, 'ADP', 3, case), w('Paul', 'PROPN', 1, nmod), w(and, 'CCONJ', 5, cc),
                        w('Mary', 'PROPN', 3, conj)]).

nom_at(I, K, nom(v(E), [K])) :- atom_concat(e_1_, I, E).
meme_at(I, J, meme(v(A), v(B))) :- atom_concat(e_1_, I, A), atom_concat(e_1_, J, B).
dist_at(I, J, distincts(v(A), v(B))) :- atom_concat(e_1_, I, A), atom_concat(e_1_, J, B).

% les atomes de noms, d'identité et de distinction attendus : noms(P-K), memes(I-J), distincts(I-J) (I < J)
attendu(god_the_father, [1-'GOD', 3-'FATHER'], [1-3], []).
attendu(john_the_baptist, [1-'JOHN', 3-'BAPTIST'], [1-3], []).
attendu(chaine, [1-'GOD', 3-'FATHER', 5-'SON'], [1-3, 3-5], []).
attendu(deux_appositions, [1-'GOD', 3-'FATHER', 5-'SON'], [1-3, 1-5], []).
attendu(hors_classe, [1-'GOD', 3-'FATHER', 5-'MARY'], [1-3], [1-5, 3-5]).
attendu(deux_classes, [1-'GOD', 3-'FATHER', 5-'JOHN', 7-'BAPTIST'], [1-3, 5-7], [1-5, 1-7, 3-5, 3-7]).
attendu(sans_meme, [1-'PETER', 3-'PAUL'], [], [1-3]).
attendu(sans_meme_trois, [1-'PETER', 3-'PAUL', 5-'MARY'], [], [1-3, 1-5, 3-5]).

% on compare les atomes nom, meme et distincts (comme ensembles, sans doublon)
identite(C) :- C = nom(_, _) ; C = meme(_, _) ; C = distincts(_, _).
canon_atome(distincts(X, Y), distincts(A, B)) :- !, msort([X, Y], [A, B]).
canon_atome(meme(X, Y), meme(A, B)) :- !, msort([X, Y], [A, B]).
canon_atome(C, C).
canon(Cs, S) :- include(identite, Cs, Is), maplist(canon_atome, Is, Js), msort(Js, S).

verifier_arbre(Cas) :-
    arbre(Cas, Ws), attendu(Cas, Ns, Ms, Ds), conditions(Ws, Cs),
    findall(A, ( member(I-K, Ns), nom_at(I, K, A) ), A1), findall(A, ( member(I-J, Ms), meme_at(I, J, A) ), A2),
    findall(A, ( member(I-J, Ds), dist_at(I, J, A) ), A3), append([A1, A2, A3], Att0),
    canon(Att0, Att), canon(Cs, Obt),
    (   Obt == Att -> true
    ;   mots_lus(Ws, T, _), format(user_error, "~n  ~w, « ~w » :~n    attendu ~q~n    obtenu  ~q~n", [Cas, T, Att, Obt]), fail ).

:- begin_tests(dis_arbres, [setup(morphologie_en_place), cleanup(morphologie_retiree)]).

test(apposition_de_deux_noms, [forall(member(C, [god_the_father, john_the_baptist]))]) :- verifier_arbre(C).
test(fermeture_transitive, [forall(member(C, [chaine, deux_appositions]))]) :- verifier_arbre(C).
test(nom_hors_de_la_classe_reste_distinct) :- verifier_arbre(hors_classe).
test(deux_classes_restent_distinctes) :- verifier_arbre(deux_classes).
test(sans_meme_rien_ne_change, [forall(member(C, [sans_meme, sans_meme_trois]))]) :- verifier_arbre(C).

:- end_tests(dis_arbres).

% ================================================================================================================================
% Faits écrits à la main : fermeture à travers une entité sans nom, sens de la coréférence, alternatives séparées
% ================================================================================================================================

% ent(I, Nom) : une entité du mot I (Nom = sans : un type « man » sans nom) ; le passage de I commence à 10 * I
faits(Ents, Corefs, Fs) :-
    findall(F, ( member(ent(I, Nom), Ents), fait_ent(I, Nom, F) ), F1),
    findall(coref(A, B), ( member(I-J, Corefs), atom_concat(e_1_, I, A), atom_concat(e_1_, J, B) ), F2),
    append(F1, F2, Fs).
fait_ent(I, Nom, F) :-
    atom_concat(e_1_, I, E), atom_concat(p_, I, P), D is 10 * I, Fin is D + 5,
    (   Nom == sans -> ( F = entite(E, man, P) ; F = passage(P, D, Fin) )
    ;   atom_concat(n_, E, Id), ( F = entite(E, nom_propre, P) ; F = passage(P, D, Fin) ; F = nom(Id, E, Nom, P) ) ).

conditions_faits(Ents, Corefs, Portee, Cs) :-
    faits(Ents, Corefs, Fs), b_setval(definitions_langue, en),
    requetes_iconclass:graphe_requete(Fs, [], Portee, Cs, _), !.

distincts_de(Cs, Ds) :-
    findall(I-J, ( member(distincts(v(A), v(B)), Cs), indice(A, IA), indice(B, IB), I is min(IA, IB), J is max(IA, IB) ), Ds0),
    msort(Ds0, Ds).
memes_de(Cs, Ms) :-
    findall(I-J, ( member(meme(v(A), v(B)), Cs), indice(A, IA), indice(B, IB), I is min(IA, IB), J is max(IA, IB) ), Ms0),
    msort(Ms0, Ms).
indice(E, I) :- atom_concat(e_1_, A, E), atom_number(A, I).

% faits_cas(Cas, Entites, Corefs, Portee, Memes, Distincts)
faits_cas(entite_sans_nom_intermediaire, [ent(1, 'God'), ent(2, sans), ent(3, 'Father')], [1-2, 2-3], all, [1-2, 2-3], []).
faits_cas(coreference_inversee, [ent(1, 'God'), ent(3, 'Father')], [3-1], all, [1-3], []).
faits_cas(cycle, [ent(1, 'God'), ent(3, 'Father'), ent(5, 'Son')], [1-3, 3-5, 5-1], all, [1-3, 1-5, 3-5], []).
% meme nom deux fois, sans coréférence : jamais distincts (même clé)
faits_cas(meme_nom_deux_fois, [ent(1, 'God'), ent(3, 'God')], [], all, [], []).
% deux alternatives : la coréférence de l'une ne lève rien dans l'autre (les noms sont les mêmes)
faits_cas(alternative_avec_meme, [ent(1, 'God'), ent(2, 'Father'), ent(5, 'God'), ent(6, 'Father')], [1-2], debuts([10, 20]), [1-2], []).
faits_cas(alternative_sans_meme, [ent(1, 'God'), ent(2, 'Father'), ent(5, 'God'), ent(6, 'Father')], [1-2], debuts([50, 60]), [], [5-6]).
% limite : l'intermédiaire de la chaîne n'est pas dans l'alternative : ses `meme` n'y sont pas, la distinction reste
faits_cas(intermediaire_hors_de_l_alternative, [ent(1, 'God'), ent(2, sans), ent(3, 'Father')], [1-2, 2-3], debuts([10, 30]), [], [1-3]).

:- begin_tests(dis_faits, [setup(morphologie_en_place), cleanup(morphologie_retiree)]).

test(cas, [forall(faits_cas(Cas, Es, Co, Po, Ms, Ds))]) :-
    conditions_faits(Es, Co, Po, Cs), memes_de(Cs, M), distincts_de(Cs, D),
    (   M == Ms, D == Ds -> true
    ;   format(user_error, "~n  ~w : attendu meme ~q distincts ~q, obtenu meme ~q distincts ~q~n", [Cas, Ms, Ds, M, D]), fail ).

:- end_tests(dis_faits).

% ================================================================================================================================
% Satisfiabilité : un petit K écrit à la main, des graphes écrits à la main
% ================================================================================================================================

% « God », « Father » et « Son » désignent le même individu ; « Mary » un autre, documenté distinct
dis_k(dis_k_un_individu,
      [ cle_de_nom('God', 'GOD'), cle_de_nom('Father', 'FATHER'), cle_de_nom('Son', 'SON'), cle_de_nom('Mary', 'MARY'),
        designe(en, 'GOD', i_dieu), designe(en, 'FATHER', i_dieu), designe(en, 'SON', i_dieu), designe(en, 'MARY', i_marie),
        distincts(i_dieu, i_marie, test),
        exhaustif(designe(en, 'GOD')), exhaustif(designe(en, 'FATHER')), exhaustif(designe(en, 'SON')),
        exhaustif(designe(en, 'MARY')) ]).
% « God » et « Father » désignent deux individus documentés distincts : le `meme` de l'apposition ne peut pas être satisfait
dis_k(dis_k_deux_individus,
      [ cle_de_nom('God', 'GOD'), cle_de_nom('Father', 'FATHER'), designe(en, 'GOD', i_dieu), designe(en, 'FATHER', i_pere),
        distincts(i_dieu, i_pere, test), exhaustif(designe(en, 'GOD')), exhaustif(designe(en, 'FATHER')) ]).
construire_k(M) :-
    dis_k(M, Fs),
    forall(member(N/A, [sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, version/1, cle_de_nom/2, designe/3, alias/2,
                        distincts/3]),
           ( M:dynamic(N/A), functor(H, N, A), M:retractall(H) )),
    M:assertz(version('distinction 1')),
    forall(member(F, Fs), ( M:assertz(F), ( F = cle_de_nom(_, _) -> true ; M:assertz(fondement(F, attestee(test))) ) )).

% graphe(Entites, G) : Entites, des listes de noms, une entité représentée et affirmée par liste
graphe_noms(Entites, [texte("x"), doc(en, description)|Fs]) :- graphe_noms_(Entites, 1, 1, Fs).
graphe_noms_([], _, _, []).
graphe_noms_([Noms|Es], K, N0, Fs) :-
    atom_concat(e, K, E), atom_concat(p_, E, P),
    qualifies(E, Qe), append([entite(E, homme, P), passage(P, 0, 1)|Qe], Fn, Fs),
    noms_graphe(Noms, E, N0, N1, Fn, Reste),
    K1 is K + 1, graphe_noms_(Es, K1, N1, Reste).
noms_graphe([], _, N, N, R, R).
noms_graphe([Nom|Ns], E, N0, N, Fs, R) :-
    atom_concat(n, N0, Id), atom_concat(p_, Id, P), qualifies(Id, Q),
    append([nom(Id, E, Nom, P), passage(P, 0, 1)|Q], F1, Fs), N1 is N0 + 1,
    noms_graphe(Ns, E, N1, N, F1, R).
qualifies(A, [polarite(A, pos), modalite(A, affirme), portee(A, represente), enonciateur(A, auteur)]).

statut(Conditions, Entites, St) :- statut(dis_k_un_individu, Conditions, Entites, St).
statut(K, Conditions, Entites, St) :-
    construire_k(K), graphe_noms(Entites, G), satisfaction:oublier_tables,
    satisfaction:satisfaire(K, G, requete(q, et(Conditions)), [langue_requete(en)], resultat(St, _, _)).

% satisfiable(Arbre, Graphe, Statut) : le statut de la requête compilée sur le graphe
satisfiable(god_the_father, [['God', 'Father']], etablie).
satisfiable(chaine, [['God', 'Father', 'Son']], etablie).
satisfiable(deux_appositions, [['God', 'Father', 'Son']], etablie).
satisfiable(hors_classe, [['God', 'Father'], ['Mary']], etablie).
% négatifs : « God » et « Father » documentés distincts (meme tient) ; une seule personne qui porterait aussi « Mary » (distincts reste)
non_satisfiable(dis_k_deux_individus, god_the_father, [['God'], ['Father']]).
non_satisfiable(dis_k_un_individu, hors_classe, [['God', 'Father', 'Mary']]).
non_satisfiable(dis_k_un_individu, sans_meme, [['Peter', 'Paul']]).

:- begin_tests(dis_satisfaction, [setup(morphologie_en_place), cleanup(morphologie_retiree)]).

% garde du montage : la forme d'avant la règle n'est pas satisfiable sur ces K et graphe ; la même sans le `distincts` l'est
test(montage_avant_insatisfiable_apres_satisfiable) :-
    Sans = [nom(v(x), ['GOD']), nom(v(y), ['FATHER']), meme(v(x), v(y))],
    statut(Sans, [['God', 'Father']], S1), assertion(S1 == etablie),
    append(Sans, [distincts(v(x), v(y))], Avec),
    statut(Avec, [['God', 'Father']], S2), assertion(S2 \== etablie).
test(requete_compilee_satisfiable, [forall(satisfiable(Cas, Es, Att))]) :-
    arbre(Cas, Ws), conditions(Ws, Cs), statut(Cs, Es, St),
    (   St == Att -> true ; format(user_error, "~n  ~w sur ~q : attendu ~w, obtenu ~w~n    ~q~n", [Cas, Es, Att, St, Cs]), fail ).
test(requete_compilee_non_satisfiable, [forall(non_satisfiable(K, Cas, Es))]) :-
    arbre(Cas, Ws), conditions(Ws, Cs), statut(K, Cs, Es, St), assertion(St \== etablie).

:- end_tests(dis_satisfaction).

% ================================================================================================================================
% Propriété tirée au hasard : des entités (nommées ou non), des coréférences, une alternative ; la fermeture est calculée ici
% ================================================================================================================================

graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE', T), atom_number(T, G0), integer(G0) -> G = G0
    ;   get_time(Now), G is truncate(Now * 1000) mod 1000000000 ).
graines(Gs) :- graine_variable(G), Gs = [20270102, G].

cas_hasard(Ents, Corefs, Portee, Attendu_M, Attendu_D) :-
    random_between(2, 7, N), numlist(1, N, Is),
    maplist([I, ent(I, Nom)]>>random_member(Nom, ['God', 'Father', 'Son', 'Mary', 'John', 'Paul', sans, sans]), Is, Ents),
    findall(I-J, ( member(I, Is), member(J, Is), I < J ), Paires),
    random_between(0, 4, K), random_permutation(Paires, Pm), length(Pm, Lp), K1 is min(K, Lp),
    length(Pris, K1), append(Pris, _, Pm),
    maplist([A-B, C]>>( random_between(0, 1, 0) -> C = A-B ; C = B-A ), Pris, Corefs),
    (   random_between(0, 2, 0)
    ->  include([_]>>(random_between(0, 2, V), V > 0), Is, Dedans0), ( Dedans0 == [] -> Dedans = Is ; Dedans = Dedans0 ),
        findall(D, ( member(I, Dedans), D is 10 * I ), Ds), Portee = debuts(Ds)
    ;   Dedans = Is, Portee = all ),
    findall(I-J, ( member(I0-J0, Pris), memberchk(I0, Dedans), memberchk(J0, Dedans), I = I0, J = J0 ), M0), msort(M0, Attendu_M),
    findall(I-J, ( member(I, Dedans), member(J, Dedans), I < J, memberchk(ent(I, A), Ents), memberchk(ent(J, B), Ents),
                   A \== sans, B \== sans, A \== B, \+ relies(Attendu_M, [I], J) ), D0), msort(D0, Attendu_D).
% J est atteint depuis Vus par la fermeture des coréférences
relies(M, Vus, J) :-
    (   memberchk(J, Vus) -> true
    ;   findall(Y, ( member(X, Vus), ( member(X-Y, M) ; member(Y-X, M) ), \+ memberchk(Y, Vus) ), Ys0), sort(Ys0, Ys), Ys \== [],
        append(Vus, Ys, Vus1), relies(M, Vus1, J) ).

:- begin_tests(dis_generateur, [setup(morphologie_en_place), cleanup(morphologie_retiree)]).

% non-vacuité : des classes qui lèvent des distinctions, et des distinctions qui restent
test(le_generateur_n_est_pas_vide) :-
    set_random(seed(20270102)),
    findall(L-D, ( between(1, 500, _), cas_hasard(Es, _, _, M, D),
                   findall(x, ( member(ent(I, A), Es), member(ent(J, B), Es), I < J, A \== sans, B \== sans, A \== B,
                                relies(M, [I], J) ), Xs), length(Xs, L) ), Ls),
    include([L-_]>>(L > 0), Ls, Leves), include([_-D]>>(D \== []), Ls, Gardes),
    length(Leves, K1), length(Gardes, K2), assertion(K1 > 50), assertion(K2 > 150).

test(distincts_et_meme_exacts, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (dis) : ~w~n", [G]), set_random(seed(G)),
    forall(between(1, 500, K),
           ( cas_hasard(Es, Co, Po, Ms, Ds), conditions_faits(Es, Co, Po, Cs), memes_de(Cs, M), distincts_de(Cs, D),
             (   M == Ms, D == Ds -> true
             ;   format(user_error, "~n  graine ~w cas ~w : ~q ~q ~q :~n    attendu meme ~q distincts ~q~n    obtenu  meme ~q distincts ~q~n",
                        [G, K, Es, Co, Po, Ms, Ds, M, D]), fail ) )).

:- end_tests(dis_generateur).

% ================================================================================================================================
% Contradiction dans une suffisante : meme et distincts d'un même couple, à la fermeture près, dans une même alternative
% ================================================================================================================================

% alternatives(F, Alts) : la forme normale disjonctive des seuls atomes meme et distincts (petite, même sur les unions)
alternatives(et(Fs), Alts) :- !, foldl(alternatives_et, Fs, [[]], Alts).
alternatives(ou(Fs), Alts) :- !, findall(A, ( member(F, Fs), alternatives(F, As), member(A, As) ), Alts0), sort(Alts0, Alts).
alternatives(meme(v(X), v(Y)), [[m(X, Y)]]) :- !.
alternatives(distincts(v(X), v(Y)), [[d(X, Y)]]) :- !.
alternatives(_, [[]]).
alternatives_et(F, Acc, Alts) :-
    alternatives(F, As), findall(C, ( member(A, Acc), member(B, As), ord_union_(A, B, C) ), Cs), sort(Cs, Alts).
ord_union_(A, B, C) :- append(A, B, AB), sort(AB, C).

contradictoire(Alt) :-
    member(d(X, Y), Alt), findall(A-B, member(m(A, B), Alt), Ms), relies(Ms, [X], Y), !.
% une alternative contradictoire (règle DIS) ; toutes contradictoires (D-1 : la suffisante EXIGE le couple)
une_alternative_contradictoire(F) :- alternatives(F, As), member(A, As), contradictoire(A), !.
exige_la_contradiction(F) :- alternatives(F, As), forall(member(A, As), contradictoire(A)).

:- begin_tests(dis_controle).

test(positif) :- exige_la_contradiction(et([meme(v(a), v(b)), distincts(v(a), v(b))])).
test(par_la_fermeture) :- exige_la_contradiction(et([meme(v(b), v(a)), et([meme(v(b), v(c)), distincts(v(c), v(a))])])).
test(negatif, [fail]) :- une_alternative_contradictoire(et([meme(v(a), v(b)), distincts(v(a), v(c))])).
test(alternatives_separees, [fail]) :- une_alternative_contradictoire(ou([meme(v(a), v(b)), distincts(v(a), v(b))])).
test(une_seule_branche) :-
    F = ou([nom(v(a), ['X']), et([meme(v(a), v(b)), distincts(v(a), v(b))])]),
    une_alternative_contradictoire(F), \+ exige_la_contradiction(F).

:- end_tests(dis_controle).

% ================================================================================================================================
% Sur la base : des libellés réels
% ================================================================================================================================

compiler_reel(N, F, St, Rs) :-
    charger_la_base,
    requetes_iconclass:compiler(N, en, compilation(N, en, _, requete(_, F), _, St, Rs, _)), !.

lecture_stanza :- libelles_lus:analyseur_des_libelles(A), functor(A, stanza, _), !.

:- begin_tests(dis_reel, [condition(base_donnee), setup(charger_la_base)]).

% 11C1 en, « symbols of God the Father » (constat) : plus de distinction entre les noms de l'apposition
test(symbols_of_god_the_father) :-
    compiler_reel('11C1', F, St, _),
    (   une_alternative_contradictoire(F)
    ->  format(user_error, "~n  11C1 en contradictoire : ~w ~q~n", [St, F]), fail ; true ),
    ( lecture_stanza -> term_to_atom(F, T), assertion(sub_atom(T, _, _, _, 'meme(')) ; true ).
test(suffisante_73B831_sans_contradiction) :-
    compiler_reel('73B831', F, _, _),
    (   une_alternative_contradictoire(F) -> format(user_error, "~n  73B831 en contradictoire : ~q~n", [F]), fail ; true ).

:- end_tests(dis_reel).

% la coordination des classes est une option du processus : activée dans ce seul groupe, placé après les autres groupes sur la base,
% et le drapeau est retiré ensuite
option_activee :- charger_la_base, coordination_classes:activer_coordination_classes.
option_retiree :- set_prolog_flag(oedipamaas_coordination_classes, false).

:- begin_tests(dis_reel_option, [condition(base_donnee), setup(option_activee), cleanup(option_retiree)]).

% « Mary and the Christ-child with John the Baptist » : la coordination exige les termes, la conjonction reste satisfiable
test(conjonction_73B831) :-
    compiler_reel('73B831', F, St, Rs),
    (   une_alternative_contradictoire(F)
    ->  format(user_error, "~n  73B831 en (option) contradictoire : ~w ~q ~q~n", [St, Rs, F]), fail ; true ),
    (   lecture_stanza
    ->  term_to_atom(F, T), assertion(sub_atom(T, _, _, _, 'meme(')), assertion(sub_atom(T, _, _, _, 'distincts('))
    ;   true ).

:- end_tests(dis_reel_option).

% ================================================================================================================================
% L'index entier : D-1, et D-2 quand l'index sans la règle est donné
% ================================================================================================================================

lire_index(V, Pred) :-
    (   getenv(V, P), exists_file(P) -> true
    ;   format(user_error, "test_distinction_noms : DONNEE MANQUANTE : ~w ; ce test ECHOUE~n", [V]), fail ),
    setup_call_cleanup(open(P, read, S, [encoding(utf8)]),
        ( repeat, read_term(S, T, []),
          ( T == end_of_file -> !
          ; T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa), C =.. [Pred, N, L, l(Ty, Su, Ne, St, Rs, Fa)], assertz(C), fail
          ; fail ) ),
        close(S)).
charger_apres :- ( dis_apres(_, _, _) -> true ; lire_index('OEDIPAMAAS_INDEX_DIS', dis_apres) ), dis_apres(_, _, _), !.
charger_avant :- ( dis_avant(_, _, _) -> true ; lire_index('OEDIPAMAAS_INDEX_DIS_AVANT', dis_avant) ), dis_avant(_, _, _), !.

% retirer(F0, F) : F0 sans les distincts entre membres d'une même classe des meme de la même conjonction ; formes normalisées
plat(et(Fs), L) :- !, maplist(plat, Fs, Ls), append(Ls, L).
plat(F, [F]).
normalise(F0, F) :-
    (   F0 = et(_) -> plat(F0, L0), maplist(normalise, L0, L1), msort(L1, L), ( L = [F] -> true ; F = et(L) )
    ;   F0 = ou(Fs) -> maplist(normalise, Fs, L1), sort(L1, L), ( L = [F] -> true ; F = ou(L) )
    ;   F = F0 ).
retirer(F0, F) :-
    (   F0 = et(_)
    ->  plat(F0, L0), findall(X-Y, member(meme(v(X), v(Y)), L0), Ms),
        exclude(distinction_levee(Ms), L0, L1), maplist(retirer, L1, L2), F = et(L2)
    ;   F0 = ou(Fs) -> maplist(retirer, Fs, L), F = ou(L)
    ;   F = F0 ).

distinction_levee(Ms, distincts(v(X), v(Y))) :- relies(Ms, [X], Y).

ecart(cles, N-L) :- dis_avant(N, L, _), \+ dis_apres(N, L, _).
ecart(cles, N-L) :- dis_apres(N, L, _), \+ dis_avant(N, L, _).
ecart(Quoi, N-L) :-
    dis_avant(N, L, A), dis_apres(N, L, B), A \=@= B,
    A = l(Ty, Su, Ne, St, Rs, Fa), B = l(Ty1, Su1, Ne1, St1, Rs1, Fa1),
    (   \+ ( Ty1 == Ty, Ne1 =@= Ne, Fa1 == Fa ) -> Quoi = autre_champ
    ;   St1 \== St -> Quoi = statut(St, St1)
    ;   Rs1 \=@= Rs -> Quoi = raisons(Rs, Rs1)
    ;   Su = requete(_, F), Su1 = requete(_, F1), retirer(F, R), normalise(R, Rn), normalise(F1, F1n), Rn == F1n -> fail
    ;   Quoi = suffisante ).

:- begin_tests(dis_index, [condition(index_donne)]).

test(d1_aucune_suffisante_n_exige_meme_et_distincts) :-
    charger_apres,
    findall(N-L-St, ( dis_apres(N, L, l(_, requete(_, F), _, St, _, _)), une_alternative_contradictoire(F),
                      exige_la_contradiction(F) ), Ks),
    length(Ks, K), format(user_error, "test_distinction_noms index : ~d suffisantes exigent meme et distincts d'un meme couple~n", [K]),
    (   K =:= 0 -> true ; findall(E, limit(15, member(E, Ks)), Ex), format(user_error, "  exemples : ~q~n", [Ex]), fail ).
% la règle vaut pour chaque alternative, y compris une branche morte d'une union
test(dis_aucune_alternative_contradictoire) :-
    charger_apres,
    findall(N-L-St, ( dis_apres(N, L, l(_, requete(_, F), _, St, _, _)), une_alternative_contradictoire(F) ), Ks),
    length(Ks, K), format(user_error, "test_distinction_noms index : ~d suffisantes ont une alternative contradictoire~n", [K]),
    (   K =:= 0 -> true ; findall(E, limit(15, member(E, Ks)), Ex), format(user_error, "  exemples : ~q~n", [Ex]), fail ).

:- end_tests(dis_index).

:- begin_tests(dis_index_diff, [condition(index_avant_donne)]).

test(d2_seul_le_retrait_de_distincts_dans_une_classe) :-
    charger_avant, charger_apres,
    findall(Q-K, ecart(Q, K), Es), length(Es, NE),
    aggregate_all(count, ( dis_avant(N, L, A), dis_apres(N, L, B), A \=@= B ), NC),
    format(user_error, "test_distinction_noms index : ~d lignes changees~n", [NC]),
    (   NE =:= 0 -> true ; findall(E, limit(15, member(E, Es)), Ex), format(user_error, "  ~d ecarts interdits : ~q~n", [NE, Ex]), fail ).

:- end_tests(dis_index_diff).
