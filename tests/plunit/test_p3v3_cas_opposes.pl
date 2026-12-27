:- encoding(utf8).
/*  P3 v0.3 : contrôle de non-régression des rôles sur la série « cas opposés », partie visible seulement
    (serie_visible.jsonl). La série sert à vérifier, jamais à fixer une règle : aucun attendu n'est tiré de ses textes ni
    de leurs notations. Les propriétés sont celles de la spécification, appliquées à des textes analysés par UDPipe :
    SPEC_P3_v03.md § 9 (I-T1 : G0 après = G0 avant plus des complement/3, donc les role/3 sont inchangés ; I-D2),
    § 2.1 (Λ1 à Λ6), § 4.1 (le français n'a aucun rôle décidé).

    Demande OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES, le lexique des noms joints d'une base
    (OEDIPAMAAS_LEXIQUE_NOMS), le commit de base et le fichier de la série
    (OEDIPAMAAS_CAS_OPPOSES, par défaut sous /mnt/project-files/) ; sinon le groupe est sauté avec un avertissement.

    Lancer :  cd tests/plunit && LANG=C.UTF-8 swipl -g run_tests -t halt test_p3v3_cas_opposes.pl  */
:- use_module('../../oedipamaas/socle/interpretation').
:- use_module(donnees_p3v3/arbre_de_base).
:- use_module(donnees_p3v3/strate).
:- use_module('../../oedipamaas/socle/udpipe', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(http/json)).

:- initialization(( unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'), unsetenv('OEDIPAMAAS_ANCRAGE') )).

:- dynamic dossier/1.
:- prolog_load_context(directory, D), asserta(dossier(D)).

lexique(F) :- ( getenv('OEDIPAMAAS_LEXIQUE_NOMS', F) -> true
              ; F = '/mnt/attach/project-files/base_ref_2712b/base/noms_joints_index.pl' ).
serie(F) :- ( getenv('OEDIPAMAAS_CAS_OPPOSES', F) -> true ; F = '/mnt/project-files/cas_opposes_2612/serie_visible.jsonl' ).
outils_presents :-
    serie(F), exists_file(F), lexique(Lx), exists_file(Lx),
    getenv('OEDIPAMAAS_UDPIPE', B), exists_file(B), getenv('OEDIPAMAAS_MODELES', M), exists_directory(M),
    base_disponible.

textes(Ts) :-
    serie(F), setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lignes(S, Ts), close(S)).
lignes(S, Ts) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> Ts = []
    ;   L == "" -> lignes(S, Ts)
    ;   atom_string(A, L), atom_json_dict(A, D, []), atom_string(La, D.langue), Ts = [t(D.id, La, D.texte)|R],
        lignes(S, R) ).

rangs(Ph, Rs) :-
    findall(I, ( member(phrase(Ms), Ph), member(mot(I, _, _, _, _, _, case, _, _), Ms) ), Rs).

lectures(Ls) :-
    textes(Ts),
    findall(l(Id, La, Texte, Ph, Fs),
            ( member(t(Id, La, Texte), Ts), udpipe:analyser(Texte, La, Ph),
              once(interpretation:interpreter(Texte, La, description, Ph, Fs)) ),
            Ls),
    length(Ts, N), length(Ls, N).

:- begin_tests(p3v3_cas_opposes, [condition(outils_presents)]).

test(serie_visible) :-
    lexique(Lx), use_module(Lx, []), lectures(Ls), length(Ls, N), assertion(N > 0),
    findall(cas(Id, La, Texte, Ph), member(l(Id, La, Texte, Ph, _), Ls), Entrees),
    dossier(Dir), directory_file_path(Dir, 'donnees_p3v3/base_lecteur.pl', Script),
    lancer_sur_la_base(Script, Entrees, [Lx], Sorties),
    findall(Id-diff(Plus, Moins),
            ( member(l(Id, _, _, _, Fs), Ls), memberchk(res(Id, Fs0), Sorties),
              sans_p3(Fs, Fs1), msort(Fs1, A), msort(Fs0, B), A \== B, subtract(A, B, Plus), subtract(B, A, Moins) ),
            Ecarts),
    findall(Id-E, ( member(l(Id, _, _, Ph, Fs), Ls), rangs(Ph, Rs), ecarts_lambda(Rs, Fs, E), E \== [] ), Strate),
    findall(Id-D, ( member(l(Id, fr, _, _, Fs), Ls), decides(Fs, D), D \== [] ), Francais),
    findall(x, ( member(l(_, _, _, _, Fs), Ls), member(complement(_, _, _), Fs) ), Cs), length(Cs, NC),
    findall(Id, ( member(l(Id, _, _, _, Fs), Ls), member(complement(_, _, _), Fs) ), I0), sort(I0, Is), length(Is, NT),
    findall(x, ( member(l(_, _, _, _, Fs), Ls), member(choix(_, _, _), Fs) ), Ss), length(Ss, NS),
    findall(D, ( member(l(_, _, _, _, Fs), Ls), decides(Fs, Ds), member(D, Ds) ), Dec), length(Dec, ND),
    format(user_error, "~ncas opposés (partie visible) : ~d textes, ~d compléments dans ~d textes, ~d sites, ~d rôles décidés~n",
           [N, NC, NT, NS, ND]),
    assertion(Ecarts == []), assertion(Strate == []), assertion(Francais == []).

:- end_tests(p3v3_cas_opposes).

:- ( outils_presents -> true
   ; format(user_error, "~nAVERTISSEMENT : UDPipe, modèles, base ou série absents, groupe p3v3_cas_opposes sauté~n", []) ).
