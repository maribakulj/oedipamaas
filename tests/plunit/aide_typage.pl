:- encoding(utf8).
/*  Outils partagés des tests de l'étape 2 (docs/ETAPE2_SENS_LIBELLES.md). Ce fichier n'est pas un fichier de tests (pas de
    préfixe test_) : la suite ne le lance pas seul.

    Graine des générateurs : fixée (20261224), remplacée par OEDIPAMAAS_GRAINE_TYPAGE ; nombre de tirages :
    OEDIPAMAAS_TYPAGE_CAS (défaut par test). Un échec génératif écrit la graine et le tirage sur la sortie d'erreur. */
:- module(aide_typage, [ graine/1, nombre_de_cas/2, permuter/2, sous_ensemble/2, dossier_temporaire/1, ecrire_fichier/2 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(filesex)).

graine(G) :-
    (   getenv('OEDIPAMAAS_GRAINE_TYPAGE', A), atom_number(A, G0), integer(G0) -> G = G0 ; G = 20261224 ).

nombre_de_cas(Defaut, N) :-
    (   getenv('OEDIPAMAAS_TYPAGE_CAS', A), atom_number(A, N0), integer(N0) -> N = N0 ; N = Defaut ).

permuter(L, P) :- random_permutation(L, P).

% un sous-ensemble aléatoire, dans l'ordre de la liste
sous_ensemble(L, S) :- include([_]>>(random(R), R < 0.5), L, S).

dossier_temporaire(D) :-
    tmp_file(typage, D),
    make_directory_path(D).

ecrire_fichier(Fichier, Termes) :-
    setup_call_cleanup(
        open(Fichier, write, S, [encoding(utf8)]),
        forall(member(T, Termes), ( write_term(S, T, [quoted(true)]), write(S, '.\n') )),
        close(S)).
