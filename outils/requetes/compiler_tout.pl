/*  Compile en requêtes (requetes_iconclass.pl) toutes les notations de la base, dans les deux langues, en parallèle.
        swipl outils/requetes/compiler_tout.pl BASE [LIMITE] [--sans-registre] [--coordination-classes]
    Écrit BASE/requetes_index.pl : requete_compilee(N, Langue, Type, Suff, Nec, Statut, Raisons, Famille)
    (LIMITE : les LIMITE premières notations seulement, pour mesurer le temps). Comptes par statut sur la sortie
    d'erreur, puis (F-28, R7 ; docs/RENFORCEMENT_SUFFISANTE.md) les comptes de « compilee » en deux parts, par langue : les
    équivalentes (sans note renforcee) et les renforcées (avec une note renforcee(_)), et les renforcées par règle ; la part renforcée
    s'affiche toujours, nulle comprise (le registre, renforcement.pl, est vide à ce jour). Le calcul est renforcement:comptes_de_compilee/2 (la part de chaque ligne : renforcement:part_compilee/2 ; l'affichage dit aussi le total).

    Les corrections conservatrices C1 à C7, C10 et C11 (et R1 à R5, C12, C13) sont dans requetes_iconclass:compiler/3 ; C8 et C9, qui
    comparent plusieurs compilations, sont appliquées ici, sur l'ensemble (fidelite:corriger_voisinage/2). Voir
    docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md. Sans morphologie la commande s'arrête (R5), elle ne produit pas d'index.
    La levée de la garde L11s (lot 1 : un verbe seul, evenement_sans_participant ; collision B4 décidée sur l'index complet) est faite par
    fidelite:corriger_voisinage/3, avant C8 et C9 (fidelite:lever_verbes_seuls/3), sur l'index complet seulement : avec LIMITE, pas de levée L11s, et un
    message sur la sortie d'erreur.

    C14 (défaut de la ressource ; § 8 du même document) vient ensuite, sur l'ensemble : fidelite:corriger_defauts/2, d'après
    BASE/defauts_ressource.pl (produit par outils/requetes/defauts_ressource.pl à partir du registre des défauts). Ce fichier est une
    entrée de l'index : il figure dans requetes_index.code.empreinte (entrées de la base), et un registre changé rend l'index périmé.
    Pas de repli silencieux : si BASE/defauts_ressource.pl manque, la commande s'arrête (existence_error(file, ...)), sauf si
    l'option --sans-registre est donnée : l'index est alors compilé sans C14, et le paramètre sans_registre est inscrit dans
    requetes_index.code.empreinte (la CI procède ainsi : le registre, CC0 comme Iconclass, n'a aucune entrée sur les extraits d'Iconclass
    de tests/donnees_ci ; outils/ci/construire_base_ci.sh). L'option est refusée si BASE/defauts_ressource.pl existe : une base ne dit pas
    à la fois « registre » et « sans registre ». Avec le registre, la version et le sha256 du registre sont dans BASE/defauts_ressource.pl
    (version_registre/2), qui est une entrée. Le relevé, UNE LIGNE PAR LIGNE D'INDEX : les lignes que le registre désigne, avec leur statut
    avant et après C14 (changées ou non), les lignes non désignées passées à partielle par S1 (defaut_de_ressource_importe), et les défauts
    en/fr qui ne désignent aucune ligne de l'index, est écrit dans BASE/requetes_index.defauts.tsv (un relevé : ce n'est une entrée de rien).

    Écrit aussi BASE/requetes_index.code.empreinte : le sha256 de l'index, de chaque fichier source du dépôt que ce programme a chargé
    et de chaque fichier de la base qu'il a lu (source_file/1, à la fin : socle/empreinte_code.pl). La commande refuse un index dont
    cette empreinte n'est pas celle du code qu'elle charge ni celle de ses entrées (libelles_lus.pl, definitions_index.pl…) : après
    toute modification de ces fichiers, reconstruire la chaîne (outils/base/reconstruire_chaine.pl ; docs/INSTALLATION.md).

    Lot 2 (C15 à C19 : négation de modificateur, génitif lu comme identité, absolue lue comme apposition, repère temporel perdu, adversaire mal rattaché ;
    docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 10) : fidelite:corriger_lot2/2, après C14, sur l'ensemble des lignes à suffisante (compilee,
    partielle, ou non_prise_en_charge qui a une requête : P-7), avec ou sans registre. Les comptes par raison sont sur la sortie d'erreur.

    Lot 3 (C20, C21 : relation_generalisee(Prep, lieu), relation_generalisee(Prep, instrument) ; § 11 du même document) : fidelite:corriger_lot3/2, après le lot 2, même règle.
    FCR (complement_non_represente(Mots) ; § 13 du même document) : fidelite:corriger_complements/2, après le lot 3 et, avec l'option, après la coordination
    des classes (ci-dessous), sur les lignes compilee (qui passent à partielle) et partielle (qui reçoivent la raison, pour information). L'ordre est :
    coordination, puis FCR, puis R3. Les comptes de FCR se font contre la liste qui le précède.
    Sortie d'erreur : l'état de l'interrupteur de C21 (fidelite:interrupteur_detecteur/2 : actif par défaut), les lignes d'avant qui passent de compilee à partielle (par détecteur et par
    langue), les lignes qui portent chaque raison (tous statuts), et les atomes dont la préposition source est introuvable (aucune raison ; fidelite:atomes_sans_preposition/2).

    Coordination des classes et des genres (docs/preuves/COORDINATION_DE_CLASSE.md) : OPTION --coordination-classes, DÉSACTIVÉE PAR DÉFAUT
    (socle/coordination_classes.pl ; BASE/definitions_index.pl doit avoir été construit avec le même réglage ; requetes_index.code.empreinte
    porte alors le paramètre coordination_classes). Avec elle seulement : après le lot 3, requetes_iconclass:corriger_coordination/3 applique la suffisante
    renforcée (note renforcee(coordination_de_classe)) et les raisons de la coordination, puis repasse C8 et C9 sur les suffisantes changées ; les raisons acquises avant restent.
    FCR vient ensuite, sur la suffisante finale, puis la désignation relationnelle (designation_relationnelle:corriger_designation_relationnelle/2 ;
    docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, § 17.5), qui ne change ni statut ni raison, puis R3 sur la liste finale.

    F-28 R3 : les raisons FINALES de chaque ligne (après C8, C9, C14, le lot 2, le lot 3, la coordination puis FCR) passent par renforcement:controler_compilations/1 AVANT l'ouverture
    de BASE/requetes_index.pl : une note renforcee(R) dont la règle n'est pas au registre est une erreur error(renforcement(regle_hors_registre(R)), _),
    la commande s'arrête et aucun fichier de l'index n'est écrit.  */
:- initialization(main, main).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(oedipamaas)).
:- use_module(socle(empreinte_code)).
:- use_module(socle(renforcement), []).
:- use_module(socle(designation_relationnelle), [corriger_designation_relationnelle/2]).
:- use_module(socle(requetes_iconclass), [corriger_coordination/3, corriger_identites/2]).
:- use_module(socle(coordination_classes), []).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(aggregate)).
:- use_module(library(filesex)).
:- use_module(library(solution_sequences)).
:- use_module(library(thread)).

main :-
    current_prolog_flag(argv, [Base|Opt0]),
    options(Opt0, Opt, Sans),
    controler_coordination_du_produit(Base, definitions_index),  % la coordination : le même réglage que les définitions
    verifier_registre(Base, Sans),                               % avant toute charge : l'erreur est immédiate
    renforcement:controler_registre,                             % R3 : le registre des règles de renforcement est contrôlé (vide : rien à lire)
    oedipamaas:charger_base(Base),
    forall(member(F, ['/ressources.qlf', '/libelles_lus', '/definitions_index']), ( atom_concat(Base, F, C), load_files(C, []) )),
    use_module(socle(requetes_iconclass)),
    ( Sans == true -> true ; charger_registre(Base) ),
    requetes_iconclass:controler_morphologie,                    % R5 : lève l'exception documentée si la morphologie manque
    findall(N-L, ( distinct(N, libelles_lus:partie(N, _, 1, _, _, _, _)), member(L, [en, fr]),
                   libelles_lus:partie(N, L, 1, _, _, _, _) ), Ps0),
    ( Opt = [Lim0|_] -> atom_number(Lim0, Lim), length(Ps, Lim), append(Ps, _, Ps0) ; Ps = Ps0 ),
    length(Ps, Total), format(user_error, "~d compilations~n", [Total]),
    get_time(T0),
    concurrent_maplist(compiler_un, Ps, Compilees),
    % sous l'option, les lignes que la coordination des classes change sont reprises sur l'union : les étapes d'ensemble décident sur elle
    (   coordination_classes:coordination_classes_active
    ->  concurrent_maplist(requetes_iconclass:version_union, Compilees, Cs0, Coordinations)
    ;   Cs0 = Compilees, Coordinations = aucune
    ),
    % C8 (collision de sœurs) et C9 (divergence des deux langues) : sur l'ensemble des compilations (fidelite.pl)
    % L11s (lot 1) : B4 se décide sur l'univers global : l'index COMPLET (Cs0, avant la levée : deux candidates se voient). Avec LIMITE l'index est
    % partiel : aucune levée L11s, et le cas est dit sur la sortie d'erreur (jamais en silence).
    (   Opt = [_|_]
    ->  Univers = indisponible,
        format(user_error, "LIMITE donnée : index partiel, la levée L11s du lot 1 n'est pas faite (B4 exige l'index complet)~n", [])
    ;   Univers = []
    ),
    fidelite:corriger_voisinage(Cs0, Univers, Cs1),
    % C14 (défaut de la ressource) : après C8 et C9, ligne par ligne ; sans registre déclaré, rien
    (   Sans == true -> Cs14 = Cs1 ; fidelite:corriger_defauts(Cs1, Cs14) ),
    % lot 2 (C15 à C19) : après C14, ligne par ligne, y compris sans registre (la décision ne dépend ni du registre ni des voisines)
    fidelite:corriger_lot2(Cs14, Cs2),
    % lot 3 (C20, C21) : après le lot 2, ligne par ligne, avec ou sans registre
    fidelite:corriger_lot3(Cs2, Cs3),
    % la coordination des classes (D1, étape 0), après toutes les étapes d'ensemble, sur la liste complète : la suffisante renforcée,
    % puis C8 et C9 une seconde fois ; aucune ligne n'y gagne « compilee ». Sans l'option, rien
    ( Coordinations == aucune -> Cs4 = Cs3 ; corriger_coordination(Cs3, Coordinations, Cs4) ),
    % FCR (un mot non représenté interdit compilee) : après la coordination, la suffisante est finale ; ligne par ligne, avec ou sans registre
    fidelite:corriger_complements(Cs4, Cs5),
    % la désignation relationnelle (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, § 17.5) : la dernière étape d'ensemble, APRÈS
    % toutes les corrections (coordination et FCR ne voient pas la branche) ; la liste contrôlée ci-dessous est celle qui est écrite
    corriger_designation_relationnelle(Cs5, Cs6),
    % DIS v0.2 : en dernier, après toutes les corrections d'ensemble : identite_non_etablie, et la ligne n'est pas compilee
    corriger_identites(Cs6, Cs),
    renforcement:controler_compilations(Cs),                     % F-28 R3 : les raisons FINALES, avant toute écriture de l'index (erreur : la commande s'arrête, rien n'est écrit)
    get_time(T1), Dt is T1 - T0, format(user_error, "~1f s~n", [Dt]),
    atom_concat(Base, '/requetes_index.pl', Sortie),
    setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
        ( format(S, ":- module(requetes_index, [requete_compilee/8]).~n:- encoding(utf8).~n", []),
          forall(member(C, Cs), ( C = compilation(A, B, T, Su, Ne, St, Rs, Fa),
                                  raisons_a_ecrire(Rs, RsEcrites),
                                  format(S, "requete_compilee(~q, ~q, ~q, ~q, ~q, ~q, ~q, ~q).~n", [A, B, T, Su, Ne, St, RsEcrites, Fa]) )) ),
        close(S)),
    % l'empreinte du code qui a compilé et de ses entrées : tout est chargé (le compilateur, ses modules, la commande qui charge la base)
    ( Opt = [Lim1|_] -> Params0 = [limite(Lim1)] ; Params0 = [] ),
    necessaire_separee:paliers_actifs(Paliers),                       % le palier de la nécessaire séparée (empreinte_code.pl) : écrit s'il n'est pas le défaut
    ( Paliers == [p1] -> Params1 = Params0 ; Params1 = [paliers(Paliers)|Params0] ),
    (   Sans == true -> Params2 = [sans_registre|Params1] ; Params2 = Params1 ),
    coordination_classes:parametres_de_coordination(Params2, Params),
    ecrire_empreinte_du_programme(Base, requetes_index, [], Params),
    findall(St, member(compilation(_, _, _, _, _, St, _, _), Cs), Sts), msort(Sts, Ss), clumped(Ss, Cl),
    format(user_error, "~w~n", [Cl]),
    renforcement:comptes_de_compilee(Cs, Comptes), renforcement:afficher_comptes_de_compilee(user_error, Comptes),   % R7
    findall(N-L, ( member(compilation(N, L, _, _, _, partielle, Rs, _), Cs), member(defaut_de_ressource(_), Rs) ), Ds),
    findall(N-L, ( member(compilation(N, L, _, _, _, partielle, Rs, _), Cs), member(defaut_de_ressource_importe(_), Rs) ), Is),
    length(Ds, ND), length(Is, NI), format(user_error, "C14 : ~d lignes portent defaut_de_ressource, ~d defaut_de_ressource_importe~n", [ND, NI]),
    forall(member(D-Ar, [negation_de_modificateur-1, genitif_lu_comme_identite-2, absolue_lue_comme_apposition-2, repere_temporel_perdu-1, adversaire_mal_rattache-2]),
           ( functor(Motif, D, Ar),
             aggregate_all(count, ( member(compilation(_, _, _, _, _, St, Rs, _), Cs), memberchk(St, [compilee, partielle, non_prise_en_charge]), memberchk(Motif, Rs) ), ND2),
             format(user_error, "lot 2 : ~d lignes portent ~w/~d~n", [ND2, D, Ar]) )),
    % P-9 : la trace comptée des atomes meme et contre/against que C16, C17 et C19 ne couvrent pas (variable sans position : variable d'aspect)
    fidelite:atomes_sans_position(Cs, SansPosition),
    format(user_error, "lot 2 : atomes sans position, non couverts par C16, C17 et C19 (genre-prefixe-nombre) : ~q~n", [SansPosition]),
    comptes_du_lot3(Cs2, Cs3),
    comptes_fcr(Cs4, Cs5),                                        % les listes juste avant et après FCR : après la coordination (Cs4 = Cs3 sans l'option)
    (   Sans == true -> true ; releve_des_defauts(Base, Cs1, Cs14, Opt) ).

% raisons_a_ecrire(+Raisons, -Ecrites) : SPEC_COMPLEMENT_NON_REPRESENTE.md, v0.7.1 (déterminisme) : les variables libres d'une raison (le contexte d'une
% exception : exception(E), detecteur_en_erreur(_, E)) sont nommées à l'écriture, sur une copie ; leur nom _NNNN viendrait de l'adresse du terme. Une
% raison sans variable s'écrit à l'identique.
raisons_a_ecrire(Raisons, Ecrites) :- copy_term(Raisons, Ecrites), numbervars(Ecrites, 0, _, [singletons(true)]).

% comptes_du_lot3(+ApresLot2, +ApresLot3) : sur la sortie d'erreur, l'état des interrupteurs (fidelite:detecteurs_lot3/1), les lignes qui portent chaque raison (tous statuts), les lignes
% (notation, langue) qui passent de compilee à partielle par rôles réduits et par langue, et les atomes dont la préposition source est introuvable (aucune raison :
% fidelite:atomes_sans_preposition/2), jamais en silence.
comptes_du_lot3(Cs2, Cs) :-
    fidelite:detecteurs_lot3(Etats),
    format(user_error, "lot 3 : interrupteurs des detecteurs (nom-etat) : ~q~n", [Etats]),
    forall(member(Role, [lieu, instrument]),
           ( Motif = relation_generalisee(_, Role),
             aggregate_all(count, ( member(compilation(_, _, _, _, _, St, Rs, _), Cs), memberchk(St, [compilee, partielle, non_prise_en_charge]), memberchk(Motif, Rs) ), NTous),
             format(user_error, "lot 3 : ~d lignes portent relation_generalisee(_, ~w) (tous statuts)~n", [NTous, Role]) )),
    maplist([A, B, A-B]>>true, Cs2, Cs, Paires),
    % F-28, L2 (décision L3-27 B) : une transition reste une transition, mais elle dit aussi la part renforcée de ces lignes d'AVANT (renforcement:part_compilee/2 sur leurs raisons d'avant)
    findall(Roles-L-Part, ( member(compilation(_, L, _, _, _, compilee, RsAvant, _)-compilation(_, _, _, _, _, _, Rs, _), Paires),
                            findall(Role, ( member(Role, [lieu, instrument]), memberchk(relation_generalisee(_, Role), Rs) ), Roles), Roles \== [],
                            renforcement:part_compilee(RsAvant, Part) ), Perdues3),
    findall(Roles-L, member(Roles-L-_, Perdues3), Perdues),
    aggregate_all(count, member(_-_-renforcee(_), Perdues3), NRenf),
    length(Perdues, NP), msort(Perdues, Ks), clumped(Ks, ParLangue),
    (   NP =:= 0 -> PartRenf = 0.0 ; PartRenf is 100.0 * NRenf / NP ),
    format(user_error, "lot 3 : ~d lignes compilee passent a partielle (roles-langue : nombre) : ~q ; dont ~d renforcees avant (part renforcee : ~1f %)~n", [NP, ParLangue, NRenf, PartRenf]),
    fidelite:atomes_sans_preposition(Cs, SansPrep),
    format(user_error, "lot 3 : atomes sans preposition source, sans raison (statut-role-cause-nombre) : ~q~n", [SansPrep]).

% comptes_fcr(+AvantFcr, +ApresFcr) : sur la sortie d'erreur, les lignes que FCR fait passer de compilee à partielle, par type et par langue, les lignes
% déjà partielles qui reçoivent la raison, et celles dont le détecteur a échoué ou levé une erreur (jamais en silence). F-28, L2 : la transition dit
% aussi la part renforcée de ces lignes d'avant (renforcement:part_compilee/2 sur leurs raisons d'avant).
comptes_fcr(Cs0, Cs) :-
    maplist([A, B, A-B]>>true, Cs0, Cs, Paires),
    findall(T-L-Part, ( member(compilation(_, L, T, _, _, compilee, RsAvant, _)-compilation(_, _, _, _, _, partielle, _, _), Paires),
                        renforcement:part_compilee(RsAvant, Part) ), Perdues3),
    findall(T-L, member(T-L-_, Perdues3), Perdues),
    aggregate_all(count, member(_-_-renforcee(_), Perdues3), NRenf),
    length(Perdues, NP), msort(Perdues, Ks), clumped(Ks, ParTypeLangue),
    (   NP =:= 0 -> PartRenf = 0.0 ; PartRenf is 100.0 * NRenf / NP ),
    aggregate_all(count, ( member(compilation(_, _, _, _, _, _, Rs, _), Cs), ( memberchk(detecteur_en_echec(fcr), Rs) ; memberchk(detecteur_en_erreur(fcr, _), Rs) ) ), NE),
    aggregate_all(count, member(compilation(_, _, _, _, _, partielle, _, _)-compilation(_, _, _, _, _, partielle, _, _), Paires), NDeja),
    findall(N, ( member(compilation(N, _, _, _, _, partielle, _, _)-compilation(_, _, _, _, _, partielle, Rs2, _), Paires),
                 memberchk(complement_non_represente(_), Rs2) ), Ajouts),
    length(Ajouts, NA),
    format(user_error, "FCR : ~d lignes compilee passent a partielle (type-langue : nombre) : ~q ; dont ~d renforcees avant (part renforcee : ~1f %) ; detecteur en echec ou en erreur : ~d~n", [NP, ParTypeLangue, NRenf, PartRenf, NE]),
    format(user_error, "FCR : ~d lignes deja partielles (sur ~d) recoivent la raison, pour information~n", [NA, NDeja]).

% releve_des_defauts(+Base, +ApresVoisinage, +ApresC14, +Opt) : le relevé BASE/requetes_index.defauts.tsv, UNE LIGNE PAR LIGNE D'INDEX :
%   - motif « designee » : chaque ligne (notation, langue) que le registre désigne, avec son statut avant et après C14 (changée ou non) ;
%   - motif « importe » : chaque ligne non désignée qui porte une raison defaut_de_ressource_importe (S1) ;
%   - motif « absent_de_l_index » : les défauts en ou fr qui ne désignent aucune ligne de l'index (sauf si LIMITE est donnée : l'index est partiel).
% Les comptes (motif, avant -> après : nombre) vont sur la sortie d'erreur.
releve_des_defauts(Base, Cs1, Cs, Opt) :-
    findall(N-L-Id-Cat, defauts_ressource:defaut_ressource(N, L, Id, Cat), Ds0), sort(Ds0, Ds),
    findall(N-L, member(N-L-_-_, Ds), Ks0), sort(Ks0, Ks),
    maplist([A, B, A-B]>>true, Cs1, Cs, Paires),
    findall(l(designee, N, L, Avant, Apres, Ids),
            ( member(compilation(N, L, _, _, _, Avant, _, _)-compilation(N, L, _, _, _, Apres, _, _), Paires), memberchk(N-L, Ks),
              findall(Id, member(N-L-Id-_, Ds), Ids) ),
            Designees),
    findall(l(importe, N, L, Avant, Apres, Ids),
            ( member(compilation(N, L, _, _, _, Avant, _, _)-compilation(N, L, _, _, _, Apres, Rs, _), Paires),
              findall(Id, member(defaut_de_ressource_importe(Id), Rs), Ids), Ids \== [] ),
            Importes),
    (   Opt == [] -> findall(l(absent_de_l_index, N, L, absent_de_l_index, absent_de_l_index, Ids),
                             ( member(N-L, Ks), memberchk(L, [en, fr]), \+ memberchk(compilation(N, L, _, _, _, _, _, _), Cs),
                               findall(Id, member(N-L-Id-_, Ds), Ids) ),
                             Absentes)
    ;   Absentes = []
    ),
    append([Designees, Importes, Absentes], Tout),
    atom_concat(Base, '/requetes_index.defauts.tsv', F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
        ( format(S, "notation\tlangue\tmotif\tentrees\tstatut_avant_C14\tstatut_apres_C14~n", []),
          forall(member(l(M, N, L, A, B, Ids), Tout),
                 ( atomic_list_concat(Ids, ',', IdsT), format(S, "~w\t~w\t~w\t~w\t~w\t~w~n", [N, L, M, IdsT, A, B]) )) ),
        close(S)),
    findall(M-A-B, member(l(M, _, _, A, B, _), Tout), Cp0), msort(Cp0, Cp1), clumped(Cp1, Comptes),
    format(user_error, "C14, relevé (motif-avant-après : nombre de lignes d'index) : ~w ; relevé : ~w~n", [Comptes, F]).

% R3 bis (docs/RENFORCEMENT_SUFFISANTE.md) : une note renforcee(R) hors registre (renforcement(regle_hors_registre(R))) arrête le lot : elle est
% relancée, elle ne devient pas une ligne « invalide ». Les autres exceptions gardent leur traitement.
compiler_un(N-L, C) :-
    (   catch(requetes_iconclass:compiler_sans_identites(N, L, C0), E,
              ( renforcement:relancer_si_hors_registre(E),          % R3 bis : arrête le lot (sinon : réussit, et l'exception devient une ligne invalide)
                C0 = compilation(N, L, inconnu, aucune, aucune, invalide, [exception(E)], aucune) ))
    ->  C = C0
    ;   C = compilation(N, L, inconnu, aucune, aucune, invalide, [echec], aucune)
    ).

% options(+Argv, -Positionnels, -SansRegistre) : [LIMITE], --sans-registre et --coordination-classes (qu'elle active) ; toute autre option
% est une erreur
options(Argv, Pos, Sans) :-
    partition([A]>>sub_atom(A, 0, _, _, '--'), Argv, Flags, Pos),
    (   sort(Flags, Distinctes), same_length(Flags, Distinctes),
        subtract(Flags, ['--sans-registre', '--coordination-classes'], [])
    ->  true
    ;   throw(error(domain_error(options, Flags), context(main/0, 'les options connues sont --sans-registre et --coordination-classes')))
    ),
    ( memberchk('--sans-registre', Flags) -> Sans = true ; Sans = false ),
    ( memberchk('--coordination-classes', Flags) -> coordination_classes:activer_coordination_classes ; true ),
    (   Pos == [] -> true ; Pos = [Lim], atom_number(Lim, N), integer(N), N > 0 -> true
    ;   throw(error(domain_error(arguments, Pos), context(main/0, 'usage : compiler_tout.pl BASE [LIMITE] [--sans-registre] [--coordination-classes]'))) ).

% verifier_registre(+Base, +Sans) : avant toute charge. Sans --sans-registre, BASE/defauts_ressource.pl est exigé ; avec, il est refusé
% (une base ne dit pas à la fois « registre » et « sans registre »)
verifier_registre(Base, Sans) :-
    directory_file_path(Base, 'defauts_ressource.pl', F),
    (   Sans == true, exists_file(F)
    ->  throw(error(permission_error(declarer, sans_registre, F),
                    context(main/0, 'BASE/defauts_ressource.pl existe : --sans-registre est refusé (retirer le fichier de la base, ou retirer l''option)')))
    ;   Sans \== true, \+ exists_file(F)
    ->  throw(error(existence_error(file, F),
                    context(main/0, 'le registre des défauts de la ressource manque : le produire (outils/requetes/defauts_ressource.pl REGISTRE.jsonl BASE) ou déclarer son absence (option --sans-registre)')))
    ;   true
    ).

% charger_registre(+Base) : le fichier des défauts de la base (son existence est vérifiée avant). Aucune erreur ni aucun avertissement de la
% charge ne se tait, et le nombre de clauses chargées doit égaler le bilan du fichier (fidelite:charger_registre_fichier/1)
charger_registre(Base) :-
    directory_file_path(Base, 'defauts_ressource.pl', F),
    fidelite:charger_registre_fichier(F),
    (   fidelite:registre_des_defauts_charge -> true
    ;   throw(error(existence_error(ressource, registre_des_defauts), context(main/0, F))) ).
