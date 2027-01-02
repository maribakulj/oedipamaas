/*  Compile les définitions de toutes les notations (docs/FONDEMENTS.md, § 3), hors ligne, depuis la lecture des
    libellés (outils/definitions/lire_libelles.pl) :
        swipl outils/definitions/compiler_definitions.pl BASE [--coordination-classes]
    Écrit BASE/definitions_index.pl :
      definition(N, Langue, Def)               definitions:definition/3
      statut(N, Langue, Statut, Raisons)       compilation:statut/5, puis FCR (fidelite:corriger_statut_de_definition/7 : quand la requête compilee perd un
                                               mot, ou ne peut pas être examinée (compiler/3 lève ou échoue, ou rend la requête invalide avec exception(E) ou
                                               echec), la définition reçoit la raison ; compilee devient partielle, une partielle le reste) ; une notation sans
                                               définition : non_prise_en_charge. Puis FDEF (fidelite_definitions:corriger_definition/9, la fidélité
                                               propre de la définition, sans la requête) : ses raisons à la fin, compilee au plus partielle
      fidelite(N, Langue, Lexique, Structure)  les deux facettes de FDEF : complet | perte(Raisons) | hors_champ(Motif) | impossible(Raison), pour
                                               chaque définition (hors_champ(Statut) pour une non_prise_en_charge ou une invalide)
      sens(N, Langue, Mot, Synsets, Origines)  compilation:sens_de_mot/5, pour chaque mot de la définition
    et les comptes par type et par statut sur la sortie d'erreur. Sans --coordination-classes, un examen impossible « inconnu » de FCR (compiler/3 lève
    ou échoue, ou rend la requête invalide avec exception(E) : v0.8.1) imprime les lignes et arrête la commande en erreur avant toute écriture
    (SPEC_COMPLEMENT_NON_REPRESENTE.md, v0.7.1). L'examen impossible connu de la v0.8 (M5), une requête invalide avec echec, n'arrête rien : il est
    compté et imprimé.
    --coordination-classes : l'option de la coordination des classes (socle/coordination_classes.pl), désactivée par défaut ;
    l'empreinte porte alors le paramètre coordination_classes. Tout autre argument est une erreur.
    NB : la lecture des libellés est à refaire quand libelles_iconclass.pl change (prétraitement, type).
    Écrit aussi BASE/definitions_index.code.empreinte (le code chargé et les fichiers de la base lus, dont libelles_lus.pl) : la
    commande refuse une chaîne de la base que le code chargé n'a pas produite (outils/base/reconstruire_chaine.pl).  */
:- initialization(main, main).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(oedipamaas)).
:- use_module(library(pairs)).
:- use_module(socle(empreinte_code)).
:- use_module(socle(coordination_classes), []).

:- dynamic definitions_index:definition/3.

main :-
    current_prolog_flag(argv, Argv),
    options(Argv, Base),
    oedipamaas:charger_base(Base),
    atom_concat(Base, '/libelles_lus', Lus), load_files(Lus, []),
    atom_concat(Base, '/ressources.qlf', Res), load_files(Res, []),
    use_module(socle(definitions)), use_module(socle(compilation)),
    use_module(socle(requetes_iconclass)), use_module(socle(fidelite), []),          % FCR, D5 : la suffisante de la requête
    use_module(socle(fidelite_definitions), []),                                      % FDEF : la fidélité propre de la définition
    use_module(socle(renforcement), []),                                             % F-28, L2 : la part renforcée des comptes
    % 1. les définitions
    forall(( distinct(N, libelles_lus:partie(N, _, 1, _, _, _, _)), definitions:type_libelle(N, T), member(L, [en, fr]),
             libelles_lus:partie(N, L, 1, _, _, _, _) ),
           (   catch(definitions:definition(N, L, Def), E, ( print_message(error, E), fail ))
           ->  assertz(definitions_index:definition(N, L, Def)), compter(T, ok)
           ;   assertz(sans_definition(N, L, T)), compter(T, echec)
           )),
    % 2. les statuts : compilation:statut/5, puis FCR (D5) : une définition compilee ou partielle dont la requête (compiler/3, compilee) perd un mot du
    % libellé reçoit la raison (fidelite:corriger_statut_de_definition/7). En parallèle : chaque ligne recompile sa requête.
    findall(N-L-Def, definitions_index:definition(N, L, Def), Lignes),
    concurrent_maplist(statut_de_la_ligne, Lignes, Paires),
    pairs_keys_values(Paires, Statuts, Fidelites),
    refuser_les_examens_impossibles_sans_option(Statuts),            % v0.7.1 : avant toute écriture
    % 3. l'écriture, avec les sens (le sens bilingue lit la définition de l'autre langue, le sens hiérarchique celles des ancêtres)
    atom_concat(Base, '/definitions_index.pl', Sortie),
    setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
        ( format(S, ":- module(definitions_index, [definition/3, statut/4, sens/5, fidelite/4]).~n:- encoding(utf8).~n", []),
          format(S, ":- discontiguous definition/3, statut/4, sens/5, fidelite/4.~n", []),
          forall(member(f(N, L, Def, St, Rs, Lx, Sx), Fidelites),
                 ( format(S, "definition(~q, ~q, ~q).~n", [N, L, Def]),
                   raisons_a_ecrire(Rs, RsEcrites),
                   format(S, "statut(~q, ~q, ~q, ~q).~n", [N, L, St, RsEcrites]),
                   raisons_a_ecrire(Lx-Sx, LxE-SxE),
                   format(S, "fidelite(~q, ~q, ~q, ~q).~n", [N, L, LxE, SxE]),
                   compter(statut, St),
                   compilation:mots_de_definition(Def, Ws),
                   forall(member(W, Ws),
                          ( compilation:sens_de_mot(N, L, W, Ss, Os), format(S, "sens(~q, ~q, ~q, ~q, ~q).~n", [N, L, W, Ss, Os]),
                            forall(member(O, Os), compter(sens, O)) )) )),
          forall(sans_definition(N, L, T),
                 ( format(S, "statut(~q, ~q, non_prise_en_charge, [pas_de_definition(~q)]).~n", [N, L, T]),
                   compter(statut, non_prise_en_charge) )) ),
        close(S)),
    forall(compte(T, K, V), format(user_error, "~w ~w ~d~n", [T, K, V])),
    comptes_fcr(Statuts),
    comptes_fdef(Statuts, Fidelites),
    % l'empreinte du code qui a compilé et de ses entrées (libelles_lus, ressources, Iconclass, WordNet) : socle/empreinte_code.pl
    coordination_classes:parametres_de_coordination([], Params),
    ecrire_empreinte_du_programme(Base, definitions_index, [], Params).

% BASE, et l'option --coordination-classes, seule option connue (une faute de frappe ne construit pas l'index sans elle en silence)
options([Base], Base) :- !.
options([Base, '--coordination-classes'], Base) :- !,
    coordination_classes:activer_coordination_classes.
options(Argv, _) :-
    throw(error(domain_error(arguments, Argv), context(main/0, 'usage : compiler_definitions.pl BASE [--coordination-classes]'))).

% l(N, L, Def, Statut, Raisons, Avant, Examen, Origine) : le statut après FCR, celui de compilation:statut/5 (Avant), ce que FCR a examiné, et l'origine
% d'un examen impossible (fidelite:corriger_statut_de_definition/8) ; f(N, L, Def, Statut, Raisons, Lexique, Structure) : le statut final, après FDEF
statut_de_la_ligne(N-L-Def, l(N, L, Def, St, Rs, St0, Examen, Origine)-f(N, L, Def, StF, RsF, Lexique, Structure)) :-
    compilation:statut(N, L, Def, St0, Rs0),
    fidelite:corriger_statut_de_definition(N, L, St0, Rs0, St, Rs, Examen, Origine),
    fidelite_definitions:corriger_definition(N, L, Def, St, Rs, StF, RsF, Lexique, Structure).

% les comptes de FDEF : les passages de compilee à partielle, les facettes, les raisons, par langue et par type ; chaque examen impossible est imprimé
comptes_fdef(Statuts, Fidelites) :-
    maplist(ligne_fdef, Statuts, Fidelites, Lignes),
    forall(member(Cle-K, [passage-passage, lexique-lexique, structure-structure, raison-raison]),
           ( findall(X, ( member(Li, Lignes), compte_fdef(Cle, Li, X) ), Xs0), msort(Xs0, Xs), clumped(Xs, Cl),
             forall(member(X-C, Cl), format(user_error, "FDEF ~w ~q ~d~n", [K, X, C])) )),
    forall(member(li(N, L, _, _, _, _, impossible(R), _), Lignes),
           format(user_error, "FDEF impossible ~q ~q : ~q~n", [N, L, R])).
ligne_fdef(l(N, L, _, St, Rs, _, _, _), f(N, L, _, StF, RsF, Lx, Sx), li(N, L, T, St, StF, Rn, Lx, Sx)) :-
    once(definitions:type_libelle(N, T)),                           % le type que lit la définition
    append(Rs, Rn, RsF).
compte_fdef(passage, li(_, L, T, compilee, partielle, _, _, _), L-T).
compte_fdef(lexique, li(_, L, T, St, _, _, Lx, _), L-T-St-F) :- memberchk(St, [compilee, partielle]), functor(Lx, F, _).
compte_fdef(structure, li(_, L, T, St, _, _, _, Sx), L-T-St-F) :- memberchk(St, [compilee, partielle]), functor(Sx, F, _).
compte_fdef(raison, li(_, L, T, St, _, Rn, _, _), L-T-St-F) :- member(R, Rn), functor(R, F, _).

% refuser_les_examens_impossibles_sans_option(+Statuts) : sans --coordination-classes, aucun examen impossible « inconnu » n'est attendu (SPEC v0.7.1 ;
% celui d'une requête invalide avec echec (M5) est connu et n'arrête rien ; une exception absorbée dans compiler_/7 est traitée comme une exception
% levée, v0.8.1) : s'il en survient au moins un, les lignes sont imprimées et la commande s'arrête en erreur AVANT d'ouvrir definitions_index.pl : ni index ni empreinte ne sont écrits (pas de
% base dégradée en silence). Avec l'option, ils sont le défaut documenté (43C7123 fr) : comptés, imprimés, index écrit (comptes_fcr/1).
refuser_les_examens_impossibles_sans_option(Statuts) :-
    (   coordination_classes:coordination_classes_active
    ->  true
    ;   aggregate_all(count, ( member(l(_, _, _, _, _, _, Examen, Origine), Statuts), arrete_sans_option(Origine, Examen) ), NI),
        (   NI =:= 0
        ->  true
        ;   comptes_des_examens_impossibles(Statuts),
            throw(error(examens_impossibles_sans_option(NI),
                        context(main/0, 'sans --coordination-classes, le seul examen impossible connu est l''echec absorbe : definitions_index.pl n''est pas ecrit')))
        )
    ).

% arrete_sans_option(+Origine, +Examen) : l'examen impossible qui arrête la commande sans --coordination-classes
arrete_sans_option(levee_par_compiler, _).
arrete_sans_option(absorbee_par_compiler, requete_en_erreur(_)).

% raisons_a_ecrire(+Raisons, -Ecrites) : SPEC v0.7.1 (déterminisme) : les variables libres d'une raison (le contexte d'une exception) sont nommées à
% l'écriture, sur une copie ; leur nom _NNNN viendrait de l'adresse du terme. Une raison sans variable s'écrit à l'identique.
raisons_a_ecrire(Raisons, Ecrites) :- copy_term(Raisons, Ecrites), numbervars(Ecrites, 0, _, [singletons(true)]).

% les définitions que FCR fait passer de compilee à partielle, les définitions déjà partielles qui reçoivent la raison, et ce qu'il a examiné des
% compilee et des partielle (examinee, hors_champ, requete_non_compilee). Les définitions dont l'examen est impossible (compiler/3 a levé une exception :
% requete_en_erreur ; ou échoué : requete_en_echec) ne sont pas dans cet examen : elles sont comptées à part et imprimées une à une
% (comptes_des_examens_impossibles/1) ; rien n'est imprimé de plus quand il n'y en a aucune. Celles qui étaient compilee sont aussi dans le premier compte
% (elles passent à partielle, avec detecteur_en_erreur(fcr, E) ou detecteur_en_echec(fcr)), avec la part renforcée de L2 ; la liste à part ne recompte pas
% les passages : elle dit le statut avant et après de chaque définition.
% F-28, L2 : la transition dit aussi leur part renforcée (les notes renforcee(_) d'avant restent dans les raisons : FCR n'en retire aucune).
comptes_fcr(Statuts) :-
    findall(Part, ( member(l(_, _, _, partielle, Rs, compilee, _, _), Statuts), renforcement:part_compilee(Rs, Part) ), Perdues),
    length(Perdues, NP),
    aggregate_all(count, member(renforcee(_), Perdues), NRenf),
    (   NP =:= 0 -> PartRenf = 0.0 ; PartRenf is 100.0 * NRenf / NP ),
    aggregate_all(count, ( member(l(_, _, _, partielle, Rs1, partielle, _, _), Statuts), memberchk(complement_non_represente(_), Rs1) ), NA),
    findall(St0-E, ( member(l(_, _, _, _, _, St0, E, _), Statuts), E \== non_demande, E \= requete_en_erreur(_), E \== requete_en_echec ), Es0), msort(Es0, Es), clumped(Es, Cl),
    format(user_error, "FCR : ~d definitions compilee passent a partielle, dont ~d renforcees avant (part renforcee : ~1f %) ; ~d definitions deja partielles recoivent la raison ; examen (statut-examen) : ~q~n", [NP, NRenf, PartRenf, NA, Cl]),
    comptes_des_examens_impossibles(Statuts).

comptes_des_examens_impossibles(Statuts) :-
    findall(e(N, L, St0, St, E), member(l(N, L, _, St, _, St0, requete_en_erreur(E), _), Statuts), Erreurs),
    findall(e(N, L, St0, St, echec), member(l(N, L, _, St, _, St0, requete_en_echec, _), Statuts), Echecs),
    compter_les_examens_impossibles(requete_en_erreur, Erreurs),
    compter_les_examens_impossibles(requete_en_echec, Echecs).

compter_les_examens_impossibles(_, []) :- !.
compter_les_examens_impossibles(Examen, Lignes) :-
    length(Lignes, NL),
    format(user_error, "FCR : ~d definitions non examinees (~w), chacune recoit la raison du detecteur :~n", [NL, Examen]),
    forall(member(e(N, L, St0, St, E), Lignes),
           format(user_error, "FCR : ~w ~q ~q (statut ~w -> ~w) : ~q~n", [Examen, N, L, St0, St, E])).

:- dynamic compte/3, sans_definition/3.
compter(T, K) :- ( retract(compte(T, K, V0)) -> V is V0 + 1 ; V = 1 ), assertz(compte(T, K, V)).
