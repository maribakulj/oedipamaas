/*  L'empreinte du code qui compile l'index des requêtes (BASE/requetes_index.pl), et le contrôle qui la compare au code chargé.

    Pourquoi. L'index est le produit de outils/requetes/compiler_tout.pl : sa sortie dépend du code qui le compile
    (requetes_iconclass.pl, definitions.pl…). L'empreinte du .qlf (oedipamaas.pl, charger_requetes/3) ne lie que la source et le .qlf :
    un index compilé par un code plus ancien était servi en silence. Ici, l'index porte l'empreinte du code qui l'a produit, et la
    commande la compare à celle du code qu'elle charge (docs/INSTALLATION.md, « L'index des requêtes compilées »).

    Le fichier BASE/requetes_index.code.empreinte (un terme, écrit par compiler_tout.pl une fois l'index écrit) :
        code_requetes(1, ShaSource, Global, [fichier(Rel, Sha256), ...])
      ShaSource  le sha256 des octets de requetes_index.pl que ce code a produit (lie l'empreinte à CET index : un index remplacé
                 par un autre est refusé) ;
      fichier/2  le sha256 de chaque fichier source du dépôt chargé par le programme de compilation (source_file/1 à la fin de
                 compiler_tout.pl, restreint au dépôt : aucune liste écrite à la main), Rel : le chemin relatif au dépôt ;
                 triés par Rel ;
      Global     le sha256 du texte « Rel TAB Sha256 NL » de cette liste, dans l'ordre.

    Le contrôle ne recalcule pas l'ensemble des fichiers : il compare, fichier par fichier, la liste enregistrée au dépôt courant.
    Un fichier ajouté au programme de compilation l'est par une directive d'un fichier déjà dans la liste, que cette modification
    change aussi : elle est donc détectée. Aucune erreur n'est avalée : un fichier illisible lève l'erreur, un fichier absent est
    dit « absent ».

    controler_code_index(+Base, +Racine, +ShaSource, -Verdict)
        Verdict : ok | perime(Raison), avec Raison :
          sans_empreinte_de_code           l'index n'en porte pas (un index antérieur à ce contrôle) ;
          empreinte_illisible              le fichier ne se lit pas comme code_requetes/4 de version 1 ;
          empreinte_incoherente            Global ne correspond pas à la liste (empreinte altérée) ;
          index_remplace                   ShaSource n'est pas celui de requetes_index.pl ;
          fichiers_differents(Liste)       Liste : [Rel-modifie | Rel-absent], triée.
*/
:- module(empreinte_code, [ racine_du_depot/1,           % -Racine : le dossier du dépôt (celui qui contient oedipamaas/socle)
                            fichiers_du_code/2,           % +Racine, -[Rel-Sha256] : les fichiers du dépôt chargés (source_file/1)
                            empreinte_globale/2,          % +[Rel-Sha256], -Global
                            ecrire_empreinte_code/3,      % +Base, +Racine, +[Rel-Sha256] : écrit BASE/requetes_index.code.empreinte
                            controler_code_index/4,       % +Base, +Racine, +ShaSource, -Verdict
                            fichier_empreinte_code/2,     % +Base, -Chemin
                            sha256_fichier/2,             % +Fichier, -Sha256 (les octets)
                            texte_du_refus/3              % +Base, +Raison, -Texte
                          ]).
:- encoding(utf8).
:- use_module(library(crypto)).
:- use_module(library(error)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).

fichier_empreinte_code(Base, F) :- directory_file_path(Base, 'requetes_index.code.empreinte', F).

% la racine du dépôt : deux dossiers au-dessus de ce fichier (oedipamaas/socle/empreinte_code.pl)
racine_du_depot(Racine) :-
    module_property(empreinte_code, file(F)),
    file_directory_name(F, Socle), file_directory_name(Socle, Pkg), file_directory_name(Pkg, Racine).

sha256_fichier(F, H) :- crypto_file_hash(F, H, [algorithm(sha256), encoding(octet)]).

% fichiers_du_code(+Racine, -Fichiers) : chaque fichier source chargé dans ce processus, sous Racine, avec son sha256, trié par chemin
% relatif. Une liste vide est une erreur : l'empreinte d'un code qui n'a rien chargé ne protège de rien.
fichiers_du_code(Racine, Fichiers) :-
    must_be(atom, Racine),
    atom_concat(Racine, '/', Prefixe),
    findall(Rel-H,
            ( source_file(F), atom_concat(Prefixe, Rel, F), file_name_extension(_, pl, Rel), sha256_fichier(F, H) ),
            Ps0),
    sort(Ps0, Fichiers),
    (   Fichiers == []
    ->  throw(error(existence_error(fichiers_du_code, Racine),
                    context(fichiers_du_code/2, 'aucun fichier source du dépôt n''est chargé : rien à empreindre')))
    ;   true
    ).

empreinte_globale(Fichiers, Global) :-
    must_be(list, Fichiers),
    foldl([R-H, A0, A]>>format(string(A), "~s~w\t~w~n", [A0, R, H]), Fichiers, "", Texte),
    crypto_data_hash(Texte, Global, [algorithm(sha256), encoding(utf8)]).

% ecrire_empreinte_code(+Base, +Racine, +Fichiers) : après l'écriture de BASE/requetes_index.pl ; écrit sous un nom temporaire puis renomme
ecrire_empreinte_code(Base, Racine, Fichiers) :-
    must_be(atom, Base), must_be(atom, Racine), must_be(list, Fichiers),
    ( Fichiers \== [] -> true ; domain_error(liste_non_vide, Fichiers) ),
    directory_file_path(Base, 'requetes_index.pl', Src),
    (   exists_file(Src) -> true ; throw(error(existence_error(file, Src), context(ecrire_empreinte_code/3, 'écrire l''index avant son empreinte'))) ),
    sha256_fichier(Src, ShaSource),
    empreinte_globale(Fichiers, Global),
    maplist([R-H, fichier(R, H)]>>true, Fichiers, Fs),
    fichier_empreinte_code(Base, F),
    current_prolog_flag(pid, Pid), format(atom(Tmp), "~w.~w.tmp", [F, Pid]),
    setup_call_cleanup(open(Tmp, write, S, [encoding(utf8)]),
                       format(S, "~q.~n", [code_requetes(1, ShaSource, Global, Fs)]), close(S)),
    rename_file(Tmp, F).

controler_code_index(Base, Racine, ShaSource, Verdict) :-
    must_be(atom, Base), must_be(atom, Racine), must_be(atom, ShaSource),
    fichier_empreinte_code(Base, F),
    (   \+ exists_file(F) -> Verdict = perime(sans_empreinte_de_code)
    ;   catch(lire_terme(F, T), error(syntax_error(_), _), T = illisible), nonvar(T), T = code_requetes(1, ShaEnr, Global, Fs),
        atom(ShaEnr), atom(Global), is_list(Fs), maplist(fichier_bien_forme, Fs)
    ->  pairs_de(Fs, Ps),
        (   empreinte_globale(Ps, G1), G1 \== Global -> Verdict = perime(empreinte_incoherente)
        ;   ShaEnr \== ShaSource -> Verdict = perime(index_remplace)
        ;   findall(Rel-Etat, fichier_different(Racine, Ps, Rel, Etat), Ds0), sort(Ds0, Ds),
            (   Ds == [] -> Verdict = ok ; Verdict = perime(fichiers_differents(Ds)) )
        )
    ;   Verdict = perime(empreinte_illisible)
    ).

lire_terme(F, T) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), read_term(S, T, []), close(S)).
fichier_bien_forme(fichier(R, H)) :- atom(R), atom(H).
pairs_de(Fs, Ps) :- maplist([fichier(R, H), R-H]>>true, Fs, Ps).

fichier_different(Racine, Ps, Rel, Etat) :-
    member(Rel-Sha, Ps),
    directory_file_path(Racine, Rel, F),
    (   \+ exists_file(F) -> Etat = absent
    ;   sha256_fichier(F, H), H \== Sha, Etat = modifie
    ).

% texte_du_refus(+Base, +Raison, -Texte) : le message d'un index refusé, avec les fichiers nommés et la commande de reconstruction
texte_du_refus(Base, Raison, Texte) :-
    raison_en_texte(Raison, R),
    format(string(Texte),
           "l'index des requêtes compilées (~w/requetes_index.pl) n'a pas été produit par le code chargé : ~s. Le reconstruire : swipl outils/requetes/compiler_tout.pl ~w (1 à 2 minutes ; docs/INSTALLATION.md). Pour une expérience seulement, OEDIPAMAAS_INDEX_PERIME=accepter le laisse servir ; la sortie porte alors versions.reglages.index_perime.",
           [Base, R, Base]).

raison_en_texte(sans_empreinte_de_code, "il ne porte aucune empreinte du code qui l'a compilé (requetes_index.code.empreinte absent : un index antérieur à ce contrôle)").
raison_en_texte(empreinte_illisible, "son empreinte du code (requetes_index.code.empreinte) est illisible").
raison_en_texte(empreinte_incoherente, "son empreinte du code (requetes_index.code.empreinte) est incohérente (altérée)").
raison_en_texte(index_remplace, "son empreinte du code est celle d'un autre index (requetes_index.pl a été remplacé depuis la compilation)").
raison_en_texte(fichiers_differents(Ds), Texte) :-
    findall(L, ( member(R-E, Ds), format(string(L), "~w (~w)", [R, E]) ), Ls),
    atomic_list_concat(Ls, ', ', Liste),
    format(string(Texte), "les fichiers du compilateur ont changé depuis sa compilation : ~w", [Liste]).
