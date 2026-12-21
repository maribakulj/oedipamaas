/*  Contrôle exhaustif de D2 (lot 1 de la campagne B) : compare deux index de définitions, celui d'AVANT et celui d'APRÈS la correction.

    SPÉCIFICATION. docs/CAMPAGNE_B_LOT1.md (v4), § 1, § 5 (A1 à A5, D-a, D-b), § 6 (D-c, D-d, A3 précisé, D-b précisé et corrigé) et § 7 (mots de Kn séparés sur l'espace et la ponctuation, D-d à la lettre, D-c symétrique,
    A3 : « (Saint) », « San », « Santa » comptent) : les invariants
      I-D2-1  pour toute notation et toute langue, la liste de noms après est incluse dans la liste avant ;
      I-D2-2  la clé du nom de la notation (Kn), quand elle figurait dans la liste avant, y figure après ;
      I-D2-3  aucune liste non vide ne devient vide ; v2 (A2) : par construction, une liste de notation SANS nom entre parenthèses (Kn vide) est inchangée (R-C et R-K
              exigent Kn), donc ne devient jamais vide ;
      I-D2-4  seules les notations de type `individu` (et ce qui hérite de leur liste : `recit`, les sous-notations) sont touchées ;
    et les six lignes du tableau d'exemples. Les attendus viennent de la spécification, jamais des sorties du moteur : ce programme ne charge aucun
    code du moteur (indépendance de l'oracle) ; il lit deux fichiers `definitions_index.pl` (faits definition/3, statut/4, sens/5) et, pour D-c et les retraits
    expliqués (v3, ci-dessous), les données de la base d'APRÈS : `libelles_lus.pl` (premiers segments des libellés) et `iconclass.pl` (mots clés « Nom (St) »).

    UTILISATION
        swipl -g main -t halt outils/base/controle_listes_d2.pl -- AVANT APRES [--max N]
      AVANT, APRES : un fichier definitions_index.pl, ou le dossier d'une base qui le contient (par exemple
      /home/user/donnees/base_main_1912/definitions_index.pl contre /home/user/donnees/campagne_b_1912/lot1/base_lot1/). Sortie : un résumé, puis les violations
      (au plus N exemples par catégorie, 20 par défaut). Code de sortie 0 : aucune violation ; 1 : au moins une ; 2 : erreur d'usage.

    CE QUI EST VÉRIFIÉ, par définition (N, L)
      couverture      mêmes couples (N, L) dans les deux index ;
      type            le type de la définition est le même ;
      squelette       la définition, où chaque liste `nom(Ks)` est remplacée par `nom('*')`, est identique (rien d'autre que les listes ne change). Exception : les
                      contraintes d'une définition de type `scene` (les assertions du lecteur des textes) ne sont pas comparées, car D1b les change ; le
                      nombre de scènes dont les assertions changent est rapporté (informatif) ;
      I-D2-1, I-D2-3  position par position, chaque liste après ⊆ liste avant, et une liste non vide reste non vide ;
      I-D2-2          Kn, calculé ICI à partir du texte de la notation (le texte entre parenthèses : majuscules, sans accents, espaces simples ; la ponctuation reste : « CROWNED MARTYRS, FOUR »), s'il
                      est dans la liste d'avant d'un individu ou d'un récit, est dans la liste d'après (si Kn n'est pas dans la liste d'avant : compté, non vérifié) ;
      A2 (v2)         une notation de type individu ou récit dont le texte n'a pas de nom entre parenthèses (Kn vide) a des listes identiques avant et après ;
      I-D2-4          une liste d'un autre type que `individu` ou `recit` ne change que si elle est celle de la personne héritée : sa liste d'après est celle
                      d'après d'une notation dont le code est un préfixe de la sienne et dont le type est `individu` ou `recit`.
      v4 (§ 7)        les mots de Kn sont pris après séparation sur les espaces ET la ponctuation (virgule, point, parenthèse) ; D-d à la lettre : une forme de Kn n'est pas comptée comme une
                      autre personne (R-K ne s'applique que si les AUTRES têtes sont au moins deux personnes distinctes) ; D-c symétrique : une clé du libellé L2 protégée par D-c vis-à-vis du
                      complément de rang égal protégé de L, et présente dans la liste d'avant de L, reste dans la liste d'après de L (catégorie `D-c_symetrique`, hors R-K) ; A3 : les rôles
                      Saint, San, Santa comptent comme St.
      D-a / D-d (v3)  toute clé de la liste d'avant qui est une forme de Kn au sens de D-a (premier mot : préfixe commun d'au moins 4 lettres couvrant au moins la longueur du plus court
                      moins 2) est dans la liste d'après : R-C la protège (règle 2 étendue par D-a), R-K ne la retire jamais (D-d). Vérifié sur l'index seul, pour tout individu et tout récit.
      D-c (v3)        [données : libelles_lus.pl] pour une notation N, une langue L : si les premiers segments des libellés de L et de l'autre langue L2 ont le même nombre de compléments
                      de relation (règle 1), et que le complément de rang i de L2 est protégé (Kn, mot commun d'au moins 4 lettres, D-a), alors la clé du complément de rang i de L, quand
                      elle est dans la liste d'avant de L, est dans la liste d'après de L. (Lecture sans ambiguïté : la liste de la langue du libellé ; la même clé dans la liste de l'autre
                      langue n'est pas vérifiée : la v3 ne le dit pas.) Le nombre de couples vérifiés et de couples sautés (clé non retrouvée dans la liste d'avant) est rapporté.
      retraits        [données : libelles_lus.pl, iconclass.pl] tout retrait (clé de la liste d'avant absente de la liste d'après) pour un individu ou un récit avec nom de notation est
      expliqués (v3)  expliqué par R-C (la clé est celle d'un complément de relation du premier segment de l'un des deux libellés) ou par R-K (la clé est la tête d'un mot clé dont le rôle est
                      le titre de saint (A3 précisé : St, St., Ste, Ste., Sts, Sts.), dans une langue dont les têtes, hors formes de Kn (D-d), désignent au moins deux personnes, pour une
                      notation qui n'est pas une paire « A & B »). Un retrait que ni R-C ni R-K n'explique est une violation (catégorie `retrait_inexplique`) : c'est ainsi que sont
                      vérifiés A2, A3 (« (order) », « (King) » ne comptent pas), la règle 6 et le caractère de suppression pure.
    Hors verdict (informatif) : les clés retirées qui ont un préfixe commun avec Kn au sens de D-a (§ 5) (elles ne peuvent l'être que par R-K, jamais par R-C : à examiner),
    et les lignes `statut` qui changent et le nombre de lignes `sens` qui changent ; les clés retirées, les clés ajoutées (doit être
    0), les notations touchées ; et les six lignes du tableau d'exemples sur l'index d'après (verdict : une ligne qui n'est pas celle du tableau est une violation).  */
:- module(controle_listes_d2, [ main/0, comparer_index/4, verifier_definition/5, tableau_attendu/3 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- encoding(utf8).

:- dynamic av_def/3, ap_def/3, av_statut/4, ap_statut/4, nb_sens/2.
:- dynamic lab/3, kw_saint/3, compte_dc/2.
:- discontiguous tableau_viol/1.

% --------------------------------------------------------------------------------------------------------------------------------
% Le tableau d'exemples de la spécification (§ 1) : tableau_attendu(Notation, Langue, ListeTriee)
% --------------------------------------------------------------------------------------------------------------------------------
tableau_attendu('11H(JOSEPH)', en, ['JOSEPH', 'JOSEPH DE NAZARETH']).
tableau_attendu('11H(JOSEPH)', fr, ['JOSEPH', 'JOSEPH DE NAZARETH']).
tableau_attendu('11H(JOACHIM)', en, ['JOACHIM']).
tableau_attendu('11H(JOACHIM)', fr, ['JOACHIM']).
tableau_attendu('11H(DENIS)', en, ['DENIS', 'DIONYSIUS']).
tableau_attendu('11H(DENIS)', fr, ['DENIS']).
tableau_attendu('11H(FOURTEEN HOLY HELPERS)', en, ['FOURTEEN HOLY HELPERS']).
tableau_attendu('11H(FOURTEEN HOLY HELPERS)', fr, ['FOURTEEN HOLY HELPERS']).
% « inchangée » : la ligne de la paire est identique dans les deux index (vérifiée à part : paire_inchangee/2)
paire('11H(COSMAS & DAMIAN)').

% --------------------------------------------------------------------------------------------------------------------------------
% Les listes d'une définition
% --------------------------------------------------------------------------------------------------------------------------------

% def(Type, Exige, Compatible, Contraintes, Marques) : les listes nom(Ks) de l'exigence, dans l'ordre, et le squelette
listes_de(def(_, Exige, _, _, _), Ls) :- findall(Ks, sous_nom(Exige, Ks), Ls).
sous_nom(T, Ks) :- compound(T), T = nom(Ks), is_list(Ks).
sous_nom(T, Ks) :- compound(T), \+ T = nom(_), T =.. [_|As], member(A, As), sous_nom(A, Ks).
squelette(def(Ty, Exige, C, Ct, Ms), def(Ty, Exige1, C, Ct, Ms)) :- remplacer(Exige, Exige1).
hors_contraintes(def(Ty, E, C, _, Ms), def(Ty, E, C, '*', Ms)).
remplacer(T, T) :- var(T), !.
remplacer(nom(Ks), nom('*')) :- is_list(Ks), !.
remplacer(T, T1) :- compound(T), !, T =.. [F|As], maplist(remplacer, As, As1), T1 =.. [F|As1].
remplacer(T, T).

% Kn : le texte entre la première parenthèse ouvrante et la première fermante qui la suit (pas de nom : '...', '+...')
nom_de_notation(N, Kn) :-
    sub_atom(N, B, 1, _, '('), !, B1 is B + 1,
    sub_atom(N, E, 1, _, ')'), E > B1, !,
    Lg is E - B1, sub_atom(N, B1, Lg, _, Nom), Nom \== '...', \+ sub_atom(Nom, 0, 1, _, '+'),
    normaliser(Nom, Kn).
normaliser(Nom, Kn) :-
    atom_codes(Nom, Cs0), maplist(sans_accent, Cs0, Cs), atom_codes(Sans, Cs), upcase_atom(Sans, Maj), normalize_space(atom(Kn), Maj).
% le repli des lettres accentuées usuelles (Latin-1 et quelques lettres latines étendues), sans bibliothèque : aucune dépendance au paquet nlp de SWI-Prolog
sans_accent(C, B) :- ( repli(Ls, B0), memberchk(C, Ls) -> B = B0 ; B = C ).
repli(`àáâãäå`, 0'a). repli(`ÀÁÂÃÄÅ`, 0'A). repli(`èéêë`, 0'e). repli(`ÈÉÊË`, 0'E). repli(`ìíîï`, 0'i). repli(`ÌÍÎÏ`, 0'I).
repli(`òóôõöø`, 0'o). repli(`ÒÓÔÕÖØ`, 0'O). repli(`ùúûü`, 0'u). repli(`ÙÚÛÜ`, 0'U). repli(`ýÿ`, 0'y). repli(`Ý`, 0'Y).
repli(`ç`, 0'c). repli(`Ç`, 0'C). repli(`ñ`, 0'n). repli(`Ñ`, 0'N).

% --------------------------------------------------------------------------------------------------------------------------------
% La vérification d'une définition : verifier_definition(+N, +L, +DefAvant, +DefApres, -Violations)
% Les ancêtres (héritage) sont cherchés dans les faits ap_def/3 (l'index d'après).
% --------------------------------------------------------------------------------------------------------------------------------
verifier_definition(N, L, D1, D2, Vs) :-
    D1 = def(T1, _, _, _, _), D2 = def(T2, _, _, _, _),
    (   T1 == T2 -> Vt = [] ; Vt = [v(type, N, L, T1-T2)] ),
    squelette(D1, S1), squelette(D2, S2),
    % les contraintes d'une SCÈNE sont les assertions du lecteur des textes appliqué au libellé : D1b (lot 1, même PR) les change légitimement ; elles ne
    % sont pas comparées pour ce type (compte informatif), mais le sont pour tout autre type
    (   T1 == scene -> hors_contraintes(S1, S1c), hors_contraintes(S2, S2c) ; S1c = S1, S2c = S2 ),
    (   S1c == S2c -> Vq = [] ; Vq = [v(squelette, N, L, S1c-S2c)] ),
    listes_de(D1, L1), listes_de(D2, L2),
    (   length(L1, Lg), length(L2, Lg) -> findall(V, ( nth1(I, L1, A), nth1(I, L2, B), verifier_liste(N, L, T1, I, A, B, V) ), Vl)
    ;   Vl = [v(nombre_de_listes, N, L, L1-L2)] ),
    append([Vt, Vq, Vl], Vs).

verifier_liste(N, L, Type, I, A, B, V) :-
    (   subtract(B, A, Ajoutees), Ajoutees \== [], V = v('I-D2-1', N, L, I-ajoutees(Ajoutees))
    ;   A \== [], B == [], V = v('I-D2-3', N, L, I-avant(A))
    ;   memberchk(Type, [individu, recit]), nom_de_notation(N, Kn), memberchk(Kn, A), \+ memberchk(Kn, B), V = v('I-D2-2', N, L, I-Kn)
    ;   memberchk(Type, [individu, recit]), nom_de_notation(N, Kn), member(K, A), prefixe_da(K, Kn), \+ memberchk(K, B), V = v('D-a_D-d', N, L, I-K)
    ;   memberchk(Type, [individu, recit]), \+ nom_de_notation(N, _), A \== B, V = v('A2_kn_vide', N, L, I-A-B)
    ;   \+ memberchk(Type, [individu, recit]), A \== B, \+ heritee(N, L, B), V = v('I-D2-4', N, L, Type-I-A-B)
    ).

% une liste changée d'un type qui n'est ni individu ni recit est légitime si c'est celle d'après de la personne héritée : une notation dont le code
% est un préfixe du code de N, de type individu ou recit, dont l'une des listes est exactement B
heritee(N, L, B) :-
    ap_def(A, L, DA), A \== N, DA = def(TA, _, _, _, _), memberchk(TA, [individu, recit]),
    sub_atom(N, 0, Lg, _, A), atom_length(A, Lg),
    listes_de(DA, LsA), memberchk(B, LsA), !.

% --------------------------------------------------------------------------------------------------------------------------------
% La comparaison de deux index
% --------------------------------------------------------------------------------------------------------------------------------
lire_index(Fichier, Def, Statut) :-
    retractall(nb_sens(_, _)),
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_termes(S, Def, Statut), close(S)).
lire_termes(S, Def, Statut) :-
    read_term(S, T, [module(controle_listes_d2)]),
    (   T == end_of_file -> true
    ;   enregistrer(T, Def, Statut), lire_termes(S, Def, Statut) ).
enregistrer(definition(N, L, D), Def, _) :- !, G =.. [Def, N, L, D], assertz(G).
enregistrer(statut(N, L, S, R), _, Statut) :- !, G =.. [Statut, N, L, S, R], assertz(G).
enregistrer(sens(_, _, _, _, _), _, _) :- !, ( retract(nb_sens(I, K)) -> K1 is K + 1, assertz(nb_sens(I, K1)) ; assertz(nb_sens(i, 1)) ).
enregistrer(_, _, _).

fichier_index(Chemin, Fichier) :-
    (   exists_directory(Chemin) -> directory_file_path(Chemin, 'definitions_index.pl', Fichier)
    ;   Fichier = Chemin ),
    (   exists_file(Fichier) -> true ; format(user_error, "fichier absent : ~w~n", [Fichier]), halt(2) ).

comparer_index(Avant, Apres, Max, Code) :-
    retractall(av_def(_, _, _)), retractall(ap_def(_, _, _)), retractall(av_statut(_, _, _, _)), retractall(ap_statut(_, _, _, _)),
    fichier_index(Avant, FA), fichier_index(Apres, FP),
    format("AVANT : ~w~nAPRES : ~w~n", [FA, FP]),
    lire_index(FA, av_def, av_statut), ( nb_sens(_, SA) -> true ; SA = 0 ),
    lire_index(FP, ap_def, ap_statut), ( nb_sens(_, SP) -> true ; SP = 0 ),
    aggregate_all(count, av_def(_, _, _), NA), aggregate_all(count, ap_def(_, _, _), NP),
    format("définitions : ~d avant, ~d après ; lignes sens : ~d avant, ~d après~n", [NA, NP, SA, SP]),
    % la couverture
    findall(N-L, ( av_def(N, L, _), \+ ap_def(N, L, _) ), Perdus), findall(N-L, ( ap_def(N, L, _), \+ av_def(N, L, _) ), Nouveaux),
    % les violations par définition
    findall(V, ( av_def(N, L, D1), ap_def(N, L, D2), verifier_definition(N, L, D1, D2, Vs), member(V, Vs) ), Vios0),
    findall(v(couverture, N, L, absente_apres), member(N-L, Perdus), Vc1), findall(v(couverture, N, L, nouvelle), member(N-L, Nouveaux), Vc2),
    % le tableau
    findall(V, tableau_viol(V), Vtab),
    donnees_checks(FP, Vdon),
    append([Vc1, Vc2, Vios0, Vtab, Vdon], Vios),
    statistiques,
    rapport(Vios, Max, Code).

% le tableau d'exemples (verdict)
tableau_viol(v(tableau, N, L, obtenu(Ks)-attendu(E))) :-
    tableau_attendu(N, L, E),
    (   ap_def(N, L, def(_, Ex, _, _, _)), sous_nom(Ex, Ks0) -> sort(Ks0, Ks) ; Ks = absente ),
    Ks \== E.
tableau_viol(v(tableau_paire, N, L, differente)) :-
    paire(N), member(L, [en, fr]),
    (   av_def(N, L, D1), ap_def(N, L, D2), D1 \== D2 -> true ; \+ ( av_def(N, L, _), ap_def(N, L, _) ) ).

% D-a (§ 5) : les exemples de la spécification : si la liste d'avant d'une notation de nom Kn contient K (NERON pour NERO...), celle d'après aussi
% (verdict ; un cas où R-K retire K serait à examiner : il est rapporté comme violation, à expliquer)
da_exemple('NERO', 'NERON').
da_exemple('HOMER', 'HOMERE').
da_exemple('AUGUSTUS', 'AUGUSTE').
da_exemple('FULVIA', 'FULVIE').
tableau_viol(v(d_a, N, L, K-retire)) :-
    da_exemple(Kn, K), av_def(N, L, D1), ap_def(N, L, D2), D1 = def(T, _, _, _, _), memberchk(T, [individu, recit]),
    nom_de_notation(N, Kn), listes_de(D1, [A|_]), memberchk(K, A), listes_de(D2, [B|_]), \+ memberchk(K, B).

% --------------------------------------------------------------------------------------------------------------------------------
% Les vérifications qui exigent les données de la base d'APRÈS : D-c et les retraits expliqués (§ 6). Les premiers segments des libellés sont lus comme le fait
% `conditions(individu, …)` (la spécification y renvoie : « le premier segment du libellé, celui qu'utilise déjà conditions ») : les mots de la partie propre jusqu'au premier « : »,
% coupés à « , », « ; », « and », « or », « et », « ou », « & ». Un nom propre est une suite de mots à initiale capitale, avec les liens of / the / de / du / d' / d’ entre deux
% mots à capitale ; un complément de relation (règle 1, A4) est un nom propre précédé d'un lien de {of, de, du, des, d', d’, von, van, da, di}, éventuellement suivi d'un article
% (the, le, la, les, l', l’), si le mot qui précède le lien n'est pas à capitale.
% --------------------------------------------------------------------------------------------------------------------------------
donnees_checks(FichierApres, Vios) :-
    file_directory_name(FichierApres, Dir),
    directory_file_path(Dir, 'libelles_lus.pl', FL), directory_file_path(Dir, 'iconclass.pl', FI),
    (   exists_file(FL), exists_file(FI)
    ->  retractall(lab(_, _, _)), retractall(kw_saint(_, _, _)), retractall(compte_dc(_, _)),
        charger_libelles(FL), charger_mots_cles(FI),
        aggregate_all(count, lab(_, _, _), NL), aggregate_all(count, kw_saint(_, _, _), NK),
        format("données : ~d premiers segments de libellés, ~d mots clés à titre de saint (en, fr)~n", [NL, NK]),
        findall(V, verifier_donnees(V), Vios),
        forall(member(C, [dc_verifie, dc_saute, dc_non_applicable_nombres_differents, dc_aucun_complement, dc_croise_garde_info, dc_croise_retire_info, libelle_absent, retraits, retraits_expliques_rc, retraits_expliques_rk]),
               ( ( compte_dc(C, K) -> true ; K = 0 ), format("  ~w : ~d~n", [C, K]) ))
    ;   format("D-c et retraits expliqués : NON VÉRIFIÉS (libelles_lus.pl ou iconclass.pl absent de ~w) : le verdict ne couvre pas ces points~n", [Dir]),
        Vios = [v(donnees_absentes, Dir, -, 'D-c et retraits expliqués non vérifiés')]
    ).
compter_dc(C) :- ( retract(compte_dc(C, K)) -> true ; K = 0 ), K1 is K + 1, assertz(compte_dc(C, K1)).

charger_libelles(F) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_libelles(S), close(S)).
lire_libelles(S) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   ( T = partie(N, L, 1, _, _, _, Ph), memberchk(L, [en, fr]), Ph = [phrase(Ms)|_]
        ->  findall(Fm, member(mot(_, Fm, _, _, _, _, _, _, _), Ms), Fs0),
            ( append(Av, [':'|_], Fs0) -> Fs1 = Av ; Fs1 = Fs0 ),
            premier_segment(Fs1, Seg), assertz(lab(N, L, Seg))
        ;   true ),
        lire_libelles(S) ).
premier_segment(Fs, Seg) :- segmenter(Fs, [], [Seg|_]), !.
premier_segment(Fs, Fs).
segmenter([], Acc, [S]) :- reverse(Acc, S).
segmenter([F|Fs], Acc, [S|Ss]) :- downcase_atom(F, W), memberchk(W, [',', ';', and, or, et, ou, '&']), !, reverse(Acc, S), segmenter(Fs, [], Ss).
segmenter([F|Fs], Acc, Ss) :- segmenter(Fs, [F|Acc], Ss).

charger_mots_cles(F) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_mots_cles(S), close(S)).
lire_mots_cles(S) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   ( T = mot_cle(N, L, Mc), memberchk(L, [en, fr]), atom(Mc), mot_cle_saint(Mc, Tete)
        ->  normaliser(Tete, K), ( kw_saint(N, L, K) -> true ; assertz(kw_saint(N, L, K)) )
        ;   true ),
        lire_mots_cles(S) ).
% « Nom (Rôle) » dont le rôle est le titre de saint (A3 précisé : St, St., Ste, Ste., Sts, Sts. ; v4 : + Saint, San, Santa) ; la tête est le texte avant « ( »
mot_cle_saint(Mc, Tete) :-
    sub_atom(Mc, B, _, A, ' ('), sub_atom(Mc, _, 1, 0, ')'), B > 0,
    RLg is A - 1, RLg > 0, sub_atom(Mc, _, RLg, 1, R), memberchk(R, ['St', 'St.', 'Ste', 'Ste.', 'Sts', 'Sts.', 'Saint', 'San', 'Santa']),
    sub_atom(Mc, 0, B, _, Tete0), sub_atom(Tete0, 0, 1, _, Ini), char_type(Ini, upper(_)), Tete = Tete0, !.

% les noms propres du segment et leurs compléments de relation : complements(+Formes, -Cles) (dans l'ordre du segment)
propre_f(F) :- sub_atom(F, 0, 1, _, C), char_type(C, upper(_)).
lien_suite(W) :- memberchk(W, [of, the, de, du, 'd\'', 'd’']).
lien_rc(W) :- memberchk(W, [of, de, du, des, 'd\'', 'd’', von, van, da, di]).
article_a4(W) :- memberchk(W, [the, le, la, les, 'l\'', 'l’']).
dans_une_suite(Avant) :- last(Avant, P), propre_f(P), !.
dans_une_suite(Avant) :- append(_, [P, Li], Avant), propre_f(P), downcase_atom(Li, W), lien_suite(W).
suite_de([M|Ms], [M|S]) :- propre_f(M), !, suite_de(Ms, S).
suite_de([L, M|Ms], [L, M|S]) :- downcase_atom(L, W), lien_suite(W), propre_f(M), !, suite_de(Ms, S).
suite_de(_, []).
complements(Fs, Cs) :-
    findall(K, ( append(Avant, [M|Reste], Fs), propre_f(M), \+ dans_une_suite(Avant),
                 est_complement(Avant),
                 suite_de(Reste, S1), cle_de_nom([M|S1], K) ), Cs).
est_complement(Avant) :-
    (   append(A0, [Li, Art], Avant), downcase_atom(Li, WL), lien_rc(WL), downcase_atom(Art, WA), article_a4(WA), predecesseur_non_propre(A0)
    ;   append(A0, [Li], Avant), downcase_atom(Li, WL), lien_rc(WL), predecesseur_non_propre(A0)
    ), !.
predecesseur_non_propre(A0) :- last(A0, P), \+ propre_f(P).
% la clé d'un nom : les mots hors titres, joints (sans espace après une élision), en majuscules sans accent, sans « ; : , . »
cle_de_nom(Fs0, K) :-
    exclude(titre_f, Fs0, Fs), Fs \== [], joindre_f(Fs, Nom0), normaliser(Nom0, K0),
    atom_codes(K0, Cs0), exclude([C]>>memberchk(C, `;:,.`), Cs0, Cs), atom_codes(K1, Cs), normalize_space(atom(K), K1), K \== ''.
titre_f(F) :- downcase_atom(F, W), memberchk(W, ['st.', st, saint, sainte, ste, 'ste.', 's.']).
joindre_f([F], F) :- !.
joindre_f([F|Fs], W) :- joindre_f(Fs, W1), ( ( sub_atom(F, _, 1, 0, '\'') ; sub_atom(F, _, 1, 0, '’') ) -> atom_concat(F, W1, W) ; atomic_list_concat([F, W1], ' ', W) ).

% la protection de la règle 2, étendue par D-a : K est Kn, ou partage avec lui un mot d'au moins 4 lettres (hors élision), ou est une forme de Kn au sens de D-a
protegee(K, Kn) :- ( K == Kn -> true ; partage_4(K, Kn) -> true ; prefixe_da(K, Kn) ).
partage_4(K, Kn) :-
    mots_de(K, As0), mots_de(Kn, Bs), maplist(sans_elision, As0, As),
    member(X, As), atom_length(X, Lg), Lg >= 4, memberchk(X, Bs), !.
sans_elision(A0, A) :- ( sub_atom(A0, B, 1, _, '\''), B =< 2 -> B1 is B + 1, sub_atom(A0, B1, _, 0, A) ; A = A0 ).
% v3 : atomic_list_concat(Ws, ' ', K) ; v4 (§ 7) : séparation sur les espaces ET la ponctuation (virgule, point, parenthèse)
mots_de(K, Ws) :-
    atom_codes(K, Cs), maplist(sep_espace, Cs, Cs1), atom_codes(A, Cs1), atomic_list_concat(Ws0, ' ', A), exclude(==(''), Ws0, Ws).
sep_espace(C, 0' ) :- memberchk(C, [0',, 0'., 0'(, 0')]), !.
sep_espace(C, C).
personnes_distinctes(Ks) :- member(A, Ks), member(B, Ks), A @< B, \+ partage_4(A, B), !.
autre_langue(en, fr). autre_langue(fr, en).

% les violations : D-c et retraits expliqués, par (notation, langue) de type individu ou récit avec nom de notation
verifier_donnees(V) :-
    ap_def(N, L, DAp), av_def(N, L, DAv), DAp = def(T, _, _, _, _), memberchk(T, [individu, recit]),
    nom_de_notation(N, Kn), listes_de(DAv, [A|_]), listes_de(DAp, [B|_]),
    autre_langue(L, L2),
    (   lab(N, L, SegL), lab(N, L2, SegL2) -> true ; SegL = absent, SegL2 = absent ),
    (   SegL == absent -> compter_dc(libelle_absent), fail ; true ),
    complements(SegL, CL), complements(SegL2, CL2),
    dc_croise(L, Kn, A, B, CL, CL2),
    (   dc_violation(N, L, Kn, A, B, CL, CL2, V)
    ;   dc_symetrique_violation(N, L, Kn, A, B, CL, CL2, V)
    ;   retrait_inexplique(N, L, L2, Kn, A, B, CL, CL2, V) ).

dc_violation(N, L, Kn, A, B, CL, CL2, V) :-
    (   CL == [] -> compter_dc(dc_aucun_complement), fail
    ;   length(CL, Nb), length(CL2, Nb2), Nb =\= Nb2 -> compter_dc(dc_non_applicable_nombres_differents), fail
    ;   true ),
    nth1(I, CL, K), nth1(I, CL2, K2), protegee(K2, Kn), \+ protegee(K, Kn),            % protégé par D-c seulement
    (   memberchk(K, A) -> ( memberchk(K, B) -> compter_dc(dc_verifie), fail ; V = v('D-c', N, L, rang(I)-K-protege_par(K2)) )
    ;   compter_dc(dc_saute), fail ).

% v4 (§ 7, D-c symétrique) : une clé du libellé L2 protégée par D-c seulement (nombres égaux, rang égal protégé dans L), présente dans la liste d'avant de L, reste dans la liste d'après,
% sauf si R-K la retire (une tête de mot clé à titre de saint dans une langue à plusieurs personnes)
dc_symetrique_violation(N, L, Kn, A, B, CL, CL2, v('D-c_symetrique', N, L, rang(I)-K2-protege_par(K))) :-
    CL \== [], length(CL, Nb), length(CL2, Nb),
    nth1(I, CL2, K2), nth1(I, CL, K), protegee(K, Kn), \+ protegee(K2, Kn),
    memberchk(K2, A), \+ memberchk(K2, B), \+ explique_par_rk(N, Kn, K2).
% (v3 : INFORMATIF, la v3 ne disait pas si la forme protégée par D-c l'est aussi dans la liste de l'AUTRE langue ; v4 : vérifié ci-dessus, le comptage informatif est gardé)
% INFORMATIF (la v3 ne dit pas si la forme protégée par D-c l'est aussi dans la liste de l'AUTRE langue) : les clés du libellé L2, protégées par D-c seulement (vis-à-vis de rang égal
% protégé dans L, nombres égaux), lues dans la liste de L : combien sont gardées, combien retirées. Toujours vrai (ne produit pas de violation).
dc_croise(_, Kn, A, B, CL, CL2) :-
    (   CL \== [], length(CL, Nb), length(CL2, Nb)
    ->  forall(( nth1(I, CL2, K2), nth1(I, CL, K), protegee(K, Kn), \+ protegee(K2, Kn), memberchk(K2, A) ),
               ( memberchk(K2, B) -> compter_dc(dc_croise_garde_info) ; compter_dc(dc_croise_retire_info) ))
    ;   true ).

retrait_inexplique(N, L, L2, Kn, A, B, CL, CL2, V) :-
    member(K, A), \+ memberchk(K, B),
    compter_dc(retraits),
    (   ( memberchk(K, CL) ; memberchk(K, CL2) )
    ->  (   protegee(K, Kn), \+ explique_par_rk(N, Kn, K)           % v4 : règle 2 (mot commun d'au moins 4 lettres après séparation sur la ponctuation, D-a) : une clé protégée n'est pas retirée par R-C
        ->  V = v(rc_cle_protegee_retiree, N, L, K-kn(Kn))
        ;   compter_dc(retraits_expliques_rc), fail )
    ;   explique_par_rk(N, Kn, K) -> compter_dc(retraits_expliques_rk), fail
    ;   V = v(retrait_inexplique, N, L, K-complements(CL, CL2)-langue_autre(L2)) ).
explique_par_rk(N, Kn, K) :-
    \+ sub_atom(Kn, _, _, _, ' & '),
    member(Lk, [en, fr]), findall(Kh, kw_saint(N, Lk, Kh), Hs0), sort(Hs0, Hs),
    % D-d (v4, à la lettre) : une forme de Kn n'est jamais retirée et n'est pas comptée comme une autre personne : R-K décide sur les AUTRES têtes (v3 : la forme comptée : lecture large)
    \+ prefixe_da(K, Kn), exclude({Kn}/[H]>>prefixe_da(H, Kn), Hs, Autres), personnes_distinctes(Autres), memberchk(K, Hs), !.

% les statistiques informatives
statistiques :-
    findall(K, ( av_def(N, L, D1), ap_def(N, L, D2), listes_de(D1, L1), listes_de(D2, L2), length(L1, Lg), length(L2, Lg),
                 nth1(I, L1, A), nth1(I, L2, B), K = N-L-I-A-B, A \== B ), Chang),
    length(Chang, NC),
    findall(N, member(N-_-_-_-_, Chang), Ns0), sort(Ns0, Ns), length(Ns, NN),
    aggregate_all(sum(R), ( member(_-_-_-A-B, Chang), subtract(A, B, Rs), length(Rs, R) ), Retirees),
    aggregate_all(sum(R), ( member(_-_-_-A-B, Chang), subtract(B, A, Rs), length(Rs, R) ), Ajoutees),
    aggregate_all(count, ( member(_-_-_-A-B, Chang), A \== [], B \== [], length(A, LA), LA > 1, length(B, 1) ), Vers1),
    findall(T, ( member(N-L-_-_-_, Chang), av_def(N, L, def(T, _, _, _, _)) ), Ts), msort(Ts, TsS), compte(TsS, ParType),
    format("listes changées : ~d, notations touchées : ~d, clés retirées : ~d, clés ajoutées : ~d (doit être 0)~n", [NC, NN, Retirees, Ajoutees]),
    format("listes passées à une seule clé : ~d~n", [Vers1]),
    findall(N-K, ( member(N-_-_-A-B, Chang), nom_de_notation(N, Kn), subtract(A, B, Rs), member(K, Rs), prefixe_da(K, Kn), K \== Kn ), Das),
    sort(Das, DasS), length(DasS, NDa), debut(8, DasS, Pre),
    format("clés retirées qui ont un préfixe D-a avec Kn : ~d [v3 : doit être 0 (D-a pour R-C, D-d pour R-K) ; vérifié comme violation `D-a_D-d` ; exemples ~q]~n", [NDa, Pre]),
    format("listes changées par type : ~w~n", [ParType]),
    aggregate_all(count, ( av_def(N, L, def(scene, _, _, C1, _)), ap_def(N, L, def(scene, _, _, C2, _)), C1 \== C2 ), CSc),
    format("définitions de scène dont les assertions changent : ~d [informatif : effet de D1b sur la lecture des libellés]~n", [CSc]),
    aggregate_all(count, ( av_statut(N, L, S1, _), ap_statut(N, L, S2, _), S1 \== S2 ), CS),
    aggregate_all(count, ( av_statut(N, L, _, R1), ap_statut(N, L, _, R2), R1 \== R2 ), CR),
    format("lignes statut qui changent : ~d (statut), ~d (raisons) [informatif]~n", [CS, CR]),
    aggregate_all(count, ( av_def(N, L, D1), ap_def(N, L, D2), D1 = def(Ty, _, _, _, _), memberchk(Ty, [individu, recit]),
                           nom_de_notation(N, Kn), listes_de(D1, [A|_]), \+ memberchk(Kn, A), listes_de(D2, _) ), KnAbsent),
    format("individus/récits dont Kn (calculé) n'est pas dans la liste d'avant : ~d (I-D2-2 non vérifiable sur eux)~n", [KnAbsent]).
% D-a (§ 5) : premiers mots à préfixe commun d'au moins 4 lettres couvrant au moins (longueur du plus court - 2)
prefixe_da(K, Kn) :-
    mots_de(K, [A|_]), mots_de(Kn, [B|_]),
    atom_codes(A, As), atom_codes(B, Bs), prefixe_long(As, Bs, P), P >= 4,
    atom_length(A, LA), atom_length(B, LB), Min is min(LA, LB), P >= Min - 2.
prefixe_long([X|Xs], [X|Ys], P) :- !, prefixe_long(Xs, Ys, P0), P is P0 + 1.
prefixe_long(_, _, 0).
% les Max premiers éléments (ou tous s'il y en a moins)
debut(Max, L, Pre) :- length(Pre0, Max), ( append(Pre0, _, L) -> Pre = Pre0 ; Pre = L ).
compte([], []).
compte([T|Ts], [T-K|R]) :- include(==(T), [T|Ts], Eq), length(Eq, K), exclude(==(T), Ts, Reste), compte(Reste, R).

rapport(Vios, Max, Code) :-
    length(Vios, NV),
    findall(C, member(v(C, _, _, _), Vios), Cs0), msort(Cs0, Cs), compte(Cs, ParCat),
    format("~nVIOLATIONS : ~d ~w~n", [NV, ParCat]),
    forall(member(C-_, ParCat),
           (   findall(V, member(V, Vios), Tous), include({C}/[v(C1, _, _, _)]>>(C1 == C), Tous, DeC), length(DeC, ND),
               debut(Max, DeC, Pre),
               format("~n[~w] ~d violation(s), exemples :~n", [C, ND]),
               forall(member(V, Pre), format("  ~q~n", [V])) )),
    ( NV =:= 0 -> Code = 0, format("~nVERDICT : aucune violation~n") ; Code = 1, format("~nVERDICT : ~d violation(s)~n", [NV]) ).

main :-
    current_prolog_flag(argv, Argv0),
    (   append(_, ['--'|A], Argv0) -> Argv = A ; Argv = Argv0 ),
    (   Argv = [Avant, Apres|Opts] -> true ; format(user_error, "usage : swipl -g main -t halt controle_listes_d2.pl -- AVANT APRES [--max N]~n", []), halt(2) ),
    (   Opts = ['--max', M|_], atom_number(M, Max) -> true ; Max = 20 ),
    comparer_index(Avant, Apres, Max, Code),
    halt(Code).
