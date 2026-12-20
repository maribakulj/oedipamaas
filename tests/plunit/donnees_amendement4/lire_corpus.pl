/*  Lecteur du corpus (test de monotonie de l'amendement 4 ; docs/CHANTIER_R.md, § 4.5, « Amendement 4 bis »).
    Usage :  RACINE=<dossier contenant oedipamaas/socle/> swipl -q lire_corpus.pl -- CORPUS SORTIE
    Charge interpretation.pl et ses voisins sous RACINE, puis passe chaque phrase du corpus (clauses phrase(Id, Origine, Langue, Texte, Ws)) à
    interpretation:interpreter/7 sous chaque réglage de reglages/3, et écrit res(Id, Reglage, Faits) (ou echec, ou erreur(E)) dans SORTIE.
    Aucune interprétation des faits ici : le test compare les deux sorties (version de base et version courante). */
:- encoding(utf8).
:- getenv('RACINE', R), atom_concat(R, '/oedipamaas/socle/interpretation', M), use_module(M).
:- getenv('RACINE', R), atom_concat(R, '/oedipamaas/socle/marqueurs_recit', M), use_module(M).
:- getenv('RACINE', R), atom_concat(R, '/oedipamaas/socle/protocole', M), use_module(M, []).
:- getenv('RACINE', R), atom_concat(R, '/oedipamaas/socle/oedipamaas', M), use_module(M, []).

phrase_de(Texte, Ws, phrase(Ms)) :- mots(Ws, Texte, 1, 0, Ms).
mots([], _, _, _, []).
mots([w(Fo, Le, C, Tr, H, R)|Ws], Texte, I, P0, [mot(I, Fo, Le, C, Tr, H, R, D, F)|Ms]) :-
    sub_atom(Texte, D, L, _, Fo), D >= P0, !, F is D + L, I1 is I + 1, mots(Ws, Texte, I1, F, Ms).

% reglages(Nom, Genre, Options) : ceux de la revue (genre notice) et ceux des tests D0-b (genre description).
% Ancrage requis : la propriété d'inclusion (§ 4.5, amendement 4 bis). Autres : sorties identiques.
reglages(requis_description,           requis,    description, [ancrage(requis)]).
reglages(requis_notice_recit,          requis,    notice,      [ancrage(requis), recit_rapporte(true)]).
reglages(requis_description_recit,     requis,    description, [ancrage(requis), recit_rapporte(true)]).
reglages(requis_v2_description,        requis,    description, [ancrage(requis), variante_ancrage(v2)]).
reglages(par_construction_notice,      autre,     notice,      [ancrage(par_construction)]).
reglages(par_construction_notice_recit, autre,    notice,      [ancrage(par_construction), recit_rapporte(true)]).
reglages(par_construction_description, autre,     description, [ancrage(par_construction)]).
reglages(sans_option_notice,           autre,     notice,      []).
reglages(sans_option_description,      autre,     description, []).
reglages(recit_description,            autre,     description, [recit_rapporte(true)]).

main :-
    current_prolog_flag(argv, [Corpus, Sortie|_]),
    unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'), unsetenv('OEDIPAMAAS_ANCRAGE'),
    setup_call_cleanup(open(Corpus, read, SC, [encoding(utf8)]), lire_phrases(SC, Phrases), close(SC)),
    setup_call_cleanup(open(Sortie, write, SS, [encoding(utf8)]),
        forall(( member(phrase(Id, _, La, Texte, Ws), Phrases), reglages(Nom, _, Genre, Options) ),
               ( phrase_de(Texte, Ws, P),
                 (   catch(once(interpretation:interpreter(Texte, La, Genre, 0, [P], Fs, Options)), E, (R = erreur(E), Fs = none))
                 ->  ( Fs == none -> true ; R = faits(Fs) )
                 ;   R = echec ),
                 format(SS, "~q.~n", [res(Id, Nom, R)]) )),
        close(SS)).
lire_phrases(S, Ps) :- read_term(S, T, []), ( T == end_of_file -> Ps = [] ; T = phrase(_,_,_,_,_) -> Ps = [T|R], lire_phrases(S, R) ; lire_phrases(S, Ps) ).
:- initialization((main, halt)).
