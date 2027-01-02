/*  L'ordre « lot 3, coordination, FCR, R3 », les comptes de FCR et la robustesse de D5 (sans base ni UDPipe).

    SPÉCIFICATION.
      docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 13.1 : FCR juge la suffisante FINALE ; une ligne compilee qui a un reste devient
        partielle, une ligne partielle reçoit la raison à la fin, les autres ne changent pas.
      docs/preuves/COORDINATION_DE_CLASSE.md, § 1 : sous l'option, la suffisante renforcée porte la note renforcee(coordination_de_classe), qui
        ne change pas le statut ; les raisons de la coordination (R3, incomplétude) rendent la ligne partielle.
      Revue ciblée de la PR 142 (31/12), points (3) et (5), et contrat de la tâche :
        S1  sous l'option, les étapes d'ensemble s'appliquent dans l'ordre lot 3, coordination, FCR, puis R3, dans
            outils/requetes/compiler_tout.pl (main/0) et dans requetes_iconclass:compiler_avec_voisins/3 : FCR juge la suffisante rendue
            par la coordination ;
        S2  le compte « FCR : N lignes compilee passent à partielle … dont K renforcées avant » de compiler_tout.pl se fait entre la liste
            juste avant FCR (après la coordination) et la liste après FCR ;
        S3  SPEC_COMPLEMENT_NON_REPRESENTE.md (/home/user/donnees/etudes/fidelite_complements_3012/), v0.7 puis v0.7.1 (31/12, SHA-256 de la
            version lue : 875f265d74d095ef698c400d741806ab31bab4c17974fbe59dee4de24dd30976) : D5, quand requetes_iconclass:compiler/3 ne peut
            pas rendre la requête pendant fidelite:corriger_statut_de_definition/7. Une exception que renforcement:relancer_si_hors_registre/1
            relance est relancée. Toute autre exception E (hors S5), ou un échec, est un examen impossible : une définition compilee devient
            partielle avec la raison detecteur_en_erreur(fcr, E) (échec : detecteur_en_echec(fcr)), ses notes recuperee(_) retirées ; une
            définition partielle reçoit la raison à la fin ; Examen = requete_en_erreur(E) (échec : requete_en_echec). Rien ne gagne
            compilee. Cas distinct : compiler/3 réussit sans rendre la requête compilee, rien n'est ajouté (requete_non_compilee).
        S4  v0.7.1, B1 : les raisons écrites dans definitions_index.pl et requetes_index.pl le sont après copy_term et
            numbervars(…, 0, _, [singletons(true)]), aux deux sites d'écriture, jamais dans fidelite.pl. Une ligne sans variable ne change
            pas d'un octet ; deux constructions identiques écrivent les mêmes octets.
        S5  v0.7.1, Q3 : error(resource_error(_), _) est toujours relancée par D5.
        S6  v0.7.1, Q3 : sans --coordination-classes, au moins un examen impossible fait arrêter compiler_definitions.pl en erreur, lignes
            imprimées, SANS écrire definitions_index.pl. Avec l'option, ils sont comptés, imprimés, et l'index est écrit.
    Les attendus viennent de cette spécification, jamais des sorties du code testé. Le code n'est lu que pour ses noms, ses signatures et le
    format des lignes qu'il écrit.

    MÉTHODE. Les programmes et les prédicats réels sont EXÉCUTÉS ; seules leurs ENTRÉES, qui demandent une base, sont remplacées
    (library(prolog_wrap)) : la compilation d'une ligne (compiler/3, compiler_sans_coordination/4), les étapes qui lisent la base (C8-C9, C14,
    lot 2), le lot 3 (il pose une marque, pour qu'on voie son rang), et FCR (doublure : sa décision est donnée par la notation, et sa raison
    PORTE LA SUFFISANTE QU'IL A REÇUE : complement_non_represente([vu(F)])). L'application de la coordination, le contrôle R3, les comptes et
    l'écriture des index sont ceux du code testé. Pourquoi une doublure de FCR : S1 porte sur ce que FCR REÇOIT ; avec le vrai FCR, la
    coordination n'ôtant aucun atome, le statut d'une ligne serait le même dans les deux ordres et le défaut resterait invisible.
    compiler_tout.pl et compiler_definitions.pl sont lancés dans un processus à part, sur une base factice écrite dans un dossier temporaire.

    Les notations factices disent leur profil : z.S.C.F.K (lignes de requête) : S = c (compilee), p (partielle), n (non_prise_en_charge) ;
    C = a (pas de coordination), r (renforce), q (rend partielle, suffisante inchangée), b (renforce et rend partielle) ; F = f (FCR trouve un
    reste), g (aucun reste), h (FCR pose une note hors registre, pour le contrôle R3), v (le détecteur de FCR est en erreur, et l'erreur porte
    des variables libres) ; K : un numéro. d.S.M.K (définitions) : S = c, p, n ; M = garde, reste, partielle (requête partielle), erreur
    (compiler/3 lève une exception ordinaire), echec (compiler/3 échoue), terme (compiler/3 lève le terme donné par ocf_terme/2), hors_registre (compiler/3 lève l'exception que R3 bis relance).

    GÉNÉRATEURS. Graine fixée 20261231 et graine variable OEDIPAMAAS_GRAINE (défaut : l'horloge), écrite sur la sortie d'erreur.  */
:- encoding(utf8).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/fidelite', []).
:- use_module('../../oedipamaas/socle/renforcement', []).
:- use_module('../../oedipamaas/socle/coordination_classes', []).
:- use_module('../../oedipamaas/socle/empreinte_code', []).
:- use_module('../../oedipamaas/socle/definitions', []).
:- use_module('../../oedipamaas/socle/compilation', []).
:- use_module('../../oedipamaas/socle/arbre', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(aggregate)).
:- use_module(library(pcre)).
:- use_module(library(prolog_wrap)).

:- dynamic ocf_dossier/1, ocf_liste_r3/1, ocf_terme/2.
:- prolog_load_context(directory, D), asserta(ocf_dossier(D)).

% ================================================================================================================================
% Les profils et les attendus (d'après la spécification seule)
% ================================================================================================================================

% la suffisante de l'union et la suffisante renforcée (conjonction de tous les termes : COORDINATION_DE_CLASSE, § 1)
f_union(ou([type(v(x), rose), type(v(y), lily)])).
f_renforcee(et([type(v(x), rose), type(v(y), lily)])).

profil(N, S, C, F) :- atomic_list_concat([z, S, C, F, _], '.', N).
profil_def(N, S, M) :- atomic_list_concat([d, S, M, _], '.', N).

statut_de(c, compilee).
statut_de(p, partielle).
statut_de(n, non_prise_en_charge).

raisons_initiales(c, []).
raisons_initiales(p, [adjectif_perdu(vieux)]).
raisons_initiales(n, [pas_de_lecture]).

coordination_de(a, aucune).
coordination_de(r, appliquer(renforcee(F), [])) :- f_renforcee(F).
coordination_de(q, appliquer(inchangee, [portee_coordination_ambigue])).
coordination_de(b, appliquer(renforcee(F), [coordination_incomplete])) :- f_renforcee(F).

% la ligne sur l'union, telle que la compilation la rend avant les étapes d'ensemble
ligne_union(N, L, compilation(N, L, classe, Q, Q, St, Rs, classe-union)) :-
    profil(N, S, _, _), statut_de(S, St), raisons_initiales(S, Rs),
    ( S == n -> Q = aucune ; f_union(F), Q = requete(N, F) ).

% la coordination effective d'une ligne : elle ne touche que les lignes compilee et partielle (§ 1, A6)
coordination_effective(Option, N, C) :-
    profil(N, S, C0, _), ( Option == avec, S \== n -> C = C0 ; C = a ).

% statut juste avant FCR (après la coordination) : toute raison de la coordination rend la ligne partielle
statut_avant_fcr(Option, N, St) :-
    profil(N, S, _, _), coordination_effective(Option, N, C),
    ( S == c, memberchk(C, [q, b]) -> St = partielle ; statut_de(S, St) ).
ligne_renforcee(Option, N) :- coordination_effective(Option, N, C), memberchk(C, [r, b]).

% la ligne finale attendue : Suffisante, Statut, Raisons, dans l'ordre lot 3, coordination, FCR
attendu(Option, N, Suff, St, Rs) :-
    profil(N, S, _, F), coordination_effective(Option, N, C),
    raisons_initiales(S, R0),
    (   S == n
    ->  Suff = aucune, St = non_prise_en_charge, Rs = R0
    ;   ( ligne_renforcee(Option, N) -> f_renforcee(Fo), Note = [renforcee(coordination_de_classe)] ; f_union(Fo), Note = [] ),
        Suff = requete(N, Fo),
        ( C == a -> Ra = [] ; coordination_de(C, appliquer(_, Ra)) ),
        statut_avant_fcr(Option, N, St0),
        (   F == f -> Fcr = [complement_non_represente([vu(Fo)])], St = partielle ; Fcr = [], St = St0 ),
        append([R0, [marque_lot3], Note, Ra, Fcr], Rs)
    ).

% S2 : les comptes de FCR, entre la liste juste avant FCR et la liste après FCR
comptes_attendus(Option, Ns, comptes(NP, NR, NA, NDeja)) :-
    aggregate_all(count, ( member(N, Ns), statut_avant_fcr(Option, N, compilee), profil(N, _, _, f) ), NP),
    aggregate_all(count, ( member(N, Ns), statut_avant_fcr(Option, N, compilee), profil(N, _, _, f), ligne_renforcee(Option, N) ), NR),
    aggregate_all(count, ( member(N, Ns), statut_avant_fcr(Option, N, partielle) ), NDeja),
    aggregate_all(count, ( member(N, Ns), statut_avant_fcr(Option, N, partielle), profil(N, _, _, f) ), NA).

% ================================================================================================================================
% Les doublures (les entrées qui demandent une base)
% ================================================================================================================================

doublure(Tete, Corps) :- wrap_predicate(Tete, ocf, _Enveloppe, Corps).

% la compilation d'une ligne par compiler/3 : sur l'union, puis (sous l'option) la coordination appliquée. Seules comptent ici les
% marques que version_union/3 lit (la note ou une raison de la coordination) ; la ligne finale est refaite par le code testé
doublure_compiler(N, L, C) :-
    (   ocf_terme(N, E)
    ->  throw(E)
    ;   profil(N, S, Co, _)
    ->  ligne_union(N, L, compilation(N, L, T, Q, Ne, St, Rs0, Fa)),
        (   coordination_classes:coordination_classes_active, S \== n, Co \== a
        ->  coordination_de(Co, appliquer(Su, Ra)),
            ( Su == inchangee -> Note = [] ; Note = [renforcee(coordination_de_classe)] ),
            append([Rs0, Note, Ra], Rs)
        ;   Rs = Rs0
        ),
        C = compilation(N, L, T, Q, Ne, St, Rs, Fa)
    ;   profil_def(N, _, M)
    ->  requete_de_definition(M, N, L, C)
    ;   existence_error(profil, N)
    ).

requete_de_definition(terme, N, _, _) :- !, ocf_terme(N, E), throw(E).
requete_de_definition(echec, _, _, _) :- !, fail.
requete_de_definition(erreur, _, _, _) :- !, throw(error(type_error(integer, a), context(essai/0, erreur_ordinaire))).
requete_de_definition(hors_registre, _, _, _) :- !, throw(error(renforcement(regle_hors_registre(r_essai)), _)).
requete_de_definition(M, N, L, compilation(N, L, classe, requete(N, F), requete(N, F), St, Rs, classe-union)) :-
    f_union(F), ( M == partielle -> St = partielle, Rs = [x] ; St = compilee, Rs = [] ).

doublure_sans_coordination(N, L, C, K) :-
    ligne_union(N, L, C), profil(N, S, Co, _),
    ( coordination_classes:coordination_classes_active, S \== n -> coordination_de(Co, K) ; K = aucune ).

doublure_lot3(Cs0, Cs) :- maplist(marquer_lot3, Cs0, Cs).
marquer_lot3(compilation(N, L, T, S, Ne, St, Rs0, Fa), compilation(N, L, T, S, Ne, St, Rs, Fa)) :-
    ( memberchk(St, [compilee, partielle]) -> append(Rs0, [marque_lot3], Rs) ; Rs = Rs0 ).

% FCR (§ 13.1) : une compilee avec un reste devient partielle, une partielle reçoit la raison à la fin, les autres ne changent pas
doublure_fcr(Cs0, Cs) :- maplist(fcr_ligne, Cs0, Cs).
fcr_ligne(compilation(N, L, T, S, Ne, St0, Rs0, Fa), compilation(N, L, T, S, Ne, St, Rs, Fa)) :-
    (   memberchk(St0, [compilee, partielle]), S = requete(_, F), a_un_reste(N)
    ->  St = partielle, append(Rs0, [complement_non_represente([vu(F)])], Rs)
    ;   profil(N, _, _, v), memberchk(St0, [compilee, partielle]), S = requete(_, _)
    ->  St = partielle, append(Rs0, [detecteur_en_erreur(fcr, error(erreur_de_detecteur, context(_, _)))], Rs)
    ;   profil(N, _, _, h)                      % négatif de « puis R3 » : FCR pose une note dont la règle n'est pas au registre
    ->  St = St0, append(Rs0, [renforcee(r_posee_par_fcr)], Rs)
    ;   St = St0, Rs = Rs0
    ).
a_un_reste(N) :- profil(N, _, _, f), !.
a_un_reste(N) :- profil_def(N, _, reste).

% les prédicats doublés et ce qu'ils font à la place ; le dernier (le contrôle R3) appelle le vrai contrôle après avoir noté la liste reçue.
% Les appels à wrap_predicate/4 sont écrits un à un : la tête doit y être lisible à la compilation (les prédicats sans argument).
installer_les_doublures :-
    wrap_predicate(oedipamaas:charger_base(_), ocf, _, true),
    wrap_predicate(requetes_iconclass:controler_morphologie, ocf, _, true),
    wrap_predicate(requetes_iconclass:compiler(N1, L1, C1), ocf, _, user:doublure_compiler(N1, L1, C1)),
    wrap_predicate(requetes_iconclass:compiler_sans_coordination(N2, L2, C2, K2), ocf, _, user:doublure_sans_coordination(N2, L2, C2, K2)),
    wrap_predicate(arbre:parent(_, _), ocf, _, fail),
    wrap_predicate(fidelite:corriger_voisinage(A0, A), ocf, _, A = A0),
    wrap_predicate(fidelite:corriger_voisinage(B0, _, B), ocf, _, B = B0),
    wrap_predicate(fidelite:registre_absent_declare, ocf, _, true),
    wrap_predicate(fidelite:corriger_lot2(C0, C), ocf, _, C = C0),
    wrap_predicate(fidelite:corriger_lot3(D0, D), ocf, _, user:doublure_lot3(D0, D)),
    wrap_predicate(fidelite:corriger_complements(E0, E), ocf, _, user:doublure_fcr(E0, E)),
    wrap_predicate(fidelite:atomes_sans_position(_, SP), ocf, _, SP = []),
    wrap_predicate(fidelite:atomes_sans_preposition(_, SQ), ocf, _, SQ = []),
    wrap_predicate(empreinte_code:controler_coordination_du_produit(_, _), ocf, _, true),
    wrap_predicate(empreinte_code:ecrire_empreinte_du_programme(_, _, _, _), ocf, _, true),
    wrap_predicate(definitions:type_libelle(_, T), ocf, _, T = classe),
    wrap_predicate(definitions:definition(Nd, _, Def), ocf, _, Def = def_essai(Nd)),
    wrap_predicate(compilation:statut(Ns, _, _, Sts, Rss), ocf, _, user:doublure_statut(Ns, Sts, Rss)),
    wrap_predicate(compilation:mots_de_definition(_, Ws), ocf, _, Ws = []),
    wrap_predicate(renforcement:controler_compilations(Liste), ocf, Vrai, ( user:noter_liste_r3(Liste), Vrai )).
retirer_les_doublures :-
    forall(member(P, [ oedipamaas:charger_base/1, requetes_iconclass:controler_morphologie/0, requetes_iconclass:compiler/3,
                       requetes_iconclass:compiler_sans_coordination/4, arbre:parent/2, fidelite:corriger_voisinage/2,
                       fidelite:corriger_voisinage/3, fidelite:registre_absent_declare/0, fidelite:corriger_lot2/2,
                       fidelite:corriger_lot3/2, fidelite:corriger_complements/2, fidelite:atomes_sans_position/2,
                       fidelite:atomes_sans_preposition/2, empreinte_code:controler_coordination_du_produit/2,
                       empreinte_code:ecrire_empreinte_du_programme/4, definitions:type_libelle/2, definitions:definition/3,
                       compilation:statut/5, compilation:mots_de_definition/2, renforcement:controler_compilations/1 ]),
           ignore(unwrap_predicate(P, ocf))).

doublure_statut(N, St, Rs) :- profil_def(N, S, _), statut_de(S, St), raisons_initiales(S, Rs).

noter_liste_r3(Cs) :-
    assertz(ocf_liste_r3(Cs)),
    (   current_prolog_flag(ocf_fichier_r3, F)
    ->  setup_call_cleanup(open(F, write, O, [encoding(utf8)]), ( write_canonical(O, Cs), format(O, ".~n", []) ), close(O))
    ;   true
    ).

% ================================================================================================================================
% Les programmes réels, lancés à part sur une base factice
% ================================================================================================================================

racine(R) :- ocf_dossier(D), atom_concat(D, '/../..', R0), absolute_file_name(R0, R).

avec_dossier(D, But) :-
    tmp_file(ocf, D), make_directory(D),
    setup_call_cleanup(true, once(But), delete_directory_and_contents(D)).

ecrire_fichier(D, Nom, Termes) :-
    directory_file_path(D, Nom, F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
        ( format(S, ":- encoding(utf8).~n", []),
          % write_canonical, et non portray_clause : un terme '$VAR'(_) donné à lever doit arriver tel quel
          forall(member(T, Termes), ( write_canonical(S, T), format(S, ".~n", []) )) ),
        close(S)).

lire_termes(F, Ts) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_flux(S, Ts), close(S)).
lire_flux(S, Ts) :-
    read_term(S, T, []),
    (   T == end_of_file -> Ts = [] ; T = (:- _) -> lire_flux(S, Ts) ; Ts = [T|R], lire_flux(S, R) ).

% fausse_base(+D, +Lignes) : Lignes = liste de N-L
fausse_base(D, Lignes) :-
    findall(partie(N, L, 1, propre, essai, [], []), member(N-L, Lignes), Ps),
    ecrire_fichier(D, 'libelles_lus.pl', [(:- module(libelles_lus, [partie/7]))|Ps]),
    ecrire_fichier(D, 'ressources.pl', []), ecrire_fichier(D, 'definitions_index.pl', []),
    directory_file_path(D, 'ressources.pl', R), qcompile(R).

% lancer(+D, +Programme, +Args, -Code, -Erreur) : le programme de outils/, précédé des doublures de ce fichier
lancer(D, Rel, Args, Code, Err) :- lancer(D, Rel, Args, [], Code, Err).
lancer(D, Rel, Args, Termes, Code, Err) :-
    findall((:- assertz(ocf_terme(N, E))), member(N-E, Termes), Faits),
    racine(Racine), directory_file_path(Racine, Rel, Prog),
    ocf_dossier(Dt), directory_file_path(Dt, 'test_ordre_coordination_fcr.pl', Ici),
    directory_file_path(D, 'r3.pl', R3),
    ecrire_fichier(D, 'doublures.pl',
                   [ (:- create_prolog_flag(ocf_fichier_r3, R3, [type(atom)])), (:- ensure_loaded(Ici)), (:- installer_les_doublures)
                   | Faits ]),
    directory_file_path(D, 'doublures.pl', Doublures),
    directory_file_path(D, 'erreur.txt', FErr),
    setup_call_cleanup(
        open(FErr, write, SE, [encoding(utf8)]),
        ( process_create(path(swipl), [Doublures, Prog, '--'|Args],
                         [stdin(null), stdout(null), stderr(stream(SE)), process(P), environment(['LANG'='C.UTF-8'])]),
          process_wait(P, Statut, []) ),
        close(SE)),
    ( Statut = exit(Code) -> true ; Code = Statut ),
    read_file_to_string(FErr, Err, [encoding(utf8)]).

% compiler_tout(+Option, +Lignes, -Resultat) : Lignes = liste de N-L ; Resultat = r(Code, Erreur, LignesEcrites, ListeR3)
compiler_tout(Option, Lignes, r(Code, Err, Ecrites, R3)) :-
    avec_dossier(D, (
        fausse_base(D, Lignes),
        ( Option == avec -> Opts = ['--sans-registre', '--coordination-classes'] ; Opts = ['--sans-registre'] ),
        lancer(D, 'outils/requetes/compiler_tout.pl', [D|Opts], Code, Err),
        directory_file_path(D, 'requetes_index.pl', Index),
        ( exists_file(Index) -> lire_termes(Index, Ecrites) ; Ecrites = absent ),
        directory_file_path(D, 'r3.pl', F3),
        ( exists_file(F3) -> lire_termes(F3, [R3]) ; R3 = absent ) )).

% compiler_definitions(+Option, +Lignes, +Termes, -r(Code, Erreur, Index, Statuts)) : compiler_definitions.pl sur la base factice, sans
% ou avec --coordination-classes. Avant le lancement, definitions_index.pl n'existe pas. Index : absent, ou le texte écrit
compiler_definitions(Option, Lignes, Termes, r(Code, Err, Texte, Statuts)) :-
    avec_dossier(D, (
        fausse_base(D, Lignes),
        directory_file_path(D, 'definitions_index.pl', Index), delete_file(Index),
        ( Option == avec -> Args = [D, '--coordination-classes'] ; Args = [D] ),
        lancer(D, 'outils/definitions/compiler_definitions.pl', Args, Termes, Code, Err),
        (   exists_file(Index)
        ->  read_file_to_string(Index, Texte, [encoding(utf8)]), lire_termes(Index, Ts),
            findall(N-L-St-Rs, member(statut(N, L, St, Rs), Ts), Statuts)
        ;   Texte = absent, Statuts = []
        ) )).

% compiler_tout_texte(+Lignes, +Termes, -Texte) : requetes_index.pl écrit sans l'option
compiler_tout_texte(Lignes, Termes, Texte) :-
    avec_dossier(D, (
        fausse_base(D, Lignes),
        lancer(D, 'outils/requetes/compiler_tout.pl', [D, '--sans-registre'], Termes, Code, Err),
        exiger_code(Code, Err),
        directory_file_path(D, 'requetes_index.pl', Index),
        read_file_to_string(Index, Texte, [encoding(utf8)]) )).

% la ligne attendue d'après la spécification : les raisons après copy_term et numbervars(singletons), écrites en ~q
raisons_a_ecrire(Rs0, Rs) :- copy_term(Rs0, Rs), numbervars(Rs, 0, _, [singletons(true)]).
ligne_de_statut(N, L, St, Rs0, Ligne) :-
    raisons_a_ecrire(Rs0, Rs), format(string(Ligne), "statut(~q, ~q, ~q, ~q).", [N, L, St, Rs]).
ligne_de_requete(N, L, T, S, St, Rs0, Fa, Ligne) :-
    raisons_a_ecrire(Rs0, Rs), format(string(Ligne), "requete_compilee(~q, ~q, ~q, ~q, ~q, ~q, ~q, ~q).", [N, L, T, S, S, St, Rs, Fa]).

% les lignes attendues qui manquent au texte (chaque ligne attendue avec ce qui a été écrit pour sa notation)
lignes_absentes(Texte, Attendues, Absentes) :-
    split_string(Texte, "\n", "", Ecrites),
    findall(attendue(N, A)-ecrite(Es),
            ( member(N-A, Attendues), \+ memberchk(A, Ecrites),
              format(string(Marque), "(~q, ", [N]),
              findall(E, ( member(E, Ecrites), sub_string(E, _, _, _, Marque), \+ sub_string(E, 0, _, _, "definition(") ), Es) ),
            Absentes).

exiger_succes(r(Code, Err, Ecrites, _)) :- exiger_code(Code, Err), assertion(Ecrites \== absent).
exiger_code(Code, Err) :- ( Code == 0 -> true ; format(user_error, "~s~n", [Err]) ), assertion(Code == 0).

% les écarts entre les lignes écrites et les attendus
ecarts(Option, Lignes, Ecrites, Ecarts) :-
    findall(N-L-attendu(Su, St, Rs)-obtenu(Obtenu),
            (   member(N-L, Lignes), attendu(Option, N, Su, St, Rs),
                findall(o(Su1, St1, Rs1), member(requete_compilee(N, L, _, Su1, _, St1, Rs1, _), Ecrites), Obtenu),
                Obtenu \== [o(Su, St, Rs)] ),
            Ecarts).

comptes_ecrits(Err, comptes(NP, NR, NA, NDeja), Part) :-
    re_matchsub("FCR : (?<np>\\d+) lignes compilee passent a partielle .*?; dont (?<nr>\\d+) renforcees avant \\(part renforcee : (?<part>[0-9.]+) %\\)",
                Err, M1, [capture_type(string)]),
    re_matchsub("FCR : (?<na>\\d+) lignes deja partielles \\(sur (?<nd>\\d+)\\)", Err, M2, [capture_type(string)]),
    number_string(NP, M1.np), number_string(NR, M1.nr), number_string(Part, M1.part),
    number_string(NA, M2.na), number_string(NDeja, M2.nd).

% S2 sur une liste de lignes : les quatre comptes et la part, tels que écrits, égalent les attendus
verifier_comptes(Option, Lignes) :-
    compiler_tout(Option, Lignes, R), exiger_succes(R), R = r(_, Err, _, _),
    pairs_keys(Lignes, Ns), comptes_attendus(Option, Ns, Attendus),
    comptes_ecrits(Err, Obtenus, Part),
    assertion(Obtenus == Attendus),
    Attendus = comptes(NP, NR, _, _),
    ( NP =:= 0 -> Voulue = 0.0 ; Voulue is 100.0 * NR / NP ),
    assertion(abs(Part - Voulue) < 0.051).

% --- les lignes et les graines ----------------------------------------------------------------------------------------

% tous les profils de requête : 3 statuts, 4 coordinations, 2 issues de FCR
tous_les_profils(Lignes) :-
    findall(N-en, ( member(S, [c, p, n]), member(C, [a, r, q, b]), member(F, [f, g]),
                    atomic_list_concat([z, S, C, F, '1'], '.', N) ), Lignes).
ligne(S, C, F, K, N-L) :- atomic_list_concat([z, S, C, F, K], '.', N), ( K mod 2 =:= 0 -> L = fr ; L = en ).

lignes_au_hasard(Graine, Lignes) :-
    set_random(seed(Graine)),
    random_between(8, 40, Nb),
    numlist(1, Nb, Ks),
    maplist([K, Lg]>>( random_member(S, [c, c, c, p, n]), random_member(C, [a, r, q, b]), random_member(F, [f, f, g]),
                       ligne(S, C, F, K, Lg) ), Ks, Lignes).

graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE', T), atom_number(T, G0), integer(G0) -> G = G0
    ;   get_time(Now), G is truncate(Now * 1000) mod 1000000000 ).

graines(Gs) :- graine_variable(G), Gs = [20261231, G].

% --- compiler_avec_voisins/3 en mémoire --------------------------------------------------------------------------------

poser(Lignes) :-
    coordination_classes:activer_coordination_classes,
    forall(member(N-L, Lignes), assertz(libelles_lus:partie(N, L, 1, propre, essai, [], []))),
    installer_les_doublures.
oter(Lignes) :-
    retirer_les_doublures,
    forall(member(N-L, Lignes), retractall(libelles_lus:partie(N, L, _, _, _, _, _))),
    retractall(ocf_liste_r3(_)),
    set_prolog_flag(oedipamaas_coordination_classes, false),
    retractall(renforcement:regle_de_renforcement(coordination_de_classe, _, _)).

avec_voisins(Lignes, Ecarts) :-
    setup_call_cleanup(poser(Lignes),
        findall(N-L-attendu(Su, St, Rs)-obtenu(Su1, St1, Rs1)-r3(Vu),
                (   member(N-L, Lignes), attendu(avec, N, Su, St, Rs),
                    retractall(ocf_liste_r3(_)),
                    requetes_iconclass:compiler_avec_voisins(N, L, C),
                    C = compilation(N, L, _, Su1, _, St1, Rs1, _),
                    findall(x, ( ocf_liste_r3(Cs), memberchk(C, Cs) ), Vu),
                    \+ ( Su1 == Su, St1 == St, Rs1 == Rs, Vu == [x] ) ),
                Ecarts),
        oter(Lignes)).

% ================================================================================================================================
% S1 : l'ordre
% ================================================================================================================================

:- begin_tests(ordre_compiler_tout).

% positif : une ligne que la coordination renforce et où FCR trouve un reste. FCR a reçu la suffisante renforcée ; les raisons sont dans
% l'ordre lot 3, coordination, FCR
test(fcr_juge_la_suffisante_renforcee) :-
    L = ['z.c.r.f.1'-en], compiler_tout(avec, L, R), exiger_succes(R), R = r(_, _, E, _),
    ecarts(avec, L, E, Ec), assertion(Ec == []).
% négatif : sans coordination sur la ligne, FCR reçoit l'union ; une ligne non prise en charge ne reçoit rien
test(sans_coordination_fcr_juge_l_union_et_rien_hors_champ) :-
    L = ['z.c.a.f.1'-en, 'z.n.r.f.2'-fr], compiler_tout(avec, L, R), exiger_succes(R), R = r(_, _, E, _),
    ecarts(avec, L, E, Ec), assertion(Ec == []).
% limite : la coordination rend la ligne partielle avant FCR (suffisante inchangée ou renforcée), et une ligne déjà partielle
test(coordination_partielle_puis_fcr_pour_information) :-
    L = ['z.c.q.f.1'-en, 'z.c.b.f.2'-fr, 'z.p.r.f.3'-en, 'z.p.b.f.4'-fr], compiler_tout(avec, L, R), exiger_succes(R),
    R = r(_, _, E, _), ecarts(avec, L, E, Ec), assertion(Ec == []).
test(table_complete_des_profils) :-
    tous_les_profils(L), compiler_tout(avec, L, R), exiger_succes(R), R = r(_, _, E, _),
    ecarts(avec, L, E, Ec), assertion(Ec == []).
% sans l'option : ni coordination ni note ; lot 3 puis FCR
test(sans_l_option_lot3_puis_fcr_sur_l_union) :-
    tous_les_profils(L), compiler_tout(sans, L, R), exiger_succes(R), R = r(_, _, E, _),
    ecarts(sans, L, E, Ec), assertion(Ec == []).
test(propriete_a_graines, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (ordre, compiler_tout) : ~w~n", [G]),
    lignes_au_hasard(G, L), compiler_tout(avec, L, R), exiger_succes(R), R = r(_, _, E, _),
    ecarts(avec, L, E, Ec), assertion(Ec == []).
% R3 après FCR : la liste contrôlée est la liste écrite
test(r3_controle_la_liste_ecrite) :-
    tous_les_profils(L), compiler_tout(avec, L, R), exiger_succes(R), R = r(_, _, E, R3),
    findall(N-Lg-St-Rs, member(requete_compilee(N, Lg, _, _, _, St, Rs, _), E), Ecrites),
    findall(N-Lg-St-Rs, member(compilation(N, Lg, _, _, _, St, Rs, _), R3), Controlees),
    assertion(Ecrites \== []), assertion(Controlees =@= Ecrites).
% R3 après FCR, négatif : ce que FCR a posé est contrôlé ; la commande s'arrête et n'écrit pas l'index
test(r3_refuse_une_note_posee_a_l_etape_fcr) :-
    compiler_tout(avec, ['z.c.r.g.1'-en, 'z.c.a.h.2'-en], r(Code, Err, Ecrites, _)),
    assertion(Code \== 0), assertion(sub_string(Err, _, _, _, "regle_hors_registre(r_posee_par_fcr)")),
    assertion(Ecrites == absent).

:- end_tests(ordre_compiler_tout).

:- begin_tests(ordre_compiler_avec_voisins).

test(fcr_juge_la_suffisante_renforcee) :-
    avec_voisins(['z.c.r.f.1'-en], Ec), assertion(Ec == []).
test(sans_coordination_fcr_juge_l_union_et_rien_hors_champ) :-
    avec_voisins(['z.c.a.f.1'-en, 'z.n.r.f.2'-fr], Ec), assertion(Ec == []).
test(coordination_partielle_puis_fcr_pour_information) :-
    avec_voisins(['z.c.q.f.1'-en, 'z.c.b.f.2'-fr, 'z.p.r.f.3'-en, 'z.p.b.f.4'-fr], Ec), assertion(Ec == []).
test(table_complete_des_profils) :-
    tous_les_profils(L), avec_voisins(L, Ec), assertion(Ec == []).
test(propriete_a_graines, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (ordre, compiler_avec_voisins) : ~w~n", [G]),
    lignes_au_hasard(G, L), avec_voisins(L, Ec), assertion(Ec == []).
test(r3_refuse_une_note_posee_a_l_etape_fcr,
     [setup(poser(['z.c.a.h.2'-en])), cleanup(oter(['z.c.a.h.2'-en])), error(renforcement(regle_hors_registre(r_posee_par_fcr)), _)]) :-
    requetes_iconclass:compiler_avec_voisins('z.c.a.h.2', en, _).

:- end_tests(ordre_compiler_avec_voisins).

% ================================================================================================================================
% S2 : les comptes de FCR de compiler_tout.pl
% ================================================================================================================================

:- begin_tests(comptes_fcr).

% positif (l'exemple de la revue) : A rendue partielle par la coordination seule, B renforcée puis rendue partielle par FCR
test(une_ligne_dont_une_renforcee) :-
    L = ['z.c.q.g.1'-en, 'z.c.r.f.3'-en], compiler_tout(avec, L, R), exiger_succes(R), R = r(_, Err, _, _),
    comptes_ecrits(Err, comptes(NP, NR, _, _), Part),
    assertion(NP-NR == 1-1), assertion(Part =:= 100.0).
% négatif : ce que la coordination seule retire n'est pas compté au compte de FCR
test(un_retrait_de_la_coordination_seule_n_est_pas_compte) :-
    L = ['z.c.q.g.1'-en, 'z.c.b.g.2'-fr, 'z.c.a.g.3'-en], compiler_tout(avec, L, R), exiger_succes(R), R = r(_, Err, _, _),
    comptes_ecrits(Err, comptes(NP, NR, _, _), Part),
    assertion(NP-NR == 0-0), assertion(Part =:= 0.0).
% limite : une ligne que la coordination rend partielle est « déjà partielle » pour FCR, qui lui ajoute la raison pour information
test(partielle_par_la_coordination_est_deja_partielle) :-
    L = ['z.c.q.f.1'-en, 'z.c.b.f.2'-fr], compiler_tout(avec, L, R), exiger_succes(R), R = r(_, Err, _, _),
    comptes_ecrits(Err, C, _), assertion(C == comptes(0, 0, 2, 2)).
% témoin : sans l'option, la liste avant FCR est celle du lot 3 ; rien n'est renforcé
test(sans_l_option) :-
    L = ['z.c.q.g.1'-en, 'z.c.r.f.3'-en], compiler_tout(sans, L, R), exiger_succes(R), R = r(_, Err, _, _),
    comptes_ecrits(Err, C, Part), assertion(C == comptes(1, 0, 0, 0)), assertion(Part =:= 0.0).
test(table_complete_des_profils) :-
    tous_les_profils(L), verifier_comptes(avec, L).
test(propriete_a_graines, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (comptes FCR) : ~w~n", [G]),
    lignes_au_hasard(G, L), verifier_comptes(avec, L).

:- end_tests(comptes_fcr).

% ================================================================================================================================
% S3 : D5, une requête que compiler/3 ne peut pas rendre (v0.7)
% ================================================================================================================================

% compiler/3 lève E (Issue = leve(E)) ou échoue (Issue = echoue), quelle que soit la ligne
avec_issue(Issue, But) :-
    setup_call_cleanup(
        ( nb_setval(ocf_issue, Issue),
          wrap_predicate(requetes_iconclass:compiler(_, _, _), ocf_exc, _, ( nb_getval(ocf_issue, leve(X)) -> throw(X) ; fail )) ),
        once(But),
        unwrap_predicate(requetes_iconclass:compiler/3, ocf_exc)).

% ce que renforcement:relancer_si_hors_registre/1 relance, d'après son énoncé (R3 bis)
a_relancer(E) :- nonvar(E), ( E = error(renforcement(regle_hors_registre(_)), _) -> true ; E = error(resource_error(_), _) ).   % S3, S5

% la même exception (le contexte d'une erreur peut être complété à la levée)
meme_exception(E, E2) :- E = error(F, _), !, nonvar(E2), E2 = error(F2, _), F2 =@= F.
meme_exception(E, E2) :- E2 =@= E.

% le statut et les raisons attendus d'un examen impossible (v0.7) : Raison est la raison du détecteur
apres_examen_impossible(compilee, Rs0, Raison, partielle, Rs) :- exclude([R]>>(R = recuperee(_)), Rs0, Rs1), append(Rs1, [Raison], Rs).
apres_examen_impossible(partielle, Rs0, Raison, partielle, Rs) :- append(Rs0, [Raison], Rs).

examiner(St0, Rs0, Issue, R) :-
    avec_issue(Issue,
        catch(( fidelite:corriger_statut_de_definition('d.c.x.1', en, St0, Rs0, St, Rs, Examen)
              -> R = rendu(St, Rs, Examen) ; R = echec ),
              X, R = leve(X))).

% verifier_d5(+St0, +Rs0, +E) : le comportement attendu quand compiler/3 lève E
verifier_d5(St0, Rs0, E) :-
    examiner(St0, Rs0, leve(E), R),
    (   a_relancer(E)
    ->  assertion(( R = leve(X), meme_exception(E, X) ))
    ;   assertion(( R = rendu(St, Rs, Examen), Examen = requete_en_erreur(E1), meme_exception(E, E1),
                    apres_examen_impossible(St0, Rs0, detecteur_en_erreur(fcr, E1), StA, RsA), St == StA, Rs =@= RsA ))
    ).

% verifier_d5_echec(+St0, +Rs0) : le comportement attendu quand compiler/3 échoue
verifier_d5_echec(St0, Rs0) :-
    examiner(St0, Rs0, echoue, R),
    apres_examen_impossible(St0, Rs0, detecteur_en_echec(fcr), StA, RsA),
    assertion(R == rendu(StA, RsA, requete_en_echec)).

:- begin_tests(d5_exception).

test(exception_ordinaire_definition_partielle_avec_la_raison,
     [forall(member(St0-Rs0, [compilee-[], compilee-[x, renforcee(coordination_de_classe)], partielle-[adjectif_perdu(a), x]]))]) :-
    verifier_d5(St0, Rs0, error(type_error(integer, a), context(essai/0, _))).
% limite : les notes recuperee(_) d'une définition compilee qui devient partielle sont retirées, les autres raisons restent dans l'ordre
test(les_notes_de_recuperation_sont_retirees,
     [forall(member(Rs0, [[recuperee(l11_verbe_seul)], [a, recuperee(l11_verbe_seul), b, recuperee(autre)]]))]) :-
    verifier_d5(compilee, Rs0, boum),
    verifier_d5_echec(compilee, Rs0).
test(echec_de_compiler,
     [forall(member(St0-Rs0, [compilee-[], partielle-[adjectif_perdu(a), x]]))]) :-
    verifier_d5_echec(St0, Rs0).
test(regle_hors_registre_est_relancee, [forall(member(St0, [compilee, partielle]))]) :-
    verifier_d5(St0, [x], error(renforcement(regle_hors_registre(r_essai)), _)).
% limite : les voisines de l'exception relancée ne le sont pas
test(les_autres_exceptions_ne_sont_pas_relancees,
     [forall(member(E, [ error(renforcement(preuve_absente(r, 'p.md')), _),
                         error(renforcement(revue_vide(r)), _),
                         renforcement(regle_hors_registre(r)),
                         error(regle_hors_registre(r), _),
                         error(type_error(resource_error, x), _),
                         boum, "boum", 42 ]))]) :-
    verifier_d5(compilee, [], E).
% témoin : une définition ni compilee ni partielle n'est pas examinée (compiler/3 n'est pas demandé)
test(statut_non_examine,
     [forall((member(St0, [non_prise_en_charge, invalide]), member(Issue, [leve(boum), echoue])))]) :-
    examiner(St0, [y], Issue, R), assertion(R == rendu(St0, [y], non_demande)).
% témoin, cas distinct : compiler/3 réussit sans rendre la requête compilee, rien n'est ajouté
test(requete_non_compilee_rien_n_est_ajoute,
     [forall(member(St0-Rs0, [compilee-[], partielle-[x]])), setup(installer_les_doublures), cleanup(retirer_les_doublures)]) :-
    fidelite:corriger_statut_de_definition('d.c.partielle.1', en, St0, Rs0, St, Rs, Examen), !,
    assertion(St-Rs-Examen == St0-Rs0-requete_non_compilee(partielle)).

test(propriete_a_graines, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (D5) : ~w~n", [G]),
    set_random(seed(G)),
    forall(between(1, 200, _),
           ( random_member(St0, [compilee, partielle]),
             random_member(Rs0, [[], [a], [a, b(c)], [recuperee(l11_verbe_seul)], [a, recuperee(r), b]]),
             ( random_between(1, 8, 1) -> verifier_d5_echec(St0, Rs0) ; exception_au_hasard(2, E), verifier_d5(St0, Rs0, E) ) )).

% ADAPTÉ à FDEF (FDEF-6, FDEF-7) : les définitions factices ne sont pas examinables ; chaque ligne compilee ou partielle reçoit à la fin la
% raison de l'examen impossible de FDEF (retirée avant la comparaison) et aucune ne reste compilee (garde.4, partielle.6).
% compiler_definitions.pl ne s'arrête pas : toutes les lignes sont écrites ; celles dont la requête ne peut pas être rendue portent la raison,
% aucune ne gagne compilee, et la sortie d'erreur les nomme
test(la_compilation_des_definitions_continue) :-
    L = ['d.c.erreur.1'-en, 'd.c.reste.2'-en, 'd.p.erreur.3'-en, 'd.c.garde.4'-en, 'd.p.reste.5'-en, 'd.c.partielle.6'-en,
         'd.n.erreur.7'-en, 'd.c.erreur.8'-en, 'd.c.echec.9'-en, 'd.p.echec.10'-en, 'd.n.echec.11'-en],
    compiler_definitions(avec, L, [], r(Code, Err, _, Statuts0)), exiger_code(Code, Err),
    f_union(F), Reste = complement_non_represente([vu(F)]),
    Erreur = detecteur_en_erreur(fcr, type_error(integer, a)), Echec = detecteur_en_echec(fcr),
    maplist(normaliser, Statuts0, Statuts1), maplist(sans_suffixe_fdef, Statuts1, Statuts2), msort(Statuts2, Obtenus),
    msort([ 'd.c.erreur.1'-en-partielle-[Erreur], 'd.c.reste.2'-en-partielle-[Reste],
            'd.p.erreur.3'-en-partielle-[adjectif_perdu(vieux), Erreur], 'd.c.garde.4'-en-partielle-[],
            'd.p.reste.5'-en-partielle-[adjectif_perdu(vieux), Reste], 'd.c.partielle.6'-en-partielle-[],
            'd.n.erreur.7'-en-non_prise_en_charge-[pas_de_lecture], 'd.c.erreur.8'-en-partielle-[Erreur],
            'd.c.echec.9'-en-partielle-[Echec], 'd.p.echec.10'-en-partielle-[adjectif_perdu(vieux), Echec],
            'd.n.echec.11'-en-non_prise_en_charge-[pas_de_lecture] ], Attendus),
    assertion(Obtenus == Attendus),
    assertion(sub_string(Err, _, _, _, "requete_en_erreur")),
    assertion(sub_string(Err, _, _, _, "requete_en_echec")).
% sous l'option, seule la relance arrête la commande (S6 ne s'applique pas)
test(la_regle_hors_registre_arrete_la_compilation_des_definitions) :-
    compiler_definitions(avec, ['d.c.garde.1'-en, 'd.c.hors_registre.2'-en], [], r(Code, Err, Index, _)),
    assertion(Code \== 0), assertion(sub_string(Err, _, _, _, "regle_hors_registre")), assertion(Index == absent).

:- end_tests(d5_exception).

% le suffixe des raisons de l'examen impossible de FDEF (les lignes non_prise_en_charge n'en reçoivent pas) ; une ligne compilee ou
% partielle sans ce suffixe est marquée
raison_fdef(detecteur_en_erreur(fdef, _)).
raison_fdef(detecteur_en_echec(fdef)).
sans_suffixe_fdef(N-L-St-Rs, N-L-St-Rs) :- St == non_prise_en_charge, !.
sans_suffixe_fdef(N-L-St-Rs0, N-L-St-Rs) :- append(Rs, Suite, Rs0), Suite \== [], maplist(raison_fdef, Suite),
    \+ ( last(Rs, X), raison_fdef(X) ), !.
sans_suffixe_fdef(N-L-St-Rs, N-L-sans_raison_fdef(St)-Rs).

% le contexte d'une erreur écrite dans l'index n'est pas fixé : on ne garde que le terme formel
normaliser(N-L-St-Rs0, N-L-St-Rs) :- maplist(normaliser_raison, Rs0, Rs).
normaliser_raison(detecteur_en_erreur(fcr, error(F, _)), detecteur_en_erreur(fcr, F)) :- !.
normaliser_raison(R, R).

exception_au_hasard(P, E) :-
    random_member(Forme, [atome, entier, chaine, erreur, erreur, hors_registre, hors_registre, ressource, ressource, renforcement, compose]),
    exception_au_hasard(Forme, P, E).
exception_au_hasard(atome, _, E) :- random_member(E, [boum, echec, time_limit_exceeded, regle_hors_registre]).
exception_au_hasard(entier, _, E) :- random_between(-5, 5, E).
exception_au_hasard(chaine, _, "panne").
exception_au_hasard(erreur, _, error(F, _)) :-
    random_member(F, [type_error(atom, 1), existence_error(procedure, p/1), resource_error(memory), domain_error(d, x),
                      instantiation_error, evaluation_error(zero_divisor)]).
exception_au_hasard(hors_registre, _, error(renforcement(regle_hors_registre(R)), _)) :- random_member(R, [r, s(t), "u", 3]).
exception_au_hasard(renforcement, _, error(renforcement(M), _)) :-
    random_member(M, [preuve_absente(r, p), revue_vide(r), regle_en_double(r), regle_mal_formee(r, p, v)]).
exception_au_hasard(ressource, _, error(resource_error(R), C)) :-
    random_member(R, [memory, stack, table_space, c_stack, x(1)]), random_member(C, [_, context(_, _), context(a/0, plein)]).
exception_au_hasard(compose, P, E) :-
    (   P > 0 -> P1 is P - 1, exception_au_hasard(P1, X), random_member(E, [f(X), erreur(X), renforcement(X)]) ; E = f(a) ).

% ================================================================================================================================
% S5 : une erreur de ressource est relancée par D5
% ================================================================================================================================

% une vraie pile débordée : compiler/3 récurse sans fin, dans un fil dont la pile est bornée
recurser(N, [N|L]) :- M is N + 1, recurser(M, L).

:- begin_tests(d5_ressource).

test(erreur_de_ressource_relancee,
     [forall((member(St0-Rs0, [compilee-[], partielle-[adjectif_perdu(a)]]),
              member(E, [ error(resource_error(memory), _), error(resource_error(stack), context(a/0, plein)),
                          error(resource_error(table_space), _), error(resource_error(_), _) ])))]) :-
    examiner(St0, Rs0, leve(E), R), assertion(( R = leve(X), meme_exception(E, X) )).
% négatif : ce qui ressemble à une erreur de ressource sans en être une reste un examen impossible
test(les_voisines_ne_sont_pas_relancees,
     [forall(member(E, [ resource_error(memory), error(resource_error, _), error(type_error(resource_error, x), _),
                         error(f(resource_error(memory)), _), f(error(resource_error(memory), _)) ]))]) :-
    examiner(compilee, [], leve(E), R),
    assertion(( R = rendu(partielle, [detecteur_en_erreur(fcr, _)], requete_en_erreur(_)) )).
% limite : une définition qui n'est pas examinée ne demande rien à compiler/3
test(statut_non_examine, [forall(member(St0, [non_prise_en_charge, invalide]))]) :-
    examiner(St0, [y], leve(error(resource_error(memory), _)), R), assertion(R == rendu(St0, [y], non_demande)).
% limite : un débordement de pile réel
test(debordement_de_pile_reel_relance) :-
    setup_call_cleanup(
        wrap_predicate(requetes_iconclass:compiler(_, _, _), ocf_pile, _, user:recurser(0, _)),
        ( thread_create(( catch(( fidelite:corriger_statut_de_definition('d.c.x.1', en, compilee, [], St, _, _)
                                -> R = rendu(St) ; R = echec ), X, R = leve(X)),
                          thread_exit(R) ), Id, [stack_limit(8 000 000)]),
          thread_join(Id, Issue) ),
        unwrap_predicate(requetes_iconclass:compiler/3, ocf_pile)),
    assertion(Issue = exited(leve(error(resource_error(_), _)))).
test(propriete_a_graines, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (ressource) : ~w~n", [G]),
    set_random(seed(G)),
    forall(between(1, 100, _),
           ( exception_au_hasard(ressource, 0, E), random_member(St0, [compilee, partielle]), verifier_d5(St0, [a], E) )).
% de bout en bout : même sous l'option, la commande s'arrête et n'écrit pas l'index
test(la_compilation_des_definitions_s_arrete) :-
    compiler_definitions(avec, ['d.c.garde.1'-en, 'd.c.terme.2'-en], ['d.c.terme.2'-error(resource_error(memory), _)],
                         r(Code, Err, Index, _)),
    assertion(Code \== 0), assertion(sub_string(Err, _, _, _, "memory")), assertion(Index == absent).

:- end_tests(d5_ressource).

% ================================================================================================================================
% S6 : sans l'option, un examen impossible arrête la commande sans écrire l'index
% ================================================================================================================================

examen_impossible(N) :- profil_def(N, S, M), S \== n, memberchk(M, [erreur, echec]).

% verifier_s6(+Lignes) : sans l'option, arrêt sans index dès un examen impossible, les lignes concernées imprimées ; sinon index écrit.
% Avec l'option, l'index est toujours écrit
verifier_s6(Lignes) :-
    include([N-_]>>examen_impossible(N), Lignes, Impossibles),
    compiler_definitions(sans, Lignes, [], r(Code, Err, Index, _)),
    (   Impossibles == []
    ->  exiger_code(Code, Err), assertion(Index \== absent)
    ;   assertion(Code \== 0), assertion(Index == absent),
        findall(N, ( member(N-_, Impossibles), \+ sub_string(Err, _, _, _, N) ), NonImprimees), assertion(NonImprimees == [])
    ),
    compiler_definitions(avec, Lignes, [], r(Code2, Err2, Index2, Statuts)),
    exiger_code(Code2, Err2), assertion(Index2 \== absent),
    length(Lignes, NL), length(Statuts, NS), assertion(NS == NL).

:- begin_tests(d5_sans_option).

test(une_exception_arrete_sans_ecrire) :- verifier_s6(['d.c.garde.1'-en, 'd.c.erreur.2'-en, 'd.c.reste.3'-en]).
test(un_echec_arrete_sans_ecrire) :- verifier_s6(['d.c.garde.1'-en, 'd.c.echec.2'-en]).
% limite : une définition déjà partielle compte aussi ; toutes les lignes concernées sont imprimées
test(toutes_les_lignes_concernees_sont_imprimees) :-
    verifier_s6(['d.p.erreur.11'-en, 'd.p.echec.22'-en, 'd.c.erreur.33'-en, 'd.c.garde.44'-en, 'd.c.echec.55'-en]).
% négatif : sans examen impossible (les lignes non_prise_en_charge ne sont pas examinées), la commande écrit l'index
test(sans_examen_impossible_l_index_est_ecrit) :-
    verifier_s6(['d.c.garde.1'-en, 'd.c.reste.2'-en, 'd.c.partielle.3'-en, 'd.p.reste.4'-en, 'd.n.erreur.5'-en, 'd.n.echec.6'-en]).
% un index déjà présent n'est ni tronqué ni réécrit
test(un_index_existant_reste_intact) :-
    L = ['d.c.erreur.1'-en],
    avec_dossier(D, (
        fausse_base(D, L),
        directory_file_path(D, 'definitions_index.pl', Index),
        setup_call_cleanup(open(Index, write, O), write(O, 'sentinelle.\n'), close(O)),
        read_file_to_string(Index, Avant, []),
        lancer(D, 'outils/definitions/compiler_definitions.pl', [D], Code, _),
        read_file_to_string(Index, Apres, []) )),
    assertion(Code \== 0), assertion(Apres == Avant).
test(propriete_a_graines, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (sans option) : ~w~n", [G]),
    set_random(seed(G)),
    forall(between(1, 4, _),
           ( random_between(1, 12, Nb), numlist(1, Nb, Ks),
             random_member(Modes, [[garde, reste, partielle], [garde, reste, partielle, erreur, echec]]),
             maplist({Modes}/[K, N-en]>>( random_member(S, [c, c, p, n]), random_member(M, Modes), Num is 100 + K,
                                  atomic_list_concat([d, S, M, Num], '.', N) ), Ks, Lignes),
             verifier_s6(Lignes) )).

:- end_tests(d5_sans_option).

% ================================================================================================================================
% S4 : les octets écrits
% ================================================================================================================================

% des termes à variables libres, partagées ou seules
terme_a_variables(error(type_error(integer, a), context(_, _))).
terme_a_variables(error(domain_error(d, V), context(essai/0, f(V, _, _)))).
terme_a_variables(f(X, Y, X, Y, _)).
terme_a_variables(error(coordination_mal_formee('43C7123'-fr), context(appliquer_coordination/3, _))).
terme_clos(error(type_error(integer, 'A b'), context(essai/0, "é \"q\""))).
terme_clos(f('$VAR'(1), 'Maj', [], "", -3, 'été')).

lignes_de_termes(Termes, Lignes, Paires) :-
    findall(N-en-S-E,
            ( nth1(I, Termes, S-E), atomic_list_concat([d, S, terme, I], '.', N) ), Qs),
    findall(N-en, member(N-_-_-_, Qs), Lignes), findall(N-E, member(N-_-_-E, Qs), Paires).

% definitions_index.pl : chaque ligne attendue est là, à l'octet, et une seconde construction écrit les mêmes octets
% ADAPTÉ à FDEF (FDEF-6, FDEF-7, I8) : les raisons attendues avant FDEF sont écrites à l'octet en tête de la liste, la ligne est partielle, et
% la raison de l'examen impossible de FDEF (définition factice) les suit : c'est ce début de ligne qui est exigé.
debut_attendu(Ligne, Debut) :- sub_string(Ligne, B, _, 0, "])."), !, sub_string(Ligne, 0, B, _, Debut0),
    ( sub_string(Debut0, _, _, 0, "[") -> string_concat(Debut0, "detecteur_en_", Debut) ; string_concat(Debut0, ",detecteur_en_", Debut) ).
lignes_sans_debut(Texte, Attendues, Absentes) :-
    split_string(Texte, "\n", "", Ecrites),
    findall(attendue(N, D),
            ( member(N-Ligne, Attendues), debut_attendu(Ligne, D),
              \+ ( member(E, Ecrites), sub_string(E, 0, _, _, D), sub_string(E, _, _, _, "(fdef") ) ),
            Absentes).
verifier_octets_des_definitions(Termes) :-
    lignes_de_termes(Termes, Lignes, Paires),
    findall(N-Ligne,
            ( member(N-E, Paires), profil_def(N, S, _), statut_de(S, St0), raisons_initiales(S, Rs0),
              apres_examen_impossible(St0, Rs0, detecteur_en_erreur(fcr, E), St, Rs), ligne_de_statut(N, en, St, Rs, Ligne) ),
            Attendues),
    compiler_definitions(avec, Lignes, Paires, r(Code, Err, Texte, _)), exiger_code(Code, Err), assertion(Texte \== absent),
    lignes_sans_debut(Texte, Attendues, Absentes), assertion(Absentes == []),
    compiler_definitions(avec, Lignes, Paires, r(_, _, Texte2, _)), assertion(Texte2 == Texte).

% requetes_index.pl : compiler/3 lève le terme (ligne invalide, exception(E)) ; le détecteur de FCR en erreur (ligne v) ; une ligne close
verifier_octets_des_requetes(Termes) :-
    findall(N-E, ( nth1(I, Termes, E), atomic_list_concat([z, c, a, g, I], '.', N) ), Paires),
    findall(N-en, member(N-_, Paires), Lx),
    Lignes = ['z.c.a.v.901'-en, 'z.p.a.v.902'-en, 'z.c.a.g.903'-en | Lx],
    findall(N-Ligne, ( member(N-E, Paires), ligne_de_requete(N, en, inconnu, aucune, invalide, [exception(E)], aucune, Ligne) ), A1),
    findall(N-Ligne,
            ( member(N-St-Rs, [ 'z.c.a.v.901'-partielle-[marque_lot3, detecteur_en_erreur(fcr, error(erreur_de_detecteur, context(_, _)))],
                                'z.p.a.v.902'-partielle-[adjectif_perdu(vieux), marque_lot3,
                                                         detecteur_en_erreur(fcr, error(erreur_de_detecteur, context(_, _)))],
                                'z.c.a.g.903'-compilee-[marque_lot3] ]),
              f_union(F), ligne_de_requete(N, en, classe, requete(N, F), St, Rs, classe-union, Ligne) ),
            A2),
    append(A1, A2, Attendues),
    compiler_tout_texte(Lignes, Paires, Texte),
    lignes_absentes(Texte, Attendues, Absentes), assertion(Absentes == []),
    compiler_tout_texte(Lignes, Paires, Texte2), assertion(Texte2 == Texte).

terme_au_hasard(Vars, P, T) :-
    (   P > 0, random_between(1, 3, 1)
    ->  P1 is P - 1, terme_au_hasard(Vars, P1, A), terme_au_hasard(Vars, P1, B), random_member(T, [f(A), g(A, B), [A, B], context(A, B)])
    ;   random_between(1, 6, K), terme_feuille(K, Vars, T)
    ).
terme_feuille(1, Vars, V) :- random_member(V, Vars).      % partagée (peut n'apparaître qu'une fois)
terme_feuille(2, _, _).                                   % seule
terme_feuille(3, Vars, V) :- random_member(V, Vars).
terme_feuille(4, _, 'Atome à écrire').
terme_feuille(5, _, "chaîne").
terme_feuille(6, _, 7).
exception_a_variables(error(domain_error(d, A), context(essai/0, B))) :-
    Vars = [_, _, _], terme_au_hasard(Vars, 3, A), terme_au_hasard(Vars, 3, B).

:- begin_tests(octets_stables).

test(definitions_variables_libres_partagees_et_seules) :-
    findall(c-E, terme_a_variables(E), A), findall(p-E, terme_a_variables(E), B), append(A, B, Ts),
    verifier_octets_des_definitions(Ts).
% négatif : une ligne sans variable ne change pas d'un octet
test(definitions_lignes_closes_inchangees) :-
    findall(c-E, terme_clos(E), A), findall(p-E, terme_clos(E), B), append(A, B, Ts),
    verifier_octets_des_definitions(Ts).
% limite : beaucoup de lignes, compilées en parallèle
test(definitions_beaucoup_de_lignes) :-
    findall(S-E, ( between(1, 60, _), member(S, [c, p]), terme_a_variables(E) ), Ts),
    verifier_octets_des_definitions(Ts).
test(requetes_variables_libres_partagees_et_seules) :-
    findall(E, terme_a_variables(E), Ts), verifier_octets_des_requetes(Ts).
test(requetes_lignes_closes_inchangees) :-
    findall(E, terme_clos(E), Ts), f_union(F),
    findall(N-en, ( nth1(I, Ts, _), atomic_list_concat([z, c, a, g, I], '.', N) ), Lx),
    findall(N-E, ( nth1(I, Ts, E), atomic_list_concat([z, c, a, g, I], '.', N) ), Paires),
    findall(N-Ligne, ( member(N-E, Paires), ligne_de_requete(N, en, inconnu, aucune, invalide, [exception(E)], aucune, Ligne) ), A1),
    ligne_de_requete('z.c.a.g.903', en, classe, requete('z.c.a.g.903', F), compilee, [marque_lot3], classe-union, L903),
    compiler_tout_texte(['z.c.a.g.903'-en|Lx], Paires, Texte),
    lignes_absentes(Texte, ['z.c.a.g.903'-L903|A1], Absentes), assertion(Absentes == []).
% numbervars est à l'écriture, jamais dans fidelite.pl : D5 rend ses raisons avec leurs variables
test(d5_rend_des_variables_libres) :-
    examiner(compilee, [], leve(f(X, X, _)), rendu(_, [detecteur_en_erreur(fcr, E)], _)),
    assertion(E =@= f(Y, Y, _)).
test(propriete_a_graines, [forall((graines(Gs), member(G, Gs)))]) :-
    format(user_error, "graine (octets) : ~w~n", [G]),
    set_random(seed(G)),
    findall(S-E, ( between(1, 30, _), random_member(S, [c, p]), exception_a_variables(E) ), Ts),
    verifier_octets_des_definitions(Ts),
    pairs_values(Ts, Es), verifier_octets_des_requetes(Es).

:- end_tests(octets_stables).

% FDEF : les définitions factices ci-dessus perdent toutes compilee. Témoin d'une ligne saine, examinable, avec le vrai FCR et le vrai
% FDEF, avec et sans l'option, et son contraire (temoin_examinable.pl).
:- use_module(temoin_examinable, [verifier_temoins/1]).
:- begin_tests(ocf_temoin_examinable).

test(ligne_saine_reste_compilee_mot_perdu_rend_partielle, [forall(member(Option, [sans, avec]))]) :- verifier_temoins(Option).

:- end_tests(ocf_temoin_examinable).
