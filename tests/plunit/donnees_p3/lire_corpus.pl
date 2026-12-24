/*  Lecteur du corpus P3 (test_p3_invariants.pl).
    Usage :  RACINE=<dossier contenant oedipamaas/socle/> swipl -q lire_corpus.pl -- CORPUS SORTIE
    Charge interpretation.pl et ses voisins sous RACINE, puis passe chaque clause cas(Id, Langue, Texte, Phrases) du
    corpus à interpretation:interpreter/7 sous chaque réglage de reglage/4 et écrit res(Id, Reglage, R) dans SORTIE,
    R = faits(Fs) | echec | erreur(E). Aucune interprétation des faits ici.  */
:- encoding(utf8).
:- getenv('RACINE', R), atom_concat(R, '/oedipamaas/socle/interpretation', M), use_module(M).

% reglage(Nom, Genre, Options, Environnement)
reglage(description,            description, [], []).
reglage(notice,                 notice,      [], []).
reglage(notice_requis,          notice,      [ancrage(requis)], []).
reglage(notice_requis_recit,    notice,      [ancrage(requis), recit_rapporte(true)], []).
reglage(notice_requis_v2,       notice,      [ancrage(requis), variante_ancrage(v2)], []).
reglage(notice_construit_recit, notice,      [ancrage(par_construction), recit_rapporte(true)], []).
reglage(notice_passe_narratif,  notice,      [ancrage(par_construction), experience(passe_narratif)], []).
reglage(notice_refonte,         notice,      [], ['OEDIPAMAAS_REFONTE'-'1']).
reglage(surete_lexicale,        description, [], ['OEDIPAMAAS_SURETE'-'modalites,negations,nombres']).

poser_env(Env) :-
    unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'), unsetenv('OEDIPAMAAS_ANCRAGE'),
    forall(member(N-V, Env), setenv(N, V)).

lire(F, Cas) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_flux(S, Cas), close(S)).
lire_flux(S, Cs) :- read_term(S, T, []), ( T == end_of_file -> Cs = [] ; Cs = [T|R], lire_flux(S, R) ).

main :-
    current_prolog_flag(argv, [Corpus, Sortie|_]),
    lire(Corpus, Cas),
    setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
        forall(( member(cas(Id, La, Texte, Ph), Cas), reglage(Nom, Genre, Options, Env) ),
               ( poser_env(Env),
                 (   catch(once(interpretation:interpreter(Texte, La, Genre, 0, Ph, Fs, Options)), E, true)
                 ->  ( var(E) -> R = faits(Fs) ; R = erreur(E) )
                 ;   R = echec ),
                 format(S, "~q.~n", [res(Id, Nom, R)]) )),
        close(S)).
:- initialization((main, halt)).
