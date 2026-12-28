/*  L'adaptateur Iconclass du typage des mots des libellés (docs/ETAPE2_SENS_LIBELLES.md, § 6.1, § 9 point 5) : il donne au
    module générique (contraintes.pl, appariement.pl) les points, les identifications et les contraintes, avec leurs prémisses.
    Première ressource, sans l'étape 1 : les notations à clé entre parenthèses dont l'en-tête anglais est hérité
    (« <libellé de P> : clé », P la notation avant la parenthèse : P_pref), et la forme « X : Y » (P_cls) quand elle est
    lisible sans l'étape 1. Ni le compilateur des requêtes ni les fichiers de l'étape 1 ne sont lus en écriture.

    Rectificatif § 4.7 (il l'emporte) :
    - les paires de sortes n'excluent plus : les contraintes de classement (C-cls, C-sœurs) sont construites mais ne sont posées
      au filtrage que si un axiome de disjonction est déclaré (aucun) ; ce qu'elles retireraient, les indices comptés comme des
      axiomes, est un diagnostic du rapport ;
    - C-trad : chaque identité cite les faits sens(Langue, Mot, Synset) qui créent l'arête (tous les synsets communs), avec leur
      statut : le fondement de K s'il est attestee (WordNet), sinon atteste(Regle, Temoins) si le fichier d'attestation donne
      l'assertion pour validee_independamment, sinon hypothese(lien_non_atteste, Source, []) ;
    - les occurrences d'un libellé sont celles de TOUTES ses parties (« ~ », « - XX - », attributs) et des textes de ses
      parenthèses, analysés par UDPipe 1 (catégories et lemmes seulement ; libelles_lus ne les analyse pas) ; ancres :
      p_S_I (partie 1, inchangées), rR_S_I (partie R), mR_K_S_I (la K-ième marque de la partie R) ;
    - P_pref : la forme stricte seulement (libellé du parent recopié, « : », la clé) ;
    - la suspension vaut pour le point et pour tout point que C-trad lui identifie dans l'autre langue.

    Arbitrages de la deuxième série (§ 4.7), pour ce qui reste après le § 4.8 :
    - le graphe d'appariement a pour sommets les points et tous les autres mots pleins du libellé (NOUN, PROPN, VERB, ADJ,
      NUM, hors « other » / « autre »). Un sommet qui n'est pas un point concurrence les arêtes et ne porte aucune contrainte.
      Ses catégories : NOUN et PROPN n, VERB v et a, ADJ a, NUM n et a. Une arête n'est retenue que si elle est vitale dans le
      graphe des points et dans le graphe complet (« il n'en ajoute aucune ») ;
    - une clé à plusieurs parties (« ~ ») ou à parenthèse, dans une langue : la notation sort de la population ;
    - plusieurs libellés d'une notation dans une langue : tous sont lus ; P_pref ne vaut que si chacun a la forme stricte ;
      une arête n'est retenue que si elle est vitale pour chacun, et dans leur réunion ;
    - plusieurs libellés dont les clés diffèrent : aucun point de clé dans cette langue ; les clés restent des sommets ;
    - le mot d'un second libellé n'est pas un point, sans dépendre de l'ordre des libellés ;
    - un fichier d'attestation sans assertion validée, même vide, est lu : tous les liens restent des hypothèses ;
    - une suspension par référent est consignée aussi quand la langue du partenaire ne pose pas la contrainte.

    Principe de robustesse (§ 4.8, il l'emporte sur les arbitrages de sommets du § 4.7 : arête de graphie, mot retenu, casse,
    composés). L'adaptateur ne fait que donner les variantes de chaque point et de chaque mot plein (voir « les variantes
    admissibles » ci-dessous) ; le module générique (lectures.pl) énumère les lectures, apparie et filtre dans chacune, et
    compose : un retrait tient pour toutes les lectures, le domaine restant est leur union. Une notation de plus de B
    lectures n'est pas lue. Un composé ne couvre que des jetons contigus (numéros qui se suivent dans une phrase).

    § 4.8, « Variantes admissibles, précisées » : une variante (mot × casse) sans aucun sens dans K ne compte pas dès qu'une
    autre en a ; toute suite contiguë de jetons dont une jonction est un lemme de K, de n'importe quelle catégorie, est un
    découpage possible (composes.pl), en plus de la lecture en jetons séparés.

    Rectificatif § 4.6 :
    - une coordination (« and », « et », « & ») n'importe où dans le libellé de la notation : abstention de C-cls et de C-sœurs ;
    - suspension par changement d'état : la contrainte d'une notation n'est pas posée, dans une langue, quand son libellé ou un
      libellé ancêtre (arbre:ancetre/2) de cette langue porte un verbe (étiquette VERB de l'analyse) dont un sens de K est classé
      verb.change (WordNet ; en français, les sens de WOLF). La suspension est consignée (suspension/3). Un verbe sans sens dans K
      ne suspend rien et est nommé au rapport. Les verbes des textes entre parenthèses comptent (§ 4.7).

    Les analyses d'UDPipe et les libellés lus sont des entrées ; les variantes sont calculées d'après eux.

    Ce que l'adaptateur suppose chargé : iconclass et wordnet (la base), ressources (WOLF), libelles_lus (les analyses),
    definitions_index (les têtes des définitions actuelles), la morphologie de WordNet, adaptateur_historique (K, lu par
    k_sans_casse, indexé sur les bases chargées), la table des sortes (k_sortes). UDPipe 1 (socle/udpipe.pl) quand un libellé
    employé a des parenthèses.

    Choix, tous abstentifs (une abstention n'exclut rien), comptés au rapport :
    - population : ni les clés « (+…) » ni les gabarits « (...) » ; ni les gabarits de personnes ni les types individu et récit
      (leurs clés sont des noms propres, points d'identité, § 4.5) ; la clé doit être le texte après « X : » et correspondre au nom
      de la notation ; une clé dont chaque mot a une majuscule est un nom propre ;
    - P_cls (classer une clé sous son en-tête) : la notation et l'en-tête de type classe ; en-tête sans « ~ », parenthèse,
      « : », « ; » ni « / » ; chaque segment (séparé par « , », « or », « ou ») est un nom nu ou un groupe lexicalisé dans K
      (Q-D strict : sinon le classifieur est modifié, et la disjonction ne peut rien exclure) ; une coordination par « and » /
      « et » n'est pas couverte par le § 4.3 : abstention ; les têtes doivent être exactement celles de la définition actuelle ;
      le français ne classe que quand son en-tête est lui aussi hérité.
    Le fondement de chaque prémisse vient de la configuration (config_defaut.pl).

    lire_config(+Fichier, -Config)        la configuration contrôlée (toutes les clés, une fois) ; attestation: aucune
    lire_attestation(+Fichier, -Att)      le fichier provenance_lexicale.pl de outils/k/attester_accord.pl :
                                          att(Regle, Assoc), Assoc : (Langue-Cle-Concept) -> Temoins, les seules assertions
                                          validee_independamment ; à mettre dans Config.attestation
    population_gabarits(-Retenus, -Ecartes)
                                          Retenus : [g(N, P, Nom, CleEn)], CleEn : le mot de la clé, ou divergentes(Textes) ;
                                          Ecartes : [N-Raison] (parmi les notations à nom)
    analyse_entete(+P, +L, -Entete)       Entete = entete(Texte, Occurrences, Classifieur) ; Occurrences = [occ(Ancre, Cat, Mot)] ;
                                          Classifieur = tetes([Ancre]) | abstention(Raison)
    cle_francaise(+N, +P, -CleFr)         herite(Mot, Texte) | propre(Mot, Entete) | aucune(Raison) ; Mot : le mot de la clé,
                                          ou divergentes(Textes) quand les clés des libellés diffèrent
    probleme_typage(+Config, -Unites, -Extra)
                                          Unites pour typage_lectures:resoudre_familles/4, une par notation lue (sans les
                                          contraintes suspendues, ni les contraintes de classement quand aucun axiome n'est
                                          déclaré) ; Extra = extra(MemePoints, Appariements, Classements, Points, Stats), Points
                                          les var(P, Langue, Cat, MotRetenu) des notations lues, Stats contenant
                                          suspensions-[suspension(P, cls(Q), Verbes)], contraintes_suspendues-[compatible/3],
                                          contraintes_de_classement-[compatible/3] (non suspendues) et
                                          parentheses_analysees-[parenthese(M, L, Rang, K, Texte, Phrases)]
    calculer_typage(+Config, +Empreintes, -Ressource, -Stats)
                                          Ressource pour typage_ressource:ecrire_ressource/2 ; Stats : une liste de Cle-Valeur,
                                          dont les diagnostics sans effet sur la ressource : evitees_par_indices-D et
                                          evitees_par_suspensions-D (D = [e(P, V, Paires)] : les exclusions que donneraient les
                                          indices comptés comme axiomes, ou les contraintes suspendues) */
:- module(typage_adaptateur_iconclass,
          [ lire_config/2, lire_attestation/2, population_gabarits/2, analyse_entete/3, cle_francaise/3, probleme_typage/3,
            calculer_typage/4 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(pairs)).
:- use_module(library(error)).
:- use_module(library(yall)).
:- use_module(library(ordsets)).
:- use_module(contraintes).
:- use_module(appariement).
:- use_module('../k/sortes').
:- use_module(k_sans_casse, []).
:- use_module(mot_retenu).
:- use_module(composes, []).
:- use_module(lectures).
:- use_module('../socle/coordination_classes', []).
:- use_module('../socle/definitions', []).
:- use_module('../socle/libelles_iconclass', []).
:- use_module('../socle/arbre', []).
:- use_module('../socle/udpipe', []).
:- use_module('../k/cles', []).

% --- la configuration ------------------------------------------------------------------------------------------------------

lire_config(Fichier, Config) :-
    ( exists_file(Fichier) -> true ; existence_error(file, Fichier) ),
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_termes(S, Termes), close(S)),
    forall(member(T, Termes), ( forme_config(T) -> true ; domain_error(terme_de_configuration_du_typage, T) )),
    une(Termes, version_ressource(V), V),
    une(Termes, borne_cas(B), B),
    une(Termes, fondement(p_cls, FC), FC),
    une(Termes, fondement(p_pref, FP), FP),
    une(Termes, fondement(p_trad, FT), FT),
    une(Termes, fondement(paires, FS), FS),
    findall(cloture(L, Cat, F), member(cloture(L, Cat, F), Termes), Cl0), sort(Cl0, Clotures),
    forall(member(F1, [FC, FP, FT]), must_be(ground, F1)),
    Config = config{version: V, borne: B, p_cls: FC, p_pref: FP, p_trad: FT, paires: FS, clotures: Clotures,
                    attestation: aucune}.

% le fichier d'attestation (étape 3, docs/ATTESTATION_ACCORD.md) : lu par read_term, jamais consulté
lire_attestation(Fichier, att(Regle, Assoc)) :-
    ( exists_file(Fichier) -> true ; existence_error(file, Fichier) ),
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_termes(S, Termes), close(S)),
    forall(member(T, Termes), ( forme_attestation(T) -> true ; domain_error(terme_d_attestation, T) )),
    findall((L-K-C)-Ts, member(assertion(L, K, C, validee_independamment, _, Ts), Termes), Ps0),
    sort(Ps0, Ps),                              % aucune assertion validée : tous les liens restent des hypothèses (§ 4.7)
    findall(V, member(version(V), Termes), Vs),
    (   Vs = [Regle] -> must_be(atom, Regle)
    ;   Vs == [], Ps == [] -> Regle = sans_regle           % fichier vide : aucune règle n'est citée
    ;   domain_error(une_seule_fois, version(_)-Vs)
    ),
    ( pairs_keys(Ps, Ks), sort(Ks, Ku), same_length(Ks, Ku) -> true ; domain_error(une_assertion_par_triplet, Fichier) ),
    list_to_assoc(Ps, Assoc).

forme_attestation(version(V)) :- atom(V).
forme_attestation(assertion(L, K, C, St, _, Ts)) :-
    ground(assertion(L, K, C, Ts)), atom(L), atom(K), atom(C), atom(St), is_list(Ts), Ts \== [].
forme_attestation(divergence(_, _, _)).
forme_attestation(relations_k(_, _, _, _)).

lire_termes(S, Ts) :-
    read_term(S, T, [syntax_errors(error)]),
    ( T == end_of_file -> Ts = [] ; Ts = [T|Ts1], lire_termes(S, Ts1) ).

forme_config(version_ressource(V)) :- integer(V).
forme_config(borne_cas(B)) :- integer(B), B > 0.
forme_config(fondement(K, F)) :- memberchk(K, [p_cls, p_pref, p_trad, paires]), forme_fondement(F).
forme_config(cloture(L, C, F)) :- memberchk(L, [en, fr]), memberchk(C, [n, v, a]), ground(F), forme_fondement(F).

forme_fondement(F) :- nonvar(F), ( F = hypothese(_, _, _) ; F = postulat(_, _) ; F = attestee(_) ), !.

une(Termes, Modele, V) :-
    findall(V, member(Modele, Termes), Vs),
    ( Vs = [V0] -> V = V0 ; domain_error(une_seule_fois, Modele-Vs) ).

% --- la population ------------------------------------------------------------------------------------------------------------

% les notations à nom : « P(CLÉ)… », CLÉ ni « +… » ni « ... »
notation_a_nom(N, P, Nom) :-
    iconclass:n(N),
    once(sub_atom(N, B, 1, _, '(')),
    \+ sub_atom(N, _, _, _, '(+'), \+ sub_atom(N, _, _, _, '(...)'),
    sub_atom(N, 0, B, _, P), B1 is B + 1,
    once(sub_atom(N, E, 1, _, ')')), E > B1, L is E - B1, sub_atom(N, B1, L, _, Nom).

population_gabarits(Retenus, Ecartes) :-
    findall(N-P-Nom, notation_a_nom(N, P, Nom), L0), sort(L0, L),
    ( L \== [] -> true ; domain_error(ensemble_non_vide, notations_a_nom) ),
    maplist(classer_notation, L, Rs),
    partition([retenu(_)]>>true, Rs, R0, E0),
    maplist([retenu(G), G]>>true, R0, Retenus),
    maplist([ecarte(N, R), N-R]>>true, E0, Ecartes),
    ( Retenus \== [] -> true ; domain_error(ensemble_non_vide, population) ).

classer_notation(N-P-Nom, R) :-
    (   libelles_iconclass:gabarit_de_personnes(N) -> R = ecarte(N, gabarit_de_personnes)
    ;   \+ forme_stricte_partout(N, P, en) -> R = ecarte(N, entete_non_herite)
    ;   cle_composee(N, P) -> R = ecarte(N, cle_a_plusieurs_parties_ou_parenthese)
    ;   restes_de_la_cle(N, P, en, Restes), member(Reste, Restes), \+ cle_unique(Reste) -> R = ecarte(N, reste_non_lisible)
    ;   restes_de_la_cle(N, P, en, Restes), \+ ( member(Reste, Restes), meme_nom(Reste, Nom) )
    ->  R = ecarte(N, cle_differente_du_nom)
    ;   \+ libelles_lus:partie(N, en, 1, _, _, _, _) -> R = ecarte(N, libelle_non_analyse)
    ;   definitions:type_libelle(N, T), memberchk(T, [individu, recit]) -> R = ecarte(N, type(T))
    ;   restes_de_la_cle(N, P, en, Restes), member(Reste, Restes), nom_propre(Reste) -> R = ecarte(N, nom_propre)
    ;   restes_de_la_cle(N, P, en, Restes), mot_cle_anglais(N, Restes, Cle)
    ->  ( Cle = aucune(Raison) -> R = ecarte(N, Raison) ; Cle = mot(Mot), R = retenu(g(N, P, Nom, Mot)) )
    ;   domain_error(cle_lisible, N)
    ).

% le texte qui suit l'en-tête recopié, dans chaque libellé de N (la forme stricte est contrôlée avant)
restes_de_la_cle(N, P, L, Restes) :-
    findall(Reste, ( iconclass:libelle(N, L, LN), iconclass:libelle(P, L, LP), once(recopie(L, LP, LN, _, Reste)) ), Rs),
    sort(Rs, Restes), Restes \== [].

% un libellé anglais : son mot de clé ; plusieurs : le mot commun, ou divergentes(Textes) (§ 4.7)
mot_cle_anglais(N, Restes, Cle) :-
    libelles_de(N, en, Groupes),
    (   Groupes = [_] -> Restes = [Reste], mot_cle(N, en, Reste, Mot), Cle = mot(Mot)
    ;   maplist(mot_cle_du_libelle(en), Groupes, Rs), mot_commun(Rs, Cle)
    ).

% les clés des libellés (mot(W, Texte) | aucune(Raison)) -> un seul résultat, indépendant de leur ordre ; des textes de clé
% différents : pas de point (le mot d'un texte commun est le même)
mot_commun(Rs, Cle) :-
    findall(Raison, member(aucune(Raison), Rs), Raisons0), sort(Raisons0, Raisons),
    (   Raisons = [R|_] -> Cle = aucune(R)
    ;   findall(T, member(mot(_, T), Rs), Ts0), sort(Ts0, Ts),
        findall(W, member(mot(W, _), Rs), Ws0), sort(Ws0, Ws),
        ( Ts = [_], Ws = [Mot] -> true ; Mot = divergentes(Ts) ),
        Cle = mot(Mot)
    ).

% le libellé de N est « <libellé de P><séparateur><reste> »
entete_herite(N, P, L, Pre, Reste) :-
    iconclass:libelle(N, L, LN), iconclass:libelle(P, L, LP),
    recopie(L, LP, LN, Pre, Reste), !.

recopie(L, LP, LN, Pre, Reste) :-
    separateur(L, Sep), atom_concat(LP, Sep, Pre), atom_concat(Pre, Reste, LN), Reste \== ''.

% chaque libellé de N, dans la langue, recopie chaque libellé de P (§ 4.7, plusieurs libellés) ; il y en a des deux côtés
forme_stricte_partout(N, P, L) :-
    iconclass:libelle(N, L, _), iconclass:libelle(P, L, _), !,
    forall(( iconclass:libelle(N, L, LN), iconclass:libelle(P, L, LP) ), once(recopie(L, LP, LN, _, _))).

% la clé a plusieurs parties (« ~ ») ou une parenthèse (§ 4.7) : le texte qui suit, après le libellé de l'en-tête (s'il est
% recopié), les premiers deux-points hors parenthèses
cle_composee(N, P) :-
    member(L, [en, fr]), iconclass:libelle(N, L, T),
    texte_de_la_cle(P, L, T, Cle),
    member(M, ['~', '(', ')']), sub_atom(Cle, _, _, _, M), !.

texte_de_la_cle(P, L, T, Cle) :-
    (   iconclass:libelle(P, L, TP), atom_concat(TP, Suite, T) -> true ; Suite = T ),
    atom_chars(Suite, Cs), deux_points_hors_parentheses(Cs, 0, Apres), !,
    atom_chars(Cle, Apres).

deux_points_hors_parentheses([':'|R], 0, R) :- !.
deux_points_hors_parentheses(['('|Cs], D, R) :- !, D1 is D + 1, deux_points_hors_parentheses(Cs, D1, R).
deux_points_hors_parentheses([')'|Cs], D, R) :- !, D1 is max(0, D - 1), deux_points_hors_parentheses(Cs, D1, R).
deux_points_hors_parentheses([_|Cs], D, R) :- deux_points_hors_parentheses(Cs, D, R).

separateur(en, ': ').
separateur(fr, ' : ').
separateur(fr, ': ').
separateur(fr, ' :').

cle_unique(Reste) :-
    \+ ( member(S, [',', ';', ':', '(', ')', ' - ', ' ~ ', ' or ', ' ou ', ' and ', ' et ', '/']), sub_atom(Reste, _, _, _, S) ).

meme_nom(Reste, Nom) :- forme_de_nom(Reste, F), forme_de_nom(Nom, F).
forme_de_nom(A, F) :-
    downcase_atom(A, D), atomic_list_concat(Ps, '-', D), atomic_list_concat(Ps, ' ', E), normalize_space(atom(F), E).

% un nom propre : chaque mot (hors particules) commence par une majuscule
nom_propre(Reste) :-
    split_string(Reste, " -", " -", Ps0), exclude(==(""), Ps0, Ps1),
    exclude([S]>>memberchk(S, ["of", "the", "de", "la", "le", "von", "van"]), Ps1, Ps), Ps \== [],
    forall(member(S, Ps), ( sub_string(S, 0, 1, _, C), string_upper(C, C), \+ string_lower(C, C) )).

% le mot de la clé : la forme écrite si K la connaît comme nom, sinon le lemme de l'analyse (un seul mot, dans la partie qui porte
% les derniers deux-points), sinon la forme écrite
mot_cle(N, L, Reste, Mot) :-
    downcase_atom(Reste, Surface),
    (   a_des_noms(L, Surface) -> Mot = Surface
    ;   partie_de_la_cle(N, L, _, B, Phrases), phrases_jetons(Phrases, 1, Js0),
        include({B}/[mot(_, _, _, _, _, _, _, S, _)]>>(S > B), Js0, [J]), lemme(L, J, Lm), a_des_noms(L, Lm)
    ->  controler_mot(L, [J], Lm), Mot = Lm
    ;   Mot = Surface
    ).

% la dernière partie dont le texte lu porte des deux-points (la clé les suit), et la position des derniers
partie_de_la_cle(N, L, R, B, Phrases) :-
    findall(R0-B0-Ph, ( libelles_lus:partie(N, L, R0, _, Net, _, Ph), dernier_deux_points(Net, B0, _) ), Ps0),
    sort(1, @>=, Ps0, [R-B-Phrases|_]).

a_des_noms(L, W) :- once(typage_k_sans_casse:sens(L, n, W, _)).

% le mot retenu d'un point est la forme ou le lemme de ses jetons, ou une forme de base de WordNet (§ 4.7) : sinon le point ne
% serait pas conforme ; aucun repli, le calcul s'arrête
controler_mot(L, Jetons, W) :-
    maplist([mot(_, F, Lm, _, _, _, _, _, _), F-Lm]>>true, Jetons, FLs),
    (   mot_admis(L, FLs, W) -> true
    ;   domain_error(mot_retenu_forme_lemme_ou_forme_de_base, L-W-FLs)
    ).

% le lemme de l'atome : celui que les définitions actuelles emploient (D1 : w(p) est le lemme de l'atome)
lemme(L, Jeton, W) :- definitions:lemme(L, Jeton, W).

% les parties lues de chaque libellé de (N, L) : un groupe par libellé (chaque libellé commence à la partie de rang 1) ;
% groupes : [[p(Rang, Net, Marques, Phrases)]]
libelles_de(N, L, Groupes) :-
    findall(T, iconclass:libelle(N, L, T), Ts),
    findall(p(R, Net, Ms, Ph), libelles_lus:partie(N, L, R, _, Net, Ms, Ph), Ps),
    (   Ts == [] -> Groupes = []
    ;   Ts = [_] -> Groupes = [Ps]
    ;   grouper_par_libelle(Ps, Groupes), same_length(Ts, Groupes) -> true
    ;   domain_error(un_groupe_de_parties_par_libelle, N-L)
    ).

grouper_par_libelle([], []).
grouper_par_libelle([p(1, Net, Ms, Ph)|Ps], [[p(1, Net, Ms, Ph)|G]|Gs]) :-
    suite_du_libelle(Ps, G, Reste), grouper_par_libelle(Reste, Gs).
suite_du_libelle([p(R, Net, Ms, Ph)|Ps], [p(R, Net, Ms, Ph)|G], Reste) :- R > 1, !, suite_du_libelle(Ps, G, Reste).
suite_du_libelle(Ps, [], Ps).

% la partie de la clé d'un libellé : la dernière qui porte des deux-points ; B : la position des derniers
cle_du_groupe(Parties, Rang, B, Net) :-
    findall(R-B0-Nt, ( member(p(R, Nt, _, _), Parties), dernier_deux_points(Nt, B0, _) ), Cs),
    last(Cs, Rang-B-Net).

% la clé d'un libellé (plusieurs libellés dans la langue) : mot(W, Texte) | aucune(Raison)
mot_cle_du_libelle(L, Parties, R) :-
    (   cle_du_groupe(Parties, Rang, B, Net)
    ->  A is B + 1, sub_atom(Net, A, _, 0, Reste0), normalize_space(atom(Reste), Reste0),
        (   ( Reste == '' ; \+ cle_unique(Reste) ) -> R = aucune(reste_non_lisible)
        ;   downcase_atom(Reste, Surface),
            (   a_des_noms(L, Surface) -> W = Surface
            ;   memberchk(p(Rang, _, _, Phrases), Parties), phrases_jetons(Phrases, 1, Js0),
                include({B}/[mot(_, _, _, _, _, _, _, S, _)]>>(S > B), Js0, [J]), lemme(L, J, Lm), a_des_noms(L, Lm)
            ->  controler_mot(L, [J], Lm), W = Lm
            ;   W = Surface
            ),
            R = mot(W, Reste)
        )
    ;   R = aucune(pas_de_deux_points)
    ).

% les jetons de l'analyse du libellé, avec le numéro de leur phrase
jetons(N, L, Net, Jetons) :-
    libelles_lus:partie(N, L, 1, _, Net, _, Phrases), !,
    phrases_jetons(Phrases, 1, Jetons).
phrases_jetons([], _, []).
phrases_jetons([phrase(Ms)|Ps], I, Js) :- !,
    maplist({I}/[mot(J, F, Lm, U, Fe, H, R, S, E), mot(I-J, F, Lm, U, Fe, H, R, S, E)]>>true, Ms, Js0),
    I1 is I + 1, phrases_jetons(Ps, I1, Js1), append(Js0, Js1, Js).

% les jetons d'une autre partie (Lieu = r(Rang)) ou d'une parenthèse (Lieu = m(Rang, Marque)) : mêmes mots, d'autres ancres
jetons_du_lieu(Phrases, Lieu, Jetons) :-
    phrases_jetons(Phrases, 1, Js0),
    maplist({Lieu}/[mot(S-I, F, Lm, U, Fe, H, R, D, E), mot(a(Lieu, S, I), F, Lm, U, Fe, H, R, D, E)]>>true, Js0, Jetons).

ancre_jeton(mot(Id, _, _, _, _, _, _, _, _), A) :- ancre_id(Id, A).
ancre_id(S-I, A) :- !, format(atom(A), "p_~w_~w", [S, I]).
ancre_id(a(r(R), S, I), A) :- !, format(atom(A), "r~w_~w_~w", [R, S, I]).
ancre_id(a(m(R, K), S, I), A) :- format(atom(A), "m~w_~w_~w_~w", [R, K, S, I]).

% --- les textes entre parenthèses (§ 4.7) : libelles_lus les retire avant l'analyse ; ils sont analysés ici -------------------

% la marque qui porte un texte ; les autres (renvoi, numero, gabarit, recit, residuel) n'en gardent aucun, et une définition
% (« i.e. … ») est restée dans le texte lu
texte_de_marque(facultatif(T), T).
texte_de_marque(exclusion(T), T).
texte_de_marque(exemple(T), T).
texte_de_marque(alternative(T), T).
texte_de_marque(qualificatif(T), T).
texte_de_marque(type(T), T).
texte_de_marque(variante(T), T).
texte_de_marque(nom(T), T).

% analyses_parentheses(+Libelles, -Par) : Libelles : [M-L] ; Par : assoc M-L -> [q(Rang, Marque, Texte, Phrases)]. Chaque texte
% distinct d'une langue est analysé une fois, par un seul appel d'UDPipe (catégories et lemmes : aucune syntaxe)
analyses_parentheses(MLs0, Par) :-
    sort(MLs0, MLs),
    findall(q(M, L, R, K, T),
            ( member(M-L, MLs), libelles_lus:partie(M, L, R, _, _, Ms, _), nth1(K, Ms, Marque), texte_de_marque(Marque, T) ),
            Qs),
    findall((L-T)-Ph, ( member(L, [en, fr]), analyses_de_la_langue(L, Qs, T, Ph) ), LTs),
    list_to_assoc(LTs, Lus),
    maplist({Qs, Lus}/[M-L, (M-L)-As]>>
                findall(q(R, K, T, Ph), ( member(q(M, L, R, K, T), Qs), get_assoc(L-T, Lus, Ph) ), As),
            MLs, Ps),
    forall(member((M-L)-As, Ps), sans_collision(M, L, As)),
    list_to_assoc(Ps, Par).

sans_collision(M, L, As) :-
    findall((R-K)-T, member(q(R, K, T, _), As), Cs0), sort(Cs0, Cs),
    pairs_keys(Cs, Ks), sort(Ks, Ku),
    ( same_length(Ks, Ku) -> true ; domain_error(une_parenthese_par_rang_et_marque, M-L) ).

analyses_de_la_langue(L, Qs, T, Ph) :-
    findall(T0, member(q(_, L, _, _, T0), Qs), Ts0), sort(Ts0, Ts), Ts \== [],
    udpipe:analyser_lot(Ts, L, [syntaxe(false)], Phs),
    nth1(I, Ts, T), nth1(I, Phs, Ph).

parentheses_du_libelle(M, L, Par, As) :- ( get_assoc(M-L, Par, As) -> true ; existence_error(analyse_des_parentheses, M-L) ).

% les jetons des parenthèses et des parties 2 et suivantes de (M, L) : un jeu de jetons par lieu (aucun composé)
jetons_hors_partie_1(M, L, Par, Jetons) :-
    findall(Js, ( libelles_lus:partie(M, L, R, _, _, _, Ph), R > 1, jetons_du_lieu(Ph, r(R), Js) ), Parties),
    parentheses_du_libelle(M, L, Par, As),
    findall(Js, ( member(q(R, K, _, Ph), As), jetons_du_lieu(Ph, m(R, K), Js) ), Parentheses),
    append(Parties, Parentheses, Jss), append(Jss, Jetons).

% --- l'en-tête et le classifieur (les têtes), sans l'étape 1 ---------------------------------------------------------------

analyse_entete(P, L, Entete) :-
    typage_k_sans_casse:indexer,
    analyses_parentheses([P-L], Par),
    analyse_entete(P, L, Par, Entete).

% Occurrences : toutes les parties et les parenthèses ; le classifieur ne lit que la partie 1
analyse_entete(P, L, Par, entete(Texte, Occs, Classifieur)) :-
    once(iconclass:libelle(P, L, Texte)),
    (   jetons(P, L, Net, Js) -> true ; Net = Texte, Js = [] ),
    decouper(Net, L, Js, Segments, Et),
    maplist(analyser_segment(L, Net), Segments, Resultats),
    findall(Js1-W, member(compose(Js1, W), Resultats), Composes),
    occurrences(L, Js, Composes, Occs1),
    jetons_hors_partie_1(P, L, Par, Autres), occurrences(L, Autres, [], Occs2),
    ord_union(Occs1, Occs2, Occs),
    classifieur(P, L, Texte, Et, Resultats, Classifieur).

% les segments du classifieur : séparés par « , », « or » / « ou » (et « and » / « et », signalés)
decouper(Net, L, Js, Segments, Et) :-
    separateurs_de_segments(L, Seps, SepsEt),
    ( member(S, SepsEt), sub_atom(Net, _, _, _, S) -> Et = oui ; Et = non ),
    append(Seps, SepsEt, Tous),
    findall(B-E, ( member(S, Tous), atom_length(S, Ls), sub_atom(Net, B, Ls, _, S), E is B + Ls ), Coupes0),
    sort(Coupes0, Coupes),
    atom_length(Net, Fin), intervalles(Coupes, 0, Fin, Is),
    findall(Seg, ( member(B-E, Is),
                   include({B, E}/[mot(_, _, _, U, _, _, _, S1, E1)]>>( S1 >= B, E1 =< E, U \== 'PUNCT', U \== 'CCONJ' ), Js, Seg),
                   Seg \== [] ),
            Segments).
separateurs_de_segments(en, [',', ' or '], [' and ', '&']).
separateurs_de_segments(fr, [',', ' ou '], [' et ', '&']).
intervalles([], D, Fin, [D-Fin]).
intervalles([B-E|Cs], D, Fin, [D-B|Is]) :- B >= D, !, intervalles(Cs, E, Fin, Is).
intervalles([_-E|Cs], D, Fin, Is) :- D1 is max(D, E), intervalles(Cs, D1, Fin, Is).

% un segment : tete(Jeton, Mot) | compose(Jetons, Mot) | aucune(Raison)
analyser_segment(L, Net, Seg0, R) :-
    sans_determinant(Seg0, Seg),
    (   member(mot(_, F0, _, _, _, _, _, _, _), Seg0), downcase_atom(F0, W0), memberchk(W0, [etc, 'etc.'])
    ->  R = aucune(liste_ouverte_etc)                       % « etc. » : la disjonction n'est pas fermée
    ;   Seg == [] -> R = aucune(segment_vide)
    ;   Seg = [J0|_], last(Seg, J1), J0 = mot(_, _, _, _, _, _, _, B, _), J1 = mot(_, _, _, _, _, _, _, _, E),
        Lg is E - B, sub_atom(Net, B, Lg, _, Surface0), downcase_atom(Surface0, Surface),
        (   \+ contigus(Seg) -> R = aucune(compose_non_contigu(Surface))     % § 4.7 : un composé non contigu est refusé
        ;   \+ sub_atom(Surface, _, _, _, ' ') -> segment_d_un_mot(L, Surface, Seg, R)
        ;   segment_de_plusieurs_mots(L, Surface, Seg, R)
        ),
        ( R = compose(Js, W) -> controler_mot(L, Js, W) ; true )
    ).

% des jetons qui se suivent dans une même phrase (un seul jeton : contigu)
contigus([_]) :- !.
contigus([mot(S-I, _, _, _, _, _, _, _, _), J|Js]) :-
    J = mot(S-I1, _, _, _, _, _, _, _, _), I1 =:= I + 1,
    contigus([J|Js]).

sans_determinant([mot(_, F, _, U, _, _, _, _, _)|Js], R) :-
    downcase_atom(F, W), ( U == 'DET' -> true ; metalangage(W) ), !, sans_determinant(Js, R).
sans_determinant(Js, Js).

metalangage(W) :- memberchk(W, [aspect, aspects, specific, etc, 'etc.', other, others, autre, autres]).

segment_d_un_mot(L, _, [J], R) :- !,
    J = mot(_, F, _, U, _, _, _, _, _),
    (   nom(U, F) -> lemme(L, J, W), R = tete(J, W) ; R = aucune(tete_non_nominale(F)) ).
segment_d_un_mot(L, Surface, Seg, R) :-                    % un mot à trait d'union coupé par l'analyseur
    last(Seg, mot(_, _, _, _, _, _, _, B, _)), Seg = [mot(_, _, _, _, _, _, _, B0, _)|_],
    Pref is B - B0, sub_atom(Surface, 0, Pref, _, P), last(Seg, J), lemme(L, J, Lm), atom_concat(P, Lm, Lemmatise),
    (   member(W, [Surface, Lemmatise]), a_des_noms(L, W) -> R = compose(Seg, W) ; R = compose(Seg, Lemmatise) ).

nom('NOUN', _) :- !.
nom('PROPN', F) :- downcase_atom(F, F).

% un groupe de plusieurs mots n'est une tête que s'il est lexicalisé dans K (Q-D strict)
segment_de_plusieurs_mots(L, Surface, Seg, R) :-
    candidats_composes(L, Surface, Seg, Cs),
    (   member(W, Cs), a_des_noms(L, W) -> R = compose(Seg, W) ; R = aucune(classifieur_modifie(Surface)) ).

candidats_composes(L, Surface, Seg, Cs) :-
    findall(I, member(mot(I, _, _, _, _, _, _, _, _), Seg), Is),
    (   member(J, Seg), J = mot(S-_, _, _, _, _, H, _, _, _), \+ memberchk(S-H, Is)
    ->  J = mot(_, Forme, _, _, _, _, _, BJ, _), Seg = [mot(_, _, _, _, _, _, _, B0, _)|_],
        O is BJ - B0, atom_length(Forme, LF), lemme(L, J, Lm),
        sub_atom(Surface, 0, O, _, Avant), Apres0 is O + LF, sub_atom(Surface, Apres0, _, 0, Apres),
        atomic_list_concat([Avant, Lm, Apres], Racine), C0 = [Racine]
    ;   C0 = []
    ),
    maplist(lemme(L), Seg, Lms), atomic_list_concat(Lms, ' ', Tous),
    append(C0, [Surface, Tous], Cs).

% les occurrences pleines : les composés, et les autres noms, verbes, adjectifs (ni métalangage, ni noms propres)
occurrences(L, Js, Composes, Occs) :-
    findall(Id, ( member(Seg-_, Composes), member(mot(Id, _, _, _, _, _, _, _, _), Seg) ), Couverts0), sort(Couverts0, Couverts),
    findall(occ(As, n, W), ( member(Seg-W, Composes), maplist(ancre_jeton, Seg, As0), ( As0 = [As] -> true ; As = As0 ) ), O1),
    findall(occ(A, Cat, W),
            ( member(J, Js), J = mot(Id, F, _, U, _, _, _, _, _), \+ memberchk(Id, Couverts), categorie(U, F, Cat),
              downcase_atom(F, Fm), \+ metalangage(Fm), lemme(L, J, W), \+ metalangage(W), ancre_jeton(J, A),
              controler_mot(L, [J], W) ),
            O2),
    append(O1, O2, O0), sort(O0, Occs).

categorie('NOUN', _, n).
categorie('PROPN', F, n) :- downcase_atom(F, F).
categorie('VERB', _, v).
categorie('ADJ', _, a).

% le classifieur d'un en-tête : les ancres de ses têtes, ou la raison de l'abstention
classifieur(P, L, Texte, Et, Resultats, C) :-
    (   member(S-Raison, ['~'-entete_a_aspects, '('-entete_a_parenthese, ':'-entete_composee, ';'-entete_composee,
                          '/'-entete_composee]), sub_atom(Texte, _, _, _, S)
    ->  C = abstention(Raison)
    ;   Et == oui -> C = abstention(coordination_et)
    ;   Resultats == [] -> C = abstention(entete_non_analyse)
    ;   member(aucune(R), Resultats) -> C = abstention(R)
    ;   maplist(tete_de_resultat, Resultats, Tetes),
        (   \+ definition_classe(P, L, _) -> C = abstention(definition_non_classe)
        ;   definition_classe(P, L, Alts),
            pairs_values(Tetes, Ws0), msort(Ws0, Ws1), sort(Ws1, Ws),
            findall(W, member([mot(W)], Alts), Da0), sort(Da0, Da),
            length(Alts, NA), length(Da, NA), Da == Ws
        ->  pairs_keys(Tetes, As0), sort(As0, As), C = tetes(As)
        ;   C = abstention(desaccord_definition)
        )
    ).

tete_de_resultat(tete(J, W), A-W) :- ancre_jeton(J, A).
tete_de_resultat(compose(Seg, W), A-W) :- maplist(ancre_jeton, Seg, As), ( As = [A] -> true ; A = As ).

% sous l'option --coordination-classes (coordination_classes.pl), les têtes se lisent sur l'union, sans la coordination renforcée des
% définitions (R7 ; definitions:exigences_en_union/4) ; sans l'option, la définition est lue telle quelle
definition_classe(P, L, Alts) :-
    (   coordination_classes:coordination_classes_active
    ->  definitions_index:definition(P, L, Def),
        Def = def(classe, _, _, _, _),
        definitions:exigences_en_union(P, L, Def, [un_de(Alts)])
    ;   definitions_index:definition(P, L, def(classe, [un_de(Alts)], _, _, _))
    ).

% --- le côté français ------------------------------------------------------------------------------------------------------

cle_francaise(N, P, Cle) :-
    typage_k_sans_casse:indexer,
    cle_fr(N, P, Cle0),
    (   Cle0 = propre(W) -> analyses_parentheses([N-fr], Par), entete_propre(N, Par, E), Cle = propre(W, E)
    ;   Cle = Cle0
    ).

% cle_fr(+N, +P, -Cle) : herite(Mot, Texte) | propre(Mot) | aucune(Raison)
cle_fr(N, P, Cle) :-
    (   \+ iconclass:libelle(N, fr, _) -> Cle = aucune(sans_libelle_francais)
    ;   \+ libelles_lus:partie(N, fr, 1, _, _, _, _) -> Cle = aucune(libelle_non_analyse)
    ;   libelles_de(N, fr, Groupes), Groupes = [_, _|_] -> cle_fr_multiple(N, P, Groupes, Cle)
    ;   entete_herite(N, P, fr, _, Reste0), normalize_space(atom(Reste), Reste0), cle_unique(Reste)
    ->  mot_cle(N, fr, Reste, W), iconclass:libelle(N, fr, T), Cle = herite(W, T)
    ;   iconclass:libelle(N, fr, LN), dernier_deux_points(LN, _, Reste0)
    ->  normalize_space(atom(Reste), Reste0),
        (   ( Reste == '' ; \+ cle_unique(Reste) ) -> Cle = aucune(reste_non_lisible)
        ;   \+ partie_de_la_cle(N, fr, _, _, _) -> Cle = aucune(cle_hors_des_parties)
        ;   mot_cle(N, fr, Reste, W), Cle = propre(W)
        )
    ;   Cle = aucune(pas_de_deux_points)
    ).

% plusieurs libellés (§ 4.7) : tous sont lus ; l'en-tête n'est hérité que si chacun a la forme stricte ; des mots de clé
% différents donnent divergentes(Textes) : aucun point de clé
cle_fr_multiple(N, P, Groupes, Cle) :-
    maplist(mot_cle_du_libelle(fr), Groupes, Rs), mot_commun(Rs, Commun),
    (   Commun = aucune(Raison) -> Cle = aucune(Raison)
    ;   Commun = mot(W),
        (   forme_stricte_partout(N, P, fr), forall(iconclass:libelle(N, fr, T), recopie_lisible(P, fr, T))
        ->  libelle_canonique(N, fr, T1), Cle = herite(W, T1)
        ;   Cle = propre(W)
        )
    ).

% parmi les libellés d'une notation, le premier dans l'ordre standard des termes (jamais le premier des faits)
libelle_canonique(N, L, T) :-
    findall(T0, iconclass:libelle(N, L, T0), Ts0), msort(Ts0, [T|_]).

recopie_lisible(P, L, T) :-
    forall(iconclass:libelle(P, L, TP),
           ( once(recopie(L, TP, T, _, Reste0)), normalize_space(atom(Reste), Reste0), cle_unique(Reste) )).

dernier_deux_points(LN, B, Reste) :-
    findall(B0-A0, sub_atom(LN, B0, 1, A0, ':'), L), last(L, B-A), sub_atom(LN, _, A, 0, Reste).

% l'en-tête français non hérité : les occurrences de la notation elle-même, toutes parties et parenthèses de tous ses libellés,
% sans les mots de la clé (aucun classement)
entete_propre(N, Par, entete(Texte, Occs, abstention(entete_non_herite))) :-
    once(iconclass:libelle(N, fr, LN)), dernier_deux_points(LN, BL, _), sub_atom(LN, 0, BL, _, Texte),
    libelles_de(N, fr, Groupes), Groupes \== [],
    parentheses_du_libelle(N, fr, Par, As),
    maplist(occurrences_propres(N, Groupes, As), Groupes, Oss),
    % § 4.7 : le mot d'un second libellé n'est pas un point : seules les occurrences de chaque libellé, à la même place et sous
    % la même forme (avec un seul libellé : toutes)
    maplist(formes_du_libelle(As), Groupes, Fss),
    commun_a_tous(Oss, Occs0), commun_a_tous(Fss, Formes),
    include(a_sa_place(Formes), Occs0, Occs).

commun_a_tous([X|Xs], C) :- foldl([Y, A0, A1]>>ord_intersection(A0, Y, A1), Xs, X, C).

formes_du_libelle(As, Parties, Formes) :-
    memberchk(p(1, _, _, Ph1), Parties), phrases_jetons(Ph1, 1, Js1),
    findall(J, ( member(p(R, _, Ms, Ph), Parties), jetons_hors_tete(R, Ms, Ph, As, J) ), Js2),
    append(Js1, Js2, Js),
    findall(A-F, ( member(J, Js), J = mot(_, F, _, _, _, _, _, _, _), ancre_jeton(J, A) ), Fs0),
    sort(Fs0, Formes).

a_sa_place(Formes, occ(A, _, _)) :-
    ( is_list(A) -> Ancres = A ; Ancres = [A] ),
    forall(member(X, Ancres), memberchk(X-_, Formes)).

occurrences_propres(N, Groupes, As, Parties, Occs) :-
    (   cle_du_groupe(Parties, Rc, B, _) -> true ; existence_error(partie_de_la_cle, N-fr) ),
    % une clé à plusieurs parties est hors de la population : des parties après la clé ne sont admises qu'entre plusieurs libellés
    (   Groupes = [_], member(p(R, _, _, _), Parties), R > Rc -> domain_error(cle_dans_la_derniere_partie, N-Rc) ; true ),
    memberchk(p(1, Net, _, Ph1), Parties), phrases_jetons(Ph1, 1, Js0),
    ( Rc =:= 1 -> include({B}/[mot(_, _, _, _, _, _, _, _, E)]>>(E =< B), Js0, Js) ; Js = Js0 ),
    decouper(Net, fr, Js, Segments, _),
    maplist(analyser_segment(fr, Net), Segments, Resultats),
    findall(Js1-W, member(compose(Js1, W), Resultats), Composes),
    occurrences(fr, Js, Composes, Occs1),
    findall(J, ( member(p(R, _, Ms, Ph), Parties), jetons_hors_tete(R, Ms, Ph, As, J) ), Autres0),
    ( Rc > 1 -> exclude(mot_apres_la_cle(Rc, B), Autres0, Autres) ; Autres = Autres0 ),
    occurrences(fr, Autres, [], Occs2),
    ord_union(Occs1, Occs2, Occs).

% les jetons d'une partie au-delà de la première, et ceux des parenthèses d'une partie
jetons_hors_tete(R, _, Ph, _, J) :- R > 1, jetons_du_lieu(Ph, r(R), Js), member(J, Js).
jetons_hors_tete(R, Marques, _, As, J) :-
    nth1(K, Marques, Marque), texte_de_marque(Marque, T),
    (   memberchk(q(R, K, T, Ph), As) -> true ; existence_error(analyse_de_la_parenthese, R-K-T) ),
    jetons_du_lieu(Ph, m(R, K), Js), member(J, Js).

mot_apres_la_cle(Rc, B, mot(a(r(Rc), _, _), _, _, _, _, _, _, _, E)) :- E > B.

% --- le problème -------------------------------------------------------------------------------------------------------------

probleme_typage(Config, Unites, extra(Memes, Appariements, Contraintes, Points, Stats)) :-
    typage_k_sans_casse:indexer,
    typage_composes:indexer,
    population_gabarits(Retenus, Ecartes),
    findall(N-Cle, ( member(g(N, P, _, _), Retenus), once(cle_fr(N, P, Cle)) ), ClesFr0), list_to_assoc(ClesFr0, ClesFr),
    findall(P, member(g(_, P, _, _), Retenus), Ps0), sort(Ps0, Parents),
    findall(P, ( member(g(N, P, _, _), Retenus), get_assoc(N, ClesFr, herite(_, _)) ), PF0), sort(PF0, ParentsFr),
    findall(N, ( member(g(N, _, _, _), Retenus), get_assoc(N, ClesFr, propre(_)) ), Propres),
    lignees(Retenus, Lignees, Presents, Absents),
    findall(ML,
            ( member(P, Parents), ML = P-en ; member(P, ParentsFr), ML = P-fr ; member(N, Propres), ML = N-fr
            ; member(ML, Presents) ),
            MLs),
    analyses_parentheses(MLs, Par),
    maplist({Par}/[P, P-E]>>analyse_entete(P, en, Par, E), Parents, En), list_to_assoc(En, EntetesEn),
    maplist({Par}/[P, P-E]>>analyse_entete(P, fr, Par, E), ParentsFr, Fr), list_to_assoc(Fr, EntetesFr),
    maplist({Par}/[N, N-E]>>entete_propre(N, Par, E), Propres, Pr), list_to_assoc(Pr, EntetesPropres),
    verbes_des_libelles(Lignees, Presents, Absents, Par, Verbes, StatsVerbes),
    Cotes = cotes(EntetesEn, EntetesFr, EntetesPropres, ClesFr),
    maplist(notation_du_probleme(Config, Cotes, Par), Retenus, Notations),
    mots_partages(Notations, Par, Partages),
    decoupages(Notations, Par, Decoupages),
    empty_assoc(Cache0),
    foldl(unite_de_la_notation(Config, Partages, Decoupages), Notations, Unites0, Cache0, _),
    % § 4.8 : le nombre de lectures est borné par notation ; au-delà de B, la notation n'est pas lue
    findall(N-NL, ( member(u(N, U, _), Unites0), nombre_de_lectures(U, NL) ), Comptes),
    B = Config.borne,
    findall(N-NL, ( member(N-NL, Comptes), NL > B ), AuDela),
    findall(N, ( member(N-NL, Comptes), NL =< B ), Lues0), sort(Lues0, Lues),
    include({Lues}/[u(N, _, _)]>>ord_memberchk(N, Lues), Unites0, UnitesLues),
    include({Lues}/[n(N, _, _, _, _, _, _)]>>ord_memberchk(N, Lues), Notations, NotationsLues),
    ( NotationsLues \== [] -> true ; domain_error(ensemble_non_vide, notations_lues) ),
    maplist(unite_lue(Config, Verbes), UnitesLues, NotationsLues, Resultats),
    findall(U, member(r(U, _, _, _, _), Resultats), Unites),
    findall(V, ( member(n(_, _, Vs, _, _, _, _), NotationsLues), member(V, Vs) ), Points0), sort(Points0, Points),
    findall(A, ( member(r(_, As, _, _, _), Resultats), member(A, As) ), A0), sort(A0, Appariements),
    findall(C, ( member(r(_, _, Cs, _, _), Resultats), member(C, Cs) ), C0), sort(C0, Contraintes),
    findall(S, ( member(r(_, _, _, Ss, _), Resultats), member(S, Ss) ), S0), sort(S0, Suspendues),
    findall(I, member(r(_, _, _, _, I), Resultats), Infos),
    suspensions(Suspendues, Suspensions),
    findall(C, ( member(suspendue(C, _, Mode), Suspendues), Mode \== miroir ), Cs0), sort(Cs0, ContraintesSuspendues),
    findall(C, member(suspendue(C, _, propagee), Suspendues), Cp0), sort(Cp0, ParReferent),
    findall(C, member(suspendue(C, _, miroir), Suspendues), Cm0), sort(Cm0, Miroirs), length(Miroirs, NMiroirs),
    findall(meme_point(P1, P2, prefixe_herite(Par0)),
            ( member(u(_, _, Ids, _, _), Unites), member(meme(P1, P2, [prefixe_herite(_, Par0)-_]), Ids) ), M0),
    sort(M0, Memes),
    statistiques(Retenus, Ecartes, EntetesEn, EntetesFr, Infos, Comptes, AuDela, Stats0),
    findall(N-Suite, ( member(u(N, unite(_, Es, _, _), _), Unites0), member(empl(dec(_, _, _, Suites), _, _), Es),
                       member(Suite, Suites) ), D0),
    length(D0, NDec), pairs_keys(D0, DN0), sort(DN0, DN), length(DN, NDecN),
    findall(parenthese(M, L, R, K, T, Ph),
            ( gen_assoc(M-L, Par, As), member(q(R, K, T, Ph), As) ), Parentheses0),
    sort(Parentheses0, Parentheses),
    findall(F, ( member(M-L, MLs), libelles_lus:partie(M, L, R, _, _, Ms, _), member(Mq, Ms),
                 \+ texte_de_marque(Mq, _), functor(Mq, F, _) ), Sans0),
    compter(Sans0, SansTexte),
    findall(C, ( member(r(_, _, Cs, _, _), Resultats), member(C, Cs) ), Cls0), sort(Cls0, Classements),
    append([Stats0, StatsVerbes,
            [decoupages_composes-decoupages(suites-NDec, notations-NDecN), suspensions-Suspensions, contraintes_suspendues-ContraintesSuspendues, suspensions_par_referent-ParReferent,
             suspensions_consignees_sur_les_seuls_partenaires-NMiroirs,
             contraintes_de_classement-Classements, parentheses_analysees-Parentheses, marques_sans_texte-SansTexte]], Stats).

% n(N, P, Points, Identifications, Libelles, Classements, Raisons) : Points = [var(P, Langue, Cat, Mot)] (Mot : le mot retenu
% par l'analyse, celui de point/6) ; Libelles = libs(En, Fr) ; Classements = cls(En, Fr) ; Raisons = infos(RaisonFr, En, Fr)
notation_du_probleme(Config, cotes(EntetesEn, EntetesFr, EntetesPropres, ClesFr), Par, g(N, P, Nom, MotEn),
                     n(N, P, Vars, Ids, libs(LibsEn, LibsFr), cls(Cls10, Cls20), infos(RaisonFr, ClsEn0, ClsFr0))) :-
    get_assoc(P, EntetesEn, entete(_, OccsEn, ClEn)),
    get_assoc(N, ClesFr, CleFr),
    CleP = cle(Nom),
    cote(N, P, en, herite, OccsEn, VarsEnH, IdsEn, Config),
    point_de_cle(Config, N, P, en, ClEn, CleP, MotEn, VarsCleEn, Cls10, ClsEn0),
    append(VarsCleEn, VarsEnH, VEn),
    (   CleFr = aucune(RaisonFr)
    ->  VarsFr = [], IdsFr = [], Cls20 = [], ClsFr0 = sans_cote_francais, LibsFr = []
    ;   RaisonFr = lu,
        (   CleFr = herite(MotFr, _)
        ->  get_assoc(P, EntetesFr, entete(_, OccsFr, ClFr)), Mode = herite
        ;   CleFr = propre(MotFr), get_assoc(N, EntetesPropres, entete(_, OccsFr, ClFr)), Mode = propre
        ),
        cote(N, P, fr, Mode, OccsFr, VarsFrH, IdsFr, Config),
        point_de_cle(Config, N, P, fr, ClFr, CleP, MotFr, VarsCleFr, Cls20, ClsFr0),
        append(VarsCleFr, VarsFrH, VarsFr),
        libelles_du_graphe(N, fr, Par, MotFr, LibsFr)
    ),
    libelles_du_graphe(N, en, Par, MotEn, LibsEn),
    append(VEn, VarsFr, Vars0), sort(Vars0, Vars), append(IdsEn, IdsFr, Ids).

% une contrainte suspendue d'une langue, vue par les partenaires de ses points dans l'autre, quand celle-ci ne la pose pas
miroirs(Suspendues, Apps, Langue, VerbesAutre, SuspenduesAutre, Miroirs) :-
    findall(suspendue(compatible(Y1, Xs1, []), Verbes, miroir),
            ( member(suspendue(compatible(Y, Xs, _), Vs, _), Suspendues),
              partenaire(Apps, Langue, Y, Y1), maplist(partenaire(Apps, Langue), Xs, Xs0), sort(Xs0, Xs1),
              \+ ( member(suspendue(compatible(Y1, Xs2, _), _, _), SuspenduesAutre), sort(Xs2, Xs1) ),
              ord_union(Vs, VerbesAutre, Verbes) ),
            Miroirs).

% le partenaire d'un point dans l'une au moins des lectures (il peut y en avoir plusieurs : tous sont pris, le choix le
% plus prudent)
partenaire(Apps, en, U, V) :- member(appariement(_, U, V, _), Apps).
partenaire(Apps, fr, V, U) :- member(appariement(_, U, V, _), Apps).

% les points d'un en-tête : ceux de P (le point d'origine) et ceux de N, identifiés quand l'en-tête est hérité
cote(N, P, L, herite, Occs, Vars, Ids, Config) :- !,
    findall(var(p(Q, L, A), L, Cat, W), ( member(Q, [P, N]), member(occ(A, Cat, W), Occs) ), Vars),
    findall(meme(p(N, L, A), p(P, L, A), [prefixe_herite(N, P)-F]), ( member(occ(A, _, _), Occs), F = Config.p_pref ), Ids).
cote(N, _, L, propre, Occs, Vars, [], _) :-
    findall(var(p(N, L, A), L, Cat, W), member(occ(A, Cat, W), Occs), Vars).

% le point de la clé d'une langue et la contrainte qui le classe ; aucun des deux quand les clés des libellés diffèrent (§ 4.7)
point_de_cle(_, _, _, _, _, _, divergentes(_), [], [], abstention(cles_divergentes)) :- !.
point_de_cle(Config, N, P, L, Classifieur, CleP, Mot, [var(PCle, L, n, Mot)], Cons, Info) :-
    PCle = p(N, L, CleP),
    contraintes_cls(Config, N, P, L, Classifieur, PCle, Cons, Info).

contraintes_cls(Config, N, P, L, Classifieur, PCle, Cons, Info) :-
    (   Classifieur = abstention(R) -> Cons = [], Info = abstention(R)
    ;   Classifieur = tetes(As),
        (   definitions:type_libelle(N, T), T \== classe -> Cons = [], Info = abstention(type_de_la_notation(T))
        ;   definitions:type_libelle(P, T2), T2 \== classe -> Cons = [], Info = abstention(type_de_l_en_tete(T2))
        ;   iconclass:libelle(N, L, Texte0), coordination(L, Texte0) -> Cons = [], Info = abstention(coordination_et)
        ;   libelle_canonique(N, L, Texte),
            maplist({N, L}/[A, p(N, L, A)]>>true, As, Xs),
            F = Config.p_cls,
            maplist({N, PCle, L, Texte, F}/[X, classement(N, PCle, X, libelle(L, Texte))-F]>>true, Xs, Prs),
            Cons = [compatible(PCle, Xs, Prs)], Info = applique
        )
    ).

% une coordination par « and » / « et » / « & » n'importe où dans le libellé (§ 4.6)
coordination(L, Texte) :-
    (   sub_atom(Texte, _, _, _, '&') -> true
    ;   downcase_atom(Texte, T), split_string(T, " \t,;:.!?()[]{}\"'/~-", "", Mots),
        conjonction(L, C), memberchk(C, Mots)
    ).
conjonction(en, "and").
conjonction(fr, "et").

% --- la suspension par changement d'état (§ 4.6) ----------------------------------------------------------------------------

% la lignée de chaque notation retenue (elle-même et ses ancêtres) : Lignees = [N-A] ; Presents = [A-L] (libellés existants)
lignees(Retenus, NA, Presents, Absents) :-
    findall(N-A, ( member(g(N, _, _, _), Retenus), arbre:ancetre_ou_soi(N, A) ), NA0), sort(NA0, NA),
    findall(A-L, ( member(_-A, NA), member(L, [en, fr]) ), AL0), sort(AL0, AL),
    partition([A-L]>>once(iconclass:libelle(A, L, _)), AL, Presents, Absents),
    forall(member(A-L, Presents),
           ( libelles_lus:partie(A, L, _, _, _, _, _) -> true ; existence_error(analyse_du_libelle, A-L) )).

% Verbes : assoc N-L -> [verbe_de_changement(A, L, Mot, Synset)], A la notation ou un de ses ancêtres
verbes_des_libelles(NA, Presents, Absents, Par, Verbes,
                    [verbes_sans_sens_dans_K-SansSens, libelles_absents-Absents, libelles_lus_pour_les_verbes-NLus]) :-
    maplist({Par}/[K, K-V]>>verbes_du_libelle(K, Par, V), Presents, Lus0), list_to_assoc(Lus0, Lus), length(Presents, NLus),
    findall(L-W, ( member((_-L)-Vs, Lus0), member(sans_sens(W), Vs) ), S0), sort(S0, SansSens),
    group_pairs_by_key(NA, Groupes),
    findall((N-L)-Vs,
            ( member(N-As, Groupes), member(L, [en, fr]),
              findall(V, ( member(A, As), get_assoc(A-L, Lus, Ws), member(V, Ws), V = verbe_de_changement(_, _, _, _) ), V0),
              sort(V0, Vs) ),
            Ps),
    list_to_assoc(Ps, Verbes).

verbes_du_libelle(A-L, Par, Vs) :-
    parentheses_du_libelle(A, L, Par, As),
    findall(W, ( ( libelles_lus:partie(A, L, _, _, _, _, Phrases) ; member(q(_, _, _, Phrases), As) ),
                 member(phrase(Ms), Phrases), member(J, Ms),
                 J = mot(_, _, _, 'VERB', _, _, _, _, _), lemme(L, J, W) ),
            W0),
    sort(W0, Ws),
    maplist(verbe_dans_k(A, L), Ws, Vs0), exclude(==(sans_changement), Vs0, Vs).

verbe_dans_k(A, L, W, R) :-
    findall(S, typage_k_sans_casse:sens(L, v, W, S), S0), sort(S0, Ss),
    (   Ss == [] -> R = sans_sens(W)
    ;   member(S, Ss), wordnet:lexfile(S, 'verb.change') -> R = verbe_de_changement(A, L, W, S)
    ;   R = sans_changement
    ).

verbes_de(N, L, Verbes, Vs) :- ( get_assoc(N-L, Verbes, Vs0) -> Vs = Vs0 ; Vs = [] ).

% suspendre(+Classements, +VerbesDeLaLangue, +VerbesDeLAutre, +PointsApparies, -Posees, +Info0, -Info, -Suspendues) : la contrainte
% d'une notation dont le libellé, ou un ancêtre, porte un verbe de changement n'est pas posée ; de même quand un de ses points est
% identifié par C-trad à un point d'une langue suspendue (§ 4.7). Elle est consignée : suspendue(Contrainte, Verbes, directe|propagee)
suspendre(Cons0, Vs, VsAutre, Apparies, Cons, Info0, Info, Suspendues) :-
    findall(suspendue(C, Tous, Mode),
            ( member(C, Cons0), points_de_la_contrainte(C, Pts),
              ( VsAutre \== [], member(Pt, Pts), memberchk(Pt, Apparies) -> Propages = VsAutre ; Propages = [] ),
              ord_union(Vs, Propages, Tous), Tous \== [],
              ( Vs == [] -> Mode = propagee ; Mode = directe ) ),
            Suspendues),
    findall(C, member(suspendue(C, _, _), Suspendues), Cs),
    exclude({Cs}/[C]>>memberchk(C, Cs), Cons0, Cons),
    ( Suspendues \== [], Cons == [] -> Info = suspendu(changement_d_etat) ; Info = Info0 ).

points_de_la_contrainte(compatible(Y, Xs, _), [Y|Xs]).

% la consigne, point par point, la contrainte vue du point (comme dans exclusion/4)
suspensions(Suspendues, Suspensions) :-
    findall(suspension(Pt, cls(Autre), Vs),
            ( member(suspendue(compatible(Y, Xs0, _), Vs, _), Suspendues), sort(Xs0, Xs),
              ( Pt = Y, ( Xs = [Autre] -> true ; Autre = Xs ) ; member(Pt, Xs), Autre = Y ) ),
            S0),
    sort(S0, Suspensions).

% une notation lue : ses lectures, les arêtes retenues dans l'une d'elles, la suspension et les contraintes de classement
unite_lue(Config, Verbes, u(N, Unite, _), n(N, _, _, Ids, _, cls(Cls10, Cls20), infos(RaisonFr, ClsEn0, ClsFr0)),
          r(u(N, Lectures, Ids, Compatibles, typage_adaptateur_iconclass:citer_arete(N, Att, FT)), Apps, Classements,
            Suspendues, info(N, RaisonFr, ClsEn, ClsFr, Graphe))) :-
    Att = Config.attestation, FT = Config.p_trad,
    lectures_de_l_unite(Unite, Lectures),
    findall(U-V, ( member(lecture(_, _, Ret, _), Lectures), member(U-V, Ret) ), R0), sort(R0, Retenues),
    findall(E, ( member(lecture(_, _, _, As), Lectures), member(E, As) ), E0), sort(E0, Aretes),
    findall(appariement(N, U, V, vitale(Aretes)), member(U-V, Retenues), Apps),
    % la suspension : directe (le libellé de la langue porte un verbe) ou par référent (un point de la contrainte est identifié
    % par C-trad, dans l'une des lectures, à un point de l'autre langue, suspendu)
    verbes_de(N, en, Verbes, VsEn), verbes_de(N, fr, Verbes, VsFr),
    findall(U, member(appariement(N, U, _, _), Apps), ApEn0), sort(ApEn0, ApEn),
    findall(V, member(appariement(N, _, V, _), Apps), ApFr0), sort(ApFr0, ApFr),
    suspendre(Cls10, VsEn, VsFr, ApEn, Cls1, ClsEn0, ClsEn, Sus1),
    suspendre(Cls20, VsFr, VsEn, ApFr, Cls2, ClsFr0, ClsFr, Sus2),
    % § 4.7 : la suspension vaut aussi pour les points identifiés, que leur langue pose la contrainte ou non
    miroirs(Sus1, Apps, en, VsFr, Sus2, Mir1), miroirs(Sus2, Apps, fr, VsEn, Sus1, Mir2),
    append(Cls1, Cls2, Classements), append([Sus1, Sus2, Mir1, Mir2], Suspendues),
    % sans axiome, les contraintes de classement n'excluent rien : elles ne sont pas posées (elles ne relient aucune composante)
    ( k_sortes:paire_disjointe(_, _, _) -> Compatibles = Classements ; Compatibles = [] ),
    graphe_de_la_notation(Unite, Lectures, Retenues, Graphe).

% g(Lectures, AretesDansUneLecture, AretesDansToutes, ClesSansSens) : les comptes de la notation
graphe_de_la_notation(Unite, Lectures, Retenues, g(NL, NU, NT, Sans)) :-
    nombre_de_lectures(Unite, NL),
    length(Retenues, NU),
    include({Lectures}/[E]>>forall(member(lecture(_, _, Ret, _), Lectures), memberchk(E, Ret)), Retenues, Toutes),
    length(Toutes, NT),
    findall(P, ( member(lecture(_, Pts, _, _), Lectures), member(pt(P, _, _, _, _), Pts), P = p(_, _, cle(_)) ), K0),
    sort(K0, Cles),
    include({Lectures}/[P]>>forall(( member(lecture(_, Pts2, _, _), Lectures), memberchk(pt(P, _, _, inventaire(Vs, _, _), _), Pts2) ),
                                   Vs == []), Cles, Sans).

% C-trad : les prémisses d'une arête retenue : l'appariement et les liens sens(Langue, Mot, Synset) qui la créent dans la
% lecture (tous les synsets communs, sous chacun des mots de la variante), chacun avec son statut
citer_arete(N, Att, FT, U, V, lex(en, Cat1, Vs1, Mots1), lex(fr, Cat2, Vs2, Mots2), [appariement(N, U, V)-FT|Liens]) :-
    ord_intersection(Vs1, Vs2, Communs),
    ( Communs \== [] -> true ; domain_error(arete_avec_un_sens_commun, U-V) ),
    findall(Lien,
            ( member(S, Communs), categorie_du_synset(S, Cat),
              member(L-Cat0-Mots, [en-Cat1-Mots1, fr-Cat2-Mots2]), Cat == Cat0, member(Mode-W, Mots),
              lien(Att, Mode, L, Cat, W, S, Lien) ),
            Ls),
    sort(Ls, Liens).

% --- les variantes admissibles (§ 4.8) --------------------------------------------------------------------------------------
% Une lecture choisit, pour chaque point et chaque mot plein qui n'est pas un point : un mot parmi les variantes (la forme et le
% lemme de l'analyse, tels qu'écrits et en minuscules, le mot retenu et, en anglais, les formes de base WordNet de la forme ;
% pour un composé ou une clé, le texte écrit et les suites d'une variante par jeton, jointes avec espace, avec trait d'union ou
% sans séparateur), un inventaire (à casse exacte : adaptateur_historique ; sans casse : k_sans_casse) et, pour chaque suite
% contiguë qui s'écrit comme un lemme de K, le découpage : la suite réunie en un sommet, s'il a un sens sous ce choix, ou ses
% jetons séparés. Une variante (mot × casse) sans aucun sens ne compte pas dès qu'une autre en a. Les choix de même effet (les
% mêmes sens) sont rassemblés en une alternative, dont les prémisses citent tous les mots.

mode_k(exacte, adaptateur_historique).
mode_k(sans, typage_k_sans_casse).

% les graphies d'un texte : tel qu'écrit et en minuscules
casses(Textes, Gs) :-
    findall(G, ( member(T, Textes), ( G = T ; downcase_atom(T, G) ) ), Gs0), sort(Gs0, Gs).

% les mots d'un jeton : la forme, le lemme et le mot retenu, aux deux casses ; en anglais, les formes de base WordNet de la forme ;
% en français, le singulier régulier de la forme (§ 4.8)
mots_du_jeton(L, F, Lm, W, Mots) :-
    casses([F, Lm, W], Cs),
    (   L == en
    ->  formes_de_base(F, Bs)
    ;   casses([F], Fs),
        findall(S, ( member(G, Fs), singulier_regulier(G, S) ), Bs0), sort(Bs0, Bs)
    ),
    ord_union(Cs, Bs, Mots).

mots_de_j(L, j(_, F, Lm, W, _, _, _), Mots) :- mots_du_jeton(L, F, Lm, W, Mots).

% les suites d'une variante par jeton, jointes avec espace, avec trait d'union ou sans séparateur
suites(L, Js, Mots) :-
    maplist(mots_de_j(L), Js, Listes),
    findall(M, ( maplist([Ms, X]>>member(X, Ms), Listes, Xs), jonction(Sep), atomic_list_concat(Xs, Sep, M) ), Ms0),
    sort(Ms0, Mots).

jonction(' ').
jonction('-').
jonction('').

mots_de_la_cle(L, lib(MotCle, cle(_, Reste, Js), _, _, _), Mots) :-
    ( Reste == '' -> Ts = [MotCle] ; Ts = [MotCle, Reste] ),
    casses(Ts, Cs),
    ( Js == [] -> Mots = Cs ; suites(L, Js, Ss), ord_union(Cs, Ss, Mots) ).

% un composé d'ancres : le texte qu'il couvre et les suites des variantes de ses jetons
mots_du_compose(L, lib(_, _, Net, Jetons, _), Ancres, Mots) :-
    maplist({Jetons}/[A, J]>>( memberchk(j(A, F, Lm, W, U, D, E), Jetons), J = j(A, F, Lm, W, U, D, E) ), Ancres, Js),
    findall(D-E, member(j(_, _, _, _, _, D, E), Js), DEs),
    pairs_keys_values(DEs, Ds, Es), min_list(Ds, D0), max_list(Es, E1), Lg is E1 - D0,
    sub_atom(Net, D0, Lg, _, Texte0), casses([Texte0], Cs), suites(L, Js, Ss), ord_union(Cs, Ss, Mots).

% l'occurrence d'un point dans un libellé : ses catégories et ses mots. La clé : ce que le libellé écrit après les
% deux-points ; un composé : le texte et ses jetons ; un mot : le jeton à son ancre (avec plusieurs libellés, seulement si
% c'est le même mot)
occurrence(L, cle(_), _, _, Lib, Cats, Mots) :- !, Lib = lib(_, cle(Cats, _, _), _, _, _), mots_de_la_cle(L, Lib, Mots).
occurrence(L, Ancres, _, _, Lib, [], Mots) :- is_list(Ancres), !, mots_du_compose(L, Lib, Ancres, Mots).
occurrence(L, A, Seul, Mot, lib(_, _, _, Jetons, _), Cats, Mots) :-
    memberchk(j(A, F, Lm, W, U, _, _), Jetons),
    ( Seul == oui -> true ; W == Mot ),
    ( categories_du_mot(U, Cats) -> true ; Cats = [] ),
    mots_du_jeton(L, F, Lm, W, Mots).

% un composé : une ancre en liste, ou une clé de plusieurs jetons (dans l'un de ses libellés)
compose(cle(_), Libs) :- !, member(lib(_, cle(_, _, [_, _|_]), _, _, _), Libs), !.
compose(A, _) :- is_list(A).

% les mots partagés (§ 4.4, P_pref) : un point d'en-tête hérité et le point identique ont le même choix : ses mots sont ceux du
% libellé de P et de toutes les notations qui le recopient ; de même pour les jetons d'un composé hérité, séparés.
% Partages : assoc h(P, L, A) -> m(Categories, Mots) ; j(P, L, Ancre) -> m(Categories, Mots)
mots_partages(Notations, Par, Partages) :-
    findall(K-M,
            ( member(n(N, P, Vars, Ids, libs(LibsEn, LibsFr), _, _), Notations),
              member(meme(p(N, L, A), p(P, L, A), _), Ids),
              ( L == en -> Libs = LibsEn ; Libs = LibsFr ),
              memberchk(var(p(N, L, A), L, _, W), Vars),
              ( Libs = [_] -> Seul = oui ; Seul = non ),
              apport_partage(P, L, A, Seul, W, Libs, Par, K, M) ),
            L0),
    sort(L0, L1), group_pairs_by_key(L1, G),
    maplist([K-Ms, K-m(Cats, Mots)]>>(
                findall(C, ( member(m(Cs, _), Ms), member(C, Cs) ), C0), sort(C0, Cats),
                findall(X, ( member(m(_, Xs), Ms), member(X, Xs) ), X0), sort(X0, Mots) ),
            G, Ps),
    list_to_assoc(Ps, Partages).

apport_partage(P, L, A, Seul, W, Libs, Par, K, M) :-
    libelles_de_l_en_tete(P, L, Par, LibsP),
    append(Libs, LibsP, Tous),
    (   K = h(P, L, A), M = m(Cats, Mots), member(Lib, Tous), occurrence(L, A, Seul, W, Lib, Cats, Mots)
    ;   is_list(A), member(X, A), K = j(P, L, X), M = m(Cats, Mots),
        member(lib(_, _, _, Jetons, _), Tous), memberchk(j(X, F, Lm, W2, U, _, _), Jetons),
        categories_du_mot(U, Cats), mots_du_jeton(L, F, Lm, W2, Mots)
    ).

% --- les découpages (§ 4.8, « Composé ») ------------------------------------------------------------------------------------
% toute suite contiguë de jetons d'un libellé dont une jonction est un lemme de K. Decoupages : assoc N-L-I -> [Ancres-Mots].
% Une suite de jetons d'un en-tête hérité vaut pour toutes les notations qui le recopient, avec les mots de toutes (même choix)
decoupages(Notations, Par, Decoupages) :-
    findall((N-L-I)-h(P, Lib),
            ( member(n(N, P, _, _, libs(LibsEn, LibsFr), _, _), Notations),
              member(L-Libs, [en-LibsEn, fr-LibsFr]), nth1(I, Libs, Lib) ),
            Libelles),
    Libelles \== [],
    maplist([(N-L-I)-h(P, Lib), (N-L-I)-d(P, Lib, Suites)]>>suites_du_libelle(L, Lib, Suites), Libelles, Lus),
    findall((P-L)-herite(N),
            ( member(n(N, P, _, Ids, _, _, _), Notations), member(meme(p(N, L, _), p(P, L, _), _), Ids) ),
            H0),
    sort(H0, Herites),
    pairs_keys(Herites, PL0), sort(PL0, PLs),
    findall((P-L)-Suite, ( member(P-L, PLs), suite_d_en_tete(Herites, Lus, Par, P, L, Suite) ), E0),
    sort(E0, E1), group_pairs_by_key(E1, EG),
    list_to_assoc(EG, EnTetes),
    maplist(decoupages_du_libelle(Herites, EnTetes), Lus, Paires),
    list_to_assoc(Paires, Decoupages).

suites_du_libelle(L, lib(_, _, _, Jetons, _), Suites) :-
    findall(j(Lieu, Rang, A, Mots), ( member(J, Jetons), J = j(A, _, _, _, _, _, _), lieu_et_rang(A, Lieu, Rang),
                                      mots_de_j(L, J, Mots) ), Js),
    typage_composes:suites_composees(L, Js, Refs),
    maplist(avec_ses_mots(L, Jetons), Refs, Suites).

lieu_et_rang(A, Lieu, Rang) :-
    atomic_list_concat(Parties, '_', A), append(Lieu, [R], Parties), atom_number(R, Rang), !.

avec_ses_mots(L, Jetons, Ancres, Ancres-Mots) :- mots_de_la_suite(L, Jetons, Ancres, Mots).
mots_de_la_suite(L, Jetons, Ancres, Mots) :-
    maplist({Jetons}/[A, J]>>( memberchk(j(A, F, Lm, W, U, D, E), Jetons), J = j(A, F, Lm, W, U, D, E) ), Ancres, Js),
    suites(L, Js, Mots).

% une suite de l'en-tête P (jetons de sa partie 1), relevée dans son libellé ou dans celui d'une notation qui le recopie
suite_d_en_tete(Herites, Lus, Par, P, L, Ancres-Mots) :-
    libelles_de_l_en_tete(P, L, Par, LibsP),
    ancres_de_la_partie_1(LibsP, AncresP),
    (   member(Lib, LibsP), suites_du_libelle(L, Lib, Suites)
    ;   member((P-L)-herite(N), Herites), member((N-L-_)-d(_, _, Suites), Lus) ),
    member(Ancres-Mots, Suites), forall(member(A, Ancres), ord_memberchk(A, AncresP)).

ancres_de_la_partie_1(Libs, Ancres) :-
    findall(A, ( member(lib(_, _, _, Jetons, _), Libs), member(j(A, _, _, _, _, _, _), Jetons), sub_atom(A, 0, _, _, p_) ),
            As0),
    sort(As0, Ancres).

decoupages_du_libelle(Herites, EnTetes, (N-L-I)-d(P, Lib, Propres), (N-L-I)-Suites) :-
    Lib = lib(_, _, _, Jetons, _),
    (   memberchk((P-L)-herite(N), Herites), get_assoc(P-L, EnTetes, DuTete)
    ->  include({Jetons}/[As-_]>>forall(member(A, As), memberchk(j(A, _, _, _, _, _, _), Jetons)), DuTete, Recues)
    ;   Recues = [] ),
    append(Propres, Recues, Toutes0), sort(1, @=<, Toutes0, Toutes), group_pairs_by_key(Toutes, G),
    maplist([As-Mss, As-Mots]>>( append(Mss, Ms0), sort(Ms0, Mots) ), G, Suites).

% les jetons de l'en-tête lui-même (P) : le texte de sa partie 1 et tous ses jetons, sans clé
libelles_de_l_en_tete(P, L, Par, Libs) :-
    libelles_de(P, L, Groupes),
    parentheses_du_libelle(P, L, Par, As),
    maplist(libelle_de_l_en_tete(L, As), Groupes, Libs).
libelle_de_l_en_tete(L, As, Parties, lib('', cle([], '', []), Net1, Jetons, [])) :-
    memberchk(p(1, Net1, _, Ph1), Parties), phrases_jetons(Ph1, 1, Js1),
    findall(J, ( member(p(R, _, Ms, Ph), Parties), jetons_hors_tete(R, Ms, Ph, As, J) ), Js2),
    append(Js1, Js2, Js),
    maplist(jeton_du_graphe(L), Js, Jetons0), sort(Jetons0, Jetons).

% --- l'unité d'une notation : ses emplacements ------------------------------------------------------------------------------
% u(N, unite(N, Emplacements, Graphes, Identifications), Points). Graphes : points (le graphe des seuls points), c(I, J) (le
% graphe complet de chaque couple de libellés en, fr) et, quand une langue en a plusieurs, u (leur réunion) : une arête entre
% deux points est retenue si elle est vitale dans chacun (§ 4.7, « Sommet sans point », « Plusieurs libellés »)
unite_de_la_notation(Config, Partages, Decoupages, n(N, P, Vars, Ids, libs(LibsEn, LibsFr), _, _), u(N, Unite, Vars),
                     C0, C) :-
    length(LibsEn, NEn), length(LibsFr, NFr),
    ( ( NEn > 1 -> true ; NFr > 1 ) -> Multi = oui ; Multi = non ),
    findall(c(I, J), ( between(1, NEn, I), between(1, NFr, J) ), Cs),
    ( Multi == oui -> G0 = [u] ; G0 = [] ),
    append([[points], Cs, G0], Graphes),
    Ctx = ctx(Config, N, P, Ids, Multi, Graphes, Partages),
    structure_de_la_langue(en, N, Vars, LibsEn, Multi, StEn),
    structure_de_la_langue(fr, N, Vars, LibsFr, Multi, StFr),
    emplacements_de_la_langue(Ctx, en, Vars, LibsEn, StEn, EmplEn, C0, C1),
    emplacements_de_la_langue(Ctx, fr, Vars, LibsFr, StFr, EmplFr, C1, C2),
    emplacements_des_decoupages(Ctx, en, Decoupages, StEn, DecEn, C2, C3),
    emplacements_des_decoupages(Ctx, fr, Decoupages, StFr, DecFr, C3, C),
    append([EmplEn, EmplFr, DecEn, DecFr], Empls0), sort(Empls0, Empls),
    Unite = unite(N, Empls, Graphes, Ids).

% la structure des libellés d'une langue, fixée par l'analyse (indépendante des lectures) : pour chaque libellé I, les points
% qui y ont une occurrence (presents) ou y sont retrouvés par leur mot, les mots pleins libres, et la clé sans point.
% lib(I, Lib, Occurrences, Libres, CleSansPoint) : Occurrences = [o(P, Source)], Source = ancre | retrouve(Jetons) | cle
% les points sont ceux de la notation elle-même (ceux de l'en-tête P n'ont pas de sommet)
structure_de_la_langue(L, N, Vars, Libs, Multi, St) :-
    findall(o(Pt, Cat, W), ( member(var(Pt, L, Cat, W), Vars), Pt = p(N, L, _) ), Points),
    length(Libs, NL), numlist_ou_vide(NL, Is),
    maplist(structure_du_libelle(Multi, Points), Is, Libs, St).

numlist_ou_vide(0, []) :- !.
numlist_ou_vide(N, Is) :- numlist(1, N, Is).

structure_du_libelle(Multi, Points, I, Lib, lib(I, Lib, Occurrences, Libres, CleSansPoint)) :-
    Lib = lib(MotCle, cle(_, _, _), _, _, Mots),
    cle_du_libelle(Lib, Cle),
    ( Cle == sans -> Mots1 = Mots ; exclude(dans_la_cle, Mots, Mots1) ),
    (   Multi == non -> Presents = Points ; include(present_dans(MotCle, Mots), Points, Presents) ),
    ancres_des_points(Presents, Couvertes),
    exclude(couvert(Couvertes), Mots1, Libres0),
    ( Cle == sans -> Occ0 = [] ; Occ0 = [MotCle] ),
    (   Multi == non
    ->  Retrouves = [], Libres = Libres0, CleSansPoint = sans
    ;   ord_subtract(Points, Presents, Absents),
        foldl(retrouver, Absents, Rs0, Libres0-Occ0, Libres-Reste), append(Rs0, Retrouves),
        % la clé de ce libellé, quand elle n'est l'occurrence d'aucun point, reste un sommet
        ( Reste = [W], \+ memberchk(o(p(_, _, cle(_)), _, W), Presents) -> CleSansPoint = cle(W) ; CleSansPoint = sans )
    ),
    findall(o(Pt, ancre), member(o(Pt, _, _), Presents), O1),
    findall(o(Pt, S), member(r(Pt, S), Retrouves), O2),
    append(O1, O2, Occurrences).

cle_du_libelle(lib(_, cle(_, Reste, Js), _, _, _), Cle) :- ( Reste == '', Js == [] -> Cle = sans ; Cle = avec ).

dans_la_cle(tok(_, _, _, oui, _)).

present_dans(MotCle, _, o(p(_, _, cle(_)), _, W)) :- !, W == MotCle.
present_dans(_, Mots, o(p(_, _, A), Cat, W)) :-
    ( is_list(A) -> forall(member(X, A), memberchk(tok(X, _, _, _, _), Mots))
    ; member(tok(A, Cats, W, _, _), Mots), memberchk(Cat, Cats) ), !.

% un point absent du libellé, retrouvé par son mot : la clé du libellé, ou un mot libre égal
retrouver(o(P, Cat, W), Retrouve, Libres0-Occ0, Libres-Occ) :-
    (   P \= p(_, _, cle(_)), Cat == n, Occ0 = [W] -> Retrouve = [r(P, cle)], Libres = Libres0, Occ = []
    ;   selectchk_mot(Cat, W, Libres0, Tok, Libres1)
    ->  Retrouve = [r(P, mot(Tok))], Libres = Libres1, Occ = Occ0
    ;   Retrouve = [], Libres = Libres0, Occ = Occ0
    ).

selectchk_mot(Cat, W, [T|Ts], Tok, Reste) :-
    (   T = tok(_, Cats, W0, _, _), W0 == W, memberchk(Cat, Cats) -> Tok = T, Reste = Ts
    ;   Reste = [T|R1], selectchk_mot(Cat, W, Ts, Tok, R1)
    ).

% les ancres couvertes par les points (la clé à part)
ancres_des_points(Points, Ancres) :-
    findall(X, ( member(o(P, _, _), Points), P = p(_, _, A), A \= cle(_), ( is_list(A) -> member(X, A) ; X = A ) ), As0),
    sort(As0, Ancres).

couvert(Ancres, tok(A, _, _, _, _)) :- ord_memberchk(A, Ancres).

% les emplacements d'une langue : un par point, un par mot libre (le même mot dans deux libellés : un seul), un par clé sans point
emplacements_de_la_langue(_, _, _, [], _, [], C, C) :- !.
emplacements_de_la_langue(Ctx, L, Vars, Libs, St, Empls, C0, C) :-
    Ctx = ctx(_, N, _, _, _, _, _),
    findall(var(Pt, L, Cat, W), ( member(var(Pt, L, Cat, W), Vars), Pt = p(N, L, _) ), PointsN),
    foldl(emplacement_du_point(Ctx, L, Libs, St), PointsN, E1, C0, C1),
    findall(T-I, ( member(lib(I, _, _, Libres, _), St), member(T, Libres) ), TI0), sort(TI0, TI), group_pairs_by_key(TI, TG),
    foldl(emplacement_du_mot(Ctx, L), TG, E2, C1, C2),
    findall(W-I, member(lib(I, _, _, _, cle(W)), St), CI0), sort(CI0, CI), group_pairs_by_key(CI, CG),
    foldl(emplacement_de_la_cle_sans_point(Ctx, L, Libs, St), CG, E3, C2, C),
    append([E1, E2, E3], Empls).

cote_de(en, a).
cote_de(fr, b).

% les graphes qui portent un sommet d'un libellé : les graphes complets de ses couples, et la réunion
graphes_du_libelle(ctx(_, _, _, _, _, Graphes, _), en, I, Gs) :- findall(c(I, J), member(c(I, J), Graphes), Gs0),
    ( memberchk(u, Graphes) -> Gs = [u|Gs0] ; Gs = Gs0 ).
graphes_du_libelle(ctx(_, _, _, _, _, Graphes, _), fr, J, Gs) :- findall(c(I, J), member(c(I, J), Graphes), Gs0),
    ( memberchk(u, Graphes) -> Gs = [u|Gs0] ; Gs = Gs0 ).

% un point : ses variantes, sur toutes ses occurrences ; son point identique (en-tête hérité) a le même emplacement
emplacement_du_point(Ctx, L, Libs, St, var(Pt, L, Cat, W), empl(Cle, Partage, Alts), C0, C) :-
    Ctx = ctx(Config, N, P, Ids, Multi, _, Partages),
    Pt = p(N, L, A),
    (   memberchk(meme(Pt, Pid, _), Ids)
    ->  Cle = h(P, L, A), Partage = partagee, Points = [Pt, Pid],
        ( get_assoc(Cle, Partages, m(Cats0, Mots0)) -> true ; existence_error(mots_partages, Cle) )
    ;   Cle = Pt, Partage = propre, Points = [Pt],
        ( Libs = [_] -> Seul = oui ; Seul = non ),
        findall(m(Cs, Ms), ( member(lib(_, Lib, Occs, _, _), St), member(o(Pt, Source), Occs),
                             mots_de_l_occurrence(L, A, Seul, W, Lib, Source, Cs, Ms) ), Occs0),
        findall(Cx, ( member(m(Cs, _), Occs0), member(Cx, Cs) ), Cats0),
        findall(Mx, ( member(m(_, Ms), Occs0), member(Mx, Ms) ), Mots0)
    ),
    ( compose(A, Libs) -> Compose = oui ; Compose = non ),
    ( Compose == oui -> toute_categorie([Cat|Cats0], Cats) ; sort([Cat|Cats0], Cats) ),
    sort([W|Mots0], Mots),
    positions_du_point(L, Pt, St, Positions),
    options_du_point(Config, L, Cat, Cats, Mots, Options, C0, C1),
    % les graphes du point : ceux des libellés où il a une occurrence, et la réunion (tous les points)
    findall(G, ( member(lib(I, _, Occs, _, _), St), memberchk(o(Pt, _), Occs), graphes_du_libelle(Ctx, L, I, Gs), member(G, Gs) ),
            Gs0),
    ( Multi == oui -> sort([u|Gs0], Graphes) ; sort(Gs0, Graphes) ),
    cote_de(L, Cote),
    Sommet = sommet(Pt, Cote, Graphes, Positions),
    (   Compose == oui
    ->  jetons_du_compose(Ctx, L, Pt, Partage, St, SousEmpls, C1, C),
        findall(Alt, ( member(O, Options), alternative_composee(O, Points, L, Cat, Sommet, SousEmpls, Alt) ), Alts0)
    ;   findall(Alt, ( member(O, Options), alternative_simple(O, Points, L, Cat, Sommet, Alt) ), Alts0),
        C = C1
    ),
    sort(Alts0, Alts).

% un composé est cherché sous toute catégorie (§ 4.8) ; les adverbes (r) n'ont pas de sens français, donc pas d'arête
toute_categorie(Cats0, Cats) :- sort([a, n, r, v|Cats0], Cats).

% les positions qu'occupe un point, sur ses occurrences : pos(Langue, Libelle, Ancre)
positions_du_point(L, Pt, St, Positions) :-
    Pt = p(_, _, A),
    findall(pos(L, I, X),
            ( member(lib(I, Lib, Occs, _, _), St), member(o(Pt, Source), Occs), ancre_de_l_occurrence(Source, A, Lib, X) ),
            Ps0),
    sort(Ps0, Positions).

ancre_de_l_occurrence(ancre, A, Lib, X) :- !,
    ( A = cle(_) -> ancre_de_la_cle(Lib, X) ; is_list(A) -> member(X, A) ; X = A ).
ancre_de_l_occurrence(cle, _, Lib, X) :- ancre_de_la_cle(Lib, X).
ancre_de_l_occurrence(mot(tok(X, _, _, _, _)), _, _, X).

ancre_de_la_cle(lib(_, cle(_, _, Js), _, _, _), X) :- member(j(X, _, _, _, _, _, _), Js).

mots_de_l_occurrence(L, A, Seul, W, Lib, ancre, Cats, Mots) :- occurrence(L, A, Seul, W, Lib, Cats, Mots).
mots_de_l_occurrence(L, _, _, _, Lib, cle, Cats, Mots) :-
    Lib = lib(_, cle(Cats, _, _), _, _, _), mots_de_la_cle(L, Lib, Mots).
mots_de_l_occurrence(L, _, _, _, lib(_, _, _, Jetons, _), mot(tok(A, Cats, _, _, _)), Cats, Mots) :-
    memberchk(j(A, F, Lm, W, _, _, _), Jetons), mots_du_jeton(L, F, Lm, W, Mots).

% opt(Sens, SensComplets, Inventaire, Mots) : les choix (mode, mot) de même effet. Sens : sous la catégorie du point (son
% domaine) ; SensComplets : aussi sous les catégories des jetons qu'il couvre (son sommet dans un graphe complet)
options_du_point(Config, L, Cat, Cats, Mots, Options, C0, C) :-
    findall(Mode-W, ( member(W, Mots), mode_k(Mode, _) ), Choix),
    foldl(option_du_choix(Config, L, Cat, Cats), Choix, Paires, C0, C),
    keysort(Paires, Ps), group_pairs_by_key(Ps, G),
    findall(opt(S, SC, Inv, Ms), member(k(S, SC, Inv)-Ms, G), Toutes),
    % § 4.8 : une variante (mot × casse) sans aucun sens dans K ne compte pas si une autre en a
    include([opt(_, SC0, _, _)]>>(SC0 \== []), Toutes, AvecSens),
    ( AvecSens == [] -> Options = Toutes ; Options = AvecSens ).

option_du_choix(Config, L, Cat, Cats, Mode-W, k(S, SC, Inv)-(Mode-W), C0, C) :-
    inventaire_memo(Config.clotures, Mode, L, Cat, W, S, Inv, C0, C1),
    sens_des_categories(Mode, L, Cats, W, SC, C1, C).

sens_des_categories(Mode, L, Cats, W, S, C0, C) :-
    foldl({Mode, L, W}/[Cat, S0-A0, S1-A1]>>( sens_memo(Mode, L, Cat, W, Sc, A0, A1), ord_union(S0, Sc, S1) ), Cats, []-C0, S-C).

% la clé d'un composé : le composé, s'il a un sens (un sommet), ou ses jetons séparés ; une valeur sans sens : les jetons
alternative_composee(opt(S, SC, Inv, Ms), Points, L, Cat, Sommet, Sous, alt(Cle, Apports, SousEmpls)) :-
    Sommet = sommet(_, _, _, Positions),
    (   SC \== [], Cle = compose(S, SC, Inv), SousEmpls = [],
        apports_du_point(opt(S, SC, Inv, Ms), Points, L, Cat, Ps),
        apports_des_sommets(Sommet, S, SC, Vs), append([Ps, Vs, [bloc(Positions)]], Apports)
    ;   Cle = separes(S, SC, Inv), SousEmpls = Sous,
        apports_du_point(opt(S, SC, Inv, Ms), Points, L, Cat, Apports)
    ).

alternative_simple(opt(S, SC, Inv, Ms), Points, L, Cat, Sommet, alt(mot(S, SC, Inv), Apports, [])) :-
    apports_du_point(opt(S, SC, Inv, Ms), Points, L, Cat, Ps),
    apports_des_sommets(Sommet, S, SC, Vs), append(Ps, Vs, Apports).

apports_des_sommets(sommet(Pt, Cote, Graphes, Positions), S, SC, [sommet(points, Cote, Pt, S, Positions)|Vs]) :-
    findall(sommet(G, Cote, Pt, SC, Positions), member(G, Graphes), Vs).

% les apports d'un point et de son identique : l'inventaire de la lecture et ses prémisses (les faits sens/4 de chacun des mots
% de l'alternative, et leur clôture)
apports_du_point(opt(S, _, Inv, Ms), Points, L, Cat, Apports) :-
    findall(Pr, ( member(Mode-W, Ms), premisse_de_l_inventaire(Mode, L, Cat, W, S, Inv, Pr) ), Pr0), sort(Pr0, Prs),
    findall(point(P, L, Cat, inventaire(S, Inv, Prs), lex(L, Cat, S, Ms)), member(P, Points), Apports).

premisse_de_l_inventaire(Mode, L, Cat, W, S, Inv, Pr) :-
    mode_k(Mode, K),
    (   member(Sy, S), Pr = sens(L, Cat, W, Sy)-F,
        ( K:fondement(sens(L, Cat, W, Sy), F) -> true ; existence_error(fondement, sens(L, Cat, W, Sy)) )
    ;   Inv = clos(FC), Pr = exhaustif(sens(L, Cat, W))-FC
    ).

% les jetons d'un composé, quand il est séparé : un sous-emplacement par jeton (le mot plein) ; le point composé n'est alors
% pas un sommet
jetons_du_compose(Ctx, L, Pt, Partage, St, Empls, C0, C) :-
    Ctx = ctx(_, N, P, _, _, _, Partages),
    Pt = p(N, L, A),
    findall(Cle-(I-T),
            ( member(lib(I, lib(_, _, _, _, Mots), Occs, _, _), St), memberchk(o(Pt, _), Occs),
              member(T, Mots), T = tok(X, _, _, K, _),
              ( A = cle(_) -> K == oui ; memberchk(X, A) ),
              ( Partage == partagee -> Cle = j(P, L, X) ; Cle = t(N, L, I, T) ) ),
            L0),
    sort(L0, L1), group_pairs_by_key(L1, G0),
    % un composé hérité : les mêmes sous-emplacements dans chaque notation, un par ancre qui est un mot plein quelque part
    (   Partage == partagee
    ->  findall(j(P, L, X), ( member(X, A), get_assoc(j(P, L, X), Partages, _) ), Cles)
    ;   pairs_keys(G0, Cles)
    ),
    foldl(emplacement_du_jeton(Ctx, L, G0), Cles, Empls, C0, C).

emplacement_du_jeton(Ctx, L, G, Cle, empl(Cle, Partage, Alts), C0, C) :-
    Ctx = ctx(Config, _, _, _, _, _, Partages),
    ( memberchk(Cle-Occs, G) -> true ; Occs = [] ),
    (   Cle = j(_, _, _)
    ->  Partage = partagee, get_assoc(Cle, Partages, m(Cats, Mots))
    ;   Partage = propre, Cle = t(_, _, _, tok(_, Cats, W, _, _)), mots_du_mot_libre(Occs, W, Cats, Mots)
    ),
    options_du_mot(Config, L, Cats, Mots, SCs, C0, C),
    findall(G1, ( member(I-_, Occs), graphes_du_libelle(Ctx, L, I, Gs), member(G1, Gs) ), Gs0), sort(Gs0, Graphes),
    cote_de(L, Cote),
    findall(alt(mot(SC), Vs, []),
            ( member(SC, SCs),
              findall(sommet(G2, Cote, tok(X), SC, Ps),
                      ( member(_-tok(X, _, _, _, _), Occs), positions_du_jeton(L, Occs, X, Ps), member(G2, Graphes) ), Vs0),
              sort(Vs0, Vs) ),
            Alts).

positions_du_jeton(L, Occs, X, Positions) :-
    findall(pos(L, I, X), member(I-tok(X, _, _, _, _), Occs), Ps0), sort(Ps0, Positions).

mots_du_mot_libre(Occs, _, _, Mots) :-
    findall(M, ( member(_-tok(_, _, _, _, Ms), Occs), member(M, Ms) ), M0), sort(M0, Mots).

% les choix d'un mot qui n'est pas un point : un par ensemble de sens distinct
options_du_mot(_, L, Cats, Mots, SCs, C0, C) :-
    findall(Mode-W, ( member(W, Mots), mode_k(Mode, _) ), Choix),
    foldl({L, Cats}/[Mode-W, S, A0, A1]>>sens_des_categories(Mode, L, Cats, W, S, A0, A1), Choix, S0, C0, C),
    sort(S0, Toutes),
    % § 4.8 : une variante sans aucun sens ne compte pas si une autre en a
    ( Toutes = [[], _|_] -> Toutes = [_|SCs] ; SCs = Toutes ).

emplacement_du_mot(Ctx, L, Tok-Is, empl(t(N, L, Tok), propre, Alts), C0, C) :-
    Ctx = ctx(Config, N, _, _, _, _, _),
    Tok = tok(A, Cats, _, _, Mots),
    options_du_mot(Config, L, Cats, Mots, SCs, C0, C),
    findall(G, ( member(I, Is), graphes_du_libelle(Ctx, L, I, Gs), member(G, Gs) ), Gs0), sort(Gs0, Graphes),
    cote_de(L, Cote),
    findall(pos(L, I, A), member(I, Is), Positions),
    findall(alt(mot(SC), Vs, []),
            ( member(SC, SCs), findall(sommet(G1, Cote, tok(A), SC, Positions), member(G1, Graphes), Vs) ),
            Alts).

% la clé d'un libellé qui n'est l'occurrence d'aucun point : un sommet ; composée, elle se découpe comme les autres
emplacement_de_la_cle_sans_point(Ctx, L, _, St, W-Is, empl(c(N, L, W), propre, Alts), C0, C) :-
    Ctx = ctx(Config, N, _, _, _, _, _),
    findall(m(Cats, Mots), ( member(I, Is), memberchk(lib(I, Lib, _, _, _), St),
                             Lib = lib(_, cle(Cats, _, _), _, _, _), mots_de_la_cle(L, Lib, Mots) ), Ms),
    ( member(I0, Is), memberchk(lib(I0, lib(_, cle(_, _, [_, _|_]), _, _, _), _, _, _), St) -> Compose = oui ; Compose = non ),
    findall(Cx, ( member(m(Cs, _), Ms), member(Cx, Cs) ), C1),
    ( Compose == oui -> toute_categorie(C1, Cats1) ; sort(C1, Cats1) ),
    findall(Mx, ( member(m(_, Xs), Ms), member(Mx, Xs) ), X1), sort(X1, Mots1),
    options_du_mot(Config, L, Cats1, Mots1, SCs, C0, C1b),
    findall(pos(L, I, X), ( member(I, Is), memberchk(lib(I, Lib, _, _, _), St), ancre_de_la_cle(Lib, X) ), Pos0),
    sort(Pos0, Positions),
    findall(G, ( member(I, Is), graphes_du_libelle(Ctx, L, I, Gs), member(G, Gs) ), Gs0), sort(Gs0, Graphes),
    cote_de(L, Cote),
    findall(t(N, L, I, T)-(I-T),
            ( member(I, Is), memberchk(lib(I, lib(_, cle(_, _, [_, _|_]), _, _, Mots), _, _, _), St),
              member(T, Mots), dans_la_cle(T) ),
            L0),
    sort(L0, L1), group_pairs_by_key(L1, G0), pairs_keys(G0, Cles),
    foldl(emplacement_du_jeton(Ctx, L, G0), Cles, Sous, C1b, C),
    findall(Alt,
            ( member(SC, SCs),
              (   SC \== [], findall(sommet(G1, Cote, tok(cle(W)), SC, Positions), member(G1, Graphes), Vs0),
                  ( Compose == oui -> append(Vs0, [bloc(Positions)], Vs) ; Vs = Vs0 ),
                  Alt = alt(compose(SC), Vs, [])
              ;   ( Sous == [] -> SC == [], Alt = alt(mot([]), [], []) ; Alt = alt(separes(SC), [], Sous) )
              ) ),
            Alts0),
    sort(Alts0, Alts).

% les découpages d'une langue : par libellé, les suites qui ne sont pas déjà un composé de point ou de clé ; celles qui se
% chevauchent forment un groupe, dont une lecture choisit des suites disjointes (ou aucune). Une suite choisie est un sommet
% (sens de toute catégorie) qui remplace les sommets de ses jetons
emplacements_des_decoupages(Ctx, L, Decoupages, St, Empls, C0, C) :-
    Ctx = ctx(_, N, _, _, _, _, _),
    findall(I-Groupe,
            ( member(lib(I, Lib, Occs, _, _), St), get_assoc(N-L-I, Decoupages, Suites0),
              exclude(deja_compose(Lib, Occs), Suites0, Suites), groupes_chevauchants(Suites, Groupes),
              member(Groupe, Groupes) ),
            IGs),
    foldl(emplacement_du_groupe(Ctx, L), IGs, Empls, C0, C).

deja_compose(Lib, Occs, Ancres-_) :-
    (   member(o(p(_, _, A), _), Occs), is_list(A), msort(A, S), msort(Ancres, S)
    ;   Lib = lib(_, cle(_, _, [_, _|_]), _, _, _), findall(X, ancre_de_la_cle(Lib, X), Xs), msort(Xs, S), msort(Ancres, S)
    ), !.

groupes_chevauchants([], []).
groupes_chevauchants([S|Ss], [G|Gs]) :- etendre_groupe([S], Ss, G, Reste), groupes_chevauchants(Reste, Gs).
etendre_groupe(G0, Ss, G, Reste) :-
    partition({G0}/[S]>>( member(T, G0), chevauche(S, T) ), Ss, Lies, Autres),
    (   Lies == [] -> sort(G0, G), Reste = Autres ; append(G0, Lies, G1), etendre_groupe(G1, Autres, G, Reste) ).
chevauche(A-_, B-_) :- member(X, A), memberchk(X, B), !.

emplacement_du_groupe(Ctx, L, I-Groupe, empl(dec(N, L, I, Cle), propre, Alts), C0, C) :-
    Ctx = ctx(_, N, _, _, _, _, _),
    pairs_keys(Groupe, Cle),
    foldl(emplacement_d_une_suite(Ctx, L, I), Groupe, Empls, C0, C),
    pairs_keys_values(Paires, Groupe, Empls),
    findall(alt(dec(Choisies), [], Sous),
            ( disjointes(Paires, Choix), pairs_keys_values(Choix, Suites, Sous), pairs_keys(Suites, Choisies) ),
            Alts0),
    sort(Alts0, Alts).

% les ensembles de suites deux à deux disjointes du groupe, l'ensemble vide compris
disjointes([], []).
disjointes([S-E|Ps], [S-E|R]) :-
    exclude({S}/[T-_]>>chevauche(S, T), Ps, Compatibles), disjointes(Compatibles, R).
disjointes([_|Ps], R) :- disjointes(Ps, R).

emplacement_d_une_suite(Ctx, L, I, Ancres-Mots, empl(suite(N, L, I, Ancres), propre, Alts), C0, C) :-
    Ctx = ctx(Config, N, _, _, _, _, _),
    toute_categorie([], Cats),
    options_du_mot(Config, L, Cats, Mots, SCs, C0, C),
    graphes_du_libelle(Ctx, L, I, Graphes),
    cote_de(L, Cote),
    findall(pos(L, I, X), member(X, Ancres), Positions),
    findall(alt(mot(SC), [fusion(Positions, [points|Graphes], Vs)], []),
            ( member(SC, SCs), findall(sommet(G, Cote, tok(suite(I, Ancres)), SC), member(G, Graphes), Vs) ),
            Alts).

% --- les libellés d'une notation pour le graphe -----------------------------------------------------------------------------
% les libellés d'une notation dans une langue : [lib(MotDeLaCle, cle(Categories, TexteApresLesDeuxPoints, JetonsDeLaCle),
% Texte1, Jetons, Mots)] ; Jetons : tous les jetons, j(Ancre, Forme, Lemme, Mot, Etiquette, Debut, Fin), forme et lemme tels
% qu'écrits ; Mots : tous les mots pleins, tok(Ancre, Categories, Mot, DansLaCle, Variantes) ; Texte1 : le texte de la
% partie 1. Un seul libellé : le mot de la clé est celui du point de la clé
libelles_du_graphe(N, L, Par, MotCle, Libs) :-
    libelles_de(N, L, Groupes), Groupes \== [],
    parentheses_du_libelle(N, L, Par, As),
    maplist(libelle_du_graphe(L, As, MotCle, Groupes), Groupes, Libs).

libelle_du_graphe(L, As, MotCle0, Groupes, Parties, lib(MotCle, Cle, Net1, Jetons, Mots)) :-
    (   Groupes = [_] -> MotCle = MotCle0 ; mot_cle_du_libelle(L, Parties, mot(MotCle, _)) ),
    ( cle_du_groupe(Parties, Rc, B, NetCle) -> true ; Rc = 0, B = 0, NetCle = '' ),
    memberchk(p(1, Net1, _, Ph1), Parties), phrases_jetons(Ph1, 1, Js1),
    findall(J, ( member(p(R, _, Ms, Ph), Parties), jetons_hors_tete(R, Ms, Ph, As, J) ), Js2),
    append(Js1, Js2, Js),
    maplist(jeton_du_graphe(L), Js, Jetons0), sort(Jetons0, Jetons),
    findall(tok(A, Cats, W, K, Vs),
            ( member(J, Js), mot_plein(L, J, Cats, W, Vs), ancre_jeton(J, A),
              ( apres_la_cle(Rc, B, J) -> K = oui ; K = non ) ),
            Mots0),
    sort(Mots0, Mots),
    cle_du_libelle_lu(Rc, B, NetCle, Js, L, MotCle, Cle).

jeton_du_graphe(L, J, j(A, F, Lm, W, U, D, E)) :-
    J = mot(_, F, Lm, U, _, _, _, D, E),
    ancre_jeton(J, A),
    (   lemme(L, J, W) -> true ; domain_error(mot_a_lemme, J) ).

% la clé d'un libellé : le texte écrit après les deux-points et ses jetons (ponctuation exceptée) ; une clé d'un seul jeton
% prend aussi les catégories de ce jeton
cle_du_libelle_lu(0, _, _, _, _, _, cle([n], '', [])) :- !.
cle_du_libelle_lu(Rc, B, NetCle, Js, L, _, cle(Cats, Reste, Cles)) :-
    A is B + 1, sub_atom(NetCle, A, _, 0, Reste0), normalize_space(atom(Reste), Reste0),
    include({Rc, B}/[J]>>( apres_la_cle(Rc, B, J), J = mot(_, _, _, U0, _, _, _, _, _), U0 \== 'PUNCT' ), Js, JsCle),
    maplist(jeton_du_graphe(L), JsCle, Cles),
    (   Cles = [j(_, _, _, _, U, _, _)], categories_du_mot(U, Cs) -> ord_union([n], Cs, Cats) ; Cats = [n] ).

apres_la_cle(1, B, mot(_-_, _, _, _, _, _, _, S, _)) :- !, S > B.
apres_la_cle(Rc, B, mot(a(r(Rc), _, _), _, _, _, _, _, _, S, _)) :- S > B.

% les mots pleins (§ 4.7), les catégories sous lesquelles un mot qui n'est pas un point cherche ses sens, son mot (celui que
% les définitions actuelles emploient) et ses variantes (§ 4.8)
mot_plein(L, J, Cats, W, Vs) :-
    J = mot(_, F, Lm, U, _, _, _, _, _),
    categories_du_mot(U, Cats),
    downcase_atom(F, F1), downcase_atom(Lm, Lm1), \+ autre(F1), \+ autre(Lm1),
    (   lemme(L, J, W) -> true ; domain_error(mot_a_lemme, J) ),
    \+ autre(W),
    mots_du_jeton(L, F, Lm, W, Vs).

categories_du_mot('NOUN', [n]).
categories_du_mot('PROPN', [n]).
categories_du_mot('VERB', [a, v]).
categories_du_mot('ADJ', [a]).
categories_du_mot('NUM', [a, n]).

autre(W) :- memberchk(W, [other, others, autre, autres]).

categorie_du_synset(S, Cat) :- P is S // 100000000, ( prefixe_de_categorie(P, Cat) -> true ; domain_error(synset, S) ).
prefixe_de_categorie(1, n).
prefixe_de_categorie(2, v).
prefixe_de_categorie(3, a).

lien(Att, Mode, L, Cat, W, S, sens(L, W, S)-F) :-
    mode_k(Mode, K),
    (   K:fondement(sens(L, Cat, W, S), FK) -> true ; existence_error(fondement, sens(L, Cat, W, S)) ),
    (   FK = attestee(_) -> F = FK
    ;   attestation_du_lien(Att, L, Cat, W, S, Regle, Temoins) -> F = atteste(Regle, Temoins)
    ;   source_du_lien(FK, Source), F = hypothese(lien_non_atteste, Source, [])
    ).

source_du_lien(hypothese(_, Source, _), Source) :- !.
source_du_lien(postulat(_, Source), Source) :- !.
source_du_lien(F, _) :- domain_error(fondement_de_lien, F).

% l'attestation porte sur (Langue, clé du mot, concept du pivot nominal) ; seuls les noms sont dans son périmètre (accord 0.1)
attestation_du_lien(att(Regle, Assoc), L, n, W, S, Regle, Temoins) :-
    S // 100000000 =:= 1,
    O is S - 100000000, format(atom(C), 'wn30:~|~`0t~d~8+-n', [O]),
    cles_du_mot(W, Cles),
    member(K, Cles), get_assoc(L-K-C, Assoc, Temoins), !.

% les graphies sous lesquelles K lit le mot (trait d'union ou espace, comme adaptateur_historique), en clés de recherche
cles_du_mot(W, Cles) :-
    atomic_list_concat(P1, '-', W), atomic_list_concat(P1, ' ', W1),
    atomic_list_concat(P2, ' ', W), atomic_list_concat(P2, '-', W2),
    maplist(k_cles:cle_recherche, [W, W1, W2], Ks), sort(Ks, Cles).

sens_memo(Mode, L, Cat, W, S, C0, C) :-
    (   get_assoc(s(Mode, L, Cat, W), C0, S) -> C = C0
    ;   mode_k(Mode, K), findall(X, K:sens(L, Cat, W, X), S0), sort(S0, S), put_assoc(s(Mode, L, Cat, W), C0, S, C)
    ).

inventaire_memo(Clotures, Mode, L, Cat, W, S, Inv, C0, C) :-
    (   get_assoc(i(Mode, L, Cat, W), C0, S-Inv) -> C = C0
    ;   mode_k(Mode, K), inventaire(K, Clotures, L, Cat, W, S, Inv), put_assoc(i(Mode, L, Cat, W), C0, S-Inv, C)
    ).

% --- les comptes de la population ------------------------------------------------------------------------------------------

statistiques(Retenus, Ecartes, En, Fr, Infos, Comptes, AuDela, Stats) :-
    length(Retenus, NR), length(Ecartes, NE),
    findall(R, member(_-R, Ecartes), Rs), compter(Rs, ParRaison),
    findall(R, member(info(_, R, _, _, _), Infos), Rf), compter(Rf, ParFr),
    findall(C, member(info(_, _, C, _, _), Infos), Ce), compter_classes(Ce, ClsEn),
    findall(C, member(info(_, _, _, C, _), Infos), Cf), compter_classes(Cf, ClsFr),
    findall(G, member(info(_, _, _, _, G), Infos), Gs),
    foldl([g(_, U1, T1, S1), g(U0, T0, S0), g(U2, T2, S2)]>>( U2 is U0 + U1, T2 is T0 + T1, append(S0, S1, S2) ),
          Gs, g(0, 0, []), g(AU, AT, SansSens)),
    length(SansSens, NSansSens),
    pairs_values(Comptes, NLs0), msort(NLs0, NLs), length(NLs, NN),
    max_list(NLs, MaxL), mediane(NLs, Med),
    include([X]>>(X =:= 1), NLs, Unes), length(Unes, NUnes),
    length(AuDela, NAu),
    findall(C, member(info(_, C, _, _, _), Infos), _),
    assoc_to_list(En, EnL), assoc_to_list(Fr, FrL),
    length(EnL, NPe), length(FrL, NPf),
    findall(P-L-C, ( ( member(P-entete(_, _, C), EnL), L = en ; member(P-entete(_, _, C), FrL), L = fr ) ), Entetes),
    findall(P-L-Texte-Tetes,
            ( member(P-L-tetes(As), Entetes), iconclass:libelle(P, L, Texte),
              ( L == en -> get_assoc(P, En, entete(_, Os, _)) ; get_assoc(P, Fr, entete(_, Os, _)) ),
              findall(W, ( member(A, As), memberchk(occ(A, _, W), Os) ), Tetes) ),
            Classifieurs),
    Stats = [ notations_retenues-NR, notations_ecartees-NE, ecartees_par_raison-ParRaison, familles_en-NPe, familles_fr-NPf,
              cote_francais-ParFr, classement_en-ClsEn, classement_fr-ClsFr,
              lectures_par_notation-lectures(notations-NN, maximum-MaxL, mediane-Med, une_seule-NUnes),
              notations_au_dela_de_la_borne-NAu, liste_au_dela_de_la_borne-AuDela,
              aretes_retenues_dans_une_lecture_au_moins-AU, aretes_retenues_dans_toutes_les_lectures-AT,
              cles_sans_sens_dans_K-NSansSens, entetes-Entetes, classifieurs-Classifieurs ].

% la médiane d'une liste triée d'entiers
mediane(L, M) :-
    length(L, N), N > 0, I is (N + 1) // 2, J is N // 2 + 1,
    nth1(I, L, A), nth1(J, L, B),
    ( A =:= B -> M = A ; M is (A + B) / 2 ).

compter(L, C) :- msort(L, S), clumped(S, C).
compter_classes(L, C) :-
    maplist([X, Y]>>( X = abstention(classifieur_modifie(_)) -> Y = abstention(classifieur_modifie)
                    ; X = abstention(compose_non_contigu(_)) -> Y = abstention(compose_non_contigu)
                    ; Y = X ), L, L1),
    compter(L1, C).

% --- le calcul ------------------------------------------------------------------------------------------------------------------

calculer_typage(Config, Empreintes,
                ressource(v(Version, empreintes(Empreintes), borne_cas(B)), Points, DomInit, Exclusions, Domaines, Memes,
                          Apps, Temoins, Premisses, Contradictions, Suspensions),
                [appuis-Appuis, variables-NV, contraintes-NC, evitees_par_indices-EvInd, evitees_par_suspensions-EvSus|Stats]) :-
    must_be(list, Empreintes),
    Version = Config.version, B = Config.borne,
    probleme_typage(Config, Unites, extra(Memes, Apps, Classements, Vars, Stats0)),
    findall(P, member(var(P, _, _, _), Vars), Ps0), sort(Ps0, Ps), length(Ps, NV),
    ( length(Vars, NV) -> true ; domain_error(un_mot_retenu_par_point, Vars) ),
    resoudre_familles(Unites, k_sortes:disjoints, familles(Dom0, Exclusions, Domaines, Temoins, Contradictions, Prem, Appuis),
                      StatsF),
    length(Classements, NC),
    append(Stats0, StatsF, Stats),
    memberchk(suspensions-Suspensions, Stats),
    memberchk(contraintes_suspendues-Susp, Stats),
    diagnostics(Unites, Classements, Susp, Domaines, EvInd, EvSus),
    findall(point(p(N, L, A), N, L, A, Cat, W), member(var(p(N, L, A), L, Cat, W), Vars), Points),
    findall(domaine_initial(P, DI, Inv), member(domaine_initial(P, DI, Inv), Dom0), DomInit),
    findall(premisse(K, F), member(K-F, Prem), Premisses).

% --- les diagnostics : ce que retireraient les indices et les contraintes suspendues (sans effet sur la ressource) -----------

% les indices : C-cls et C-sœurs (les contraintes de classement non suspendues), les indices comptés comme des axiomes
diagnostics(Unites, Classements, Suspendues, Domaines, EvInd, EvSus) :-
    avec_contraintes(Unites, Classements, AvecCls),
    evitees(AvecCls, k_sortes:disjoints_avec_indices, Domaines, EvInd),
    append(Classements, Suspendues, Toutes),
    avec_contraintes(Unites, Toutes, AvecSus),
    evitees(AvecSus, k_sortes:disjoints, Domaines, EvSus).

avec_contraintes(Unites0, Contraintes, Unites) :-
    maplist({Contraintes}/[u(N, Ls, Ids, Cs0, Cit), u(N, Ls, Ids, Cs, Cit)]>>(
                include({N}/[compatible(p(N, _, _), _, _)]>>true, Contraintes, Siennes), append(Cs0, Siennes, Cs1), sort(Cs1, Cs) ),
            Unites0, Unites).

% les exclusions de la variante absentes de la ressource ; antitonie : la variante ne garde aucune valeur que la ressource retire
evitees(Variante, Disj, Domaines, Evitees) :-
    resoudre_familles(Variante, Disj, familles(_, ExclusionsV, DomsV, _, _, _, _), _),
    maplist([domaine(P, R, _), P-R]>>true, Domaines, L), list_to_assoc(L, A),
    forall(member(domaine(P, RV, _), DomsV),
           ( get_assoc(P, A, R), subtract(RV, R, Plus), Plus == [] -> true ; domain_error(antitonie_des_domaines, P-RV) )),
    findall(e(P, V, Paires),
            ( member(exclusion(P, V, _, Cles), ExclusionsV), get_assoc(P, A, R), memberchk(V, R),
              findall(X-Y, member(paire_disjointe(X, Y), Cles), Paires) ),
            E0),
    sort(E0, Evitees).
