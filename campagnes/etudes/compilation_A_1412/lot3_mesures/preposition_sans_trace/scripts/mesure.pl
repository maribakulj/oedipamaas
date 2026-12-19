/*  Mesure L3-28 / E1 : prépositions du libellé lu (ADP, ou dépendance case) sans aucune trace dans Q_s (la suffisante), sur l'index complet.
    Lecture seule : ni moteur, ni base, ni index modifiés ; K Iconclass non chargé.

        swipl -q mesure.pl -- INDEX DOSSIER_DE_SORTIE

    Pour chaque ligne requete_compilee(N, L, _, requete(_, F), _, Statut, _, _) (Statut compilee, partielle ou non_prise_en_charge) :
    la lecture est celle du compilateur (fidelite:lecture_de_la_ligne/3 = requetes_iconclass:lecture_corrigee/3, partie 1 corrigée) ; chaque
    jeton d'étiquette ADP ou de dépendance case est une « préposition ». Elle a une TRACE dans Q_s (premier cas qui s'applique) :

      role_source           un atome role(_, Role, X), Role dans {lieu, instrument, agent}, dont la préposition source est CE jeton (même chemin
                            que fidelite:preposition_source/6 : case de X, d'un ancêtre de X avant l'événement, d'un coordonné, pronom relatif ;
                            ici le jeton est identifié par sa position, non par sa seule forme)
      role_autre            un atome role(_, Role, X) (Role hors lieu/instrument/agent) dont X est le complément direct (head du jeton case)
      role_source_introuvable   un atome role de la classe de la préposition (lemme dans lieu_case/instrument_case/agent_case) dont la source
                            n'est pas trouvée (variable d'aspect) : par prudence la préposition de cette classe est comptée comme tracée
      relation_complement   un atome relation(_, R, X) où R est la forme ou le lemme du jeton (casse et accents ignorés) et X le complément du jeton
      genitif_meme          préposition génitive (de, du, des, d', of, 's) dont le complément est une variable d'un atome meme(_, _) (génitif lu
                            en identité, cf. C16)
      relation_ailleurs     un atome relation(_, R, _) avec R = forme ou lemme du jeton, mais sur un AUTRE complément (trace globale seulement)
      dans_un_nom           la forme (ou le lemme) du jeton est un mot d'un atome nom(_, Mots) (préposition à l'intérieur d'un nom propre)
      dans_un_lemme         la forme (ou le lemme) du jeton est un mot d'un lemme composé (type/propriete/genre) de Q_s
      sans_trace            aucune des précédentes

    La mesure principale (« perdue ») est sans_trace ; relation_ailleurs est comptée à part (borne haute : perdue + relation_ailleurs).
*/
:- encoding(utf8).
:- initialization(main, main).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(aggregate)).
:- use_module(library(pairs)).
:- use_module(library(random)).

:- S = '/home/user/oedipamaas-lot3b-wt/oedipamaas/socle', asserta(user:file_search_path(socle, S)).
:- use_module(socle(requetes_iconclass), []).
:- use_module(socle(fidelite), []).

:- dynamic jeton_res/13.     % jeton_res(Statut, Langue, N, Prep, Classe, Comp, PosComp, CompQ, DepJeton, Cat, Phrase, Rang, Forme)
:- dynamic ligne_res/5.      % ligne_res(Statut, Langue, N, NbRelRole, Lecture)

charger :-
    B = '/home/user/donnees/base',
    load_files(B/'wordnet.qlf', [redefine_module(true)]),
    load_files(B/'ressources.qlf', [redefine_module(true)]),
    load_files(B/'libelles_lus.pl', []),
    use_module('/home/user/oedipamaas-lot3b-wt/oedipamaas/socle/morphologie'),
    morphologie:indexer,
    ( current_predicate(iconclass:n/1) -> throw(iconclass_charge) ; true ).

main :-
    current_prolog_flag(argv, Argv),
    (   Argv = [Index, Sortie] -> true ; throw(error(domain_error(argv([index, sortie]), Argv), _)) ),
    must_be(atom, Index), must_be(atom, Sortie),
    charger,
    load_files(Index, [silent(true)]),
    findall(N-L-St-F, ( requetes_index:requete_compilee(N, L, _, requete(_, F), _, St, _, _),
                        memberchk(St, [compilee, partielle, non_prise_en_charge]) ), Lignes),
    length(Lignes, NL), format(user_error, "lignes avec Q_s : ~d~n", [NL]),
    ( NL > 0 -> true ; throw(error(domain_error(non_vide, lignes), _)) ),
    retractall(jeton_res(_,_,_,_,_,_,_,_,_,_,_,_,_)), retractall(ligne_res(_,_,_,_,_)),
    forall(member(N-L-St-F, Lignes), traiter_ligne(N, L, St, F)),
    ecrire_sorties(Sortie).

% --- une ligne -----------------------------------------------------------------------------------------------------------------------------------

traiter_ligne(N, L, St, F) :-
    fidelite:atomes_de_la_formule(F, As),
    (   catch(fidelite:lecture_de_la_ligne(N, L, Ts), error(existence_error(lecture, _), _), fail)
    ->  include([A]>>( A = relation(_,_,_) ; A = role(_,_,_) ), As, RR), length(RR, NRR),
        assertz(ligne_res(St, L, N, NRR, lue)),
        contexte(As, Ts, Ctx),
        forall(( member(T, Ts), T = t(_, _, _, _, Pos, _, D), est_preposition(Pos, D) ),
               (   traiter_jeton(St, L, N, Ctx, Ts, T) -> true
               ;   throw(error(echec_interne(traiter_jeton, N-L-T), _)) ))
    ;   assertz(ligne_res(St, L, N, sans_lecture, []))
    ).

est_preposition(Pos, D) :- ( Pos == 'ADP' ; fidelite:base_de_dependance(D, case) ), !.

% le contexte d'une ligne : ce que Q_s consomme, calculé une fois
contexte(As, Ts, ctx(RolesSrc, Relations, Memes, Lemmes, RolesParClasse, RolesComp, Vars, Mots, ChNoms)) :-
    % (Role, P, IndiceDuJetonCase) pour chaque atome role lieu|instrument|agent dont la source est trouvée ; les rôles dont elle n'est pas trouvée par classe
    findall(Role-P-K, ( member(role(v(E), Role, v(X)), As), memberchk(Role, [lieu, instrument, agent]),
                        source_de_role(Ts, Role, E, X, P, K) ), RS0), sort(RS0, RolesSrc),
    findall(Role, ( member(role(v(E), Role, v(X)), As), memberchk(Role, [lieu, instrument, agent]),
                    \+ source_de_role(Ts, Role, E, X, _, _) ), RP0), sort(RP0, RolesParClasse),
    findall(Rn-P-I, ( member(relation(_, R, v(X)), As), atomic(R), fidelite:sans_casse_ni_accents(R, Rn),
                      ( fidelite:position_de_variable(X, P, I) -> true ; P = 0, I = 0 ) ), Relations0), sort(Relations0, Relations),
    findall(P-I, ( member(meme(v(A), v(B)), As), member(V, [A, B]), fidelite:position_de_variable(V, P, I) ), Memes0), sort(Memes0, Memes),
    findall(W, ( member(A, As), ( A = type(_, Lm) ; A = propriete(_, Lm) ), atomic(Lm), mots_de(Lm, Ws), Ws = [_,_|_], member(W, Ws) ), Lemmes0), sort(Lemmes0, Lemmes),
    findall(P-I, ( member(A, As), A =.. [_|Args], member(v(V), Args), fidelite:position_de_variable(V, P, I) ), Vars0), sort(Vars0, Vars),
    findall(W, ( member(A, As), memberchk(A, [type(_, _), propriete(_, _), genre(_)]), arg(_, A, Lm), atomic(Lm), mots_de(Lm, Ws), member(W, Ws) ), Mots0), sort(Mots0, Mots),
    findall(Ch, ( member(nom(_, Ms), As), is_list(Ms), member(M, Ms), atomic(M), mots_de(M, Ws), atomic_list_concat(Ws, ' ', Ch) ), ChNoms0), sort(ChNoms0, ChNoms),
    findall(Role-P-I, ( member(role(_, Role, v(X)), As), \+ memberchk(Role, [lieu, instrument, agent]),
                        fidelite:position_de_variable(X, P, I) ), RC0), sort(RC0, RolesComp).

mots_de(M, Ws) :-
    ( atom(M) -> A = M ; term_to_atom(M, A) ),
    atom_codes(A, Cs), maplist([C, D]>>( memberchk(C, [0'_, 0'-, 0'\s]) -> D = 0'\s ; D = C ), Cs, Ds), atom_codes(A1, Ds),
    atomic_list_concat(Ws0, ' ', A1), exclude(==(''), Ws0, Ws1), maplist(fidelite:sans_casse_ni_accents, Ws1, Ws).

% --- un jeton ------------------------------------------------------------------------------------------------------------------------------------

traiter_jeton(St, L, N, Ctx, Ts, t(P, I, Fo, Le, _Pos, H, D)) :-
    fidelite:sans_casse_ni_accents(Fo, Fn), ( atomic(Le) -> fidelite:sans_casse_ni_accents(Le, Ln) ; Ln = Fn ),
    downcase_atom(Fo, Fl), ( atomic(Le) -> downcase_atom(Le, Ll) ; Ll = Fl ),
    classe_de_la_preposition(Fl, Ll, Classe),
    complement(Ts, P, H, Comp, CompLem, PosComp),
    comp_present(Ctx, P, H, Comp, CompLem, CompQ),
    base_dep(D, DepBase),
    categorie(Ctx, P, I, H, Fn, Ln, Comp, CompLem, Classe, Cat),
    assertz(jeton_res(St, L, N, Ln, Classe, Comp, PosComp, CompQ, DepBase, Cat, P, I, Fn)).

% CompQ : qs_non_lue (Q_s n'a aucune variable à position), oui (le complément figure dans Q_s), non. Le complément figure dans Q_s : une variable de Q_s à la position (phrase, tête) du complément, ou son lemme / sa forme est un mot d'un type, d'une propriété ou d'un genre de Q_s
comp_present(ctx(_, _, _, _, _, _, Vars, Mots, _), P, H, Comp, CompLem, Q) :-
    (   Vars == [] -> Q = qs_non_lue                                    % Q_s sans aucune variable à position (v(x), v(p)) : elle ne lit pas le libellé
    ;   H > 0, memberchk(P-H, Vars) -> Q = oui
    ;   Comp \== '-', ( memberchk(Comp, Mots) ; memberchk(CompLem, Mots) ) -> Q = oui
    ;   Q = non ).

base_dep(D, B) :- ( fidelite:base_de_dependance(D, B0) -> B = B0 ; B = D ).

classe_de_la_preposition(Fn, Ln, Classe) :-
    (   ( interpretation:lieu_case(Ln) ; interpretation:lieu_case(Fn) ) -> Classe = lieu_case
    ;   ( interpretation:instrument_case(Ln) ; interpretation:instrument_case(Fn) ) -> Classe = instrument_case
    ;   ( interpretation:agent_case(Ln) ; interpretation:agent_case(Fn) ) -> Classe = agent_case
    ;   Classe = autre ).

% le complément du jeton : sa tête (forme) et la position syntaxique de cette tête : racine (sa propre tête est 0 ou sa dépendance est root), autre-<dep>, ou sans_tete
complement(Ts, P, H, Comp, CompLem, Pos) :-
    (   H =:= 0 -> Comp = '-', CompLem = '-', Pos = sans_tete
    ;   member(t(P, H, Fh, Lh, _, Hh, Dh), Ts)
    ->  fidelite:sans_casse_ni_accents(Fh, Comp), ( atomic(Lh) -> fidelite:sans_casse_ni_accents(Lh, CompLem) ; CompLem = Comp ),
        base_dep(Dh, Db),
        (   ( Hh =:= 0 ; Db == root ) -> Pos = racine ; atom_concat('autre:', Db, Pos) )
    ;   Comp = '-', CompLem = '-', Pos = tete_absente ).

categorie(ctx(RolesSrc, Relations, Memes, Lemmes, RolesParClasse, RolesComp, _, _, ChNoms), P, I, H, Fn, Ln, Comp, CompLem, Classe, Cat) :-
    (   memberchk(_-P-I, RolesSrc)                                                 -> Cat = role_source
    ;   memberchk(_-P-H, RolesComp), H > 0                                         -> Cat = role_autre
    ;   classe_de_role(Classe, Role), memberchk(Role, RolesParClasse)              -> Cat = role_source_introuvable
    ;   ( memberchk(Fn-P-H, Relations) ; memberchk(Ln-P-H, Relations) ), H > 0    -> Cat = relation_complement
    ;   genitive(Fn, Ln), H > 0, memberchk(P-H, Memes)                             -> Cat = genitif_meme
    ;   ( memberchk(Fn-_-_, Relations) ; memberchk(Ln-_-_, Relations) )            -> Cat = relation_ailleurs
    ;   nom_contient(ChNoms, Fn, Ln, Comp, CompLem) -> Cat = dans_un_nom
    ;   ( memberchk(Fn, Lemmes) ; memberchk(Ln, Lemmes) )                          -> Cat = dans_un_lemme
    ;   Cat = sans_trace ).

% un atome nom contient, dans une même chaîne, la préposition (mot entier, ou élidée collée au mot suivant : « d'egypte ») et son complément (mot entier ou fin de mot après l'élision)
nom_contient(ChNoms, Fn, Ln, Comp, CompLem) :-
    member(Ch, ChNoms), atomic_list_concat(Ws, ' ', Ch),
    member(Wp, Ws), mot_prep(Wp, Fn, Ln),
    member(Wc, Ws), ( Comp == '-' ; Wc == Comp ; Wc == CompLem ; sub_atom(Wc, _, _, 0, Comp) ; sub_atom(Wc, _, _, 0, CompLem) ), !.

mot_prep(Wp, Fn, Ln) :-
    (   ( Wp == Fn ; Wp == Ln ) -> true
    ;   member(X, [Fn, Ln]), sub_atom(X, _, 1, 0, Ap), memberchk(Ap, ['\'', '’']), sub_atom(Wp, 0, _, _, X) ), !.

classe_de_role(lieu_case, lieu).
classe_de_role(instrument_case, instrument).
classe_de_role(agent_case, agent).

genitive(Fn, Ln) :- ( memberchk(Fn, [de, du, des, 'd\'', of, '\'s', 'd’', '’s']) ; memberchk(Ln, [de, du, des, 'd\'', of, '\'s', 'd’', '’s']) ), !.

% --- la préposition source d'un rôle : même chemin que fidelite:preposition_source/6, mais rend la position du jeton case (P, K) ---------------------

source_de_role(Ts, Role, E, X, P, K) :-
    fidelite:position_de_variable(X, P, Ix),
    (   fidelite:position_de_variable(E, P, Ie) -> true ; Ie = 0 ),
    once(( case_pos(Ts, Role, P, Ix, K)
         ; fidelite:ancetre_de(Ts, P, Ix, Ie, Ia), Ia \== Ix, case_pos(Ts, Role, P, Ia, K)
         ; fidelite:coordonne_de(Ts, P, Ix, Ic), case_pos(Ts, Role, P, Ic, K)
         ; relatif_pos(Ts, Role, P, Ix, Ie, K) )).

case_pos(Ts, Role, P, I, K) :-
    member(t(P, K, _, Prep, _, I, D), Ts), fidelite:base_de_dependance(D, case), prep_du_role(Role, Prep), !.

prep_du_role(lieu, P) :- interpretation:lieu_case(P).
prep_du_role(instrument, P) :- interpretation:instrument_case(P).
prep_du_role(agent, P) :- interpretation:agent_case(P).

relatif_pos(Ts, Role, P, Ix, Ie, K) :-
    Ie > 0,
    member(t(P, Ie, _, _, _, He, De), Ts), fidelite:base_de_dependance(De, acl),
    (   He == Ix ; fidelite:chaine_des_tetes(Ts, P, Ix, Ie, [Ix], Chaine), memberchk(He, Chaine) ), !,
    member(t(P, Ir, _, _, 'PRON', Ie, Dr), Ts), fidelite:base_de_dependance(Dr, obl),
    case_pos(Ts, Role, P, Ir, K).

% --- sorties -------------------------------------------------------------------------------------------------------------------------------------
%
% Les lignes de comptes sont calculées sur une liste à plat de rows r(Statut, Langue, N, Prep, Classe, PosGroupe, CompQ, Dep, Cat, PosDetail) (un par jeton) : un jeton est « perdu » si Cat = sans_trace ;
% la « borne haute » ajoute relation_ailleurs. Une ligne est comptée une fois par (notation, langue).

mode_ok(sans_trace, sans_trace).
mode_ok(sans_trace_ou_ailleurs, C) :- memberchk(C, [sans_trace, relation_ailleurs]).

pos_groupe(PC, G) :- ( PC == racine -> G = racine ; PC == sans_tete -> G = sans_tete ; PC == tete_absente -> G = tete_absente ; G = autre ).

ecrire_sorties(Dir) :-
    ( exists_directory(Dir) -> true ; make_directory(Dir) ),
    findall(r(St, L, N, Pr, Cl, PG, CQ, Dp, Ct, PC),
            ( jeton_res(St, L, N, Pr, Cl, _, PC, CQ, Dp, Ct, _, _, _), pos_groupe(PC, PG) ), Rows),
    length(Rows, NR), format(user_error, "jetons-prépositions : ~d~n", [NR]),
    directory_file_path(Dir, 'comptes.tsv', FC),
    setup_call_cleanup(open(FC, write, O, [encoding(utf8)]),
        ( format(O, "section\tstatut\tlangue\tcle\tclasse\tjetons\tlignes~n", []), comptes(O, Rows) ), close(O)),
    directory_file_path(Dir, 'compilee_concernees.tsv', FL),
    setup_call_cleanup(open(FL, write, O2, [encoding(utf8)]),
        ( format(O2, "notation\tlangue\tcategorie\tclasse\tpreposition\tforme\tcomplement\tposition_du_complement\tcomplement_dans_Q_s\tdependance_du_jeton\tphrase\trang\tQ_s~n", []),
          findall(N-L, ( jeton_res(compilee, L, N, _, _, _, _, _, _, Ct, _, _, _), memberchk(Ct, [sans_trace, relation_ailleurs]) ), NL0), sort(NL0, NLs),
          forall(member(N-L, NLs), ecrire_ligne(O2, N, L)) ), close(O2)),
    directory_file_path(Dir, 'exemples.tsv', FE),
    setup_call_cleanup(open(FE, write, O3, [encoding(utf8)]),
        ( format(O3, "notation\tlangue\tlibelle_lu\tprepositions_sans_trace(forme/complement/position/complement_dans_Q_s)\tQ_s~n", []), exemples(O3) ), close(O3)),
    directory_file_path(Dir, 'exemples_qs_lit_le_libelle.tsv', FE2),
    setup_call_cleanup(open(FE2, write, O4, [encoding(utf8)]),
        ( format(O4, "notation\tlangue\tlibelle_lu\tprepositions_sans_trace(forme/complement/position/complement_dans_Q_s)\tQ_s~n", []), exemples_qs_lue(O4) ), close(O4)).

q_s(N, L, F) :- requetes_index:requete_compilee(N, L, _, requete(_, F), _, compilee, _, _), !.

ecrire_ligne(O, N, L) :-
    q_s(N, L, F),
    forall(( jeton_res(compilee, L, N, Pr, Cl, Comp, PosC, CQ, Dep, Cat, Ph, Rg, Fn), memberchk(Cat, [sans_trace, relation_ailleurs]) ),
           format(O, "~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~q~n", [N, L, Cat, Cl, Pr, Fn, Comp, PosC, CQ, Dep, Ph, Rg, F])).

% une clé de compte par (section, statut, langue, clé, classe) ; on les émet par jeton, puis on compte les jetons et les lignes distinctes (N-L) par clé
emet(r(St, Lg, _, Pr, Cl, PG, CQ, Dp, Ct, PC), K) :-
    (   K = k(categorie, St, tous, Ct, tous)
    ;   mode_ok(Mode, Ct), member(Q, [tous, CQ]), M = Mode-Q,
        (   K = k(langue, St, Lg, M, tous)
        ;   K = k(classe, St, tous, M, Cl)
        ;   K = k(position, St, tous, M, PG)
        ;   K = k(dependance, St, tous, M, Dp)
        ;   K = k(preposition, St, Lg, M-Pr, Cl)
        )
    ;   Ct == sans_trace, St == compilee, K = k(position_detail, St, tous, sans_trace-CQ, PC)
    ;   St == compilee, K = k(prep_categorie, St, tous, Pr, Ct)
    ).

comptes(O, Rows) :-
    forall(member(St, [compilee, partielle, non_prise_en_charge]),
           ( aggregate_all(count, ligne_res(St, _, _, _, lue), NLu), aggregate_all(count, ligne_res(St, _, _, sans_lecture, _), NSL),
             aggregate_all(count, jeton_res(St, _, _, _, _, _, _, _, _, _, _, _, _), NT),
             format(O, "base\t~w\ttous\tlignes_avec_lecture\ttous\t~d\t~d~n", [St, NT, NLu]),
             format(O, "base\t~w\ttous\tlignes_sans_lecture\ttous\t0\t~d~n", [St, NSL]) )),
    findall(K-(N-L), ( member(R, Rows), R = r(_, L, N, _, _, _, _, _, _, _), emet(R, K) ), KVs0),
    msort(KVs0, KVs), pairs_keys(KVs, Ks), clumped(Ks, CJ),
    sort(KVs0, KVu), pairs_keys(KVu, Kl), clumped(Kl, CL),
    forall(member(K-NJ, CJ),
           (   memberchk(K-NL, CL), K = k(Sec, St, Lg, Cle, Cl),
               format(O, "~w\t~w\t~w\t~w\t~w\t~d\t~d~n", [Sec, St, Lg, Cle, Cl, NJ, NL]) )).

cq_ok(tous, _) :- !.
cq_ok(CQ, Q) :- CQ == Q.

% --- les 20 exemples : graine fixe, parmi les lignes compilee qui ont au moins une préposition sans_trace ---------------------------------------------
% (1) tirage sur toutes ces lignes ; (2) même graine, sur les seules lignes dont Q_s lit le libellé (complément « oui » ou « non », pas « qs_non_lue »)

exemples(O) :- tirage(tous, O).
exemples_qs_lue(O) :- tirage(qs_lue, O).

tirage(Strate, O) :-
    findall(N-L, ( jeton_res(compilee, L, N, _, _, _, _, CQ, _, sans_trace, _, _, _), strate_ok(Strate, CQ) ), NL0), sort(NL0, NLs),
    length(NLs, NN), format(user_error, "strate ~w : lignes compilee avec au moins une préposition sans trace : ~d~n", [Strate, NN]),
    set_random(seed(20261217)),
    random_permutation(NLs, Perm),
    length(Tire, 20), ( append(Tire, _, Perm) -> true ; throw(error(domain_error(au_moins_20, NN), _)) ),
    msort(Tire, Triees),
    forall(member(N-L, Triees),
           (   libelle_lu(N, L, Lib), q_s(N, L, F),
               findall(Fn/Comp/PC/CQ, ( jeton_res(compilee, L, N, _, _, Comp, PC, CQ, _, sans_trace, _, _, Fn), strate_ok(Strate, CQ) ), Ps),
               format(O, "~w\t~w\t~w\t~q\t~q~n", [N, L, Lib, Ps, F]))).

strate_ok(tous, _).
strate_ok(qs_lue, CQ) :- CQ \== qs_non_lue.

% le libellé lu : les formes des jetons de chaque phrase, séparées par des espaces, les phrases par « | »
libelle_lu(N, L, Lib) :-
    requetes_iconclass:lecture_corrigee(N, L, Ph),
    findall(S, ( member(phrase(Ms), Ph), findall(Fo, member(mot(_, Fo, _, _, _, _, _, _, _), Ms), Fos), atomic_list_concat(Fos, ' ', S) ), Ss),
    atomic_list_concat(Ss, ' | ', Lib).
