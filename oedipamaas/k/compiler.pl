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
    Elle est une connaissance qualifiée : elle ne s'applique que si son statut effectif est `attestee`. Une hiérarchie documentaire (`gvp:broader*`)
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
                     hierarchie_documentaire_k/4, individu_k/3, cle_ambigue_k/3, alias_k/5, distincts_k/5, distinction_individus_k/5,
                     sans_appui_k/6 ]).

%!  compiler(+Cfg, +Termes, -Compile)
%   Termes : entrées, concepts, relations, alignements, qualifications, jugements, règles, individus, postulats...
compiler(Cfg, Termes, Compile) :-
    memberchk(k_nomme(_, _, _, PostulatsDeclares, Perimetre, Mode), Cfg),
    (   mode_k(Mode) -> true ; throw(error(k_lecture('INV-C3', mode(Mode), 'mode de compilation inconnu'), _)) ),
    qualifs(Termes, Qs),
    findall(J, ( member(J, Termes), J = jugement(_, _, _, _, _, _, _, _, _, _) ), Jugs),
    list_to_assoc([], A0), foldl(poser_q, Qs, A0, QA),
    list_to_assoc([], B0), foldl(poser_j, Jugs, B0, JA),
    Env = env(QA, JA),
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
    individus_k(Cfg, Termes, Env, IndsK, Ambigues, Alias, Distincts, DistInd),
    % --- ce qui n'est pas un appui : la qualification, pour la trace ------------------------------------------------------------------
    findall(Rel, ( member(inclusion_k(_, _, _, Rel, _), Incs) ; member(lexicalisation_k(_, _, _, _, _, Rel, _), Lex) ), Emis0),
    sort(Emis0, Emis),
    findall(sans_appui_k(Rel, Esp, Args, Statut, Etat, Nature),
            ( member(relation(Rel, Esp, Args, _, ressource_externe, _), Termes),
              get_assoc(Rel, QA, qualification(Rel, Statut, Etat, _, _)),
              \+ appui_permis(Rel, Env), \+ ord_memberchk(Rel, Emis),
              nature_sans_appui(Statut, Etat, Nature) ),
            Sa0),
    sort(Sa0, Sa),
    length(Sa, NSa), compter(compiler_sans_appui, NSa),
    length(Incs, NI), length(Lex, NL), length(Hd, NH), length(Retenus, NR), length(OuvK, NOv),
    compter(compiler_inclusions, NI), compter(compiler_lexicalisations, NL), compter(compiler_hierarchie_documentaire, NH),
    compter(compiler_mots_retenus, NR), compter(compiler_sens_ouverts_visibles, NOv),
    append([FondSens, FondInc, FondExh], Fond0), sort(Fond0, Fond),
    length(Fond, NF), compter(compiler_fondements, NF),
    % --- le lexique partiel (NOYAU_0_4.md, point 13) : un K à périmètre restreint le déclare pour chacune de ses langues --------------------------------
    lexique_partiel(Restreint, LexPartiel),
    length(LexPartiel, NLP), compter(compiler_lexique_partiel, NLP),
    append([[mode_k(Mode)], LexPartiel, Incs, PostRet, Lex, OuvK, Retenus, ExhK, Fond, Hd, IndsK, Ambigues, Alias, Distincts, DistInd, Sa], Compile).

%!  lexique_partiel(+Restreint, -LexiquePartiel)
%   Restreint vaut `true` : lexique_partiel_k(L) pour CHAQUE langue que le noyau traite (protocole:langues/1, la source qui fait autorité), qu'elle ait ou non
%   des faits dans le K : un K restreint sans aucun fait dans une langue rendrait sinon exhaustif le repli D20 de tous les mots de cette langue, la fermeture que
%   le point 13 de NOYAU_0_4.md interdit ; `false` : aucune.
lexique_partiel(false, []).
lexique_partiel(true, LexPartiel) :-
    protocole:langues(Ls0), sort(Ls0, Ls),
    findall(lexique_partiel_k(L), member(L, Ls), LexPartiel).

qualifs(Termes, Qs) :- findall(Q, ( member(Q, Termes), Q = qualification(_, _, _, _, _) ), Qs).
poser_q(Q, A0, A) :- Q = qualification(Rel, _, _, _, _), put_assoc(Rel, A0, Q, A).
poser_j(J, A0, A) :- J = jugement(Id, _, _, _, _, _, _, _, _, _), put_assoc(Id, A0, J, A).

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
%   - Chaque fait sens(Langue, n, Cle, Concept) a un fondement (§ 1.2). Mode attestees_seules : si un seul est hypothétique ou ouvert, le
%     (langue, clé) est retenu : mot_retenu_k/5 (fait de qualification, compté au rapport) ; il garde ses sens certains (attestés ou
%     fondés par un postulat : point 10) et n'a aucun exhaustif ; chaque lexicalisation attestée est un appui (lexicalisation_k). Mode complet : tout fait non rejeté est visible, et chaque sens ouvert est ouvert_k.
lexicalisations(Termes, Env, Mode, Perimetre, Lex, OuvK, Retenus, FondK, Inv) :-
    findall(e(R, V, I)-info(F, K, L, A),
            ( member(E, Termes), E = entree(R, V, I, F, _, A), cle_de_l_entree(E, K),
              ( memberchk(langue-L0, A) -> langue_de(L0, L) ; L = inconnue ) ),
            EI0), list_to_assoc([], EI00), foldl(poser_entree, EI0, EI00, EI),
    findall((L-n-Cle)-lx(C, Rel, Forme, R, Prov, Cls),
            ( member(relation(Rel, lexicalisation, [e(R, V, I), C], _, ressource_externe, Prov), Termes),
              get_assoc(e(R, V, I), EI, info(Forme, Cle, L, _)),
              classe(Rel, Env, Cls) ),
            CLx0),
    sens_ouverts(Termes, EI, Env, Ouverts),                    % Cle-ouvert(Id, Langue, Ressource, Prov)
    findall((L-n-Cle)-ouv(Id, R, Prov), member(Cle-ouvert(Id, L, R, Prov), Ouverts), COu0),
    keysort(CLx0, CLx), group_pairs_by_key(CLx, GLx),
    keysort(COu0, COu), group_pairs_by_key(COu, GOu),
    pairs_keys(GLx, K1), pairs_keys(GOu, K2), append(K1, K2, Ks0), sort(Ks0, Groupes),
    findall(Gr-Res,
            ( member(Gr, Groupes), ( memberchk(Gr-Ls, GLx) -> true ; Ls = [] ), ( memberchk(Gr-Os, GOu) -> true ; Os = [] ),
              inventaire(Gr, Ls, Os, Env, Perimetre, Res) ),
            Res0),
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
    findall(Cle, ( member((_-_-Cle)-r(Fs, _, _, _, _, Os), Res), non_certain(Fs, Os) ), Ks0), sort(Ks0, KsUnion),
    findall(L-Cle, ( member((L-_-Cle)-r(Fs, Faits, _, _, _, Os), Res), Faits \== [], \+ non_certain(Fs, Os), ord_memberchk(Cle, KsUnion) ), Lib0),
    sort(Lib0, Lib),
    length(Lib, NLib), compter(compiler_e1_langue_cle_liberes, NLib),
    findall(L, member(L-_, Lib), Ls0), sort(Ls0, LsLib),
    forall(member(L, LsLib), ( aggregate_all(count, member(L-_, Lib), N), compter(compiler_e1_liberes(L), N) )),
    findall(L, member((L-_-_)-_, Res), Lg0), sort(Lg0, Langues),
    forall(member(L, Langues),
           ( aggregate_all(count, member(mot_retenu_k(L, _, _, _, _), Retenus), NR), compter(compiler_mots_retenus_langue(L), NR) )).

non_certain(_, Ouverts) :- Ouverts \== [], !.
non_certain(Faits, _) :- member(f(_, Fond, _), Faits), \+ memberchk(Fond, [attestee(_), postulat(_, _)]), !.

poser_entree(K-V, A0, A1) :- put_assoc(K, A0, V, A1).

% la langue d'une entrée : le code de langue sans sa région (« fr-FR » : fr)
langue_de(L0, L) :- ( sub_atom(L0, Av, _, _, '-') -> sub_atom(L0, 0, Av, _, L) ; L = L0 ), !.

% les sens ouverts, par clé : Cle-ouvert(Id, Langue, Ressource, Provenance)
sens_ouverts(Termes, EI, Env, Ouverts) :-
    findall(Cle-ouvert(Id, Langue, R, Prov), member(sens_ouvert_k(R, Cle, _, Langue, Id, Prov), Termes), Hors),
    findall(Cle-ouvert(S, fr, R, Prov), sens_dbnary_ouvert(Termes, EI, Env, Cle, S, R, Prov), Db),
    append(Hors, Db, Os0), sort(Os0, Ouverts).

% un sens d'une entrée DBnary nominale (non une traduction) que ne couvre aucune lexicalisation non rejetée de cette entrée.
% Une entrée sans aucun sens déclaré compte pour un sens ouvert si aucune lexicalisation non rejetée ne la porte.
sens_dbnary_ouvert(Termes, EI, Env, Cle, Sens, R, Prov) :-
    member(entree(R, V, I, _, Prov, A), Termes), \+ memberchk(traduction_de-_, A), memberchk(sens-Ss, A),
    ( memberchk(categorie-Cat, A) -> memberchk(Cat, [noun, properNoun, inconnue]) ; true ),
    get_assoc(e(R, V, I), EI, info(_, Cle, _, _)),
    findall(C-Via,
            ( member(relation(Rel, lexicalisation, [e(R, V, I), C], _, ressource_externe, _), Termes),
              classe(Rel, Env, Cls), Cls \== rejetee,
              member(alignement(_, R, V, I, _, _, C, _, _, Via), Termes) ),
            Alignes),
    (   Ss == []
    ->  Alignes == [], Sens = I
    ;   findall(S, ( member(_-Via, Alignes), member(T, Via),
                     get_assoc(e(R, V, T), EI, info(_, _, _, At)), memberchk(sens-Sts, At), member(S, Sts) ),
                Couverts),
        member(Sens, Ss), \+ memberchk(Sens, Couverts)
    ).

% --- les inclusions -------------------------------------------------------------------------------------------------------------------------
% La règle de passage de l'hyperonymie vers l'inclusion (une connaissance qualifiée, citée par le fait) et les postulats complets du K nommé.
% Un pas (A, B) a pour soutiens les relations d'hyperonymie qui passent par la règle, avec leur classe, et les postulats qui le déclarent.
inclusions(Termes, Env, Mode, Perimetre, Pivot, PostulatsDeclares, ClesRetenues, Incs, PostRet, FondK) :-
    findall((A-B)-sup(rel(Rel, Cls), inclusion_k(A, B, RId, Rel, Prov)),
            ( member(regle_passage(RId, _, _, _, hyperonymie, inclusion, _), Termes), appui_permis(RId, Env),
              member(relation(Rel, hyperonymie, [A, B], lecture, ressource_externe, Prov), Termes),
              classe(Rel, Env, Cls),
              dans_le_domaine(Termes, Pivot, A, B) ),
            SR0),
    aggregate_all(count, ( member(regle_passage(RId, _, _, _, hyperonymie, inclusion, _), Termes), appui_permis(RId, Env),
                           member(relation(Rel, hyperonymie, [A, B], lecture, ressource_externe, _), Termes), classe(Rel, Env, Cls), visible_selon(Mode, Cls),
                           \+ dans_le_domaine(Termes, Pivot, A, B) ), NHors),
    compter(compiler_hyperonymies_hors_domaine, NHors),
    % une règle de passage attestée qui ne s'applique à aucune relation (ou dont le couple d'espèces n'est pas pris en charge :
    % seule `hyperonymie -> inclusion` l'est) est rapportée : compte, puis avertissement du manifeste et du rapport
    findall(R0, ( member(regle_passage(R0, _, _, _, _, _, _), Termes), appui_permis(R0, Env),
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
              findall(Sp, member(sup(Sp, _), Sups), Sps),
              fondement_des(Sps, Env, conditions(toutes, Perimetre), complet, Fond), fondement_visible(Mode, Fond),
              Fk = fondement_k(inclus(A, B), Fond),
              member(sup(Sp1, Inc), Sups),
              (   Sp1 = rel(_, Cls) -> visible_selon(Mode, Cls) ; true ) ),
            IncsFk0),
    sort(IncsFk0, IncsFk),
    pairs_keys_values(IncsFk, Incs, FondK0), sort(FondK0, FondK).

% les clés d'un postulat sont celles de ses deux atomes ; il est retenu si l'une est une clé retenue
postulat_sur_cle_retenue(A, B, ClesRetenues, Cs) :-
    findall(K, ( member(X, [A, B]), atom(X), cle_recherche(X, K), memberchk(K, ClesRetenues) ), Cs0), sort(Cs0, Cs), Cs \== [].

nature_sans_appui(rejetee, _, rejet) :- !.
nature_sans_appui(_, contestee, connaissance_contestee) :- !.
nature_sans_appui(_, _, connaissance_non_attestee).

% le domaine de la règle de passage : l'hyperonymie nominale de la ressource pivot (WordNet 3.0), dans sa version déclarée,
% hors instances (l'espèce `instance` ne passe jamais) : les deux extrémités sont des concepts nominaux du pivot
dans_le_domaine(Termes, Pivot, A, B) :-
    member(ressource(Pivot, V, _, _, _, _), Termes),
    member(concept(A, Pivot, V, _, AA), Termes), memberchk(categorie-n, AA),
    member(concept(B, Pivot, V, _, AB), Termes), memberchk(categorie-n, AB), !.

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
    findall(C-R, ( member(entree(R, _, _, F, _, _), Termes), atom(F), cle_noyau:cle_de_nom(F, C) ), CR1),
    % les sens hors de l'extrait comptent aussi : un lemme qu'une ressource lue en entier porte hors de l'extrait rend la clé ambiguë
    findall(C-R, ( member(sens_ouvert_k(R, _, F, _, _, _), Termes), atom(F), cle_noyau:cle_de_nom(F, C) ), CR2),
    append(CR1, CR2, CR0), sort(CR0, CR),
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
    lire_termes(Tmp, Schema, Relus),
    (   Relus == Termes -> true
    ;   delete_file(Tmp),
        throw(error(k_lecture('INV-C2', fichier(Final), aller_retour_different), _))
    ),
    rename_file(Tmp, Final).
