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

    Arbitrages de la deuxième série (§ 4.7) :
    - le graphe d'appariement a pour sommets les points et tous les autres mots pleins du libellé (NOUN, PROPN, VERB, ADJ,
      NUM, hors « other » / « autre »). Un sommet qui n'est pas un point concurrence les arêtes et ne porte aucune contrainte.
      Ses catégories : NOUN et PROPN n, VERB v et a, ADJ a, NUM n et a. Une arête n'est retenue que si elle est vitale dans le
      graphe des points et dans ce graphe complet (« il n'en ajoute aucune ») ;
    - les mots d'une clé sans sens dans K sont de ces sommets ; une clé qui a un sens est une seule occurrence (D1) ;
    - une clé à plusieurs parties (« ~ ») ou à parenthèse, dans une langue : la notation sort de la population ;
    - plusieurs libellés d'une notation dans une langue : tous sont lus ; P_pref ne vaut que si chacun a la forme stricte ;
      une arête n'est retenue que si elle est vitale pour chacun (le point y est l'occurrence du même mot) ;
    - plusieurs libellés dont les clés diffèrent (le texte qui suit les deux-points, aux espaces près) : aucun point de clé
      dans cette langue, donc aucune exclusion sur lui ; les mots des clés restent des sommets du graphe complet. La
      notation reste dans la population (sauf si aucune clé anglaise n'est son nom, ou si l'une est un nom propre ou illisible) ;
    - aucun point ne masque un jeton (arbitrage après la revue ciblée) : un sommet porte l'union des sens de la forme, du lemme
      de l'analyse et du mot retenu ; un composé ne couvre ses jetons que s'il a au moins un sens dans K ; l'arête peut naître
      d'une graphie que le mot du point n'a pas : elle concurrence, mais n'apparie pas (la spécification ne tranche pas :
      abstention, comptée au rapport) ; le domaine du point reste celui de son mot (D2) ;
    - le mot d'un second libellé n'est pas un point, sans dépendre de l'ordre des libellés : un point d'un en-tête non hérité
      est une occurrence présente dans chaque libellé de la langue, à la même place et sous la même forme ; les autres mots
      sont des sommets du graphe ;
    - un fichier d'attestation sans assertion validée, même vide, est lu : tous les liens restent des hypothèses (la règle
      d'accord n'est exigée que si une assertion est validée) ;
    - une suspension par référent est consignée aussi quand la langue du partenaire ne pose pas la contrainte.

    Arbitrages après la contre-vérification (§ 4.7) :
    - un composé ne couvre que des jetons contigus (numéros qui se suivent dans une phrase) : un composé non contigu est refusé,
      et ses jetons restent des mots ordinaires ;
    - le mot retenu d'un point est la forme ou le lemme de ses jetons, ou en anglais une forme de base de WordNet
      (mot_retenu.pl) ; tout autre mot est une erreur ;
    - les inventaires (domaines, sommets, liens, verbes) sont lus sans tenir compte de la casse (k_sans_casse.pl).

    Rectificatif § 4.6 :
    - une coordination (« and », « et », « & ») n'importe où dans le libellé de la notation : abstention de C-cls et de C-sœurs ;
    - suspension par changement d'état : la contrainte d'une notation n'est pas posée, dans une langue, quand son libellé ou un
      libellé ancêtre (arbre:ancetre/2) de cette langue porte un verbe (étiquette VERB de l'analyse) dont un sens de K est classé
      verb.change (WordNet ; en français, les sens de WOLF). La suspension est consignée (suspension/3). Un verbe sans sens dans K
      ne suspend rien et est nommé au rapport. Les verbes des textes entre parenthèses comptent (§ 4.7).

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
    probleme_typage(+Config, -Probleme, -Extra)
                                          Probleme pour typage_contraintes:resoudre/2 (sans les contraintes suspendues, ni les
                                          contraintes de classement quand aucun axiome n'est déclaré) ;
                                          Extra = extra(MemePoints, Appariements, Premisses, Stats), Stats contenant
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

definition_classe(P, L, Alts) :- definitions_index:definition(P, L, def(classe, [un_de(Alts)], _, _, _)).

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

probleme_typage(Config, Probleme, extra(Memes, Appariements, Premisses, Stats)) :-
    typage_k_sans_casse:indexer,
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
    empty_assoc(Cache0),
    verbes_des_libelles(Lignees, Presents, Absents, Par, Verbes, StatsVerbes),
    Cotes = cotes(EntetesEn, EntetesFr, EntetesPropres, ClesFr),
    foldl(notation_du_probleme(Config, Cotes, Par, Verbes), Retenus, Morceaux, Cache0, _),
    findall(V, ( member(m(Vs, _, _, _, _, _), Morceaux), member(V, Vs) ), V0), sort(V0, Variables),
    findall(I, ( member(m(_, Is, _, _, _, _), Morceaux), member(I, Is) ), I0), sort(I0, Ids),
    findall(C, ( member(m(_, _, cons(Cs, _), _, _, _), Morceaux), member(C, Cs) ), C0), sort(C0, Identites),
    findall(C, ( member(m(_, _, cons(_, Cs), _, _, _), Morceaux), member(C, Cs) ), C1), sort(C1, Classements),
    findall(A, ( member(m(_, _, _, As, _, _), Morceaux), member(A, As) ), A0), sort(A0, Appariements),
    findall(S, ( member(m(_, _, _, _, _, Ss), Morceaux), member(S, Ss) ), S0), sort(S0, Suspendues),
    suspensions(Suspendues, Suspensions),
    findall(C, ( member(suspendue(C, _, Mode), Suspendues), Mode \== miroir ), Cs0), sort(Cs0, ContraintesSuspendues),
    findall(C, member(suspendue(C, _, propagee), Suspendues), Cp0), sort(Cp0, ParReferent),
    findall(C, member(suspendue(C, _, miroir), Suspendues), Cm0), sort(Cm0, Miroirs), length(Miroirs, NMiroirs),
    findall(meme_point(P1, P2, prefixe_herite(Par0)),
            ( member(meme(P1, P2, [prefixe_herite(_, Par0)-_]), Ids) ), M0), sort(M0, Memes),
    findall(Pr0, ( member(meme(_, _, Prs), Ids), member(Pr0, Prs) ), Pm),
    findall(Pr0, ( member(identite(_, _, Prs), Identites), member(Pr0, Prs) ), Pa),
    append(Pm, Pa, Prem0), sort(Prem0, Premisses),
    % sans axiome, les contraintes de classement n'excluent rien : elles ne sont pas posées (elles ne relient aucune composante)
    ( k_sortes:paire_disjointe(_, _, _) -> append(Identites, Classements, Contraintes) ; Contraintes = Identites ),
    Probleme = probleme(typage_k_sans_casse, Config.clotures, Variables, Ids, Contraintes, k_sortes:disjoints),
    statistiques(Retenus, Ecartes, EntetesEn, EntetesFr, Morceaux, Stats0),
    findall(parenthese(M, L, R, K, T, Ph),
            ( gen_assoc(M-L, Par, As), member(q(R, K, T, Ph), As) ), Parentheses0),
    sort(Parentheses0, Parentheses),
    findall(F, ( member(M-L, MLs), libelles_lus:partie(M, L, R, _, _, Ms, _), member(Mq, Ms),
                 \+ texte_de_marque(Mq, _), functor(Mq, F, _) ), Sans0),
    compter(Sans0, SansTexte),
    append([Stats0, StatsVerbes,
            [suspensions-Suspensions, contraintes_suspendues-ContraintesSuspendues, suspensions_par_referent-ParReferent,
             suspensions_consignees_sur_les_seuls_partenaires-NMiroirs,
             contraintes_de_classement-Classements, parentheses_analysees-Parentheses, marques_sans_texte-SansTexte]], Stats).

% m(Variables, Identifications, cons(Identites, Classements), Appariements, Informations, Suspendues) d'une notation
notation_du_probleme(Config, cotes(EntetesEn, EntetesFr, EntetesPropres, ClesFr), Par, Verbes, g(N, P, Nom, MotEn),
                     m(Vars, Ids, cons(Cons3, Classements), Apps, infos(N, P, RaisonFr, ClsEn, ClsFr, Graphe), Suspendues),
                     Cache0, Cache) :-
    get_assoc(P, EntetesEn, entete(_, OccsEn, ClEn)),
    get_assoc(N, ClesFr, CleFr),
    CleP = cle(Nom),
    cote(N, P, en, herite, OccsEn, VarsEnH, IdsEn, Config),
    point_de_cle(Config, N, P, en, ClEn, CleP, MotEn, VarsCleEn, Cls10, ClsEn0),
    append(VarsCleEn, VarsEnH, VEn),
    findall(o(Pt, Cat, W), member(var(Pt, en, Cat, W), VEn), Uns0),
    include({N}/[o(Pt, _, _)]>>( Pt = p(N, _, _) ), Uns0, Uns),
    (   CleFr = aucune(RaisonFr)
    ->  VarsFr = [], IdsFr = [], Cls20 = [], ClsFr0 = sans_cote_francais, Deux = [], LibsFr = []
    ;   RaisonFr = lu,
        (   CleFr = herite(MotFr, _)
        ->  get_assoc(P, EntetesFr, entete(_, OccsFr, ClFr)), Mode = herite
        ;   CleFr = propre(MotFr), get_assoc(N, EntetesPropres, entete(_, OccsFr, ClFr)), Mode = propre
        ),
        cote(N, P, fr, Mode, OccsFr, VarsFrH, IdsFr, Config),
        point_de_cle(Config, N, P, fr, ClFr, CleP, MotFr, VarsCleFr, Cls20, ClsFr0),
        append(VarsCleFr, VarsFrH, VarsFr),
        findall(o(Pt, Cat, W), member(var(Pt, fr, Cat, W), VarsFr), Deux0),
        include({N}/[o(Pt, _, _)]>>( Pt = p(N, _, _) ), Deux0, Deux),
        libelles_du_graphe(N, fr, Par, MotFr, LibsFr)
    ),
    libelles_du_graphe(N, en, Par, MotEn, LibsEn),
    apparier(Config, N, cote(en, Uns, LibsEn), cote(fr, Deux, LibsFr), Cons3, Apps, Graphe, Cache0, Cache),
    % la suspension : directe (le libellé de la langue porte un verbe) ou par référent (un point de la contrainte est identifié
    % par C-trad à un point de l'autre langue, suspendu)
    verbes_de(N, en, Verbes, VsEn), verbes_de(N, fr, Verbes, VsFr),
    findall(U, member(appariement(N, U, _, _), Apps), ApEn0), sort(ApEn0, ApEn),
    findall(V, member(appariement(N, _, V, _), Apps), ApFr0), sort(ApFr0, ApFr),
    suspendre(Cls10, VsEn, VsFr, ApEn, Cls1, ClsEn0, ClsEn, Sus1),
    suspendre(Cls20, VsFr, VsEn, ApFr, Cls2, ClsFr0, ClsFr, Sus2),
    % § 4.7 : la suspension vaut aussi pour les points identifiés, que leur langue pose la contrainte ou non
    miroirs(Sus1, Apps, en, VsFr, Sus2, Mir1), miroirs(Sus2, Apps, fr, VsEn, Sus1, Mir2),
    append(VEn, VarsFr, Vars), append(IdsEn, IdsFr, Ids),
    append(Cls1, Cls2, Classements), append([Sus1, Sus2, Mir1, Mir2], Suspendues).

% une contrainte suspendue d'une langue, vue par les partenaires de ses points dans l'autre, quand celle-ci ne la pose pas
miroirs(Suspendues, Apps, Langue, VerbesAutre, SuspenduesAutre, Miroirs) :-
    findall(suspendue(compatible(Y1, Xs1, []), Verbes, miroir),
            ( member(suspendue(compatible(Y, Xs, _), Vs, _), Suspendues),
              partenaire(Apps, Langue, Y, Y1), maplist(partenaire(Apps, Langue), Xs, Xs0), sort(Xs0, Xs1),
              \+ ( member(suspendue(compatible(Y1, Xs2, _), _, _), SuspenduesAutre), sort(Xs2, Xs1) ),
              ord_union(Vs, VerbesAutre, Verbes) ),
            Miroirs).

% les arêtes retenues forment un couplage : un point a au plus un partenaire
partenaire(Apps, en, U, V) :- memberchk(appariement(_, U, V, _), Apps).
partenaire(Apps, fr, V, U) :- memberchk(appariement(_, U, V, _), Apps).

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

% C-trad : le graphe A_N (§§ 4.2 et 4.7) : sommets, les points et les autres mots pleins des libellés ; arêtes, un sens commun
% dans K. Un sommet porte l'union des sens de ses graphies : la forme et le lemme de ses jetons, et le mot retenu (§ 4.7,
% « aucun point ne masque un jeton ») ; le domaine d'un point, lui, ne vient que de son mot (D2). Dans le graphe des points,
% un sommet cherche sous la seule catégorie du point (§ 4.2 : c(u) = c(v)) ; dans les graphes complets, aussi sous celles de
% ses jetons. Une arête entre deux points est retenue si elle est vitale dans le graphe des points, dans le graphe complet de
% chaque couple de libellés (en, fr) et, quand une langue en a plusieurs, dans le graphe de leur réunion. Cas que la
% spécification ne tranche pas : une arête qui n'existe que par une forme ou un lemme (les mots des deux points n'ont aucun
% sens commun) compte comme concurrente, mais n'apparie pas (abstention, comptée au rapport). Chaque identité cite, avec
% l'appariement, les liens qui créent l'arête. g(VitalesDesPoints, Retenues, Ecartees, VitalesDuSeulGrapheComplet,
% Abstenues, ClesSansSens, ClesDifferentes) : les comptes de la notation
apparier(Config, N, cote(en, Uns, LibsEn), cote(fr, Deux, LibsFr), Cons, Apps, g(NP, NR, NE, NA, Abstenues, Sans, Diff), C0, C) :-
    profils_des_points(en, LibsEn, Uns, PEn, C0, C1a), profils_des_points(fr, LibsFr, Deux, PFr, C1a, C1),
    sommets_des_mots(en, Uns, SMEn, C1, C1b), sommets_des_mots(fr, Deux, SMFr, C1b, C2),
    aretes(SMEn, SMFr, AretesDesMots),
    sommets_des_points(PEn, Uns, SPEn), sommets_des_points(PFr, Deux, SPFr),
    aretes(SPEn, SPFr, Aretes), aretes_vitales(Aretes, VitalesPoints),
    ( ( LibsEn = [_, _|_] -> true ; LibsFr = [_, _|_] ) -> Multi = oui ; Multi = non ),
    foldl(sommets_du_libelle(en, Multi, PEn, Uns), LibsEn, GEn, LibresEn, ClesEn, C2, C3),
    foldl(sommets_du_libelle(fr, Multi, PFr, Deux), LibsFr, GFr, LibresFr, ClesFr, C3, C4),
    findall(V, ( member(SE, GEn), member(SF, GFr), aretes(SE, SF, A), aretes_vitales(A, V) ), ParCouple0),
    (   Multi == oui
    ->  sommets_de_la_reunion(en, PEn, Uns, LibresEn, ClesEn, SUEn, C4, C5),
        sommets_de_la_reunion(fr, PFr, Deux, LibresFr, ClesFr, SUFr, C5, C),
        aretes(SUEn, SUFr, AU), aretes_vitales(AU, VU), ParCouple = [VU|ParCouple0]
    ;   ParCouple = ParCouple0, C = C4
    ),
    (   ParCouple == [] -> Complet = []
    ;   ParCouple = [V0|Vs], foldl([V1, A0, A1]>>ord_intersection(A0, V1, A1), Vs, V0, Complet0),
        include(entre_points, Complet0, Complet)
    ),
    ord_intersection(VitalesPoints, Complet, Forcees),
    ord_intersection(Forcees, AretesDesMots, Retenues), ord_subtract(Forcees, AretesDesMots, Abstenues),
    ord_subtract(VitalesPoints, Forcees, Ecartees), ord_subtract(Complet, VitalesPoints, Ajoutees),
    length(VitalesPoints, NP), length(Retenues, NR), length(Ecartees, NE), length(Ajoutees, NA),
    cles_sans_sens([PEn, PFr], Sans), cles_differentes([LibsEn, LibsFr], Diff),
    F = Config.p_trad,
    findall(identite(U, V, [appariement(N, U, V)-F|Liens]),
            ( member(U-V, Retenues), liens_de_l_arete(Config.attestation, PEn, PFr, C, U-V, Liens) ),
            Cons),
    findall(appariement(N, U, V, vitale(Aretes)), member(U-V, Retenues), Apps).

entre_points(p(_, _, _)-p(_, _, _)).

cles_sans_sens(Profils, Sans) :-
    findall(P, ( member(Pr, Profils), gen_assoc(P, Pr, profil(_, [], _, _)), P = p(_, _, cle(_)) ), Sans).
cles_differentes(Cotes, Diff) :-
    findall(Ws, ( member(Libs, Cotes), findall(W, member(lib(W, _, _, _, _), Libs), Ws0), sort(Ws0, Ws), Ws = [_, _|_] ),
            Diff).

aretes(SommetsEn, SommetsFr, Aretes) :-
    findall(U-V, ( member(s(U, SU), SommetsEn), member(s(V, SV), SommetsFr), ord_intersect(SU, SV) ), As0),
    sort(As0, Aretes).

% les sommets du graphe des points (la catégorie du point) et ceux d'un graphe complet (aussi celles des jetons)
sommets_des_points(Profils, Points, Sommets) :- maplist(sommet_du_point(Profils), Points, Sommets).
sommet_du_point(Profils, o(P, _, _), s(P, S)) :- get_assoc(P, Profils, profil(S, _, _, _)).
sommets_complets(Profils, Points, Sommets) :- maplist(sommet_complet(Profils), Points, Sommets).
sommet_complet(Profils, o(P, _, _), s(P, S)) :- get_assoc(P, Profils, profil(_, S, _, _)).

% les sommets aux sens du seul mot du point
sommets_des_mots(L, Points, Sommets, C0, C) :- foldl(sommet_du_mot(L), Points, Sommets, C0, C).
sommet_du_mot(L, o(P, Cat, W), s(P, S), C0, C) :- sens_memo(L, Cat, W, S, C0, C).

% le profil d'un point, sur toutes ses occurrences dans les libellés de la langue : profil(SensDuPoint, SensComplets,
% Categories, Graphies). Les graphies : les formes et les lemmes (tels qu'écrits et en minuscules) et le mot retenu. Les
% sens du point : sous sa catégorie ; les sens complets : aussi sous les catégories des jetons qu'il couvre
profils_des_points(L, Libs, Points, Profils, C0, C) :-
    foldl(profil_du_point(L, Libs), Points, Paires, C0, C),
    list_to_assoc(Paires, Profils).

profil_du_point(L, Libs, o(P, Cat, W), P-profil(SP, SC, Cats, Gs), C0, C) :-
    P = p(_, _, Ancre),
    ( Libs = [_] -> Seul = oui ; Seul = non ),
    findall(Cs-G, ( member(Lib, Libs), occurrence_du_point(Ancre, Seul, W, Lib, Cs, G) ), Occs),
    pairs_keys_values(Occs, Css, Gss),
    ord_union([[Cat]|Css], Cats), ord_union([[W]|Gss], Gs),
    sens_des_graphies(L, [Cat], Gs, SP, C0, C1), sens_des_graphies(L, Cats, Gs, SC, C1, C).

% les graphies d'un texte : tel qu'écrit et en minuscules
casses(Textes, Gs) :-
    findall(G, ( member(T, Textes), ( G = T ; downcase_atom(T, G) ) ), Gs0), sort(Gs0, Gs).

% l'occurrence du point dans un libellé : ses catégories et ses graphies. La clé : ce que le libellé écrit après les
% deux-points ; un composé : le texte et les lemmes de ses jetons ; un mot : le jeton à son ancre (avec plusieurs libellés,
% seulement si c'est le même mot)
occurrence_du_point(cle(_), _, _, lib(_, cle(Cats, Gs), _, _, _), Cats, Gs) :- !.
occurrence_du_point(Ancres, _, _, lib(_, _, Net, Jetons, _), [], Gs) :- is_list(Ancres), !,
    maplist({Jetons}/[A, J]>>( memberchk(j(A, F, Lm, W, U, D, E), Jetons), J = j(A, F, Lm, W, U, D, E) ), Ancres, Js),
    findall(D-E, member(j(_, _, _, _, _, D, E), Js), DEs),
    pairs_keys_values(DEs, Ds, Es), min_list(Ds, D0), max_list(Es, E1), Lg is E1 - D0,
    sub_atom(Net, D0, Lg, _, Texte0), downcase_atom(Texte0, Texte),
    findall(Lm, member(j(_, _, Lm, _, _, _, _), Js), Lms), atomic_list_concat(Lms, ' ', Lemmes),
    casses([Texte0, Texte, Lemmes], Gs).
occurrence_du_point(A, Seul, Mot, lib(_, _, _, Jetons, _), Cats, Gs) :-
    memberchk(j(A, F, Lm, W, U, _, _), Jetons),
    ( Seul == oui -> true ; W == Mot ),
    ( categories_du_mot(U, Cats) -> true ; Cats = [] ),
    casses([F, Lm, W], Gs).

sens_des_graphies(L, Cats, Graphies, S, C0, C) :-
    findall(Cat-G, ( member(Cat, Cats), member(G, Graphies) ), Paires),
    foldl({L}/[Cat-G, S0-A0, S1-A1]>>( sens_memo(L, Cat, G, Sc, A0, A1), ord_union(S0, Sc, S1) ), Paires, []-C0, S-C).

% les libellés d'une notation dans une langue, pour le graphe : [lib(MotDeLaCle, cle(Categories, Graphies), Texte1, Jetons,
% Mots)] ; Jetons : tous les jetons, j(Ancre, Forme, Lemme, Mot, Etiquette, Debut, Fin), forme et lemme tels qu'écrits ;
% Mots : tous les mots pleins,
% tok(Ancre, Categories, Mot, DansLaCle, Graphies) ; Texte1 : le texte de la partie 1. Un seul libellé : le mot de la clé
% est celui du point de la clé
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
    findall(tok(A, Cats, W, K, Gs),
            ( member(J, Js), mot_plein(L, J, Cats, W, Gs), ancre_jeton(J, A),
              ( apres_la_cle(Rc, B, J) -> K = oui ; K = non ) ),
            Mots0),
    sort(Mots0, Mots),
    graphies_de_la_cle(Rc, B, NetCle, Js, L, MotCle, Cle).

jeton_du_graphe(L, J, j(A, F, Lm, W, U, D, E)) :-
    J = mot(_, F, Lm, U, _, _, _, D, E),
    ancre_jeton(J, A),
    (   lemme(L, J, W) -> true ; domain_error(mot_a_lemme, J) ).

% les graphies de la clé d'un libellé : le mot retenu, le texte écrit après les deux-points et les lemmes de ses jetons ; une
% clé d'un seul jeton prend aussi les catégories de ce jeton
graphies_de_la_cle(0, _, _, _, _, MotCle, cle([n], Gs)) :- !, casses([MotCle], Gs).
graphies_de_la_cle(Rc, B, NetCle, Js, L, MotCle, cle(Cats, Gs)) :-
    A is B + 1, sub_atom(NetCle, A, _, 0, Reste0), normalize_space(atom(Reste), Reste0),
    include({Rc, B}/[J]>>( apres_la_cle(Rc, B, J), J = mot(_, _, _, U0, _, _, _, _, _), U0 \== 'PUNCT' ), Js, JsCle),
    (   JsCle == [] -> Cats = [n], casses([MotCle, Reste], Gs)
    ;   maplist(jeton_du_graphe(L), JsCle, Cles),
        findall(Lm, member(j(_, _, Lm, _, _, _, _), Cles), Lms), atomic_list_concat(Lms, ' ', Lemmes),
        (   Cles = [j(_, F, _, W, U, _, _)], categories_du_mot(U, Cs)
        ->  ord_union([n], Cs, Cats), casses([MotCle, Reste, F, Lemmes, W], Gs)
        ;   Cats = [n], casses([MotCle, Reste, Lemmes], Gs)
        )
    ).

apres_la_cle(1, B, mot(_-_, _, _, _, _, _, _, S, _)) :- !, S > B.
apres_la_cle(Rc, B, mot(a(r(Rc), _, _), _, _, _, _, _, _, S, _)) :- S > B.

% les mots pleins (§ 4.7), les catégories sous lesquelles un mot qui n'est pas un point cherche ses sens, son mot (celui que
% les définitions actuelles emploient) et ses graphies (forme et lemme de l'analyse, tels qu'écrits et en minuscules ; mot)
mot_plein(L, J, Cats, W, Gs) :-
    J = mot(_, F, Lm, U, _, _, _, _, _),
    categories_du_mot(U, Cats),
    downcase_atom(F, F1), downcase_atom(Lm, Lm1), \+ autre(F1), \+ autre(Lm1),
    (   lemme(L, J, W) -> true ; domain_error(mot_a_lemme, J) ),
    \+ autre(W),
    casses([F, Lm, W], Gs).

categories_du_mot('NOUN', [n]).
categories_du_mot('PROPN', [n]).
categories_du_mot('VERB', [a, v]).
categories_du_mot('ADJ', [a]).
categories_du_mot('NUM', [a, n]).

autre(W) :- memberchk(W, [other, others, autre, autres]).

% les sommets d'un libellé. Avec un seul libellé par langue : tous les points, et les mots pleins qu'aucun point ne couvre
% (un point couvre ses ancres, un composé seulement s'il a un sens dans K ; la clé, si elle a un sens, les mots de la clé).
% Avec plusieurs : un point n'est un sommet que s'il a dans ce libellé une occurrence : la sienne (ancre et mot ; pour la
% clé, le mot de la clé), ou un mot libre égal. Libres : les mots de ce libellé qui ne sont l'occurrence d'aucun point ;
% Cle : sa clé, quand elle est un sommet sans point
sommets_du_libelle(L, Multi, Profils, Points, lib(MotCle, cle(CatsCle, GsCle), _, _, Mots0), Sommets, Libres, Cle, C0, C) :-
    sens_des_graphies(L, CatsCle, GsCle, SensCle, C0, C1),
    ( SensCle == [] -> Mots = Mots0, Occurrence = [] ; exclude(dans_la_cle, Mots0, Mots), Occurrence = [MotCle-SensCle] ),
    (   Multi == non -> Presents = Points ; include(present_dans(MotCle, Mots0), Points, Presents) ),
    ancres_des_points(Profils, Presents, Couvertes),
    exclude(couvert(Couvertes), Mots, Libres0),
    (   Multi == non
    ->  Retrouves = [], Libres = Libres0, Cle = []
    ;   ord_subtract(Points, Presents, Absents),
        foldl(retrouver, Absents, Retrouves0, Libres0-Occurrence, Libres-Reste), append(Retrouves0, Retrouves),
        % la clé de ce libellé, quand elle n'est l'occurrence d'aucun point, reste un sommet
        (   Reste = [W-S], \+ memberchk(o(p(_, _, cle(_)), _, W), Presents) -> Cle = [s(tok(cle(W)), S)] ; Cle = [] )
    ),
    sommets_complets(Profils, Presents, SP),
    foldl(sommet_retrouve(L, Profils), Retrouves, SR, C1, C2),
    foldl(sommet_libre(L), Libres, SL, C2, C),
    append([SP, SR, SL, Cle], Sommets).

dans_la_cle(tok(_, _, _, oui, _)).

present_dans(MotCle, _, o(p(_, _, cle(_)), _, W)) :- !, W == MotCle.
present_dans(_, Mots, o(p(_, _, A), Cat, W)) :-
    ( is_list(A) -> forall(member(X, A), memberchk(tok(X, _, _, _, _), Mots))
    ; member(tok(A, Cats, W, _, _), Mots), memberchk(Cat, Cats) ), !.

% un point absent du libellé, retrouvé par son mot : r(Point, Occurrence), Occurrence = cle(Sens) | mot(Categories, Graphies)
retrouver(o(P, Cat, W), Retrouve, Libres0-Occ0, Libres-Occ) :-
    (   P \= p(_, _, cle(_)), Cat == n, Occ0 = [W-S] -> Retrouve = [r(P, cle(S))], Libres = Libres0, Occ = []
    ;   selectchk_mot(Cat, W, Libres0, tok(_, Cats, _, _, Gs), Libres1)
    ->  Retrouve = [r(P, mot(Cats, Gs))], Libres = Libres1, Occ = Occ0
    ;   Retrouve = [], Libres = Libres0, Occ = Occ0
    ).

% le sommet d'un point retrouvé : ses sens et ceux de l'occurrence qui le représente
sommet_retrouve(L, Profils, r(P, Occurrence), s(P, S), C0, C) :-
    get_assoc(P, Profils, profil(_, S0, _, _)),
    (   Occurrence = cle(S1) -> C = C0 ; Occurrence = mot(Cats, Gs), sens_des_graphies(L, Cats, Gs, S1, C0, C) ),
    ord_union(S0, S1, S).

selectchk_mot(Cat, W, [T|Ts], Tok, Reste) :-
    (   T = tok(_, Cats, W0, _, _), W0 == W, memberchk(Cat, Cats) -> Tok = T, Reste = Ts
    ;   Reste = [T|R1], selectchk_mot(Cat, W, Ts, Tok, R1)
    ).

% les ancres couvertes : celles des points, sauf celles d'un composé sans aucun sens dans K (ses jetons restent des sommets)
ancres_des_points(Profils, Points, Ancres) :-
    findall(X, ( member(o(P, _, _), Points), P = p(_, _, A), A \= cle(_),
                 ( is_list(A) -> get_assoc(P, Profils, profil(_, [_|_], _, _)), member(X, A) ; X = A ) ),
            As0),
    sort(As0, Ancres).

couvert(Ancres, tok(A, _, _, _, _)) :- ord_memberchk(A, Ancres).

sommet_libre(L, tok(A, Cats, _, _, Gs), s(tok(A), S), C0, C) :- sens_des_graphies(L, Cats, Gs, S, C0, C).

% la réunion des libellés d'une langue : tous les points, les mots de chaque libellé qui n'y sont l'occurrence d'aucun
% point (l'occurrence d'un point dans un libellé n'est pas un second sommet) et les clés restées sans point (une par mot)
sommets_de_la_reunion(L, Profils, Points, LibresParLibelle, ClesParLibelle, Sommets, C0, C) :-
    append(ClesParLibelle, Cles0), sort(Cles0, Cles),
    append(LibresParLibelle, Libres0), sort(Libres0, Libres),
    sommets_complets(Profils, Points, SP),
    foldl(sommet_libre(L), Libres, SL, C0, C),
    append([SP, SL, Cles], Sommets).

% les faits sens(Langue, Mot, Synset) qui créent l'arête (tous les synsets communs, sous toutes les graphies des deux
% sommets qui les portent), chacun avec son statut
liens_de_l_arete(Att, PEn, PFr, Cache, U-V, Liens) :-
    get_assoc(U, PEn, profil(S1, _, Cats1, Gs1)), get_assoc(V, PFr, profil(S2, _, Cats2, Gs2)),
    ord_intersection(S1, S2, Communs), Communs \== [],
    findall(Lien,
            ( member(S, Communs), categorie_du_synset(S, Cat),
              member(L-Cats-Gs, [en-Cats1-Gs1, fr-Cats2-Gs2]), memberchk(Cat, Cats), member(W, Gs),
              get_assoc(k(L, Cat, W), Cache, Sens), ord_memberchk(S, Sens),
              lien(Att, L, Cat, W, S, Lien) ),
            Ls),
    sort(Ls, Liens).

categorie_du_synset(S, Cat) :- P is S // 100000000, ( prefixe_de_categorie(P, Cat) -> true ; domain_error(synset, S) ).
prefixe_de_categorie(1, n).
prefixe_de_categorie(2, v).
prefixe_de_categorie(3, a).

lien(Att, L, Cat, W, S, sens(L, W, S)-F) :-
    (   typage_k_sans_casse:fondement(sens(L, Cat, W, S), FK) -> true ; existence_error(fondement, sens(L, Cat, W, S)) ),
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

sens_memo(L, Cat, W, S, C0, C) :-
    (   get_assoc(k(L, Cat, W), C0, S) -> C = C0
    ;   findall(X, typage_k_sans_casse:sens(L, Cat, W, X), S0), sort(S0, S), put_assoc(k(L, Cat, W), C0, S, C)
    ).

% --- les comptes de la population ------------------------------------------------------------------------------------------

statistiques(Retenus, Ecartes, En, Fr, Morceaux, Stats) :-
    length(Retenus, NR), length(Ecartes, NE),
    findall(R, member(_-R, Ecartes), Rs), compter(Rs, ParRaison),
    findall(R, member(m(_, _, _, _, infos(_, _, R, _, _, _), _), Morceaux), Rf), compter(Rf, ParFr),
    findall(C, member(m(_, _, _, _, infos(_, _, _, C, _, _), _), Morceaux), Ce), compter_classes(Ce, ClsEn),
    findall(C, member(m(_, _, _, _, infos(_, _, _, _, C, _), _), Morceaux), Cf), compter_classes(Cf, ClsFr),
    findall(G, member(m(_, _, _, _, infos(_, _, _, _, _, G), _), Morceaux), Gs),
    foldl([g(P1, R1, E1, A1, B1, S1, D1), g(P0, R0, E0, A0, B0, S0, D0), g(P2, R2, E2, A2, B2, S2, D2)]>>
              ( P2 is P0 + P1, R2 is R0 + R1, E2 is E0 + E1, A2 is A0 + A1, append(B0, B1, B2), append(S0, S1, S2),
                append(D0, D1, D2) ),
          Gs, g(0, 0, 0, 0, [], [], []), g(AP, AR, AE, AA, Abstenues, SansSens, Differentes)),
    length(Abstenues, NAbstenues),
    length(SansSens, NSansSens), length(Differentes, NDifferentes),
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
              aretes_vitales_dans_le_graphe_des_points-AP, aretes_retenues-AR, aretes_ecartees_par_le_graphe_complet-AE,
              aretes_vitales_dans_le_seul_graphe_complet_non_retenues-AA,
              aretes_forcees_par_une_seule_graphie_non_retenues-NAbstenues, cles_sans_sens_dans_K-NSansSens,
              libelles_a_mots_de_cle_differents-NDifferentes, entetes-Entetes, classifieurs-Classifieurs ].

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
    probleme_typage(Config, Probleme, extra(Memes, Apps, Prem0, Stats)),
    Probleme = probleme(_, _, Vars, _, Cons, _), length(Vars, NV0), length(Cons, NC),
    findall(P, member(var(P, _, _, _), Vars), Pts0), sort(Pts0, Pts), length(Pts, NV), NV0 >= NV,
    resoudre(Probleme, resultat(Doms, Exclusions, Temoins, Contradictions, Prem1, Appuis)),
    memberchk(suspensions-Suspensions, Stats),
    memberchk(contraintes_suspendues-Susp, Stats),
    memberchk(contraintes_de_classement-Classements, Stats),
    diagnostics(Probleme, Classements, Susp, Doms, EvInd, EvSus),
    findall(point(p(N, L, A), N, L, A, Cat, W), member(var(p(N, L, A), L, Cat, W), Vars), Points),
    findall(domaine_initial(P, DI, Inv), member(domaine(P, DI, Inv, _, _), Doms), DomInit),
    findall(domaine(P, R, E), member(domaine(P, _, _, R, E), Doms), Domaines),
    append(Prem0, Prem1, Pr0), sort(Pr0, Pr),
    pairs_keys(Pr, Cles), sort(Cles, Uniques),
    ( same_length(Cles, Uniques) -> true ; domain_error(un_fondement_par_premisse, Pr) ),
    findall(premisse(K, F), member(K-F, Pr), Premisses).

% --- les diagnostics : ce que retireraient les indices et les contraintes suspendues (sans effet sur la ressource) -----------

% les indices : C-cls et C-sœurs (les contraintes de classement non suspendues), les indices comptés comme des axiomes
diagnostics(probleme(K, Cl, Vars, Ids, Cons, Disj), Classements, Suspendues, Doms, EvInd, EvSus) :-
    append(Cons, Classements, AvecCls0), sort(AvecCls0, AvecCls),
    evitees(probleme(K, Cl, Vars, Ids, AvecCls, k_sortes:disjoints_avec_indices), Doms, EvInd),
    append(AvecCls, Suspendues, Toutes),
    evitees(probleme(K, Cl, Vars, Ids, Toutes, Disj), Doms, EvSus).

% les exclusions de la variante absentes de la ressource ; antitonie : la variante ne garde aucune valeur que la ressource retire
evitees(Variante, Doms, Evitees) :-
    resoudre(Variante, resultat(DomsV, ExclusionsV, _, _, _, _)),
    maplist([domaine(P, _, _, R, _), P-R]>>true, Doms, L), list_to_assoc(L, A),
    forall(member(domaine(P, _, _, RV, _), DomsV),
           ( get_assoc(P, A, R), subtract(RV, R, Plus), Plus == [] -> true ; domain_error(antitonie_des_domaines, P-RV) )),
    findall(e(P, V, Paires),
            ( member(exclusion(P, V, _, Cles), ExclusionsV), get_assoc(P, A, R), memberchk(V, R),
              findall(X-Y, member(paire_disjointe(X, Y), Cles), Paires) ),
            E0),
    sort(E0, Evitees).
