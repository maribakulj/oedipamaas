/*  Mesure F-26 (docs/REGISTRE_DECISIONS.md, F-26 ; docs/POLITIQUE_PREFERENCE.md, § 6.1 bis) : l'incomplétude de la première
    combinaison, sur les requêtes réellement posées par un outil de mesure existant.

    OUTIL DE MESURE, HORS DU MOTEUR : aucun fichier du dépôt n'est modifié, et le critère A (parcours en deux phases) n'est PAS
    implémenté. Le crochet enveloppe EN MÉMOIRE satisfaction:resoudre/6 (prolog_wrap) : le résultat de la requête est celui du
    moteur, inchangé ; APRÈS lui, le crochet lit les certifications que le moteur vient de poser (M:cert/1, module du document encore
    ouvert) et, pour chaque certification qui a au moins deux atomes nom, refait la recherche EXHAUSTIVE d'une combinaison sans
    hypothèse, comme z_existe/6 de la note formelle du 15/12 (etudes_formelles/formel_classe_pref/scripts/gen_classe.pl) et du
    contrôle positif ce_incompletude : les candidats de L = 0 de chaque atome, choix_conjoint/7 (INC-1 à INC-5, par rebroussement)
    puis inc6_violee/5, sous Hc = [] (une contrainte à hypothèse interdit toute combinaison sans hypothèse).

    Usage (le crochet se charge avant l'outil de mesure, qui garde son propre point d'entrée) :
        F26_SORTIE=SORTIE.jsonl F26_COMPTES=COMPTES.json swipl hook_f26.pl OUTIL.pl ARGUMENTS…

    Sorties : SORTIE.jsonl, une ligne par certification à au moins deux atomes nom (et une ligne « requete » par requête à au moins
    un atome nom) ; COMPTES.json, les compteurs, écrits à l'arrêt. Une erreur du crochet n'est jamais masquée (elle remonte, et
    l'outil de mesure la voit) ; seuls temps_depasse et time_limit_exceeded levés PENDANT l'analyse du crochet sont attrapés, pour que
    le résultat du moteur reste celui qu'il a rendu (la ligne porte alors analyse: interrompue).  */
:- module(hook_f26, [installer/0]).
:- use_module(library(prolog_wrap)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(json)).
:- use_module(library(solution_sequences)).

% le dépôt : F26_DEPOT (le dossier de la racine du dépôt) ; le crochet charge le MÊME module satisfaction que l'outil
installer :-
    (   getenv('F26_DEPOT', Depot) -> true ; throw(error(existence_error(variable_d_environnement, 'F26_DEPOT'), _)) ),
    (   getenv('F26_SORTIE', Sortie) -> true ; throw(error(existence_error(variable_d_environnement, 'F26_SORTIE'), _)) ),
    (   getenv('F26_COMPTES', Comptes) -> true ; throw(error(existence_error(variable_d_environnement, 'F26_COMPTES'), _)) ),
    atom_concat(Depot, '/oedipamaas/socle', Socle),
    asserta(user:file_search_path(socle, Socle)),
    use_module(socle(oedipamaas)),
    use_module(socle(satisfaction)),
    open(Sortie, write, S, [encoding(utf8)]),
    nb_setval(f26_flux, S), nb_setval(f26_comptes_fichier, Comptes), nb_setval(f26_c, c{}),
    nb_setval(f26_seq, 0), nb_setval(f26_appel, 0),
    wrap_predicate(satisfaction:resoudre(K, M, Id, F, Opts, R), f26, W,
                   ( W, hook_f26:apres_sur(K, M, Id, F, Opts, R) )),
    at_halt(ecrire_comptes).

compter(Cle) :- nb_getval(f26_c, C0), ( V0 = C0.get(Cle) -> true ; V0 = 0 ), V is V0 + 1, C = C0.put(Cle, V), nb_setval(f26_c, C).

est_nom(nom(_, _)).

% ------------------------------------------------------------------------------------------------------------------------------
% après chaque requête résolue par le moteur ; jamais d'échec silencieux : un échec du crochet est une erreur nommée
apres_sur(K, M, Id, F, Opts, R) :-
    (   apres(K, M, Id, F, Opts, R) -> true
    ;   throw(error(hook_f26_echec(Id), _))
    ).
apres(K, M, Id, F, Opts, R) :-
    R = resultat(St, _, Compl),
    compter(requetes), cle_statut(St, Cs), compter(Cs),
    (   getenv('F26_TOUT', _)                 % F26_TOUT=1 : une ligne « appel » par requête (l'ordre des appels aligne les textes d'un banc)
    ->  nb_getval(f26_appel, Ap0), Ap is Ap0 + 1, nb_setval(f26_appel, Ap),
        M:empreinte(Hg0), M:langues(LT0, LQ0),
        ecrire(_{type: appel, appel: Ap, id: Id, statut: St, complet: Compl, graphe: Hg0, langue_texte: LT0, langue_requete: LQ0})
    ;   true
    ),
    requetes:atomes(F, As0),
    findall(A, ( member(_-A, As0), requetes:atome(A) ), As), include(est_nom, As, Ns), length(Ns, NN),
    (   NN =:= 0 -> true
    ;   compter(requetes_a_nom), cle_statut_nom(St, NN, Ck), compter(Ck),
        (   NN >= 2 -> compter(requetes_a_deux_noms) ; true ),
        nb_getval(f26_seq, Seq0), Seq is Seq0 + 1, nb_setval(f26_seq, Seq),
        M:langues(LT, LQ), M:empreinte(Hg),
        retractall(M:echeance(_)),                  % l'échéance de la requête est finie (resoudre/6 la repose à la requête suivante)
        (   memberchk(St, [etablie, etablie_sous_hypotheses]), Compl == complet
        ->  catch(certs_de(K, M, Seq, Id, F, St, LT, LQ, Hg),
                  Ex, ( memberchk(Ex, [temps_depasse, time_limit_exceeded]) -> compter(analyse_interrompue), ligne_interrompue(Seq, Id, Ex) ; throw(Ex) ))
        ;   true
        ),
        qs(F, Fq),
        ecrire(_{type: requete, seq: Seq, id: Id, statut: St, complet: Compl, noms: NN, langue_texte: LT, langue_requete: LQ,
                 graphe: Hg, formule: Fq})
    ).

cle_statut(St, Cs) :- atom_concat(statut_, St, Cs).
cle_statut_nom(St, NN, Ck) :- ( NN >= 2 -> P = 'requetes_nom2_statut_' ; P = 'requetes_nom1_statut_' ), atom_concat(P, St, Ck).

ligne_interrompue(Seq, Id, Ex) :- ecrire(_{type: analyse, seq: Seq, id: Id, analyse: interrompue, cause: Ex}).

certs_de(K, M, Seq, Id, F, St, LT, LQ, Hg) :-
    findall(C, M:cert(C), Cs0), sort(Cs0, Certs),
    length(Certs, NC), compter(requetes_avec_certifications),
    forall(member(cert(Cl, S, Sel), Certs),
           (   findall(A, ( member(_-A, Sel), requetes:atome(A), est_nom(A) ), Ns), length(Ns, N),
               (   N =:= 0 -> true
               ;   compter(certifications_a_nom),
                   ( Cl == vraie -> compter(cert_nom_vraie) ; compter(cert_nom_sous_hypotheses) ),
                   (   N >= 2
                   ->  compter(certifications_a_deux_noms),
                       ( Cl == vraie -> compter(cert2_vraie) ; compter(cert2_sous_hypotheses) ),
                       analyser(K, M, Seq, Id, F, St, NC, LT, LQ, Hg, Cl, S, Sel)
                   ;   true
                   )
               )
           )).

% ------------------------------------------------------------------------------------------------------------------------------
% la recherche exhaustive pour UNE certification à au moins deux atomes nom
analyser(K, M, Seq, Id, F, St, NC, LT, LQ, Hg, Cl, S, Sel) :-
    findall(A, ( member(_-A, Sel), requetes:atome(A) ), As),
    satisfaction:hyps_contraintes(K, M, S, Sel, Hc), satisfaction:entites_citees(K, M, S, Sel, Es),
    satisfaction:classes_distinctes(K, M, S, Sel, Ds),
    maplist(satisfaction:candidats_d_atome(K, M, S), As, Css),
    % la première combinaison (le critère du moteur, historique) : le contrôle que ce crochet refait le même choix
    (   once(( satisfaction:choix_conjoint(K, M, Css, [], Hc, Es, Ch), \+ satisfaction:inc6_violee(K, M, Ch, Hc, Ds) ))
    ->  findall(H, ( member(r(_, _, Hs0), Ch), member(H, Hs0) ), Ha), append(Hc, Ha, Hs1), sort(Hs1, Hp),
        ( Hp == [] -> Cp = vraie ; Cp = sous )
    ;   Ch = [], Cp = aucune
    ),
    ( Cl == vraie -> Ck = vraie ; Ck = sous ),
    (   Cp == Ck -> true
    ;   compter(controle_premiere_combinaison_different), ecrire(_{type: alerte, seq: Seq, id: Id, alerte: premiere_combinaison_differente, certification: Ck, recalculee: Cp})
    ),
    % la recherche exhaustive : une combinaison de L = 0 partout, compatible (INC-1 à INC-5), qui passe INC-6, sous Hc = []
    (   Hc \== [] -> Ze = hc
    ;   maplist(zeros, Css, Css0),
        (   once(( satisfaction:choix_conjoint(K, M, Css0, [], Hc, Es, ChZ), \+ satisfaction:inc6_violee(K, M, ChZ, Hc, Ds) ))
        ->  Ze = oui
        ;   Ze = non
        )
    ),
    (   Ck == sous, Ze == oui -> Incomplet = true, compter(incompletudes) ; Incomplet = false ),
    (   Ck == vraie, Ze \== oui -> compter(controle_vraie_sans_zero), ecrire(_{type: alerte, seq: Seq, id: Id, alerte: vraie_sans_combinaison_nulle}) ; true ),
    % ce qui dit si INC-5 étendue et INC-6 peuvent mordre : des candidats de nom reliés à des individus de K
    findall(At, ( member(Ai-_, Css), est_nom(Ai), format(string(At), "~q", [Ai]) ), AtomesNom),
    findall(c{atome: At, candidats: Nc, candidats_nuls: Nz, candidats_avec_individus: Ni, liens: Liens},
            ( member(Ai-Cs, Css), est_nom(Ai), format(string(At), "~q", [Ai]), length(Cs, Nc),
              aggregate_all(count, member((0-_)-_, Cs), Nz),
              aggregate_all(count, ( member(_-(appui(O, _, _, _)-Ai2), Cs), avec_individus(K, M, LT, LQ, O, Ai2) ), Ni),
              findall(Fo, ( member(_-(appui(_, _, _, Lien)-_), Cs), functor(Lien, Fo, _) ), Fos0), msort(Fos0, Fos1), sort(Fos1, Fos),
              maplist([X, Y]>>atom_string(X, Y), Fos, Liens) ),
            DetAtomes),
    aggregate_all(count, ( member(Ai-_, Css), est_nom(Ai) ), NNom),
    aggregate_all(sum(Ni), ( member(Da, DetAtomes), get_dict(candidats_avec_individus, Da, Ni) ), Couplables),
    produit_taille(Css, Produit),
    aggregate_all(count, limit(20000, satisfaction:choix_conjoint(K, M, Css, [], Hc, Es, _)), Atteignables),
    aggregate_all(count, limit(20000, ( satisfaction:choix_conjoint(K, M, Css, [], Hc, Es, ChA), \+ satisfaction:inc6_violee(K, M, ChA, Hc, Ds) )), Admissibles),
    findall(Lq, ( member(r(Ai2, appui(_, _, _, Lien), Hs2), Ch), est_nom(Ai2), functor(Lien, Fo, _), format(string(Lq), "~w ~q", [Fo, Hs2]) ), LiensPremiere),
    findall(Hs3, ( member(H3, Hp), format(string(Hs3), "~q", [H3]) ), HypsPremiere),
    ( Hc == [] -> HcVide = true ; HcVide = false ),
    qs(F, Fq),
    ecrire(_{type: certification, seq: Seq, id: Id, statut_requete: St, certifications_de_la_requete: NC, classe_rendue: Ck,
             hc_vide: HcVide, zero_existe: Ze, incomplet: Incomplet,
             atomes_nom: NNom, atomes: AtomesNom, detail_atomes: DetAtomes, candidats_nom_avec_individus: Couplables,
             produit_des_candidats: Produit, combinaisons_atteignables: Atteignables, combinaisons_admissibles_inc6: Admissibles,
             premiere_combinaison_hypotheses: HypsPremiere, premiere_combinaison_liens_nom: LiensPremiere,
             langue_texte: LT, langue_requete: LQ, graphe: Hg, formule: Fq}).

qs(T, S) :- format(string(S), "~q", [T]).
zeros(Ai-Cs, Ai-Cs0) :- include([(L-_)-_]>>( L =:= 0 ), Cs, Cs0).
produit_taille(Css, P) :- foldl([_-Cs, P0, P1]>>( length(Cs, N), P1 is P0 * N ), Css, 1, P).

% un candidat de nom porte-t-il des individus de K ? (Ret(O, C, [Kq]) non vide : INC-5 étendue et INC-6 ne regardent que ceux-là)
avec_individus(K, M, LT, LQ, O, nom(_, [Kq])) :-
    M:nom(O, _, Nom, _), K:cle_de_nom(Nom, C),
    satisfaction:individus_retenus(K, LT, LQ, C, [Kq], Is), Is \== [], !.

% ------------------------------------------------------------------------------------------------------------------------------
ecrire(Dict) :-
    nb_getval(f26_flux, S),
    json_write_dict(S, Dict, [width(0), serialize_unknown(true)]), nl(S), flush_output(S).

ecrire_comptes :-
    nb_getval(f26_c, C), nb_getval(f26_comptes_fichier, Fi),
    setup_call_cleanup(open(Fi, write, S, [encoding(utf8)]), json_write_dict(S, C, [width(0)]), close(S)),
    nb_getval(f26_flux, Flux), close(Flux).

:- initialization(installer, after_load).
