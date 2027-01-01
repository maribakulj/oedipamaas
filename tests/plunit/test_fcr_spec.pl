/*  TESTS DE SPÉCIFICATION de FCR : un mot du libellé non représenté interdit le statut `compilee`.

    SPÉCIFICATION. SPEC_COMPLEMENT_NON_REPRESENTE.md v0.5 (31/12), SHA-256 fd93e4080e7bf5a68c015f27ba22c76d750c2d71d790ff07dd13cf2466a315ee
    (/home/user/donnees/etudes/fidelite_complements_3012/), citée « FCR-n », « In », « Dn », « Principe », « v0.2 », « v0.3 », « v0.4 » ou « v0.5 » (la version la
    plus récente prévaut). « B1 », « B2 », « I2-a », « I2-b » désignent les constats de la revue ciblée (fidelite_complements_3012/revue_v03/), dont
    la v0.4 tire ses quatre premières phrases. Le diagnostic (diagnostic/DIAGNOSTIC.md) a servi à choisir des libellés ; aucun de ses verdicts n'est un attendu : chaque mot attendu
    est établi ici d'après la spécification, sur l'arbre et sur la suffisante (que FCR ne change pas, FCR-3). Le code testé n'a servi qu'à lire des
    interfaces (formes de partie/7, mot/9, compilation/8, fichiers d'index, frequence/2 que D1 désigne) et à vérifier que les montages sont lus : quand un
    attendu dépend de ce que porte la suffisante (v0.3 : « représenté = porté par un atome »), la précondition est vérifiée sur compiler/3, sans FCR.

    ATTENDUS. Un mot est DISPENSÉ par sa fonction seulement (liste fermée) : article (DET portant PronType=Art, v0.3 ; le trait Definite seul ne suffit
    pas ; dans sa seule fonction det, v0.4), ponctuation, cc, aux, cop, expl, relatif, adposition `case` dont la relation est couverte, `mark` d'une
    complétive (ccomp, xcomp, csubj ; v0.5) ; hors complétive (advcl, acl), un `mark` n'est couvert que si un atome relie le prédicat subordonné à son
    gouverneur (v0.4) ; dispenses de l'adaptateur, positionnelles (métalangage en tête de
    libellé, exemple introduit par « e.g. », « ex. » ou « p. ex. » avec sa ponctuation, v0.4, qui ne continue pas au-delà de la phrase, v0.5, contexte avant
    « : » en classe) ; un mot n'est représenté que
    par un atome issu de son occurrence (v0.4) ; advmod de fréquence déclaré (D1). Tout autre mot est représenté par un
    atome de la suffisante, ou nommé dans complement_non_represente(Mots) (I3, qui prévaut sur D3), même s'il est déjà nommé par une autre raison (v0.3) ;
    la ligne est alors `partielle` (FCR-2), et une ligne déjà `partielle` reçoit aussi la raison ; jamais une ligne `non_prise_en_charge` ou `invalide`
    (v0.3). Une unité `fixed`/`flat` est représentée si sa tête l'est ; une locution prépositive (tête en `case`) n'est couverte que si la relation qu'elle
    introduit l'est ; les membres d'une unité non représentée sont tous nommés (v0.3). Un titre cité n'est dispensé par aucune fonction (v0.3).

    FORME DE Mots (v0.2). La liste des formes du texte, dans l'ordre ; les tests exigent la liste EXACTE quand le montage la détermine entièrement, et une
    seule raison de ce nom par ligne. Une forme est acceptée en atome ou en chaîne (type non fixé). Deux occurrences de même forme sont deux entrées, et les
    contraintes d'unité se jugent par POSITION, non par forme (v0.5). Un atome porte UNE occurrence : à deux occurrences et un atome, la seconde est
    nommée (v0.5).

    CE QUE LE FICHIER NE DÉCIDE PAS (spécification muette ou à préciser ; aucun attendu) : adposition `from`, `with`… d'un complément qu'une relation
    d'une AUTRE adposition mentionne (revue § 4.3) ; membres d'une unité dont la tête est dispensée (cc…) et non représentée (l'oracle I3 les dispense avec elle) ; membre `flat`/`fixed` d'une
    tête représentée qu'une autre raison (non_couvert) nomme (« représentée par sa tête » contre « figure aussi dans Mots ») ; référence entre parenthèses
    FERMÉES ; parties R > 1, individus, récits (hors v0.2) ; `mark` d'un mot rattaché autrement que par advcl, acl ou une complétive (nmod…) : la
    lecture large est prise (couvert par un atome qui relie ce mot à son gouverneur).
    À CONFIRMER : le métalangage en tête de libellé reste dispensé (D4, Principe), bien que la raison metalangage le nomme ; la v0.3 (« un mot déjà nommé
    par une autre raison, metalangage, figure aussi dans Mots ») est lue ici comme portant sur le métalangage HORS tête, seul non dispensé.

    GROUPES
      fcr_pronoms, fcr_relations, fcr_particules, fcr_adverbes, fcr_nombres   classes de cause : positifs, négatifs, cas limites
      fcr_dispenses        les dispenses légitimes (la ligne reste `compilee`, ou le mot dispensé n'est pas nommé)
      fcr_forme            I2 : la même forme dispensée ou nommée selon sa fonction
      fcr_v02              tranchés par la v0.2 : possessifs, « all », « à » + infinitif, mark circonstanciel, mots étrangers, « etc. », références coupées,
                           adposition sans relation, forme de Mots, ligne déjà partielle
      fcr_v03              v0.3 : référence coupée, génitif, article, « de » déterminant et « à » advmod, unités fixed/flat et locutions, titre cité,
                           métalangage hors tête, statuts sans raison
      fcr_oracle           l'oracle I3 sur des arbres et des atomes écrits à la main (sans base)
      fcr_v04_*            v0.4 : occurrence, mark, article en case, exemples
      fcr_v05              v0.5 : mark de complétive dispensé, deux occurrences pour un atome, exemple coupé par la phrase, forme de Mots par position,
                           et un générateur propre à ces quatre points
      fcr_invariants       I1, I3, I4, I5, D2 sur les montages
      fcr_cas_reel         31A2523, lectures des deux analyseurs
      fcr_generateur       arbres composés, graine fixée et graine variable
      fcr_commandes        compiler_tout.pl et compiler_definitions.pl sur une base réduite aux montages (FCR-1, D5)
      fcr_index            diff de l'index entier (I1, I5), forme de Mots et bilan (I3) sur deux index donnés par l'environnement
      fcr_index_definitions  diff des définitions (I1, I5, FCR-3, D5) sur deux definitions_index.pl donnés par l'environnement

    ENVIRONNEMENT
      OEDIPAMAAS_BASE                  base compilée (iconclass.qlf, wordnet.qlf, ressources.qlf, defauts_ressource.pl…). Absente : tous les groupes sont SAUTÉS,
                                       avec un message (fcr_oracle tourne quand même) ; donnée et incomplète : les tests ÉCHOUENT.
      OEDIPAMAAS_INDEX_AVANT_FCR       requetes_index.pl produit sans FCR, avec la même base
      OEDIPAMAAS_INDEX_APRES_FCR       requetes_index.pl produit avec FCR ; les deux absents : fcr_index est SAUTÉ, avec un message ; un seul : échec.
                                       Le groupe se rejoue pour chacune des quatre variantes (UDPipe, Stanza, avec et sans registre : I1) ; il demande
                                       OEDIPAMAAS_BASE = la base (libelles_lus.pl) des mêmes lectures que ces index.
      OEDIPAMAAS_DEFINITIONS_AVANT_FCR, OEDIPAMAAS_DEFINITIONS_APRES_FCR
                                       les deux definitions_index.pl ; les deux absents : fcr_index_definitions est SAUTÉ, avec un message ; un seul : échec.
      OEDIPAMAAS_FCR_RELEVE            facultatif : fichier où écrire toutes les lignes que le bilan I3 signale (hors dépôt)
      OEDIPAMAAS_GRAINE                graine variable du générateur (défaut : horloge, écrite sur la sortie d'erreur) ; la graine fixée est 20261230.

    Les arbres sont dans donnees_fcr/arbres.pl (sorties des deux analyseurs) ; les arbres écrits à la main sont ci-dessous.
    UN TEST QUI ÉCHOUE est un résultat : il ne s'affaiblit pas (rôle : ingénieur de tests).  */
:- encoding(utf8).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/fidelite', []).
:- use_module('../../oedipamaas/socle/necessaire_separee', []).
:- use_module('../../oedipamaas/socle/raisonnement', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(aggregate)).
:- use_module(library(assoc)).

:- include('donnees_fcr/arbres.pl').

:- dynamic libelles_lus:partie/7.
:- dynamic dossier_des_tests/1, base_chargee/0, memo_compilation/3.
:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).

% ================================================================================================================================
% Conditions et chargements
% ================================================================================================================================

base_dir(B) :- getenv('OEDIPAMAAS_BASE', B0), B0 \== '', B = B0.
base_donnee :- base_dir(_).

index_donnes :-
    base_donnee,
    ( getenv('OEDIPAMAAS_INDEX_AVANT_FCR', A), A \== '' -> true ; getenv('OEDIPAMAAS_INDEX_APRES_FCR', B), B \== '' ).

:- initialization(annoncer).
definitions_donnees :-
    base_donnee,
    ( getenv('OEDIPAMAAS_DEFINITIONS_AVANT_FCR', A), A \== '' -> true ; getenv('OEDIPAMAAS_DEFINITIONS_APRES_FCR', B), B \== '' ).

annoncer :-
    (   definitions_donnees -> true
    ;   format(user_error, "test_fcr_spec : groupe fcr_index_definitions SAUTE : OEDIPAMAAS_DEFINITIONS_AVANT_FCR et _APRES_FCR absents (I1 sur les definitions non mesure)~n", [])
    ),
    (   base_donnee -> true
    ;   format(user_error, "test_fcr_spec : tous les groupes sauf fcr_oracle SAUTES : OEDIPAMAAS_BASE absente (environnement sans base)~n", [])
    ),
    (   index_donnes -> true
    ;   format(user_error, "test_fcr_spec : groupe fcr_index SAUTE : OEDIPAMAAS_INDEX_AVANT_FCR et OEDIPAMAAS_INDEX_APRES_FCR absents (I1 sur l'index entier non mesure)~n", [])
    ).

charger :-
    (   base_chargee -> true
    ;   base_dir(B),
        oedipamaas:charger_base(B),
        directory_file_path(B, 'ressources.qlf', R), load_files(R, []),
        % le corpus de la base : le lemme français se lit sur les formes attestées des libellés chargés ; sans lui, un montage ne
        % compile pas comme la base (73D25 fr)
        directory_file_path(B, 'libelles_lus.pl', Corpus), load_files(Corpus, []),
        fidelite:charger_registre_de_la_base(B),
        assertz(base_chargee)
    ).

% ================================================================================================================================
% La compilation d'un montage par le point d'entrée de la spécification (FCR-1 : compiler_avec_voisins/3)
% ================================================================================================================================

% avec_parties(+Ns, +Clauses, :But) : But s'exécute avec les seules Clauses pour les notations Ns ; l'état d'avant est rétabli (le groupe fcr_index
% charge les vrais libellés)
:- meta_predicate avec_parties(+, +, 0).
avec_parties(Ns, Clauses, But) :-
    findall(libelles_lus:partie(N, L, R, G, T, M, P), ( member(N, Ns), libelles_lus:partie(N, L, R, G, T, M, P) ), Avant),
    setup_call_cleanup(
        ( oter(Ns), maplist(assertz, Clauses), abolish_all_tables ),
        once(But),
        ( oter(Ns), maplist(assertz, Avant), abolish_all_tables )).
oter(Ns) :- forall(member(N, Ns), retractall(libelles_lus:partie(N, _, _, _, _, _, _))).

compiler_partie(N, L, Clauses, C) :-
    charger,
    avec_parties([N], Clauses, requetes_iconclass:compiler_avec_voisins(N, L, C)).

% le montage écrit à la spécification : une notation fabriquée par (clé, analyseur), une seule langue
montage(Cle, An, N, L, Txt, Ph) :-
    fcr_arbre(Cle, An, L, Txt, Ph),
    atomic_list_concat(['F9FCR', An, Cle], '_', N).

compiler_arbre(Cle, An, C) :-
    (   memo_compilation(arbre(Cle, An), _, C0) -> C = C0
    ;   montage(Cle, An, N, L, Txt, Ph), !,
        compiler_partie(N, L, [libelles_lus:partie(N, L, 1, propre, Txt, [], Ph)], C),
        assertz(memo_compilation(arbre(Cle, An), N, C))
    ).

% un libellé réel : les deux langues de la base du même analyseur sont posées, comme dans la base (C9 compare les deux)
compiler_reel(N, An, L, C) :-
    (   memo_compilation(reel(N, An, L), _, C0) -> C = C0
    ;   charger,
        findall(libelles_lus:partie(N, Lg, 1, propre, T, [], P), fcr_arbre_reel(N, An, Lg, T, P), Cl),
        Cl \== [],
        avec_parties([N], Cl, requetes_iconclass:compiler_avec_voisins(N, L, C)),
        assertz(memo_compilation(reel(N, An, L), N, C))
    ).

% les arbres écrits à la main : w(Forme, Lemme, Upos, Traits, Tete, Dep), les positions sont calculées
mots_lus(Ws, Net, Ms) :- mots_lus(Ws, 1, 0, Fs, Ms), atomic_list_concat(Fs, Net).
mots_lus([], _, _, [], []).
mots_lus([w(F, Lm, U, Tr, H, Dp)|Ws], I, Prec, [Txt|Fs], [mot(I, F, Lm, U, Tr, H, Dp, Deb, Fin)|Ms]) :-
    (   I == 1 -> Deb = 0, Txt = F ; Deb is Prec + 1, atom_concat(' ', F, Txt) ),
    atom_length(F, Len), Fin is Deb + Len, I1 is I + 1,
    mots_lus(Ws, I1, Fin, Fs, Ms).

compiler_mots(Cle, L, Ws, Ph, C) :-
    mots_lus(Ws, Net, Ms), Ph = [phrase(Ms)],
    atomic_list_concat(['F9FCR_h', Cle], '_', N),
    compiler_partie(N, L, [libelles_lus:partie(N, L, 1, propre, Net, [], Ph)], C).

det(Forme, Tete, w(Forme, Forme, 'DET', ['PronType'='Art'], Tete, det)).
nom(Forme, Lemme, Tete, Dep, w(Forme, Lemme, 'NOUN', ['Number'='Sing'], Tete, Dep)).
adp(Forme, Tete, w(Forme, Forme, 'ADP', [], Tete, case)).

% ================================================================================================================================
% L'oracle des raisons et des mots nommés
% ================================================================================================================================

statut(compilation(_, _, _, _, _, St, _, _), St).
raisons(compilation(_, _, _, _, _, _, Rs, _), Rs).
suffisante(compilation(_, _, _, requete(_, F), _, _, _, _), F).

% les feuilles d'un terme : atomes et chaînes, découpés aux espaces, en minuscules
feuilles(T, Fs) :- findall(F, feuille(T, F), Fs0), sort(Fs0, Fs).
feuille(T, F) :- ( atom(T) ; string(T) ), !, split_string(T, " ", " ", Ps), member(P, Ps), P \== "", string_lower(P, Q), atom_string(F, Q).
feuille(T, F) :- compound(T), !, arg(_, T, A), feuille(A, F).

raisons_fcr(C, Mss) :- raisons(C, Rs), findall(M, member(complement_non_represente(M), Rs), Mss).
mots_fcr(C, Fs) :- raisons_fcr(C, Mss), feuilles(Mss, Fs).
a_fcr(C) :- raisons_fcr(C, [_|_]).

formes_du_mot(mot(_, F, Lm, _, _, _, _, _, _), Ws) :- downcase_atom(F, A), downcase_atom(Lm, B), sort([A, B], Ws).
est_nomme(Feuilles, M) :- formes_du_mot(M, Ws), member(W, Ws), memberchk(W, Feuilles), !.
forme_atome(T, A) :- ( atom(T) -> A = T ; string(T), atom_string(A, T) ).

mot_de(Ph, M) :- member(phrase(Ms), Ph), member(M, Ms).
% le mot d'un attendu : une forme, ou Position-Forme quand la forme se répète (casse indifférente dans la DÉSIGNATION seulement)
attendu_mot(Ph, I-F, M) :- !, M = mot(I, F0, _, _, _, _, _, _, _), downcase_atom(F, G), mot_de(Ph, M), downcase_atom(F0, G).
attendu_mot(Ph, F, M) :- M = mot(_, F0, _, _, _, _, _, _, _), downcase_atom(F, G), mot_de(Ph, M), downcase_atom(F0, G), !.
mot_attendu(Ph, A, M) :- once(attendu_mot(Ph, A, M)).

% les formes du texte des mots attendus, dans l'ordre du texte : la valeur exacte de Mots
formes_attendues(Ph, Attendus, Formes) :-
    maplist(mot_attendu(Ph), Attendus, Ms),
    map_list_to_pairs([mot(I, _, _, _, _, _, _, _, _), I]>>true, Ms, Ps), sort(1, @<, Ps, Ps1), pairs_values(Ps1, Ms1),
    maplist([mot(_, F, _, _, _, _, _, _, _), F]>>true, Ms1, Formes).

% verifier_perte(+Libelle, +Ph, +Compilation, +Attendus) : FCR-2, le Principe et la forme de Mots. La ligne est `partielle` et porte UNE raison
% complement_non_represente(Mots), Mots = exactement les formes du texte des mots attendus, dans l'ordre.
verifier_perte(Lib, Ph, C, Attendus) :-
    formes_attendues(Ph, Attendus, Att),
    statut(C, St), raisons_fcr(C, Mss), raisons(C, Rs),
    (   St == partielle, Mss = [Mots], is_list(Mots), maplist(forme_atome, Mots, As), As == Att -> true
    ;   format(user_error, "~n  libelle ~w : attendu partielle + complement_non_represente(~q) ; obtenu statut ~w, raisons ~q~n", [Lib, Att, St, Rs]),
        fail
    ).

% verifier_nomme(+Libelle, +Ph, +Compilation, +Obligatoires, +Interdits) : quand le reste du montage n'est pas entièrement déterminé par la spécification,
% les Obligatoires sont nommés (ligne partielle), les Interdits (dispensés par leur fonction) ne le sont pas
verifier_nomme(Lib, Ph, C, Oui, Non) :-
    maplist(mot_attendu(Ph), Oui, MOui), maplist(mot_attendu(Ph), Non, MNon),
    mots_fcr(C, Fs), statut(C, St), raisons(C, Rs),
    (   St == partielle, a_fcr(C),
        forall(member(M, MOui), est_nomme(Fs, M)), \+ ( member(N, MNon), est_nomme(Fs, N) ) -> true
    ;   format(user_error, "~n  libelle ~w : attendu partielle nommant ~w et pas ~w ; obtenu statut ~w, raisons ~q~n", [Lib, Oui, Non, St, Rs]), fail
    ).

% verifier_nomme_ou_porte(+Libelle, +Ph, +Compilation, +Mots) : I3 sur des mots qu'un atome pourrait légitimement porter (nom, mot étranger) : chacun est
% nommé, ou porté par la suffisante ; s'il est nommé, la ligne n'est pas `compilee`
verifier_nomme_ou_porte(Lib, Ph, C, Mots) :-
    maplist(mot_attendu(Ph), Mots, Ms), mots_fcr(C, Fs), statut(C, St), raisons(C, Rs),
    (   suffisante(C, F) -> atomes_de(F, As) ; As = [] ),
    (   memberchk(St, [compilee, partielle]),
        forall(member(M, Ms), ( est_nomme(Fs, M) -> St == partielle ; porte_par_un_atome(Ph, M, As) )) -> true
    ;   format(user_error, "~n  libelle ~w : ~w ni nommes ni representes ; statut ~w, raisons ~q, atomes ~q~n", [Lib, Mots, St, Rs, As]), fail
    ).
porte_par_un_atome(Ph, M, As) :- nth1(S, Ph, phrase(Ms)), memberchk(M, Ms), !, represente(S, M, Ms, As).

% verifier_intacte(+Libelle, +Compilation) : une ligne sans perte reste `compilee` et ne porte pas la raison (négatif)
verifier_intacte(Lib, C) :-
    statut(C, St), raisons(C, Rs),
    (   St == compilee, \+ a_fcr(C) -> true
    ;   format(user_error, "~n  libelle ~w : attendu compilee sans complement_non_represente ; obtenu ~w ~q~n", [Lib, St, Rs]), fail
    ).

% verifier_non_nommes(+Libelle, +Ph, +Compilation, +Mots) : ces mots dispensés ne sont jamais un reste, quel que soit le statut de la ligne
verifier_non_nommes(Lib, Ph, C, Mots) :-
    maplist(mot_attendu(Ph), Mots, Ms), mots_fcr(C, Fs),
    include(est_nomme(Fs), Ms, Nommes),
    (   Nommes == [] -> true ; raisons(C, Rs), format(user_error, "~n  libelle ~w : ~w ne devait pas etre nomme ; raisons ~q~n", [Lib, Mots, Rs]), fail ).

% la forme de Mots, sur n'importe quelle ligne (v0.2) : au plus une raison, liste non vide de formes du texte dans l'ordre, jamais sur une ligne `compilee`,
% jamais non plus sur une ligne `invalide` ou `non_prise_en_charge` (v0.3), et une expression `fixed` nommée l'est en entier (`flat` : la tête nommée
% entraîne ses membres). v0.5 : la comparaison se fait par POSITION, non par forme (deux « Venus » sont deux mots). Mots ne porte que des formes : il
% est bien formé s'il existe UN choix de positions, dans l'ordre du texte, une par entrée, qui respecte les unités
% v0.8 (M1) : une tête dispensée par sa fonction ne dispense plus son unité ; un membre `fixed` d'une telle tête, non dispensé par sa propre
% fonction, peut être nommé sans elle (« well » de « as well as »)
forme_valide(Ph, St, Rs) :-
    findall(M, member(complement_non_represente(M), Rs), Mss),
    (   Mss == [] -> true
    ;   Mss = [Mots], is_list(Mots), Mots \== [], St == partielle,
        maplist(forme_atome, Mots, As),
        findall(p(S, I, F, D, H), ( nth1(S, Ph, phrase(Ms)), member(mot(I, F, _, _, _, H, D, _, _), Ms) ), Places),
        once(( plongement(As, Places, Nommes), unites_coherentes(Ph, Places, Nommes) ))
    ).
% plongement(+Formes, +Places, -Nommes) : les places nommées, clés Phrase-Position
plongement([], _, []).
plongement([A|As], [p(S, I, F, _, _)|Ps], [S-I|Ns]) :- F == A, plongement(As, Ps, Ns).
plongement([A|As], [_|Ps], Ns) :- plongement([A|As], Ps, Ns).
% v0.3 : les mots d'une unité `fixed` sont tous nommés ou aucun ; une tête nommée ne laisse aucun membre `flat` hors de Mots
unites_coherentes(Ph, Places, Nommes) :-
    forall(( member(p(S, I, _, fixed, H), Places) ),
           ( memberchk(S-I, Nommes) -> ( memberchk(S-H, Nommes) -> true ; sous_tete_dispensee(Ph, S, I) ) ; \+ memberchk(S-H, Nommes) )),
    forall(( member(p(S, I, _, D, H), Places), memberchk(D, [flat, 'flat:name', 'flat:foreign']), memberchk(S-H, Nommes) ), memberchk(S-I, Nommes)).

% v0.8 (M1) : le mot I de la phrase S est membre d'une unité dont la tête est dispensée par sa fonction, et ne l'est pas par la sienne
sous_tete_dispensee(Ph, S, I) :-
    nth1(S, Ph, phrase(Ms)), M = mot(I, _, _, _, _, _, _, _, _), memberchk(M, Ms),
    tete_de_l_unite(M, Ms, T), T \== M, dispense_fonction(_, T, Ms), \+ dispense_fonction(_, M, Ms).
tete_de_l_unite(M, Ms, T) :- ( membre_d_unite(M, Ms, H) -> tete_de_l_unite(H, Ms, T) ; T = M ).

% verifier_suite_nommee(+Libelle, +Ph, +Compilation, +Mots) : I3 sur des mots qu'aucune dispense ne couvre : chacun est porté par la suffisante ou nommé ;
% au moins un n'est porté par aucun atome (précondition : le montage discrimine), la ligne est alors `partielle`
verifier_suite_nommee(Lib, Ph, C, Mots) :-
    maplist(mot_attendu(Ph), Mots, Ms), mots_fcr(C, Fs), statut(C, St), raisons(C, Rs),
    (   suffisante(C, F) -> atomes_de(F, As) ; As = [] ),
    exclude({Ph, As}/[M]>>porte_par_un_atome(Ph, M, As), Ms, Perdus),
    assertion(Perdus \== []),
    (   St == partielle, forall(member(M1, Perdus), est_nomme(Fs, M1)) -> true
    ;   format(user_error, "~n  libelle ~w : ~w doivent etre portes ou nommes ; statut ~w, raisons ~q, atomes ~q~n", [Lib, Mots, St, Rs, As]), fail
    ).

% completive_dispensee(+Cle, +Langue, +Mots, +Marks) : le mark n'est pas nommé ; si tous les AUTRES mots sont dispensés ou portés (l'oracle I3 sur la
% suffisante, sans aucun Mots), la ligne n'a pas la raison du tout
completive_dispensee(Cle, L, Ws, Marks) :-
    compiler_mots(Cle, L, Ws, Ph, C), verifier_non_nommes(Cle, Ph, C, Marks),
    (   suffisante(C, F), residu(genre, L, Ph, F, [], []) -> assertion(\+ a_fcr(C)) ; true ).

% le nombre d'entrées de Mots de cette forme (casse indifférente)
entrees(C, Forme, N) :- raisons_fcr(C, Mss), append(Mss, Mots), aggregate_all(count, ( member(M, Mots), forme_atome(M, A), downcase_atom(A, Forme) ), N).

perte_arbre(Cle, An, Attendus) :-
    compiler_arbre(Cle, An, C), montage(Cle, An, _, _, Txt, Ph), !, verifier_perte(Txt-An, Ph, C, Attendus).
intacte_arbre(Cle, An) :-
    compiler_arbre(Cle, An, C), montage(Cle, An, _, _, Txt, _), !, verifier_intacte(Txt-An, C).
non_nommes_arbre(Cle, An, Mots) :-
    compiler_arbre(Cle, An, C), montage(Cle, An, _, _, Txt, Ph), !, verifier_non_nommes(Txt-An, Ph, C, Mots).

perte_reelle(N, An, L, Attendus) :-
    compiler_reel(N, An, L, C), fcr_arbre_reel(N, An, L, Txt, Ph), !, verifier_perte(N-An-Txt, Ph, C, Attendus).
intacte_reelle(N, An, L) :-
    compiler_reel(N, An, L, C), fcr_arbre_reel(N, An, L, Txt, _), !, verifier_intacte(N-An-Txt, C).

deux(udpipe). deux(stanza).

% ================================================================================================================================
% Les tables d'attendus : (clé du montage, analyseur, mots perdus), établies d'après le Principe
% ================================================================================================================================

% Classe A : complément à tête pronominale. Un pronom (ou « each other ») n'a pas de variable : il est perdu avec l'adposition de la relation.
pronom_perdu(recip, udpipe, [against, each, other]).          % réciproque (UDPipe : « each » det sans PronType=Art, « other » nmod)
pronom_perdu(recip, stanza, [against, each, other]).          % réciproque (« each » PronType=Rcp, « other » fixed : chaque mot est nommé, I3)
pronom_perdu(recip_fr, stanza, [une, contre, autre]).
pronom_perdu(fighting_each, udpipe, [each, other]).           % réciproque objet, sans adposition
pronom_perdu(fighting_each, stanza, [each, other]).
pronom_perdu(arms_each, udpipe, [around, each, other]).
pronom_perdu(arms_each, stanza, [around, each, other]).
pronom_perdu(anaph_over, udpipe, [over, him]).                % anaphorique
pronom_perdu(anaph_over, stanza, [over, him]).
pronom_perdu(anaph_with, stanza, [with, him]).
pronom_perdu(anaph_fr, udpipe, [devant, lui]).
pronom_perdu(anaph_fr, stanza, [devant, lui]).
pronom_perdu(indef_fr, udpipe, ['d\'', autres]).              % indéfini ; « autres » hors de la tête : D4
pronom_perdu(indef_fr, stanza, ['d\'', autres]).
pronom_perdu(with_others, udpipe, [avec, autres]).            % « d' » article : dispensé
pronom_perdu(with_others, stanza, [avec, autres]).
pronom_perdu(prep_of_lost, udpipe, [of, each]).
pronom_perdu(prep_of_lost, stanza, [of, each]).
pronom_perdu(refl_en, udpipe, [at, himself]).                 % réfléchi complément (obl), non explétif
pronom_perdu(refl_en, stanza, [at, himself]).
pronom_perdu(expl_se, udpipe, [se]).                          % « se » lu obj : un complément, pas un explétif
pronom_perdu(se_battant, udpipe, [se]).

% Classe B : relation prépositionnelle perdue
relation_perdue(behind_stage, udpipe, [behind]).
relation_perdue(behind_stage, stanza, [behind]).
relation_perdue(derriere_scene, udpipe, ['derrière']).
relation_perdue(derriere_scene, stanza, ['derrière']).
relation_perdue(noces_or, udpipe, ['d\'', or]).
relation_perdue(noces_or, stanza, ['d\'', or]).
relation_perdue(or_nom, udpipe, ['d\'', or]).
relation_perdue(or_nom, stanza, ['d\'', or]).
relation_perdue(behind_alone, stanza, [par, 'derrière']).

% Classe C : particule verbale
particule_perdue(carry_off, stanza, [off]).
particule_perdue(cut_off, stanza, [off]).
particule_perdue(sets_out, udpipe, [out]).
particule_perdue(sets_out, stanza, [out]).

% Classe C : adverbe restrictif (advmod hors de la liste de fréquence, D1)
adverbe_perdu(very_old, udpipe, [very]).
adverbe_perdu(very_old, stanza, [very]).
adverbe_perdu(naked_very, udpipe, [very]).
adverbe_perdu(naked_very, stanza, [very]).
adverbe_perdu(tres_vieux, udpipe, ['très']).
adverbe_perdu(tres_vieux, stanza, ['très']).
adverbe_perdu(encore, udpipe, [encore]).
adverbe_perdu(encore, stanza, [encore]).
adverbe_perdu(again, stanza, [again]).
adverbe_perdu(tout_corps, udpipe, [tout]).

% Classe C : nombre en chiffres
nombre_perdu(twelve_hours, udpipe, ['12']).
nombre_perdu(twelve_hours, stanza, ['12']).
nombre_perdu(apostles12, udpipe, ['12']).
nombre_perdu(apostles12, stanza, ['12']).
nombre_perdu(dogs3, udpipe, ['3']).
nombre_perdu(dogs3, stanza, ['3']).
nombre_perdu(douze_heures, udpipe, ['12']).
nombre_perdu(douze_heures, stanza, ['12']).
nombre_perdu(num1, udpipe, ['12']).                           % « the number 12 » : appos (UDPipe), dep (Stanza)
nombre_perdu(num1, stanza, ['12']).
nombre_perdu(num2, udpipe, ['14']).                           % « Louis 14 » : le nom seul est lu
nombre_perdu(num2, stanza, ['14']).

% ================================================================================================================================
% Classe A
% ================================================================================================================================
:- begin_tests(fcr_pronoms, [condition(base_donnee)]).

test(positif, [forall(pronom_perdu(Cle, An, Ms))]) :- perte_arbre(Cle, An, Ms).

% négatif : un complément nominal à variable liée est représenté, son adposition couverte
test(negatif_complement_nominal, [forall(deux(An))]) :- intacte_arbre(man_dog, An), intacte_arbre(homme_chien, An).

% cas limite : « se » explétif (expl:*) de la même phrase que le « se » objet : dispensé par sa fonction
test(limite_se_expletif) :- intacte_arbre(expl_se, stanza), intacte_arbre(se_battant, stanza), intacte_arbre(expl_se2, stanza).
test(limite_se_expletif_udpipe) :- intacte_arbre(expl_se2, udpipe).

% lectures réelles : réciproque, anaphorique, indéfini, réfléchi
test(reel, [forall(member(N-An-L-Ms, [ '71E1211'-udpipe-en-[with, him], '71E1211'-stanza-en-[with, him],
                                       '71E1211'-udpipe-fr-[avec, lui], '71E1211'-stanza-fr-[avec, lui],
                                       '71W5312'-udpipe-en-[over, him], '71W5312'-stanza-en-[over, him],
                                       '71W5312'-udpipe-fr-[sur, lui], '71W5312'-stanza-fr-[sur, lui],
                                       '73A624'-stanza-en-[before, her], '73A624'-stanza-fr-[devant, elle], '73A624'-udpipe-fr-[devant, elle],
                                       '73D733'-udpipe-fr-['d\'', autres], '73D733'-stanza-fr-['d\'', autres],
                                       '31A2525'-udpipe-en-[of, each, other], '31A2525'-udpipe-fr-[une, sur, autre],
                                       '46C131411'-udpipe-fr-[se] ]))]) :-
    perte_reelle(N, An, L, Ms).

:- end_tests(fcr_pronoms).

% ================================================================================================================================
% Classe B
% ================================================================================================================================
:- begin_tests(fcr_relations, [condition(base_donnee)]).

test(positif, [forall(relation_perdue(Cle, An, Ms))]) :- perte_arbre(Cle, An, Ms).

test(positif_mot_avec_preposition_fixe) :-        % pronom sous préposition, forme quelconque (écrit à la main)
    Ws = [W1, W2, W3], nom(man, man, 0, root, W1), adp(with, 3, W2), W3 = w(pendant, pendant, 'PRON', [], 1, nmod),
    compiler_mots(rel_pron, en, Ws, Ph, C), verifier_perte('man with pendant', Ph, C, [with, pendant]).

% l'adposition n'est couverte que si LA RELATION QU'ELLE INTRODUIT l'est (Principe) : la même préposition, lue ailleurs dans le libellé, ne la
% couvre pas
test(positif_preposition_homonyme) :-
    Ws = [W1, W2, W3, W4, W5, W6], nom(man, man, 0, root, W1), adp(with, 4, W2), det(a, 4, W3), nom(dog, dog, 1, nmod, W4),
    adp(with, 6, W5), W6 = w(him, he, 'PRON', ['PronType'='Prs'], 1, nmod),
    compiler_mots(prep_homonyme, en, Ws, Ph, C), verifier_perte('man with a dog with him', Ph, C, [5-with, 6-him]).

% négatif : la relation couverte par un atome relation/3 couvre l'adposition
test(negatif_relation_lue, [forall(( member(Cle, [horse_head, tete_cheval, car_park]), deux(An) ))]) :- intacte_arbre(Cle, An).

% cas limite : le même complément, « of gold », est lu quand sa tête n'est pas « or » (le nom représenté n'est pas un reste)
test(limite_complement_represente, [forall(deux(An))]) :- intacte_arbre(golden_en, An).
test(limite_preposition_francaise_lue) :- intacte_arbre(pendant_fr, stanza).

test(reel, [forall(( member(N-L-Ms, ['48C812'-en-[behind], '48C812'-fr-['derrière'], '42D2543'-fr-['d\'', or]]), deux(An) ))]) :-
    perte_reelle(N, An, L, Ms).
test(reel_particules_de_lieu) :-
    perte_reelle('31A2514', stanza, fr, [par, 'derrière']),
    perte_reelle('31A2321', udpipe, fr, [en]).                % « en » lu advmod de « avant » : dépendance non représentée
test(reel_negatif, [forall(deux(An))]) :- intacte_reelle('42D2543', An, en).

:- end_tests(fcr_relations).

% ================================================================================================================================
% Particule verbale
% ================================================================================================================================
:- begin_tests(fcr_particules, [condition(base_donnee)]).

test(positif, [forall(particule_perdue(Cle, An, Ms))]) :- perte_arbre(Cle, An, Ms).

% négatif : un verbe sans particule reste intact
test(negatif_verbe_sans_particule, [forall(deux(An))]) :- intacte_arbre(rel_sword, An), intacte_arbre(expl_fr, An).

% cas limite : la même forme « out » en préposition dont la relation est lue est couverte
test(limite_out_preposition) :-
    Ws = [W1, W2, W3], nom(man, man, 0, root, W1), adp(out, 3, W2), nom(window, window, 1, nmod, W3),
    compiler_mots(part_out, en, Ws, _, C), verifier_intacte('man out window', C).

:- end_tests(fcr_particules).

% ================================================================================================================================
% Adverbes
% ================================================================================================================================
:- begin_tests(fcr_adverbes, [condition(base_donnee)]).

test(positif, [forall(adverbe_perdu(Cle, An, Ms))]) :- perte_arbre(Cle, An, Ms).

test(reel, [forall(( member(N-L-Ms, ['31A431'-en-[very], '31A431'-fr-['très']]), deux(An) ))]) :- perte_reelle(N, An, L, Ms).

% négatif (D1) : un advmod de fréquence déclaré est dispensé
test(negatif_frequence, [forall(( member(Cle, [sometimes, sometimes2, parfois, souvent, often, mostly, usually]), deux(An) ))]) :-
    intacte_arbre(Cle, An).

% D1 sur toute la liste déclarée par la ressource, à la même place : jamais un reste
test(negatif_toute_la_liste_declaree, [forall(( necessaire_separee:frequence(L, Fs), member(F, Fs) ))]) :-
    frequence_montee(L, F, Ws), atomic_list_concat([freq, F], '_', Cle),
    compiler_mots(Cle, L, Ws, Ph, C), verifier_non_nommes(F, Ph, C, [F]).

% cas limite (D1) : la dispense tient à la fonction advmod ; le même mot en apposition est un reste
test(limite_frequence_hors_advmod) :-
    Ws = [W1, W2, W3, W4, W5], nom(man, man, 0, root, W1), adp(with, 4, W2), det(a, 4, W3), nom(dog, dog, 1, nmod, W4),
    W5 = w(often, often, 'ADV', [], 1, appos),
    compiler_mots(freq_appos, en, Ws, Ph, C), verifier_perte('man with a dog often', Ph, C, [often]).

:- end_tests(fcr_adverbes).

frequence_montee(en, F, [w(man, man, 'NOUN', [], 0, root), w(F, F, 'ADV', [], 5, advmod), w(with, with, 'ADP', [], 5, case),
                          w(a, a, 'DET', ['PronType'='Art'], 5, det), w(dog, dog, 'NOUN', [], 1, nmod)]).
frequence_montee(fr, F, [w(homme, homme, 'NOUN', [], 0, root), w(F, F, 'ADV', [], 5, advmod), w(avec, avec, 'ADP', [], 5, case),
                          w(un, un, 'DET', ['PronType'='Art'], 5, det), w(chien, chien, 'NOUN', [], 1, nmod)]).

% ================================================================================================================================
% Nombres en chiffres
% ================================================================================================================================
:- begin_tests(fcr_nombres, [condition(base_donnee)]).

test(positif, [forall(nombre_perdu(Cle, An, Ms))]) :- perte_arbre(Cle, An, Ms).

test(reel, [forall(deux(An))]) :- perte_reelle('23R31', An, en, ['12']).

% négatif : un nombre qui est lui-même l'entité (représenté par type(_, '12')) n'est pas un reste
test(negatif_nombre_represente) :-
    Ws = [W1, W2], det(the, 2, W1), W2 = w('12', '12', 'NOUN', [], 0, root),
    compiler_mots(num_racine, en, Ws, _, C), verifier_intacte('the 12', C).

% cas limite : chiffres sans adposition ni adjectif, et un libellé français
test(limite_nombre_fr) :-
    Ws = [W1, W2], W1 = w('7', '7', 'NUM', ['NumType'='Card'], 2, nummod), nom(chiens, chien, 0, root, W2),
    compiler_mots(num_fr, fr, Ws, Ph, C), verifier_perte('7 chiens', Ph, C, ['7']).

:- end_tests(fcr_nombres).

% ================================================================================================================================
% Les dispenses légitimes (Principe ; I1 : une ligne sans perte ne change pas)
% ================================================================================================================================
:- begin_tests(fcr_dispenses, [condition(base_donnee)]).

test(article, [forall(deux(An))]) :- intacte_arbre(man_dog, An), intacte_arbre(homme_chien, An).

% v0.3 : « Article = déterminant portant PronType=Art » ; un déterminant à seul trait Definite est donc nommé (attendu inversé par rapport à la v0.2)
test(article_definite_seul_nomme) :-
    Ws = [w(the, the, 'DET', ['Definite'='Def'], 2, det), W2, W3, W4, W5],
    nom(man, man, 0, root, W2), adp(with, 5, W3), W4 = w(a, a, 'DET', ['Definite'='Ind'], 5, det), nom(dog, dog, 2, nmod, W5),
    compiler_mots(det_definite, en, Ws, Ph, C), verifier_perte('the man with a dog (Definite seul)', Ph, C, [1-the, 4-a]).

test(ponctuation, [forall(( member(Cle, [punct_dot, punct_fr, punct_q]), deux(An) ))]) :- intacte_arbre(Cle, An).

test(coordination_cc, [forall(( member(Cle, [cc_en, cc_or_en]), deux(An) ))]) :- intacte_arbre(Cle, An).

test(auxiliaire_et_copule, [forall(( member(Cle, [lion_sleeping, lion_dort, king_old, roi_vieux, cop_dog]), deux(An) ))]) :-
    intacte_arbre(Cle, An).

% mark d'une complétive (ccomp, xcomp, csubj) : DISPENSÉ (Principe, liste fermée ; v0.5 retire la mention « ou complétive » de la v0.4, erreur de
% rédaction : l'attendu de la v0.4 est inversé). La suffisante de ces montages ne relie pas les deux prédicats (précondition vérifiée) : la dispense ne
% vient que de la fonction
test(mark_completive_dispensee, [forall(member(Cle-L-G-H-Ws-M,
        [ csubj-fr-6-4-[w(que, que, 'SCONJ', [], 4, mark), w(le, le, 'DET', ['PronType'='Art'], 3, det), w(roi, roi, 'NOUN', [], 4, nsubj),
                    w(dort, dormir, 'VERB', ['VerbForm'='Fin'], 6, csubj), w(est, 'être', 'AUX', [], 6, cop), w('étrange', 'étrange', 'ADJ', [], 0, root)]-que,
          ccomp-en-2-5-[w(man, man, 'NOUN', [], 0, root), w(knowing, know, 'VERB', ['VerbForm'='Ger'], 1, acl), w(that, that, 'SCONJ', [], 5, mark),
                    w(dogs, dog, 'NOUN', [], 5, nsubj), w(sleep, sleep, 'VERB', [], 2, ccomp)]-that,
          xcomp-en-2-4-[w(man, man, 'NOUN', [], 0, root), w(wanting, want, 'VERB', ['VerbForm'='Ger'], 1, acl), w(to, to, 'PART', [], 4, mark),
                    w(sleep, sleep, 'VERB', ['VerbForm'='Inf'], 2, xcomp)]-to ]))]) :-
    atom_concat(mark_, Cle, K), atom_concat(pre_, K, Kp), precondition_montage(Kp, L, Ws, F), atomes_de(F, As),
    assertion(\+ ( member(A, As), lien_de_subordination(A, 1, H, G, []) )),
    completive_dispensee(K, L, Ws, [M]).

test(expletif, [forall(deux(An))]) :- intacte_arbre(expl_en, An), intacte_arbre(expl_fr, An).

test(relatif, [forall(( member(Cle, [rel_sword, rel_sword_fr, relative_fr]), deux(An) ))]) :- intacte_arbre(Cle, An).

% métalangage en tête de libellé (D4) : ces lignes sont déjà partielles par une autre raison ; le mot de tête n'est pas un reste
test(metalangage_en_tete, [forall(deux(An))]) :- non_nommes_arbre(other_head, An, [other]), non_nommes_arbre(specific_head, An, [specific]).

test(exemples_eg, [forall(deux(An))]) :- intacte_arbre(eg_en, An).

test(contexte_avant_deux_points, [forall(( member(Cle, [ctx_b, ctx_d]), deux(An) ))]) :- intacte_arbre(Cle, An).

:- end_tests(fcr_dispenses).

% ================================================================================================================================
% I2 : aucune dispense par la forme
% ================================================================================================================================
formes_variees([or, pendant, one, car, son, will, can, very, other, again, each, against, a, the, omega, zorg]).

% la même forme à une place perdue (advmod non fréquent ; pronom complément) et à une place dispensée
place(perdue_advmod, W, en, [w(man, man, 'NOUN', [], 0, root), w(W, W, 'ADV', [], 1, advmod), w(with, with, 'ADP', [], 5, case),
                             w(a, a, 'DET', ['PronType'='Art'], 5, det), w(dog, dog, 'NOUN', [], 1, nmod)], [W]).
place(perdue_pronom, W, en, [w(man, man, 'NOUN', [], 0, root), w(with, with, 'ADP', [], 3, case), w(W, W, 'PRON', [], 1, nmod)], [with, W]).
place(dispense_article, W, en, [w(W, W, 'DET', ['PronType'='Art'], 2, det), w(man, man, 'NOUN', [], 0, root)], []).
place(dispense_cc, W, en, [w(W, W, 'CCONJ', [], 3, cc), w(a, a, 'DET', ['PronType'='Art'], 3, det), w(dog, dog, 'NOUN', [], 0, root)], []).

:- begin_tests(fcr_forme, [condition(base_donnee)]).

% « or » : nom (noces d'or, collier d'or) perdu ; conjonction (a dog or a cat) dispensée
test(or_nom_et_conjonction, [forall(deux(An))]) :-
    perte_arbre(noces_or, An, ['d\'', or]), intacte_arbre(cc_or_en, An).

% « pendant » : préposition française à relation lue, jamais un reste ; en place de reste (advmod), nommé
test(pendant_preposition_et_adverbe) :-
    intacte_arbre(pendant_fr, stanza),
    Ws = [W1, w(pendant, pendant, 'ADV', [], 1, advmod), W3, W4, W5],
    nom(man, man, 0, root, W1), adp(with, 5, W3), det(a, 5, W4), nom(dog, dog, 1, nmod, W5),
    compiler_mots(pendant_adv, en, Ws, Ph, C), verifier_perte('man pendant with a dog', Ph, C, [pendant]).

% « se » : objet (UDPipe) nommé, explétif (Stanza) dispensé ; « tout » : advmod nommé, adjectif lu intact
test(se_selon_la_fonction) :- perte_arbre(se_battant, udpipe, [se]), intacte_arbre(se_battant, stanza).
test(tout_selon_la_fonction) :- perte_arbre(tout_corps, udpipe, [tout]), intacte_arbre(tout_corps, stanza).

% une lettre seule à une place de reste
test(lettre_seule) :-
    Ws = [W1, w('A', 'A', 'ADV', [], 1, advmod), W3, W4, W5],
    nom(man, man, 0, root, W1), adp(with, 5, W3), det(a, 5, W4), nom(dog, dog, 1, nmod, W5),
    compiler_mots(lettre, en, Ws, Ph, C), verifier_perte('man A with a dog', Ph, C, [2-a]).

% générateur sur la forme : à place égale, toutes les formes ont le même sort. La raison s'ajoutant aussi à une ligne déjà `partielle` (v0.2), une forme
% qu'un autre détecteur rend partielle est exigée comme les autres (sans la liste exacte) ; seule une ligne `invalide` ou `non_prise_en_charge` est écartée
non_jugee(C) :- statut(C, St), memberchk(St, [invalide, non_prise_en_charge]).

test(formes_a_la_place_perdue, [forall(( member(P, [perdue_advmod, perdue_pronom]), formes_variees(Fs), member(W, Fs) ))]) :-
    place(P, W, L, Ws, Perdus), atomic_list_concat([P, W], '_', Cle),
    compiler_mots(Cle, L, Ws, Ph, C),
    (   non_jugee(C) -> \+ a_fcr(C), raisons(C, Rs), format(user_error, "test_fcr_spec forme : ~w ecartee (~q)~n", [Cle, Rs])
    ;   raisons(C, Rs), member(R, Rs), autre_blocage(R) -> verifier_nomme(Cle, Ph, C, Perdus, [])   % liste exacte non déterminée par le montage
    ;   verifier_perte(Cle, Ph, C, Perdus)
    ).
test(formes_a_la_place_dispensee, [forall(( member(P, [dispense_article, dispense_cc]), formes_variees(Fs), member(W, Fs) ))]) :-
    place(P, W, L, Ws, []), atomic_list_concat([P, W], '_', Cle),
    compiler_mots(Cle, L, Ws, Ph, C),
    verifier_non_nommes(Cle, Ph, C, [1-W]),
    \+ a_fcr(C),
    raisons(C, Rs),
    (   member(R, Rs), autre_blocage(R) -> format(user_error, "test_fcr_spec forme : ~w ecartee (~q)~n", [Cle, R])
    ;   verifier_intacte(Cle, C)
    ).

:- end_tests(fcr_forme).

% ================================================================================================================================
% Ce que la v0.2 tranche (arbres écrits à la main, conventions UD)
% ================================================================================================================================
% h(Forme, Lemme, Upos, Traits, Tete, Dep) : abréviation des w/6 ; `art`, `n`, `p` pour les cas courants
art(F, H, w(F, F, 'DET', ['PronType'='Art'], H, det)).
n(F, H, D, w(F, F, 'NOUN', [], H, D)).
p(F, H, w(F, F, 'ADP', [], H, case)).
x(F, H, D, w(F, F, 'X', ['Foreign'='Yes'], H, D)).
ponct(F, H, w(F, F, 'PUNCT', [], H, punct)).

v02(poss_en, en, [W1, W2, w(his, he, 'PRON', ['Poss'='Yes', 'PronType'='Prs'], 4, 'nmod:poss'), W4]) :- n(man, 0, root, W1), p(with, 4, W2), n(dog, 1, nmod, W4).
v02(poss_fr, fr, [W1, W2, w(son, son, 'DET', ['Poss'='Yes', 'PronType'='Prs'], 4, det), W4]) :- n(homme, 0, root, W1), p(avec, 4, W2), n(chien, 1, nmod, W4).
v02(poss_definite, en, [W1, W2, w(his, his, 'DET', ['Definite'='Def', 'Poss'='Yes'], 4, det), W4]) :- n(man, 0, root, W1), p(with, 4, W2), n(dog, 1, nmod, W4).
v02(sans_poss_en, en, [W1, W2, W3, W4]) :- n(man, 0, root, W1), p(with, 4, W2), art(the, 4, W3), n(dog, 1, nmod, W4).
v02(sans_poss_fr, fr, [W1, W2, W3, W4]) :- n(homme, 0, root, W1), p(avec, 4, W2), art(le, 4, W3), n(chien, 1, nmod, W4).

v02(all_en, en, [W1, W2, w(all, all, 'DET', [], 5, 'det:predet'), W4, W5]) :- n(man, 0, root, W1), p(with, 5, W2), art(the, 5, W4), n(dogs, 1, nmod, W5).
v02(all_tot, en, [W1, W2, w(all, all, 'DET', ['PronType'='Tot'], 5, 'det:predet'), W4, W5]) :- n(man, 0, root, W1), p(with, 5, W2), art(the, 5, W4), n(dogs, 1, nmod, W5).
v02(tous_fr, fr, [W1, W2, w(tous, tout, 'DET', [], 5, det), W4, W5]) :- n(homme, 0, root, W1), p(avec, 5, W2), art(les, 5, W4), n(chiens, 1, nmod, W5).
v02(all_advmod, en, [W1, w(all, all, 'ADV', [], 3, advmod), w(naked, naked, 'ADJ', [], 1, amod)]) :- n(man, 0, root, W1).
v02(sans_all, en, [W1, W2, W3, W4]) :- n(man, 0, root, W1), p(with, 4, W2), art(the, 4, W3), n(dogs, 1, nmod, W4).
v02(all_all, en, [W1, W2, w(all, all, 'DET', [], 5, 'det:predet'), W4, W5, w(and, and, 'CCONJ', [], 9, cc), w(all, all, 'DET', [], 9, 'det:predet'), W8, W9]) :-
    n(man, 0, root, W1), p(with, 5, W2), art(the, 5, W4), n(dogs, 1, nmod, W5), art(the, 9, W8), n(cats, 5, conj, W9).
v02(ordre_very_all, en, [w(very, very, 'ADV', [], 2, advmod), w(old, old, 'ADJ', [], 3, amod), W3, W4, w(all, all, 'DET', [], 7, 'det:predet'), W6, W7]) :-
    n(man, 0, root, W3), p(with, 7, W4), art(the, 7, W6), n(dogs, 3, nmod, W7).

v02(a_advcl, fr, [W1, w(assis, asseoir, 'VERB', ['VerbForm'='Part'], 1, acl), w('à', 'à', 'ADP', [], 4, mark), w(boire, boire, 'VERB', ['VerbForm'='Inf'], 2, advcl)]) :-
    n(homme, 0, root, W1).
v02(a_xcomp, fr, [W1, w('commençant', commencer, 'VERB', ['VerbForm'='Part'], 1, acl), w('à', 'à', 'ADP', [], 4, mark), w(boire, boire, 'VERB', ['VerbForm'='Inf'], 2, xcomp)]) :-
    n(homme, 0, root, W1).
v02(de_xcomp_a_advcl, fr, [W1, w(essayant, essayer, 'VERB', ['VerbForm'='Part'], 1, acl), w(de, de, 'ADP', [], 4, mark), w(chanter, chanter, 'VERB', ['VerbForm'='Inf'], 2, xcomp),
                            w('à', 'à', 'ADP', [], 6, mark), w(boire, boire, 'VERB', ['VerbForm'='Inf'], 2, advcl)]) :- n(homme, 0, root, W1).
v02(to_advcl, en, [W1, w(sitting, sit, 'VERB', ['VerbForm'='Ger'], 1, acl), w(to, to, 'PART', [], 4, mark), w(read, read, 'VERB', ['VerbForm'='Inf'], 2, advcl)]) :-
    n(man, 0, root, W1).

v02(while_advcl, en, [W1, w(fleeing, flee, 'VERB', ['VerbForm'='Ger'], 1, acl), w(while, while, 'SCONJ', [], 6, mark), W4, W5, w(barks, bark, 'VERB', [], 2, advcl)]) :-
    n(man, 0, root, W1), art(a, 5, W4), n(dog, 6, nsubj, W5).
v02(quand_advcl, fr, [W1, w(fuyant, fuir, 'VERB', ['VerbForm'='Part'], 1, acl), w(quand, quand, 'SCONJ', [], 6, mark), W4, W5, w(aboie, aboyer, 'VERB', [], 2, advcl)]) :-
    n(homme, 0, root, W1), art(un, 5, W4), n(chien, 6, nsubj, W5).
v02(that_while, en, [W1, w(knowing, know, 'VERB', ['VerbForm'='Ger'], 1, acl), w(that, that, 'SCONJ', [], 5, mark), W4, w(sleep, sleep, 'VERB', [], 2, ccomp),
                      w(while, while, 'SCONJ', [], 8, mark), W7, w(run, run, 'VERB', [], 5, advcl)]) :- n(man, 0, root, W1), n(dogs, 5, nsubj, W4), n(cats, 8, nsubj, W7).

v02(etranger, en, [W1, W2, W3, W4, W5, W6]) :- n(man, 0, root, W1), p(with, 4, W2), art(a, 4, W3), n(dog, 1, nmod, W4), x(memento, 4, appos, W5), x(mori, 5, 'flat:foreign', W6).
v02(etranger_ponct, en, [W1, W2, W3, W4, w('*', '*', 'X', [], 4, punct)]) :- n(man, 0, root, W1), p(with, 4, W2), art(a, 4, W3), n(dog, 1, nmod, W4).

v02(etc_fr, fr, [W1, W2, W3, W4, W5, w('etc.', etc, 'X', [], 4, conj)]) :- n(homme, 0, root, W1), p(avec, 4, W2), art(un, 4, W3), n(chien, 1, nmod, W4), ponct(',', 6, W5).
v02(etc_dep, en, [W1, W2, W3, W4, w(etc, etc, 'X', [], 1, dep)]) :- n(man, 0, root, W1), p(with, 4, W2), art(a, 4, W3), n(dog, 1, nmod, W4).
v02(etc_advmod, en, [W1, W2, W3, W4, w(etc, etc, 'ADV', [], 1, advmod)]) :- n(man, 0, root, W1), p(with, 4, W2), art(a, 4, W3), n(dog, 1, nmod, W4).
v02(other_non_tete, en, [W1, W2, w(other, other, 'ADJ', [], 4, amod), W4]) :- n(man, 0, root, W1), p(with, 4, W2), n(dogs, 1, nmod, W4).

v02(ref_coupee, en, [W1, W2, W3, W4, W5, w('Genesis', 'Genesis', 'PROPN', [], 4, appos), w('1', '1', 'NUM', ['NumType'='Card'], 6, nummod)]) :-
    n(man, 0, root, W1), p(with, 4, W2), art(a, 4, W3), n(dog, 1, nmod, W4), ponct('(', 6, W5).
v02(ref_coupee_fr, fr, [W1, W2, W3, W4, W5, w('Genèse', 'Genèse', 'PROPN', [], 4, appos), w('1', '1', 'NUM', ['NumType'='Card'], 6, nummod)]) :-
    n(homme, 0, root, W1), p(avec, 4, W2), art(un, 4, W3), n(chien, 1, nmod, W4), ponct('(', 6, W5).
v02(numero_seul, en, [W1, W2, W3, W4, w('32', '32', 'NUM', ['NumType'='Card'], 4, dep)]) :- n(man, 0, root, W1), p(with, 4, W2), art(a, 4, W3), n(dog, 1, nmod, W4).
v02(numero_coupe, en, [W1, W2, W3, W4, W5, w('32', '32', 'NUM', ['NumType'='Card'], 4, dep)]) :-
    n(man, 0, root, W1), p(with, 4, W2), art(a, 4, W3), n(dog, 1, nmod, W4), ponct('(', 6, W5).

v02(adp_racine_en, en, [W1, W2, W3]) :- p(with, 3, W1), art(a, 3, W2), n(dog, 0, root, W3).
v02(adp_racine_fr, fr, [W1, W2, W3]) :- p(avec, 3, W1), art(un, 3, W2), n(chien, 0, root, W3).
v02(adp_double, en, [W1, W2, W3, W4]) :- p(from, 4, W1), p(behind, 4, W2), art(the, 4, W3), n(stage, 0, root, W4).
v02(adp_coordonnee, en, [W1, W2, W3, w(and, and, 'CCONJ', [], 6, cc), W5, W6]) :- p(with, 3, W1), art(a, 3, W2), n(dog, 0, root, W3), art(a, 6, W5), n(cat, 3, conj, W6).

v02(deja_partielle, en, [w(other, other, 'ADJ', [], 4, amod), w(very, very, 'ADV', [], 3, advmod), w(old, old, 'ADJ', [], 4, amod), W4]) :- n(man, 0, root, W4).

compiler_v02(Cle, Ph, C) :- v02(Cle, L, Ws), !, atom_concat(v02_, Cle, K), compiler_mots(K, L, Ws, Ph, C).
perte_v02(Cle, Attendus) :- compiler_v02(Cle, Ph, C), verifier_perte(Cle, Ph, C, Attendus).
intacte_v02(Cle) :- compiler_v02(Cle, _, C), verifier_intacte(Cle, C).
nomme_v02(Cle, Oui, Non) :- compiler_v02(Cle, Ph, C), verifier_nomme(Cle, Ph, C, Oui, Non).

:- begin_tests(fcr_v02, [condition(base_donnee)]).

% possessifs : le déterminant possessif n'est pas un article
test(possessif_positif, [forall(member(Cle-Ms, [poss_en-[his], poss_fr-[son]]))]) :- perte_v02(Cle, Ms).
test(possessif_negatif_article, [forall(member(Cle, [sans_poss_en, sans_poss_fr]))]) :- intacte_v02(Cle).
test(possessif_limite_definite) :- perte_v02(poss_definite, [his]).

% « all »
test(all_positif, [forall(member(Cle-Ms, [all_en-[all], tous_fr-[tous], all_advmod-[all]]))]) :- perte_v02(Cle, Ms).
test(all_negatif) :- intacte_v02(sans_all).
test(all_limite_prontype_tot) :- perte_v02(all_tot, [all]).

% « à » (« to ») suivi d'un infinitif circonstanciel sans atome qui relie les deux prédicats : nommé (le négatif, mark lié : fcr_v04_mark)
test(a_infinitif_positif, [forall(member(Cle-M, [a_advcl-'à', to_advcl-to]))]) :- nomme_v02(Cle, [M], []).
% v0.5 : sous xcomp (complétive) « à » est dispensé ; dans le même libellé, le mark circonstanciel reste nommé et celui de la complétive non
test(a_infinitif_completive_dispensee) :- compiler_v02(a_xcomp, Ph, C), verifier_non_nommes(a_xcomp, Ph, C, ['à']).
test(a_infinitif_limite_deux_marks) :- nomme_v02(de_xcomp_a_advcl, ['à'], [de]).

% mark d'une circonstancielle
test(mark_circonstancielle_positif, [forall(member(Cle-M, [while_advcl-while, quand_advcl-quand]))]) :- nomme_v02(Cle, [M], []).
test(mark_circonstancielle_limite_avec_completive) :- nomme_v02(that_while, [while], [that]).

% mots étrangers
test(mot_etranger_positif) :- compiler_v02(etranger, Ph, C), verifier_nomme_ou_porte(etranger, Ph, C, [memento, mori]).
test(mot_etranger_negatif_fonction_ponctuation) :- intacte_v02(etranger_ponct).
test(mot_etranger_limite_lettre) :-
    compiler_arbre(lettre_a_fr, udpipe, C), montage(lettre_a_fr, udpipe, _, _, _, Ph), !, verifier_nomme_ou_porte(lettre_a, Ph, C, ['a']).

% « etc. » : un reste ; D4 reste limité à la tête
test(etc_positif_udpipe) :- perte_arbre(etc_en, udpipe, [etc]).
test(etc_positif_fr) :- perte_v02(etc_fr, ['etc.']).
test(etc_negatif, [forall(deux(An))]) :- intacte_arbre(man_dog, An).
test(etc_limite_fonction, [forall(member(Cle, [etc_dep, etc_advmod]))]) :- perte_v02(Cle, [etc]).
test(d4_metalangage_hors_tete) :-
    compiler_v02(other_non_tete, Ph, C), raisons(C, Rs), assertion(memberchk(metalangage(other), Rs)),
    verifier_perte(other_non_tete, Ph, C, [other]).

% références coupées (parenthèse non fermée, numéro seul). v0.3 : « ( Genesis 1 » nomme `1` SEUL, le nom propre étant porté par nom(_, ['GENESIS'])
% (précondition vérifiée sur la compilation sans FCR, puis liste exacte)
test(reference_coupee_positif, [forall(member(Cle-K, [ref_coupee-'GENESIS', ref_coupee_fr-'GENESE']))]) :-
    precondition_v02(Cle, F), atomes_de(F, As), assertion(( member(nom(_, Ks), As), memberchk(K, Ks) )),
    perte_v02(Cle, ['1']).
test(reference_numero_seul) :- perte_v02(numero_seul, ['32']).
test(reference_negatif, [forall(member(Cle, [sans_poss_en, sans_poss_fr]))]) :- intacte_v02(Cle).
test(reference_limite_parenthese_et_numero) :- perte_v02(numero_coupe, ['32']).

% une adposition dont le complément a une variable sans la relation n'est pas portée
test(adposition_sans_relation_positif, [forall(member(Cle-Ms, [adp_racine_en-[with], adp_racine_fr-[avec], adp_double-[from, behind]]))]) :- perte_v02(Cle, Ms).
test(adposition_avec_relation_negatif, [forall(deux(An))]) :- intacte_arbre(man_dog, An), intacte_arbre(homme_chien, An).
test(adposition_sans_relation_limite_coordination) :- perte_v02(adp_coordonnee, [with]).

% forme de Mots : liste des formes du texte, dans l'ordre, une entrée par mot (les répétitions aussi) ; les mots d'une expression fixed sont tous nommés
test(forme_ordre_du_texte) :- perte_v02(ordre_very_all, [very, all]).
test(forme_repetition) :- perte_v02(all_all, [3-all, 7-all]).
test(forme_fixed_entiere) :- perte_arbre(recip, stanza, [against, each, other]).

% ligne déjà `partielle` : la raison s'ajoute, sans autre effet. La précondition (partielle sans FCR pour une autre raison) est vérifiée, pas supposée
test(deja_partielle_positive) :-
    v02(deja_partielle, L, Ws), mots_lus(Ws, Net, Ms), Ph = [phrase(Ms)], N = 'F9FCR_h_v02_deja_partielle',
    charger,
    avec_parties([N], [libelles_lus:partie(N, L, 1, propre, Net, [], Ph)],
                 ( requetes_iconclass:compiler(N, L, C3), requetes_iconclass:compiler_avec_voisins(N, L, C) )),
    statut(C3, St3), raisons(C3, Rs3), exclude([R]>>(R = complement_non_represente(_)), Rs3, Autres),
    assertion(St3 == partielle), assertion(Autres \== []),
    raisons(C, Rs), assertion(subset(Autres, Rs)),
    verifier_perte(Net, Ph, C, [very]).
test(deja_partielle_sans_reste_negatif, [forall(( member(Cle, [other_head, specific_head]), deux(An) ))]) :-
    compiler_arbre(Cle, An, C), !, statut(C, St), raisons_fcr(C, Mss), assertion(St == partielle), assertion(Mss == []).
% limite : un mot qu'une autre raison nomme déjà (non_couvert) n'est pas représenté pour autant : il est aussi dans Mots
test(deja_partielle_limite_mot_deja_nomme_ailleurs) :-
    compiler_v02(etranger, Ph, C), raisons(C, Rs), assertion(memberchk(non_couvert(_), Rs)),
    verifier_nomme(etranger, Ph, C, [memento, mori], []).

:- end_tests(fcr_v02).

% ================================================================================================================================
% Ce que la v0.3 tranche
% ================================================================================================================================
% génitifs : la relation introduite par « 's » / « ' » est portée, ou le mot est nommé
v03(gen_s, en, [w(king, king, 'NOUN', [], 3, 'nmod:poss'), w('\'s', '\'s', 'PART', [], 1, case), w(horse, horse, 'NOUN', [], 0, root)]).
v03(gen_art, en, [W1, w(king, king, 'NOUN', [], 4, 'nmod:poss'), w('\'s', '\'s', 'PART', [], 2, case), w(daughter, daughter, 'NOUN', [], 0, root)]) :- art(the, 2, W1).
v03(gen_apostrophe, en, [W1, w(dogs, dog, 'NOUN', [], 4, 'nmod:poss'), w('\'', '\'', 'PART', [], 2, case), w(house, house, 'NOUN', [], 0, root)]) :- art(the, 2, W1).
v03(gen_sans_relation, en, [w(horse, horse, 'NOUN', [], 0, root), w('\'s', '\'s', 'PART', [], 1, case)]).
v03(gen_pronom, en, [W1, W2, w(him, he, 'PRON', [], 1, nmod), w('\'s', '\'s', 'PART', [], 3, case)]) :- n(man, 0, root, W1), p(with, 3, W2).
v03(gen_deux, en, [w(king, king, 'NOUN', [], 3, 'nmod:poss'), w('\'s', '\'s', 'PART', [], 1, case), w(horse, horse, 'NOUN', [], 0, root), W4,
                   w(dog, dog, 'NOUN', [], 3, appos), w('\'s', '\'s', 'PART', [], 5, case)]) :- ponct(',', 5, W4).

% déterminants et « à »
v03(de_det_article, fr, [W1, W2, w(de, de, 'DET', [], 5, det), W4, w('bière', 'bière', 'NOUN', [], 1, nmod)]) :-
    n(homme, 0, root, W1), p(avec, 5, W2), art(la, 5, W4).
v03(de_det_seul, fr, [W1, W2, w(de, de, 'DET', [], 4, det), w('bière', 'bière', 'NOUN', [], 1, nmod)]) :- n(homme, 0, root, W1), p(avec, 4, W2).
v03(de_det_prontype_art, fr, [W1, W2, w(de, de, 'DET', ['PronType'='Art'], 4, det), w('bière', 'bière', 'NOUN', [], 1, nmod)]) :-
    n(homme, 0, root, W1), p(avec, 4, W2).
v03(a_advmod_adv, fr, [W1, w('à', 'à', 'ADV', [], 3, advmod), w(genoux, genou, 'NOUN', [], 1, nmod)]) :- n(homme, 0, root, W1).
v03(a_advmod_adp, fr, [W1, w('à', 'à', 'ADP', [], 3, advmod), w(genoux, genou, 'NOUN', [], 1, nmod)]) :- n(homme, 0, root, W1).
v03(a_case, fr, [W1, W2, w(cheval, cheval, 'NOUN', [], 1, nmod)]) :- n(homme, 0, root, W1), p('à', 3, W2).

% unités fixed / flat et locutions prépositives
v03(loc_couverte, en, [W1, W2, w(of, of, 'ADP', [], 2, fixed), W4, w(window, window, 'NOUN', [], 1, nmod)]) :-
    n(man, 0, root, W1), p(out, 5, W2), art(a, 5, W4).
v03(loc_perdue, en, [W1, W2, w(of, of, 'ADP', [], 2, fixed), w(him, he, 'PRON', ['PronType'='Prs'], 1, nmod)]) :- n(man, 0, root, W1), p(out, 4, W2).
v03(loc_nom_couverte, en, [W1, W2, w(front, front, 'NOUN', [], 2, fixed), w(of, of, 'ADP', [], 2, fixed), W5, w(house, house, 'NOUN', [], 1, nmod)]) :-
    n(man, 0, root, W1), p(in, 6, W2), art(a, 6, W5).
v03(loc_nom_perdue, en, [W1, W2, w(front, front, 'NOUN', [], 2, fixed), w(of, of, 'ADP', [], 2, fixed), w(him, he, 'PRON', ['PronType'='Prs'], 1, nmod)]) :-
    n(man, 0, root, W1), p(in, 5, W2).
v03(fixed_tete_representee, fr, [W1, W2, w(chien, chien, 'NOUN', [], 1, nmod), w(de, de, 'ADP', [], 3, fixed), w(garde, garde, 'NOUN', [], 3, fixed)]) :-
    n(homme, 0, root, W1), p(avec, 3, W2).
v03(flat_tete_perdue, en, [W1, W2, w(him, he, 'PRON', [], 1, nmod), w(zorg, zorg, 'X', [], 3, flat)]) :- n(man, 0, root, W1), p(with, 3, W2).

% titre cité (aucune fonction UD ne le dispense)
v03(titre_tete, en, [W1, w('Solitudine', 'Solitudine', 'X', [], 6, dislocated), W3, W4, W5, w(man, man, 'NOUN', [], 0, root)]) :-
    ponct('\'', 2, W1), ponct('\'', 2, W3), ponct(',', 2, W4), art(a, 6, W5).
v03(titre_deux_mots, en, [W1, w('Il', 'Il', 'X', [], 3, dep), w('Penseroso', 'Penseroso', 'X', [], 7, dislocated), W4, W5, W6, w(man, man, 'NOUN', [], 0, root)]) :-
    ponct('\'', 3, W1), ponct('\'', 3, W4), ponct(',', 3, W5), art(a, 7, W6).
v03(titre_porte, en, [W1, W2, W3, w('Feiertagschristus', 'Feiertagschristus', 'PROPN', [], 2, appos), W5]) :-
    art(a, 2, W1), n(man, 0, root, W2), ponct('\'', 4, W3), ponct('\'', 4, W5).
v03(titre_apres, en, [W1, W2, W3, w('Solitudine', 'Solitudine', 'X', [], 2, appos), W5]) :-
    art(a, 2, W1), n(man, 0, root, W2), ponct('\'', 4, W3), ponct('\'', 4, W5).

% métalangage hors tête
v03(meta_hors_tete, en, [W1, W2, w(specific, specific, 'ADJ', [], 4, amod), W4]) :- n(man, 0, root, W1), p(with, 4, W2), n(birds, 1, nmod, W4).

compiler_v03(Cle, Ph, C) :- v03(Cle, L, Ws), !, atom_concat(v03_, Cle, K), compiler_mots(K, L, Ws, Ph, C).
perte_v03(Cle, Attendus) :- compiler_v03(Cle, Ph, C), verifier_perte(Cle, Ph, C, Attendus).
intacte_v03(Cle) :- compiler_v03(Cle, _, C), verifier_intacte(Cle, C).
non_nommes_v03(Cle, Mots) :- compiler_v03(Cle, Ph, C), verifier_non_nommes(Cle, Ph, C, Mots).

% la suffisante du montage sans FCR (compiler/3, FCR-1) : précondition des attendus « représenté = porté par un atome »
precondition_montage(K, L, Ws, F) :-
    mots_lus(Ws, Net, Ms), atom_concat('F9FCR_h_', K, N), charger,
    avec_parties([N], [libelles_lus:partie(N, L, 1, propre, Net, [], [phrase(Ms)])], requetes_iconclass:compiler(N, L, C)),
    suffisante(C, F).
precondition_v02(Cle, F) :- v02(Cle, L, Ws), !, atom_concat(pre_v02_, Cle, K), precondition_montage(K, L, Ws, F).
precondition_v03(Cle, F) :- v03(Cle, L, Ws), !, atom_concat(pre_v03_, Cle, K), precondition_montage(K, L, Ws, F).

:- begin_tests(fcr_v03, [condition(base_donnee)]).

% génitif porté par la relation : la ligne reste intacte
test(genitif_positif_porte, [forall(member(Cle-Q, [gen_s-'\'s', gen_art-'\'s', gen_apostrophe-'\'']))]) :-
    precondition_v03(Cle, F), atomes_de(F, As), assertion(memberchk(relation(_, Q, _), As)),
    intacte_v03(Cle).
test(genitif_negatif_sans_relation, [forall(member(Cle-Ms, [gen_sans_relation-['\'s'], gen_pronom-[with, him, '\'s']]))]) :- perte_v03(Cle, Ms).
% deux génitifs : celui dont la relation est portée ne couvre pas l'autre
test(genitif_limite_deux) :- perte_v03(gen_deux, [6-'\'s']).
test(genitif_reel, [forall(( member(N, ['11A3', '34E11', '13B36']), member(L, [en, fr]) ))]) :- intacte_reelle(N, udpipe, L).

% un « de » det sans PronType=Art, un « à » advmod : le rôle du gouverneur ne les couvre pas
test(de_det_positif, [forall(member(Cle, [de_det_seul, de_det_article]))]) :- perte_v03(Cle, [de]).
test(de_det_negatif_prontype_art) :- intacte_v03(de_det_prontype_art).
test(a_advmod_positif, [forall(member(Cle, [a_advmod_adv, a_advmod_adp]))]) :- perte_v03(Cle, ['à']).
test(a_advmod_negatif_case) :- intacte_v03(a_case).

% unité représentée si sa tête l'est ; locution prépositive couverte si sa relation l'est ; sinon tous les membres nommés
test(locution_couverte, [forall(member(Cle, [loc_couverte]))]) :- intacte_v03(Cle).
test(locution_couverte_avec_nom) :- non_nommes_v03(loc_nom_couverte, [in, front, of]).
test(locution_perdue) :- perte_v03(loc_perdue, [out, of, him]).
% limite : « front » a un atome propre, mais la locution dont il est membre n'est pas couverte (v0.3 : tous les membres nommés)
test(locution_perdue_limite_membre_porte) :- perte_v03(loc_nom_perdue, [in, front, of, him]).
test(fixed_tete_representee) :- non_nommes_v03(fixed_tete_representee, [de, garde]).
test(flat_tete_non_representee) :- perte_v03(flat_tete_perdue, [with, him, zorg]).

% titre cité
test(titre_positif, [forall(member(Cle-Ms, [titre_tete-['Solitudine'], titre_deux_mots-['Il', 'Penseroso']]))]) :- perte_v03(Cle, Ms).
test(titre_negatif_porte) :-
    precondition_v03(titre_porte, F), atomes_de(F, As), assertion(( member(nom(_, Ks), As), memberchk('FEIERTAGSCHRISTUS', Ks) )),
    intacte_v03(titre_porte).
% limite : titre hors tête, déjà nommé par non_couvert : il figure aussi dans Mots
test(titre_limite_deja_nomme) :-
    compiler_v03(titre_apres, Ph, C), raisons(C, Rs), assertion(memberchk(non_couvert(_), Rs)),
    verifier_perte(titre_apres, Ph, C, ['Solitudine']).

% métalangage hors tête : nommé par metalangage ET dans Mots (en tête : dispensé, voir fcr_dispenses)
test(metalangage_hors_tete_dans_mots) :-
    compiler_v03(meta_hors_tete, Ph, C), raisons(C, Rs), assertion(memberchk(metalangage(specific), Rs)),
    verifier_perte(meta_hors_tete, Ph, C, [specific]).

:- end_tests(fcr_v03).

% ================================================================================================================================
% Le bilan I3 : chaque mot est dispensé, représenté ou nommé
% ================================================================================================================================
% L'oracle reste LARGE pour la représentation (radical, préfixe de 4 lettres, variable du mot, adposition « case » d'un complément lié, génitif compris :
% v0.3). Les dispenses sont la liste fermée de la spécification (v0.2 à v0.4). Il lit le libellé PHRASE PAR PHRASE (têtes et variables sont propres à une
% phrase), et le type du libellé pour le contexte avant « : ».
%
% Corrections après la revue ciblée (revue_v03 § 3), établies d'après la spécification et les dispenses de l'adaptateur qu'elle désigne, non d'après les
% sorties du moteur :
%   - exemples (v0.4) : marqueur SUIVI DE SA PONCTUATION (« e.g. », « ex. », « p. ex. » ; « ex » sans point n'introduit rien) ; le « : » qui suit le
%     marqueur ne ferme pas le segment ; le segment s'arrête au séparateur de segment de l'adaptateur (definitions:segments/2) ;
%   - métalangage : la liste de l'adaptateur (requetes_iconclass:metalangage/1 et definitions:metalangage/1, figée ici à l'état de main b7818347 pour que
%     l'oracle ne suive pas une modification du code testé), et la SUITE de mots en tête de libellé, pas le seul premier ;
%   - contexte avant « : » : en `classe` seulement (definitions:defini/2) ;
%   - composé soudé : deux mots voisins dont la concaténation est la valeur d'un atome sont portés, quelle que soit leur longueur ;
%   - positions : par phrase ;
%   - occurrence (v0.4) : un atome ne porte que l'occurrence la plus proche, dans l'arbre, de sa variable ; le libellé d'une relation ou d'un rôle ne porte
%     aucun mot (B2) ; une entrée de Mots ne nomme qu'un mot ;
%   - mark : d'une complétive (ccomp, xcomp, csubj, et leurs coordonnés), dispensé (v0.5) ; sous advcl ou acl, couvert seulement par un atome qui relie
%     le prédicat subordonné à son gouverneur (v0.4), jamais par `meme` ni par un rôle sans ce lien (un mot étiqueté mark mais porté par son propre
%     atome est représenté) ;
%   - un nom ou un composé de plusieurs mots écrit tel quel dans le texte porte tous les mots de la suite ;
%   - la même forme ou le même lemme l'emporte sur un radical commun ;
%   - article (v0.4) : dispensé dans sa seule fonction det ; en `case`, la règle de `case`.
%   - v0.5 : un atome porte UNE occurrence (à égale distance, ou sans variable comme genre/1 : la première du texte ; la seconde est signalée), deux atomes
%     de même valeur en portent deux (portees_de_la_phrase/4) ; le segment d'un exemple ne continue pas au-delà de la phrase du marqueur.
% Largesses restantes, sur des points que la spécification ne tranche pas : un `case` est couvert par toute relation ou tout rôle de son complément ; une
% virgule qui suit immédiatement le marqueur d'exemple ne ferme pas le segment ; le pronom interrogatif d'une relative vaut « relatif ». Ce qu'il
% signale est un manque.

% residu(+Type, +Langue, +Phrases, +Suffisante, +Mots, -Residu) : les mots ni dispensés, ni représentés, ni nommés, Phrase-Position-Forme-Étiquette-Fonction
residu(Type, L, Ph, F, Mots, Residu) :-
    atomes_de(F, As), numeroter(Ph, Phs), dispenses_positionnelles(Type, Phs, Pos),
    findall(S-I-W-U-D, ( member(S-Ms, Phs), portees_de_la_phrase(S, Ms, As, Portees), member(M, Ms), M = mot(I, W, _, U, _, _, D, _, _),
                         \+ dispense_fonction(L, M, Ms), \+ memberchk(S-I, Pos), \+ couvert(L, S, M, Ms, As, Portees) ), R0),
    retirer_nommes(Mots, Phs, R0, Residu).
numeroter(Ph, Phs) :- findall(S-Ms, nth1(S, Ph, phrase(Ms)), Phs).

% chaque entrée de Mots nomme UN mot de même forme (ou lemme) : deux occurrences perdues demandent deux entrées
retirer_nommes([], _, R, R).
retirer_nommes([N|Ns], Phs, R0, R) :-
    forme_atome(N, A), downcase_atom(A, B),
    (   select(S-I-_-_-_, R0, R1), memberchk(S-Ms, Phs), memberchk(mot(I, F, Lm, _, _, _, _, _, _), Ms), ( downcase_atom(F, B) -> true ; downcase_atom(Lm, B) )
    ->  true ; R1 = R0 ),
    retirer_nommes(Ns, Phs, R1, R).

fonction(D, Base) :- ( D == Base -> true ; atom_concat(Base, ':', P), atom_concat(P, _, D) ).

membre_d_unite(mot(_, _, _, _, _, H, D, _, _), Ms, Tete) :-
    memberchk(D, [fixed, flat, 'flat:name', 'flat:foreign', goeswith]),
    Tete = mot(H, _, _, _, _, _, _, _, _), memberchk(Tete, Ms).
couvert(L, S, M, Ms, As, Portees) :-
    (   membre_d_unite(M, Ms, Tete) -> ( dispense_fonction(L, Tete, Ms) -> true ; couvert(L, S, Tete, Ms, As, Portees) )
    ;   represente(S, M, Ms, As, Portees)
    ).

dispense_fonction(L, mot(_, F, _, U, T, H, D, _, _), Ms) :-
    (   U == 'PUNCT' ; D == punct
    ;   member(B, [cc, cop, aux, expl]), fonction(D, B)
    ;   U == 'DET', fonction(D, det), \+ memberchk('Poss'='Yes', T), memberchk('PronType'='Art', T)
    ;   memberchk('PronType'='Rel', T)
    ;   memberchk('PronType'='Int', T), member(mot(H, _, _, _, _, _, 'acl:relcl', _, _), Ms)
    ;   D == advmod, necessaire_separee:frequence(L, Fs), downcase_atom(F, W), memberchk(W, Fs)
    ;   fonction(D, mark), gouverneur(Ms, H, _, Dep), member(B, [ccomp, xcomp, csubj]), fonction(Dep, B)      % v0.5 : complétive
    ), !.

% v0.3 et v0.4 : porté par un atome de la suffisante, issu de l'occurrence du mot
represente(S, M, Ms, As) :- portees_de_la_phrase(S, Ms, As, Ids), represente(S, M, Ms, As, Ids).
represente(S, M, Ms, As, Portees) :-
    M = mot(I, _, _, _, _, H, D, _, _),
    (   member(A, As), sub_term(V, A), atom(V), variable_du_mot(V, S, I) -> true        % le mot lui-même porte un atome
    ;   memberchk(I, Portees) -> true                                                   % la valeur d'un atome porte cette occurrence
    ;   fonction(D, mark) -> relie_subordonnee(S, H, Ms, As)
    ;   fonction(D, case), member(A, As), lie(A, S, H) -> true
    ).
variable_du_mot(V, S, I) :- atom(V), atomic_list_concat([P, SA, K], '_', V), memberchk(P, [e, v]), atom_number(SA, S), atom_number(K, I).
lie(A, S, H) :-
    ( A = relation(v(X), _, v(Y)) ; A = role(v(X), _, v(Y)) ; A = meme(v(X), v(Y)) ),
    ( variable_du_mot(X, S, H) -> true ; variable_du_mot(Y, S, H) ).

% le mark de H (le prédicat subordonné, hors complétive) n'est couvert que si un atome relie H à son gouverneur G ; un prédicat
% coordonné a le gouverneur du premier conjoint (UD)
relie_subordonnee(S, H, Ms, As) :-
    memberchk(mot(H, Fh, Lh, _, _, _, _, _, _), Ms), gouverneur(Ms, H, G, _), G > 0,
    member(A, As), lien_de_subordination(A, S, H, G, [Fh, Lh]), !.
gouverneur(Ms, H, G, Dep) :-
    memberchk(mot(H, _, _, _, _, G0, D0, _, _), Ms), ( fonction(D0, conj) -> gouverneur(Ms, G0, G, Dep) ; G = G0, Dep = D0 ).
lien_de_subordination(relation(v(X), _, v(Y)), S, H, G, _) :- entre(X, Y, S, H, G).
lien_de_subordination(role(v(X), _, v(Y)), S, H, G, _) :- entre(X, Y, S, H, G).
lien_de_subordination(propriete(v(X), P), S, _, G, Formes) :-
    variable_du_mot(X, S, G), atom(P), mots_de(P, Ts), member(T, Ts), member(W0, Formes), mots_de(W0, Ws), member(W, Ws), proche(W, T).
entre(X, Y, S, H, G) :- ( variable_du_mot(X, S, H), variable_du_mot(Y, S, G) -> true ; variable_du_mot(X, S, G), variable_du_mot(Y, S, H) ).

% portees_de_la_phrase(+Phrase, +Mots, +Atomes, -Positions) : les occurrences portées par la VALEUR d'un atome. Jamais le libellé d'une relation ni d'un
% rôle. UN atome porte UNE occurrence (v0.5) de chaque mot de sa valeur (la suite entière d'un nom ou d'un composé écrit tel quel compte pour une) : la
% plus proche de sa variable ; à égalité, un mot qu'aucun autre atome ne désigne par sa variable, puis la suite la plus longue, puis la première du
% texte. Deux atomes portent des occurrences différentes quand ils le peuvent : les suites longues sont placées d'abord ; celui qui arrive après prend
% une occurrence libre à distance égale, ou voisine de sa variable (distance 1 au plus : la variable d'une `propriete` est celle du mot modifié, pas
% celle du modifieur), jamais une occurrence plus éloignée
portees_de_la_phrase(S, Ms, As, Ids) :-
    findall(Min-N-K-DCs, ( nth1(K, As, A), candidats_de(A, K, As, S, Ms, DCs), DCs = [Min-_-N-_|_] ), Ls0), msort(Ls0, Ls),
    attribuer(Ls, [], Pris), findall(I, member(I-_, Pris), Ids0), sort(Ids0, Ids).
% un échec de plus par partie de valeur (chaque mot d'un nom de plusieurs mots, chaque nom d'un nom(_, [..]))
candidats_de(A, K, As, S, Ms, DCs) :-
    A \= relation(_, _, _), A \= role(_, _, _), compound(A), positions_de(A, S, Js),
    valeur_de(A, V), occurrences_portees(V, Ms, Cands),
    findall(D-Autre-N-C, ( member(C, Cands), distance_a(Js, Ms, C, D), designe_par_un_autre(C, S, K, As, Autre), length(C, Len), N is -Len ), DCs0),
    sort(DCs0, DCs).
designe_par_un_autre(C, S, K, As, 1) :-
    member(I, C), nth1(K2, As, A2), K2 \== K, sub_term(V, A2), atom(V), variable_du_mot(V, S, I), !.
designe_par_un_autre(_, _, _, _, 0).
distance_a(libre, _, _, 0) :- !.
distance_a(Js, Ms, C, D) :- aggregate_all(min(D0), ( member(I, C), member(J, Js), distance(Ms, I, J, D0) ), D).
attribuer([], Pris, Pris).
attribuer([Min-_-K-DCs|Ls], Pris, R) :-
    (   member(D-_-_-C, DCs), libre_pour(C, K, Pris), ( D =:= Min -> true ; D =< 1 ) -> true
    ;   DCs = [_-_-_-C|_]
    ),
    findall(I-K, member(I, C), Nouveaux), append(Nouveaux, Pris, Pris1),
    attribuer(Ls, Pris1, R).
% libre pour l'atome K : aucun AUTRE atome ne porte déjà ces positions
libre_pour(C, K, Pris) :- \+ ( member(I, C), member(I-K2, Pris), K2 \== K ).
valeur_de(nom(_, Ks), K) :- !, member(K, Ks).
valeur_de(nombre(_, K), K) :- !.
valeur_de(A, X) :- arg(_, A, X), atom(X).
% les positions, dans la phrase S, des variables de l'atome ; `libre` pour un atome sans variable ; échec si ses variables sont d'une autre phrase
positions_de(A, S, Js) :-
    findall(S0-J, ( sub_term(V, A), atom(V), variable_du_mot(V, S0, J) ), Ps),
    ( Ps == [] -> Js = libre ; findall(J, member(S-J, Ps), Js), Js \== [] ).
% un candidat est la liste des positions qui portent ensemble un jeton de la valeur : un mot, ou deux mots voisins d'un composé soudé (C2)
occurrences_portees(V, Ms, Cands) :- number(V), !,
    findall([I], ( member(mot(I, F, Lm, _, _, _, _, _, _), Ms), ( atom_number(F, V) -> true ; atom_number(Lm, V) ) ), Cands).
% une valeur de plusieurs mots (nom, composé) écrite telle quelle dans le texte porte TOUS les mots de cette suite (« Louis de Gonzague » : son « de »)
occurrences_portees(V, Ms, Spans) :-
    mots_de(V, Ts), Ts = [_, _|_], exclude([mot(_, _, _, 'PUNCT', _, _, _, _, _)]>>true, Ms, Mots),
    findall(Ids, ( append(_, Suite, Mots), suite_portee(Ts, Suite, Ids) ), Spans), Spans \== [], !.
occurrences_portees(V, Ms, Cands) :-
    mots_de(V, Ts), member(T, Ts),
    % un mot de même forme ou de même lemme, ou deux mots voisins soudés, l'emportent sur un simple radical commun (« death » et « deathbed »)
    findall([I], ( member(mot(I, F, Lm, _, _, _, _, _, _), Ms), valeur_exacte(T, F, Lm) ), C1),
    exclude([mot(_, '-', _, _, _, _, _, _, _)]>>true, Ms, SansTraits),
    findall([I, J], ( append(_, [mot(I, F1, L1, _, _, _, _, _, _), mot(J, F2, L2, _, _, _, _, _, _)|_], SansTraits), soude(T, F1, L1, F2, L2) ), C2),
    append(C1, C2, Exacts),
    (   Exacts \== [] -> Cands = Exacts
    ;   findall([I], ( member(mot(I, F, Lm, _, _, _, _, _, _), Ms), valeur_porte(T, F, Lm) ), Cands)
    ).
valeur_exacte(T, F, Lm) :- member(W0, [F, Lm]), mots_de(W0, Ws), memberchk(T, Ws), !.
suite_portee([], _, []).
suite_portee([T|Ts], [mot(I, F, Lm, _, _, _, _, _, _)|Ms], [I|Is]) :- valeur_porte(T, F, Lm), suite_portee(Ts, Ms, Is).
% un article à l'intérieur de la suite est sauté (« coucher du soleil » porte « coucher de soleil ») ; jamais en tête de suite
suite_portee(Ts, [mot(_, _, _, 'DET', Traits, _, _, _, _), M|Ms], Is) :-
    Ts = [_|_], memberchk('PronType'='Art', Traits), suite_portee(Ts, [M|Ms], Is), Is = [_|_].
soude(T, F1, L1, F2, L2) :-
    member(A, [F1, L1]), member(B, [F2, L2]), atom_concat(A, B, AB), mots_de(AB, [T]), !.
distance(Ms, I, J, D) :- chaine(Ms, I, A), chaine(Ms, J, B), aggregate_all(min(Da + Db), ( nth0(Da, A, X), nth0(Db, B, X) ), D).
chaine(_, 0, [0]) :- !.
chaine(Ms, I, [I|R]) :- ( memberchk(mot(I, _, _, _, _, H, _, _, _), Ms) -> chaine(Ms, H, R) ; R = [] ).

% les dispenses de l'adaptateur, positionnelles : contexte avant « : » (classe), exemple introduit par son marqueur, métalangage en tête de libellé (D4)
dispenses_positionnelles(Type, Phs, Ids) :-
    findall(S-M, ( member(S-Ms, Phs), member(M, Ms) ), Plat),
    findall(X, ( avant_deux_points(Type, Plat, X) ; dans_un_exemple(Plat, X) ; metalangage_de_tete(Phs, X) ), Ids0),
    sort(Ids0, Ids).
avant_deux_points(classe, Plat, S-I) :-
    append(Avant, [C|Apres], Plat), C = _-mot(_, ':', _, _, _, _, _, _, _), \+ memberchk(_-mot(_, ':', _, _, _, _, _, _, _), Apres), !,
    member(S-mot(I, _, _, _, _, _, _, _, _), Avant).
dans_un_exemple(Plat, S-I) :-
    append(_, Suite, Plat), marqueur(Formes), prefixe(Formes, Suite, Marque, Reste), last(Marque, S0-_),
    ( member(S-mot(I, _, _, _, _, _, _, _, _), Marque) ; segment_d_exemple(Reste, S0, Seg), member(S-mot(I, _, _, _, _, _, _, _, _), Seg) ).
marqueur(['e.g.']).  marqueur(['e.g']).  marqueur([e, '.', g, '.']).  marqueur([e, '.', g]).
marqueur(['p.ex.']). marqueur(['p.ex', '.']). marqueur([p, '.', ex, '.']). marqueur(['p.', 'ex.']). marqueur(['p.', ex, '.']).
marqueur(['ex.']).   marqueur([ex, '.']).
prefixe([], R, [], R).
prefixe([F|Fs], [S-M|Ts], [S-M|P], R) :- M = mot(_, F0, _, _, _, _, _, _, _), downcase_atom(F0, F), prefixe(Fs, Ts, P, R).
% la ponctuation du marqueur (« : ») est passée ; puis le segment, jusqu'au séparateur, sans dépasser la phrase du marqueur (v0.5)
segment_d_exemple([S-mot(_, F, _, _, _, _, _, _, _)|Ts], S, Seg) :- memberchk(F, [':', ',']), !, segment_d_exemple(Ts, S, Seg).
segment_d_exemple(Ts, S, Seg) :- corps_d_exemple(Ts, S, Seg).
corps_d_exemple([], _, []).
corps_d_exemple([S-M|Ts], S0, Seg) :-
    M = mot(_, F, _, _, _, _, _, _, _), downcase_atom(F, W),
    (   S \== S0 -> Seg = []
    ;   memberchk(W, [',', ';', and, or, et, ou, '&']) -> Seg = []
    ;   Seg = [S-M|R], corps_d_exemple(Ts, S0, R)
    ).
metalangage_adaptateur([other, others, autre, autres, specific, 'spécifique', various, divers, aspect, aspects, etc]).
metalangage_de_tete([1-Ms|_], 1-I) :- suite_de_tete(Ms, I).
suite_de_tete([mot(I, F, _, U, _, _, _, _, _)|Ms], X) :-
    downcase_atom(F, W), metalangage_adaptateur(Meta),
    (   memberchk(W, Meta) -> ( X = I ; suite_de_tete(Ms, X) )
    ;   memberchk(U, ['DET', 'PUNCT', 'CCONJ']), suite_de_tete(Ms, X)
    ).

% les arguments atomiques et les variables des atomes (et les termes et/ou/non)
atomes_de(F, As) :- findall(A, atome(F, A), As).
atome(F, A) :- compound(F), F =.. [Op, Arg], memberchk(Op, [et, ou]), is_list(Arg), !, member(X, Arg), atome(X, A).
atome(non(F), A) :- !, atome(F, A).
atome(F, F).

valeur_porte(T, F, Lm) :- member(W0, [F, Lm]), mots_de(W0, Ws), member(W, Ws), proche(W, T), !.
mots_de(A, Ws) :- downcase_atom(A, B), split_string(B, " -'’_", " -'’_", Ps), exclude(==(""), Ps, Ps1), maplist([S, X]>>(sansacc(S, X)), Ps1, Ws).
sansacc(S, X) :- atom_string(A, S), ( raisonnement:normaliser_nom(A, U) -> downcase_atom(U, X) ; X = A ).
proche(W, W) :- !.
proche(W, T) :- atom_length(W, L1), atom_length(T, L2), L1 >= 4, L2 >= 4, ( sub_atom(W, 0, 4, _, P), sub_atom(T, 0, 4, _, P) ; sub_atom(T, _, _, 0, W) ; sub_atom(T, 0, _, _, W) ), !.

% ================================================================================================================================
% L'oracle I3 lui-même : chaque correction de la revue, sur des arbres et des atomes écrits à la main (aucune base, aucun code testé)
% ================================================================================================================================
% residu_de(Type, Langue, Mots, Atomes, Nommes, Residu) : Mots = [w/6…] (une phrase) ou [[w/6…]…] ; Residu = les Phrase-Position signalées
residu_de(Type, L, Phrases, Atomes, Mots, R) :-
    ( Phrases = [[_|_]|_] -> Pss = Phrases ; Pss = [Phrases] ),
    maplist([Ws, phrase(Ms)]>>( mots_lus(Ws, _, Ms) ), Pss, Ph),
    residu(Type, L, Ph, et(Atomes), Mots, R0), findall(S-I, member(S-I-_-_-_, R0), R).

% m(Forme, Tete, Dep) et variantes : un mot sans atome ; o/3 un nom
o(F, H, D, w(F, F, 'NOUN', [], H, D)).
ot(F, U, H, D, w(F, F, U, [], H, D)).
oa(F, H, D, w(F, F, 'DET', ['PronType'='Art'], H, D)).

exemple_oracle(colon, Ws, A) :-      % « man , e.g. : doves , lambs » ; l'atome ne porte que « man »
    Ws = [W1, W2, W3, W4, W5, W6, W7], o(man, 0, root, W1), ot(',', 'PUNCT', 3, punct, W2), ot('e.g.', 'X', 1, appos, W3), ot(':', 'PUNCT', 5, punct, W4),
    o(doves, 1, appos, W5), ot(',', 'PUNCT', 7, punct, W6), o(lambs, 5, conj, W7), A = [type(v(e_1_1), man)].
exemple_oracle(colon_stanza, Ws, A) :-      % « man , e . g . : doves »
    Ws = [W1, W2, W3, W4, W5, W6, W7, W8], o(man, 0, root, W1), ot(',', 'PUNCT', 3, punct, W2), o(e, 1, appos, W3), ot('.', 'PUNCT', 3, punct, W4),
    o(g, 1, nmod, W5), ot('.', 'PUNCT', 5, punct, W6), ot(':', 'PUNCT', 8, punct, W7), o(doves, 1, appos, W8), A = [type(v(e_1_1), man)].
exemple_oracle(Marque, Ws, A) :-
    member(Marque-Ms, [ex_point-['ex', '.'], ex_colle-['ex.'], p_ex-['p', '.', 'ex', '.'], p_ex_colle-['p.ex', '.'], ex_sans_point-['ex'], ex_voto-['ex', '-voto']]),
    o(man, 0, root, W1), ot(',', 'PUNCT', 1, punct, W2),
    maplist([F, w(F, F, 'X', [], 1, D)]>>( F == '.' -> D = punct ; D = appos ), Ms, Wm), o(doves, 1, appos, Wd),
    append([[W1, W2], Wm, [Wd]], Ws), A = [type(v(e_1_1), man)].

:- begin_tests(fcr_oracle).

% exemples : le « : » qui suit le marqueur ne ferme pas le segment (positif), la virgule suivante le ferme (limite)
test(oracle_exemple_deux_points, [forall(member(C-R, [colon-[1-7], colon_stanza-[]]))]) :-
    once(exemple_oracle(C, Ws, A)), residu_de(genre, en, Ws, A, [], R0), assertion(R0 == R).
% v0.4 : le marqueur suivi de sa ponctuation introduit l'exemple (positif) ; « ex » sans point, « ex -voto » : rien n'est dispensé (négatif)
test(oracle_exemple_marqueurs, [forall(member(C, [ex_point, ex_colle, p_ex, p_ex_colle]))]) :-
    once(exemple_oracle(C, Ws, A)), residu_de(genre, en, Ws, A, [], R), assertion(R == []).
test(oracle_exemple_sans_point, [forall(member(C-R, [ex_sans_point-[1-3, 1-4], ex_voto-[1-3, 1-4, 1-5]]))]) :-
    once(exemple_oracle(C, Ws, A)), residu_de(genre, en, Ws, A, [], R0), assertion(R0 == R).
% limite (v0.5, attendu inversé) : l'exemple coupé de son marqueur par la phrase ne continue pas ; la suite est signalée
test(oracle_exemple_deux_phrases) :-
    o(man, 0, root, W1), ot(',', 'PUNCT', 1, punct, W2), ot('p.ex', 'ADV', 1, advmod, W3), ot('.', 'PUNCT', 1, punct, W4),
    ot(':', 'PUNCT', 2, punct, V1), o(doves, 0, root, V2),
    residu_de(genre, fr, [[W1, W2, W3, W4], [V1, V2]], [type(v(e_1_1), man)], [], R), assertion(R == [2-2]).
% positif : dans la phrase du marqueur, dispensé ; négatif : la phrase suivante, signalée (« e.g. | Sunday observance »)
test(oracle_exemple_phrase, [forall(member(Pss-R, [[[M1, C1, E1, S1, S2]]-[], [[M1, C1, E1], [S1, S2]]-[2-1, 2-2]]))]) :-
    o(commandments, 0, root, M1), ot(',', 'PUNCT', 1, punct, C1), ot('e.g.', 'X', 1, appos, E1), o('Sunday', 2, compound, S1),
    o(observance, 0, root, S2),
    residu_de(genre, en, Pss, [type(v(e_1_1), commandments)], [], R0), assertion(R0 == R).

% contexte avant « : » : en `classe` seulement ; le dernier « : » compte
test(oracle_contexte_deux_points, [forall(member(T-R, [classe-[], genre-[1-1, 1-3], scene-[1-1, 1-3]]))]) :-
    o(beast, 0, root, W1), ot(':', 'PUNCT', 3, punct, W2), o(prey, 1, appos, W3), ot(':', 'PUNCT', 5, punct, W4), o(lion, 1, appos, W5),
    residu_de(T, en, [W1, W2, W3, W4, W5], [type(v(e_1_5), lion)], [], R0), assertion(R0 == R).

% métalangage : la suite de tête et la liste de l'adaptateur (positif) ; hors tête (négatif) ; après un déterminant (limite)
test(oracle_metalangage_suite, [forall(member(Ws3, [[other, specific, aspects], [various, other, other], [divers, autres, autres]]))]) :-
    Ws3 = [A, B, C], ot(A, 'ADJ', 4, amod, W1), ot(B, 'ADJ', 4, amod, W2), ot(C, 'ADJ', 4, amod, W3), o(dog, 0, root, W4),
    residu_de(genre, en, [W1, W2, W3, W4], [type(v(e_1_4), dog)], [], R), assertion(R == []).
test(oracle_metalangage_hors_tete) :-
    o(man, 0, root, W1), ot(with, 'ADP', 4, case, W2), ot(various, 'ADJ', 4, amod, W3), o(dogs, 1, nmod, W4),
    residu_de(genre, en, [W1, W2, W3, W4], [type(v(e_1_1), man), type(v(e_1_4), dog), relation(v(e_1_1), with, v(e_1_4))], [], R),
    assertion(R == [1-3]).
test(oracle_metalangage_apres_determinant) :-
    oa(the, 4, det, W1), ot(various, 'ADJ', 4, amod, W2), ot(other, 'ADJ', 4, amod, W3), o(dog, 0, root, W4),
    residu_de(genre, en, [W1, W2, W3, W4], [type(v(e_1_4), dog)], [], R), assertion(R == []).

% composé soudé : « sky diving », « sea shell », « map making » portés (positif, sous 4 lettres) ; des mots non voisins ou une autre valeur, non
test(oracle_compose_soude, [forall(member(A-B-V, [sky-diving-skydiving, sea-shell-seashell, map-making-mapmaking]))]) :-
    o(A, 2, compound, W1), o(B, 0, root, W2), residu_de(genre, en, [W1, W2], [type(v(e_1_2), V)], [], R), assertion(R == []).
test(oracle_compose_autre_valeur) :-
    o(sea, 2, compound, W1), o(shell, 0, root, W2), residu_de(genre, en, [W1, W2], [type(v(e_1_2), seashore)], [], R), assertion(memberchk(1-1, R)).
test(oracle_compose_non_voisins) :-
    o(sea, 3, compound, W1), ot(old, 'ADJ', 3, amod, W2), o(shell, 0, root, W3),
    residu_de(genre, en, [W1, W2, W3], [type(v(e_1_3), seashell), propriete(v(e_1_3), old)], [], R), assertion(memberchk(1-1, R)).

% phrases : la tête d'une unité et une variable se cherchent dans la phrase du mot
test(oracle_unite_par_phrase) :-
    o(man, 0, root, P1), o(dog, 1, appos, P2), o(cat, 1, appos, P3),
    o(man, 0, root, Q1), ot(ainsi, 'CCONJ', 1, cc, Q2), ot(que, 'SCONJ', 2, fixed, Q3),
    residu_de(genre, fr, [[P1, P2, P3], [Q1, Q2, Q3]], [type(v(e_1_1), man), type(v(e_1_2), dog), type(v(e_1_3), cat), type(v(e_2_1), man)], [], R),
    assertion(R == []).
test(oracle_variable_d_une_autre_phrase) :-
    o(man, 0, root, P1), o(dog, 1, appos, P2), o(man, 0, root, Q1), o(dog, 1, appos, Q2),
    residu_de(genre, en, [[P1, P2], [Q1, Q2]], [type(v(e_1_1), man), type(v(e_1_2), dog), type(v(e_2_1), man)], [], R), assertion(R == [2-2]).

% occurrence (v0.4) : le libellé d'une relation ou d'un rôle ne porte aucun mot ; la valeur d'un atome va à l'occurrence la plus proche
test(oracle_etiquettes, [forall(member(F-U-D-At, [de-'DET'-det-relation(v(e_1_1), de, v(e_1_2)), agent-'ADV'-advmod-role(v(e_1_1), agent, v(e_1_2))]))]) :-
    o(man, 0, root, W1), o(dog, 1, nmod, W2), ot(F, U, 1, D, W3),
    residu_de(genre, en, [W1, W2, W3], [type(v(e_1_1), man), type(v(e_1_2), dog), At], [], R), assertion(R == [1-3]).
test(oracle_occurrence_voisine) :-
    o(man, 0, root, W1), ot(old, 'ADV', 1, advmod, W2), ot(old, 'ADJ', 4, amod, W3), o(dog, 1, nmod, W4),
    As = [type(v(e_1_1), man), type(v(e_1_4), dog), propriete(v(e_1_4), old)],
    residu_de(genre, en, [W1, W2, W3, W4], As, [], R), assertion(R == [1-2]),
    residu_de(genre, en, [W1, W2, W3, W4], As, [old], R1), assertion(R1 == []).
% limite : une entrée de Mots ne nomme qu'un mot
test(oracle_occurrence_nommee_une_fois) :-
    o(man, 0, root, W1), ot(de, 'ADV', 1, advmod, W2), ot(de, 'ADV', 1, advmod, W3),
    residu_de(genre, fr, [W1, W2, W3], [type(v(e_1_1), man)], [de], R), assertion(R = [_]).

% mark (v0.4) : « corne à boire » (propriété du gouverneur) et « horn to drink » (rôle) couverts ; meme, rôle sans le gouverneur, absence d'atome : non
atomes_mark(propriete, [propriete(v(e_1_1), boire)], []).
atomes_mark(role, [role(v(v_1_3), agent, v(e_1_1))], []).
atomes_mark(relation, [relation(v(e_1_1), a, v(v_1_3))], []).
atomes_mark(aucun, [evenement(v(v_1_3), boire)], [1-2]).
atomes_mark(meme, [type(v(e_1_3), boire), meme(v(e_1_1), v(e_1_3))], [1-2]).
atomes_mark(meme_autre, [type(v(e_1_3), boire), type(v(e_1_4), roi), meme(v(e_1_3), v(e_1_4))], [1-2]).
atomes_mark(role_sans_gouverneur, [role(v(v_1_3), agent, v(e_1_4)), type(v(e_1_4), roi)], [1-2]).
atomes_mark(propriete_d_un_autre, [type(v(e_1_4), roi), propriete(v(e_1_4), boire)], [1-2]).
atomes_mark(propriete_d_un_autre_mot, [propriete(v(e_1_1), vide), evenement(v(v_1_3), boire)], [1-2]).

test(oracle_mark, [forall(( atomes_mark(Cas, As, R), member(Dep, [acl, advcl]) ))]) :-
    o(corne, 0, root, W1), ot('à', 'ADP', 3, mark, W2), ot(boire, 'VERB', 1, Dep, W3), o(roi, 1, nmod, W4),
    residu_de(genre, fr, [W1, W2, W3, W4], [type(v(e_1_1), corne)|As], [roi], R0),
    ( R0 == R -> true ; format(user_error, "~n  oracle mark ~w ~w : ~q~n", [Cas, Dep, R0]), fail ).
% v0.5 : complétive (xcomp, ccomp, csubj, et le coordonné d'une complétive) : dispensé quels que soient les atomes (positif) ; le coordonné d'une
% circonstancielle ne l'est pas (négatif) ; limite : locution en mark d'une complétive, membres compris
test(oracle_mark_completive, [forall(member(Dep, [xcomp, ccomp, csubj, 'csubj:pass']))]) :-
    o(corne, 0, root, W1), ot('à', 'ADP', 3, mark, W2), ot(boire, 'VERB', 1, Dep, W3),
    residu_de(genre, fr, [W1, W2, W3], [type(v(e_1_1), corne), evenement(v(v_1_3), boire)], [], R), assertion(R == []).
test(oracle_mark_coordonne_completive, [forall(member(Dep-R, [ccomp-[], advcl-[1-2, 1-5]]))]) :-
    o(homme, 0, root, W1), ot(que, 'SCONJ', 3, mark, W2), ot(boire, 'VERB', 1, Dep, W3), ot(et, 'CCONJ', 6, cc, W4), ot(que, 'SCONJ', 6, mark, W5),
    ot(lire, 'VERB', 3, conj, W6),
    residu_de(genre, fr, [W1, W2, W3, W4, W5, W6], [type(v(e_1_1), homme), evenement(v(v_1_3), boire), evenement(v(v_1_6), lire)], [], R0),
    assertion(R0 == R).
test(oracle_mark_completive_locution) :-
    o(homme, 0, root, W1), ot(afin, 'ADP', 4, mark, W2), ot(que, 'SCONJ', 2, fixed, W3), ot(dort, 'VERB', 1, ccomp, W4),
    residu_de(genre, fr, [W1, W2, W3, W4], [type(v(e_1_1), homme), evenement(v(v_1_4), dort)], [], R), assertion(R == []).
% locution en mark : ses membres suivent la tête
test(oracle_locution_mark, [forall(member(At-R, [propriete(v(e_1_1), dort)-[], type(v(e_1_1), homme)-[1-2, 1-3]]))]) :-
    o(homme, 0, root, W1), ot(tandis, 'SCONJ', 4, mark, W2), ot(que, 'SCONJ', 2, fixed, W3), ot(dort, 'VERB', 1, advcl, W4),
    residu_de(genre, fr, [W1, W2, W3, W4], [At, evenement(v(v_1_4), dort)], [], R0), assertion(R0 == R).

% un prédicat coordonné a le gouverneur du premier conjoint ; un mot étiqueté mark mais porté par son atome est représenté
test(oracle_mark_coordonne, [forall(member(At-R, [propriete(v(e_1_1), lire)-[], propriete(v(e_1_1), vide)-[1-5]]))]) :-
    o(homme, 0, root, W1), ot('à', 'ADP', 3, mark, W2), ot(boire, 'VERB', 1, acl, W3), ot(et, 'CCONJ', 6, cc, W4), ot(de, 'ADP', 6, mark, W5),
    ot(lire, 'VERB', 3, conj, W6),
    residu_de(genre, fr, [W1, W2, W3, W4, W5, W6], [type(v(e_1_1), homme), propriete(v(e_1_1), boire), At, evenement(v(v_1_6), lire)], [], R0),
    assertion(R0 == R).
test(oracle_mark_porte_par_son_atome) :-
    ot('Aeneas', 'PROPN', 2, mark, W1), o(flight, 0, root, W2),
    residu_de(genre, en, [W1, W2], [nom(v(e_1_1), ['AENEAS']), type(v(e_1_2), flight)], [], R), assertion(R == []).
% un nom de plusieurs mots porte son propre « de », l'autre « de » reste à sa relation
test(oracle_nom_de_plusieurs_mots, [forall(member(Rel-R, [[relation(v(e_1_1), de, v(e_1_3))]-[], []-[1-2]]))]) :-
    o('jeunesse', 0, root, W1), ot(de, 'ADP', 3, case, W2), ot('Louis', 'PROPN', 1, nmod, W3), ot(de, 'ADP', 5, case, W4),
    ot('Gonzague', 'PROPN', 3, nmod, W5),
    residu_de(genre, fr, [W1, W2, W3, W4, W5], [type(v(e_1_1), jeunesse), nom(v(e_1_3), ['LOUIS DE GONZAGUE'])|Rel], [], R0), assertion(R0 == R).

% la forme ou le lemme exact l'emporte sur le radical : « death , deathbed », « blind , blindness » ; un composé à trait d'union est soudé
test(oracle_exact_avant_radical, [forall(member(A-B, [death-deathbed, blindness-blind, prayer-praying]))]) :-
    o(A, 0, root, W1), ot(',', 'PUNCT', 1, punct, W2), o(B, 1, acl, W3),
    residu_de(classe, en, [W1, W2, W3], [type(v(e_1_1), A), propriete(v(e_1_1), B)], [], R), assertion(R == []).
test(oracle_compose_a_trait_d_union) :-
    o(fire, 3, compound, W1), ot('-', 'PUNCT', 3, punct, W2), o(place, 0, root, W3),
    residu_de(genre, en, [W1, W2, W3], [type(v(e_1_3), fireplace)], [], R), assertion(R == []).

% v0.5, deux occurrences : un atome n'en porte qu'une (la seconde est signalée), deux atomes les portent toutes deux ; limite : à égale distance de la
% variable, et pour un atome sans variable (genre/1)
occurrences_oracle(un_atome, [type(v(e_1_1), letter), propriete(v(e_1_1), initial)], [1-4]).
occurrences_oracle(deux_atomes, [type(v(e_1_1), letter), propriete(v(e_1_1), initial), type(v(e_1_4), initial)], []).
occurrences_oracle(sans_variable, [type(v(e_1_1), letter), genre(initial)], [1-4]).
test(oracle_deux_occurrences, [forall(occurrences_oracle(_, As, R))]) :-
    o(letter, 0, root, W1), o(initial, 1, amod, W2), ot(',', 'PUNCT', 4, punct, W3), o(initial, 1, amod, W4),
    residu_de(genre, en, [W1, W2, W3, W4], As, [], R0), assertion(R0 == R).

% v0.5, deux atomes, deux occurrences : la variable d'une propriété est celle du nom modifié (« saint Kilian comme saint patron », « return … returning ») :
% aucune n'est signalée (positif) ; un mot d'un composé (« two-wheeled ») ne porte pas un « two » éloigné (négatif) ; limite : trois occurrences, deux atomes
test(oracle_deux_atomes_positif) :-
    o(saint, 0, root, W1), ot(saint, 'ADJ', 3, amod, W2), o(patron, 1, nmod, W3),
    residu_de(genre, fr, [W1, W2, W3], [type(v(e_1_1), saint), type(v(e_1_3), patron), propriete(v(e_1_3), saint)], [], R), assertion(R == []).
test(oracle_deux_atomes_meme_variable) :-
    o(return, 0, root, W1), W2 = w(returning, return, 'VERB', [], 1, acl),
    residu_de(genre, en, [W1, W2], [type(v(e_1_1), return), propriete(v(e_1_1), return)], [], R), assertion(R == []).
% un nom à plusieurs formes porte la suite entière ; un nom soudé dont les mots sont séparés (« old man ») porte chacun d'eux
test(oracle_nom_a_plusieurs_formes) :-
    o('Antony', 0, root, W1), ot(of, 'ADP', 3, case, W2), ot('Padua', 'PROPN', 1, nmod, W3),
    residu_de(genre, en, [W1, W2, W3], [nom(v(e_1_1), ['ANTONY', 'ANTONY OF PADUA'])], [], R), assertion(R == []).
test(oracle_nom_soude_separe) :-
    o(old, 3, amod, W1), ot(',', 'PUNCT', 1, punct, W2), o(man, 0, root, W3),
    residu_de(genre, en, [W1, W2, W3], [type(v(e_1_3), 'old man')], [], R), assertion(R == []).
test(oracle_valeurs_differentes_ne_se_disputent_pas) :-        % « chemin de fer ; chemin de fer » avec un atome « fer » en plus
    o(chemin, 0, root, W1), ot(de, 'ADP', 3, case, W2), o(fer, 1, nmod, W3), o(chemin, 1, conj, W4), ot(de, 'ADP', 6, case, W5), o(fer, 4, nmod, W6),
    residu_de(genre, fr, [W1, W2, W3, W4, W5, W6], [type(v(e_1_6), fer), type(v(e_1_4), 'chemin de fer'), type(v(e_1_1), 'chemin de fer')], [], R),
    assertion(R == []).
% placement : le nom long d'abord (« tea garden, garden restaurant ») ; à égale distance, le mot qu'aucun autre atome ne désigne
test(oracle_placement_nom_long) :-
    o(tea, 2, compound, W1), o(garden, 0, root, W2), ot(',', 'PUNCT', 2, punct, W3), o(garden, 5, amod, W4), o(restaurant, 2, conj, W5),
    residu_de(genre, en, [W1, W2, W3, W4, W5], [type(v(e_1_5), restaurant), propriete(v(e_1_5), garden), type(v(e_1_2), 'tea garden')], [], R),
    assertion(R == []).
test(oracle_placement_mot_designe) :-
    o(juifs, 0, root, W1), o(vie, 1, appos, W2), ot(juive, 'ADJ', 2, amod, W3),
    residu_de(genre, fr, [W1, W2, W3], [type(v(e_1_2), vie), propriete(v(e_1_2), juive), nom(v(e_1_1), ['JUIFS'])], [], R), assertion(R == []).
test(oracle_suite_avec_article) :-        % la suite saute l'article : le « de » de la suite est porté, l'autre « de » (advmod) ne l'est pas
    ot(de, 'ADV', 2, advmod, W1), o(coucher, 0, root, W2), ot(de, 'ADP', 5, case, W3), oa(le, 5, det, W4), o(soleil, 2, nmod, W5),
    residu_de(genre, fr, [W1, W2, W3, W4, W5], [type(v(e_1_2), 'coucher de soleil')], [], R), assertion(R == [1-1]).
test(oracle_composant_ne_porte_pas_un_mot_eloigne) :-
    ot('two-wheeled', 'ADJ', 2, amod, W1), o(vehicle, 0, root, W2), ot(drawn, 'VERB', 2, acl, W3), ot(two, 'NUM', 5, nummod, W4), o(animals, 3, obl, W5),
    residu_de(genre, en, [W1, W2, W3, W4, W5],
              [type(v(e_1_2), vehicle), type(v(e_1_5), animal), propriete(v(e_1_2), 'two-wheeled'), evenement(v(v_1_3), draw)], [], R),
    assertion(R == [1-4]).
test(oracle_trois_occurrences_deux_atomes) :-
    o(initial, 0, root, W1), o(initial, 1, amod, W2), o(initial, 1, amod, W3),
    residu_de(genre, en, [W1, W2, W3], [type(v(e_1_1), initial), propriete(v(e_1_1), initial)], [], R), assertion(R == [1-3]).

% v0.5, forme de Mots par position : deux « Venus » dans deux phrases (92C4111 en) ; la tête flat entraîne son membre à SA position seulement
places_venus([phrase(M1), phrase(M2)]) :-
    mots_lus([w('Venus', 'Venus', 'ADV', [], 2, advmod), w(standing, stand, 'VERB', [], 0, root)], _, M1),
    mots_lus([w('Venus', 'Venus', 'PROPN', [], 0, root), w('Marina', 'Marina', 'PROPN', [], 1, flat)], _, M2).
test(forme_par_position_positif, [forall(member(Ms, [['Venus'], ['Venus', 'Venus', 'Marina'], ['Marina'], [standing, 'Venus', 'Marina']]))]) :-
    places_venus(Ph), assertion(forme_valide(Ph, partielle, [complement_non_represente(Ms)])).
test(forme_par_position_negatif, [forall(member(Ms, [['Venus', 'Venus'], ['Marina', 'Venus'], [standing, 'Venus'], ['Venus', 'Venus', 'Venus'], []]))]) :-
    places_venus(Ph), assertion(\+ forme_valide(Ph, partielle, [complement_non_represente(Ms)])).
% limite : la locution fixed répétée ; les membres se comptent par position
test(forme_par_position_limite_fixed, [forall(member(Ms-V, [[each, other]-oui, [each, other, each, other]-oui, [each, each, other]-non, [other]-non,
                                                             [each]-non]))]) :-
    mots_lus([w(each, each, 'DET', [], 0, root), w(other, other, 'ADJ', [], 1, fixed), w(each, each, 'DET', [], 1, conj),
              w(other, other, 'ADJ', [], 3, fixed)], _, M),
    ( forme_valide([phrase(M)], partielle, [complement_non_represente(Ms)]) -> O = oui ; O = non ), assertion(O == V).

% article : det dispensé ; case suit la relation ; conj n'est pas dispensé
test(oracle_article_case, [forall(member(As-R, [[type(v(e_1_1), homme), type(v(e_1_3), jardin), relation(v(e_1_1), au, v(e_1_3))]-[],
                                              [type(v(e_1_1), homme), type(v(e_1_3), jardin)]-[1-2]]))]) :-
    o(homme, 0, root, W1), oa(au, 3, case, W2), o(jardin, 1, nmod, W3),
    residu_de(genre, fr, [W1, W2, W3], As, [], R0), assertion(R0 == R).
test(oracle_article_hors_det, [forall(member(D-R, [det-[], conj-[1-2], reparandum-[1-2]]))]) :-
    o(homme, 0, root, W1), oa(des, 1, D, W2), residu_de(genre, fr, [W1, W2], [type(v(e_1_1), homme)], [], R0), assertion(R0 == R).

:- end_tests(fcr_oracle).

% ================================================================================================================================
% Ce que la v0.4 tranche : occurrence, mark, article en case, exemples
% ================================================================================================================================
v04(occ_de, fr, [W1, W2, w(de, de, 'DET', [], 4, det), w('bière', 'bière', 'NOUN', [], 1, nmod), W5, W6]) :-
    n(homme, 0, root, W1), p(avec, 4, W2), p(de, 6, W5), n(cheval, 1, nmod, W6).
v04(occ_a, fr, [W1, w('à', 'à', 'ADV', [], 3, advmod), w(genoux, genou, 'NOUN', [], 1, nmod), W4, W5]) :-
    n(homme, 0, root, W1), p('à', 5, W4), n(cheval, 1, nmod, W5).
v04(occ_off, en, [W1, w(carrying, carry, 'VERB', [], 1, acl), w(off, off, 'ADP', [], 2, 'compound:prt'), W4, W5, W6, W7, W8]) :-
    n(man, 0, root, W1), art(a, 5, W4), n(woman, 2, obj, W5), p(off, 8, W6), art(a, 8, W7), n(horse, 1, nmod, W8).
v04(occ_agent, en, [W1, w(carrying, carry, 'VERB', [], 1, acl), W3, W4, w(agent, agent, 'ADV', [], 1, advmod)]) :-
    n(man, 0, root, W1), art(a, 4, W3), n(sword, 2, obj, W4).
v04(occ_old, en, [W1, w(old, old, 'ADV', [], 1, advmod), W3, W4, w(old, old, 'ADJ', [], 6, amod), W6]) :-
    n(man, 0, root, W1), p(with, 6, W3), art(a, 6, W4), n(dog, 1, nmod, W6).
v04(occ_dog, en, [W1, w(dog, dog, 'ADV', [], 1, advmod), W3, W4, W5]) :- n(man, 0, root, W1), p(with, 5, W3), art(a, 5, W4), n(dog, 1, nmod, W5).
v04(occ_old_trois, en, [w(very, very, 'ADV', [], 2, advmod), w(old, old, 'ADJ', [], 3, amod), W3, W4, W5, w(old, old, 'ADJ', [], 7, amod), W7,
                        w(old, old, 'ADV', [], 3, advmod)]) :- n(man, 0, root, W3), p(with, 7, W4), art(a, 7, W5), n(dog, 3, nmod, W7).
v04(occ_deux_relations, fr, [W1, W2, W3, W4, W5, W6, W7]) :-
    n(homme, 0, root, W1), p(avec, 4, W2), art(un, 4, W3), n(chien, 1, nmod, W4), p(avec, 7, W5), art(un, 7, W6), n(chat, 1, nmod, W7).

% B1 : la seule identité (meme) du prédicat subordonné vient de la copule ; elle ne relie pas ce prédicat à son gouverneur
v04(b1_fr, fr, [W1, w(assis, asseoir, 'VERB', [], 1, acl), w(tandis, tandis, 'SCONJ', [], 8, mark), w(que, que, 'SCONJ', [], 3, fixed), W5,
                W6, w(est, 'être', 'AUX', [], 8, cop), w(berger, berger, 'NOUN', [], 2, advcl)]) :-
    n(homme, 0, root, W1), art(le, 6, W5), n(roi, 8, nsubj, W6).
v04(b1_en, en, [W1, w(sitting, sit, 'VERB', [], 1, acl), w(while, while, 'SCONJ', [], 7, mark), W4, W5, w(is, be, 'AUX', [], 7, cop),
                w(shepherd, shepherd, 'NOUN', [], 2, advcl)]) :- n(man, 0, root, W1), art(the, 5, W4), n(king, 7, nsubj, W5).
v04(mark_tandis, fr, [W1, w(assis, asseoir, 'VERB', [], 1, acl), w(tandis, tandis, 'SCONJ', [], 7, mark), w(que, que, 'SCONJ', [], 3, fixed), W5, W6,
                      w(aboie, aboyer, 'VERB', [], 2, advcl)]) :- n(homme, 0, root, W1), art(un, 6, W5), n(chien, 7, nsubj, W6).
% lien par un rôle : « a horn to drink wine » (role(boire, agent, corne))
v04(mark_role, en, [W1, W2, w(to, to, 'PART', [], 4, mark), w(drink, drink, 'VERB', ['VerbForm'='Inf'], 2, acl), w(wine, wine, 'NOUN', [], 4, obj)]) :-
    art(a, 2, W1), n(horn, 0, root, W2).
v04(mark_propriete, en, [W1, w(to, to, 'PART', [], 3, mark), w(sleep, sleep, 'VERB', ['VerbForm'='Inf'], 1, acl)]) :- n(man, 0, root, W1).
% un mark lié et un mark sans lien dans le même libellé
v04(mark_deux, en, [W1, W2, w(to, to, 'PART', [], 4, mark), w(drink, drink, 'VERB', ['VerbForm'='Inf'], 2, acl), w(wine, wine, 'NOUN', [], 4, obj),
                    w(while, while, 'SCONJ', [], 7, mark), w(sleeping, sleep, 'VERB', ['VerbForm'='Ger'], 2, advcl)]) :-
    art(a, 2, W1), n(horn, 0, root, W2).

% article en case
v04(au_racine, fr, [w(au, au, 'DET', ['Definite'='Def', 'PronType'='Art'], 2, case), W2]) :- n(jardin, 0, root, W2).
v04(au_lie, fr, [W1, w(au, au, 'DET', ['PronType'='Art'], 3, case), W3]) :- n(homme, 0, root, W1), n(jardin, 1, nmod, W3).
v04(a_le_racine, fr, [W1, W2, W3]) :- p('à', 3, W1), art(le, 3, W2), n(jardin, 0, root, W3).
v04(art_conj, fr, [W1, W2, W3, W4, w(ou, ou, 'CCONJ', [], 6, cc), w(des, un, 'DET', ['PronType'='Art'], 3, conj)]) :-
    n(homme, 0, root, W1), p(avec, 4, W2), art(un, 4, W3), n(chien, 1, nmod, W4).
v04(art_reparandum, fr, [W1, W2, w(les, le, 'DET', ['PronType'='Art'], 2, reparandum)]) :- art(la, 2, W1), n(croix, 0, root, W2).

% exemples
v04(eg_point, en, [W1, W2, W3, W4, W5, w('e.g.', 'e.g.', 'X', [], 7, advmod), W7]) :-
    n(man, 0, root, W1), p(with, 4, W2), art(a, 4, W3), n(dog, 1, nmod, W4), ponct(',', 7, W5), n(spaniel, 4, appos, W7).
v04(ex_point, en, [W1, W2, W3, W4, W5, w(ex, ex, 'X', [], 9, advmod), W7, W8, W9]) :-
    n(man, 0, root, W1), p(with, 4, W2), art(a, 4, W3), n(dog, 1, nmod, W4), ponct(',', 9, W5), ponct('.', 6, W7), art(a, 9, W8), n(spaniel, 4, appos, W9).
v04(p_ex, fr, [W1, W2, W3, W4, W5, w(p, p, 'X', [], 10, advmod), W7, w(ex, ex, 'X', [], 6, flat), W9, W10]) :-
    n(homme, 0, root, W1), p(avec, 4, W2), art(un, 4, W3), n(chien, 1, nmod, W4), ponct(',', 10, W5), ponct('.', 6, W7), ponct('.', 6, W9),
    n('épagneul', 4, appos, W10).
v04(ex_sans_point, en, [W1, W2, W3, W4, W5, w(ex, ex, 'X', [], 8, advmod), W7, W8]) :-
    n(man, 0, root, W1), p(with, 4, W2), art(a, 4, W3), n(dog, 1, nmod, W4), ponct(',', 8, W5), art(a, 8, W7), n(spaniel, 4, appos, W8).
v04(ex_mot_seul, en, [W1, W2, W3, W4, W5, w(ex, ex, 'X', [], 7, advmod), W7]) :-
    n(man, 0, root, W1), p(with, 4, W2), art(a, 4, W3), n(dog, 1, nmod, W4), ponct(',', 7, W5), n(spaniel, 4, appos, W7).

compiler_v04(Cle, Ph, C) :- v04(Cle, L, Ws), !, atom_concat(v04_, Cle, K), compiler_mots(K, L, Ws, Ph, C).
perte_v04(Cle, Attendus) :- compiler_v04(Cle, Ph, C), verifier_perte(Cle, Ph, C, Attendus).
intacte_v04(Cle) :- compiler_v04(Cle, _, C), verifier_intacte(Cle, C).
% la suffisante sans FCR contient ces atomes (modèles) : sans quoi le montage ne discrimine pas
precondition_v04(Cle, Modeles) :-
    v04(Cle, L, Ws), !, atom_concat(pre_v04_, Cle, K), precondition_montage(K, L, Ws, F), atomes_de(F, As),
    forall(member(M, Modeles), assertion(memberchk(M, As))).
precondition_reelle(N, An, L, Modeles) :-
    charger, findall(libelles_lus:partie(N, Lg, 1, propre, T, [], P), fcr_arbre_reel(N, An, Lg, T, P), Cl),
    avec_parties([N], Cl, requetes_iconclass:compiler(N, L, C)), suffisante(C, F), atomes_de(F, As),
    forall(member(M, Modeles), assertion(memberchk(M, As))).
nomme_reel(N, An, L, Oui, Non) :- compiler_reel(N, An, L, C), fcr_arbre_reel(N, An, L, Txt, Ph), !, verifier_nomme(N-An-Txt, Ph, C, Oui, Non).
non_nommes_reel(N, An, L, Mots) :- compiler_reel(N, An, L, C), fcr_arbre_reel(N, An, L, Txt, Ph), !, verifier_non_nommes(N-An-Txt, Ph, C, Mots).

:- begin_tests(fcr_v04_occurrence, [condition(base_donnee)]).

% un mot n'est représenté que par un atome issu de SON occurrence : libellé de relation (de, à, off), de rôle (agent)
test(occurrence_etiquette_positif, [forall(member(Cle-Ms-Mod, [ occ_de-[3-de]-[relation(_, de, _)], occ_a-[2-'à']-[relation(_, 'à', _)],
                                                                 occ_off-[3-off]-[relation(_, off, _)],
                                                                 occ_agent-[5-agent]-[role(_, agent, _)] ]))]) :-
    precondition_v04(Cle, Mod), perte_v04(Cle, Ms).
% valeur d'un atome : « old », « dog » portés à une occurrence, perdus à l'autre
test(occurrence_valeur_positif, [forall(member(Cle-Ms-Mod, [ occ_old-[2-old]-[propriete(_, old)], occ_dog-[2-dog]-[type(_, dog)] ]))]) :-
    precondition_v04(Cle, Mod), perte_v04(Cle, Ms).
% négatif : deux occurrences chacune portée par sa relation, rien n'est nommé
test(occurrence_negatif) :- precondition_v04(occ_deux_relations, [relation(v(e_1_1), avec, v(e_1_4)), relation(v(e_1_1), avec, v(e_1_7))]),
    intacte_v04(occ_deux_relations).
% limite : trois « old », deux portés (« old man », chien), le dernier non ; « very » non
test(occurrence_limite_trois) :- perte_v04(occ_old_trois, [very, 8-old]).

:- end_tests(fcr_v04_occurrence).

:- begin_tests(fcr_v04_mark, [condition(base_donnee)]).

% « corne à boire », « métier à tisser », « outil pour écrire » (Stanza, acl) : la propriété du nom relie le verbe à son gouverneur
test(mark_lie_reel, [forall(member(N-P, ['41C3211'-boire, '47H463'-tisser, '49L5'-'écrire']))]) :-
    precondition_reelle(N, stanza, fr, [propriete(v(e_1_1), P)]), intacte_reelle(N, stanza, fr).
% les mêmes libellés lus par UDPipe : deux événements sans lien. « pour » sous advcl : nommé. « à » sous xcomp (complétive) : dispensé (v0.5 ;
% attendu de la v0.4 inversé), et rien d'autre n'est à nommer
test(mark_sans_lien_reel) :- perte_reelle('49L5', udpipe, fr, [pour]).
test(mark_completive_reelle_dispensee, [forall(member(N, ['41C3211', '47H463']))]) :-
    compiler_reel(N, udpipe, fr, C), fcr_arbre_reel(N, udpipe, fr, Txt, Ph), !,
    verifier_non_nommes(N-Txt, Ph, C, ['à']), assertion(\+ a_fcr(C)).
test(mark_lie_role_et_propriete, [forall(member(Cle-Mod, [mark_role-[role(v(v_1_4), agent, v(e_1_2))], mark_propriete-[propriete(v(e_1_1), sleep)]]))]) :-
    precondition_v04(Cle, Mod), intacte_v04(Cle).
% « tandis que » : la locution entière est nommée
test(mark_tandis_que) :- compiler_v04(mark_tandis, Ph, C), verifier_nomme(mark_tandis, Ph, C, [tandis, que], []).
% B1 : jamais par `meme`
test(mark_meme_ne_couvre_pas_fr) :-
    precondition_v04(b1_fr, [meme(v(e_1_6), v(e_1_8))]), compiler_v04(b1_fr, Ph, C), verifier_nomme(b1_fr, Ph, C, [tandis, que], []).
test(mark_meme_ne_couvre_pas_en) :-
    precondition_v04(b1_en, [meme(v(e_1_5), v(e_1_7))]), compiler_v04(b1_en, Ph, C), verifier_nomme(b1_en, Ph, C, [while], []).
test(mark_meme_reel, [forall(( member(N-Ms, ['94L4121'-[tandis, 'qu\''], '73E426'-[alors, que]]), deux(An) ))]) :-
    nomme_reel(N, An, fr, Ms, []).
% limite : dans un même libellé, le mark lié reste couvert et l'autre est nommé
test(mark_limite_deux) :- compiler_v04(mark_deux, Ph, C), verifier_nomme(mark_deux, Ph, C, [while], [to]).

:- end_tests(fcr_v04_mark).

:- begin_tests(fcr_v04_article, [condition(base_donnee)]).

test(article_case_sans_relation, [forall(member(Cle-Ms, [au_racine-[au], a_le_racine-['à']]))]) :- perte_v04(Cle, Ms).
test(article_case_relation_negatif) :- precondition_v04(au_lie, [relation(_, au, _)]), intacte_v04(au_lie).
% (UDPipe lit « à » ADP en case et « le » article : la ligne est partielle pour divergence_des_langues, seul le sort des deux mots est jugé)
test(article_case_reel_negatif) :- intacte_reelle('71A33', stanza, fr), non_nommes_reel('71A33', udpipe, fr, ['à', le]).
% limite : un déterminant article hors de la fonction det n'est pas dispensé
test(article_hors_det, [forall(member(Cle-Ms, [art_conj-[des], art_reparandum-[les]]))]) :- perte_v04(Cle, Ms).

:- end_tests(fcr_v04_article).

:- begin_tests(fcr_v04_exemples, [condition(base_donnee)]).

% le marqueur suivi de sa ponctuation introduit l'exemple
test(exemple_marqueurs_positif, [forall(member(Cle, [eg_point, ex_point, p_ex]))]) :- intacte_v04(Cle).
% « e.g.: X » (73D25, genre) : X est l'exemple ; ce qui précède le « : » n'est dispensé qu'en `classe`
test(exemple_deux_points_reel, [forall(member(An-L-Oui-Non, [udpipe-en-[of, 'Supper']-[apostles, replaced, people],
                                                            stanza-en-[of, 'Supper']-[apostles, replaced, people],
                                                            stanza-fr-['Cène']-['apôtres', 'remplacés', personnes]]))]) :-
    nomme_reel('73D25', An, L, Oui, Non).
% UDPipe français coupe la phrase après « p.ex. » : la suite est nommée (v0.5 ; attendu de la v0.4 inversé)
test(exemple_deux_points_coupe_reel) :- nomme_reel('73D25', udpipe, fr, ['Cène', 'apôtres', 'remplacés', personnes], []).
% négatif : « ex » sans point n'introduit rien
test(exemple_ex_sans_point, [forall(member(Cle, [ex_sans_point, ex_mot_seul]))]) :- perte_v04(Cle, [ex, spaniel]).
% limite : « ex-voto » coupé en « ex » « -voto » (UDPipe)
test(exemple_ex_voto_reel) :- nomme_reel('11D316', udpipe, en, [ex, '-voto'], [the]).

:- end_tests(fcr_v04_exemples).

% ================================================================================================================================
% Ce que la v0.5 tranche : complétive, deux occurrences pour un atome, exemple coupé par la phrase, position
% ================================================================================================================================
v05(cc_xcomp, en, [w(man, man, 'NOUN', [], 0, root), w(wanting, want, 'VERB', ['VerbForm'='Ger'], 1, acl), w(to, to, 'PART', [], 4, mark),
                   w(sleep, sleep, 'VERB', ['VerbForm'='Inf'], 2, xcomp), w(and, and, 'CCONJ', [], 7, cc), w(to, to, 'PART', [], 7, mark),
                   w(dream, dream, 'VERB', ['VerbForm'='Inf'], 4, conj)]).
v05(ccomp_fr, fr, [w(homme, homme, 'NOUN', [], 0, root), w(sachant, savoir, 'VERB', ['VerbForm'='Part'], 1, acl), w(que, que, 'SCONJ', [], 5, mark),
                   w(chiens, chien, 'NOUN', [], 5, nsubj), w(dorment, dormir, 'VERB', ['VerbForm'='Fin'], 2, ccomp)]).
v05(cc_ccomp_fr, fr, [w(homme, homme, 'NOUN', [], 0, root), w(sachant, savoir, 'VERB', ['VerbForm'='Part'], 1, acl), w(que, que, 'SCONJ', [], 4, mark),
                      w(dorment, dormir, 'VERB', ['VerbForm'='Fin'], 2, ccomp), w(et, et, 'CCONJ', [], 7, cc), w(que, que, 'SCONJ', [], 7, mark),
                      w(courent, courir, 'VERB', ['VerbForm'='Fin'], 4, conj)]).
% deux occurrences, un atome : « lettre initiale , initiale » (en français : en anglais, ce montage donne une ligne `invalide`, avec ou sans FCR)
v05(occ_un_atome, fr, [w(lettre, lettre, 'NOUN', [], 0, root), w(initiale, initial, 'ADJ', [], 1, amod), w(',', ',', 'PUNCT', [], 4, punct),
                       w(initiale, initial, 'ADJ', [], 1, amod)]).
v05(occ_trois, fr, [w(lettre, lettre, 'NOUN', [], 0, root), w(initiale, initial, 'ADJ', [], 1, amod), w(',', ',', 'PUNCT', [], 4, punct),
                    w(initiale, initial, 'ADJ', [], 1, amod), w(',', ',', 'PUNCT', [], 6, punct), w(initiale, initial, 'ADJ', [], 1, amod)]).
% deux occurrences, deux atomes : chacune la sienne (« red hat with a red feather »)
v05(occ_deux_atomes, en, [w(red, red, 'ADJ', [], 2, amod), w(hat, hat, 'NOUN', [], 0, root), w(with, with, 'ADP', [], 6, case),
                          w(a, a, 'DET', ['PronType'='Art'], 6, det), w(red, red, 'ADJ', [], 6, amod), w(feather, feather, 'NOUN', [], 2, nmod)]).

% un mot d'un composé (« two-wheeled », « demi-nu ») n'est pas l'occurrence d'un mot libre de même forme (v0.4 : occurrence)
v05(compose_two, en, [w('two-wheeled', 'two-wheeled', 'ADJ', [], 2, amod), w(vehicle, vehicle, 'NOUN', [], 0, root), w(drawn, draw, 'VERB', ['VerbForm'='Part'], 2, acl),
                      w(by, by, 'ADP', [], 6, case), w(two, two, 'NUM', ['NumType'='Card'], 6, nummod), w(animals, animal, 'NOUN', [], 3, 'obl:agent')]).
v05(sans_compose_two, en, [w(old, old, 'ADJ', [], 2, amod), w(vehicle, vehicle, 'NOUN', [], 0, root), w(drawn, draw, 'VERB', ['VerbForm'='Part'], 2, acl),
                           w(by, by, 'ADP', [], 6, case), w(two, two, 'NUM', ['NumType'='Card'], 6, nummod), w(animals, animal, 'NOUN', [], 3, 'obl:agent')]).

compiler_v05(Cle, L, Ws, Ph, C) :- v05(Cle, L, Ws), !, atom_concat(v05_, Cle, K), compiler_mots(K, L, Ws, Ph, C).

% le nombre d'atomes de la suffisante dont la valeur contient le mot (un terme répété à l'identique compte une fois ; un nom soudé, « old man », porte
% chacun de ses mots ; accents et casse indifférents)
atomes_portant(C, Mot, N) :-
    suffisante(C, F), atomes_de(F, As0), sort(As0, As), mots_de(Mot, [J]),
    aggregate_all(count, ( member(A, As), once(( valeur_de_atome(A, V), mots_de(V, Ts), memberchk(J, Ts) )) ), N).
valeur_de_atome(A, V) :- compound(A), A \= relation(_, _, _), A \= role(_, _, _), valeur_de(A, V), atom(V).

% un libellé à plusieurs phrases : positions de caractères suivies d'une phrase à l'autre
mots_lus_phrases(Wss, Net, Ph) :- phrases_lues(Wss, 0, Ts, Ph), atomic_list_concat(Ts, ' ', Net).
phrases_lues([], _, [], []).
phrases_lues([Ws|Wss], D0, [T|Ts], [phrase(Ms)|Ph]) :-
    mots_lus(Ws, T, Ms0),
    maplist({D0}/[mot(I, F, Lm, U, Tr, H, Dp, A, B), mot(I, F, Lm, U, Tr, H, Dp, A1, B1)]>>( A1 is A + D0, B1 is B + D0 ), Ms0, Ms),
    atom_length(T, Len), D1 is D0 + Len + 1,
    phrases_lues(Wss, D1, Ts, Ph).
compiler_phrases(Cle, L, Wss, Ph, C) :-
    mots_lus_phrases(Wss, Net, Ph), atomic_list_concat(['F9FCR_h_v05', Cle], '_', N),
    compiler_partie(N, L, [libelles_lus:partie(N, L, 1, propre, Net, [], Ph)], C).

exemple_coupe(en, [[W1, W2, W3, W4, W5, W6], [V1, V2, V3]]) :-
    n(man, 0, root, W1), p(with, 4, W2), art(a, 4, W3), n(dog, 1, nmod, W4), ponct(',', 6, W5), x('e.g.', 1, appos, W6),
    art(a, 2, V1), n(spaniel, 0, root, V2), ponct('.', 2, V3).
exemple_coupe(deux_points, [[W1, W2, W3, W4, W5, W6], [V0, V1, V2]]) :-
    n(man, 0, root, W1), p(with, 4, W2), art(a, 4, W3), n(dog, 1, nmod, W4), ponct(',', 6, W5), x('e.g.', 1, appos, W6),
    ponct(':', 3, V0), art(a, 3, V1), n(spaniel, 0, root, V2).
exemple_entier([[W1, W2, W3, W4, W5, W6, V1, V2]]) :-
    n(man, 0, root, W1), p(with, 4, W2), art(a, 4, W3), n(dog, 1, nmod, W4), ponct(',', 8, W5), x('e.g.', 8, advmod, W6),
    art(a, 8, V1), n(spaniel, 4, appos, V2).

:- begin_tests(fcr_v05, [condition(base_donnee)]).

% complétive : le mark n'est pas nommé, y compris celui d'un xcomp coordonné (limite) et en français sous ccomp
test(completive_coordonnee) :- v05(cc_xcomp, L, Ws), completive_dispensee(v05_cc_xcomp, L, Ws, [3-to, 6-to]).
test(completive_coordonnee_ccomp_fr) :- v05(cc_ccomp_fr, L, Ws), completive_dispensee(v05_cc_ccomp_fr, L, Ws, [3-que, 6-que]).
test(completive_ccomp_fr) :- v05(ccomp_fr, L, Ws), completive_dispensee(v05_ccomp_fr, L, Ws, [que]).
% négatif : hors complétive, le mark sans lien reste nommé (fcr_v02:mark_circonstancielle_*, fcr_v04_mark)

% deux occurrences, un atome : la seconde est nommée (positif), deux sur trois (limite) ; deux atomes : aucune (négatif)
test(occurrence_un_atome, [forall(member(Cle-N, [occ_un_atome-1, occ_trois-2]))]) :-
    compiler_v05(Cle, _, _, Ph, C), atomes_portant(C, initial, NA), assertion(NA =:= 1),
    statut(C, St), entrees(C, initiale, NE), raisons(C, Rs),
    (   St == partielle, NE =:= N -> true
    ;   format(user_error, "~n  libelle ~w : attendu ~d « initiale » nommes ; obtenu statut ~w, raisons ~q, phrases ~q~n", [Cle, N, St, Rs, Ph]), fail
    ).
test(occurrence_deux_atomes_negatif) :-
    compiler_v05(occ_deux_atomes, _, _, _, C), atomes_portant(C, red, NA), assertion(NA =:= 2), verifier_intacte(occ_deux_atomes, C).
% 49L17 (cité par la v0.5) : « lettre initiale, initiales », les deux lectures : « initiales » est nommé, lui seul
test(occurrence_49L17, [forall(deux(An))]) :-
    compiler_reel('49L17', An, fr, C), fcr_arbre_reel('49L17', An, fr, _, Ph), !,
    suffisante(C, F), atomes_de(F, As0), sort(As0, As),
    assertion(aggregate_all(count, ( member(A, As), valeur_de_atome(A, V), downcase_atom(V, W), sub_atom(W, 0, _, _, initial) ), 1)),
    verifier_perte('49L17'-An, Ph, C, [4-initiales]).
% 11F4411 (cité par la v0.5) : « … l'enfant Jésus ; Jésus debout ». Attendu : autant de « Jésus » nommés qu'il y a d'occurrences de plus que d'atomes.
% UDPipe : un atome, la seconde est nommée. Stanza : deux atomes (deux branches), rien à nommer
test(occurrence_11F4411, [forall(member(An-NA, [udpipe-1, stanza-2]))]) :-
    compiler_reel('11F4411', An, fr, C), atomes_portant(C, 'jésus', NAo), assertion(NAo =:= NA),
    statut(C, St), entrees(C, 'jésus', N), raisons(C, Rs),
    (   St == partielle, N =:= 2 - NA -> true
    ;   format(user_error, "~n  11F4411 ~w : attendu ~d « Jésus » nommes ; statut ~w, raisons ~q~n", [An, 2 - NA, St, Rs]), fail
    ).

% exemple coupé par l'analyseur : la suite est nommée (positif), y compris quand la coupe tombe entre le marqueur et son « : » (limite)
test(exemple_coupe, [forall(member(Cle, [en, deux_points]))]) :-
    exemple_coupe(Cle, Wss), compiler_phrases(Cle, en, Wss, Ph, C), verifier_suite_nommee(exemple-Cle, Ph, C, [spaniel]).
% négatif : dans la même phrase, l'exemple reste dispensé
test(exemple_entier_negatif) :- exemple_entier(Wss), compiler_phrases(entier, en, Wss, _, C), verifier_intacte(exemple_entier, C).
% libellés réels coupés après le marqueur (UDPipe)
% SPEC_GENRE G1 et G2 : « le Saint-Esprit sous une autre forme » (11E4 fr, genre) n'a aucun mot de genre (comme 11E3 fr, « forme humaine »,
% cité par la spécification) : pas de requête, donc ni suffisante à laquelle porter la suite, ni ligne partielle qui la nomme.
test(exemple_coupe_reel, [forall(member(N-L-Ms, ['11Q16'-en-['Sunday', observance], '11E4'-fr-[rayon, 'lumière'],
                                                  '11D314'-fr-['Saint-Voult', 'Lucques']]))]) :-
    compiler_reel(N, udpipe, L, C), fcr_arbre_reel(N, udpipe, L, Txt, Ph), !,
    (   N-L == '11E4'-fr
    ->  statut(C, St), raisons(C, Rs), assertion(\+ suffisante(C, _)),
        assertion(St == non_prise_en_charge), assertion(Rs == [genre_sans_mot_de_genre])
    ;   verifier_suite_nommee(N-Txt, Ph, C, Ms) ).
% « world tour, e.g.: world cruise » coupé après « : » : la suite est portée par la suffisante, elle n'a pas à être nommée
test(exemple_coupe_reel_porte) :-
    compiler_reel('46C543', udpipe, en, C), fcr_arbre_reel('46C543', udpipe, en, _, Ph), !,
    precondition_reelle('46C543', udpipe, en, [type(v(e_2_2), cruise)]), verifier_non_nommes('46C543', Ph, C, [cruise]).

% un composé ne porte pas un mot libre de même forme : reproduction minimale (positif), la même sans composé (négatif, le nombre est déjà nommé), et les
% libellés réels de l'index (limite : nom composé « demi-nu », « sick-bed », « coup de pied », titre latin cité)
test(composant_ne_couvre_pas, [forall(member(Cle, [compose_two, sans_compose_two]))]) :-
    compiler_v05(Cle, _, _, Ph, C), verifier_suite_nommee(Cle, Ph, C, [two]).
test(composant_ne_couvre_pas_reel, [forall(member(N-L-Attendu, ['46C1422'-en-[5-two], '73D3161'-fr-[18-nu], '71H812'-en-[9-sick],
                                                                '43C71464'-fr-[4-'d\''], '11L61'-fr-[2-'De', 3-'Civitate', 4-'Dei']]))]) :-
    compiler_reel(N, stanza, L, C), fcr_arbre_reel(N, stanza, L, Txt, Ph), !, verifier_nomme(N-Txt, Ph, C, Attendu, []).

% 49B4213 (UDPipe) : « … l''Accipies', 'accipies tanti doctoris dogmata sacra' » : le nom porte la première occurrence ; la seconde, tête d'une unité
% `flat:foreign`, n'a pas d'atome : elle et ses membres sont nommés (v0.3 : unité et titre cité ; v0.5 : deux occurrences, un atome)
test(occurrence_titre_cite_reel) :-
    compiler_reel('49B4213', udpipe, fr, C), fcr_arbre_reel('49B4213', udpipe, fr, Txt, Ph), !,
    verifier_nomme('49B4213'-Txt, Ph, C, [11-tanti, 12-doctoris, 13-dogmata, 14-sacra], []).

% 92C4111 (en, UDPipe) : deux « Venus » ; la forme de Mots se juge par position
test(forme_92C4111, [forall(member(L, [en, fr]))]) :-
    compiler_reel('92C4111', udpipe, L, C), fcr_arbre_reel('92C4111', udpipe, L, _, Ph), !,
    statut(C, St), raisons(C, Rs),
    (   forme_valide(Ph, St, Rs) -> true ; format(user_error, "~n  92C4111 ~w : ~w ~q~n", [L, St, Rs]), fail ).

% générateur des quatre points de la v0.5 : une tête, un adjectif répété (en français), un participe suivi d'une complétive, une circonstancielle, un
% exemple dans la phrase ou coupé (en anglais). Attendu, par la spécification : mark complétif jamais nommé ; mark circonstanciel nommé ; adjectif répété nommé autant de fois qu'il a
% d'occurrences de plus que d'atomes ; aucun mot hors bilan (I3, oracle) ; forme de Mots par position
tirer_v05(L, t(Rep, Compl, Circ, Ex)) :-
    ( L == fr -> random_between(1, 3, Rep) ; Rep = 1 ),
    random_member(Compl, [aucune, ccomp, xcomp]),
    ( maybe(0.4) -> Circ = oui ; Circ = non ),
    ( L == en -> random_member(Ex, [aucun, entier, coupe]) ; Ex = aucun ).

lexique_v05(en, hat-hat, red-red, knowing-know, that-that, wanting-want, to-to, sleep-sleep, while-while, fleeing-flee).
lexique_v05(fr, chapeau-chapeau, rouge-rouge, sachant-savoir, que-que, voulant-vouloir, de-de, dormir-dormir, quand-quand, fuyant-fuir).

% les mots de la phrase principale, la tête au rang 1 ; chaque bloc s'ajoute à la suite
construire_v05(L, t(Rep, Compl, Circ, Ex), Wss) :-
    lexique_v05(L, T-TL, A-AL, K-KL, Que-QueL, V-VL, To-ToL, S-SL, Wh-WhL, Fu-FuL),
    B0 = [w(T, TL, 'NOUN', [], 0, root), w(A, AL, 'ADJ', [], 1, amod)],
    repeter(Rep, A, AL, B0, B1),
    completive(Compl, K-KL, Que-QueL, V-VL, To-ToL, S-SL, B1, B2),
    circonstancielle(Circ, Fu-FuL, Wh-WhL, S-SL, B2, B3),
    exemple_v05(Ex, B3, Wss).
repeter(1, _, _, B, B) :- !.
repeter(N, A, AL, B0, B) :-
    length(B0, Lg), J is Lg + 2,
    append(B0, [w(',', ',', 'PUNCT', [], J, punct), w(A, AL, 'ADJ', [], 1, amod)], B1),
    N1 is N - 1, repeter(N1, A, AL, B1, B).
completive(aucune, _, _, _, _, _, B, B).
completive(ccomp, K-KL, Que-QueL, _, _, S-SL, B0, B) :-
    length(B0, Lg), P is Lg + 1, Pred is Lg + 3,
    append(B0, [w(K, KL, 'VERB', ['VerbForm'='Ger'], 1, acl), w(Que, QueL, 'SCONJ', [], Pred, mark), w(S, SL, 'VERB', [], P, ccomp)], B).
completive(xcomp, _, _, V-VL, To-ToL, S-SL, B0, B) :-
    length(B0, Lg), P is Lg + 1, Pred is Lg + 3,
    append(B0, [w(V, VL, 'VERB', ['VerbForm'='Ger'], 1, acl), w(To, ToL, 'PART', [], Pred, mark), w(S, SL, 'VERB', ['VerbForm'='Inf'], P, xcomp)], B).
circonstancielle(non, _, _, _, B, B).
circonstancielle(oui, Fu-FuL, Wh-WhL, S-SL, B0, B) :-
    length(B0, Lg), P is Lg + 1, Pred is Lg + 3,
    append(B0, [w(Fu, FuL, 'VERB', ['VerbForm'='Ger'], 1, acl), w(Wh, WhL, 'SCONJ', [], Pred, mark), w(S, SL, 'VERB', [], P, advcl)], B).
exemple_v05(aucun, B, [B]).
exemple_v05(entier, B0, [B]) :-
    length(B0, Lg), E is Lg + 2, Sp is Lg + 4,
    append(B0, [w(',', ',', 'PUNCT', [], E, punct), w('e.g.', 'e.g.', 'X', [], Sp, advmod), w(a, a, 'DET', ['PronType'='Art'], Sp, det),
                w(spaniel, spaniel, 'NOUN', [], 1, appos)], B).
exemple_v05(coupe, B0, [B, [w(a, a, 'DET', ['PronType'='Art'], 2, det), w(spaniel, spaniel, 'NOUN', [], 0, root)]]) :-
    length(B0, Lg), E is Lg + 2,
    append(B0, [w(',', ',', 'PUNCT', [], E, punct), w('e.g.', 'e.g.', 'X', [], 1, appos)], B).

cas_v05(S, K, L, Verdict) :-
    tirer_v05(L, T), T = t(Rep, Compl, Circ, Ex), construire_v05(L, T, Wss), atomic_list_concat([gen, S, K, L], '_', Cle),
    compiler_phrases(Cle, L, Wss, Ph, C), statut(C, St), raisons(C, Rs),
    (   memberchk(St, [invalide, non_prise_en_charge]) -> ( a_fcr(C) -> Verdict = echec(T, raison_sur(St)) ; Verdict = ecarte(St) )
    ;   findall(Manque, manque_v05(L, Rep, Compl, Circ, Ex, Ph, C, Manque), Manques),
        (   Manques == [] -> Verdict = ok ; Verdict = echec(T, Manques-Rs) )
    ).
manque_v05(L, _, Compl, _, _, Ph, C, mark_completif_nomme(M)) :-
    Compl \== aucune, lexique_v05(L, _, _, _, Que-_, _, To-_, _, _, _), ( Compl == ccomp -> M = Que ; M = To ),
    mot_attendu(Ph, M, Mot), mots_fcr(C, Fs), est_nomme(Fs, Mot).
manque_v05(L, _, _, oui, _, _, C, mark_circonstanciel_tu(M)) :-
    lexique_v05(L, _, _, _, _, _, _, _, M-_, _), downcase_atom(M, Min), entrees(C, Min, 0).
manque_v05(L, Rep, _, _, _, _, C, repetition(A, NE, NA)) :-
    lexique_v05(L, _, A-_, _, _, _, _, _, _, _), atomes_portant(C, A, NA), entrees(C, A, NE), NE =\= max(0, Rep - NA).
manque_v05(_, _, _, _, coupe, Ph, C, suite_tue(spaniel)) :-
    mot_attendu(Ph, spaniel, M), suffisante(C, F), atomes_de(F, As), \+ porte_par_un_atome(Ph, M, As), mots_fcr(C, Fs), \+ est_nomme(Fs, M).
manque_v05(L, _, _, _, _, Ph, C, bilan(R)) :-
    statut(C, St), memberchk(St, [compilee, partielle]), suffisante(C, F), raisons_fcr(C, Mss), append(Mss, Mots),
    residu(genre, L, Ph, F, Mots, R), R \== [].
manque_v05(_, _, _, _, _, Ph, C, forme(Rs)) :- statut(C, St), raisons(C, Rs), \+ forme_valide(Ph, St, Rs).

jouer_v05(S) :-
    set_random(seed(S)),
    findall(V, ( between(1, 80, K), ( K mod 2 =:= 0 -> L = en ; L = fr ), cas_v05(S, K, L, V) ), Vs),
    include(=(ok), Vs, Ok), include([E]>>(E = ecarte(_)), Vs, Ec), include([E]>>(E = echec(_, _)), Vs, Ko),
    length(Ok, NOk), length(Ec, NEc), length(Ko, NKo),
    format(user_error, "test_fcr_spec generateur v0.5 graine ~d : ~d conformes, ~d ecartes, ~d en echec~n", [S, NOk, NEc, NKo]),
    ( NEc > 0 -> findall(R, member(ecarte(R), Ec), Rsn), sort(Rsn, RsU), format(user_error, "  raisons des ecartes : ~q~n", [RsU]) ; true ),
    forall(limit(3, member(echec(T1, M1), Ko)), format(user_error, "  contre-exemple : ~q ~q~n", [T1, M1])),
    assertion(NOk + NKo >= 64), assertion(NKo =:= 0).

test(v05_graine_fixee) :- jouer_v05(20261231).
test(v05_graine_variable) :-
    graine_variable(S), format(user_error, "test_fcr_spec v0.5 : graine variable ~d (OEDIPAMAAS_GRAINE=~d la rejoue)~n", [S, S]), jouer_v05(S).

:- end_tests(fcr_v05).

% ================================================================================================================================
% Invariants sur les montages
% ================================================================================================================================
montages_tous(Cle-An) :- fcr_arbre(Cle, An, _, _, _).

:- begin_tests(fcr_invariants, [condition(base_donnee)]).

% I3 : toute ligne compilee ou partielle a un bilan complet (la raison s'ajoute aussi aux lignes déjà partielles, v0.2)
test(i3_bilan, [forall(montages_tous(Cle-An))]) :-
    compiler_arbre(Cle, An, C), C = compilation(_, _, Type, _, _, _, _, _),
    montage(Cle, An, _, L, Txt, Ph), !,
    (   statut(C, St), memberchk(St, [compilee, partielle]), suffisante(C, F)
    ->  raisons_fcr(C, Mss), append(Mss, Mots), residu(Type, L, Ph, F, Mots, R),
        (   R == [] -> true ; format(user_error, "~n  I3 ~w-~w « ~w » : mots ni dispenses, ni representes, ni nommes : ~q~n", [Cle, An, Txt, R]), fail )
    ;   true
    ).

% forme de Mots sur tous les montages (v0.2)
test(forme_de_mots, [forall(montages_tous(Cle-An))]) :-
    compiler_arbre(Cle, An, C), montage(Cle, An, _, _, Txt, Ph), !,
    statut(C, St), raisons(C, Rs),
    (   forme_valide(Ph, St, Rs) -> true ; format(user_error, "~n  forme de Mots ~w-~w « ~w » : ~w ~q~n", [Cle, An, Txt, St, Rs]), fail ).

% I1, I5 (FCR-3) : la compilation avec voisins ne change ni Q_s, ni Q_n, ni type, ni famille par rapport à compiler/3 ; un statut autre que
% compilee ne change pas ; les raisons ne font que s'allonger
test(i1_i5_retrait_pur, [forall(montages_tous(Cle-An))]) :-
    montage(Cle, An, N, L, Txt, Ph), !,
    charger,
    avec_parties([N], [libelles_lus:partie(N, L, 1, propre, Txt, [], Ph)],
                 ( requetes_iconclass:compiler(N, L, C3), requetes_iconclass:compiler_avec_voisins(N, L, C) )),
    C3 = compilation(N, L, T, S, Nec, St3, Rs3, Fa), C = compilation(N, L, T1, S1, Nec1, St, Rs, Fa1),
    assertion(T1 == T), assertion(S1 =@= S), assertion(Nec1 =@= Nec), assertion(Fa1 == Fa),
    ( St3 == compilee -> assertion(memberchk(St, [compilee, partielle])) ; assertion(St == St3) ),
    assertion(subset(Rs3, Rs)).

% I5 : invalide et non_prise_en_charge sont inchangés
test(i5_non_prise_en_charge) :-
    Ws = [w(man, man, 'NOUN', [], 0, root), w(without, without, 'ADP', [], 4, case), w(a, a, 'DET', ['PronType'='Art'], 4, det), w(hat, hat, 'NOUN', [], 1, nmod)],
    compiler_mots(negation, en, Ws, _, C), statut(C, St), assertion(St == non_prise_en_charge), assertion(\+ a_fcr(C)).
% v0.3 : la même ligne avec un mot qui serait un reste ailleurs (« very ») ne reçoit pas la raison
test(i5_non_prise_en_charge_avec_reste) :-
    Ws = [w(man, man, 'NOUN', [], 0, root), w(without, without, 'ADP', [], 5, case), w(a, a, 'DET', ['PronType'='Art'], 5, det),
          w(very, very, 'ADV', [], 5, advmod), w(hat, hat, 'NOUN', [], 1, nmod)],
    compiler_mots(negation_reste, en, Ws, _, C), statut(C, St), assertion(St == non_prise_en_charge), assertion(\+ a_fcr(C)).

% I4 : la règle ne lit que l'arbre ; le même arbre donne la même décision quel que soit l'analyseur déclaré
test(i4_analyseur, [forall(member(Cle-An, [recip-stanza, noces_or-udpipe, twelve_hours-stanza, very_old-udpipe, man_dog-stanza]))]) :-
    charger, montage(Cle, An, N, L, Txt, Ph), !,
    findall(St-Rs,
            ( member(A, ['', stanza, udpipe]),
              setup_call_cleanup( ( A == '' -> unsetenv('OEDIPAMAAS_ANALYSEUR') ; setenv('OEDIPAMAAS_ANALYSEUR', A) ),
                                  compiler_partie(N, L, [libelles_lus:partie(N, L, 1, propre, Txt, [], Ph)], compilation(_, _, _, _, _, St, Rs, _)),
                                  unsetenv('OEDIPAMAAS_ANALYSEUR') ) ),
            Res),
    sort(Res, Uniques), assertion(Uniques = [_]).

% D2, maintenu par la v0.2 : la branche gabarit est hors périmètre
test(d2_gabarit_hors_perimetre, [forall(member(An-L, [udpipe-en, stanza-en]))]) :-
    compiler_reel('83(OVID, Metamorphoses I:765-779)', An, L, C),
    assertion(\+ a_fcr(C)).

:- end_tests(fcr_invariants).

% ================================================================================================================================
% Le cas réel
% ================================================================================================================================
:- begin_tests(fcr_cas_reel, [condition(base_donnee)]).

test(c31A2523_stanza_en) :- perte_reelle('31A2523', stanza, en, [against, each, other]).
test(c31A2523_stanza_fr) :- perte_reelle('31A2523', stanza, fr, [une, contre, autre]).
test(c31A2523_udpipe_en) :- perte_reelle('31A2523', udpipe, en, [against, each, other]).
% I5 : UDPipe en français donne invalide [echec] (graphe vide) : la ligne n'est pas touchée
test(c31A2523_udpipe_fr_inchangee) :-
    compiler_reel('31A2523', udpipe, fr, C), statut(C, St), raisons(C, Rs),
    assertion(St == invalide), assertion(Rs == [echec]).
% FCR-3 : les requêtes du cas sont inchangées (type de la main, rien d'autre)
test(c31A2523_requete_inchangee, [forall(member(An-L-T, [stanza-en-hand, stanza-fr-main, udpipe-en-hand]))]) :-
    compiler_reel('31A2523', An, L, C), suffisante(C, F), assertion(F = type(v(_), T)).

:- end_tests(fcr_cas_reel).

% ================================================================================================================================
% Le générateur d'arbres composés
% ================================================================================================================================
% Une tête nominale, des compléments dont la classe est connue par la spécification : article (dispensé), déterminant à seul trait Definite ou sans trait
% (« de », « some ») sous un complément (perdu, v0.3), locution « out of » avec un nom (couverte) ou un pronom (tous ses mots perdus, v0.3), advmod de
% fréquence (dispensé, D1), autre advmod
% (perdu), déterminant possessif et « all » (perdus, v0.2), nombre en chiffres (perdu), adjectif épithète (représenté), complément prépositionnel nominal
% (représenté), complément pronominal (perdu avec sa préposition), réciproque avec « other » en fixed (perdu, les trois mots), « etc. » (perdu), référence
% coupée réduite à « ( 1 » (perdue ; le nom propre d'une référence coupée, qu'un atome peut porter, est jugé par le seul test dédié), point final (dispensé).

voca(en, v(man, [often, sometimes, usually], [very, again, also], [old], [dog-dog, house-house, tree-tree], [with, near], [him, her], a,
           [his, her], [all], [against, around])).
voca(fr, v(homme, [souvent, parfois, habituellement], ['très', encore, aussi], [vieux], [chien-chien, maison-maison, arbre-arbre], [avec, 'près', de], [lui, elle], un,
           [son, sa], [tous], [])).
subordination(en, while, sleeping-sleep).
subordination(fr, quand, dort-dormir).

% tirage d'un libellé : la liste des blocs, dans l'ordre du texte
tirer(L, Blocs) :-
    voca(L, v(_, Freqs, Advs, Adjs, Noms, Preps, Prons, _, Poss, Tous, Recips)),
    ( maybe(0.2) -> random_member(To, Tous), B0 = [tous(To)] ; B0 = [] ),
    random(R), ( R < 0.4 -> Det = [det] ; R < 0.6 -> random_member(Ps, Poss), Det = [poss(Ps)] ; R < 0.7 -> Det = [det_defini_seul] ; Det = [] ),
    ( maybe -> random_member(Fq, Freqs), B1 = [freq(Fq)] ; B1 = [] ),
    ( maybe(0.3) -> random_member(Ad, Advs), B2 = [adv(Ad)] ; B2 = [] ),
    ( maybe(0.3) -> random_member(Nb, ['3', '7', '12', '40']), B3 = [nombre(Nb)] ; B3 = [] ),
    ( maybe(0.3) -> random_member(Aj, Adjs), B4 = [adj(Aj)] ; B4 = [] ),
    ( maybe(0.6) -> random_member(No, Noms), random_member(P1, Preps), B5 = [pp_nom(P1, No)] ; B5 = [] ),
    ( maybe(0.3) -> random_member(Pr, Prons), random_member(P2, Preps), B6 = [pp_pron(P2, Pr)] ; B6 = [] ),
    ( Recips \== [], maybe(0.15) -> random_member(P3, Recips), B7 = [pp_recip(P3)] ; B7 = [] ),
    ( maybe(0.2) -> det_non_article(L, Dn), random_member(N2-Lm2, Noms), random_member(P4, Preps), B11 = [pp_det(P4, Dn, N2-Lm2)] ; B11 = [] ),
    ( L == en, maybe(0.15) -> random_member(N3-Lm3, Noms), random_member(Compl, [nom(N3-Lm3), pron(him)]), B12 = [locution(Compl)] ; B12 = [] ),
    ( maybe(0.1) -> B8 = [etc] ; B8 = [] ),
    ( maybe(0.1) -> B9 = [ref] ; B9 = [] ),
    ( maybe -> B10 = [point] ; B10 = [] ),
    % v0.4. Occurrence : la préposition d'un complément lié se répète à une place perdue (advmod, ou déterminant sans PronType=Art)
    ( B5 = [pp_nom(Ph1, _)], maybe(0.3) -> B13 = [adv(Ph1)] ; B13 = [] ),
    ( B5 = [pp_nom(Ph2, _)], maybe(0.3) -> random_member(N5-Lm5, Noms), random_member(P5, Preps), B14 = [pp_det(P5, Ph2, N5-Lm5)] ; B14 = [] ),
    % v0.4. Article en case, dont la relation est lue (fr « au ») ; article hors de la fonction det (conj) ; mark d'une circonstancielle sans lien
    ( L == fr, maybe(0.15) -> random_member(N6-Lm6, Noms), B15 = [pp_art(au, N6-Lm6)] ; B15 = [] ),
    ( maybe(0.2) -> subordination(L, Mk, Vb), B16 = [sub(Mk, Vb)] ; B16 = [] ),
    append([B0, Det, B1, B2, B3, B13, B4, [tete], B5, B6, B7, B11, B14, B15, B12, B16, B8, B9, B10], Blocs).
det_non_article(en, some).
det_non_article(fr, de).

% construire les w/6 ; les têtes renvoient au rang de la tête nominale
construire(L, Blocs, Ws, Perdus) :-
    voca(L, V), arg(1, V, Tete), arg(8, V, Art),
    largeurs(Blocs, Larg), rang_de_la_tete(Blocs, Larg, 1, RT),
    construire_(Blocs, Tete, Art, RT, 1, Ws, Perdus).
largeurs([], []).
largeurs([B|Bs], [W|Ws]) :- largeur(B, W), largeurs(Bs, Ws).
largeur(B, W) :- ( B = pp_det(_, _, _) -> W = 3 ; B = pp_art(_, _) -> W = 2 ; B = sub(_, _) -> W = 2 ; B = locution(nom(_)) -> W = 4 ; B = locution(pron(_)) -> W = 3 ; B = pp_nom(_, _) -> W = 3 ; B = pp_recip(_) -> W = 3 ; B = ref -> W = 2 ; B = pp_pron(_, _) -> W = 2 ; B = etc -> W = 2 ; W = 1 ).
rang_de_la_tete([tete|_], _, K, K) :- !.
rang_de_la_tete([_|B], [W|Ws], K0, K) :- K1 is K0 + W, rang_de_la_tete(B, Ws, K1, K).
construire_([], _, _, _, _, [], []).
construire_([B|Bs], Tete, Art, RT, I, Ws, Perdus) :-
    bloc(B, Tete, Art, RT, I, W1, P1),
    length(W1, Lg), I1 is I + Lg,
    construire_(Bs, Tete, Art, RT, I1, W2, P2),
    append(W1, W2, Ws), append(P1, P2, Perdus).
bloc(det, _, A, RT, _, [w(A, A, 'DET', ['PronType'='Art'], RT, det)], []).
bloc(det_defini_seul, _, A, RT, I, [w(A, A, 'DET', ['Definite'='Def'], RT, det)], [I-A]).
bloc(pp_det(P, D, N-Lm), _, _, RT, I, [w(P, P, 'ADP', [], J2, case), w(D, D, 'DET', [], J2, det), w(N, Lm, 'NOUN', [], RT, nmod)], [J-D]) :-
    J is I + 1, J2 is I + 2.
bloc(locution(nom(N-Lm)), _, A, RT, I, [w(out, out, 'ADP', [], J3, case), w(of, of, 'ADP', [], I, fixed), w(A, A, 'DET', ['PronType'='Art'], J3, det),
                                       w(N, Lm, 'NOUN', [], RT, nmod)], []) :- J3 is I + 3.
bloc(locution(pron(Pr)), _, _, RT, I, [w(out, out, 'ADP', [], J2, case), w(of, of, 'ADP', [], I, fixed), w(Pr, Pr, 'PRON', ['PronType'='Prs'], RT, nmod)],
     [I-out, J-of, J2-Pr]) :- J is I + 1, J2 is I + 2.
bloc(tete, T, _, _, _, [w(T, T, 'NOUN', ['Number'='Sing'], 0, root)], []).
bloc(pp_art(P, N-Lm), _, _, RT, I, [w(P, P, 'DET', ['PronType'='Art'], J, case), w(N, Lm, 'NOUN', [], RT, nmod)], []) :- J is I + 1.
bloc(sub(M, V-Lm), _, _, RT, I, [w(M, M, 'SCONJ', [], J, mark), w(V, Lm, 'VERB', [], RT, advcl)], [I-M]) :- J is I + 1.
bloc(freq(F), _, _, RT, _, [w(F, F, 'ADV', [], RT, advmod)], []).
bloc(adv(A), _, _, RT, I, [w(A, A, 'ADV', [], RT, advmod)], [I-A]).
bloc(tous(T), _, _, RT, I, [w(T, T, 'DET', [], RT, 'det:predet')], [I-T]).
bloc(poss(P), _, _, RT, I, [w(P, P, 'DET', ['Poss'='Yes', 'PronType'='Prs'], RT, det)], [I-P]).
bloc(nombre(N), _, _, RT, I, [w(N, N, 'NUM', ['NumType'='Card'], RT, nummod)], [I-N]).
bloc(adj(A), _, _, RT, _, [w(A, A, 'ADJ', [], RT, amod)], []).
bloc(pp_nom(P, N-Lm), _, A, RT, I, [w(P, P, 'ADP', [], J2, case), w(A, A, 'DET', ['PronType'='Art'], J2, det), w(N, Lm, 'NOUN', [], RT, nmod)], []) :-
    J2 is I + 2.
bloc(pp_pron(P, Pr), _, _, RT, I, [w(P, P, 'ADP', [], J, case), w(Pr, Pr, 'PRON', ['PronType'='Prs'], RT, nmod)], [I-P, J-Pr]) :- J is I + 1.
bloc(pp_recip(P), _, _, RT, I, [w(P, P, 'ADP', [], J, case), w(each, each, 'DET', ['PronType'='Rcp'], RT, nmod), w(other, other, 'ADJ', [], J, fixed)],
     [I-P, J-each, K-other]) :- J is I + 1, K is I + 2.
bloc(etc, _, _, RT, I, [w(',', ',', 'PUNCT', [], J, punct), w(etc, etc, 'X', [], RT, conj)], [J-etc]) :- J is I + 1.
bloc(ref, _, _, RT, I, [w('(', '(', 'PUNCT', [], J, punct), w('1', '1', 'NUM', ['NumType'='Card'], RT, dep)], [J-'1']) :- J is I + 1.
bloc(point, _, _, RT, _, [w('.', '.', 'PUNCT', [], RT, punct)], []).

% un cas : ok (conforme), ecarte (ligne `invalide` ou `non_prise_en_charge`, qui ne reçoit jamais la raison, v0.3 ; ou ligne sans reste
% qu'un autre détecteur rend partielle, où seule l'absence de la raison est jugée) ou echec
cas_genere(S, K, L, Verdict) :-
    tirer(L, Blocs), construire(L, Blocs, Ws, Perdus), atomic_list_concat([gen, S, K, L], '_', Cle),
    compiler_mots(Cle, L, Ws, Ph, C), raisons(C, Rs), statut(C, St),
    (   memberchk(St, [invalide, non_prise_en_charge]) -> ( a_fcr(C) -> Verdict = echec(Blocs) ; Verdict = ecarte(St) )
    ;   Perdus == [], member(R, Rs), autre_blocage(R) -> ( a_fcr(C) -> Verdict = echec(Blocs) ; Verdict = ecarte(R) )
    ;   Perdus == [] -> ( verifier_intacte(Cle, C) -> Verdict = ok ; Verdict = echec(Blocs) )
    ;   verifier_perte(Cle, Ph, C, Perdus) -> Verdict = ok
    ;   Verdict = echec(Blocs)
    ).
autre_blocage(R) :- \+ R = complement_non_represente(_), \+ R = limite_necessaire(_), \+ R = lemme_corrige(_, _, _).

jouer_graine(S) :-
    set_random(seed(S)),
    findall(V, ( between(1, 120, K), ( K mod 2 =:= 0 -> L = en ; L = fr ), cas_genere(S, K, L, V) ), Vs),
    include(=(ok), Vs, Ok), include([E]>>(E = ecarte(_)), Vs, Ec), include([E]>>(E = echec(_)), Vs, Ko),
    length(Ok, NOk), length(Ec, NEc), length(Ko, NKo),
    format(user_error, "test_fcr_spec generateur graine ~d : ~d conformes, ~d ecartes, ~d en echec~n", [S, NOk, NEc, NKo]),
    ( NEc > 0 -> findall(R, member(ecarte(R), Ec), Rsn), sort(Rsn, RsU), format(user_error, "  raisons des ecartes : ~q~n", [RsU]) ; true ),
    ( Ko = [echec(B1)|_] -> format(user_error, "  premier contre-exemple (blocs) : ~q~n", [B1]) ; true ),
    assertion(NOk + NKo >= 96),                               % au moins 80 % des tirages sont exploitables
    assertion(NKo =:= 0).

graine_variable(S) :-
    (   getenv('OEDIPAMAAS_GRAINE', A), atom_number(A, S0), integer(S0) -> S = S0 ; get_time(T), S is floor(T) mod 100000000 ).

:- begin_tests(fcr_generateur, [condition(base_donnee)]).

test(graine_fixee) :- jouer_graine(20261230).
% les blocs de la v0.4 sortent bien du tirage à graine fixée (préposition répétée en advmod et en déterminant, article en case, mark)
test(blocs_v04_tires) :-
    set_random(seed(20261230)),
    findall(Bs, ( between(1, 120, K), ( K mod 2 =:= 0 -> L = en ; L = fr ), tirer(L, Bs) ), Tirages),
    assertion(( member(B1, Tirages), memberchk(sub(_, _), B1) )),
    assertion(( member(B2, Tirages), memberchk(pp_art(_, _), B2) )),
    assertion(( member(B3, Tirages), member(pp_nom(P, _), B3), member(adv(P), B3) )),
    assertion(( member(B4, Tirages), member(pp_nom(Q, _), B4), member(pp_det(_, Q, _), B4) )).
test(graine_variable) :-
    graine_variable(S), format(user_error, "test_fcr_spec : graine variable ~d (OEDIPAMAAS_GRAINE=~d la rejoue)~n", [S, S]), jouer_graine(S).

:- end_tests(fcr_generateur).

% ================================================================================================================================
% Les commandes : compiler_definitions.pl et compiler_tout.pl sur une base réduite aux montages (FCR-1, D5)
% ================================================================================================================================
cas_commande('F9FCR_cmd_temoin', man_dog, stanza, []).
cas_commande('F9FCR_cmd_reciproque', recip, stanza, [against, each, other]).
cas_commande('F9FCR_cmd_noces', noces_or, stanza, ['d\'', or]).
cas_commande('F9FCR_cmd_scene', behind_stage, udpipe, [behind]).
cas_commande('F9FCR_cmd_douze', twelve_hours, stanza, ['12']).

:- dynamic definition_commande/2.       % definition_commande(N, Def)
:- dynamic sortie_commandes/3.          % sortie_commandes(Index, N, Statut-Raisons)

preparer_mini_base(Dir) :-
    base_dir(B),
    tmp_file(fcr_mini, Dir), make_directory(Dir),
    directory_files(B, Fs),
    forall(( member(F, Fs), F \== '.', F \== '..', \+ exclu_mini(F) ),
           ( directory_file_path(B, F, De), directory_file_path(Dir, F, Vers), link_file(De, Vers, symbolic) )),
    directory_file_path(Dir, 'libelles_lus.pl', Lus),
    setup_call_cleanup(open(Lus, write, S, [encoding(utf8)]),
        ( format(S, ":- module(libelles_lus, [partie/7]).~n:- encoding(utf8).~n", []),
          forall(cas_commande(N, Cle, An, _),
                 ( fcr_arbre(Cle, An, L, Txt, Ph), format(S, "~q.~n", [partie(N, L, 1, propre, Txt, [], Ph)]) )) ),
        close(S)).
% le registre des défauts de la base est gardé (il ne désigne aucune notation fabriquée) ; les trois index sont écrits à neuf dans le dossier
exclu_mini(F) :-
    member(P, ['libelles_lus', 'definitions_index', 'requetes_index']), atom_concat(P, _, F), !.

lancer(Script, Args) :-
    dossier_des_tests(D), atomic_list_concat([D, '/../../', Script], Abs0), absolute_file_name(Abs0, Abs),
    process_create(path(swipl), [Abs|Args], [stdout(pipe(O)), stderr(pipe(E)), process(P), environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8'])]),
    read_string(O, _, So), read_string(E, _, Se), close(O), close(E), process_wait(P, St),
    (   St == exit(0) -> true ; format(user_error, "~w a echoue (~w) :~n~s~s~n", [Script, St, So, Se]), fail ).

lire_termes(F, Ts) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), boucle(S, Ts), close(S)).
boucle(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|R], boucle(S, R) ).

executer_commandes :-
    (   sortie_commandes(_, _, _) -> true
    ;   preparer_mini_base(Dir),
        setup_call_cleanup(true,
            ( lancer('outils/definitions/compiler_definitions.pl', [Dir]),
              directory_file_path(Dir, 'defauts_ressource.pl', Reg),
              ( exists_file(Reg) -> Opts = [Dir] ; Opts = [Dir, '--sans-registre'] ),
              lancer('outils/requetes/compiler_tout.pl', Opts),
              directory_file_path(Dir, 'definitions_index.pl', Fd), directory_file_path(Dir, 'requetes_index.pl', Fr),
              lire_termes(Fd, Td), lire_termes(Fr, Tr),
              forall(member(statut(N, _, St, Rs), Td), assertz(sortie_commandes(definitions, N, St-Rs))),
              forall(member(definition(N, _, Def), Td), assertz(definition_commande(N, Def))),
              forall(member(requete_compilee(N, _, _, _, _, St, Rs, _), Tr), assertz(sortie_commandes(requetes, N, St-Rs))) ),
            delete_directory_and_contents(Dir))
    ).

verifier_commande(Index, N, Perdus) :-
    executer_commandes,
    (   sortie_commandes(Index, N, St-Rs) -> true ; format(user_error, "~w : pas de ligne pour ~w~n", [Index, N]), fail ),
    findall(M, member(complement_non_represente(M), Rs), Mss),
    (   Perdus == [], St == compilee, Mss == [] -> true
    ;   Perdus \== [], St == partielle, Mss = [Mots], maplist(forme_atome, Mots, As), cas_commande(N, Cle, An, _),
        fcr_arbre(Cle, An, _, _, Ph), formes_attendues(Ph, Perdus, As) -> true
    ;   format(user_error, "~n  ~w_index ~w : attendu reste ~q, obtenu ~w ~q~n", [Index, N, Perdus, St, Rs]), fail
    ).

% D5, lecture (b) : la définition a son propre bilan. Chaque mot attendu est nommé, ou porté par un terme de la définition elle-même ; aucun autre mot n'est
% nommé ; une définition qui nomme un reste n'est pas `compilee` ; le témoin sans reste ne reçoit rien
verifier_definition(N, Perdus) :-
    executer_commandes, cas_commande(N, Cle, An, _), fcr_arbre(Cle, An, _, _, Ph),
    (   sortie_commandes(definitions, N, St-Rs) -> true ; format(user_error, "definitions_index : pas de ligne pour ~w~n", [N]), fail ),
    findall(M, member(complement_non_represente(M), Rs), Mss),
    ( definition_commande(N, Def) -> feuilles(Def, Portes) ; Portes = [] ),
    maplist(mot_attendu(Ph), Perdus, Ms), feuilles(Mss, Nommes),
    maplist([mot(_, F, _, _, _, _, _, _, _), G]>>downcase_atom(F, G), Ms, Formes),
    (   forme_valide(Ph, St, Rs),
        subset(Nommes, Formes),
        forall(member(Mm, Ms), ( est_nomme(Nommes, Mm) ; est_nomme(Portes, Mm) )),
        ( Perdus == [] -> St == compilee ; true ) -> true
    ;   format(user_error, "~n  definitions_index ~w : attendu reste ~q (ou porte par la definition ~q), obtenu ~w ~q~n", [N, Perdus, Portes, St, Rs]), fail
    ).

:- begin_tests(fcr_commandes, [condition(base_donnee)]).

test(compiler_tout, [forall(cas_commande(N, _, _, P))]) :- verifier_commande(requetes, N, P).
test(definitions_index_d5, [forall(cas_commande(N, _, _, P))]) :- verifier_definition(N, P).

:- end_tests(fcr_commandes).

% ================================================================================================================================
% L'index entier : I1, I5, I3
% ================================================================================================================================
:- dynamic avant/3, apres/3.       % avant(N, Langue, l(Type, Suff, Nec, Statut, Raisons, Famille)), indexés sur la notation

exiger_env(V, P) :-
    (   getenv(V, P), P \== '', exists_file(P) -> true
    ;   format(user_error, "test_fcr_spec : ~w absent ou sans fichier : le diff ne peut pas se prononcer et ECHOUE~n", [V]), fail ).

charger_index(Nom, V) :-
    Tete =.. [Nom, _, _, _],
    (   \+ \+ call(Tete) -> true
    ;   exiger_env(V, P),
        setup_call_cleanup(open(P, read, S, [encoding(utf8)]), lire_index(S, Nom), close(S)),
        aggregate_all(count, call(Tete), N), assertion(N > 0)
    ).
lire_index(S, Nom) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   ( T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa) -> F =.. [Nom, N, L, l(Ty, Su, Ne, St, Rs, Fa)], assertz(F) ; true ),
        lire_index(S, Nom)
    ).
index_avant_apres :- charger_index(avant, 'OEDIPAMAAS_INDEX_AVANT_FCR'), charger_index(apres, 'OEDIPAMAAS_INDEX_APRES_FCR').

ecart(cles, N-L) :- avant(N, L, _), \+ apres(N, L, _).
ecart(cles, N-L) :- apres(N, L, _), \+ avant(N, L, _).
ecart(Quoi, N-L) :-
    avant(N, L, l(Ty, Su, Ne, St, Rs, Fa)), apres(N, L, l(Ty1, Su1, Ne1, St1, Rs1, Fa1)),
    (   \+ ( Ty1 == Ty, Su1 =@= Su, Ne1 =@= Ne, Fa1 == Fa ) -> Quoi = requete
    ;   St1 \== St, \+ ( St == compilee, St1 == partielle ) -> Quoi = statut(St, St1)
    ;   exclude([R]>>(R = complement_non_represente(_)), Rs1, Rs1b), Rs1b \== Rs -> Quoi = raisons(Rs, Rs1)
    ;   St == compilee, St1 == partielle, \+ memberchk(complement_non_represente(_), Rs1),
        \+ memberchk(detecteur_en_echec(_), Rs1), \+ memberchk(detecteur_en_erreur(_, _), Rs1) -> Quoi = partielle_sans_raison
    ;   memberchk(complement_non_represente([]), Rs1) -> Quoi = raison_vide
    ;   memberchk(complement_non_represente(_), Rs1), memberchk(St1, [invalide, non_prise_en_charge]) -> Quoi = raison_sur(St1)
    ;   memberchk(complement_non_represente(_), Rs1), St1 == compilee -> Quoi = compilee_avec_reste
    ;   fail
    ).

:- begin_tests(fcr_index, [condition(index_donnes)]).

test(i1_i5_diff_de_l_index_entier) :-
    index_avant_apres,
    findall(Q-K, ecart(Q, K), Es),
    aggregate_all(count, ( avant(N, L, l(_, _, _, compilee, _, _)), apres(N, L, l(_, _, _, partielle, _, _)) ), Perdues),
    format(user_error, "test_fcr_spec index : ~d lignes passent de compilee a partielle~n", [Perdues]),
    (   Es == [] -> true
    ;   length(Es, NE), findall(E, limit(20, member(E, Es)), Ex), format(user_error, "  ~d ecarts interdits, exemples : ~q~n", [NE, Ex]), fail
    ).

% aucune ligne ne gagne compilee (I1)
test(i1_aucune_compilee_gagnee) :-
    index_avant_apres,
    findall(N-L, ( apres(N, L, l(_, _, _, compilee, _, _)), \+ avant(N, L, l(_, _, _, compilee, _, _)) ), Gs),
    assertion(Gs == []).

% le cas réel dans l'index : une ligne compilee avant ne l'est plus
test(cas_31A2523, [forall(member(L, [en, fr]))]) :-
    index_avant_apres,
    once(avant('31A2523', L, l(_, _, _, StA, _, _))), once(apres('31A2523', L, l(_, _, _, StP, Rs, _))),
    (   StA == compilee
    ->  assertion(StP == partielle), assertion(memberchk(complement_non_represente(_), Rs))
    ;   assertion(StP == StA)
    ).

% la forme de Mots sur toutes les lignes d'après qui portent la raison (v0.2)
test(forme_de_mots_de_l_index) :-
    index_avant_apres, charger_libelles,
    findall(N-L-Rs, ( apres(N, L, l(_, _, _, St, Rs, _)), memberchk(complement_non_represente(_), Rs),
                      requetes_iconclass:lecture_corrigee(N, L, Ph), \+ forme_valide(Ph, St, Rs) ), Ko),
    length(Ko, NK),
    (   NK =:= 0 -> true ; findall(E, limit(20, member(E, Ko)), Ex), format(user_error, "  ~d lignes a Mots mal forme, exemples : ~q~n", [NK, Ex]), fail ).

% v0.5 : sur l'index entier, aucune forme dont TOUTES les occurrences du libellé sont des marks de complétive (ou leurs membres fixed) n'est nommée
test(completive_jamais_nommee_de_l_index) :-
    index_avant_apres, charger_libelles,
    findall(N-L-F, ( apres(N, L, l(_, _, _, _, Rs, _)), member(complement_non_represente(Mots), Rs),
                     requetes_iconclass:lecture_corrigee(N, L, Ph), member(M, Mots), forme_atome(M, F), seulement_completive(Ph, F) ), Ko0),
    sort(Ko0, Ko), length(Ko, NK),
    (   NK =:= 0 -> true ; findall(E, limit(20, member(E, Ko)), Ex), format(user_error, "  ~d formes en mark de completive nommees, exemples : ~q~n", [NK, Ex]), fail ).

% I3 sur toutes les lignes compilee et partielle d'après, partie 1 du libellé (hors gabarit, individus, récits : hors v0.2)
test(i3_bilan_de_l_index) :-
    index_avant_apres, charger_libelles,
    findall((N-L)-R, ( apres(N, L, l(Ty, requete(_, F), _, St, Rs, _)), memberchk(St, [compilee, partielle]), memberchk(Ty, [scene, classe, genre]),
                       requetes_iconclass:lecture_corrigee(N, L, Ph),
                       findall(Mt, member(complement_non_represente(Mt), Rs), Mts), append(Mts, Mots),
                       residu(Ty, L, Ph, F, Mots, R), R \== [] ), Vs),
    length(Vs, NV),
    findall(Lg-N1, ( member(Lg, [en, fr]), aggregate_all(count, member((_-Lg)-_, Vs), N1) ), ParLangue),
    format(user_error, "test_fcr_spec index : ~d lignes compilee ou partielle avec un mot ni dispense, ni represente, ni nomme (~w)~n", [NV, ParLangue]),
    (   getenv('OEDIPAMAAS_FCR_RELEVE', Releve), Releve \== ''
    ->  setup_call_cleanup(open(Releve, write, O, [encoding(utf8)]), forall(member(V0, Vs), format(O, "~q.~n", [V0])), close(O))
    ;   true ),
    (   Vs == [] -> true ; findall(V, limit(25, member(V, Vs)), Ex), forall(member(V1, Ex), format(user_error, "  ~q~n", [V1])), fail ).

:- end_tests(fcr_index).

seulement_completive(Ph, F) :-
    findall(Ms-M, ( member(phrase(Ms), Ph), member(M, Ms), M = mot(_, G, _, _, _, _, _, _, _), G == F ), Occ), Occ \== [],
    forall(member(Ms1-M1, Occ), mark_de_completive(Ms1, M1)).
mark_de_completive(Ms, M) :-
    ( membre_d_unite(M, Ms, Tete) -> true ; Tete = M ),
    Tete = mot(_, _, _, _, _, H, D, _, _), fonction(D, mark), gouverneur(Ms, H, _, Dep), member(B, [ccomp, xcomp, csubj]), fonction(Dep, B), !.

charger_libelles :-
    charger,
    (   current_predicate(libelles_lus:analyseur_des_libelles/1) -> true
    ;   base_dir(B), directory_file_path(B, 'libelles_lus.pl', P), load_files(P, [])
    ),
    requetes_iconclass:controler_morphologie.

% ================================================================================================================================
% Les définitions : I1, I5, FCR-3 sur definitions_index.pl (D5)
% ================================================================================================================================
lire_definitions(V, Sts, Defs) :-
    exiger_env(V, P), lire_termes(P, Ts),
    findall((N-L)-(St-Rs), member(statut(N, L, St, Rs), Ts), Sts0), sort(Sts0, Sts),      % des lignes répétées à l'identique sont réunies ;
    findall((N-L)-D, member(definition(N, L, D), Ts), Defs0), sort(Defs0, Defs),          % deux valeurs pour une clé font échouer list_to_assoc/2
    assertion(Sts \== []).

% v0.8 (M5) : les raisons de FCR sur une définition sont aussi celles de l'examen impossible
raison_fcr_de_definition(complement_non_represente(_)).
raison_fcr_de_definition(detecteur_en_erreur(F, _)) :- F == fcr.
raison_fcr_de_definition(detecteur_en_echec(F)) :- F == fcr.
a_une_raison_fcr(Rs) :- member(R, Rs), raison_fcr_de_definition(R), !.

ecart_definition(St-Rs, St1-Rs1, Quoi) :-
    (   St1 \== St, \+ ( St == compilee, St1 == partielle ) -> Quoi = statut(St, St1)
    ;   exclude(raison_fcr_de_definition, Rs1, Rs1b), Rs1b \== Rs -> Quoi = raisons(Rs, Rs1)
    ;   St \== St1, \+ a_une_raison_fcr(Rs1) -> Quoi = partielle_sans_raison
    ;   St1 == compilee, a_une_raison_fcr(Rs1) -> Quoi = compilee_avec_reste
    ;   memberchk(St1, [invalide, non_prise_en_charge]), a_une_raison_fcr(Rs1) -> Quoi = raison_sur(St1)
    ).

:- begin_tests(fcr_index_definitions, [condition(definitions_donnees)]).

test(i1_i5_diff_des_definitions) :-
    lire_definitions('OEDIPAMAAS_DEFINITIONS_AVANT_FCR', S0, D0), lire_definitions('OEDIPAMAAS_DEFINITIONS_APRES_FCR', S1, D1),
    assertion(D0 =@= D1),
    pairs_keys(S0, K0), pairs_keys(S1, K1), assertion(K0 == K1),
    list_to_assoc(S0, A0),
    findall(K-Q, ( member(K-V1, S1), get_assoc(K, A0, V0), ecart_definition(V0, V1, Q) ), Es),
    length(Es, NE),
    (   NE =:= 0 -> true ; findall(E, limit(20, member(E, Es)), Ex), format(user_error, "  ~d ecarts interdits, exemples : ~q~n", [NE, Ex]), fail ).

:- end_tests(fcr_index_definitions).
