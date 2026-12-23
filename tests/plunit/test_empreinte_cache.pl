:- encoding(utf8).
/*  Le contrôle de la chaîne de la base ne hache qu'une fois chaque fichier distinct (empreinte_code.pl, controler_chaine/3 ;
    docs/mesures/OPTIMISATION_PISTES_2212.md, P6). Les empreintes retenues ne vivent que le temps d'un contrôle : un fichier
    modifié entre deux contrôles est vu au second. Les refus sont ceux du contrôle maillon par maillon (controler_produit/4, qui
    ne partage rien avec les autres maillons). Bases synthétiques : des fichiers écrits ici, le code étant copié dans une racine
    à part.  */
:- use_module('../../oedipamaas/socle/empreinte_code').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(filesex)).
:- use_module(library(prolog_wrap)).

% le code de chaque maillon : un fichier propre et un fichier commun aux trois (comme les fichiers du dépôt chargés par les trois
% programmes producteurs)
code_du_maillon(libelles_lus, ['commun.pl', 'a.pl']).
code_du_maillon(definitions_index, ['commun.pl', 'b.pl']).
code_du_maillon(requetes_index, ['commun.pl', 'c.pl']).
entrees_du_maillon(libelles_lus, ['iconclass.pl', 'wordnet.qlf']).
entrees_du_maillon(definitions_index, ['libelles_lus.pl', 'iconclass.pl', 'wordnet.qlf']).
entrees_du_maillon(requetes_index, ['definitions_index.pl', 'libelles_lus.pl', 'iconclass.pl', 'wordnet.qlf']).

ecrire(Dir, Nom, Texte) :-
    directory_file_path(Dir, Nom, F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), format(S, "~w~n", [Texte]), close(S)).
ajouter(Dir, Nom) :-
    directory_file_path(Dir, Nom, F),
    setup_call_cleanup(open(F, append, S, [encoding(utf8)]), format(S, "% modifié~n", []), close(S)).
supprimer(Dir, Nom) :- directory_file_path(Dir, Nom, F), delete_file(F).

% wordnet.pl est absent : l'entrée est le .qlf seul (la branche « .qlf » de l'entrée d'une base)
chaine(Base, Racine) :-
    tmp_file(cache_base, Base), make_directory(Base),
    tmp_file(cache_code, Racine), make_directory(Racine),
    forall(member(N, ['commun.pl', 'a.pl', 'b.pl', 'c.pl']), ecrire(Racine, N, N)),
    forall(member(N, ['iconclass.pl', 'wordnet.qlf', 'libelles_lus.pl', 'definitions_index.pl', 'requetes_index.pl']), ecrire(Base, N, N)),
    chaine_de_la_base(C), forall(member(P, C), empreinte(Base, Racine, P)).

empreinte(Base, Racine, P) :-
    code_du_maillon(P, Rels), hacher(Racine, Rels, Fs),
    entrees_du_maillon(P, Ns), hacher(Base, Ns, Es),
    ecrire_empreinte_produit(Base, P, Racine, Fs, Es, []).
hacher(Dir, Noms, Paires) :-
    findall(N-H, ( member(N, Noms), directory_file_path(Dir, N, F), sha256_fichier(F, H) ), Ps), msort(Ps, Paires).

% hachages(:Goal, -Fichiers) : les appels de sha256_fichier/2 pendant Goal, dans l'ordre
:- meta_predicate hachages(0, -).
:- dynamic hache/1.
hachages(Goal, Fs) :-
    retractall(hache(_)),
    setup_call_cleanup(
        wrap_predicate(empreinte_code:sha256_fichier(F, _), compter, W, (assertz(user:hache(F)), W)),
        once(Goal),
        unwrap_predicate(empreinte_code:sha256_fichier/2, compter)),
    findall(F, retract(hache(F)), Fs).

attendus(Base, Racine, Fs) :-
    findall(F, ( member(N, ['commun.pl', 'a.pl', 'b.pl', 'c.pl']), directory_file_path(Racine, N, F) ), F1),
    findall(F, ( member(N, ['iconclass.pl', 'wordnet.qlf', 'libelles_lus.pl', 'definitions_index.pl', 'requetes_index.pl']),
                 directory_file_path(Base, N, F) ), F2),
    append(F1, F2, F3), sort(F3, Fs).

% la référence : chaque maillon contrôlé seul, sans rien partager
maillon_par_maillon(Base, Racine, M) :-
    chaine_de_la_base(C),
    findall(P-R, ( member(P, C), file_name_extension(P, pl, N), directory_file_path(Base, N, F), exists_file(F),
                   controler_produit(Base, Racine, P, perime(R)) ), M).

alteration(rien, _, _).
alteration(code_commun_modifie, _, R) :- ajouter(R, 'commun.pl').
alteration(code_commun_absent, _, R) :- supprimer(R, 'commun.pl').
alteration(code_propre_modifie, _, R) :- ajouter(R, 'b.pl').
alteration(entree_commune_modifiee, B, _) :- ajouter(B, 'iconclass.pl').
alteration(entree_commune_absente, B, _) :- supprimer(B, 'iconclass.pl').
alteration(qlf_modifie, B, _) :- ajouter(B, 'wordnet.qlf').
alteration(qlf_absent, B, _) :- supprimer(B, 'wordnet.qlf').
alteration(produit_amont_modifie, B, _) :- ajouter(B, 'libelles_lus.pl').
alteration(produit_median_absent, B, _) :- supprimer(B, 'definitions_index.pl').
alteration(empreinte_absente, B, _) :- supprimer(B, 'definitions_index.code.empreinte').
alteration(empreinte_illisible, B, _) :- ecrire(B, 'definitions_index.code.empreinte', 'n''importe quoi.').

:- begin_tests(empreinte_un_hachage_par_fichier).

test(chaque_fichier_distinct_est_hache_une_seule_fois) :-
    chaine(B, R),
    hachages(controler_chaine(B, R, M), Fs),
    assertion(M == []),
    attendus(B, R, Attendus), length(Attendus, N), assertion(N == 9),
    length(Fs, NH), assertion(NH == 9),
    msort(Fs, Tries), assertion(Tries == Attendus).

test(aucune_empreinte_n_est_gardee_d_un_controle_a_l_autre) :-
    chaine(B, R),
    hachages(controler_chaine(B, R, _), F1), hachages(controler_chaine(B, R, _), F2),
    length(F1, N1), length(F2, N2), assertion(N1 == 9), assertion(N2 == 9),
    ajouter(R, 'commun.pl'),
    controler_chaine(B, R, M),
    assertion(M == [libelles_lus-differences(['commun.pl'-modifie]), definitions_index-differences(['commun.pl'-modifie]),
                    requetes_index-differences(['commun.pl'-modifie])]).

test(les_refus_sont_ceux_du_controle_maillon_par_maillon,
     [forall(member(A, [rien, code_commun_modifie, code_commun_absent, code_propre_modifie, entree_commune_modifiee,
                        entree_commune_absente, qlf_modifie, qlf_absent, produit_amont_modifie, produit_median_absent,
                        empreinte_absente, empreinte_illisible]))]) :-
    chaine(B, R), alteration(A, B, R),
    maillon_par_maillon(B, R, Reference),
    hachages(controler_chaine(B, R, M), Fs),
    assertion(M == Reference),
    ( A == rien -> assertion(M == []) ; assertion(M \== []) ),
    msort(Fs, Tries), sort(Fs, Distincts), assertion(Tries == Distincts),
    controler_chaine(B, R, M2), assertion(M2 == M).                         % déterminisme

test(l_enveloppe_de_comptage_est_retiree) :-
    hachages(true, []),
    assertion(\+ current_predicate_wrapper(empreinte_code:sha256_fichier(_, _), compter, _, _)).

:- end_tests(empreinte_un_hachage_par_fichier).
