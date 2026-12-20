/*  Les désignations (docs/CANAL_SUJETS.md, § 4 et § 5) : ce qu'une déclaration (le titre, le champ sujet) désigne dans la table.

    designer(+Langue, +Chaine, -Designation) : Langue ∈ fr | en | aucune (la langue du document : sans elle, les libellés des deux
    langues sont admis ; avec elle, seulement ceux de la langue, plus les clés de personnages, qui n'ont pas de langue : « mul »).
    Designation = designation(Statut, Notations, Provenance, Forme, Regles) :
      Statut      l'un des termes du § 5 :
                    declare(reference(R))
                    designe_sous_hypothese(usage_conventionnel)
                    designe_sous_hypothese(usage_conventionnel, designation_partielle(Regle)),  Regle ∈ prefixe_de_titre, nom_seul
                    ambigu(Liste)
                    non_resolu
                  Il n'existe pas de statut `designe` sans hypothèse ; aucun statut n'est sur l'échelle de la figure.
      Notations   atomes, triés, sans doublon ([] si non_resolu)
      Provenance  [e(Source, Id, Langue, Libelle, Notation), ...] triée, sans doublon : les entrées de la table qui fondent la désignation
      Forme       la forme normalisée de la déclaration (§ 4)
      Regles      les règles de normalisation qui ont changé quelque chose

    L'ordre de décision (le premier qui désigne l'emporte ; chaque étape est une règle nommée) :
      1. la RÉFÉRENCE : la déclaration cite une référence (« (Gn 22) », ou « Genèse 22 » en entier) que la table associe à une ou
         plusieurs notations (reference_notation : la notation est dans la table et son libellé Iconclass cite la même livre-chapitre
         et, si la déclaration cite des versets, les mêmes). Une seule notation : declare(reference(R)) (R : la référence canonique) ;
         plusieurs : ambigu(Liste), car la référence ne choisit pas entre elles. Une référence que la table n'associe à rien n'est
         pas un échec : la déclaration retombe sur les étapes suivantes (la désignation ne dit jamais « declare » sans référence).
      2. l'ÉGALITÉ : la forme normalisée égale la forme normalisée d'un libellé de L1 ou de L2, quelle que soit la notation (§ 5 : un libellé
         de personnage ou d'épisode de saint est un libellé comme un autre) : designe_sous_hypothese(usage_conventionnel) ; plusieurs
         notations : ambigu(Liste).
      3. nom_seul : la forme égale la CLÉ Iconclass d'un personnage (11H(CLE), 11HH(CLE) ; langue « mul ») sans égaler un libellé :
         designe_sous_hypothese(usage_conventionnel, designation_partielle(nom_seul)), notation = le personnage (11H(...)), jamais un
         épisode ; plusieurs : ambigu(Liste) de personnages.
      4. prefixe_de_titre : la déclaration est un libellé (étape 2, jamais un personnage) suivi d'un complément d'agent ou de lieu :
         connecteur (par, by, à, au, aux, at, in, dans) puis un nom propre (mots à majuscule, particules admises : de, du, van...).
         « Le Sacrifice d'Isaac par Abraham » désigne le libellé « sacrifice d'isaac » ; « Le Sacrifice d'Isaac par ses fils » non
         (« ses fils » n'est pas un nom propre) ; « Judith à sa toilette » non.
      5. non_resolu.
    Aucune recherche de sous-chaîne libre : les candidats de l'étape 4 sont les segments qui finissent à une espace ou une virgule,
    cherchés comme libellé entier dans l'index (jamais « libellé contenant... »).  */
:- module(canal_sujets_designation,
          [ designer/3, statut_en_chaine/2, regles_partielles/1, statuts_possibles/1 ]).
:- encoding(utf8).
:- use_module(library(pcre)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(normalisation_declaree).
:- use_module(table_sujets_lecture).

regles_partielles([prefixe_de_titre, nom_seul]).
statuts_possibles([declare, designe_sous_hypothese, ambigu, non_resolu]).

designer(Langue, Chaine, designation(Statut, Notations, Provenance, Forme, Regles)) :-
    must_be(oneof([fr, en, aucune]), Langue),
    normaliser(Chaine, norm(Forme, FormeCasse, Regles, Refs)),
    (   Forme == "", Refs == [] -> D = rien
    ;   par_reference(Refs, D) -> true
    ;   Forme == "" -> D = rien
    ;   par_egalite(Langue, Forme, D) -> true
    ;   par_nom_seul(Langue, Forme, D) -> true
    ;   par_prefixe(Langue, Forme, FormeCasse, D) -> true
    ;   D = rien
    ),
    statut_de(D, Statut, Notations, Provenance).

statut_de(rien, non_resolu, [], []).
statut_de(d(Regle, Ns, Prov), Statut, Ns, Prov) :-
    (   Regle = reference(R) -> ( Ns = [_] -> Statut = declare(reference(R)) ; Statut = ambigu(Ns) )
    ;   Ns = [_|[_|_]] -> Statut = ambigu(Ns)
    ;   Regle == usage_conventionnel -> Statut = designe_sous_hypothese(usage_conventionnel)
    ;   Regle = partielle(P) -> Statut = designe_sous_hypothese(usage_conventionnel, designation_partielle(P))
    ).

% --- 1. la référence ---------------------------------------------------------------------------------------------------------------
par_reference(Refs, d(reference(R), Ns, Prov)) :-
    Refs \== [],
    findall(N-e(iconclass, N, La, Lib, N),
            ( member(ref(Cle, Chap, Vers, _), Refs), reference_de_notation(Cle, Chap, V0, N, La, Lib), ( Vers == '' ; Vers == V0 ) ),
            Ps0),
    Ps0 \== [],
    pairs_keys_values(Ps0, Ns0, Es0), sort(Ns0, Ns), sort(Es0, Prov),
    findall(C, member(ref(_, _, _, C), Refs), Cs), atomic_list_concat(Cs, '; ', R).

% --- 2. l'égalité ----------------------------------------------------------------------------------------------------------------------
par_egalite(Langue, Forme, d(usage_conventionnel, Ns, Prov)) :-
    entrees_de_libelle(Langue, Forme, Prov0), Prov0 \== [],
    notations_de(Prov0, Ns), sort(Prov0, Prov).

% les entrées dont le libellé (L1 ou L2) a cette forme, toute notation comprise
entrees_de_libelle(Langue, Forme, Es) :-
    findall(E, ( entree_de_forme(Forme, E), E = e(_, _, La, _, _), langue_admise(Langue, La) ), Es0),
    sort(Es0, Es).
% idem sans les notations de personnage : une désignation partielle (prefixe_de_titre) ne désigne jamais un personnage
entrees_non_personnages(Langue, Forme, Es) :-
    entrees_de_libelle(Langue, Forme, Es0),
    exclude([e(_, _, _, _, N)]>>notation_est_personnage(N), Es0, Es).

notations_de(Es, Ns) :- findall(N, member(e(_, _, _, _, N), Es), Ns0), sort(Ns0, Ns).

langue_admise(aucune, _) :- !.
langue_admise(_, mul) :- !.
langue_admise(L, L).

% --- 3. nom_seul -----------------------------------------------------------------------------------------------------------------------
par_nom_seul(_, Forme, d(partielle(nom_seul), Ns, Prov)) :-
    findall(E, nom_de_personnage(Forme, E), Es0), Es0 \== [],
    sort(Es0, Prov), notations_de(Prov, Ns).

% --- 4. prefixe_de_titre ---------------------------------------------------------------------------------------------------------------
par_prefixe(Langue, Forme, FormeCasse, d(partielle(prefixe_de_titre), Ns, Prov)) :-
    findall(E,
            ( sub_string(Forme, P, 1, _, C), memberchk(C, [" ", ","]), P > 0,
              sub_string(Forme, 0, P, _, Libelle),
              sub_string(FormeCasse, P, _, 0, Reste),
              complement(Reste),
              entrees_non_personnages(Langue, Libelle, Es), member(E, Es) ),
            Es0),
    Es0 \== [],
    sort(Es0, Prov), notations_de(Prov, Ns).

% complement(+Reste) : « , par Abraham », « à Rome », « by Rembrandt van Rijn » : un connecteur, puis un nom propre (majuscules)
complement(Reste) :-
    re_match("^,?\\s+(?i:par|by|à|au|aux|at|in|dans)\\s+\\p{Lu}[\\p{L}\\p{M}'.-]*(?:\\s+(?:(?:de|du|des|van|von|der|den|da|di|del|della|le|la|el|y|ten|ter)\\s+)?\\p{Lu}[\\p{L}\\p{M}'.-]*)*$", Reste).

% --- sérialisation ----------------------------------------------------------------------------------------------------------------------
statut_en_chaine(Statut, Chaine) :-
    with_output_to(string(Chaine), write_term(Statut, [quoted(true), spacing(next_argument), max_depth(0)])).
