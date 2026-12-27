/*  Traçabilité du lexique (docs/LEXIQUE_LECTURE.md 1.2, § 3) : k/lecture_lexique.pl entre dans l'empreinte
    versions.regles sur les DEUX chemins, celui du noyau (regles_noyau/2) et le chemin historique (versions/2) ;
    modifier le lexique change l'empreinte de chaque chemin.

    Le vrai fichier n'est jamais touché : le dossier oedipamaas/ est copié dans un répertoire temporaire, la copie du
    lexique est modifiée, et un processus swipl séparé charge la commande DE LA COPIE puis rend les deux empreintes.
    La base est factice (un requetes_index.pl d'une ligne, sans manifeste) : la même pour toutes les copies, donc seule la
    copie du moteur distingue deux mesures. Une modification qui ne trouve pas son texte est une erreur, jamais un essai
    sans modification.

    Graines du générateur : 20261226 (fixée) et OEDIPAMAAS_GRAINE_LEXIQUE (7 par défaut), reportées avec la modification
    dans le message d'échec.  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(readutil)).
:- encoding(utf8).

:- prolog_load_context(directory, D),
   atom_concat(D, '/../../oedipamaas', R0), absolute_file_name(R0, R),
   assertz(dossier_du_moteur(R)).

:- dynamic mesure/2.                        % mesure(Modification, Empreintes), pour ne lancer chaque essai qu'une fois

% --- la copie et sa mesure ----------------------------------------------------------------------------------------------

script_de_mesure("
:- initialization(main, main).
main([Copie, Base]) :-
    atom_concat(Copie, '/socle/oedipamaas.pl', F), use_module(F, []),
    oedipamaas:versions(Base, V),
    oedipamaas:regles_noyau(Base, N),
    module_property(oedipamaas, file(Commande)),
    module_property(lecture_lexique, file(Lexique)),
    writeq(mesure(Commande, Lexique, V.regles, N.regles)), write('.'), nl.
").

ecrire(Fichier, Contenu) :-
    setup_call_cleanup(open(Fichier, write, S, [encoding(utf8)]), write(S, Contenu), close(S)).

lire_texte(Fichier, Texte) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), read_string(S, _, Texte), close(S)).

% empreintes(+Modification, -E) : E = empreintes(Historique, Noyau) d'une copie neuve portant la Modification
empreintes(M, E) :- mesure(M, E), !.
empreintes(M, E) :-
    mesurer(M, E), assertz(mesure(M, E)).

mesurer(Modification, empreintes(Historique, Noyau)) :-
    tmp_file(lex12, T),
    setup_call_cleanup(
        make_directory(T),
        mesurer_dans(T, Modification, Historique, Noyau),
        delete_directory_and_contents(T)).

mesurer_dans(T, Modification, Historique, Noyau) :-
    dossier_du_moteur(Source),
    directory_file_path(T, oedipamaas, Copie), copy_directory(Source, Copie),
    directory_file_path(T, base, Base), make_directory(Base),
    directory_file_path(Base, 'requetes_index.pl', Rq), ecrire(Rq, '% index factice\n'),
    modifier(Modification, Copie),
    directory_file_path(T, 'mesure.pl', Script), script_de_mesure(Code), ecrire(Script, Code),
    process_create(path(swipl), ['-q', Script, Copie, Base],
                   [ stdout(pipe(O)), stderr(pipe(Err)), process(P),
                     environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8']) ]),
    set_stream(O, encoding(utf8)), set_stream(Err, encoding(utf8)),
    read_string(O, _, Sortie), read_string(Err, _, Erreurs), close(O), close(Err),
    process_wait(P, Statut),
    (   Statut == exit(0), Sortie \== "", \+ sub_string(Erreurs, _, _, _, "Syntax error")
    ->  true
    ;   throw(mesure_impossible(Modification, Statut, Erreurs))
    ),
    term_string(mesure(Commande, Lexique, Historique, Noyau), Sortie),
    % le processus a bien chargé la copie, pas le dépôt
    atom_concat(T, _, Commande), atom_concat(T, _, Lexique).

% --- les modifications --------------------------------------------------------------------------------------------------

% aucune(K) : rien (K distingue deux copies) ; remplacer(Fichier, Ancien, Nouveau) : Ancien doit s'y trouver une fois ;
% ajouter(Fichier, Texte) : à la fin ; ligne(Fichier, Motif, Ancien, Nouveau) : la seule ligne qui contient Motif, où
% Ancien devient Nouveau (Nouveau = retirer : la ligne disparaît)
modifier(aucune(_), _).
modifier(remplacer(Rel, Ancien, Nouveau), Copie) :-
    directory_file_path(Copie, Rel, F), lire_texte(F, T0),
    remplacer_une_fois(Rel, T0, Ancien, Nouveau, T), ecrire(F, T).
modifier(ajouter(Rel, Ajout), Copie) :-
    directory_file_path(Copie, Rel, F), lire_texte(F, T0), string_concat(T0, Ajout, T), ecrire(F, T).
modifier(ligne(Rel, Motif, Ancien, Nouveau), Copie) :-
    directory_file_path(Copie, Rel, F), lire_texte(F, T0),
    split_string(T0, "\n", "", Ls0),
    findall(L, ( member(L, Ls0), sub_string(L, _, _, _, Motif) ), Cibles),
    (   Cibles = [Cible] -> true ; throw(entree_introuvable_ou_multiple(Rel, Motif, Cibles)) ),
    once(append(Avant, [Cible|Apres], Ls0)),
    (   Nouveau == retirer
    ->  append(Avant, Apres, Ls)
    ;   remplacer_une_fois(Rel, Cible, Ancien, Nouveau, L2), append(Avant, [L2|Apres], Ls)
    ),
    atomics_to_string(Ls, "\n", T), ecrire(F, T).

remplacer_une_fois(Rel, T0, Ancien, Nouveau, T) :-
    findall(B-L, sub_string(T0, B, L, _, Ancien), Positions),
    (   Positions = [B-L] -> true ; throw(entree_introuvable_ou_multiple(Rel, Ancien, Positions)) ),
    sub_string(T0, 0, B, _, Debut), F is B + L, sub_string(T0, F, _, 0, Fin),
    atomics_to_string([Debut, Nouveau, Fin], T).

lexique('k/lecture_lexique.pl').

modification_du_lexique(entree_alteree, remplacer(L, "negation_case, without).", "negation_case, withoux).")) :- lexique(L).
modification_du_lexique(entree_ajoutee,
    ajouter(L, "entree_lexicale(fr, modal_adv, sans_doute, probable, declaration(lecteur_historique)).\n")) :- lexique(L).
modification_du_lexique(entree_retiree, ligne(L, "modal_adv, jadis,", "", retirer)) :- lexique(L).
modification_du_lexique(valeur_changee,
    remplacer(L, "modal_verbe, dire, traditionnel", "modal_verbe, dire, probable")) :- lexique(L).
% limite : la plus petite modification du fichier
modification_du_lexique(un_octet_ajoute, ajouter(L, "\n")) :- lexique(L).

% --- le générateur : une entrée tirée au sort, retirée ou altérée --------------------------------------------------------

faits_du_lexique(Lignes) :-
    dossier_du_moteur(D), lexique(Rel), directory_file_path(D, Rel, F), lire_texte(F, T),
    split_string(T, "\n", "", Ls),
    include([L]>>( sub_string(L, 0, _, _, "mot_grammatical(") ; sub_string(L, 0, _, _, "entree_lexicale(") ), Ls, Lignes).

modification_tiree(Lignes, ligne(Rel, Ligne, Ancien, Nouveau)) :-
    lexique(Rel), random_member(Ligne, Lignes),
    random_member(Genre, [retirer, alterer]),
    % altérer : la langue de l'entrée devient `xx` (l'entrée change, le fichier reste lisible)
    (   Genre == retirer -> Ancien = "", Nouveau = retirer
    ;   member(Ancien, ["(fr, ", "(en, "]), sub_string(Ligne, _, _, _, Ancien) -> Nouveau = "(xx, "
    ),
    !.

essai_de_graine(Graine, N) :-
    set_random(seed(Graine)),
    faits_du_lexique(Lignes), assertion(Lignes \== []),
    length(Ms, N), maplist(modification_tiree(Lignes), Ms),
    empreintes(aucune(1), empreintes(H0, N0)),
    format(user_error, "~n[empreinte] graine ~w, ~w modifications~n", [Graine, N]),
    forall(member(M, Ms),
           ( empreintes(M, empreintes(H, Nx)),
             assertion(historique_change(graine(Graine), M, H, H0)),
             assertion(noyau_change(graine(Graine), M, Nx, N0)) )).

historique_change(_, _, H, H0) :- H \== H0.
noyau_change(_, _, N, N0) :- N \== N0.

graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE_LEXIQUE', A), atom_number(A, G0), integer(G0) -> G = G0 ; G = 7 ).

% --- les tests ----------------------------------------------------------------------------------------------------------

:- begin_tests(lexique_empreinte).

% témoin négatif : sans modification, deux copies (deux chemins de fichiers différents) donnent les mêmes empreintes
test(sans_modification_empreintes_egales) :-
    empreintes(aucune(1), E1), empreintes(aucune(2), E2),
    assertion(E1 == E2),
    E1 = empreintes(H, N),
    assertion(string_concat("sha256:", _, H)), assertion(string_concat("sha256:", _, N)).

% témoin positif du dispositif : un fichier haché sur les deux chemins (le lecteur) change bien les deux mesures
test(le_dispositif_voit_un_changement_du_lecteur) :-
    empreintes(aucune(1), empreintes(H0, N0)),
    empreintes(ajouter('socle/interpretation.pl', "\n% témoin\n"), empreintes(H, N)),
    assertion(H \== H0), assertion(N \== N0).

% § 3, 1.2 : chaque chemin, séparément
test(chemin_du_noyau_suit_le_lexique, [forall(modification_du_lexique(Nom, M))]) :-
    empreintes(aucune(1), empreintes(_, N0)), empreintes(M, empreintes(_, N)),
    assertion(Nom-N \== Nom-N0).
test(chemin_historique_suit_le_lexique, [forall(modification_du_lexique(Nom, M))]) :-
    empreintes(aucune(1), empreintes(H0, _)), empreintes(M, empreintes(H, _)),
    assertion(Nom-H \== Nom-H0).

% § 3, 1.2 : les entrées déplacées à la 1.2 (verbes d'existence) sont, elles aussi, tracées sur les deux chemins
test(une_entree_d_existence_change_les_deux_empreintes,
     [forall(member(Ancien-Nouveau, ["existence, exist,"-"existence, exists,",
                                     "existence, exister,"-"existence, existe,"]))]) :-
    lexique(Rel),
    empreintes(aucune(1), empreintes(H0, N0)),
    empreintes(ligne(Rel, Ancien, Ancien, Nouveau), empreintes(H, N)),
    assertion(H \== H0), assertion(N \== N0).

% propriété : toute entrée retirée ou altérée change les deux empreintes
test(entrees_tirees_graine_fixee) :- essai_de_graine(20261226, 4).
test(entrees_tirees_graine_variable) :- graine_variable(G), essai_de_graine(G, 4).

:- end_tests(lexique_empreinte).
