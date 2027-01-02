/*  TESTS DE SPÉCIFICATION de FCR v0.8.1 : points M1, M2, M4 (restauration de la langue) et M5.

    SPÉCIFICATION. SPEC_COMPLEMENT_NON_REPRESENTE.md, sections v0.8 et v0.8.1 (31/12), SHA-256 de la version lue :
    13a6cffe93b64182ddaef42c29ffe65ac24d3d183a2a5782163dfefa081d75c6 (/home/user/donnees/etudes/fidelite_complements_3012/), avec, pour ce
    qu'elles ne changent pas, docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 13.1. La v0.8.1 prévaut. Contre-exemples de la contre-vérification de la PR 172
    (§ 5 : a1_flat_sous_article, a2_flat_sous_ponctuation, a5_case_autre_tete) et de la revue D5 (ce_exception_absorbee).

      M1  une unité (flat, fixed, compound, composé) dont la tête est dispensée, par sa fonction ou par la fréquence (D1, v0.8.1), ne
          dispense que ceux de ses membres qui sont d'une classe que le principe dispense déjà : article (PronType=Art), ponctuation
          (PUNCT, et SYM « / » entre deux coordonnants), ADP, CCONJ, SCONJ, AUX, PART non négative, relatif. Tout autre membre (plein,
          PRON ou DET qui n'est ni article ni relatif, X, INTJ, autre SYM) doit être couvert, sinon il est nommé.
      M2  le `case` d'un complément n'est couvert que par un atome qui relie ce complément à SON gouverneur : rôle de l'événement du
          gouverneur, relation depuis le référent du gouverneur, ou identité entre eux ; un rôle d'un autre événement ne le couvre pas.
          v0.8.1 : un gouverneur sans variable propre a pour référent la variable de l'atome (`nom` ou type composé) qui représente son
          occurrence ; cet atome doit être unique, sinon lecture stricte. Limite écrite : la relation portée par le sujet d'un verbe
          gouverneur ne couvre pas (« man sitting on horse »).
      M4  la valeur précédente de definitions_langue est retrouvée à la sortie de bilan_des_mots/5, y compris en cas d'échec ou
          d'exception.
      M5  quand compiler/3 rend la requête `invalide` avec `exception(E)` ou `echec`, l'examen D5 est impossible : compilee devient
          partielle avec detecteur_en_erreur(fcr, E) (resp. detecteur_en_echec(fcr)), une partielle reçoit la raison ; Examen =
          requete_en_erreur(E) / requete_en_echec. Les autres requêtes non compilées : requete_non_compilee(Statut), sans raison. v0.8.1 :
          sans l'option de la coordination, un `[echec]` absorbé n'arrête pas compiler_definitions.pl ; une `exception(E)` absorbée
          l'arrête comme une exception levée (lignes imprimées, aucun index) ; avec l'option, l'index est écrit.

    ATTENDUS. Établis d'après la spécification, sur des analyses et des atomes écrits à la main ; jamais d'après les sorties du code testé.
    Le code n'a été lu que pour ses noms, ses signatures et ses formats (mot/9, compilation/8, atomes de la suffisante, lignes écrites).

    CE QUE LE FICHIER NE DÉCIDE PAS (spécification muette ou à préciser ; aucun attendu) :
      - M1 : membre `goeswith` ;
      - M2 : lien par une chaîne d'identités (`meme` transitif) ; complément racine d'une phrase à copule et relation depuis son sujet ;
        format du nom de relation d'une locution ; atome simple (non composé) qui représenterait un gouverneur sans variable ;
      - M5 : erreur de ressource ou règle hors registre ABSORBÉE dans compiler_/7, au niveau de D5 : relancer (v0.7.1) ou rendre
        l'examen impossible (v0.8) ; le test accepte les deux et refuse seulement que la définition reste inchangée.
    UNE LECTURE PRISE (à confirmer) : un complément conjoint (`conj`) a le gouverneur du premier conjoint (UD ; § 13.1 pour `mark`, v0.6).

    MONTAGE. Sans OEDIPAMAAS_BASE, la morphologie (WordNet) est remplacée par une doublure déclarée : aucun lemme autre que la forme (les
    montages écrivent leurs lemmes et n'emploient que des formes sans flexion). Avec OEDIPAMAAS_BASE, la vraie morphologie de la base est
    chargée pour les groupes du bilan. compiler/3 est remplacé (library(prolog_wrap)) pour D5 ; compiler_/7, que la v0.8 nomme, l'est pour
    les montages de bout en bout. compiler_definitions.pl tourne dans un processus à part, sur une base factice.

    GÉNÉRATEURS. Graine fixée 20261231 et graine variable OEDIPAMAAS_GRAINE (défaut : l'horloge), écrite sur la sortie d'erreur.
    UN TEST QUI ÉCHOUE est un résultat : il ne s'affaiblit pas (rôle : ingénieur de tests).  */
:- encoding(utf8).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/fidelite', []).
:- use_module('../../oedipamaas/socle/bilan_mots', []).
:- use_module('../../oedipamaas/socle/necessaire_separee', []).
:- use_module('../../oedipamaas/socle/sujets', []).
:- use_module('../../oedipamaas/socle/renforcement', []).
:- use_module('../../oedipamaas/socle/coordination_classes', []).
:- use_module('../../oedipamaas/socle/empreinte_code', []).
:- use_module('../../oedipamaas/socle/definitions', []).
:- use_module('../../oedipamaas/socle/compilation', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(aggregate)).
:- use_module(library(prolog_wrap)).

:- dynamic libelles_lus:partie/7.
:- dynamic v08_dossier/1, v08_base_chargee/0, v08_doublure/1.
:- prolog_load_context(directory, D), asserta(v08_dossier(D)).

% ================================================================================================================================
% La morphologie : la base si elle est donnée, sinon une doublure déclarée
% ================================================================================================================================

v08_base(B) :- getenv('OEDIPAMAAS_BASE', B), B \== ''.

morphologie_en_place :-
    (   v08_base(B)
    ->  ( v08_base_chargee -> true
        ; oedipamaas:charger_base(B), directory_file_path(B, 'ressources.qlf', R), load_files(R, []), assertz(v08_base_chargee) )
    ;   dynamic([wordnet:s/6, wordnet:exc/3]),              % sans base : un WordNet vide (singulier_de/3, analyse_corrigee:verbe/1)
        wrap_predicate(sujets:morphologie_exigee, v08m, _, true),
        assertz(morphologie:lemmes(_, _, []), R1),
        assertz((morphologie:tous_lemmes(W, Ws) :- Ws = [W]), R2),
        assertz(v08_doublure(R1)), assertz(v08_doublure(R2))
    ).
morphologie_retiree :-
    ignore(unwrap_predicate(sujets:morphologie_exigee/0, v08m)),
    forall(retract(v08_doublure(R)), erase(R)).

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

% le reste (formes, en atomes) d'une analyse à une phrase pour les atomes donnés
reste(L, Ws, Atomes, Restes) :-
    phrases_de(Ws, Ph),
    bilan_mots:reste_non_represente(L, genre, Ph, Atomes, Ms),
    maplist([M, A]>>( atom(M) -> A = M ; atom_string(A, M) ), Ms, Restes).

verifier_reste(Cas, L, Ws, Atomes, Attendu) :-
    (   reste(L, Ws, Atomes, Obtenu) -> true ; Obtenu = echec_du_bilan ),
    (   Obtenu == Attendu -> true
    ;   findall(F, member(w(F, _, _, _, _, _), Ws), Fs), atomic_list_concat(Fs, ' ', Texte),
        format(user_error, "~n  ~w, « ~w » : reste attendu ~q, obtenu ~q~n    atomes : ~q~n", [Cas, Texte, Attendu, Obtenu, Atomes]),
        fail
    ).

% des mots courants
n(Lm, H, Dep, w(Lm, Lm, 'NOUN', ['Number'='Sing'], H, Dep)).
pn(Lm, H, Dep, w(Lm, Lm, 'PROPN', [], H, Dep)).
vb(Lm, H, Dep, w(Lm, Lm, 'VERB', [], H, Dep)).
art(F, H, w(F, F, 'DET', ['PronType'='Art'], H, det)).
p(F, H, w(F, F, 'ADP', [], H, case)).
ponct(F, H, w(F, F, 'PUNCT', [], H, punct)).

% la variable d'entité (e_1_I) et d'événement (v_1_I) du mot I d'une analyse à une phrase
ent(I, v(A)) :- atom_concat(e_1_, I, A).
evt(I, v(A)) :- atom_concat(v_1_, I, A).
t(I, Lm, type(V, Lm)) :- ent(I, V).
ev(I, Lm, evenement(V, Lm)) :- evt(I, V).

% ================================================================================================================================
% M1 : les contre-exemples de la contre-vérification, les têtes dispensées, les membres pleins
% ================================================================================================================================

% m1(Cas, Mots, Atomes, Attendu)
% a1_flat_sous_article : « the Lord man », « Lord » en flat sous l'article
m1(a1_flat_sous_article, [D, w('Lord', 'Lord', 'PROPN', [], 1, flat), N], As, ['Lord']) :-
    art(the, 3, D), n(man, 0, root, N), As = [type(v(e_1_3), man)].
% a2_flat_sous_ponctuation : un nom en flat sous une virgule
m1(a2_flat_sous_ponctuation, [N, P, w(lord, lord, 'NOUN', [], 2, flat)], [type(v(e_1_1), man)], [lord]) :-
    n(man, 0, root, N), ponct(',', 1, P).
% sous une coordination, un auxiliaire, une copule, un explétif, un subordonnant de complétive, un relatif
m1(flat_sous_cc, [N, w(and, and, 'CCONJ', [], 4, cc), w(lord, lord, 'NOUN', [], 2, fixed), D], [type(v(e_1_1), man), type(v(e_1_4), dog)], [lord]) :-
    n(man, 0, root, N), n(dog, 1, conj, D).
m1(fixed_sous_aux, [N, w(is, be, 'AUX', [], 4, aux), w(lord, lord, 'NOUN', [], 2, fixed), V], [type(v(e_1_1), man), evenement(v(v_1_4), sit)], [lord]) :-
    n(man, 0, root, N), vb(sit, 1, acl, V).
m1(flat_sous_cop, [N, w(is, be, 'AUX', [], 4, cop), w(rex, rex, 'PROPN', [], 2, 'flat:name'), K], [type(v(e_1_1), man), type(v(e_1_4), king)], [rex]) :-
    n(man, 0, root, N), n(king, 1, acl, K).
m1(flat_sous_expletif, [N, w(there, there, 'PRON', [], 4, expl), w(lord, lord, 'NOUN', [], 2, 'flat:foreign'), V],
   [type(v(e_1_1), man), evenement(v(v_1_4), rain)], [lord]) :-
    n(man, 0, root, N), vb(rain, 1, acl, V).
m1(fixed_sous_mark_de_completive, [N, S, w(that, that, 'SCONJ', [], 5, mark), w(lord, lord, 'NOUN', [], 3, fixed), V2],
   [type(v(e_1_1), man), evenement(v(v_1_2), say), evenement(v(v_1_5), rain)], [lord]) :-
    n(man, 0, root, N), vb(say, 1, acl, S), vb(rain, 2, ccomp, V2).
m1(flat_sous_relatif, [N, w(who, who, 'PRON', ['PronType'='Rel'], 4, nsubj), w(lord, lord, 'NOUN', [], 2, flat), V],
   [type(v(e_1_1), man), evenement(v(v_1_4), bark)], [lord]) :-
    n(man, 0, root, N), vb(bark, 1, 'acl:relcl', V).
% le montage de l'article « the » : chaque membre plein, chacune des six catégories de la v0.8
m1(membre_plein(U), [D, w(Forme, Forme, U, [], 1, flat), N], [type(v(e_1_3), man)], [Forme]) :-
    member(U-Forme, ['NOUN'-zog, 'PROPN'-blim, 'VERB'-quor, 'ADJ'-vash, 'NUM'-'12', 'ADV'-nelt]), art(the, 3, D), n(man, 0, root, N).
% l'exemple courant « as well as » (cc) : « well » est un adverbe, membre plein ; il n'est pas couvert, il est nommé
m1(as_well_as, [N, w(as, as, 'ADV', [], 5, cc), w(well, well, 'ADV', [], 2, fixed), w(as, as, 'ADP', [], 2, fixed), D], Atomes, Attendu) :-
    n(man, 0, root, N), n(dog, 1, conj, D), Atomes = [type(v(e_1_1), man), type(v(e_1_5), dog)], Attendu = contient(well).

% témoins : ce qui reste dispensé ou couvert
m1t(membre_couvert_par_sa_variable, [D, w(lord, lord, 'PROPN', [], 1, flat), N], [type(v(e_1_2), lord), type(v(e_1_3), man)], []) :-
    art(the, 3, D), n(man, 0, root, N).
m1t(membre_couvert_par_un_nom, [D, w('Lord', 'Lord', 'PROPN', [], 1, flat), N], [type(v(e_1_3), man), nom(v(e_1_3), ['LORD'])], []) :-
    art(the, 3, D), n(man, 0, root, N).
m1t(membre_couvert_par_un_compose_epele, [D, w('Lord', 'Lord', 'PROPN', [], 1, flat), N], [type(v(e_1_3), man), nom(v(e_1_3), ['LORD MAN'])], []) :-
    art(the, 3, D), n(man, 0, root, N).
m1t(ponctuation_en_flat_sous_article, [D, w(',', ',', 'PUNCT', [], 1, flat), N], [type(v(e_1_3), man)], []) :-
    art(the, 3, D), n(man, 0, root, N).
m1t(ponctuation_en_fixed_sous_ponctuation, [N, P, w('.', '.', 'PUNCT', [], 2, fixed)], [type(v(e_1_1), man)], []) :-
    n(man, 0, root, N), ponct(',', 1, P).
% la tête dispensée seule, sans membre : rien n'est nommé
m1t(tete_dispensee_seule, [D, N], [type(v(e_1_2), man)], []) :- art(the, 2, D), n(man, 0, root, N).
% unité dont la tête n'est PAS dispensée : inchangée (tête représentée : ses membres le sont ; tête dans le reste : tous nommés)
m1t(unite_representee_par_sa_tete, [w('Venus', 'Venus', 'PROPN', [], 0, root), w('Marina', 'Marina', 'PROPN', [], 1, flat)],
    [nom(v(e_1_1), ['VENUS'])], []).
m1t(unite_non_representee_tous_nommes, [N, P, w('Venus', 'Venus', 'PROPN', [], 1, nmod), w('Marina', 'Marina', 'PROPN', [], 3, flat)],
    [type(v(e_1_1), man)], [with, 'Venus', 'Marina']) :-
    n(man, 0, root, N), p(with, 3, P).

% limites
m1l(deux_membres_et_une_ponctuation,
    [D, w(zog, zog, 'NOUN', [], 1, flat), w(',', ',', 'PUNCT', [], 1, flat), w(blim, blim, 'PROPN', [], 1, flat), w('7', '7', 'NUM', [], 1, flat), N],
    [type(v(e_1_6), man)], [zog, blim, '7']) :- art(the, 6, D), n(man, 0, root, N).
m1l(un_membre_couvert_l_autre_non, [D, w(zog, zog, 'NOUN', [], 1, fixed), w(blim, blim, 'NOUN', [], 1, fixed), N],
    [type(v(e_1_3), blim), type(v(e_1_4), man)], [zog]) :- art(the, 4, D), n(man, 0, root, N).
% membre d'un membre : « Rex » flat sous « Lord », lui-même flat sous l'article
m1l(membre_d_un_membre, [D, w(lord, lord, 'NOUN', [], 1, flat), w(rex, rex, 'NOUN', [], 2, flat), N], [type(v(e_1_4), man)], [lord, rex]) :-
    art(the, 4, D), n(man, 0, root, N).
% compound sous une tête dispensée : jugé sur sa propre fonction (garde)
m1l(compound_sous_article, [D, w(lord, lord, 'NOUN', [], 1, compound), N], [type(v(e_1_3), man)], [lord]) :-
    art(the, 3, D), n(man, 0, root, N).

:- begin_tests(v08_m1, [setup(morphologie_en_place), cleanup(morphologie_retiree)]).

test(membre_plein_sous_tete_dispensee, [forall(( m1(Cas, Ws, As, Att), Att \= contient(_) ))]) :-
    verifier_reste(Cas, en, Ws, As, Att).
test(as_well_as_nomme_well, [nondet]) :-
    m1(as_well_as, Ws, As, contient(M)),
    reste(en, Ws, As, R),
    (   memberchk(M, R), \+ memberchk(man, R), \+ memberchk(dog, R) -> true
    ;   format(user_error, "~n  « man as well as dog » : « well » attendu dans le reste, obtenu ~q~n", [R]), fail ).
test(temoin, [forall(m1t(Cas, Ws, As, Att))]) :- verifier_reste(Cas, en, Ws, As, Att).
test(limite, [forall(m1l(Cas, Ws, As, Att))]) :- verifier_reste(Cas, en, Ws, As, Att).
% « ainsi que » : l'adverbe de tête est une coordination (dispensé) ; la spécification ne décide pas de « que » (SCONJ)
test(tete_ainsi_reste_dispensee) :-
    n(homme, 0, root, N), n(chien, 1, conj, C),
    Ws = [N, w(ainsi, ainsi, 'ADV', [], 4, cc), w(que, que, 'SCONJ', [], 2, fixed), C],
    reste(fr, Ws, [type(v(e_1_1), homme), type(v(e_1_4), chien)], R),
    assertion(\+ memberchk(ainsi, R)).

:- end_tests(v08_m1).

% ================================================================================================================================
% M1, v0.8.1 : les membres non pleins, et la tête dispensée par la fréquence
% ================================================================================================================================

% « man and MEMBRE dog » : MEMBRE en `fixed` sous « and » (cc)
sous_et(Membre, [N, w(and, and, 'CCONJ', [], 4, cc), Membre, D], [type(v(e_1_1), man), type(v(e_1_4), dog)]) :-
    n(man, 0, root, N), n(dog, 1, conj, D).

% nommés : classes que le principe ne dispense pas
m1n(x, w(cetera, cetera, 'X', [], 2, fixed)).
m1n(intj, w(alas, alas, 'INTJ', [], 2, fixed)).
m1n(pron, w(others, other, 'PRON', ['PronType'='Ind'], 2, fixed)).
m1n(det_ni_article_ni_relatif, w(all, all, 'DET', ['PronType'='Tot'], 2, fixed)).
m1n(det_demonstratif, w(this, this, 'DET', ['PronType'='Dem'], 2, fixed)).
m1n(autre_sym, w('%', '%', 'SYM', [], 2, fixed)).
m1n(barre_hors_de_deux_coordonnants, w('/', '/', 'SYM', [], 2, fixed)).            % « and / dog » : un seul coordonnant voisin
m1n(particule_negative, w(not, not, 'PART', ['Polarity'='Neg'], 2, fixed)).

% hérités : classes que le principe dispense
m1h(article, w(the, the, 'DET', ['PronType'='Art'], 2, fixed)).
m1h(adposition, w(than, than, 'ADP', [], 2, fixed)).
m1h(subordonnant, w(que, que, 'SCONJ', [], 2, fixed)).
m1h(coordonnant, w(or, or, 'CCONJ', [], 2, fixed)).
m1h(auxiliaire, w(be, be, 'AUX', [], 2, fixed)).
m1h(particule_non_negative, w(to, to, 'PART', [], 2, fixed)).
m1h(relatif_pronom, w(which, which, 'PRON', ['PronType'='Rel'], 2, fixed)).
m1h(relatif_determinant, w(whose, whose, 'DET', ['PronType'='Rel'], 2, fixed)).
m1h(ponctuation, w(',', ',', 'PUNCT', [], 2, fixed)).

% « man and / or dog » : la barre entre deux coordonnants est héritée
barre_entre_coordonnants([N, w(and, and, 'CCONJ', [], 5, cc), w('/', '/', 'SYM', [], 2, Rel), w(or, or, 'CCONJ', [], 2, Rel), D],
                         [type(v(e_1_1), man), type(v(e_1_5), dog)], Rel) :-
    member(Rel, [fixed, flat]), n(man, 0, root, N), n(dog, 1, conj, D).

% « man sit often MEMBRE » : la tête « often » est dispensée par la fréquence (D1)
sous_souvent(Membre, [N, V, w(often, often, 'ADV', [], 2, advmod), Membre], [type(v(e_1_1), man), evenement(v(v_1_2), sit)]) :-
    n(man, 0, root, N), vb(sit, 1, acl, V).

f1n(adverbe, w(enough, enough, 'ADV', [], 3, fixed)).
f1n(nom, w(times, time, 'NOUN', [], 3, flat)).
f1n(pron, w(others, other, 'PRON', ['PronType'='Ind'], 3, fixed)).
f1n(x, w(cetera, cetera, 'X', [], 3, fixed)).
f1h(adposition, w(than, than, 'ADP', [], 3, fixed)).
f1h(subordonnant, w(que, que, 'SCONJ', [], 3, fixed)).
f1h(ponctuation, w(',', ',', 'PUNCT', [], 3, fixed)).

:- begin_tests(v081_m1, [setup(morphologie_en_place), cleanup(morphologie_retiree)]).

test(membre_non_dispensable_nomme, [forall(m1n(Cas, M))]) :-
    sous_et(M, Ws, As), M = w(F, _, _, _, _, _), verifier_reste(Cas, en, Ws, As, [F]).
test(membre_d_une_classe_dispensee_herite, [forall(m1h(Cas, M))]) :-
    sous_et(M, Ws, As), verifier_reste(Cas, en, Ws, As, []).
test(barre_entre_deux_coordonnants, [forall(barre_entre_coordonnants(Ws, As, Rel))]) :-
    verifier_reste(barre(Rel), en, Ws, As, []).
% limite : la barre sous un article, sans coordonnant autour, est nommée
test(barre_sous_un_article) :-
    art(the, 3, D), n(man, 0, root, N),
    verifier_reste(barre_sous_article, en, [D, w('/', '/', 'SYM', [], 1, flat), N], [type(v(e_1_3), man)], ['/']).
% limite : un membre non plein couvert par son propre atome n'est pas nommé
test(membre_non_plein_couvert, [forall(member(M, [w(cetera, cetera, 'X', [], 2, fixed), w(others, other, 'PRON', [], 2, fixed)]))]) :-
    sous_et(M, Ws, As), M = w(_, Lm, _, _, _, _), verifier_reste(couvert(Lm), en, Ws, [type(v(e_1_3), Lm)|As], []).

test(frequence_membre_nomme, [forall(f1n(Cas, M))]) :-
    sous_souvent(M, Ws, As), M = w(F, _, _, _, _, _), verifier_reste(frequence(Cas), en, Ws, As, [F]).
% témoins : la tête de fréquence reste dispensée, seule ou avec un membre d'une classe dispensée, ou couvert
test(frequence_membre_dispense, [forall(f1h(Cas, M))]) :-
    sous_souvent(M, Ws, As), verifier_reste(frequence(Cas), en, Ws, As, []).
test(frequence_seule_et_membre_couvert) :-
    n(man, 0, root, N), vb(sit, 1, acl, V), S = w(often, often, 'ADV', [], 2, advmod),
    verifier_reste(seule, en, [N, V, S], [type(v(e_1_1), man), evenement(v(v_1_2), sit)], []),
    sous_souvent(w(times, time, 'NOUN', [], 3, flat), Ws, As),
    verifier_reste(couvert, en, Ws, [type(v(e_1_4), time)|As], []).

:- end_tests(v081_m1).

% ================================================================================================================================
% M2 : le `case` d'un complément n'est couvert que par un atome qui relie ce complément à SON gouverneur
% ================================================================================================================================

% « man with dog barking » : « dog » a pour gouverneur « man » ; « barking » est un autre événement, dépendant de « man »
s_barking([N, P, D, V]) :- n(man, 0, root, N), p(with, 3, P), n(dog, 1, nmod, D), vb(bark, 1, acl, V).
a_barking(As) :- t(1, man, A), t(3, dog, B), ev(4, bark, C), As = [A, B, C].
% « man fighting with dog barking » : « dog » a pour gouverneur « fighting » ; « barking » est un autre événement
s_fight([N, F, P, D, V]) :- n(man, 0, root, N), vb(fight, 1, acl, F), p(with, 4, P), n(dog, 2, obl, D), vb(bark, 1, acl, V).
a_fight(As) :- t(1, man, A), ev(2, fight, B), t(4, dog, C), ev(5, bark, D), As = [A, B, C, D].
% « man with dog near cat » : « cat » a pour gouverneur « dog »
s_cat([N, P1, D, P2, C]) :- n(man, 0, root, N), p(with, 3, P1), n(dog, 1, nmod, D), p(near, 5, P2), n(cat, 3, nmod, C).
a_cat(As) :- t(1, man, A), t(3, dog, B), t(5, cat, C), As = [A, B, C].

% m2(Cas, Mots, Atomes, Attendu) : négatifs (le complément n'est pas relié à son gouverneur) et positifs (il l'est)
m2(a5_case_autre_tete, Ws, As, [with]) :-
    s_barking(Ws), a_barking(A), As = [role(v(v_1_4), agent, v(e_1_3))|A].
m2(role_d_un_autre_evenement, Ws, As, [with]) :-
    s_fight(Ws), a_fight(A), As = [role(v(v_1_5), agent, v(e_1_4)), role(v(v_1_2), agent, v(e_1_1))|A].
m2(role_du_gouverneur_vers_un_autre, Ws, As, [with]) :-
    s_fight(Ws), a_fight(A), As = [role(v(v_1_2), agent, v(e_1_1))|A].
m2(relation_depuis_un_autre_referent, Ws, As, [near]) :-
    s_cat(Ws), a_cat(A), As = [relation(v(e_1_1), with, v(e_1_3)), relation(v(e_1_1), near, v(e_1_5))|A].
m2(relation_en_sens_inverse, Ws, As, [with]) :-
    s_barking(Ws), a_barking(A), As = [relation(v(e_1_3), with, v(e_1_1))|A].
m2(identite_avec_un_tiers, Ws, As, [near]) :-
    s_cat(Ws), a_cat(A), As = [relation(v(e_1_1), with, v(e_1_3)), meme(v(e_1_5), v(e_1_1))|A].
m2(relation_d_une_autre_preposition, Ws, As, [with]) :-
    s_barking(Ws), a_barking(A), As = [relation(v(e_1_1), under, v(e_1_3))|A].
% « man with dog with cat » : le second « with » relie « cat » à « dog », pas à « man »
m2(deux_complements_le_second_au_premier_nom, [N, P1, D, w(near, near, 'ADP', [], 5, case), C], As, [near]) :-
    n(man, 0, root, N), p(with, 3, P1), n(dog, 1, nmod, D), n(cat, 3, nmod, C), a_cat(A),
    As = [relation(v(e_1_1), with, v(e_1_3)), relation(v(e_1_1), near, v(e_1_5))|A].
% complément racine, sans gouverneur : le rôle d'un événement qui dépend de lui ne couvre pas son adposition
m2(complement_racine, [P, N, V], [type(v(e_1_2), armour), evenement(v(v_1_3), sit), role(v(v_1_3), agent, v(e_1_2))], [in]) :-
    p(in, 2, P), n(armour, 0, root, N), vb(sit, 2, acl, V).
% « au » en `case` (article) suit la règle de `case`
m2(au_relation_d_un_autre, Ws, As, [au]) :- s_au(Ws), a_au(A), As = [relation(v(e_1_1), au, v(e_1_5))|A].

s_au([N, P, C, w(au, au, 'DET', ['Definite'='Def', 'PronType'='Art'], 5, case), J]) :-
    n(homme, 0, root, N), p(avec, 3, P), n(chien, 1, nmod, C), n(jardin, 3, nmod, J).
a_au([type(v(e_1_1), homme), type(v(e_1_3), chien), type(v(e_1_5), jardin), relation(v(e_1_1), avec, v(e_1_3))]).

% témoins : ce qui reste couvert
m2t(relation_depuis_le_gouverneur_nom, Ws, As, []) :-
    s_barking(Ws), a_barking(A), As = [relation(v(e_1_1), with, v(e_1_3))|A].
m2t(relation_depuis_l_evenement_gouverneur, Ws, As, []) :-
    s_fight(Ws), a_fight(A), As = [relation(v(v_1_2), with, v(e_1_4))|A].
m2t(role_de_l_evenement_gouverneur, Ws, As, []) :-
    s_fight(Ws), a_fight(A), As = [role(v(v_1_2), patient, v(e_1_4))|A].
m2t(identite_gouverneur_complement, Ws, As, []) :-
    s_barking(Ws), a_barking(A), As = [meme(v(e_1_1), v(e_1_3))|A].
m2t(identite_complement_gouverneur, Ws, As, []) :-
    s_barking(Ws), a_barking(A), As = [meme(v(e_1_3), v(e_1_1))|A].
m2t(chaine_de_deux_complements, Ws, As, []) :-
    s_cat(Ws), a_cat(A), As = [relation(v(e_1_1), with, v(e_1_3)), relation(v(e_1_3), near, v(e_1_5))|A].
m2t(au_relation_de_son_gouverneur, Ws, As, []) :- s_au(Ws), a_au(A), As = [relation(v(e_1_3), au, v(e_1_5))|A].
m2t(genitif, [w(man, man, 'NOUN', [], 3, 'nmod:poss'), w('\'s', '\'s', 'PART', [], 1, case), D],
    [type(v(e_1_1), man), type(v(e_1_3), dog), relation(v(e_1_3), '\'s', v(e_1_1))], []) :- n(dog, 0, root, D).
m2t(compose_qui_porte_l_adposition, [N, P, T], [type(v(e_1_1), 'mal de tête')], []) :-
    n(mal, 0, root, N), p(de, 3, P), n('tête', 1, nmod, T).
% lecture prise : le gouverneur d'un complément conjoint est celui du premier conjoint
m2t(complement_conjoint, [N, P1, D, w(and, and, 'CCONJ', [], 6, cc), w(near, near, 'ADP', [], 6, case), C], As, []) :-
    n(man, 0, root, N), p(with, 3, P1), n(dog, 1, nmod, D), n(cat, 3, conj, C),
    As = [type(v(e_1_1), man), type(v(e_1_3), dog), type(v(e_1_6), cat), relation(v(e_1_1), with, v(e_1_3)),
          relation(v(e_1_1), near, v(e_1_6))].

:- begin_tests(v08_m2, [setup(morphologie_en_place), cleanup(morphologie_retiree)]).

test(non_relie_au_gouverneur, [forall(m2(Cas, Ws, As, Att))]) :- verifier_reste(Cas, en, Ws, As, Att).
test(temoin_relie_au_gouverneur, [forall(m2t(Cas, Ws, As, Att))]) :- verifier_reste(Cas, en, Ws, As, Att).

:- end_tests(v08_m2).

% ================================================================================================================================
% M2, v0.8.1 : le référent d'un gouverneur sans variable propre
% ================================================================================================================================

% « John of God of Granada , man » : « God » (3) gouverne « Granada » (5) et n'a pas de variable ; « man » (7) porte une autre variable
s_john([J, w(of, of, 'ADP', [], 3, case), G, w(of, of, 'ADP', [], 5, case), V, w(',', ',', 'PUNCT', [], 7, punct), M]) :-
    pn('John', 0, root, J), pn('God', 1, nmod, G), pn('Granada', 3, nmod, V), n(man, 1, appos, M).
% les atomes communs, sans celui qui représente « God »
a_john([nom(v(e_1_5), ['GRANADA']), type(v(e_1_7), man)]).

john(nom_compose_unique, [nom(v(e_1_1), ['JOHN OF GOD']), relation(v(e_1_1), of, v(e_1_5))], []).
john(identite_depuis_le_nom_compose, [nom(v(e_1_1), ['JOHN OF GOD']), meme(v(e_1_1), v(e_1_5))], []).
% négatifs : un autre référent, une autre préposition
john(relation_d_un_autre_referent, [nom(v(e_1_1), ['JOHN OF GOD']), relation(v(e_1_7), of, v(e_1_5))], [of]).
john(relation_d_une_autre_preposition, [nom(v(e_1_1), ['JOHN OF GOD']), relation(v(e_1_1), near, v(e_1_5))], [of]).
% le gouverneur a sa propre variable : rien ne change (la relation doit partir d'elle)
john(gouverneur_avec_variable_relation_du_compose, [nom(v(e_1_1), ['JOHN OF GOD']), type(v(e_1_3), god), relation(v(e_1_1), of, v(e_1_5))], [of]).
john(gouverneur_avec_variable_sa_relation, [nom(v(e_1_1), ['JOHN OF GOD']), type(v(e_1_3), god), relation(v(e_1_3), of, v(e_1_5))], []).
% deux atomes représentent l'occurrence : lecture stricte
john(deux_atomes_possibles, [nom(v(e_1_1), ['JOHN OF GOD']), nom(v(e_1_7), ['JOHN OF GOD']), relation(v(e_1_1), of, v(e_1_5))], [of]).
% aucun atome ne représente « God » : il est dans le reste, et les deux « of » aussi
john(aucun_atome, [nom(v(e_1_1), ['JOHN']), relation(v(e_1_1), of, v(e_1_5))], [of, 'God', of]).

% le même point avec un type composé : « maid of honour of queen »
s_maid([M, w(of, of, 'ADP', [], 3, case), H, w(of, of, 'ADP', [], 5, case), Q]) :-
    n(maid, 0, root, M), n(honour, 1, nmod, H), n(queen, 3, nmod, Q).
maid(type_compose_unique, [type(v(e_1_1), 'maid of honour'), type(v(e_1_5), queen), relation(v(e_1_1), of, v(e_1_5))], []).
maid(type_compose_sans_lien, [type(v(e_1_1), 'maid of honour'), type(v(e_1_5), queen)], [of]).

:- begin_tests(v081_m2, [setup(morphologie_en_place), cleanup(morphologie_retiree)]).

test(john_of_god, [forall(john(Cas, As0, Att))]) :-
    s_john(Ws), a_john(A), append(As0, A, As), verifier_reste(Cas, en, Ws, As, Att).
test(type_compose, [forall(maid(Cas, As, Att))]) :- s_maid(Ws), verifier_reste(Cas, en, Ws, As, Att).
% limite écrite (v0.8.1) : la relation portée par le sujet du verbe gouverneur ne couvre pas
test(limite_man_sitting_on_horse) :-
    n(man, 0, root, N), vb(sit, 1, acl, V), p(on, 4, P), n(horse, 2, obl, H),
    verifier_reste(sujet_du_verbe, en, [N, V, P, H],
                   [type(v(e_1_1), man), evenement(v(v_1_2), sit), type(v(e_1_4), horse), relation(v(e_1_1), on, v(e_1_4))], [on]).
% propriété à graines : l'état du gouverneur et l'origine de la relation, sur des noms et des prépositions tirés au sort
test(propriete_a_graines, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (v081 M2 referent) : ~w~n", [G]), set_random(seed(G)),
    forall(between(1, 150, K), ( ligne_referent(Ws, As, Att), verifier_reste(referent(G, K), en, Ws, As, Att) )).

:- end_tests(v081_m2).

% « X of Y P Z , man » : Y gouverne Z ; état de Y : porté par un composé unique, par deux, ou avec sa propre variable
ligne_referent(Ws, Atomes, Attendu) :-
    random_permutation(['Zog', 'Blim', 'Quor', 'Vash', 'Nelt', 'Korv'], [X, Y, Z|_]),
    random_member(P, [of, near, behind, under, on, in]),
    pn(X, 0, root, WX), pn(Y, 1, nmod, WY), pn(Z, 3, nmod, WZ), n(man, 1, appos, WM),
    Ws = [WX, w(of, of, 'ADP', [], 3, case), WY, w(P, P, 'ADP', [], 5, case), WZ, w(',', ',', 'PUNCT', [], 7, punct), WM],
    upcase_atom(Z, MZ), atomic_list_concat([X, of, Y], ' ', XY0), upcase_atom(XY0, XY),
    random_member(Etat, [unique, unique, deux, propre]),
    random_member(Source, [compose, propre, tiers, aucune]),
    Base = [nom(v(e_1_1), [XY]), nom(v(e_1_5), [MZ]), type(v(e_1_7), man)],
    (   Etat == deux -> E = [nom(v(e_1_7), [XY])] ; Etat == propre -> downcase_atom(Y, Yb), E = [type(v(e_1_3), Yb)] ; E = [] ),
    (   Source == compose -> R = [relation(v(e_1_1), P, v(e_1_5))]
    ;   Source == propre, Etat == propre -> R = [relation(v(e_1_3), P, v(e_1_5))]
    ;   Source == tiers, Etat \== deux -> R = [relation(v(e_1_7), P, v(e_1_5))]
    ;   R = [] ),
    append([Base, E, R], Atomes),
    (   Etat == unique, Source == compose -> Attendu = []
    ;   Etat == propre, Source == propre -> Attendu = []
    ;   Attendu = [P] ).

% ================================================================================================================================
% Les générateurs
% ================================================================================================================================

graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE', T), atom_number(T, G0), integer(G0) -> G = G0
    ;   get_time(Now), G is truncate(Now * 1000) mod 1000000000 ).
graines(Gs) :- graine_variable(G), Gs = [20261231, G].

% --- M1 : une tête dispensée, des membres ; le reste attendu est la liste exacte des membres jugés (v0.8.1) non couverts --------------------

% contexte(Genre, Debut, Atomes) : Debut se termine par la tête dispensée ; Fin = les mots après les membres (positions relatives)
tete_dispensee(Genre, Contexte, Tete, Gouv, Atomes) :-
    n(man, 0, root, Man), A1 = type(v(e_1_1), man),
    tete_dispensee_(Genre, Man, A1, Contexte, Tete, Gouv, Atomes).
tete_dispensee_(article, M, A, [M], w(the, the, 'DET', ['PronType'='Art'], 1, det), aucun, [A]).
tete_dispensee_(ponctuation, M, A, [M], w(';', ';', 'PUNCT', [], 1, punct), aucun, [A]).
tete_dispensee_(cc, M, A, [M, N], w(and, and, 'CCONJ', [], 2, cc), aucun, [A, type(v(e_1_2), dog)]) :- n(dog, 1, conj, N).
tete_dispensee_(aux, M, A, [M, V], w(is, be, 'AUX', [], 2, aux), aucun, [A, evenement(v(v_1_2), sit)]) :- vb(sit, 1, acl, V).
tete_dispensee_(cop, M, A, [M, N], w(is, be, 'AUX', [], 2, cop), aucun, [A, type(v(e_1_2), king)]) :- n(king, 1, acl, N).
tete_dispensee_(expletif, M, A, [M, V], w(there, there, 'PRON', [], 2, expl), aucun, [A, evenement(v(v_1_2), rain)]) :- vb(rain, 1, acl, V).
tete_dispensee_(completive(D), M, A, [M, S, R], w(that, that, 'SCONJ', [], 3, mark), aucun,
                [A, evenement(v(v_1_2), say), evenement(v(v_1_3), rain)]) :- vb(say, 1, acl, S), vb(rain, 2, D, R).
tete_dispensee_(relatif, M, A, [M, V], w(who, who, 'PRON', ['PronType'='Rel'], 2, nsubj), aucun, [A, evenement(v(v_1_2), bark)]) :-
    vb(bark, 1, 'acl:relcl', V).
tete_dispensee_(frequence, M, A, [M, V], w(often, often, 'ADV', [], 2, advmod), aucun, [A, evenement(v(v_1_2), sit)]) :- vb(sit, 1, acl, V).

genre_de_tete(G) :-
    random_member(G0, [article, ponctuation, cc, aux, cop, expletif, completive, relatif, frequence]),
    ( G0 == completive -> random_member(D, [ccomp, xcomp, csubj]), G = completive(D) ; G = G0 ).

% un membre : forme unique par rang ; Sort = juge (couvert, sinon nommé) ou herite (classe que le principe dispense)
espece('NOUN', 'NOUN', [], juge).          espece('PROPN', 'PROPN', [], juge).        espece('VERB', 'VERB', [], juge).
espece('ADJ', 'ADJ', [], juge).            espece('NUM', 'NUM', [], juge).            espece('ADV', 'ADV', [], juge).
espece('X', 'X', [], juge).                espece('INTJ', 'INTJ', [], juge).          espece('SYM', 'SYM', [], juge).
espece('PRON', 'PRON', ['PronType'='Prs'], juge).                                     espece('DET', 'DET', ['PronType'='Dem'], juge).
espece(part_neg, 'PART', ['Polarity'='Neg'], juge).
espece(article, 'DET', ['PronType'='Art'], herite).                                   espece(relatif, 'PRON', ['PronType'='Rel'], herite).
espece('ADP', 'ADP', [], herite).          espece('CCONJ', 'CCONJ', [], herite).      espece('SCONJ', 'SCONJ', [], herite).
espece('AUX', 'AUX', [], herite).          espece('PART', 'PART', [], herite).        espece('PUNCT', 'PUNCT', [], herite).

membre(K, IT, IM, Rel, w(F, F, U, Tr, IT, Rel), Couvert, IM, U, Sort) :-
    findall(E-U0-Tr0-S0, espece(E, U0, Tr0, S0), Especes), random_member(_-U-Tr-Sort, Especes),
    ( U == 'NUM' -> N is 20 + K, atom_number(F, N) ; U == 'PUNCT' -> nth1(K, ['.', ',', ';', ':', '!'], F)
    ; U == 'SYM' -> nth1(K, ['%', '#', '+', '=', '&'], F)
    ; nth1(K, [zog, blim, quor, vash, nelt], F) ),
    ( Sort == herite -> Couvert = non ; random_member(Couvert, [oui, non, non]) ).

ligne_m1(Ws, Atomes, Attendu) :-
    genre_de_tete(G), tete_dispensee(G, Debut, Tete, _, A0),
    length(Debut, ND), IT is ND + 1,
    random_between(1, 4, NM), numlist(1, NM, Ks),
    random_member(Rel, [flat, 'flat:name', 'flat:foreign', fixed]),
    maplist({IT, Rel}/[K, W, Extra]>>( IM is IT + K, membre(K, IT, IM, Rel, W, C, IM, U, Sort),
                                       Extra = m(IM, W, C, U, Sort) ), Ks, Membres, Infos),
    append([Debut, [Tete], Membres], Ws),
    findall(A, ( member(m(I, w(F, _, _, _, _, _), oui, U, _), Infos), atome_couvrant(U, I, F, A) ), Couvrants),
    append(A0, Couvrants, Atomes),
    findall(F, member(m(_, w(F, _, _, _, _, _), non, _, juge), Infos), Attendu).
atome_couvrant('VERB', I, F, A) :- !, ev(I, F, A).
atome_couvrant(_, I, F, A) :- t(I, F, A).

% témoin généré : la tête de l'unité est un nom : représentée, rien n'est nommé ; non représentée, tous ses mots le sont (inchangé)
ligne_temoin_unite(Ws, Atomes, Attendu) :-
    random_between(1, 4, NM), numlist(1, NM, Ks), random_member(Rel, [flat, fixed, 'flat:name']),
    maplist({Rel}/[K, w(F, F, 'PROPN', [], 2, Rel)]>>nth1(K, [zog, blim, quor, vash], F), Ks, Membres),
    findall(F, member(w(F, _, _, _, _, _), Membres), Fs),
    random_member(Tete, [representee, perdue]),
    n(man, 0, root, M), pn(rex, 1, appos, R),
    append([M, R], Membres, Ws),
    (   Tete == representee -> Atomes = [type(v(e_1_1), man), type(v(e_1_2), rex)], Attendu = []
    ;   Atomes = [type(v(e_1_1), man)], Attendu = [rex|Fs] ).

% --- M2 : un arbre de noms, de verbes et de compléments à adposition ; des atomes au hasard ; l'oracle vient de la v0.8 ----------------------

prepositions([with, near, behind, under, on, in, over, beside, before, after]).
noms_fabriques([man, dog, cat, horse, king, tree, child, bird, fish, lion, rose, ship]).
verbes_fabriques([sit, bark, fight, sleep, run, sing]).

% noeud(I, Genre, Gouverneur, Prep, Lemme) : Genre = nom | verbe ; Gouverneur = 0 (racine) ; Prep = aucune (pas de `case`)
arbre_m2(Noeuds) :-
    noms_fabriques([N1|Noms]), verbes_fabriques(Verbes), prepositions(Ps0), random_permutation(Ps0, Ps),
    random_between(2, 7, NB),
    etendre(NB, 2, Noms, Verbes, Ps, [noeud(1, nom, 0, aucune, N1)], Noeuds).
etendre(0, _, _, _, _, A, A) :- !.
etendre(K, I, Noms, Verbes, Ps, A0, A) :-
    K1 is K - 1,
    findall(J, member(noeud(J, nom, _, _, _), A0), Js),
    (   random_between(1, 3, 1), Verbes = [V|Verbes1]
    ->  random_member(G, Js), append(A0, [noeud(I, verbe, G, aucune, V)], A1), I1 is I + 1,
        etendre(K1, I1, Noms, Verbes1, Ps, A1, A)
    ;   Noms = [N|Noms1], Ps = [P|Ps1],
        findall(G, member(noeud(G, _, _, _, _), A0), Gs), random_member(G, Gs),
        C is I, I2 is I + 2, H is I + 1,
        append(A0, [noeud(H, nom, G, P-C, N)], A1),
        etendre(K1, I2, Noms1, Verbes, Ps1, A1, A)
    ).

% les mots de l'arbre : pour un complément, l'adposition (position C) puis le nom (position C + 1)
mots_de_l_arbre(Noeuds, Ws) :- maplist(mots_du_noeud(Noeuds), Noeuds, Wss), append(Wss, Ws).
mots_du_noeud(_, noeud(_, nom, 0, aucune, L), [w(L, L, 'NOUN', [], 0, root)]) :- !.
mots_du_noeud(_, noeud(_, verbe, G, aucune, L), [w(L, L, 'VERB', [], G, acl)]) :- !.
mots_du_noeud(Noeuds, noeud(H, nom, G, P-_, L), [w(P, P, 'ADP', [], H, case), w(L, L, 'NOUN', [], G, Dep)]) :-
    memberchk(noeud(G, Genre, _, _, _), Noeuds), ( Genre == verbe -> Dep = obl ; Dep = nmod ).

var_de(Noeuds, I, V) :- memberchk(noeud(I, Genre, _, _, _), Noeuds), var_genre(Genre, I, V).
var_genre(nom, I, V) :- ent(I, V).
var_genre(verbe, I, V) :- evt(I, V).
atome_de_noeud(noeud(I, nom, _, _, L), A) :- t(I, L, A).
atome_de_noeud(noeud(I, verbe, _, _, L), A) :- ev(I, L, A).

% un lien au hasard autour du complément H
lien(Noeuds, noeud(H, nom, G, P-_, _), A) :-
    var_de(Noeuds, G, XG), ent(H, XH),
    findall(O, ( member(noeud(O, nom, _, _, _), Noeuds), O \== H, O \== G ), Autres),
    findall(E, ( member(noeud(E, verbe, _, _, _), Noeuds), E \== G ), Evs),
    ( memberchk(noeud(G, Genre, _, _, _), Noeuds) -> true ),
    random_member(Sorte, [rel_gouv, rel_gouv, meme_gouv, role_gouv, rel_autre, rel_inverse, rel_prep, meme_autre, role_autre,
                          role_cible_autre]),
    lien_(Sorte, l(Genre, XG, XH, P, Autres, Evs), A).
lien_(rel_gouv, l(_, XG, XH, P, _, _), relation(XG, P, XH)).
lien_(meme_gouv, l(nom, XG, XH, _, _, _), A) :- random_member(A, [meme(XH, XG), meme(XG, XH)]).
lien_(role_gouv, l(verbe, XG, XH, _, _, _), role(XG, patient, XH)).
lien_(rel_autre, l(_, _, XH, P, Autres, _), relation(XO, P, XH)) :- Autres \== [], random_member(O, Autres), ent(O, XO).
lien_(rel_inverse, l(_, XG, XH, P, _, _), relation(XH, P, XG)).
lien_(rel_prep, l(_, XG, XH, _, _, _), relation(XG, of, XH)).
lien_(meme_autre, l(_, _, XH, _, Autres, _), meme(XH, XO)) :- Autres \== [], random_member(O, Autres), ent(O, XO).
lien_(role_autre, l(_, _, XH, _, _, Evs), role(XE, agent, XH)) :- Evs \== [], random_member(E, Evs), evt(E, XE).
lien_(role_cible_autre, l(verbe, XG, _, _, Autres, _), role(XG, patient, XO)) :- Autres \== [], random_member(O, Autres), ent(O, XO).

% l'oracle de la v0.8 (M2), sur l'ensemble des atomes : le complément H est relié à son gouverneur G par la préposition P
relie(Noeuds, Atomes, noeud(H, nom, G, P-_, _)) :-
    var_de(Noeuds, G, XG), ent(H, XH),
    memberchk(noeud(G, Genre, _, _, _), Noeuds),
    (   memberchk(relation(XG, P, XH), Atomes)
    ;   Genre == nom, ( memberchk(meme(XH, XG), Atomes) ; memberchk(meme(XG, XH), Atomes) )
    ;   Genre == verbe, memberchk(role(XG, _, XH), Atomes)
    ), !.

complement(noeud(_, nom, _, _-_, _)).

% la lecture LARGE, que la spécification ne décide pas : par fermeture des identités `meme`. Une ligne où un complément est relié au large
% sans l'être au sens strict est écartée du domaine généré (la relation depuis le sujet d'un verbe gouverneur, elle, est décidée : v0.8.1)
identiques(Atomes, Xs0, Xs) :-
    (   member(meme(A, B), Atomes), ( memberchk(A, Xs0), \+ memberchk(B, Xs0), Y = B ; memberchk(B, Xs0), \+ memberchk(A, Xs0), Y = A )
    ->  identiques(Atomes, [Y|Xs0], Xs)
    ;   Xs = Xs0 ).
relie_au_large(Noeuds, Atomes, noeud(H, nom, G, P-_, _)) :-
    var_de(Noeuds, G, XG), ent(H, XH),
    identiques(Atomes, [XG], Refs), identiques(Atomes, [XH], Hs),
    (   member(Y, Hs), memberchk(Y, Refs)
    ;   member(X, Refs), member(Y, Hs), ( memberchk(relation(X, P, Y), Atomes) ; X = XG, memberchk(role(X, _, Y), Atomes) )
    ), !.

ligne_m2(Ws, Atomes, Attendu) :-
    essai_m2(Essai),
    ( Essai = l(Ws0, As0, Att0) -> Ws = Ws0, Atomes = As0, Attendu = Att0 ; ligne_m2(Ws, Atomes, Attendu) ).

essai_m2(Essai) :-
    arbre_m2(Noeuds), mots_de_l_arbre(Noeuds, Ws),
    maplist(atome_de_noeud, Noeuds, Base),
    include(complement, Noeuds, Cs),
    findall(A, ( member(C, Cs), random_between(0, 3, NL), between(1, NL, _), once(( lien(Noeuds, C, A) ; A = aucun )),
                 A \== aucun ), Liens0),
    list_to_set(Liens0, Liens), append(Base, Liens, Atomes),
    (   member(C1, Cs), \+ relie(Noeuds, Atomes, C1), relie_au_large(Noeuds, Atomes, C1)
    ->  Essai = non_decidee                                 % une autre ligne sera tirée
    ;   findall(P, ( member(C, Cs), \+ relie(Noeuds, Atomes, C), C = noeud(_, _, _, P-_, _) ), Attendu),
        Essai = l(Ws, Atomes, Attendu)
    ).

:- begin_tests(v08_generateurs, [setup(morphologie_en_place), cleanup(morphologie_retiree)]).

% le générateur lui-même : des positions cohérentes et des cas des deux sortes (garde de non-vacuité)
test(les_generateurs_ne_sont_pas_vides) :-
    set_random(seed(20261231)),
    findall(x-A, ( between(1, 200, _), ligne_m1(_, _, A) ), L1), include([x-A]>>(A \== []), L1, N1),
    findall(x-A2, ( between(1, 200, _), ligne_m2(_, _, A2) ), L2), include([x-A]>>(A \== []), L2, N2),
    include([x-A]>>(A == []), L2, V2),
    length(N1, K1), length(N2, K2), length(V2, K3),
    assertion(K1 > 100), assertion(K2 > 80), assertion(K3 > 20).

test(m1_unites_sous_tete_dispensee, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (v08 M1) : ~w~n", [G]), set_random(seed(G)),
    forall(between(1, 300, K), ( ligne_m1(Ws, As, Att), verifier_reste(m1(G, K), en, Ws, As, Att) )).
test(temoin_unites_sous_un_nom, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (v08 temoin unites) : ~w~n", [G]), set_random(seed(G)),
    forall(between(1, 100, K), ( ligne_temoin_unite(Ws, As, Att), verifier_reste(tu(G, K), en, Ws, As, Att) )).
test(m2_case_et_gouverneur, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (v08 M2) : ~w~n", [G]), set_random(seed(G)),
    forall(between(1, 500, K), ( ligne_m2(Ws, As, Att), verifier_reste(m2(G, K), en, Ws, As, Att) )).

:- end_tests(v08_generateurs).

% ================================================================================================================================
% Retrait pur, sur des lignes générées : corriger_complements/2 ne change que compilee -> partielle et les raisons
% ================================================================================================================================

ligne_de_compilation(K, Ws, Atomes, compilation(N, en, T, S, S, St, Rs, Fam), Attendu) :-
    ( random_between(0, 1, 0) -> ligne_m1(Ws, Atomes, Attendu) ; ligne_m2(Ws, Atomes, Attendu) ),
    atom_concat('F9V08_', K, N),
    random_member(St-Rs, [compilee-[], compilee-[lemme_corrige(a, b, c)], compilee-[recuperee(l11_verbe_seul)],
                          compilee-[renforcee(r), recuperee(autre)], partielle-[adjectif_perdu(x)], partielle-[],
                          non_prise_en_charge-[reference_textuelle], invalide-[exception(boum)], invalide-[echec]]),
    T = genre, Fam = genre-union,
    ( St == invalide -> S = aucune ; S = requete(N, et(Atomes)) ).

% l'attendu d'une ligne (§ 13.1 et I1) : seule compilee -> partielle ; les notes recuperee(_) ne sont retirées que dans ce cas
attendu_ligne(compilation(N, L, T, S, Ne, St0, Rs0, Fa), Reste, compilation(N, L, T, S, Ne, St, Rs, Fa)) :-
    (   Reste \== [], St0 == compilee
    ->  St = partielle, exclude([R]>>(R = recuperee(_)), Rs0, Rs1), append(Rs1, [complement_non_represente(Reste)], Rs)
    ;   Reste \== [], St0 == partielle
    ->  St = St0, append(Rs0, [complement_non_represente(Reste)], Rs)
    ;   St = St0, Rs = Rs0
    ).

verifier_retrait_pur(G, K) :-
    ligne_de_compilation(K, Ws, _, C0, Reste),
    C0 = compilation(N, L, _, _, _, _, _, _),
    mots_lus(Ws, Net, Ms),
    attendu_ligne(C0, Reste, Attendue),
    setup_call_cleanup(
        assertz(libelles_lus:partie(N, L, 1, propre, Net, [], [phrase(Ms)]), Ref),
        ( fidelite:corriger_complements([C0], [C]) -> true ; C = echec ),
        erase(Ref)),
    (   C =@= Attendue -> true
    ;   format(user_error, "~n  retrait pur, graine ~w ligne ~w, « ~w » :~n    avant   ~q~n    attendu ~q~n    obtenu  ~q~n",
               [G, K, Net, C0, Attendue, C]), fail ).

:- begin_tests(v08_retrait_pur, [setup(morphologie_en_place), cleanup(morphologie_retiree)]).

test(lignes_generees, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (v08 retrait pur) : ~w~n", [G]), set_random(seed(G)),
    forall(between(1, 400, K), verifier_retrait_pur(G, K)).

:- end_tests(v08_retrait_pur).

% ================================================================================================================================
% M4 : la valeur précédente de definitions_langue est retrouvée à la sortie de bilan_des_mots/5
% ================================================================================================================================

% une analyse avec un advmod, pour que la ressource de fréquence (D1) soit consultée
s_m4([N, V, A]) :- n(man, 0, root, N), vb(sit, 1, acl, V), A = w(often, often, 'ADV', [], 2, advmod).
a_m4([type(v(e_1_1), man), evenement(v(v_1_2), sit)]).

% issue(Sorte, L) : ce que rend l'appel ; la valeur de definitions_langue est lue aussitôt après
appel_bilan(bilan, succes, L, V) :-
    s_m4(Ws), a_m4(As), phrases_de(Ws, Ph),
    bilan_mots:bilan_des_mots(L, genre, Ph, As, B), b_getval(definitions_langue, V), is_list(B).
appel_bilan(reste, succes, L, V) :-
    s_m4(Ws), a_m4(As), phrases_de(Ws, Ph),
    bilan_mots:reste_non_represente(L, genre, Ph, As, R), b_getval(definitions_langue, V), is_list(R).
% échec : le Bilan demandé n'est pas celui du libellé
appel_bilan(bilan, echec, L, V) :-
    s_m4(Ws), a_m4(As), phrases_de(Ws, Ph),
    ( bilan_mots:bilan_des_mots(L, genre, Ph, As, [pas_ce_bilan]) -> fail ; b_getval(definitions_langue, V) ).
appel_bilan(reste, echec, L, V) :-
    s_m4(Ws), a_m4(As), phrases_de(Ws, Ph),
    ( bilan_mots:reste_non_represente(L, genre, Ph, As, [pas_ce_reste]) -> fail ; b_getval(definitions_langue, V) ).
% exception : la ressource de fréquence lève, au milieu du bilan
appel_bilan(Sorte, exception, L, V) :-
    s_m4(Ws), a_m4(As), phrases_de(Ws, Ph),
    setup_call_cleanup(
        wrap_predicate(necessaire_separee:frequence(_, _), v08f, _, throw(panne_v08)),
        catch(( appel_predicat(Sorte, L, Ph, As), Leve = non ), panne_v08, Leve = oui),
        unwrap_predicate(necessaire_separee:frequence/2, v08f)),
    assertion(Leve == oui),
    b_getval(definitions_langue, V).
appel_predicat(bilan, L, Ph, As) :- bilan_mots:bilan_des_mots(L, genre, Ph, As, _).
appel_predicat(reste, L, Ph, As) :- bilan_mots:reste_non_represente(L, genre, Ph, As, _).

verifier_restauration(Sorte, Issue, Avant, L) :-
    b_setval(definitions_langue, Avant),
    (   appel_bilan(Sorte, Issue, L, Apres) -> true ; Apres = pas_d_issue ),
    (   Apres == Avant -> true
    ;   format(user_error, "~n  M4 ~w ~w : valeur precedente ~q, langue du bilan ~q, valeur a la sortie ~q~n", [Sorte, Issue, Avant, L, Apres]), fail ).

:- begin_tests(v08_m4, [setup(morphologie_en_place), cleanup(morphologie_retiree)]).

test(restauree_apres_un_succes,
     [forall((member(Sorte, [bilan, reste]), member(Avant-L, [fr-en, en-fr, sentinelle-en]))), nondet]) :-
    verifier_restauration(Sorte, succes, Avant, L).
test(restauree_apres_un_echec, [forall((member(Sorte, [bilan, reste]), member(Avant-L, [fr-en, en-fr]))), nondet]) :-
    verifier_restauration(Sorte, echec, Avant, L).
test(restauree_apres_une_exception, [forall((member(Sorte, [bilan, reste]), member(Avant-L, [fr-en, en-fr]))), nondet]) :-
    verifier_restauration(Sorte, exception, Avant, L).
% limite : la valeur précédente est la langue du bilan elle-même
test(meme_langue_avant_et_pendant, [nondet]) :- verifier_restauration(bilan, succes, fr, fr).
% limite : la valeur précédente vient de nb_setval/2
test(valeur_posee_sans_retour_arriere) :-
    thread_create(( nb_setval(definitions_langue, sentinelle), once(appel_bilan(bilan, succes, fr, V)) -> thread_exit(V) ; thread_exit(echec) ),
                  Id, []),
    thread_join(Id, Issue), assertion(Issue == exited(sentinelle)).
% limite : aucune valeur avant l'appel (fil neuf) : la langue du bilan ne reste pas en place
test(aucune_valeur_avant) :-
    thread_create(( s_m4(Ws), a_m4(As), phrases_de(Ws, Ph), bilan_mots:bilan_des_mots(fr, genre, Ph, As, _),
                    ( nb_current(definitions_langue, V) -> thread_exit(valeur(V)) ; thread_exit(aucune) ) ), Id, []),
    thread_join(Id, Issue), assertion(Issue \== exited(valeur(fr))), assertion(Issue = exited(_)).
test(propriete_a_graines, [forall((graines(Gs), member(G, Gs))), nondet]) :-
    format(user_error, "graine (v08 M4) : ~w~n", [G]), set_random(seed(G)),
    forall(between(1, 100, _),
           ( random_member(Sorte, [bilan, reste]), random_member(Issue, [succes, succes, echec, exception]),
             random_member(Avant, [en, fr, de, sentinelle, f(x, "y"), 3]), random_member(L, [en, fr]),
             verifier_restauration(Sorte, Issue, Avant, L) )).

:- end_tests(v08_m4).

% ================================================================================================================================
% M5 : D5 quand compiler/3 rend la requête `invalide` par une exception ou un échec absorbés
% ================================================================================================================================

% compiler/3 rend la compilation de statut Sq et de raisons Raisons (ni suffisante ni nécessaire)
avec_requete(Sq, Raisons, But) :-
    setup_call_cleanup(
        ( nb_setval(v08_requete, Sq-Raisons),
          wrap_predicate(requetes_iconclass:compiler(N, L, C), v08c, _, user:requete_v08(N, L, C)) ),
        once(But),
        unwrap_predicate(requetes_iconclass:compiler/3, v08c)).
requete_v08(N, L, compilation(N, L, classe, aucune, aucune, Sq, Raisons, classe-aucune)) :- nb_getval(v08_requete, Sq-Raisons).

examiner(St0, Rs0, Sq, Raisons, R) :-
    avec_requete(Sq, Raisons,
        catch(( fidelite:corriger_statut_de_definition('d.c.x.1', en, St0, Rs0, St, Rs, Examen)
              -> R = rendu(St, Rs, Examen) ; R = echec ), X, R = leve(X))).

% l'attendu d'un examen impossible (v0.7, repris par M5)
apres_examen_impossible(compilee, Rs0, Raison, partielle, Rs) :- exclude([R]>>(R = recuperee(_)), Rs0, Rs1), append(Rs1, [Raison], Rs).
apres_examen_impossible(partielle, Rs0, Raison, partielle, Rs) :- append(Rs0, [Raison], Rs).

% attendu_d5(+St0, +Rs0, +Sq, +Raisons, -Attendu) : M5
attendu_d5(St0, Rs0, invalide, Raisons, rendu(St, Rs, requete_en_erreur(E))) :- memberchk(exception(E), Raisons), !,
    apres_examen_impossible(St0, Rs0, detecteur_en_erreur(fcr, E), St, Rs).
attendu_d5(St0, Rs0, invalide, Raisons, rendu(St, Rs, requete_en_echec)) :- memberchk(echec, Raisons), !,
    apres_examen_impossible(St0, Rs0, detecteur_en_echec(fcr), St, Rs).
attendu_d5(St0, Rs0, Sq, _, rendu(St0, Rs0, requete_non_compilee(Sq))).

verifier_m5(St0, Rs0, Sq, Raisons) :-
    attendu_d5(St0, Rs0, Sq, Raisons, Attendu),
    examiner(St0, Rs0, Sq, Raisons, R),
    (   R =@= Attendu -> true
    ;   format(user_error, "~n  M5, definition ~w ~q, requete ~w ~q :~n    attendu ~q~n    obtenu  ~q~n", [St0, Rs0, Sq, Raisons, Attendu, R]), fail ).

exception_absorbee(error(existence_error(ressource, lexique), context(essai/0, _))).
exception_absorbee(error(type_error(integer, a), context(essai/0, detail))).
exception_absorbee(error(coordination_mal_formee('43C7123'-fr), context(appliquer_coordination/3, _))).
exception_absorbee(boum).

% --- de bout en bout : compiler_/7 lève ou échoue, le vrai compiler/3 rend `invalide`, D5 examine ------------------------------------

exception_de_bout_en_bout(error(existence_error(ressource, lexique), context(essai/0, _))).

reel_avec_compiler_(Issue, But) :-
    setup_call_cleanup(
        ( nb_setval(v08_issue, Issue),
          wrap_predicate(sujets:morphologie_exigee, v08r, _, true),
          wrap_predicate(requetes_iconclass:controler_morphologie, v08r, _, true),
          wrap_predicate(requetes_iconclass:pas_pris_en_charge(_, _, _), v08r, _, fail),
          wrap_predicate(definitions:type_libelle(_, T), v08r, _, T = classe),
          wrap_predicate(requetes_iconclass:compiler_(_, _, _, Ty, F, Fn, Rs), v08r, _, user:compiler_v08(Ty, F, Fn, Rs)) ),
        once(But),
        forall(member(P, [ sujets:morphologie_exigee/0, requetes_iconclass:controler_morphologie/0, requetes_iconclass:pas_pris_en_charge/3,
                           definitions:type_libelle/2, requetes_iconclass:compiler_/7 ]),
               ignore(unwrap_predicate(P, v08r)))).
compiler_v08(Type, F, Fn, Rs) :-
    nb_getval(v08_issue, Issue),
    compiler_v08_(Issue, Type, F, Fn, Rs).
compiler_v08_(leve(E), _, _, _, _) :- throw(E).
compiler_v08_(echoue, _, _, _, _) :- fail.
compiler_v08_(rend(Raisons), classe, aucune, aucune, Raisons).

:- begin_tests(v08_m5).

test(exception_absorbee,
     [forall((member(St0-Rs0, [compilee-[], compilee-[lemme_corrige(a, b, c)], partielle-[adjectif_perdu(a), x]]), exception_absorbee(E)))]) :-
    verifier_m5(St0, Rs0, invalide, [exception(E)]).
test(echec_absorbe, [forall(member(St0-Rs0, [compilee-[], partielle-[adjectif_perdu(a), x]]))]) :-
    verifier_m5(St0, Rs0, invalide, [echec]).
% limite : les notes recuperee(_) d'une compilee qui devient partielle sont retirées
test(notes_de_recuperation_retirees, [forall(member(Raisons, [[exception(boum)], [echec]]))]) :-
    verifier_m5(compilee, [a, recuperee(l11_verbe_seul), b, recuperee(autre)], invalide, Raisons).
% témoins : les autres requêtes non compilées restent requete_non_compilee, sans raison
test(temoin_autre_requete_non_compilee,
     [forall((member(St0-Rs0, [compilee-[], partielle-[x]]),
              member(Sq-Raisons, [ invalide-[mal_formee([variable_libre])], invalide-[], invalide-[construction_x],
                                   invalide-[exception], invalide-[echec_de_lecture],
                                   partielle-[x], partielle-[adjectif_perdu(a)],
                                   partielle-[detecteur_en_erreur(c1, boum)], partielle-[detecteur_en_echec(c15)],
                                   non_prise_en_charge-[reference_textuelle], non_prise_en_charge-[pas_de_lecture] ])))]) :-
    verifier_m5(St0, Rs0, Sq, Raisons).
% limite : `exception(_)` ou `echec` imbriqués, ou sur une requête qui n'est pas `invalide`, ne sont pas l'exception absorbée de M5
test(temoin_raison_imbriquee_ou_statut_partiel,
     [forall(member(Sq-Raisons, [ invalide-[mal_formee([exception(x)])], invalide-[mal_formee([echec])],
                                  partielle-[exception(x)], partielle-[echec], non_prise_en_charge-[echec] ]))]) :-
    verifier_m5(compilee, [], Sq, Raisons).
% témoin : une définition ni compilee ni partielle n'est pas examinée
test(temoin_statut_non_examine,
     [forall((member(St0, [non_prise_en_charge, invalide]), member(Raisons, [[exception(boum)], [echec]])))]) :-
    examiner(St0, [y], invalide, Raisons, R), assertion(R == rendu(St0, [y], non_demande)).
% une erreur de ressource ou une règle hors registre ABSORBÉE : la spécification ne dit pas s'il faut relancer (v0.7.1) ou rendre
% l'examen impossible (v0.8) ; dans les deux cas la définition n'est pas rendue inchangée
test(ressource_ou_hors_registre_absorbee_jamais_inchangee,
     [forall((member(St0, [compilee, partielle]),
              member(E, [ error(resource_error(memory), _), error(resource_error(stack), context(a/0, plein)),
                          error(renforcement(regle_hors_registre(r_essai)), _) ])))]) :-
    examiner(St0, [a], invalide, [exception(E)], R),
    (   R = leve(_) -> true
    ;   R = rendu(partielle, Rs, requete_en_erreur(_)), Rs \== [a] -> true
    ;   format(user_error, "~n  M5, ~w, requete invalide [exception(~q)] : obtenu ~q~n", [St0, E, R]), fail ).

% propriété à graines : retrait pur de D5 sur des lignes et des requêtes au hasard
test(propriete_a_graines, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (v08 M5) : ~w~n", [G]), set_random(seed(G)),
    forall(between(1, 400, _),
           ( random_member(St0, [compilee, partielle]),
             ( St0 == compilee -> random_member(Rs0, [[], [a], [a, b(c)], [recuperee(r)], [a, recuperee(r), b]])
             ; random_member(Rs0, [[], [a], [adjectif_perdu(x), b]]) ),
             requete_au_hasard(Sq, Raisons),
             verifier_m5(St0, Rs0, Sq, Raisons) )).

% hors du domaine généré : ce que la v0.7.1 et R3 bis relancent (ressource, règle hors registre), traité à part ci-dessus ; une erreur à formel
% libre (error(_, C)) aussi, parce que renforcement:relancer_si_hors_registre/1 l'unifie avec une règle hors registre
requete_au_hasard(Sq, Raisons) :-
    random_member(Forme, [exception, exception, echec, autre_invalide, partielle, non_prise]),
    requete_de_forme(Forme, Sq, Raisons).
requete_de_forme(exception, invalide, [exception(E)]) :- terme_au_hasard(3, E).
requete_de_forme(echec, invalide, [echec]).
requete_de_forme(autre_invalide, invalide, [R]) :- terme_au_hasard(2, X), random_member(R, [mal_formee(X), raison(X), detecteur_en_erreur(c1, X)]).
requete_de_forme(partielle, partielle, [R]) :- terme_au_hasard(2, X), random_member(R, [x(X), exception(X), echec]).
requete_de_forme(non_prise, non_prise_en_charge, [R]) :- random_member(R, [reference_textuelle, construction_negative(no), echec]).
terme_au_hasard(P, T) :-
    (   P > 0, random_between(1, 3, 1)
    ->  P1 is P - 1, terme_au_hasard(P1, A), terme_au_hasard(P1, B), random_member(T, [f(A), g(A, B), [A, B], error(f(A), B)])
    ;   random_member(T, [boum, echec, 7, "panne", exception, _, error(evaluation_error(zero_divisor), context(essai/0, _))])
    ).

% --- de bout en bout : compiler_/7 lève ou échoue, le vrai compiler/3 rend `invalide`, D5 examine ------------------------------------

verifier_bout_en_bout(St0, Rs0, Issue, RequeteAttendue, Attendu) :-
    reel_avec_compiler_(Issue,
        ( requetes_iconclass:compiler('d.c.x.1', en, compilation(_, _, _, _, _, Sq, Rq, _)),
          catch(( fidelite:corriger_statut_de_definition('d.c.x.1', en, St0, Rs0, St, Rs, Examen)
                -> R = rendu(St, Rs, Examen) ; R = echec ), X, R = leve(X)) )),
    assertion(Sq-Rq =@= RequeteAttendue),                 % précondition du montage : ce que compiler/3 rend
    (   R =@= Attendu -> true
    ;   format(user_error, "~n  M5 de bout en bout, ~w ~q, ~q :~n    attendu ~q~n    obtenu  ~q~n", [St0, Rs0, Issue, Attendu, R]), fail ).

% le contre-exemple de la revue D5 (ce_exception_absorbee.pl)
test(contre_exemple_exception_absorbee, [forall(member(St0, [compilee, partielle]))]) :-
    exception_de_bout_en_bout(E), apres_examen_impossible(St0, [], detecteur_en_erreur(fcr, E), St, Rs),
    verifier_bout_en_bout(St0, [], leve(E), invalide-[exception(E)], rendu(St, Rs, requete_en_erreur(E))).
test(echec_dans_compiler_, [forall(member(St0, [compilee, partielle]))]) :-
    apres_examen_impossible(St0, [], detecteur_en_echec(fcr), St, Rs),
    verifier_bout_en_bout(St0, [], echoue, invalide-[echec], rendu(St, Rs, requete_en_echec)).
test(temoin_invalide_d_une_autre_raison) :-
    verifier_bout_en_bout(compilee, [], rend([construction_x]), invalide-[construction_x],
                          rendu(compilee, [], requete_non_compilee(invalide))).

:- end_tests(v08_m5).

% ================================================================================================================================
% M5 : compiler_definitions.pl sans l'option ne s'arrête pas pour ces examens (et s'arrête toujours pour une exception non absorbée)
% ================================================================================================================================

% d.S.M.K : S = c (compilee) | p (partielle) ; M = absexc (compiler_/7 lève), absres (compiler_/7 lève une erreur de ressource), absech
% (compiler_/7 échoue), autre (invalide d'une autre raison), levee (compiler/3 lève), partreq (requête partielle)
profil_v08(N, S, M) :- atomic_list_concat([d, S, M, _], '.', N).
statut_v08(c, compilee, []).
statut_v08(p, partielle, [adjectif_perdu(vieux)]).

installer_les_doublures_v08 :-
    wrap_predicate(oedipamaas:charger_base(_), v08d, _, true),
    wrap_predicate(sujets:morphologie_exigee, v08d, _, true),
    wrap_predicate(requetes_iconclass:controler_morphologie, v08d, _, true),
    wrap_predicate(requetes_iconclass:pas_pris_en_charge(_, _, _), v08d, _, fail),
    wrap_predicate(definitions:type_libelle(_, T), v08d, _, T = classe),
    wrap_predicate(definitions:definition(Nd, _, Def), v08d, _, Def = def_essai(Nd)),
    wrap_predicate(compilation:statut(Ns, _, _, St, Rs), v08d, _, user:statut_d_essai_v08(Ns, St, Rs)),
    wrap_predicate(compilation:mots_de_definition(_, Ws), v08d, _, Ws = []),
    wrap_predicate(empreinte_code:controler_coordination_du_produit(_, _), v08d, _, true),
    wrap_predicate(empreinte_code:ecrire_empreinte_du_programme(_, _, _, _), v08d, _, true),
    wrap_predicate(requetes_iconclass:compiler_(N1, _, _, Ty, F, Fn, Rsc), v08d, _, user:compiler_d_essai_v08(N1, Ty, F, Fn, Rsc)),
    wrap_predicate(requetes_iconclass:compiler(N2, L2, C2), v08d, Vrai, user:requete_d_essai_v08(N2, L2, C2, Vrai)).
statut_d_essai_v08(N, St, Rs) :- profil_v08(N, S, _), statut_v08(S, St, Rs).
compiler_d_essai_v08(N, Type, F, Fn, Rs) :-
    profil_v08(N, _, M),
    (   M == absexc -> exception_de_bout_en_bout(E), throw(E)
    ;   M == absres -> throw(error(resource_error(memory), _))
    ;   M == absech -> fail
    ;   Type = classe, F = aucune, Fn = aucune, Rs = [construction_x] ).
requete_d_essai_v08(N, L, C, Vrai) :-
    profil_v08(N, _, M),
    (   M == levee -> throw(error(type_error(integer, a), context(essai/0, _)))
    ;   M == partreq -> C = compilation(N, L, classe, aucune, aucune, partielle, [x], classe-aucune)
    ;   call(Vrai) ).

racine_v08(R) :- v08_dossier(D), atom_concat(D, '/../..', R0), absolute_file_name(R0, R).

ecrire_termes(F, Termes) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
        ( format(S, ":- encoding(utf8).~n", []), forall(member(T, Termes), ( write_canonical(S, T), format(S, ".~n", []) )) ),
        close(S)).
lire_termes(F, Ts) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_flux(S, Ts), close(S)).
lire_flux(S, Ts) :-
    read_term(S, T, []),
    (   T == end_of_file -> Ts = [] ; T = (:- _) -> lire_flux(S, Ts) ; Ts = [T|R], lire_flux(S, R) ).

% compiler_definitions(+Option, +Notations, -r(Code, Erreur, Texte, Statuts)) sur une base factice, dans un processus à part
compiler_definitions_v08(Option, Ns, r(Code, Err, Texte, Statuts)) :-
    tmp_file(v08, D), make_directory(D),
    setup_call_cleanup(
        true,
        (   findall(partie(N, en, 1, propre, essai, [], []), member(N, Ns), Ps),
            directory_file_path(D, 'libelles_lus.pl', Lus), ecrire_termes(Lus, [(:- module(libelles_lus, [partie/7]))|Ps]),
            directory_file_path(D, 'ressources.pl', Res), ecrire_termes(Res, []), qcompile(Res),
            v08_dossier(Dt), directory_file_path(Dt, 'test_fcr_v08.pl', Ici),
            directory_file_path(D, 'doublures.pl', Doublures),
            ecrire_termes(Doublures, [(:- ensure_loaded(Ici)), (:- installer_les_doublures_v08)]),
            racine_v08(Racine), directory_file_path(Racine, 'outils/definitions/compiler_definitions.pl', Prog),
            ( Option == avec -> Args = [D, '--coordination-classes'] ; Args = [D] ),
            directory_file_path(D, 'erreur.txt', FErr),
            setup_call_cleanup(
                open(FErr, write, SE, [encoding(utf8)]),
                ( process_create(path(swipl), [Doublures, Prog, '--'|Args],
                                 [stdin(null), stdout(null), stderr(stream(SE)), process(P), environment(['LANG'='C.UTF-8'])]),
                  process_wait(P, Statut, []) ),
                close(SE)),
            ( Statut = exit(Code) -> true ; Code = Statut ),
            read_file_to_string(FErr, Err, [encoding(utf8)]),
            directory_file_path(D, 'definitions_index.pl', Index),
            (   exists_file(Index)
            ->  read_file_to_string(Index, Texte, [encoding(utf8)]), lire_termes(Index, Ts),
                findall(N-St-Rs, member(statut(N, en, St, Rs), Ts), Statuts)
            ;   Texte = absent, Statuts = []
            )
        ),
        delete_directory_and_contents(D)).

% le contexte d'une erreur écrite n'est pas fixé : on ne garde que le terme formel
normaliser(N-St-Rs0, N-St-Rs) :- maplist(normaliser_raison, Rs0, Rs).
normaliser_raison(detecteur_en_erreur(fcr, error(F, _)), detecteur_en_erreur(fcr, F)) :- !.
normaliser_raison(R, R).

ligne_attendue_v08(N, N-St-Rs) :-
    profil_v08(N, S, M), statut_v08(S, St0, Rs0),
    (   M == absexc -> apres_examen_impossible(St0, Rs0, detecteur_en_erreur(fcr, existence_error(ressource, lexique)), St, Rs)
    ;   M == absech -> apres_examen_impossible(St0, Rs0, detecteur_en_echec(fcr), St, Rs)
    ;   M == levee -> apres_examen_impossible(St0, Rs0, detecteur_en_erreur(fcr, type_error(integer, a)), St, Rs)
    ;   St = St0, Rs = Rs0 ).

% ADAPTÉ à FDEF (SPEC_FIDELITE_DEFINITIONS.md, FDEF-6 et FDEF-7). Les définitions de la base factice (def_essai(N), lecture sans phrase) ne
% peuvent pas être examinées : aucune ligne compilee ou partielle ne reste compilee ; chacune garde les raisons attendues avant FDEF, dans
% l'ordre (I8), et reçoit à la fin la raison de l'examen impossible de FDEF.
raison_fdef(detecteur_en_erreur(fdef, _)).
raison_fdef(detecteur_en_echec(fdef)).
% sans_suffixe_fdef(+Obtenue, -SansSuffixe) : retire le suffixe non vide des raisons de FDEF ; une ligne qui ne l'a pas est marquée
sans_suffixe_fdef(N-St-Rs0, N-St-Rs) :- append(Rs, Suite, Rs0), Suite \== [], maplist(raison_fdef, Suite),
    \+ ( last(Rs, X), raison_fdef(X) ), !.
sans_suffixe_fdef(N-St-Rs, N-sans_raison_fdef(St)-Rs).
attendue_avec_fdef(N-_-Rs, N-partielle-Rs).

verifier_index(Option, Ns) :-
    compiler_definitions_v08(Option, Ns, r(Code, Err, Texte, Statuts0)),
    ( Code == 0 -> true ; format(user_error, "~n  compiler_definitions.pl (~w) ~q : code ~w~n~s~n", [Option, Ns, Code, Err]) ),
    assertion(Code == 0), assertion(Texte \== absent),
    maplist(normaliser, Statuts0, Statuts1), maplist(sans_suffixe_fdef, Statuts1, Statuts2), msort(Statuts2, Obtenus),
    maplist(ligne_attendue_v08, Ns, A0), maplist(attendue_avec_fdef, A0, A1), msort(A1, Attendus),
    assertion(Obtenus == Attendus),
    % un examen impossible est « compté et imprimé à part » (v0.7)
    findall(N, ( member(N, Ns), profil_v08(N, _, M), memberchk(M, [absexc, absech]), \+ sub_string(Err, _, _, _, N) ), NonImprimees),
    assertion(NonImprimees == []).

% v0.8.1 : sans l'option, une exception absorbée arrête la commande, ses lignes imprimées, sans index
verifier_arret(Ns) :-
    compiler_definitions_v08(sans, Ns, r(Code, Err, Texte, _)),
    ( Code \== 0 -> true ; format(user_error, "~n  compiler_definitions.pl (sans) ~q : code 0, attendu un arret~n", [Ns]) ),
    assertion(Code \== 0), assertion(Texte == absent),
    findall(N, ( member(N, Ns), profil_v08(N, _, absexc), \+ sub_string(Err, _, _, _, N) ), NonImprimees),
    assertion(NonImprimees == []).

:- begin_tests(v08_m5_commande).

test(sans_option_exception_absorbee_arrete_sans_index,
     [forall(member(Ns, [['d.c.absexc.1', 'd.c.partreq.2', 'd.p.absexc.3'], ['d.p.absexc.1']]))]) :-
    verifier_arret(Ns).
% limite : un échec absorbé à côté d'une exception absorbée ne l'efface pas
test(sans_option_exception_et_echec_absorbes_arrete) :- verifier_arret(['d.c.absech.1', 'd.c.absexc.2', 'd.c.autre.3']).
% limite : une erreur de ressource absorbée arrête aussi la commande sans l'option (relancée, ou comptée comme exception absorbée)
test(sans_option_ressource_absorbee_arrete) :-
    compiler_definitions_v08(sans, ['d.c.autre.1', 'd.c.absres.2'], r(Code, _, Texte, _)),
    assertion(Code \== 0), assertion(Texte == absent).
% adapté (FDEF-7, par verifier_index) : la définition factice n'est pas examinable, la ligne « autre » ne reste pas compilee
test(sans_option_echec_absorbe_index_ecrit) :-
    verifier_index(sans, ['d.c.absech.1', 'd.p.absech.2', 'd.c.autre.3']).
% adapté (FDEF-7, par verifier_index) : aucune ligne factice ne reste compilee ; la raison de FDEF suit celles de FCR (I8)
test(avec_option_index_ecrit) :-
    verifier_index(avec, ['d.c.absexc.1', 'd.c.absech.2', 'd.c.levee.3', 'd.c.autre.4', 'd.p.partreq.5']).
% témoins : sans examen impossible d'aucune sorte, rien ne change
% adapté (FDEF-7) : « rien ne change » vaut pour FCR ; FDEF, qui ne peut pas examiner une définition factice, retire compilee
test(temoin_sans_examen_impossible) :- verifier_index(sans, ['d.c.autre.1', 'd.p.autre.2', 'd.c.partreq.3', 'd.p.partreq.4']).
% témoin (v0.7.1, inchangé) : une exception de compiler/3 non absorbée arrête la commande sans l'option, même à côté d'absorbées
test(temoin_exception_non_absorbee_arrete_encore, [forall(member(Ns, [['d.c.levee.1'], ['d.c.absexc.1', 'd.c.absech.2', 'd.c.levee.3']]))]) :-
    compiler_definitions_v08(sans, Ns, r(Code, Err, Texte, _)),
    assertion(Code \== 0), assertion(Texte == absent), assertion(sub_string(Err, _, _, _, "levee")).
% limite : l'exception absorbée porte une variable libre ; deux constructions écrivent les mêmes octets
test(memes_octets_avec_une_variable_dans_l_exception) :-
    Ns = ['d.c.absexc.1', 'd.p.absexc.2'],
    compiler_definitions_v08(avec, Ns, r(C1, E1, T1, _)), ( C1 == 0 -> true ; format(user_error, "~s~n", [E1]) ),
    compiler_definitions_v08(avec, Ns, r(C2, _, T2, _)),
    assertion(C1-C2 == 0-0), assertion(T1 \== absent), assertion(T1 == T2),
    assertion(( T1 \== absent, sub_string(T1, _, _, _, "detecteur_en_erreur(fcr,") )).
% adapté (FDEF-7, par verifier_index)
test(propriete_a_graines, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (v08 commande) : ~w~n", [G]), set_random(seed(G)),
    forall(between(1, 3, _),
           ( random_between(2, 10, NB), numlist(1, NB, Ks),
             random_member(Modes, [[absech, autre, partreq], [absexc, absech, autre, partreq]]),
             maplist({Modes}/[K, N]>>( random_member(S, [c, c, p]), random_member(M, Modes), Num is 100 + K,
                                       atomic_list_concat([d, S, M, Num], '.', N) ), Ks, Ns),
             (   member(N0, Ns), profil_v08(N0, _, absexc) -> verifier_arret(Ns), verifier_index(avec, Ns)
             ;   verifier_index(sans, Ns) ) )).

:- end_tests(v08_m5_commande).

% FDEF : les lignes factices ci-dessus perdent toutes compilee (définitions non examinables). Témoin d'une ligne saine, examinable, qui
% reste compilee de bout en bout après FCR et FDEF, et son contraire : un mot perdu la rend partielle (temoin_examinable.pl).
:- use_module(temoin_examinable, [verifier_temoins/1]).
:- begin_tests(v08_temoin_examinable).

test(ligne_saine_reste_compilee_mot_perdu_rend_partielle, [forall(member(Option, [sans, avec]))]) :- verifier_temoins(Option).

:- end_tests(v08_temoin_examinable).
