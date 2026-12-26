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
      invariant_echantillon      le § 1 sur des échantillons de l'index d'AVANT : OEDIPAMAAS_INDEX_AVANT (chemin d'un requetes_index.pl produit
                                 avant le chantier A, avec son .code.empreinte voisin ; voir le groupe). Sans la variable, le groupe est sauté
                                 avec un message ; avec une entrée invalide, il échoue.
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
:- use_module('../../oedipamaas/socle/renforcement', []).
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
        fidelite:charger_registre_de_la_base(Base),               % C14 : le registre de la base, ou son absence déclarée (compiler_avec_voisins/3)
        injecter_la_regle_d_essai,
        graine(G), format(user_error, "test_compilation_fidelite : graine ~d (OEDIPAMAAS_GRAINE)~n", [G]),
        assertz(base_chargee)
    ).
% SPEC_COORD_CLASSES v0.2, § 3 : avant l'inscription au registre, les tests emploient une règle d'essai injectée ; une fois l'entrée
% inscrite, rien n'est ajouté. Elle ne vaut que pour ce processus (les sous-processus lisent le registre du dépôt).
injecter_la_regle_d_essai :-
    (   renforcement:regle_de_renforcement(coordination_de_classe, _, _) -> true
    ;   assertz(renforcement:regle_de_renforcement(coordination_de_classe, 'docs/preuves/COORDINATION_DE_CLASSE.md',
                                                   'revue d''essai du test'))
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
temoin(hearth_seul,       '41B2', en, [e(e1, hearth)]).                % une tête seule : n'établit pas (R1 de SPEC_COORD_CLASSES)
temoin(monks_and_nuns,    '11P3152', en, [e(e1, monk), e(e2, nun)]).
temoin(monks_seul,        '11P3152', en, [e(e1, monk)]).
temoin(stove_seul,        '41B2', en, [e(e1, stove)]).
temoin(nuns_seul,         '11P3152', en, [e(e1, nun)]).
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

% SPEC_COORD_CLASSES v0.2, R1 et R5, amendements v0.3 ; F-28 R4 : « X and Y » exige X et Y. Une tête seule ne donne ni `etabli` ni
% `etablissable` ; les deux têtes donnent `etablissable` (la note de renforcement plafonne : jamais `etabli`).
temoin_n_etablit_pas(Cle) :- temoin(Cle, N, L, I), t_fin(N, L, I).
temoin_etablissable_seulement(Cle) :-
    temoin(Cle, N, L, I), graphe_valide(L, I, G), code_de(N, L, G, S, _),
    (   S == etablissable -> true
    ;   format(user_error, "témoin ~w (~w ~w) : code ~w, attendu etablissable~n", [Cle, N, L, S]), fail ).

:- begin_tests(temoins, [condition(base_disponible), setup(charger_la_base)]).
test(hearth_and_stove_41B2)           :- temoin_etablissable(hearth_and_stove).
test(hearth_seul_n_etablit_pas_41B2)  :- temoin_n_etablit_pas(hearth_seul).
test(stove_seul_n_etablit_pas_41B2)   :- temoin_n_etablit_pas(stove_seul).
test(hearth_and_stove_etablissable_jamais_etabli_41B2) :- temoin_etablissable_seulement(hearth_and_stove).
test(hearth_and_stove_statut_41B2)    :- temoin_de_pleine_force(hearth_and_stove).
test(monks_and_nuns_11P3152)          :- temoin_etablissable(monks_and_nuns).
test(monks_seul_n_etablit_pas_11P3152) :- temoin_n_etablit_pas(monks_seul).
test(nuns_seul_n_etablit_pas_11P3152) :- temoin_n_etablit_pas(nuns_seul).
test(monks_and_nuns_etablissable_jamais_etabli_11P3152) :- temoin_etablissable_seulement(monks_and_nuns).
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

% ================================================================================================================================
% LES CORRECTIONS APRÈS LA REVUE : R1 à R5 (corrections de C1 et C2) et C10 à C13 (raisons nouvelles)
% SPÉCIFICATION : docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 6 (le principe et l'invariant : §§ 1 à 3). Les attendus (statut,
% raison nommée) viennent du tableau du § 6 et de ses critères écrits ; jamais d'une sortie du code corrigé.
%
% CE23 à CE39 : un cas par témoin du § 6 (chacun compile en direct par requetes_iconclass:compiler/3, comme CE1 à CE22).
%   statut          `partielle` (le statut d'avant est `compilee`) ;
%   raison          la raison nommée du tableau (coordination_non_resolue/1, non_couvert/1, possessif_non_lie/1,
%                   groupe_lu_comme_union, contexte_coupe) ; les raisons d'avant sont conservées, la nouvelle s'y ajoute ;
%   requêtes        la suffisante ET la nécessaire sont INCHANGÉES (§ 1 : « aucune requête n'est modifiée »). Référence : les
%                   requêtes de la compilation d'avant les corrections (le code de 05fe45f), qui est par le § 1 la même après ; elles
%                   sont écrites ci-dessous (golden/8), à un renommage près des variables v(_).
%   propriété       T-fin et T-statut de la revue, sur le graphe minimal du contre-exemple (§ 9 du protocole) : les mêmes
%                   définitions que CE1 à CE22 ; avec du bruit (graine OEDIPAMAAS_GRAINE) pour T-fin.
% Les témoins qui DOIVENT RESTER `compilee` (11D3279 pour R1, un trait d'union couvert par un seul atome pour R2) et les
% contrôles négatifs (la même construction sans la perte) : groupe `apres_revue_temoins`.
% L'invariant du § 1 : groupe `invariant_des_corrections` (une compilation déjà partielle ou non prise en charge est inchangée ; un
% échantillon de l'index d'avant, graine OEDIPAMAAS_GRAINE).
% R5 : groupe `r5_pas_de_repli_silencieux` (sous-processus : la morphologie absente, une erreur de lecture de l'autre langue).
% ================================================================================================================================

% --- les requêtes d'avant : golden(Id, Notation, Langue, Type, StatutAvant, RaisonsAvant, Suffisante, Necessaire) ---------------
% Ces termes sont ceux de la compilation du code d'avant les corrections de ce lot (05fe45f), conservés pour vérifier le § 1
% (aucune requête n'est modifiée). Ils ne servent jamais d'attendu pour le statut ou la raison.
golden(ce23, '11P1184', fr, classe, compilee, [],
       requete('11P1184',et([nom(v(e_1_12),['SYNAGOGA']),evenement(v(v_1_10),dévoiler),role(v(v_1_10),patient,v(e_1_12))])),
       requete('11P1184',nom(v(e_1_12),['SYNAGOGA']))).
golden(ce24, '11L61', en, classe, compilee, [],
       requete('11L61',et([type(v(e_1_8),st),nom(v(e_1_10),['AUGUSTINE']),nom(v(e_1_2),['DE']),relation(v(e_1_2),by,v(e_1_8)),meme(v(e_1_8),v(e_1_10)),distincts(v(e_1_10),v(e_1_2))])),
       requete('11L61',et([type(v(e_1_8),st),nom(v(e_1_10),['AUGUSTINE']),nom(v(e_1_2),['DE'])]))).
golden(ce25, '11D3279', en, classe, compilee, [],
       requete('11D3279',et([type(v(e_1_7),craftsman),type(v(e_1_9),tool),nom(v(e_1_5),['CHRIST']),relation(v(e_1_9),'\'s',v(e_1_7)),relation(v(e_1_5),with,v(e_1_9))])),
       requete('11D3279',et([type(v(e_1_7),craftsman),type(v(e_1_9),tool),nom(v(e_1_5),['CHRIST'])]))).
golden(ce26a, '73C5', fr, scene, compilee, [],
       requete('73C5',et([type(v(e_1_2),miracle),type(v(e_1_6),résurrection),type(v(e_1_8),mort),nom(v(e_1_4),['JESUS-CHRIST']),relation(v(e_1_2),de,v(e_1_4)),relation(v(e_1_6),de,v(e_1_8)),meme(v(e_1_2),v(e_1_6))])),
       requete('73C5',et([type(v(e_1_2),miracle),type(v(e_1_6),résurrection),type(v(e_1_8),mort),nom(v(e_1_4),['JESUS-CHRIST'])]))).
golden(ce26b, '11H(CHRISTOPHER)52', en, scene, compilee, [],
       requete('11H(CHRISTOPHER)52',et([type(v(e_1_1),st),type(v(e_1_11),shoulder),type(v(e_1_5),horseback),nom(v(e_1_3),['CHRISTOPHE','CHRISTOPHER']),nom(v(e_1_8),['CHRIST-CHILD']),relation(v(e_1_8),on,v(e_1_11)),relation(v(e_1_1),on,v(e_1_5)),relation(v(e_1_5),with,v(e_1_8)),meme(v(e_1_1),v(e_1_3)),distincts(v(e_1_3),v(e_1_8))])),
       requete('11H(CHRISTOPHER)52',et([type(v(e_1_1),st),type(v(e_1_11),shoulder),type(v(e_1_5),horseback),nom(v(e_1_3),['CHRISTOPHE','CHRISTOPHER']),nom(v(e_1_8),['CHRIST-CHILD'])]))).
golden(ce27, '49G83', en, classe, compilee, [],
       requete('49G83',ou([et([type(v(e_1_3),implement),type(v(e_1_5),pharmacist),relation(v(e_1_3),of,v(e_1_5))]),type(v(e_1_1),tool)])),
       requete('49G83',ou([et([type(v(e_1_3),implement),type(v(e_1_5),pharmacist)]),type(v(e_1_1),tool)]))).
golden(ce28, '61E', fr, classe, compilee, [],
       requete('61E',ou([et([type(v(e_1_1),nom),type(v(e_1_3),ville),relation(v(e_1_1),de,v(e_1_3))]),type(v(e_1_6),village)])),
       requete('61E',ou([et([type(v(e_1_1),nom),type(v(e_1_3),ville)]),type(v(e_1_6),village)]))).
golden(ce29, '47B211', fr, classe, compilee, [],
       requete('47B211',ou([et([relation(v(e_1_1),de,v(e_1_3)),type(v(e_1_1),industrie),type(v(e_1_3),fer)]),type(v(e_1_7),acier)])),
       requete('47B211',ou([et([type(v(e_1_1),industrie),type(v(e_1_3),fer)]),type(v(e_1_7),acier)]))).
golden(ce30, '34B121', fr, classe, compilee, [],
       requete('34B121',ou([type(v(e_1_1),chat),type(v(e_1_3),souris)])),
       requete('34B121',ou([type(v(e_1_1),chat),type(v(e_1_3),souris)]))).
golden(ce31, '41C331', fr, classe, compilee, [],
       requete('41C331',ou([type(v(e_1_1),tasse),type(v(e_1_3),soucoupe)])),
       requete('41C331',ou([type(v(e_1_1),tasse),type(v(e_1_3),soucoupe)]))).
golden(ce32, '42B541', fr, scene, compilee, [],
       requete('42B541',et([type(v(e_1_3),père),evenement(v(v_1_1),tuer),role(v(v_1_1),patient,v(e_1_3))])),
       requete('42B541',type(v(e_1_3),père))).
golden(ce33, '11H(FOURTEEN HOLY HELPERS)', en, individu, compilee, [],
       % LOT 1 (docs/CAMPAGNE_B_LOT1.md v2, § 1, tableau d'exemples + R-K règle 5 : la liste de 11H(FOURTEEN HOLY HELPERS) est « FOURTEEN HOLY HELPERS » seul, en et fr ; § 5, « Tests existants touchés ») : liste d'avant le lot 1, gardée ici pour mémoire :
       %   requete('11H(FOURTEEN HOLY HELPERS)',nom(v(p),['ACACE','ACHATIUS','BARBARA','BARBE','BLAISE','CATHERINE D\'ALEXANDRIE','CATHERINE OF ALEXANDRIA','CHRISTOPHE','CHRISTOPHER','CYRIACUS OF ROME','CYRIAQUE DE ROME','DENIS','ERASME','ERASMUS','EUSTACE','EUSTACHE','FOURTEEN HOLY HELPERS','GEORGE','GEORGES','GILES','GILLES','GUI','MARGARET','MARGUERITE','PANTALEON','VITUS'])),
       %   requete('11H(FOURTEEN HOLY HELPERS)',nom(v(p),['ACACE','ACHATIUS','BARBARA','BARBE','BLAISE','CATHERINE D\'ALEXANDRIE','CATHERINE OF ALEXANDRIA','CHRISTOPHE','CHRISTOPHER','CYRIACUS OF ROME','CYRIAQUE DE ROME','DENIS','ERASME','ERASMUS','EUSTACE','EUSTACHE','FOURTEEN HOLY HELPERS','GEORGE','GEORGES','GILES','GILLES','GUI','MARGARET','MARGUERITE','PANTALEON','VITUS']))).
       requete('11H(FOURTEEN HOLY HELPERS)',nom(v(p),['FOURTEEN HOLY HELPERS'])),
       requete('11H(FOURTEEN HOLY HELPERS)',nom(v(p),['FOURTEEN HOLY HELPERS']))).
golden(ce34, '11H(FOURTEEN HOLY HELPERS)', fr, individu, compilee, [],
       % LOT 1 (docs/CAMPAGNE_B_LOT1.md v2, § 1, tableau d'exemples + R-K règle 5 : la liste de 11H(FOURTEEN HOLY HELPERS) est « FOURTEEN HOLY HELPERS » seul, en et fr ; § 5, « Tests existants touchés ») : liste d'avant le lot 1, gardée ici pour mémoire :
       %   requete('11H(FOURTEEN HOLY HELPERS)',nom(v(p),['ACACE','ACHATIUS','BARBARA','BARBE','BLAISE','CATHERINE D\'ALEXANDRIE','CATHERINE OF ALEXANDRIA','CHRISTOPHE','CHRISTOPHER','CYRIACUS OF ROME','CYRIAQUE DE ROME','DENIS','ERASME','ERASMUS','EUSTACE','EUSTACHE','FOURTEEN HOLY HELPERS','GEORGE','GEORGES','GILES','GILLES','GUI','MARGARET','MARGUERITE','PANTALEON','VITUS'])),
       %   requete('11H(FOURTEEN HOLY HELPERS)',nom(v(p),['ACACE','ACHATIUS','BARBARA','BARBE','BLAISE','CATHERINE D\'ALEXANDRIE','CATHERINE OF ALEXANDRIA','CHRISTOPHE','CHRISTOPHER','CYRIACUS OF ROME','CYRIAQUE DE ROME','DENIS','ERASME','ERASMUS','EUSTACE','EUSTACHE','FOURTEEN HOLY HELPERS','GEORGE','GEORGES','GILES','GILLES','GUI','MARGARET','MARGUERITE','PANTALEON','VITUS']))).
       requete('11H(FOURTEEN HOLY HELPERS)',nom(v(p),['FOURTEEN HOLY HELPERS'])),
       requete('11H(FOURTEEN HOLY HELPERS)',nom(v(p),['FOURTEEN HOLY HELPERS']))).
golden(ce35, '98B(SEVEN SAGES)', en, individu, compilee, [],
       % LOT 1 (docs/CAMPAGNE_B_LOT1.md v2, § 1 R-C règles 1 et 2 + § 5 « Tests existants touchés » : « seven sages of Greece » : GREECE est le complément du nom de relation « sages » et n'est pas un nom de SEVEN SAGES) : liste d'avant le lot 1, gardée ici pour mémoire :
       %   requete('98B(SEVEN SAGES)',nom(v(p),['GREECE','SEPT SAGES DE GRECE','SEVEN SAGES'])),
       %   requete('98B(SEVEN SAGES)',nom(v(p),['GREECE','SEPT SAGES DE GRECE','SEVEN SAGES']))).
       requete('98B(SEVEN SAGES)',nom(v(p),['SEPT SAGES DE GRECE','SEVEN SAGES'])),
       requete('98B(SEVEN SAGES)',nom(v(p),['SEPT SAGES DE GRECE','SEVEN SAGES']))).
golden(ce36, '98B(SEVEN SAGES)', fr, individu, compilee, [],
       % LOT 1 (docs/CAMPAGNE_B_LOT1.md v2, § 1 R-C règles 1 et 2 + § 5 « Tests existants touchés » : « seven sages of Greece » : GREECE est le complément du nom de relation « sages » et n'est pas un nom de SEVEN SAGES) : liste d'avant le lot 1, gardée ici pour mémoire :
       %   requete('98B(SEVEN SAGES)',nom(v(p),['GREECE','SEPT SAGES DE GRECE','SEVEN SAGES'])),
       %   requete('98B(SEVEN SAGES)',nom(v(p),['GREECE','SEPT SAGES DE GRECE','SEVEN SAGES']))).
       requete('98B(SEVEN SAGES)',nom(v(p),['SEPT SAGES DE GRECE','SEVEN SAGES'])),
       requete('98B(SEVEN SAGES)',nom(v(p),['SEPT SAGES DE GRECE','SEVEN SAGES']))).
golden(ce37, '31A4191', en, classe, compilee, [],
       requete('31A4191',et([type(v(e_1_1),person),type(v(e_1_5),arm),relation(v(e_1_1),with,v(e_1_5))])),
       requete('31A4191',et([type(v(e_1_1),person),type(v(e_1_5),arm)]))).
golden(ce38, '31A2611', en, classe, compilee, [],
       requete('31A2611',et([type(v(e_1_2),leg),propriete(v(e_1_2),straight)])),
       requete('31A2611',type(v(e_1_2),leg))).
golden(ce39, '92A', en, classe, compilee, [],
       requete('92A',ou([nom(v(e_1_10),['NEPTUNE']),nom(v(e_1_12),['CERES']),nom(v(e_1_14),['APOLLO']),nom(v(e_1_16),['DIANA']),nom(v(e_1_18),['MARS']),nom(v(e_1_20),['VENUS']),nom(v(e_1_22),['MERCURY']),nom(v(e_1_24),['MINERVA']),nom(v(e_1_26),['VULCAN']),nom(v(e_1_28),['VESTA']),nom(v(e_1_6),['JUPITER']),nom(v(e_1_8),['JUNO'])])),
       requete('92A',ou([nom(v(e_1_10),['NEPTUNE']),nom(v(e_1_12),['CERES']),nom(v(e_1_14),['APOLLO']),nom(v(e_1_16),['DIANA']),nom(v(e_1_18),['MARS']),nom(v(e_1_20),['VENUS']),nom(v(e_1_22),['MERCURY']),nom(v(e_1_24),['MINERVA']),nom(v(e_1_26),['VULCAN']),nom(v(e_1_28),['VESTA']),nom(v(e_1_6),['JUPITER']),nom(v(e_1_8),['JUNO'])]))).
golden(dv1, '11P118', fr, classe, compilee, [],
       requete('11P118',ou([type(v(e_1_10),église),type(v(e_1_13),synagogue)])),
       requete('11P118',ou([type(v(e_1_10),église),type(v(e_1_13),synagogue)]))).
golden(dv2, '12A2333', en, scene, compilee, [],
       requete('12A2333',et([type(v(e_1_6),knife),propriete(v(e_1_6),slaughter)])),
       requete('12A2333',type(v(e_1_6),knife))).
golden(dv3, '31A2612', en, scene, compilee, [],
       requete('31A2612',et([type(v(e_1_2),leg),evenement(v(v_1_3),bend),role(v(v_1_3),patient,v(e_1_2))])),
       requete('31A2612',type(v(e_1_2),leg))).
golden(dv4, '31A2331', en, scene, compilee, [],
       requete('31A2331',et([type(v(e_1_4),knee),evenement(v(v_1_1),kneel),role(v(v_1_1),lieu,v(e_1_4))])),
       requete('31A2331',type(v(e_1_4),knee))).
golden(t1, '12A2332', fr, scene, compilee, [],
       requete('12A2332',et([type(v(e_1_5),abatteur),propriete(v(e_1_5),rituel),propriete(v(e_1_5),juif)])),
       requete('12A2332',type(v(e_1_5),abatteur))).
golden(t2, '12A3631', fr, classe, compilee, [],
       requete('12A3631',et([type(v(e_1_5),bain),propriete(v(e_1_5),rituel)])),
       requete('12A3631',type(v(e_1_5),bain))).
golden(t3, '12A731', fr, classe, compilee, [],
       requete('12A731',et([type(v(e_1_5),mariage),propriete(v(e_1_5),juif)])),
       requete('12A731',type(v(e_1_5),mariage))).
golden(t4, '44C5', en, classe, compilee, [],
       requete('44C5',ou([et([type(v(e_1_1),freedom),type(v(e_1_4),press),relation(v(e_1_1),of,v(e_1_4))]),type(v(e_1_6),'freedom of speech')])),
       requete('44C5',ou([et([type(v(e_1_1),freedom),type(v(e_1_4),press)]),type(v(e_1_6),'freedom of speech')]))).
golden(t5, '44C5', fr, classe, compilee, [],
       requete('44C5',ou([et([type(v(e_1_1),liberté),type(v(e_1_3),presse),relation(v(e_1_1),de,v(e_1_3))]),et([type(v(e_1_5),liberté),type(v(e_1_7),expression),relation(v(e_1_5),de,v(e_1_7))])])),
       requete('44C5',ou([et([type(v(e_1_1),liberté),type(v(e_1_3),presse)]),et([type(v(e_1_5),liberté),type(v(e_1_7),expression)])]))).
golden(t6, '42B', en, classe, compilee, [],
       requete('42B',et([type(v(e_1_1),parent),type(v(e_1_4),child),relation(v(e_1_1),with,v(e_1_4))])),
       requete('42B',et([type(v(e_1_1),parent),type(v(e_1_4),child)]))).
golden(t7, '42B', fr, classe, compilee, [],
       requete('42B',et([type(v(e_1_1),parent),type(v(e_1_4),enfant),relation(v(e_1_1),avec,v(e_1_4))])),
       requete('42B',et([type(v(e_1_1),parent),type(v(e_1_4),enfant)]))).
golden(t8, '11H(SERVATIUS)', fr, individu, compilee, [],
       requete('11H(SERVATIUS)',nom(v(p),['SERVAIS','SERVATIUS'])),
       requete('11H(SERVATIUS)',nom(v(p),['SERVAIS','SERVATIUS']))).
golden(t8b, '11K(SATAN)', en, individu, compilee, [],
       requete('11K(SATAN)',nom(v(p),['SATAN'])),
       requete('11K(SATAN)',nom(v(p),['SATAN']))).
golden(t9, '41B2', en, classe, compilee, [],
       requete('41B2',ou([type(v(e_1_1),hearth),type(v(e_1_3),stove)])),
       requete('41B2',ou([type(v(e_1_1),hearth),type(v(e_1_3),stove)]))).
golden(t10, '41B2', fr, classe, compilee, [],
       requete('41B2',ou([type(v(e_1_1),foyer),type(v(e_1_3),poêle)])),
       requete('41B2',ou([type(v(e_1_1),foyer),type(v(e_1_3),poêle)]))).
golden(t11, '11P3152', en, classe, compilee, [],
       requete('11P3152',ou([type(v(e_1_1),monk),type(v(e_1_3),nun)])),
       requete('11P3152',ou([type(v(e_1_1),monk),type(v(e_1_3),nun)]))).
golden(p1, '24C216', en, classe, partielle, [parenthese_non_lue("'Planetenkinder'")],
       requete('24C216',ou([type(v(e_1_1),mercury),type(v(e_1_4),child)])),
       requete('24C216',ou([type(v(e_1_1),mercury),type(v(e_1_4),child)]))).
golden(p2, '34B121', en, classe, partielle, [coordination_non_resolue([cat,mouse])],
       requete('34B121',ou([type(v(e_1_1),cat),type(v(e_1_3),mouse)])),
       requete('34B121',ou([type(v(e_1_1),cat),type(v(e_1_3),mouse)]))).
golden(p3, '31A4191', fr, classe, partielle, [non_couvert(personne)],
       requete('31A4191',et([type(v(e_1_5),bras),propriete(v(e_1_5),seul)])),
       requete('31A4191',type(v(e_1_5),bras))).
golden(p4, '31A2611', fr, classe, partielle, [non_couvert(deux)],
       requete('31A2611',et([type(v(e_1_3),jambe),propriete(v(e_1_3),vertical)])),
       requete('31A2611',type(v(e_1_3),jambe))).
golden(p5, '11P118', en, classe, partielle, [coordination_non_resolue(['\' ecclesia \'','\' synagoga \'',church,synagogue])],
       requete('11P118',ou([nom(v(e_1_11),['SYNAGOGUE']),nom(v(e_1_2),['ECCLESIA']),nom(v(e_1_6),['SYNAGOGA']),nom(v(e_1_9),['CHURCH'])])),
       requete('11P118',ou([nom(v(e_1_11),['SYNAGOGUE']),nom(v(e_1_2),['ECCLESIA']),nom(v(e_1_6),['SYNAGOGA']),nom(v(e_1_9),['CHURCH'])]))).
golden(p6, '41C331', en, classe, partielle, [coordination_non_resolue([cup,saucer])],
       requete('41C331',ou([type(v(e_1_1),cup),type(v(e_1_3),saucer)])),
       requete('41C331',ou([type(v(e_1_1),cup),type(v(e_1_3),saucer)]))).
golden(n1, '71F2', en, classe, non_prise_en_charge, [reference_textuelle],
       aucune,
       aucune).
golden(n2, '73C9', en, classe, partielle, [coordination_non_resolue([christ,prayer])],
       requete('73C9',ou([type(v(e_1_1),christ),type(v(e_1_3),prayer)])),
       requete('73C9',ou([type(v(e_1_1),christ),type(v(e_1_3),prayer)]))).
golden(n3, '11I11', en, classe, partielle, [exclusion_non_representee],
       requete('11I11',ou([nom(v(e_1_10),['EZEKIEL']),nom(v(e_1_12),['DANIEL']),nom(v(e_1_6),['ISAIAH']),nom(v(e_1_8),['JEREMIAH'])])),
       requete('11I11',ou([nom(v(e_1_10),['EZEKIEL']),nom(v(e_1_12),['DANIEL']),nom(v(e_1_6),['ISAIAH']),nom(v(e_1_8),['JEREMIAH'])]))).
golden(p7, '11P3152', fr, classe, partielle, [non_couvert(religieux),parenthese_non_lue("moniales")],
       requete('11P3152',type(v(e_1_1),moine)),
       requete('11P3152',type(v(e_1_1),moine))).
golden(ce32b, '11H(BERNARD)41', fr, individu, compilee, [],
       requete('11H(BERNARD)41',nom(v(p),['BERNARD','BERNARD DE CLAIRVAUX','BERNARD OF CLAIRVAUX'])),
       requete('11H(BERNARD)41',nom(v(p),['BERNARD','BERNARD DE CLAIRVAUX','BERNARD OF CLAIRVAUX']))).
golden(ce40, '11I62(JUDAS MACCABEUS)71', en, individu, compilee, [],
       requete('11I62(JUDAS MACCABEUS)71',nom(v(p),['JUDAS MACCABEE','JUDAS MACCABEUS'])),
       requete('11I62(JUDAS MACCABEUS)71',nom(v(p),['JUDAS MACCABEE','JUDAS MACCABEUS']))).
golden(ce41, '11I62(JUDAS MACCABEUS)71', fr, individu, compilee, [],
       requete('11I62(JUDAS MACCABEUS)71',nom(v(p),['JUDAS MACCABEE','JUDAS MACCABEUS'])),
       requete('11I62(JUDAS MACCABEUS)71',nom(v(p),['JUDAS MACCABEE','JUDAS MACCABEUS']))).
golden(ce42, '11F4233', fr, classe, compilee, [],
       requete('11F4233',et([type(v(e_1_4),arbre),nom(v(e_1_1),['MADONE']),relation(v(e_1_1),dans,v(e_1_4))])),
       requete('11F4233',et([type(v(e_1_4),arbre),nom(v(e_1_1),['MADONE'])]))).
golden(ce43, '11G24', fr, scene, compilee, [],
       requete('11G24',et([type(v(e_1_1),ange),type(v(e_1_4),rideau),evenement(v(v_1_2),tenir),role(v(v_1_2),agent,v(e_1_1)),role(v(v_1_2),patient,v(e_1_4))])),
       requete('11G24',et([type(v(e_1_1),ange),type(v(e_1_4),rideau)]))).

% --- § 6.3 : les requêtes d'avant des cas de la revue (index de la base du 07/12, avant toute correction) --------------------------
golden(c10_94B231_en, '94B231', en, scene, compilee, [],
       requete('94B231',et([type(v(e_1_6),mother),nom(v(e_1_1),['ALCMAEON']),nom(v(e_1_3),['ERIPHYLE']),evenement(v(v_1_2),kill),role(v(v_1_2),agent,v(e_1_1)),role(v(v_1_2),patient,v(e_1_3)),meme(v(e_1_3),v(e_1_6)),distincts(v(e_1_1),v(e_1_3))])),
       requete('94B231',et([type(v(e_1_6),mother),nom(v(e_1_1),['ALCMAEON']),nom(v(e_1_3),['ERIPHYLE'])]))).
golden(c10_94B231_fr, '94B231', fr, scene, compilee, [],
       requete('94B231',et([type(v(e_1_4),mère),nom(v(e_1_1),['ALCMEON']),nom(v(e_1_6),['ERIPHYLE']),evenement(v(v_1_2),tuer),role(v(v_1_2),agent,v(e_1_1)),role(v(v_1_2),patient,v(e_1_4)),meme(v(e_1_4),v(e_1_6)),distincts(v(e_1_1),v(e_1_6))])),
       requete('94B231',et([type(v(e_1_4),mère),nom(v(e_1_1),['ALCMEON']),nom(v(e_1_6),['ERIPHYLE'])]))).
golden(c10_71C1113_en, '71C1113', en, scene, compilee, [],
       requete('71C1113',et([type(v(e_1_4),father),type(v(e_1_6),idol),nom(v(e_1_1),['ABRAHAM']),evenement(v(v_1_2),destroy),role(v(v_1_2),agent,v(e_1_1)),role(v(v_1_2),patient,v(e_1_6)),relation(v(e_1_6),'\'s',v(e_1_4))])),
       requete('71C1113',et([type(v(e_1_4),father),type(v(e_1_6),idol),nom(v(e_1_1),['ABRAHAM'])]))).
golden(c10_71C1113_fr, '71C1113', fr, scene, compilee, [],
       requete('71C1113',et([type(v(e_1_4),idole),type(v(e_1_7),père),nom(v(e_1_1),['ABRAHAM']),evenement(v(v_1_2),détruire),role(v(v_1_2),agent,v(e_1_1)),role(v(v_1_2),patient,v(e_1_4)),relation(v(e_1_4),de,v(e_1_7))])),
       requete('71C1113',et([type(v(e_1_4),idole),type(v(e_1_7),père),nom(v(e_1_1),['ABRAHAM'])]))).
golden(c10_osiris_en, '12C13(OSIRIS)681', en, scene, compilee, [],
       requete('12C13(OSIRIS)681',et([type(v(e_1_6),brother),nom(v(e_1_1),['OSIRIS']),nom(v(e_1_7),['SETH']),evenement(v(v_1_3),murder),role(v(v_1_3),agent,v(e_1_6)),role(v(v_1_3),patient,v(e_1_1)),meme(v(e_1_6),v(e_1_7)),distincts(v(e_1_1),v(e_1_7))])),
       requete('12C13(OSIRIS)681',et([type(v(e_1_6),brother),nom(v(e_1_1),['OSIRIS']),nom(v(e_1_7),['SETH'])]))).
golden(c10_nero_en, '98B(NERO)52', en, scene, compilee, [],
       requete('98B(NERO)52',et([type(v(e_1_4),body),type(v(e_1_7),mother),nom(v(e_1_1),['NERO','NERON']),nom(v(e_1_8),['AGRIPPINA']),evenement(v(v_1_2),survey),role(v(v_1_2),agent,v(e_1_1)),role(v(v_1_2),patient,v(e_1_4)),relation(v(e_1_4),of,v(e_1_7)),meme(v(e_1_7),v(e_1_8)),distincts(v(e_1_1),v(e_1_8))])),
       requete('98B(NERO)52',et([type(v(e_1_4),body),type(v(e_1_7),mother),nom(v(e_1_1),['NERO','NERON']),nom(v(e_1_8),['AGRIPPINA'])]))).
golden(c10_73F27221_en, '73F27221', en, scene, compilee, [],
       requete('73F27221',et([type(v(e_1_4),mother),type(v(e_1_6),hand),nom(v(e_1_1),['BARTHOLOMEW']),evenement(v(v_1_2),heal),role(v(v_1_2),agent,v(e_1_1)),role(v(v_1_2),patient,v(e_1_6)),relation(v(e_1_6),'\'s',v(e_1_4))])),
       requete('73F27221',et([type(v(e_1_4),mother),type(v(e_1_6),hand),nom(v(e_1_1),['BARTHOLOMEW'])]))).
golden(c10_c_48B26_en, '48B26', en, classe, compilee, [],
       requete('48B26',et([type(v(e_1_1),artist),type(v(e_1_4),deathbed),relation(v(e_1_1),on,v(e_1_4))])),
       requete('48B26',et([type(v(e_1_1),artist),type(v(e_1_4),deathbed)]))).
golden(c10_c_48B26_fr, '48B26', fr, classe, compilee, [],
       requete('48B26',et([type(v(e_1_5),'lit de mort'),type(v(e_1_2),artiste),relation(v(e_1_2),sur,v(e_1_5))])),
       requete('48B26',et([type(v(e_1_5),'lit de mort'),type(v(e_1_2),artiste)]))).
golden(c10_c_73F21262_en, '73F21262', en, classe, compilee, [],
       requete('73F21262',et([type(v(e_1_4),deathbed),nom(v(e_1_1),['TABITHA']),relation(v(e_1_1),on,v(e_1_4))])),
       requete('73F21262',et([type(v(e_1_4),deathbed),nom(v(e_1_1),['TABITHA'])]))).
golden(c10_c_71W5_fr, '71W5', fr, scene, compilee, [],
       requete('71W5',et([type(v(e_1_4),fumier),type(v(e_1_1),job),relation(v(e_1_1),sur,v(e_1_4))])),
       requete('71W5',et([type(v(e_1_4),fumier),type(v(e_1_1),job)]))).
golden(c10_c_73A61_en, '73A61', en, classe, compilee, [],
       requete('73A61',et([type(v(e_1_4),way),nom(v(e_1_1),['MARY']),nom(v(e_1_6),['JUDAH']),relation(v(e_1_1),on,v(e_1_4)),relation(v(e_1_4),to,v(e_1_6)),distincts(v(e_1_1),v(e_1_6))])),
       requete('73A61',et([type(v(e_1_4),way),nom(v(e_1_1),['MARY']),nom(v(e_1_6),['JUDAH'])]))).
golden(c10_c_48C512_fr, '48C512', fr, classe, compilee, [],
       requete('48C512',et([type(v(e_1_1),peintre),type(v(e_1_4),moment),type(v(e_1_6),loisir),relation(v(e_1_1),dans,v(e_1_4)),relation(v(e_1_4),de,v(e_1_6))])),
       requete('48C512',et([type(v(e_1_1),peintre),type(v(e_1_4),moment),type(v(e_1_6),loisir)]))).
golden(c10_c_92C35211_en, '92C35211', en, scene, compilee, [],
       requete('92C35211',et([type(v(e_1_4),nymph),type(v(e_1_7),pregnancy),nom(v(e_1_1),['ARTEMIS','DIANA','DIANE']),nom(v(e_1_9),['CALLISTO']),evenement(v(v_1_5),discover),role(v(v_1_5),agent,v(e_1_1)),role(v(v_1_5),patient,v(e_1_7)),relation(v(e_1_1),with,v(e_1_4)),relation(v(e_1_7),of,v(e_1_9)),distincts(v(e_1_1),v(e_1_9))])),
       requete('92C35211',et([type(v(e_1_4),nymph),type(v(e_1_7),pregnancy),nom(v(e_1_1),['ARTEMIS','DIANA','DIANE']),nom(v(e_1_9),['CALLISTO'])]))).
golden(c10_c_11H_JEROME_fr, '11H(JEROME)362', fr, scene, compilee, [],
       requete('11H(JEROME)362',et([type(v(e_1_1),st),type(v(e_1_4),pénitent),type(v(e_1_7),cabinet),type(v(e_1_9),travail),nom(v(e_1_1),['HIERONYMUS','JEROME']),relation(v(e_1_1),comme,v(e_1_4)),relation(v(e_1_1),dans,v(e_1_7)),relation(v(e_1_7),de,v(e_1_9))])),
       requete('11H(JEROME)362',et([type(v(e_1_1),st),type(v(e_1_4),pénitent),type(v(e_1_7),cabinet),type(v(e_1_9),travail),nom(v(e_1_1),['HIERONYMUS','JEROME'])]))).
golden(r3_45B54_fr, '45B54', fr, classe, compilee, [],
       requete('45B54',ou([et([type(v(e_1_1),réunion),type(v(e_1_3),soldat),relation(v(e_1_1),de,v(e_1_3))]),type(v(e_1_8),officier)])),
       requete('45B54',ou([et([type(v(e_1_1),réunion),type(v(e_1_3),soldat)]),type(v(e_1_8),officier)]))).
golden(r3_45B54_en, '45B54', en, classe, compilee, [],
       requete('45B54',ou([et([type(v(e_1_1),meeting),type(v(e_1_3),soldier),relation(v(e_1_1),of,v(e_1_3))]),type(v(e_1_7),officer)])),
       requete('45B54',ou([et([type(v(e_1_1),meeting),type(v(e_1_3),soldier)]),type(v(e_1_7),officer)]))).
golden(c11_john_paul_en, '11H(JOHN & PAUL)', en, individu, compilee, [],
       requete('11H(JOHN & PAUL)',nom(v(p),['GIOVANNI','JOHN & PAUL','PAOLO'])),
       requete('11H(JOHN & PAUL)',nom(v(p),['GIOVANNI','JOHN & PAUL','PAOLO']))).
golden(c11_john_paul_fr, '11H(JOHN & PAUL)', fr, individu, compilee, [],
       requete('11H(JOHN & PAUL)',nom(v(p),['GIOVANNI','JEAN','JOHN & PAUL','PAOLO'])),
       requete('11H(JOHN & PAUL)',nom(v(p),['GIOVANNI','JEAN','JOHN & PAUL','PAOLO']))).
golden(c11_crispin_en, '11H(CRISPIN & CRISPINIAN)', en, individu, compilee, [],
       requete('11H(CRISPIN & CRISPINIAN)',nom(v(p),['CREPIN','CREPINIEN','CRISPIN','CRISPIN & CRISPINIAN','CRISPINIAN'])),
       requete('11H(CRISPIN & CRISPINIAN)',nom(v(p),['CREPIN','CREPINIEN','CRISPIN','CRISPIN & CRISPINIAN','CRISPINIAN']))).
golden(c11_crispin_fr, '11H(CRISPIN & CRISPINIAN)', fr, individu, compilee, [],
       requete('11H(CRISPIN & CRISPINIAN)',nom(v(p),['CREPIN','CREPINIEN','CRISPIN','CRISPIN & CRISPINIAN','CRISPINIAN'])),
       requete('11H(CRISPIN & CRISPINIAN)',nom(v(p),['CREPIN','CREPINIEN','CRISPIN','CRISPIN & CRISPINIAN','CRISPINIAN']))).
golden(c11_cosmas_en, '11H(COSMAS & DAMIAN)', en, individu, compilee, [],
       requete('11H(COSMAS & DAMIAN)',nom(v(p),['COME','COSMAS','COSMAS & DAMIAN','DAMIAN','DAMIEN'])),
       requete('11H(COSMAS & DAMIAN)',nom(v(p),['COME','COSMAS','COSMAS & DAMIAN','DAMIAN','DAMIEN']))).
golden(c11_cyricus_en, '11H(CYRICUS & JULITTA)', en, individu, compilee, [],
       requete('11H(CYRICUS & JULITTA)',nom(v(p),['CYR','CYRICUS','CYRICUS & JULITTA','JULITTA','JULITTE'])),
       requete('11H(CYRICUS & JULITTA)',nom(v(p),['CYR','CYRICUS','CYRICUS & JULITTA','JULITTA','JULITTE']))).
golden(c11_gervase_fr, '11H(GERVASE & PROTASE)', fr, individu, compilee, [],
       requete('11H(GERVASE & PROTASE)',nom(v(p),['GERVAIS','GERVASE','GERVASE & PROTASE','PROTAIS','PROTASE'])),
       requete('11H(GERVASE & PROTASE)',nom(v(p),['GERVAIS','GERVASE','GERVASE & PROTASE','PROTAIS','PROTASE']))).
golden(c11_c_andrew_en, '11H(ANDREW)', en, individu, compilee, [],
       requete('11H(ANDREW)',nom(v(p),['ANDRE','ANDREW'])),
       requete('11H(ANDREW)',nom(v(p),['ANDRE','ANDREW']))).
golden(c11_c_andrew_fr, '11H(ANDREW)', fr, individu, compilee, [],
       requete('11H(ANDREW)',nom(v(p),['ANDRE','ANDREW'])),
       requete('11H(ANDREW)',nom(v(p),['ANDRE','ANDREW']))).
golden(c11_c_amand_fr, '11H(AMAND)', fr, individu, compilee, [],
       requete('11H(AMAND)',nom(v(p),['AMAND','AMAND DE MAASTRICHT','AMAND OF MAASTRICHT'])),
       requete('11H(AMAND)',nom(v(p),['AMAND','AMAND DE MAASTRICHT','AMAND OF MAASTRICHT']))).
golden(c11_c_orlando_fr, '82A(ORLANDO)', fr, individu, compilee, [],
       requete('82A(ORLANDO)',nom(v(p),['ORLANDO','ROLAND'])),
       requete('82A(ORLANDO)',nom(v(p),['ORLANDO','ROLAND']))).

golden(c10_christopher_fr, '11H(CHRISTOPHER)52', fr, scene, compilee, [],
       requete('11H(CHRISTOPHER)52',et([type(v(e_1_1),st),type(v(e_1_11),épaule),type(v(e_1_4),cheval),type(v(e_1_7),enfant),nom(v(e_1_1),['CHRISTOPHE','CHRISTOPHER']),nom(v(e_1_8),['JESUS']),relation(v(e_1_7),sur,v(e_1_11)),relation(v(e_1_1),à,v(e_1_4)),relation(v(e_1_1),avec,v(e_1_7)),meme(v(e_1_7),v(e_1_8)),distincts(v(e_1_1),v(e_1_8))])),
       requete('11H(CHRISTOPHER)52',et([type(v(e_1_1),st),type(v(e_1_11),épaule),type(v(e_1_4),cheval),type(v(e_1_7),enfant),nom(v(e_1_1),['CHRISTOPHE','CHRISTOPHER']),nom(v(e_1_8),['JESUS'])]))).
% --- les attendus du § 6 : apres(Id, StatutApres, Motif) -----------------------------------------------------------------------
% Motif : le critère de la raison nommée (les Mots sont les mots du libellé que le critère écrit désigne ; la casse est ignorée)
%   mot_non_couvert(Mots)   non_couvert(M), M l'un de ces mots (R1 : les mots du titre cité ; C12 : le mot restrictif)
%   coordination            coordination_non_resolue(Termes), Termes la liste des segments (au moins deux)
%   possessif(Mots)         possessif_non_lie(M), M l'un de ces déterminants possessifs (C10)
%   groupe                  groupe_lu_comme_union (C11)
%   contexte                contexte_coupe (C13)
%   aucun                   aucune raison ajoutée ; la compilation reste `compilee` (les témoins)
apres(ce23, partielle, mot_non_couvert([ecclesia, triomphant, de, synagoga])).      % R1 : un guillemet dans le titre, aucune virgule après le premier
apres(ce24, partielle, mot_non_couvert([de, civitate, dei])).                        % R1 : « by » (ADP) après la virgule
apres(ce25, compilee,  aucun).                                                       % R1 : témoin 11D3279 : titre propre, « Christ » (PROPN) après la virgule
apres(ce27, partielle, coordination).                                                % R3 : « implements of pharmacist » : of dans un segment seulement
apres(ce28, partielle, coordination).                                                % R3 : « de villages » : un segment commence par une préposition
apres(ce29, partielle, coordination).                                                % R3 : « de l'acier »
apres(ce30, partielle, coordination).                                                % R4 : l'autre langue (cat and mouse) est une paire lexicalisée
apres(ce31, partielle, coordination).                                                % R4 : l'autre langue (cup and saucer)
apres(ce32, partielle, possessif([son])).                                            % C10 : « tuer son père » : le role(patient) rattache le père à l'événement, pas au possesseur (§ 6.1)
apres(ce32b, partielle, possessif([ses])).                                           % C10 : individu 11H(BERNARD)41 fr « ses moines » : le possesseur n'a pas de variable (§ 6.1)
% LOT 1 (docs/CAMPAGNE_B_LOT1.md v2, § 5 « Tests existants touchés » : « FOURTEEN HOLY HELPERS : partielle -> compilee, effet voulu de R-K ») ; ancien attendu :
%   apres(ce33, partielle, groupe).                                                      % C11
apres(ce33, compilee, aucun).                                                          % R-K : la liste n'a plus que le nom du groupe : une seule personne, pas d'union (C11 ne s'applique plus)
% LOT 1 (docs/CAMPAGNE_B_LOT1.md v2, § 5 « Tests existants touchés » : « FOURTEEN HOLY HELPERS : partielle -> compilee, effet voulu de R-K ») ; ancien attendu :
%   apres(ce34, partielle, groupe).
apres(ce34, compilee, aucun).                                                          % R-K : la liste n'a plus que le nom du groupe : une seule personne, pas d'union (C11 ne s'applique plus)
apres(ce35, partielle, groupe).
apres(ce36, partielle, groupe).
apres(ce37, partielle, mot_non_couvert([only, one])).                                % C12 : only, one
apres(ce38, partielle, mot_non_couvert([both])).                                     % C12 : both
apres(ce39, partielle, contexte).                                                    % C13 : « together »
% § 6.1 : l'union porte sur des alias d'un même individu et le numéral (« five brothers ») vise une autre entité : C11 peut s'appliquer
% (déclenchement en trop accepté) ; la compilation est de toute façon partielle. La raison n'est PAS testée strictement : C11, C2 ou C10.
apres(ce40, partielle, une_de([groupe, mot_non_couvert(_), possessif(_)])).
apres(ce41, partielle, une_de([groupe, mot_non_couvert(_), possessif(_)])).
% § 6.1 (C12) : « un » et « une » articles (DET) ne sont pas restrictifs : la compilation reste compilee, sans non_couvert(un)
apres(ce42, compilee, aucun).
apres(ce43, compilee, aucun).
% R2 : témoins qui restent compilee : un mot à trait d'union couvert par UN SEUL atome (nom('JESUS-CHRIST'), nom('CHRIST-CHILD'))
apres(ce26a, compilee, aucun).
% ce26b (11H(CHRISTOPHER)52 en) : R2 n'y ajoute rien (aucun non_couvert('christ-child')), MAIS le § 6.3 (C10 au possesseur) la rend partielle :
% « the Christ-child on his shoulders » : l'épaule n'est liée qu'au Christ-child (relation(Christ-child, on, shoulder)), pas à Christophe,
% le possesseur ; le contre-exemple est dans le tableau de la revue. Le test R2 de ce témoin porte donc sur le seul trait d'union.
apres(ce26b, partielle, possessif([his])).
% DÉRIVÉS des critères écrits (pas des témoins nommés par le § 6) : le critère s'applique sans ambiguïté, sur les données de la base
apres(dv1, partielle, mot_non_couvert([ecclesia, synagoga])).   % R1 (2) : « 'Ecclesia' et 'Synagoga', … » : aucune virgule après le premier titre
apres(dv2, partielle, mot_non_couvert([halaf])).                % R1 (3) : « slaughtering » (VERB) après la virgule
apres(dv3, partielle, mot_non_couvert([both])).                 % C12 : « both legs bent »
apres(dv4, partielle, mot_non_couvert([both])).                 % C12 : « kneeling on both knees »
% CONTRÔLES NÉGATIFS (la même construction sans la perte reste compilee, requêtes et raisons inchangées)
apres(t1, compilee, aucun).     % R1 : « 'shohet', abatteur … » : NOUN après la virgule, titre bien formé : reste du métalangage
apres(t2, compilee, aucun).     % R1 : « 'mikveh', bain rituel »
apres(t3, compilee, aucun).     % R1 : « 'kiddushin', mariage juif »
apres(t4, compilee, aucun).     % R3 : « freedom of the press, freedom of speech » : le complément « of » dans les deux segments
apres(t5, compilee, aucun).     % R3 : « liberté de presse, liberté d'expression » : « de » dans les deux segments
apres(t6, compilee, aucun).     % C10 : « parents with their children » : le possédé est lié (relation) à son possesseur
apres(t7, compilee, aucun).     % C10 : « parents avec leurs enfants »
apres(t8, compilee, aucun).     % C11 : un individu à plusieurs clés (SERVAIS, SERVATIUS) dont le libellé ne désigne aucun groupe (ni numéral, ni « tous », ni pluriel)
apres(t8b, compilee, aucun).    % C11 : un individu à une clé (SATAN) : pas une union de noms
apres(t9, compilee, aucun).     % R4 : l'autre langue (foyer et poêle) n'a ni contre-indice ni paire lexicalisée
apres(t10, compilee, aucun).
apres(t11, compilee, aucun).    % R4 : monks and nuns
% § 6.3 (C10 au possesseur) : le possédé n'est lié que par un `relation` ou un `role` à la variable du POSSESSEUR (l'agent ou le sujet
% de la proposition du possessif, à défaut la tête nominale de la racine). Un `meme` (apposition) ne lie pas ; un lien à une tierce
% entité non plus. Les contre-exemples exécutables de la revue :
apres(c10_94B231_en, partielle, possessif([his])).    % « Alcmaeon kills Eriphyle, his mother » : seul lien meme(mother, Eriphyle)
apres(c10_94B231_fr, partielle, possessif([sa])).     % « Alcméon tue sa mère, Ériphyle »
apres(c10_71C1113_en, partielle, possessif([his])).   % « Abraham destroys his father's idols » : relation(idol, 's, father), father non lié à Abraham
apres(c10_71C1113_fr, partielle, possessif([son])).   % « les idoles de son père »
apres(c10_osiris_en, partielle, possessif([his])).    % « Osiris is murdered by his brother Seth » : meme(brother, Seth)
apres(c10_nero_en, partielle, possessif([his])).      % « Nero surveying the body of his mother Agrippina » : relation(body, of, mother), meme
apres(c10_73F27221_en, partielle, possessif([his])).  % « Bartholomew healing his mother's hand » : relation(hand, 's, mother)
apres(c10_christopher_fr, partielle, possessif([ses])).  % 11H(CHRISTOPHER)52 fr : « l'enfant Jésus sur ses épaules »
% CONTRÔLES NÉGATIFS (le possédé est lié par relation au possesseur : la compilation reste compilee, raisons et requêtes inchangées)
apres(c10_c_48B26_en, compilee, aucun).       % « artist on his deathbed » : relation(artist, on, deathbed)
apres(c10_c_48B26_fr, compilee, aucun).       % « l'artiste sur son lit de mort »
apres(c10_c_73F21262_en, compilee, aucun).    % « Tabitha on her deathbed »
apres(c10_c_71W5_fr, compilee, aucun).        % « Job sur son fumier »
apres(c10_c_73A61_en, compilee, aucun).       % « Mary on her way to Judah »
apres(c10_c_48C512_fr, compilee, aucun).      % « peintre dans ses moments de loisir »
apres(c10_c_92C35211_en, compilee, aucun).    % « Diana with her nymphs discovers the pregnancy of Callisto » : l'agent est lié à ses nymphes
apres(c10_c_11H_JEROME_fr, compilee, aucun).  % « St Jérôme comme pénitent dans son cabinet de travail »
% § 6.3 (R3, segments bruts) : « réunion de soldats et/ou d'officiers » : le segment brut « d' officiers » commence par une préposition,
% la jointure par « / » ne le cache plus (le jumeau anglais, « of » dans un segment seulement, l'était déjà)
apres(r3_45B54_fr, partielle, coordination).
apres(r3_45B54_en, partielle, coordination).
% § 6.3 (C11) : une subdivision qui nomme un groupe par une coordination de noms (« & ») est lue comme union : partielle
apres(c11_john_paul_en, partielle, groupe).
apres(c11_john_paul_fr, partielle, groupe).
apres(c11_crispin_en, partielle, groupe).
apres(c11_crispin_fr, partielle, groupe).
% dérivés du critère écrit (« & », « AND », « ET » dans la clé de subdivision), pas des témoins nommés
apres(c11_cosmas_en, partielle, groupe).
apres(c11_cyricus_en, partielle, groupe).
apres(c11_gervase_fr, partielle, groupe).
% contrôles : une clé sans coordination (« AND » n'est ici que le début ou le milieu d'un nom : ANDREW, AMAND, ORLANDO) reste compilee
apres(c11_c_andrew_en, compilee, aucun).
apres(c11_c_andrew_fr, compilee, aucun).
apres(c11_c_amand_fr, compilee, aucun).
apres(c11_c_orlando_fr, compilee, aucun).

% --- les vérifications ------------------------------------------------------------------------------------------------------

% à un renommage des variables v(_) près (l'ordre de première apparition)
canonique(T0, T) :- canon(T0, [], _, T).
canon(v(X), Tab, Tab1, v(K)) :- !, ( memberchk(X-K0, Tab) -> K = K0, Tab1 = Tab ; length(Tab, K), Tab1 = [X-K|Tab] ).
canon(T0, Tab0, Tab, T) :- compound(T0), !, T0 =.. [F|As0], canon_liste(As0, Tab0, Tab, As), T =.. [F|As].
canon(T, Tab, Tab, T).
canon_liste([], Tab, Tab, []).
canon_liste([A0|As0], Tab0, Tab, [A|As]) :- canon(A0, Tab0, Tab1, A), canon_liste(As0, Tab1, Tab, As).
meme_requete(R1, R2) :- canonique(R1, C1), canonique(R2, C2), C1 =@= C2.

motif_present(mot_non_couvert(Ms), Rs) :-
    member(non_couvert(M), Rs), atom(M), downcase_atom(M, Md), memberchk(Md, Ms), !.
motif_present(coordination, Rs) :-
    member(coordination_non_resolue(Ts), Rs), is_list(Ts), length(Ts, K), K >= 2, !.
motif_present(possessif(Ms), Rs) :-
    member(possessif_non_lie(M), Rs), atom(M), downcase_atom(M, Md), memberchk(Md, Ms), !.
motif_present(une_de(Ms), Rs) :- member(M, Ms), motif_present(M, Rs), !.
motif_present(groupe, Rs) :- memberchk(groupe_lu_comme_union, Rs), !.
motif_present(contexte, Rs) :- memberchk(contexte_coupe, Rs), !.

% le § 1 : le statut devient `partielle` avec la raison nommée ; les raisons d'avant sont conservées ; AUCUNE requête ne change
apres_ok(Id) :-
    apres(Id, Statut, Motif),
    golden(Id, N, L, Ty0, _, Rs0, Su0Ancien, Ne0),
    suffisante_attendue(Id, Su0Ancien, Su0),
    compilation_de(N, L, compilation(_, _, Ty, Su, Ne, St, Rs, _)),
    (   St == Statut -> true
    ;   format(user_error, "~w ~w (~w) : statut ~w, attendu ~w (raisons ~q)~n", [Id, N, L, St, Statut, Rs]), fail ),
    (   Motif == aucun
    ->  (   golden_coordination(Id, _)                 % R5 : la ligne reste compilee et porte la note, et elle seule en plus
        ->  findall(R, note_de_coordination(R), Notes), append(Rs0, Notes, Rs0N), msort(Rs, T1), msort(Rs0N, T2),
            ( T1 == T2 -> true ; format(user_error, "~w : raisons ~q au lieu de ~q~n", [Id, Rs, Rs0N]), fail )
        ;   Rs == Rs0 -> true
        ;   format(user_error, "~w : raisons ~q au lieu de ~q~n", [Id, Rs, Rs0]), fail )
    ;   forall(member(R0, Rs0), memberchk(R0, Rs)), motif_present(Motif, Rs) -> true
    ;   format(user_error, "~w ~w (~w) : la raison ~q manque (raisons ~q)~n", [Id, N, L, Motif, Rs]), fail ),
    (   Ty == Ty0 -> true ; format(user_error, "~w : le type change : ~w -> ~w~n", [Id, Ty0, Ty]), fail ),
    (   meme_requete_aplatie(Su, Su0) -> true ; format(user_error, "~w : la suffisante change :~n  ~q~n  ~q~n", [Id, Su0, Su]), fail ),
    (   apres_necessaire_f5a(Id, NeA, NotesA)
    ->  % F-5 (a) : la nécessaire n'est pas celle d'avant (la règle est postérieure à C1-C13) : elle est celle que dérive SPEC_F5A
        (   Ne == NeA -> true ; format(user_error, "~w : la nécessaire est ~q, attendue (SPEC_F5A) ~q~n", [Id, Ne, NeA]), fail ),
        findall(R, ( member(limite_necessaire(R), Rs) ), Ns0), msort(Ns0, Ns), findall(R, member(R, NotesA), NA0), msort(NA0, NA),
        (   Ns == NA -> true ; format(user_error, "~w : les limites de la nécessaire sont ~q, attendues ~q~n", [Id, Ns, NA]), fail )
    ;   meme_requete(Ne, Ne0) -> true ; format(user_error, "~w : la nécessaire change :~n  ~q~n  ~q~n", [Id, Ne0, Ne]), fail
    ).

% F-5 (a), palier P1 (docs : SPEC_F5A.md, § 3 et § 5) : la compilation séparée de la condition nécessaire AFFAIBLIT Q_n après les corrections
% C1-C13 (qui, elles, la laissent inchangée). Le golden ci-dessus est celui d'avant F-5 (a) et ne change pas ; pour les cas où la règle de
% F-5 (a) s'applique, la nécessaire attendue est celle que DÉRIVE la spécification, jamais une sortie du moteur. Un fait par cas :
%   apres_necessaire_f5a(Id, Nec_attendue, Notes_attendues)     Notes_attendues : les R des notes limite_necessaire(R), dans un ordre quelconque
%
% ce39 : 92A en « the Olympian gods together: Jupiter, Juno, Neptune, Ceres, Apollo, Diana, Mars, Venus, Mercury, Minerva, Vulcan, Vesta (or Bacchus) ».
%   N0 (le golden) : ou([nom(v(e_1_10),['NEPTUNE']), …, nom(v(e_1_28),['VESTA']), …, nom(v(e_1_8),['JUNO'])]) (12 disjoints, un par dieu).
%   Marqueurs de la table de § 2 : l'alternative parenthésée « (or Bacchus) » (marque alternative(C), C = « or Bacchus », coupée après « Vesta »,
%   mot 28 de la phrase 1) ; « together » n'est pas un marqueur (§ 2). Aucun autre marqueur.
%   A-par (§ 3.3) : C après la conjonction = « Bacchus », que des DET/NUM/quantifieurs ? non. t = le dernier mot avant la coupe = « Vesta »,
%   PROPN, et le mot avant t est « , » : antécédent d'un mot : région = {Vesta}, SANS limite.
%   Retrait (§ 3.4.1) : nom(v(e_1_28),['VESTA']) a pour provenance {mot 28} ⊂ région : il devient ⊤.
%   Simplification (§ 3.4.2) : un ou qui contient ⊤ est ⊤ (retirer un disjoint renforcerait la disjonction) : la racine est ⊤.
%   § 3.4.3 : la racine ⊤ donne Nec = aucune (jamais invalide), limite necessaire_vide. Pas d'autre limite.
apres_necessaire_f5a(ce39, aucune, [necessaire_vide]).

% --- SPEC_COORD_CLASSES v0.2 (R1), amendements v0.3 (A10) : un « et » d'un libellé de classe exige ses termes ------------------------
% golden_coordination(Id, Suffisante) : la suffisante attendue, écrite à la main d'après R1 : la CONJONCTION des lectures de segments du
% golden ancien (les disjoints du golden, dans l'ordre du libellé, réunis par « et » au lieu de « ou »). Aucune sortie du moteur n'a été
% copiée. Le golden ancien est gardé : il donne le type, la nécessaire (R6 : inchangée) et les raisons d'avant, et le nouveau doit
% l'impliquer (groupe golden_coordination).
% ce28 : « noms de villes et de villages ».  ce31 : « tasse et soucoupe » ; l'anglais « cup and saucer » est une entrée composée de la
% ressource (R3 c : abstention, union gardée, golden p6) : l'asymétrie entre les langues est voulue.
golden_coordination(ce28, requete('61E', et([et([type(v(e_1_1),nom), type(v(e_1_3),ville), relation(v(e_1_1),de,v(e_1_3))]),
                                             type(v(e_1_6),village)]))).
golden_coordination(ce31, requete('41C331', et([type(v(e_1_1),tasse), type(v(e_1_3),soucoupe)]))).
golden_coordination(t9,   requete('41B2', et([type(v(e_1_1),hearth), type(v(e_1_3),stove)]))).
golden_coordination(t10,  requete('41B2', et([type(v(e_1_1),foyer), type(v(e_1_3),poêle)]))).
golden_coordination(t11,  requete('11P3152', et([type(v(e_1_1),monk), type(v(e_1_3),nun)]))).
golden_coordination(p1,   requete('24C216', et([type(v(e_1_1),mercury), type(v(e_1_4),child)]))).          % « Mercury and his children »
golden_coordination(n2,   requete('73C9', et([type(v(e_1_1),christ), type(v(e_1_3),prayer)]))).            % « Christ and prayer »

suffisante_attendue(Id, _, Su) :- golden_coordination(Id, Su), !.
suffisante_attendue(_, Su, Su).

% « et » est associatif : les conjonctions imbriquées sont aplaties avant comparaison (l'ordre des conjoints est gardé)
aplatie(requete(N, F0), requete(N, F)) :- !, aplatie_(F0, F).
aplatie(X, X).
aplatie_(et(Fs0), et(Fs)) :- !, maplist(aplatie_, Fs0, Fs1), findall(G, ( member(F1, Fs1), conjoint_de(F1, G) ), Fs).
aplatie_(ou(Fs0), ou(Fs)) :- !, maplist(aplatie_, Fs0, Fs).
aplatie_(F, F).
conjoint_de(et(Fs), G) :- !, member(G, Fs).
conjoint_de(F, F).
meme_requete_aplatie(R1, R2) :- aplatie(R1, A1), aplatie(R2, A2), meme_requete(A1, A2).

% la note de renforcement : exigée sur une ligne compilee renforcée (R5), tolérée sur une ligne partielle (la spécification ne la fixe pas)
note_de_coordination(renforcee(coordination_de_classe)).
sans_note_de_coordination(Id, Rs0, Rs) :-
    (   golden_coordination(Id, _) -> exclude(note_de_coordination, Rs0, Rs) ; Rs = Rs0 ).

% les graphes minimaux de la revue (§ 9 : la partie que la requête conserve, seule) : T-fin et T-statut
gmin_revue(ce23, '11P1184', fr, [e(e1, nom_propre), n(n1, e1, 'Synagoga'), v(v1, dévoiler), r(v1, patient, e1)]).
gmin_revue(ce27, '49G83', en, [e(e1, tool)]).                                           % « tools and implements of pharmacist » : les outils seuls
gmin_revue(ce28, '61E', fr, [e(e1, village)]).                                          % « noms de villes et de villages » : un village
gmin_revue(ce29, '47B211', fr, [e(e1, acier)]).                                         % « industrie du fer et de l'acier » : l'acier
gmin_revue(ce30, '34B121', fr, [e(e1, chat)]).                                          % « chat et souris » : un chat
gmin_revue(ce31, '41C331', fr, [e(e1, tasse)]).                                         % « tasse et soucoupe » : une tasse
gmin_revue(ce32, '42B541', fr, [e(e1, père), v(v1, tuer), r(v1, patient, e1)]).         % « tuer son père » : un père quelconque tué
gmin_revue(ce33, '11H(FOURTEEN HOLY HELPERS)', en, [e(e1, nom_propre), n(n1, e1, 'Barbara')]).
gmin_revue(ce34, '11H(FOURTEEN HOLY HELPERS)', fr, [e(e1, nom_propre), n(n1, e1, 'Barbara')]).
gmin_revue(ce35, '98B(SEVEN SAGES)', en, [e(e1, nom_propre), n(n1, e1, 'Greece')]).    % le nom faux de la liste
gmin_revue(ce36, '98B(SEVEN SAGES)', fr, [e(e1, nom_propre), n(n1, e1, 'Greece')]).
gmin_revue(ce37, '31A4191', en, [e(e1, person), e(e2, arm), nb(e2, 2), rel(r1, e1, with, e2)]).   % « person with only one arm » : deux bras
gmin_revue(ce38, '31A2611', en, [e(e1, leg), nb(e1, 1), pr(a1, e1, straight)]).         % « both legs straight » : une seule jambe
gmin_revue(ce39, '92A', en, [e(e1, nom_propre), n(n1, e1, 'Jupiter')]).                 % « the Olympian gods together: Jupiter, … » : Jupiter seul
% § 6.3 (C10) : les graphes minimaux des contre-exemples de la revue : la suffisante est établie, la définition (le fils tue SA mère, etc.) ne l'est pas
gmin_revue(c10_94B231_en, '94B231', en, [e(e1, nom_propre), n(n1, e1, 'Alcmaeon'), e(e2, mother), n(n2, e2, 'Eriphyle'), v(v1, kill),
                                         r(v1, agent, e1), r(v1, patient, e2), dis(e1, e2)]).     % Ériphyle est une mère, pas celle d'Alcméon
gmin_revue(c10_71C1113_en, '71C1113', en, [e(e1, nom_propre), n(n1, e1, 'Abraham'), e(e2, idol), e(e3, father), rel(r1, e2, '\'s', e3),
                                           v(v1, destroy), r(v1, agent, e1), r(v1, patient, e2)]).  % les idoles d'un père, qui n'est pas celui d'Abraham
gmin_revue(c10_73F27221_en, '73F27221', en, [e(e1, nom_propre), n(n1, e1, 'Bartholomew'), e(e2, hand), e(e3, mother), rel(r1, e2, '\'s', e3),
                                             v(v1, heal), r(v1, agent, e1), r(v1, patient, e2)]).  % la main d'une mère, qui n'est pas celle de Barthélemy
gmin_revue(c10_osiris_en, '12C13(OSIRIS)681', en, [e(e1, nom_propre), n(n1, e1, 'Osiris'), e(e2, brother), n(n2, e2, 'Seth'), v(v1, murder),
                                                   r(v1, agent, e2), r(v1, patient, e1), dis(e1, e2)]).  % Seth est un frère, pas celui d'Osiris

% ================================================================================================================================
% CE23 à CE39 : statut, raison, requêtes inchangées
% ================================================================================================================================
:- begin_tests(apres_revue, [condition(base_disponible), setup(charger_la_base)]).
test(ce23_r1_titre_a_guillemet_interne_11P1184_fr)  :- apres_ok(ce23).
test(ce24_r1_titre_suivi_d_une_preposition_11L61_en) :- apres_ok(ce24).
test(ce27_r3_ellipse_de_of_49G83_en)                 :- apres_ok(ce27).
test(ce28_r3_segment_a_preposition_61E_fr)           :- apres_ok(ce28).
test(ce29_r3_ellipse_de_47B211_fr)                   :- apres_ok(ce29).
test(ce30_r4_autre_langue_paire_34B121_fr)           :- apres_ok(ce30).
test(ce31_r4_autre_langue_paire_41C331_fr)           :- apres_ok(ce31).
test(ce32_c10_possessif_non_lie_42B541_fr)           :- apres_ok(ce32).
test(ce32b_c10_individu_ses_moines_11H_BERNARD_41_fr)  :- apres_ok(ce32b).
test(ce33_c11_groupe_14_saints_en)                   :- apres_ok(ce33).
test(ce34_c11_groupe_14_saints_fr)                   :- apres_ok(ce34).
test(ce35_c11_groupe_sept_sages_en)                  :- apres_ok(ce35).
test(ce36_c11_groupe_sept_sages_fr)                  :- apres_ok(ce36).
test(ce37_c12_only_one_31A4191_en)                   :- apres_ok(ce37).
test(ce38_c12_both_31A2611_en)                       :- apres_ok(ce38).
test(ce39_c13_contexte_together_92A_en)              :- apres_ok(ce39).
test(ce40_c11_alias_JUDAS_MACCABEUS_71_en)           :- apres_ok(ce40).
test(ce41_c11_alias_JUDAS_MACCABEUS_71_fr)           :- apres_ok(ce41).
% dérivés des critères écrits (ni témoins nommés, ni contre-exemples de la revue)
test(dv1_r1_titre_sans_virgule_11P118_fr)            :- apres_ok(dv1).
test(dv2_r1_verbe_apres_la_virgule_12A2333_en)       :- apres_ok(dv2).
test(dv3_c12_both_31A2612_en)                        :- apres_ok(dv3).
test(dv4_c12_both_31A2331_en)                        :- apres_ok(dv4).
:- end_tests(apres_revue).

% ================================================================================================================================
% Les témoins qui restent `compilee`, et les contrôles négatifs : statut, raisons ET requêtes inchangés
% ================================================================================================================================
:- begin_tests(apres_revue_temoins, [condition(base_disponible), setup(charger_la_base)]).
test(ce25_r1_temoin_11D3279_en_reste_compilee)                   :- apres_ok(ce25).
test(ce26_r2_temoin_trait_d_union_73C5_fr_JESUS_CHRIST)          :- apres_ok(ce26a).
% R2 seul : le trait d'union « Christ-child » est couvert par un seul atome (nom('CHRIST-CHILD')) : aucun non_couvert, requêtes inchangées
% (le statut de ce cas relève du § 6.3 : voir c10_christopher_52_en, groupe apres_revue_63)
test(ce26_r2_temoin_trait_d_union_11H_CHRISTOPHER_52_CHRIST_CHILD) :-
    golden(ce26b, N, L, _, _, _, Su0, Ne0),
    compilation_de(N, L, compilation(_, _, _, Su, Ne, _, Rs, _)),
    \+ ( member(non_couvert(M), Rs), atom(M), downcase_atom(M, 'christ-child') ),
    meme_requete(Su, Su0), meme_requete(Ne, Ne0).
test(t_r1_titre_nom_apres_la_virgule_12A2332_fr)                 :- apres_ok(t1).
test(t_r1_titre_nom_apres_la_virgule_12A3631_fr)                 :- apres_ok(t2).
test(t_r1_titre_nom_apres_la_virgule_12A731_fr)                  :- apres_ok(t3).
test(t_r3_complement_dans_tous_les_segments_44C5_en)             :- apres_ok(t4).
test(t_r3_complement_dans_tous_les_segments_44C5_fr)             :- apres_ok(t5).
test(t_c10_possesseur_lie_42B_en)                                :- apres_ok(t6).
test(t_c10_possesseur_lie_42B_fr)                                :- apres_ok(t7).
test(t_c11_individu_sans_groupe_11H_SERVATIUS_fr)                :- apres_ok(t8).
test(t_c11_individu_une_cle_11K_SATAN_en)                       :- apres_ok(t8b).
test(t_r4_autre_langue_sans_contre_indice_41B2_en)               :- apres_ok(t9).
test(t_r4_autre_langue_sans_contre_indice_41B2_fr)               :- apres_ok(t10).
test(t_r4_autre_langue_sans_contre_indice_11P3152_en)            :- apres_ok(t11).
% § 6.1 (C12) : « un » / « une » article (DET) en français ne déclenche pas C12
test(ce42_c12_un_article_DET_11F4233_fr)                         :- apres_ok(ce42), \+ ( raisons_de('11F4233', fr, Rs), member(non_couvert(M), Rs), memberchk(M, [un, une]) ).
test(ce43_c12_un_article_DET_11G24_fr)                           :- apres_ok(ce43), \+ ( raisons_de('11G24', fr, Rs), member(non_couvert(M), Rs), memberchk(M, [un, une]) ).
% le témoin R1 reste établissable sur sa description complète (comme dans le groupe `temoins`)
test(ce25_r1_temoin_11D3279_reste_etablissable) :- temoin_etablissable(christ_craftsman).
:- end_tests(apres_revue_temoins).

% ================================================================================================================================
% La propriété du protocole (T-fin, T-statut) sur les graphes minimaux de la revue
% ================================================================================================================================
:- begin_tests(apres_revue_t_fin, [condition(base_disponible), setup(charger_la_base)]).
test(ce23_11P1184_fr)  :- gmin_revue(ce23, N, L, I), t_fin(N, L, I).
test(ce27_49G83_en)    :- gmin_revue(ce27, N, L, I), t_fin(N, L, I).
test(ce28_61E_fr)      :- gmin_revue(ce28, N, L, I), t_fin(N, L, I).
test(ce29_47B211_fr)   :- gmin_revue(ce29, N, L, I), t_fin(N, L, I).
test(ce30_34B121_fr)   :- gmin_revue(ce30, N, L, I), t_fin(N, L, I).
test(ce31_41C331_fr)   :- gmin_revue(ce31, N, L, I), t_fin(N, L, I).
test(ce32_42B541_fr)   :- gmin_revue(ce32, N, L, I), t_fin(N, L, I).
test(ce33_helpers_en)  :- gmin_revue(ce33, N, L, I), t_fin(N, L, I).
test(ce34_helpers_fr)  :- gmin_revue(ce34, N, L, I), t_fin(N, L, I).
test(ce35_sages_en)    :- gmin_revue(ce35, N, L, I), t_fin(N, L, I).
test(ce36_sages_fr)    :- gmin_revue(ce36, N, L, I), t_fin(N, L, I).
test(ce37_31A4191_en)  :- gmin_revue(ce37, N, L, I), t_fin(N, L, I).
test(ce38_31A2611_en)  :- gmin_revue(ce38, N, L, I), t_fin(N, L, I).
test(ce39_92A_en)      :- gmin_revue(ce39, N, L, I), t_fin(N, L, I).
test(c10_94B231_en) :- gmin_revue(c10_94B231_en, N, L, I), t_fin(N, L, I).
test(c10_71C1113_en) :- gmin_revue(c10_71C1113_en, N, L, I), t_fin(N, L, I).
test(c10_73F27221_en) :- gmin_revue(c10_73F27221_en, N, L, I), t_fin(N, L, I).
test(c10_osiris_en) :- gmin_revue(c10_osiris_en, N, L, I), t_fin(N, L, I).
:- end_tests(apres_revue_t_fin).

:- begin_tests(apres_revue_t_statut, [condition(base_disponible), setup(charger_la_base)]).
test(ce23_11P1184_fr)  :- gmin_revue(ce23, N, L, I), t_statut(N, L, I).
test(ce27_49G83_en)    :- gmin_revue(ce27, N, L, I), t_statut(N, L, I).
test(ce28_61E_fr)      :- gmin_revue(ce28, N, L, I), t_statut(N, L, I).
test(ce29_47B211_fr)   :- gmin_revue(ce29, N, L, I), t_statut(N, L, I).
test(ce30_34B121_fr)   :- gmin_revue(ce30, N, L, I), t_statut(N, L, I).
test(ce31_41C331_fr)   :- gmin_revue(ce31, N, L, I), t_statut(N, L, I).
test(ce32_42B541_fr)   :- gmin_revue(ce32, N, L, I), t_statut(N, L, I).
test(ce33_helpers_en)  :- gmin_revue(ce33, N, L, I), t_statut(N, L, I).
test(ce34_helpers_fr)  :- gmin_revue(ce34, N, L, I), t_statut(N, L, I).
test(ce35_sages_en)    :- gmin_revue(ce35, N, L, I), t_statut(N, L, I).
test(ce36_sages_fr)    :- gmin_revue(ce36, N, L, I), t_statut(N, L, I).
test(ce37_31A4191_en)  :- gmin_revue(ce37, N, L, I), t_statut(N, L, I).
test(ce38_31A2611_en)  :- gmin_revue(ce38, N, L, I), t_statut(N, L, I).
test(ce39_92A_en)      :- gmin_revue(ce39, N, L, I), t_statut(N, L, I).
test(c10_94B231_en) :- gmin_revue(c10_94B231_en, N, L, I), t_statut(N, L, I).
test(c10_71C1113_en) :- gmin_revue(c10_71C1113_en, N, L, I), t_statut(N, L, I).
test(c10_73F27221_en) :- gmin_revue(c10_73F27221_en, N, L, I), t_statut(N, L, I).
test(c10_osiris_en) :- gmin_revue(c10_osiris_en, N, L, I), t_statut(N, L, I).
:- end_tests(apres_revue_t_statut).

% la propriété générale : du bruit sans rapport ne fait pas établir N (le vocabulaire du bruit est disjoint des mots de ces cas) ;
% le générateur est celui du groupe `bruit` (graine OEDIPAMAAS_GRAINE)
t_fin_revue_avec_bruit(Id) :-
    gmin_revue(Id, N, L, I0), graine(S), set_random(seed(S)), repetitions(R),
    forall(between(1, R, _), ( avec_bruit(I0, I), t_fin(N, L, I) )).

:- begin_tests(apres_revue_bruit, [condition(base_disponible), setup(charger_la_base)]).
test(t_fin_ce23) :- t_fin_revue_avec_bruit(ce23).
test(t_fin_ce27) :- t_fin_revue_avec_bruit(ce27).
test(t_fin_ce28) :- t_fin_revue_avec_bruit(ce28).
test(t_fin_ce29) :- t_fin_revue_avec_bruit(ce29).
test(t_fin_ce30) :- t_fin_revue_avec_bruit(ce30).
test(t_fin_ce31) :- t_fin_revue_avec_bruit(ce31).
test(t_fin_ce32) :- t_fin_revue_avec_bruit(ce32).
test(t_fin_ce33) :- t_fin_revue_avec_bruit(ce33).
test(t_fin_ce34) :- t_fin_revue_avec_bruit(ce34).
test(t_fin_ce35) :- t_fin_revue_avec_bruit(ce35).
test(t_fin_ce36) :- t_fin_revue_avec_bruit(ce36).
test(t_fin_ce37) :- t_fin_revue_avec_bruit(ce37).
test(t_fin_ce38) :- t_fin_revue_avec_bruit(ce38).
test(t_fin_ce39) :- t_fin_revue_avec_bruit(ce39).
test(t_fin_c10_94B231_en) :- t_fin_revue_avec_bruit(c10_94B231_en).
test(t_fin_c10_71C1113_en) :- t_fin_revue_avec_bruit(c10_71C1113_en).
test(t_fin_c10_73F27221_en) :- t_fin_revue_avec_bruit(c10_73F27221_en).
test(t_fin_c10_osiris_en) :- t_fin_revue_avec_bruit(c10_osiris_en).
:- end_tests(apres_revue_bruit).

% ================================================================================================================================
% L'INVARIANT DU § 1 (« les raisons des corrections ne s'ajoutent qu'à une compilation qui serait `compilee` »)
%   (a) une compilation DÉJÀ `partielle`, `non_prise_en_charge` ou `invalide` AVANT les corrections est inchangée : statut, requêtes,
%       raisons (la référence est l'index d'avant : requetes_index.pl de la base, le code d'avant C1 à C9) ;
%   (b) une compilation qui reste `compilee` garde la même requête suffisante et la même nécessaire (et ses raisons) ;
%   (c) une compilation qui cesse d'être `compilee` garde ses requêtes (Type, suffisante, nécessaire) et ses raisons d'avant, la
%       raison nouvelle s'y ajoute ; sauf C7 (`non_prise_en_charge`, sans requête, la seule raison reference_textuelle) ;
%   (d) rien ne devient `compilee`.
% Sur des échantillons de l'index d'avant, tirés avec la graine OEDIPAMAAS_GRAINE (défaut 20261214, écrite sur la sortie d'erreur) :
%   120 lignes non `compilee`, 120 lignes `compilee` ; et, pour les déclencheurs des raisons de ce lot (mots restrictifs de C12,
%   possessifs de C10, mots de groupe de C11, contexte « : » de C13, titre cité de R1), 40 lignes NON `compilee` par déclencheur :
%   elles contiennent le déclencheur et ne doivent pas changer.
% § 5 : aucune ligne non `compilee` de cet index ne change ; ce contrôle ne reprend aucune sortie du code corrigé.
% ================================================================================================================================

% L'index « avant » du groupe invariant_echantillon : le fichier de la variable d'environnement OEDIPAMAAS_INDEX_AVANT (chemin d'un
% requetes_index.pl produit AVANT le chantier A, par exemple la copie de la base d'avant c6745e4). Ce n'est PAS le requetes_index.pl de
% OEDIPAMAAS_BASE : une base reconstruite avec le chantier A contient l'index d'APRÈS, et le test comparerait alors cet état à lui-même par
% deux chemins. Sans la variable, le groupe est SAUTÉ, avec un message sur la sortie d'erreur (jamais de repli sur la base courante).
% Avec la variable, une entrée invalide fait ÉCHOUER le groupe (message explicite), elle n'est jamais un saut silencieux :
%   - le fichier n'existe pas ;
%   - son empreinte de code (le fichier .code.empreinte voisin : même nom de base, extension .code.empreinte) est absente, ou liste
%     fidelite.pl (index produit après le chantier A : fidelite.pl fait partie du code qui l'a produit).
% Le chemin de la variable est aussi lu par le groupe index_monotone (comme index « avant » de la propriété de monotonie).
index_avant_variable(P) :- getenv('OEDIPAMAAS_INDEX_AVANT', P0), P0 \== '', P = P0.

index_ancien_disponible :-
    (   index_avant_variable(_) -> true
    ;   format(user_error, "SAUTÉ (groupe invariant_echantillon) : la variable OEDIPAMAAS_INDEX_AVANT (chemin d'un requetes_index.pl produit avant le chantier A) n'est pas définie ; l'index de OEDIPAMAAS_BASE n'est pas utilisé en repli (il peut être l'index d'après)~n", []),
        fail
    ).

% le message est écrit dès le chargement (plunit ne montre pas la sortie d'une condition)
:- (   getenv('OEDIPAMAAS_INDEX_AVANT', P0), P0 \== '' -> true
   ;   format(user_error, "SAUTÉ (groupe invariant_echantillon) : la variable OEDIPAMAAS_INDEX_AVANT (chemin d'un requetes_index.pl produit avant le chantier A) n'est pas définie ; l'index de OEDIPAMAAS_BASE n'est pas utilisé en repli~n", [])
   ).

% le fichier .code.empreinte voisin de l'index : <chemin sans .pl>.code.empreinte
empreinte_voisine(P, E) :-
    (   file_name_extension(Base, pl, P) -> true ; Base = P ),
    atom_concat(Base, '.code.empreinte', E).

% valide l'entrée : réussit, ou lève une erreur au message explicite (le groupe échoue)
index_avant_valide(P) :-
    (   exists_file(P) -> true
    ;   throw(error(existence_error(file, P), context(index_avant, 'OEDIPAMAAS_INDEX_AVANT : le fichier n\'existe pas'))) ),
    empreinte_voisine(P, E),
    (   exists_file(E) -> true
    ;   throw(error(existence_error(file, E), context(index_avant, 'OEDIPAMAAS_INDEX_AVANT : empreinte de code voisine absente, impossible de vérifier que l\'index précède le chantier A'))) ),
    read_file_to_string(E, Emp, [encoding(utf8)]),
    (   sub_string(Emp, _, _, _, "fidelite.pl")
    ->  throw(error(domain_error(index_avant_le_chantier_a, P), context(index_avant, 'OEDIPAMAAS_INDEX_AVANT : l\'empreinte de code de cet index mentionne fidelite.pl, c\'est un index produit APRÈS le chantier A, pas un index d\'avant')))
    ;   true ).

:- dynamic index_avant_erreur/1.                % l'erreur de validation de OEDIPAMAAS_INDEX_AVANT, levée par le test index_avant_valide
:- dynamic echantillon_index/2.                 % echantillon_index(Classe, Ligne) ; Classe : compilee | autre | declencheur(Categorie)

% les mots déclencheurs écrits par le § 6 (C12 : la liste fermée ; C10 : les possessifs ; C11 : numéral exclu, mots de groupe)
mots_declencheurs(restrictif, en, [only, both, alone, sole, solely, single, one, two]).
mots_declencheurs(restrictif, fr, [seul, seule, seuls, seules, seulement, uniquement, un, une, deux]).
mots_declencheurs(possessif, en, [his, her, its, their]).
mots_declencheurs(possessif, fr, [son, sa, ses, leur, leurs]).
mots_declencheurs(groupe, en, [together, all]).
mots_declencheurs(groupe, fr, [ensemble, tous, toutes]).

mots_du_libelle(Txt, Ws) :-
    atom_string(Txt, S0), string_lower(S0, S),
    split_string(S, " ,;:().'\"/-", "", Ps0), exclude(==(""), Ps0, Ps), maplist(chaine_atome, Ps, Ws).
chaine_atome(S, A) :- atom_string(A, S).

categorie_declencheur(Cat, N, L) :-
    libelles_lus:partie(N, L, 1, _, Txt, _, _),
    (   mots_declencheurs(Cat, L, Ms), mots_du_libelle(Txt, Ws), member(M, Ms), memberchk(M, Ws)
    ;   Cat == contexte, sub_atom(Txt, _, _, _, ':')
    ;   Cat == titre, sub_atom(Txt, 0, 1, _, '\'')
    ), !.

charger_echantillon :-
    (   echantillon_index(_, _) -> true
    ;   catch(( ( index_avant_variable(P0) -> true ; throw(error(existence_error(variable_d_environnement, 'OEDIPAMAAS_INDEX_AVANT'), _)) ),
                index_avant_valide(P0) ), E, true),
        (   nonvar(E)
        ->  % entrée invalide : l'échantillon reste vide (les tests du groupe échouent) et le test index_avant_valide lève l'erreur ; on
            % ne fait pas échouer le setup, qui arrêterait toute la suite (plunit abandonne les groupes suivants)
            retractall(index_avant_erreur(_)), assertz(index_avant_erreur(E)), print_message(error, E)
        ;   P = P0,
            graine(S), set_random(seed(S)),
            setup_call_cleanup(open(P, read, In, [encoding(utf8)]), lire_index(In, Cs, As), close(In)),
            format(user_error, "invariant : graine ~d, index d'avant ~w (OEDIPAMAAS_INDEX_AVANT), ~d lignes compilee, ~d autres~n", [S, P, Cs, As])
        )
    ).
% lit toutes les lignes (deux listes), tire les échantillons
lire_index(In, NC, NA) :-
    read_term(In, _, []), read_term(In, _, []),            % l'en-tête (module, encoding)
    lire_lignes(In, Cs, As),
    length(Cs, NC), length(As, NA),
    tirer(Cs, 120, SC), tirer(As, 120, SA),
    forall(member(R, SC), assertz(echantillon_index(compilee, R))),
    forall(member(R, SA), assertz(echantillon_index(autre, R))),
    forall(member(Cat, [restrictif, possessif, groupe, contexte, titre]),
           (   include(ligne_declencheur(Cat), As, Ds), tirer(Ds, 40, SD),
               forall(member(R, SD), assertz(echantillon_index(declencheur(Cat), R))) )).
ligne_declencheur(Cat, requete_compilee(N, L, _, _, _, _, _, _)) :- memberchk(L, [en, fr]), categorie_declencheur(Cat, N, L).
lire_lignes(In, Cs, As) :-
    read_term(In, T, []),
    (   T == end_of_file -> Cs = [], As = []
    ;   T = requete_compilee(_, _, _, _, _, St, _, _)
    ->  ( St == compilee -> Cs = [T|Cs1], As = As1 ; Cs = Cs1, As = [T|As1] ), lire_lignes(In, Cs1, As1)
    ;   lire_lignes(In, Cs, As)
    ).
tirer(L, K, S) :- random_permutation(L, P), length(L, N), K1 is min(K, N), length(S, K1), append(S, _, P), !.

ligne_inchangee(requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa)) :-
    compilation_de(N, L, compilation(_, _, Ty1, Su1, Ne1, St1, Rs1, Fa1)),
    (   Ty1 == Ty, Su1 =@= Su, Ne1 =@= Ne, St1 == St, Rs1 =@= Rs, Fa1 =@= Fa -> true
    ;   format(user_error, "invariant (a) : ~w (~w) change : ~w ~q -> ~w ~q~n", [N, L, St, Rs, St1, Rs1]), fail ).

ligne_compilee_conservee(requete_compilee(N, L, Ty, Su, Ne, compilee, Rs, Fa)) :-
    compilation_de(N, L, compilation(_, _, Ty1, Su1, Ne1, St1, Rs1, Fa1)),
    (   St1 == compilee
    ->  (   Ty1 == Ty, Su1 =@= Su, Ne1 =@= Ne, Rs1 =@= Rs, Fa1 =@= Fa -> true
        ;   format(user_error, "invariant (b) : ~w (~w) reste compilee et change~n", [N, L]), fail )
    ;   St1 == partielle
    ->  (   Ty1 == Ty, Su1 =@= Su, Ne1 =@= Ne, Fa1 =@= Fa, forall(member(R, Rs), ( member(R1, Rs1), R1 =@= R )) -> true
        ;   format(user_error, "invariant (c) : ~w (~w) devient partielle et perd une requête ou une raison~n", [N, L]), fail )
    ;   St1 == non_prise_en_charge
    ->  (   Rs1 == [reference_textuelle], Su1 == aucune, Ne1 == aucune -> true
        ;   format(user_error, "invariant (c) : ~w (~w) devient non_prise_en_charge sans être C7 : ~q~n", [N, L, Rs1]), fail )
    ;   format(user_error, "invariant (d) : ~w (~w) compilee -> ~w~n", [N, L, St1]), fail
    ).

% une ligne d'avant, de statut ≠ compilee, ne devient jamais compilee (d)
ligne_jamais_compilee(requete_compilee(N, L, _, _, _, _, _, _)) :-
    compilation_de(N, L, compilation(_, _, _, _, _, St1, _, _)),
    (   St1 \== compilee -> true ; format(user_error, "invariant (d) : ~w (~w) devient compilee~n", [N, L]), fail ).

% (a) cas nommés, déjà non `compilee` AVANT les corrections : statut, raisons et requêtes exacts
inchangee_sur_golden(Id) :-
    golden(Id, N, L, Ty0, St0, Rs0, Su0Ancien, Ne0),
    suffisante_attendue(Id, Su0Ancien, Su0),
    compilation_de(N, L, compilation(_, _, Ty, Su, Ne, St, Rs, _)),
    sans_note_de_coordination(Id, Rs, Rs1),
    aplatie(Su, SuA), aplatie(Su0, Su0A),
    (   Ty == Ty0, St == St0, Rs1 =@= Rs0, SuA =@= Su0A, Ne =@= Ne0 -> true
    ;   format(user_error, "~w ~w (~w) : ~w ~q (attendu : ~w ~q)~n", [Id, N, L, St, Rs, St0, Rs0]), fail ).
% (c) cas nommés `compilee` avant, `partielle` après C1 à C9 : le statut reste, les requêtes ne changent pas, aucune raison n'est
% retirée (une raison nouvelle de ce lot peut s'y ajouter : le code d'AVANT était `compilee`)
conservee_sur_golden(Id) :-
    golden(Id, N, L, Ty0, St0, Rs0, Su0Ancien, Ne0),
    suffisante_attendue(Id, Su0Ancien, Su0),
    compilation_de(N, L, compilation(_, _, Ty, Su, Ne, St, Rs, _)),
    aplatie(Su, SuA), aplatie(Su0, Su0A),
    (   Ty == Ty0, St == St0, SuA =@= Su0A, Ne =@= Ne0, forall(member(R0, Rs0), ( member(R, Rs), R =@= R0 )) -> true
    ;   format(user_error, "~w ~w (~w) : ~w ~q (attendu : ~w avec au moins ~q)~n", [Id, N, L, St, Rs, St0, Rs0]), fail ).

% SPEC_COORD_CLASSES v0.2, § 4 : toute suffisante changée implique l'ancienne (les goldens récrits à la main compris)
:- begin_tests(golden_coordination, [condition(base_disponible), setup(charger_la_base)]).
test(le_golden_recrit_implique_l_ancien, [forall(golden_coordination(Id, Su))]) :-
    golden(Id, _, L, _, _, _, Su0, _), k_de_test(K),
    once(inclusion:inclusion(K, aucune, Su, Su0, [langue_requete(L)], R)), assertion(R == oui).
test(l_ancien_n_implique_pas_le_golden_recrit, [forall(golden_coordination(Id, Su))]) :-   % négatif : la conjonction est plus forte
    golden(Id, _, L, _, _, _, Su0, _), k_de_test(K),
    once(inclusion:inclusion(K, aucune, Su0, Su, [langue_requete(L)], R)), assertion(R = non(_)).
:- end_tests(golden_coordination).

:- begin_tests(invariant_des_corrections, [condition(base_disponible), setup(charger_la_base)]).
% (a) non `compilee` avant : INCHANGÉE ; § 3 : 24C216 reste `partielle` par parenthese_non_lue, sans coordination_non_resolue
test(a_24C216_en_partielle_parenthese_non_lue_reste) :-
    inchangee_sur_golden(p1), golden(p1, N, L, _, _, _, _, _), raisons_de(N, L, Rs),
    \+ ( member(R, Rs), functor(R, coordination_non_resolue, _) ).
test(a_11P3152_fr_partielle_non_couvert_reste)        :- inchangee_sur_golden(p7).
% (c) `compilee` avant C1 à C9, non `compilee` après : les requêtes ne changent pas, aucune raison n'est retirée
test(c_34B121_en_partielle_coordination_conservee)    :- conservee_sur_golden(p2).     % R4 : déjà partielle en anglais
test(c_31A4191_fr_partielle_non_couvert_conservee)    :- conservee_sur_golden(p3).
test(c_31A2611_fr_partielle_non_couvert_conservee)    :- conservee_sur_golden(p4).
test(c_11P118_en_partielle_coordination_conservee)    :- conservee_sur_golden(p5).
test(c_41C331_en_partielle_coordination_conservee)    :- conservee_sur_golden(p6).
test(c_73C9_en_partielle_coordination_conservee)      :- conservee_sur_golden(n2).
test(c_11I11_en_partielle_exclusion_conservee)        :- conservee_sur_golden(n3).
test(c7_71F2_en_non_prise_en_charge_reference)        :- inchangee_sur_golden(n1).      % C7 : la seule raison, aucune requête
:- end_tests(invariant_des_corrections).

% Le groupe invariant_echantillon demande OEDIPAMAAS_BASE (la base du code testé) ET OEDIPAMAAS_INDEX_AVANT (requetes_index.pl d'AVANT le
% chantier A, avec son .code.empreinte voisin) : sans la seconde, il est sauté avec un message ; avec une entrée invalide (fichier absent,
% empreinte absente ou mentionnant fidelite.pl), il échoue. Sans base (la CI), il est sauté comme avant.
:- begin_tests(invariant_echantillon, [condition((base_disponible, index_ancien_disponible)), setup((charger_la_base, charger_echantillon))]).
% l'entrée OEDIPAMAAS_INDEX_AVANT est valide (fichier présent, empreinte de code voisine sans fidelite.pl) : sinon ce test lève l'erreur
test(index_avant_valide) :- ( index_avant_erreur(E) -> throw(E) ; true ).
test(a_non_compilee_inchangee_echantillon) :-
    findall(R, echantillon_index(autre, R), Rs), Rs \== [],
    forall(member(R, Rs), ligne_inchangee(R)).
test(d_non_compilee_ne_devient_jamais_compilee_echantillon) :-
    findall(R, echantillon_index(autre, R), Rs), Rs \== [],
    forall(member(R, Rs), ligne_jamais_compilee(R)).
test(bcd_compilee_garde_ses_requetes_echantillon) :-
    findall(R, echantillon_index(compilee, R), Rs), Rs \== [],
    forall(member(R, Rs), ligne_compilee_conservee(R)).
% les déclencheurs : une ligne non compilee d'avant qui contient le mot déclencheur d'une raison de ce lot ne reçoit pas cette raison
test(a_non_compilee_inchangee_declencheur_restrictif_C12) :-
    findall(R, echantillon_index(declencheur(restrictif), R), Rs), Rs \== [], forall(member(R, Rs), ligne_inchangee(R)).
test(a_non_compilee_inchangee_declencheur_possessif_C10) :-
    findall(R, echantillon_index(declencheur(possessif), R), Rs), Rs \== [], forall(member(R, Rs), ligne_inchangee(R)).
test(a_non_compilee_inchangee_declencheur_groupe_C11) :-
    findall(R, echantillon_index(declencheur(groupe), R), Rs), Rs \== [], forall(member(R, Rs), ligne_inchangee(R)).
test(a_non_compilee_inchangee_declencheur_contexte_C13) :-
    findall(R, echantillon_index(declencheur(contexte), R), Rs), Rs \== [], forall(member(R, Rs), ligne_inchangee(R)).
test(a_non_compilee_inchangee_declencheur_titre_R1) :-
    findall(R, echantillon_index(declencheur(titre), R), Rs), Rs \== [], forall(member(R, Rs), ligne_inchangee(R)).
:- end_tests(invariant_echantillon).

% ================================================================================================================================
% R5 : pas de repli silencieux (sous-processus : la base chargée comme le fait la commande, ou sans la morphologie)
%   - compiler/3 sans la morphologie chargée LÈVE une exception (il ne compile pas avec un repli silencieux) ;
%   - une ERREUR de lecture de l'autre langue n'est pas confondue avec l'ABSENCE du libellé : l'erreur rend la compilation
%     partielle par detecteur_en_erreur(Nom, Exception), seule l'absence avérée vaut « absente » ;
%   - le code mort avec_langue/2 est retiré.
% Le POINT D'INJECTION de l'erreur est la lecture du libellé de l'autre langue : libelles_lus:partie/7, déclaré dynamique avant
% son chargement dans le sous-processus ; une clause qui lève une exception est ajoutée en tête pour (notation, autre langue).
% ================================================================================================================================

:- dynamic sp_resultat/2, sp_fait/1, dossier_socle_fid/1.
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle', S0), absolute_file_name(S0, S), assertz(dossier_socle_fid(S)).

:- use_module(library(process)).

% le pilote commun : charge la base (selon le mode) puis exécute les scénarios, écrit un terme r(Scenario, Notation, Langue, Resultat)
% par compilation : ok(Statut, Raisons, Suffisante) | exception(E) | echec
pilote_commun_fin(
':- use_module(library(lists)).
emet(S, N, L) :-
    (   catch(( requetes_iconclass:compiler(N, L, compilation(_, _, _, Su, _, St, Rs, _)), R = ok(St, Rs, Su) ), E, R = exception(E)) -> true
    ;   R = echec ),
    \\+ \\+ ( numbervars(r(S, N, L, R), 0, _), write_term(r(S, N, L, R), [quoted(true), numbervars(true)]), write(\'.\'), nl ).
charger_f(Base, F) :-
    (   atomic_list_concat([Base, \'/\', F, \'.qlf\'], Q), exists_file(Q) -> load_files(Q, [])
    ;   atomic_list_concat([Base, \'/\', F, \'.pl\'], P), load_files(P, []) ).
main :- set_stream(user_output, encoding(utf8)), catch(go, E, ( print_message(error, E), halt(2) )), halt(0).
:- initialization(main).
').

% la base sans la morphologie : charger_ressources, comme le faisait test_analyse_corrigee_spec avant R5
pilote_sans_morphologie(Socle, Base, T) :-
    pilote_commun_fin(Fin),
    format(atom(T),
':- asserta(user:file_search_path(socle, ~q)).
:- use_module(socle(oedipamaas)).
go :-
    oedipamaas:charger_ressources(~q),
    forall(member(F, [ressources, libelles_lus, definitions_index]), charger_f(~q, F)),
    use_module(socle(requetes_iconclass)),
    forall(member(N-L, [\'11D3279\'-en, \'41B2\'-en, \'42B541\'-fr, \'0\'-en, \'1\'-fr]), emet(sans_morphologie, N, L)).
~w', [Socle, Base, Base, Fin]).

% R2 synthétique (§ 6.1) : la phrase d'une notation réelle (41B2 en) est remplacée par une phrase écrite à la main, dont un mot à
% trait d'union (étiquette sans atome propre : INTJ, X, ADV) a ses parties « sea » et « horse » couvertes par DEUX atomes différents
% (type(sea) et type(horse)) ; le mot entier n'est couvert par aucun atome. Le contrôle : la même phrase sans le mot à trait d'union.
cas_r2(r2_intj, 'horse of sea sea-horse',
       [mot(1,horse,horse,'NOUN',[],0,root,0,5), mot(2,of,of,'ADP',[],3,case,6,8), mot(3,sea,sea,'NOUN',[],1,nmod,9,12),
        mot(4,'sea-horse','sea-horse','INTJ',[],1,dep,13,22)]).
cas_r2(r2_x, 'horse of sea sea-horse',
       [mot(1,horse,horse,'NOUN',[],0,root,0,5), mot(2,of,of,'ADP',[],3,case,6,8), mot(3,sea,sea,'NOUN',[],1,nmod,9,12),
        mot(4,'sea-horse','sea-horse','X',[],1,dep,13,22)]).
cas_r2(r2_adv, 'horse of sea sea-horse',
       [mot(1,horse,horse,'NOUN',[],0,root,0,5), mot(2,of,of,'ADP',[],3,case,6,8), mot(3,sea,sea,'NOUN',[],1,nmod,9,12),
        mot(4,'sea-horse','sea-horse','ADV',[],1,advmod,13,22)]).
cas_r2(r2_sans_trait_d_union, 'horse of sea',
       [mot(1,horse,horse,'NOUN',[],0,root,0,5), mot(2,of,of,'ADP',[],3,case,6,8), mot(3,sea,sea,'NOUN',[],1,nmod,9,12)]).

pilote_surcharge_r2(Socle, Base, T) :-
    pilote_commun_fin(Fin),
    findall(c(Id, '41B2', en, Txt, Ms), cas_r2(Id, Txt, Ms), Cas),
    format(atom(T),
':- asserta(user:file_search_path(socle, ~q)).
:- use_module(socle(oedipamaas)).
:- dynamic libelles_lus:partie/7.
go :-
    oedipamaas:charger_base(~q),
    forall(member(F, [ressources, libelles_lus, definitions_index]), charger_f(~q, F)),
    use_module(socle(requetes_iconclass)),
    forall(member(c(Id, N, L, Txt, Ms), ~q),
           (   retractall(libelles_lus:partie(N, L, _, _, _, _, _)),
               assertz(libelles_lus:partie(N, L, 1, propre, Txt, [], [phrase(Ms)])),
               emet(Id, N, L) )).
~w', [Socle, Base, Base, Cas, Fin]).

% la base avec la morphologie (charger_base), la lecture de l'autre langue de 11P31521 (« monk(s), friar(s) » / « moines et frères » : deux têtes de même hyperonyme,
% l'union est reconnue sans l'autre langue) : témoin, absence avérée, erreur injectée, dans les deux sens
pilote_erreur_autre_langue(Socle, Base, T) :-
    pilote_commun_fin(Fin),
    format(atom(T),
':- asserta(user:file_search_path(socle, ~q)).
:- use_module(socle(oedipamaas)).
:- dynamic libelles_lus:partie/7.
go :-
    oedipamaas:charger_base(~q),
    forall(member(F, [ressources, libelles_lus, definitions_index]), charger_f(~q, F)),
    use_module(socle(requetes_iconclass)),
    N = \'11P31521\',
    emet(temoin, N, en), emet(temoin, N, fr),
    findall(partie(N, fr, A, B, C, D, E), libelles_lus:partie(N, fr, A, B, C, D, E), Fr),
    findall(partie(N, en, A, B, C, D, E), libelles_lus:partie(N, en, A, B, C, D, E), En),
    % l\'absence avérée de l\'autre langue
    retractall(libelles_lus:partie(N, fr, _, _, _, _, _)), emet(absence, N, en),
    forall(member(F, Fr), assertz(libelles_lus:F)),
    retractall(libelles_lus:partie(N, en, _, _, _, _, _)), emet(absence, N, fr),
    forall(member(F, En), assertz(libelles_lus:F)),
    % l\'erreur de lecture de l\'autre langue
    asserta((libelles_lus:partie(N, fr, _, _, _, _, _) :- throw(error(erreur_de_lecture_injectee(fr), _))), R1),
    emet(erreur, N, en), erase(R1),
    asserta((libelles_lus:partie(N, en, _, _, _, _, _) :- throw(error(erreur_de_lecture_injectee(en), _))), R2),
    emet(erreur, N, fr), erase(R2),
    emet(apres, N, en), emet(apres, N, fr).
~w', [Socle, Base, Base, Fin]).

lancer_pilote(Texte, Groupe) :-
    tmp_file_stream(text, Fichier, S0), set_stream(S0, encoding(utf8)), write(S0, Texte), close(S0),
    format(atom(Cmd), 'ulimit -v 7000000; LANG=C.UTF-8 LC_ALL=C.UTF-8 exec swipl -q ~w </dev/null', [Fichier]),
    process_create(path(sh), ['-c', Cmd], [stdout(pipe(Out)), stderr(null), process(Pid)]),
    set_stream(Out, encoding(utf8)),
    lire_termes_pilote(Out, Ts), close(Out),
    process_wait(Pid, Statut),
    ( Statut == exit(0) -> true ; throw(error(pilote_en_echec(Groupe, Statut), _)) ),
    delete_file(Fichier),
    forall(member(T, Ts), ( T = r(S, N, L, R) -> assertz(sp_resultat(Groupe, r(S, N, L, R))) ; true )),
    assertz(sp_fait(Groupe)),
    length(Ts, K), format(user_error, "pilote ~w : ~d compilations~n", [Groupe, K]).
lire_termes_pilote(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|Ts1], lire_termes_pilote(S, Ts1) ).

pilote_fait(Groupe) :-
    (   sp_fait(Groupe) -> true
    ;   getenv('OEDIPAMAAS_BASE', Base), dossier_socle_fid(Socle),
        (   Groupe == sans_morphologie -> pilote_sans_morphologie(Socle, Base, T)
        ;   Groupe == surcharge_r2 -> pilote_surcharge_r2(Socle, Base, T)
        ;   Groupe == surcharge_63 -> pilote_surcharge_63(Socle, Base, T)
        ;   Groupe == hors_compiler_sans -> pilote_hors_compiler(sans, Socle, Base, T)
        ;   Groupe == hors_compiler_avec -> pilote_hors_compiler(avec, Socle, Base, T)
        ;   pilote_erreur_autre_langue(Socle, Base, T) ),
        lancer_pilote(T, Groupe)
    ).
resultat_pilote(Groupe, S, N, L, R) :- pilote_fait(Groupe), sp_resultat(Groupe, r(S, N, L, R)), !.

:- begin_tests(r5_pas_de_repli_silencieux, [condition(base_disponible), setup(charger_la_base)]).
% R5 (1) : sans la morphologie chargée, compiler/3 lève une exception, pour chaque notation compilable ; il ne rend aucune compilation
% § 6.1 : l'exception a la forme exacte error(existence_error(ressource, morphologie), context(compiler/3, _)), POUR TOUTE notation,
% qu'elle demande la morphologie ou non (une rubrique, qui n'est pas prise en charge, lève elle aussi : aucun cas silencieux)
exception_morphologie(error(existence_error(ressource, morphologie), context(compiler/3, _))).
test(r5_sans_morphologie_compiler_leve_une_exception_11D3279_en) :-
    resultat_pilote(sans_morphologie, sans_morphologie, '11D3279', en, R), R = exception(E), exception_morphologie(E).
test(r5_sans_morphologie_compiler_leve_une_exception_41B2_en) :-
    resultat_pilote(sans_morphologie, sans_morphologie, '41B2', en, R), R = exception(E), exception_morphologie(E).
test(r5_sans_morphologie_compiler_leve_une_exception_42B541_fr) :-
    resultat_pilote(sans_morphologie, sans_morphologie, '42B541', fr, R), R = exception(E), exception_morphologie(E).
test(r5_sans_morphologie_rubrique_leve_aussi_0_en) :-
    resultat_pilote(sans_morphologie, sans_morphologie, '0', en, R), R = exception(E), exception_morphologie(E).
test(r5_sans_morphologie_rubrique_leve_aussi_1_fr) :-
    resultat_pilote(sans_morphologie, sans_morphologie, '1', fr, R), R = exception(E), exception_morphologie(E).
% (négatif) avec la morphologie, une rubrique est simplement non prise en charge : aucune exception
test(r5_avec_morphologie_rubrique_non_prise_en_charge_sans_exception) :-
    current_module(morphologie),
    catch(requetes_iconclass:compiler('0', en, compilation(_, _, _, _, _, St, _, _)), E, ( print_message(error, E), fail )),
    St == non_prise_en_charge.
% (négatif) avec la morphologie (charger_base), la même compilation réussit : l'exception ne vient que de l'absence de la morphologie
test(r5_avec_morphologie_pas_d_exception) :-
    current_module(morphologie),
    catch(requetes_iconclass:compiler('11D3279', en, compilation(_, _, _, _, _, St, _, _)), E, ( print_message(error, E), fail )),
    St == compilee.
test(r5_avec_morphologie_pilote_pas_d_exception_11P31521) :-
    resultat_pilote(erreur_autre_langue, temoin, '11P31521', en, R), R = ok(compilee, [], _).
% R5 (2) : l'erreur de lecture de l'autre langue n'est pas « absente » : elle rend la compilation partielle par detecteur_en_erreur
test(r5_erreur_de_lecture_de_l_autre_langue_fr_vers_en_detecteur_en_erreur) :-
    resultat_pilote(erreur_autre_langue, erreur, '11P31521', en, ok(St, Rs, _)),
    St == partielle,
    member(detecteur_en_erreur(_, E), Rs), sub_term(error(erreur_de_lecture_injectee(fr), _), E).
test(r5_erreur_de_lecture_de_l_autre_langue_en_vers_fr_detecteur_en_erreur) :-
    resultat_pilote(erreur_autre_langue, temoin, '11P31521', fr, ok(compilee, _, _)),     % sans l'erreur : compilee
    resultat_pilote(erreur_autre_langue, erreur, '11P31521', fr, ok(St, Rs, _)),
    St == partielle,
    member(detecteur_en_erreur(_, E), Rs), sub_term(error(erreur_de_lecture_injectee(en), _), E).
% l'erreur ne change aucune requête (§ 1) et ne produit pas d'invalidité
test(r5_erreur_de_lecture_garde_la_suffisante) :-
    resultat_pilote(erreur_autre_langue, temoin, '11P31521', en, ok(compilee, _, Su0)),
    resultat_pilote(erreur_autre_langue, erreur, '11P31521', en, ok(_, _, Su)),
    meme_requete(Su, Su0).
% (négatif) l'ABSENCE avérée de l'autre langue n'est pas une erreur : aucun detecteur_en_erreur ; la coordination est reconnue sans l'autre langue
test(r5_absence_avere_n_est_pas_une_erreur_en) :-
    resultat_pilote(erreur_autre_langue, absence, '11P31521', en, ok(St, Rs, _)),
    St == compilee,
    \+ ( member(R, Rs), functor(R, detecteur_en_erreur, _) ).
test(r5_absence_avere_n_est_pas_une_erreur_fr) :-
    resultat_pilote(erreur_autre_langue, absence, '11P31521', fr, ok(St, Rs, _)),
    St == compilee,
    \+ ( member(R, Rs), functor(R, detecteur_en_erreur, _) ).
% (cas limite) l'erreur retirée, la compilation redevient celle du témoin : pas d'état rémanent
test(r5_erreur_retiree_la_compilation_redevient_celle_du_temoin) :-
    resultat_pilote(erreur_autre_langue, temoin, '11P31521', en, T),
    resultat_pilote(erreur_autre_langue, apres, '11P31521', en, A),
    T =@= A.
% R5 (3) : le code mort avec_langue/2 est retiré
test(r5_code_mort_avec_langue_retire) :-
    \+ current_predicate(fidelite:avec_langue/2).
:- end_tests(r5_pas_de_repli_silencieux).

% R2 (§ 6.1) : un trait d'union dont les parties sont couvertes par deux atomes différents donne non_couvert ; la requête ne change pas
requete_r2(requete('41B2', et([type(v(e_1_1), horse), type(v(e_1_3), sea), relation(v(e_1_1), of, v(e_1_3))]))).

r2_non_couvert(Id) :-
    resultat_pilote(surcharge_r2, Id, '41B2', en, ok(St, Rs, Su)),
    St == partielle,
    member(non_couvert(M), Rs), downcase_atom(M, 'sea-horse'),
    requete_r2(Q), meme_requete(Su, Q).

:- begin_tests(r2_trait_d_union_synthetique, [condition(base_disponible), setup(charger_la_base)]).
test(r2_parties_couvertes_par_deux_atomes_INTJ) :- r2_non_couvert(r2_intj).
test(r2_parties_couvertes_par_deux_atomes_X)    :- r2_non_couvert(r2_x).
test(r2_parties_couvertes_par_deux_atomes_ADV)  :- r2_non_couvert(r2_adv).
% (négatif) la même phrase sans le mot à trait d'union reste compilee, mêmes requêtes (le contrôle de la construction)
test(r2_controle_sans_trait_d_union_reste_compilee) :-
    resultat_pilote(surcharge_r2, r2_sans_trait_d_union, '41B2', en, ok(compilee, [], Su)),
    requete_r2(Q), meme_requete(Su, Q).
:- end_tests(r2_trait_d_union_synthetique).

% ================================================================================================================================
% § 6.3 : APRÈS LA REVUE CIBLÉE DE R1 À C13 ET DU § 6.2
% SPÉCIFICATION : docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 6.3. Les attendus viennent de ses critères écrits et des contre-exemples
% exécutables de la revue (scripts c10_exec.pl, r3_exec.pl, r5.pl, r5b.pl) ; aucun ne vient d'une sortie du code corrigé.
%   C10  le possesseur est l'agent ou le sujet de la proposition du possessif, à défaut la tête nominale de la racine ; le possédé n'est lié
%        que par un atome `relation` ou `role` à la variable du possesseur ; un `meme` (apposition) ne lie pas, ni un lien à une tierce entité.
%   R3   la préposition en tête d'un segment se cherche sur les segments BRUTS, avant la jointure par « / » ou « et/ou » (45B54 fr).
%   C11  une clé de subdivision qui nomme un groupe par une coordination de noms (« & », « AND », « ET ») : groupe_lu_comme_union.
%   R5   aucun repli silencieux hors de compiler/3 non plus (definitions.pl, sujets.pl, libelles_iconclass.pl, fidelite.pl) : l'absence de
%        morphologie lève l'exception du § 6.1 partout où elle est atteinte ; compiler_avec_voisins/3 applique la même garde et ne fait
%        jamais échouer en silence une notation sans libellé (même statut que compiler/3).
% Les cas réels sont dans la table apres/3 (groupe apres_revue_63) ; les cas synthétiques (surcharge d'un libellé lu, comme R2) et R5
% passent par des sous-processus (pilotes ci-dessous).
% ================================================================================================================================

% --- cas synthétiques : la phrase d'une notation de CLASSE réelle (42B en, « parents with their children » ; 45B54 fr) est remplacée par une
% phrase écrite à la main (analyse en dépendances écrite à la main aussi) ; les requêtes attendues sont celles de la lecture des atomes de la
% phrase (type, relation), qui ne changent pas (§ 1).
cas_63(c10s_tiers, '42B', en, 'man near horse with his hat',          % « his hat » : le chapeau n'est lié qu'au CHEVAL (tierce entité), le possesseur est « man »
       [mot(1,man,man,'NOUN',['Number'='Sing'],0,root,0,3), mot(2,near,near,'ADP',[],3,case,4,8),
        mot(3,horse,horse,'NOUN',['Number'='Sing'],1,nmod,9,14), mot(4,with,with,'ADP',[],6,case,15,19),
        mot(5,his,his,'PRON',['Case'='Gen','Gender'='Masc','Number'='Sing','Person'='3','Poss'='Yes','PronType'='Prs'],6,'nmod:poss',20,23),
        mot(6,hat,hat,'NOUN',['Number'='Sing'],3,nmod,24,27)]).
cas_63(c10s_possesseur, '42B', en, 'man with his hat near horse',     % contrôle : le chapeau est lié (relation) à « man », le possesseur
       [mot(1,man,man,'NOUN',['Number'='Sing'],0,root,0,3), mot(2,with,with,'ADP',[],4,case,4,8),
        mot(3,his,his,'PRON',['Case'='Gen','Gender'='Masc','Number'='Sing','Person'='3','Poss'='Yes','PronType'='Prs'],4,'nmod:poss',9,12),
        mot(4,hat,hat,'NOUN',['Number'='Sing'],1,nmod,13,16), mot(5,near,near,'ADP',[],6,case,17,21),
        mot(6,horse,horse,'NOUN',['Number'='Sing'],1,nmod,22,27)]).
cas_63(c10s_sans_possessif, '42B', en, 'man near horse with hat',     % contrôle de la construction : la même phrase sans possessif
       [mot(1,man,man,'NOUN',['Number'='Sing'],0,root,0,3), mot(2,near,near,'ADP',[],3,case,4,8),
        mot(3,horse,horse,'NOUN',['Number'='Sing'],1,nmod,9,14), mot(4,with,with,'ADP',[],5,case,15,19),
        mot(5,hat,hat,'NOUN',['Number'='Sing'],3,nmod,20,23)]).
cas_63(r3s_sans_preposition_fr, '45B54', fr, 'soldats et/ou officiers',   % contrôle R3 : une jointure « / » sans préposition en tête de segment
       [mot(1,soldats,soldat,'NOUN',['Gender'='Masc','Number'='Plur'],0,root,0,7), mot(2,et,et,'CCONJ',[],5,cc,8,10),
        mot(3,/,/,'SYM',[],2,fixed,10,11), mot(4,ou,ou,'CCONJ',[],2,conj,11,13),
        mot(5,officiers,officier,'NOUN',['Gender'='Masc','Number'='Plur'],1,conj,14,23)]).
cas_63(r3s_sans_preposition_en, '45B54', en, 'soldiers and/or officers',
       [mot(1,soldiers,soldier,'NOUN',['Number'='Plur'],0,root,0,8), mot(2,and,and,'CCONJ',[],5,cc,9,12),
        mot(3,/,/,'SYM',[],2,fixed,12,13), mot(4,or,or,'CCONJ',[],2,conj,13,15),
        mot(5,officers,officer,'NOUN',['Number'='Plur'],1,conj,16,24)]).
cas_63(r3s_preposition_apres_la_barre_fr, '45B54', fr, 'soldats et/ou d\'officiers',   % « d' » (ADP) en tête du segment brut qui suit le « / »
       [mot(1,soldats,soldat,'NOUN',['Gender'='Masc','Number'='Plur'],0,root,0,7), mot(2,et,et,'CCONJ',[],5,cc,8,10),
        mot(3,/,/,'SYM',[],2,fixed,10,11), mot(4,ou,ou,'CCONJ',[],2,conj,11,13), mot(5,'d\'',de,'ADP',[],6,case,14,16),
        mot(6,officiers,officier,'NOUN',['Gender'='Masc','Number'='Plur'],1,conj,16,25)]).

pilote_surcharge_63(Socle, Base, T) :-
    pilote_commun_fin(Fin),
    findall(c(Id, N, L, Txt, Ms), cas_63(Id, N, L, Txt, Ms), Cas),
    format(atom(T),
":- asserta(user:file_search_path(socle, ~q)).
:- use_module(socle(oedipamaas)).
:- dynamic libelles_lus:partie/7.
go :-
    oedipamaas:charger_base(~q),
    forall(member(F, [ressources, libelles_lus, definitions_index]), charger_f(~q, F)),
    use_module(socle(requetes_iconclass)),
    forall(member(c(Id, N, L, Txt, Ms), ~q),
           (   retractall(libelles_lus:partie(N, L, _, _, _, _, _)),
               assertz(libelles_lus:partie(N, L, 1, propre, Txt, [], [phrase(Ms)])),
               emet(Id, N, L) )).
~w", [Socle, Base, Base, Cas, Fin]).

% R5 hors de compiler/3 : les prédicats de lecture que la revue atteint sans passer par compiler/3, appelés sans la morphologie
% (charger_ressources : mode `sans`) puis avec elle (charger_base : mode `avec`). Résultat : r(Mode, Id, na, reussit(Sortie) | echec | exception(E)).
pilote_hors_compiler(Mode, Socle, Base, T) :-
    pilote_commun_fin(Fin),
    (   Mode == sans -> Charge = charger_ressources ; Charge = charger_base ),
    golden(c10_94B231_en, _, _, _, _, _, Su1, _),
    golden(ce32, _, _, _, _, _, Su2, _),
    format(atom(T),
":- asserta(user:file_search_path(socle, ~q)).
:- use_module(socle(oedipamaas)).
essai(S, Id, G, Out) :-
    (   catch(( call(G) -> R = reussit(Out) ; R = echec ), E, R = exception(E)) -> true ; R = echec ),
    \\+ \\+ ( numbervars(r(S, Id, na, R), 0, _), write_term(r(S, Id, na, R), [quoted(true), numbervars(true)]), write('.'), nl ).
go :-
    oedipamaas:~w(~q),
    forall(member(F, [ressources, libelles_lus, definitions_index]), charger_f(~q, F)),
    use_module(socle(requetes_iconclass)),
    fidelite:charger_registre_de_la_base(~q),
    S = ~w,
    essai(S, possessifs_94B231_en, fidelite:possessifs_non_lies('94B231', en, ~q, Ws1), Ws1),
    essai(S, possessifs_42B541_fr, fidelite:possessifs_non_lies('42B541', fr, ~q, Ws2), Ws2),
    essai(S, definition_11D3279_en, definitions:definition('11D3279', en, _), ok),
    essai(S, definition_41B2_en, definitions:definition('41B2', en, _), ok),
    essai(S, definition_42B541_fr, definitions:definition('42B541', fr, _), ok),
    essai(S, verbe, libelles_iconclass:verbe(mot(1, lying, lying, 'ADP', [], 0, case, 0, 2)), ok),
    essai(S, elements_en, sujets:elements_du_texte(\"man near horse\", en, libelle, _), ok),
    essai(S, elements_fr, sujets:elements_du_texte(\"homme près du cheval\", fr, libelle, _), ok),
    essai(S, voisins_sans_libelle, ( requetes_iconclass:compiler_avec_voisins('n_existe_pas', en, compilation(_, _, _, _, _, St1, Rs1, _)), Out1 = St1-Rs1 ), Out1),
    essai(S, compiler_sans_libelle, ( requetes_iconclass:compiler('n_existe_pas', en, compilation(_, _, _, _, _, St2, Rs2, _)), Out2 = St2-Rs2 ), Out2),
    essai(S, voisins_11D3279_en, ( requetes_iconclass:compiler_avec_voisins('11D3279', en, compilation(_, _, _, _, _, St3, Rs3, _)), Out3 = St3-Rs3 ), Out3),
    essai(S, compiler_11D3279_en, ( requetes_iconclass:compiler('11D3279', en, compilation(_, _, _, _, _, St4, Rs4, _)), Out4 = St4-Rs4 ), Out4).
~w", [Socle, Charge, Base, Base, Base, Mode, Su1, Su2, Fin]).

% les requêtes des cas synthétiques d'avant (le § 1 : la lecture des atomes ne change pas ; les termes sont ceux du code d'avant les corrections)
requete_63(c10s_tiers, requete('42B', et([type(v(e_1_1),man),type(v(e_1_3),horse),type(v(e_1_6),hat),relation(v(e_1_1),near,v(e_1_3)),relation(v(e_1_3),with,v(e_1_6))]))).
requete_63(c10s_possesseur, requete('42B', et([type(v(e_1_1),man),type(v(e_1_4),hat),type(v(e_1_6),horse),relation(v(e_1_1),with,v(e_1_4)),relation(v(e_1_1),near,v(e_1_6))]))).
requete_63(c10s_sans_possessif, requete('42B', et([type(v(e_1_1),man),type(v(e_1_3),horse),type(v(e_1_5),hat),relation(v(e_1_1),near,v(e_1_3)),relation(v(e_1_3),with,v(e_1_5))]))).
requete_63(r3s_sans_preposition_fr, requete('45B54', ou([type(v(e_1_1),soldat),type(v(e_1_5),officier)]))).
requete_63(r3s_sans_preposition_en, requete('45B54', ou([type(v(e_1_1),soldier),type(v(e_1_5),officer)]))).
requete_63(r3s_preposition_apres_la_barre_fr, requete('45B54', ou([type(v(e_1_1),soldat),type(v(e_1_6),officier)]))).

synth_63(Id, St, Rs, Su) :- resultat_pilote(surcharge_63, Id, _, _, ok(St, Rs, Su)).
synth_requete_inchangee(Id, Su) :- requete_63(Id, Q), meme_requete(Su, Q).

exception_morphologie_ailleurs(error(existence_error(ressource, morphologie), _)).

% sans la morphologie, le prédicat LÈVE l'exception du § 6.1 (forme existence_error(ressource, morphologie) ; le contexte n'est exigé que pour
% compiler/3) : ni un résultat (repli silencieux), ni un échec, ni une autre exception
leve_sans_morphologie(Id) :-
    resultat_pilote(hors_compiler_sans, sans, Id, na, R),
    (   R = exception(E), exception_morphologie_ailleurs(E) -> true
    ;   format(user_error, "R5 hors compiler/3 : ~w sans morphologie rend ~q au lieu de l'exception du § 6.1~n", [Id, R]), fail ).
% avec la morphologie : aucune exception (un échec peut être légitime pour un prédicat de test, pas une exception)
pas_d_exception_avec_morphologie(Id) :-
    resultat_pilote(hors_compiler_avec, avec, Id, na, R),
    (   R = exception(E) -> format(user_error, "R5 : ~w avec morphologie lève ~q~n", [Id, E]), fail ; true ).

:- begin_tests(apres_revue_63, [condition(base_disponible), setup(charger_la_base)]).
% --- C10 : le possédé n'est lié que par relation/role au POSSESSEUR ; meme (apposition) et lien à une tierce entité ne lient pas ---------
test(c10_94B231_en_apposition_meme_ne_lie_pas)       :- apres_ok(c10_94B231_en).
test(c10_94B231_fr_apposition_meme_ne_lie_pas)       :- apres_ok(c10_94B231_fr).
test(c10_71C1113_en_possede_lie_a_une_tierce_entite) :- apres_ok(c10_71C1113_en).
test(c10_71C1113_fr_possede_lie_a_une_tierce_entite) :- apres_ok(c10_71C1113_fr).
test(c10_12C13_OSIRIS_681_en_apposition)             :- apres_ok(c10_osiris_en).
test(c10_98B_NERO_52_en_tierce_entite_et_apposition) :- apres_ok(c10_nero_en).
test(c10_73F27221_en_possede_lie_a_une_tierce_entite) :- apres_ok(c10_73F27221_en).
test(c10_christopher_52_en_epaules_liees_au_christ_child) :- apres_ok(ce26b).
test(c10_christopher_52_fr_epaules_liees_a_l_enfant) :- apres_ok(c10_christopher_fr).
% la raison est celle du possessif du libellé, et la nouvelle raison s'ajoute (aucune raison d'avant ne disparaît : golden = [])
% --- contrôles négatifs : le possédé est lié par relation au possesseur ; la compilation reste compilee, mêmes requêtes ----------------
test(c10_controle_42B_en_possesseur_lie)             :- apres_ok(t6).
test(c10_controle_42B_fr_possesseur_lie)             :- apres_ok(t7).
test(c10_controle_48B26_en_artist_on_his_deathbed)   :- apres_ok(c10_c_48B26_en).
test(c10_controle_48B26_fr_l_artiste_sur_son_lit)    :- apres_ok(c10_c_48B26_fr).
test(c10_controle_73F21262_en_Tabitha_on_her_deathbed) :- apres_ok(c10_c_73F21262_en).
test(c10_controle_71W5_fr_Job_sur_son_fumier)        :- apres_ok(c10_c_71W5_fr).
test(c10_controle_73A61_en_Mary_on_her_way)          :- apres_ok(c10_c_73A61_en).
test(c10_controle_48C512_fr_peintre_dans_ses_loisirs) :- apres_ok(c10_c_48C512_fr).
test(c10_controle_92C35211_en_Diana_with_her_nymphs) :- apres_ok(c10_c_92C35211_en).
test(c10_controle_11H_JEROME_362_fr_dans_son_cabinet) :- apres_ok(c10_c_11H_JEROME_fr).
% les cas à possesseur non lié d'avant (§ 6.1) restent partiels
test(c10_ce32_42B541_fr_role_patient_ne_lie_pas)     :- apres_ok(ce32).
test(c10_ce32b_11H_BERNARD_41_fr_possesseur_sans_variable) :- apres_ok(ce32b).
% --- R3 sur les segments bruts (45B54 fr « réunion de soldats et/ou d'officiers ») ---------------------------------------------------
test(r3_45B54_fr_segment_brut_a_preposition_apres_la_barre) :- apres_ok(r3_45B54_fr).
test(r3_45B54_en_jumeau_deja_partiel)                :- apres_ok(r3_45B54_en).
% --- C11 : subdivision qui nomme un groupe par coordination de noms ---------------------------------------------------------------------
test(c11_11H_JOHN_PAUL_en)                           :- apres_ok(c11_john_paul_en).
test(c11_11H_JOHN_PAUL_fr)                           :- apres_ok(c11_john_paul_fr).
test(c11_11H_CRISPIN_CRISPINIAN_en)                  :- apres_ok(c11_crispin_en).
test(c11_11H_CRISPIN_CRISPINIAN_fr)                  :- apres_ok(c11_crispin_fr).
test(c11_derive_11H_COSMAS_DAMIAN_en)                :- apres_ok(c11_cosmas_en).
test(c11_derive_11H_CYRICUS_JULITTA_en)              :- apres_ok(c11_cyricus_en).
test(c11_derive_11H_GERVASE_PROTASE_fr)              :- apres_ok(c11_gervase_fr).
% contrôles : « AND » n'est qu'un morceau de nom (ANDREW, AMAND, ORLANDO), une clé sans coordination ; les contrôles d'avant (SERVATIUS, SATAN) restent
test(c11_controle_11H_ANDREW_en_sans_coordination)   :- apres_ok(c11_c_andrew_en).
test(c11_controle_11H_ANDREW_fr_sans_coordination)   :- apres_ok(c11_c_andrew_fr).
test(c11_controle_11H_AMAND_fr_sans_coordination)    :- apres_ok(c11_c_amand_fr).
test(c11_controle_82A_ORLANDO_fr_sans_coordination)  :- apres_ok(c11_c_orlando_fr).
test(c11_controle_11H_SERVATIUS_fr_plusieurs_cles)   :- apres_ok(t8).
test(c11_controle_11K_SATAN_en_une_cle)              :- apres_ok(t8b).
:- end_tests(apres_revue_63).

% --- cas synthétiques (surcharge du libellé lu d'une notation de classe réelle) : C10 et R3 -----------------------------------------
:- begin_tests(apres_revue_63_synthetique, [condition(base_disponible), setup(charger_la_base)]).
% C10 : le chapeau n'est lié qu'à une tierce entité (le cheval), le possesseur est « man » : partielle, possessif_non_lie(his), requête inchangée
test(c10_synth_possede_lie_a_une_tierce_entite_est_partielle) :-
    synth_63(c10s_tiers, St, Rs, Su),
    St == partielle, member(possessif_non_lie(M), Rs), downcase_atom(M, his),
    synth_requete_inchangee(c10s_tiers, Su).
% (négatif) le chapeau est lié par relation à « man », le possesseur : compilee, aucune raison, même requête
test(c10_synth_possede_lie_au_possesseur_reste_compilee) :-
    synth_63(c10s_possesseur, St, Rs, Su),
    St == compilee, Rs == [], synth_requete_inchangee(c10s_possesseur, Su).
% (cas limite) la même phrase sans possessif : le contrôle de la construction
test(c10_synth_sans_possessif_reste_compilee) :-
    synth_63(c10s_sans_possessif, St, Rs, Su),
    St == compilee, Rs == [], synth_requete_inchangee(c10s_sans_possessif, Su).
% R3 : une jointure « / » sans préposition en tête d'aucun segment brut reste compilee, la même requête (négatif, fr et en)
test(r3_synth_barre_sans_preposition_reste_compilee_fr) :-
    synth_63(r3s_sans_preposition_fr, St, Rs, Su),
    St == compilee, Rs == [], synth_requete_inchangee(r3s_sans_preposition_fr, Su).
test(r3_synth_barre_sans_preposition_reste_compilee_en) :-
    synth_63(r3s_sans_preposition_en, St, Rs, Su),
    St == compilee, Rs == [], synth_requete_inchangee(r3s_sans_preposition_en, Su).
% R3 : un segment brut qui suit le « / » commence par une préposition (« d' ») : partielle, coordination_non_resolue, requête inchangée
test(r3_synth_preposition_en_tete_du_segment_brut_apres_la_barre) :-
    synth_63(r3s_preposition_apres_la_barre_fr, St, Rs, Su),
    St == partielle, member(coordination_non_resolue(Ts), Rs), is_list(Ts), length(Ts, K), K >= 2,
    synth_requete_inchangee(r3s_preposition_apres_la_barre_fr, Su).
:- end_tests(apres_revue_63_synthetique).

% --- R5 hors de compiler/3 : definitions.pl, sujets.pl, libelles_iconclass.pl, fidelite.pl ---------------------------------------------
:- begin_tests(r5_hors_compiler, [condition(base_disponible)]).
% sans morphologie : l'exception du § 6.1, pas de résultat (la revue : fidelite:possessifs_non_lies/4 rendait un résultat avec des lemmes de repli)
test(r5_sans_morphologie_possessifs_non_lies_94B231_en_leve) :- leve_sans_morphologie(possessifs_94B231_en).
test(r5_sans_morphologie_possessifs_non_lies_42B541_fr_leve) :- leve_sans_morphologie(possessifs_42B541_fr).
test(r5_sans_morphologie_definition_11D3279_en_leve)  :- leve_sans_morphologie(definition_11D3279_en).
test(r5_sans_morphologie_definition_41B2_en_leve)     :- leve_sans_morphologie(definition_41B2_en).
test(r5_sans_morphologie_verbe_leve)                  :- leve_sans_morphologie(verbe).
% Les lectures FRANÇAISES (definition/3 de 42B541 fr, elements_du_texte/4 en fr) ne passent par aucun prédicat du module morphologie (mesuré en
% enveloppant les prédicats de morphologie.pl avec la base chargée : aucun appel) : l'exception ne leur est pas due, elles n'ont pas de test « lève ».
% Les lectures anglaises appellent lemme_de/3, lemmes/3, regle/3 (definitions, fidelite) et tous_lemmes/2 (sujets) : elles doivent lever.
test(r5_sans_morphologie_elements_du_texte_en_leve)   :- leve_sans_morphologie(elements_en).
% compiler_avec_voisins/3 : la même garde que compiler/3, y compris pour une notation sans libellé (aucun cas silencieux)
test(r5_sans_morphologie_compiler_avec_voisins_notation_sans_libelle_leve) :- leve_sans_morphologie(voisins_sans_libelle).
test(r5_sans_morphologie_compiler_avec_voisins_11D3279_en_leve)            :- leve_sans_morphologie(voisins_11D3279_en).
test(r5_sans_morphologie_compiler_notation_sans_libelle_leve)             :- leve_sans_morphologie(compiler_sans_libelle).
% (négatif) avec la morphologie : aucune exception ; les prédicats rendent un résultat
test(r5_avec_morphologie_possessifs_non_lies_94B231_en_son_possessif) :-
    pas_d_exception_avec_morphologie(possessifs_94B231_en),
    resultat_pilote(hors_compiler_avec, avec, possessifs_94B231_en, na, reussit(Ws)),
    member(W, Ws), atom(W), downcase_atom(W, his), !.
test(r5_avec_morphologie_possessifs_non_lies_42B541_fr_son_possessif) :-
    pas_d_exception_avec_morphologie(possessifs_42B541_fr),
    resultat_pilote(hors_compiler_avec, avec, possessifs_42B541_fr, na, reussit(Ws)),
    member(W, Ws), atom(W), downcase_atom(W, son), !.
test(r5_avec_morphologie_definition_11D3279_en_sans_exception) :- pas_d_exception_avec_morphologie(definition_11D3279_en).
test(r5_avec_morphologie_definition_41B2_en_sans_exception)    :- pas_d_exception_avec_morphologie(definition_41B2_en).
test(r5_avec_morphologie_definition_42B541_fr_sans_exception)  :- pas_d_exception_avec_morphologie(definition_42B541_fr).
test(r5_avec_morphologie_verbe_sans_exception)                 :- pas_d_exception_avec_morphologie(verbe).
test(r5_avec_morphologie_elements_du_texte_en_sans_exception)  :- pas_d_exception_avec_morphologie(elements_en).
test(r5_avec_morphologie_elements_du_texte_fr_sans_exception)  :- pas_d_exception_avec_morphologie(elements_fr).
% compiler_avec_voisins/3 sur une notation sans libellé : ne rate jamais en silence, même statut que compiler/3
test(r5_avec_voisins_notation_sans_libelle_meme_statut_que_compiler) :-
    resultat_pilote(hors_compiler_avec, avec, compiler_sans_libelle, na, reussit(St-_)),
    (   resultat_pilote(hors_compiler_avec, avec, voisins_sans_libelle, na, R) -> true ; R = absent ),
    (   R = reussit(St1-_), St1 == St -> true
    ;   format(user_error, "compiler_avec_voisins/3 d'une notation sans libellé : ~q, compiler/3 : statut ~w~n", [R, St]), fail ).
% (cas limite) pour une notation avec libellé, compiler_avec_voisins/3 ne contredit pas compiler/3 par une exception ou un échec
test(r5_avec_voisins_11D3279_en_rend_une_compilation) :-
    resultat_pilote(hors_compiler_avec, avec, voisins_11D3279_en, na, R),
    (   R = reussit(_-_) -> true ; format(user_error, "compiler_avec_voisins('11D3279', en) : ~q~n", [R]), fail ).
:- end_tests(r5_hors_compiler).

:- use_module(library(assoc)).

% ================================================================================================================================
% § 6.2 : C8 ET C9 MONOTONES (la comparaison se fait dès que les deux notations ont une suffisante, quel que soit leur statut)
%   C9 : la même notation dans les deux langues, chacune avec une suffisante (`compilee` ou `partielle`) ; si les suffisantes
%        divergent (union / conjonction ; une relation d'un seul côté ; le nombre de variables), CHAQUE côté reçoit
%        divergence_des_langues : une `compilee` devient `partielle`, une `partielle` reçoit la raison en plus.
%   C8 : deux sœurs (même parent, même langue) avec chacune une suffisante, suffisantes identiques (§ 2), libellés non synonymes :
%        toutes deux reçoivent collision_de_soeurs(N2) (N2 : l'autre sœur).
%   Une ligne `non_prise_en_charge` ou `invalide` n'a pas de suffisante : elle n'entre pas dans la comparaison.
%   Aucune requête ne change. Ces tests passent par requetes_iconclass:compiler_avec_voisins/3 (compiler/3 n'applique que C1 à C7).
%   Les cas viennent de l'index d'avant (resultats/r1_c13/index_avant_C1_C9.pl, mesure du chantier) : suffisantes et statuts de
%   compiler/3 en prémisse de chaque test ; les cas du § 7 (devenues_compilee.tsv) sont écrits ci-dessous.
% ================================================================================================================================

autre_langue(en, fr).
autre_langue(fr, en).

avec_voisins(N, L, C) :- requetes_iconclass:compiler_avec_voisins(N, L, C).

suffisante_de_compiler(N, L, St, Su, Rs) :- compilation_de(N, L, compilation(_, _, _, Su, _, St, Rs, _)).

raisons_conservees(Rs0, Rs) :- forall(member(R0, Rs0), ( member(R, Rs), R =@= R0 )).

% C9 positif : N est `compilee` en L (compiler/3) ; sa jumelle est `partielle` avec une suffisante qui diverge de la sienne.
% Après C9 monotone : les deux côtés sont `partielle`, chacun avec divergence_des_langues ; requêtes inchangées, raisons conservées.
c9_monotone(N, L) :-
    autre_langue(L, L2),
    suffisante_de_compiler(N, L, St, Su, Rs), suffisante_de_compiler(N, L2, St2, Su2, Rs2),
    (   St == compilee, St2 == partielle, Su = requete(_, _), Su2 = requete(_, _) -> true
    ;   format(user_error, "prémisse : ~w : ~w ~w, ~w ~w (attendu compilee / partielle avec suffisantes)~n", [N, L, St, L2, St2]), fail ),
    avec_voisins(N, L, compilation(_, _, _, SuA, _, StA, RsA, _)),
    avec_voisins(N, L2, compilation(_, _, _, SuB, _, StB, RsB, _)),
    (   StA == partielle, StB == partielle, memberchk(divergence_des_langues, RsA), memberchk(divergence_des_langues, RsB) -> true
    ;   format(user_error, "C9 monotone : ~w : ~w ~w ~q ; ~w ~w ~q~n", [N, L, StA, RsA, L2, StB, RsB]), fail ),
    (   SuA =@= Su, SuB =@= Su2, raisons_conservees(Rs, RsA), raisons_conservees(Rs2, RsB) -> true
    ;   format(user_error, "C9 monotone : ~w : une requête ou une raison change~n", [N]), fail ).

% C9, contrôle négatif : la jumelle est `partielle` mais ses suffisantes ne divergent pas : aucune raison, la compilee reste compilee
c9_sans_divergence(N, L) :-
    autre_langue(L, L2),
    suffisante_de_compiler(N, L, St, Su, Rs), suffisante_de_compiler(N, L2, St2, Su2, Rs2),
    (   St == compilee, St2 == partielle, Su = requete(_, _), Su2 = requete(_, _) -> true
    ;   format(user_error, "prémisse : ~w : ~w ~w, ~w ~w~n", [N, L, St, L2, St2]), fail ),
    avec_voisins(N, L, compilation(_, _, _, SuA, _, StA, RsA, _)),
    avec_voisins(N, L2, compilation(_, _, _, SuB, _, StB, RsB, _)),
    (   StA == compilee, RsA =@= Rs, StB == partielle, RsB =@= Rs2, SuA =@= Su, SuB =@= Su2 -> true
    ;   format(user_error, "C9 sans divergence : ~w : ~w ~w ~q ; ~w ~w ~q~n", [N, L, StA, RsA, L2, StB, RsB]), fail ).

% C9 : la jumelle est `non_prise_en_charge` ou `invalide` : pas de suffisante, pas de comparaison
c9_jumelle_sans_suffisante(N, L, StJumelle) :-
    autre_langue(L, L2),
    suffisante_de_compiler(N, L, St, Su, Rs), suffisante_de_compiler(N, L2, St2, _, Rs2),
    (   St == compilee, St2 == StJumelle, Su = requete(_, _) -> true
    ;   format(user_error, "prémisse : ~w : ~w ~w, ~w ~w (attendu compilee / ~w)~n", [N, L, St, L2, St2, StJumelle]), fail ),
    avec_voisins(N, L, compilation(_, _, _, SuA, _, StA, RsA, _)),
    avec_voisins(N, L2, compilation(_, _, _, _, _, StB, RsB, _)),
    (   StA == compilee, RsA =@= Rs, SuA =@= Su, StB == StJumelle, RsB =@= Rs2 -> true
    ;   format(user_error, "C9 jumelle sans suffisante : ~w : ~w ~w ~q ; ~w ~w ~q~n", [N, L, StA, RsA, L2, StB, RsB]), fail ),
    \+ memberchk(divergence_des_langues, RsA), \+ memberchk(divergence_des_langues, RsB).

% C9, jumelle sans suffisante, quand la ligne reçoit une raison du lot 2 (SPEC_LOT2_DETECTEURS.md § 7, P-4) : 11H(MARK)51 fr (« guérison miraculeuse du cordonnier
% Anianus par St Marc… ») a meme(St Marc, cordonnier) : perte démontrée, retenue à bon droit par C16 (genitif_lu_comme_identite). La prémisse « compilee » du test
% tombe par la spécification du lot 2, non par une sortie du moteur : elle devient « partielle avec cette seule raison de plus ». La propriété C9 reste entière :
% la jumelle n'est pas comparée, les raisons de part et d'autre sont celles de compiler/3 (hors cette raison) et il n'y a pas de divergence_des_langues.
c9_jumelle_sans_suffisante_avec_raison_lot2(N, L, StJumelle, Nom, Ar) :-
    autre_langue(L, L2),
    suffisante_de_compiler(N, L, St, Su, Rs), suffisante_de_compiler(N, L2, St2, _, Rs2),
    (   St == compilee, St2 == StJumelle, Su = requete(_, _) -> true               % la prémisse de compiler/3, inchangée
    ;   format(user_error, "prémisse : ~w : ~w ~w, ~w ~w (attendu compilee / ~w)~n", [N, L, St, L2, St2, StJumelle]), fail ),
    avec_voisins(N, L, compilation(_, _, _, SuA, _, StA, RsA, _)),
    avec_voisins(N, L2, compilation(_, _, _, _, _, StB, RsB, _)),
    findall(R, ( member(R, RsA), functor(R, Nom, Ar) ), [_]),                      % exactement une raison du lot 2 nommée
    exclude(raison_de_nom(Nom, Ar), RsA, RsA1),                                     % lot 3 : but nommé (et non un lambda yall : ses variables Nom, Ar y sont locales, il retirait toute raison de même arité)
    % lot 3 : (SPEC_LOT3_DETECTEURS.md §§ 1 à 4) la ligne reçoit aussi les raisons C20/C21 relation_generalisee(Prep, lieu|instrument) : « avec » / « with » (11H(MARK)51
    % fr : « guérison … par St Marc avec … », jumelle en : with) est une préposition de lieu ou d'instrument que la requête perd. Comme pour la raison du lot 2, la
    % prémisse « seules les raisons de compiler/3 » tombe par la spécification du lot 3, non par une sortie du moteur : on retire ces raisons AVEC leur contrôle de
    % forme (relation_generalisee(Prep, lieu|instrument), Prep atome ; au moins une, sur la ligne cible) et on compare le reste, comme avant, à celles de compiler/3.
    % Rien n'est relâché : la comparaison RsA0 =@= Rs et RsB0 =@= Rs2 reste une égalité (les raisons du lot 1, du lot 2 et de C1 à C9 sont donc toutes conservées, sans
    % raison étrangère) et la jumelle reste sans divergence_des_langues. Les raisons du lot 3 sont des ajouts de raison, elles ne changent ni le statut ni la requête.
    raisons_lot3_et_reste(RsA1, L3A, RsA0),
    raisons_lot3_et_reste(RsB, _L3B, RsB0),
    L3A \== [],                                                                     % lot 3 : la raison du lot 3 est bien là sur la ligne cible (la prémisse du cas)
    (   StA == partielle, RsA0 =@= Rs, SuA =@= Su, StB == StJumelle, RsB0 =@= Rs2 -> true
    ;   format(user_error, "C9 jumelle sans suffisante (lot 2, lot 3) : ~w : ~w ~w ~q ; ~w ~w ~q~n", [N, L, StA, RsA, L2, StB, RsB]), fail ),
    \+ memberchk(divergence_des_langues, RsA), \+ memberchk(divergence_des_langues, RsB).

% lot 3 : la raison R a ce nom et cette arité
raison_de_nom(Nom, Ar, R) :- functor(R, Nom, Ar).

% lot 3 : sépare les raisons C20/C21 (relation_generalisee(Prep, lieu|instrument), Prep atome) du reste, dans l'ordre ; échoue sur une raison relation_generalisee/2 mal formée
raisons_lot3_et_reste(Rs, Lot3, Reste) :- raisons_lot3_et_reste_(Rs, Lot3, Reste).
raisons_lot3_et_reste_([], [], []).
raisons_lot3_et_reste_([R|Rs], Lot3, Reste) :-
    (   R = relation_generalisee(Prep, Role)
    ->  atom(Prep), memberchk(Role, [lieu, instrument]), Lot3 = [R|Lot3T], Reste = ReT
    ;   Lot3 = Lot3T, Reste = [R|ReT]
    ),
    raisons_lot3_et_reste_(Rs, Lot3T, ReT).

% C8 positif : N1 `compilee`, N2 `partielle`, sœurs (même langue), suffisantes identiques, libellés non synonymes
c8_monotone(N1, N2, L) :-
    suffisante_de_compiler(N1, L, St1, requete(_, F1), Rs1), suffisante_de_compiler(N2, L, St2, requete(_, F2), Rs2),
    (   St1 == compilee, St2 == partielle, meme_requete(F1, F2) -> true
    ;   format(user_error, "prémisse : ~w ~w, ~w ~w (~w)~n", [N1, St1, N2, St2, L]), fail ),
    avec_voisins(N1, L, compilation(_, _, _, SuA, _, StA, RsA, _)),
    avec_voisins(N2, L, compilation(_, _, _, SuB, _, StB, RsB, _)),
    (   StA == partielle, StB == partielle, memberchk(collision_de_soeurs(N2), RsA), memberchk(collision_de_soeurs(N1), RsB) -> true
    ;   format(user_error, "C8 monotone : ~w ~w ~q ; ~w ~w ~q~n", [N1, StA, RsA, N2, StB, RsB]), fail ),
    suffisante_de_compiler(N1, L, _, Su1, _), suffisante_de_compiler(N2, L, _, Su2, _),
    (   SuA =@= Su1, SuB =@= Su2, raisons_conservees(Rs1, RsA), raisons_conservees(Rs2, RsB) -> true
    ;   format(user_error, "C8 monotone : ~w, ~w : une requête ou une raison change~n", [N1, N2]), fail ).

% C8, contrôle négatif : aucune collision avec les sœurs données (libellés synonymes, ou suffisantes différentes) ; requête inchangée
c8_sans_collision(N, L, Soeurs) :-
    suffisante_de_compiler(N, L, _, Su, _),
    avec_voisins(N, L, compilation(_, _, _, SuA, _, _, RsA, _)),
    (   SuA =@= Su, \+ ( member(S, Soeurs), memberchk(collision_de_soeurs(S), RsA) ) -> true
    ;   format(user_error, "C8 sans collision : ~w ~q~n", [N, RsA]), fail ).
% § 7 : les 19 lignes `partielle` (divergence_des_langues seule) de l'index d'avant, devenues `compilee` après R1 à C13 sans C9
% monotone ; resultats/r1_c13/devenues_compilee.tsv. Après § 6.2 elles redeviennent `partielle` avec divergence_des_langues
devenue_compilee('11Q71423', en).  devenue_compilee('12A442', fr).  devenue_compilee('31A2621', fr).  devenue_compilee('31A4154', en).
devenue_compilee('31A4624', en).  devenue_compilee('42G', en).      devenue_compilee('48A251', en).  devenue_compilee('48C7523', fr).
devenue_compilee('48C7524', fr).  devenue_compilee('48C7525', fr).  devenue_compilee('49B412', fr).  devenue_compilee('49E224', en).
devenue_compilee('49G52', en).    devenue_compilee('71Q231', fr).   devenue_compilee('71W53', fr).   devenue_compilee('73F21463', en).
devenue_compilee('73G', fr).      devenue_compilee('94I52', fr).    devenue_compilee('98B(MILON)51', fr).

devenue_compilee_redevient_partielle(N, L) :-
    autre_langue(L, L2),
    avec_voisins(N, L, compilation(_, _, _, SuA, _, StA, RsA, _)),
    suffisante_de_compiler(N, L, _, Su, _),
    (   StA == partielle, memberchk(divergence_des_langues, RsA), SuA =@= Su -> true
    ;   format(user_error, "§ 6.2 : ~w (~w) : ~w ~q (attendu partielle avec divergence_des_langues)~n", [N, L, StA, RsA]), fail ),
    avec_voisins(N, L2, compilation(_, _, _, _, _, StB, RsB, _)),
    (   StB == partielle, memberchk(divergence_des_langues, RsB) -> true
    ;   format(user_error, "§ 6.2 : la jumelle de ~w (~w) : ~w ~q (attendu partielle avec divergence_des_langues)~n", [N, L2, StB, RsB]), fail ).

:- begin_tests(c8_c9_monotones, [condition(base_disponible), setup(charger_la_base)]).
% C9 : une compilee, une jumelle partielle à suffisante divergente : les deux côtés partielles avec divergence_des_langues
test(c9_union_contre_conjonction_11L312_en)        :- c9_monotone('11L312', en).       % en : et ; fr : ou
test(c9_union_contre_conjonction_11Q71427_fr)      :- c9_monotone('11Q71427', fr).     % fr : et ; en : ou (l'autre sens)
test(c9_relation_d_un_seul_cote_11D3253_en)        :- c9_monotone('11D3253', en).      % en : relation(in) ; fr : aucune
test(c9_nombre_de_variables_11P3152_en)            :- c9_monotone('11P3152', en).      % en : deux variables ; fr : une
test(c9_nombre_de_variables_11D26_fr)              :- c9_monotone('11D26', fr).
% C9 contrôle négatif : la jumelle est partielle, les suffisantes ne divergent pas : rien ne change
test(c9_equivalentes_11Q11_en_reste_compilee)      :- c9_sans_divergence('11Q11', en).
test(c9_equivalentes_11D123_LORRAINE_CROSS_en)     :- c9_sans_divergence('11D123(LORRAINE CROSS)', en).
test(c9_equivalentes_12A91_fr_reste_compilee)      :- c9_sans_divergence('12A91', fr).
% C9 : la jumelle est invalide ou non_prise_en_charge : aucune comparaison
test(c9_jumelle_invalide_11N12_en)                 :- c9_jumelle_sans_suffisante('11N12', en, invalide).
test(c9_jumelle_invalide_11P3112_fr)               :- c9_jumelle_sans_suffisante('11P3112', fr, invalide).
test(c9_jumelle_non_prise_en_charge_11H_MARK_51_fr) :- c9_jumelle_sans_suffisante_avec_raison_lot2('11H(MARK)51', fr, non_prise_en_charge, genitif_lu_comme_identite, 2).   % P-4
% C8 : deux sœurs, une compilee et une partielle, suffisantes identiques, libellés non synonymes : collision_de_soeurs des deux côtés
test(c8_soeurs_compilee_et_partielle_41A711_41A713_fr) :- c8_monotone('41A711', '41A713', fr).
test(c8_soeurs_compilee_et_partielle_41C71_41C73_fr)   :- c8_monotone('41C71', '41C73', fr).
% C8 contrôles négatifs : suffisantes différentes (pas de contrôle de libellés synonymes sur donnée réelle : voir le rapport)
test(c8_suffisantes_differentes_71Z1_en)           :- c8_sans_collision('71Z1', en, ['71Z3', '71Z4', '71Z5', '71Z6']).   % « first » contre second, third, fourth
test(c8_suffisantes_differentes_41A712_fr)         :- c8_sans_collision('41A712', fr, ['41A711', '41A713']).
% § 6.2 : les 19 lignes du § 7 redeviennent partielle (divergence_des_langues), la jumelle aussi
test(s7_devenues_compilee_redeviennent_partielle) :-
    findall(N-L, ( devenue_compilee(N, L), \+ devenue_compilee_redevient_partielle(N, L) ), Mauvais),
    (   Mauvais == [] -> true ; format(user_error, "§ 7 : ~d lignes ne redeviennent pas partielle : ~q~n", [Mauvais]), fail ).
:- end_tests(c8_c9_monotones).

% ================================================================================================================================
% Propriété sur l'index (critère d'acceptation du § 6.2) : aucune transition vers `compilee` entre l'index d'avant C1 à C9 et un
% index « après » ; les lignes `compilee` restées `compilee` ont la même requête (suffisante et nécessaire).
% L'index « après » : le fichier de la variable d'environnement OEDIPAMAAS_INDEX_APRES (requetes_index.pl d'une copie de la base,
% compiler_tout.pl). L'index d'avant : la mesure du chantier (OEDIPAMAAS_INDEX_AVANT, défaut ci-dessous). Sans la variable, le groupe est
% SAUTÉ avec un message sur la sortie d'erreur ; avec la variable et un fichier absent ou illisible, il ÉCHOUE (jamais en silence).
% ================================================================================================================================

index_avant_defaut('/home/user/donnees/etudes/compilation_A_1412/resultats/r1_c13/index_avant_C1_C9.pl').

index_avant_chemin(P) :- ( getenv('OEDIPAMAAS_INDEX_AVANT', P) -> true ; index_avant_defaut(P) ).

index_apres_disponible :-
    (   getenv('OEDIPAMAAS_INDEX_APRES', _) -> true
    ;   format(user_error, "SAUTÉ (groupe index_monotone) : la variable OEDIPAMAAS_INDEX_APRES (chemin d'un requetes_index.pl « après ») n'est pas définie~n", []),
        fail
    ).

% le message est écrit dès le chargement (plunit ne montre pas la sortie d'une condition) : le groupe n'est jamais sauté en silence
:- (   getenv('OEDIPAMAAS_INDEX_APRES', _) -> true
   ;   format(user_error, "SAUTÉ (groupe index_monotone) : la variable OEDIPAMAAS_INDEX_APRES (chemin d'un requetes_index.pl « après ») n'est pas définie~n", [])
   ).

lire_index_en_assoc(Fichier, Assoc) :-
    (   exists_file(Fichier) -> true ; throw(error(existence_error(file, Fichier), _)) ),
    setup_call_cleanup(open(Fichier, read, In, [encoding(utf8)]), lire_lignes_assoc(In, t, Assoc), close(In)).
lire_lignes_assoc(In, A0, A) :-
    read_term(In, T, []),
    (   T == end_of_file -> A = A0
    ;   T = requete_compilee(N, L, _, Su, Ne, St, _, _)
    ->  put_assoc(N-L, A0, l(St, Su, Ne), A1), lire_lignes_assoc(In, A1, A)
    ;   lire_lignes_assoc(In, A0, A)
    ).

transitions_interdites(Avant, Apres, Violations) :-
    assoc_to_list(Avant, Ls),
    findall(K-V, ( member(K-l(S0, Su0, Ne0), Ls), get_assoc(K, Apres, l(S1, Su1, Ne1)),
                   (   S1 == compilee, S0 \== compilee -> V = vers_compilee(S0)
                   ;   S0 == compilee, S1 == compilee, ( Su0 \=@= Su1 ; Ne0 \=@= Ne1 ) -> V = requete_changee
                   ) ), Violations).

:- begin_tests(index_monotone, [condition(index_apres_disponible)]).
test(aucune_transition_vers_compilee_et_requetes_inchangees) :-
    index_avant_chemin(PA), getenv('OEDIPAMAAS_INDEX_APRES', PB),
    lire_index_en_assoc(PA, Avant), lire_index_en_assoc(PB, Apres),
    assoc_to_keys(Avant, KA), length(KA, NA), assoc_to_keys(Apres, KB), length(KB, NB),
    format(user_error, "index_monotone : ~d lignes avant, ~d lignes après~n", [NA, NB]),
    NA > 0, NB > 0,
    transitions_interdites(Avant, Apres, Vs),
    (   Vs == [] -> true
    ;   length(Vs, K), ( K > 10 -> length(Pre, 10), append(Pre, _, Vs) ; Pre = Vs ),
        format(user_error, "index_monotone : ~d violations, les premières : ~q~n", [K, Pre]), fail ).
:- end_tests(index_monotone).
