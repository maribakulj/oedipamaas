:- encoding(utf8).
/*  K3b, qualifier (docs/SPECIFICATION_K.md, § 2.5, § 3). Cette opération ne dérive ni valeur logique ni preuve : elle
    range les jugements (en ajout seul), calcule le statut effectif de chaque relation et signale l'état contesté.

    Les jugements écrits à la main (fichier de jugements, schéma `jugements`) désignent leur relation par un sélecteur
    (lexicalisation(Ressource, IdOrigine, Concept), alias(Id1, Id2), regle(IdRegle), ...) et citent les jugements qu'une
    adjudication départage par leur étiquette ; le qualifier résout les sélecteurs en identifiants de relation et les
    étiquettes en empreintes (sha256 du contenu du jugement) : les jugements compilés citent des empreintes.

    La règle du statut effectif (version 0.1, § 3.3), recalculée et jamais stockée à la place des jugements :
      1. Les jugements d'un autre périmètre que celui du K nommé ne s'appliquent pas (règle 4).
      2. Une adjudication (méthode `adjudication`) a la préséance sur les jugements qu'elle cite, et sur eux seuls : ils
         ne comptent plus dans le calcul, mais restent dans l'historique.
      3. Les jugements restants : sans jugement, `proposee` si la relation vient d'une méthode automatique ou d'une
         rédaction, `attestee` si c'est la lecture d'une ressource éditoriale (famille déclarée) ; des jugements qui
         s'accordent donnent leur statut ; `attestee` avec `rejetee` donnent l'état contesté (un jugement `proposee` ne
         contredit rien).
      4. Une relation contestée a le statut `proposee` et l'état `contestee` : elle ne fonde qu'une hypothèse, de nature
         `connaissance_contestee`, et reste identifiable avec ses jugements.
    Un jugement postérieur qui contredit une adjudication, et qu'elle ne cite pas, rouvre la contestation : il reste dans
    le calcul à côté d'elle.

    qualification(Relation, Statut, Etat, JugementsEffectifs, JugementsNonAppliques)  Etat : normal | contestee  */
:- module(qualifier, [ qualifier/3, statut_effectif/7, empreinte_jugement/2, regle_statut_id/1, calculer_qualifications/4 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(crypto)).
:- use_module(commun_k).
:- use_module(format_k).
:- use_module(flux).

regle_statut_id('statut_effectif_0_1').

%!  qualifier(+Cfg, +Termes, -Resultat)
%   Termes : tout ce que les opérations précédentes ont produit (ressource/6, relation/6, ...) ; la configuration porte
%   les jugements (jugement/10 avec sélecteurs), postulats, individus, relations entre individus, règles.
qualifier(Cfg, Termes, Resultat) :-
    memberchk(k_nomme(_, _, _, _, Perimetre, _), Cfg),
    cfg_valeur(Cfg, familles_editoriales, Editoriales),
    findall(ressource(I, V, L, F, S, D), member(ressource(I, V, L, F, S, D), Termes), Ress),
    % les relations rédigées : individus (alias, distinction) et postulats
    id_fichier_redaction(Cfg, IdF),
    relations_individus(Cfg, IdF, RelsInd),
    postulats(Cfg, IdF, Postulats, RelsPost),
    findall(individu(I, S, Ns), member(individu(I, S, Ns), Cfg), Individus),
    findall(regle_passage(A, B, C, D, E, F, G), member(regle_passage(A, B, C, D, E, F, G), Cfg), ReglesP),
    findall(regle_exhaustivite(A, B, C, D, E, F, G), member(regle_exhaustivite(A, B, C, D, E, F, G), Cfg), ReglesX),
    append(ReglesP, ReglesX, Regles),
    % les relations jugeables : celles des ressources, plus les rédigées (individus, exhaustivités), plus les règles de passage et d'exhaustivité
    findall(R, ( member(R, Termes), R = relation(_, _, _, _, ressource_externe, _) ), RelsRes),
    relations_exhaustivite(Cfg, IdF, RelsEx),
    relations_exhaustivite_designation(Cfg, IdF, RelsExD),
    append([RelsRes, RelsInd, RelsEx, RelsExD], Rels),
    % les jugements
    include(est_jugement, Cfg, JBruts),
    resoudre_jugements(JBruts, Rels, Regles, Jugements, ViosJ),
    length(Jugements, NJ), compter(qualifier_jugements, NJ),
    % le statut effectif de chaque relation et de chaque règle de passage
    append([Ress, Rels, Regles, Jugements], Termes_Q),
    calculer_qualifications(Termes_Q, Perimetre, Editoriales, Qs),
    length(Qs, NQ), compter(qualifier_qualifications, NQ),
    findall(Q, ( member(Q, Qs), Q = qualification(_, _, contestee, _, _) ), Cont), length(Cont, NCont),
    compter(qualifier_relations_contestees, NCont),
    append([Jugements, ViosJ, RelsInd, RelsEx, RelsExD, Postulats, RelsPost, Individus, Qs], Resultat).

%!  calculer_qualifications(+Termes, +Perimetre, +FamillesEditoriales, -Qualifications)
%   Le statut effectif de chaque relation d'origine ressource_externe et de chaque règle de passage de Termes (ressource/6,
%   relation/6, regle_passage/7, jugement/10), pour le périmètre du K nommé. C'est le calcul du qualifier ET celui que le
%   chargeur du noyau refait sur k.pl (SPECIFICATION_K.md, § 6.3) : un seul code.
calculer_qualifications(Termes, Perimetre, Editoriales, Qs) :-
    findall(R, ( member(R, Termes), R = relation(_, _, _, _, ressource_externe, _) ), Rels),
    findall(J, ( member(J, Termes), J = jugement(_, _, _, _, _, _, _, _, _, _) ), Jugements),
    findall(ressource(I, V, L, F, S, D), member(ressource(I, V, L, F, S, D), Termes), Ress),
    findall(Q, ( member(R, Rels), R = relation(Id, _, _, M, _, _),
                 relation_ressource(R, Ress, RessId), memberchk(ressource(RessId, _, _, Fam, _, _), Ress),
                 qualification_de(Id, M, Fam, Editoriales, Perimetre, Jugements, Q) ),
            Qs0),
    findall(Q, ( ( member(regle_passage(Id, _, _, _, _, _, _), Termes) ; member(regle_exhaustivite(Id, _, _, _, _, _, _), Termes) ),
                 qualification_de(Id, redaction, regle, Editoriales, Perimetre, Jugements, Q) ),
            QsR),
    append(Qs0, QsR, Qs).

id_fichier_redaction(Cfg, IdF) :- cfg_valeur(Cfg, redaction_fichier, F), id_fichier(redaction, F, IdF).

% la ressource d'une relation : celle de son fichier de provenance (f:<ressource>:<nom>)
relation_ressource(relation(_, _, _, _, _, prov(F, _, _)), _, R) :-
    atomic_list_concat(['f', R|_], ':', F), !.
relation_ressource(_, _, redaction).

% --- les relations entre individus -----------------------------------------------------------------------------------
relations_individus(Cfg, IdF, Rels) :-
    findall(relation(Id, Esp, [I1, I2], redaction, ressource_externe, prov(IdF, bloc(Nom), Nom)),
            ( member(relation_individus(Nom, Esp, I1, I2, _Src), Cfg),
              id_relation(Esp, [I1, I2], redaction, ressource_externe, Id) ),
            Rels).

% les relations d'exhaustivité (NOYAU_0_4.md, § 1.3) : « l'inventaire de cette clé, dans cette langue, est exactement cette liste de sens », une
% relation d'espèce `exhaustivite` jugée comme toute relation ; config(relation_exhaustivite, rx(Etiquette, Langue, Categorie, Cle, Sens))
relations_exhaustivite(Cfg, IdF, Rels) :-
    findall(relation(Id, exhaustivite, [L, Cat, Cle, Sens], redaction, ressource_externe, prov(IdF, bloc(Nom), Nom)),
            ( member(config(relation_exhaustivite, rx(Nom, L, Cat, Cle, Sens)), Cfg),
              id_relation(exhaustivite, [L, Cat, Cle, Sens], redaction, ressource_externe, Id) ),
            Rels).

% les relations d'exhaustivité d'une désignation (NOYAU_0_4.md, § 6, P5) : « les individus de cette clé, dans cette langue, sont exactement cette liste », une relation
% d'espèce `exhaustivite_designation` jugée comme toute relation ; config(relation_exhaustivite_designation, rd(Etiquette, Langue, Cle, Individus)). Comme les relations d'exhaustivité de sens, elle est émise dans
% le résultat (le compilateur et le chargeur du noyau la lisent dans k.pl) ; sa conformité à Dom(L, Cle) (INV-X2) est jugée à la compilation
relations_exhaustivite_designation(Cfg, IdF, Rels) :-
    findall(relation(Id, exhaustivite_designation, [L, Cle, Is], redaction, ressource_externe, prov(IdF, bloc(Nom), Nom)),
            ( member(config(relation_exhaustivite_designation, rd(Nom, L, Cle, Is)), Cfg),
              id_relation(exhaustivite_designation, [L, Cle, Is], redaction, ressource_externe, Id) ),
            Rels).

postulats(Cfg, IdF, Postulats, Rels) :-
    findall(postulat(A, B, C, D, E, F), member(postulat(A, B, C, D, E, F), Cfg), Postulats),
    findall(relation(Id, Esp, Args, redaction, postulat_reference, prov(IdF, bloc(P), P)),
            ( member(config(relation_postulat, rp(P, Esp, Args)), Cfg),
              id_relation(Esp, Args, redaction, postulat_reference, Id) ),
            Rels).

% --- les jugements : sélecteurs et citations ---------------------------------------------------------------------------
% L'accumulateur porte, pour chaque jugement résolu, son étiquette, son identifiant (l'empreinte de son contenu) et le jugement.
% - Une étiquette utilisée deux fois avec des contenus différents est une erreur de lecture nommée (INV-J1, code 2) : une
%   citation d'adjudication par cette étiquette serait ambiguë.
% - Deux jugements de même contenu (même empreinte) sont une violation INV-Q1 qui nomme les deux ; le second n'est pas gardé,
%   et sa citation se résout sur le premier.
resoudre_jugements(Bruts, Rels, Regles, Jugements, Violations) :-
    foldl(resoudre_un(Rels, Regles), Bruts, acc([], []), acc(Acc0, Vs0)),
    reverse(Acc0, Acc),
    findall(J, member(_-J, Acc), Js0), list_to_set(Js0, Jugements),
    sort(Vs0, Violations).

resoudre_un(Rels, Regles, jugement(Etiq, Sel, St, Src, Meth, Per, Ver, Date, Just, CitesEtiq), acc(Acc, Vs), Sortie) :-
    (   selectionner(Sel, Rels, Regles, RelId)
    ->  (   citations(CitesEtiq, Etiq, Acc, Cites)
        ->  empreinte_terme(j(RelId, St, Src, Meth, Per, Ver, Date, Just, Cites), H), id_court(H, C), atom_concat('jug:', C, Id),
            J = jugement(Id, RelId, St, Src, Meth, Per, Ver, Date, Just, Cites),
            (   memberchk(Etiq-jugement(IdPrec, _, _, _, _, _, _, _, _, _), Acc)
            ->  (   IdPrec == Id
                ->  Sortie = acc(Acc, [violation('INV-Q1', primaire, jugement(Id), jugements_en_double(Etiq, Etiq))|Vs])
                ;   throw(error(k_lecture('INV-J1', jugement(Etiq), etiquette_utilisee_deux_fois(IdPrec, Id)), _))
                )
            ;   memberchk(Etiq2-jugement(Id, _, _, _, _, _, _, _, _, _), Acc)
            ->  % même contenu, autre étiquette : le second n'est pas gardé ; les citations de son étiquette passent au premier
                Sortie = acc([Etiq-J|Acc], [violation('INV-Q1', primaire, jugement(Id), jugements_en_double(Etiq2, Etiq))|Vs])
            ;   Sortie = acc([Etiq-J|Acc], Vs)
            )
        ;   % une citation vers un jugement inconnu ou écarté
            Sortie = acc(Acc, [violation('INV-J1', primaire, jugement(Etiq), citation_d_un_jugement_inconnu_ou_ecarte(CitesEtiq))|Vs])
        )
    ;   % la relation jugée n'existe pas dans ce K (un ensemble attendu vide, une faute de frappe, une ressource retirée) : une
        % violation primaire, pas une erreur ; le jugement est GARDÉ (l'historique ne perd rien), sans effet : il vise un
        % identifiant de relation absent, dérivé du sélecteur
        empreinte_terme(Sel, HSel), id_court(HSel, CSel), atom_concat('rel:absente:', CSel, RelAbs),
        (   citations(CitesEtiq, Etiq, Acc, Cites)
        ->  empreinte_terme(j(RelAbs, St, Src, Meth, Per, Ver, Date, Just, Cites), H), id_court(H, C), atom_concat('jug:', C, Id),
            J = jugement(Id, RelAbs, St, Src, Meth, Per, Ver, Date, Just, Cites),
            Sortie = acc([Etiq-J|Acc], [violation('INV-J1', primaire, jugement(Id), relation_introuvable(Sel))|Vs])
        ;   Sortie = acc(Acc, [violation('INV-J1', primaire, jugement(Etiq), relation_introuvable_et_citation_inconnue(Sel))|Vs])
        )
    ).

citations(CitesEtiq, _, Acc, Cites) :-
    findall(Id0, ( member(Ce, CitesEtiq), memberchk(Ce-jugement(Id0, _, _, _, _, _, _, _, _, _), Acc) ), Cites),
    length(CitesEtiq, N), length(Cites, N).

selectionner(rel(Id), Rels, _, Id) :- !, memberchk(relation(Id, _, _, _, _, _), Rels).
selectionner(regle(Id), _, Regles, Id) :- !,
    (   memberchk(regle_passage(Id, _, _, _, _, _, _), Regles) -> true
    ;   memberchk(regle_exhaustivite(Id, _, _, _, _, _, _), Regles) ).
selectionner(exhaustivite(L, Cat, Cle), Rels, _, Id) :- !,
    findall(I, member(relation(I, exhaustivite, [L, Cat, Cle|_], _, ressource_externe, _), Rels), Is0), sort(Is0, [Id]).
selectionner(exhaustivite_designation(L, Cle), Rels, _, Id) :- !,
    findall(I, member(relation(I, exhaustivite_designation, [L, Cle|_], _, ressource_externe, _), Rels), Is0), sort(Is0, [Id]).
selectionner(lexicalisation(R, IdO, Concept), Rels, _, Id) :- !,
    findall(I, ( member(relation(I, lexicalisation, [e(R, _, IdO), Concept], _, _, _), Rels) ), Is0), sort(Is0, [Id]).
selectionner(alias(I1, I2), Rels, _, Id) :- !, member(relation(Id, alias, [I1, I2], _, _, _), Rels), !.
selectionner(distinction(I1, I2), Rels, _, Id) :- !, member(relation(Id, distinction, [I1, I2], _, _, _), Rels), !.
selectionner(inclusion(A, B), Rels, _, Id) :- !, member(relation(Id, hyperonymie, [A, B], _, _, _), Rels), !.

% --- le statut effectif --------------------------------------------------------------------------------------------------
qualification_de(Id, Methode, Fam, Editoriales, Perimetre, Jugements, qualification(Id, Statut, Etat, Eff, NonApp)) :-
    statut_effectif(Id, Methode-Fam, Editoriales, Perimetre, Jugements, Statut-Etat, Eff-NonApp).

%!  statut_effectif(+Relation, +MethodeEtFamille, +FamillesEditoriales, +Perimetre, +Jugements, -StatutEtEtat, -Eff)
statut_effectif(Rel, Methode-Fam, Editoriales, Perimetre, Jugements, Statut-Etat, Eff-NonApp) :-
    findall(J, ( member(J, Jugements), J = jugement(_, Rel, _, _, _, _, _, _, _, _) ), Js0),
    % un jugement non recevable (INV-Q1 : source ou méthode non nommée) ne fonde aucun statut
    partition(jugement_recevable, Js0, Js, NonRecevables),
    partition(du_perimetre(Perimetre), Js, Appl, NonAppP),
    append(NonAppP, NonRecevables, NonAppJ),
    findall(C, ( member(jugement(_, _, _, _, adjudication, _, _, _, _, Cs), Appl), member(C, Cs) ), Cites0), sort(Cites0, Cites),
    exclude(cite_par(Cites), Appl, Effectifs),
    maplist(id_jugement, Effectifs, Eff0), sort(Eff0, Eff),          % des ensembles : l'ordre
    maplist(id_jugement, NonAppJ, NonApp0), sort(NonApp0, NonApp),   % des jugements n'y change rien
    findall(S, member(jugement(_, _, S, _, _, _, _, _, _, _), Effectifs), Ss0), sort(Ss0, Ss),
    (   Effectifs == []
    ->  statut_par_defaut(Methode, Fam, Editoriales, Statut), Etat = normal
    ;   memberchk(attestee, Ss), memberchk(rejetee, Ss)
    ->  Statut = proposee, Etat = contestee
    ;   memberchk(attestee, Ss) -> Statut = attestee, Etat = normal
    ;   memberchk(rejetee, Ss) -> Statut = rejetee, Etat = normal
    ;   Statut = proposee, Etat = normal
    ).

statut_par_defaut(lecture, Fam, Editoriales, attestee) :- memberchk(Fam, Editoriales), !.
statut_par_defaut(_, _, _, proposee).

empreinte_jugement(jugement(_, R, S, Src, M, P, V, D, J, C), H) :- empreinte_terme(j(R, S, Src, M, P, V, D, J, C), H).

% Des prédicats nommés, et non des lambdas (yall) : une lambda dont une variable se retrouve dans une autre lambda de la même clause
% change de sens selon que yall était chargé avant ce module (expansion à la compilation) ou non (copie à l'appel), et ce calcul est
% aussi celui que refait le chargeur du noyau, dans un processus où le socle a déjà chargé yall.
est_jugement(jugement(_, _, _, _, _, _, _, _, _, _)).
du_perimetre(Perimetre, jugement(_, _, _, _, _, P, _, _, _, _)) :- P == Perimetre.
cite_par(Cites, jugement(I, _, _, _, _, _, _, _, _, _)) :- memberchk(I, Cites).
id_jugement(jugement(I, _, _, _, _, _, _, _, _, _), I).
