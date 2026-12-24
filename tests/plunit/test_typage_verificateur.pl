:- encoding(utf8).
/*  Le vérificateur de typage (docs/ETAPE2_SENS_LIBELLES.md, § 6.3) sur le monde d'essai de tests/typage/mutants/ : la
    ressource valide est acceptée sans réserve (sinon les refus des mutants ne prouveraient rien), chaque mutant est refusé
    pour la raison dite, et le résultat est déterministe. */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module('../../oedipamaas/typage/verificateur_typage').

:- prolog_load_context(directory, D), assertz(ici(D)).
dossier(F) :- ici(D), atomic_list_concat([D, '/../typage/mutants'], F).
monde(F) :- dossier(D), atom_concat(D, '/monde', F).
options([config(C), table(T), empreinte(ignorer)]) :-
    monde(M), atom_concat(M, '/config.pl', C), atom_concat(M, '/sortes.pl', T).

valide(Faits) :- monde(M), atom_concat(M, '/typage_libelles.pl', F), lire_ressource(F, Faits).

mutants(Ms) :-
    dossier(D), atom_concat(D, '/mutants.pl', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire(S, Ms), close(S)),
    assertion(Ms \== []).
lire(S, Ms) :- read_term(S, T, [syntax_errors(error)]), ( T == end_of_file -> Ms = [] ; Ms = [T|R], lire(S, R) ).

% l'application d'une opération : un motif qui ne retire rien est une erreur du mutant, pas un succès
appliquer(Faits0, ajouter(F), Faits) :- append(Faits0, [F], Faits).
appliquer(Faits0, retirer(Motif), Faits) :-
    partition(subsumes_term(Motif), Faits0, Retires, Faits), assertion(Retires \== []).
appliquer(Faits0, premisses(P, V, Op), Faits) :-
    partition(exclusion_de(P, V), Faits0, [exclusion(P, V, C, Pr0)], Reste),
    modifier(Op, Pr0, Pr), append(Reste, [exclusion(P, V, C, Pr)], Faits).
exclusion_de(P, V, exclusion(P1, V1, _, _)) :- P1 == P, V1 == V.
modifier(aucune, _, []).
modifier(sans(X), Pr0, Pr) :- selectchk(X, Pr0, Pr).
modifier(avec(X), Pr0, [X|Pr0]).

verifier(Faits, R) :- monde(M), options(O), verifier_ressource(M, Faits, O, R).

attendu(rapport(Verdicts, _, _, _), refus(P, V, Raison)) :- !,
    assertion(memberchk(verdict(P, V, _, _), Verdicts)),
    assertion(( member(verdict(P, V, _, refusee(R)), Verdicts), subsumes_term(Raison, R) )).
attendu(rapport(_, Violations, _, _), violation(Motif)) :-
    assertion(( member(Vi, Violations), subsumes_term(Motif, Vi) )).

:- begin_tests(verificateur_typage).

test(la_ressource_valide_est_acceptee, [nondet]) :-
    valide(Faits), verifier(Faits, rapport(Verdicts, Violations, _, Comptes)),
    exclude([verdict(_, _, _, acceptee)]>>true, Verdicts, Refus),
    assertion(Refus == []), assertion(Violations == []),
    % les comptes du monde d'essai : 1 + 6 + 2 + 5 + 9 exclusions, aucune oubliée
    memberchk(exclusions-N, Comptes), assertion(N == 23),
    memberchk(points-Np, Comptes), assertion(Np == 25).

test(chaque_mutant_est_refuse, [nondet]) :-
    valide(Faits), mutants(Ms),
    length(Ms, N), assertion(N == 22),
    forall(member(mutant(Nom, Ops, Attendus), Ms),
           ( foldl([Op, F0, F]>>appliquer(F0, Op, F), Ops, Faits, Mutes),
             verifier(Mutes, R),
             assertion(Attendus \== []),
             (   forall(member(A, Attendus), attendu(R, A)) -> true
             ;   throw(error(mutant_non_refuse_comme_prevu(Nom, R), _)) ) )).

test(deux_verifications_identiques) :-
    valide(Faits), verifier(Faits, R1), verifier(Faits, R2), assertion(R1 =@= R2).

test(ressource_illisible_refusee, throws(error(domain_error(en_tete_de_typage_libelles, _), _))) :-
    dossier(D), atom_concat(D, '/mutants.pl', F), lire_ressource(F, _).

:- end_tests(verificateur_typage).
