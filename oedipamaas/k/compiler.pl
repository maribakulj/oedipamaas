:- encoding(utf8).
/*  K4, compiler (docs/SPECIFICATION_K.md, § 1, § 3.4, § 6.3 ; docs/NOYAU_0_4.md, § 1 ; INV-C1, INV-C3, INV-K1, INV-X2). Cette opération n'écrit
    un fait comme appui que si son statut effectif et le mode le permettent, et chaque fait compilé porte sa provenance.

    Deux modes (NOYAU_0_4.md, § 1.4), lus dans le K nommé :
    - `attestees_seules` (mode conservateur de référence) : seuls les faits certains sont visibles ; un (langue, catégorie, clé) dont un sens est
      non attesté, contesté ou ouvert est un mot retenu (mot_retenu_k/5, PAR LANGUE : écart E1) : il garde ses sens attestés et ceux que fonde un
      postulat (NOYAU_0_4.md, point 10), perd les autres et tout exhaustif ; fondement_k/2 ne rend jamais une hypothèse ;
    - `complet` : toutes les relations non rejetées sont visibles, avec leur fondement ; un sens ouvert est le nœud ouvert(Id) (ouvert_k/6), sans
      aucun pas, jamais attesté, qui compte dans l'inventaire. Le rejet n'est compilé que comme trace (sans_appui_k/6).

    Les faits (NOYAU_0_4.md, § 1.1) sont sens(Langue, Cat, Cle, Concept), inclus(A, B) et exhaustif(sens(Langue, Cat, Cle)). Chaque fait visible a
    exactement un fondement, fondement_k(Fait, Fondement) (INV-K1), calculé par la règle du § 1.2 sur les relations qui le portent :
    `attestee` si l'une l'atteste et qu'aucune n'est contestée ou rejetée ; `connaissance_contestee` si l'une est contestée, ou si l'une est attestée
    et une autre rejetée ; `connaissance_non_attestee` sinon ; invisible si toutes sont rejetées. Un fait que porte aussi un postulat complet du K nommé
    a pour fondement ce postulat, sauf si une relation l'atteste (le contrat est muet : cette lecture est déclarée dans NOYAU_0_4.md et le README).

    Les appuis par relation gardent leur forme (lexicalisation_k/7, inclusion_k/5) : un par relation visible dans le mode ; ils ne sont écrits que pour
    un fait visible. La règle de passage de l'hyperonymie vers l'inclusion : l'hyperonymie nominale de WordNet 3.0, hors instances, vaut inclusion.
    Elle est une connaissance qualifiée : en `attestees_seules` elle ne s'applique que si son statut effectif est `attestee` ; en `complet` (décision de l'orchestrateur du 07/12, NOYAU_0_4.md, § 1.2) elle s'applique tant qu'elle n'est pas rejetée, et le fondement de l'inclusion est la conjonction des statuts de la relation et de la règle (voir regle_de_passage_utilisable/5). Une hiérarchie documentaire (`gvp:broader*`)
    n'y passe jamais ; l'instance de WordNet (@i) non plus. L'exhaustivité (§ 1.3) vient d'une relation d'espèce `exhaustivite` jugée comme toute
    relation, d'un postulat du K nommé, ou d'une règle d'exhaustivité attestée (ressource, langue) ; jamais de l'importation d'une ressource. Une
    déclaration dont la liste ne vaut pas l'inventaire compilé n'est pas compilée (INV-X2 ; valider.pl la rapporte).

    Le lexique partiel (NOYAU_0_4.md, point 13) : la configuration dit si le périmètre du K nommé est restreint (config(perimetre_restreint, Booleen),
    obligatoire, recopiée dans le terme perimetre_restreint_k/1 de k.pl) ; s'il l'est, le compilateur émet lexique_partiel_k(L) pour chaque langue que le
    noyau traite (protocole:langues/1), même sans fait dans le K, et K:lexique_partiel/1 en est la lecture. Aucune valeur par défaut : une configuration qui ne le dit pas est refusée.

    Le compilateur est une fonction des termes de k.pl : le chargeur du noyau (connaissances_k.pl) le rappelle sur les termes qu'il relit, avec le même
    code, et refuse une vue compilée qui diffère (INV-C3, § 6.3). Les termes qu'il produit sont ceux de foncteurs_compiles/1.

    Les écritures sont atomiques (ecrire_atomique/4) : un fichier temporaire dans le dossier, relu et vérifié avec lire_k.pl (même liste de
    foncteurs), puis renommé.  */
:- module(compiler, [ compiler/3, ecrire_atomique/4, foncteurs_compiles/1 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(assoc)).
:- use_module(library(ordsets)).
:- use_module(library(readutil)).
:- use_module(cle_noyau, []).
:- use_module(commun_k).
:- use_module(format_k).
:- use_module(lire_k).
:- use_module(flux).
:- use_module(cles).
:- use_module('../socle/protocole', [langues/1]).

%!  foncteurs_compiles(-Foncteurs)  les faits que le compilateur produit (et que le chargeur recalcule)
foncteurs_compiles([ mode_k/1, lexique_partiel_k/1, inclusion_k/5, postulat_retenu_k/2, lexicalisation_k/7, mot_retenu_k/5, ouvert_k/6, exhaustif_k/4, fondement_k/2,
                     hierarchie_documentaire_k/4, individu_k/3, designe_k/4, exhaustif_designe_k/3, cle_ambigue_k/3, alias_k/5, distincts_k/5, distinction_individus_k/5,
                     sans_appui_k/6 ]).

%!  compiler(+Cfg, +Termes, -Compile)
%   Termes : entrées, concepts, relations, alignements, qualifications, jugements, règles, individus, postulats...
compiler(Cfg, Termes, Compile) :-
    memberchk(k_nomme(_, _, _, PostulatsDeclares, Perimetre, Mode), Cfg),
    (   mode_k(Mode) -> true ; throw(error(k_lecture('INV-C3', mode(Mode), 'mode de compilation inconnu'), _)) ),
    environnement(Termes, Env), Env = env(QA, _),
    cfg_valeur(Cfg, pivot, Pivot),
    cfg_typee(Cfg, perimetre_restreint, boolean, Restreint),
    % --- les lexicalisations : l'inventaire de sens de chaque (langue, clé), les faits sens/4 et leurs fondements (§ 1.2, § 1.4) ------------------------
    lexicalisations(Termes, Env, Mode, Perimetre, Lex, OuvK, Retenus, FondSens, Inv),
    % un postulat qui porte sur une clé retenue est retenu avec elle (§ 7.1, règle 3) : le masquage des sens du mot rendrait sinon
    % la conclusion portée par l'atome du mot plus forte que le § 3.4
    findall(Cle, member(mot_retenu_k(_, _, Cle, _, _), Retenus), CR0), sort(CR0, ClesRetenues),
    % --- les inclusions : la règle de passage, les postulats -----------------------------------------------------------------------------
    inclusions(Termes, Env, Mode, Perimetre, Pivot, PostulatsDeclares, ClesRetenues, Incs, PostRet, FondInc),
    % --- l'exhaustivité (§ 1.3) ------------------------------------------------------------------------------------------------------------
    exhaustivites(Termes, Env, Mode, Perimetre, PostulatsDeclares, Retenus, Inv, ExhK, FondExh),
    % --- la hiérarchie documentaire, attestée comme telle, jamais comme inclusion ------------------------------------------------------
    findall(hierarchie_documentaire_k(E, P, Rel, Prov),
            ( member(relation(Rel, hierarchie_documentaire, [E, P, _], lecture, ressource_externe, Prov), Termes),
              appui_permis(Rel, Env) ),
            Hd0),
    sort(Hd0, Hd),
    % --- les individus : clés, alias, distinctions -----------------------------------------------------------------------------------
    individus_k(Cfg, Termes, Env, Perimetre, IndsK, Ambigues, DesK, Alias, Distincts, DistInd, FondInd),
    % --- l'exhaustivité des désignations (§ 6, P5, Q2) : d'une source déclarée seulement ; aucune n'est déclarée aujourd'hui, rien n'est émis -------
    exhaustivites_designation(Termes, Env, Mode, Perimetre, PostulatsDeclares, DesK, ExhDK, FondExhD),
    % --- ce qui n'est pas un appui : la qualification, pour la trace ------------------------------------------------------------------
    findall(Rel, ( member(inclusion_k(_, _, _, Rel, _), Incs) ; member(lexicalisation_k(_, _, _, _, _, Rel, _), Lex) ), Emis0),
    % Emis : arbre assoc (get_assoc, logarithmique) et non liste ordonnée (ord_memberchk, linéaire par appel : quadratique sur un K de ~600 000 faits)
    sort(Emis0, Emis1), ensemble_assoc(Emis1, Emis),
    findall(sans_appui_k(Rel, Esp, Args, Statut, Etat, Nature),
            ( member(relation(Rel, Esp, Args, _, ressource_externe, _), Termes),
              get_assoc(Rel, QA, qualification(Rel, Statut, Etat, _, _)),
              \+ appui_permis(Rel, Env), \+ get_assoc(Rel, Emis, _),
              nature_sans_appui(Statut, Etat, Nature) ),
            Sa0),
    sort(Sa0, Sa),
    length(Sa, NSa), compter(compiler_sans_appui, NSa),
    length(Incs, NI), length(Lex, NL), length(Hd, NH), length(Retenus, NR), length(OuvK, NOv),
    compter(compiler_inclusions, NI), compter(compiler_lexicalisations, NL), compter(compiler_hierarchie_documentaire, NH),
    compter(compiler_mots_retenus, NR), compter(compiler_sens_ouverts_visibles, NOv),
    append([FondSens, FondInc, FondExh, FondInd, FondExhD], Fond0), sort(Fond0, Fond),
    length(Fond, NF), compter(compiler_fondements, NF),
    % --- le lexique partiel (NOYAU_0_4.md, point 13) : un K à périmètre restreint le déclare pour chacune de ses langues --------------------------------
    lexique_partiel(Restreint, LexPartiel),
    length(LexPartiel, NLP), compter(compiler_lexique_partiel, NLP),
    append([[mode_k(Mode)], LexPartiel, Incs, PostRet, Lex, OuvK, Retenus, ExhK, ExhDK, Fond, Hd, IndsK, Ambigues, DesK, Alias, Distincts, DistInd, Sa], Compile).

%!  lexique_partiel(+Restreint, -LexiquePartiel)
%   Restreint vaut `true` : lexique_partiel_k(L) pour CHAQUE langue que le noyau traite (protocole:langues/1, la source qui fait autorité), qu'elle ait ou non
%   des faits dans le K : un K restreint sans aucun fait dans une langue rendrait sinon exhaustif le repli D20 de tous les mots de cette langue, la fermeture que
%   le point 13 de NOYAU_0_4.md interdit ; `false` : aucune.
lexique_partiel(false, []).
lexique_partiel(true, LexPartiel) :-
    protocole:langues(Ls0), sort(Ls0, Ls),
    findall(lexique_partiel_k(L), member(L, Ls), LexPartiel).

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

% la classe d'une relation, pour le fondement des faits qu'elle porte : attestee | contestee | rejetee | proposee
classe(Rel, Env, Cls) :-
    Env = env(QA, _),
    get_assoc(Rel, QA, qualification(Rel, Statut, Etat, _, _)),
    (   appui_permis(Rel, Env) -> Cls = attestee
    ;   Etat == contestee -> Cls = contestee
    ;   Statut == rejetee -> Cls = rejetee
    ;   Cls = proposee
    ).

% ce que chaque mode laisse voir : attestees_seules, les attestées ; complet, tout sauf les rejetées (le rejet n'est qu'une trace)
visible_selon(attestees_seules, attestee).
visible_selon(complet, Cls) :- Cls \== rejetee.

% un fondement visible dans le mode : attestees_seules ne rend jamais d'hypothèse
fondement_visible(complet, _).
fondement_visible(attestees_seules, attestee(_)).
fondement_visible(attestees_seules, postulat(_, _)).

% --- le fondement d'un fait (NOYAU_0_4.md, § 1.2) -------------------------------------------------------------------------------------------
% fondement_des(+Soutiens, +Env, +Conditions, +Mode, -Fondement) : échoue si le fait est invisible (toutes ses relations sont rejetées, et
% aucun postulat ni règle ne le porte). Soutiens : rel(Relation, Classe) | postulat(Id, Relation) | regle(IdRegle).
% Ordre : attestee > postulat > contestee > non_attestee. Une règle d'exhaustivité attestée vaut attestation.
fondement_des(Sups, Env, Cond, Mode, Fond) :-
    findall(C-R, member(rel(R, C), Sups), CRs),
    findall(P-R, member(postulat(P, R), Sups), PRs0), sort(PRs0, PRs),
    findall(G, member(regle(G), Sups), Gs0), sort(Gs0, Gs),
    pairs_keys(CRs, Cs0), sort(Cs0, Cs),
    (   ( memberchk(attestee, Cs) ; Gs \== [] ), \+ memberchk(contestee, Cs), \+ memberchk(rejetee, Cs)
    ->  cites(CRs, Mode, Env, RsC), findall(regle(G), member(G, Gs), RGs), append(RsC, RGs, Items0), sort(Items0, Items),
        jugements_cites(Items, Env, Jugs), Fond = attestee(prov_k(Items, Jugs))
    ;   PRs = [P-R|_]
    ->  Fond = postulat(P, prov_k([rel(R)], []))
    ;   ( memberchk(contestee, Cs) ; memberchk(attestee, Cs), memberchk(rejetee, Cs) )
    ->  cites_tout(CRs, Env, Items), jugements_cites(Items, Env, Jugs),
        Fond = hypothese(connaissance_contestee, prov_k(Items, Jugs), Cond)
    ;   memberchk(proposee, Cs)
    ->  cites(CRs, Mode, Env, Items), jugements_cites(Items, Env, Jugs),
        Fond = hypothese(connaissance_non_attestee, prov_k(Items, Jugs), Cond)
    ).

% les relations citées : celles qui sont des appuis visibles dans le mode
cites(CRs, Mode, _, Items) :-
    findall(rel(R), ( member(C-R, CRs), visible_selon(Mode, C) ), Is0), sort(Is0, Items).
% une relation contestée cite aussi les relations rejetées avec lesquelles elle se contredit
cites_tout(CRs, _, Items) :-
    findall(rel(R), member(_-R, CRs), Is0), sort(Is0, Items).

% les jugements effectifs des relations et des règles citées (ceux qui s'accordent, ou ceux qui se contredisent)
jugements_cites(Items, env(QA, _), Jugs) :-
    findall(J, ( member(It, Items), ( It = rel(R) ; It = regle(R) ), get_assoc(R, QA, qualification(R, _, _, Eff, _)), member(J, Eff) ), Js0),
    sort(Js0, Jugs).

% un sens ouvert : jamais attesté (§ 7.1 : « une telle entrée compte comme un sens ouvert, non attesté »)
fondement_ouvert(Ouvs, Cond, hypothese(connaissance_non_attestee, prov_k(Items, []), Cond)) :-
    findall(ouvert(R, I), member(ouv(I, R, _), Ouvs), Is0), sort(Is0, Items).

% --- les lexicalisations --------------------------------------------------------------------------------------------------
% L'inventaire d'un (langue, clé de recherche) (NOYAU_0_4.md, E1 ; SPECIFICATION_K.md, § 7.1, règle 2) est l'ensemble de ses sens dans toutes les
% ressources lues EN ENTIER, DANS CETTE LANGUE :
%   - ses lexicalisations (WordNet, WOLF, DBnary, AAT), hormis celles dont le statut effectif est `rejetee` ;
%   - ses sens HORS de l'extrait (sens_ouvert_k : une ligne de WOLF, un synset de WordNet, un concept de l'AAT hors du sous-arbre) ;
%   - chaque sens d'une entrée DBnary, compté pour lui-même : un sens qu'aucune lexicalisation non rejetée ne couvre est un sens
%     ouvert (« licorne » a quatre sens, une entrée « Lion » de nom propre n'en a aucun aligné). Les entrées de traduction ne sont pas
%     des sens : ce sont des preuves du pivot. Seules les entrées nominales comptent pour la catégorie n.
%   - La catégorie d'un groupe (langue, catégorie, clé) est celle du CONCEPT visé, lue sur son attribut `categorie` (le satellite `s` de WordNet
%     est déjà `a` à l'importation) : un verbe ou un adjectif de WordNet est dans son propre groupe, jamais mêlé au nom de même clé (NOYAU_0_4.md, E1 :
%     inventaires par langue, catégorie, clé). Un concept de l'AAT, thésaurus nominal, n'a pas d'attribut `categorie` : il vaut `n` (décision de
%     l'orchestrateur du 07/12 ; la spécification K ne le dit pas). Tout autre concept sans catégorie n'est PAS classé : ses lexicalisations (et ses sens
%     ouverts) sont comptés (compiler_lexicalisations_sans_categorie, compiler_sens_ouverts_sans_categorie) et n'entrent dans aucun groupe : aucun défaut
%     silencieux. Si la catégorie portée par l'entrée (quand la ressource la donne) diffère de celle du concept : signalement compté
%     (compiler_categorie_entree_differente_du_concept), jamais une correction.
%   - Chaque fait sens(Langue, Cat, Cle, Concept) a un fondement (§ 1.2). Mode attestees_seules : si un seul est hypothétique ou ouvert, le
%     (langue, clé) est retenu : mot_retenu_k/5 (fait de qualification, compté au rapport) ; il garde ses sens certains (attestés ou
%     fondés par un postulat : point 10) et n'a aucun exhaustif ; chaque lexicalisation attestée est un appui (lexicalisation_k). Mode complet : tout fait non rejeté est visible, et chaque sens ouvert est ouvert_k.
lexicalisations(Termes, Env, Mode, Perimetre, Lex, OuvK, Retenus, FondK, Inv) :-
    setup_call_cleanup(indexer_entrees(Termes),
                       lexicalisations_(Termes, Env, Mode, Perimetre, Lex, OuvK, Retenus, FondK, Inv),
                       ( retractall(ei(_, _, _, _, _, _, _)), retractall(cc(_, _)) )).

lexicalisations_(Termes, Env, Mode, Perimetre, Lex, OuvK, Retenus, FondK, Inv) :-
    findall((L-Cat-Cle)-lx(C, Rel, Forme, R, Prov, Cls),
            ( member(relation(Rel, lexicalisation, [e(R, V, I), C], _, ressource_externe, Prov), Termes),
              info_entree(R, V, I, info(Forme, Cle, L, At)),
              categorie_du_concept(C, Cat),
              signaler_categorie_de_l_entree(At, Cat),
              classe(Rel, Env, Cls) ),
            CLx00),
    partition(sans_categorie_, CLx00, SansCatLx, CLx0),
    length(SansCatLx, NSCL), ( NSCL > 0 -> compter(compiler_lexicalisations_sans_categorie, NSCL) ; true ),
    sens_ouverts(Termes, Env, Ouverts),                        % Cle-ouvert(Id, Langue, Ressource, Prov)
    findall((L-Cat-Cle)-ouv(Id, R, Prov), ( member(Cle-ouvert(Id, L, R, Prov), Ouverts), categorie_du_sens_ouvert(R, Id, Cat) ), COu00),
    partition(sans_categorie_, COu00, SansCatOu, COu0),
    length(SansCatOu, NSCO), ( NSCO > 0 -> compter(compiler_sens_ouverts_sans_categorie, NSCO) ; true ),
    keysort(CLx0, CLx), group_pairs_by_key(CLx, GLx),
    keysort(COu0, COu), group_pairs_by_key(COu, GOu),
    pairs_keys(GLx, K1), pairs_keys(GOu, K2), append(K1, K2, Ks0), sort(Ks0, Groupes),
    % les groupes par clé, indexés (la recherche de chaque groupe dans les listes entières serait quadratique) ; les clés sont triées et uniques
    list_to_assoc(GLx, GA), list_to_assoc(GOu, OA),
    inventaires_par_lots(Groupes, GA, OA, Env, Perimetre, Res0),
    % l'inventaire complet de chaque groupe, indépendant du mode : ce que compare INV-X2, ce que la règle d'exhaustivité par ressource lit
    findall(inv(L, Cat, Cle, Ids, Ress, Certains), ( member((L-Cat-Cle)-r(_, _, Ids, Ress, Certains, _), Res0) ), Inv),
    % la visibilité selon le mode
    ResNonVides = Res0,
    findall(Lx, ( member(Gr-r(Fs, _, _, _, _, Os1), ResNonVides), emis(Mode, Gr, Fs, Os1, Lx) ), Lex0),
    sort(Lex0, Lex1), exclude(==(rien), Lex1, Lex),
    findall(Ou, ( member(Gr-r(Fs, _, _, _, _, Os1), ResNonVides), ouverts_emis(Mode, Gr, Fs, Os1, Ou) ), Ou0), sort(Ou0, OuvK),
    findall(M, ( member(Gr-r(Fs, _, _, _, _, Os1), ResNonVides), mot_retenu(Mode, Gr, Fs, Os1, M) ), Ms0), sort(Ms0, Retenus),
    findall(Fk, ( member(Gr-r(Fs, _, _, _, _, Os1), ResNonVides), fondement_emis(Mode, Gr, Fs, Os1, Fk) ), FondK0), sort(FondK0, FondK),
    compter_inventaires(Res0, Retenus),
    aggregate_all(count, member(_-_, Ouverts), NO), compter(compiler_sens_ouverts, NO).

% l'inventaire de chaque groupe, dans l'ordre des groupes, par lots avec un ramasse-miettes explicite entre deux lots : sur des centaines de
% milliers de groupes, le déclenchement automatique laisse la pile se remplir de déchets jusqu'à sa borne puis lève une erreur de pile alors
% que les données vivantes n'en tiennent que la moitié
inventaires_par_lots([], _, _, _, _, []) :- !.
inventaires_par_lots(Groupes, GA, OA, Env, Perimetre, Res) :-
    (   length(Lot, 25000), append(Lot, Reste, Groupes) -> true ; Lot = Groupes, Reste = [] ),
    garbage_collect,
    inventaires(Lot, GA, OA, Env, Perimetre, Res1),
    append(Res1, Res2, Res),
    inventaires_par_lots(Reste, GA, OA, Env, Perimetre, Res2).

inventaires([], _, _, _, _, []).
inventaires([Gr|Grs], GA, OA, Env, Perimetre, [Gr-Res|Rs]) :-
    ( get_assoc(Gr, GA, Ls) -> true ; Ls = [] ),
    ( get_assoc(Gr, OA, Os) -> true ; Os = [] ),
    inventaire(Gr, Ls, Os, Env, Perimetre, Res),
    inventaires(Grs, GA, OA, Env, Perimetre, Rs).

% L'index des entrées par identité e(R,V,I) -> info(Forme, Cle, Langue, Attrs), où Attrs est [sens-Ss] pour une entrée qui déclare ses sens
% (DBnary), plus [categorie-C] (C : n, v ou a) si l'entrée porte une catégorie qui se ramène à une catégorie du noyau ; seuls ces attributs sont
% consultés plus loin. Il est dans la base de clauses (ei/7, indexée sur l'identité) et non
% sur la pile : sur les ressources entières, il y a plus d'un million d'entrées, et la pile (bornée) n'a pas la place de cet index à
% côté des termes de K. Si une identité revient, la dernière entrée l'emporte.
:- dynamic ei/7.
indexer_entrees(Termes) :-
    retractall(ei(_, _, _, _, _, _, _)), retractall(cc(_, _)),
    forall(( member(concept(Id, Rc, _, _, Ac), Termes) ),
           ( categorie_de_concept(Rc, Ac, Cc), retractall(cc(Id, _)), assertz(cc(Id, Cc)) )),
    forall(( member(E, Termes), E = entree(R, V, I, F, _, A) ),
           (   cle_de_l_entree(E, K),
               ( memberchk(langue-L0, A) -> langue_de(L0, L) ; L = inconnue ),
               ( memberchk(sens-Ss, A) -> Sn0 = [sens-Ss] ; Sn0 = [] ),
               (   memberchk(categorie-Ce, A), categorie_noyau_de_l_entree(Ce, Cn) -> Sn = [categorie-Cn|Sn0] ; Sn = Sn0 ),
               retractall(ei(R, V, I, _, _, _, _)),
               assertz(ei(R, V, I, F, K, L, Sn)) )).

info_entree(R, V, I, info(F, K, L, Sn)) :- ei(R, V, I, F, K, L, Sn), !.

% --- la catégorie d'un sens ----------------------------------------------------------------------------------------------------------
% cc(Concept, Categorie) : la catégorie de chaque concept de K, lue sur son attribut `categorie` ; sans attribut, `n` pour l'AAT (thésaurus
% nominal : décision de l'orchestrateur du 07/12), et `sans_categorie` pour tout autre (jamais un défaut silencieux : voir lexicalisations/9).
% Elle n'est pas déduite du suffixe de l'identifiant quand l'attribut existe.
:- dynamic cc/2.
categorie_de_concept(_, A, Cat) :- memberchk(categorie-Cat0, A), !, Cat = Cat0.
categorie_de_concept(aat, _, n) :- !.
categorie_de_concept(_, _, sans_categorie).

% la catégorie du concept visé par une lexicalisation ; un concept absent de K n'est pas classé
categorie_du_concept(C, Cat) :- ( cc(C, Cat0) -> Cat = Cat0 ; Cat = sans_categorie ).

sans_categorie_((_-sans_categorie-_)-_).

% la catégorie d'un sens ouvert : celle de son concept s'il est dans K ; une entrée nominale de DBnary (sens_dbnary_ouvert ne retient que les entrées
% nominales : noun, properNoun ou catégorie inconnue) vaut `n` ; l'AAT vaut `n` (voir plus haut) ; pour un synset hors de l'extrait de WordNet ou de
% WOLF il n'y a PAS de terme concept, donc pas d'attribut : seul le suffixe de son identifiant `wn30:OFFSET-POS` (POS : le fichier data.POS d'où
% l'importeur le tire) porte la catégorie ; tout autre cas n'est pas classé.
categorie_du_sens_ouvert(_, Id, Cat) :- cc(Id, Cat0), !, Cat = Cat0.
categorie_du_sens_ouvert(dbnary_fr, _, n) :- !.
categorie_du_sens_ouvert(aat, _, n) :- !.
categorie_du_sens_ouvert(_, Id, Cat) :-
    atom(Id), atom_concat('wn30:', Reste, Id), sub_atom(Reste, _, 1, 0, P), memberchk(P, [n, v, a]), !, Cat = P.
categorie_du_sens_ouvert(_, _, sans_categorie).

% la catégorie de l'entrée, ramenée à celle du noyau : celle de WordNet et de WOLF (n, v, a), ou celle de DBnary (noun, properNoun, verb, adjective)
categorie_noyau_de_l_entree(n, n).
categorie_noyau_de_l_entree(v, v).
categorie_noyau_de_l_entree(a, a).
categorie_noyau_de_l_entree(noun, n).
categorie_noyau_de_l_entree(properNoun, n).
categorie_noyau_de_l_entree(verb, v).
categorie_noyau_de_l_entree(adjective, a).

% une entrée dont la catégorie diffère de celle de son concept : signalée (comptée), jamais corrigée
signaler_categorie_de_l_entree(At, Cat) :-
    (   Cat \== sans_categorie, memberchk(categorie-Ce, At), Ce \== Cat -> compter(compiler_categorie_entree_differente_du_concept) ; true ).

% r(FaitsDeConcept, Ids, ..., Ouverts) : voir inventaire/6
%   Faits    : liste de f(C, Fond, Lxs)   un fait sens par concept non invisible ; Lxs : ses lexicalisations (relation, forme, prov, classe)
%   Ids      : les identifiants de l'inventaire complet (concepts non invisibles et sens ouverts), triés
%   Ress     : les ressources dont viennent ces sens ; Certains : vrai si tous les faits de concept sont attestés (fondement attestee) et qu'aucun sens n'est ouvert
%   Ouverts  : la liste des sens ouverts du groupe, avec leur fondement
inventaire(Gr, Ls, Os, Env, Perimetre, r(Fs, Faits, Ids, Ress, Certains, OuvFonds)) :-
    Gr = L-_-_,
    findall(C, member(lx(C, _, _, _, _, _), Ls), Cs0), sort(Cs0, Cs),
    findall(f(C, Fond, Lxs),
            ( member(C, Cs),
              findall(lx(Rel, Forme, R, Prov, Cls), member(lx(C, Rel, Forme, R, Prov, Cls), Ls), Lxs),
              findall(rel(Rel, Cls), member(lx(Rel, _, _, _, Cls), Lxs), Sups),
              fondement_des(Sups, Env, conditions(L, Perimetre), complet, Fond) ),
            Faits),
    Fs = Faits,
    findall(Id, member(ouv(Id, _, _), Os), OIds0), sort(OIds0, OIds),
    findall(o(Id, Ress1, Prov1, Fond1),
            ( member(Id, OIds), findall(ouv(Id, R, P), member(ouv(Id, R, P), Os), Ouvs),
              msort(Ouvs, [ouv(_, Ress1, Prov1)|_]),
              fondement_ouvert(Ouvs, conditions(L, Perimetre), Fond1) ),
            OuvFonds),
    findall(C, member(f(C, _, _), Faits), Cs1),
    append(Cs1, OIds, Ids0), sort(Ids0, Ids),
    findall(R, ( member(f(_, _, Lxs), Faits), member(lx(_, _, R, _, Cls), Lxs), Cls \== rejetee ), Rs0),
    findall(R, member(ouv(_, R, _), Os), Rs1), append(Rs0, Rs1, Rs2), sort(Rs2, Ress),
    (   OIds == [], forall(member(f(_, Fo, _), Faits), Fo = attestee(_)) -> Certains = oui ; Certains = non ).

% les appuis visibles d'un groupe (Mode, groupe, faits, ouverts) : tous les groupes sauf, en attestees_seules, ceux dont un sens n'est pas certain
groupe_retenu(attestees_seules, Faits, Ouverts) :-
    (   Ouverts \== [] -> true
    ;   member(f(_, Fond, _), Faits), \+ memberchk(Fond, [attestee(_), postulat(_, _)]) -> true
    ).

% un groupe retenu garde ses sens certains (attestés ou fondés par un postulat : point 10) ; fondement_visible écarte les autres, et il n'a aucun ouvert
% visible (ouverts_emis ne rend rien en attestees_seules)
emis(Mode, L-Cat-Cle, Faits, _Ouverts, Lx) :-
    member(f(C, Fond, Lxs), Faits), fondement_visible(Mode, Fond),
    member(lx(Rel, Forme, _, Prov, Cls), Lxs), visible_selon(Mode, Cls),
    Lx = lexicalisation_k(C, Cat, Cle, Forme, L, Rel, Prov).
ouverts_emis(complet, L-Cat-Cle, _, Ouverts, ouvert_k(L, Cat, Cle, Id, R, Prov)) :- member(o(Id, R, Prov, _), Ouverts).
fondement_emis(Mode, L-Cat-Cle, Faits, _Ouverts, fondement_k(sens(L, Cat, Cle, C), Fond)) :-
    member(f(C, Fond, _), Faits), fondement_visible(Mode, Fond).
fondement_emis(complet, L-Cat-Cle, _, Ouverts, fondement_k(sens(L, Cat, Cle, ouvert(Id)), Fond)) :- member(o(Id, _, _, Fond), Ouverts).
mot_retenu(attestees_seules, L-Cat-Cle, Faits, Ouverts, mot_retenu_k(L, Cat, Cle, Att, Non)) :-
    groupe_retenu(attestees_seules, Faits, Ouverts),
    findall(C, ( member(f(C, Fond, _), Faits), memberchk(Fond, [attestee(_), postulat(_, _)]) ), Att0), sort(Att0, Att),
    findall(C, ( member(f(C, Fond, _), Faits), \+ memberchk(Fond, [attestee(_), postulat(_, _)]) ), N1),
    findall(Id, member(o(Id, _, _, _), Ouverts), N2), append(N1, N2, N3), sort(N3, Non).

% les comptes de l'écart E1 : un (langue, clé) est « libéré » s'il est tout certain dans sa langue alors qu'un inventaire d'une autre langue de la même
% clé ne l'est pas (l'union des langues de 0.3 l'aurait retenu)
compter_inventaires(Res, Retenus) :-
    findall(Cle, ( member((_-_-Cle)-r(Fs, _, _, _, _, Os), Res), non_certain(Fs, Os) ), Ks0), sort(Ks0, KsUnion0), ensemble_assoc(KsUnion0, KsUnion),
    findall(L-Cle, ( member((L-_-Cle)-r(Fs, Faits, _, _, _, Os), Res), Faits \== [], \+ non_certain(Fs, Os), get_assoc(Cle, KsUnion, _) ), Lib0),
    sort(Lib0, Lib),
    length(Lib, NLib), compter(compiler_e1_langue_cle_liberes, NLib),
    findall(L, member(L-_, Lib), Ls0), sort(Ls0, LsLib),
    forall(member(L, LsLib), ( aggregate_all(count, member(L-_, Lib), N), compter(compiler_e1_liberes(L), N) )),
    findall(L, member((L-_-_)-_, Res), Lg0), sort(Lg0, Langues),
    forall(member(L, Langues),
           ( aggregate_all(count, member(mot_retenu_k(L, _, _, _, _), Retenus), NR), compter(compiler_mots_retenus_langue(L), NR) )).

% un ensemble (liste ordonnée sans doublon, ce que rend sort/2) en arbre assoc : l'appartenance par get_assoc/3 coûte O(log n) au lieu de
% O(n). Précondition : l'ensemble est clos, ou sort d'un findall/3 dont les variables sont renommées (c'est le cas aux deux appels) ; alors
% get_assoc/3 a la même appartenance que ord_memberchk/2 (comparaison standard, sans unification). Avec des variables partagées avec la
% sonde ([X] et sonde X), ord_memberchk/2 réussit et get_assoc/3 échoue : ne pas l'employer hors de cette précondition.
ensemble_assoc(Ens, Assoc) :- findall(E-true, member(E, Ens), Ps), list_to_assoc(Ps, Assoc).

non_certain(_, Ouverts) :- Ouverts \== [], !.
non_certain(Faits, _) :- member(f(_, Fond, _), Faits), \+ memberchk(Fond, [attestee(_), postulat(_, _)]), !.

% la langue d'une entrée : le code de langue sans sa région (« fr-FR » : fr)
langue_de(L0, L) :- ( sub_atom(L0, Av, _, _, '-') -> sub_atom(L0, 0, Av, _, L) ; L = L0 ), !.

% les sens ouverts, par clé : Cle-ouvert(Id, Langue, Ressource, Provenance)
sens_ouverts(Termes, Env, Ouverts) :-
    findall(Cle-ouvert(Id, Langue, R, Prov), member(sens_ouvert_k(R, Cle, _, Langue, Id, Prov), Termes), Hors),
    index_lexicalisations(Termes, Idx),
    findall(Cle-ouvert(S, fr, R, Prov), sens_dbnary_ouvert(Termes, Idx, Env, Cle, S, R, Prov), Db),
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
sens_dbnary_ouvert(Termes, idx(Rels, AlIdx), Env, Cle, Sens, R, Prov) :-
    member(entree(R, V, I, _, Prov, A), Termes), \+ memberchk(traduction_de-_, A), memberchk(sens-Ss, A),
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

% --- les inclusions -------------------------------------------------------------------------------------------------------------------------
% La règle de passage de l'hyperonymie vers l'inclusion (une connaissance qualifiée, citée par le fait) et les postulats complets du K nommé.
% Un pas (A, B) a pour soutiens les relations d'hyperonymie qui passent par la règle, avec leur classe, et les postulats qui le déclarent.
inclusions(Termes, Env, Mode, Perimetre, Pivot, PostulatsDeclares, ClesRetenues, Incs, PostRet, FondK) :-
    domaine_de_la_regle(Termes, Pivot, Domaine),
    findall((A-B)-sup(rel(Rel, Cls), inclusion_k(A, B, RId, Rel, Prov)),
            ( regle_de_passage_utilisable(Termes, Env, Mode, RId, _),
              member(relation(Rel, hyperonymie, [A, B], lecture, ressource_externe, Prov), Termes),
              classe(Rel, Env, Cls),
              dans_le_domaine(Domaine, A, B) ),
            SR0),
    aggregate_all(count, ( regle_de_passage_utilisable(Termes, Env, Mode, RId, _),
                           member(relation(Rel, hyperonymie, [A, B], lecture, ressource_externe, _), Termes), classe(Rel, Env, Cls), visible_selon(Mode, Cls),
                           \+ dans_le_domaine(Domaine, A, B) ), NHors),
    compter(compiler_hyperonymies_hors_domaine, NHors),
    % une règle de passage utilisable qui ne s'applique à aucune relation (ou dont le couple d'espèces n'est pas pris en charge :
    % seule `hyperonymie -> inclusion` l'est) est rapportée : compte, puis avertissement du manifeste et du rapport
    findall(R0, ( member(regle_passage(R0, _, _, _, _, _, _), Termes), regle_utilisable(Mode, Env, R0, _),
                  \+ memberchk(_-sup(_, inclusion_k(_, _, R0, _, _)), SR0) ), SansApplication),
    length(SansApplication, NSA),
    (   NSA > 0 -> compter(compiler_regle_sans_application, NSA) ; true ),
    % les postulats de référence : complets, déclarés par le K nommé, jamais autrement (INV-P1)
    findall(p(A, B, PostId, P, Rel, Prov),
            ( member(relation(Rel, inclusion, [A, B], redaction, postulat_reference, Prov), Termes),
              Prov = prov(_, bloc(P), _), memberchk(P, PostulatsDeclares),
              member(Po, Termes), Po = postulat(P, _, _, _, _, _), postulat_complet(Po),
              format(atom(PostId), 'postulat:~w', [P]) ),
            Post0),
    sort(Post0, Post),
    findall(inclusion_k(A, B, PostId, Rel, Prov) - p(P, Rel),
            ( member(p(A, B, PostId, P, Rel, Prov), Post), \+ postulat_sur_cle_retenue(A, B, ClesRetenues, _) ), IncPost0),
    findall(postulat_retenu_k(P, Cs),
            ( member(p(A, B, _, P, _, _), Post), postulat_sur_cle_retenue(A, B, ClesRetenues, Cs) ),
            PostRet0),
    sort(PostRet0, PostRet),
    length(PostRet, NPR), compter(compiler_postulats_retenus, NPR),
    findall((A-B)-sup(postulat(P, Rel), IncK), ( member(IncK-p(P, Rel), IncPost0), IncK = inclusion_k(A, B, _, _, _) ), SP0),
    append(SR0, SP0, S0), keysort(S0, S1), group_pairs_by_key(S1, Paires),
    findall(Inc-Fk,
            ( member((A-B)-Sups, Paires),
              soutiens_du_fondement(Sups, Env, Sps),
              fondement_des(Sps, Env, conditions(toutes, Perimetre), complet, Fond0), fondement_visible(Mode, Fond0),
              citer_regles_non_attestees(Fond0, Sups, Env, Fond),
              Fk = fondement_k(inclus(A, B), Fond),
              member(sup(Sp1, Inc), Sups),
              (   Sp1 = rel(_, Cls) -> visible_selon(Mode, Cls) ; true ) ),
            IncsFk0),
    sort(IncsFk0, IncsFk),
    pairs_keys_values(IncsFk, Incs, FondK0), sort(FondK0, FondK).

% La règle de passage hyperonymie -> inclusion est une connaissance qualifiée (décision de l'orchestrateur du 07/12, NOYAU_0_4.md, § 1.2).
%   attestees_seules : la règle doit être attestée (appui_permis/2), comme la relation : seules les inclusions certaines sont visibles.
%   complet : la règle s'applique tant qu'elle n'est pas rejetée ; l'inclusion qu'elle porte est un fait visible dont le fondement combine le statut
%   de la relation et celui de la règle comme une conjonction (conjonction_de_classes/3) : `attestee` si les deux sont attestées (et non contestées),
%   `connaissance_contestee` si l'une est contestée, `connaissance_non_attestee` sinon ; aucun fait si l'une est rejetée (la relation rejetée
%   reste une soutien rejeté de son groupe, § 1.2). Une inclusion hypothétique n'est jamais un pas certain : ce que le noyau lit est son fondement
%   (`certain/2` de satisfaction_reference.pl et du vérificateur : attestee/1 ou postulat/2), et ici seule la conjonction de deux attestations
%   donne attestee/1.
regle_de_passage_utilisable(Termes, Env, Mode, RId, ClsR) :-
    member(regle_passage(RId, _, _, _, hyperonymie, inclusion, _), Termes),
    regle_utilisable(Mode, Env, RId, ClsR).

regle_utilisable(attestees_seules, Env, RId, attestee) :- appui_permis(RId, Env).
regle_utilisable(complet, Env, RId, ClsR) :- classe(RId, Env, ClsR), ClsR \== rejetee.

% Les soutiens d'un pas (A, B) pour fondement_des/5 (décision I2, NOYAU_0_4.md) : le statut des relations du pas se calcule d'abord par la règle des faits à
% plusieurs relations du § 1.2 (classe_des_relations/2 : attestée et rejetée : contestée), puis il se combine avec chaque règle de passage utilisable
% (conjonction_de_classes/3) ; les chemins se combinent comme des relations (combiner_chemins/2). Chaque relation non rejetée porte alors la classe du pas ;
% une relation rejetée reste rejetée (elle ne porte aucun appui, mais elle contredit : cites_tout/3). Les postulats passent tels quels.
soutiens_du_fondement(Sups, Env, Sps) :-
    findall(rel(R, C), member(sup(rel(R, C), _), Sups), Rels0), sort(Rels0, Rels),
    findall(Po, ( member(sup(Po, _), Sups), Po = postulat(_, _) ), Pos0), sort(Pos0, Pos),
    findall(C, member(rel(_, C), Rels), Cs0), sort(Cs0, Cs),
    (   Rels \== [], classe_des_relations(Cs, ClsRel)
    ->  findall(RId, member(sup(rel(_, _), inclusion_k(_, _, RId, _, _)), Sups), RIds0), sort(RIds0, RIds),
        findall(Pc, ( member(RId, RIds), classe(RId, Env, ClsR), conjonction_de_classes(ClsRel, ClsR, Pc) ), Pcs0), sort(Pcs0, Pcs),
        combiner_chemins(Pcs, Eff),
        findall(rel(R, C1), ( member(rel(R, C), Rels), ( C == rejetee -> C1 = rejetee ; C1 = Eff ) ), RelSps),
        append(RelSps, Pos, Sps)
    ;   append(Rels, Pos, Sps)
    ).

% la règle des faits à plusieurs relations (§ 1.2) sur des classes : attestee si l'une l'atteste et qu'aucune n'est contestée ni rejetée ; contestee si l'une est
% contestée, ou si l'une est attestée et une autre rejetée ; proposee sinon ; échoue si toutes sont rejetées
classe_des_relations(Cs, Cls) :-
    (   memberchk(attestee, Cs), \+ memberchk(contestee, Cs), \+ memberchk(rejetee, Cs) -> Cls = attestee
    ;   ( memberchk(contestee, Cs) ; memberchk(attestee, Cs), memberchk(rejetee, Cs) ) -> Cls = contestee
    ;   memberchk(proposee, Cs) -> Cls = proposee
    ).

% les chemins (une règle de passage chacun) d'un même pas : attestee si l'un l'est et qu'aucun n'est contesté ; contestee si l'un l'est ; proposee sinon
combiner_chemins(Pcs, Cls) :-
    (   memberchk(contestee, Pcs) -> Cls = contestee
    ;   memberchk(attestee, Pcs) -> Cls = attestee
    ;   Cls = proposee
    ).

% la classe d'un fait porté par une relation et une règle : rejetee si la relation l'est (la règle rejetée n'est jamais utilisable), attestee si les deux le sont,
% contestee si l'une l'est, proposee sinon
conjonction_de_classes(rejetee, _, rejetee) :- !.
conjonction_de_classes(attestee, attestee, attestee) :- !.
conjonction_de_classes(C, R, contestee) :- ( C == contestee ; R == contestee ), !.
conjonction_de_classes(_, _, proposee).

% une hypothèse qui vient aussi de la règle (non attestée ou contestée) la cite, avec ses jugements : la provenance cite la relation ET la règle.
% Une règle attestée n'est pas citée : le fait compilé la cite déjà (inclusion_k/5, SPECIFICATION_K, § 2.4), et les K dont la règle est attestée ne changent pas.
citer_regles_non_attestees(hypothese(Nat, prov_k(Items0, _), Cond), Sups, Env, hypothese(Nat, prov_k(Items, Jugs), Cond)) :-
    findall(regle(RId), ( member(sup(_, inclusion_k(_, _, RId, _, _)), Sups), classe(RId, Env, ClsR), ClsR \== attestee ), Rs0),
    Rs0 \== [], !,
    append(Items0, Rs0, Items1), sort(Items1, Items),
    jugements_cites(Items, Env, Jugs).
citer_regles_non_attestees(Fond, _, _, Fond).

% les clés d'un postulat sont celles de ses deux atomes ; il est retenu si l'une est une clé retenue
postulat_sur_cle_retenue(A, B, ClesRetenues, Cs) :-
    findall(K, ( member(X, [A, B]), atom(X), cle_recherche(X, K), memberchk(K, ClesRetenues) ), Cs0), sort(Cs0, Cs), Cs \== [].

nature_sans_appui(rejetee, _, rejet) :- !.
nature_sans_appui(_, contestee, connaissance_contestee) :- !.
nature_sans_appui(_, _, connaissance_non_attestee).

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

% --- l'exhaustivité (NOYAU_0_4.md, § 1.3, P5 ; arbitrage Q1) -----------------------------------------------------------------------------
% Un fait exhaustif(sens(L, Cat, Cle)) n'est compilé que d'une source déclarée :
%   (a) une relation d'espèce `exhaustivite` [L, Cat, Cle, ListeDesSensDeclares], jugée comme toute relation ;
%   (b) un postulat complet du K nommé de même forme ;
%   (c) une règle d'exhaustivité attestée (ressource, langue) : tous les (langue, clé) dont les sens viennent de cette seule ressource, et dont
%       tous les sens sont attestés (ce domaine est celui de la règle, comme « hors instances » pour la règle de passage).
% Jamais de l'importation d'une ressource. INV-X2 : la liste déclarée (a, b) égale l'inventaire compilé, sinon le fait n'est pas compilé.
exhaustivites(Termes, Env, Mode, Perimetre, PostulatsDeclares, Retenus, Inv, ExhK, FondK) :-
    findall((L-Cat-Cle)-sup(rel(Rel, Cls), relation(Rel)),
            ( member(relation(Rel, exhaustivite, [L, Cat, Cle, Liste], _, ressource_externe, _), Termes),
              classe(Rel, Env, Cls), inventaire_conforme(Inv, L, Cat, Cle, Liste) ),
            S1),
    findall((L-Cat-Cle)-sup(postulat(P, Rel), postulat(P, Rel)),
            ( member(relation(Rel, exhaustivite, [L, Cat, Cle, Liste], redaction, postulat_reference, prov(_, bloc(P), _)), Termes),
              memberchk(P, PostulatsDeclares), member(Po, Termes), Po = postulat(P, _, _, _, _, _), postulat_complet(Po),
              inventaire_conforme(Inv, L, Cat, Cle, Liste) ),
            S2),
    findall((L-n-Cle)-sup(regle(RId), regle(RId)),
            ( member(regle_exhaustivite(RId, _, _, _, Ress, L, _), Termes), appui_permis(RId, Env),
              member(inv(L, n, Cle, Ids, [Ress], oui), Inv), Ids \== [] ),
            S3),
    aggregate_all(count, ( member(relation(Rel, exhaustivite, [L, Cat, Cle, Liste], _, _, _), Termes), \+ inventaire_conforme(Inv, L, Cat, Cle, Liste) ), NRef),
    compter(compiler_exhaustivites_non_conformes, NRef),
    aggregate_all(count, ( member(regle_exhaustivite(RId, _, _, _, Ress, L, _), Termes), appui_permis(RId, Env),
                           member(inv(L, n, _, Ids, _, Cert), Inv), Ids \== [], \+ ( Cert == oui, member(inv(L, n, _, Ids, [Ress], oui), Inv) ) ), NHors),
    compter(compiler_regle_exhaustivite_hors_domaine, NHors),
    append([S1, S2, S3], S0), keysort(S0, S4), group_pairs_by_key(S4, Cles),
    findall(Ex-Fk,
            ( member((L-Cat-Cle)-Sups, Cles),
              findall(Sp, member(sup(Sp, _), Sups), Sps),
              fondement_des(Sps, Env, conditions(L, Perimetre), complet, Fond), fondement_visible(Mode, Fond),
              membres_conformes(Fond, Inv, L, Cat, Cle),
              \+ ( Mode == attestees_seules, memberchk(mot_retenu_k(L, Cat, Cle, _, _), Retenus) ),
              Fk = fondement_k(exhaustif(sens(L, Cat, Cle)), Fond),
              member(sup(Sp1, Src), Sups),
              (   Sp1 = rel(_, Cls) -> visible_selon(Mode, Cls) ; true ),
              Ex = exhaustif_k(L, Cat, Cle, Src) ),
            ExFk0),
    sort(ExFk0, ExFk),
    pairs_keys_values(ExFk, ExhK, FondK0), sort(FondK0, FondK),
    length(ExhK, NE), compter(compiler_exhaustifs, NE).

% INV-X1 (à la lettre) : un exhaustif de fondement `attestee` n'a que des membres de fondement `attestee` ; un inventaire dont un membre est
% fondé par un postulat, ou est une hypothèse ou un sens ouvert, ne peut être déclaré exhaustif que par un postulat (ou comme hypothèse)
membres_conformes(attestee(_), Inv, L, Cat, Cle) :- !, memberchk(inv(L, Cat, Cle, _, _, oui), Inv).
membres_conformes(_, _, _, _, _).

% INV-X2 : la liste déclarée égale l'inventaire compilé de (L, Cat, Cle) (les sens ouverts s'écrivent ouvert(Id))
inventaire_conforme(Inv, L, Cat, Cle, Liste) :-
    ids_declares(Liste, Ids),
    (   memberchk(inv(L, Cat, Cle, Ids0, _, _), Inv) -> true ; Ids0 = [] ),
    Ids == Ids0.

% --- l'exhaustivité d'une désignation (NOYAU_0_4.md, § 6 ; P5, Q2) ----------------------------------------------------------------------------
% Un fait exhaustif(designe(L, Cle)) n'est compilé que d'une source déclarée : (a) une relation d'espèce `exhaustivite_designation` [L, Cle, ListeDesIndividus],
% jugée comme toute relation ; (b) un postulat complet du K nommé de même forme. Jamais de l'importation d'une ressource, ni du seul fait qu'un individu est nommé.
% INV-X2 : la liste déclarée égale les individus de Dom(L, Cle) compilés (les faits designe_k), sinon le fait n'est pas compilé ; INV-X1 : un exhaustif de
% fondement `attestee` n'a que des membres de fondement `attestee` (les designe_k le sont tous : fondement attestee citant l'individu). Aucune source n'est
% déclarée à ce jour : le résultat est vide sur les K actuels, et toute conclusion par nom d'un K compilé reste sous designation_supposee.
exhaustivites_designation(Termes, Env, Mode, Perimetre, PostulatsDeclares, DesK, ExhDK, FondK) :-
    findall((L-Cle)-sup(rel(Rel, Cls), relation(Rel)),
            ( member(relation(Rel, exhaustivite_designation, [L, Cle, Liste], _, ressource_externe, _), Termes),
              classe(Rel, Env, Cls), dom_declare(DesK, L, Cle, Liste) ),
            S1),
    findall((L-Cle)-sup(postulat(P, Rel), postulat(P, Rel)),
            ( member(relation(Rel, exhaustivite_designation, [L, Cle, Liste], redaction, postulat_reference, prov(_, bloc(P), _)), Termes),
              memberchk(P, PostulatsDeclares), member(Po, Termes), Po = postulat(P, _, _, _, _, _), postulat_complet(Po),
              dom_declare(DesK, L, Cle, Liste) ),
            S2),
    aggregate_all(count, ( member(relation(_, exhaustivite_designation, [L, Cle, Liste], _, _, _), Termes), \+ dom_declare(DesK, L, Cle, Liste) ), NRef),
    compter(compiler_exhaustivites_designation_non_conformes, NRef),
    append(S1, S2, S0), keysort(S0, S4), group_pairs_by_key(S4, Cles),
    findall(Ex-Fk,
            ( member((L-Cle)-Sups, Cles),
              findall(Sp, member(sup(Sp, _), Sups), Sps),
              fondement_des(Sps, Env, conditions(L, Perimetre), complet, Fond), fondement_visible(Mode, Fond),
              Fk = fondement_k(exhaustif(designe(L, Cle)), Fond),
              member(sup(Sp1, Src), Sups),
              (   Sp1 = rel(_, Cls) -> visible_selon(Mode, Cls) ; true ),
              Ex = exhaustif_designe_k(L, Cle, Src) ),
            ExFk0),
    sort(ExFk0, ExFk),
    pairs_keys_values(ExFk, ExhDK, FondK0), sort(FondK0, FondK),
    length(ExhDK, NE), compter(compiler_exhaustifs_designation, NE).
% INV-X2 pour une désignation : la liste déclarée (des identifiants d'individus) égale Dom(L, Cle) compilé, non vide
dom_declare(DesK, L, Cle, Liste) :-
    findall(I, member(designe_k(L, Cle, I, _), DesK), Is0), sort(Is0, Is), Is \== [],
    is_list(Liste), sort(Liste, Declares), Declares == Is.

% --- les individus (NOYAU_0_4.md, § 1 et § 6, tranche 2) ------------------------------------------------------------------
% Un individu déclaré (`individu(Id, Source, Noms)`) donne, pour chaque nom et pour chaque langue du K nommé (faute de langue du nom : protocole:langues/1),
% un fait designe_k(Langue, Cle, Id, Source), de fondement `attestee` citant l'individu (SPECIFICATION_K.md, § 4 : un identifiant de K est déclaré avec sa
% source). Les alias et les distinctions portent sur des IDENTIFIANTS : alias_k(I1, I2, ...), distincts_k(I1, I2, ...), chacun avec son fondement ; ils
% ne sont plus filtrés par une clé ambiguë (une clé ambiguë, plusieurs individus ou aussi lemme d'une ressource, n'est plus qu'un rapport : cle_ambigue_k/3).
% Les relations d'individus (alias, distinctions) suivent le mode (Q-A1 (a), 19/12 ; SPECIFICATION_K.md, § 7.2 ; NOYAU_0_4.md, § 1.4) : en attestees_seules, seules les
% relations attestées et non contestées sont émises ; en complet, toutes celles qui ne sont pas rejetées (visible_selon/2), donc aussi les proposées et les contestées,
% avec le fondement que rend fondement_des/5 : hypothese(connaissance_non_attestee | connaissance_contestee, prov_k(...), conditions(toutes, Perimetre)), groupé
% par fait. Une relation rejetée n'est jamais compilée, dans aucun mode ; elle n'entre pas non plus dans le fondement (le rejet n'est qu'une trace). Un alias non
% certain entre deux individus certainement distincts est admis (le conflit reste dans K, INV-K5 ne porte que sur les alias certains). LIMITE (G-3) : le format
% `individu(Id, Source, Noms)` n'a pas de statut par nom ; aucune désignation proposée ou contestée n'est constructible, et les designe_k restent tous attestés
% (une désignation non attestée demandera une extension du format de configuration). Compteurs : compiler_alias_non_certains, compiler_distincts_non_certains
% (faits compilés de fondement hypothese ; 0 en attestees_seules) ; compiler_relations_d_individus_non_attestees compte les relations non attestées rencontrées.
individus_k(Cfg, Termes, Env, Perimetre, IndsK, Ambigues, DesK, Alias, Distincts, DistInd, FondInd) :-
    findall(individu_k(Id, Noms, Cles),
            ( member(individu(Id, _, Noms), Termes), maplist(cle_noyau:cle_de_nom, Noms, Cles0), sort(Cles0, Cles) ),
            IndsK),
    protocole:langues(Ls0), sort(Ls0, Ls),
    findall(designe_k(L, C, Id, Src)-fondement_k(designe(L, C, Id), attestee(prov_k([individu(Id)], []))),
            ( member(individu(Id, Src, Noms), Termes), member(Nom, Noms), cle_noyau:cle_de_nom(Nom, C), member(L, Ls) ),
            Des0), sort(Des0, Des),
    pairs_keys_values(Des, DesK, FondDes),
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
    length(Ambigues, NAmb), compter(compiler_cles_ambigues_rapport, NAmb),
    memberchk(k_nomme(_, _, _, _, _, Mode), Cfg),
    % les alias : sur les identifiants, sans filtre par clé ; un fondement par couple
    findall((I1-I2)-(rel(Rel, Cls)-alias_k(I1, I2, Src, Rel, Prov)),
            ( member(relation_individus_k(Nom, alias, I1, I2, Src), Termes),
              member(relation(Rel, alias, [I1, I2], _, _, Prov), Termes), Prov = prov(_, bloc(Nom), _),
              appui_individus(Mode, Rel, Env, Cls) ),
            Al0), sort(Al0, Al1),
    findall(Fk, ( group_pairs_by_key(Al1, AlG), member((I1-I2)-Ms, AlG), fondement_groupe(Ms, Env, Perimetre, fondement_k(alias(I1, I2), _), Fk) ), FondAl),
    findall(Fa, ( member(_-(_-Fa), Al1) ), Alias0), sort(Alias0, Alias),
    findall((I1-I2-Src)-(rel(Rel, Cls)-distincts_k(I1, I2, Src, Rel, Prov)),
            ( member(relation_individus_k(Nom, distinction, I1, I2, Src), Termes),
              member(relation(Rel, distinction, [I1, I2], _, _, Prov), Termes), Prov = prov(_, bloc(Nom), _),
              appui_individus(Mode, Rel, Env, Cls) ),
            Di0), sort(Di0, Di1),
    findall(Fk, ( group_pairs_by_key(Di1, DiG), member((I1-I2-Src)-Ms, DiG), fondement_groupe(Ms, Env, Perimetre, fondement_k(distincts(I1, I2, Src), _), Fk) ), FondDi),
    findall(Fd, ( member(_-(_-Fd), Di1) ), Distincts0), sort(Distincts0, Distincts),
    findall(distinction_individus_k(I1, I2, Src, Rel, Prov),
            ( member(relation_individus_k(Nom, distinction, I1, I2, Src), Termes),
              member(relation(Rel, distinction, [I1, I2], _, _, Prov), Termes), Prov = prov(_, bloc(Nom), _),
              appui_individus(Mode, Rel, Env, _) ),
            DistInd0), sort(DistInd0, DistInd),
    % une relation d'individus qui n'est pas attestée n'est pas compilée : comptée, jamais perdue
    findall(x, ( member(relation_individus_k(Nom, Esp, I1, I2, _), Termes), memberchk(Esp, [alias, distinction]),
                 member(relation(Rel, Esp, [I1, I2], _, _, prov(_, bloc(Nom), _)), Termes), \+ appui_permis(Rel, Env) ), NonAtt),
    length(NonAtt, NNA), compter(compiler_relations_d_individus_non_attestees, NNA),
    append([FondDes, FondAl, FondDi], FondInd0), sort(FondInd0, FondInd),
    length(DesK, ND), compter(compiler_designe, ND),
    length(Alias, NA), compter(compiler_alias, NA), length(Distincts, NDi), compter(compiler_distincts, NDi),
    % les faits compilés dont le fondement est une hypothèse (proposée ou contestée) : 0 en attestees_seules
    aggregate_all(count, ( member(alias_k(I1, I2, _, _, _), Alias), memberchk(fondement_k(alias(I1, I2), hypothese(_, _, _)), FondAl) ), NAlNC),
    compter(compiler_alias_non_certains, NAlNC),
    aggregate_all(count, ( member(distincts_k(I1, I2, Src, _, _), Distincts), memberchk(fondement_k(distincts(I1, I2, Src), hypothese(_, _, _)), FondDi) ), NDiNC),
    compter(compiler_distincts_non_certains, NDiNC).

% la relation d'individus (alias, distinction) est un appui dans le mode : sa classe (attestee | contestee | proposee) est visible selon le mode ; une relation rejetée,
% ou sans qualification, ne l'est jamais. En attestees_seules, cela revient à appui_permis/2.
appui_individus(Mode, Rel, Env, Cls) :-
    classe(Rel, Env, Cls), visible_selon(Mode, Cls).

% le fondement d'un groupe de relations qui portent le même fait : attestee, citant les relations et leurs jugements
fondement_groupe(Ms, Env, Perimetre, fondement_k(Fait, _), fondement_k(Fait, Fond)) :-
    findall(Sp, member(Sp-_, Ms), Sps),
    fondement_des(Sps, Env, conditions(toutes, Perimetre), complet, Fond).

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
