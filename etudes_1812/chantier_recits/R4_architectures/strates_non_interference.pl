:- encoding(utf8).
/*  Chantier R, phase R4a : esquisse, NON chargée par le moteur.

    Contrôle statique de non-interférence entre mondes, pour les quatre architectures (A, B, C, D) de PROPOSITIONS.md,
    et détection des mutants qui réalisent les contre-modèles CM1 à CM8 (§ 2.4).

    Une règle abstraite regle(Arch, Id, Tete, Corps) dit : « les faits du monde Tete sont calculés à partir des faits des
    mondes Corps ». Le graphe de dépendance a une arête M -> Tete pour chaque M de Corps.

    Propriété NI (non-interférence, § 2.2) : aucun monde « amont interdit » n'atteint un monde protégé (fig, sortie_fig).
    Ce contrôle vérifie la prémisse syntaxique du théorème de découpage (§ 2.3) ; la conclusion sémantique
    (le modèle de fig ne dépend que de texte_desc et de k) en découle.

    Lancer : swipl -q -g principal -t halt strates_non_interference.pl
*/
:- module(strates_non_interference, [non_interference/2, principal/0]).

% --- Les mondes ------------------------------------------------------------------------------------------------
% Entrées : texte_desc (description), texte_titre (champ titre), texte_sujet (sujet déclaré), source_textes (textes
% des récits, hors ligne), iconclass (libellés et hiérarchie, hors ligne).
% Mondes calculés : k (K lexical actuel), fig (monde figuré), lettre (lecture compositionnelle du titre),
% doc (monde documentaire), tab (table de désignation compilée), recit (base narrative N), cmp (comparaisons),
% abd (identifications abductives), indice_titre (modalité titre, inerte).
% Sorties : sortie_fig (codes de figure), sortie_sujet (codes de sujet), sortie_cmp, sortie_abd.

protege(fig).
protege(sortie_fig).

amont_interdit(texte_titre).
amont_interdit(texte_sujet).
amont_interdit(source_textes).
amont_interdit(lettre).
amont_interdit(doc).
amont_interdit(tab).
amont_interdit(recit).
amont_interdit(cmp).
amont_interdit(abd).
amont_interdit(indice_titre).

% --- Architecture D (minimale) --------------------------------------------------------------------------------------
regle(d, d_lecture,   fig,          [texte_desc, k]).
regle(d, d_titre,     indice_titre, [texte_titre]).          % modalité titre : n'appuie rien
regle(d, d_noyau,     sortie_fig,   [fig, k]).
regle(d, d_k,         k,            [wordnet_wolf]).

% --- Architecture A (mondes séparés, canal documentaire, table de désignation) --------------------------------------
regle(a, Id, T, C) :- regle(d, Id, T, C), Id \== d_titre.
regle(a, a_lettre,    lettre,       [texte_titre, k]).
regle(a, a_doc,       doc,          [texte_titre, texte_sujet]).
regle(a, a_tab,       tab,          [iconclass, wikidata_extrait]).
regle(a, a_designe,   doc,          [doc, tab]).
regle(a, a_cmp,       cmp,          [fig, doc, tab, k]).     % schémas anonymes de phase, évalués sur fig
regle(a, a_sujet,     sortie_sujet, [doc, tab]).
regle(a, a_sortie_c,  sortie_cmp,   [cmp]).

% --- Architecture B (identification abductive nommée) ----------------------------------------------------------------
regle(b, Id, T, C) :- regle(a, Id, T, C).
regle(b, b_abd,       abd,          [fig, doc, tab, k]).
regle(b, b_sortie,    sortie_abd,   [abd]).

% --- Architecture C (base narrative externe) ---------------------------------------------------------------------------
regle(c, Id, T, C) :- regle(a, Id, T, C).
regle(c, c_recit,     recit,        [source_textes, iconclass]).
regle(c, c_cmp,       cmp,          [fig, recit, doc, tab, k]).

% --- Mutants : chacun réalise un contre-modèle de § 2.4 ---------------------------------------------------------------
% CM1 : le récit versé dans K (une espèce « narrative » lue par le noyau).
regle(mut_cm1, Id, T, C) :- regle(c, Id, T, C).
regle(mut_cm1, cm1,   k,            [recit]).
% CM2 : un code de sujet versé dans le canal de figure (D15/I2).
regle(mut_cm2, Id, T, C) :- regle(a, Id, T, C).
regle(mut_cm2, cm2,   sortie_fig,   [doc]).
% CM3 : un tri des codes de figure par le sujet désigné qui coupe (filtre) : la sortie de figure lit doc.
regle(mut_cm3, Id, T, C) :- regle(a, Id, T, C).
regle(mut_cm3, cm3,   sortie_fig,   [fig, k, doc]).
% CM7 : l'affectation des rôles (comparaison) relue par la lecture de la figure.
regle(mut_cm7, Id, T, C) :- regle(c, Id, T, C).
regle(mut_cm7, cm7,   fig,          [cmp]).
% CM8 : B+ (codes de figure conditionnels sous identification) dans le canal de figure.
regle(mut_cm8, Id, T, C) :- regle(b, Id, T, C).
regle(mut_cm8, cm8,   sortie_fig,   [fig, abd]).
% E1 (état du code à 16e54e6) : texte + genre titre lu comme description.
regle(etat_e1, Id, T, C) :- regle(d, Id, T, C).
regle(etat_e1, e1,    fig,          [texte_titre]).
% E2 (état du code) : sujet déclaré (genre notice) lu en portée represente.
regle(etat_e2, Id, T, C) :- regle(d, Id, T, C).
regle(etat_e2, e2,    fig,          [texte_sujet]).
% CM9 : la clôture des mentions du titre (P1) convertie en négation figurée.
regle(mut_cm9, Id, T, C) :- regle(a, Id, T, C).
regle(mut_cm9, cm9,   fig,          [lettre]).

% --- Le contrôle -------------------------------------------------------------------------------------------------------
arete(Arch, De, Vers) :- regle(Arch, _, Vers, Corps), member(De, Corps).

atteint(Arch, De, Vers) :- atteint_(Arch, De, Vers, [De]).
atteint_(Arch, De, Vers, _) :- arete(Arch, De, Vers).
atteint_(Arch, De, Vers, Vus) :-
    arete(Arch, De, Mid), \+ memberchk(Mid, Vus),
    atteint_(Arch, Mid, Vers, [Mid|Vus]).

% non_interference(+Arch, -Violations) : Violations = liste de Source-Protege.
non_interference(Arch, Violations) :-
    findall(S-P, ( amont_interdit(S), protege(P), atteint(Arch, S, P) ), V0),
    sort(V0, Violations).

architecture(d). architecture(a). architecture(b). architecture(c).
mutant(mut_cm1). mutant(mut_cm2). mutant(mut_cm3). mutant(mut_cm7). mutant(mut_cm8). mutant(mut_cm9).
mutant(etat_e1). mutant(etat_e2).

principal :-
    format("Architectures (attendu : aucune violation)~n"),
    forall(architecture(A),
           ( non_interference(A, V), format("  ~w : ~w~n", [A, V]), ( V == [] -> true ; format("  ECHEC~n") ) )),
    format("Mutants et état du code (attendu : au moins une violation chacun)~n"),
    forall(mutant(M),
           ( non_interference(M, V), format("  ~w : ~w~n", [M, V]), ( V \== [] -> true ; format("  ECHEC : mutant non détecté~n") ) )).
