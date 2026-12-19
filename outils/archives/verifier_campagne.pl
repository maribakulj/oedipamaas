/*  Vérifie le dossier d'archive d'une campagne (docs/ARCHIVAGE_CAMPAGNES.md, § 6) : relit CAMPAGNE.json et contrôle les champs, les
    rôles exigés (§ 2), les licences (§ 4), le cloisonnement (§ 5) et chaque empreinte : celles des fichiers en clair, et celles des
    membres des archives tar.xz, après extraction dans un dossier temporaire supprimé ensuite. Un fichier présent mais non déclaré est
    un écart.

        swipl outils/archives/verifier_campagne.pl -- DOSSIER_CAMPAGNE [--empreintes-interdites FICHIER]

    Sortie standard : tous les écarts, un par ligne (« ECART [code] message »), puis le bilan. Code de sortie : 0 aucun écart ;
    1 au moins un écart ; 2 usage ou erreur imprévue. Le dossier n'est jamais modifié.  */
:- initialization(main, main).
:- encoding(utf8).
:- use_module(archives_commun).
:- use_module(archives_verification).

main :-
    current_prolog_flag(argv, Argv),
    catch(lancer(Argv, Code), E, sortie_erreur(E, Code)),
    halt(Code).

lancer(Argv, Code) :-
    (   arguments(Argv, Dossier, Interdites) -> true
    ;   throw(archivage_refuse(usage('Usage : swipl outils/archives/verifier_campagne.pl -- DOSSIER_CAMPAGNE [--empreintes-interdites FICHIER]'))) ),
    (   Interdites == aucune -> Int = []
    ;   charger_empreintes_interdites(Interdites, Int) ),
    verifier_dossier(Dossier, [interdites(Int)], Ecarts),
    forall(member(ecart(C, M), Ecarts), format("ECART [~w] ~w~n", [C, M])),
    length(Ecarts, N),
    (   N =:= 0
    ->  format("Vérification : aucun écart (~w).~n", [Dossier]), Code = 0
    ;   format("Vérification : ~d écart(s) (~w).~n", [N, Dossier]), Code = 1 ).

arguments([D], D, aucune) :- \+ sub_atom(D, 0, _, _, '--'), !.
arguments([D, '--empreintes-interdites', F], D, F) :- !.
arguments(['--empreintes-interdites', F, D], D, F).

sortie_erreur(archivage_refuse(usage(M)), 2) :- !, format(user_error, "~w~n", [M]).
sortie_erreur(E, 2) :- print_message(error, E).
