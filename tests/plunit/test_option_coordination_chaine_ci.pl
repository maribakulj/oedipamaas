:- encoding(utf8).
/*  L'option --coordination-classes ne fuit pas : niveau « chaîne CI sur extraits » (la base de outils/ci/construire_base_ci.sh), classes ET genres.

    SPÉCIFICATION. Sans l'option, rien ne change par rapport à main (docs/INSTALLATION.md, « Option --coordination-classes »). La valeur de main
    vient des textes, jamais d'une sortie du code testé : une coordination d'un libellé de classe ou de genre est lue en UNION (convention
    d'Iconclass, SPEC_COORD_CLASSES v0.2 § 2 R4 et § 3 ; SPEC_CONVENTION_UNION) : un seul groupe exigé, une alternative par terme, chaque terme
    suffit, ni note renforcee(coordination_de_classe) ni raison de la règle ; pour un genre, nécessaire et suffisante sont un seul et même terme
    (R6 : avec la règle elles « deviennent » deux termes distincts).
    Avec l'option (SPEC v0.2 § 2 et AMENDEMENTS_v03.md) : R1 un groupe par terme, chaque terme est exigé ; R3 a, R3 b et A1, A2, A17 abstention
    nommée, ligne partielle ; R5 le statut d'une ligne renforcée ne change pas, elle porte la note ; R6 la nécessaire ne change pas.

    Les extraits de la CI n'ont aucun genre dont la règle change la lecture : les genres sont couverts par des lectures synthétiques, qui
    remplacent le temps d'un cas les parties propres de 25H (« landscapes », un genre). Le type se lit sur la partie anglaise : les deux langues
    sont donc remplacées ensemble. Chaque cas est joué aussi avec l'option : c'est le témoin qu'il est dans le domaine de la règle (sans ce
    témoin, « inchangé sans l'option » ne prouverait rien).

    ORDRE. Les groupes « sans option » viennent d'abord et ne touchent à aucun drapeau : ils voient l'état par défaut du processus. Un passage
    avec l'option rétablit ensuite l'état trouvé (drapeau et registre), sans le forcer à « désactivé ».

    GÉNÉRATEUR. Graine : OEDIPAMAAS_GRAINE_COORD (défaut 28122601) ; taille : OEDIPAMAAS_N_OPTION (défaut 80). Toutes deux sont écrites.

    PRÉREQUIS (comme tests/plunit/test_inv_nec_chaine_ci.pl). OEDIPAMAAS_CI_CHAINE=1 : la chaîne est voulue ; un prérequis absent est alors un
    ÉCHEC (OEDIPAMAAS_CI_BASE : la base de la CI ; UDPipe pour la commande). Sans OEDIPAMAAS_CI_CHAINE=1, le niveau est SAUTÉ, avec un message.
    Le nom du fichier contient « chaine_ci » : le job « chaîne complète sur extraits » de .github/workflows/tests.yml le lance.  */
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/coordination_classes', []).
:- use_module('../../oedipamaas/socle/renforcement', []).
:- use_module('../../oedipamaas/socle/definitions', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/inclusion', []).
:- use_module(connaissances_essai, []).
:- use_module(adaptation_04, [k04/3]).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(readutil)).
:- use_module(library(prolog_wrap)).

:- set_test_options([output(on_failure)]).
:- dynamic base_chargee/0, synth/6.

% ================================================================================================================================
% La base de la CI
% ================================================================================================================================

chaine_voulue :-
    (   getenv('OEDIPAMAAS_CI_CHAINE', '1') -> true
    ;   format(user_error, "test_option_coordination_chaine_ci : SAUTÉ (OEDIPAMAAS_CI_CHAINE=1 absente : la chaîne complète sur extraits n'est pas voulue)~n", []), fail
    ).

fichier_present(Dir, F) :- directory_file_path(Dir, F, P), exists_file(P).

base(Base) :-
    (   getenv('OEDIPAMAAS_CI_BASE', Base), Base \== '', fichier_present(Base, 'requetes_index.pl') -> true
    ;   throw(error(existence_error(variable_d_environnement, 'OEDIPAMAAS_CI_BASE (la base de la CI) : OEDIPAMAAS_CI_CHAINE=1 la rend obligatoire'), _))
    ).

preparer :-
    (   base_chargee -> true
    ;   base(Base),
        forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf', 'libelles_lus.pl', 'definitions_index.pl']),
               ( fichier_present(Base, F) -> true ; throw(error(existence_error(fichier_de_la_base, F), _)) )),
        oedipamaas:charger_base(Base),
        forall(member(F, [ressources, libelles_lus]), charger_fichier(Base, F)),
        installer_les_lectures,
        assertz(base_chargee)
    ).
charger_fichier(Base, F) :-
    (   atomic_list_concat([Base, '/', F, '.qlf'], Q), exists_file(Q) -> load_files(Q, [])
    ;   atomic_list_concat([Base, '/', F, '.pl'], P), load_files(P, [])
    ).

% ================================================================================================================================
% Les lectures synthétiques : la partie propre de l'hôte, remplacée le temps d'un cas
% ================================================================================================================================

hote('25H').

installer_les_lectures :-
    wrap_predicate(libelles_lus:partie(N, L, R, G, Net, Ms, Ph), option_synthetique, Reel,
                   (   nonvar(N), nonvar(L), user:synth(N, L, _, _, _, _)
                   ->  user:synth(N, L, G, Net, Ms, Ph), R = 1
                   ;   Reel )).

% j(Forme, Lemme, UPOS, Tete, Relation) ; les décalages sont calculés, les virgules collées à gauche
analyse(Js, Net, [phrase(Ms)]) :- decaler(Js, 1, 0, Ms, Net0), atom_string(Net, Net0).
decaler([], _, _, [], "").
decaler([j(F, Lm, U, H, D)|Js], I, Pos, [mot(I, F, Lm, U, [], H, D, B, E)|Ms], Net) :-
    ( ( I =:= 1 ; F == ',' ) -> Sep = "", B = Pos ; Sep = " ", B is Pos + 1 ),
    atom_length(F, Len), E is B + Len, I1 is I + 1,
    decaler(Js, I1, E, Ms, Reste),
    format(string(Net), "~w~w~s", [Sep, F, Reste]).

nom(W, T, R, j(W, W, 'NOUN', T, R)).
conjonction(en, et, and).
conjonction(fr, et, et).
conjonction(en, ou, or).
conjonction(fr, ou, ou).
conjonction(_, esperluette, '&').

% jetons(+Forme, +Langue, +Lien, +Mots, -Jetons)
%   paire        X lien Y
%   liste        X, Y lien Z
%   mele         X lien Y or Z                (R3 a : coordinateurs conjonctif et disjonctif)
%   juxtapose    X lien Y, Z                  (A1, A17 : segment juxtaposé à une coordination)
%   non_analyse  X Y lien Z, sans chaîne conj (A2)
jetons(paire, L, Li, [X, Y], [Jx, j(C, C, 'CCONJ', 3, cc), Jy]) :-
    conjonction(L, Li, C), nom(X, 0, root, Jx), nom(Y, 1, conj, Jy).
jetons(liste, L, Li, [X, Y, Z], [Jx, j(',', ',', 'PUNCT', 3, punct), Jy, j(C, C, 'CCONJ', 5, cc), Jz]) :-
    conjonction(L, Li, C), nom(X, 0, root, Jx), nom(Y, 1, conj, Jy), nom(Z, 1, conj, Jz).
jetons(mele, L, Li, [X, Y, Z], [Jx, j(C, C, 'CCONJ', 3, cc), Jy, j(O, O, 'CCONJ', 5, cc), Jz]) :-
    conjonction(L, Li, C), conjonction(L, ou, O), nom(X, 0, root, Jx), nom(Y, 1, conj, Jy), nom(Z, 1, conj, Jz).
jetons(juxtapose, L, Li, [X, Y, Z], [Jx, j(C, C, 'CCONJ', 3, cc), Jy, j(',', ',', 'PUNCT', 5, punct), Jz]) :-
    conjonction(L, Li, C), nom(X, 0, root, Jx), nom(Y, 1, conj, Jy), nom(Z, 1, conj, Jz).
jetons(non_analyse, L, Li, [X, Y, Z], [Jx, Jy, j(C, C, 'CCONJ', 4, punct), Jz]) :-
    conjonction(L, Li, C), nom(X, 0, root, Jx), nom(Y, 1, appos, Jy), nom(Z, 1, appos, Jz).

% les mots : des noms simples dont aucune paire ne forme un mot composé ; genres (predicats genre/1) et classes (mot = type)
vocabulaire(genre, en, [landscape, seascape, portrait, panorama, cityscape]).
vocabulaire(genre, fr, [paysage, marine, portrait, panorama]).
vocabulaire(classe, en, [horse, lion, eagle, bear, violin, hat, ladder]).
vocabulaire(classe, fr, [chien, cheval, oiseau, arbre, lion, aigle, ours, violon]).

atome_du_terme(genre, W, genre(W)).
atome_du_terme(classe, W, type(v(z), W)).
unite(genre, W, [genre(W)]).
unite(classe, W, [mot(W)]).

autre(en, fr). autre(fr, en).

% lire(+Cas, -Valeur) : cas(Type, Langue, Forme, Lien, Mots) joué dans le processus tel qu'il est (option ou non)
lire(cas(Type, L, Forme, Li, Mots), v(T, D, S, Ne, St, Rs)) :-
    hote(N),
    autre(L, L2),
    vocabulaire(Type, L2, [A, B, C|_]), length(Mots, K), length(Mots2, K), append(Mots2, _, [A, B, C]),
    once(jetons(Forme, L, Li, Mots, Js)),
    once(jetons(Forme, L2, et, Mots2, Js2)),
    setup_call_cleanup(
        ( retractall(synth(_, _, _, _, _, _)),
          forall(member(Lg-J, [L-Js, L2-Js2]), ( analyse(J, Net, Ph), assertz(synth(N, Lg, propre, Net, [], Ph)) )),
          abolish_all_tables ),
        lire_la_ligne(N, L, T, D, S, Ne, St, Rs),
        ( retractall(synth(_, _, _, _, _, _)), abolish_all_tables )).

lire_la_ligne(N, L, T, D, S, Ne, St, Rs) :-
    ( definitions:type_libelle(N, T) -> true ; throw(error(sans_type(N, L), _)) ),
    ( definitions:definition(N, L, D) -> true ; throw(error(definition_echoue(N, L), _)) ),
    ( requetes_iconclass:compiler(N, L, compilation(_, _, _, S, Ne, St, Rs, _)) -> true ; throw(error(compiler_echoue(N, L), _)) ).

% --- Les jugements ----------------------------------------------------------------------------------------------------

% les raisons que la règle introduit (R3, A1, A2, A13, A21, A22 D2) ; main ne les a pas
raison_de_la_regle(R) :-
    nonvar(R), functor(R, F, _),
    memberchk(F, [portee_coordination_ambigue, coordination_sous_exception, coordination_figee, coordination_incomplete,
                  coordination_non_analysee, coordination_sous_frequence, coordination_portee_comitative, partage_non_distribue]).
traces_de_la_regle(Rs, Ts) :-
    findall(R, ( member(R, Rs), ( R == renforcee(coordination_de_classe) -> true ; raison_de_la_regle(R) ) ), Ts).

% Q1 incluse dans Q2, K d'essai (chaque mot est son propre type : la forme logique seule est jugée)
incluse(L, Q1, Q2, R) :-
    k04(connaissances_essai, [en, fr], K), once(inclusion:inclusion(K, aucune, Q1, Q2, [langue_requete(L)], R0)), R = R0.
suffit_seul(Type, L, N, W, S, R) :- atome_du_terme(Type, W, A), incluse(L, requete(N, A), S, R).

% la valeur de main d'une coordination : union (défauts : la liste des écarts)
ecarts_avec_main(cas(Type, L, Forme, _, Mots), v(T, D, S, Ne, _, Rs), Es) :-
    hote(N),
    findall(E, ecart(Type, L, Forme, Mots, N, T, D, S, Ne, Rs, E), Es).
ecart(Type, _, _, _, _, T, _, _, _, _, type(T)) :- T \== Type.
ecart(_, _, _, _, _, _, _, _, _, Rs, trace_de_la_regle(Ts)) :- traces_de_la_regle(Rs, Ts), Ts \== [].
% « X Y and Z » sans chaîne conj : la spécification ne dit pas comment main groupe ces termes ; seules les traces et le genre sont jugés
ecart(Type, _, Forme, Mots, _, _, D, _, _, _, definition(D)) :- Forme \== non_analyse, \+ union_de(Type, Mots, D).
ecart(Type, L, Forme, Mots, N, _, _, S, _, _, terme_qui_ne_suffit_pas(W, R, S)) :-
    Forme \== non_analyse, member(W, Mots), suffit_seul(Type, L, N, W, S, R), R \== oui.
ecart(genre, _, _, _, _, _, _, S, Ne, _, necessaire_distincte_de_la_suffisante(S, Ne)) :- S \=@= Ne.

% un seul groupe réunit les termes, une alternative par terme, et aucun autre groupe ne porte un terme. Un terme est un mot, ou la liste des
% formes du libellé admises (singulier ou pluriel : la lemmatisation n'est pas l'objet du test)
formes(T, Fs) :- ( is_list(T) -> Fs = T ; Fs = [T] ).
alternative_du_terme(Type, Alts, T) :- formes(T, Fs), member(W, Fs), unite(Type, W, U), memberchk(U, Alts), !.
groupe_du_terme(Type, E, T) :- member(un_de(Alts), E), alternative_du_terme(Type, Alts, T), !.
union_de(Type, Mots, def(_, E, _, _, _)) :-
    select(un_de(Alts), E, Autres), length(Mots, K), length(Alts, K),
    maplist(alternative_du_terme(Type, Alts), Mots), !,
    \+ ( member(T, Mots), groupe_du_terme(Type, Autres, T) ).

juger_sans_option(Cas, V) :-
    ecarts_avec_main(Cas, V, Es),
    (   Es == [] -> true
    ;   format(user_error, "~nsans l'option, écart avec main : ~q~n    ~q~n", [Cas, Es]), fail
    ).

% le témoin, avec l'option : la règle agit sur ce cas (sinon « inchangé sans l'option » serait vide)
raison_attendue(mele, portee_coordination_ambigue).
raison_attendue(juxtapose, coordination_incomplete).
raison_attendue(non_analyse, coordination_non_analysee).

temoin_avec_option(cas(Type, L, Forme, Li, Mots), v(_, _, _, Ne0, St0, _), v(_, D, S, Ne, St, Rs)) :-
    Cas = cas(Type, L, Forme, Li, Mots),
    memberchk(Forme, [paire, liste]), !,
    hote(N),
    assertion(( D = def(_, E, _, _, _), forall(member(W, Mots), ( unite(Type, W, U), memberchk(un_de([U]), E) )) )),
    forall(member(W, Mots), ( suffit_seul(Type, L, N, W, S, R), ( R = non(_) -> true ; format(user_error, "témoin ~q : ~q suffit à ~q (~q)~n", [Cas, W, S, R]), fail ) )),
    assertion(memberchk(renforcee(coordination_de_classe), Rs)),                      % R5
    assertion(St == St0),                                                             % R5 : le statut est gardé
    assertion(Ne =@= Ne0).                                                            % R6 : la nécessaire est inchangée
temoin_avec_option(Cas, _, v(_, _, _, _, St, Rs)) :-
    Cas = cas(_, _, Forme, _, _),
    raison_attendue(Forme, Nom),
    ( St == partielle, member(R, Rs), functor(R, Nom, _) -> true ; format(user_error, "témoin ~q : ~q ~q, attendu partielle ~q~n", [Cas, St, Rs, Nom]), fail ).

% --- Activer puis rétablir l'état trouvé (jamais « forcer à désactivé » : cela masquerait un défaut par défaut) -------

:- meta_predicate avec_option(0).
avec_option(But) :-
    current_prolog_flag(oedipamaas_coordination_classes, F0),
    findall(renforcement:regle_de_renforcement(coordination_de_classe, P, V),
            clause(renforcement:regle_de_renforcement(coordination_de_classe, P, V), true), Entrees),
    setup_call_cleanup(
        ( coordination_classes:activer_coordination_classes, abolish_all_tables ),
        once(But),
        ( set_prolog_flag(oedipamaas_coordination_classes, F0),
          retractall(renforcement:regle_de_renforcement(coordination_de_classe, _, _)),
          forall(member(E, Entrees), assertz(E)),
          abolish_all_tables )).

% --- Les cas écrits ----------------------------------------------------------------------------------------------------

mots(genre, en, [landscape, seascape, portrait]).
mots(genre, fr, [paysage, marine, portrait]).
mots(classe, en, [horse, lion, eagle]).
mots(classe, fr, [cheval, aigle, ours]).

cas_ecrit(cas(Type, L, Forme, Li, Mots)) :-
    member(Type, [genre, classe]), member(L, [en, fr]),
    member(Forme-Li, [paire-et, paire-esperluette, liste-et, mele-et, juxtapose-et, non_analyse-et]),
    mots(Type, L, Tous), ( Forme == paire -> Tous = [X, Y|_], Mots = [X, Y] ; Mots = Tous ).

% ================================================================================================================================
% 1. L'état par défaut (aucun groupe avant celui-ci n'active rien)
% ================================================================================================================================

:- begin_tests(chaine_ci_option_defaut, [condition(chaine_voulue)]).

test(le_drapeau_est_faux_au_chargement) :-
    assertion(current_prolog_flag(oedipamaas_coordination_classes, false)).
test(le_registre_n_a_pas_l_entree) :-
    assertion(\+ renforcement:regle_de_renforcement(coordination_de_classe, _, _)).
test(la_note_est_refusee, [error(renforcement(regle_hors_registre(coordination_de_classe)), _)]) :-
    renforcement:controler_raisons([renforcee(coordination_de_classe)]).

:- end_tests(chaine_ci_option_defaut).

% ================================================================================================================================
% 2. Sans l'option : classes et genres en union, en direct (lectures synthétiques)
% ================================================================================================================================

:- begin_tests(chaine_ci_sans_option, [condition(chaine_voulue), setup(preparer)]).

test(union_comme_main, [forall(cas_ecrit(Cas))]) :-
    lire(Cas, V), juger_sans_option(Cas, V).

:- end_tests(chaine_ci_sans_option).

% ================================================================================================================================
% 3. Sans l'option : les libellés réels des extraits
% ================================================================================================================================

% reel(Notation, Langue, Termes) : lu sur le libellé d'Iconclass (« X and Y » / « X et Y »), chaque terme au singulier ou au pluriel.
% 43A3744 ajoute un contexte de cirque entre parenthèses, hors de la coordination
reel('25G4', en, [[plant, plants], [herb, herbs]]).
reel('25G4', fr, [[plante, plantes], [herbe, herbes]]).
reel('24D1', en, [[star, stars], [constellation, constellations]]).
reel('24D1', fr, [['étoile', 'étoiles'], [constellation, constellations]]).
reel('43A3744', en, [[lion, lions], [tiger, tigers]]).
reel('43A3744', fr, [[lion, lions], [tigre, tigres]]).
reel('44G', en, [[law], [jurisprudence]]).
reel('44G', fr, [[loi], [jurisprudence]]).

% ce que vaut un terme seul contre la suffisante, sous chacune de ses formes (la suffisante a sa propre lemmatisation)
terme_suffit(L, N, T, S) :- formes(T, Fs), member(W, Fs), suffit_seul(classe, L, N, W, S, R), R == oui, !.
terme_ne_suffit_pas(L, N, T, S) :- formes(T, Fs), forall(member(W, Fs), ( suffit_seul(classe, L, N, W, S, R), R = non(_) )).

a_un_coordinateur(N, L) :-
    libelles_lus:partie(N, L, 1, _, _, _, Phrases),
    member(phrase(Ms), Phrases), member(mot(_, F, _, _, _, _, _, _, _), Ms),
    downcase_atom(F, Fd), memberchk(Fd, [and, et, '&']), !.

compiler_la_ligne(N, L, Rs) :-
    ( requetes_iconclass:compiler(N, L, compilation(_, _, _, _, _, _, Rs, _)) -> true ; throw(error(compiler_echoue(N, L), _)) ).

lignes_coordonnees(Lignes) :-
    findall(T-N-L, ( member(L, [en, fr]), distinct(N, libelles_lus:partie(N, L, 1, _, _, _, _)),
                     definitions:type_libelle(N, T), memberchk(T, [classe, genre]), a_un_coordinateur(N, L) ), Lignes).

:- begin_tests(chaine_ci_libelles_reels, [condition(chaine_voulue), setup(preparer)]).

test(chaque_terme_suffit, [forall(reel(N, L, Mots))]) :-
    lire_la_ligne(N, L, T, D, S, _, _, Rs),
    assertion(T == classe),
    assertion(union_de(classe, Mots, D)),
    forall(member(Terme, Mots), assertion(terme_suffit(L, N, Terme, S))),
    traces_de_la_regle(Rs, Ts), assertion(Ts == []).

% témoin : ces lignes sont dans le domaine de la règle
test(avec_l_option_les_deux_termes_sont_exiges, [forall(reel(N, L, Mots))]) :-
    avec_option(lire_la_ligne(N, L, _, D, S, _, _, _)),
    D = def(_, E, _, _, _),
    forall(member(Terme, Mots),
           ( assertion(( formes(Terme, Fs), member(W, Fs), memberchk(un_de([[mot(W)]]), E) )),          % un groupe pour lui seul (R1)
             assertion(terme_ne_suffit_pas(L, N, Terme, S)) )).

% balayage de toutes les classes et de tous les genres des extraits à « and » / « et » / « & » : aucune trace de la règle
test(aucune_trace_de_la_regle_sur_les_extraits) :-
    lignes_coordonnees(Lignes), length(Lignes, K), assertion(K > 100),
    findall(N-L-Ts, ( member(_-N-L, Lignes), compiler_la_ligne(N, L, Rs), traces_de_la_regle(Rs, Ts), Ts \== [] ), Fuites),
    (   Fuites == [] -> true ; length(Fuites, NF), format(user_error, "~d ligne(s) portent la règle sans l'option : ~q~n", [NF, Fuites]), fail ).

:- end_tests(chaine_ci_libelles_reels).

% ================================================================================================================================
% 4. Sans l'option : les produits que la CI a construits (reconstruire_chaine.pl sans l'option)
% ================================================================================================================================

termes_du_fichier(Nom, Terme, Ts) :-
    base(Base), directory_file_path(Base, Nom, F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_les_termes(S, Terme, Ts), close(S)).
lire_les_termes(S, Modele, Ts) :-
    read_term(S, T, []),
    (   T == end_of_file -> Ts = []
    ;   subsumes_term(Modele, T) -> Ts = [T|R], lire_les_termes(S, Modele, R)
    ;   lire_les_termes(S, Modele, Ts)
    ).

:- begin_tests(chaine_ci_produits_sans_option, [condition(chaine_voulue)]).

test(requetes_index_sans_trace_de_la_regle) :-
    termes_du_fichier('requetes_index.pl', requete_compilee(_, _, _, _, _, _, _, _), Ts),
    length(Ts, K), assertion(K > 1000),
    findall(N-L-Tr, ( member(requete_compilee(N, L, _, _, _, _, Rs, _), Ts), traces_de_la_regle(Rs, Tr), Tr \== [] ), Fuites),
    (   Fuites == [] -> true ; length(Fuites, NF), format(user_error, "requetes_index : ~d ligne(s) portent la règle : ~q~n", [NF, Fuites]), fail ).

test(definitions_index_en_union, [forall(reel(N, L, Mots))]) :-
    termes_du_fichier('definitions_index.pl', definition(N, L, _), Ts),
    assertion(Ts = [_]),
    Ts = [definition(_, _, D)],
    assertion(union_de(classe, Mots, D)).

test(aucune_empreinte_ne_declare_l_option, [forall(member(P, [definitions_index, requetes_index]))]) :-
    atom_concat(P, '.code.empreinte', F),
    termes_du_fichier(F, code_produit(_, _, _, _, _, _, _), [code_produit(_, P, _, _, _, _, Params)]),
    assertion(\+ memberchk(coordination_classes, Params)).

:- end_tests(chaine_ci_produits_sans_option).

% ================================================================================================================================
% 5. La commande publique sur la base de la CI
% ================================================================================================================================

racine(R) :- source_file(racine(_), F), file_directory_name(F, D1), file_directory_name(D1, D2), file_directory_name(D2, R).

commande(Options, Code, Sortie, Erreurs) :-
    base(Base), racine(R), directory_file_path(R, 'oedipamaas/socle/commande.pl', Prog),
    tmp_file(option_err, FE),
    setup_call_cleanup(
        open(FE, write, E, [encoding(utf8)]),
        ( process_create(path(swipl), [Prog, '--base', Base, '--texte', 'A lion and a tiger.', '--langue', en|Options],
                         [stdout(pipe(O)), stderr(stream(E)), process(Pid), environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8'])]),
          set_stream(O, encoding(utf8)), read_string(O, _, Sortie), close(O), process_wait(Pid, exit(Code)) ),
        close(E)),
    read_file_to_string(FE, Erreurs, [encoding(utf8)]),
    delete_file(FE).

:- begin_tests(chaine_ci_commande_option, [condition(chaine_voulue)]).

% main accepte la base qu'il a construite : sans l'option, la commande ne doit pas la refuser
test(sans_option_la_base_de_la_ci_est_acceptee) :-
    assertion(\+ getenv('OEDIPAMAAS_INDEX_PERIME', _)),
    commande([], Code, Sortie, Erreurs),
    ( Code == 0 -> true ; format(user_error, "commande sans option : code ~w~n~s~n", [Code, Erreurs]) ),
    assertion(Code == 0),
    assertion(\+ sub_string(Sortie, _, _, _, "index_perime")),
    assertion(\+ sub_string(Sortie, _, _, _, "coordination_de_classe")).

% négatif : avec l'option, cette base (construite sans elle) est refusée
test(avec_option_la_base_de_la_ci_est_refusee) :-
    commande(['--coordination-classes'], Code, _, Erreurs),
    assertion(Code == 2),
    assertion(sub_string(Erreurs, _, _, _, "index_perime")).

:- end_tests(chaine_ci_commande_option).

% ================================================================================================================================
% 6. Avec l'option (témoin de non-vacuité), puis retour ; générateur
% ================================================================================================================================

graine(G) :- ( getenv('OEDIPAMAAS_GRAINE_COORD', A), atom_number(A, G) -> true ; G = 28122601 ).
taille(K) :- ( getenv('OEDIPAMAAS_N_OPTION', A), atom_number(A, K) -> true ; K = 80 ).

% les formes mêlées, juxtaposées et non analysées gardent le lien « et »
forme_et_lien(F, Li) :-
    random_member(F, [paire, paire, liste, liste, mele, juxtapose, non_analyse]),
    ( memberchk(F, [paire, liste]) -> random_member(Li, [et, esperluette]) ; Li = et ).

tirer(cas(Type, L, Forme, Li, Mots)) :-
    random_member(Type, [genre, classe]), random_member(L, [en, fr]),
    forme_et_lien(Forme, Li),
    vocabulaire(Type, L, V), random_permutation(V, P),
    ( Forme == paire -> K = 2 ; K = 3 ), length(Mots, K), append(Mots, _, P).

tirage(Cas) :-
    graine(G), taille(K), set_random(seed(G)),
    format(user_error, "test_option_coordination_chaine_ci : graine ~d, ~d cas (OEDIPAMAAS_GRAINE_COORD, OEDIPAMAAS_N_OPTION)~n", [G, K]),
    length(Cas, K), maplist(tirer, Cas).

sans_avec_sans(Cas) :-
    lire(Cas, V0), juger_sans_option(Cas, V0),
    avec_option(lire(Cas, V1)),
    temoin_avec_option(Cas, V0, V1),
    lire(Cas, V2),
    (   V2 =@= V0 -> true ; format(user_error, "~q : après l'option, ~q au lieu de ~q~n", [Cas, V2, V0]), fail ).

:- begin_tests(chaine_ci_sans_avec_sans, [condition(chaine_voulue), setup(preparer)]).

test(cas_ecrits, [forall(cas_ecrit(Cas))]) :- sans_avec_sans(Cas).

test(generateur) :-
    tirage(Cas),
    exclude(sans_avec_sans, Cas, Rates),
    length(Rates, K), ( Rates == [] -> true ; format(user_error, "~d cas en échec, le premier : ~q~n", [K, Rates]) ),
    assertion(Rates == []).

:- end_tests(chaine_ci_sans_avec_sans).
