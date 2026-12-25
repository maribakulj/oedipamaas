:- encoding(utf8).
/*  Le format de K (docs/SPECIFICATION_K.md, § 6.3, INV-C2) : la liste des foncteurs admis, leur arité et le type de
    leurs arguments, pour chacun des fichiers de K (k.pl, manifeste.pl, violations.pl) et de la configuration.

    Tous les textes sont des atomes ; les nombres sont des entiers. Aucune chaîne, aucune variable, aucun opérateur :
    les termes s'écrivent en forme canonique (`ignore_ops`), avec quotation, un terme par ligne, et se relisent avec
    `read_term` dans un module sans opérateur (lire_k.pl).

    Les types : atom, entier, texte (atome non vide), liste(T), paire(T1, T2) (écrite -(a,b)), un de(Ts), et un terme
    composé `f(T1, ..., Tn)` dont le foncteur et les types d'arguments sont donnés.  */
:- module(k_format, [ schema/3,              % +Fichier, ?Foncteur/Arite, ?TypesArguments
                      fichier_k/2,           % ?Nom, ?Fichier
                      terme_valide/3,        % +Fichier, +Terme, -Erreur
                      ecrire_terme/2,        % +Flux, +Terme
                      terme_canonique/2,     % +Terme, -Atome
                      empreinte_terme/2,     % +Terme, -Sha256Hex
                      empreinte_ajout/3,     % +EmpreintePrecedente, +Jugements, -Empreinte  (la chaîne de l'historique)
                      ordre_k/2,             % +Terme, -Cle d'ordre (déterminisme de l'écriture)
                      ordonner_termes_k/2    % +ListeDeListesDeTermes, -Termes triés (le même ordre, sans les paires)
                    ]).
:- discontiguous type/2, schema/3.
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(crypto)).

fichier_k(k, 'k.pl').
fichier_k(manifeste, 'manifeste.pl').
fichier_k(violations, 'violations.pl').
fichier_k(config, 'config').
fichier_k(jugements, 'jugements').

% --- les types composés partagés -------------------------------------------------------------------------------------
% e(Ressource, Version, IdOrigine) : référence à une entrée (son identité, § 2.2)
% prov(IdFichier, Localisation, IdOrigine) ; Localisation : ligne(N) | noeud(Iri) | bloc(Iri) | membre(Nom, N)
% kv : paire clé-valeur d'un attribut (écrite -(K,V)) ; V : atome, entier ou liste d'atomes
% Méthode : lecture | alignement_automatique(Regle) | vote | redaction
% Origine : ressource_externe | postulat_reference
% Source d'un jugement : personne(Nom) | ressource(Id)

type(atom, T) :- atom(T).
type(entier, T) :- integer(T).
type(texte, T) :- atom(T), T \== ''.
type(liste(Ty), T) :- is_list(T), forall(member(X, T), type(Ty, X)).
type(paire(A, B), -(X, Y)) :- type(A, X), type(B, Y).
type(un_de(Ts), T) :- member(Ty, Ts), type(Ty, T), !.
type(valeur, T) :- ( atom(T) ; integer(T) ), !.
type(valeur, T) :- is_list(T), forall(member(X, T), ( atom(X) ; integer(X) )).
type(kv, T) :- type(paire(texte, valeur), T).
type(attrs, T) :- type(liste(kv), T).
type(eref, e(R, V, I)) :- type(texte, R), type(atom, V), type(atom, I).
type(prov, prov(F, L, I)) :- type(texte, F), type(loc, L), type(atom, I).
type(loc, ligne(N)) :- integer(N).
type(loc, noeud(I)) :- atom(I).
type(loc, bloc(I)) :- atom(I).
type(loc, membre(M, N)) :- atom(M), integer(N).
type(loc, rien).
type(methode, lecture).
type(methode, alignement_automatique(R)) :- type(texte, R).
type(methode, vote).
type(methode, redaction).
type(methode_j, M) :- atom(M).
type(espece_i, alias).
type(espece_i, distinction).
type(origine, ressource_externe).
type(origine, postulat_reference).
% une source vide ou anonyme est lisible (INV-Q1 : c'est une violation, et le jugement n'est pas recevable) ; un terme mal typé est
% une erreur de lecture (code 2)
type(source_j, personne(N)) :- atom(N).
type(source_j, ressource(N)) :- atom(N).
type(statut, S) :- memberchk(S, [proposee, attestee, rejetee]).
% pour les seuls alignements (docs/PIVOT_SENS_A_SENS.md, § 3) : le statut `rang_inferieur` d'un alignement gardé sans relation ni vote, et,
% dans la liste Via d'un alignement de rang 1, les termes determination(Sens, Justification) (accord:determination/3) après les traductions
type(statut_alignement, rang_inferieur).
type(statut_alignement, S) :- type(statut, S).
type(via_t, V) :- type(un_de([atom, determination_t]), V).
type(determination_t, determination(S, J)) :- atom(S), type(justification_t, J).
type(justification_t, mono(W)) :- atom(W).
type(justification_t, convergence(A, B)) :- atom(A), atom(B).
type(espece, E) :- memberchk(E, [lexicalisation, inclusion, partie, alias, distinction, incompatibilite,
                                 restriction_de_selection, typique, alignement_concept,
                                 hyperonymie, instance, hierarchie_documentaire, exhaustivite, exhaustivite_designation]).
type(terme, T) :- nonvar(T), ground(T), donnee(T).
% un sens ouvert (docs/NOYAU_0_4.md, § 1.4) : le nœud ouvert(Id), sans aucun pas ; la liste des sens déclarés d'une relation d'espèce
% `exhaustivite` (§ 1.3) est une liste de concepts et de sens ouverts
type(ouvert_t, ouvert(I)) :- atom(I).
type(sens_decl, T) :- type(un_de([atom, ouvert_t]), T).

donnee(T) :- atom(T), !.
donnee(T) :- integer(T), !.
donnee(T) :- is_list(T), !, forall(member(X, T), donnee(X)).
donnee(T) :- compound(T), \+ string(T), T =.. [_|As], forall(member(A, As), donnee(A)).

% --- les schémas : k.pl ----------------------------------------------------------------------------------------------
% ressource(Id, Version, Licence, Famille, Source, Date)
schema(k, ressource/6, [texte, atom, atom, texte, atom, atom]).
% licence(Ressource, Texte, Attribution, PartageIdentique, Redistribution)
schema(k, licence/5, [texte, atom, atom, atom, atom]).
% fichier(IdFichier, Ressource, Nom, Sha256, Octets)
schema(k, fichier/5, [texte, atom, texte, texte, entier]).
% entree(Ressource, Version, IdOrigine, FormeOrigine, Provenance, Attributs)
schema(k, entree/6, [atom, atom, atom, atom, prov, attrs]).
% concept(Id, Ressource, Version, Provenance, Attributs)
schema(k, concept/5, [texte, atom, atom, prov, attrs]).
% cle(Ressource, Version, IdOrigine, CleRecherche, CleVote)
schema(k, cle/5, [atom, atom, atom, atom, atom]).
% relation(Id, Espece, Arguments, Methode, Origine, Provenance)
% Pour l'espèce `exhaustivite` (NOYAU_0_4.md, § 1.3), les arguments sont [Langue, Categorie, Cle, ListeDesSensDeclares] ; pour l'espèce `exhaustivite_designation`
% (§ 6, P5), [Langue, Cle, ListeDesIndividusDeclares]
schema(k, relation/6, [texte, espece, liste(un_de([eref, atom, entier, liste(sens_decl)])), methode, origine, prov]).
% alignement(Id, Ressource, VersionSource, IdOrigineEntree, Pivot, VersionPivot, Cible, Methode, Statut, Via)
schema(k, alignement/10, [texte, atom, atom, atom, atom, atom, atom, methode, statut_alignement, liste(via_t)]).
% rang_relation(Relation, Rang) : la relation de lexicalisation de rang 2, visible et marquée (docs/PIVOT_SENS_A_SENS.md, § 3 bis) ;
% une relation sans ce fait est de rang 1
schema(k, rang_relation/2, [texte, rang_t]).
type(rang_t, 2).
% vote(Id, CleVote, Concept, Entrees, Familles, Statut)
schema(k, vote/6, [texte, atom, atom, liste(eref), liste(atom), statut]).
% jugement(Id, Relation, Statut, Source, Methode, Perimetre, Version, Date, Justification, Cites)
schema(k, jugement/10, [texte, atom, statut, source_j, methode_j, atom, atom, atom, atom, liste(atom)]).
% postulat(Id, Enonce, Justification, VersionSemantique, Cas, ContreExemples)
schema(k, postulat/6, [texte, atom, atom, atom, liste(atom), liste(atom)]).
% individu(Id, Source, Noms)
schema(k, individu/3, [texte, atom, liste(atom)]).
% regle_passage(Id, Version, Enonce, Justification, De, Vers, ContreExemples)
schema(k, regle_passage/7, [texte, atom, atom, atom, atom, atom, liste(atom)]).
% regle_exhaustivite(Id, Version, Enonce, Justification, Ressource, Langue, ContreExemples) : « les inventaires de cette ressource, dans cette
% langue, sont complets » (NOYAU_0_4.md, § 1.3 ; arbitrage Q1, option B) ; qualifiée comme la règle de passage
schema(k, regle_exhaustivite/7, [texte, atom, atom, atom, atom, atom, liste(atom)]).
% regle_statut(Id, Version, Enonce)
schema(k, regle_statut/3, [texte, atom, atom]).
% k_nomme(Nom, Ressources, StatutsAdmis, Postulats, Perimetre, Mode)
schema(k, k_nomme/6, [texte, liste(atom), liste(atom), liste(atom), atom, atom]).
% qualification(Relation, StatutEffectif, Etat, JugementsEffectifs, JugementsNonAppliques)
schema(k, qualification/5, [texte, statut, un_de([atom]), liste(atom), liste(atom)]).
% les faits compilés (K4) :
% lexicalisation_k(Concept, Categorie, CleRecherche, Forme, Langue, Relation, Provenance) ; la langue est gardée (§ 7.1, règle 5)
schema(k, lexicalisation_k/7, [texte, atom, atom, atom, atom, texte, prov]).
% inclusion_k(Source, Cible, RegleDePassage, Relation, Provenance)
schema(k, inclusion_k/5, [texte, texte, texte, texte, prov]).
% hierarchie_documentaire_k(Enfant, Parent, Relation, Provenance)
schema(k, hierarchie_documentaire_k/4, [texte, texte, texte, prov]).
% sens_ouvert_k(Ressource, CleRecherche, Forme, Langue, Sens, Provenance) : un sens d'une clé de l'extrait que la ressource, lue en
% entier, connaît HORS de l'extrait (§ 7.1, règle 2) : jamais attesté ; il rend le mot retenu
schema(k, sens_ouvert_k/6, [texte, atom, atom, atom, texte, prov]).
% ce que la vue du noyau recalculée par le chargeur demande en plus (§ 6.3) :
schema(k, pivot_k/1, [texte]).
schema(k, familles_editoriales_k/1, [liste(atom)]).
% perimetre_restreint_k(Booleen) : la configuration déclare si le périmètre du K nommé est restreint, c'est-à-dire n'est pas l'intégralité de ses
% ressources (NOYAU_0_4.md, point 13) : `true` pour un extrait (les configurations verticales, celle de la CI, tout extrait), `false` pour un K compilé sur
% les ressources intégrales. Aucune valeur par défaut : une configuration qui ne le dit pas est refusée. Le chargeur le relit pour recalculer lexique_partiel_k/1.
schema(k, perimetre_restreint_k/1, [bool]).
type(bool, true).
type(bool, false).
% lexique_partiel_k(Langue) : dans cette langue, un mot sans sens/4 peut avoir des sens hors du périmètre du K (NOYAU_0_4.md, point 13) ; compilé pour chaque
% langue que le noyau traite (protocole:langues/1), même sans fait dans le K, quand perimetre_restreint_k(true), jamais pour une autre langue ; lu par K:lexique_partiel/1
schema(k, lexique_partiel_k/1, [atom]).
schema(k, relation_individus_k/5, [texte, espece_i, texte, texte, atom]).
% postulat_retenu_k(Postulat, ClesRetenues) : un postulat qui porte sur une clé retenue est retenu avec elle (§ 7.1, règle 3)
schema(k, postulat_retenu_k/2, [texte, liste(atom)]).
% mot_retenu_k(Langue, Categorie, CleRecherche, SensAttestes, SensNonAttestes) : un mot dont l'inventaire de sens, DANS CETTE LANGUE
% (NOYAU_0_4.md, E1), n'est pas tout attesté (§ 7.1, règle 2, mode attestees_seules) : aucun sens visible du noyau ; fait de qualification
% seulement
schema(k, mot_retenu_k/5, [atom, atom, atom, liste(texte), liste(texte)]).
% ouvert_k(Langue, Categorie, CleRecherche, Id, Ressource, Provenance) : un sens ouvert visible (mode complet) : le nœud ouvert(Id), sans aucun
% pas, jamais attesté ; il compte dans l'inventaire (NOYAU_0_4.md, § 1.4)
schema(k, ouvert_k/6, [atom, atom, atom, texte, atom, prov]).
% exhaustif_k(Langue, Categorie, CleRecherche, Source) : l'inventaire de cette clé, dans cette langue, est complet (§ 1.3). Source :
% relation(Rel) (une relation d'espèce `exhaustivite`) | postulat(P, Rel) | regle(IdRegle) (une règle d'exhaustivité attestée)
schema(k, exhaustif_k/4, [atom, atom, atom, source_x]).
% exhaustif_designe_k(Langue, CleRecherche, Source) : l'ensemble des individus de cette clé, dans cette langue, est complet (§ 6, P5) ; même Source que exhaustif_k/4
% (relation d'espèce `exhaustivite_designation` ou postulat du K nommé, jamais l'importation) ; aucune source n'est déclarée à ce jour
schema(k, exhaustif_designe_k/3, [atom, atom, source_x]).
type(source_x, relation(R)) :- type(texte, R).
type(source_x, postulat(P, R)) :- type(texte, P), type(texte, R).
type(source_x, regle(R)) :- type(texte, R).
% fondement_k(Fait, Fondement) : le fondement d'un fait visible (NOYAU_0_4.md, § 1.2) ; Fait : sens(Langue, Cat, Cle, Concept) | inclus(A, B) |
% designe(Langue, Cle, Id) | alias(Id1, Id2) | distincts(Id1, Id2, Source) | exhaustif(sens(Langue, Cat, Cle)) | exhaustif(designe(Langue, Cle)) ; Fondement : attestee(Prov) | postulat(Id, Prov) | hypothese(Nature, Prov, conditions(Langue, Perimetre))
schema(k, fondement_k/2, [terme, terme]).
% sans_appui_k(Relation, Espece, Arguments, Statut, Etat, Nature)  Nature : connaissance_non_attestee | connaissance_contestee | rejet
schema(k, sans_appui_k/6, [texte, espece, liste(un_de([eref, atom, entier, liste(sens_decl)])), statut, atom, atom]).
% designe_k(Langue, Cle, Individu, Source) : dans cette langue, Cle est un nom de l'individu (NOYAU_0_4.md, § 6) ; tiré de `individu/3`, pour chaque langue du K nommé
schema(k, designe_k/4, [atom, atom, texte, atom]).
% alias_k(Id1, Id2, Source, Relation, Provenance), distincts_k(Id1, Id2, Source, Relation, Provenance) : sur des IDENTIFIANTS d'individus (NOYAU_0_4.md, tranche 2) ;
% un alias ou une distinction n'est plus filtré par une clé ambiguë
schema(k, alias_k/5, [texte, texte, atom, texte, prov]).
schema(k, distincts_k/5, [texte, texte, atom, texte, prov]).
% distinction_individus_k(Id1, Id2, Source, Relation, Provenance) : la distinction sur identifiants (même contenu que distincts_k, conservée pour la trace)
schema(k, distinction_individus_k/5, [texte, texte, atom, texte, prov]).
% cle_ambigue_k(Cle, Individus, Causes) : une clé ambiguë (un rapport seulement depuis la tranche 2 : aucun alias ni distinction n'en dépend) ; Causes : individus_de_k (plusieurs
% individus de K la portent) | lemme(Ressource) (c'est aussi la clé du noyau d'une forme d'origine de cette ressource, § 7.1 règle 4)
schema(k, cle_ambigue_k/3, [atom, liste(texte), liste(un_de([atom, causeL]))]).
type(causeL, lemme(R)) :- atom(R).
% individu_k(Id, Noms, Cles)
schema(k, individu_k/3, [texte, liste(atom), liste(atom)]).
% lemme_k(Concept, Categorie, Forme) : le lemme d'un concept pour `sous` (lexicalisation attestée) – voir lexicalisation_k
% --- jugements.pl : l'historique d'un K sans fichier d'historique déclaré (hérité : en ajout seul, DANS le dossier de sortie) -------
schema(historique, jugement/10, [texte, atom, statut, source_j, methode_j, atom, atom, atom, atom, liste(atom)]).
% --- l'historique des jugements : un fichier hors du dossier de sortie, en ajout seul, avec une chaîne d'empreintes ------------------
% ajout(Numero, EmpreinteDeLEtatPrecedent, JugementsAjoutes, EmpreinteDeCetEtat) : l'empreinte d'un état est celle de (précédente, jugements)
schema(chaine, ajout/4, [entier, texte, liste(jug), texte]).
type(jug, jugement(Id, R, S, Src, M, P, V, D, J, C)) :-
    type(texte, Id), atom(R), type(statut, S), type(source_j, Src), atom(M), atom(P), atom(V), atom(D), atom(J), type(liste(atom), C).

% --- manifeste.pl ----------------------------------------------------------------------------------------------------
schema(manifeste, version_specification/1, [atom]).
schema(manifeste, version_constructeur/1, [atom]).
schema(manifeste, k_nomme/6, [texte, liste(atom), liste(atom), liste(atom), atom, atom]).
schema(manifeste, mode/1, [atom]).
% la règle du pivot de DBnary qu'a employée la construction (docs/PIVOT_SENS_A_SENS.md, § 4)
schema(manifeste, regle_pivot_dbnary/1, [atom]).
% le sort des alignements de rang 2 de cette construction : cache | visible_marque (§ 3 bis)
schema(manifeste, pivot_rang_2/1, [atom]).
% historique(Fichier, EmpreinteDeLEtat, NombreDeJugements) : l'historique hors du dossier de sortie, tel qu'il est après cette construction
schema(manifeste, historique/3, [texte, texte, entier]).
% historique_aucun(Raison) : la configuration a déclaré qu'elle n'a pas d'historique (§ 6.3)
schema(manifeste, historique_aucun/1, [texte]).
% signalement(Regle, Compte) : le compte des signalements de données par règle (ID3 : les occurrences au-delà de la première)
schema(manifeste, signalement/2, [atom, entier]).
schema(manifeste, usage/1, [atom]).
% violations(Primaires, Derivees, Signalements) : le compte que le chargeur confronte à violations.pl
schema(manifeste, violations/3, [entier, entier, entier]).
schema(manifeste, ressource/6, [texte, atom, atom, texte, atom, atom]).
schema(manifeste, licence/5, [texte, atom, atom, atom, atom]).
schema(manifeste, fichier/5, [texte, atom, texte, texte, entier]).
schema(manifeste, index/4, [texte, atom, texte, entier]).
schema(manifeste, regle_statut/3, [texte, atom, atom]).
schema(manifeste, regle_passage/7, [texte, atom, atom, atom, atom, atom, liste(atom)]).
schema(manifeste, regle_exhaustivite/7, [texte, atom, atom, atom, atom, atom, liste(atom)]).
schema(manifeste, empreinte_jugements/1, [texte]).
schema(manifeste, empreinte_configuration/1, [texte]).
schema(manifeste, empreinte_code/1, [texte]).
schema(manifeste, empreinte_k/1, [texte]).
schema(manifeste, sortie/3, [texte, texte, entier]).
schema(manifeste, anomalie/3, [texte, atom, atom]).
schema(manifeste, perimetre/1, [atom]).
schema(manifeste, comptes/2, [atom, entier]).
schema(manifeste, hors_extraction/4, [texte, atom, atom, entier]).
schema(manifeste, obligation/2, [texte, atom]).
% --- violations.pl ---------------------------------------------------------------------------------------------------
% violation(Regle, Nature, Objet, Detail) ; Nature : primaire | derivee(Regle0, Objet0)
schema(violations, violation/4, [atom, un_de([atom, derivee_t]), terme, terme]).
type(derivee_t, derivee(R, O)) :- atom(R), type(terme, O).
% --- la configuration ------------------------------------------------------------------------------------------------
schema(config, config/2, [atom, terme]).
% historique(aucun, Raison) : la configuration n'a pas d'historique, et le dit (réservé aux configurations d'essai) ; sinon elle déclare
% config(historique_jugements, Fichier), et ancre sa tête : historique_ancre(Numero, Empreinte), le bloc connu le plus récent
schema(config, historique/2, [atom, atom]).      % la raison est exigée : vide, c'est une violation INV-J1 (construire.pl), non un refus de lecture
schema(config, historique_ancre/2, [entier, texte]).
schema(config, jugement/10, [texte, terme, statut, source_j, methode_j, atom, atom, atom, atom, liste(atom)]).
schema(config, postulat/6, [texte, atom, atom, atom, liste(atom), liste(atom)]).
schema(config, individu/3, [texte, atom, liste(atom)]).
schema(config, relation_individus/5, [texte, espece_i, texte, texte, atom]).
schema(config, regle_passage/7, [texte, atom, atom, atom, atom, atom, liste(atom)]).
schema(config, regle_exhaustivite/7, [texte, atom, atom, atom, atom, atom, liste(atom)]).
schema(config, regle_statut/3, [texte, atom, atom]).
schema(config, k_nomme/6, [texte, liste(atom), liste(atom), liste(atom), atom, atom]).
schema(config, ressource/6, [texte, atom, atom, texte, atom, atom]).
schema(config, licence/5, [texte, atom, atom, atom, atom]).
% les graines d'une extraction par graines de lemmes (outils/k/graines_iconclass.pl) : graine(Langue, Categorie, Lemme)
schema(graines, graine/3, [atom, atom, atom]).
% les lignées des témoins d'une attestation par accord (oedipamaas/k/accord.pl, docs/ATTESTATION_ACCORD.md) :
% lignee(Temoin, Sources, Justification) ; version_lignees(Version)
schema(lignees, lignee/3, [texte, liste(atom), texte]).
schema(lignees, version_lignees/1, [texte]).
% jugements écrits à la main, lus à part
schema(jugements, jugement/10, [texte, terme, statut, source_j, methode_j, atom, atom, atom, atom, liste(atom)]).

%!  terme_valide(+Fichier, +Terme, -Erreur)
%   Erreur = [] si le terme est admis (foncteur/arité déclarés, types respectés, terme CLOS), sinon la raison. Un terme de K est toujours
%   clos (SPECIFICATION_K, INV-C2) : plusieurs types s'écrivent par unification de tête (methode, origine, loc, statut, bool, espece_i) et
%   réussiraient sur une variable ; `non_clos` la refuse, pour tous les schémas (aucun fichier de K n'a de variable légitime).
terme_valide(Fichier, T, Err) :-
    (   var(T) -> Err = variable
    ;   \+ callable(T) -> Err = non_appelable(T)
    ;   \+ ground(T) -> Err = non_clos
    ;   functor(T, N, A),
        (   schema(Fichier, N/A, Types)
        ->  T =.. [_|Args],
            (   nth1(I, Args, Arg), nth1(I, Types, Ty), \+ type_ok(Ty, Arg)
            ->  Err = argument_invalide(N/A, I, Ty, Arg)
            ;   Err = []
            )
        ;   Err = terme_inattendu(N/A)
        )
    ).
% une erreur de ressource (pile, mémoire) n'est pas « le terme est mal typé » : elle est relancée, jamais convertie en refus de la donnée
% (un refus INV-C2 sur une ligne bien formée, faute de mémoire, a masqué la vraie cause à l'échelle de l'AAT et de DBnary entiers)
type_ok(Ty, Arg) :- catch(type(Ty, Arg), E, ( E = error(resource_error(_), _) -> throw(E) ; fail )), !.

% --- l'écriture canonique ---------------------------------------------------------------------------------------------
options_ecriture([quoted(true), ignore_ops(true), max_depth(0), spacing(standard), character_escapes(true)]).

ecrire_terme(S, T) :- options_ecriture(O), write_term(S, T, O), write(S, '.'), nl(S).
terme_canonique(T, A) :-
    options_ecriture(O), with_output_to(atom(A), write_term(T, O)).
empreinte_terme(T, Hex) :-
    terme_canonique(T, A), crypto_data_hash(A, Hex, [algorithm(sha256), encoding(utf8)]).

% l'empreinte d'un état de l'historique : celle de la précédente et des jugements ajoutés (la chaîne ne se refait pas sans qu'on le voie)
empreinte_ajout(Precedente, Jugements, H) :- empreinte_terme(ajout_de(Precedente, Jugements), H).

% l'ordre d'écriture : les termes d'un foncteur du schéma de k.pl d'abord (rang 1), puis ceux des autres foncteurs (rang 9999), chaque
% groupe dans l'ordre standard des termes. (Ce n'est PAS un rang par foncteur selon l'ordre des clauses de schema/3 : le calcul d'origine,
% `findall(F/A, schema(k, F/A, _), L0)` avec F et A déjà liés par le terme, ne retient que le foncteur du terme lui-même, d'où le rang 1.
% Les k.pl et les empreintes déjà produits en dépendent : on garde ce comportement, un test le fixe.)
:- dynamic ordre_cache/3.
% (le rang d'un foncteur est calculé une fois : refaire le findall pour chaque terme coûte plus que tout le reste sur quelques
% millions de termes)
ordre_k(T, N-T) :-
    functor(T, F, A),
    (   ordre_cache(F, A, N0) -> N = N0
    ;   (   schema(k, F/A, _) -> N0 = 1 ; N0 = 9999 ),
        assertz(ordre_cache(F, A, N0)), N = N0
    ).

%!  ordonner_termes_k(+Listes, -Termes)
%   Les termes de toutes les listes, dans l'ordre d'écriture : c'est exactement la concaténation des listes suivie de
%   `maplist(ordre_k), msort, pairs_values`, sans la liste des paires `Rang-Terme` : les termes du schéma, triés ensemble dans
%   l'ordre standard, puis les autres, triés de même (sur des millions de termes, les paires et la concaténation doublaient la mémoire).
ordonner_termes_k(Listes, Termes) :-
    termes_du_rang(Listes, 1, Schema0), msort(Schema0, Schema),
    termes_du_rang(Listes, 9999, Autres0), msort(Autres0, Autres),
    append(Schema, Autres, Termes).

termes_du_rang([], _, []).
termes_du_rang([L|Ls], R, Ts) :-
    include(a_le_rang_(R), L, T1), termes_du_rang(Ls, R, T2), append(T1, T2, Ts).
a_le_rang_(R, T) :- ordre_k(T, R-_).

% --- les intermédiaires des jointures par tri et fusion (lignes `clé TAB terme`) ---------------------------------------
schema(interm, ent/5, [atom, atom, atom, atom, liste(atom)]).     % entrée DBnary retenue : iri, étiquette, catégorie, catégorie dbnary, sens
schema(interm, ent/6, [atom, atom, atom, atom, liste(atom), atom]).   % idem pour une entrée à plusieurs étiquettes : la sixième est l'identité de l'étiquette (IRI/forme)
schema(interm, trad/4, [atom, atom, atom, atom]).                 % traduction : iri, entrée traduite, forme écrite, langue
schema(interm, tr_lien/3, [atom, atom, atom]).                    % traduction retenue : iri, entrée, forme
schema(interm, tr_sens/1, [atom]).                                % le sens que lie l'enrichissement
schema(interm, aat_lien/3, [atom, atom, atom]).                   % terme AAT -> concept, genre du lien
schema(interm, aat_lit/3, [atom, atom, atom]).                    % terme AAT : forme littérale, langue
schema(k, mode_k/1, [atom]).
