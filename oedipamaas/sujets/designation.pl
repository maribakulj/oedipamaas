/*  Les désignations (docs/CANAL_SUJETS.md, § 4, § 5 et § 7 ter) : ce qu'une déclaration (le titre, le champ sujet) désigne dans la table.

    designer(+Langue, +Sorte, +Chaine, -Designation), designer/3 = designer/4 avec Sorte = titre (la plus prudente : voir D3).
      Langue ∈ fr | en | aucune (la langue du document : sans elle, les libellés des deux langues sont admis ; avec elle, seulement ceux de la
      langue). Sorte ∈ titre | titre_texte | sujet (la déclaration lue : D3).
    Designation = designation(Statut, Notations, Provenance, Forme, Regles) :
      Statut      l'un des termes du § 5 :
                    declare(reference(R))
                    designe_sous_hypothese(usage_conventionnel)
                    designe_sous_hypothese(usage_conventionnel, designation_partielle(Regle)),  Regle ∈ prefixe_de_titre, nom_seul
                    ambigu(Liste, Fondement)   Fondement : liste triée, sans doublon, non vide, de usage_conventionnel,
                                               designation_partielle(Regle), reference(R) : ce sur quoi repose la désignation (D9) ; plusieurs
                                               éléments quand une référence et un libellé se contredisent (D4)
                    non_resolu
                  Il n'existe pas de statut `designe` sans hypothèse ; aucun statut n'est sur l'échelle de la figure.
      Notations   atomes, triés, sans doublon ([] si non_resolu)
      Provenance  [e(Source, Id, Langue, Libelle, Notation), ...] triée, sans doublon : les entrées de la table qui fondent la désignation
                  (Langue ∈ fr | en ; pour une égalité avec la clé d'un personnage : la langue de la déclaration, la source iconclass, la clé
                  comme libellé ; sans langue de document, une entrée par langue : D2 ; pour une variante L1v (D18) :
                  e(iconclass_variante, Ligne, Langue, Forme, Notation), Ligne = numéro de ligne de la ressource L1v)
      Forme       la forme normalisée de la déclaration (§ 4)
      Regles      les règles de normalisation qui ont changé quelque chose

    L'ordre de décision (le premier qui désigne l'emporte ; chaque étape est une règle nommée) :
      1. la RÉFÉRENCE : la déclaration cite une référence (« (Gn 22) » en parenthèse finale ; « Genèse 22 » en entier pour la seule
         déclaration `sujet`, D3) que la table associe à une ou plusieurs notations (reference_notation : la notation est dans la table et
         son libellé Iconclass cite le même livre-chapitre et, si la déclaration cite des versets, les mêmes). Une seule notation :
         declare(reference(R)) (R : la référence canonique) ; plusieurs : ambigu(Liste, [reference(R)]). Une référence que la table
         n'associe à rien n'est pas un échec : la déclaration retombe sur les étapes suivantes.
         D4 : si une forme reste après le retrait de la parenthèse et qu'elle désigne (étapes 2 à 4) des notations dont AUCUNE n'est égale,
         ancêtre ou descendante d'une notation de la référence, il n'y a pas de declare : ambigu sur l'union des notations, fondement
         [reference(R), ...]. Forme restante vide, non désignante ou compatible : la référence l'emporte.
         D17 : quand la forme entière ne désigne rien par les étapes 2 et 3, chaque SEGMENT-PERSONNAGE (un segment de l'étape 4, suivi d'un
         complément, que l'étape 2 reconnaît comme nom de personnage) est confronté à la référence comme une forme désignante, avec la
         désignation que l'étape 2 donne à ce segment, bien que l'étape 4 n'en tire rien (D13) : « Helena by Rossetti (Gn 22) » a le statut
         de « Helena (Gn 22) ». Un segment-personnage ne désigne toujours rien hors de cette confrontation.
      2. le PERSONNAGE (D1, D2) : la forme normalisée est un nom de personnage de la table : la clé d'une notation 11H(CLE) / 11HH(CLE)
         (comparée pliée : accents ôtés, préfixe saint / sainte / st / st. / ste retiré de la déclaration), ou un libellé L1 / L2 d'une telle
         notation (la notation de personnage elle-même). Seules des notations de personnage sont retenues, jamais un épisode ni une scène qui
         porterait le même libellé. Égalité avec une clé : designation_partielle(nom_seul) (ambigu entre personnages s'il y en a
         plusieurs) ; égalité avec un libellé seulement (« Jérôme de Stridon », alias Wikidata) : usage_conventionnel, sur les
         personnages seuls. La règle précède l'égalité de libellé.
      3. l'ÉGALITÉ : la forme normalisée égale la forme normalisée d'un libellé de L1 ou de L2 : designe_sous_hypothese(usage_conventionnel) ;
         plusieurs notations : ambigu(Liste, [usage_conventionnel]).
         D18 (L1v, ressource déclarée des variantes de nom d'Iconclass ; sans elle dans la table, rien ne change) : une variante dont la
         forme normalisée égale la forme est candidate au même titre qu'un libellé ; les candidats de la forme sont l'union de L1, L2 et L1v,
         provenances distinctes. L1v n'est jamais une clé de personnage : elle ne déclenche ni D1 ni nom_seul.
         Pas de montée par L1v : la désignation des étapes 2 à 4 est calculée SANS L1v, puis L1v s'y ajoute (ajouter_variantes/3). Elle
         ne peut qu'apporter des notations (ambigu sur l'union) ou, quand elle ne vise que des notations déjà désignées, sa provenance :
         le statut est alors celui d'avant (une désignation partielle ne devient jamais usage_conventionnel). Une variante égale à la clé
         d'un personnage déjà désigné (étape 2), quand L1v n'apporte aucune notation nouvelle, n'ajoute rien, pas même sa provenance ;
         sinon sa provenance est gardée dans l'union. L1v ne sert pas à l'étape 4 ; elle ne désigne seule (usage_conventionnel) qu'une
         forme que les étapes 2 à 4 ne désignent pas.
         Dans la confrontation de D4 et D17, la désignation par L1v est une désignation À PART (elle ne rachète jamais une autre
         désignation incompatible : elle ne conduit qu'à ambigu) ; il suffit d'UNE notation incompatible avec la référence qu'elle
         APPORTE (absente des désignations confrontées sans L1v), même si d'autres notations de l'union sont compatibles ; une variante
         qui ne vise que des notations déjà présentes ne change pas le statut (§ 3 quater) ; un segment égal à une variante, suivi d'un
         complément, y compte comme un segment-personnage.
      4. prefixe_de_titre : la déclaration est un libellé (étape 3, jamais un personnage : D13, un segment que l'étape 2 reconnaît comme
         nom de personnage n'est pas candidat, « Helena by Rossetti » ne désigne rien, ni le personnage ni une scène) suivi d'un complément d'agent ou de lieu :
         connecteur (par, by, à, au, aux, at, in, dans) puis un nom propre (mots à majuscule, particules admises : de, du, van...).
         « Le Sacrifice d'Isaac par Abraham » désigne le libellé « sacrifice d'isaac » ; « Le Sacrifice d'Isaac par ses fils » non
         (« ses fils » n'est pas un nom propre) ; « Judith à sa toilette » non.
      5. non_resolu.
    Aucune recherche de sous-chaîne libre : les candidats de l'étape 4 sont les segments qui finissent à une espace ou une virgule,
    cherchés comme libellé entier dans l'index (jamais « libellé contenant... »).  */
:- module(canal_sujets_designation,
          [ designer/3, designer/4, statut_en_chaine/2, regles_partielles/1, statuts_possibles/1 ]).
:- encoding(utf8).
:- use_module(library(pcre)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(normalisation_declaree).
:- use_module(table_sujets_lecture).
:- use_module(calcul_correspondances, [notation_ancetre/2]).

regles_partielles([prefixe_de_titre, nom_seul]).
statuts_possibles([declare, designe_sous_hypothese, ambigu, non_resolu]).

designer(Langue, Chaine, D) :- designer(Langue, titre, Chaine, D).

designer(Langue, Sorte, Chaine, designation(Statut, Notations, Provenance, Forme, Regles)) :-
    must_be(oneof([fr, en, aucune]), Langue),
    must_be(oneof([titre, titre_texte, sujet]), Sorte),
    normaliser(Chaine, norm(Forme, FormeCasse, Regles, Refs0)),
    references_admises(Sorte, Regles, Refs0, Refs, Nue),
    (   Forme == "", Refs == [] -> D = rien
    ;   Refs \== [], par_reference(Refs, DR) -> concilier(Langue, Forme, FormeCasse, Nue, DR, D)
    ;   Forme == "" -> D = rien
    ;   par_forme(Langue, Forme, FormeCasse, D0) -> D = D0
    ;   D = rien
    ),
    statut_de(D, Statut, Notations, Provenance).

% D3 : une déclaration entière lue comme référence (la parenthèse finale n'a pas été retirée : la règle `reference_finale` n'a rien
% changé) ne vaut que pour la déclaration `sujet` ; ailleurs elle est une chaîne ordinaire (aucune référence).
references_admises(_, _, [], [], false) :- !.
references_admises(_, Regles, Refs, Refs, false) :- memberchk(reference_finale, Regles), !.
references_admises(sujet, _, Refs, Refs, true) :- !.
references_admises(_, _, _, [], false).

% d(Fondement, Notations, Provenance) : Fondement = liste triée de usage_conventionnel, designation_partielle(R), reference(R)
statut_de(rien, non_resolu, [], []).
statut_de(d(Fond, Ns, Prov), Statut, Ns, Prov) :-
    (   Ns = [_|[_|_]] -> Statut = ambigu(Ns, Fond)
    ;   Fond == [usage_conventionnel] -> Statut = designe_sous_hypothese(usage_conventionnel)
    ;   Fond = [designation_partielle(P)] -> Statut = designe_sous_hypothese(usage_conventionnel, designation_partielle(P))
    ;   Fond = [reference(R)] -> Statut = declare(reference(R))
    ).

% la désignation par la forme : les étapes 2 à 4 SANS L1v, puis L1v par-dessus (D18). L1v ne désigne seule que ce que rien d'autre
% ne désigne : par construction, elle ne change pas le statut d'une désignation dont elle n'élargit pas les notations.
par_forme(Langue, Forme, FormeCasse, D) :-
    (   par_forme_sans_variante(Langue, Forme, FormeCasse, D0)
    ->  (   par_variante(Langue, Forme, DV) -> ajouter_variantes(D0, [DV], D) ; D = D0 )
    ;   par_variante(Langue, Forme, D)
    ).

% étapes 2 à 4, la première qui désigne : la désignation d'avant D18
par_forme_sans_variante(Langue, Forme, FormeCasse, D) :-
    (   par_forme_entiere_sans_variante(Langue, Forme, D0) -> D = D0
    ;   par_prefixe(Langue, Forme, FormeCasse, D)
    ).

% étapes 2 et 3 SANS L1v (la confrontation les distingue de l'étape 4 : D17)
par_forme_entiere_sans_variante(Langue, Forme, D) :-
    (   par_personnage(Langue, Forme, D0) -> D = D0
    ;   par_egalite(Langue, Forme, D)
    ).

% ajouter_variantes(+D0, +DVs, -D) : D18. Les désignations L1v DVs ajoutées à la désignation D0 (établie sans L1v) : une notation
% nouvelle : ambigu sur l'union ; sinon D0 garde son fondement et ses notations (donc son statut) et ne reçoit que la provenance L1v,
% sauf celle d'une variante égale à la clé du personnage qu'elle vise (l'étape 2 l'emporte : sortie inchangée).
ajouter_variantes(D0, DVs, D) :-
    (   member(DV, DVs), apporte_une_notation(DV, [D0])
    ->  unir([D0|DVs], D)
    ;   D0 = d(Fond, Ns, Prov0),
        findall(E, ( member(d(_, _, Es), DVs), member(E, Es), \+ variante_egale_a_la_cle(E) ), Ajouts),
        append(Prov0, Ajouts, Prov1), sort(Prov1, Prov),
        D = d(Fond, Ns, Prov)
    ).

% la forme de la variante est-elle la clé de la notation qu'elle vise (au sens de l'étape 2) ?
variante_egale_a_la_cle(E) :-
    E = e(_, _, _, _, N),
    variante_de_forme(Forme, E),
    cle_de_forme(Forme, N, _), !.

% la forme est-elle une variante L1v (D18) ? fondement : usage_conventionnel, jamais plus fort
par_variante(Langue, Forme, d([usage_conventionnel], Ns, Prov)) :-
    findall(E, ( variante_de_forme(Forme, E), E = e(_, _, La, _, _), langue_admise(Langue, La) ), Es0),
    Es0 \== [],
    sort(Es0, Prov), notations_de(Prov, Ns).

% la désignation D apporte-t-elle une notation qu'aucune de Ds ne porte ?
apporte_une_notation(d(_, Ns, _), Ds) :-
    member(N, Ns), \+ ( member(d(_, Ns0, _), Ds), memberchk(N, Ns0) ), !.

% --- 1. la référence ---------------------------------------------------------------------------------------------------------------
par_reference(Refs, d([reference(R)], Ns, Prov)) :-
    Refs \== [],
    findall(N-e(iconclass, N, La, Lib, N),
            ( member(ref(Cle, Chap, Vers, _), Refs), reference_de_notation(Cle, Chap, V0, N, La, Lib), ( Vers == '' ; Vers == V0 ) ),
            Ps0),
    Ps0 \== [],
    pairs_keys_values(Ps0, Ns0, Es0), sort(Ns0, Ns), sort(Es0, Prov),
    findall(C, member(ref(_, _, _, C), Refs), Cs), atomic_list_concat(Cs, '; ', R).

% D4 : la forme restante, quand elle désigne quelque chose, est-elle compatible avec la référence ?
%   compatible : une notation de la forme est égale, ancêtre ou descendante d'une notation de la référence : la référence l'emporte ;
%   sinon (aucune ne l'est) : ambigu sur l'union, aucun declare. Une référence nue (D3, `sujet`) n'a pas de forme restante.
%   D17 : les désignations confrontées sont celle de la forme et celles de ses segments-personnages ; il suffit qu'UNE soit incompatible
%   pour qu'il n'y ait pas de declare ; l'union est alors celle de la référence et de TOUTES ces désignations (D4 : toutes gardées).
concilier(_, _, _, true, DR, DR) :- !.
concilier(_, "", _, _, DR, DR) :- !.
concilier(Langue, Forme, FormeCasse, false, DR, D) :-
    designations_a_confronter(Langue, Forme, FormeCasse, DFs),
    DR = d(_, NsR, _),
    (   member(d(_, NsF, _), DFs), \+ compatibles(NsR, NsF)
    ->  unir([DR|DFs], D0)
    ;   D0 = DR
    ),
    designations_par_variante(Langue, Forme, FormeCasse, DVs),
    confronter_variantes(DVs, DR, DFs, D0, D).

% D18 : la désignation L1v ne sert qu'à conduire à ambigu. D0 est la conclusion sans L1v. Quand la référence l'emporte (D0 == DR),
% D0 reste telle quelle sauf si L1v APPORTE (notation absente des désignations DFs confrontées sans L1v) UNE notation incompatible avec
% la référence, même si d'autres notations de l'union sont compatibles (SPEC_CORRECTION_L1V v0.5, § 3 quater) : une notation
% incompatible déjà présente dans DFs ne compte pas, le statut ne dépend pas de la seule présence d'une provenance L1v. Quand D0 est
% déjà un conflit, L1v s'y ajoute comme hors référence (ajouter_variantes/3). L1v ne peut donc ni faire monter un statut, ni racheter
% une désignation incompatible.
confronter_variantes([], _, _, D, D) :- !.
confronter_variantes(DVs, DR, DFs, D0, D) :-
    DR = d(_, NsR, _),
    (   D0 \== DR
    ->  ajouter_variantes(D0, DVs, D)
    ;   member(d(_, NsV, _), DVs), member(N, NsV), \+ compatibles(NsR, [N]),
        apporte_une_notation(d(_, [N], _), DFs)
    ->  append([DR|DFs], DVs, Ds), unir(Ds, D)
    ;   D = D0
    ).

% les désignations L1v à confronter : celle de la forme entière ; quand aucune étape 2 ou 3 (L1v comprise) ne la désigne, celles de ses
% segments suivis d'un complément (D17 : un segment égal à une variante compte comme un segment-personnage)
designations_par_variante(Langue, Forme, FormeCasse, DVs) :-
    (   par_variante(Langue, Forme, DV)
    ->  DVs = [DV]
    ;   par_forme_entiere_sans_variante(Langue, Forme, _)
    ->  DVs = []
    ;   findall(DS, ( segment_avant_complement(Forme, FormeCasse, Segment), par_variante(Langue, Segment, DS) ), DVs)
    ).

% designations_a_confronter(+Langue, +Forme, +FormeCasse, -Ds) : les désignations de la forme restante SANS L1v (D18 les ajoute à part :
% designations_par_variante/4) (étapes 2 à 4, la première qui désigne)
% et, quand les étapes 2 et 3 ne désignent pas la forme entière, celles de ses segments-personnages (D17). [] : la forme ne désigne rien.
designations_a_confronter(Langue, Forme, FormeCasse, Ds) :-
    (   par_forme_entiere_sans_variante(Langue, Forme, D0)
    ->  Ds = [D0]
    ;   findall(DS, par_segment_personnage(Langue, Forme, FormeCasse, DS), Segments),
        (   par_prefixe(Langue, Forme, FormeCasse, DP) -> Ds = [DP|Segments] ; Ds = Segments )
    ).

% D17 : un segment suivi d'un complément, reconnu comme nom de personnage : sa désignation est celle de l'étape 2 pour ce segment
par_segment_personnage(Langue, Forme, FormeCasse, D) :-
    segment_avant_complement(Forme, FormeCasse, Segment),
    par_personnage(Langue, Segment, D).

compatibles(NsA, NsB) :- member(A, NsA), member(B, NsB), notations_liees(A, B), !.

unir(Ds, d(Fond, Ns, Prov)) :-
    findall(F, ( member(d(Fs, _, _), Ds), member(F, Fs) ), Fond0), sort(Fond0, Fond),
    findall(N, ( member(d(_, Ns0, _), Ds), member(N, Ns0) ), Ns1), sort(Ns1, Ns),
    findall(P, ( member(d(_, _, Ps), Ds), member(P, Ps) ), Prov0), sort(Prov0, Prov).

notations_liees(A, B) :- ( A == B ; notation_ancetre(A, B) ; notation_ancetre(B, A) ), !.

% --- 2. le personnage (D1, D2) -----------------------------------------------------------------------------------------------------
par_personnage(Langue, Forme, d(Fond, Ns, Prov)) :-
    findall(N-Cle, cle_de_forme(Forme, N, Cle), Ks0), sort(Ks0, Ks),
    findall(E, ( entrees_de_libelle(Langue, Forme, Es0), member(E, Es0), E = e(_, _, _, _, N), notation_est_personnage(N) ), Ls0),
    sort(Ls0, Ls),
    (   Ks \== []
    ->  findall(E, ( member(N-Cle, Ks), langues_de(Langue, La), E = e(iconclass, N, La, Cle, N) ), Es1),
        append(Es1, Ls, Es2), sort(Es2, Prov),
        Fond = [designation_partielle(nom_seul)]
    ;   Ls \== [],
        Prov = Ls, Fond = [usage_conventionnel]
    ),
    notations_de(Prov, Ns).

% la forme égale-t-elle la clé du personnage N ? (D2 : pliée, avec ou sans préfixe de saint)
cle_de_forme(Forme, N, Cle) :-
    plier_accents(Forme, Plie), candidat_de_cle(Plie, P), cle_de_personnage(P, N, Cle).

% la forme pliée, et la forme pliée sans préfixe de saint (D2)
candidat_de_cle(Plie, Plie).
candidat_de_cle(Plie, Reste) :- sans_prefixe_de_saint(Plie, Reste).

% une clé n'a pas de langue : la provenance porte celle de la déclaration ; sans elle, les deux langues admises (fr, en)
langues_de(aucune, La) :- !, member(La, [fr, en]).
langues_de(La, La).

% --- 3. l'égalité ----------------------------------------------------------------------------------------------------------------------
par_egalite(Langue, Forme, d([usage_conventionnel], Ns, Prov)) :-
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
langue_admise(L, L).

% --- 4. prefixe_de_titre ---------------------------------------------------------------------------------------------------------------
par_prefixe(Langue, Forme, FormeCasse, d([designation_partielle(prefixe_de_titre)], Ns, Prov)) :-
    findall(E,
            ( segment_avant_complement(Forme, FormeCasse, Libelle),
              \+ par_personnage(Langue, Libelle, _),            % D13 : un segment reconnu comme nom de personnage n'est jamais candidat
              entrees_non_personnages(Langue, Libelle, Es), member(E, Es) ),
            Es0),
    Es0 \== [],
    sort(Es0, Prov), notations_de(Prov, Ns).

% segment_avant_complement(+Forme, +FormeCasse, -Segment) : les segments qui finissent à une espace ou une virgule et dont le reste est un
% complément (étape 4 et D17 : la même découpe ; aucune sous-chaîne libre)
segment_avant_complement(Forme, FormeCasse, Segment) :-
    sub_string(Forme, P, 1, _, C), memberchk(C, [" ", ","]), P > 0,
    sub_string(Forme, 0, P, _, Segment),
    sub_string(FormeCasse, P, _, 0, Reste),
    complement(Reste).

% complement(+Reste) : « , par Abraham », « à Rome », « by Rembrandt van Rijn » : un connecteur, puis un nom propre (majuscules)
complement(Reste) :-
    re_match("^,?\\s+(?i:par|by|à|au|aux|at|in|dans)\\s+\\p{Lu}[\\p{L}\\p{M}'.-]*(?:\\s+(?:(?:de|du|des|van|von|der|den|da|di|del|della|le|la|el|y|ten|ter)\\s+)?\\p{Lu}[\\p{L}\\p{M}'.-]*)*$", Reste).

% --- sérialisation ----------------------------------------------------------------------------------------------------------------------
statut_en_chaine(Statut, Chaine) :-
    with_output_to(string(Chaine), write_term(Statut, [quoted(true), spacing(next_argument), max_depth(0)])).
