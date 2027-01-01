/*  Non-régression : le délai d'un document n'interrompt jamais un autochargement de SWI-Prolog (chaîne CI sur extraits).

    SPÉCIFICATION : docs/INTEGRATION_NOYAU.md, § 3. « Un document dont le calcul est interrompu garde ce qu'il a calculé : complet vaut faux
    [...] et erreur est nul » ; un document en erreur laisse le lot continuer. Or call_with_time_limit/3 qui interrompt un autochargement
    laisse le prédicat « inconnu » jusqu'à la fin du processus : les documents suivants sont en erreur_interne, ou le lot entier est perdu.
    La propriété testée est donc : AUCUN autochargement pendant qu'un délai de document est actif. Elle ne dépend pas de l'horloge (un
    autochargement sous délai est constaté qu'il soit interrompu ou non). Elle n'est vérifiée que sur les chemins que ces textes empruntent.

    Aucune valeur attendue ne vient du moteur. Le témoin (temoin_autochargement.pl) observe de l'extérieur.

    PRÉREQUIS (comme tests/test_chaine_ci.py) : OEDIPAMAAS_CI_BASE (outils/ci/construire_base_ci.sh), OEDIPAMAAS_UDPIPE,
    OEDIPAMAAS_MODELES. OEDIPAMAAS_CI_CHAINE=1 : un prérequis absent est un ÉCHEC ; sans elle, le groupe est SAUTÉ avec un message.
    Graine fixe 20261227 ; OEDIPAMAAS_GRAINE_AUTOCHARGEMENT=<entier> ajoute un tirage à graine variable.
    Le nom contient « chaine_ci » : le job « chaîne complète sur extraits » de .github/workflows/tests.yml le lance par tests/test_plunit.py.  */
:- use_module(library(plunit)).
:- use_module(library(json)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(error)).
:- encoding(utf8).

:- dynamic ici/1.
:- prolog_load_context(directory, D), assertz(ici(D)).

% les entrées (textes du groupe sous_delai de test_d0_titre.pl)
texte(georges_fr, fr, "Un berger porte un agneau sur ses épaules, entouré de moutons.").
texte(permute_fr_1, fr, "Saint Jérôme dans son étude, un lion couché à ses pieds et un crâne sur la table.").
texte(georges_en, en, "A shepherd carries a lamb on his shoulders among the sheep beneath a tree.").
texte(isaac_fr, fr, "Un vieil homme tient un couteau au-dessus d'un enfant couché sur un autel.").

prerequis_manquants(Ms) :- findall(M, manque(M), Ms).
manque('OEDIPAMAAS_CI_BASE absente ou sans requetes_index.pl') :-
    \+ ( getenv('OEDIPAMAAS_CI_BASE', B), directory_file_path(B, 'requetes_index.pl', F), exists_file(F) ).
manque('OEDIPAMAAS_UDPIPE absent ou non exécutable') :-
    \+ ( getenv('OEDIPAMAAS_UDPIPE', U), U \== '', access_file(U, execute) ).
manque('OEDIPAMAAS_MODELES absent') :- \+ ( getenv('OEDIPAMAAS_MODELES', M), exists_directory(M) ).

chaine_ou_saut :-
    prerequis_manquants(Ms),
    (   Ms == [] -> true
    ;   getenv('OEDIPAMAAS_CI_CHAINE', '1') -> true
    ;   format(user_error, "test_autochargement_chaine_ci_rp : SAUTÉ (~w ; OEDIPAMAAS_CI_CHAINE=1 absente)~n", [Ms]), fail
    ).

% un document par couple Texte-DelaiMs ; les délais courts (1 ms) ouvrent la fenêtre, les longs exercent tout le chemin
doc(P-Dl, I, D) :-
    texte(P, L, T), format(string(Id), "~w|~w|~w", [I, P, Dl]), atom_string(L, LS),
    D = _{id: Id, langue: LS, description: T, options: _{delai_ms: Dl, diagnostic: true}}.

tous_les_cas(Cas) :- findall(P-Dl, ( member(Dl, [1, 30, 2000]), texte(P, _, _) ), Cas).

tirer(Graine, Cas) :-
    must_be(integer, Graine),
    set_random(seed(Graine)),
    tous_les_cas(Tous), random_permutation(Tous, Perm), length(Cas, 6), append(Cas, _, Perm).

% lancer(+Cas, +EnvSup, -Code, -Journal, -Sorties) : la commande publique sur le lot, sous le témoin
lancer(Cas, EnvSup, Code, Journal, Sorties) :-
    must_be(list, Cas), Cas \== [],
    prerequis_manquants(Ms),
    ( Ms == [] -> true ; throw(error(existence_error(prerequis, Ms), _)) ),
    getenv('OEDIPAMAAS_CI_BASE', Base),
    ici(Ici), directory_file_path(Ici, 'temoin_autochargement.pl', Temoin),
    tmp_file(autochargement, Dir), make_directory_path(Dir),
    directory_file_path(Dir, 'entree.jsonl', E), directory_file_path(Dir, 'sortie.jsonl', S), directory_file_path(Dir, journal, J),
    directory_file_path(Dir, stderr, Err),
    setup_call_cleanup(open(E, write, O, [encoding(utf8)]),
                       forall(nth1(I, Cas, C), ( doc(C, I, D), json_write_dict(O, D, [width(0)]), nl(O) )), close(O)),
    setup_call_cleanup(
        open(Err, write, ErrS),
        ( process_create(path(swipl), [Temoin, '--base', Base, '--entree', E, '--sortie', S],
                         [stdout(null), stderr(stream(ErrS)), process(Pid),
                          environment(['JOURNAL'=J, 'LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8'|EnvSup])]),
          process_wait(Pid, Statut) ),
        close(ErrS)),
    ( Statut = exit(Code) -> true ; Code = Statut ),
    ( exists_file(J) -> read_file_to_terms(J, Journal, [encoding(utf8)]) ; Journal = [] ),
    (   exists_file(S)
    ->  read_file_to_string(S, Str, [encoding(utf8)]), split_string(Str, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
        maplist([L, X]>>atom_json_dict(L, X, []), Ls, Sorties)
    ;   Sorties = [] ),
    (   Code == 0 -> true
    ;   read_file_to_string(Err, Msg, [encoding(utf8)]), format(user_error, "commande, statut ~w :~n~s~n", [Code, Msg]) ).

% la propriété sur un lot : la commande réussit, chaque document a sa ligne sans erreur, et aucun autochargement sous délai
verifier(Cas) :-
    lancer(Cas, [], Code, Journal, Sorties),
    findall(PI, member(sous_delai(PI), Journal), SousDelai),
    findall(Id-Er, ( member(S, Sorties), get_dict(erreur, S, Er), Er \== null, get_dict(document, S, Id) ), Erreurs),
    length(Cas, N), length(Sorties, NS),
    assertion(SousDelai == []),
    assertion(Code == 0),
    assertion(NS == N),
    assertion(Erreurs == []).

:- begin_tests(autochargement_sous_delai, [condition(chaine_ou_saut)]).

% positif : les douze couples (quatre textes, trois délais)
test(aucun_autochargement_sous_delai) :-
    tous_les_cas(Cas), length(Cas, N), assertion(N =:= 12), verifier(Cas).

% propriété générale, graine fixée
test(aucun_autochargement_sous_delai_lot_tire_graine_fixee) :-
    tirer(20261227, Cas), verifier(Cas).

% graine variable
test(aucun_autochargement_sous_delai_lot_tire_graine_variable,
     [condition(getenv('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT', _))]) :-
    getenv('OEDIPAMAAS_GRAINE_AUTOCHARGEMENT', V), atom_number(V, G),
    format(user_error, "graine ~w~n", [G]), tirer(G, Cas), verifier(Cas).

% cas limite : un seul document, premier du processus, à 1 ms
test(un_document_seul_a_1_ms) :-
    verifier([georges_fr-1]).

% sensibilité (négatif) : un appel non importé fait sous délai actif est bien vu comme tel. Sans ce test, une liste vide ne prouverait
% rien (drapeau delai_actif renommé, ou point d'autochargement de SWI-Prolog changé).
test(le_temoin_voit_un_autochargement_sous_delai) :-
    lancer([georges_fr-2000], ['SONDE'='1'], _, Journal, _),
    findall(PI, member(sous_delai(PI), Journal), SousDelai),
    assertion(memberchk(sonde_autochargement:max_assoc/3, SousDelai)).

:- end_tests(autochargement_sous_delai).
