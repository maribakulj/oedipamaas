/*  TESTS DE SPÉCIFICATION de C24 (chantier A, fidélité de la compilation au libellé) : la parenthèse non classée d'une ligne `gabarit`.

    SPÉCIFICATION (spécification de l'orchestrateur, approuvée ; étude du lot 4, SPEC_LOT4.md, § 4 « Écart hors du lot » et § 9 E-3, copie de référence :
    /home/user/donnees/etudes/lot4_f4_2012/SPEC_LOT4.md ; docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 1 (le principe : une correction retire des conclusions),
    § 4 et § 10 (la règle d'application commune aux lots 2 et 3)). Les attendus viennent de ces textes et de rien d'autre : ni du code testé, ni de ses sorties. Le code n'a servi qu'à
    lire des interfaces : la forme de compilation/8, partie/7 de libelles_lus, definitions:mots_de_parenthese/3 (le prédicat que la spécification nomme pour décider qu'une
    parenthèse a des mots), corriger_lot2/2 et corriger_lot3/2.

    LE CONSTAT. `parentheses_non_lues/3` (requetes_iconclass.pl) ne s'applique qu'aux branches `scene` et `classe`. Des lignes `compilee` d'autres types portent une
    parenthèse non classée (facultatif(C) dans la partie 1 du libellé lu) dont les mots ne sont pas lus : gabarit 14 en et 17 fr, individu 22 en et 30 fr, recit 8 en et 27 fr
    (étude, § 4). Exemple : 92N18(FORK) fr, « attributs de Pluton : fourche (à deux pointes) », donne Q_s = fourche ET attribut, sans « à deux pointes ».

    LA CORRECTION C24 (nom provisoire du détecteur).
      - Type `gabarit` : la même garde que scene et classe. Pour chaque facultatif(C) de la partie 1 lue (N, L) dont definitions:mots_de_parenthese(L, C, Mots) donne au moins un mot,
        la raison parenthese_non_lue(C) est ajoutée ; une ligne `compilee` qui la reçoit devient `partielle`.
      - Q_s, Q_n, le type et la famille ne changent pas : seuls le statut et les raisons changent ; les raisons d'avant sont gardées.
      - Aucune ligne déjà `partielle`, `non_prise_en_charge` ou `invalide` ne change de statut (une `invalide` sans requête n'est pas touchée).
      - Types `individu` et `recit` : la description n'est qu'une compatibilité (docs/FONDEMENTS.md, § 3.2) ; la correction ne les touche PAS dans ce lot. Les tests vérifient
        l'absence de régression : une ligne individu ou recit n'est pas modifiée, et une parenthèse non lue n'y ajoute aucune raison. (À examiner plus tard : le LISEZMOI de la
        correction note ce point ; les tests ne le tranchent pas.)
      - Hors de la correction : une parenthèse sans mot (definitions:mots_de_parenthese/3 donne []), une ligne sans parenthèse, une parenthèse d'une partie autre que la partie 1
        (la garde de scene et classe ne lit que la partie 1), une ligne sans partie lue.

    CE QUE LE FICHIER TIENT
      c24_synthetiques_fr     (sans base) des parties lues écrites à la main : positifs (92N18(FORK) fr, plusieurs parenthèses), négatifs (sans parenthèse, parenthèse sans mot,
                              individu, recit, autres statuts), cas limites (partie 2, aucune partie, autre langue, idempotence, raison déjà portée, ordre), Q_s et Q_n identiques.
      c24_generateur_fr       (sans base) un générateur à graine (fixée et variable) ; l'attendu est la règle ci-dessus écrite ici.
      c24_synthetiques_en     (ressources) les mêmes en anglais (mots_de_parenthese/3 lit la morphologie en anglais) et le générateur en anglais et en français.
      c24_liste_figee         (base) la liste figée C24_candidats.tsv (lignes gabarit `compilee` de l'index de la base dont la partie 1 porte un facultatif(C) à mots, calculée AVANT
                              la correction) : elle est celle que la base redonne ; 92N18(FORK) fr ; chaque ligne de la liste devient `partielle` avec ses raisons ; les lignes individu et
                              recit de la liste ne changent pas ; l'index complet (81 394 lignes) : aucune autre transition, Q_s, Q_n, type et famille partout inchangés.
      c24_bout_en_bout        (base, K) compiler_avec_voisins/3 sur les lignes de la liste : la correction est câblée sur le chemin de la compilation, pas seulement dans les détecteurs.

    L'INDEX D'AVANT (correction de construction, décision G2-D de l'orchestrateur du 31/12 sur le tri des tests sautés ; même propriété). Tout « avant » de ce fichier (la
    liste recalculée, les lignes passées à la chaîne, les requêtes comparées au bout en bout) est lu dans l'index d'AVANT C24 désigné par OEDIPAMAAS_C24_INDEX_AVANT, jamais
    dans l'index courant de la base : celui-ci porte déjà la correction, un avant/après n'y a pas de sens. Sans la variable, les tests qui lisent l'avant ÉCHOUENT en la nommant.

    UNE SEULE DÉPENDANCE À L'IMPLÉMENTATION : chaine_detecteurs/2 ci-dessous (le chaînage des détecteurs sur une liste de compilation/8 : corriger_lot2/2, corriger_lot3/2, où C24
    se câble comme C22, comme le dit docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 11.2). Si l'implémentation câble C24 ailleurs (un prédicat à côté, un lot), ce prédicat est le seul
    à adapter ; compiler_avec_voisins/3 (c24_bout_en_bout) ne dépend d'aucun nom nouveau. Un test qui échoue contre l'implémentation est un résultat, pas un test à ajuster.

    SANS BASE. Sans OEDIPAMAAS_BASE (absente ou vide), les groupes qui demandent la base sont SAUTÉS, chacun avec un message sur la sortie d'erreur (comme la CI, qui n'a pas la
    base) ; c24_synthetiques_fr et c24_generateur_fr ne demandent rien et tournent. Avec OEDIPAMAAS_BASE donnée, rien n'est sauté : une ressource, libelles_lus.pl, l'index
    d'avant ou la liste figée qui manque fait ÉCHOUER le test.

    VARIABLES D'ENVIRONNEMENT : OEDIPAMAAS_BASE (sans défaut : dossier de la base, avec iconclass.qlf, wordnet.qlf, ressources.qlf, libelles_lus.pl) ;
    OEDIPAMAAS_C24_INDEX_AVANT (sans défaut : requetes_index.pl d'avant C24 ; données : docs/TESTS_BASE_INTEGRALE.md) ;
    OEDIPAMAAS_C24_CANDIDATS (la liste figée ; défaut /home/user/donnees/etudes/c24_2012/C24_candidats.tsv) ;
    OEDIPAMAAS_GRAINE (graine variable des générateurs ; défaut : tirée de l'horloge et écrite sur la sortie d'erreur ; la graine fixée est 20262012).  */
:- encoding(utf8).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/fidelite', []).
:- use_module('../../oedipamaas/socle/definitions', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(assoc)).
:- use_module(library(random)).
:- use_module(library(readutil)).
:- use_module(library(aggregate)).
:- use_module(library(yall)).

:- dynamic libelles_lus:partie/7.
:- dynamic dossier_des_tests/1.
:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).
:- dynamic base_chargee/0, ressources_chargees/0, memo_index/1, memo_liste/1.

% ================================================================================================================================
% LE CHAÎNAGE DES DÉTECTEURS : le seul point qui dépend du câblage de l'implémentation
% ================================================================================================================================

% chaine_detecteurs(+Compilations0, -Compilations) : la liste de compilation/8 passe par les détecteurs, après C14, comme dans compiler_avec_voisins/3
chaine_detecteurs(Cs0, Cs) :- fidelite:corriger_lot2(Cs0, Cs1), fidelite:corriger_lot3(Cs1, Cs).

% ================================================================================================================================
% Les conditions : la base DONNÉE par l'environnement, sans défaut
% ================================================================================================================================

base_dir(B) :- getenv('OEDIPAMAAS_BASE', B0), B0 \== '', B = B0.
groupe_avec_base(c24_synthetiques_en).
groupe_avec_base(c24_liste_figee).
groupe_avec_base(c24_bout_en_bout).
base_donnee(Groupe) :-
    (   groupe_avec_base(Groupe) -> true
    ;   throw(error(existence_error(groupe_avec_base, Groupe), context(base_donnee/1, 'groupe absent de groupe_avec_base/1')))
    ),
    base_dir(_).
:- initialization(annoncer_sauts).
annoncer_sauts :-
    (   base_dir(_) -> true
    ;   forall(groupe_avec_base(G),
               format(user_error, "test_c24_parenthese_gabarit_spec : groupe ~w SAUTE : OEDIPAMAAS_BASE absente (environnement sans base) ; avec une base donnee, une ressource, l'index ou la liste figee manquant fait ECHOUER le test~n", [G]))
    ).
env_ou(Var, Defaut, V) :- ( getenv(Var, V0), V0 \== '' -> V = V0 ; V = Defaut ).

% La base entière (K, WordNet, ressources, morphologie, lectures, registre des défauts) : une fois. C'est ce que compiler_avec_voisins/3 exige.
charger_la_base :-
    (   base_chargee -> true
    ;   base_dir(B),
        oedipamaas:charger_base(B),
        forall(member(F, [ressources, libelles_lus, definitions_index]), charger_fichier(B, F)),
        fidelite:charger_registre_de_la_base(B),
        graines,
        assertz(base_chargee)
    ).
charger_fichier(Base, F) :-
    (   atomic_list_concat([Base, '/', F, '.qlf'], Q), exists_file(Q) -> load_files(Q, [])
    ;   atomic_list_concat([Base, '/', F, '.pl'], P), exists_file(P) -> load_files(P, [])
    ;   format(user_error, "test_c24_parenthese_gabarit_spec : ~w(.qlf|.pl) absent de ~w~n", [F, Base]), fail
    ).

:- initialization(avertir).
avertir :-
    env_ou('OEDIPAMAAS_C24_CANDIDATS', '/home/user/donnees/etudes/c24_2012/C24_candidats.tsv', C),
    format(user_error, "test_c24_parenthese_gabarit_spec : c24_synthetiques_fr et c24_generateur_fr tournent sans base ; avec OEDIPAMAAS_BASE, c24_synthetiques_en, c24_liste_figee et c24_bout_en_bout exigent libelles_lus, l'index d'avant (OEDIPAMAAS_C24_INDEX_AVANT) et ~w (absents : le test ECHOUE) ; sans OEDIPAMAAS_BASE ils sont sautes, avec un message~n", [C]).

% ================================================================================================================================
% Les graines
% ================================================================================================================================

graine_fixee(20262012).
graine_variable(S) :-
    (   getenv('OEDIPAMAAS_GRAINE', A), atom_number(A, S0), integer(S0) -> S = S0
    ;   nb_current(c24_graine_tiree, S) -> true
    ;   get_time(T), S is floor(T) mod 100000000, nb_setval(c24_graine_tiree, S)
    ).
graines :-
    graine_fixee(F), graine_variable(V),
    format(user_error, "test_c24_parenthese_gabarit_spec : graine fixee ~d ; graine variable ~d (OEDIPAMAAS_GRAINE=~d la rejoue)~n", [F, V, V]).
:- meta_predicate avec_graine(+, 0).
avec_graine(S, But) :- set_random(seed(S)), call(But).

% ================================================================================================================================
% Les lignes synthétiques et leurs lectures
% ================================================================================================================================

% une compilation/8 à la main : les atomes de Q_s ne portent aucune relation, aucun rôle, aucune négation (les détecteurs des lots 2 et 3 n'ont rien à dire d'une lecture
% réduite à un nom), de sorte que seul C24 peut changer le statut d'une ligne compilee
qs(N, requete(N, et([type(v(x), fourche), type(v(x), attribut)]))).
qn(N, requete(N, type(v(x), fourche))).
ligne(N, L, Type, Statut, Rs, compilation(N, L, Type, Qs, Qn, Statut, Rs, Fa)) :-
    (   Statut == invalide -> Qs = aucune, Qn = aucune, Fa = Type-aucune
    ;   Statut == non_prise_en_charge, Type == rubrique -> Qs = aucune, Qn = aucune, Fa = Type-aucune
    ;   qs(N, Qs), qn(N, Qn), Fa = Type/1/[[type]]
    ).

% la lecture d'une partie : un mot, sans condition sur la phrase (les détecteurs du lot 2 et du lot 3 ne lisent que les atomes de Q_s)
partie_lue(N, L, R, Ms, partie(N, L, R, propre, fourche, Ms, [phrase([mot(1, fourche, fourche, 'NOUN', ['Number'='Sing'], 0, root, 0, 7)])])).

% avec_parties(+Parties, :But) : But s'exécute avec les parties lues déclarées ; elles sont retirées ensuite (aucune notation de l'index n'est touchée : les notations sont fabriquées)
:- meta_predicate avec_parties(+, 0).
avec_parties(Ps, But) :-
    setup_call_cleanup(
        forall(member(P, Ps), assertz(libelles_lus:P)),
        once(But),
        forall(member(partie(N, L, R, _, _, _, _), Ps), retractall(libelles_lus:partie(N, L, R, _, _, _, _)))).

% appliquer(+Parties, +Lignes0, -Lignes) : les lignes passent par la chaîne des détecteurs avec les parties lues déclarées
appliquer(Ps, Cs0, Cs) :- avec_parties(Ps, chaine_detecteurs(Cs0, Cs)).
% sur une seule ligne dont la partie 1 porte les marques Ms
appliquer_une(Ms, C0, C) :-
    C0 = compilation(N, L, _, _, _, _, _, _), partie_lue(N, L, 1, Ms, P), appliquer([P], [C0], [C]).

c_type(compilation(_, _, T, _, _, _, _, _), T).
c_suff(compilation(_, _, _, S, _, _, _, _), S).
c_nec(compilation(_, _, _, _, Ne, _, _, _), Ne).
c_statut(compilation(_, _, _, _, _, St, _, _), St).
c_raisons(compilation(_, _, _, _, _, _, Rs, _), Rs).
c_famille(compilation(_, _, _, _, _, _, _, Fa), Fa).
% ce que C24 ne doit jamais toucher : Q_s, Q_n, le type et la famille
c_requetes(C, t(T, S, Ne, Fa)) :- c_type(C, T), c_suff(C, S), c_nec(C, Ne), c_famille(C, Fa).

% les raisons de la garde : parenthese_non_lue(C), le texte de C (chaîne ou atome, de même sens), sans doublon, triées
pnl(Rs, Ts) :- findall(S, ( member(parenthese_non_lue(C), Rs), text_to_string(C, S) ), Ts0), sort(Ts0, Ts).
c_pnl(C, Ts) :- c_raisons(C, Rs), pnl(Rs, Ts).
% ce qu'une ligne gagne en raisons de la garde
gagne_pnl(C0, C, Ts) :- c_pnl(C0, T0), c_pnl(C, T1), subtract(T1, T0, Ts).
texte_parentheses(Cs, Ts) :- findall(S, ( member(C, Cs), text_to_string(C, S) ), Ts0), sort(Ts0, Ts).

% la parenthèse a des mots, au sens de la spécification (definitions:mots_de_parenthese/3, la grammaire des libellés)
a_des_mots(L, C) :- definitions:mots_de_parenthese(L, C, [_|_]).
sans_mot(L, C) :- definitions:mots_de_parenthese(L, C, []).
% les parenthèses à mots d'une liste de marques facultatif(C)
a_mots_de(L, Ms, Cs) :- findall(C, ( member(facultatif(C), Ms), a_des_mots(L, C) ), Cs).

% ================================================================================================================================
% L'ORACLE écrit ICI (la règle de la spécification, sans connaissance du code) pour une ligne et la partie 1 lue de sa notation :
%   - un gabarit dont le statut est compilee, partielle ou non_prise_en_charge et qui a une suffisante reçoit parenthese_non_lue(C) pour chaque C à mots ;
%   - si elle était compilee et reçoit une raison, elle devient partielle ; sinon son statut ne change pas ;
%   - toute autre ligne (individu, recit, invalide, sans suffisante) est rendue telle quelle ; Q_s, Q_n, type et famille ne changent jamais.
% Retourne le statut attendu et l'ensemble (trié) des textes de parenthèses attendus en plus de ceux d'avant. La comparaison des raisons : ensemble des textes.
% ================================================================================================================================
orc_nouvelles(C0, Ms, Ts) :-
    C0 = compilation(_, L, Type, Qs, _, St, _, _),
    (   Type == gabarit, Qs = requete(_, _), memberchk(St, [compilee, partielle, non_prise_en_charge])
    ->  a_mots_de(L, Ms, Cs), texte_parentheses(Cs, Ts)
    ;   Ts = []
    ).
orc_statut(C0, Ts, St) :-
    c_statut(C0, St0),
    ( St0 == compilee, Ts \== [] -> St = partielle ; St = St0 ).
% la ligne après la chaîne est conforme à l'oracle : statut, requêtes, raisons d'avant gardées, parenthèses non lues. Pour une ligne qui n'était PAS compilee, la spécification ne dit que
% « le statut ne change pas » : le mécanisme des lots 2 et 3 (ligne_a_raisons/3) lui ajoute aussi les raisons, une variante qui ne les ajoute qu'aux compilee est aussi conforme ; les deux
% sont acceptées (seul le statut, les requêtes et les raisons d'avant sont exigés). Pour une compilee, l'ensemble des parenthèses est exactement celui d'avant plus les nouvelles.
conforme(Ms, C0, C) :-
    orc_nouvelles(C0, Ms, Ts), orc_statut(C0, Ts, St),
    c_statut(C, StC), c_requetes(C0, Rq0), c_requetes(C, Rq),
    c_pnl(C0, P0), c_pnl(C, P), union(P0, Ts, Pat0), sort(Pat0, Pat),
    c_raisons(C0, R0), c_raisons(C, R), c_statut(C0, S0),
    (   S0 == compilee -> Admis = [Pat] ; Admis = [P0, Pat] ),
    (   StC == St, Rq == Rq0, memberchk(P, Admis), forall(member(X, R0), memberchk(X, R)) -> true
    ;   format(user_error, "c24 non conforme : statut ~w (attendu ~w) ; requetes egales ~w ; parentheses ~q (admises ~q) ; avant ~q ; apres ~q~n", [StC, St, Rq0, P, Admis, C0, C]), fail
    ).

% ================================================================================================================================
% Les parenthèses de la spécification et des générateurs. Précondition vérifiée dans les tests : a_des_mots/2 et sans_mot/2 (le prédicat nommé par la spécification).
% ================================================================================================================================

paren_fr_mots(["à deux pointes", "de grande taille", "doctrine sur", "pointes acérées"]).
paren_fr_sans_mot(["ou", "etc.", "de", "et"]).
paren_en_mots(["two-pronged", "in the broadest sense", "symbolic", "a large fork"]).
paren_en_sans_mot(["or", "of", "etc."]).

% ================================================================================================================================
% Groupe : les lignes écrites à la main, en français (sans base)
% ================================================================================================================================

:- begin_tests(c24_synthetiques_fr).

% --- positifs ---
% positif : la spécification : 92N18(FORK) fr, « (à deux pointes) » : la ligne compilee devient partielle avec parenthese_non_lue("à deux pointes")
test(fork_fr_devient_partielle_avec_la_raison) :-
    N = 'T24_fork', ligne(N, fr, gabarit, compilee, [], C0),
    assertion(a_des_mots(fr, "à deux pointes")),
    appliquer_une([facultatif("à deux pointes")], C0, C),
    c_raisons(C, Rs),
    assertion(c_statut(C, partielle)),
    assertion(\+ c_statut(C, compilee)),
    assertion(memberchk(parenthese_non_lue("à deux pointes"), Rs)).
% positif : la raison porte le texte exact de la marque (celui que la garde de scene et classe emploie), pas ses mots
test(la_raison_porte_le_texte_de_la_parenthese) :-
    ligne('T24_texte', fr, gabarit, compilee, [], C0),
    appliquer_une([facultatif("de grande taille")], C0, C),
    c_raisons(C, Rs),
    assertion(Rs == [parenthese_non_lue("de grande taille")]).
% positif : Q_s, Q_n, le type et la famille ne changent pas (seuls le statut et les raisons changent)
test(q_s_et_q_n_identiques_avant_apres) :-
    ligne('T24_qsqn', fr, gabarit, compilee, [], C0),
    appliquer_une([facultatif("à deux pointes")], C0, C),
    assertion(c_requetes(C, t(gabarit, requete('T24_qsqn', et([type(v(x), fourche), type(v(x), attribut)])), requete('T24_qsqn', type(v(x), fourche)), gabarit/1/[[type]]))),
    c_requetes(C0, Rq0), c_requetes(C, Rq), assertion(Rq == Rq0).
% positif : une raison par parenthèse à mots (deux parenthèses)
test(deux_parentheses_deux_raisons) :-
    ligne('T24_deux', fr, gabarit, compilee, [], C0),
    appliquer_une([facultatif("à deux pointes"), facultatif("de grande taille")], C0, C),
    c_pnl(C, Ts), assertion(Ts == ["de grande taille", "à deux pointes"]),
    assertion(c_statut(C, partielle)).
% positif : les raisons d'avant sont gardées, en tête (une partielle qui en avait déjà)
test(raisons_d_une_partielle_gardees_en_tete) :-
    ligne('T24_avant2', fr, gabarit, partielle, [genre_du_gabarit_incompatible('x')], C0),
    appliquer_une([facultatif("à deux pointes")], C0, C),
    c_raisons(C, Rs),
    assertion(Rs = [genre_du_gabarit_incompatible('x')|_]),
    assertion(c_statut(C, partielle)).

% --- négatifs ---
% négatif : une ligne gabarit sans parenthèse ne change pas du tout
test(sans_parenthese_ligne_identique) :-
    ligne('T24_sans', fr, gabarit, compilee, [], C0),
    appliquer_une([], C0, C),
    assertion(C == C0).
% négatif : les marques qui ne sont pas facultatif(_) ne déclenchent rien
test(autre_marque_ne_declenche_rien) :-
    ligne('T24_autre', fr, gabarit, compilee, [], C0),
    appliquer_une([ou("à deux pointes"), exemple("à deux pointes")], C0, C),
    assertion(C == C0).
% négatif : une parenthèse dont mots_de_parenthese/3 ne donne aucun mot ne déclenche rien
test(parenthese_sans_mot_ne_declenche_rien, [forall(paren_fr_sans_mot_membre(P))]) :-
    assertion(sans_mot(fr, P)),
    ligne('T24_sansmot', fr, gabarit, compilee, [], C0),
    appliquer_une([facultatif(P)], C0, C),
    assertion(C == C0), assertion(c_statut(C, compilee)).
% négatif : parmi plusieurs parenthèses, seules celles qui ont des mots comptent
test(parenthese_mixte_seule_celle_a_mots_compte) :-
    assertion(sans_mot(fr, "ou")), assertion(a_des_mots(fr, "à deux pointes")),
    ligne('T24_mixte', fr, gabarit, compilee, [], C0),
    appliquer_une([facultatif("ou"), facultatif("à deux pointes")], C0, C),
    c_pnl(C, Ts), assertion(Ts == ["à deux pointes"]), assertion(c_statut(C, partielle)).
% négatif : individu et recit ne sont PAS touchés dans ce lot (la description n'est qu'une compatibilité, FONDEMENTS § 3.2) : ligne rendue telle quelle
test(individu_et_recit_inchanges, [forall(member(T, [individu, recit]))]) :-
    ligne('T24_ir', fr, T, compilee, [], C0),
    appliquer_une([facultatif("à deux pointes")], C0, C),
    assertion(C == C0), assertion(c_statut(C, compilee)), assertion(c_pnl(C, [])).
% négatif : les autres statuts d'une ligne gabarit ne changent pas de statut (et Q_s, Q_n non plus)
test(autres_statuts_inchanges, [forall(member(St, [partielle, non_prise_en_charge]))]) :-
    ligne('T24_statut', fr, gabarit, St, [a_raison], C0),
    appliquer_une([facultatif("à deux pointes")], C0, C),
    assertion(c_statut(C, St)),
    c_requetes(C0, Rq0), c_requetes(C, Rq), assertion(Rq == Rq0),
    c_raisons(C, Rs), assertion(memberchk(a_raison, Rs)).
% négatif : une ligne invalide n'a pas de requête : rendue telle quelle
test(invalide_inchangee) :-
    ligne('T24_inval', fr, gabarit, invalide, [echec], C0),
    appliquer_une([facultatif("à deux pointes")], C0, C),
    assertion(C == C0).
% négatif : une non_prise_en_charge sans requête (rubrique) : rendue telle quelle
test(rubrique_sans_requete_inchangee) :-
    ligne('T24_rub', fr, rubrique, non_prise_en_charge, [type(rubrique)], C0),
    appliquer_une([facultatif("à deux pointes")], C0, C),
    assertion(C == C0).

% --- cas limites ---
% cas limite : la parenthèse est dans la partie 2 seulement (la partie 1 n'en a pas) : la garde ne lit que la partie 1 (comme parentheses_non_lues/3)
test(parenthese_en_partie_2_seulement_ne_declenche_rien) :-
    ligne('T24_p2', fr, gabarit, compilee, [], C0),
    partie_lue('T24_p2', fr, 1, [], P1), partie_lue('T24_p2', fr, 2, [facultatif("à deux pointes")], P2),
    appliquer([P1, P2], [C0], [C]),
    assertion(C == C0).
% cas limite : aucune partie lue pour la ligne : C24 n'ajoute aucune raison parenthese_non_lue ; Q_s et Q_n ne changent pas. (Le statut n'est pas jugé ici : sans lecture, les
% détecteurs du lot 2 lèvent detecteur_en_erreur(c15, _) et la ligne est partielle, ce qui est le fait du lot 2, hors de C24.)
test(aucune_partie_lue_aucune_raison_de_la_garde) :-
    ligne('T24_nopartie', fr, gabarit, compilee, [], C0),
    appliquer([], [C0], [C]),
    assertion(c_pnl(C, [])),
    c_requetes(C0, Rq0), c_requetes(C, Rq), assertion(Rq == Rq0).
% cas limite : la parenthèse est dans la partie lue de l'AUTRE langue seulement : la ligne française n'est pas touchée
test(parenthese_de_l_autre_langue_seulement) :-
    ligne('T24_autrelangue', fr, gabarit, compilee, [], C0),
    partie_lue('T24_autrelangue', fr, 1, [], P1), partie_lue('T24_autrelangue', en, 1, [facultatif("à deux pointes")], P2),
    appliquer([P1, P2], [C0], [C]),
    assertion(C == C0).
% cas limite : idempotence ; deux passages = un passage
test(idempotence) :-
    ligne('T24_idem', fr, gabarit, compilee, [], C0),
    partie_lue('T24_idem', fr, 1, [facultatif("à deux pointes")], P),
    appliquer([P], [C0], [C1]), appliquer([P], [C1], [C2]),
    assertion(C2 == C1).
% cas limite : une raison déjà portée (une partielle) n'est pas dupliquée
test(raison_deja_portee_sans_doublon) :-
    ligne('T24_dejadit', fr, gabarit, partielle, [parenthese_non_lue("à deux pointes")], C0),
    appliquer_une([facultatif("à deux pointes")], C0, C),
    c_raisons(C, Rs), findall(x, member(parenthese_non_lue("à deux pointes"), Rs), Xs), length(Xs, K),
    assertion(K =:= 1), assertion(c_statut(C, partielle)).
% cas limite : plusieurs lignes d'une même liste, dans l'ordre, chacune décidée seule ; la liste garde sa longueur
test(plusieurs_lignes_ordre_et_independance) :-
    ligne('T24_l1', fr, gabarit, compilee, [], A0), ligne('T24_l2', fr, gabarit, compilee, [], B0),
    ligne('T24_l3', fr, individu, compilee, [], D0), ligne('T24_l4', fr, gabarit, partielle, [r], E0),
    partie_lue('T24_l1', fr, 1, [facultatif("à deux pointes")], P1), partie_lue('T24_l2', fr, 1, [], P2),
    partie_lue('T24_l3', fr, 1, [facultatif("à deux pointes")], P3), partie_lue('T24_l4', fr, 1, [facultatif("à deux pointes")], P4),
    appliquer([P1, P2, P3, P4], [A0, B0, D0, E0], Cs),
    assertion(length(Cs, 4)),
    Cs = [A, B, D, E],
    assertion(c_statut(A, partielle)), assertion(B == B0), assertion(D == D0), assertion(c_statut(E, partielle)),
    findall(N, member(compilation(N, _, _, _, _, _, _, _), Cs), Ns),
    assertion(Ns == ['T24_l1', 'T24_l2', 'T24_l3', 'T24_l4']).
% cas limite : deux langues d'une même notation : chacune est décidée sur la partie lue de SA langue
test(deux_langues_chacune_sur_sa_partie) :-
    ligne('T24_2l', fr, gabarit, compilee, [], F0), ligne('T24_2l', en, gabarit, compilee, [], E0),
    partie_lue('T24_2l', fr, 1, [facultatif("à deux pointes")], PF), partie_lue('T24_2l', en, 1, [], PE),
    appliquer([PF, PE], [F0, E0], [F, E]),
    assertion(c_statut(F, partielle)), assertion(E == E0).

paren_fr_sans_mot_membre(P) :- paren_fr_sans_mot(Ps), member(P, Ps).

:- end_tests(c24_synthetiques_fr).

% ================================================================================================================================
% Groupe : le générateur à graine, en français (sans base) ; fixée et variable (OEDIPAMAAS_GRAINE)
% ================================================================================================================================

% une ligne et sa partie 1 tirées au hasard
tirer_langue(Langues, L) :- random_member(L, Langues).
tirer_ligne(Langues, K, N, C0, Ms, Ps) :-
    format(atom(N), 'T24_g~d', [K]),
    tirer_langue(Langues, L),
    random_member(Type, [gabarit, gabarit, gabarit, individu, recit]),
    random_member(St, [compilee, compilee, compilee, partielle, non_prise_en_charge, invalide]),
    ( St == invalide -> Rs0 = [echec] ; St == compilee -> Rs0 = [] ; Rs0 = [raison_d_avant] ),
    ligne(N, L, Type, St, Rs0, C0),
    ( L == fr -> paren_fr_mots(AvM), paren_fr_sans_mot(SansM) ; paren_en_mots(AvM), paren_en_sans_mot(SansM) ),
    random_between(0, 3, NbM), tirer_n(NbM, AvM, Ps0),
    random_between(0, 2, NbS), tirer_n(NbS, SansM, Qs0),
    append(Ps0, Qs0, Tous0), random_permutation(Tous0, Tous),
    findall(facultatif(T), member(T, Tous), Ms),
    partie_lue(N, L, 1, Ms, P1), Ps = [P1].
% tirer_n(+K, +Pool, -Xs) : K éléments tirés (avec remise) dans Pool
tirer_n(0, _, []) :- !.
tirer_n(K, Pool, [X|Xs]) :- random_member(X, Pool), K1 is K - 1, tirer_n(K1, Pool, Xs).

generer(Langues, K, Lignes) :-
    findall(N-C0-Ms-Ps, ( between(1, K, I), tirer_ligne(Langues, I, N, C0, Ms, Ps) ), Lignes).

% propriété : pour chaque ligne tirée, la ligne rendue par la chaîne est conforme à l'oracle (toute ligne a sa partie 1 lue : sans lecture, les détecteurs du lot 2 lèvent
% detecteur_en_erreur et la ligne est partielle, ce qui ne dit rien de C24)
verifie_generateur(Langues, Graine, K) :-
    avec_graine(Graine, generer(Langues, K, Lignes)),
    forall(member(N-C0-Ms-Ps, Lignes),
           (   appliquer(Ps, [C0], [C]),
               (   conforme(Ms, C0, C) -> true
               ;   format(user_error, "generateur : graine ~w, ligne ~w non conforme~n", [Graine, N]), fail ),
               % Q_s et Q_n identiques, jamais de passage vers compilee
               c_requetes(C0, Rq0), c_requetes(C, Rq), Rq == Rq0,
               c_statut(C0, S0), c_statut(C, S1), \+ ( S0 \== compilee, S1 == compilee )
           )).
% la couverture du générateur : les cas utiles apparaissent (sans quoi le test ne dirait rien)
couverture_generateur(Langues, Graine, K, Compte) :-
    avec_graine(Graine, generer(Langues, K, Lignes)),
    aggregate_all(count, ( member(_-C0-Ms-_, Lignes), c_statut(C0, compilee), c_type(C0, gabarit), c_langue(C0, L), a_mots_de(L, Ms, [_|_]) ), Compte).
c_langue(compilation(_, L, _, _, _, _, _, _), L).

:- begin_tests(c24_generateur_fr).
test(graine_fixee_conforme_a_l_oracle) :-
    graine_fixee(S), verifie_generateur([fr], S, 400).
test(graine_variable_conforme_a_l_oracle) :-
    graine_variable(S), verifie_generateur([fr], S, 400).
% le générateur exerce le cas positif : au moins cinquante lignes gabarit compilee à parenthèse à mots sur 400 (sans quoi le test serait vide)
test(le_generateur_exerce_le_cas_positif) :-
    graine_fixee(S), couverture_generateur([fr], S, 400, K),
    assertion(K >= 50).
:- end_tests(c24_generateur_fr).

% ================================================================================================================================
% Groupe : en anglais, avec les ressources (mots_de_parenthese/3 lit la morphologie en anglais)
% ================================================================================================================================

:- begin_tests(c24_synthetiques_en, [condition(base_donnee(c24_synthetiques_en)), setup(charger_la_base)]).
% positif : « two-pronged », la parenthèse que la spécification cite pour l'anglais ; la ligne devient partielle
test(en_parenthese_a_mots_devient_partielle) :-
    assertion(a_des_mots(en, "two-pronged")),
    ligne('T24_en', en, gabarit, compilee, [], C0),
    appliquer_une([facultatif("two-pronged")], C0, C),
    c_raisons(C, Rs),
    assertion(c_statut(C, partielle)), assertion(memberchk(parenthese_non_lue("two-pronged"), Rs)),
    c_requetes(C0, Rq0), c_requetes(C, Rq), assertion(Rq == Rq0).
% négatif : une parenthèse sans mot en anglais ne déclenche rien
test(en_parenthese_sans_mot_ne_declenche_rien, [forall(member(P, ["or", "of", "etc."]))]) :-
    assertion(sans_mot(en, P)),
    ligne('T24_ensans', en, gabarit, compilee, [], C0),
    appliquer_une([facultatif(P)], C0, C),
    assertion(C == C0).
% négatif : individu et recit inchangés en anglais
test(en_individu_et_recit_inchanges, [forall(member(T, [individu, recit]))]) :-
    ligne('T24_enir', en, T, compilee, [], C0),
    appliquer_une([facultatif("two-pronged")], C0, C),
    assertion(C == C0).
% cas limite : les trois autres statuts d'une ligne gabarit en anglais
test(en_autres_statuts_inchanges, [forall(member(St, [partielle, non_prise_en_charge]))]) :-
    ligne('T24_enst', en, gabarit, St, [a_raison], C0),
    appliquer_une([facultatif("in the broadest sense")], C0, C),
    assertion(c_statut(C, St)).
test(en_graine_fixee_conforme_a_l_oracle) :-
    graine_fixee(S), verifie_generateur([en, fr], S, 400).
test(en_graine_variable_conforme_a_l_oracle) :-
    graine_variable(S), verifie_generateur([en, fr], S, 400).
:- end_tests(c24_synthetiques_en).

% ================================================================================================================================
% La liste figée (calculée AVANT la correction, à partir de l'index de la base) et l'index
% ================================================================================================================================

liste_chemin(P) :- env_ou('OEDIPAMAAS_C24_CANDIDATS', '/home/user/donnees/etudes/c24_2012/C24_candidats.tsv', P).
% liste_figee(?Notation, ?Langue, ?Type, ?Parentheses) : les lignes du TSV (notation, langue, type, parenthèses séparées par « | ») ; Parentheses : liste triée de chaînes
liste_charge :-
    (   memo_liste(_) -> true
    ;   liste_chemin(P),
        (   exists_file(P) -> true
        ;   format(user_error, "test_c24_parenthese_gabarit_spec : EN ATTENTE DE LA LISTE FIGEE (OEDIPAMAAS_C24_CANDIDATS) : ~w n'existe pas ; ce test ne peut pas se prononcer et ECHOUE~n", [P]), fail ),
        read_file_to_string(P, Str, [encoding(utf8)]), split_string(Str, "\n", "", Ls),
        forall(( member(Li, Ls), Li \== "", \+ sub_string(Li, 0, 1, _, "#"), \+ sub_string(Li, 0, 8, _, "notation") ),
               (   split_string(Li, "\t", "", [N0, L0, T0, P0]),
                   atom_string(N, N0), atom_string(L, L0), atom_string(T, T0),
                   split_string(P0, "|", " ", Ps0), exclude(==(""), Ps0, Ps1), sort(Ps1, Ps),
                   assertz(memo_liste(r(N, L, T, Ps))) )),
        (   memo_liste(_) -> true
        ;   format(user_error, "test_c24_parenthese_gabarit_spec : LISTE FIGEE VIDE (OEDIPAMAAS_C24_CANDIDATS) : ~w ; ce test ECHOUE~n", [P]), fail )
    ).
liste_figee(N, L, T, Ps) :- liste_charge, memo_liste(r(N, L, T, Ps)).

% l'index d'AVANT C24 (OEDIPAMAAS_C24_INDEX_AVANT, jamais celui de la base), lu une fois comme compilation/8
index_avant_chemin(F) :-
    (   getenv('OEDIPAMAAS_C24_INDEX_AVANT', F0), F0 \== '' -> F = F0
    ;   format(user_error, "test_c24_parenthese_gabarit_spec : EN ATTENTE DE L'INDEX D'AVANT C24 : OEDIPAMAAS_C24_INDEX_AVANT non definie (l'index courant de la base n'est pas un avant) ; ce test ECHOUE~n", []), fail
    ).
index_lignes(Cs) :-
    (   memo_index(Cs0) -> Cs = Cs0
    ;   index_avant_chemin(F),
        (   exists_file(F) -> true ; format(user_error, "test_c24_parenthese_gabarit_spec : EN ATTENTE DE L'INDEX D'AVANT C24 (OEDIPAMAAS_C24_INDEX_AVANT) : ~w n'existe pas ; ce test ECHOUE~n", [F]), fail ),
        setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_index(S, Cs), close(S)),
        assertz(memo_index(Cs))
    ).
lire_index(S, Cs) :-
    read_term(S, T, []),
    (   T == end_of_file -> Cs = []
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa)
    ->  Cs = [compilation(N, L, Ty, Su, Ne, St, Rs, Fa)|Cs1], lire_index(S, Cs1)
    ;   lire_index(S, Cs)
    ).
index_ligne(N, L, C) :-
    index_lignes(Cs),
    (   ground(N-L) -> once(( member(C, Cs), C = compilation(N, L, _, _, _, _, _, _) ))
    ;   member(C, Cs), C = compilation(N, L, _, _, _, _, _, _)
    ).

% les marques facultatif(C) à mots de la partie 1 lue de (N, L), comme textes triés
paren_mots_lues(N, L, Ts) :-
    (   libelles_lus:partie(N, L, 1, _, _, Ms, _) -> a_mots_de(L, Ms, Cs), texte_parentheses(Cs, Ts) ; Ts = [] ).

:- begin_tests(c24_liste_figee, [condition(base_donnee(c24_liste_figee)), setup(charger_la_base)]).

% la liste figée est celle que la base redonne : lignes gabarit, individu et recit `compilee` de l'index dont la partie 1 porte un facultatif(C) à mots. Le calcul est fait ici
% d'après les définitions de la spécification (partie 1 lue, mots_de_parenthese/3) et comparé au fichier : un fichier périmé ou une base changée le fait échouer.
test(la_liste_figee_est_celle_de_la_base) :-
    liste_charge, index_lignes(_),             % sans la liste ni l'index d'avant, les deux ensembles seraient vides et égaux
    findall(N-L-T, ( index_ligne(N, L, compilation(_, _, T, _, _, compilee, _, _)), memberchk(T, [gabarit, individu, recit]), paren_mots_lues(N, L, [_|_]) ), Ob0),
    sort(Ob0, Ob),
    findall(N-L-T, liste_figee(N, L, T, _), Fi0), sort(Fi0, Fi),
    assertion(Fi \== []),
    assertion(Ob == Fi).
% les parenthèses du fichier sont celles de la base (une liste absente ne passe pas à vide : liste_charge échoue)
test(les_parentheses_de_la_liste_sont_celles_de_la_base) :-
    liste_charge,
    forall(liste_figee(N, L, _, Ps), ( paren_mots_lues(N, L, Ps1), assertion(Ps1 == Ps) )).
% les comptes de l'étude du lot 4 (§ 4) : gabarit 14 en et 17 fr, individu 22 et 30, recit 8 et 27 (la liste figée les redonne ; ce sont les seuls nombres écrits en dur)
test(les_comptes_de_l_etude, [forall(member(T-L-K, [gabarit-en-14, gabarit-fr-17, individu-en-22, individu-fr-30, recit-en-8, recit-fr-27]))]) :-
    aggregate_all(count, liste_figee(_, L, T, _), K1), assertion(K1 =:= K).

% positif : 92N18(FORK) fr : la ligne de l'index (compilee) devient partielle avec la raison ; Q_s, Q_n, type et famille ne changent pas
test(fork_fr_de_l_index_devient_partielle) :-
    index_ligne('92N18(FORK)', fr, C0),
    assertion(c_statut(C0, compilee)),
    chaine_detecteurs([C0], [C]),
    c_raisons(C, Rs),
    assertion(c_statut(C, partielle)),
    assertion(memberchk(parenthese_non_lue("à deux pointes"), Rs)),
    c_requetes(C0, Rq0), c_requetes(C, Rq), assertion(Rq == Rq0),
    assertion(c_suff(C, requete('92N18(FORK)', et([type(v(x), fourche), type(v(x), attribut)])))).
% négatif : la ligne anglaise (« two-pronged fork », sans parenthèse) n'est pas touchée par C24
test(fork_en_inchangee) :-
    index_ligne('92N18(FORK)', en, C0),
    chaine_detecteurs([C0], [C]),
    assertion(c_pnl(C, [])), c_requetes(C0, Rq0), c_requetes(C, Rq), assertion(Rq == Rq0),
    c_statut(C0, S0), c_statut(C, S), assertion(S == S0).

% positif : chaque ligne gabarit de la liste devient partielle, avec exactement les raisons parenthese_non_lue(C) de la liste (ensemble), Q_s et Q_n inchangées
test(chaque_ligne_gabarit_de_la_liste_devient_partielle) :-
    findall(N-L-Ps, liste_figee(N, L, gabarit, Ps), Ls), assertion(Ls \== []),
    forall(member(N-L-Ps, Ls),
           (   index_ligne(N, L, C0), assertion(c_statut(C0, compilee)),
               chaine_detecteurs([C0], [C]),
               assertion(c_statut(C, partielle)),
               c_pnl(C, Ts), assertion(Ts == Ps),
               c_requetes(C0, Rq0), c_requetes(C, Rq), assertion(Rq == Rq0) )).
% négatif : aucune ligne individu ou recit de la liste ne change (ni statut, ni requête, ni raison de la garde)
test(aucune_ligne_individu_ou_recit_ne_change) :-
    findall(N-L, ( liste_figee(N, L, T, _), memberchk(T, [individu, recit]) ), Ls), assertion(Ls \== []),
    forall(member(N-L, Ls),
           (   index_ligne(N, L, C0), chaine_detecteurs([C0], [C]),
               c_requetes(C0, Rq0), c_requetes(C, Rq), assertion(Rq == Rq0),
               assertion(c_statut(C, compilee)),
               assertion(c_pnl(C, [])),
               assertion(C == C0) )).

% l'index complet (81 394 lignes) : la chaîne sur toutes les lignes de l'index, comparée à l'index. Les transitions dues aux lots 2 et 3 (compilee vers partielle, raisons de ces lots)
% ne sont pas à juger ici ; ce qui est jugé, ce sont les effets de C24 :
%   (1) Q_s, Q_n, type et famille inchangés partout ; la liste garde sa longueur et son ordre ;
%   (2) aucune ligne ne devient compilee ; les lignes non_prise_en_charge et invalide gardent leur statut ;
%   (3) les lignes qui GAGNENT une raison parenthese_non_lue(C) sont des lignes gabarit dont la partie 1 porte ce C à mots (jamais individu, recit ou autre type) ;
%   (4) chaque ligne de la liste figée (gabarit) la gagne, exactement avec ses C, et est partielle ensuite ;
%   (5) les lignes déjà non compilee d'un gabarit à parenthèse gardent leur statut ;
%   (6) le nombre de lignes gabarit compilee qui deviennent partielle PAR la garde est celui de la liste figée (ni plus, ni moins) ;
%   (7) les lignes individu et recit qui n'étaient pas dans la liste n'ont aucune raison de la garde en plus.
test(index_complet_effets_de_c24) :-
    liste_charge,                  % sans la liste, (4) et (6) passeraient à vide
    index_lignes(Cs0),
    chaine_detecteurs(Cs0, Cs),
    length(Cs0, K0), length(Cs, K1), assertion(K0 == K1),
    pairs_keys_values(Paires, Cs0, Cs),
    findall((N-L)-(T0-S0-S1-Ps), ( member(C0-C, Paires), C0 = compilation(N, L, T0, _, _, S0, _, _), c_statut(C, S1), gagne_pnl(C0, C, Ps), Ps \== [] ), Gagnes0),
    sort(Gagnes0, Gagnes),
    list_to_assoc(Gagnes, Ag),
    % (1) Q_s, Q_n, type et famille inchangés partout ; (2) aucun passage vers compilee ; non_prise_en_charge et invalide gardent leur statut
    findall(N-L-requetes, ( member(C0-C, Paires), C0 = compilation(N, L, _, _, _, _, _, _), c_requetes(C0, Rq0), c_requetes(C, Rq), Rq \== Rq0 ), V1),
    findall(N-L-vers_compilee, ( member(C0-C, Paires), C0 = compilation(N, L, _, _, _, S0, _, _), c_statut(C, compilee), S0 \== compilee ), V2),
    findall(N-L-statut(S0, S1), ( member(C0-C, Paires), C0 = compilation(N, L, _, _, _, S0, _, _), memberchk(S0, [non_prise_en_charge, invalide]), c_statut(C, S1), S1 \== S0 ), V2b),
    assertion(V1 == []), assertion(V2 == []), assertion(V2b == []),
    % (3) les lignes qui gagnent la raison sont des gabarit dont la partie 1 porte ce C à mots
    findall(N-L-hors_regle(T0, Ps), ( member((N-L)-(T0-_-_-Ps), Gagnes), \+ ( T0 == gabarit, paren_mots_lues(N, L, Pm), subtract(Ps, Pm, []) ) ), V3),
    assertion(V3 == []),
    % (4) chaque ligne gabarit de la liste figée la gagne avec exactement ses C et est partielle ensuite
    findall(N-L-manquante(Ps), ( liste_figee(N, L, gabarit, Ps), \+ ( get_assoc(N-L, Ag, _-compilee-partielle-Ps1), Ps1 == Ps ) ), V4),
    assertion(V4 == []),
    % (5) les lignes déjà non compilee d'un gabarit gardent leur statut (elles peuvent recevoir la raison)
    findall(N-L-statut(S0, S1), ( member((N-L)-(_-S0-S1-_), Gagnes), S0 \== compilee, S1 \== S0 ), V5),
    assertion(V5 == []),
    % (6) les lignes compilee qui deviennent partielle par la garde sont EXACTEMENT celles de la liste figée gabarit
    findall(N-L, member((N-L)-(_-compilee-partielle-_), Gagnes), Trans0), sort(Trans0, Trans),
    findall(N-L, liste_figee(N, L, gabarit, _), Fg0), sort(Fg0, Fg),
    assertion(Trans == Fg),
    length(Trans, NT), length(Fg, NF), assertion(NT =:= NF),
    % (7) aucune ligne individu ou recit ne gagne une raison de la garde
    findall(N-L-T0, ( member((N-L)-(T0-_-_-_), Gagnes), memberchk(T0, [individu, recit]) ), V7),
    assertion(V7 == []).
:- end_tests(c24_liste_figee).

% ================================================================================================================================
% Bout en bout : compiler_avec_voisins/3 (C24 doit être câblée sur le chemin de la compilation : ce test ne nomme aucun prédicat nouveau)
% ================================================================================================================================

:- begin_tests(c24_bout_en_bout, [condition(base_donnee(c24_bout_en_bout)), setup(charger_la_base)]).
% positif : 92N18(FORK) fr compilée avec ses voisins est partielle, avec la raison ; Q_s et Q_n sont celles de l'index
test(fork_fr_bout_en_bout) :-
    requetes_iconclass:compiler_avec_voisins('92N18(FORK)', fr, C),
    c_raisons(C, Rs),
    assertion(c_statut(C, partielle)),
    assertion(memberchk(parenthese_non_lue("à deux pointes"), Rs)),
    index_ligne('92N18(FORK)', fr, C0), c_requetes(C0, Rq0), c_requetes(C, Rq), assertion(Rq == Rq0).
% positif : chaque ligne gabarit de la liste figée
test(liste_figee_gabarit_bout_en_bout) :-
    findall(N-L-Ps, liste_figee(N, L, gabarit, Ps), Ls), assertion(Ls \== []),
    forall(member(N-L-Ps, Ls),
           (   requetes_iconclass:compiler_avec_voisins(N, L, C),
               assertion(c_statut(C, partielle)), c_pnl(C, Ts), assertion(Ts == Ps),
               index_ligne(N, L, C0), c_requetes(C0, Rq0), c_requetes(C, Rq), assertion(Rq == Rq0) )).
% négatif : un échantillon des lignes individu et recit de la liste (graine fixée, puis graine variable) : aucune raison de la garde, restent compilee, requêtes de l'index
% d'avant. L'échantillon est tiré hors de la liste FERMÉE des lignes changées depuis par une règle écrite (exclue_de_l_echantillon/2) ; toute autre ligne changée est un échec.
% témoin de cette liste : elle est exactement les deux lignes citées, et chacune est une ligne individu ou recit de la liste figée (il ne vérifie pas que la ligne change encore)
test(les_lignes_exclues_sont_des_lignes_de_la_liste) :-
    liste_charge,
    findall(N-L, exclue_de_l_echantillon(N, L), Ex0), sort(Ex0, Ex),
    assertion(Ex == ['11H(WILLIBRORD)'-en, '11H(WILLIBRORD)'-fr]),
    forall(member(N-L, Ex), assertion(( liste_figee(N, L, T, _), memberchk(T, [individu, recit]) ))).
test(individu_recit_bout_en_bout_graine_fixee) :- graine_fixee(S), echantillon_individu_recit(S, 5).
test(individu_recit_bout_en_bout_graine_variable) :- graine_variable(S), echantillon_individu_recit(S, 5).
% négatif : six lignes gabarit qui n'ont aucune parenthèse (ni liste figée) : pas de raison de la garde
test(gabarit_sans_parenthese_bout_en_bout) :-
    liste_charge,
    findall(N-L, ( index_ligne(N, L, compilation(_, _, gabarit, _, _, compilee, _, _)), \+ liste_figee(N, L, _, _), paren_mots_lues(N, L, []) ), Ls0),
    random_permutation_fixe(Ls0, Ls1), length(Ls, 6), append(Ls, _, Ls1),
    forall(member(N-L, Ls), ( requetes_iconclass:compiler_avec_voisins(N, L, C), assertion(c_pnl(C, [])) )).
:- end_tests(c24_bout_en_bout).

% LISTE FERMÉE (décision G2 bis de l'orchestrateur du 31/12) : lignes individu/recit de la liste dont la compilation a changé après C24 par la règle D2, R-C
% (docs/CAMPAGNE_B_LOT1.md, § 1, « R-C (complément d'un nom de relation) » ; commit 2fb3cfbe) : la clé apportée en position de complément d'un nom de relation est retirée
% de la liste des noms, ici 'FRISIA' de 11H(WILLIBRORD) : leurs requêtes diffèrent à bon droit de celles de l'index d'avant.
exclue_de_l_echantillon('11H(WILLIBRORD)', en).
exclue_de_l_echantillon('11H(WILLIBRORD)', fr).

echantillon_individu_recit(Graine, K) :-
    findall(N-L, ( liste_figee(N, L, T, _), memberchk(T, [individu, recit]), \+ exclue_de_l_echantillon(N, L) ), Ls0),
    avec_graine(Graine, random_permutation(Ls0, Ls1)), length(Ls, K), append(Ls, _, Ls1),
    forall(member(N-L, Ls),
           (   requetes_iconclass:compiler_avec_voisins(N, L, C),
               assertion(c_pnl(C, [])),
               assertion(c_statut(C, compilee)),
               index_ligne(N, L, C0), c_requetes(C0, Rq0), c_requetes(C, Rq), assertion(Rq == Rq0) )).
random_permutation_fixe(Xs, Ys) :- graine_fixee(S), avec_graine(S, random_permutation(Xs, Ys)).
