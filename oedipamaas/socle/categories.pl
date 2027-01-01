/*  Les trois catégories de codes (protocole 1.10 ; arbitrages de la propriétaire du 31/12, Q-P2 et Q-P3 ; docs/USAGES_SORTIE.md, § 3 ter).
    Un calcul de présentation : il ne modifie aucun autre champ (I-1). La décision est écrite une seule fois ici ; la traduction
    (sortie_noyau.pl) et la fusion des deux passes (outils/sortie/fusion_rangs.pl) l'appellent.

    Les règles, dans l'ordre :
      1. etabli                    usage certifie et fidélité des versions linguistiques établie ;
      2. conditionnel_qualifie     statut conditionnel, code et document complets, rang 1, compilation « compilee » sans note renforcée,
                                   famille justifiée (régime d'identité compris), K hors usage « tests », sans clôture postulée ni
                                   masquage, fidélité établie, et au moins une preuve acceptée de rang 1 dont l'ensemble des natures d'hypothèse
                                   est exactement celui d'une strate qualifiée et qui est dans le régime d'identité ;
      3. exploratoire_non_qualifie tout autre code qui propose quelque chose (usage autre que hors_usage) ; la raison dit la première
                                   condition manquante de la règle 2 (ou de la règle 1 pour un statut etabli) ;
      4. hors_categorie            usage hors_usage : aucune proposition n'est faite.

    fidelite_des_versions(+Notation, +Langue, -Etat) : la fidélité des versions linguistiques (VER-26) d'un code dont la famille est
    justifiée : etablie | non_etablie(Bloquantes), lue dans codage:versions_bloquantes/3 (la règle même du statut ; une seule source,
    docs/VERSIONS_LIBELLE.md). Sans famille justifiée, elle n'est pas calculée : l'état des faits est non_evaluee, et la raison est la
    famille. Un code certifie dont la fidélité n'est pas établie est une incohérence : une erreur, jamais une catégorie.

    Les strates qualifiées : chaque clause de strates_qualifiees/1 est une liste d'entrées (comme codage:familles_justifiees/1)
    strate(Id, LQ, Sig, Natures, Niveau, Mesure, versions(K, Base, Regles)) ; aucune à ce jour. Une entrée d'une autre forme ou un Id
    en double est un domain_error.
*/
:- module(categories, [ categorie_du_code/2, categorie_fusionnee/2, fidelite_des_versions/3, natures_de_la_preuve/4,
                        strates_de_la_politique/1 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(yall)).
:- use_module(library(error)).
:- use_module(option_fermee).
:- use_module(protocole, [ natures_de_strate/1, classes_de_categorie/1 ]).
:- use_module(signature_famille, [signature_valide/1]).

:- dynamic strates_qualifiees/1.

% --- La fidélité des versions linguistiques (VER-26) --------------------------------------------------------------------------

% codage:versions_bloquantes/3 lève une erreur si la famille du code n'est pas justifiée, ou si l'état du registre des défauts est inconnu.
% codage n'est pas importé ici : la fusion des passes emploie ce module sans charger le moteur ; sans lui, une erreur d'existence.
fidelite_des_versions(Notation, Langue, Etat) :-
    must_be(ground, Notation-Langue),
    codage:versions_bloquantes(Notation, Langue, Bloquantes),
    ( Bloquantes == [] -> Etat = etablie ; Etat = non_etablie(Bloquantes) ).

controler_etat(E) :-
    (   nonvar(E), ( E == etablie -> true ; E == non_evaluee -> true ; E = non_etablie(Bs), bloquantes(Bs) ) -> true
    ;   domain_error(etat_de_fidelite, E)
    ).
bloquantes(Bs) :- is_list(Bs), Bs \== [], ground(Bs), forall(member(B, Bs), ( B = L-_, atom(L) )).

% la raison d'un code dont la famille est justifiée et dont la fidélité n'est pas établie ; non_evaluee n'y arrive pas (elle est calculée)
raison_fidelite(non_etablie(Bs), R) :- !,
    pairs_keys(Bs, Ls),
    maplist([L, N]>>format(string(N), "version_non_etablie(~w)", [L]), Ls, Ns),
    atomic_list_concat(Ns, ', ', A),
    format(string(R), "fidélité des versions linguistiques non établie (VER-26) : ~w", [A]).
raison_fidelite(Etat, _) :- domain_error(fidelite_evaluee_d_une_famille_justifiee, Etat).

% --- Les strates qualifiées ----------------------------------------------------------------------------------------------------

% strates_de_la_politique(-Strates) : les strates, contrôlées, sous une forme comparable (chaînes ; natures en atomes), triées par Id
strates_de_la_politique(Strates) :-
    findall(L, strates_qualifiees(L), Listes),
    maplist(must_be(list), Listes),
    append(Listes, Entrees),
    maplist(strate_normalisee, Entrees, Ns),
    findall(I-S, ( member(S, Ns), S = strate(I, _, _, _, _, _, _) ), Paires),
    keysort(Paires, Triees),
    pairs_keys(Triees, Ids),
    (   append(_, [I, I|_], Ids) -> domain_error(identifiant_de_strate_unique, I) ; true ),
    pairs_values(Triees, Strates).

strate_normalisee(E, strate(IdS, LqS, Sig, Natures, NiveauS, MesureS, versions(KS, BS, RS))) :-
    (   nonvar(E), E = strate(Id, LQ, Sig, Natures, Niveau, Mesure, Versions) -> true ; domain_error(strate, E) ),
    (   atom(Id), Id \== '' -> atom_string(Id, IdS) ; domain_error(identifiant_de_strate, E) ),
    (   atom(LQ), LQ \== '' -> atom_string(LQ, LqS) ; domain_error(langue_de_strate, E) ),
    % comme pour les familles (codage.pl, controler_entree/1) : aucune strate à branche relationnelle tant que le § 16.2 de
    % docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md tient
    (   string(Sig), sub_string(Sig, _, _, _, "relationnelle(") -> domain_error(strate_sans_branche, E) ; true ),
    (   string(Sig), signature_valide(Sig) -> true ; domain_error(signature_de_strate, E) ),
    (   natures_admises_triees(Natures) -> true ; domain_error(natures_de_strate, E) ),
    (   ( Niveau == 'A' ; Niveau == 'B' ) -> atom_string(Niveau, NiveauS) ; domain_error(niveau_de_strate, E) ),
    (   texte_non_vide(Mesure, MesureS) -> true ; domain_error(mesure_de_strate, E) ),
    (   nonvar(Versions), Versions = versions(K, B, R),
        texte_non_vide(K, KS), texte_non_vide(B, BS), texte_non_vide(R, RS)
    ->  true
    ;   domain_error(versions_de_strate, E)
    ).

natures_admises_triees(Ns) :-
    is_list(Ns), Ns \== [], ground(Ns),
    natures_de_strate(Admises),
    forall(member(N, Ns), memberchk(N, Admises)),
    sort(Ns, Ns0), Ns0 == Ns.

texte_non_vide(X, S) :- ( atom(X) ; string(X) ), !, atom_string(X, S), S \== "".

% --- Les natures d'hypothèse d'une preuve (B.2) ---------------------------------------------------------------------------------

% natures_de_la_preuve(+Preuve, +ClasseLexicale, +AvecAppuiLexical, -Natures) : l'ensemble des natures de ses hypothèses (NOYAU_0_4,
% § 2) : inventaire_mot_egal | designation | lien_non_atteste_mot_partage | non_admise(Nature). ClasseLexicale : la classe de la preuve
% (sortie_noyau:classe_d_une_preuve/2) ; AvecAppuiLexical : true si elle a au moins un appui lexical.
natures_de_la_preuve(preuve(_, _, _, _, Js, Hs), Classe, Avec, Natures) :- !,
    parmi([mot_egal_type, direct, inclusion], Classe),
    must_be(boolean, Avec),
    must_be(list, Js), must_be(list, Hs),
    findall(W, ( member(j(_, A, appui(_, _, _, _)), Js), mot_de_l_atome(A, W) ), MotsRequete),
    findall(W, ( member(j(_, _, appui(_, _, _, L)), Js), mot_du_lien(L, W) ), MotsTexte),
    maplist(nature_de_l_hypothese(Classe, Avec, MotsRequete, MotsTexte), Hs, Ns),
    sort(Ns, Natures).
natures_de_la_preuve(P, _, _, _) :- domain_error(preuve_du_noyau, P).

mot_de_l_atome(type(_, W), W).
mot_de_l_atome(propriete(_, W), W).
mot_de_l_atome(evenement(_, W), W).
mot_de_l_atome(relation(_, W, _), W).
mot_de_l_atome(genre(W), W).

% le mot du texte d'un appui lexical : chemin(W, _) ou couverture(W, _, _) (docs/USAGES_SORTIE.md, § 2)
mot_du_lien(chemin(W, _), W).
mot_du_lien(couverture(W, _, _), W).

nature_de_l_hypothese(Classe, Avec, MQ, MT, H, N) :-
    (   H = hyp(Nat, Contenu), atom(Nat), nonvar(Contenu) -> nature_(Nat, Contenu, Classe, Avec, MQ, MT, N)
    ;   domain_error(hypothese_du_noyau_0_4, H)
    ).
nature_(inventaire_non_exhaustif, _, mot_egal_type, true, _, _, inventaire_mot_egal) :- !.
nature_(_, designation_supposee(_, _, _), _, _, _, _, designation) :- !.
nature_(connaissance_non_attestee, connaissance(sens(_, _, W, _), _, _), _, _, MQ, MT, lien_non_atteste_mot_partage) :-
    memberchk(W, MQ), memberchk(W, MT), !.
nature_(Nat, _, _, _, _, _, non_admise(Nat)).

% --- La décision ----------------------------------------------------------------------------------------------------------------

% categorie_du_code(+Faits, -Categorie) : Faits : un dict de tag faits dont toutes les clés sont obligatoires :
%   statut (atome), usage (la classe, chaîne), exploitabilite (la raison, chaîne), code_complet, document_complet (booléens), rang (1 | 2),
%   compilation (statut, atome), renforcee, famille_justifiee, k_essai, cloture, masque (booléens), fidelite (l'état),
%   preuves ([preuve(Acceptee, Natures, DansLeRegime, Rang)]), langue (atome), signature (chaîne ou aucune), strates (normalisées),
%   versions (versions(K, Base, Regles) ou aucune). Categorie : _{classe, raison, strate} (strate : l'Id ou null).
categorie_du_code(F, Categorie) :-
    controler_les_faits(F),
    (   F.usage == "certifie"
    ->  ( F.fidelite == etablie -> true ; domain_error(fidelite_d_un_code_certifie, F.fidelite) ),
        categorie(etabli, "règle 1 : code certifié et fidélité des versions linguistiques établie", null, Categorie)
    ;   F.usage == "hors_usage"
    ->  categorie(hors_categorie, "règle 4 : usage hors_usage, aucune proposition n'est faite", null, Categorie)
    ;   condition_manquante(F, Resultat),
        (   Resultat = aucune(Strate)
        ->  format(string(R), "règle 2 : statut conditionnel, strate qualifiée ~s", [Strate]),
            categorie(conditionnel_qualifie, R, Strate, Categorie)
        ;   Resultat = manque(R),
            categorie(exploratoire_non_qualifie, R, null, Categorie)
        )
    ).

categorie(Classe, Raison, Strate, _{classe: C, raison: Raison, strate: Strate}) :-
    classes_de_categorie(Cs), memberchk(Classe, Cs),
    atom_string(Classe, C).

controler_les_faits(F) :-
    (   is_dict(F, faits) -> true ; domain_error(faits_de_categorie, F) ),
    must_be(atom, F.statut),
    parmi(["certifie", "appui_lexical_direct", "exploratoire", "hors_usage"], F.usage),
    must_be(string, F.exploitabilite),
    maplist(must_be(boolean), [F.code_complet, F.document_complet, F.renforcee, F.famille_justifiee, F.k_essai, F.cloture, F.masque]),
    parmi([1, 2], F.rang),
    must_be(atom, F.compilation),
    controler_etat(F.fidelite),
    must_be(list, F.preuves),
    (   forall(member(P, F.preuves), ( P = preuve(A, N, D, R), memberchk(A, [true, false]), is_list(N), memberchk(D, [true, false]),
                                       memberchk(R, [1, 2]) ))
    ->  true
    ;   domain_error(preuves_de_categorie, F.preuves)
    ),
    must_be(atom, F.langue),
    ( F.signature == aucune -> true ; must_be(string, F.signature) ),
    must_be(list, F.strates),
    ( F.versions == aucune -> true ; F.versions = versions(_, _, _) -> true ; domain_error(versions_des_strates, F.versions) ).

% condition_manquante(+Faits, -Resultat) : manque(Raison), la première condition manquante (de la règle 1 pour un statut etabli, de la
% règle 2 sinon) ; aucune(Strate) si toutes les conditions de la règle 2 sont remplies. Un code certifie n'arrive pas ici.
condition_manquante(F, manque(R)) :-
    F.statut == etabli, !,
    format(string(R), "règle 1 : code établi non certifié (~s)", [F.exploitabilite]).
condition_manquante(F, manque(R)) :-
    manque_hors_strate(F, R), !.
condition_manquante(F, Resultat) :- manque_de_strate(F, Resultat).

manque_hors_strate(F, R) :-
    F.statut \== conditionnel, !,
    format(string(R), "règle 2 : statut ~w, pas conditionnel", [F.statut]).
manque_hors_strate(F, "règle 2 : code incomplet") :- F.code_complet == false, !.
manque_hors_strate(F, "règle 2 : document incomplet") :- F.document_complet == false, !.
manque_hors_strate(F, "règle 2 : rang 2 (seules des preuves de second rang)") :- F.rang == 2, !.
manque_hors_strate(F, R) :-
    F.compilation \== compilee, !,
    format(string(R), "règle 2 : compilation ~w", [F.compilation]).
manque_hors_strate(F, "règle 2 : suffisante renforcée") :- F.renforcee == true, !.
manque_hors_strate(F, "règle 2 : famille de constructions non justifiée") :- F.famille_justifiee == false, !.
manque_hors_strate(F, R) :-
    \+ memberchk(preuve(true, _, true, _), F.preuves),
    memberchk(preuve(true, _, _, _), F.preuves), !,
    raison_hors_regime(R).
manque_hors_strate(F, "règle 2 : K d'essai (usage tests)") :- F.k_essai == true, !.
manque_hors_strate(F, "règle 2 : clôture postulée") :- F.cloture == true, !.
manque_hors_strate(F, "règle 2 : K en mode attestees_seules (information incertaine masquée)") :- F.masque == true, !.
manque_hors_strate(F, R) :- F.fidelite \== etablie, !, raison_fidelite(F.fidelite, R).

raison_hors_regime("règle 2 : l'approbation de la famille ne couvre pas la coréférence de deux entités de la requête").

% la dernière condition : une preuve acceptée de rang 1 dont les natures sont exactement celles d'une strate qualifiée (de la langue et de la
% signature du code), mesurée sur les versions courantes, et dans le régime d'identité
manque_de_strate(F, Resultat) :-
    findall(Id-V-D, candidate(F, Id, V, D), Cands),
    (   Cands == []
    ->  Resultat = manque("règle 2 : aucune strate qualifiée pour les natures d'hypothèse des preuves acceptées de rang 1")
    ;   versions_courantes(F.versions, Courantes),
        include({Courantes}/[_-V-_]>>(V == Courantes), Cands, Actuelles),
        (   Actuelles == []
        ->  Resultat = manque("règle 2 : strate mesurée sur d'autres versions")
        ;   findall(Id, member(Id-_-true, Actuelles), Ids0), sort(Ids0, Ids),
            (   Ids = [Id|_] -> Resultat = aucune(Id)
            ;   raison_hors_regime(R), Resultat = manque(R)
            )
        )
    ).

candidate(F, Id, Versions, DansLeRegime) :-
    atom_string(F.langue, L),
    member(preuve(true, Natures, DansLeRegime, 1), F.preuves),                 % W2 : de rang 1 elle-même
    member(strate(Id, L, Sig, Natures, _, _, Versions), F.strates),
    Sig == F.signature.

% sans versions courantes, une strate qui pourrait s'appliquer ne peut pas être jugée : une erreur, jamais un « non »
versions_courantes(versions(K, B, R), versions(KS, BS, RS)) :-
    texte_non_vide(K, KS), texte_non_vide(B, BS), texte_non_vide(R, RS), !.
versions_courantes(V, _) :- domain_error(versions_courantes_pour_les_strates, V).

% --- Le document fusionné ----------------------------------------------------------------------------------------------------------

% categorie_fusionnee(+Code, -Categorie) : la catégorie d'un code (dict JSON de la sortie 1.10) d'après ses champs fusionnés : seul le
% rang y change ; un code de rang 2 est au mieux règle 3
categorie_fusionnee(Code, Categorie) :-
    must_be(dict, Code),
    Rang = Code.usage.rang, Usage = Code.usage.classe,
    parmi([1, 2], Rang),
    C0 = Code.categorie, Cl = C0.classe,
    parmi(["etabli", "conditionnel_qualifie", "exploratoire_non_qualifie", "hors_categorie"], Cl),
    (   ( Cl == "hors_categorie" -> Usage \== "hors_usage" ; Usage == "hors_usage" )
    ->  domain_error(categorie_coherente_avec_l_usage, Cl-Usage)
    ;   true
    ),
    (   Rang == 2, memberchk(Cl, ["etabli", "conditionnel_qualifie"])
    ->  categorie(exploratoire_non_qualifie, "règle 2 : rang 2 (seules des preuves de second rang)", null, Categorie)
    ;   Categorie = C0
    ).
