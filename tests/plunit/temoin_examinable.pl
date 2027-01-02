/*  TÉMOIN D'UNE LIGNE SAINE, DE BOUT EN BOUT (aide de test_fcr_v08.pl et de test_ordre_coordination_fcr.pl ; ce n'est pas un test).

    Les lignes factices de ces deux fichiers ont une lecture sans phrase : FDEF ne peut pas les examiner et retire compilee à toutes.
    Elles ne montrent donc plus que FCR laisse compilee une ligne saine. Ici, le libellé est analysé dans la base factice : la commande
    outils/definitions/compiler_definitions.pl lit la définition, la compile, applique FCR puis FDEF, sans doublure de l'un ni de l'autre.

    ATTENDUS (spécification). SPEC_COMPLEMENT_NON_REPRESENTE.md, v0.7 : FCR ne change rien à une ligne qui n'a pas de reste.
    SPEC_FIDELITE_DEFINITIONS.md, FDEF-1 : article et ponctuation sont dispensés, un mot ni dispensé ni porté est nommé mot_non_porte ;
    FDEF-6 : une facette incomplète retire compilee ; § 5 : le fait fidelite(N, L, Lexique, Structure).

    DOUBLURES déclarées (entrées qui demandent une base) : chargement de la base, WordNet et morphologie vides, type de libellé,
    ancêtres et gabarits d'Iconclass, sens des mots, contrôles d'empreinte. Les appels à fidelite:corriger_statut_de_definition/8 (celui que la
    commande emploie) sont
    notés sur la sortie d'erreur (le vrai prédicat est appelé) : témoin que FCR a examiné la ligne.  */
:- module(temoin_examinable, [verifier_temoins/1]).
:- encoding(utf8).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/fidelite', []).
:- use_module('../../oedipamaas/socle/definitions', []).
:- use_module('../../oedipamaas/socle/compilation', []).
:- use_module('../../oedipamaas/socle/sujets', []).
:- use_module('../../oedipamaas/socle/libelles_iconclass', []).
:- use_module('../../oedipamaas/socle/arbre', []).
:- use_module('../../oedipamaas/socle/empreinte_code', []).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(prolog_wrap)).

:- dynamic dossier/1.
:- prolog_load_context(directory, D), asserta(dossier(D)).

% temoin(Notation, Attendu, Mots) ; w(Forme, Lemme, Upos, Traits, Tete, Dep)
temoin('d.c.temoin.1', saine,                                          % positif : la relation « with » est écrite (FDEF § 3, CM3)
       [ w(woman, woman, 'NOUN', ['Number'='Sing'], 0, root), w(with, with, 'ADP', [], 4, case),
         w(a, a, 'DET', ['PronType'='Art'], 4, det), w(child, child, 'NOUN', ['Number'='Sing'], 1, nmod) ]).
temoin('d.c.temoin.2', perdu(each),                                    % contraire : un mot perdu
       [w(each, each, 'DET', ['PronType'='Tot'], 2, det), w(bird, bird, 'NOUN', ['Number'='Sing'], 0, root)]).
temoin('d.c.temoin.3', saine,                                          % limite : article et ponctuation dispensés
       [ w(a, a, 'DET', ['PronType'='Art'], 2, det), w(bird, bird, 'NOUN', ['Number'='Sing'], 0, root),
         w('.', '.', 'PUNCT', [], 2, punct) ]).

% --- La base factice ----------------------------------------------------------------------------------------------------------

mots_lus(Ws, Texte, Ms) :- mots_lus(Ws, 1, 0, Fs, Ms), atomic_list_concat(Fs, Texte).
mots_lus([], _, _, [], []).
mots_lus([w(F, Lm, U, Tr, H, D)|Ws], I, Prec, [Txt|Fs], [mot(I, F, Lm, U, Tr, H, D, Deb, Fin)|Ms]) :-
    ( I == 1 -> Deb = 0, Txt = F ; Deb is Prec + 1, atom_concat(' ', F, Txt) ),
    atom_length(F, Len), Fin is Deb + Len, I1 is I + 1,
    mots_lus(Ws, I1, Fin, Fs, Ms).

ecrire(F, Termes) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
        ( format(S, ":- encoding(utf8).~n", []), forall(member(T, Termes), ( write_canonical(S, T), format(S, ".~n", []) )) ),
        close(S)).

lire(F, Ts) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_flux(S, Ts), close(S)).
lire_flux(S, Ts) :-
    read_term(S, T, []),
    (   T == end_of_file -> Ts = [] ; T = (:- _) -> lire_flux(S, Ts) ; Ts = [T|R], lire_flux(S, R) ).

% --- Les doublures, dans le processus de la commande --------------------------------------------------------------------------

installer_les_doublures_du_temoin :-
    dynamic([wordnet:s/6, wordnet:exc/3, wordnet:lexfile/2, wordnet:hyp/2, wordnet:ins/2, ressources:wolf/2, iconclass:mot_cle/3,
             iconclass:libelle/3, iconclass:n/1, iconclass:enfant/3]),
    assertz(morphologie:lemmes(_, _, [])), assertz((morphologie:tous_lemmes(W, Ws) :- Ws = [W])),
    wrap_predicate(oedipamaas:charger_base(_), tem, _, true),
    wrap_predicate(sujets:morphologie_exigee, tem, _, true),
    wrap_predicate(requetes_iconclass:controler_morphologie, tem, _, true),
    wrap_predicate(definitions:type_libelle(_, T), tem, _, T = classe),
    wrap_predicate(arbre:ancetre(_, _), tem, _, fail),
    wrap_predicate(libelles_iconclass:gabarit_ou_soi(N, G), tem, _, G = N),
    wrap_predicate(libelles_iconclass:gabarit_de_personnes(_), tem, _, fail),
    wrap_predicate(compilation:sens_de_mot(_, _, _, S, O), tem, _, ( S = [], O = [] )),
    wrap_predicate(empreinte_code:controler_coordination_du_produit(_, _), tem, _, true),
    wrap_predicate(empreinte_code:ecrire_empreinte_du_programme(_, _, _, _), tem, _, true),
    wrap_predicate(fidelite:corriger_statut_de_definition(N7, _, _, _, _, _, Ex, _), tem, Vrai,
                   temoin_examinable:noter_fcr(N7, Ex, Vrai)).

:- meta_predicate noter_fcr(+, ?, 0).
noter_fcr(N, Ex, Vrai) :-
    call(Vrai),
    ( Ex = requete_en_erreur(_) -> K = requete_en_erreur ; atom(Ex) -> K = Ex ; functor(Ex, K, _) ),
    format(user_error, "TEMOIN_FCR ~w ~w~n", [N, K]).

% --- La commande ---------------------------------------------------------------------------------------------------------------

% commande(+Option, -Termes, -Erreur)
commande(Option, Termes, Err) :-
    tmp_file(temoin, D), make_directory(D),
    setup_call_cleanup(true,
        (   findall(partie(N, en, 1, propre, Texte, [], [phrase(Ms)]), ( temoin(N, _, Ws), mots_lus(Ws, Texte, Ms) ), Ps),
            directory_file_path(D, 'libelles_lus.pl', Lus), ecrire(Lus, [(:- module(libelles_lus, [partie/7]))|Ps]),
            directory_file_path(D, 'ressources.pl', Res), ecrire(Res, []), qcompile(Res),
            dossier(Dt), directory_file_path(Dt, 'temoin_examinable.pl', Ici),
            directory_file_path(D, 'doublures.pl', Doublures),
            ecrire(Doublures, [(:- ensure_loaded(Ici)), (:- temoin_examinable:installer_les_doublures_du_temoin)]),
            atom_concat(Dt, '/../../outils/definitions/compiler_definitions.pl', Prog0), absolute_file_name(Prog0, Prog),
            ( Option == avec -> Args = [D, '--coordination-classes'] ; Args = [D] ),
            directory_file_path(D, 'erreur.txt', FErr),
            setup_call_cleanup(
                open(FErr, write, SE, [encoding(utf8)]),
                ( process_create(path(swipl), [Doublures, Prog, '--'|Args],
                                 [stdin(null), stdout(null), stderr(stream(SE)), process(P),
                                  environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8'])]),
                  process_wait(P, Statut, []) ),
                close(SE)),
            read_file_to_string(FErr, Err, [encoding(utf8)]),
            directory_file_path(D, 'definitions_index.pl', Index),
            (   Statut == exit(0), exists_file(Index) -> lire(Index, Termes)
            ;   format(user_error, "~n  temoin : compiler_definitions.pl : ~w~n~s~n", [Statut, Err]), fail )
        ),
        delete_directory_and_contents(D)).

% --- La vérification ------------------------------------------------------------------------------------------------------------

% verifier_temoins(+Option) : Option = sans | avec (--coordination-classes) ; échoue en listant les lignes non conformes
verifier_temoins(Option) :-
    commande(Option, Termes, Err),
    findall(N-F, ( temoin(N, Attendu, _), \+ conforme(Attendu, N, Termes, Err), obtenu(N, Termes, F) ), Fautes),
    (   Fautes == [] -> true
    ;   format(user_error, "~n  temoin (~w) : lignes non conformes ~q~n~s~n", [Option, Fautes, Err]), fail ).

obtenu(N, Termes, statut(Ss)-fidelite(Fs)) :-
    findall(St-Rs, member(statut(N, en, St, Rs), Termes), Ss), findall(Lx-Sx, member(fidelite(N, en, Lx, Sx), Termes), Fs).

% FCR a examiné la ligne (la requête a été rendue : ni erreur, ni échec, ni requête non compilée, les trois valeurs que la v0.7 nomme)
fcr_a_examine(N, Err) :-
    format(string(Debut), "TEMOIN_FCR ~w ", [N]), sub_string(Err, _, _, _, Debut),
    \+ ( member(K, [requete_en_erreur, requete_en_echec, requete_non_compilee]),
         format(string(Ligne), "TEMOIN_FCR ~w ~w", [N, K]), sub_string(Err, _, _, _, Ligne) ).

conforme(saine, N, Termes, Err) :-
    fcr_a_examine(N, Err),
    findall(St-Rs, member(statut(N, en, St, Rs), Termes), [compilee-[]]),
    findall(Lx-Sx, member(fidelite(N, en, Lx, Sx), Termes), [complet-complet]).
conforme(perdu(Mot), N, Termes, Err) :-
    fcr_a_examine(N, Err),
    findall(St-Rs, member(statut(N, en, St, Rs), Termes), [partielle-Rs1]),
    once(( member(mot_non_porte(Ms), Rs1), member(M, Ms), nomme(M, Mot) )),
    \+ ( member(R, Rs1), nonvar(R), ( R = detecteur_en_erreur(_, _) ; R = detecteur_en_echec(_) ) ).
% un mot d'une raison : la forme, éventuellement dans un terme qui la porte en dernier argument
nomme(M, Mot) :- ( M == Mot -> true ; compound(M), M =.. [_|As], last(As, X), nomme(X, Mot) ).
