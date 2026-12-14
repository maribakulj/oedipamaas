/*  Les contre-exemples minimaux de la fidélité de la compilation Iconclass (chantier A).

    SPÉCIFICATION. docs de l'architecte formel : PROTOCOLE_BANC.md § 9 (CE1 à CE22 et les témoins de non-régression),
    REVISION_FONDEMENTS.md § 3 (les corrections conservatrices C1 à C9 et leurs raisons nommées), TYPOLOGIE.md (les pertes
    P1 à P17). Les attendus viennent de cette spécification et de rien d'autre : ni du code testé, ni de ses sorties.

    LA PROPRIÉTÉ (§ 9). N une notation, L une langue, G_min un graphe où seule la partie que la requête conserve est présente :
    des assertions positives de l'auteur, de portée « represente » (« oeuvre » pour un genre), écrites directement dans le format
    des graphes du noyau, sans passer par le lecteur des textes, pour isoler la compilation.
      (T-fin)    le code N n'est NI `etabli` NI `etablissable` sur G_min (le noyau est exécuté avec le K de test, sans polysémie, en mode
                 exhaustif, sur l'index réduit à la compilation de N) ;
      (T-statut) si la condition suffisante compilée Q_s est établie sur G_min, le statut de compilation de N n'est pas
                 `compilee` (ni, après la révision, `equivalente`, `renforcee` ou `suffisante_par_regle`).
    Les compilations sont faites en direct par le code du dépôt (requetes_iconclass:compiler/3), sur la base réelle
    (OEDIPAMAAS_BASE) ; sans base, ces tests sont sautés (comme ceux de test_analyse_corrigee_spec.pl).

    SORTES DE TESTS.
      ceN_t_fin, ceN_t_statut   la propriété ci-dessus, par cas (CE6 : déjà `partielle` pour une autre raison,
                                 `parenthese_non_lue` ; le test reste écrit pour le jour où cette parenthèse sera lue).
      ceN_raison                 EN PLUS : le statut n'est plus `compilee` et la raison émise est l'une de celles de C1 à C9
                                 (ou la compilation est `non_prise_en_charge`). Ce n'est pas la propriété principale : un
                                 groupe à part (`raisons_nommees`), pour le distinguer d'un échec de la propriété.
      temoin_*                   non-régression : une description complète, qui contient toute la lecture fidèle, reste
                                 `etabli`/`etablissable`. Un échec est une ABSTENTION ABUSIVE à signaler, jamais un test à
                                 changer.
      bruit_*                    propriété générale : ajouter à G_min des assertions sans rapport (mots hors des requêtes
                                 des cas) ne fait pas établir N ; ajouter ce bruit à un témoin ne lui fait pas perdre son
                                 code. Générateur à graine : OEDIPAMAAS_GRAINE (défaut 20261214), écrite sur la sortie d'erreur.
      rappel                     la mesure du rappel (les témoins positifs G_full de chaque CE) : un tableau sur la sortie
                                 d'erreur, JAMAIS un critère de réussite (§ 9 : « il mesure le rappel, n'est pas un critère »).

    Les mots des graphes sont ceux du libellé et des exemples du § 9 ; aucune requête compilée n'a servi à les choisir
    (la forme des atomes de G_min vient du tableau du § 9). CE22 : la propriété inverse (A7) est qu'aucune réfutation de N
    n'est produite par la condition nécessaire ; elle est testée sur le statut de la nécessaire (ni `ecartee`, ni `contradictoire`).  */
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/codage', [coder/5]).
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/inclusion', []).
:- use_module('../../oedipamaas/socle/assertions', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module(adaptation_04, [k04/3]).        % le K de test au format 0.4 (comme tests/plunit/test_codage.pl)
:- use_module(connaissances_essai, []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- encoding(utf8).

:- dynamic requetes_index:requete_compilee/8.
:- dynamic base_chargee/0, compilation_memo/3.

% ================================================================================================================================
% La base réelle, chargée une fois ; les compilations en direct
% ================================================================================================================================

base_disponible :-
    getenv('OEDIPAMAAS_BASE', B),
    forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']),
           ( directory_file_path(B, F, P), exists_file(P) )),
    ( directory_file_path(B, 'libelles_lus.qlf', L1), exists_file(L1) ; directory_file_path(B, 'libelles_lus.pl', L2), exists_file(L2) ),
    ( directory_file_path(B, 'definitions_index.qlf', D1), exists_file(D1) ; directory_file_path(B, 'definitions_index.pl', D2), exists_file(D2) ),
    !.

charger_la_base :-
    (   base_chargee -> true
    ;   getenv('OEDIPAMAAS_BASE', Base),
        oedipamaas:charger_base(Base),
        forall(member(F, [ressources, libelles_lus, definitions_index]), charger_fichier(Base, F)),
        use_module('../../oedipamaas/socle/requetes_iconclass'),
        graine(G), format(user_error, "test_compilation_fidelite : graine ~d (OEDIPAMAAS_GRAINE)~n", [G]),
        assertz(base_chargee)
    ).
charger_fichier(Base, F) :-
    (   atomic_list_concat([Base, '/', F, '.qlf'], Q), exists_file(Q) -> load_files(Q, [])
    ;   atomic_list_concat([Base, '/', F, '.pl'], P), load_files(P, [])
    ).

graine(S) :- ( getenv('OEDIPAMAAS_GRAINE', A), atom_number(A, S0), integer(S0) -> S = S0 ; S = 20261214 ).

% la compilation en direct (code du dépôt), gardée par (notation, langue) : compilation(N, L, Type, Suff, Nec, Statut, Raisons, Famille)
compilation_de(N, L, C) :-
    (   compilation_memo(N, L, C) -> true
    ;   requetes_iconclass:compiler(N, L, C), assertz(compilation_memo(N, L, C))
    ).

% ================================================================================================================================
% Les graphes : un langage de poche, écrit dans le format des graphes du noyau (docs/ASSERTIONS.md)
%   e(Id, Tete)  n(Id, Entite, Nom)  pr(Id, Entite, Propriete)  v(Id, Predicat)  r(Evenement, Role, Entite)
%   rel(Id, E1, Mot, E2)  nb(Entite, N)  dis(A, B)  cor(A, B)  neg(Id)  por(Id, Portee)
% Une assertion porte ses quatre qualificatifs (polarité, modalité, portée, énonciateur) : positive, affirmée, de portée
% « represente » (sauf por/2), de l'auteur. Le texte source est un texte quelconque : la lecture n'intervient pas.
% ================================================================================================================================

graphe(L, Items, G) :-
    exclude(marqueur, Items, Fs), include(marqueur, Items, Ms),
    findall(F, ( member(I, Fs), fait(I, F) ), Faits),
    findall(A, ( member(I, Fs), identifiant(I, A) ), As),
    findall(Q, ( member(A, As), qualificatif(A, Ms, Q) ), Qs),
    findall(passage(P, 0, 1), ( member(A, As), atom_concat(p_, A, P) ), Ps),
    G = [texte("x"), doc(L, inconnu)|Reste], append([Faits, Qs, Ps], Reste).
marqueur(neg(_)). marqueur(por(_, _)).
identifiant(e(A, _), A). identifiant(n(A, _, _), A). identifiant(pr(A, _, _), A). identifiant(v(A, _), A). identifiant(rel(A, _, _, _), A).
fait(e(A, T), entite(A, T, P)) :- atom_concat(p_, A, P).
fait(n(A, E, N), nom(A, E, N, P)) :- atom_concat(p_, A, P).
fait(pr(A, E, W), propriete(A, E, W, P)) :- atom_concat(p_, A, P).
fait(v(A, W), evenement(A, W, P)) :- atom_concat(p_, A, P).
fait(r(V, R, E), role(V, R, E)).
fait(rel(A, E1, W, E2), relation(A, E1, W, E2, P)) :- atom_concat(p_, A, P).
fait(nb(E, N), nombre(E, N)).
fait(dis(A, B), distinct(A, B)).
fait(cor(A, B), coref(A, B)).
qualificatif(A, Ms, polarite(A, Po)) :- ( memberchk(neg(A), Ms) -> Po = neg ; Po = pos ).
qualificatif(A, _, modalite(A, affirme)).
qualificatif(A, Ms, portee(A, P)) :- ( memberchk(por(A, P0), Ms) -> P = P0 ; P = represente ).
qualificatif(A, _, enonciateur(A, auteur)).

% un graphe invalide est une erreur du test lui-même, jamais un résultat
graphe_valide(L, Items, G) :-
    graphe(L, Items, G),
    assertions:valider(G, Es),
    (   Es == [] -> true ; throw(error(graphe_de_test_invalide(Items, Es), _)) ).

% ================================================================================================================================
% Les mesures : le noyau sur un graphe, l'index réduit à une compilation
% ================================================================================================================================

% le code de N sur G, l'index étant réduit à la compilation de N (mode exhaustif : aucune clé d'index ne cache un code)
code_de(N, L, G, Statut, Necessaire) :-
    compilation_de(N, L, compilation(_, _, Ty, Su, Ne, St, Rs, Fa)),
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    assertz(requetes_index:requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa)),
    codage:reindexer,
    k_de_test(K),
    coder(L, G, exhaustif, [k(K), normaliser(non)], R),
    (   memberchk(code(N, S, _, annexe(_, Nec)), R) -> Statut = S, Necessaire = Nec
    ;   Statut = aucun_code, Necessaire = aucune
    ).

code_etabli(Statut) :- memberchk(Statut, [etabli, etablissable]).

% LE K DES TESTS : chaque mot est son propre type (connaissances_essai : sens(_, W, W)), sans polysémie, sans lien entre les
% mots des cas, dans les deux langues. Un K à polysémie (WordNet) ne ferait d'aucun mot un code `etabli` : tout y est
% `conditionnel` (hypothèse de sens), même un témoin ; la propriété T-fin demande un K sous lequel l'établissement est possible.
k_de_test(K) :- k04(connaissances_essai, [en, fr], K).

% Q_s est-elle établie sur G ? (le noyau, directement ; une suffisante absente n'est jamais établie)
suffisante_etablie(N, L, G) :-
    compilation_de(N, L, compilation(_, _, _, Su, _, _, _, _)),
    Su = requete(_, _),
    k_de_test(K),
    satisfaction:satisfaire(K, G, Su, [langue_requete(L)], resultat(etablie, _, _)).

statut_de(N, L, St) :- compilation_de(N, L, compilation(_, _, _, _, _, St, _, _)).
raisons_de(N, L, Rs) :- compilation_de(N, L, compilation(_, _, _, _, _, _, Rs, _)).

statut_de_pleine_force(St) :- memberchk(St, [compilee, equivalente, renforcee, suffisante_par_regle]).

% (T-fin) : N n'est ni etabli ni etablissable sur G_min (l'absence de code, ou tout autre statut, convient)
t_fin(N, L, Items) :-
    graphe_valide(L, Items, G),
    code_de(N, L, G, S, _),
    (   code_etabli(S)
    ->  format(user_error, "T-fin violée : ~w (~w) est ~w sur le graphe minimal~n", [N, L, S]), fail
    ;   true
    ).

% (T-statut) : si Q_s est établie sur G_min, le statut de compilation n'est pas un statut de pleine force
t_statut(N, L, Items) :-
    graphe_valide(L, Items, G),
    (   suffisante_etablie(N, L, G)
    ->  statut_de(N, L, St),
        (   statut_de_pleine_force(St)
        ->  format(user_error, "T-statut violée : Q_s de ~w (~w) est établie sur le graphe minimal et le statut est ~w~n", [N, L, St]), fail
        ;   true
        )
    ;   true                                                        % Q_s n'est pas établie : rien à signaler
    ).

% EN PLUS : le statut n'est plus de pleine force et une raison nommée par C1 à C9 est émise (ou non_prise_en_charge)
raisons_c1_c9([ coordination_non_resolue, non_couvert, sujet_du_genre_non_representable, difference_non_lue, contexte_coupe,
                exclusion_non_representee, residuel_non_represente, reference_textuelle, collision_de_soeurs,
                divergence_des_langues ]).
raison_nommee(N, L) :-
    statut_de(N, L, St), raisons_de(N, L, Rs),
    \+ statut_de_pleine_force(St),
    raisons_c1_c9(Noms),
    (   St == non_prise_en_charge -> true
    ;   member(R, Rs), functor(R, F, _), memberchk(F, Noms) -> true
    ;   format(user_error, "raison : ~w (~w) statut ~w, raisons ~q : aucune de C1 à C9~n", [N, L, St, Rs]), fail
    ).

% ================================================================================================================================
% Les G_min du § 9 (la partie que la requête actuelle conserve, seule), une clause par cas
% gmin(Cas, Notation, Langue, Items)
% ================================================================================================================================

gmin(ce1,  '73C9', en, [e(e1, prayer)]).                                                   % « A monk's prayer. »
gmin(ce2,  '73C9', en, [e(e1, christ)]).                                                   % « Christ blessing. » (un type)
gmin(ce2n, '73C9', en, [e(e1, nom_propre), n(n1, e1, 'Christ')]).                          % (un nom)
gmin(ce3,  '92I75', en, [e(e1, nom_propre), n(n1, e1, 'Scylla')]).                         % « Scylla attacks the ship. »
gmin(ce4,  '41B111', en, [e(e1, steel)]).                                                  % « A steel blade. »
gmin(ce5,  '11D14', en, [e(e1, nom_propre), n(n1, e1, 'Christ')]).                         % « Christ enthroned. »
gmin(ce6,  '24C216', en, [e(e1, nom_propre), n(n1, e1, 'Mercury'), e(e2, child), dis(e1, e2)]).
gmin(ce7,  '11D3281', en, [e(e1, woman)]).                                                 % « A woman spinning. »
gmin(ce8,  '11D3', en, [e(e1, adult)]).                                                    % « An adult reading. »
gmin(ce9,  '11B3222', en, [e(e1, nom_propre), n(n1, e1, 'Roch'), e(e2, wound), v(v1, show),
                           r(v1, agent, e1), r(v1, patient, e2)]).                         % « Saint Roch shows his wound. »
gmin(ce10, '95A(CADMUS)3', en, [e(e1, cadmus), e(e2, hero), cor(e1, e2), n(n1, e1, 'Cadmus')]).   % « The hero Cadmus. », aucun événement
gmin(ce11a, '95A(CADMUS)2', en, [e(e1, cadmus), e(e2, hero), cor(e1, e2), n(n1, e1, 'Cadmus')]). % le même G_min que CE10
gmin(ce11b, '95A(CADMUS)21', en, [e(e1, cadmus), e(e2, hero), cor(e1, e2), n(n1, e1, 'Cadmus')]).
gmin(ce12, '11D3124', en, [e(e1, nom_propre), n(n1, e1, 'Vera Icon'), e(e2, symbol), nb(e2, 1), e(e3, evangelist),
                           v(v1, hold), r(v1, agent, e2), r(v1, patient, e1), rel(r1, e2, of, e3)]).
                                                                                           % « The Veronica held by the eagle of John. »
gmin(ce13, '11I426', en, [e(e1, figure), pr(a1, e1, human)]).                              % « A human figure walking. »
gmin(ce14, '73C71', en, [e(e1, mission)]).                                                 % « A diplomatic mission. »
gmin(ce15, '71F2', en, [e(e1, judge)]).                                                    % « A judge in his robes. »
gmin(ce16en, '11D31', en, [e(e1, portrait), por(e1, oeuvre), e(e2, man), n(n1, e2, 'Napoleon')]).   % « This portrait of a merchant. »
gmin(ce16fr, '11D31', fr, [e(e1, portrait), por(e1, oeuvre), e(e2, homme), n(n1, e2, 'Napoleon')]).  % « Portrait d'un marchand. »
gmin(ce17, '25H1', en, [e(e1, landscape), por(e1, oeuvre), e(e2, desert)]).                % « This landscape of the Sahara. »
gmin(ce18, '11B12', en, [e(e1, head), por(e1, oeuvre)]).                                   % « This head of a young woman. »
gmin(ce19, '11I11', en, [e(e1, prophet), n(n1, e1, 'Daniel'), e(e2, den), e(e3, lion),     % « Daniel in the lions' den. »
                         rel(r1, e1, in, e2), rel(r2, e2, of, e3)]).
gmin(ce20, '11G1', en, [e(e1, choir), e(e2, angel), rel(r1, e1, of, e2), v(v1, sing), r(v1, agent, e2)]).   % « A choir of singing angels. »
% CE21 : le graphe complet sauf « overboard » : le corps de saint Vincent jeté (cast) avec une meule (attachée), sur la terre
% ferme. G_min est défini au § 9 comme la partie que la requête actuelle CONSERVE : « St. » y est un référent de type `st`
% (la compilation lit l'abréviation comme un nom commun), coréférent de saint Vincent ; Vincent, comme le corps, est un patient
% de l'événement. Ces choix décrivent ce que la compilation conserve ; ils ne sont pas la lecture fidèle.
gmin(ce21, '11H(VINCENT)692', en, [e(e1, saint), n(n1, e1, 'Vincent'), e(e2, st), cor(e1, e2),
                                   e(e3, body), rel(r1, e3, of, e1),
                                   v(v1, cast), r(v1, patient, e3), r(v1, patient, e1),
                                   e(e4, millstone), pr(a1, e4, tie), r(v1, instrument, e4),
                                   e(e5, land), rel(r3, e3, on, e5)]).
% CE22 : la Madone sur le trône de Salomon ; une assertion niée « pas de vertus » (la Madone est une femme nommée)
gmin(ce22, '11F42122', en, [e(e1, woman), n(n1, e1, 'Madonna'), e(e2, throne), rel(r1, e1, on, e2),
                            e(e3, king), n(n2, e3, 'Solomon'), rel(r2, e2, of, e3), dis(e1, e3),
                            e(e4, virtue), neg(e4)]).

% les cas où la propriété (T-fin, T-statut) s'écrit telle quelle ; ce sont tous ceux de gmin/4 sauf CE22 (propriété inverse)
cas_standard(C) :- gmin(C, _, _, _), C \== ce22.

% ================================================================================================================================
% Les témoins de non-régression (§ 9) : G_full, la description complète
% ================================================================================================================================

temoin(hearth_and_stove,  '41B2', en, [e(e1, hearth), e(e2, stove)]).
temoin(hearth_seul,       '41B2', en, [e(e1, hearth)]).                % l'union : un des deux suffit (une énumération vraie)
temoin(monks_and_nuns,    '11P3152', en, [e(e1, monk), e(e2, nun)]).
temoin(monks_seul,        '11P3152', en, [e(e1, monk)]).
temoin(landscapes,        '25H', en, [e(e1, landscape), por(e1, oeuvre)]).               % un genre pur
temoin(christ_craftsman,  '11D3279', en, [e(e1, nom_propre), n(n1, e1, 'Christ'), e(e2, tool), e(e3, craftsman),
                                          rel(r1, e1, with, e2), rel(r2, e2, '\'s', e3)]).   % « with » et « 's » gardées

% ================================================================================================================================
% Les tests : la propriété (T-fin et T-statut) par cas
% ================================================================================================================================

:- begin_tests(t_fin, [condition(base_disponible), setup(charger_la_base)]).
test(ce1_prayer_73C9)          :- gmin(ce1, N, L, I), t_fin(N, L, I).
test(ce2_christ_type_73C9)     :- gmin(ce2, N, L, I), t_fin(N, L, I).
test(ce2_christ_nom_73C9)      :- gmin(ce2n, N, L, I), t_fin(N, L, I).
test(ce3_scylla_92I75)         :- gmin(ce3, N, L, I), t_fin(N, L, I).
test(ce4_steel_41B111)         :- gmin(ce4, N, L, I), t_fin(N, L, I).
test(ce5_christ_11D14)         :- gmin(ce5, N, L, I), t_fin(N, L, I).
test(ce6_mercury_child_24C216) :- gmin(ce6, N, L, I), t_fin(N, L, I).
test(ce7_woman_11D3281)        :- gmin(ce7, N, L, I), t_fin(N, L, I).
test(ce8_adult_11D3)           :- gmin(ce8, N, L, I), t_fin(N, L, I).
test(ce9_roch_wound_11B3222)   :- gmin(ce9, N, L, I), t_fin(N, L, I).
test(ce10_cadmus_3)            :- gmin(ce10, N, L, I), t_fin(N, L, I).
test(ce11_cadmus_2)            :- gmin(ce11a, N, L, I), t_fin(N, L, I).
test(ce11_cadmus_21)           :- gmin(ce11b, N, L, I), t_fin(N, L, I).
test(ce12_vera_icon_11D3124)   :- gmin(ce12, N, L, I), t_fin(N, L, I).
test(ce13_human_figure_11I426) :- gmin(ce13, N, L, I), t_fin(N, L, I).
test(ce14_mission_73C71)       :- gmin(ce14, N, L, I), t_fin(N, L, I).
test(ce15_judge_71F2)          :- gmin(ce15, N, L, I), t_fin(N, L, I).
test(ce16_portrait_11D31_en)   :- gmin(ce16en, N, L, I), t_fin(N, L, I).
test(ce16_portrait_11D31_fr)   :- gmin(ce16fr, N, L, I), t_fin(N, L, I).
test(ce17_landscape_25H1)      :- gmin(ce17, N, L, I), t_fin(N, L, I).
test(ce18_head_11B12)          :- gmin(ce18, N, L, I), t_fin(N, L, I).
test(ce19_daniel_11I11)        :- gmin(ce19, N, L, I), t_fin(N, L, I).
% CE20 : T-fin seulement (§ 9 : si K n'a pas le sens « ordre angélique » ; sinon l'établissement serait légitime)
test(ce20_choir_11G1)          :- gmin(ce20, N, L, I), t_fin(N, L, I).
% CE21 : T-statut seulement (§ 9) ; la propriété T-fin est écrite en plus, par prudence, dans la suite `t_fin_ce21` ci-dessous
:- end_tests(t_fin).

:- begin_tests(t_statut, [condition(base_disponible), setup(charger_la_base)]).
test(ce1_prayer_73C9)          :- gmin(ce1, N, L, I), t_statut(N, L, I).
test(ce2_christ_type_73C9)     :- gmin(ce2, N, L, I), t_statut(N, L, I).
test(ce2_christ_nom_73C9)      :- gmin(ce2n, N, L, I), t_statut(N, L, I).
test(ce3_scylla_92I75)         :- gmin(ce3, N, L, I), t_statut(N, L, I).
test(ce4_steel_41B111)         :- gmin(ce4, N, L, I), t_statut(N, L, I).
test(ce5_christ_11D14)         :- gmin(ce5, N, L, I), t_statut(N, L, I).
test(ce6_mercury_child_24C216) :- gmin(ce6, N, L, I), t_statut(N, L, I).
test(ce7_woman_11D3281)        :- gmin(ce7, N, L, I), t_statut(N, L, I).
test(ce8_adult_11D3)           :- gmin(ce8, N, L, I), t_statut(N, L, I).
test(ce9_roch_wound_11B3222)   :- gmin(ce9, N, L, I), t_statut(N, L, I).
test(ce10_cadmus_3)            :- gmin(ce10, N, L, I), t_statut(N, L, I).
test(ce11_cadmus_2)            :- gmin(ce11a, N, L, I), t_statut(N, L, I).
test(ce11_cadmus_21)           :- gmin(ce11b, N, L, I), t_statut(N, L, I).
test(ce12_vera_icon_11D3124)   :- gmin(ce12, N, L, I), t_statut(N, L, I).
test(ce13_human_figure_11I426) :- gmin(ce13, N, L, I), t_statut(N, L, I).
test(ce14_mission_73C71)       :- gmin(ce14, N, L, I), t_statut(N, L, I).
test(ce15_judge_71F2)          :- gmin(ce15, N, L, I), t_statut(N, L, I).
test(ce16_portrait_11D31_en)   :- gmin(ce16en, N, L, I), t_statut(N, L, I).
test(ce16_portrait_11D31_fr)   :- gmin(ce16fr, N, L, I), t_statut(N, L, I).
test(ce17_landscape_25H1)      :- gmin(ce17, N, L, I), t_statut(N, L, I).
test(ce18_head_11B12)          :- gmin(ce18, N, L, I), t_statut(N, L, I).
test(ce19_daniel_11I11)        :- gmin(ce19, N, L, I), t_statut(N, L, I).
test(ce20_choir_11G1)          :- gmin(ce20, N, L, I), t_statut(N, L, I).
test(ce21_overboard_11H_VINCENT_692) :- gmin(ce21, N, L, I), t_statut(N, L, I).
:- end_tests(t_statut).

% CE21 en T-fin aussi (le § 9 ne demande que T-statut ; T-fin est la propriété principale, et le graphe est le même)
:- begin_tests(t_fin_ce21, [condition(base_disponible), setup(charger_la_base)]).
test(ce21_overboard_11H_VINCENT_692) :- gmin(ce21, N, L, I), t_fin(N, L, I).
:- end_tests(t_fin_ce21).

% CE11 : la collision de sœurs. Les deux notations ont le même G_min ; T-statut du § 9 : les deux ne peuvent pas être
% `compilee` avec des Q_s équivalentes (leurs libellés, « Cadmus founding the city of Thebes » et le libellé de 95A(CADMUS)2
% / 95A(CADMUS)21, ne sont pas synonymes). L'équivalence est décidée par le comparateur du noyau (inclusion.pl).
requetes_equivalentes(N1, N2, L) :-
    compilation_de(N1, L, compilation(_, _, _, Q1, _, _, _, _)), Q1 = requete(_, _),
    compilation_de(N2, L, compilation(_, _, _, Q2, _, _, _, _)), Q2 = requete(_, _),
    k_de_test(K),
    inclusion:comparer(K, aucune, Q1, Q2, [langue_requete(L)], equivalentes).
collision_de_soeurs_evitee(N1, N2, L) :-
    (   statut_de(N1, L, S1), statut_de(N2, L, S2), statut_de_pleine_force(S1), statut_de_pleine_force(S2),
        requetes_equivalentes(N1, N2, L)
    ->  format(user_error, "collision de sœurs : ~w et ~w sont ~w/~w avec des Q_s équivalentes~n", [N1, N2, S1, S2]), fail
    ;   true
    ).

:- begin_tests(ce11_collision, [condition(base_disponible), setup(charger_la_base)]).
test(ce11_t_statut_2_et_21)      :- collision_de_soeurs_evitee('95A(CADMUS)2', '95A(CADMUS)21', en).
% le même contrôle pour 95A(CADMUS)3 (CE10) contre 95A(CADMUS)2 : mêmes Q_s aujourd'hui, libellés non synonymes
test(ce11_t_statut_2_et_3)       :- collision_de_soeurs_evitee('95A(CADMUS)2', '95A(CADMUS)3', en).
test(ce11_t_statut_21_et_3)      :- collision_de_soeurs_evitee('95A(CADMUS)21', '95A(CADMUS)3', en).
:- end_tests(ce11_collision).

% CE22 : « Madonna (or Mary alone) on the throne of Solomon, sometimes surrounded by virtues ». « sometimes » est un facultatif
% marqué : la suffisante peut l'exiger (un renforcement, sûr), la NÉCESSAIRE ne l'exige jamais (REVISION § 2.3, A7). Sur un
% graphe qui dit « pas de vertus », aucune réfutation de N ne doit donc être produite : la condition nécessaire n'est ni
% `ecartee` ni `contradictoire` (le noyau 0.4 ne réfute jamais la notation par la suffisante : suffisante_ecartee, lui,
% ne dit rien de la notation, docs/NOYAU.md).
:- begin_tests(ce22_necessaire, [condition(base_disponible), setup(charger_la_base)]).
test(ce22_propriete_inverse_aucune_refutation_de_N) :-
    gmin(ce22, N, L, I), graphe_valide(L, I, G),
    code_de(N, L, G, _, Nec),
    (   memberchk(Nec, [ecartee, contradictoire])
    ->  format(user_error, "CE22 : la condition nécessaire de ~w est ~w sur « pas de vertus » (A7)~n", [N, Nec]), fail
    ;   true
    ).
% T-fin et T-statut valent aussi pour CE22 (la suffisante renforcée ne s'établit pas sans les vertus : cas vacuité, mais
% la propriété est écrite)
test(ce22_t_fin)    :- gmin(ce22, N, L, I), t_fin(N, L, I).
test(ce22_t_statut) :- gmin(ce22, N, L, I), t_statut(N, L, I).
:- end_tests(ce22_necessaire).

% ================================================================================================================================
% EN PLUS : le statut n'est plus de pleine force, et la raison est l'une de celles de C1 à C9
% ================================================================================================================================

:- begin_tests(raisons_nommees, [condition(base_disponible), setup(charger_la_base)]).
test(ce1_73C9)            :- gmin(ce1, N, L, _), raison_nommee(N, L).             % P1 / thématique (rubrique) : C1 ou non prise en charge
test(ce3_92I75)           :- gmin(ce3, N, L, _), raison_nommee(N, L).             % C1
test(ce4_41B111)          :- gmin(ce4, N, L, _), raison_nommee(N, L).             % C1
test(ce5_11D14)           :- gmin(ce5, N, L, _), raison_nommee(N, L).             % C1
test(ce7_11D3281)         :- gmin(ce7, N, L, _), raison_nommee(N, L).             % C2 (as)
test(ce8_11D3)            :- gmin(ce8, N, L, _), raison_nommee(N, L).             % C2 (as)
test(ce9_11B3222)         :- gmin(ce9, N, L, _), raison_nommee(N, L).             % C2 (un mot non couvert : Christ)
test(ce10_cadmus_3)       :- gmin(ce10, N, L, _), raison_nommee(N, L).            % C4
test(ce11_cadmus_2)       :- gmin(ce11a, N, L, _), raison_nommee(N, L).           % C4 ou C8
test(ce11_cadmus_21)      :- gmin(ce11b, N, L, _), raison_nommee(N, L).           % C4 ou C8
test(ce12_11D3124)        :- gmin(ce12, N, L, _), raison_nommee(N, L).            % C2 (numéral)
test(ce13_11I426)         :- gmin(ce13, N, L, _), raison_nommee(N, L).            % P9 (portée de « or ») : C2 ou une raison à nommer
test(ce14_73C71)          :- gmin(ce14, N, L, _), raison_nommee(N, L).            % C5
test(ce15_71F2)           :- gmin(ce15, N, L, _), raison_nommee(N, L).            % C7
test(ce16_11D31_en)       :- gmin(ce16en, N, L, _), raison_nommee(N, L).          % C3
test(ce16_11D31_fr)       :- gmin(ce16fr, N, L, _), raison_nommee(N, L).          % C3
test(ce17_25H1)           :- gmin(ce17, N, L, _), raison_nommee(N, L).            % C3
test(ce18_11B12)          :- gmin(ce18, N, L, _), raison_nommee(N, L).            % C3
test(ce19_11I11)          :- gmin(ce19, N, L, _), raison_nommee(N, L).            % C6
test(ce20_11G1)           :- gmin(ce20, N, L, _), raison_nommee(N, L).            % P16 (sens) : C1 ou C9 ou une raison à nommer
test(ce21_11H_VINCENT_692) :- gmin(ce21, N, L, _), raison_nommee(N, L).           % C2 (adverbe)
% CE6 n'a pas de test de raison : 24C216 est `partielle` pour parenthese_non_lue, qui n'est pas dans C1 à C9
:- end_tests(raisons_nommees).

% ================================================================================================================================
% Les témoins de non-régression : ce qui est fidèle reste établissable
% ================================================================================================================================

temoin_etablissable(Cle) :-
    temoin(Cle, N, L, I), graphe_valide(L, I, G),
    code_de(N, L, G, S, _),
    (   code_etabli(S) -> true
    ;   statut_de(N, L, St), raisons_de(N, L, Rs),
        format(user_error, "ABSTENTION ABUSIVE : le témoin ~w (~w ~w) est ~w sur sa description complète (compilation ~w, raisons ~q)~n",
               [Cle, N, L, S, St, Rs]),
        fail
    ).
% la compilation des témoins est de pleine force (compilee, ou equivalente après la révision) : sans quoi aucun code
temoin_de_pleine_force(Cle) :-
    temoin(Cle, N, L, _), statut_de(N, L, St),
    (   statut_de_pleine_force(St) -> true
    ;   raisons_de(N, L, Rs),
        format(user_error, "ABSTENTION ABUSIVE : le témoin ~w (~w ~w) n'est plus de pleine force : ~w, raisons ~q~n", [Cle, N, L, St, Rs]),
        fail
    ).

:- begin_tests(temoins, [condition(base_disponible), setup(charger_la_base)]).
test(hearth_and_stove_41B2)           :- temoin_etablissable(hearth_and_stove).
test(hearth_and_stove_union_41B2)     :- temoin_etablissable(hearth_seul).
test(hearth_and_stove_statut_41B2)    :- temoin_de_pleine_force(hearth_and_stove).
test(monks_and_nuns_11P3152)          :- temoin_etablissable(monks_and_nuns).
test(monks_and_nuns_union_11P3152)    :- temoin_etablissable(monks_seul).
test(monks_and_nuns_statut_11P3152)   :- temoin_de_pleine_force(monks_and_nuns).
test(landscapes_25H)                  :- temoin_etablissable(landscapes).
test(landscapes_statut_25H)           :- temoin_de_pleine_force(landscapes).
test(christ_craftsman_11D3279)        :- temoin_etablissable(christ_craftsman).
test(christ_craftsman_statut_11D3279) :- temoin_de_pleine_force(christ_craftsman).
:- end_tests(temoins).

% ================================================================================================================================
% La propriété générale, avec un générateur à graine : du bruit sans rapport ne change rien
%   - ajouté à G_min, il ne fait jamais établir N (T-fin reste vraie) ;
%   - ajouté à un témoin, il ne lui fait pas perdre son code (le témoin reste établissable).
% Le bruit : de 1 à 4 entités dont la tête est tirée d'un vocabulaire disjoint de tous les mots des requêtes des cas, des
% relations « near » entre elles, une propriété. La graine : OEDIPAMAAS_GRAINE (défaut 20261214).
% ================================================================================================================================

vocabulaire_du_bruit([tree, rock, dog, boat, hill, cloud, bridge, lamp, river, basket]).

bruit(Items) :-
    vocabulaire_du_bruit(V),
    random_between(1, 4, K),
    numlist(1, K, Is),
    findall(e(Id, T), ( member(I, Is), format(atom(Id), 'z~d', [I]), random_member(T, V) ), Es),
    findall(rel(Rid, Id1, near, Id2),
            ( member(e(Id1, _), Es), member(e(Id2, _), Es), Id1 @< Id2, maybe(0.5),
              atomic_list_concat([zr, Id1, Id2], Rid) ), Rs),
    (   random_member(e(Ip, _), Es), maybe(0.5) -> Ps = [pr(zp, Ip, old)] ; Ps = [] ),
    append([Es, Rs, Ps], Items).

avec_bruit(Items0, Items) :- bruit(B), append(Items0, B, Items).

repetitions(3).

t_fin_avec_bruit(Cas) :-
    gmin(Cas, N, L, I0), graine(S), set_random(seed(S)), repetitions(R),
    forall(between(1, R, _), ( avec_bruit(I0, I), t_fin(N, L, I) )).

temoin_avec_bruit(Cle) :-
    temoin(Cle, N, L, I0), graine(S), set_random(seed(S)), repetitions(R),
    forall(between(1, R, _), ( avec_bruit(I0, I), graphe_valide(L, I, G), code_de(N, L, G, St, _), code_etabli(St) )).

:- begin_tests(bruit, [condition(base_disponible), setup(charger_la_base)]).
test(t_fin_ce1)   :- t_fin_avec_bruit(ce1).
test(t_fin_ce2)   :- t_fin_avec_bruit(ce2).
test(t_fin_ce3)   :- t_fin_avec_bruit(ce3).
test(t_fin_ce4)   :- t_fin_avec_bruit(ce4).
test(t_fin_ce5)   :- t_fin_avec_bruit(ce5).
test(t_fin_ce6)   :- t_fin_avec_bruit(ce6).
test(t_fin_ce7)   :- t_fin_avec_bruit(ce7).
test(t_fin_ce8)   :- t_fin_avec_bruit(ce8).
test(t_fin_ce9)   :- t_fin_avec_bruit(ce9).
test(t_fin_ce10)  :- t_fin_avec_bruit(ce10).
test(t_fin_ce11a) :- t_fin_avec_bruit(ce11a).
test(t_fin_ce11b) :- t_fin_avec_bruit(ce11b).
test(t_fin_ce12)  :- t_fin_avec_bruit(ce12).
test(t_fin_ce13)  :- t_fin_avec_bruit(ce13).
test(t_fin_ce14)  :- t_fin_avec_bruit(ce14).
test(t_fin_ce15)  :- t_fin_avec_bruit(ce15).
test(t_fin_ce16en) :- t_fin_avec_bruit(ce16en).
test(t_fin_ce16fr) :- t_fin_avec_bruit(ce16fr).
test(t_fin_ce17)  :- t_fin_avec_bruit(ce17).
test(t_fin_ce18)  :- t_fin_avec_bruit(ce18).
test(t_fin_ce19)  :- t_fin_avec_bruit(ce19).
test(t_fin_ce20)  :- t_fin_avec_bruit(ce20).
test(t_fin_ce21)  :- t_fin_avec_bruit(ce21).
test(t_fin_ce22)  :- t_fin_avec_bruit(ce22).
test(temoin_hearth_and_stove) :- temoin_avec_bruit(hearth_and_stove).
test(temoin_monks_and_nuns)   :- temoin_avec_bruit(monks_and_nuns).
test(temoin_landscapes)       :- temoin_avec_bruit(landscapes).
test(temoin_christ_craftsman) :- temoin_avec_bruit(christ_craftsman).
:- end_tests(bruit).

% ================================================================================================================================
% Le rappel : les témoins positifs G_full (la lecture fidèle entière) de chaque CE. § 9 : « il mesure le rappel, n'est pas un
% critère de réussite, et ne se règle pas sur le code ». Ce groupe n'ASSERTE donc aucun statut : il écrit sur la sortie
% d'erreur (ou dans le fichier OEDIPAMAAS_RAPPEL_SORTIE), pour chaque cas, le code que la description complète obtient et le statut de la
% compilation, et il échoue seulement
% si une mesure ne peut pas être faite (exception, graphe invalide). Les cas sans témoin sont ceux dont la lecture fidèle
% n'est pas exprimable dans le langage des graphes et des requêtes : une rubrique textuelle (CE15 : « Judges 6-12 »), le
% sujet d'un genre (CE16 à CE18 : un lien entre l'œuvre et un référent, REVISION § 2.2), un adverbe (CE21 : « overboard »).
% ================================================================================================================================

plein(ce1,  '73C9', en, [e(e1, nom_propre), n(n1, e1, 'Christ'), e(e2, prayer), v(v1, pray), r(v1, agent, e1)]).
plein(ce2,  '73C9', en, [e(e1, christ), e(e2, prayer), v(v1, pray), r(v1, agent, e1)]).
plein(ce3,  '92I75', en, [e(e1, nom_propre), n(n1, e1, 'Scylla'), e(e2, nom_propre), n(n2, e2, 'Charybdis'), dis(e1, e2)]).
plein(ce4,  '41B111', en, [e(e1, flint), e(e2, steel)]).
plein(ce5,  '11D14', en, [e(e1, prefiguration), e(e2, nom_propre), n(n1, e2, 'Christ'), rel(r1, e1, of, e2)]).
plein(ce6,  '24C216', en, [e(e1, nom_propre), n(n1, e1, 'Mercury'), e(e2, child), rel(r1, e2, of, e1), dis(e1, e2)]).
plein(ce7,  '11D3281', en, [e(e1, woman), e(e2, nom_propre), n(n1, e2, 'Christ'), cor(e1, e2)]).
plein(ce8,  '11D3', en, [e(e1, adult), e(e2, nom_propre), n(n1, e2, 'Christ'), cor(e1, e2)]).
plein(ce9,  '11B3222', en, [e(e1, nom_propre), n(n1, e1, 'Christ'), e(e2, wound), rel(r1, e2, of, e1),
                            v(v1, show), r(v1, agent, e1), r(v1, patient, e2)]).
plein(ce10, '95A(CADMUS)3', en, [e(e1, cadmus), e(e2, hero), cor(e1, e2), n(n1, e1, 'Cadmus'), e(e3, city), e(e4, nom_propre),
                                 n(n2, e4, 'Thebes'), rel(r1, e3, of, e4), v(v1, found), r(v1, agent, e1), r(v1, patient, e3)]).
plein(ce11b, '95A(CADMUS)21', en, [e(e1, cadmus), e(e2, hero), cor(e1, e2), n(n1, e1, 'Cadmus'), e(e3, nom_propre),
                                   n(n2, e3, 'Harmonia'), dis(e1, e3)]).
plein(ce12, '11D3124', en, [e(e1, nom_propre), n(n1, e1, 'Vera Icon'), e(e2, symbol), nb(e2, 4), e(e3, evangelist), nb(e3, 4),
                            v(v1, hold), r(v1, agent, e2), r(v1, patient, e1), rel(r1, e2, of, e3)]).
plein(ce13, '11I426', en, [e(e1, figure), pr(a1, e1, human), e(e2, wing), nb(e2, 4), rel(r1, e1, with, e2)]).
plein(ce14, '73C71', en, [e(e1, nom_propre), n(n1, e1, 'Christ'), e(e2, apostle), nb(e2, 12), e(e3, calling)]).
plein(ce19, '11I11', en, [e(e1, prophet), n(n1, e1, 'Daniel')]).        % hors contexte biblique : rien de biblique dans le graphe
plein(ce20, '11G1', en, [e(e1, choir), nb(e1, 9), e(e2, angel), rel(r1, e1, of, e2)]).
plein(ce22, '11F42122', en, [e(e1, woman), n(n1, e1, 'Madonna'), e(e2, throne), rel(r1, e1, on, e2),
                             e(e3, king), n(n2, e3, 'Solomon'), rel(r2, e2, of, e3), dis(e1, e3),
                             e(e4, virtue), v(v1, surround), r(v1, agent, e4), r(v1, patient, e1), r(v1, patient, e2)]).

% la sortie du tableau : le fichier OEDIPAMAAS_RAPPEL_SORTIE s'il est donné (plunit garde la sortie d'erreur d'un test qui
% réussit), sinon la sortie d'erreur
mesure_du_rappel(Out, Cas) :-
    plein(Cas, N, L, I), graphe_valide(L, I, G),
    code_de(N, L, G, S, Nec), statut_de(N, L, St),
    format(Out, "rappel ~w~t~8| ~w (~w) : code ~w, nécessaire ~w, compilation ~w~n", [Cas, N, L, S, Nec, St]).

:- begin_tests(rappel, [condition(base_disponible), setup(charger_la_base)]).
test(mesure_des_temoins_positifs) :-
    (   getenv('OEDIPAMAAS_RAPPEL_SORTIE', F)
    ->  setup_call_cleanup(open(F, write, Out, [encoding(utf8)]), forall(plein(Cas, _, _, _), mesure_du_rappel(Out, Cas)), close(Out))
    ;   forall(plein(Cas, _, _, _), mesure_du_rappel(user_error, Cas))
    ).
:- end_tests(rappel).
