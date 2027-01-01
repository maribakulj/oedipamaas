/*  TESTS DE SPÉCIFICATION de DEG : le degré d'un adjectif ou d'un adverbe (FCR v0.9).

    SPÉCIFICATION. SPEC_COMPLEMENT_NON_REPRESENTE.md, section « v0.9 (01/01) », SHA-256 de la version lue :
    9981de7d8686c3f39226a9767b40869234b43662a1036e3301ec696201d3eaa5 (/home/user/donnees/etudes/fidelite_complements_3012/), avec, pour ce
    qu'elle ne change pas, les sections v0.2 à v0.8.1 du même fichier.

      DEG  une occurrence ADJ ou ADV avec Degree=Cmp ou Degree=Sup, dont la forme (en minuscules) diffère du lemme, n'est représentée que
           par un atome qui porte sa FORME : un nom propre (`nom`), ou un terme dont un des mots est cette forme (composé du lexique, ou la
           forme elle-même). Portée par son seul lemme, elle est dans le reste, donc nommée par complement_non_represente.
      Les dispenses par la fonction et par la position ne changent pas. Une forme égale au lemme (« further », « most ») n'est pas concernée.
      Aucune liste de mots. Détecteur seul : aucune suffisante ni nécessaire ne change ; I1 (retrait pur) vaut.
      Attendus réels : 73A237, 31A2243, 31A2253, 25F7 en : partielle, comparatif nommé ; 98C(AGRIPPINA THE YOUNGER), 11H(JAMES THE LESS)
      et 49B3 en : inchangés. Critères : I1 à 0 écart sur les index ; les seules lignes changées portent une occurrence DEG ; aucune ligne
      ne gagne compilee.

    ATTENDUS. Établis d'après la spécification, sur des analyses et des atomes écrits à la main ; jamais d'après les sorties du code testé.
    Le code n'a été lu que pour ses noms, ses signatures et ses formats (mot/9, compilation/8, atomes de la suffisante, lignes écrites).
    Une variable e_P_I ou v_P_I portée par le mot lui-même ne suffit pas : la règle dit « que par un atome qui porte sa FORME ».

    CE QUE LE FICHIER NE DÉCIDE PAS (spécification muette ou à préciser ; aucun attendu) :
      - membre DEG d'une unité (fixed, flat) dont la tête, non dispensée, est représentée : « représentée par sa tête » (v0.3) contre
        « représentée que par sa forme » (v0.9) ;
      - mot DEG en `case` (« nearer the fire ») : le nom d'une relation porte-t-il la forme ? ;
      - terme qui contient la forme mais que la phrase n'épelle pas ; forme soudée ou à trait d'union (« upper-class ») ;
      - lemme écrit avec une majuscule par l'analyseur (la règle ne met en minuscules que la forme) ;
      - portée de la D5 (définitions) au-delà d'un cas simple.

    MONTAGE. Sans OEDIPAMAAS_BASE, la morphologie (WordNet) est remplacée par une doublure déclarée : wordnet:s/6 et wordnet:exc/3 vides,
    aucun lemme autre que la forme (les montages écrivent leurs lemmes). Avec OEDIPAMAAS_BASE, la vraie morphologie de la base est chargée.
    Les groupes deg_reel (et deg_index) demandent la base (et deux index) : sautés et annoncés sinon.

    ENVIRONNEMENT
      OEDIPAMAAS_BASE               base compilée, libellés lus par Stanza (base_ref_3112t ou suivante) ; donnée et incomplète : échec.
      OEDIPAMAAS_INDEX_AVANT_DEG    requetes_index.pl produit par le même code sans DEG, sur la même base
      OEDIPAMAAS_INDEX_APRES_DEG    requetes_index.pl produit avec DEG ; les deux absents : deg_index est SAUTÉ ; un seul : échec.
      OEDIPAMAAS_GRAINE             graine variable des générateurs (défaut : horloge) ; la graine fixée est 20270101. Les graines sont
                                    écrites sur la sortie d'erreur.
    UN TEST QUI ÉCHOUE est un résultat : il ne s'affaiblit pas (rôle : ingénieur de tests).  */
:- encoding(utf8).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/fidelite', []).
:- use_module('../../oedipamaas/socle/bilan_mots', []).
:- use_module('../../oedipamaas/socle/sujets', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(aggregate)).
:- use_module(library(assoc)).
:- use_module(library(prolog_wrap)).

:- dynamic libelles_lus:partie/7.
:- dynamic deg_base_chargee/0, deg_corpus_charge/0, deg_doublure/1, deg_avant/3, deg_apres/3, deg_index_lus/0.

% ================================================================================================================================
% La morphologie : la base si elle est donnée, sinon une doublure déclarée
% ================================================================================================================================

deg_base(B) :- getenv('OEDIPAMAAS_BASE', B), B \== ''.
base_donnee :- deg_base(_).
index_donnes :-
    base_donnee,
    ( getenv('OEDIPAMAAS_INDEX_AVANT_DEG', A), A \== '' -> true ; getenv('OEDIPAMAAS_INDEX_APRES_DEG', P), P \== '' ).

:- initialization(annoncer).
annoncer :-
    (   base_donnee -> true
    ;   format(user_error, "test_fcr_degre : groupe deg_reel SAUTE : OEDIPAMAAS_BASE absente (attendus reels 73A237, 31A2243, 31A2253, 25F7, 98C, 11H, 49B3 non mesures)~n", [])
    ),
    (   index_donnes -> true
    ;   format(user_error, "test_fcr_degre : groupe deg_index SAUTE : OEDIPAMAAS_INDEX_AVANT_DEG et OEDIPAMAAS_INDEX_APRES_DEG absents (I1 sur l'index entier non mesure)~n", [])
    ).

charger_la_base :-
    (   deg_base_chargee -> true
    ;   deg_base(B),
        oedipamaas:charger_base(B),
        directory_file_path(B, 'ressources.qlf', R), load_files(R, []),
        assertz(deg_base_chargee)
    ).

morphologie_en_place :-
    (   base_donnee
    ->  charger_la_base
    ;   dynamic([wordnet:s/6, wordnet:exc/3]),
        wrap_predicate(sujets:morphologie_exigee, degm, _, true),
        assertz(morphologie:lemmes(_, _, []), R1),
        assertz((morphologie:tous_lemmes(W, Ws) :- Ws = [W]), R2),
        assertz(deg_doublure(R1)), assertz(deg_doublure(R2))
    ).
morphologie_retiree :-
    ignore(unwrap_predicate(sujets:morphologie_exigee/0, degm)),
    forall(retract(deg_doublure(R)), erase(R)).

% ================================================================================================================================
% Les analyses écrites à la main : w(Forme, Lemme, Upos, Traits, Tete, Dep), les positions de caractères sont calculées
% ================================================================================================================================

mots_lus(Ws, Net, Ms) :- mots_lus(Ws, 1, 0, Fs, Ms), atomic_list_concat(Fs, Net).
mots_lus([], _, _, [], []).
mots_lus([w(F, Lm, U, Tr, H, Dp)|Ws], I, Prec, [Txt|Fs], [mot(I, F, Lm, U, Tr, H, Dp, Deb, Fin)|Ms]) :-
    (   I == 1 -> Deb = 0, Txt = F ; Deb is Prec + 1, atom_concat(' ', F, Txt) ),
    atom_length(F, Len), Fin is Deb + Len, I1 is I + 1,
    mots_lus(Ws, I1, Fin, Fs, Ms).

phrases_de(Ws, [phrase(Ms)]) :- mots_lus(Ws, _, Ms).

reste(L, Type, Ws, Atomes, Restes) :-
    phrases_de(Ws, Ph),
    bilan_mots:reste_non_represente(L, Type, Ph, Atomes, Ms),
    maplist([M, A]>>( atom(M) -> A = M ; atom_string(A, M) ), Ms, Restes).

verifier_reste(Cas, L, Type, Ws, Atomes, Attendu) :-
    (   reste(L, Type, Ws, Atomes, Obtenu) -> true ; Obtenu = echec_du_bilan ),
    (   Obtenu == Attendu -> true
    ;   findall(F, member(w(F, _, _, _, _, _), Ws), Fs), atomic_list_concat(Fs, ' ', Texte),
        format(user_error, "~n  ~w, « ~w » : reste attendu ~q, obtenu ~q~n    atomes : ~q~n", [Cas, Texte, Attendu, Obtenu, Atomes]),
        fail
    ).

n(Lm, H, Dep, w(Lm, Lm, 'NOUN', ['Number'='Sing'], H, Dep)).
vb(Lm, H, Dep, w(Lm, Lm, 'VERB', [], H, Dep)).
art(F, H, w(F, F, 'DET', ['PronType'='Art'], H, det)).
ponct(F, H, w(F, F, 'PUNCT', [], H, punct)).
adj(F, Lm, Deg, H, Dep, w(F, Lm, 'ADJ', ['Degree'=Deg], H, Dep)).
adv(F, Lm, Deg, H, Dep, w(F, Lm, 'ADV', ['Degree'=Deg], H, Dep)).

% « ADJ NOUN » : l'adjectif (1) modifie le nom (2), racine ; et « man running ADV » : l'adverbe (3) modifie le verbe (2)
gn(F, Lm, Deg, Nom, [A, N]) :- adj(F, Lm, Deg, 2, amod, A), n(Nom, 0, root, N).
gv(F, Lm, Deg, [N, V, A]) :- n(man, 0, root, N), vb(run, 1, acl, V), adv(F, Lm, Deg, 2, advmod, A).
a_gn(Nom, X, [type(v(e_1_2), Nom), propriete(v(e_1_2), X)]).
a_gv(X, [type(v(e_1_1), man), evenement(v(v_1_2), run), propriete(v(v_1_2), X)]).

% ================================================================================================================================
% Portées par le seul lemme : NOMMÉES
% ================================================================================================================================

lemme_seul(cmp_adj, en, Ws, As, [later]) :- gn(later, late, 'Cmp', life, Ws), a_gn(life, late, As).
lemme_seul(cmp_adj_bras, en, Ws, As, [lower]) :- gn(lower, low, 'Cmp', arm, Ws), a_gn(arm, low, As).
lemme_seul(sup_adj, en, Ws, As, [highest]) :- gn(highest, high, 'Sup', tower, Ws), a_gn(tower, high, As).
lemme_seul(cmp_adv, en, Ws, As, [faster]) :- gv(faster, fast, 'Cmp', Ws), a_gv(fast, As).
lemme_seul(sup_adv, en, Ws, As, [fastest]) :- gv(fastest, fast, 'Sup', Ws), a_gv(fast, As).
% formes irrégulières : aucune liste de mots, la règle ne compare que la forme et le lemme
lemme_seul(irregulier_adj, en, Ws, As, [better]) :- gn(better, good, 'Cmp', horse, Ws), a_gn(horse, good, As).
lemme_seul(irregulier_adv, en, Ws, As, [best]) :- gv(best, well, 'Sup', Ws), a_gv(well, As).
% attribut d'une copule : « man is taller »
lemme_seul(attribut, en, [N, w(is, be, 'AUX', [], 3, cop), A], [type(v(e_1_1), man), propriete(v(e_1_1), tall)], [taller]) :-
    n(man, 3, nsubj, N), adj(taller, tall, 'Cmp', 0, root, A).
% le mot porte la variable de l'entité, mais l'atome ne porte que le lemme : la variable n'est pas la forme
lemme_seul(variable_propre, en, [D, A], [type(v(e_1_2), young)], [younger]) :-
    art(the, 2, D), adj(younger, young, 'Cmp', 0, root, A).
% un composé qui porte le LEMME, pas la forme (« low relief » pour « lower relief »)
lemme_seul(compose_du_lemme, en, Ws, [type(v(e_1_2), 'low relief')], [lower]) :- gn(lower, low, 'Cmp', relief, Ws).
% un nom propre qui porte le lemme, pas la forme
lemme_seul(nom_du_lemme, en, Ws, [type(v(e_1_2), angel), nom(v(e_1_2), ['LOW ANGEL'])], [lower]) :- gn(lower, low, 'Cmp', angel, Ws).
% français : la règle est la même pour les deux langues et les deux analyseurs (I4)
lemme_seul(fr_cmp, fr, [D, A, N], [type(v(e_1_3), ami), propriete(v(e_1_3), bon)], [meilleur]) :-
    art(le, 3, D), adj(meilleur, bon, 'Cmp', 3, amod, A), n(ami, 0, root, N).
lemme_seul(fr_feminin_sup, fr, [D, A, N], [type(v(e_1_3), amie), propriete(v(e_1_3), bon)], ['meilleure']) :-
    art(la, 3, D), adj('meilleure', bon, 'Sup', 3, amod, A), n(amie, 0, root, N).

:- begin_tests(deg_lemme_seul, [setup(morphologie_en_place), cleanup(morphologie_retiree)]).

test(nomme, [forall(lemme_seul(Cas, L, Ws, As, Att))]) :- verifier_reste(Cas, L, genre, Ws, As, Att).
% garde : ni la forme ni le lemme ne sont portés : nommé, comme avant la v0.9
test(garde_aucun_atome) :-
    gn(lower, low, 'Cmp', arm, Ws), verifier_reste(aucun_atome, en, genre, Ws, [type(v(e_1_2), arm)], [lower]).

:- end_tests(deg_lemme_seul).

% ================================================================================================================================
% Portées par leur forme : NON nommées
% ================================================================================================================================

portee(cmp_adj, en, Ws, As) :- gn(later, late, 'Cmp', life, Ws), a_gn(life, later, As).
portee(sup_adj, en, Ws, As) :- gn(highest, high, 'Sup', tower, Ws), a_gn(tower, highest, As).
portee(cmp_adv, en, Ws, As) :- gv(faster, fast, 'Cmp', Ws), a_gv(faster, As).
portee(sup_adv, en, Ws, As) :- gv(fastest, fast, 'Sup', Ws), a_gv(fastest, As).
portee(irregulier, en, Ws, As) :- gn(better, good, 'Cmp', horse, Ws), a_gn(horse, better, As).
% la forme elle-même comme terme (type)
portee(type_forme, en, [D, A], [type(v(e_1_2), younger)]) :- art(the, 2, D), adj(younger, young, 'Cmp', 0, root, A).
% un composé qui contient la forme (« lower berth »)
portee(compose, en, Ws, [type(v(e_1_2), 'lower berth')]) :- gn(lower, low, 'Cmp', berth, Ws).
% un nom propre qui porte la forme
portee(nom_propre, en, [G, D, A],
       [nom(v(e_1_1), ['AGRIPPINA THE YOUNGER'])]) :-
    G = w('Agrippina', 'Agrippina', 'PROPN', [], 0, root), art(the, 3, D), adj('Younger', young, 'Cmp', 1, appos, A).
portee(nom_sur_groupe, en, Ws, [type(v(e_1_2), angel), nom(v(e_1_2), ['LOWER ANGEL'])]) :- gn(lower, low, 'Cmp', angel, Ws).
portee(fr, fr, [D, A, N], [type(v(e_1_3), ami), propriete(v(e_1_3), meilleur)]) :-
    art(le, 3, D), adj(meilleur, bon, 'Cmp', 3, amod, A), n(ami, 0, root, N).
% la comparaison se fait en minuscules : la forme à majuscule est portée par l'atome en minuscules
portee(majuscule_initiale, en, Ws, As) :- gn('Lower', low, 'Cmp', arm, Ws), a_gn(arm, lower, As).

:- begin_tests(deg_portee, [setup(morphologie_en_place), cleanup(morphologie_retiree)]).

test(non_nomme, [forall(portee(Cas, L, Ws, As))]) :- verifier_reste(Cas, L, genre, Ws, As, []).

:- end_tests(deg_portee).

% ================================================================================================================================
% Forme égale au lemme ; majuscule initiale ; Degree=Pos et traits absents ; autres étiquettes
% ================================================================================================================================

% hors_regle(Cas, Langue, Mots, Atomes, Attendu) : la règle DEG ne s'applique pas
hors_regle(further, en, Ws, As, []) :- gn(further, further, 'Cmp', education, Ws), a_gn(education, further, As).
hors_regle(further_majuscule, en, Ws, As, []) :- gn('Further', further, 'Cmp', education, Ws), a_gn(education, further, As).
hors_regle(most, en, Ws, As, []) :- gv(most, most, 'Sup', Ws), a_gv(most, As).
hors_regle(less_majuscule, en, Ws, As, []) :- gn('Less', less, 'Cmp', james, Ws), a_gn(james, less, As).
% garde : forme égale au lemme mais non portée : nommée, comme avant
hors_regle(further_non_porte, en, Ws, [type(v(e_1_2), education)], [further]) :- gn(further, further, 'Cmp', education, Ws).
% Degree=Pos, forme différente du lemme
hors_regle(pos_pluriel, fr, [D, A, N], [type(v(e_1_3), chiens), propriete(v(e_1_3), grand)], []) :-
    art(les, 3, D), adj(grands, grand, 'Pos', 3, amod, A), n(chiens, 0, root, N).
hors_regle(pos_feminin, fr, [D, N, A], [type(v(e_1_2), femme), propriete(v(e_1_2), grand)], []) :-
    art(la, 2, D), n(femme, 0, root, N), adj(grande, grand, 'Pos', 2, amod, A).
hors_regle(pos_anglais, en, Ws, As, []) :- gn(lower, low, 'Pos', arm, Ws), a_gn(arm, low, As).
% aucun trait Degree
hors_regle(sans_trait, en, [w(lower, low, 'ADJ', [], 2, amod), N], As, []) :- n(arm, 0, root, N), a_gn(arm, low, As).
% la règle ne vise que ADJ et ADV : un déterminant porté par son lemme reste porté
hors_regle(determinant, en, [w(fewer, few, 'DET', ['Degree'='Cmp'], 2, det), N], [type(v(e_1_2), dogs), propriete(v(e_1_2), few)], []) :-
    n(dogs, 0, root, N).

% majuscule initiale (ou tout en capitales) d'un comparatif porté par le seul lemme
majuscule(initiale_cmp, Ws, As, ['Lower']) :- gn('Lower', low, 'Cmp', arm, Ws), a_gn(arm, low, As).
majuscule(initiale_sup, Ws, As, ['Highest']) :- gn('Highest', high, 'Sup', tower, Ws), a_gn(tower, high, As).
majuscule(capitales, Ws, As, ['LOWER']) :- gn('LOWER', low, 'Cmp', arm, Ws), a_gn(arm, low, As).

:- begin_tests(deg_hors_regle, [setup(morphologie_en_place), cleanup(morphologie_retiree)]).

test(inchange, [forall(hors_regle(Cas, L, Ws, As, Att))]) :- verifier_reste(Cas, L, genre, Ws, As, Att).
test(majuscule_nommee_telle_quelle, [forall(majuscule(Cas, Ws, As, Att))]) :- verifier_reste(Cas, en, genre, Ws, As, Att).
% français « plus grand » : « plus » (forme = lemme) n'est pas concerné ; nommé avant comme après, « grand » porté
test(fr_plus_grand) :-
    art(le, 4, D), n(chien, 0, root, N),
    verifier_reste(plus_grand, fr, genre, [D, w(plus, plus, 'ADV', ['Degree'='Cmp'], 3, advmod), w(grand, grand, 'ADJ', [], 4, amod), N],
                   [type(v(e_1_4), chien), propriete(v(e_1_4), grand)], [plus]).

:- end_tests(deg_hors_regle).

% ================================================================================================================================
% Les dispenses par la fonction et par la position ne changent pas ; les occurrences et les unités
% ================================================================================================================================

% dispense(Cas, Type, Mots, Atomes, Attendu)
% par la fonction : un coordonnant (cc) reste dispensé, même au comparatif
dispense(fonction_cc, genre, [N, w(sooner, soon, 'ADV', ['Degree'='Cmp'], 3, cc), D],
         [type(v(e_1_1), man), type(v(e_1_3), dog)], []) :-
    n(man, 0, root, N), n(dog, 1, conj, D).
% par la position : contexte avant « : » d'une classe
dispense(position_contexte, classe, [A, N, P, M], [type(v(e_1_4), man)], []) :-
    adj(lower, low, 'Cmp', 2, amod, A), n(animal, 0, root, N), ponct(':', 4, P), n(man, 2, appos, M).
% par la position : exemple introduit par « e.g. »
dispense(position_exemple, genre, [M, P, E, A, D], [type(v(e_1_1), man)], []) :-
    n(man, 0, root, M), ponct(',', 3, P), E = w('e.g.', 'e.g.', 'X', [], 1, appos), adj(lower, low, 'Cmp', 5, amod, A),
    n(dog, 3, appos, D).
% négatif de la position : hors d'une classe, ce qui précède « : » n'est pas dispensé ; le comparatif porté par le lemme est nommé
dispense(hors_classe, genre, [A, N, P, M], [type(v(e_1_2), animal), propriete(v(e_1_2), low), type(v(e_1_4), man)], [lower]) :-
    adj(lower, low, 'Cmp', 2, amod, A), n(animal, 0, root, N), ponct(':', 4, P), n(man, 2, appos, M).
% M1 (v0.8) : membre plein d'une unité sous une tête dispensée : couvert par sa forme, sinon nommé
dispense(membre_sous_cc_lemme, genre,
         [N, w(as, as, 'ADV', [], 5, cc), w(better, well, 'ADV', ['Degree'='Cmp'], 2, fixed), w(as, as, 'ADP', [], 2, fixed), D],
         [type(v(e_1_1), man), type(v(e_1_5), dog), propriete(v(e_1_5), well)], [better]) :-
    n(man, 0, root, N), n(dog, 1, conj, D).
dispense(membre_sous_cc_forme, genre,
         [N, w(as, as, 'ADV', [], 5, cc), w(better, well, 'ADV', ['Degree'='Cmp'], 2, fixed), w(as, as, 'ADP', [], 2, fixed), D],
         [type(v(e_1_1), man), type(v(e_1_5), dog), propriete(v(e_1_5), better)], []) :-
    n(man, 0, root, N), n(dog, 1, conj, D).
% unité dont la tête est DEG portée par le seul lemme : la tête est dans le reste, ses membres aussi (v0.3)
dispense(unite_a_tete_deg, genre, [N, V, A, w(on, on, 'ADV', [], 3, fixed)],
         [type(v(e_1_1), man), evenement(v(v_1_2), sit), propriete(v(v_1_2), late)], [later, on]) :-
    n(man, 0, root, N), vb(sit, 1, acl, V), adv(later, late, 'Cmp', 2, advmod, A).

% deux occurrences (v0.4) : la forme portée par l'une ne couvre pas l'autre ; la capitale dit laquelle est nommée
occurrences(seconde_par_le_lemme, [type(v(e_1_2), arm), propriete(v(e_1_2), lower), type(v(e_1_4), leg), propriete(v(e_1_4), low)], [lower]).
occurrences(premiere_par_le_lemme, [type(v(e_1_2), arm), propriete(v(e_1_2), low), type(v(e_1_4), leg), propriete(v(e_1_4), lower)], ['Lower']).
occurrences(aucune_par_la_forme, [type(v(e_1_2), arm), propriete(v(e_1_2), low), type(v(e_1_4), leg), propriete(v(e_1_4), low)],
            ['Lower', lower]).
occurrences(les_deux_par_la_forme, [type(v(e_1_2), arm), propriete(v(e_1_2), lower), type(v(e_1_4), leg), propriete(v(e_1_4), lower)], []).

:- begin_tests(deg_dispenses_et_occurrences, [setup(morphologie_en_place), cleanup(morphologie_retiree)]).

test(fonction_et_position, [forall(dispense(Cas, T, Ws, As, Att))]) :- verifier_reste(Cas, en, T, Ws, As, Att).
test(deux_occurrences, [forall(occurrences(Cas, As, Att))]) :-
    adj('Lower', low, 'Cmp', 2, amod, A1), n(arm, 0, root, N1), adj(lower, low, 'Cmp', 4, amod, A2), n(leg, 2, conj, N2),
    verifier_reste(Cas, en, genre, [A1, N1, A2, N2], As, Att).
% un atome sans occurrence (nom hérité, v0.4) ne porte pas la forme
test(nom_sans_occurrence) :-
    gn('Younger', young, 'Cmp', king, Ws),
    verifier_reste(nom_herite, en, genre, Ws, [type(v(e_1_2), king), nom(v(personne), ['THE YOUNGER'])], ['Younger']).

:- end_tests(deg_dispenses_et_occurrences).

% ================================================================================================================================
% Détecteur seul : corriger_complements/2 (requêtes) et D5 (définitions)
% ================================================================================================================================

% la ligne F9DEG : « later life », suffisante à lemme ou à forme ; la nécessaire est un témoin qui ne doit pas changer
ligne_deg(X, Type, St0, Rs0, compilation('F9DEG', en, Type, S, Ne, St0, Rs0, Type-union)) :-
    ( St0 == invalide -> S = aucune, Ne = aucune
    ; S = requete('F9DEG', et([type(v(e_1_2), life), propriete(v(e_1_2), X)])), Ne = requete('F9DEG', type(v(e_1_2), life)) ).

corriger(C0, C) :-
    gn(later, late, 'Cmp', life, Ws), mots_lus(Ws, Net, Ms),
    setup_call_cleanup(
        assertz(libelles_lus:partie('F9DEG', en, 1, propre, Net, [], [phrase(Ms)]), Ref),
        ( fidelite:corriger_complements([C0], [C]) -> true ; C = echec ),
        erase(Ref)).

% retrait(Cas, Atome, Type, St0, Rs0, St, Rs)
retrait(compilee_par_le_lemme, late, classe, compilee, [], partielle, [complement_non_represente([later])]).
retrait(partielle_par_le_lemme, late, classe, partielle, [divergence_des_langues], partielle,
        [divergence_des_langues, complement_non_represente([later])]).
retrait(compilee_note_recuperee, late, classe, compilee, [recuperee(autre)], partielle, [complement_non_represente([later])]).
retrait(compilee_par_la_forme, later, classe, compilee, [], compilee, []).
retrait(partielle_par_la_forme, later, classe, partielle, [divergence_des_langues], partielle, [divergence_des_langues]).
retrait(non_prise_en_charge, late, classe, non_prise_en_charge, [reference_textuelle], non_prise_en_charge, [reference_textuelle]).
retrait(invalide, late, classe, invalide, [echec], invalide, [echec]).
retrait(gabarit_hors_champ, late, gabarit, compilee, [], compilee, []).

attendu_compile(C0, St, Rs, compilation(N, L, T, S, Ne, St, Rs, F)) :- C0 = compilation(N, L, T, S, Ne, _, _, F).

:- begin_tests(deg_retrait_pur, [setup(morphologie_en_place), cleanup(morphologie_retiree)]).

test(corriger_complements, [forall(retrait(Cas, X, T, St0, Rs0, St, Rs))]) :-
    ligne_deg(X, T, St0, Rs0, C0), attendu_compile(C0, St, Rs, Attendu),
    corriger(C0, C),
    (   C =@= Attendu -> true
    ;   format(user_error, "~n  retrait pur ~w :~n    attendu ~q~n    obtenu  ~q~n", [Cas, Attendu, C]), fail ).

:- end_tests(deg_retrait_pur).

examiner_definition(X, St0, R) :-
    gn(later, late, 'Cmp', life, Ws), mots_lus(Ws, Net, Ms),
    ligne_deg(X, classe, compilee, [], C),
    setup_call_cleanup(
        ( assertz(libelles_lus:partie('F9DEG', en, 1, propre, Net, [], [phrase(Ms)]), Ref),
          nb_setval(deg_requete, C),
          wrap_predicate(requetes_iconclass:compiler(N, L, C1), degc, _, user:requete_deg(N, L, C1)) ),
        ( fidelite:corriger_statut_de_definition('F9DEG', en, St0, [], St, Rs, Examen) -> R = rendu(St, Rs, Examen) ; R = echec ),
        ( unwrap_predicate(requetes_iconclass:compiler/3, degc), erase(Ref) )).
requete_deg(N, L, C) :- nb_getval(deg_requete, C), C = compilation(N, L, _, _, _, _, _, _).

definition(par_le_lemme, late, compilee, rendu(partielle, [complement_non_represente([later])], examinee)).
definition(par_la_forme, later, compilee, rendu(compilee, [], examinee)).
definition(partielle_par_le_lemme, late, partielle, rendu(partielle, [complement_non_represente([later])], examinee)).

:- begin_tests(deg_definitions, [setup(morphologie_en_place), cleanup(morphologie_retiree)]).

test(d5_recoit_la_raison, [forall(definition(Cas, X, St0, Attendu))]) :-
    examiner_definition(X, St0, R),
    (   R =@= Attendu -> true
    ;   format(user_error, "~n  D5 ~w : attendu ~q, obtenu ~q~n", [Cas, Attendu, R]), fail ).

:- end_tests(deg_definitions).

% ================================================================================================================================
% Propriété tirée au hasard : des groupes « ADJ NOUN » et « VERB ADV », chaque mot à degré porté d'une façon tirée au sort
% ================================================================================================================================

graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE', T), atom_number(T, G0), integer(G0) -> G = G0
    ;   get_time(Now), G is truncate(Now * 1000) mod 1000000000 ).
graines(Gs) :- graine_variable(G), Gs = [20270101, G].

% degres(Upos, Lemme, Comparatif, Superlatif)
degres('ADJ', low, lower, lowest).       degres('ADJ', high, higher, highest).    degres('ADJ', late, later, latest).
degres('ADJ', young, younger, youngest). degres('ADJ', old, older, oldest).       degres('ADJ', large, larger, largest).
degres('ADJ', small, smaller, smallest). degres('ADJ', good, better, best).
degres('ADJ', further, further, further).
degres('ADV', fast, faster, fastest).    degres('ADV', soon, sooner, soonest).    degres('ADV', early, earlier, earliest).
degres('ADV', hard, harder, hardest).    degres('ADV', well, better, best).
degres('ADV', most, most, most).

% forme_tiree(Degre, Lemme, Cmp, Sup, Forme, Traits) : Pos = le lemme ; aucun = forme du comparatif sans trait (la règle demande le trait)
forme_tiree('Cmp', _, C, _, C, ['Degree'='Cmp']).
forme_tiree('Sup', _, _, S, S, ['Degree'='Sup']).
forme_tiree('Pos', Lm, _, _, Lm, ['Degree'='Pos']).
forme_tiree(sans, _, C, _, C, []).

casse(minuscule, F, F).
casse(initiale, F, G) :- atom_chars(F, [C|Cs]), upcase_atom(C, M), atom_chars(G, [M|Cs]).
casse(capitales, F, G) :- upcase_atom(F, G).

deg_concernee(Deg, Forme, Lemme) :- memberchk(Deg, ['Cmp', 'Sup']), downcase_atom(Forme, F), F \== Lemme.

% nomme(Concernee, Portage) : le mot à degré est-il attendu dans le reste ?
nomme(_, aucun).
nomme(true, lemme).
nomme(true, compose_lemme).
nomme(true, nom_lemme).

portages('ADJ', [forme, lemme, compose_forme, compose_lemme, nom_forme, nom_lemme, aucun]).
portages('ADV', [forme, lemme, nom_forme, nom_lemme, aucun]).

% une ligne : « man , ITEM … ITEM » ; ITEM = « ADJ NOUN » ou « VERB ADV », des lemmes tous distincts
ligne_hasard([Man|Ws], [type(v(e_1_1), man)|Atomes], Attendu) :-
    n(man, 0, root, Man),
    findall(U-Lm-C-S, degres(U, Lm, C, S), Tous), random_permutation(Tous, Permutes),
    distincts(Permutes, [], Distincts),
    random_between(1, 4, K), length(Choisis, K), append(Choisis, _, Distincts),
    random_permutation([arm, leg, dog, tree, boat, king, tower, horse], Noms),
    random_permutation([sit, run, walk, sing, jump, swim, fly, sleep], Verbes),
    items(Choisis, Noms, Verbes, 2, Ws, Atomes, Attendu).

% deux degrés qui ont la même forme (« better » ADJ et ADV) ne sont pas tirés ensemble
distincts([], _, []).
distincts([U-Lm-C-S|T], Vues, Rs) :-
    (   ( memberchk(C, Vues) ; memberchk(Lm, Vues) ) -> distincts(T, Vues, Rs)
    ;   Rs = [U-Lm-C-S|Rs1], distincts(T, [C, S, Lm|Vues], Rs1) ).

items([], _, _, _, [], [], []).
items([U-Lm-C-S|T], [Nom|Noms], [Verbe|Verbes], I, Ws, Atomes, Attendu) :-
    random_member(Deg, ['Cmp', 'Cmp', 'Sup', 'Sup', 'Pos', sans]),
    forme_tiree(Deg, Lm, C, S, Forme0, Traits),
    random_member(Casse, [minuscule, minuscule, initiale, capitales]), casse(Casse, Forme0, Forme),
    portages(U, Ps), random_member(P, Ps),
    downcase_atom(Forme, Fm),
    item(U, Forme, Lm, Traits, Nom, Verbe, I, Fm, P, Paire, As, I2),
    ( deg_concernee(Deg, Forme, Lm) -> Concernee = true ; Concernee = false ),
    ( nomme(Concernee, P) -> Att = [Forme|AttT] ; Att = AttT ),
    items(T, Noms, Verbes, I2, WsT, AsT, AttT),
    append(Paire, WsT, Ws), append(As, AsT, Atomes), Attendu = Att.

item('ADJ', F, Lm, Tr, Nom, _, I, Fm, P, [w(F, Lm, 'ADJ', Tr, IN, amod), w(Nom, Nom, 'NOUN', [], 1, conj)], As, I2) :-
    IN is I + 1, I2 is I + 2, var_ent(IN, V),
    atomes_adj(P, V, Nom, Fm, Lm, As).
item('ADV', F, Lm, Tr, _, Verbe, I, Fm, P, [w(Verbe, Verbe, 'VERB', [], 1, acl), w(F, Lm, 'ADV', Tr, I, advmod)],
     [evenement(V, Verbe)|As], I2) :-
    I2 is I + 2, atom_concat(v_1_, I, A), V = v(A),
    atomes_adv(P, V, Fm, Lm, As).
var_ent(I, v(A)) :- atom_concat(e_1_, I, A).

atomes_adj(forme, V, Nom, Fm, _, [type(V, Nom), propriete(V, Fm)]).
atomes_adj(lemme, V, Nom, _, Lm, [type(V, Nom), propriete(V, Lm)]).
atomes_adj(compose_forme, V, Nom, Fm, _, [type(V, K)]) :- atomic_list_concat([Fm, Nom], ' ', K).
atomes_adj(compose_lemme, V, Nom, _, Lm, [type(V, K)]) :- atomic_list_concat([Lm, Nom], ' ', K).
atomes_adj(nom_forme, V, Nom, Fm, _, [type(V, Nom), nom(V, [K])]) :- atomic_list_concat([Fm, Nom], ' ', K0), upcase_atom(K0, K).
atomes_adj(nom_lemme, V, Nom, _, Lm, [type(V, Nom), nom(V, [K])]) :- atomic_list_concat([Lm, Nom], ' ', K0), upcase_atom(K0, K).
atomes_adj(aucun, V, Nom, _, _, [type(V, Nom)]).

atomes_adv(forme, V, Fm, _, [propriete(V, Fm)]).
atomes_adv(lemme, V, _, Lm, [propriete(V, Lm)]).
atomes_adv(nom_forme, V, Fm, _, [nom(V, [K])]) :- upcase_atom(Fm, K).
atomes_adv(nom_lemme, V, _, Lm, [nom(V, [K])]) :- upcase_atom(Lm, K).
atomes_adv(aucun, _, _, _, []).

% retrait pur sur les mêmes lignes
retrait_hasard(G, K) :-
    ligne_hasard(Ws, Atomes, Reste),
    random_member(St0-Rs0, [compilee-[], compilee-[recuperee(l11_verbe_seul)], partielle-[divergence_des_langues], partielle-[],
                            non_prise_en_charge-[reference_textuelle], invalide-[echec]]),
    atom_concat('F9DEG_', K, N),
    ( St0 == invalide -> S = aucune ; S = requete(N, et(Atomes)) ),
    C0 = compilation(N, en, genre, S, S, St0, Rs0, genre-union),
    (   Reste \== [], St0 == compilee
    ->  St = partielle, exclude([R]>>(R = recuperee(_)), Rs0, Rs1), append(Rs1, [complement_non_represente(Reste)], Rs)
    ;   Reste \== [], St0 == partielle
    ->  St = partielle, append(Rs0, [complement_non_represente(Reste)], Rs)
    ;   St = St0, Rs = Rs0 ),
    attendu_compile(C0, St, Rs, Attendu),
    mots_lus(Ws, Net, Ms),
    setup_call_cleanup(
        assertz(libelles_lus:partie(N, en, 1, propre, Net, [], [phrase(Ms)]), Ref),
        ( fidelite:corriger_complements([C0], [C]) -> true ; C = echec ),
        erase(Ref)),
    (   C =@= Attendu -> true
    ;   format(user_error, "~n  retrait pur, graine ~w ligne ~w, « ~w » :~n    avant   ~q~n    attendu ~q~n    obtenu  ~q~n",
               [G, K, Net, C0, Attendu, C]), fail ).

:- begin_tests(deg_generateur, [setup(morphologie_en_place), cleanup(morphologie_retiree)]).

% garde de non-vacuité : les deux sortes d'attendus, et des mots concernés portés par la forme
test(le_generateur_n_est_pas_vide) :-
    set_random(seed(20270101)),
    findall(x-A, ( between(1, 300, _), ligne_hasard(_, _, A) ), L),
    include([x-A]>>(A \== []), L, Nommes), include([x-A]>>(A == []), L, Vides),
    length(Nommes, K1), length(Vides, K2),
    assertion(K1 > 100), assertion(K2 > 30).

test(reste_exact, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (deg reste) : ~w~n", [G]), set_random(seed(G)),
    forall(between(1, 400, K), ( ligne_hasard(Ws, As, Att), verifier_reste(hasard(G, K), en, genre, Ws, As, Att) )).
test(retrait_pur, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (deg retrait pur) : ~w~n", [G]), set_random(seed(G)),
    forall(between(1, 200, K), retrait_hasard(G, K)).

:- end_tests(deg_generateur).

% ================================================================================================================================
% Les attendus réels de la spécification, par compiler_avec_voisins/3 sur la base
% ================================================================================================================================

charger_corpus :-
    charger_la_base,
    (   deg_corpus_charge -> true
    ;   deg_base(B),
        directory_file_path(B, 'libelles_lus.pl', Corpus), load_files(Corpus, []),
        fidelite:charger_registre_de_la_base(B),
        assertz(deg_corpus_charge)
    ).

ligne_reelle(N, St, Rs) :-
    charger_corpus,
    requetes_iconclass:compiler_avec_voisins(N, en, compilation(N, en, _, _, _, St, Rs, _)), !.

mots_nommes(Rs, Mots) :- findall(M, member(complement_non_represente(M), Rs), Mss), append(Mss, Ms0),
    maplist([M, A]>>( atom(M) -> A = M ; atom_string(A, M) ), Ms0, Mots).

% les quatre attendus nommés par la spécification
reel_degrade('73A237', later).
reel_degrade('31A2243', lower).
reel_degrade('31A2253', lower).
reel_degrade('25F7', lower).
% les autres lignes `compilee` à comparatif porté par le seul lemme dans base_ref_3112t : conséquence de la règle, non nommées par la
% spécification
reel_degrade_par_la_regle('11G19', lower).
reel_degrade_par_la_regle('25G5', lower).
reel_degrade_par_la_regle('25G14', lower).
reel_degrade_par_la_regle('41D23', lower).

reel_inchange('98C(AGRIPPINA THE YOUNGER)').
reel_inchange('11H(JAMES THE LESS)').
reel_inchange('49B3').

verifier_degradee(N, Mot) :-
    ligne_reelle(N, St, Rs), mots_nommes(Rs, Mots),
    (   St == partielle, Mots == [Mot] -> true
    ;   format(user_error, "~n  ~w en : attendu partielle avec [~w] nomme, obtenu ~w ~q~n", [N, Mot, St, Rs]), fail ).

:- begin_tests(deg_reel, [condition(base_donnee)]).

test(comparatif_nomme, [forall(reel_degrade(N, M))]) :- verifier_degradee(N, M).
test(comparatif_nomme_par_la_regle, [forall(reel_degrade_par_la_regle(N, M))]) :- verifier_degradee(N, M).
test(inchange, [forall(reel_inchange(N))]) :-
    ligne_reelle(N, St, Rs), mots_nommes(Rs, Mots),
    (   St == compilee, Mots == [] -> true
    ;   format(user_error, "~n  ~w en : attendu compilee sans reste (inchange), obtenu ~w ~q~n", [N, St, Rs]), fail ).
% D'AUTRES mots que le comparatif ne changent pas : la suffisante garde le lemme (détecteur seul)
test(suffisante_inchangee_73A237) :-
    charger_corpus,
    requetes_iconclass:compiler_avec_voisins('73A237', en, compilation(_, _, _, requete(_, F), _, _, _, _)), !,
    term_to_atom(F, T), assertion(sub_atom(T, _, _, _, late)), assertion(\+ sub_atom(T, _, _, _, later)).

:- end_tests(deg_reel).

% ================================================================================================================================
% Les critères fixés d'avance, sur deux index : I1 à 0 écart, les seules lignes changées portent une occurrence DEG, rien ne gagne compilee
% ================================================================================================================================

lire_index(V, Pred) :-
    (   getenv(V, P), P \== '', exists_file(P) -> true
    ;   format(user_error, "test_fcr_degre : DONNEE MANQUANTE : ~w ; ce test ECHOUE~n", [V]), fail ),
    setup_call_cleanup(open(P, read, S, [encoding(utf8)]),
        ( repeat, read_term(S, T, []),
          ( T == end_of_file -> !
          ; T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa), C =.. [Pred, N, L, l(Ty, Su, Ne, St, Rs, Fa)], assertz(C), fail
          ; fail ) ),
        close(S)).
charger_index :-
    (   deg_index_lus -> true
    ;   lire_index('OEDIPAMAAS_INDEX_AVANT_DEG', deg_avant), lire_index('OEDIPAMAAS_INDEX_APRES_DEG', deg_apres),
        assertz(deg_index_lus) ),
    assertion(deg_avant(_, _, _)).

sous_suite([], _).
sous_suite([X|Xs], [Y|Ys]) :- ( X == Y -> sous_suite(Xs, Ys) ; sous_suite([X|Xs], Ys) ).
sans_fcr(Rs, Rs1) :- exclude([R]>>(R = complement_non_represente(_)), Rs, Rs1).

ecart(cles, N-L) :- deg_avant(N, L, _), \+ deg_apres(N, L, _).
ecart(cles, N-L) :- deg_apres(N, L, _), \+ deg_avant(N, L, _).
ecart(Quoi, N-L) :-
    deg_avant(N, L, A), deg_apres(N, L, B), A \=@= B,
    A = l(Ty, Su, Ne, St, Rs, Fa), B = l(Ty1, Su1, Ne1, St1, Rs1, Fa1),
    mots_nommes(Rs, M0), mots_nommes(Rs1, M1), sans_fcr(Rs, R0), sans_fcr(Rs1, R1),
    (   \+ ( Ty1 == Ty, Su1 =@= Su, Ne1 =@= Ne, Fa1 == Fa ) -> Quoi = requete
    ;   St1 \== St, \+ ( St == compilee, St1 == partielle ) -> Quoi = statut(St, St1)
    ;   \+ sous_suite(M0, M1) -> Quoi = mots_retires(M0, M1)
    ;   St == St1, R1 \=@= R0 -> Quoi = raisons(Rs, Rs1)
    ;   St \== St1, M1 == [] -> Quoi = partielle_sans_raison
    ;   St \== St1, exclude([R]>>(R = recuperee(_)), R0, R0s), R1 \=@= R0s -> Quoi = raisons(Rs, Rs1)
    ;   fail ).

a_une_occurrence_deg(N, L) :-
    requetes_iconclass:lecture_corrigee(N, L, Ph),
    member(phrase(Ms), Ph), member(mot(_, F, Lm, U, Tr, _, _, _, _), Ms),
    memberchk(U, ['ADJ', 'ADV']), member('Degree'=D, Tr), deg_concernee(D, F, Lm), !.

:- begin_tests(deg_index, [condition(index_donnes)]).

test(i1_retrait_pur) :-
    charger_index,
    findall(Q-K, ecart(Q, K), Es), length(Es, NE),
    (   NE =:= 0 -> true ; findall(E, limit(20, member(E, Es)), Ex), format(user_error, "  ~d ecarts interdits, exemples : ~q~n", [NE, Ex]), fail ).
test(aucune_compilee_gagnee) :-
    charger_index,
    findall(N-L, ( deg_apres(N, L, l(_, _, _, compilee, _, _)), \+ deg_avant(N, L, l(_, _, _, compilee, _, _)) ), Gs),
    assertion(Gs == []).
test(seules_les_lignes_a_occurrence_deg_changent) :-
    charger_index, charger_corpus,
    findall(N-L, ( deg_avant(N, L, A), deg_apres(N, L, B), A \=@= B ), Cs),
    length(Cs, NC), format(user_error, "test_fcr_degre index : ~d lignes changees~n", [NC]),
    exclude([N-L]>>a_une_occurrence_deg(N, L), Cs, Ko), length(Ko, NK),
    (   NK =:= 0 -> true ; findall(E, limit(20, member(E, Ko)), Ex), format(user_error, "  ~d lignes changees sans occurrence DEG : ~q~n", [NK, Ex]), fail ).

:- end_tests(deg_index).
