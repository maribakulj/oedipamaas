/*  L'attribution des omissions du moteur (Q6) : pour une liste de couples (texte, notation) jugés justes que le moteur
    n'émet pas, l'étape qui les cause (docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md, § 0, § 2.7 et § 4.7).

    Outil de mesure, déterministe, en lecture seule du moteur : aucun fichier du moteur n'est modifié ; il n'appelle que des
    prédicats d'interrogation (les requêtes compilées, K, le noyau, le codage d'une notation visée). Aucune étape n'est
    répartie « au jugé » : ce que les données ne permettent pas de décider est « non_attribue », avec son motif.

    ====================================================================================================================
    L'ORDRE DES ÉTAPES (normatif, § 4.7) : la PREMIÈRE étape qui cause l'omission.
        1. compilation   2. K   3. lecteur   4. noyau   5. selection   ;   sinon  non_attribue
    AVANT la compilation, une CATÉGORIE qui n'est pas une étape :
        hors_univers   la notation contient « + » ou « ( » : elle n'est pas dans U-tout (§ 2.7 : l'univers de Q6 est U-tout ;
                       FORMAT_SORTIE.md restreint toute sortie à U-tout). Ce n'est pas une omission de compilation : le moteur
                       n'a pas à la produire, et la compter en « compilation » gonflerait cette étape. Elle est rangée à part,
                       sans autre diagnostic (le caractère en cause, « + » ou « ( », est dit), AVANT toute interrogation de la base
                       (même si un couple de cette notation est émis par le moteur). Les comptes la montrent à part
                       (repartition, SORTIE.resume.json).
    ====================================================================================================================

    LES DÉFINITIONS OPÉRATOIRES (chacune avec le prédicat du moteur qu'elle interroge)

    0. Un couple émis. Le couple (langue, fiche, type_de_texte, notation) figure dans couples.jsonl du moteur (les codes
       « conclus » : statut conditionnel ou etabli, § 4.3 de la campagne c5). Alors les étapes 1 à 4 ont produit le code :
       l'omission, s'il y en a une, est celle de la VUE mesurée (étape 5). Si la vue le contient, ce n'est pas une
       omission : « non_attribue » (entrée incohérente). Ce choix est signalé au diagnostic par le statut de compilation :
       un code conclu malgré une requête « partielle » (le noyau le rend « conditionnel » même si la compilation n'est
       que partielle : codage:statut/10) n'est pas une omission de compilation.

    1. compilation. Interroge requetes_index:requete_compilee(N, Langue, Type, Suffisante, Necessaire, Statut, Raisons,
       Famille) (la base du moteur, chargée par oedipamaas:charger_base/1).
         - aucun fait pour N, dans aucune langue : N est hors U-K (§ 2.7) ;
         - un fait dans une autre langue seulement : la requête n'existe pas dans la langue du texte (les requêtes
           sont compilées par langue : codage:codes/6 les cherche pour la langue du texte) ;
         - Statut dans {partielle, non_prise_en_charge, invalide} (compilation:statut/5) : requête partielle ou refusée ;
         - Suffisante == aucune : le noyau n'a rien à établir (statut sans_suffisante au mieux).
       Décidable sans le texte.

    2. K. La requête existe et est « compilee ». Soit la forme normale disjonctive de la suffisante (la même que celle
       de l'index de codage : codage:cas_dnf/2) ; une CLAUSE est une conjonction d'atomes. Les atomes lexicaux d'une
       clause sont type/2 et genre/1 (nom, catégorie n), propriete/2 (a), evenement/2 (v), relation/3 (r). Un atome
       lexical est APPUYÉ par un mot du texte quand un sens du mot, K:sens(L, Cat, Mot, S)
       (satisfaction:noeuds_de_type/5 : Sens(L, Cat, Mot), ou le repli mot(L, Mot) de D20), atteint par K:sous/2 (zéro
       pas ou plus) un nœud de Noeuds(L, Cat, T), T étant le type de l'atome (NOYAU 0.4, § 3.1 : c'est le chemin que
       cherche le noyau). Les mots du texte sont les formes et les lemmes de l'analyseur du moteur (udpipe:analyser_lot/3),
       et leurs suites de deux et trois mots (les composés). Une clause est « appuyée par K » quand chacun de ses atomes
       lexicaux est appuyé. L'omission est de l'étape K quand AUCUNE clause n'est appuyée par K : K n'a pas l'appui
       lexical que le texte demanderait. Les noms propres (nom/2), les rôles, les contraintes ne sont pas des concepts
       de K : ils ne décident pas cette étape. Décidable avec le texte analysé, sans le lecteur.
       Ce critère est plus exigeant que « aucun mot n'appuie aucun concept requis » (une conjonction demande tous ses
       atomes) ; il le contient : si aucun mot n'appuie aucun concept, aucune clause lexicale n'est appuyée.

    3. lecteur. Au moins une clause est appuyée par K (les mots y sont), mais la représentation du texte (le graphe
       d'assertions de interpretation:interpreter/6, normalisé comme dans codage:coder/5) ne porte pas, dans AUCUNE
       clause appuyée, tout ce que la clause demande. « Porter » se décide par le NOYAU lui-même sur des sous-requêtes
       de la clause (satisfaction:satisfaire/5, sur le même graphe et le même K), jamais par une règle refaite :
         - une unité par atome lexical et par nom/2 : la sous-requête de l'atome seul ;
         - une unité par role/3, relation/3 : l'atome et les atomes lexicaux de ses deux extrémités ;
         - une unité par nombre/2 : l'atome et les atomes lexicaux de son référent.
       Les contraintes meme/2 et distincts/2 n'ont pas d'unité (elles sont l'affaire du noyau). Une unité est PORTÉE
       quand le statut de la sous-requête n'est pas « inconnue » (etablie, etablie_sous_hypotheses, contradictoire,
       non_certifiee, ecartee : un appui positif existe quelque part) ; NON PORTÉE quand il est « inconnue » avec un
       calcul complet ; un statut « incomplet », ou « inconnue » d'un calcul incomplet, ne se décide pas : non_attribue. La clause est portée quand toutes ses unités le sont.
       Décidable avec le lecteur rejoué.

    4. noyau. Une clause appuyée par K est portée par la représentation, mais le codage d'une notation visée ne conclut
       pas : la notation est absente des codes de codage:coder/5, ou son statut n'est pas « conclu » (conditionnel
       et etabli sont les statuts conclus ; sans_suffisante, suffisante_ecartee, contradictoire, non_certifie,
       incomplet, et aussi etablissable et candidat sont « non conclus » : § 4.7). Le statut vient, dans cet ordre, de
       codage_preuves.jsonl du moteur (la fiche de la notation visée de la fiche : champ v.statut ; ou le champ
       autres des codes etablissable/candidat du texte), puis du codage rejoué par codage:coder/5 (même appel que
       outils/vertical/coder.pl et visee/5 de rejeu_phase_b.pl, adaptation A3 : le statut, annexe(Complet,
       Necessaire), la nécessaire dite par necessaire_dite/3). Le rejeu est toujours fait quand l'étape lecteur est
       atteinte (il fournit le graphe) ; s'il conclut (conditionnel, etabli) alors que la sortie du moteur ne contient pas
       le couple, le rejeu diverge de la sortie : non_attribue, motif « rejeu_conclut », jamais une étape.

    5. selection. (a) le couple est dans couples.jsonl (conclu) mais la vue mesurée ne le contient pas (vues : tout,
       c = classe d'usage appui_lexical_direct, exploitable, etablie = statut etabli, rang = fichier de la vue :
       --vue-fichier rang=... ; sans fichier, la vue « rang » ne se calcule pas : non_attribue) ; (b) le texte est
       interrompu par le délai (textes_exclus.json, statut interrompu) : les étapes lecteur et noyau ne s'y décident pas
       (le moteur n'a rien rendu) ; l'omission est rangée en sélection (délai) APRÈS les étapes compilation et K, qui se
       décident sans lui. Un texte en erreur (statut erreur) est non_attribue.

    non_attribue. Tout ce que ce qui précède ne décide pas : texte introuvable, rejeu en erreur ou interrompu, sous-
    requête incomplète, forme normale disjonctive trop grande, vue sans fichier, rejeu qui diverge de la sortie, statut
    inattendu. Chaque cas porte son motif ; aucun repli silencieux (toute exception est rapportée dans le motif).
    LES EXCEPTIONS SONT COMPTÉES : une exception d'une omission la range en « non_attribue » (motif « exception(...) »), mais le
    lancement les compte (SORTIE.resume.json : exceptions, motifs_d_exception par préfixe) ; si TOUTES les omissions du lancement
    (hors_univers exclues, car elles ne sont pas interrogées) ou PLUS DE LA MOITIÉ sont des exceptions, la commande écrit ses
    sorties puis sort avec un code non nul (1) et un message (panne systémique : analyseur absent, prédicat renommé du moteur…).

    LE MOTEUR EST CELUI QUE L'OUTIL CHARGE. La racine du moteur (oedipamaas/socle) est, dans l'ordre : la variable
    d'environnement OEDIPAMAAS_RACINE_MOTEUR, sinon le dépôt qui contient cet outil. La base (requetes_index,
    ressources, iconclass, wordnet) et K se donnent en ligne de commande (docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md).
    L'analyseur est celui du moteur (UDPipe 1 : variables OEDIPAMAAS_UDPIPE et OEDIPAMAAS_MODELES, ou --udpipe, --modeles).

    LA LIGNE DE COMMANDE
        swipl outils/comparaisons/attribuer_omissions.pl -- \
              --entree OMISSIONS.jsonl --sortie ATTRIBUTION.jsonl --base BASE --k DOSSIER_K --textes textes_c5.json \
              --couples couples.jsonl --codage-preuves codage_preuves.jsonl [--alternatives alternatives.jsonl] \
              --textes-exclus textes_exclus.json [--vue-fichier NOM=CHEMIN.jsonl ...] [--delai 300] [--ecraser]
      OMISSIONS.jsonl : une ligne {langue, fiche, type_de_texte, notation, vue} par omission à ranger.
      ATTRIBUTION.jsonl : la même ligne, avec etape (compilation | K | lecteur | noyau | selection | non_attribue), motif
        et diagnostic (requete_trouvee, statut_compilation, raisons, appuis_lexicaux, unites, statut_codage_vise, ...).
        L'ordre de l'entrée est gardé. Aucune date, aucune durée : deux exécutions donnent la même sortie.
      SORTIE.resume.json (à côté de la sortie : le nom sans son extension, plus .resume.json) : le nombre d'omissions, la répartition par
        étape (dont hors_univers et non_attribue), le nombre d'exceptions et leurs motifs par préfixe.
*/
:- module(attribuer_omissions,
          [ attribuer/3,                  % +Contexte, +Ligne, -Resultat
            attribuer_liste/3,            % +Contexte, +Lignes, -Resultats (l'ordre de l'entrée)
            contexte/3,                   % +K, +Options, -Contexte
            etapes/1,                     % -Etapes (dans l'ordre normatif)
            categories/1,                 % -Categories : hors_univers, les étapes, non_attribue
            hors_univers/2,               % +Notation, -Caractere : la notation contient « + » ou « ( »
            comptes_d_attribution/2,      % +Resultats, -Comptes (dict : repartition, exceptions, ...)
            verifier_exceptions/1,        % +Comptes : erreur si toutes les omissions interrogées (ou plus de la moitié) sont des exceptions
            charger_couples/1, charger_codage_preuves/1, charger_exclus/1, charger_alternatives/1,
            charger_textes/1, charger_vue/2, lire_lignes/2, effacer_sorties/0,
            asserter_couple/6, asserter_texte/4,
            main/0
          ]).
:- encoding(utf8).

:- prolog_load_context(directory, Dir),
   (   getenv('OEDIPAMAAS_RACINE_MOTEUR', Racine) -> true
   ;   atom_concat(Dir, '/../..', Racine)
   ),
   atom_concat(Racine, '/oedipamaas/socle', Socle),
   asserta(user:file_search_path(socle, Socle)),
   atom_concat(Racine, '/outils/noyau', Noyau),
   asserta(user:file_search_path(noyau_outils, Noyau)).

:- use_module(socle(oedipamaas)).
:- use_module(socle(satisfaction), []).
:- use_module(socle(codage), []).
:- use_module(socle(udpipe), []).
:- use_module(socle(interpretation), []).
:- use_module(socle(normalisation), []).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(ordsets)).
:- use_module(library(error)).
:- use_module(library(json)).
:- use_module(library(time)).
:- use_module(library(solution_sequences)).
:- use_module(library(readutil)).

etapes([compilation, 'K', lecteur, noyau, selection]).
% les valeurs du champ etape : la catégorie hors_univers (avant la compilation), les cinq étapes, non_attribue
categories([hors_univers, compilation, 'K', lecteur, noyau, selection, non_attribue]).

% une notation hors U-tout : « + » (clés) ou « ( » (textes libres) ; Caractere dit lequel (« + » d'abord)
hors_univers(N, Car) :-
    must_be(atom, N),
    (   sub_atom(N, _, _, _, '+') -> Car = '+'
    ;   sub_atom(N, _, _, _, '(') -> Car = '('
    ).

% les statuts du codage qui sont des conclusions (c5, § 4.3 : « couples conclus »), et les vues connues
statut_conclu(conditionnel).
statut_conclu(etabli).
vue_connue(tout). vue_connue(c). vue_connue(rang). vue_connue(exploitable). vue_connue(etablie).

% la forme normale disjonctive d'une suffisante : au plus ce nombre de clauses, sinon non_attribue
max_clauses(256).

% ======================================================================================================================
% Les sorties du moteur et les textes, en mémoire (faits du module)
% ======================================================================================================================

:- dynamic couple_sortie/8, texte_source/4, texte_exclu/6, trace_visee/6, trace_autre/5, appui_alt/4, vue_fichier/5,
           memo_atteints/4, cache_mots/2, cache_rejeu/2.
% couple_sortie(L, F, T, N, Statut, Classe, Exploitable, NombreHypotheses)
% texte_source(L, F, T, Texte)
% texte_exclu(L, F, T, Statut, Cause, Phase)
% trace_visee(L, F, T, N, Statut, Necessaire) : la fiche de la notation visée de codage_preuves.jsonl
% trace_autre(L, F, T, N, Statut) : etabli, etablissable, candidat (champ autres)
% appui_alt(LT, Cat, Mot, Type) : l'appui lexical que la table alternatives.jsonl donne
% vue_fichier(Vue, L, F, T, N) : l'appartenance d'un couple à une vue donnée par un fichier

effacer_sorties :-
    retractall(couple_sortie(_, _, _, _, _, _, _, _)), retractall(texte_source(_, _, _, _)),
    retractall(texte_exclu(_, _, _, _, _, _)), retractall(trace_visee(_, _, _, _, _, _)),
    retractall(trace_autre(_, _, _, _, _)), retractall(appui_alt(_, _, _, _)), retractall(vue_fichier(_, _, _, _, _)),
    retractall(memo_atteints(_, _, _, _)), retractall(cache_mots(_, _)), retractall(cache_rejeu(_, _)).

asserter_couple(Cle, N, Statut, Classe, Exploitable, H) :-
    Cle = c(L, F, T),
    assertz(couple_sortie(L, F, T, N, Statut, Classe, Exploitable, H)).
asserter_texte(L, F, T, Texte) :- assertz(texte_source(L, F, T, Texte)).

% lire_lignes(+Fichier, -Dicts) : un JSONL ; une ligne vide est ignorée ; un fichier absent ou vide est une erreur
lire_lignes(Fichier, Ds) :-
    must_be(atom, Fichier),
    (   exists_file(Fichier) -> true ; existence_error(file, Fichier) ),
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lignes(S, Ds), close(S)),
    (   Ds == [] -> domain_error(fichier_non_vide, Fichier) ; true ).
lignes(S, Ds) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> Ds = []
    ;   normalize_space(string(L1), L), L1 == "" -> lignes(S, Ds)
    ;   atom_json_dict(L, D, []), Ds = [D|Ds1], lignes(S, Ds1)
    ).

% un JSONL lu ligne à ligne, sans le garder tout entier
pour_chaque_ligne(Fichier, Action) :-
    must_be(atom, Fichier),
    (   exists_file(Fichier) -> true ; existence_error(file, Fichier) ),
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]),
                       boucle_lignes(Fichier, S, Action, 0, N), close(S)),
    (   N =:= 0 -> domain_error(fichier_non_vide, Fichier) ; true ).
boucle_lignes(Fichier, S, Action, N0, N) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> N = N0
    ;   normalize_space(string(L1), L), L1 == "" -> boucle_lignes(Fichier, S, Action, N0, N)
    ;   atom_json_dict(L, D, []),
        (   call(Action, D) -> true ; throw(error(ligne_non_conforme(Fichier, D), _)) ),
        N1 is N0 + 1, boucle_lignes(Fichier, S, Action, N1, N)
    ).

at(S, A) :- atom_string(A, S).
cle_de(D, c(L, F, T)) :-
    at(D.langue, L), F = D.fiche, must_be(integer, F), at(D.type_de_texte, T).

% charger_couples(+couples.jsonl) : les codes conclus du moteur (format de c5 : statut, classe_d_usage, exploitable, ...)
charger_couples(Fichier) :-
    retractall(couple_sortie(_, _, _, _, _, _, _, _)),
    pour_chaque_ligne(Fichier, un_couple).
un_couple(D) :-
    cle_de(D, Cle), at(D.notation, N), at(D.statut, St), at(D.classe_d_usage, Cl),
    Ex = D.exploitable, must_be(boolean, Ex), H = D.nombre_hypotheses, must_be(nonneg, H),
    asserter_couple(Cle, N, St, Cl, Ex, H).

% charger_codage_preuves(+codage_preuves.jsonl) : le statut du codage de la notation visée (champ v) et les autres codes
charger_codage_preuves(Fichier) :-
    retractall(trace_visee(_, _, _, _, _, _)), retractall(trace_autre(_, _, _, _, _)),
    pour_chaque_ligne(Fichier, une_trace).
une_trace(D) :-
    L0 = D.langue, F = D.k, at(L0, L), at(D.g, T), at(D.notation, N), V = D.v, at(V.statut, St),
    (   get_dict(necessaire, V, Ne0), Ne0 \== null -> at(Ne0, Ne) ; Ne = null ),
    assertz(trace_visee(L, F, T, N, St, Ne)),
    get_dict(autres, D, Autres), must_be(list, Autres),
    forall(member(A, Autres), une_autre(L, F, T, A)).
une_autre(L, F, T, A) :- at(A.n, N), at(A.st, S), assertz(trace_autre(L, F, T, N, S)).

% charger_exclus(+textes_exclus.json) : une LISTE JSON (un tableau), pas un JSONL
charger_exclus(Fichier) :-
    retractall(texte_exclu(_, _, _, _, _, _)),
    lire_json(Fichier, Ds), must_be(list, Ds),
    forall(member(D, Ds), un_exclu(D)).
un_exclu(D) :-
    cle_de(D, c(L, F, T)), at(D.statut, St),
    (   get_dict(interruption, D, I0) -> at(I0, I) ; I = null ),
    (   get_dict(phase, D, P0) -> at(P0, P) ; P = null ),
    assertz(texte_exclu(L, F, T, St, I, P)).
lire_json(Fichier, J) :-
    (   exists_file(Fichier) -> true ; existence_error(file, Fichier) ),
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), json_read_dict(S, J), close(S)).

% charger_alternatives(+alternatives.jsonl) : les appuis lexicaux (langue du texte, catégorie, mot, type) que le moteur a calculés
charger_alternatives(Fichier) :-
    retractall(appui_alt(_, _, _, _)),
    pour_chaque_ligne(Fichier, un_appui_alt).
un_appui_alt(D) :-
    at(D.lt, LT), at(D.cat, C), at(D.w, W), at(D.t, T),
    (   appui_alt(LT, C, W, T) -> true ; assertz(appui_alt(LT, C, W, T)) ).

% charger_textes(+textes_c5.json) : [{k, langue, positif, negatif, indetermine}] ; un texte null n'est pas un texte
charger_textes(Fichier) :-
    retractall(texte_source(_, _, _, _)),
    lire_json(Fichier, Fs), must_be(list, Fs),
    forall(member(Fi, Fs), une_fiche(Fi)),
    (   texte_source(_, _, _, _) -> true ; domain_error(textes_non_vides, Fichier) ).
une_fiche(Fi) :-
    at(Fi.langue, L), F = Fi.k, must_be(integer, F),
    forall(( member(T, [positif, negatif, indetermine]), get_dict(T, Fi, Tx), Tx \== null ),
           (   string(Tx) -> assertz(texte_source(L, F, T, Tx)) ; type_error(string, Tx) )).

% charger_vue(+Vue, +Fichier) : une vue donnée par un fichier JSONL de couples {langue, fiche, type_de_texte, notation}
charger_vue(Vue, Fichier) :-
    must_be(atom, Vue), retractall(vue_fichier(Vue, _, _, _, _)),
    pour_chaque_ligne(Fichier, un_membre_de_vue(Vue)).
un_membre_de_vue(Vue, D) :- cle_de(D, c(L, F, T)), at(D.notation, N), assertz(vue_fichier(Vue, L, F, T, N)).

% ======================================================================================================================
% Le contexte
% ======================================================================================================================

%!  contexte(+K, +Options, -Contexte)
%   K : le module de connaissances (le K du noyau 0.4). Options (toutes facultatives) :
%     analyseur(Pred)        Pred(Texte, Langue, Phrases) (défaut : udpipe:analyser_lot/3, un texte)
%     lecteur(Pred)          Pred(Texte, Langue, Phrases, Faits) (défaut : interpretation:interpreter/6, FinTitre 0, genre description)
%     codage(Options)        les options de codage:coder/5 (défaut : [k(K)])
%     enrichir(Booleen)      le graphe est normalisé comme codage:coder/5 le fait (défaut true)
%     delai(Secondes)        la garde de mur du rejeu d'un texte (défaut 300, comme c5)
%     budget_unite(N)        le budget d'appuis d'une sous-requête (défaut : celui du noyau)
%     temps_unite(S)         la garde d'une sous-requête (défaut 30)
contexte(K, Options, Ctx) :-
    must_be(atom, K), must_be(list, Options),
    option_(analyseur, Options, analyse_udpipe, An),
    option_(lecteur, Options, lecture_moteur, Le),
    option_(codage, Options, [k(K)], Co),
    option_(enrichir, Options, true, En),
    option_(delai, Options, 300, De),
    option_(budget_unite, Options, 300000, Bu),
    option_(temps_unite, Options, 30, Tu),
    must_be(boolean, En), must_be(positive_integer, De), must_be(positive_integer, Bu), must_be(positive_integer, Tu),
    Ctx = ctx{k: K, analyseur: An, lecteur: Le, codage: Co, enrichir: En, delai: De, budget_unite: Bu, temps_unite: Tu}.
option_(Nom, Options, Defaut, V) :-
    Opt =.. [Nom, V0],
    (   memberchk(Opt, Options) -> V = V0 ; V = Defaut ).

analyse_udpipe(Texte, Langue, Phrases) :-
    udpipe:analyser_lot([Texte], Langue, [Phrases]).
% le lecteur comme outils/vertical/coder.pl : genre description, pas de titre
lecture_moteur(Texte, Langue, Phrases, Faits) :-
    interpretation:interpreter(Texte, Langue, description, 0, Phrases, Faits).

% ======================================================================================================================
% L'attribution d'une ligne
% ======================================================================================================================

%!  attribuer_liste(+Contexte, +Lignes, -Resultats)
%   Les lignes sont rangées par texte (un rejeu par texte), les résultats rendus dans l'ordre de l'entrée.
attribuer_liste(Ctx, Lignes, Resultats) :-
    must_be(list, Lignes),
    (   Lignes == [] -> domain_error(omissions_non_vides, []) ; true ),
    maplist(valider_ligne, Lignes),
    findall(Cle-I, ( nth1(I, Lignes, Li), cle_texte(Li, Cle) ), Ps0), msort(Ps0, Ps),
    findall(I-R, ( member(Cle-I, Ps), nth1(I, Lignes, Li), once(attribuer_apres(Cle, Ctx, Li, R)) ), IRs0),
    liberer,
    keysort(IRs0, IRs), pairs_values(IRs, Resultats).
cle_texte(Li, c(L, F, T)) :- L = Li.langue, F = Li.fiche, T = Li.type_de_texte.

% le cache est celui du texte en cours : changer de texte le vide (la mémoire reste bornée)
:- dynamic texte_courant/1.
attribuer_apres(Cle, Ctx, Li, R) :-
    (   texte_courant(Cle) -> true
    ;   liberer, assertz(texte_courant(Cle))
    ),
    attribuer(Ctx, Li, R).
liberer :- retractall(texte_courant(_)), retractall(cache_mots(_, _)), retractall(cache_rejeu(_, _)).

valider_ligne(Li) :-
    must_be(dict, Li),
    forall(member(Cle, [langue, fiche, type_de_texte, notation, vue]),
           (   get_dict(Cle, Li, _) -> true ; existence_error(champ, Cle) )),
    must_be(atom, Li.langue), must_be(oneof([fr, en]), Li.langue),
    must_be(integer, Li.fiche), must_be(oneof([positif, negatif, indetermine]), Li.type_de_texte),
    must_be(atom, Li.notation), must_be(atom, Li.vue),
    (   vue_connue(Li.vue) -> true ; vue_fichier(Li.vue, _, _, _, _) -> true ; domain_error(vue, Li.vue) ).

%!  attribuer(+Contexte, +Ligne, -Resultat)
%   Ligne : _{langue, fiche, type_de_texte, notation, vue} (des atomes, la fiche un entier). Resultat : la ligne avec
%   etape, motif et diagnostic. Déterministe ; une exception est rapportée dans le motif (non_attribue), jamais perdue.
attribuer(Ctx, Li, Resultat) :-
    valider_ligne(Li),
    L = Li.langue, F = Li.fiche, T = Li.type_de_texte, N = Li.notation, Vue = Li.vue,
    catch(( decider(Ctx, L, F, T, N, Vue, Etape, Motif, Diag) -> true
          ; throw(error(decider_a_echoue(Li), _)) ),
          Err, ( message_to_codes_(Err, M), Etape = non_attribue, Motif = M, Diag = _{} )),
    Resultat = Li.put(_{etape: Etape, motif: Motif, diagnostic: Diag}).

message_to_codes_(Err, M) :-
    (   Err = error(Formal, _) -> true ; Formal = Err ),
    format(string(M), "exception(~q)", [Formal]).

decider(_, _, _, _, N, _, hors_univers, Motif, Diag) :-
    hors_univers(N, Car), !,                 % avant la compilation : U-tout est l'univers de Q6 (§ 2.7), ce n'est pas une omission du moteur
    format(string(Motif), "notation hors U-tout (contient « ~w ») : pas une omission de compilation", [Car]),
    atom_string(Car, CarS),
    Diag = _{hors_univers: true, caractere: CarS}.
decider(Ctx, L, F, T, N, Vue, Etape, Motif, Diag) :-
    diag_compilation(L, N, DC, CauseComp),
    (   % 0. le couple est émis par le moteur
        couple_sortie(L, F, T, N, St, Cl, Ex, H)
    ->  Info = _{statut: St, classe_d_usage: Cl, exploitable: Ex, nombre_hypotheses: H},
        D0 = _{compilation: DC, couple_emis: Info},
        (   membre_de_vue(Vue, L, F, T, N, St, Cl, Ex, Rep)
        ->  (   Rep == oui
            ->  Etape = non_attribue, Motif = "couple_emis_dans_la_vue (l'entree n'est pas une omission)", Diag = D0
            ;   Rep == non
            ->  Etape = selection, Diag = D0,
                format(string(Motif), "conclu par le moteur, retire par la vue ~w", [Vue])
            ;   Etape = non_attribue, Diag = D0, Motif = Rep
            )
        ;   throw(error(vue_sans_regle(Vue), _))
        )
    ;   % 1. compilation
        CauseComp = cause(Motif0)
    ->  Etape = compilation, Motif = Motif0, Diag = _{compilation: DC}
    ;   etapes_du_texte(Ctx, L, F, T, N, DC, Etape, Motif, Diag)
    ).

% ----------------------------------------------------------------------------------------------------------------------
% 1. La compilation : requetes_index:requete_compilee/8
% ----------------------------------------------------------------------------------------------------------------------

%   DC : le diagnostic (requete_trouvee, statut_compilation, raisons, familles, langues) ; Cause : cause(Motif) ou aucune
diag_compilation(L, N, DC, Cause) :-
    findall(L1, requetes_index:requete_compilee(N, L1, _, _, _, _, _, _), Ls0), sort(Ls0, Ls),
    (   requetes_index:requete_compilee(N, L, Ty, Qs, Qn, St, Rs, Fa)
    ->  format(string(RsS), "~q", [Rs]), format(string(FaS), "~q", [Fa]),
        DC = _{requete_trouvee: true, langues_de_la_notation: Ls, type: Ty, statut_compilation: St, raisons: RsS,
               famille: FaS, suffisante: Su, necessaire: Ne},
        ( Qs == aucune -> Su = false ; Su = true ), ( Qn == aucune -> Ne = false ; Ne = true ),
        (   St \== compilee ->
            format(string(M), "requete ~w (~w) : ~w", [St, Ty, RsS]), Cause = cause(M)
        ;   Qs == aucune -> Cause = cause("requete sans suffisante")
        ;   Cause = aucune
        )
    ;   Ls == []
    ->  DC = _{requete_trouvee: false, langues_de_la_notation: [], statut_compilation: null},
        Cause = cause("hors U-K : aucune requete compilee pour la notation")
    ;   DC = _{requete_trouvee: false, langues_de_la_notation: Ls, statut_compilation: null},
        format(string(M), "aucune requete dans la langue ~w (langues des requetes : ~w)", [L, Ls]),
        Cause = cause(M)
    ).

% ----------------------------------------------------------------------------------------------------------------------
% 5. La vue (sélection) : oui | non | un motif (la vue ne se calcule pas)
% ----------------------------------------------------------------------------------------------------------------------

membre_de_vue(Vue, L, F, T, N, _, _, _, Rep) :-
    vue_fichier(Vue, _, _, _, _), !,
    (   vue_fichier(Vue, L, F, T, N) -> Rep = oui ; Rep = non ).
membre_de_vue(tout, _, _, _, _, _, _, _, oui) :- !.
membre_de_vue(c, _, _, _, _, _, Cl, _, Rep) :- !, ( Cl == appui_lexical_direct -> Rep = oui ; Rep = non ).
membre_de_vue(exploitable, _, _, _, _, _, _, Ex, Rep) :- !, ( Ex == true -> Rep = oui ; Rep = non ).
membre_de_vue(etablie, _, _, _, _, St, _, _, Rep) :- !, ( St == etabli -> Rep = oui ; Rep = non ).
membre_de_vue(rang, _, _, _, _, _, _, _, Rep) :-
    Rep = "la vue rang (premiere preuve de rang 1) ne se calcule pas avec les sorties du moteur : donner --vue-fichier rang=...".

% ----------------------------------------------------------------------------------------------------------------------
% Le texte : K, interruption, lecteur, noyau
% ----------------------------------------------------------------------------------------------------------------------

etapes_du_texte(Ctx, L, F, T, N, DC, Etape, Motif, Diag) :-
    (   texte_source(L, F, T, Texte)
    ->  etapes_avec_texte(Ctx, L, F, T, N, Texte, DC, Etape, Motif, Diag)
    ;   Etape = non_attribue, Motif = "texte introuvable (absent ou perdu)", Diag = _{compilation: DC}
    ).

etapes_avec_texte(Ctx, L, F, T, N, Texte, DC, Etape, Motif, Diag) :-
    requete_suffisante(L, N, requete(_, Formule)),
    (   clauses(Formule, Clauses)
    ->  mots_du_texte(Ctx, c(L, F, T), Texte, Mots),
        diagnostic_k(Ctx, L, Clauses, Mots, Appuyees, DK),
        D1 = _{compilation: DC, k: DK},
        (   Appuyees == []
        ->  Etape = 'K', Diag = D1, motif_k(DK, Motif)
        ;   texte_exclu(L, F, T, StE, Cause, Phase)
        ->  Diag = D1.put(texte_exclu, _{statut: StE, interruption: Cause, phase: Phase}),
            (   StE == interrompu
            ->  Etape = selection,
                format(string(Motif), "texte interrompu par le delai (~w, phase ~w) : etapes lecteur et noyau non decidees", [Cause, Phase])
            ;   Etape = non_attribue,
                format(string(Motif), "texte exclu par le moteur (statut ~w)", [StE])
            )
        ;   lecteur_noyau(Ctx, L, F, T, N, Texte, Appuyees, D1, Etape, Motif, Diag)
        )
    ;   Etape = non_attribue, Motif = "forme normale disjonctive trop grande", Diag = _{compilation: DC}
    ).

% la suffisante de la requête de la notation (le statut de la compilation est décidé avant : étape 1)
requete_suffisante(L, N, requete(N, F)) :-
    requetes_index:requete_compilee(N, L, _, requete(N, F), _, _, _, _), !.
requete_suffisante(L, N, _) :- throw(error(requete_suffisante_absente(L, N), _)).

% ----------------------------------------------------------------------------------------------------------------------
% La forme normale disjonctive et les atomes
% ----------------------------------------------------------------------------------------------------------------------

clauses(Formule, Clauses) :-
    max_clauses(Max), Lim is Max + 1,
    findall(C, limit(Lim, dnf(Formule, C)), Cs0), sort(Cs0, Clauses),
    length(Cs0, Nb), Nb =< Max.
dnf(et(Fs), As) :- !, dnf_liste(Fs, As).
dnf(ou(Fs), As) :- !, member(F, Fs), dnf(F, As).
dnf(A, [A]).
dnf_liste([], []).
dnf_liste([F|Fs], As) :- dnf(F, As1), dnf_liste(Fs, As2), append(As1, As2, As).

% atome_lexical(+Atome, -Categorie, -Type)
atome_lexical(type(_, T), n, T).
atome_lexical(genre(T), n, T).
atome_lexical(propriete(_, T), a, T).
atome_lexical(evenement(_, T), v, T).
atome_lexical(relation(_, T, _), r, T).

% ----------------------------------------------------------------------------------------------------------------------
% 2. K : les mots du texte et leur appui
% ----------------------------------------------------------------------------------------------------------------------

% les mots du texte : formes et lemmes (minuscules), et leurs suites de deux et trois mots, par phrase
mots_du_texte(Ctx, Cle, Texte, Mots) :-
    Cle = c(L, _, _), Analyseur = Ctx.analyseur,
    (   cache_mots(Cle, Mots0) -> Mots = Mots0
    ;   call(Analyseur, Texte, L, Phrases),
        findall(M, mot_de_phrases(Phrases, M), Ms0), sort(Ms0, Mots),
        (   Mots == [] -> throw(error(texte_sans_mot(Cle), _)) ; true ),
        assertz(cache_mots(Cle, Mots))
    ).
mot_de_phrases(Phrases, M) :-
    member(phrase(Ms), Phrases),
    findall(F-Le, ( member(mot(_, F0, Le0, Cat, _, _, _, _, _), Ms), Cat \== 'PUNCT', min_(F0, F), min_(Le0, Le) ), Ps),
    (   member(F-Le, Ps), ( M = F ; M = Le )
    ;   suites(Ps, M)
    ).
min_(X, Y) :- downcase_atom(X, Y).
suites(Ps, M) :-
    pairs_keys_values(Ps, Fs, Ls),
    (   Seq = Fs ; Seq = Ls ),
    (   append(_, [A, B|_], Seq), atomic_list_concat([A, B], ' ', M)
    ;   append(_, [A, B, C|_], Seq), atomic_list_concat([A, B, C], ' ', M)
    ).

% les nœuds que K atteint depuis les sens d'un mot (zéro pas ou plus de K:sous/2), un ensemble ordonné
atteints_du_mot(K, L, Cat, W, Ns) :-
    (   memo_atteints(K, L-Cat, W, Ns0) -> Ns = Ns0
    ;   satisfaction:ouvrir_session(K),
        satisfaction:noeuds_de_type(K, L, Cat, W, S0s0), sort(S0s0, S0s),
        fermeture(K, S0s, S0s, Ns),
        assertz(memo_atteints(K, L-Cat, W, Ns))
    ).
fermeture(K, Front, Vus, Ns) :-
    findall(Y, ( member(X, Front), K:sous(X, Y) ), Ys0), sort(Ys0, Ys1), ord_subtract(Ys1, Vus, Ys),
    (   Ys == [] -> Ns = Vus
    ;   ord_union(Vus, Ys, Vus1), fermeture(K, Ys, Vus1, Ns)
    ).

% appuis(+Ctx, +L, +Mots, +Cat, +Type, -Mots appuyants) : les mots du texte qui atteignent un nœud de Noeuds(L, Cat, Type)
appuis_lexicaux(Ctx, L, Mots, Cat, T, Appuis) :-
    K = Ctx.k,
    satisfaction:ouvrir_session(K),
    satisfaction:noeuds_de_type(K, L, Cat, T, NT0), sort(NT0, NT),
    findall(W, ( member(W, Mots), atteints_du_mot(K, L, Cat, W, Ns), \+ ord_disjoint(Ns, NT) ), Appuis0),
    sort(Appuis0, Appuis).

% diagnostic_k(+Ctx, +L, +Clauses, +Mots, -ClausesAppuyees, -Diag)
diagnostic_k(Ctx, L, Clauses, Mots, Appuyees, Diag) :-
    findall(Cat-T, ( member(C, Clauses), member(A, C), atome_lexical(A, Cat, T) ), CTs0), sort(CTs0, CTs),
    findall(Cat-T-Ws, ( member(Cat-T, CTs), appuis_lexicaux(Ctx, L, Mots, Cat, T, Ws) ), Appuis),
    findall(C, ( member(C, Clauses), forall(( member(A, C), atome_lexical(A, Cat, T) ),
                                           ( memberchk(Cat-T-Ws, Appuis), Ws \== [] )) ), Appuyees),
    findall(Cat-T, member(Cat-T-[], Appuis), Manquants),
    length(Clauses, NC), length(Appuyees, NA),
    findall(_{categorie: Cat, type: T, mots: Ws}, ( member(Cat-T-Ws, Appuis), Ws \== [] ), Trouves),
    findall(_{categorie: Cat, type: T}, member(Cat-T, Manquants), Mq),
    appuis_dans_alternatives(L, Appuis, DansAlt),
    Diag = _{clauses: NC, clauses_appuyees_par_k: NA, appuis_lexicaux: Trouves, concepts_sans_appui: Mq,
             appuis_confirmes_par_alternatives_jsonl: DansAlt}.

% les appuis trouvés qui figurent aussi dans la table alternatives.jsonl du moteur (un recoupement, non une décision)
appuis_dans_alternatives(L, Appuis, N) :-
    aggregate_all(count, ( member(Cat-T-Ws, Appuis), member(W, Ws), appui_alt(L, Cat, W, T) ), N).

motif_k(DK, Motif) :-
    get_dict(concepts_sans_appui, DK, Cms),
    findall(S, ( member(Cm, Cms), concept_texte(Cm, S) ), Ss0),
    sort(Ss0, Ss),
    atomic_list_concat(Ss, ', ', Liste),
    format(string(Motif), "aucune clause de la suffisante n'est appuyee par K : pas de mot du texte aligne sur ~w", [Liste]).

concept_texte(Cm, S) :- format(string(S), "~w:~w", [Cm.categorie, Cm.type]).

% ----------------------------------------------------------------------------------------------------------------------
% 3 et 4. Le lecteur et le noyau : le rejeu du texte, puis le codage d'une notation visée
% ----------------------------------------------------------------------------------------------------------------------

% rejeu(+Ctx, +Cle, +Texte, -Rejeu) : rejeu(Faits, G, Statuts) ou erreur(Motif) ; mis en cache pour le texte en cours.
rejeu(Ctx, Cle, Texte, Rj) :-
    (   cache_rejeu(Cle, Rj0) -> Rj = Rj0
    ;   Cle = c(L, _, _), Delai = Ctx.delai,
        catch(call_with_time_limit(Delai, rejouer(Ctx, L, Texte, Rj1)), Err,
              (   Err == time_limit_exceeded
              ->  Rj1 = erreur("rejeu interrompu par le delai de garde")
              ;   message_to_codes_(Err, M), Rj1 = erreur(M)
              )),
        Rj = Rj1,
        assertz(cache_rejeu(Cle, Rj))
    ).
rejouer(Ctx, L, Texte, rejeu(G, Statuts)) :-
    Analyseur = Ctx.analyseur, Lecteur = Ctx.lecteur, Enrichir = Ctx.enrichir, OptsCodage = Ctx.codage,
    call(Analyseur, Texte, L, Phrases),
    call(Lecteur, Texte, L, Phrases, Fs),
    (   Enrichir == true -> normalisation:enrichir(L, Fs, G) ; G = Fs ),
    codage:coder(L, Fs, indexe, OptsCodage, R),
    findall(N-Resume, ( member(code(N, S, _, annexe(C, Ne)), R), resume_code(S, C, Ne, Resume) ), Statuts0),
    sort(Statuts0, Statuts).

% le résumé d'un code, comme visee/5 de outils/vertical/coder.pl (statut, complet, necessaire, necessaire_etat, complet_diagnostic)
resume_code(S, C, Ne0, _{statut: S, complet: C, necessaire: Ne, necessaire_etat: NeEtat, complet_diagnostic: CoDiag}) :-
    necessaire_dite(Ne0, Ne, NeEtat),
    (   NeEtat == "interrompue" -> CoDiag = false ; CoDiag = true ).
necessaire_dite(Ne, Ne, "calculee") :- memberchk(Ne, [etablie, etablie_sous_hypotheses, ecartee, contradictoire, non_certifiee, inconnue]), !.
necessaire_dite(aucune, aucune, "absente") :- !.
necessaire_dite(mal_formee, mal_formee, "mal_formee") :- !.
necessaire_dite(interrompue(S), S, "interrompue") :- memberchk(S, [incomplet, etablie, etablie_sous_hypotheses]), !.
necessaire_dite(Ne, _, _) :- domain_error(necessaire_de_l_annexe, Ne).

lecteur_noyau(Ctx, L, F, T, N, Texte, Appuyees, D1, Etape, Motif, Diag) :-
    rejeu(Ctx, c(L, F, T), Texte, Rj),
    (   Rj = erreur(M)
    ->  Etape = non_attribue, Motif = M, Diag = D1
    ;   Rj = rejeu(G, Statuts),
        (   memberchk(N-Resume, Statuts) -> Rejeu = Resume ; Rejeu = _{statut: absent} ),
        Trace = _{visee: V, autres: A},
        (   trace_visee(L, F, T, N, StV, NeV) -> V = _{statut: StV, necessaire: NeV} ; V = null ),
        findall(S, trace_autre(L, F, T, N, S), A),
        D2 = D1.put(_{statut_codage_vise_rejeu: Rejeu, statut_codage_vise_sortie: Trace}),
        statut_decisif(Rejeu, V, A, Statut, Origine),
        (   statut_conclu(Statut)
        ->  Etape = non_attribue, Diag = D2,
            format(string(Motif), "rejeu_conclut : le rejeu rend ~w (~w) alors que la sortie du moteur ne contient pas le couple", [Statut, Origine])
        ;   unites_des_clauses(Ctx, L, N, G, Appuyees, Cls, Verdict),
            D3 = D2.put(clauses_appuyees, Cls),
            (   Verdict = indecidable(Mi)
            ->  Etape = non_attribue, Diag = D3, Motif = Mi
            ;   Verdict = non_portee(Manquantes)
            ->  Etape = lecteur, Diag = D3,
                atomic_list_concat(Manquantes, ', ', Liste),
                format(string(Motif), "la representation ne porte pas : ~w", [Liste])
            ;   Etape = noyau, Diag = D3,
                format(string(Motif), "representation portee, aucune conclusion : statut ~w (~w)", [Statut, Origine])
            )
        )
    ).

% le statut décisif : la sortie du moteur d'abord (la fiche de la notation visée, puis les codes autres), sinon le rejeu
statut_decisif(_, V, _, Statut, sortie_du_moteur) :- V \== null, get_dict(statut, V, Statut), !.
statut_decisif(_, _, [S|_], S, sortie_du_moteur) :- !.
statut_decisif(Rejeu, _, _, Statut, rejeu) :- get_dict(statut, Rejeu, Statut).

% unites_des_clauses(+Ctx, +L, +N, +G, +Clauses, -Diag, -Verdict)
%   Verdict : portee (une clause est portée entièrement) | non_portee(Manquantes) | indecidable(Motif)
%   Chaque unité distincte n'est jugée qu'une fois (les clauses en partagent).
unites_des_clauses(Ctx, L, N, G, Clauses, Diag, Verdict) :-
    findall(C-Us, ( member(C, Clauses), unites(C, Us) ), CUs),
    findall(U, ( member(_-Us, CUs), member(U, Us) ), Us0), sort(Us0, UsDistinctes),
    maplist(verdict_unite(Ctx, L, N, G), UsDistinctes, Vs),
    pairs_keys_values(Table, UsDistinctes, Vs),
    findall(clause(C, Manq, Indec),
            ( member(C-Us, CUs),
              findall(U, ( member(U, Us), memberchk(U-non_portee, Table) ), Manq),
              findall(E, ( member(U, Us), memberchk(U-indecidable(E), Table) ), Indec) ),
            Cls),
    findall(_{atomes: NA, unites: NU, unites_non_portees: Mt, unites_indecidables: Indt},
            ( member(clause(C, Manq, Indec), Cls), length(C, NA),
              findall(U, ( member(C2-Us2, CUs), C2 == C, member(U, Us2) ), Us3), length(Us3, NU),
              maplist(unite_texte, Manq, Mt), Indt = Indec ),
            Diag),
    (   member(clause(_, [], []), Cls)
    ->  Verdict = portee
    ;   member(clause(_, _, [E|_]), Cls)
    ->  format(string(Mi), "sous-requete indecidable : ~w", [E]), Verdict = indecidable(Mi)
    ;   findall(Len-I-Manq, ( nth1(I, Cls, clause(_, Manq, _)), length(Manq, Len) ), Lis), keysort(Lis, [_-_-M0|_]),
        maplist(unite_texte, M0, Manquantes), Verdict = non_portee(Manquantes)
    ).
unite_texte(U, S) :- format(string(S), "~q", [U]).

% les unités d'une clause (voir l'en-tête, définition 3)
unites(Clause, Unites) :-
    findall(U, unite_de(Clause, U), Us0), sort(Us0, Unites).
unite_de(Clause, [A]) :- member(A, Clause), lexical_ou_nom(A).
unite_de(Clause, [A|Cs]) :- member(A, Clause), A = role(V, _, E), compagnons(Clause, [V, E], Cs).
unite_de(Clause, [A|Cs]) :- member(A, Clause), A = relation(V1, _, V2), compagnons(Clause, [V1, V2], Cs).
unite_de(Clause, [A|Cs]) :- member(A, Clause), A = nombre(X, _), compagnons(Clause, [X], Cs).
lexical_ou_nom(A) :- ( atome_lexical(A, _, _) ; A = nom(_, _) ), \+ A = relation(_, _, _).
compagnons(Clause, Vars, Cs) :-
    findall(A, ( member(A, Clause), lexical_ou_nom(A), A \= genre(_), arg(1, A, X), memberchk_eq(X, Vars) ), Cs0),
    sort(Cs0, Cs).
memberchk_eq(X, [Y|Ys]) :- ( X == Y -> true ; memberchk_eq(X, Ys) ).

% verdict_unite(+Ctx, +L, +N, +G, +Unite, -Verdict) : portee | non_portee | indecidable(Erreur)
verdict_unite(Ctx, L, N, G, U, V) :-
    (   U = [A] -> F = A ; F = et(U) ),
    K = Ctx.k, Opts = [langue_requete(L), budget(Ctx.budget_unite), temps(Ctx.temps_unite)],
    catch(( satisfaction:satisfaire(K, G, requete(N, F), Opts, resultat(St, _, Co)),
            verdict_statut(St, Co, V) ),
          Err, ( message_to_codes_(Err, M), V = indecidable(M) )).
% inconnue n'est un « non » que si le calcul est complet ; un statut positif (ou écarté, contradictoire, non certifié : un appui
% existe) est un « oui » même si le calcul n'est pas fini ; le reste (incomplet) ne se décide pas
verdict_statut(inconnue, complet, non_portee) :- !.
verdict_statut(St, _, portee) :- memberchk(St, [etablie, etablie_sous_hypotheses, contradictoire, non_certifiee, ecartee]), !.
verdict_statut(St, Co, indecidable(M)) :- format(string(M), "statut ~w (calcul ~w)", [St, Co]).

% ======================================================================================================================
% La ligne de commande
% ======================================================================================================================

main :-
    current_prolog_flag(argv, Argv),
    (   Argv == [] -> usage, halt(2) ; true ),
    catch(( options_cli(Argv, Opts), executer(Opts) ), E,
          ( print_message(error, E), format(user_error, "attribuer_omissions : arret sur erreur~n", []), halt(1) )).

usage :-
    format(user_error,
           "usage : swipl outils/comparaisons/attribuer_omissions.pl -- --entree OMISSIONS.jsonl --sortie SORTIE.jsonl --base BASE --k DOSSIER_K~n\c
            \t--textes textes_c5.json --couples couples.jsonl --codage-preuves codage_preuves.jsonl --textes-exclus textes_exclus.json~n\c
            \t[--alternatives alternatives.jsonl] [--vue-fichier NOM=CHEMIN.jsonl ...] [--delai S] [--udpipe BIN] [--modeles DIR] [--ecraser]~n", []).

options_cli(Args, Opts) :- options_cli_(Args, [], Opts).
options_cli_([], Os, Os).
options_cli_(['--ecraser'|As], Os0, Os) :- !, options_cli_(As, [ecraser(true)|Os0], Os).
options_cli_([Opt, V|As], Os0, Os) :-
    option_cli(Opt, Nom), !, options_cli_(As, [opt(Nom, V)|Os0], Os).
options_cli_([A|_], _, _) :- throw(error(usage_incorrect(argument_inconnu(A)), _)).
option_cli('--entree', entree). option_cli('--sortie', sortie). option_cli('--base', base). option_cli('--k', k).
option_cli('--textes', textes). option_cli('--couples', couples). option_cli('--codage-preuves', codage_preuves).
option_cli('--textes-exclus', exclus). option_cli('--alternatives', alternatives). option_cli('--vue-fichier', vue).
option_cli('--delai', delai). option_cli('--udpipe', udpipe). option_cli('--modeles', modeles).

requis(Opts, Nom, V) :-
    (   memberchk(opt(Nom, V), Opts) -> true ; throw(error(usage_incorrect(option_requise(Nom)), _)) ).

executer(Opts) :-
    forall(member(Nom, [entree, sortie, base, k, textes, couples, codage_preuves, exclus]), requis(Opts, Nom, _)),
    requis(Opts, sortie, Sortie),
    (   exists_file(Sortie), \+ memberchk(ecraser(true), Opts)
    ->  throw(error(usage_incorrect(sortie_existante(Sortie)), _)) ; true ),
    file_name_extension(Racine, _, Sortie), atom_concat(Racine, '.resume.json', Resume),
    (   exists_file(Resume), \+ memberchk(ecraser(true), Opts)
    ->  throw(error(usage_incorrect(sortie_existante(Resume)), _)) ; true ),
    ( memberchk(opt(udpipe, U), Opts) -> create_prolog_flag(oedipamaas_udpipe, U, [type(atom)]) ; true ),
    ( memberchk(opt(modeles, Md), Opts) -> create_prolog_flag(oedipamaas_modeles, Md, [type(atom)]) ; true ),
    requis(Opts, base, Base), requis(Opts, k, KDir),
    preparer_moteur(Base, KDir, K),
    requis(Opts, textes, Ft), charger_textes(Ft),
    requis(Opts, couples, Fc), charger_couples(Fc),
    requis(Opts, codage_preuves, Fp), charger_codage_preuves(Fp),
    requis(Opts, exclus, Fe), charger_exclus(Fe),
    ( memberchk(opt(alternatives, Fa), Opts) -> charger_alternatives(Fa) ; true ),
    forall(member(opt(vue, VF), Opts), ( vue_cli(VF, Nom, Chemin), charger_vue(Nom, Chemin) )),
    ( memberchk(opt(delai, D0), Opts) -> atom_number(D0, Delai) ; Delai = 300 ),
    contexte(K, [delai(Delai)], Ctx),
    requis(Opts, entree, Entree), lire_lignes(Entree, Ds),
    maplist(ligne_d_entree, Ds, Lignes),
    attribuer_liste(Ctx, Lignes, Resultats),
    ecrire_resultats(Sortie, Resultats),
    comptes_d_attribution(Resultats, Comptes),
    ecrire_resume(Sortie, Comptes),
    compter(Resultats, Compte),
    format("~w~n", [Compte]),
    verifier_exceptions(Comptes).                 % après les sorties : le diagnostic reste lisible ; code 1 s'il y a panne

vue_cli(Arg, Nom, Chemin) :-
    atomic_list_concat([Nom, Chemin], '=', Arg), Nom \== '', Chemin \== '', !.
vue_cli(Arg, _, _) :- throw(error(usage_incorrect(vue_fichier(Arg)), _)).

ligne_d_entree(D, Li) :-
    at(D.langue, L), F = D.fiche, at(D.type_de_texte, T), at(D.notation, N), at(D.vue, V),
    Li = _{langue: L, fiche: F, type_de_texte: T, notation: N, vue: V}.

% le moteur : la base (ressources, requêtes) et K, comme outils/vertical/coder.pl
preparer_moteur(Base, KDir, K) :-
    use_module(noyau_outils(choix_k)),
    oedipamaas:charger_base(Base),
    forall(member(F, ['/ressources.qlf', '/requetes_index']), ( atom_concat(Base, F, C), load_files(C, []) )),
    use_module(socle(codage)), codage:indexer,
    (   requetes_index:requete_compilee(_, _, _, _, _, _, _, _) -> true
    ;   throw(error(domain_error(requetes_index_non_vide, Base), _))
    ),
    choix_k:options_k(['--k', KDir], OptsK, _),
    choix_k:valider_et_choisir_k(OptsK, KInfo), choix_k:k_module(KInfo, K).

ecrire_resultats(Fichier, Resultats) :-
    setup_call_cleanup(open(Fichier, write, S, [encoding(utf8)]),
                       forall(member(R, Resultats), ( json_write_dict(S, R, [width(0)]), nl(S) )),
                       close(S)).

% comptes_d_attribution(+Resultats, -Comptes) : omissions, repartition (par valeur du champ etape), hors_univers, non_attribue, interrogees
% (les omissions hors hors_univers), exceptions (les non_attribue dont le motif porte « exception( » : analyseur, lecteur, sous-requête,
% rangement), motifs_d_exception (le foncteur du terme d'erreur de chacune, compté)
comptes_d_attribution(Resultats, Comptes) :-
    must_be(list(dict), Resultats),
    length(Resultats, N),
    findall(E, ( member(R, Resultats), get_dict(etape, R, E) ), Es0), msort(Es0, Es), clumped(Es, Cl0), dict_pairs(Rep, c, Cl0),
    aggregate_all(count, ( member(R, Resultats), get_dict(etape, R, hors_univers) ), NH),
    aggregate_all(count, ( member(R, Resultats), get_dict(etape, R, non_attribue) ), NNA),
    Interrogees is N - NH,
    findall(P, ( member(R, Resultats), motif_d_exception(R, P) ), Ps0), msort(Ps0, Ps), clumped(Ps, Cl1), length(Ps0, NE),
    dict_pairs(Motifs, c, Cl1),
    Comptes = _{omissions: N, repartition: Rep, hors_univers: NH, non_attribue: NNA, interrogees: Interrogees,
                exceptions: NE, motifs_d_exception: Motifs}.

% motif_d_exception(+Resultat, -Prefixe) : un non_attribue dont le motif porte « exception(Terme(... » : le foncteur du terme d'erreur
motif_d_exception(R, Prefixe) :-
    R.etape == non_attribue, S = R.motif, string(S),
    sub_string(S, Av, _, _, "exception("), !,
    Deb is Av + 10, sub_string(S, Deb, _, 0, Reste),
    split_string(Reste, "(,)", "", [Pre|_]),
    atom_string(Prefixe, Pre).

% verifier_exceptions(+Comptes) : toutes les omissions interrogées (ou plus de la moitié) en exception : panne systémique, pas un résultat
verifier_exceptions(Comptes) :-
    NE = Comptes.exceptions, NI = Comptes.interrogees,
    (   NI > 0, 2 * NE > NI
    ->  throw(error(attribution_en_panne(NE, NI, Comptes.motifs_d_exception), _))
    ;   true
    ).

:- multifile prolog:message//1.
prolog:message(error(attribution_en_panne(NE, NI, Motifs), _)) -->
    [ 'attribution en panne : ~d omissions interrogees sur ~d sont des exceptions (plus de la moitie) ;'-[NE, NI],
      ' le rangement « non_attribue » ne mesure alors rien (analyseur, lecteur ou moteur en panne ?) ; motifs : ~q ; les sorties sont ecrites'-[Motifs] ].

% le résumé à côté de la sortie : SORTIE sans son extension + .resume.json
ecrire_resume(Sortie, Comptes) :-
    file_name_extension(Racine, _, Sortie), atom_concat(Racine, '.resume.json', Fichier),
    setup_call_cleanup(open(Fichier, write, S, [encoding(utf8)]), ( json_write_dict(S, Comptes, [width(0)]), nl(S) ), close(S)).

compter(Resultats, Compte) :-
    findall(E, ( member(R, Resultats), get_dict(etape, R, E) ), Es0), msort(Es0, Es), clumped(Es, Cl),
    length(Resultats, N), format(string(Compte), "~d omissions ; repartition : ~q", [N, Cl]).
