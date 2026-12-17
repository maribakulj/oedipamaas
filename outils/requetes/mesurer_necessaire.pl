/*  Mesure de la compilation séparée de la condition nécessaire (F-5 (a), palier P1 ; socle/necessaire_separee.pl).
        swipl outils/requetes/mesurer_necessaire.pl -- INDEX_AVANT INDEX_APRES BASE SORTIE [GRAINE [ETUDE_CE22_TSV [ANCIEN_LIGNES_MODIFIEES_TSV]]]
    INDEX_AVANT, INDEX_APRES : deux requetes_index.pl compilés par le MÊME code, l'un sans la règle (OEDIPAMAAS_NECESSAIRE_PALIERS vide),
    l'autre avec ; BASE : une base chargeable (iconclass, wordnet, ressources, libelles_lus) ; SORTIE : le dossier des résultats ;
    GRAINE : celle de l'échantillon (20261215) ; ETUDE_CE22_TSV : resultats/synthese/cas_type_CE22.tsv de l'étude (facultatif).

    Contrôles (échec explicite : une erreur est levée, rien n'est ajusté) :
      - ligne à ligne : même clé (notation, langue), même type, suffisante, statut et famille ; mêmes raisons une fois ôtées les notes
        limite_necessaire(_) ; seuls Nec et ces notes changent ;
      - aucune nécessaire renforcée : N1 est obtenue de N0 par des atomes de N0 seulement et N0 implique N1 (la formule monotone, les atomes
        pris comme des propositions : chaque clause de la forme normale disjonctive de N0 satisfait N1) ; puis inclusion.pl (N0 ⊆ N1) ;
      - la règle rejouée sur N0 redonne N1 ; appliquée à N1 elle ne la change pas (idempotence).
    Écrit dans SORTIE : controle.txt, tableaux.txt, lignes_modifiees.tsv, compilee_modifiees.tsv, effets_indirects.txt,
    echantillon_60.tsv (pour l'adjudication : libellé, N0, N ; rien de la règle), echantillon_60_cles.tsv (strates, limites).

    Les comptes de lignes « compilee » (R7, L2 ; docs/RENFORCEMENT_SUFFISANTE.md, § 5 ter) ne sont pas calculés ici : la part de chaque ligne
    est renforcement:part_compilee/2, les comptes sont renforcement:comptes_de_compilee/2, et ils s'écrivent par
    renforcement:afficher_comptes_de_compilee/2 (le total, les deux parts, la part renforcée toujours dite, 0 compris), comme compiler_tout.pl.
    Le registre est vide à ce jour : toutes les lignes sont « equivalente », les chiffres sont ceux d'avant.  */
:- initialization(main, main).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle', S), asserta(user:file_search_path(socle, S)),
   atom_concat(D, '/../../oedipamaas/k', K), asserta(user:file_search_path(k, K)).
:- use_module(socle(oedipamaas)).
:- use_module(socle(necessaire_separee)).
:- use_module(socle(requetes), []).
:- use_module(socle(renforcement), []).
:- use_module(socle(inclusion), []).
:- prolog_load_context(directory, D0), atom_concat(D0, '/../../tests/plunit/', P0), asserta(user:file_search_path(plunit_aide, P0)).
:- use_module(plunit_aide(connaissances_essai), []).
:- use_module(plunit_aide(adaptation_04), []).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(aggregate)).
:- use_module(library(sha)).
:- use_module(library(readutil)).
:- use_module(library(time)).
:- use_module(library(pairs)).
:- use_module(library(filesex)).
:- encoding(utf8).

main :-
    current_prolog_flag(argv, Argv),
    (   Argv = [Avant, Apres, Base, Sortie|Opt] -> true ; throw(error(usage('INDEX_AVANT INDEX_APRES BASE SORTIE [GRAINE [ETUDE [ANCIEN_LIGNES_MODIFIEES_TSV]]]'), _)) ),
    (   Opt = [G|Opt1] -> atom_number(G, Graine) ; Graine = 20261215, Opt1 = [] ),
    (   Opt1 = [Etude0|Opt2] -> true ; Etude0 = aucune, Opt2 = [] ),
    (   Etude0 == aucune -> Etude = aucune ; Etude = Etude0 ),
    (   Opt2 = [Ancien|_] -> nb_setval(ancien_tsv, Ancien) ; nb_setval(ancien_tsv, aucun) ),
    make_directory_path(Sortie),
    format(user_error, "chargement de la base~n", []),
    oedipamaas:charger_base(Base),
    forall(member(F, ['/ressources.qlf', '/libelles_lus']), ( atom_concat(Base, F, C), load_files(C, [silent(true)]) )),
    use_module(socle(codage)),
    use_module(k(adaptateur_historique)),
    format(user_error, "lecture des index~n", []),
    lire_index(Avant, As), lire_index(Apres, Bs),
    length(As, NA), length(Bs, NB),
    ( NA =:= NB -> true ; throw(error(index_de_tailles_differentes(NA, NB), _)) ),
    directory_file_path(Sortie, 'controle.txt', FCtl),
    setup_call_cleanup(open(FCtl, write, Ctl, [encoding(utf8)]), controler(As, Bs, Ctl, Mods), close(Ctl)),
    format(user_error, "~d lignes à nécessaire modifiée~n", [Mods]),
    analyser(As, Bs, Sortie, Graine, Etude).

lire_index(Fichier, Cs) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_termes(S, Cs), close(S)).
lire_termes(S, Cs) :-
    read_term(S, T, []),
    (   T == end_of_file -> Cs = []
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa) -> Cs = [compilation(N, L, Ty, Su, Ne, St, Rs, Fa)|Cs1], lire_termes(S, Cs1)
    ;   lire_termes(S, Cs)
    ).

% --- Le contrôle ligne à ligne ---------------------------------------------------------------------------------------------------

controler(As, Bs, Ctl, Mods) :-
    pairs_a_pairs(As, Bs, Ps),
    findall(E, ( member(A-B, Ps), ecart(A, B, E) ), Es),
    length(Ps, NT), format(Ctl, "lignes comparées : ~d~n", [NT]),
    findall(1, ( member(A-B, Ps), A = compilation(_, _, _, _, Na, _, _, _), B = compilation(_, _, _, _, Nb, _, _, _), Na \== Nb ), Ms), length(Ms, Mods),
    format(Ctl, "lignes à nécessaire modifiée : ~d~n", [Mods]),
    findall(1, ( member(_-compilation(_, _, _, _, _, _, Rs, _), Ps), memberchk(limite_necessaire(_), Rs) ), Ls), length(Ls, NL),
    format(Ctl, "lignes portant au moins une note limite_necessaire : ~d~n", [NL]),
    length(Es, NE), format(Ctl, "ÉCARTS (clé, type, suffisante, statut, famille, raisons propres, notes sans nécessaire modifiée) : ~d~n", [NE]),
    forall(member(E, Es), format(Ctl, "  ~q~n", [E])),
    (   Es == [] -> true ; throw(error(ecarts_de_compilation(NE), _)) ).

pairs_a_pairs([], [], []).
pairs_a_pairs([A|As], [B|Bs], [A-B|Ps]) :- pairs_a_pairs(As, Bs, Ps).

ecart(compilation(N, L, _, _, _, _, _, _), compilation(N2, L2, _, _, _, _, _, _), cle(N-L, N2-L2)) :- N-L \== N2-L2.
ecart(compilation(N, L, T, _, _, _, _, _), compilation(_, _, T2, _, _, _, _, _), type(N-L, T, T2)) :- T \== T2.
ecart(compilation(N, L, _, S, _, _, _, _), compilation(_, _, _, S2, _, _, _, _), suffisante(N-L)) :- S \== S2.
ecart(compilation(N, L, _, _, _, St, _, _), compilation(_, _, _, _, _, St2, _, _), statut(N-L, St, St2)) :- St \== St2.
ecart(compilation(N, L, _, _, _, _, _, Fa), compilation(_, _, _, _, _, _, _, Fa2), famille(N-L)) :- Fa \== Fa2.
ecart(compilation(N, L, _, _, _, _, Rs, _), compilation(_, _, _, _, _, _, Rs2, _), raisons_propres(N-L)) :-
    exclude(est_limite, Rs2, Rs3), Rs3 \== Rs.
ecart(compilation(N, L, _, _, Ne, _, _, _), compilation(_, _, _, _, Ne2, _, Rs2, _), note_sans_changement(N-L)) :-
    Ne == Ne2, include(est_limite, Rs2, Ls), Ls \== [], Ls \== [limite_necessaire(garde_echoue)].
ecart(compilation(N, L, _, _, Ne, _, _, _), compilation(_, _, _, _, Ne2, _, Rs2, _), vide_sans_note(N-L)) :-
    Ne \== Ne2, Ne2 == aucune, \+ memberchk(limite_necessaire(necessaire_vide), Rs2).
est_limite(limite_necessaire(_)).

% --- L'analyse -------------------------------------------------------------------------------------------------------------------

analyser(As, Bs, Sortie, Graine, Etude) :-
    pairs_a_pairs(As, Bs, Ps),
    findall(M, ( member(A-B, Ps), A = compilation(N, L, T, _, Na, St, _, _), B = compilation(_, _, _, _, Nb, _, Rb, _), Na \== Nb,
                 modifiee(N, L, T, St, Na, Nb, Rb, M) ), Ms),
    verifier_affaiblissement(Ms),
    verifier_idempotence(Ms),
    ecrire_lignes(Sortie, Ms),
    tableaux(Sortie, Ps, Ms),
    compilee_modifiees(Sortie, Ps, Ms, Etude),
    effets_indirects(Sortie, Ps),
    videes(Sortie, Ms),
    gardes(Sortie, Ps),
    controle_portee_sure(Sortie, Ms),
    comparer_ancien(Sortie, Ms),
    echantillon(Sortie, Ms, Graine).

% m(N, L, T, St, F0, F1, Notes, Info) ; F1 = aucune ou la formule ; Info = info(Causes, NbTop, NbOu) rejoué par la règle sur N0
modifiee(N, L, T, St, requete(_, F0), Nb, Rb, m(N, L, T, St, F0, F1, Notes, Info)) :-
    (   Nb == aucune -> F1 = aucune ; Nb = requete(_, F1) ),
    findall(R, member(limite_necessaire(R), Rb), Notes),
    (   necessaire_separee:affiner_ligne(N, L, F0, F1r, Lims, Info)
    ->  ( F1r == F1, Lims == Notes -> true ; throw(error(rejeu_different(N-L, F1r, F1, Lims, Notes), _)) )
    ;   throw(error(rejeu_impossible(N-L), _))
    ).

% N1 est faite d'atomes de N0 et N0 implique N1 (monotone) ; puis inclusion.pl
verifier_affaiblissement(Ms) :-
    forall(member(m(N, L, _, _, F0, F1, _, _), Ms),
           (   F1 == aucune -> true
           ;   atomes_de(F1, A1), atomes_de(F0, A0),
               ( subset(A1, A0) -> true ; throw(error(atome_ajoute(N-L), _)) ),
               ( implique(F0, F1) -> true ; throw(error(nec_renforcee(N-L, F0, F1), _)) )
           )),
    % inclusion.pl, deux fois : avec le K historique (WordNet, WOLF : il peut ne pas établir un cas, « indetermine ») et avec un K sans
    % lexique, de convention (adaptation_04 et connaissances_essai de tests/plunit : tout atome n'est lié qu'à lui-même), qui juge la structure
    findall(V-N-L, ( member(m(N, L, _, _, F0, F1, _, _), Ms), F1 \== aucune, verdict_inclusion(N, L, F0, F1, V) ), Vs),
    findall(V-N-L, ( member(m(N, L, _, _, F0, F1, _, _), Ms), F1 \== aucune, verdict_inclusion_structurel(N, L, F0, F1, V) ), Vc),
    nb_setval(inclusion_verdicts, inclusion(Vs, Vc)),
    forall(member(Nom-Vx, [historique-Vs, structurel-Vc]),
           (   aggregate_all(count, member(oui-_-_, Vx), NO), length(Vx, NT),
               format(user_error, "inclusion.pl (K ~w) : ~d oui sur ~d lignes non vidées~n", [Nom, NO, NT]) )),
    % les verdicts non (un contre-exemple) sont une anomalie : rapportés, jamais tus
    findall(N-L, ( member(non-N-L, Vc) ; member(non-N-L, Vs) ), Nons),
    (   Nons == [] -> true ; throw(error(inclusion_non(Nons), _)) ).

atomes_de(F, As) :- ( F = et(Fs) ; F = ou(Fs) ), !, findall(A, ( member(G, Fs), atomes_de(G, Ag), member(A, Ag) ), As0), sort(As0, As).
atomes_de(A, [A]).

implique(F0, F1) :- forall(clause_dnf(F0, Cl), satisfait(F1, Cl)).
clause_dnf(et(Fs), Cl) :- !, clauses_liste(Fs, Cl).
clause_dnf(ou(Fs), Cl) :- !, member(F, Fs), clause_dnf(F, Cl).
clause_dnf(A, [A]).
clauses_liste([], []).
clauses_liste([F|Fs], Cl) :- clause_dnf(F, C1), clauses_liste(Fs, C2), append(C1, C2, Cl).
satisfait(et(Fs), Cl) :- !, forall(member(F, Fs), satisfait(F, Cl)).
satisfait(ou(Fs), Cl) :- !, member(F, Fs), satisfait(F, Cl), !.
satisfait(A, Cl) :- memberchk(A, Cl).

verdict_inclusion(N, L, F0, F1, V) :-
    (   catch(call_with_time_limit(20, inclusion:inclusion(adaptateur_historique, aucune, requete(N, F0), requete(N, F1),
                                                            [langue_requete(L)], R)), E, R = erreur(E))
    ->  ( R == oui -> V = oui ; R = non(_) -> V = non ; R = indetermine(Raison) -> V = indetermine(Raison) ; V = autre(R) )
    ;   V = echec
    ).

verdict_inclusion_structurel(N, L, F0, F1, V) :-
    (   catch(call_with_time_limit(60, adaptation_04:inclusion(connaissances_essai, aucune, requete(N, F0), requete(N, F1), R)), E, R = erreur(E))
    ->  ( R == oui -> V = oui ; R = non(_) -> V = non ; R = indetermine(Raison) -> V = indetermine(Raison) ; V = autre(R) )
    ;   V = echec
    ).

verifier_idempotence(Ms) :-
    forall(( member(m(N, L, _, _, _, F1, _, _), Ms), F1 \== aucune ),
           (   necessaire_separee:affiner_ligne(N, L, F1, F2, _, _), F2 == F1 -> true
           ;   throw(error(non_idempotente(N-L), _)) )).

% --- Les écritures ---------------------------------------------------------------------------------------------------------------

ecrire_lignes(Sortie, Ms) :-
    directory_file_path(Sortie, 'lignes_modifiees.tsv', F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
        ( format(S, "notation\tlangue\ttype\tstatut\tcauses\tlimites\tatomes_a_haut\tou_introduits\tnec_vide\tN0\tN~n", []),
          forall(member(m(N, L, T, St, F0, F1, Notes, info(Cs, NT, NO)), Ms),
                 (   ( F1 == aucune -> V = oui ; V = non ),
                     format(S, "~w\t~w\t~w\t~w\t~q\t~q\t~d\t~d\t~w\t~q\t~q~n", [N, L, T, St, Cs, Notes, NT, NO, V, F0, F1]) )) ),
        close(S)).

% --- Les comptes de « compilee » (R7, L2 ; docs/RENFORCEMENT_SUFFISANTE.md, § 5 ter) ------------------------------------------------
%
% Aucune réimplémentation : la part de chaque ligne est renforcement:part_compilee/2, les comptes sont renforcement:comptes_de_compilee/2,
% l'écriture est renforcement:afficher_comptes_de_compilee/2 (le total, les deux parts, la part renforcée toujours dite, 0 compris). Une note
% renforcee(_) mal formée lève domain_error(note_renforcee, _) : rien n'est ignoré.

% modifiees_et_compilations(+Ps, +Ms, -MCs) : MCs = [M-C, ...], M un m/8 de Ms et C la ligne d'index « après » dont il vient (C porte les raisons).
% Ms est construit sur Ps, dans l'ordre, pour les seules lignes à nécessaire modifiée : les deux listes vont de pair ; sinon, erreur.
modifiees_et_compilations(Ps, Ms, MCs) :-
    findall(B, ( member(A-B, Ps), A = compilation(_, _, _, _, Na, _, _, _), B = compilation(_, _, _, _, Nb, _, _, _), Na \== Nb ), Cs),
    length(Ms, NM), length(Cs, NC),
    (   NM =:= NC -> true ; throw(error(modifiees_et_lignes_de_tailles_differentes(NM, NC), _)) ),
    pairs_a_pairs_cles(Ms, Cs, MCs).

pairs_a_pairs_cles([], [], []).
pairs_a_pairs_cles([M|Ms], [C|Cs], [M-C|MCs]) :-
    M = m(N, L, _, St, _, _, _, _), C = compilation(N2, L2, _, _, _, St2, _, _),
    (   N-L-St == N2-L2-St2 -> true ; throw(error(modifiee_et_ligne_discordantes(N-L-St, N2-L2-St2), _)) ),
    pairs_a_pairs_cles(Ms, Cs, MCs).

% ecrire_comptes_de_compilee(+Flux, +Titre, +Prefixe, +Langue, +Compilations, +Attendu) : écrit la ligne Titre, puis les comptes des Compilations (des
% lignes d'index) ; Langue : en, fr ou toutes (alors les deux). Prefixe commence chaque ligne des comptes. Attendu : le nombre de lignes compilee comptées d'autre part ; le total des deux
% parts doit lui être égal (sinon erreur : une ligne perdue ou comptée deux fois).
ecrire_comptes_de_compilee(S, Titre, Prefixe, Langue, Cs, Attendu) :-
    must_be(oneof([en, fr, toutes]), Langue),
    renforcement:comptes_de_compilee(Cs, comptes(E0, R0, PR0)),
    (   Langue == toutes -> Comptes = comptes(E0, R0, PR0)
    ;   findall(L-N, ( member(L-N, E0), L == Langue ), E), findall(L-N, ( member(L-N, R0), L == Langue ), R),
        findall(Rg-L-N, ( member(Rg-L-N, PR0), L == Langue ), PR),
        Comptes = comptes(E, R, PR)
    ),
    Comptes = comptes(Es, Rs, _),
    aggregate_all(sum(N), member(_-N, Es), TE), aggregate_all(sum(N), member(_-N, Rs), TR), Total is TE + TR,
    (   Total =:= Attendu -> true ; throw(error(comptes_de_compilee_incoherents(Langue, Total, Attendu), _)) ),
    with_output_to(string(T), renforcement:afficher_comptes_de_compilee(current_output, Comptes)),
    split_string(T, "\n", "", Lns0), exclude(==(""), Lns0, Lns),
    format(S, "~w~n", [Titre]),
    forall(member(Ln, Lns), format(S, "~w~w~n", [Prefixe, Ln])).

famille(frequence(_, _), f).
famille(option(_), o).
famille(alternative(_, _), a).
famille(conjoints_d_un_mot, a).
famille(etc, e).

familles_de(Cs, Fs) :- findall(F, ( member(C, Cs), famille(C, F) ), Fs0), sort(Fs0, Fs).

% une catégorie de marqueur (exclusive : une ligne y est comptée par sa seule famille, ou « mixte »)
categorie(Cs, Cat) :-
    familles_de(Cs, Fs),
    (   Fs = [F] -> Cat = F ; Fs == [] -> Cat = aucune ; Cat = mixte ).

tableaux(Sortie, Ps, Ms) :-
    directory_file_path(Sortie, 'tableaux.txt', F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), tableaux_(S, Ps, Ms), close(S)).

tableaux_(S, Ps, Ms) :-
    format(S, "# Palier P1 seul (le palier P2 n'est pas implémenté).~n~n", []),
    modifiees_et_compilations(Ps, Ms, MCs),
    forall(member(L, [en, fr]),
        (   findall(M, ( member(M, Ms), M = m(_, L, _, _, _, _, _, _) ), ML),
            findall(M-C, ( member(M-C, MCs), M = m(_, L, _, _, _, _, _, _) ), MCL),
            length(ML, NL),
            findall(1, ( member(compilation(_, L, T, _, requete(_, _), _, _, _)-_, Ps), memberchk(T, [scene, classe, gabarit, genre]) ), Vis), length(Vis, NVis),
            format(S, "## Langue ~w : ~d lignes à nécessaire modifiée (sur ~d lignes visées par le type)~n", [L, NL, NVis]),
            % par statut
            forall(member(St, [compilee, partielle, non_prise_en_charge, invalide]),
                   (   St == compilee
                   ->  findall(C, member(m(_, _, _, compilee, _, _, _, _)-C, MCL), CsC),
                       aggregate_all(count, member(m(_, _, _, compilee, _, _, _, _), ML), KC0),
                       ecrire_comptes_de_compilee(S, "  statut compilee :", "    ", L, CsC, KC0)                       % R7, L2
                   ;   aggregate_all(count, member(m(_, L, _, St, _, _, _, _), ML), K), format(S, "  statut ~w : ~d~n", [St, K]) )),
            % par type
            forall(member(T, [scene, classe, gabarit, genre]),
                   (   aggregate_all(count, member(m(_, L, T, _, _, _, _, _), ML), K), format(S, "  type ~w : ~d~n", [T, K]) )),
            % par famille de marqueur (non exclusive : une ligne peut compter dans plusieurs)
            forall(member(Fam-Nom, [f-'fréquence (F)', o-'option (O)', a-'alternative (A)', e-'etc. atome (E)']),
                   (   aggregate_all(count, ( member(m(_, L, _, _, _, _, _, info(Cs, _, _)), ML), familles_de(Cs, Fs), memberchk(Fam, Fs) ), K),
                       aggregate_all(count, ( member(m(_, L, _, _, _, _, _, info(Cs, _, _)), ML), categorie(Cs, Fam) ), KE),
                       findall(C, ( member(m(_, _, _, compilee, _, _, _, info(Cs, _, _))-C, MCL), familles_de(Cs, Fs), memberchk(Fam, Fs) ), CsC),
                       aggregate_all(count, ( member(m(_, L, _, compilee, _, _, _, info(Cs, _, _)), ML), familles_de(Cs, Fs), memberchk(Fam, Fs) ), KC0),
                       format(S, "  famille ~w : ~d lignes (dont ~d de cette seule famille)~n", [Nom, K, KE]),
                       ecrire_comptes_de_compilee(S, "    dont compilee :", "      ", L, CsC, KC0) )),                    % R7, L2
            aggregate_all(count, ( member(m(_, L, _, _, _, _, _, info(Cs, _, _)), ML), categorie(Cs, mixte) ), KM),
            format(S, "  familles mêlées : ~d~n", [KM]),
            % la spécification est muette sur l'alternance de nombre ou de déterminant d'un « ou » libre (« un, ou des, ange ») : la règle le
            % lit comme un groupe (région haute). Les lignes concernées (un « ou » entre deux déterminants) :
            findall(N, ( member(m(N, L, _, _, _, _, _, info(Cs, _, _)), ML), memberchk(alternative(libre, groupe), Cs), alternance_libre(N, L) ), Alt0),
            sort(Alt0, Alt), length(Alt, KAlt),
            format(S, "  « ou » libre entre déterminants ou numéraux, lu comme un groupe (spécification muette) : ~d lignes~n", [KAlt]),
            % hors etc seul
            aggregate_all(count, ( member(m(_, L, _, _, _, _, _, info(Cs, _, _)), ML), \+ Cs = [etc] ), KH),
            format(S, "  hors lignes dont la seule cause est « etc. » : ~d~n", [KH]),
            % causes détaillées
            format(S, "  causes détaillées (lignes ayant la cause) :~n", []),
            findall(C, ( member(m(_, L, _, _, _, _, _, info(Cs, _, _)), ML), member(C, Cs) ), Cs0), msort(Cs0, Cs1), clumped(Cs1, Cl),
            forall(member(C-K, Cl), format(S, "    ~q : ~d~n", [C, K])),
            % limites
            format(S, "  limites (lignes) :~n", []),
            findall(Nom1, ( member(m(_, L, _, _, _, _, Notes, _), ML), member(R, Notes), functor(R, Nom1, _) ), Ns0), msort(Ns0, Ns1), clumped(Ns1, ClN),
            forall(member(N1-K, ClN), format(S, "    ~w : ~d~n", [N1, K])),
            aggregate_all(count, ( member(m(_, L, _, _, _, _, Notes, _), ML), Notes \== [] ), KL),
            format(S, "  lignes portant au moins une limite : ~d~n", [KL]),
            % atomes, ou, nécessaires vidées
            aggregate_all(sum(NT), member(m(_, L, _, _, _, _, _, info(_, NT, _)), ML), SNT),
            aggregate_all(sum(NO), member(m(_, L, _, _, _, _, _, info(_, _, NO)), ML), SNO),
            aggregate_all(count, member(m(_, L, _, _, _, aucune, _, _), ML), KV),
            format(S, "  atomes passés à ⊤ : ~d ; « ou » introduits : ~d ; nécessaires vidées (Nec = aucune) : ~d~n", [SNT, SNO, KV]),
            forall(member(Fam-Nom, [f-'F', o-'O', a-'A', e-'E']),
                   (   aggregate_all(count, ( member(m(_, L, _, _, _, aucune, _, info(Cs, _, _)), ML), categorie(Cs, Fam) ), KVf),
                       format(S, "    vidées dont la seule famille est ~w : ~d~n", [Nom, KVf]) )),
            aggregate_all(count, ( member(m(_, L, _, _, _, aucune, _, info(Cs, _, _)), ML), categorie(Cs, mixte) ), KVm),
            format(S, "    vidées de familles mêlées : ~d~n", [KVm]),
            nl(S)
        )),
    format(S, "# Bornes de l'étude (ETUDE_MODALITES § 5.3 ; P1 + P2, estimateur) : nécessaire modifiée 574 – 836 en, 587 – 818 fr~n", []),
    forall(member(L, [en, fr]),
           (   aggregate_all(count, ( member(m(_, L, _, _, _, _, _, info(Cs, _, _)), Ms), \+ Cs = [etc] ), KH),
               format(S, "  ~w : ~d lignes P1 hors « etc. »~n", [L, KH]) )).

% les lignes `compilee` modifiées, et la liste de l'étude (§ 4.2) une à une
compilee_modifiees(Sortie, Ps, Ms, Etude) :-
    directory_file_path(Sortie, 'compilee_modifiees.tsv', F),
    findall(m(N, L, T, F0, F1, Notes, Info), member(m(N, L, T, compilee, F0, F1, Notes, Info), Ms), Cm),
    modifiees_et_compilations(Ps, Ms, MCs),
    findall(C, member(m(_, _, _, compilee, _, _, _, _)-C, MCs), CsC),
    etude_liste(Liste),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
        (   length(Cm, NCm),
            ecrire_comptes_de_compilee(S, "# Lignes compilee à nécessaire modifiée :", "# ", toutes, CsC, NCm),    % R7, L2 : en commentaire (« # »)
            format(S, "notation\tlangue\tdans_l_etude\tcauses\tN0\tN\tlimites\tatomes_retires_etude_bas\tatomes_retires_etude_haut~n", []),
            forall(member(m(N, L, _, F0, F1, Notes, info(Cs, _, _)), Cm),
                   (   ( memberchk(N-L, Liste) -> E = oui ; E = non ),
                       etude_atomes(Etude, N, L, Bas, Haut),
                       format(S, "~w\t~w\t~w\t~q\t~q\t~q\t~q\t~w\t~w~n", [N, L, E, Cs, F0, F1, Notes, Bas, Haut]) )),
            format(S, "# Lignes de l'étude absentes de la liste ci-dessus (nécessaire non modifiée, ou autre statut) :~n", []),
            forall(( member(N-L, Liste), \+ member(m(N, L, _, _, _, _, _), Cm) ),
                   (   etude_atomes(Etude, N, L, Bas, Haut),
                       format(S, "~w\t~w\tnon_modifiee_ou_autre_statut\t\t\t\t\t~w\t~w~n", [N, L, Bas, Haut]) ))
        ),
        close(S)).

etude_liste([ '11F42122'-en, '11I62(DAVID)33'-en, '31E228'-en, '94N322'-en, '96A3431'-en,
              '11F4232'-en, '11P110'-en, '11Q7112'-en, '42B54'-en, '43A4321'-en, '46C1319'-en, '73C4231'-en, '94P311'-en,
              '73A14'-fr, '11P110'-fr, '11Q7112'-fr, '43A4321'-fr, '46C1319'-fr, '73C4231'-fr, '48A987'-fr, '49E3952(SEPARATION)'-fr ]).

etude_atomes(aucune, _, _, '-', '-') :- !.
etude_atomes(Fichier, N, L, Bas, Haut) :-
    (   etude_lignes(Fichier, Ls), member(L-N-Bas0-Haut0, Ls) -> Bas = Bas0, Haut = Haut0 ; Bas = '?', Haut = '?' ).
:- dynamic etude_cache/2.
etude_lignes(Fichier, Ls) :-
    (   etude_cache(Fichier, Ls0) -> Ls = Ls0
    ;   read_file_to_string(Fichier, Txt, [encoding(utf8)]), split_string(Txt, "\n", "", Lns),
        findall(L-N-Bas-Haut, ( member(Ln, Lns), split_string(Ln, "\t", "", [Ls0, Ns0, _St, _Ty, _Rs, _Cause, _Borne, Bas0, Haut0|_]),
                                Ls0 \== "langue", atom_string(L, Ls0), atom_string(N, Ns0), atom_string(Bas, Bas0), atom_string(Haut, Haut0) ), Ls),
        assertz(etude_cache(Fichier, Ls))
    ).

% --- Les effets indirects ----------------------------------------------------------------------------------------------------------

effets_indirects(Sortie, Ps) :-
    directory_file_path(Sortie, 'effets_indirects.txt', F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), effets_(S, Ps), close(S)).

effets_(S, Ps) :-
    format(S, "# Effets indirects de la compilation séparée (conclusions inchangées : INV-NEC)~n~n", []),
    % (a) sans_suffisante : toute ligne compilee ou partielle dont Q_n devient aucune sort du diagnostic sans_suffisante (codage.pl : une
    % Q_n vide ne demande aucun calcul de N0). Compte statique : les lignes dont Q_n existait et devient aucune
    forall(member(L, [en, fr]),
        (   aggregate_all(count, ( member(compilation(_, L, _, _, Na, St, _, _)-compilation(_, _, _, _, Nb, _, _, _), Ps),
                                   memberchk(St, [compilee, partielle]), Na \== aucune, Nb == aucune ), K1),
            aggregate_all(count, ( member(compilation(_, L, _, _, Na, St, _, _)-compilation(_, _, _, _, Nb, _, _, _), Ps),
                                   memberchk(St, [compilee, partielle]), Na \== aucune, Nb \== aucune, Na \== Nb ), K2),
            format(S, "(a) ~w : lignes compilee ou partielle dont Q_n devient aucune (retirées pour toujours du diagnostic sans_suffisante) : ~d ; Q_n modifiée mais non vidée : ~d~n", [L, K1, K2]) )),
    % (b) clés d'index (codage:indexer/0) : les clés de Q_n des lignes compilee ou partielle
    forall(member(L, [en, fr]),
        (   findall(Aj-Re-NcA-NcB,
                    ( member(compilation(_, L, _, _, Na, St, _, _)-compilation(_, L, _, _, Nb, _, _, _), Ps), Na \== Nb,
                      memberchk(St, [compilee, partielle]), Na = requete(_, Fa),
                      cles_de(Fa, Ka, NcA), cles_de_requete(Nb, Kb, NcB),
                      subtract(Kb, Ka, Aj0), subtract(Ka, Kb, Re0), length(Aj0, Aj), length(Re0, Re) ),
                    Rs),
            aggregate_all(sum(A), member(A-_-_-_, Rs), SA), aggregate_all(sum(R), member(_-R-_-_, Rs), SR),
            aggregate_all(sum(Ca), member(_-_-Ca-_, Rs), SCa), aggregate_all(sum(Cb), member(_-_-_-Cb, Rs), SCb),
            length(Rs, NL), aggregate_all(count, ( member(A-_-_-_, Rs), A > 0 ), NLA),
            format(S, "(b) ~w : sur ~d lignes compilee/partielle à Q_n modifiée : clés d'index ajoutées ~d (sur ~d lignes), retirées ~d ; clauses DNF de Q_n : ~d avant, ~d après~n", [L, NL, SA, NLA, SR, SCa, SCb]) )),
    % (c) voie 4 : non mesurée ici
    format(S, "~n(c) codes rendus incomplets par Q_n (voie 4), avant et après : non mesuré par cet outil (il demande des documents et le calcul de Q_n ; voir le rapport).~n", []),
    % anomalies : détecteurs en erreur, invalide
    forall(member(L, [en, fr]),
        (   aggregate_all(count, ( member(_-compilation(_, L, _, _, _, invalide, _, _), Ps) ), KI),
            aggregate_all(count, ( member(compilation(_, L, _, _, _, Sa, _, _)-compilation(_, _, _, _, _, Sb, _, _), Ps), Sb == invalide, Sa \== invalide ), KIn),
            aggregate_all(count, ( member(_-compilation(_, L, _, _, _, _, Rs, _), Ps), member(detecteur_en_erreur(_, _), Rs) ), KD),
            format(S, "~w : lignes invalide après ~d (nouvelles : ~d) ; détecteurs en erreur après : ~d~n", [L, KI, KIn, KD]) )),
    (   nb_getval(inclusion_verdicts, inclusion(Vs, Vc))
    ->  forall(member(Nom-Vx, [historique-Vs, structurel-Vc]),
               (   aggregate_all(count, member(oui-_-_, Vx), NO), length(Vx, NT),
                   findall(Genre, ( member(V-_-_, Vx), V \== oui, genre_de_verdict(V, Genre) ), Gs0), msort(Gs0, Gs1), clumped(Gs1, Gs),
                   format(S, "inclusion.pl N0 ⊆ N (K ~w) : ~d oui sur ~d ; autres : ~q~n", [Nom, NO, NT, Gs]) ))
    ;   true ).

genre_de_verdict(indetermine(R), indetermine(F)) :- !, ( compound(R) -> functor(R, F, _) ; F = R ).
genre_de_verdict(V, F) :- ( compound(V) -> functor(V, F, _) ; F = V ).

cles_de(F, Ks, N) :- findall(K, ( codage:cas_dnf(F, As), codage:cle_de_clause(As, K) ), Ks0), sort(Ks0, Ks), aggregate_all(count, codage:cas_dnf(F, _), N).
cles_de_requete(aucune, [], 0) :- !.
cles_de_requete(requete(_, F), Ks, N) :- cles_de(F, Ks, N).

% --- L'échantillon pour l'adjudication --------------------------------------------------------------------------------------------
%
% 60 lignes modifiées, 30 en et 30 fr, dont la moitié à limite ; stratifiées par cause (une strate par cause principale, tour de rôle) ;
% tirées par empreinte : le classement d'une strate est celui de sha1(GRAINE:notation:langue). Le fichier d'adjudication ne dit rien de
% la règle : le libellé entier, la lecture numérotée, N0 et N en clair.

echantillon(Sortie, Ms, Graine) :-
    directory_file_path(Sortie, 'echantillon_60.tsv', F1), directory_file_path(Sortie, 'echantillon_60_cles.tsv', F2),
    findall(Ch, ( member(L, [en, fr]), member(Lim, [avec, sans]), choisir(Ms, Graine, L, Lim, 15, Ch) ), Chs),
    append(Chs, Sel0),
    sort(Sel0, Sel1),
    maplist(cle_de_tri(Graine), Sel1, Sel2), keysort(Sel2, Sel3), pairs_values(Sel3, Sel),
    length(Sel, NSel),
    setup_call_cleanup(open(F1, write, S1, [encoding(utf8)]),
        (   format(S1, "id\tnotation\tlangue\tlibelle\tlecture_numerotee\tN0\tN\tverdict (oui / non / douteux)\tcommentaire~n", []),
            forall(nth1(I, Sel, M), ecrire_pour_adjudication(S1, I, M)) ),
        close(S1)),
    setup_call_cleanup(open(F2, write, S2, [encoding(utf8)]),
        (   format(S2, "id\tnotation\tlangue\tstrate\tcauses\tlimites~n", []),
            forall(nth1(I, Sel, m(N, L, _, _, _, _, Notes, info(Cs, _, _))), ( strate(Cs, Notes, Sr), id_de(I, Id), format(S2, "~w\t~w\t~w\t~w\t~q\t~q~n", [Id, N, L, Sr, Cs, Notes]) )) ),
        close(S2)),
    format(user_error, "échantillon : ~d lignes~n", [NSel]).

cle_de_tri(Graine, m(N, L, A, B, C, D, E, F), K-m(N, L, A, B, C, D, E, F)) :-
    format(atom(T), "~w:~w:~w:ordre", [Graine, N, L]), sha_hash(T, H, [algorithm(sha1)]), hash_atom(H, K).

% une strate : la cause principale, dans un ordre de priorité
strate(Cs, Notes, Sr) :-
    (   Notes = [_|_] -> Lim = avec_limite ; Lim = sans_limite ),
    (   member(option(_), Cs) -> C = option
    ;   member(frequence(_, R), Cs) -> format(atom(C), "frequence_~w", [R])
    ;   member(alternative(parenthesee, G), Cs) -> format(atom(C), "alternative_parenthesee_~w", [G])
    ;   member(conjoints_d_un_mot, Cs) -> C = alternative_conjoints_d_un_mot
    ;   member(alternative(libre, G), Cs) -> format(atom(C), "alternative_libre_~w", [G])
    ;   member(etc, Cs) -> C = etc
    ;   C = autre ),
    format(atom(Sr), "~w/~w", [C, Lim]).

choisir(Ms, Graine, L, Lim, K, Choix) :-
    findall(Sr-(Hs-M), ( member(M, Ms), M = m(N, L, _, _, _, _, Notes, info(Cs, _, _)),
                         ( Lim == avec -> Notes \== [] ; Notes == [] ),
                         strate(Cs, Notes, Sr0), sub_atom(Sr0, B, _, _, '/'), sub_atom(Sr0, 0, B, _, Sr),
                         format(atom(T), "~w:~w:~w", [Graine, N, L]), sha_hash(T, H, [algorithm(sha1)]), hash_atom(H, Hs) ),
            Cand0),
    keysort(Cand0, Cand1), group_pairs_by_key(Cand1, Gs0),
    findall(Sr-Lst, ( member(Sr-Vs, Gs0), keysort(Vs, Lst) ), Gs),
    tour_de_role(Gs, K, Choix).

% tour de rôle sur les strates : à chaque tour, le premier (par empreinte) de chaque strate restante, dans l'ordre des empreintes
tour_de_role(_, 0, []) :- !.
tour_de_role([], _, []) :- !.
tour_de_role(Gs, K, Choix) :-
    findall(H-M, member(_-[H-M|_], Gs), Tete0), keysort(Tete0, Tete),
    length(Tete, NT),
    (   NT =< K -> Pris = Tete ; length(Pris, K), append(Pris, _, Tete) ),
    pairs_values(Pris, Ms1), length(Ms1, Nt), K1 is K - Nt,
    findall(Sr-Rest, ( member(Sr-[_|Rest], Gs), Rest \== [] ), Gs1),
    tour_de_role(Gs1, K1, Choix1), append(Ms1, Choix1, Choix).

id_de(I, Id) :- ( I < 10 -> format(atom(Id), "S0~d", [I]) ; format(atom(Id), "S~d", [I]) ).

ecrire_pour_adjudication(S, I, m(N, L, _, _, F0, F1, _, _)) :-
    iconclass:libelle(N, L, Texte),
    libelles_lus:partie(N, L, 1, _, _, _, Ph),
    findall(Mot, ( member(phrase(Ms), Ph), member(mot(K, Forme, _, _, _, _, _, _, _), Ms), format(atom(Mot), "~d:~w", [K, Forme]) ), Mots),
    atomic_list_concat(Mots, ' ', Lecture),
    en_clair(F0, T0), ( F1 == aucune -> T1 = '(aucune condition)' ; en_clair(F1, T1) ),
    id_de(I, Id),
    format(S, "~w\t~w\t~w\t~w\t~w\t~w\t~w\t\t~n", [Id, N, L, Texte, Lecture, T0, T1]).

en_clair(et(Fs), T) :- !, maplist(en_clair, Fs, Ts), atomic_list_concat(Ts, ' ET ', T0), atomic_list_concat(['(', T0, ')'], T).
en_clair(ou(Fs), T) :- !, maplist(en_clair, Fs, Ts), atomic_list_concat(Ts, ' OU ', T0), atomic_list_concat(['(', T0, ')'], T).
en_clair(type(V, W), T) :- !, mot_de(V, K), format(atom(T), "type:~w@~w", [W, K]).
en_clair(nom(V, Ks), T) :- !, mot_de(V, K), atomic_list_concat(Ks, '|', Kn), format(atom(T), "nom:~w@~w", [Kn, K]).
en_clair(evenement(V, W), T) :- !, mot_de(V, K), format(atom(T), "evenement:~w@~w", [W, K]).
en_clair(genre(W), T) :- !, format(atom(T), "genre:~w", [W]).
en_clair(A, T) :- format(atom(T), "~q", [A]).
mot_de(v(Nom), K) :- ( atom(Nom), atomic_list_concat([_, P, K0], '_', Nom) -> format(atom(K), "~w.~w", [P, K0]) ; K = Nom ).

% un « or » / « ou » dont le mot suivant est un déterminant ou un numéral, et le mot précédent (ou celui d'avant une virgule) aussi
alternance_libre(N, L) :-
    libelles_lus:partie(N, L, 1, _, _, _, Ph), member(phrase(Ms), Ph),
    nth1(I, Ms, mot(_, F0, _, _, _, _, _, _, _)), downcase_atom(F0, F), memberchk(F, [or, ou]),
    J is I + 1, nth1(J, Ms, mot(_, _, _, Uj, _, _, _, _, _)), memberchk(Uj, ['DET', 'NUM']),
    Iv is I - 1, nth1(Iv, Ms, mot(_, Fv, _, Uv, _, _, _, _, _)),
    (   memberchk(Uv, ['DET', 'NUM']) -> true
    ;   Fv == ',', Iw is I - 2, nth1(Iw, Ms, mot(_, _, _, Uw, _, _, _, _, _)), memberchk(Uw, ['DET', 'NUM']) ), !.

% --- Les nécessaires vidées, une à une (avenant D3) ----------------------------------------------------------------------------------
%
% videes_causes.tsv : pour chaque ligne dont Q_n devient aucune, la cause principale (un groupe libre : la paire des catégories des deux
% conjoints) ; tableau dans videes_tableau.txt

cause_principale(Cs, C) :-
    (   member(detail(P), Cs), P \= conjoints(_) -> format(atom(C), "groupe_libre(~w)", [P])
    ;   member(option(_), Cs) -> C = option
    ;   member(frequence(_, R), Cs) -> format(atom(C), "frequence(~w)", [R])
    ;   member(alternative(parenthesee, G), Cs) -> format(atom(C), "alternative_parenthesee(~w)", [G])
    ;   member(alternative(libre, G), Cs) -> format(atom(C), "alternative_libre(~w)", [G])
    ;   member(conjoints_d_un_mot, Cs) -> C = conjoints_d_un_mot
    ;   member(etc, Cs) -> C = etc
    ;   C = autre
    ).

videes(Sortie, Ms) :-
    directory_file_path(Sortie, 'videes_causes.tsv', F1), directory_file_path(Sortie, 'videes_tableau.txt', F2),
    findall(v(N, L, St, C, Cs, F0), ( member(m(N, L, _, St, F0, aucune, _, info(Cs, _, _)), Ms), cause_principale(Cs, C) ), Vs),
    setup_call_cleanup(open(F1, write, S1, [encoding(utf8)]),
        (   format(S1, "notation\tlangue\tstatut\tcause_principale\ttoutes_les_causes\tN0~n", []),
            forall(member(v(N, L, St, C, Cs, F0), Vs), format(S1, "~w\t~w\t~w\t~w\t~q\t~q~n", [N, L, St, C, Cs, F0])) ),
        close(S1)),
    setup_call_cleanup(open(F2, write, S2, [encoding(utf8)]),
        forall(member(L, [en, fr]),
               (   findall(C, member(v(_, L, _, C, _, _), Vs), C0), msort(C0, C1), clumped(C1, Cl), length(C0, T),
                   format(S2, "## ~w : ~d nécessaires vidées (Q_n = aucune), par cause principale~n", [L, T]),
                   forall(member(C-K, Cl), format(S2, "  ~w : ~d~n", [C, K])),
                   findall(1, ( member(v(_, L, St, _, _, _), Vs), memberchk(St, [compilee, partielle]) ), Cp), length(Cp, NCp),
                   format(S2, "  dont lignes compilee ou partielle : ~d~n~n", [NCp]) )),
        close(S2)).

% --- Les gardes d'affaiblissement qui ont échoué (avenant D4) : N0 gardée, note garde_echoue ----------------------------------------------

gardes(Sortie, Ps) :-
    directory_file_path(Sortie, 'gardes_echoues.txt', F),
    findall(N-L, ( member(_-compilation(N, L, _, _, _, _, Rs, _), Ps), memberchk(limite_necessaire(garde_echoue), Rs) ), Gs),
    length(Gs, K),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
        ( format(S, "lignes dont le garde d'affaiblissement a échoué (N0 gardée, note garde_echoue) : ~d~n", [K]),
          forall(member(N-L, Gs), format(S, "  ~w ~w~n", [N, L])) ),
        close(S)),
    format(user_error, "gardes échoués : ~d~n", [K]).

% --- L'invariant « pas de note = portée sûre » (avenant D5), sur tout l'index ------------------------------------------------------------
%
% Détecteur indépendant de la règle : une ligne dont Q_n a été modifiée SANS note ne doit contenir dans son libellé aucune alternative libre
% d'une forme à portée incertaine : (L) « or/ou » dont le conjoint de gauche termine une énumération (précédé d'une virgule, à travers les
% mots d'un groupe nominal). Les lignes qui y contreviennent sont écrites, et une erreur est levée s'il y en a. Compté à part, sans
% être une violation : (R) « or/ou » dont a est précédé d'une préposition « of/de » (« a jug of wine or water » : le rattachement de « of »
% la lecture étroite est gardée, avec la note rattachement_incertain).

controle_portee_sure(Sortie, Ms) :-
    directory_file_path(Sortie, 'portee_sure.txt', F),
    findall(N-L-Cs, ( member(m(N, L, _, _, _, _, [], info(Cs, _, _)), Ms), forme_de_liste(N, L) ), Viol0), sort(Viol0, Viol),
    findall(N-L, ( member(m(N, L, _, _, _, _, [], info(Cs, _, _)), Ms), memberchk(conjoints_d_un_mot, Cs), conj_apres_of(N, L) ), R0), sort(R0, R),
    length(Viol, NV), length(R, NR),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
        ( format(S, "lignes modifiées sans note dont le libellé a une alternative en forme de liste (violations) : ~d~n", [NV]),
          forall(member(N-L-Cs, Viol), format(S, "  ~w ~w ~q~n", [N, L, Cs])),
          format(S, "lignes modifiées sans note dont a suit « of/de » (« a jug of wine or water » ; la note rattachement_incertain est exigée, violations) : ~d~n", [NR]),
          forall(member(N-L, R), format(S, "  ~w ~w~n", [N, L])) ),
        close(S)),
    format(user_error, "portée sûre : ~d violations, ~d cas « of » sans note (violations)~n", [NV, NR]),
    (   Viol == [], R == [] -> true ; throw(error(portee_non_sure_sans_note(NV, NR), _)) ).

% une conjonction « or/ou » (ou « and/or ») dont le mot de gauche (et son groupe) est précédé d'une virgule. Mot de gauche nominal : son groupe
% (DET, ADJ, NOUN, PROPN, NUM, « and/et », « of/de ») est précédé d'une virgule. Mot de gauche d'une autre catégorie (ADJ, VERB, ADV…) : une virgule
% et, avant elle, un mot de la même catégorie (« friendly, kind or neutral »). Le « ou » d'un « avec ou sans X » n'est pas une conjonction.
forme_de_liste(N, L) :-
    libelles_lus:partie(N, L, 1, _, _, _, Ph), member(phrase(Ms), Ph),
    nth1(I, Ms, mot(_, F0, _, _, _, _, _, _, _)), downcase_atom(F0, F), memberchk(F, [or, ou, 'and/or', 'et/ou']),
    I1 is I - 1, nth1(I1, Ms, mot(_, _, _, Ua, _, _, _, _, _)),
    (   memberchk(Ua, ['NOUN', 'PROPN'])
    ->  remonte_groupe(Ms, I1, S), S > 1, Ic is S - 1, nth1(Ic, Ms, mot(_, ',', _, _, _, _, _, _, _))
    ;   memberchk(Ua, ['ADJ', 'VERB', 'ADV']),
        Ic is I1 - 1, nth1(Ic, Ms, mot(_, ',', _, _, _, _, _, _, _)), Ip is Ic - 1, nth1(Ip, Ms, mot(_, _, _, Ua, _, _, _, _, _))
    ), !.

remonte_groupe(Ms, I, S) :-
    I0 is I - 1,
    (   I0 >= 1, nth1(I0, Ms, mot(_, F, _, U, _, _, _, _, _)),
        (   memberchk(U, ['DET', 'ADJ', 'NOUN', 'PROPN', 'NUM']) ; U == 'CCONJ', memberchk(F, [and, et]) ; U == 'ADP', memberchk(F, [of, de, du, des]) )
    ->  remonte_groupe(Ms, I0, S)
    ;   S = I ).

conj_apres_of(N, L) :-
    libelles_lus:partie(N, L, 1, _, _, _, Ph), member(phrase(Ms), Ph),
    nth1(I, Ms, mot(_, F0, _, _, _, _, _, _, _)), downcase_atom(F0, F), memberchk(F, [or, ou]),
    avant_conjonction(Ms, I, I1), nth1(I1, Ms, mot(_, _, _, Ua, _, _, _, _, _)), memberchk(Ua, ['NOUN', 'PROPN']),
    I2 is I1 - 1, nth1(I2, Ms, mot(_, Fo, _, 'ADP', _, _, _, _, _)), memberchk(Fo, [of, de, du, des]), !.

% l'indice du mot qui précède « or/ou », en passant « and/ » de « and/or » (« flowers and/or fruits »)
avant_conjonction(Ms, I, I1) :-
    I0 is I - 1,
    (   I0 > 2, nth1(I0, Ms, mot(_, '/', _, _, _, _, _, _, _)), I00 is I0 - 1, nth1(I00, Ms, mot(_, Fe, _, _, _, _, _, _, _)),
        downcase_atom(Fe, Fe1), memberchk(Fe1, [and, et])
    ->  I1 is I00 - 1
    ;   I1 = I0
    ).

% --- La comparaison avec une mesure antérieure (avenant D7 : les lignes qui ne sont plus vidées) -----------------------------------------

comparer_ancien(Sortie, Ms) :-
    nb_getval(ancien_tsv, Ancien),
    (   Ancien == aucun -> true
    ;   directory_file_path(Sortie, 'comparaison_ancien.txt', F),
        read_file_to_string(Ancien, Txt, [encoding(utf8)]), split_string(Txt, "\n", "", Lns),
        findall(N-L, ( member(Ln, Lns), split_string(Ln, "\t", "", Cols), Cols = [N0, L0, _, _, _, _, _, _, "oui"|_], N0 \== "notation",
                       atom_string(N, N0), atom_string(L, L0) ), Vieilles),
        findall(N-L, ( member(m(N, L, _, _, _, aucune, _, _), Ms) ), Nouvelles),
        sort(Vieilles, Vs), sort(Nouvelles, Ns),
        subtract(Vs, Ns, Plus), length(Vs, NV), length(Ns, NN), length(Plus, NP),
        findall(N-L, ( member(N-L, Plus), \+ memberchk(m(N, L, _, _, _, _, _, _), Ms) ), Intacts), length(Intacts, NI),
        findall(N-L-D, ( member(N-L, Plus), member(m(N, L, _, _, _, _, _, info(Cs, _, _)), Ms),
                         ( member(detail(conjoints(D0)), Cs) -> D = D0 ; member(alternative(libre, liste), Cs) -> D = liste ; D = autre ) ), Avec),
        findall(D, member(_-_-D, Avec), Ds0), msort(Ds0, Ds1), clumped(Ds1, Dcl),
        setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
            (   format(S, "nécessaires vidées avant les avenants (~w) : ~d ; après : ~d ; vidées avant et plus maintenant : ~d~n", [Ancien, NV, NN, NP]),
                format(S, "  dont lignes redevenues identiques à N0 (aucune modification) : ~d~n", [NI]),
                format(S, "  dont encore modifiées, par la cause de leur nouvelle modification : ~q~n", [Dcl]) ),
            close(S))
    ).
