:- encoding(utf8).
/*  La fusion des deux passes, en protocole 1.8, 1.9, 1.10 ou 1.11 (la 1.9 à la 1.11 sont la 1.8 et des champs que la fusion recopie,
    dont preuves[].meme_sens_suppose ; depuis la 1.10, la catégorie de chaque code est recalculée d'après ses champs fusionnés, categories:categorie_fusionnee/2 : un code de rang 2 est
    au mieux « exploratoire_non_qualifie » ; les deux passes ont le même protocole, contrôlé avec leurs réglages) (docs/USAGES_SORTIE.md,
    § 3 bis). C'est le mode exploratoire : la passe 1 seule est
    le mode opérationnel, qui ne demande ni passe 2 ni fusion (versions.second_rang « non_calcule »). Le rang d'un code est établi par construction :
    la passe 1 (la commande sur le K sans les sens de second rang) fait foi et ses codes sont de rang 1 ; la passe 2 (la commande sur
    le K marqué) n'apporte que les codes absents de la passe 1 pour le même document, de rang 2. Le rang est celui de la passe, que le
    code ait une preuve acceptée ou non (sans preuve acceptée, il est hors_usage, règle 4).

        swipl outils/sortie/fusion_rangs.pl --passe1 S1.jsonl --k1 K1 [--passe2 S2.jsonl --k2 K2] --sortie F.jsonl --rapport R.json

    K1 et K2 sont les dossiers de sortie de oedipamaas/k/construire.pl des K des deux passes (--k2 si et seulement si --passe2) ;
    seul leur manifeste.pl est lu, comme des termes, sans charger K (version_de_k/6 de commun_k recalcule la version de K).
    Sans --passe2, la sortie est la passe 1, chaque code de rang 1, avec versions.rangs.passe_2 = null et second_rang
    « non_calcule ». Avec --passe2, versions.second_rang vaut « calcule » sur chaque document qui reçoit son rang 2, et
    « interrompu » sur ceux qui gardent les seuls codes de la passe 1 (documents_sans_rang_2).

    Aucun repli : chaque contrôle qui échoue est une erreur nommée fusion_rangs(Nom...) (code de sortie 1) et rien n'est écrit ;
    une erreur d'usage ou un fichier illisible donne le code 2 (un dossier de K sans manifeste.pl, ou au manifeste mal formé,
    est une erreur nommée, code 1 : aucun des termes exigés n'y est lu). Les contrôles :
      - le manifeste de chaque passe déclare, une seule fois chacun, regle_pivot_dbnary (une règle à deux rangs :
        pivot_sens_a_sens_0_2 ou pivot_sens_a_sens_0_2_2 ; la même dans les deux passes, contrôlé avec les entrées), le
        pivot_rang_2 de sa passe (cache en passe 1, visible_marque en passe 2), empreinte_k, k_nomme, mode et usage ; versions.k de
        chaque ligne de la passe est la version de K recalculée de ces quatre derniers termes, comme la commande la calcule
        (Révision 7, G5) ;
      - empreinte_k est le dernier terme du manifeste et l'empreinte des termes qui le précèdent, dont les deux ci-dessus et la
        somme de k.pl : elle est recalculée par connaissances_k:verifier_manifeste/1, la fonction même du chargeur (Révision 8) ;
        un manifeste retouché sans elle est refusé (manifeste_incoherent), et une empreinte recalculée change la version de K,
        que les lignes ne portent pas ;
      - avec une passe 2, les deux manifestes déclarent les mêmes entrées (Révision 7, G4) : empreinte_code, version_constructeur,
        version_specification, k_nomme, empreinte_jugements, mode, usage, ressource, licence, regle_passage, regle_statut,
        regle_exhaustivite, regle_pivot_dbnary, index, obligation, historique_aucun et fichier, égaux comme ensembles de termes, sauf le fichier de la
        configuration (voir memes_entrees/2) ; sinon erreur entrees_de_k_differentes ;
      - chaque ligne d'entrée est conforme au validateur, en protocole 1.8, raisonneur noyau-0.4, non déjà fusionnée ;
      - une passe n'est pas vide ; un identifiant de document n'y est pas répété ; un seul K par passe ;
      - chaque passe, la passe 1 comprise sans seconde passe, a versions.k_rangs = "publies" (Révision 3, F1) ;
      - avec une passe 2, les deux K ont des versions (empreinte comprise) différentes et le même versions.k_mode (F1, F2) ;
      - les deux passes ont le même code, la même base et les mêmes réglages : protocole, raisonneur, qualification et versions hors
        K (k, k_mode, k_rangs, second_rang, langues) ; le commit n'est pas écrit dans la sortie : versions.moteur, noyau et regles (l'empreinte
        des sources exécutées) le remplacent ;
      - le même corpus : les mêmes identifiants de document, et, pour un document sans erreur des deux côtés, la même langue, le même
        genre, le même ancrage, le même mode strict, la même déclaration et la même figure ;
      - avec une passe 2, aucune sortie filtrée par l'option usages (un code omis de la passe 1 passerait pour absent) ;
      - tout code et toute preuve de la passe 1, acceptée ou non, sont de rang 1 (Révision 4, F1) : preuves des codes et
        preuves d'avant interruption ;
      - tout code ajouté de la passe 2 qui a une preuve acceptée y a usage.rang = 2 (sans
        preuve acceptée, la fusion écrit usage.rang = 2 et le rapport compte le code à part) ;
      - chaque ligne de la passe 1 a versions.second_rang « non_calcule », chaque ligne de la passe 2 « passage_unique »
        (protocole 1.8), contrôlé après les autres contrôles des passes, pour que chacun garde son erreur propre ;
      - chaque document fusionné est conforme au validateur 1.8.
    Un document interrompu (au sens décisionnel : interruption non nulle) ou en erreur dans l'une des passes garde les seuls codes
    de la passe 1 et figure au rapport (documents_sans_rang_2). Une nécessaire interrompue (complet_diagnostic) n'est pas une
    interruption : les codes ajoutés la portent. Deux comptes séparés (Révision 4, F3) : necessaires_interrompues reste celui de la
    passe 1 ; les codes ajoutés dont la nécessaire est interrompue sont comptés dans versions.rangs.necessaires_interrompues_rang_2 ;
    complet_diagnostic et interruption_diagnostique suivent la somme des deux.
    Condition d'emploi (F4) : la passe 1 est le K de règle 0.2 (ou 0.2.2) sans les sens de second rang, la passe 2 le même K marqué. La
    règle, le sort du rang 2 et les entrées sont contrôlés par les manifestes ; l'outil ne contrôle pas une différence de
    configuration qui ne lit aucun fichier et ne change aucun terme comparé (empreinte_configuration diffère nécessairement).
    Les empreintes ne sont pas une authentification : un manifeste réécrit avec son empreinte recalculée et des sorties accordées
    à lui (versions.k réécrit, ou commande exécutée sur ce manifeste) n'est pas détecté. k.pl n'est pas relu : la commande a
    contrôlé sa somme contre le manifeste au chargement.
    Mémoire : une sortie réelle dépasse la pile (quelques Mo par document). Les entrées sont lues deux fois : d'abord un résumé par
    ligne (les contrôles entre les passes), puis un document à la fois pour la fusion, écrite au fil de l'eau dans un fichier
    « .partiel », renommé après le dernier contrôle et supprimé sinon. */
:- module(fusion_rangs, [ fusionner/6 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(json)).
:- use_module(library(aggregate)).
:- use_module(library(ordsets)).
:- use_module(library(pairs)).
:- use_module(library(yall)).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle/json_fixe', P), use_module(P, [json_fixe_ecrire/3]).
:- use_module(library(readutil)).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle/protocole', P), use_module(P, [valider_sortie/2]).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle/categories', P), use_module(P, [categorie_fusionnee/2]).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/k/lire_k', P), use_module(P, [lire_fichier_k/3]).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/k/commun_k', P), use_module(P, [version_de_k/6]).
% le code du chargeur seul, pour verifier_manifeste/1 (non exportée) : aucun K n'est chargé
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/k/connaissances_k', P), use_module(P, []).
:- initialization(main, main).

:- multifile prolog:message//1.
prolog:message(error(fusion_rangs(E), _)) --> [ 'fusion_rangs : ~q'-[E] ].

usage_de_la_commande('usage : swipl outils/sortie/fusion_rangs.pl --passe1 S1.jsonl --k1 DOSSIER [--passe2 S2.jsonl --k2 DOSSIER] --sortie F.jsonl --rapport R.json').

main :-
    set_stream(user_error, encoding(utf8)),
    current_prolog_flag(argv, Argv),
    (   options(Argv, Opts), memberchk(passe1-P1, Opts), memberchk(k1-K1, Opts), memberchk(sortie-S, Opts),
        memberchk(rapport-R, Opts), seconde_passe(Opts, P2, K2)
    ->  true
    ;   usage_de_la_commande(U), format(user_error, "~w~n", [U]), halt(2)
    ),
    catch(fusionner(P1, K1, P2, K2, S, R), error(fusion_rangs(E), C),
          ( print_message(error, error(fusion_rangs(E), C)), halt(1) )).

% --passe2 et --k2 vont ensemble : les deux ou aucune
seconde_passe(Opts, P2, K2) :-
    (   memberchk(passe2-P2, Opts)
    ->  memberchk(k2-K2, Opts)
    ;   \+ memberchk(k2-_, Opts), P2 = aucune, K2 = aucun
    ).

% les six options, chacune au plus une fois ; une autre forme échoue (message d'usage)
options(Argv, Opts) :-
    paires(Argv, Opts),
    pairs_keys(Opts, Ks), sort(Ks, Sans), same_length(Ks, Sans).
paires([], []).
paires([O, V|R], [N-V|Ps]) :-
    memberchk(O-N, ['--passe1'-passe1, '--k1'-k1, '--passe2'-passe2, '--k2'-k2, '--sortie'-sortie, '--rapport'-rapport]),
    paires(R, Ps).

erreur(E) :- throw(error(fusion_rangs(E), _)).

% fusionner(+Passe1, +K1, +Passe2OuAucune, +K2OuAucun, +Sortie, +Rapport) : les chemins des fichiers et des dossiers de K ;
% Passe2 = aucune et K2 = aucun sans seconde passe
fusionner(F1, D1, F2, D2, Sortie, Rapport) :-
    must_be(atom, F1), must_be(atom, D1), must_be(atom, F2), must_be(atom, D2), must_be(atom, Sortie), must_be(atom, Rapport),
    manifeste_de(passe_1, D1, M1),
    ( F2 == aucune -> M2 = aucun ; manifeste_de(passe_2, D2, M2), memes_entrees(M1, M2) ),
    resumer_passe(passe_1, F1, L1s),
    ( F2 == aucune -> L2s = aucune ; resumer_passe(passe_2, F2, L2s) ),
    controler(M1, L1s, M2, L2s),
    passe_de(L1s, K1),
    ( L2s == aucune -> K2 = null ; passe_de(L2s, K2) ),
    Rangs = _{passe_1: K1, passe_2: K2},
    atom_concat(Sortie, '.partiel', Partiel),
    catch(ecrire_la_fusion(F1, F2, Partiel, Rangs, L1s, L2s, Bilans), E,
          ( ( exists_file(Partiel) -> delete_file(Partiel) ; true ), throw(E) )),
    rename_file(Partiel, Sortie),
    aggregate_all(sum(A), member(b(A, _, _, _), Bilans), N1),
    aggregate_all(sum(B), member(b(_, B, _, _), Bilans), N2),
    aggregate_all(sum(C), member(b(_, _, C, _), Bilans), NS),
    findall(E, ( member(b(_, _, _, Es), Bilans), member(E, Es) ), Ecartes),
    length(L1s, N),
    ( F2 == aucune -> P2 = null ; atom_string(F2, P2) ),
    atom_string(F1, P1), atom_string(Sortie, SortieS),
    R = _{passe_1: P1, passe_2: P2, sortie: SortieS, versions_rangs: Rangs, documents: N, codes_rang_1: N1, codes_rang_2: N2,
          codes_rang_2_sans_preuve_acceptee: NS, documents_sans_rang_2: Ecartes, manifestes: _{passe_1: C1, passe_2: C2}},
    cite(M1, C1), cite(M2, C2),
    setup_call_cleanup(open(Rapport, write, O, [encoding(utf8)]), ( json_fixe_ecrire(O, R, [width(80)]), nl(O) ), close(O)).

% --- Les manifestes de K ---------------------------------------------------------------------------------------------

% manifeste_de(+Passe, +Dossier, -Manifeste) : m(Fichier, Empreinte, VersionDeK, Termes), après le contrôle de la règle du pivot et
% du sort du rang 2 ; le manifeste est lu comme des termes (lire_k), K n'est pas chargé. VersionDeK est celle que la commande écrit
% dans versions.k (connaissances_k:charger/1 : version_de_k/6, écrite par ~w)
manifeste_de(Passe, Dossier, m(Fichier, H, Version, Termes)) :-
    directory_file_path(Dossier, 'manifeste.pl', Fichier),
    ( exists_file(Fichier) -> true ; erreur(manifeste_absent(Passe, Fichier)) ),
    catch(lire_fichier_k(Fichier, manifeste, Termes), error(k_lecture(_, _, Detail), _),
          erreur(manifeste_illisible(Passe, Fichier, Detail))),
    attendu_du_manifeste(Passe, Rang2),
    valeur_du_manifeste(Passe, Fichier, Termes, regle_pivot_dbnary, Regle0),
    % une règle à deux rangs ; que ce soit la même dans les deux passes est contrôlé par memes_entrees/2
    (   regle_a_deux_rangs(Regle0) -> true
    ;   erreur(manifeste_inattendu(Passe, Fichier, regle_pivot_dbnary(Regle0), attendu(pivot_sens_a_sens_0_2)))
    ),
    valeur_du_manifeste(Passe, Fichier, Termes, pivot_rang_2, Rang20),
    ( Rang20 == Rang2 -> true ; erreur(manifeste_inattendu(Passe, Fichier, pivot_rang_2(Rang20), attendu(Rang2))) ),
    valeur_du_manifeste(Passe, Fichier, Termes, empreinte_k, H),
    valeur_du_manifeste(Passe, Fichier, Termes, mode, Mode),
    valeur_du_manifeste(Passe, Fichier, Termes, usage, Usage),
    terme_du_manifeste(Passe, Fichier, Termes, k_nomme(NomK, _, _, _, Perimetre, _)),
    % après les contrôles terme à terme, pour que chacun garde son erreur propre
    manifeste_de_son_empreinte(Passe, Fichier, Termes),
    version_de_k(NomK, H, Mode, Perimetre, Usage, V),
    format(string(Version), "~w", [V]).
attendu_du_manifeste(passe_1, cache).
attendu_du_manifeste(passe_2, visible_marque).
regle_a_deux_rangs(pivot_sens_a_sens_0_2).
regle_a_deux_rangs(pivot_sens_a_sens_0_2_2).
% Révision 8 : le manifeste est celui de sa propre empreinte, comme le chargeur l'exige
manifeste_de_son_empreinte(Passe, Fichier, Termes) :-
    catch(connaissances_k:verifier_manifeste(Termes), error(k_lecture(_, manifeste, Detail), _),
          erreur(manifeste_incoherent(Passe, Fichier, Detail))).
% le terme du manifeste de ce foncteur, présent une seule fois : absent (un K antérieur aux rangs) ou répété, aucun choix n'est fait
terme_du_manifeste(Passe, Fichier, Termes, Terme) :-
    functor(Terme, Nom, Arite),
    functor(Modele, Nom, Arite),
    findall(Modele, member(Modele, Termes), Ts),
    (   Ts = [Terme] -> true
    ;   Ts == [] -> erreur(manifeste_sans_terme(Passe, Fichier, Nom/Arite))
    ;   erreur(manifeste_terme_repete(Passe, Fichier, Nom/Arite))
    ).
valeur_du_manifeste(Passe, Fichier, Termes, Nom, Valeur) :-
    Terme =.. [Nom, Valeur],
    terme_du_manifeste(Passe, Fichier, Termes, Terme).

% G4 : les deux K sont construits sur les mêmes entrées. Les termes de chaque foncteur, comparés comme des ensembles. Les comptes,
% anomalies, signalements, violations, sorties, hors_extraction, empreinte_k, empreinte_configuration et pivot_rang_2 ne sont pas
% comparés
entree_de_k(empreinte_code/1).
entree_de_k(version_constructeur/1).
entree_de_k(version_specification/1).
entree_de_k(k_nomme/6).
entree_de_k(empreinte_jugements/1).
entree_de_k(mode/1).
entree_de_k(usage/1).
entree_de_k(ressource/6).
entree_de_k(licence/5).
entree_de_k(regle_passage/7).
entree_de_k(regle_statut/3).
entree_de_k(regle_exhaustivite/7).
entree_de_k(regle_pivot_dbnary/1).
entree_de_k(index/4).
entree_de_k(obligation/2).
entree_de_k(historique_aucun/1).

memes_entrees(m(_, _, _, T1), m(_, _, _, T2)) :-
    forall(entree_de_k(Nom/Arite), memes_termes(Nom/Arite, T1, T2)),
    fichiers_de(T1, Red1, Autres1), fichiers_de(T2, Red2, Autres2),
    ( Autres1 == Autres2 -> true ; entrees_differentes(Autres1, Autres2) ),
    fichiers_de_redaction(Red1, Red2).

memes_termes(Nom/Arite, T1, T2) :-
    termes_de(Nom/Arite, T1, E1), termes_de(Nom/Arite, T2, E2),
    ( E1 == E2 -> true ; entrees_differentes(E1, E2) ).
termes_de(Nom/Arite, Termes, Ensemble) :-
    functor(Modele, Nom, Arite),
    findall(Modele, member(Modele, Termes), Ts),
    sort(Ts, Ensemble).
% les fichiers lus, ceux de la ressource « redaction » (la configuration et les jugements) à part
fichiers_de(Termes, Redaction, Autres) :-
    termes_de(fichier/5, Termes, Fs),
    partition([fichier(_, R, _, _, _)]>>(R == redaction), Fs, Redaction, Autres).

% Le fichier de la configuration est le seul qui diffère. Le manifeste ne le désigne pas (construire.pl écrit la configuration et les
% jugements sous la même forme, fichier(Id, redaction, Base, Empreinte, N), et empreinte_configuration porte sur les termes, pas sur
% le fichier) ; mais les configurations des deux passes diffèrent nécessairement, leurs pivot_rang_2 étant différents (contrôlé
% ci-dessus) : la configuration est donc parmi les fichiers de rédaction propres à chaque passe. Il y en a au plus un de chaque côté,
% et autant des deux côtés ; au-delà, un autre fichier diffère aussi
fichiers_de_redaction(Red1, Red2) :-
    ord_subtract(Red1, Red2, Seuls1), ord_subtract(Red2, Red1, Seuls2),
    length(Seuls1, N1), length(Seuls2, N2),
    ( N1 =:= N2, N1 =< 1 -> true ; erreur(entrees_de_k_differentes(passe_1(Seuls1), passe_2(Seuls2))) ).

% l'erreur cite les termes propres à chaque passe, le premier en tête
entrees_differentes(E1, E2) :-
    ord_subtract(E1, E2, Seuls1), ord_subtract(E2, E1, Seuls2),
    erreur(entrees_de_k_differentes(passe_1(Seuls1), passe_2(Seuls2))).

% chaque ligne de la passe est celle du K du manifeste : versions.k est la version recalculée
lignes_du_manifeste(Passe, m(Fichier, _, Version, _), Ls) :-
    maplist(ligne_du_manifeste(Passe, Fichier, Version), Ls).
ligne_du_manifeste(Passe, Fichier, Version, R) :-
    get_dict(version, R, V),
    (   V == Version -> true
    ;   get_dict(document, R, Id), erreur(version_de_k_differente_du_manifeste(Passe, Id, Fichier, attendu(Version), versions_k(V)))
    ).

% la citation d'un manifeste au rapport
cite(aucun, null).
cite(m(Fichier, H, _, _), _{chemin: C, empreinte_k: E}) :- atom_string(Fichier, C), atom_string(H, E).

% --- La lecture : chaque ligne est contrôlée à la frontière ------------------------------------------------------------

% resumer_passe(+Passe, +Fichier, -Resumes) : un résumé par ligne ; la ligne elle-même n'est pas gardée en mémoire
resumer_passe(Passe, F, Rs) :-
    setup_call_cleanup(open(F, read, I, [encoding(utf8)]), lire_lignes(I, Passe, 1, Rs), close(I)),
    ( Rs == [] -> erreur(passe_vide(Passe, F)) ; true ).

% findall/3 rend la mémoire de la ligne après son résumé
lire_lignes(I, Passe, N, Rs) :-
    findall(X, lire_une(I, Passe, N, X), [X0]),
    (   X0 == fin -> Rs = []
    ;   Rs = [X0|Reste], N1 is N + 1, lire_lignes(I, Passe, N1, Reste)
    ).

lire_une(I, Passe, N, X) :-
    stream_property(I, position(Pos)),
    read_line_to_string(I, S),
    (   S == end_of_file -> X = fin
    ;   ligne(Passe, N, S, L), resume(Pos, L, X)
    ).

ligne(Passe, N, S, L) :-
    (   catch(atom_json_dict(S, L, []), error(syntax_error(_), _), fail), is_dict(L) -> true
    ;   erreur(ligne_illisible(Passe, N))
    ),
    valider_sortie(L, Es),
    ( Es = [E|_] -> erreur(ligne_non_conforme(Passe, N, E)) ; true ),
    (   get_dict(protocole, L, P), memberchk(P, ["1.8", "1.9", "1.10", "1.11"]), get_dict(raisonneur, L, "noyau-0.4"), get_dict(versions, L, V), is_dict(V)
    ->  true
    ;   erreur(ligne_hors_protocole_1_8_du_noyau(Passe, N))
    ),
    ( get_dict(rangs, V, _) -> erreur(passe_deja_fusionnee(Passe, N)) ; true ).

% ce que les contrôles entre les passes lisent d'une ligne
resume(Pos, L, r{position: Pos, document: Id, hors_k: H, k: K, version: Version, second_rang: Second, filtree: Filtree,
                 sans_erreur: SansErreur, entrees: Entrees, rang_2_visible: Non}) :-
    get_dict(document, L, Id),
    hors_k(L, H), k_de(L, K),
    get_dict(versions, L, V), get_dict(k, V, Version), get_dict(second_rang, V, Second),
    ( get_dict(usages_filtres, L, _) -> Filtree = true ; Filtree = false ),
    ( get_dict(erreur, L, null) -> SansErreur = true ; SansErreur = false ),
    findall(Champ-X, ( member(Champ, [declarations, figure, lecture_genre, lecture_ancrage, lecture_strict, langues]),
                       entree(Champ, L, X) ), Entrees),
    codes_de(L, Cs),
    rang_2_visible(L, Cs, Non).

% F1 : ce qu'une ligne montre d'une relation de second rang : un code, sinon une preuve (acceptée ou non), sinon rien
rang_2_visible(L, Cs, Vu) :-
    (   member(C, Cs), \+ rang(C, 1) -> get_dict(notation, C, N), Vu = code(N)
    ;   preuve_de(L, Cs, N, P), \+ get_dict(rang, P, 1) -> Vu = preuve(N)
    ;   Vu = aucun
    ).
% toutes les preuves écrites d'une ligne : celles des codes, puis celles d'avant interruption (diagnostic)
preuve_de(_, Cs, N, P) :-
    member(C, Cs), get_dict(notation, C, N), get_dict(satisfaction, C, S), get_dict(preuves, S, Ps), member(P, Ps).
preuve_de(L, _, N, P) :-
    get_dict(diagnostic, L, D), is_dict(D), get_dict(preuves_avant_interruption, D, Es), is_list(Es),
    member(E, Es), get_dict(notation, E, N), get_dict(preuves, E, Ps), member(P, Ps).

% --- Les contrôles entre les passes ------------------------------------------------------------------------------------

controler(M1, L1s, M2, L2s) :-
    L1s = [Premiere|_], Ref = Premiere.hors_k,
    maplist(memes_reglages(passe_1, Ref), L1s),
    un_seul_k(passe_1, L1s),
    rangs_publies(passe_1, Premiere),
    lignes_du_manifeste(passe_1, M1, L1s),
    identifiants(passe_1, L1s, Ids1, Nuls1),
    maplist(passe_1_de_rang_1, L1s),
    (   L2s == aucune -> true
    ;   maplist(memes_reglages(passe_2, Ref), L2s),
        un_seul_k(passe_2, L2s),
        L2s = [Seconde|_],
        rangs_publies(passe_2, Seconde),
        lignes_du_manifeste(passe_2, M2, L2s),
        k_compatibles(Premiere, Seconde),
        identifiants(passe_2, L2s, Ids2, Nuls2),
        (   Ids1 == Ids2, Nuls1 == Nuls2 -> true
        ;   ord_subtract(Ids1, Ids2, Seuls1), ord_subtract(Ids2, Ids1, Seuls2),
            erreur(corpus_different(seulement_passe_1(Seuls1), seulement_passe_2(Seuls2), sans_id(Nuls1, Nuls2)))
        ),
        maplist(non_filtree(passe_1), L1s),
        maplist(non_filtree(passe_2), L2s),
        maplist(meme_document(L2s), L1s)
    ),
    % M3 (protocole 1.8), après les contrôles précédents : le mode que chaque passe déclare
    maplist(second_rang_de_la_passe(passe_1, "non_calcule"), L1s),
    ( L2s == aucune -> true ; maplist(second_rang_de_la_passe(passe_2, "passage_unique"), L2s) ).

% la passe 1 est le mode opérationnel (K au pivot_rang_2 cache), la passe 2 un passage unique sur le K marqué
second_rang_de_la_passe(Passe, Attendu, Resume) :-
    get_dict(second_rang, Resume, S),
    (   S == Attendu -> true
    ;   get_dict(document, Resume, Id), erreur(second_rang_inattendu(Passe, Id, second_rang(S), attendu(Attendu)))
    ).

% tout ce qui décrit le chemin hors K (la langue est par document : meme_document/2)
hors_k(L, H) :-
    get_dict(versions, L, V0),
    foldl(sans_cle, [k, k_mode, k_rangs, second_rang, langues], V0, V),
    get_dict(qualification, L, Q), get_dict(protocole, L, P), get_dict(raisonneur, L, R),
    H = V.put(_{protocole: P, raisonneur: R, qualification: Q}).
sans_cle(K, D0, D) :- ( del_dict(K, D0, _, D1) -> D = D1 ; D = D0 ).

memes_reglages(Passe, Ref, Resume) :-
    H = Resume.hors_k,
    (   H == Ref -> true
    ;   dict_pairs(H, _, Ps), dict_pairs(Ref, _, Rs), pairs_keys(Ps, K1), pairs_keys(Rs, K2),
        append(K1, K2, Ks0), sort(Ks0, Ks),
        member(K, Ks), valeur(K, H, V), valeur(K, Ref, VRef), V \== VRef
    ->  erreur(passes_incompatibles(Passe, Resume.document, K, V, attendu(VRef)))
    ;   erreur(passes_incompatibles(Passe))
    ).
valeur(K, D, V) :- ( get_dict(K, D, V0) -> V = V0 ; V = absent ).

k_de(L, k(K, M, R)) :- get_dict(versions, L, V), valeur(k, V, K), valeur(k_mode, V, M), valeur(k_rangs, V, R).
un_seul_k(Passe, Ls) :-
    maplist([R, K]>>get_dict(k, R, K), Ls, Ks0), sort(Ks0, Ks),
    ( Ks = [_] -> true ; erreur(plusieurs_k_dans_une_passe(Passe, Ks)) ).
passe_de([R|_], K) :- get_dict(version, R, K).

% F1 : une passe dont le K ne publie pas les rangs n'est pas une des deux passes. Cela ne refuse que l'adaptateur historique (tout K
% compilé publie) : ce sont les manifestes qui distinguent les passes (manifeste_de/3)
rangs_publies(Passe, Resume) :-
    get_dict(k, Resume, k(_, _, Publication)),
    ( Publication == "publies" -> true ; erreur(rangs_non_publies(Passe, Publication)) ).

% F2 puis F1 : même mode de K, et deux K distincts (versions.k porte l'empreinte du manifeste)
k_compatibles(Premiere, Seconde) :-
    get_dict(k, Premiere, k(K1, M1, _)), get_dict(k, Seconde, k(K2, M2, _)),
    ( M1 == M2 -> true ; erreur(modes_de_k_differents(passe_1(M1), passe_2(M2))) ),
    ( K1 \== K2 -> true ; erreur(meme_k_dans_les_deux_passes(K1)) ).

% les identifiants (ordonnés, sans répétition : une répétition est une erreur) et le nombre de lignes sans identifiant (document null)
identifiants(Passe, Ls, Ids, Nuls) :-
    findall(Id, ( member(L, Ls), get_dict(document, L, Id), Id \== null ), Tous),
    msort(Tous, Tries),
    ( append(_, [X, Y|_], Tries), X == Y -> erreur(document_repete(Passe, X)) ; Ids = Tries ),
    length(Ls, N), length(Tous, M), Nuls is N - M.

non_filtree(Passe, R) :-
    ( get_dict(filtree, R, true) -> get_dict(document, R, Id), erreur(sortie_filtree_par_usages(Passe, Id)) ; true ).

% le résumé de la passe 2 du même document ; aucun pour une ligne sans identifiant (toujours en erreur)
jumelle(L2s, R1, R2) :-
    get_dict(document, R1, Id), Id \== null,
    member(R2, L2s), get_dict(document, R2, Id2), Id2 == Id, !.

meme_document(L2s, R1) :-
    (   jumelle(L2s, R1, R2), get_dict(sans_erreur, R1, true), get_dict(sans_erreur, R2, true)
    ->  get_dict(document, R1, Id), get_dict(entrees, R1, E1), get_dict(entrees, R2, E2),
        maplist(meme_entree(Id), E1, E2)
    ;   true
    ).
meme_entree(Id, Champ-V1, Champ-V2) :- ( V1 == V2 -> true ; erreur(document_different(Id, Champ, V1, V2)) ).
entree(declarations, L, V) :- !, valeur(declarations, L, V).
entree(figure, L, V) :- !, valeur(figure, L, V).
entree(langues, L, V) :- !, get_dict(versions, L, Vs), valeur(langues, Vs, V).
entree(Champ, L, V) :-
    atom_concat(lecture_, K, Champ),
    ( get_dict(lecture, L, Lec) -> valeur(K, Lec, V) ; V = absent ).

codes_de(L, Cs) :- ( get_dict(codes, L, Cs0), is_list(Cs0) -> Cs = Cs0 ; Cs = [] ).

passe_1_de_rang_1(R) :-
    get_dict(document, R, Id), get_dict(rang_2_visible, R, Vu), rang_1_seul(Vu, Id).
rang_1_seul(aucun, _).
rang_1_seul(code(N), Id) :- erreur(passe_1_avec_code_de_rang_2(Id, N)).
rang_1_seul(preuve(N), Id) :- erreur(passe_1_avec_preuve_de_rang_2(Id, N)).
rang(C, R) :- get_dict(usage, C, U), get_dict(rang, U, R).

preuve_acceptee(C) :-
    get_dict(satisfaction, C, S), get_dict(preuves, S, Ps),
    member(P, Ps), get_dict(verificateur, P, "accepte"), !.

% --- La fusion ----------------------------------------------------------------------------------------------------------

% ecrire_la_fusion(+Passe1, +Passe2OuAucune, +Partiel, +Rangs, +Resumes1, +Resumes2, -Bilans) : une ligne écrite par ligne de la passe 1,
% dans l'ordre ; Bilans : par document, b(CodesDeRang1, CodesDeRang2, DontSansPreuveAcceptee, SansRang2)
ecrire_la_fusion(F1, F2, Partiel, Rangs, L1s, L2s, Bilans) :-
    setup_call_cleanup(
        ( open(F1, read, I1, [encoding(utf8)]), ( F2 == aucune -> I2 = aucune ; open(F2, read, I2, [encoding(utf8)]) ),
          open(Partiel, write, O, [encoding(utf8)]) ),
        maplist(fusionner_et_ecrire(I1, I2, O, Rangs, L2s), L1s, Bilans),
        ( close(O), close(I1), ( I2 == aucune -> true ; close(I2) ) )).

fusionner_et_ecrire(I1, I2, O, Rangs, L2s, R1, Bilan) :-
    findall(B, fusion_d_un_document(I1, I2, O, Rangs, L2s, R1, B), [Bilan]).

fusion_d_un_document(I1, I2, O, Rangs, L2s, R1, b(N1, N2, NS, Sans)) :-
    relire(I1, R1, L1),
    (   L2s \== aucune, jumelle(L2s, R1, R2) -> relire(I2, R2, L2) ; L2 = aucune ),
    fusionner_document(Rangs, I2, L1, L2, L, Sans),
    controler_fusion(L),
    codes_de(L, Cs),
    aggregate_all(count, ( member(C, Cs), rang(C, 1) ), N1),
    aggregate_all(count, ( member(C, Cs), rang(C, 2) ), N2),
    aggregate_all(count, ( member(C, Cs), rang(C, 2), \+ preuve_acceptee(C) ), NS),
    json_fixe_ecrire(O, L, [width(0)]), nl(O).

% la ligne déjà contrôlée, relue à sa position
relire(I, R, L) :-
    set_stream_position(I, R.position),
    read_line_to_string(I, S),
    atom_json_dict(S, L, []).

% fusionner_document(+Rangs, +FluxDePasse2, +LigneDePasse1, +LigneDePasse2, -Ligne, -SansRang2) : SansRang2 : [] ou [_{document, motifs}]
fusionner_document(Rangs, I2, L1, L2, L, Sans) :-
    (   I2 == aucune -> L0 = L1, K = 0, Sans = []
    ;   motifs(L1, L2, Motifs),
        (   Motifs == []
        ->  ( L2 == aucune -> erreur(ligne_sans_identifiant_ni_erreur) ; true ),
            ajouter_le_rang_2(L1, L2, L0, K), Sans = []
        ;   get_dict(document, L1, Id), L0 = L1, K = 0, Sans = [_{document: Id, motifs: Motifs}]
        )
    ),
    get_dict(versions, L0, V),
    % M3 : sans passe 2, « non_calcule » ; avec, « calcule » si le document reçoit son rang 2, « interrompu » s'il est au rapport
    % (documents_sans_rang_2 : interrompu ou en erreur dans l'une des passes)
    (   I2 == aucune -> Second = "non_calcule"
    ;   Sans == [] -> Second = "calcule"
    ;   Second = "interrompu"
    ),
    L1f = L0.put(versions, V.put(_{rangs: Rangs.put(necessaires_interrompues_rang_2, K), second_rang: Second})),
    recategoriser(L1f, L).

% 1.10 et 1.11 : la catégorie de chaque code, d'après ses champs fusionnés (une ligne en erreur n'a pas de codes : inchangée)
recategoriser(L0, L) :-
    (   memberchk(L0.protocole, ["1.10", "1.11"]), get_dict(codes, L0, Cs0), is_list(Cs0)
    ->  maplist(recategoriser_un_code, Cs0, Cs),
        L = L0.put(codes, Cs)
    ;   L = L0
    ).
% un prédicat nommé : une notation de dict dans le corps d'une lambda serait évaluée avant l'appel, le code encore libre
recategoriser_un_code(C0, C) :- categorie_fusionnee(C0, Cat), put_dict(categorie, C0, Cat, C).

% sans jumelle, la ligne est sans identifiant (document null : une ligne d'entrée illisible, en erreur)
motifs(L1, L2, Ms) :-
    findall(_{passe: P, motif: M}, ( member(P-L, ["passe_1"-L1, "passe_2"-L2]), L \== aucune, motif(L, M) ), Ms).
motif(L, M) :-
    (   \+ get_dict(erreur, L, null) -> M = "erreur"
    ;   \+ get_dict(interruption, L, null) -> M = "interrompu"
    ).

% ajouter_le_rang_2(+LigneDePasse1, +LigneDePasse2, -Ligne, -Interrompus) : Interrompus : les codes ajoutés dont la nécessaire est
% interrompue
ajouter_le_rang_2(L1, L2, L, K) :-
    codes_de(L1, C1), codes_de(L2, C2),
    maplist([C, N]>>get_dict(notation, C, N), C1, N1),
    exclude(code_parmi(N1), C2, Ajout0),
    get_dict(document, L1, Id),
    maplist(de_rang_2(Id), Ajout0, Ajout),
    append(C1, Ajout, Codes),
    aggregate_all(count, ( member(C, Ajout), get_dict(complet_diagnostic, C, false) ), K),
    diagnostic_du_fusionne(K, L1, L2, L3),
    L = L3.put(codes, Codes).
code_parmi(Notations, C) :- get_dict(notation, C, N), memberchk(N, Notations).

% E3 : un code absent de la passe 1 est de rang 2 (le rang est celui de la passe). S'il a une preuve acceptée, la passe 2 doit
% l'établir elle-même de rang 2 ; sinon la fusion écrit le rang (le calcul d'un passage unique donne 1 à un tel code)
de_rang_2(Id, C0, C) :-
    (   preuve_acceptee(C0)
    ->  (   rang(C0, 2) -> C = C0
        ;   get_dict(notation, C0, N), ( rang(C0, R) -> true ; R = absent ),
            erreur(code_absent_de_la_passe_1_sans_usage_rang_2(Id, N, R))
        )
    ;   get_dict(usage, C0, U), C = C0.put(usage, U.put(rang, 2))
    ).

% F3 : complet_diagnostic et interruption_diagnostique suivent la somme des nécessaires interrompues des deux comptes ;
% necessaires_interrompues reste celui de la passe 1 (0 si elle n'en a aucune), l'autre est versions.rangs.necessaires_interrompues_rang_2
diagnostic_du_fusionne(0, L1, _, L1) :- !.
diagnostic_du_fusionne(_, L1, L2, L) :-
    get_dict(interruption_diagnostique, L2, I2), get_dict(interruption_diagnostique, L1, I1),
    (   I1 == null -> N = 0, Cause = I2.cause
    ;   N = I1.necessaires_interrompues, ( I2.cause == "delai" -> Cause = "delai" ; Cause = I1.cause )
    ),
    L = L1.put(_{complet_diagnostic: false, interruption_diagnostique: _{cause: Cause, necessaires_interrompues: N}}).

% le document fusionné, tel que le relira un client, passe le validateur 1.8
controler_fusion(L) :-
    with_output_to(string(S), ( current_output(O), json_write_dict(O, L, [width(0)]) )),
    atom_json_dict(S, L1, []),
    valider_sortie(L1, Es),
    ( Es = [E|_] -> get_dict(document, L, Id), erreur(fusion_non_conforme(Id, E)) ; true ).
