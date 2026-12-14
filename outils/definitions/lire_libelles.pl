/*  Lit une fois tous les libellés d'Iconclass (docs/FONDEMENTS.md, § 3 ; étape 1 de § 9), hors ligne :
        swipl outils/definitions/lire_libelles.pl BASE
    Pour chaque notation et chaque langue (en, fr) : les parties du libellé (propre, attributs, gabarit), chacune
    prétraitée (parenthèses classées, libelles_iconclass:pretraiter/3) et analysée par UDPipe (avec la syntaxe) ;
    puis le type de la partie propre, calculé sur l'anglais.
    L'analyseur des libellés est Stanza (D18 : UDPipe 1 lisait mal les rôles des libellés, 12 scènes sur 18 au
    jugement), appelé par outils/definitions/stanza_conllu.py et relu par la frontière CoNLL-U ; avec
    OEDIPAMAAS_LIBELLES_UDPIPE=1, UDPipe 1 (pour comparer). OEDIPAMAAS_LIBELLES_ANALYSES=FICHIER réemploie les analyses d'un
    libelles_lus.pl antérieur du même analyseur (voir analyser_ou_reemployer/3) : seuls les textes nouveaux sont analysés.
    Écrit BASE/libelles_lus.pl (module libelles_lus) :
        partie(N, Langue, Rang, Origine, Net, Marques, Phrases)
        type(N, Type)                    type de la partie propre (anglais ; à défaut français)
        aspect(N, Rang, Type)            type de chaque partie de gabarit (anglais)
    Demande UDPipe (OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES).
    Écrit aussi BASE/libelles_lus.code.empreinte (le code chargé, le script de Stanza, les fichiers de la base lus, l'analyseur) : la
    commande refuse une chaîne de la base que le code chargé n'a pas produite (outils/base/reconstruire_chaine.pl).  */
:- initialization(main, main).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(udpipe)).
:- use_module(socle(sujets)).
:- use_module(socle(libelles_iconclass)).
:- use_module(socle(conllu)).
:- use_module(socle(empreinte_code)).
:- use_module(library(json)).
:- use_module(library(process)).
:- use_module(library(assoc)).

:- dynamic lu/7.

main :-
    current_prolog_flag(argv, [Base|_]),
    forall(member(Q, ['/iconclass.qlf', '/wordnet.qlf']), ( atom_concat(Base, Q, F), load_files(F, []) )),
    use_module(socle(morphologie)), use_module(socle(arbre)),
    forall(member(L, [en, fr]), lire_langue(L)),
    atom_concat(Base, '/libelles_lus.pl', Sortie),
    setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
        ( format(S, ":- module(libelles_lus, [partie/7, type/2, aspect/3]).~n:- encoding(utf8).~n", []),
          forall(lu(N, L, R, O, Net, Ms, Ph), format(S, "partie(~q, ~q, ~q, ~q, ~q, ~q, ~q).~n", [N, L, R, O, Net, Ms, Ph])),
          forall(type_calcule(N, T), format(S, "type(~q, ~q).~n", [N, T])),
          forall(aspect_calcule(N, R, T), format(S, "aspect(~q, ~q, ~q).~n", [N, R, T])) ),
        close(S)),
    format(user_error, "écrit ~w~n", [Sortie]),
    % l'empreinte du code qui a lu et de ses entrées (Iconclass, WordNet) ; l'analyseur est un paramètre, et le script de Stanza, un
    % fichier exécuté que source_file/1 ne voit pas : il est déclaré (socle/empreinte_code.pl)
    (   getenv('OEDIPAMAAS_LIBELLES_UDPIPE', '1') -> Extras = [], Analyseur = udpipe1
    ;   Extras = ['outils/definitions/stanza_conllu.py'], Analyseur = stanza
    ),
    (   getenv('OEDIPAMAAS_LIBELLES_ANALYSES', Ant), Ant \== ''
    ->  sha256_fichier(Ant, ShaAnt), Reemploi = [analyses_reemployees(ShaAnt)]
    ;   Reemploi = []
    ),
    ecrire_empreinte_du_programme(Base, libelles_lus, Extras, [analyseur(Analyseur)|Reemploi]).

lire_langue(L) :-
    findall(t(N, R, O, Net, Ms), ( iconclass:n(N), iconclass:libelle(N, L, T), sujets:parties(T, L, Ps),
                                    nth1(R, Ps, O-P), pretraiter(P, Net, Ms) ), Ts),
    findall(S, ( member(t(_, _, _, Net, _), Ts), atom_string(Net, S) ), Ss),
    length(Ss, NT), format(user_error, "~w : ~d parties~n", [L, NT]),
    analyser_ou_reemployer(L, Ss, As),
    maplist(enregistrer(L), Ts, As).

% analyser_ou_reemployer(+Langue, +Textes, -Analyses) : l'analyse de chaque texte prétraité. Avec OEDIPAMAAS_LIBELLES_ANALYSES=FICHIER (un
% libelles_lus.pl antérieur, du MÊME analyseur : cet outil ne le vérifie pas), un texte déjà analysé dans cette langue en reprend
% l'analyse, et seuls les textes nouveaux passent par l'analyseur : une relecture après un changement du code de prétraitement ou de
% typologie (libelles_iconclass.pl), qui ne change pas l'analyseur, coûte alors les seuls textes changés et non les 139 000
% (Stanza : des heures). Sans cette variable, tout est analysé. Les comptes sont dits sur la sortie d'erreur.
analyser_ou_reemployer(L, Ss, As) :-
    (   getenv('OEDIPAMAAS_LIBELLES_ANALYSES', Anterieur), Anterieur \== ''
    ->  charger_anterieur(Anterieur),
        findall(S-Ph, ( member(S, Ss), cle_analyse(L, S, K), anterieure(K, Ph) ), Connus),
        findall(S, ( member(S, Ss), cle_analyse(L, S, K), \+ anterieure(K, _) ), Nouveaux0), sort(Nouveaux0, Nouveaux),
        length(Connus, NC), length(Nouveaux, NN),
        format(user_error, "~w : ~d analyses réemployées, ~d textes à analyser~n", [L, NC, NN]),
        analyser_textes(L, Nouveaux, ANouveaux),
        pairs_keys_values(PNouveaux, Nouveaux, ANouveaux), list_to_assoc(PNouveaux, Assoc),
        maplist(analyse_de(L, Assoc), Ss, As)
    ;   analyser_textes(L, Ss, As)
    ).

analyser_textes(_, [], []) :- !.
analyser_textes(L, Ss, As) :-
    (   getenv('OEDIPAMAAS_LIBELLES_UDPIPE', '1')
    ->  lots(Ss, 2000, Lots), concurrent_maplist(analyser_lot_(L), Lots, As0), append(As0, As)
    ;   stanza(L, Ss, As)
    ).

analyse_de(L, Assoc, S, Ph) :-
    cle_analyse(L, S, K),
    (   anterieure(K, Ph0) -> Ph = Ph0
    ;   get_assoc(S, Assoc, Ph1) -> Ph = Ph1
    ).

:- dynamic anterieure/2, anterieur_charge/1.
cle_analyse(L, S, K) :- atomic_list_concat([L, S], ':', K).
charger_anterieur(F) :-
    (   anterieur_charge(F) -> true
    ;   load_files(F, [silent(true)]),
        forall(libelles_lus:partie(_, L, _, _, Net, _, Ph),
               ( atom_string(Net, S), cle_analyse(L, S, K), ( anterieure(K, _) -> true ; assertz(anterieure(K, Ph)) ) )),
        assertz(anterieur_charge(F))
    ).

% Stanza par la frontière CoNLL-U : un fichier de textes, un fichier de CoNLL-U, dans le même ordre
stanza(L, Ss, As) :-
    tmp_file_stream(text, Entree, S0), set_stream(S0, encoding(utf8)),
    foldl(ecrire_texte(S0), Ss, 1, _), close(S0),
    tmp_file(stanza, Sortie),
    script(Script),
    process_create(path(python3), [Script, L, Entree, Sortie], [process(P)]), process_wait(P, exit(0)),
    read_file_to_string(Sortie, Txt, [encoding(utf8)]), split_string(Txt, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
    maplist(phrases_conllu, Ls, As),
    delete_file(Entree), delete_file(Sortie).
ecrire_texte(S, T, K, K1) :- json_write_dict(S, _{k: K, texte: T}, [width(0)]), nl(S), K1 is K + 1.
phrases_conllu(L, Ph) :- atom_json_dict(L, D, []), conllu:conllu_phrases(D.conllu, Ph).
script(S) :- source_file(main, F), file_directory_name(F, D), directory_file_path(D, 'stanza_conllu.py', S).

analyser_lot_(L, Lot, A) :- udpipe:analyser_lot(Lot, L, A), format(user_error, ".", []).
enregistrer(L, t(N, R, O, Net, Ms), Ph) :- assertz(lu(N, L, R, O, Net, Ms, Ph)).

lots([], _, []) :- !.
lots(L, N, [P|Ps]) :- length(P, N), append(P, R, L), !, lots(R, N, Ps).
lots(L, _, [L]).

type_calcule(N, T) :-
    distinct(N, lu(N, _, _, _, _, _, _)),
    (   lu(N, en, 1, _, _, Ms, Ph) -> true ; lu(N, fr, 1, _, _, Ms, Ph) ),
    once(type_de_libelle(N, Ph, Ms, T)).

aspect_calcule(N, R, T) :-
    lu(N, en, R, gabarit, _, Ms, Ph), once(type_de_libelle(N, Ph, Ms, T0)), T0 \== individu,
    ( T0 == rubrique -> T = classe ; T = T0 ).
