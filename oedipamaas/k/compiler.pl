:- encoding(utf8).
/*  K4, compiler (docs/SPECIFICATION_K.md, § 1, § 3.4, § 6.3 ; INV-C1, INV-C3). Cette opération n'écrit un fait comme
    appui que si son statut effectif le permet, et chaque fait compilé porte sa provenance.

    Mode `attestees_seules` (tranche intérimaire, écart déclaré au § 3.4 en attendant l'extension de l'interface du noyau) :
    seules les relations de statut effectif `attestee` (et non contestées) sont écrites comme faits d'appui :
      inclusion_k/5, lexicalisation_k/7, hierarchie_documentaire_k/4, alias_k/5, distincts_k/5.
    Toute autre relation (proposée, contestée, rejetée) est écrite comme fait de qualification, `sans_appui_k/6`, avec la
    nature de ce qu'elle ne fonde pas : connaissance_non_attestee, connaissance_contestee ou rejet. Rien de proposé
    n'établit quoi que ce soit.

    La règle de passage de l'hyperonymie vers l'inclusion : l'hyperonymie nominale de WordNet 3.0, hors instances, vaut
    inclusion. Elle est une connaissance qualifiée : elle ne s'applique que si son statut effectif est `attestee`. Le fait
    compilé cite la règle qui l'a fait passer. Une hiérarchie documentaire (`gvp:broader*`) n'y passe jamais ;
    l'instance de WordNet (@i) non plus.

    Le compilateur est une fonction des termes de k.pl : le chargeur du noyau (connaissances_k.pl) le rappelle sur les termes
    qu'il relit, avec le même code, et refuse une vue compilée qui diffère (INV-C3, § 6.3). Les termes qu'il produit sont ceux de
    foncteurs_compiles/1.

    Les écritures sont atomiques (ecrire_atomique/4) : un fichier temporaire dans le dossier, relu et vérifié avec
    lire_k.pl (même liste de foncteurs), puis renommé.  */
:- module(compiler, [ compiler/3, ecrire_atomique/4, foncteurs_compiles/1 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(assoc)).
:- use_module(library(readutil)).
:- use_module(cle_noyau, []).
:- use_module(commun_k).
:- use_module(format_k).
:- use_module(lire_k).
:- use_module(flux).
:- use_module(cles).

%!  foncteurs_compiles(-Foncteurs)  les faits que le compilateur produit (et que le chargeur recalcule)
foncteurs_compiles([ mode_k/1, inclusion_k/5, postulat_retenu_k/2, lexicalisation_k/7, mot_retenu_k/4, hierarchie_documentaire_k/4,
                     individu_k/3, cle_ambigue_k/3, alias_k/5, distincts_k/5, distinction_individus_k/5, sans_appui_k/6 ]).

%!  compiler(+Cfg, +Termes, -Compile)
%   Termes : entrées, concepts, relations, alignements, qualifications, jugements, règles, individus, postulats...
compiler(Cfg, Termes, Compile) :-
    memberchk(k_nomme(_, _, _, PostulatsDeclares, _, Mode), Cfg),
    (   mode_k(Mode) -> true ; throw(error(k_lecture('INV-C3', mode(Mode), 'mode de compilation inconnu'), _)) ),
    environnement(Termes, Env), Env = env(QA, _),
    % --- la règle de passage, et son domaine --------------------------------------------------------------------------
    cfg_valeur(Cfg, pivot, Pivot),
    domaine_de_la_regle(Termes, Pivot, Domaine),
    findall(Inc-HorsDomaine,
            ( member(regle_passage(RId, _, _, _, hyperonymie, inclusion, _), Termes),
              appui_permis(RId, Env),
              member(relation(Rel, hyperonymie, [A, B], lecture, ressource_externe, Prov), Termes),
              appui_permis(Rel, Env),
              (   dans_le_domaine(Domaine, A, B)
              ->  Inc = inclusion_k(A, B, RId, Rel, Prov), HorsDomaine = non
              ;   Inc = rien, HorsDomaine = oui ) ),
            IncDs),
    findall(I, ( member(I-non, IncDs) ), Incs0), sort(Incs0, Incs),
    aggregate_all(count, member(_-oui, IncDs), NHors), compter(compiler_hyperonymies_hors_domaine, NHors),
    % une règle de passage attestée qui ne s'applique à aucune relation (ou dont le couple d'espèces n'est pas pris en charge :
    % seule `hyperonymie -> inclusion` l'est) est rapportée : compte, puis avertissement du manifeste et du rapport
    findall(R0, ( member(regle_passage(R0, _, _, _, _, _, _), Termes), appui_permis(R0, Env),
                  \+ memberchk(inclusion_k(_, _, R0, _, _), Incs) ), SansApplication),
    length(SansApplication, NSA),
    (   NSA > 0 -> compter(compiler_regle_sans_application, NSA) ; true ),
    % --- les postulats de référence : complets, déclarés par le K nommé, jamais autrement (INV-P1) ---------------------
    findall(p(A, B, PostId, P, Rel, Prov),
            ( member(relation(Rel, inclusion, [A, B], redaction, postulat_reference, Prov), Termes),
              Prov = prov(_, bloc(P), _), memberchk(P, PostulatsDeclares),
              member(Po, Termes), Po = postulat(P, _, _, _, _, _), postulat_complet(Po),
              format(atom(PostId), 'postulat:~w', [P]) ),
            Post0),
    sort(Post0, Post),
    % --- les lexicalisations : l'inventaire de sens de chaque clé (§ 7.1, règle 2) -----------------------------------
    lexicalisations(Termes, Env, Lex, Retenus),
    % un postulat qui porte sur une clé retenue est retenu avec elle (§ 7.1, règle 3) : le masquage des sens du mot rendrait sinon
    % la conclusion portée par l'atome du mot plus forte que le § 3.4
    findall(Cle, member(mot_retenu_k(_, Cle, _, _), Retenus), CR0), sort(CR0, ClesRetenues),
    findall(inclusion_k(A, B, PostId, Rel, Prov),
            ( member(p(A, B, PostId, _, Rel, Prov), Post), \+ postulat_sur_cle_retenue(A, B, ClesRetenues, _) ),
            IncPost0),
    sort(IncPost0, IncPost),
    findall(postulat_retenu_k(P, Cs),
            ( member(p(A, B, _, P, _, _), Post), postulat_sur_cle_retenue(A, B, ClesRetenues, Cs) ),
            PostRet0),
    sort(PostRet0, PostRet),
    length(PostRet, NPR), compter(compiler_postulats_retenus, NPR),
    % --- la hiérarchie documentaire, attestée comme telle, jamais comme inclusion ------------------------------------
    findall(hierarchie_documentaire_k(E, P, Rel, Prov),
            ( member(relation(Rel, hierarchie_documentaire, [E, P, _], lecture, ressource_externe, Prov), Termes),
              appui_permis(Rel, Env) ),
            Hd0),
    sort(Hd0, Hd),
    % --- les individus : clés, alias, distinctions -----------------------------------------------------------------
    individus_k(Cfg, Termes, Env, IndsK, Ambigues, Alias, Distincts, DistInd),
    % --- ce qui n'est pas un appui : la qualification, pour la trace ---------------------------------------------------
    findall(sans_appui_k(Rel, Esp, Args, Statut, Etat, Nature),
            ( member(relation(Rel, Esp, Args, _, ressource_externe, _), Termes),
              get_assoc(Rel, QA, qualification(Rel, Statut, Etat, _, _)),
              \+ appui_permis(Rel, Env),
              nature_sans_appui(Statut, Etat, Nature) ),
            Sa0),
    sort(Sa0, Sa),
    length(Sa, NSa), compter(compiler_sans_appui, NSa),
    length(Incs, NI), length(Lex, NL), length(Hd, NH), length(Retenus, NR),
    compter(compiler_inclusions, NI), compter(compiler_lexicalisations, NL), compter(compiler_hierarchie_documentaire, NH),
    compter(compiler_mots_retenus, NR),
    append([[mode_k(Mode)], Incs, IncPost, PostRet, Lex, Retenus, Hd, IndsK, Ambigues, Alias, Distincts, DistInd, Sa], Compile).

% les clés d'un postulat sont celles de ses deux atomes ; il est retenu si l'une est une clé retenue
postulat_sur_cle_retenue(A, B, ClesRetenues, Cs) :-
    findall(K, ( member(X, [A, B]), atom(X), cle_recherche(X, K), memberchk(K, ClesRetenues) ), Cs0), sort(Cs0, Cs), Cs \== [].

qualifs(Termes, Qs) :- findall(Q, ( member(Q, Termes), Q = qualification(_, _, _, _, _) ), Qs).
% l'environnement des statuts : les qualifications et les jugements, indexés (un prédicat à part : leurs listes intermédiaires meurent avec lui)
environnement(Termes, env(QA, JA)) :-
    qualifs(Termes, Qs),
    maplist(paire_q, Qs, PQs), assoc_derniere_gagne(PQs, QA),
    findall(J, ( member(J, Termes), J = jugement(_, _, _, _, _, _, _, _, _, _) ), Jugs),
    maplist(paire_j, Jugs, PJs), assoc_derniere_gagne(PJs, JA).

paire_q(Q, Rel-Q) :- Q = qualification(Rel, _, _, _, _).
paire_j(J, Id-J) :- J = jugement(Id, _, _, _, _, _, _, _, _, _).

%!  assoc_derniere_gagne(+Paires, -Assoc)
%   L'arbre des paires Clé-Valeur ; si une clé revient, la dernière valeur l'emporte (comme des put_assoc/4 successifs). Les
%   put_assoc/4 d'un foldl/4 sur des centaines de milliers de clés gardent chaque version intermédiaire de l'arbre tant que le foldl
%   n'est pas fini (une pile globale de plusieurs Go) : un tri stable puis la construction de l'arbre d'un coup, sans version perdue.
assoc_derniere_gagne(Paires, Assoc) :-
    keysort(Paires, Triees), derniere_de_chaque_cle(Triees, Uniques), list_to_assoc(Uniques, Assoc).
derniere_de_chaque_cle([], []).
derniere_de_chaque_cle([K-V|T], R) :- derniere_de_chaque_cle_(T, K, V, R).
derniere_de_chaque_cle_([], K, V, [K-V]).
derniere_de_chaque_cle_([K2-V2|T], K, V, R) :-
    (   K2 == K -> derniere_de_chaque_cle_(T, K, V2, R)
    ;   R = [K-V|R1], derniere_de_chaque_cle_(T, K2, V2, R1)
    ).

%!  appui_permis(+Relation, +Env)  (INV-C3, INV-Q1)
%   Le statut effectif est `attestee` et non contesté, et il est fondé sur des jugements recevables : source nommée, méthode
%   nommée. Une attestation non recevable ne fonde aucun appui.
appui_permis(Rel, env(QA, JA)) :-
    get_assoc(Rel, QA, qualification(Rel, attestee, normal, Eff, _)),
    forall(member(Id, Eff), ( get_assoc(Id, JA, J), jugement_recevable(J) )).

% le domaine de la règle de passage : l'hyperonymie nominale de la ressource pivot (WordNet 3.0), dans sa version déclarée,
% hors instances (l'espèce `instance` ne passe jamais) : les deux extrémités sont des concepts nominaux du pivot.
% Un index calculé une fois (les versions déclarées du pivot, et les couples (concept, version) nominaux) : le parcours de tous les
% termes pour chaque hyperonymie serait quadratique.
domaine_de_la_regle(Termes, Pivot, domaine(Versions, Idx)) :-
    findall(V, member(ressource(Pivot, V, _, _, _, _), Termes), Versions),
    findall((A-V)-n, ( member(concept(A, Pivot, V, _, AA), Termes), memberchk(categorie-n, AA) ), P0),
    sort(P0, P1), list_to_assoc(P1, Idx).

dans_le_domaine(domaine(Versions, Idx), A, B) :-
    member(V, Versions), get_assoc(A-V, Idx, _), get_assoc(B-V, Idx, _), !.

nature_sans_appui(rejetee, _, rejet) :- !.
nature_sans_appui(_, contestee, connaissance_contestee) :- !.
nature_sans_appui(_, _, connaissance_non_attestee).

% --- les lexicalisations --------------------------------------------------------------------------------------------------
% L'inventaire d'une clé de recherche (SPECIFICATION_K.md, § 7.1, règle 2) est l'ensemble de ses sens dans toutes les ressources lues
% EN ENTIER, toutes langues confondues :
%   - ses lexicalisations (WordNet, WOLF, DBnary, AAT), hormis celles dont le statut effectif est `rejetee` ;
%   - ses sens HORS de l'extrait (sens_ouvert_k : une ligne de WOLF, un synset de WordNet, un concept de l'AAT hors du sous-arbre) ;
%   - chaque sens d'une entrée DBnary, compté pour lui-même : un sens qu'aucune lexicalisation non rejetée ne couvre est un sens
%     ouvert (« licorne » a quatre sens, une entrée « Lion » de nom propre n'en a aucun aligné). Les entrées de traduction ne sont pas
%     des sens : ce sont des preuves du pivot. Seules les entrées nominales comptent pour la catégorie n.
%   - Si tous les sens sont attestés (sur des jugements recevables, sans contestation) : chaque lexicalisation attestée est un appui
%     (lexicalisation_k, avec sa langue, règle 5).
%   - Si un seul est proposé, contesté ou ouvert : la clé n'a AUCUN sens visible. Elle est un fait de qualification, mot_retenu_k,
%     avec ses sens attestés et non attestés ; elle ne fonde rien, ni positif ni négatif, et elle est comptée au rapport.
lexicalisations(Termes, Env, Lex, Retenus) :-
    setup_call_cleanup(indexer_entrees(Termes),
                       lexicalisations_(Termes, Env, Lex, Retenus),
                       retractall(ei(_, _, _, _, _, _, _))).

lexicalisations_(Termes, Env, Lex, Retenus) :-
    groupes_de_lexicalisations(Termes, Env, Groupes),
    sens_ouverts(Termes, Env, Ouverts),
    pairs_keys(Groupes, ClesLx), pairs_keys(Ouverts, ClesOu), append(ClesLx, ClesOu, ClesTous0), sort(ClesTous0, ClesTous),
    % les groupes par clé, indexés (la recherche de chaque clé dans les listes entières serait quadratique) ; Ouverts est trié
    list_to_assoc(Groupes, GA), group_pairs_by_key(Ouverts, OGroupes), list_to_assoc(OGroupes, OA),
    inventaires(ClesTous, GA, OA, LL, Retenus, NPl),
    append(LL, Lex0), sort(Lex0, Lex),
    compter(compiler_cles_plusieurs_langues, NPl),
    aggregate_all(count, member(_-_, Ouverts), NO), compter(compiler_sens_ouverts, NO).

% l'inventaire de chaque clé, dans l'ordre des clés : les lexicalisations des clés visibles (une liste par clé), les mots retenus, et le
% nombre de clés qui ont des sens dans plusieurs langues. Une seule récursion, sans la liste intermédiaire des `res/3` copiée deux fois
% par des findall/3 (sur les clés de toutes les ressources entières, c'était le pic de mémoire du compilateur).
% (par lots, avec un ramasse-miettes explicite entre deux lots : sur des centaines de milliers de clés, le déclenchement automatique laisse la
% pile se remplir de déchets jusqu'à sa borne puis lève une erreur de pile alors que les données vivantes n'en tiennent que la moitié)
inventaires(Cles, GA, OA, LL, Retenus, NPl) :- inventaires_par_lots(Cles, GA, OA, 0, NPl, LL, Retenus).

inventaires_par_lots([], _, _, N, N, [], []) :- !.
inventaires_par_lots(Cles, GA, OA, N0, N, LL, Retenus) :-
    (   length(Lot, 25000), append(Lot, Reste, Cles) -> true ; Lot = Cles, Reste = [] ),
    garbage_collect,
    inventaires(Lot, GA, OA, 0, NL, LL1, Ret1),
    N1 is N0 + NL,
    append(LL1, LL2, LL), append(Ret1, Ret2, Retenus),
    inventaires_par_lots(Reste, GA, OA, N1, N, LL2, Ret2).
inventaires([], _, _, N, N, [], []).
inventaires([Cle|Cles], GA, OA, N0, N, LL, Retenus) :-
    ( get_assoc(Cle, GA, Ls) -> true ; Ls = [] ),
    ( get_assoc(Cle, OA, Os) -> true ; Os = [] ),
    inventaire(Cle, Ls, Os, res(LexK, Ms, Mix)),
    (   Mix == plusieurs -> N1 is N0 + 1 ; N1 = N0 ),
    LL = [LexK|LL1], append(Ms, Retenus1, Retenus),
    inventaires(Cles, GA, OA, N1, N, LL1, Retenus1).

% L'index des entrées par identité e(R,V,I) -> info(Forme, Cle, Langue, Sens), où Sens est [sens-Ss] pour une entrée qui déclare ses sens
% (DBnary) et [] sinon : seuls ces sens sont consultés plus loin. Il est dans la base de clauses (ei/7, indexée sur l'identité) et non
% sur la pile : sur les ressources entières, il y a plus d'un million d'entrées, et la pile (bornée) n'a pas la place de cet index à
% côté des termes de K. Si une identité revient, la dernière entrée l'emporte.
:- dynamic ei/7.
indexer_entrees(Termes) :-
    retractall(ei(_, _, _, _, _, _, _)),
    forall(( member(E, Termes), E = entree(R, V, I, F, _, A) ),
           (   cle_de_l_entree(E, K),
               ( memberchk(langue-L0, A) -> L = L0 ; L = inconnue ),
               ( memberchk(sens-Ss, A) -> Sn = [sens-Ss] ; Sn = [] ),
               retractall(ei(R, V, I, _, _, _, _)),
               assertz(ei(R, V, I, F, K, L, Sn)) )).

info_entree(R, V, I, info(F, K, L, Sn)) :- ei(R, V, I, F, K, L, Sn), !.

% les lexicalisations non rejetées, par clé : [Cle-[lx(Concept, Relation, Forme, Langue, Prov, Classe)...]...]
groupes_de_lexicalisations(Termes, Env, Groupes) :-
    findall(Cle-lx(C, Rel, Forme, Langue, Prov, Cls),
            ( member(relation(Rel, lexicalisation, [E, C], _, ressource_externe, Prov), Termes),
              E = e(R, V, I), info_entree(R, V, I, info(Forme, Cle, Langue, _)),
              classe(Rel, Env, Cls), Cls \== rejetee ),
            CLx0),
    keysort(CLx0, CLx), group_pairs_by_key(CLx, Groupes).

classe(Rel, Env, Cls) :-
    Env = env(QA, _),
    get_assoc(Rel, QA, qualification(Rel, Statut, Etat, _, _)),
    (   appui_permis(Rel, Env) -> Cls = attestee
    ;   Etat == contestee -> Cls = contestee
    ;   Statut == rejetee -> Cls = rejetee
    ;   Cls = proposee
    ).

% les sens ouverts, par clé : Cle-ouvert(Id, Langue)
sens_ouverts(Termes, Env, Ouverts) :-
    findall(Cle-ouvert(Id, Langue), member(sens_ouvert_k(_, Cle, _, Langue, Id, _), Termes), Hors),
    index_lexicalisations(Termes, Idx),
    findall(Cle-ouvert(S, fr), sens_dbnary_ouvert(Termes, Idx, Env, Cle, S), Db),
    append(Hors, Db, Os0), sort(Os0, Ouverts).

% L'index des lexicalisations par entrée : e(R,V,I) -> [Relation-Concept] (les relations de lexicalisation d'une ressource externe
% dont le premier argument est cette entrée), et des alignements : e(R,V,I)-Concept -> [Via]. Sans eux, chaque entrée DBnary
% parcourrait tous les termes de K (quadratique).
index_lexicalisations(Termes, idx(Rels, Als)) :-
    findall(e(R, V, I)-(Rel-C), member(relation(Rel, lexicalisation, [e(R, V, I), C], _, ressource_externe, _), Termes), P0),
    keysort(P0, P1), group_pairs_by_key(P1, P2), list_to_assoc(P2, Rels),
    findall((e(R, V, I)-C)-Via, member(alignement(_, R, V, I, _, _, C, _, _, Via), Termes), Q0),
    keysort(Q0, Q1), group_pairs_by_key(Q1, Q2), list_to_assoc(Q2, Als).

% un sens d'une entrée DBnary nominale (non une traduction) que ne couvre aucune lexicalisation non rejetée de cette entrée.
% Une entrée sans aucun sens déclaré compte pour un sens ouvert si aucune lexicalisation non rejetée ne la porte.
sens_dbnary_ouvert(Termes, idx(Rels, AlIdx), Env, Cle, Sens) :-
    member(entree(R, V, I, _, _, A), Termes), \+ memberchk(traduction_de-_, A), memberchk(sens-Ss, A),
    ( memberchk(categorie-Cat, A) -> memberchk(Cat, [noun, properNoun, inconnue]) ; true ),
    info_entree(R, V, I, info(_, Cle, _, _)),
    (   get_assoc(e(R, V, I), Rels, RCs) -> true ; RCs = [] ),
    findall(C-Via,
            ( member(Rel-C, RCs),
              classe(Rel, Env, Cls), Cls \== rejetee,
              get_assoc(e(R, V, I)-C, AlIdx, Vias), member(Via, Vias) ),
            Alignes),
    (   Ss == []
    ->  Alignes == [], Sens = I
    ;   findall(S, ( member(_-Via, Alignes), member(T, Via),
                     info_entree(R, V, T, info(_, _, _, At)), memberchk(sens-Sts, At), member(S, Sts) ),
                Couverts),
        member(Sens, Ss), \+ memberchk(Sens, Couverts)
    ).

% inventaire(+Cle, +Lexicalisations, +SensOuverts, -res(LexicalisationsK, MotsRetenus, une|plusieurs))
% MotsRetenus : [] si tout l'inventaire est attesté, sinon un mot_retenu_k par catégorie que l'inventaire de la clé contient (une
% seule, `n`, dans un K de noms : celui de la verticale). L'inventaire est celui de la CLÉ, toutes catégories confondues (§ 7.1,
% règle 2 : « l'ensemble de ses lexicalisations ») : un verbe proposé retient aussi les noms attestés de la même clé, dans chaque
% catégorie qui en a un sens, et jamais l'inverse.
inventaire(Cle, Ls, Os, res(LexK, Retenus, Mix)) :-
    findall(L, member(lx(_, _, _, L, _, _), Ls), Lgs0), findall(L, member(ouvert(_, L), Os), Lgo), append(Lgs0, Lgo, Lgs1), sort(Lgs1, Lgs),
    ( Lgs = [_, _|_] -> Mix = plusieurs ; Mix = une ),
    findall(C, member(lx(C, _, _, _, _, attestee), Ls), Att0), sort(Att0, Att),
    findall(C, ( member(lx(C, _, _, _, _, Cl), Ls), Cl \== attestee ), Non0),
    findall(Id, member(ouvert(Id, _), Os), Op), append(Non0, Op, Non1), sort(Non1, Non),
    (   Non == []
    ->  Retenus = [],
        findall(lexicalisation_k(C, Cat, Cle, Forme, Langue, Rel, Prov),
                ( member(lx(C, Rel, Forme, Langue, Prov, attestee), Ls), categorie_du_concept(C, Cat) ), LexK0),
        sort(LexK0, LexK)
    ;   findall(Cat, ( ( member(C, Att) ; member(C, Non) ), categorie_du_concept(C, Cat) ), Cats0), sort(Cats0, Cats),
        findall(mot_retenu_k(Cat, Cle, Att, Non), member(Cat, Cats), Retenus), LexK = []
    ).

% la catégorie du noyau d'un identifiant de sens : le suffixe d'un concept WordNet (`wn30:00001740-v` : v, a, n), `n` pour tout autre
% (l'AAT, un sens de DBnary, un concept nominal)
categorie_du_concept(C, Cat) :-
    (   atom(C), atom_concat('wn30:', Reste, C), sub_atom(Reste, _, 1, 0, P), memberchk(P, [n, v, a]) -> Cat = P ; Cat = n ).

% --- les individus -----------------------------------------------------------------------------------------------------
% Une clé est ambiguë si plusieurs individus de K la portent, ou si elle est aussi la clé du noyau d'une forme d'origine d'une
% ressource importée (un nom commun, un nom de lieu, un nom propre de WordNet, de WOLF, de DBnary, un libellé de l'AAT) : un
% alias ou une distinction portent sur des CLÉS dans l'interface du noyau, et le noyau ferme l'alias sur les clés (§ 7.1, règle 4).
individus_k(_Cfg, Termes, Env, IndsK, Ambigues, Alias, Distincts, DistInd) :-
    findall(individu_k(Id, Noms, Cles),
            ( member(individu(Id, _, Noms), Termes), maplist(cle_noyau:cle_de_nom, Noms, Cles0), sort(Cles0, Cles) ),
            IndsK),
    findall(C-I, ( member(individu_k(I, _, Cs), IndsK), member(C, Cs) ), CI0), sort(CI0, CI),
    group_pairs_by_key(CI, Gs),
    (   Gs == []
    ->  CR = []           % aucun individu : aucune clé à rendre ambiguë (et la clé du noyau de chaque forme n'est pas calculée pour rien)
    ;   findall(C-R, ( member(entree(R, _, _, F, _, _), Termes), atom(F), cle_noyau:cle_de_nom(F, C) ), CR1),
        % les sens hors de l'extrait comptent aussi : un lemme qu'une ressource lue en entier porte hors de l'extrait rend la clé ambiguë
        findall(C-R, ( member(sens_ouvert_k(R, _, F, _, _, _), Termes), atom(F), cle_noyau:cle_de_nom(F, C) ), CR2),
        append(CR1, CR2, CR0), sort(CR0, CR)
    ),
    findall(cle_ambigue_k(C, Is, Causes),
            ( member(C-Is, Gs),
              findall(Ca, ( ( Is = [_, _|_], Ca = individus_de_k ) ; member(C-R, CR), Ca = lemme(R) ), Causes0),
              sort(Causes0, Causes), Causes \== [] ),
            Ambigues),
    findall(alias_k(C1, C2, Src, Rel, Prov),
            ( member(relation_individus_k(Nom, alias, I1, I2, Src), Termes),
              member(relation(Rel, alias, [I1, I2], _, _, Prov), Termes), Prov = prov(_, bloc(Nom), _),
              appui_permis(Rel, Env),
              paire_de_cles(IndsK, Ambigues, I1, I2, C1, C2, emise) ),
            Alias0), sort(Alias0, Alias),
    findall(distincts_k(C1, C2, Src, Rel, Prov),
            ( member(relation_individus_k(Nom, distinction, I1, I2, Src), Termes),
              member(relation(Rel, distinction, [I1, I2], _, _, Prov), Termes), Prov = prov(_, bloc(Nom), _),
              appui_permis(Rel, Env),
              paire_de_cles(IndsK, Ambigues, I1, I2, C1, C2, emise) ),
            Dist0), sort(Dist0, Distincts),
    findall(distinction_individus_k(I1, I2, Src, Rel, Prov),
            ( member(relation_individus_k(Nom, distinction, I1, I2, Src), Termes),
              member(relation(Rel, distinction, [I1, I2], _, _, Prov), Termes), Prov = prov(_, bloc(Nom), _),
              appui_permis(Rel, Env) ),
            DistInd0), sort(DistInd0, DistInd),
    % ce qui n'est pas émis sur les clés est compté, jamais perdu : par clé ambiguë, et par cause (lemme d'une ressource)
    findall(x, ( member(relation_individus_k(Nom, Esp, I1, I2, _), Termes), memberchk(Esp, [alias, distinction]),
                 member(relation(Rel, Esp, [I1, I2], _, _, prov(_, bloc(Nom), _)), Termes), appui_permis(Rel, Env),
                 once(paire_de_cles(IndsK, Ambigues, I1, I2, _, _, _Etat0)), \+ paire_de_cles(IndsK, Ambigues, I1, I2, _, _, emise) ), Bloques),
    length(Bloques, NB), compter(compiler_alias_distinctions_bloques_cle_ambigue, NB),
    findall(x, ( member(relation_individus_k(Nom, Esp, I1, I2, _), Termes), memberchk(Esp, [alias, distinction]),
                 member(relation(Rel, Esp, [I1, I2], _, _, prov(_, bloc(Nom), _)), Termes), appui_permis(Rel, Env),
                 once(paire_de_cles(IndsK, Ambigues, I1, I2, _, _, bloquee_par_lemme)) ), BL),
    length(BL, NBL), compter(compiler_alias_distinctions_bloques_par_un_lemme, NBL),
    findall(x, ( member(relation_individus_k(_, Esp, I1, I2, _), Termes), memberchk(Esp, [alias, distinction]),
                 \+ paire_de_cles(IndsK, Ambigues, I1, I2, _, _, emise) ), NonEm),
    length(NonEm, NN), compter(compiler_relations_d_individus_sans_cle_emise, NN).

% une paire de clés distinctes de deux individus, chacune non ambiguë : l'alias ou la distinction est émis sur les clés
paire_de_cles(IndsK, Ambigues, I1, I2, C1, C2, emise) :-
    member(individu_k(I1, _, Cs1), IndsK), member(individu_k(I2, _, Cs2), IndsK),
    member(C1, Cs1), member(C2, Cs2), C1 \== C2,
    \+ ambigue(Ambigues, C1, _), \+ ambigue(Ambigues, C2, _).
% une paire dont l'une des clés est ambiguë : rien n'est émis ; la cause dit si un lemme d'une ressource importée en est la raison
paire_de_cles(IndsK, Ambigues, I1, I2, C1, C2, Etat) :-
    Etat \== emise,
    member(individu_k(I1, _, Cs1), IndsK), member(individu_k(I2, _, Cs2), IndsK),
    member(C1, Cs1), member(C2, Cs2), C1 \== C2,
    (   ambigue(Ambigues, C1, Ca) ; ambigue(Ambigues, C2, Ca) ),
    (   memberchk(lemme(_), Ca) -> Etat = bloquee_par_lemme ; Etat = bloquee ).

ambigue(Ambigues, C, Causes) :- member(cle_ambigue_k(C, _, Causes), Ambigues).

% --- l'écriture atomique ------------------------------------------------------------------------------------------------
%!  ecrire_atomique(+Dossier, +NomFichier, +Schema, +Termes)
%   Écrit dans un fichier temporaire du même dossier, relit avec lire_k (mêmes foncteurs) et vérifie que la relecture
%   donne les mêmes termes (l'aller-retour, § 6.3), puis renomme. Une sortie à moitié écrite n'existe jamais sous son nom.
ecrire_atomique(Dossier, Nom, Schema, Termes) :-
    directory_file_path(Dossier, Nom, Final),
    atom_concat(Final, '.tmp', Tmp),
    setup_call_cleanup(open(Tmp, write, S, [encoding(utf8)]),
                       forall(member(T, Termes), ecrire_terme(S, T)),
                       close(S)),
    (   fichier_egal_aux_termes(Tmp, Schema, Termes) -> true
    ;   delete_file(Tmp),
        throw(error(k_lecture('INV-C2', fichier(Final), aller_retour_different), _))
    ),
    rename_file(Tmp, Final).
