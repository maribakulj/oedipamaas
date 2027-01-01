:- encoding(utf8).
/*  outils/ci/tests_sautes.tsv : la liste des tests plunit sautés en CI, régénérée du journal du job `tests` de main.

    Usage : swipl outils/ci/liste_tests_sautes.pl JOURNAL.log [SORTIE.tsv]        (SORTIE : outils/ci/tests_sautes.tsv)
    JOURNAL : gh api repos/<dépôt>/actions/jobs/<ID>/logs   (job `tests` d'une exécution de main).

    Source : les avertissements « SautPlunit: <fichier> : PLUNIT-SAUT <groupe ou test> : condition <but> fausse » du bilan de pytest
    (tests/test_plunit.py), un par groupe ou test. La colonne « levé par » vient de outils/ci/regles_sauts.pl. Un fichier annoncé
    sans aucune ligne PLUNIT-SAUT donne une ligne de groupe « * ». Même journal, même fichier.

    Échecs explicites (rien n'est écrit) : journal sans bilan de pytest, aucun saut trouvé, condition en erreur (PLUNIT-ERREUR),
    annonce illisible, saut sans règle (ou avec plusieurs) dans regles_sauts.pl.  */
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(pairs)).
:- use_module(library(pcre)).
:- use_module(library(readutil)).
:- use_module(regles_sauts).

:- initialization(main, main).

main([Journal]) :- !,
    source_file(main(_), F), file_directory_name(F, D), directory_file_path(D, 'tests_sautes.tsv', Sortie),
    generer(Journal, Sortie).
main([Journal, Sortie]) :- !, generer(Journal, Sortie).
main(_) :-
    format(user_error, "usage : swipl outils/ci/liste_tests_sautes.pl JOURNAL.log [SORTIE.tsv]~n", []),
    halt(2).

generer(Journal, Sortie) :-
    lignes(Journal, Lignes),
    ( member(L, Lignes), bilan_pytest(L) -> true ; throw(error(journal_sans_bilan_de_pytest(Journal), _)) ),
    convlist(annonce, Lignes, Annonces0),
    sort(Annonces0, Annonces),
    ( Annonces == [] -> throw(error(aucun_saut_dans_le_journal(Journal), _)) ; true ),
    exclude(est_erreur, Annonces, SansErreur),
    ( SansErreur == Annonces -> true ; throw(error(conditions_en_erreur_dans_le_journal(Journal), _)) ),
    group_pairs_by_key(Annonces, ParFichier),
    maplist(lignes_du_fichier, ParFichier, Ls0),
    append(Ls0, Rangs0),
    sort(Rangs0, Rangs),
    ecrire(Sortie, Rangs),
    length(Rangs, N), length(ParFichier, NF),
    format("~d sauts, ~d fichiers : ~w~n", [N, NF, Sortie]).

lignes(Journal, Lignes) :-
    setup_call_cleanup(open(Journal, read, S, [encoding(utf8)]), read_string(S, _, Texte0), close(S)),
    re_replace("\\x1b\\[[0-9;]*m"/g, "", Texte0, Texte),
    split_string(Texte, "\n", "\r", Lignes).

% le bilan de pytest, avec (-v) ou sans (-q) les « = », précédé ou non de l'horodatage du journal de GitHub
bilan_pytest(L) :- re_match("(^|Z |=+ )\\d+ (passed|failed)\\b.* in [0-9.]+s", L).

% annonce(+Ligne, -Fichier-Annonce) : une annonce SautPlunit du bilan de pytest
annonce(Ligne, Fichier-Annonce) :-
    re_matchsub("SautPlunit: (?<f>\\S+\\.pl) : (?<s>.*\\S)", Ligne, M, []),
    atom_string(Fichier, M.f),
    lire_annonce(M.s, Annonce).

lire_annonce(S, saut(Groupe, Cond)) :-
    string_concat("PLUNIT-SAUT ", _, S), !,
    (   re_matchsub("^PLUNIT-SAUT (?<ctx>.*?) : condition (?<cond>.*?) fausse( : .*)?$", S, M, []),
        term_string(Contexte, M.ctx),
        groupe(Contexte, Groupe),
        term_string(Cond0, M.cond),
        condition_canonique(Cond0, Cond)
    ->  true
    ;   throw(error(annonce_de_saut_illisible(S), _))
    ).
lire_annonce(S, erreur) :- string_concat("PLUNIT-ERREUR ", _, S), !.
lire_annonce(S, message(S)).

groupe(unit(G), Texte) :- format(string(Texte), "~w", [G]).
groupe(test(G, N, _Ligne), Texte) :- format(string(Texte), "~w:~w", [G, N]).

% module retiré et variables nommées « _ » : le journal les numérote au hasard
condition_canonique(Cond0, Cond) :-
    strip_module(Cond0, _, Cond),
    term_variables(Cond, Vs),
    maplist(=('$VAR'('_')), Vs).

est_erreur(_-erreur).

lignes_du_fichier(Fichier-As, Rangs) :-
    findall(G-C, member(saut(G, C), As), Sauts),
    (   Sauts == []
    ->  regle(Fichier, aucune, _, Levee), Rangs = [r(Fichier, "*", "annonce sans condition plunit", Levee)]
    ;   maplist(rang(Fichier), Sauts, Rangs)
    ).

rang(Fichier, Groupe-Cond, r(Fichier, Groupe, Texte, Levee)) :-
    regle(Fichier, Cond, Exigences, Levee),
    ( memberchk(non_nomme(_), Exigences) -> sans_arguments(Cond, Affichee) ; Affichee = Cond ),
    format(string(Texte), "~W", [Affichee, [quoted(true), numbervars(true), spacing(next_argument)]]).

sans_arguments(Cond, Nu) :-
    functor(Cond, Nom, N), functor(Nu, Nom, N),
    Nu =.. [_|Args], maplist(=('$VAR'('_')), Args).

regle(Fichier, Cond, Exigences, Levee) :-
    % le but est comparé après avoir figé ses variables : un motif ne les instancie pas
    copy_term(Cond, C1), numbervars(C1, 0, _, [singletons(false)]),
    findall(Cl-Es, ( regle_saut(Fichier, Motif, Cl, Es), subsumes_term(Motif, C1) ), Rs),
    (   Rs = [Classe-Exigences] -> levee_en_texte(Classe, Exigences, Levee)
    ;   length(Rs, N), throw(error(regles_de_saut(Fichier, Cond, trouvees(N), attendue(1)), _))
    ).

ecrire(Sortie, Rangs) :-
    setup_call_cleanup(
        open(Sortie, write, S, [encoding(utf8)]),
        (   format(S, "fichier\tgroupe\tcondition\tleve_par~n", []),
            forall(member(r(F, G, C, L), Rangs), format(S, "~w\t~s\t~s\t~s~n", [F, G, C, L]))
        ),
        close(S)).
