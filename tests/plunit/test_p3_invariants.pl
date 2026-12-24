:- encoding(utf8).
/*  P3 (F-33 c) : invariants métamorphiques entre le lecteur de main (commit fe573e06) et le lecteur courant.

    Spécification : /home/user/donnees/etudes/p3_preposition_2412/SPEC_P3.md v0.1, § 3 : « Pour un texte : les faits
    ajoutés sont seulement des relation/3 (et leurs qualificatifs) ; aucun autre fait ne change » ; « Déterminisme ».
    Écrit d'après la spécification seule.

    Propriétés :
      enrichissement   base ⊆ courant ; ce qui est ajouté : des relation/5, leurs qualificatifs, et le passage qu'une
                       relation ajoutée cite (une relation a un passage : docs/ASSERTIONS.md, « Validation ») ;
      identite         un texte sans « obl » non rangé (cas sans attendu) donne exactement les mêmes faits ;
      compte           non-vacuité : chaque « obl » non rangé d'un prédicat ajoute exactement une relation ;
      determinisme     deux processus, puis deux lectures entrecoupées dans un même processus : mêmes faits.

    Mise en œuvre (comme test_amendement4_monotonie.pl) : la BASE est une copie figée de interpretation.pl au commit
    fe573e06 (donnees_p3/interpretation_base_fe573e06.pl, sha256 vérifié), substituée dans une copie temporaire du
    dossier oedipamaas/ ; chaque version lit le corpus dans un processus séparé (donnees_p3/lire_corpus.pl), sous neuf
    réglages (genres, ancrage requis, par construction, récit rapporté, passé narratif, refonte, sûreté).
    Corpus : les cas écrits à la main et générés (donnees_p3/p3_analyses.pl ; graine OEDIPAMAAS_GRAINE_P3, nombre
    OEDIPAMAAS_CAS_P3), et, pour le seul enrichissement, le corpus figé de donnees_amendement4.

    Lancer :  cd tests/plunit && LANG=C.UTF-8 swipl -g run_tests -t halt test_p3_invariants.pl  */
:- use_module('../../oedipamaas/socle/interpretation').
:- use_module(donnees_p3/p3_analyses).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(ordsets)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(sha)).
:- use_module(library(readutil)).

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).
:- dynamic resultat/4, attendu/3, pret/0.

commit_base(fe573e06).
sha_base('81bcf52cc641e21301ae6b7ec4fbe54399e4308b55216456bf81f0c8cf9a9400').

donnees(F, P) :- dossier_des_tests(D), atomic_list_concat([D, '/donnees_p3/', F], P).
racine(R) :- dossier_des_tests(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R, [file_type(directory)]).
sha_du_fichier(F, Hex) :-
    read_file_to_string(F, O, [encoding(octet)]), sha_hash(O, H, [algorithm(sha256), encoding(octet)]), hash_atom(H, Hex).

% --- le corpus -------------------------------------------------------------------------------------------------------

cas_p3(Id, La, Texte, Ph, Att, Pos) :- cas(Id, La, Specs, Att), construire(Specs, Texte, Ph, Pos).
cas_p3(Id, La, Texte, Ph, Att, Pos) :-
    graine(G), generer(G, Cas), member(cas(Id, La, Specs, Att), Cas), construire(Specs, Texte, Ph, Pos).

cas_a4(a4(Id), La, Texte, [phrase(Ms)]) :-
    dossier_des_tests(D), atom_concat(D, '/donnees_amendement4/corpus.pl', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_termes(S, Ts), close(S)),
    member(phrase(Id, _, La, Texte, Ws), Ts), mots_a4(Ws, Texte, 1, 0, Ms).
mots_a4([], _, _, _, []).
mots_a4([w(Fo, Le, C, Tr, H, R)|Ws], Texte, I, P0, [mot(I, Fo, Le, C, Tr, H, R, D, F)|Ms]) :-
    sub_atom(Texte, D, L, _, Fo), D >= P0, !, F is D + L, I1 is I + 1, mots_a4(Ws, Texte, I1, F, Ms).

lire_termes(S, L) :- read_term(S, T, []), ( T == end_of_file -> L = [] ; L = [T|R], lire_termes(S, R) ).

% --- l'exécution -----------------------------------------------------------------------------------------------------

executer(Racine, Corpus, Sortie) :-
    donnees('lire_corpus.pl', Script), current_prolog_flag(executable, Exe),
    process_create(Exe, ['-q', Script, '--', Corpus, Sortie],
                   [environment(['RACINE'=Racine, 'LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8']), stdout(null), stderr(pipe(E)), process(P)]),
    read_string(E, _, Msg), close(E), process_wait(P, Statut),
    (   Statut == exit(0) -> true
    ;   format(user_error, "lire_corpus.pl : ~w sous ~w~n~s~n", [Statut, Racine, Msg]), fail ).

charger(Version, Sortie) :-
    setup_call_cleanup(open(Sortie, read, S, [encoding(utf8)]), lire_termes(S, Ts), close(S)),
    forall(member(res(Id, Reg, R), Ts), assertz(resultat(Version, Id, Reg, R))).

preparer :-
    (   pret -> true
    ;   racine(R), tmp_file(p3, Tmp), make_directory_path(Tmp),
        directory_file_path(Tmp, base, RB), make_directory_path(RB),
        directory_file_path(R, oedipamaas, Src), directory_file_path(RB, oedipamaas, Dst), copy_directory(Src, Dst),
        directory_file_path(RB, 'oedipamaas/socle/interpretation.pl', Cible),
        donnees('interpretation_base_fe573e06.pl', Base), copy_file(Base, Cible),
        atom_concat(Tmp, '/corpus.pl', Corpus),
        setup_call_cleanup(open(Corpus, write, S, [encoding(utf8)]),
            ( forall(cas_p3(Id, La, Texte, Ph, Att, Pos),
                     ( assertz(attendu(Id, Att, Pos)), format(S, "~q.~n", [cas(Id, La, Texte, Ph)]) )),
              forall(cas_a4(Id, La, Texte, Ph), format(S, "~q.~n", [cas(Id, La, Texte, Ph)])) ),
            close(S)),
        atom_concat(Tmp, '/base.out', SB), atom_concat(Tmp, '/courant.out', SC), atom_concat(Tmp, '/courant2.out', SC2),
        executer(RB, Corpus, SB), executer(R, Corpus, SC), executer(R, Corpus, SC2),
        charger(base, SB), charger(courant, SC), charger(courant2, SC2),
        delete_directory_and_contents(Tmp),
        assertz(pret)
    ).

% le nombre d'obliques attendus dont le référent existe dans la lecture de base (le réglage « refonte » en supprime
% certains, « heaven » par exemple : sans référent, pas de relation)
referents_presents(Att, Pos, Fs, N) :-
    aggregate_all(count,
                  ( member(att(_, _, _, C), Att), memberchk(d(C, D, F), Pos),
                    once(( member(entite(_, _, P), Fs), memberchk(passage(P, D0, F0), Fs), D0 =< D, F =< F0 )) ),
                  N).

% --- les écarts ------------------------------------------------------------------------------------------------------

qualificatif_de(polarite(A, _), A).
qualificatif_de(modalite(A, _), A).
qualificatif_de(portee(A, _), A).
qualificatif_de(enonciateur(A, _), A).

differences(Id, Reg, Ajoutes, Retires) :-
    resultat(base, Id, Reg, faits(B0)), resultat(courant, Id, Reg, faits(C0)),
    sort(B0, B), sort(C0, C), ord_subtract(C, B, Ajoutes), ord_subtract(B, C, Retires).

% ce qui, parmi les ajouts, n'est ni une relation, ni son qualificatif, ni son passage
illicites(Ajoutes, Illicites) :-
    findall(A, member(relation(A, _, _, _, _), Ajoutes), As),
    findall(P, member(relation(_, _, _, _, P), Ajoutes), Ps),
    findall(F, ( member(F, Ajoutes),
                 \+ F = relation(_, _, _, _, _),
                 \+ ( qualificatif_de(F, A), memberchk(A, As) ),
                 \+ ( F = passage(P, _, _), memberchk(P, Ps) ) ),
            Illicites).

violation(Id, Reg, retires(Retires, illicites(I))) :-
    differences(Id, Reg, Ajoutes, Retires), illicites(Ajoutes, I),
    ( Retires \== [] -> true ; I \== [] ).

rapporter(Titre, Liste) :-
    (   Liste == [] -> true
    ;   length(Liste, N), Liste = [Premier|_],
        graine(G),
        format(user_error, "~np3 : ~w : ~d écarts (graine ~d) ; premier :~n  ~q~n", [Titre, N, G, Premier])
    ).

:- begin_tests(p3_base_figee).

test(sha256) :- donnees('interpretation_base_fe573e06.pl', F), sha_du_fichier(F, H), sha_base(A), assertion(H == A).

% la copie est celle du commit (si le commit est présent ; sinon l'absence est dite, non masquée)
test(identique_au_commit) :-
    commit_base(C), racine(R), atom_concat(C, ':oedipamaas/socle/interpretation.pl', Spec),
    process_create(path(git), ['-C', R, show, Spec], [stdout(pipe(O)), stderr(null), process(P)]),
    set_stream(O, encoding(octet)), read_string(O, _, Octets), close(O), process_wait(P, St),
    (   St == exit(0)
    ->  sha_hash(Octets, H, [algorithm(sha256), encoding(octet)]), hash_atom(H, Hex), sha_base(A), assertion(Hex == A)
    ;   format(user_error, "~nAVERTISSEMENT : commit ~w absent ; la copie figée n'est pas recoupée avec git.~n", [C]) ).

:- end_tests(p3_base_figee).

:- begin_tests(p3_invariants, [setup(preparer)]).

test(les_deux_versions_lisent_tout) :-
    findall(V-Id-Reg-R, ( resultat(V, Id, Reg, R), R \= faits(_) ), Echecs),
    rapporter('lectures en échec ou en erreur', Echecs),
    % une erreur identique des deux côtés (réglage incompatible avec la phrase) n'est pas un écart ; une différence l'est
    findall(Id-Reg, ( resultat(base, Id, Reg, RB), resultat(courant, Id, Reg, RC), ( RB = faits(_) -> RC \= faits(_) ; \+ RC =@= RB ) ), D),
    assertion(D == []),
    aggregate_all(count, resultat(base, _, _, faits(_)), N), assertion(N > 1000).

test(enrichissement_seulement) :-
    findall(v(Id, Reg, W), ( resultat(base, Id, Reg, faits(_)), violation(Id, Reg, W) ), Vs),
    rapporter('autre chose que des relations ajoutées', Vs),
    findall(Id-Reg, member(v(Id, Reg, _), Vs), IdRegs),
    assertion(IdRegs == []).

test(identite_sans_oblique_non_range) :-
    findall(Id-Reg-(A/R), ( attendu(Id, [], _), resultat(base, Id, Reg, faits(_)), differences(Id, Reg, A, R), ( A \== [] ; R \== [] ) ), Ds),
    rapporter('texte sans obl non rangé changé', Ds),
    assertion(Ds == []).

test(une_relation_par_oblique_non_range) :-
    findall(Id-Reg-N/M,
            ( attendu(Id, Att, Pos), Att \== [], resultat(base, Id, Reg, faits(B)),
              referents_presents(Att, Pos, B, M), differences(Id, Reg, Ajoutes, _),
              aggregate_all(count, member(relation(_, _, _, _, _), Ajoutes), N), N =\= M ),
            Ds),
    rapporter('nombre de relations ajoutées différent du nombre d''obliques non rangés', Ds),
    assertion(Ds == []).

% non-vacuité : sous les réglages sans ancrage, chaque référent attendu existe (le compte ci-dessus n'est pas vide)
test(les_referents_attendus_existent) :-
    findall(Id-Reg,
            ( attendu(Id, Att, Pos), Att \== [], member(Reg, [description, notice]), resultat(base, Id, Reg, faits(B)),
              length(Att, N), referents_presents(Att, Pos, B, M), M =\= N ),
            Ds),
    assertion(Ds == []).

test(determinisme_entre_processus) :-
    findall(Id-Reg, ( resultat(courant, Id, Reg, R1), resultat(courant2, Id, Reg, R2), \+ R1 =@= R2 ), Ds),
    assertion(Ds == []),
    aggregate_all(count, resultat(courant, _, _, _), N1), aggregate_all(count, resultat(courant2, _, _, _), N2),
    assertion(N1 =:= N2).

:- end_tests(p3_invariants).

:- begin_tests(p3_determinisme).

% aucun état gardé d'une lecture à l'autre : A, puis B d'une autre langue, puis A
test(lectures_entrecoupees) :-
    unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'), unsetenv('OEDIPAMAAS_ANCRAGE'),
    findall(c(La, T, Ph), ( cas(_, La, Specs, _), construire(Specs, T, Ph, _) ), Cs),
    reverse(Cs, Sc),
    maplist([c(La, T, Ph), F]>>once(interpretation:interpreter(T, La, description, Ph, F)), Cs, F1),
    maplist([c(La, T, Ph), F]>>once(interpretation:interpreter(T, La, description, Ph, F)), Sc, F2r),
    reverse(F2r, F2),
    assertion(F1 == F2).

:- end_tests(p3_determinisme).
