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

    Rectificatif § 4.6 :
    - une coordination (« and », « et », « & ») n'importe où dans le libellé de la notation : abstention de C-cls et de C-sœurs ;
    - suspension par changement d'état : la contrainte d'une notation n'est pas posée, dans une langue, quand son libellé ou un
      libellé ancêtre (arbre:ancetre/2) de cette langue porte un verbe (étiquette VERB de l'analyse) dont un sens de K est classé
      verb.change (WordNet ; en français, les sens de WOLF). La suspension est consignée (suspension/3). Un verbe sans sens dans K
      ne suspend rien et est nommé au rapport. Les verbes des textes entre parenthèses comptent (§ 4.7).

    Ce que l'adaptateur suppose chargé : iconclass et wordnet (la base), ressources (WOLF), libelles_lus (les analyses),
    definitions_index (les têtes des définitions actuelles), la morphologie de WordNet, adaptateur_historique (K), la table des
    sortes (k_sortes). UDPipe 1 (socle/udpipe.pl) quand un libellé employé a des parenthèses.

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
                                          Retenus : [g(N, P, Nom, CleEn)] ; Ecartes : [N-Raison] (parmi les notations à nom)
    analyse_entete(+P, +L, -Entete)       Entete = entete(Texte, Occurrences, Classifieur) ; Occurrences = [occ(Ancre, Cat, Mot)] ;
                                          Classifieur = tetes([Ancre]) | abstention(Raison)
    cle_francaise(+N, +P, -CleFr)         herite(Mot, Texte) | propre(Mot, Entete) | aucune(Raison)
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
:- use_module('../k/adaptateur_historique', []).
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
    une(Termes, version(V), V), Regle = V, must_be(atom, Regle),
    findall((L-K-C)-Ts, member(assertion(L, K, C, validee_independamment, _, Ts), Termes), Ps0),
    ( Ps0 \== [] -> true ; domain_error(ensemble_non_vide, assertions_validees_independamment) ),
    sort(Ps0, Ps),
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
    ;   \+ entete_herite(N, P, en, _, _) -> R = ecarte(N, entete_non_herite)
    ;   entete_herite(N, P, en, _, Reste), \+ cle_unique(Reste) -> R = ecarte(N, reste_non_lisible)
    ;   entete_herite(N, P, en, _, Reste), \+ meme_nom(Reste, Nom) -> R = ecarte(N, cle_differente_du_nom)
    ;   \+ libelles_lus:partie(N, en, 1, _, _, _, _) -> R = ecarte(N, libelle_non_analyse)
    ;   definitions:type_libelle(N, T), memberchk(T, [individu, recit]) -> R = ecarte(N, type(T))
    ;   entete_herite(N, P, en, _, Reste), nom_propre(Reste) -> R = ecarte(N, nom_propre)
    ;   entete_herite(N, P, en, _, Reste), mot_cle(N, en, Reste, Mot)
    ->  R = retenu(g(N, P, Nom, Mot))
    ;   domain_error(cle_lisible, N)
    ).

% le libellé de N est « <libellé de P><séparateur><reste> »
entete_herite(N, P, L, Pre, Reste) :-
    iconclass:libelle(N, L, LN), iconclass:libelle(P, L, LP),
    separateur(L, Sep), atom_concat(LP, Sep, Pre), atom_concat(Pre, Reste, LN), Reste \== '', !.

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
    ->  Mot = Lm
    ;   Mot = Surface
    ).

% la dernière partie dont le texte lu porte des deux-points (la clé les suit), et la position des derniers
partie_de_la_cle(N, L, R, B, Phrases) :-
    findall(R0-B0-Ph, ( libelles_lus:partie(N, L, R0, _, Net, _, Ph), dernier_deux_points(Net, B0, _) ), Ps0),
    sort(1, @>=, Ps0, [R-B-Phrases|_]).

a_des_noms(L, W) :- once(adaptateur_historique:sens(L, n, W, _)).

% le lemme de l'atome : celui que les définitions actuelles emploient (D1 : w(p) est le lemme de l'atome)
lemme(L, Jeton, W) :- definitions:lemme(L, Jeton, W).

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
    list_to_assoc(Ps, Par).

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
    analyses_parentheses([P-L], Par),
    analyse_entete(P, L, Par, Entete).

% Occurrences : toutes les parties et les parenthèses ; le classifieur ne lit que la partie 1
analyse_entete(P, L, Par, entete(Texte, Occs, Classifieur)) :-
    iconclass:libelle(P, L, Texte),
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
        (   \+ sub_atom(Surface, _, _, _, ' ') -> segment_d_un_mot(L, Surface, Seg, R)
        ;   segment_de_plusieurs_mots(L, Surface, Seg, R)
        )
    ).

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
              downcase_atom(F, Fm), \+ metalangage(Fm), lemme(L, J, W), \+ metalangage(W), ancre_jeton(J, A) ),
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
    cle_fr(N, P, Cle0),
    (   Cle0 = propre(W) -> analyses_parentheses([N-fr], Par), entete_propre(N, Par, E), Cle = propre(W, E)
    ;   Cle = Cle0
    ).

% cle_fr(+N, +P, -Cle) : herite(Mot, Texte) | propre(Mot) | aucune(Raison)
cle_fr(N, P, Cle) :-
    (   \+ iconclass:libelle(N, fr, _) -> Cle = aucune(sans_libelle_francais)
    ;   \+ libelles_lus:partie(N, fr, 1, _, _, _, _) -> Cle = aucune(libelle_non_analyse)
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

dernier_deux_points(LN, B, Reste) :-
    findall(B0-A0, sub_atom(LN, B0, 1, A0, ':'), L), last(L, B-A), sub_atom(LN, _, A, 0, Reste).

% l'en-tête français non hérité : les occurrences de la notation elle-même, toutes parties et parenthèses, avant les derniers
% deux-points (aucun classement)
entete_propre(N, Par, entete(Texte, Occs, abstention(entete_non_herite))) :-
    iconclass:libelle(N, fr, LN), dernier_deux_points(LN, BL, _), sub_atom(LN, 0, BL, _, Texte),
    partie_de_la_cle(N, fr, Rc, B, _),
    ( libelles_lus:partie(N, fr, R, _, _, _, _), R > Rc -> domain_error(cle_dans_la_derniere_partie, N-Rc) ; true ),
    jetons(N, fr, Net, Js0),
    ( Rc =:= 1 -> include({B}/[mot(_, _, _, _, _, _, _, _, E)]>>(E =< B), Js0, Js) ; Js = Js0 ),
    decouper(Net, fr, Js, Segments, _),
    maplist(analyser_segment(fr, Net), Segments, Resultats),
    findall(Js1-W, member(compose(Js1, W), Resultats), Composes),
    occurrences(fr, Js, Composes, Occs1),
    jetons_hors_partie_1(N, fr, Par, Autres0),
    ( Rc > 1 -> exclude(mot_apres_la_cle(Rc, B), Autres0, Autres) ; Autres = Autres0 ),
    occurrences(fr, Autres, [], Occs2),
    ord_union(Occs1, Occs2, Occs).

mot_apres_la_cle(Rc, B, mot(a(r(Rc), _, _), _, _, _, _, _, _, _, E)) :- E > B.

% --- le problème -------------------------------------------------------------------------------------------------------------

probleme_typage(Config, Probleme, extra(Memes, Appariements, Premisses, Stats)) :-
    population_gabarits(Retenus, Ecartes),
    % une notation a parfois deux libellés français (25G3(ORANGE-TREE)) : le premier, dans l'ordre des faits, comme avant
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
    foldl(notation_du_probleme(Config, Cotes, Verbes), Retenus, Morceaux, Cache0, _),
    findall(V, ( member(m(Vs, _, _, _, _, _), Morceaux), member(V, Vs) ), V0), sort(V0, Variables),
    findall(I, ( member(m(_, Is, _, _, _, _), Morceaux), member(I, Is) ), I0), sort(I0, Ids),
    findall(C, ( member(m(_, _, cons(Cs, _), _, _, _), Morceaux), member(C, Cs) ), C0), sort(C0, Identites),
    findall(C, ( member(m(_, _, cons(_, Cs), _, _, _), Morceaux), member(C, Cs) ), C1), sort(C1, Classements),
    findall(A, ( member(m(_, _, _, As, _, _), Morceaux), member(A, As) ), A0), sort(A0, Appariements),
    findall(S, ( member(m(_, _, _, _, _, Ss), Morceaux), member(S, Ss) ), S0), sort(S0, Suspendues),
    suspensions(Suspendues, Suspensions),
    findall(C, member(suspendue(C, _, _), Suspendues), Cs0), sort(Cs0, ContraintesSuspendues),
    findall(C, member(suspendue(C, _, propagee), Suspendues), Cp0), sort(Cp0, ParReferent),
    findall(meme_point(P1, P2, prefixe_herite(Par0)),
            ( member(meme(P1, P2, [prefixe_herite(_, Par0)-_]), Ids) ), M0), sort(M0, Memes),
    findall(Pr0, ( member(meme(_, _, Prs), Ids), member(Pr0, Prs) ), Pm),
    findall(Pr0, ( member(identite(_, _, Prs), Identites), member(Pr0, Prs) ), Pa),
    append(Pm, Pa, Prem0), sort(Prem0, Premisses),
    % sans axiome, les contraintes de classement n'excluent rien : elles ne sont pas posées (elles ne relient aucune composante)
    ( k_sortes:paire_disjointe(_, _, _) -> append(Identites, Classements, Contraintes) ; Contraintes = Identites ),
    Probleme = probleme(adaptateur_historique, Config.clotures, Variables, Ids, Contraintes, k_sortes:disjoints),
    statistiques(Retenus, Ecartes, EntetesEn, EntetesFr, Morceaux, Stats0),
    findall(parenthese(M, L, R, K, T, Ph),
            ( gen_assoc(M-L, Par, As), member(q(R, K, T, Ph), As) ), Parentheses0),
    sort(Parentheses0, Parentheses),
    findall(F, ( member(M-L, MLs), libelles_lus:partie(M, L, R, _, _, Ms, _), member(Mq, Ms),
                 \+ texte_de_marque(Mq, _), functor(Mq, F, _) ), Sans0),
    compter(Sans0, SansTexte),
    append([Stats0, StatsVerbes,
            [suspensions-Suspensions, contraintes_suspendues-ContraintesSuspendues, suspensions_par_referent-ParReferent,
             contraintes_de_classement-Classements, parentheses_analysees-Parentheses, marques_sans_texte-SansTexte]], Stats).

% m(Variables, Identifications, cons(Identites, Classements), Appariements, Informations, Suspendues) d'une notation
notation_du_probleme(Config, cotes(EntetesEn, EntetesFr, EntetesPropres, ClesFr), Verbes, g(N, P, Nom, MotEn),
                     m(Vars, Ids, cons(Cons3, Classements), Apps, infos(N, P, RaisonFr, ClsEn, ClsFr), Suspendues),
                     Cache0, Cache) :-
    get_assoc(P, EntetesEn, entete(_, OccsEn, ClEn)),
    get_assoc(N, ClesFr, CleFr),
    CleP = cle(Nom),
    cote(N, P, en, herite, OccsEn, VarsEnH, IdsEn, Config),
    PCleEn = p(N, en, CleP),
    VEn = [var(PCleEn, en, n, MotEn)|VarsEnH],
    findall(o(Pt, Cat, W), member(var(Pt, en, Cat, W), VEn), Uns0),
    include({N}/[o(Pt, _, _)]>>( Pt = p(N, _, _) ), Uns0, Uns),
    contraintes_cls(Config, N, P, en, ClEn, PCleEn, Cls10, ClsEn0),
    (   CleFr = aucune(RaisonFr)
    ->  VarsFr = [], IdsFr = [], Cls20 = [], ClsFr0 = sans_cote_francais, Deux = []
    ;   RaisonFr = lu,
        (   CleFr = herite(MotFr, _)
        ->  get_assoc(P, EntetesFr, entete(_, OccsFr, ClFr)), Mode = herite
        ;   CleFr = propre(MotFr), get_assoc(N, EntetesPropres, entete(_, OccsFr, ClFr)), Mode = propre
        ),
        cote(N, P, fr, Mode, OccsFr, VarsFrH, IdsFr, Config),
        PCleFr = p(N, fr, CleP),
        VarsFr = [var(PCleFr, fr, n, MotFr)|VarsFrH],
        contraintes_cls(Config, N, P, fr, ClFr, PCleFr, Cls20, ClsFr0),
        findall(o(Pt, Cat, W), member(var(Pt, fr, Cat, W), VarsFr), Deux0),
        include({N}/[o(Pt, _, _)]>>( Pt = p(N, _, _) ), Deux0, Deux)
    ),
    apparier(Config, N, Uns, Deux, Cons3, Apps, Cache0, Cache),
    % la suspension : directe (le libellé de la langue porte un verbe) ou par référent (un point de la contrainte est identifié
    % par C-trad à un point de l'autre langue, suspendu)
    verbes_de(N, en, Verbes, VsEn), verbes_de(N, fr, Verbes, VsFr),
    findall(U, member(appariement(N, U, _, _), Apps), ApEn0), sort(ApEn0, ApEn),
    findall(V, member(appariement(N, _, V, _), Apps), ApFr0), sort(ApFr0, ApFr),
    suspendre(Cls10, VsEn, VsFr, ApEn, Cls1, ClsEn0, ClsEn, Sus1),
    suspendre(Cls20, VsFr, VsEn, ApFr, Cls2, ClsFr0, ClsFr, Sus2),
    append(VEn, VarsFr, Vars), append(IdsEn, IdsFr, Ids),
    append(Cls1, Cls2, Classements), append(Sus1, Sus2, Suspendues).

% les points d'un en-tête : ceux de P (le point d'origine) et ceux de N, identifiés quand l'en-tête est hérité
cote(N, P, L, herite, Occs, Vars, Ids, Config) :- !,
    findall(var(p(Q, L, A), L, Cat, W), ( member(Q, [P, N]), member(occ(A, Cat, W), Occs) ), Vars),
    findall(meme(p(N, L, A), p(P, L, A), [prefixe_herite(N, P)-F]), ( member(occ(A, _, _), Occs), F = Config.p_pref ), Ids).
cote(N, _, L, propre, Occs, Vars, [], _) :-
    findall(var(p(N, L, A), L, Cat, W), member(occ(A, Cat, W), Occs), Vars).

contraintes_cls(Config, N, P, L, Classifieur, PCle, Cons, Info) :-
    (   Classifieur = abstention(R) -> Cons = [], Info = abstention(R)
    ;   Classifieur = tetes(As),
        (   definitions:type_libelle(N, T), T \== classe -> Cons = [], Info = abstention(type_de_la_notation(T))
        ;   definitions:type_libelle(P, T2), T2 \== classe -> Cons = [], Info = abstention(type_de_l_en_tete(T2))
        ;   iconclass:libelle(N, L, Texte), coordination(L, Texte) -> Cons = [], Info = abstention(coordination_et)
        ;   iconclass:libelle(N, L, Texte),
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
    findall(S, adaptateur_historique:sens(L, v, W, S), S0), sort(S0, Ss),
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

% C-trad : le graphe A_N (même catégorie, un sens commun dans K), sur tous les mots pleins des deux libellés, et ses arêtes vitales ;
% chaque identité cite, avec l'appariement, les liens qui créent l'arête
apparier(Config, N, Uns, Deux, Cons, Apps, Cache0, Cache) :-
    findall(U-V, ( member(o(U, Cat, _), Uns), member(o(V, Cat, _), Deux) ), Paires),
    foldl(arete(Uns, Deux), Paires, Aretes0-Cache0, []-Cache),
    sort(Aretes0, Aretes),
    aretes_vitales(Aretes, Vitales),
    F = Config.p_trad,
    findall(identite(U, V, [appariement(N, U, V)-F|Liens]),
            ( member(U-V, Vitales), liens_de_l_arete(Config.attestation, Uns, Deux, Cache, U-V, Liens) ),
            Cons),
    findall(appariement(N, U, V, vitale(Aretes)), member(U-V, Vitales), Apps).

% les faits sens(Langue, Mot, Synset) qui créent l'arête (tous les synsets communs), chacun avec son statut
liens_de_l_arete(Att, Uns, Deux, Cache, U-V, Liens) :-
    memberchk(o(U, Cat, W1), Uns), memberchk(o(V, Cat, W2), Deux),
    get_assoc(k(en, Cat, W1), Cache, S1), get_assoc(k(fr, Cat, W2), Cache, S2),
    ord_intersection(S1, S2, Communs), Communs \== [],
    findall(Lien, ( member(S, Communs), member(L-W, [en-W1, fr-W2]), lien(Att, L, Cat, W, S, Lien) ), Ls), sort(Ls, Liens).

lien(Att, L, Cat, W, S, sens(L, W, S)-F) :-
    (   adaptateur_historique:fondement(sens(L, Cat, W, S), FK) -> true ; existence_error(fondement, sens(L, Cat, W, S)) ),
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

arete(Uns, Deux, U-V, A0-C0, A-C) :-
    memberchk(o(U, Cat, W1), Uns), memberchk(o(V, Cat, W2), Deux),
    sens_memo(en, Cat, W1, S1, C0, C1), sens_memo(fr, Cat, W2, S2, C1, C),
    (   ord_intersect(S1, S2) -> A0 = [U-V|A] ; A0 = A ).

sens_memo(L, Cat, W, S, C0, C) :-
    (   get_assoc(k(L, Cat, W), C0, S) -> C = C0
    ;   findall(X, adaptateur_historique:sens(L, Cat, W, X), S0), sort(S0, S), put_assoc(k(L, Cat, W), C0, S, C)
    ).

% --- les comptes de la population ------------------------------------------------------------------------------------------

statistiques(Retenus, Ecartes, En, Fr, Morceaux, Stats) :-
    length(Retenus, NR), length(Ecartes, NE),
    findall(R, member(_-R, Ecartes), Rs), compter(Rs, ParRaison),
    findall(R, member(m(_, _, _, _, infos(_, _, R, _, _), _), Morceaux), Rf), compter(Rf, ParFr),
    findall(C, member(m(_, _, _, _, infos(_, _, _, C, _), _), Morceaux), Ce), compter_classes(Ce, ClsEn),
    findall(C, member(m(_, _, _, _, infos(_, _, _, _, C), _), Morceaux), Cf), compter_classes(Cf, ClsFr),
    assoc_to_list(En, EnL), assoc_to_list(Fr, FrL),
    length(EnL, NPe), length(FrL, NPf),
    findall(P-L-C, ( ( member(P-entete(_, _, C), EnL), L = en ; member(P-entete(_, _, C), FrL), L = fr ) ), Entetes),
    findall(P-L-Texte-Tetes,
            ( member(P-L-tetes(As), Entetes), iconclass:libelle(P, L, Texte),
              ( L == en -> get_assoc(P, En, entete(_, Os, _)) ; get_assoc(P, Fr, entete(_, Os, _)) ),
              findall(W, ( member(A, As), memberchk(occ(A, _, W), Os) ), Tetes) ),
            Classifieurs),
    Stats = [ notations_retenues-NR, notations_ecartees-NE, ecartees_par_raison-ParRaison, familles_en-NPe, familles_fr-NPf,
              cote_francais-ParFr, classement_en-ClsEn, classement_fr-ClsFr, entetes-Entetes, classifieurs-Classifieurs ].

compter(L, C) :- msort(L, S), clumped(S, C).
compter_classes(L, C) :-
    maplist([X, Y]>>( X = abstention(classifieur_modifie(_)) -> Y = abstention(classifieur_modifie) ; Y = X ), L, L1),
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
