/*  TESTS DE SPÉCIFICATION de FCR : un mot du libellé non représenté interdit le statut `compilee`.

    SPÉCIFICATION. SPEC_COMPLEMENT_NON_REPRESENTE.md v0.3 (30/12), SHA-256 c49940f3c42117e81eb33ee65586f7e69b5cf874cd7d1d20ddcb2fddd3f9c294
    (/home/user/donnees/etudes/fidelite_complements_3012/), citée « FCR-n », « In », « Dn », « Principe », « v0.2 » ou « v0.3 » (la version la plus
    récente prévaut). Le diagnostic (diagnostic/DIAGNOSTIC.md) a servi à choisir des libellés ; aucun de ses verdicts n'est un attendu : chaque mot attendu
    est établi ici d'après la spécification, sur l'arbre et sur la suffisante (que FCR ne change pas, FCR-3). Le code testé n'a servi qu'à lire des
    interfaces (formes de partie/7, mot/9, compilation/8, fichiers d'index, frequence/2 que D1 désigne) et à vérifier que les montages sont lus : quand un
    attendu dépend de ce que porte la suffisante (v0.3 : « représenté = porté par un atome »), la précondition est vérifiée sur compiler/3, sans FCR.

    ATTENDUS. Un mot est DISPENSÉ par sa fonction seulement (liste fermée) : article (DET portant PronType=Art, v0.3 ; le trait Definite seul ne suffit
    pas), ponctuation, cc, aux, cop, mark d'une complétive, expl, relatif, adposition `case` dont la relation est couverte ; dispenses de l'adaptateur,
    positionnelles (métalangage en tête de libellé, « e.g. », contexte avant « : ») ; advmod de fréquence déclaré (D1). Tout autre mot est représenté par un
    atome de la suffisante, ou nommé dans complement_non_represente(Mots) (I3, qui prévaut sur D3), même s'il est déjà nommé par une autre raison (v0.3) ;
    la ligne est alors `partielle` (FCR-2), et une ligne déjà `partielle` reçoit aussi la raison ; jamais une ligne `non_prise_en_charge` ou `invalide`
    (v0.3). Une unité `fixed`/`flat` est représentée si sa tête l'est ; une locution prépositive (tête en `case`) n'est couverte que si la relation qu'elle
    introduit l'est ; les membres d'une unité non représentée sont tous nommés (v0.3). Un titre cité n'est dispensé par aucune fonction (v0.3).

    FORME DE Mots (v0.2). La liste des formes du texte, dans l'ordre ; les tests exigent la liste EXACTE quand le montage la détermine entièrement, et une
    seule raison de ce nom par ligne. Une forme est acceptée en atome ou en chaîne (type non fixé).

    CE QUE LE FICHIER NE DÉCIDE PAS (spécification muette ou à préciser ; aucun attendu) : mark sous `acl` (complétive du nom, ou non ? l'oracle I3 le
    dispense) ; membres d'une unité dont la tête est dispensée (cc…) et non représentée (l'oracle I3 les dispense avec elle) ; membre `flat`/`fixed` d'une
    tête représentée qu'une autre raison (non_couvert) nomme (« représentée par sa tête » contre « figure aussi dans Mots ») ; référence entre parenthèses
    FERMÉES ; parties R > 1, individus, récits (hors v0.2).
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
      fcr_invariants       I1, I3, I4, I5, D2 sur les montages
      fcr_cas_reel         31A2523, lectures des deux analyseurs
      fcr_generateur       arbres composés, graine fixée et graine variable
      fcr_commandes        compiler_tout.pl et compiler_definitions.pl sur une base réduite aux montages (FCR-1, D5)
      fcr_index            diff de l'index entier (I1, I5), forme de Mots et bilan (I3) sur deux index donnés par l'environnement
      fcr_index_definitions  diff des définitions (I1, I5, FCR-3, D5) sur deux definitions_index.pl donnés par l'environnement

    ENVIRONNEMENT
      OEDIPAMAAS_BASE                  base compilée (iconclass.qlf, wordnet.qlf, ressources.qlf, defauts_ressource.pl…). Absente : tous les groupes sont SAUTÉS,
                                       avec un message ; donnée et incomplète : les tests ÉCHOUENT.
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
    ;   format(user_error, "test_fcr_spec : tous les groupes SAUTES : OEDIPAMAAS_BASE absente (environnement sans base)~n", [])
    ),
    (   index_donnes -> true
    ;   format(user_error, "test_fcr_spec : groupe fcr_index SAUTE : OEDIPAMAAS_INDEX_AVANT_FCR et OEDIPAMAAS_INDEX_APRES_FCR absents (I1 sur l'index entier non mesure)~n", [])
    ).

charger :-
    (   base_chargee -> true
    ;   base_dir(B),
        oedipamaas:charger_base(B),
        directory_file_path(B, 'ressources.qlf', R), load_files(R, []),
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
        forall(member(M, Ms), ( est_nomme(Fs, M) -> St == partielle ; porte_par_un_atome(M, As) )) -> true
    ;   format(user_error, "~n  libelle ~w : ~w ni nommes ni representes ; statut ~w, raisons ~q, atomes ~q~n", [Lib, Mots, St, Rs, As]), fail
    ).
porte_par_un_atome(M, As) :- represente(M, As).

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
% jamais non plus sur une ligne `invalide` ou `non_prise_en_charge`
% (v0.3), et une expression `fixed` nommée l'est en entier (`flat` : la tête nommée entraîne ses membres)
forme_valide(Ph, St, Rs) :-
    findall(M, member(complement_non_represente(M), Rs), Mss),
    (   Mss == [] -> true
    ;   Mss = [Mots], is_list(Mots), Mots \== [], St == partielle,
        maplist(forme_atome, Mots, As),
        findall(F, ( mot_de(Ph, mot(_, F, _, _, _, _, _, _, _)) ), Texte),
        sous_suite(As, Texte),
        fixed_entieres(Ph, As),
        flat_entieres(Ph, As)
    ).
sous_suite([], _).
sous_suite([X|Xs], [Y|Ys]) :- ( X == Y -> sous_suite(Xs, Ys) ; sous_suite([X|Xs], Ys) ).
% jugé seulement quand les deux formes sont uniques dans la phrase (sinon la liste ne dit pas laquelle est nommée)
fixed_entieres(Ph, As) :-
    forall(( member(phrase(Ms), Ph), member(mot(_, F, _, _, _, H, fixed, _, _), Ms), member(mot(H, Fh, _, _, _, _, _, _, _), Ms),
             unique_forme(Ms, F), unique_forme(Ms, Fh) ),
           ( memberchk(F, As) -> memberchk(Fh, As) ; \+ memberchk(Fh, As) )).
% v0.3 : les membres d'une unité non représentée sont tous nommés ; une tête nommée ne laisse aucun membre `flat` hors de Mots
flat_entieres(Ph, As) :-
    forall(( member(phrase(Ms), Ph), member(mot(_, F, _, _, _, H, D, _, _), Ms), memberchk(D, [flat, 'flat:name', 'flat:foreign']),
             member(mot(H, Fh, _, _, _, _, _, _, _), Ms), unique_forme(Ms, F), unique_forme(Ms, Fh), memberchk(Fh, As) ),
           memberchk(F, As)).
unique_forme(Ms, F) :- findall(x, member(mot(_, F, _, _, _, _, _, _, _), Ms), [_]).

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

% mark d'une complétive (ccomp, xcomp, csubj). Ces montages restent partiels pour d'autres causes : on vérifie que le mark n'est pas un reste
test(mark_completive, [forall(member(Cle-L-Ws-M,
        [ csubj-fr-[w(que, que, 'SCONJ', [], 4, mark), w(le, le, 'DET', ['PronType'='Art'], 3, det), w(roi, roi, 'NOUN', [], 4, nsubj),
                    w(dort, dormir, 'VERB', ['VerbForm'='Fin'], 6, csubj), w(est, 'être', 'AUX', [], 6, cop), w('étrange', 'étrange', 'ADJ', [], 0, root)]-que,
          ccomp-en-[w(man, man, 'NOUN', [], 0, root), w(knowing, know, 'VERB', ['VerbForm'='Ger'], 1, acl), w(that, that, 'SCONJ', [], 5, mark),
                    w(dogs, dog, 'NOUN', [], 5, nsubj), w(sleep, sleep, 'VERB', [], 2, ccomp)]-that,
          xcomp-en-[w(man, man, 'NOUN', [], 0, root), w(wanting, want, 'VERB', ['VerbForm'='Ger'], 1, acl), w(to, to, 'PART', [], 4, mark),
                    w(sleep, sleep, 'VERB', ['VerbForm'='Inf'], 2, xcomp)]-to ]))]) :-
    atom_concat(mark_, Cle, K), compiler_mots(K, L, Ws, Ph, C), verifier_non_nommes(Cle, Ph, C, [M]).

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

% « à » (« to ») suivi d'un infinitif : nommé sauf mark d'une complétive
test(a_infinitif_positif, [forall(member(Cle-M, [a_advcl-'à', to_advcl-to]))]) :- nomme_v02(Cle, [M], []).
test(a_infinitif_negatif_completive) :- compiler_v02(a_xcomp, Ph, C), verifier_non_nommes(a_xcomp, Ph, C, ['à']).
test(a_infinitif_limite_deux_marks) :- nomme_v02(de_xcomp_a_advcl, ['à'], [de]).

% mark d'une circonstancielle
test(mark_circonstancielle_positif, [forall(member(Cle-M, [while_advcl-while, quand_advcl-quand]))]) :- nomme_v02(Cle, [M], []).
test(mark_circonstancielle_limite_et_negatif) :- nomme_v02(that_while, [while], [that]).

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
% L'oracle est LARGE pour la représentation (radical, préfixe de 4 lettres, variable du mot, adposition « case » d'un complément lié, génitif compris : v0.3).
% Les dispenses sont la liste fermée de la spécification (v0.2 et v0.3), avec deux largesses sur des points qu'elle ne tranche pas : le mark sous `acl`, et le
% pronom interrogatif d'une relative (« relatif » par la fonction). Les membres d'une unité fixed/flat (et goeswith, mot coupé) suivent leur tête (v0.3) :
% tête non représentée, ils doivent être nommés même si un atome les porte. Un mot « nommé » l'est par complement_non_represente seulement. Un `compound`
% est jugé pour lui-même. Ce qu'il signale est un manque.

residu(L, Ms, F, Nommes, Residu) :-
    atomes_de(F, As), dispenses_positionnelles(Ms, Pos),
    findall(I-W-U-D, ( member(M, Ms), M = mot(I, W, _, U, _, _, D, _, _),
                       \+ dispense_fonction(L, M, Ms), \+ memberchk(I, Pos),
                       \+ est_nomme(Nommes, M), \+ couvert(L, M, Ms, As) ), Residu).
membre_d_unite(mot(_, _, _, _, _, H, D, _, _), Ms, Tete) :-
    memberchk(D, [fixed, flat, 'flat:name', 'flat:foreign', goeswith]),
    Tete = mot(H, _, _, _, _, _, _, _, _), memberchk(Tete, Ms).
couvert(L, M, Ms, As) :-
    (   membre_d_unite(M, Ms, Tete) -> ( dispense_fonction(L, Tete, Ms) -> true ; couvert(L, Tete, Ms, As) )
    ;   represente(M, As)
    ).

dispense_fonction(L, mot(_, F, _, U, T, H, D, _, _), Ms) :-
    (   U == 'PUNCT' ; D == punct
    ;   D == cc ; atom_concat('cc:', _, D) ; D == cop ; D == aux ; atom_concat('aux:', _, D) ; D == expl ; atom_concat('expl:', _, D)
    ;   D == mark, member(mot(H, _, _, _, _, _, Dh, _, _), Ms), memberchk(Dh, [ccomp, xcomp, csubj, 'csubj:pass', 'csubj:outer', acl])
    ;   U == 'DET', \+ memberchk('Poss'='Yes', T), memberchk('PronType'='Art', T)
    ;   memberchk('PronType'='Rel', T)
    ;   memberchk('PronType'='Int', T), member(mot(H, _, _, _, _, _, 'acl:relcl', _, _), Ms)
    ;   D == advmod, necessaire_separee:frequence(L, Fs), downcase_atom(F, W), memberchk(W, Fs)
    ), !.

% les dispenses de l'adaptateur, positionnelles : contexte avant « : », exemple « e.g. » (ou « p. ex. »), métalangage en tête de libellé (D4)
dispenses_positionnelles(Ms, Ids) :-
    findall(I, ( avant_deux_points(Ms, I) ; dans_un_exemple(Ms, I) ; metalangage_de_tete(Ms, I) ), Ids0),
    sort(Ids0, Ids).
avant_deux_points(Ms, I) :-
    findall(K, member(mot(K, ':', _, _, _, _, _, _, _), Ms), Ks), Ks \== [], max_list(Ks, Max), member(mot(I, _, _, _, _, _, _, _, _), Ms), I =< Max.
dans_un_exemple(Ms, I) :-
    append(_, [M|Suite], Ms), debut_d_exemple([M|Suite]),
    coupe_au_separateur([M|Suite], Seg), member(mot(I, _, _, _, _, _, _, _, _), Seg).
debut_d_exemple([mot(_, E, _, _, _, _, _, _, _)|Suite]) :-
    downcase_atom(E, W),
    (   memberchk(W, ['e.g.', 'e.g', eg, 'p.ex.']) -> true
    ;   ( W == e, X0 = g ; W == p, X0 = ex ), Suite = [mot(_, '.', _, _, _, _, _, _, _), mot(_, X, _, _, _, _, _, _, _)|_], downcase_atom(X, X0)
    ).
coupe_au_separateur([], []).
coupe_au_separateur([mot(_, F, _, _, _, _, _, _, _)|_], []) :- memberchk(F, [';', ':']), !.
coupe_au_separateur([M|Ms], [M|Seg]) :- coupe_au_separateur(Ms, Seg).
metalangage_de_tete(Ms, I) :-
    append(Avant, [mot(I, F, _, _, _, _, _, _, _)|_], Ms), downcase_atom(F, W), memberchk(W, [aspect, aspects, specific, other, others, autre, autres]),
    forall(member(mot(_, _, _, U, _, _, _, _, _), Avant), memberchk(U, ['DET', 'PUNCT'])), !.

% les arguments atomiques et les variables des atomes (et les termes et/ou/non)
atomes_de(F, As) :- findall(A, atome(F, A), As).
atome(F, A) :- compound(F), F =.. [Op, Arg], memberchk(Op, [et, ou]), is_list(Arg), !, member(X, Arg), atome(X, A).
atome(non(F), A) :- !, atome(F, A).
atome(F, F).

% v0.3 : porté par un atome de la suffisante. Le libellé d'une relation ne couvre ni une adposition, ni un « de » det, ni un « à » advmod lus ailleurs
% (« couverture réservée à case ») ; une adposition `case` est couverte par la relation de SON complément (le génitif compris : relation(_, '\'', _))
represente(M, As) :-
    M = mot(I, F, Lm, _, _, H, D, _, _),
    (   member(A, As), sub_term(V, A), atom(V), variable_du_mot(V, I)
    ;   member(A, As), \+ ( A = relation(_, _, _), memberchk(D, [case, det, advmod, mark]) ), arg(_, A, X), valeur_porte(X, F, Lm)
    ;   member(A, As), A = nom(_, Ks), member(K, Ks), valeur_porte(K, F, Lm)
    ;   member(A, As), A = nombre(_, K), ( atom_number(F, K) ; atom_number(Lm, K) )
    ;   D == case, member(A, As), lie(A, H)
    ), !.
variable_du_mot(V, I) :- atom(V), atomic_list_concat([P, _, K], '_', V), memberchk(P, [e, v]), atom_number(K, I).
lie(A, H) :- ( A = relation(v(X), _, v(Y)) ; A = role(v(X), _, v(Y)) ; A = meme(v(X), v(Y)) ), ( variable_du_mot(X, H) ; variable_du_mot(Y, H) ).
valeur_porte(X, F, Lm) :-
    atom(X), mots_de(X, Ts), member(W0, [F, Lm]), mots_de(W0, Ws), member(W, Ws), member(T, Ts), proche(W, T), !.
mots_de(A, Ws) :- downcase_atom(A, B), split_string(B, " -'’_", " -'’_", Ps), exclude(==(""), Ps, Ps1), maplist([S, X]>>(sansacc(S, X)), Ps1, Ws).
sansacc(S, X) :- atom_string(A, S), ( raisonnement:normaliser_nom(A, U) -> downcase_atom(U, X) ; X = A ).
proche(W, W) :- !.
proche(W, T) :- atom_length(W, L1), atom_length(T, L2), L1 >= 4, L2 >= 4, ( sub_atom(W, 0, 4, _, P), sub_atom(T, 0, 4, _, P) ; sub_atom(T, _, _, 0, W) ; sub_atom(T, 0, _, _, W) ), !.

% ================================================================================================================================
% Invariants sur les montages
% ================================================================================================================================
montages_tous(Cle-An) :- fcr_arbre(Cle, An, _, _, _).

:- begin_tests(fcr_invariants, [condition(base_donnee)]).

% I3 : toute ligne compilee ou partielle a un bilan complet (la raison s'ajoute aussi aux lignes déjà partielles, v0.2)
test(i3_bilan, [forall(montages_tous(Cle-An))]) :-
    compiler_arbre(Cle, An, C),
    montage(Cle, An, _, L, Txt, [phrase(Ms)]), !,
    (   statut(C, St), memberchk(St, [compilee, partielle]), suffisante(C, F)
    ->  mots_fcr(C, Nommes), residu(L, Ms, F, Nommes, R),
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
voca(fr, v(homme, [souvent, parfois, habituellement], ['très', encore, aussi], [vieux], [chien-chien, maison-maison, arbre-arbre], [avec, 'près'], [lui, elle], un,
           [son, sa], [tous], [])).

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
    append([B0, Det, B1, B2, B3, B4, [tete], B5, B6, B7, B11, B12, B8, B9, B10], Blocs).
det_non_article(en, some).
det_non_article(fr, de).

% construire les w/6 ; les têtes renvoient au rang de la tête nominale
construire(L, Blocs, Ws, Perdus) :-
    voca(L, V), arg(1, V, Tete), arg(8, V, Art),
    largeurs(Blocs, Larg), rang_de_la_tete(Blocs, Larg, 1, RT),
    construire_(Blocs, Tete, Art, RT, 1, Ws, Perdus).
largeurs([], []).
largeurs([B|Bs], [W|Ws]) :- largeur(B, W), largeurs(Bs, Ws).
largeur(B, W) :- ( B = pp_det(_, _, _) -> W = 3 ; B = locution(nom(_)) -> W = 4 ; B = locution(pron(_)) -> W = 3 ; B = pp_nom(_, _) -> W = 3 ; B = pp_recip(_) -> W = 3 ; B = ref -> W = 2 ; B = pp_pron(_, _) -> W = 2 ; B = etc -> W = 2 ; W = 1 ).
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

% I3 sur toutes les lignes compilee et partielle d'après, partie 1 du libellé (hors gabarit, individus, récits : hors v0.2)
test(i3_bilan_de_l_index) :-
    index_avant_apres, charger_libelles,
    findall((N-L)-R, ( apres(N, L, l(Ty, requete(_, F), _, St, Rs, _)), memberchk(St, [compilee, partielle]), memberchk(Ty, [scene, classe, genre]),
                       requetes_iconclass:lecture_corrigee(N, L, Ph), findall(M, ( member(phrase(Ms0), Ph), member(M, Ms0) ), Ms),
                       findall(Mt, member(complement_non_represente(Mt), Rs), Mts), feuilles(Mts, Nommes),
                       residu(L, Ms, F, Nommes, R), R \== [] ), Vs),
    length(Vs, NV),
    findall(Lg-N1, ( member(Lg, [en, fr]), aggregate_all(count, member((_-Lg)-_, Vs), N1) ), ParLangue),
    format(user_error, "test_fcr_spec index : ~d lignes compilee ou partielle avec un mot ni dispense, ni represente, ni nomme (~w)~n", [NV, ParLangue]),
    (   getenv('OEDIPAMAAS_FCR_RELEVE', Releve), Releve \== ''
    ->  setup_call_cleanup(open(Releve, write, O, [encoding(utf8)]), forall(member(V0, Vs), format(O, "~q.~n", [V0])), close(O))
    ;   true ),
    (   Vs == [] -> true ; findall(V, limit(25, member(V, Vs)), Ex), forall(member(V1, Ex), format(user_error, "  ~q~n", [V1])), fail ).

:- end_tests(fcr_index).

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

ecart_definition(St-Rs, St1-Rs1, Quoi) :-
    (   St1 \== St, \+ ( St == compilee, St1 == partielle ) -> Quoi = statut(St, St1)
    ;   exclude([R]>>(R = complement_non_represente(_)), Rs1, Rs1b), Rs1b \== Rs -> Quoi = raisons(Rs, Rs1)
    ;   St \== St1, \+ memberchk(complement_non_represente(_), Rs1) -> Quoi = partielle_sans_raison
    ;   St1 == compilee, memberchk(complement_non_represente(_), Rs1) -> Quoi = compilee_avec_reste
    ;   memberchk(St1, [invalide, non_prise_en_charge]), memberchk(complement_non_represente(_), Rs1) -> Quoi = raison_sur(St1)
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
