/*  Compile en requêtes (requetes_iconclass.pl) toutes les notations de la base, dans les deux langues, en parallèle.
        swipl outils/requetes/compiler_tout.pl BASE [LIMITE] [--sans-registre]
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
    Sortie d'erreur : l'état de l'interrupteur de C21 (fidelite:interrupteur_detecteur/2 : actif par défaut), les lignes d'avant qui passent de compilee à partielle (par détecteur et par
    langue), les lignes qui portent chaque raison (tous statuts), et les atomes dont la préposition source est introuvable (raison preposition_introuvable(Role), L3-19 D5 ; fidelite:atomes_sans_preposition/2).

    F-28 R3 : les raisons FINALES de chaque ligne (après C8, C9, C14, le lot 2, le lot 3, sa suite, la fusion des appositions et la divergence après fusion)
    passent par renforcement:controler_compilations/1 AVANT l'ouverture de BASE/requetes_index.pl : une note renforcee(R) dont la règle n'est pas au registre est
    une erreur error(renforcement(regle_hors_registre(R)), _), la commande s'arrête et aucun fichier de l'index n'est écrit. Le registre est vide à ce jour.  */
:- initialization(main, main).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(oedipamaas)).
:- use_module(socle(empreinte_code)).
:- use_module(socle(renforcement), []).

main :-
    current_prolog_flag(argv, [Base|Opt0]),
    options(Opt0, Opt, Sans),
    verifier_registre(Base, Sans),                               % avant toute charge : l'erreur est immédiate
    renforcement:controler_registre,                             % R3 : le registre des règles de renforcement est contrôlé (vide : rien à lire)
    oedipamaas:charger_base(Base),
    forall(member(F, ['/ressources.qlf', '/libelles_lus', '/definitions_index']), ( atom_concat(Base, F, C), load_files(C, []) )),
    use_module(socle(requetes_iconclass)),
    use_module(socle(fusion_apposition)),
    ( Sans == true -> true ; charger_registre(Base) ),
    requetes_iconclass:controler_morphologie,                    % R5 : lève l'exception documentée si la morphologie manque
    findall(N-L, ( distinct(N, libelles_lus:partie(N, _, 1, _, _, _, _)), member(L, [en, fr]),
                   libelles_lus:partie(N, L, 1, _, _, _, _) ), Ps0),
    ( Opt = [Lim0|_] -> atom_number(Lim0, Lim), length(Ps, Lim), append(Ps, _, Ps0) ; Ps = Ps0 ),
    length(Ps, Total), format(user_error, "~d compilations~n", [Total]),
    get_time(T0),
    concurrent_maplist(compiler_un, Ps, Cs0),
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
    % lot 3, suite (C22, C23, L3-14) : après C20 et C21, ligne par ligne ; C22 calcule sa base sur les ressources chargées (WordNet, WOLF, liens morphosémantiques) : une ressource absente est une erreur
    fidelite:c22_ressources_accessibles,
    fidelite:corriger_lot3_suite(Cs3, Cs4),
    % la fusion des appositions M1 (L3-11), EN DERNIER : identite_hors_domaine hors de D_M1, Q_s fusionnée sur D_M1
    fusion_apposition:corriger_appositions(Cs4, Cs5),
    % C9 sur la forme quotient (SPEC_FUSION_M1.md v4.2, L3-20), APRÈS la fusion : les notations qui ont une fusion seulement, la raison divergence_des_langues_apres_fusion
    fusion_apposition:corriger_divergence_apres_fusion(Cs5, Cs),
    % L3-23, R3 : K-10 et R1 (une ligne compilee ne porte que des notes) se contrôlent AVANT l'écriture de l'index et de son empreinte
    controler_invariants_k10(Cs4, Cs),
    renforcement:controler_compilations(Cs),                     % F-28 R3 : les raisons FINALES, avant toute écriture de l'index (erreur : la commande s'arrête, rien n'est écrit)
    get_time(T1), Dt is T1 - T0, format(user_error, "~1f s~n", [Dt]),
    atom_concat(Base, '/requetes_index.pl', Sortie),
    setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
        ( format(S, ":- module(requetes_index, [requete_compilee/8]).~n:- encoding(utf8).~n", []),
          forall(member(C, Cs), ( C = compilation(A, B, T, Su, Ne, St, Rs, Fa),
                                  format(S, "requete_compilee(~q, ~q, ~q, ~q, ~q, ~q, ~q, ~q).~n", [A, B, T, Su, Ne, St, Rs, Fa]) )) ),
        close(S)),
    % l'empreinte du code qui a compilé et de ses entrées : tout est chargé (le compilateur, ses modules, la commande qui charge la base)
    ( Opt = [Lim1|_] -> Params0 = [limite(Lim1)] ; Params0 = [] ),
    necessaire_separee:paliers_actifs(Paliers),                       % le palier de la nécessaire séparée (empreinte_code.pl) : écrit s'il n'est pas le défaut
    ( Paliers == [p1] -> Params1 = Params0 ; Params1 = [paliers(Paliers)|Params0] ),
    (   Sans == true -> Params = [sans_registre|Params1] ; Params = Params1 ),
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
    comptes_du_lot3_suite(Cs2, Cs3, Cs4, Cs5, Cs),
    (   Sans == true -> true ; releve_des_defauts(Base, Cs1, Cs14, Opt) ).

% comptes_du_lot3(+ApresLot2, +ApresLot3) : sur la sortie d'erreur, l'état des interrupteurs (fidelite:detecteurs_lot3/1), les lignes qui portent chaque raison (tous statuts), les lignes
% (notation, langue) qui passent de compilee à partielle par rôles réduits et par langue, et les atomes dont la préposition source est introuvable (raison preposition_introuvable(Role), L3-19 D5 :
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
    format(user_error, "lot 3 : atomes sans preposition source, raison preposition_introuvable (statut-role-cause-nombre) : ~q~n", [SansPrep]).

% controler_invariants_k10(+EntreeDeLaFusion, +Final) : L3-23, R1, R2 et R3, AVANT l'écriture de l'index et de son empreinte. R1 : une ligne compilee ne porte que des notes (lève
% error(detecteur_en_erreur_sur_une_compilee(Cle, Lignes), _) sinon : aucun index n'est écrit) ; R2 : le compte des lignes compilee que la fusion a rétrogradées à l'entrée (0 attendu) est dit sur la sortie d'erreur.
controler_invariants_k10(Entree, Final) :-
    fusion_apposition:retrogradees_a_l_entree(Entree, Rg), length(Rg, NRg),
    findall(C, ( member(C, Entree), C = compilation(N, L, _, _, _, compilee, _, _), memberchk(N-L, Rg) ), Retrogradees),
    texte_part_renforcee(Retrogradees, PartRg),
    format(user_error, "lot 3 suite : K-10, lignes compilee retrogradees a l'entree de la fusion (R2) : ~d ; ~w~n", [NRg, PartRg]),
    (   fusion_apposition:detecteurs_coherents(Final)
    ->  format(user_error, "lot 3 suite : INVARIANT K-10 et R1 (une compilee ne porte que des notes) : 0 ligne fautive~n", [])
    ;   fusion_apposition:detecteurs_incoherents(Final, Ls),
        throw(error(detecteur_en_erreur_sur_une_compilee(Ls), context(compiler_tout:controler_invariants_k10/2, 'K-10, R1 : une ligne compilee porte autre chose que des notes : aucun index n est ecrit')))
    ).

% comptes_du_lot3_suite(+ApresLot2, +ApresC20C21, +ApresC22C23L314, +Final) : sur la sortie d'erreur, par statut et par langue, les lignes compilee avant et après chaque étape (C22, C23, L3-14, fusion),
% les lignes qui portent chaque raison (tous statuts), les lignes compilee d'avant qui la reçoivent (par langue), et les erreurs ou échecs des détecteurs nouveaux. Les comptes de la fusion : lignes
% fusionnées par statut, paires M1 hors de D_M1.
comptes_du_lot3_suite(Cs2, Cs3, Cs4, Cs5, Cs) :-
    forall(member(Nom-Liste, [apres_lot2-Cs2, apres_c20_c21-Cs3, apres_c22_c23_l3_14-Cs4, apres_fusion-Cs5, final-Cs]),
           (   findall(St-L, member(compilation(_, L, _, _, _, St, _, _), Liste), Ks0), msort(Ks0, Ks), clumped(Ks, Cl),
               texte_part_renforcee(Liste, PartCompilee),
               format(user_error, "lot 3 suite : statuts (statut-langue : nombre) ~w : ~q ; ~w~n", [Nom, Cl, PartCompilee]) )),
    forall(member(Motif-Etiquette, [ genitif_de_nom_d_action(_, _)-c22, suffisante_insatisfiable(_, _)-c23, identite_hors_domaine(_, _)-identite_hors_domaine,
                                     renforcement_non_inscrit(_)-renforcement_non_inscrit, apposition_fusionnee(_, _, _)-apposition_fusionnee,
                                     divergence_des_langues_apres_fusion-divergence_des_langues_apres_fusion,
                                     preposition_introuvable(_)-preposition_introuvable ]),
           (   findall(St-L, ( member(compilation(_, L, _, _, _, St, Rs, _), Cs), memberchk(Motif, Rs) ), Ps0), msort(Ps0, Ps), clumped(Ps, ClP),
               format(user_error, "lot 3 suite : lignes qui portent ~w (statut-langue : nombre) : ~q~n", [Etiquette, ClP]) )),
    % les listes sont alignées (chaque étape rend les lignes dans le même ordre) : un élément z(Apres lot 2, Apres C20 et C21, Apres C22 C23 L3-14, Final) par ligne
    z4(Cs2, Cs3, Cs4, Cs, Z),
    forall(member(Motif-Etiquette, [ genitif_de_nom_d_action(_, _)-c22, suffisante_insatisfiable(_, _)-c23, identite_hors_domaine(_, _)-identite_hors_domaine,
                                     renforcement_non_inscrit(_)-renforcement_non_inscrit, divergence_des_langues_apres_fusion-divergence_des_langues_apres_fusion,
                                     preposition_introuvable(_)-preposition_introuvable ]),
           (   findall(L, ( member(z(compilation(_, L, _, _, _, compilee, _, _), _, _, compilation(_, _, _, _, _, _, Rs, _)), Z), memberchk(Motif, Rs) ), Ls0), msort(Ls0, Ls), clumped(Ls, ClL),
               findall(L, ( member(z(_, compilation(_, L, _, _, _, compilee, _, _), _, compilation(_, _, _, _, _, _, Rs, _)), Z), memberchk(Motif, Rs) ), Ls1), msort(Ls1, Ls2), clumped(Ls2, ClL1),
               findall(C, ( member(z(C, _, _, compilation(_, _, _, _, _, _, Rs, _)), Z), C = compilation(_, _, _, _, _, compilee, _, _), memberchk(Motif, Rs) ), LignesL),
               findall(C, ( member(z(_, C, _, compilation(_, _, _, _, _, _, Rs, _)), Z), C = compilation(_, _, _, _, _, compilee, _, _), memberchk(Motif, Rs) ), LignesL1),
               texte_part_renforcee(LignesL, PartL), texte_part_renforcee(LignesL1, PartL1),
               format(user_error, "lot 3 suite : lignes compilee apres lot 2 qui recoivent ~w (langue : nombre) : ~q ; apres C20 et C21 : ~q ; apres lot 2, ~w ; apres C20 et C21, ~w~n", [Etiquette, ClL, ClL1, PartL, PartL1]) )),
    % les transitions compilee -> partielle de l'étape (après C20 et C21 -> final), par ensemble de raisons nouvelles et par langue
    findall(Ds-L, ( member(z(_, compilation(_, L, _, _, _, compilee, _, _), _, compilation(_, _, _, _, _, partielle, Rs, _)), Z),
                    findall(D, ( member(D-Motif, [c22-genitif_de_nom_d_action(_, _), c23-suffisante_insatisfiable(_, _), identite_hors_domaine-identite_hors_domaine(_, _),
                                                  renforcement_non_inscrit-renforcement_non_inscrit(_),
                                                  divergence_apres_fusion-divergence_des_langues_apres_fusion, preposition_introuvable-preposition_introuvable(_)]), memberchk(Motif, Rs) ), Ds) ), Tr0),
    msort(Tr0, Tr1), clumped(Tr1, Tr),
    findall(C, member(z(_, C, _, compilation(_, _, _, _, _, partielle, _, _)), Z), AvantPartielle), texte_part_renforcee(AvantPartielle, PartTr),
    length(Tr0, NTr), format(user_error, "lot 3 suite : ~d lignes compilee (apres C20 et C21) passent a partielle (raisons nouvelles-langue : nombre) : ~q ; avant : ~w~n", [NTr, Tr, PartTr]),
    aggregate_all(count, member(z(_, compilation(_, _, _, _, _, partielle, _, _), _, compilation(_, _, _, _, _, compilee, _, _)), Z), PC),
    findall(C, member(z(_, compilation(_, _, _, _, _, partielle, _, _), _, C), Z), ApresCompilee), texte_part_renforcee(ApresCompilee, PartPC),
    format(user_error, "lot 3 suite : INVARIANT lignes partielle -> compilee : ~d ; apres : ~w~n", [PC, PartPC]),
    aggregate_all(count, ( member(compilation(_, _, _, _, _, _, Rs, _), Cs), member(R, Rs), ( R = detecteur_en_erreur(Nm, _) ; R = detecteur_en_echec(Nm) ), memberchk(Nm, [c22, c23, l3_14, d_m1]) ), NE),
    format(user_error, "lot 3 suite : detecteur_en_erreur ou detecteur_en_echec (c22, c23, l3_14, d_m1) : ~d~n", [NE]),
    findall(St-L, ( member(compilation(_, L, _, _, _, St, Rs, _), Cs), memberchk(apposition_fusionnee(_, _, _), Rs) ), Fu0), msort(Fu0, Fu1), clumped(Fu1, Fu),
    findall(C, ( member(C, Cs), C = compilation(_, _, _, _, _, compilee, Rs, _), memberchk(apposition_fusionnee(_, _, _), Rs) ), Fusionnees), texte_part_renforcee(Fusionnees, PartFu),
    format(user_error, "lot 3 suite : lignes fusionnees (statut final-langue : nombre) : ~q ; ~w~n", [Fu, PartFu]),
    aggregate_all(count, ( member(compilation(_, _, _, _, _, _, Rs, _), Cs), member(apposition_fusionnee(_, _, _), Rs) ), NNotes),
    format(user_error, "lot 3 suite : notes apposition_fusionnee (une par paire fusionnee) : ~d~n", [NNotes]),
    renforcement:comptes_de_compilee(Fusionnees, comptes(_, RenfParLangue, _)), aggregate_all(sum(N), member(_-N, RenfParLangue), NRenf),   % F-28, L2 : la part renforcée par comptes_de_compilee/2
    format(user_error, "lot 3 suite : lignes compilee fusionnees qui portent aussi une note renforcee(_) : ~d~n", [NRenf]).

% texte_part_renforcee(+Lignes, -Texte) : F-28, L2 (décision L3-27 B) : la part renforcée des lignes compilee de Lignes (les autres statuts sont ignorés), par
% renforcement:comptes_de_compilee/2 (donc part_compilee/2), toujours dite, nulle comprise : « compilee : ~d, dont ~d renforcees (part renforcee : ~1f %) »
texte_part_renforcee(Lignes, Texte) :-
    renforcement:comptes_de_compilee(Lignes, comptes(Equivalentes, Renforcees, _)),
    aggregate_all(sum(N), member(_-N, Equivalentes), Ne), aggregate_all(sum(N), member(_-N, Renforcees), Nr),
    T is Ne + Nr, ( T =:= 0 -> Part = 0.0 ; Part is 100.0 * Nr / T ),
    format(string(Texte), "compilee : ~d, dont ~d renforcees (part renforcee : ~1f %)", [T, Nr, Part]).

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
    (   catch(requetes_iconclass:compiler(N, L, C0), E,
              ( renforcement:relancer_si_hors_registre(E),          % R3 bis : arrête le lot (sinon : réussit, et l'exception devient une ligne invalide)
                C0 = compilation(N, L, inconnu, aucune, aucune, invalide, [exception(E)], aucune) ))
    ->  C = C0
    ;   C = compilation(N, L, inconnu, aucune, aucune, invalide, [echec], aucune)
    ).

% options(+Argv, -Positionnels, -SansRegistre) : [LIMITE] et --sans-registre ; toute autre option est une erreur
options(Argv, Pos, Sans) :-
    partition([A]>>sub_atom(A, 0, _, _, '--'), Argv, Flags, Pos),
    (   Flags == [] -> Sans = false
    ;   Flags == ['--sans-registre'] -> Sans = true
    ;   throw(error(domain_error(options, Flags), context(main/0, 'seule l''option --sans-registre est connue')))
    ),
    (   Pos == [] -> true ; Pos = [Lim], atom_number(Lim, N), integer(N), N > 0 -> true
    ;   throw(error(domain_error(arguments, Pos), context(main/0, 'usage : compiler_tout.pl BASE [LIMITE] [--sans-registre]'))) ).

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

% z4(+L1, +L2, +L3, +L4, -Zs) : les quatre listes alignées, un z(A, B, C, D) par ligne (échoue si les longueurs diffèrent)
z4([], [], [], [], []).
z4([A|As], [B|Bs], [C|Cs], [D|Ds], [z(A, B, C, D)|Zs]) :- z4(As, Bs, Cs, Ds, Zs).
