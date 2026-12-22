:- encoding(utf8).
/*  `a_pref_rang` du banc comparatif du codage libre : la première preuve d'un code sous la politique `rang_traduction_cumule` n'emploie-t-elle que des
    sens de rang 1 ? Spécification : docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md, § 2.1 (vue O-rang, score ordinal) ; définition reprise de la
    campagne c5 (ablation A-pref, docs/mesures/CAMPAGNE_C5_1912.md, § 3 ; docs/POLITIQUE_PREFERENCE.md, §§ 7.2 et 7.3).

    JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5) : Prolog, il lit les traces du moteur et le rang d'un sens par le prédicat du moteur
    (preference:rang_du_sens/5, le même que celui de la clé de la politique) ; aucune règle n'est refaite, ni le noyau ni K ne sont appelés.

    DÉFINITION (c5, reprise sans changement)
      - la première preuve d'un code est la première des preuves dans l'ORDRE DU NOYAU (champ `ordre` du rejeu sous la politique ; le champ `ps`
        est trié et ne la conserve pas) ;
      - un appui lexical est un appui de cette preuve dont le lien est lexical (chemin ou couverture) ; les liens cle, alias, egal n'ont pas de sens témoin
        et ne sont pas dans `j` ;
      - le rang d'un appui est celui de preference:rang_du_sens/5 sous rang_traduction_cumule ; `null` : le sens n'a pas de rang ;
      - la valeur est true si la preuve a au moins un appui lexical et tous ont le rang 1 ; false si un appui n'a pas de rang ou un rang différent de 1 ;
        null si la preuve n'a AUCUN appui lexical (vacuité non tranchée ; le score ordinal la compte « pas de rang 1 »).
    Un code d'un texte que l'exécution sous la politique n'a pas terminé (délai, erreur) a la valeur null, raison `texte_non_termine_sous_la_politique` ;
    ces textes sont listés au bilan : ils ne sont jamais confondus avec un « pas de rang 1 » sans le dire.

    INVARIANT CONTRÔLÉ (la politique ne fait que ranger des candidats de même coût : POLITIQUE_PREFERENCE.md, § 4) : pour un texte terminé des deux côtés,
    les codes (notation, statut) conclus sous la politique sont exactement ceux des couples de l'exécution principale. Tout écart est une erreur.  */
:- module(rang_premiere_preuve, [ indicateur_des_rangs/3,     % +Rangs, -Valeur, -Raison
                                  premiere_preuve/4,          % +Code, :RangDe, -Valeur, -Raison
                                  preparer_index_rangs/2,     % +Base, -DescriptionDeLIndex
                                  rang_du_moteur/2,           % +Appui, -Rang
                                  annoter_couples/6           % +TextesPrincipaux, +Couples, +TextesSousPolitique, :RangDe, -Annotes, -Bilan
                                ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(pairs)).
:- use_module(library(error)).
:- use_module('../../oedipamaas/socle/preference', []).

:- meta_predicate premiere_preuve(+, 2, -, -), annoter_couples(+, +, +, 2, -, -).

% indicateur_des_rangs(+Rangs, -Valeur, -Raison) : les rangs (entier >= 1, ou null) des appuis lexicaux d'une preuve
indicateur_des_rangs(Rangs, Valeur, Raison) :-
    must_be(list, Rangs),
    maplist(est_un_rang, Rangs),
    (   Rangs == [] -> Valeur = null, Raison = sans_appui_lexical
    ;   memberchk(null, Rangs) -> Valeur = false, Raison = appui_sans_rang
    ;   maplist(==(1), Rangs) -> Valeur = true, Raison = tous_de_rang_1
    ;   Valeur = false, Raison = un_appui_de_rang_superieur_a_1
    ).

est_un_rang(R) :- R == null, !.
est_un_rang(R) :- must_be(positive_integer, R).

% premiere_preuve(+Code, :RangDe, -Valeur, -Raison) : Code est un code compact du rejeu sous la politique ({n, ps, ordre}) ; RangDe(+Appui, -Rang)
premiere_preuve(Code, RangDe, Valeur, Raison) :-
    champ(Code, ordre, Ordre),
    (   Ordre = [P|_] -> true ; domain_error(code_conclu_avec_preuve, Code) ),
    champ(P, i, I),
    (   I == 1 -> true ; domain_error(premiere_preuve_en_tete, I) ),
    champ(P, j, Appuis),
    maplist(RangDe, Appuis, Rangs),
    indicateur_des_rangs(Rangs, Valeur, Raison).

champ(D, K, V) :-
    must_be(dict, D),
    (   get_dict(K, D, V0) -> V = V0 ; existence_error(champ_du_code, K) ).

% preparer_index_rangs(+Base, -Index) : l'index BASE/rangs_sens.pl, contrôlé par le moteur (empreinte du code) ; un index périmé servi par dérogation
% (OEDIPAMAAS_INDEX_PERIME=accepter) est refusé ici : une mesure ne se fait pas sur lui
preparer_index_rangs(Base, Index) :-
    preference:controler_registre,
    preference:preparer_politique(rang_traduction_cumule, Base, Desc),
    Index = Desc.index,
    (   get_dict(perime, Index, P) -> domain_error(index_des_rangs_non_perime, P) ; true ).

% rang_du_moteur(+Appui, -Rang) : Appui = {lt, cat, w, s0, ...} du champ `ordre` ; le rang de l'index préparé, ou null
rang_du_moteur(A, R) :-
    champ(A, lt, LT0), champ(A, cat, Cat0), champ(A, w, W0), champ(A, s0, S00),
    atom_de(LT0, LT), atom_de(Cat0, Cat), atom_de(W0, W),
    noeud_de(S00, S0),
    (   preference:rang_du_sens(LT, Cat, W, S0, R0) -> R = R0 ; R = null ).

atom_de(S, A) :- ( string(S) -> atom_string(A, S) ; must_be(atom, S), A = S ).
% les nœuds de K sont des entiers (convention wn30_pos_offset) ; le rejeu les écrit en chaîne
noeud_de(S, N) :- string(S), !, ( number_string(N, S) -> true ; atom_string(N, S) ).
noeud_de(N, N).

/*  annoter_couples(+TextesPrincipaux, +Couples, +TextesSousPolitique, :RangDe, -Annotes, -Bilan)
    TextesPrincipaux, TextesSousPolitique : listes t(Langue, Fiche, Type)-Enregistrement de codage_preuves.jsonl (les mêmes textes, sinon erreur) ;
    Couples : les couples de l'exécution principale (couples.jsonl), sans a_pref_rang (sinon erreur) ;
    Annotes : les mêmes, dans le même ordre, avec `a_pref_rang` et `raison_a_pref_rang` ;
    Bilan : _{textes_non_termines_sous_la_politique: [chaines], nombre_preuves_differents: N}.  */
annoter_couples(Textes, Couples, TextesPref, RangDe, Annotes, Bilan) :-
    memes_textes(Textes, TextesPref),
    list_to_assoc(TextesPref, APref),
    findall(T-C, ( member(C, Couples), texte_du_couple(C, T) ), Ps0), keysort(Ps0, Ps), group_pairs_by_key(Ps, Gs), list_to_assoc(Gs, ACouples),
    findall(T-Etat,
            ( member(T-R, Textes), get_assoc(T, APref, Rp), etat_sous_politique(T, R, Rp, ACouples, Etat) ),
            Etats0),
    length(Textes, NT), length(Etats0, NE),
    (   NT =:= NE -> true ; domain_error(un_etat_par_texte, NT-NE) ),
    list_to_assoc(Etats0, Etats),
    maplist(annoter(Etats, RangDe), Couples, Annotes, Differences),
    findall(S, ( member(t(L, F, G)-non_termine, Etats0), format(string(S), "~w|~w|~w", [L, F, G]) ), NonTermines0),
    msort(NonTermines0, NonTermines),
    sum_list(Differences, ND),
    Bilan = _{textes_non_termines_sous_la_politique: NonTermines, nombre_preuves_differents: ND}.

memes_textes(A, B) :-
    pairs_keys(A, Ka0), pairs_keys(B, Kb0), sort(Ka0, Ka), sort(Kb0, Kb),
    length(Kb0, N0), length(Kb, N1),
    (   N0 =:= N1 -> true ; domain_error(textes_distincts_sous_la_politique, N0-N1) ),
    (   Ka == Kb -> true
    ;   ord_subtract(Ka, Kb, Manquants), ord_subtract(Kb, Ka, EnTrop),
        domain_error(memes_textes_sous_la_politique, manquants(Manquants)-en_trop(EnTrop)) ).

texte_du_couple(C, t(L, F, G)) :- atom_string(L, C.langue), F = C.fiche, atom_string(G, C.type_de_texte).

termine(R) :- \+ memberchk(R.v.statut, ["interrompu", "erreur"]).

% l'état d'un texte sous la politique : pas_conclu (non terminé par l'exécution principale : il n'a pas de couple), non_termine (terminé par
% l'exécution principale mais pas sous la politique), codes(Assoc Notation-Code) (terminé des deux côtés, invariant contrôlé)
etat_sous_politique(T, R, Rp, ACouples, Etat) :-
    ( get_assoc(T, ACouples, Cs) -> true ; Cs = [] ),
    (   \+ termine(R)
    ->  ( Cs == [] -> true ; domain_error(couple_d_un_texte_non_termine, T) ),
        Etat = pas_conclu
    ;   \+ termine(Rp)
    ->  Etat = non_termine
    ;   codes_conclus(T, Rp, Codes),
        findall(N-S, ( member(N-(S-_), Codes) ), Sous0), msort(Sous0, Sous),
        findall(N-S, ( member(C, Cs), atom_string(N, C.notation), atom_string(S, C.statut) ), Principal0), msort(Principal0, Principal),
        (   Sous == Principal -> true
        ;   subtract(Principal, Sous, Perdus), subtract(Sous, Principal, Ajoutes),
            domain_error(memes_codes_sous_la_politique, T-perdus(Perdus)-ajoutes(Ajoutes)) ),
        list_to_assoc(Codes, A), Etat = codes(A)
    ).

% les codes conclus d'un texte : les conditionnels, et les etabli du champ `autres` (comme normaliser_couples.py) ; un code en double est une erreur
codes_conclus(T, R, Codes) :-
    findall(N-("conditionnel"-C), ( member(C, R.conditionnels), atom_string(N, C.n) ), Cond),
    ( get_dict(autres, R, Autres) -> true ; Autres = [] ),
    findall(N-("etabli"-C), ( member(C, Autres), C.st == "etabli", atom_string(N, C.n) ), Etab),
    append(Cond, Etab, Tous0),
    findall(N-(S-C), ( member(N-(S0-C), Tous0), atom_string(S, S0) ), Codes),
    pairs_keys(Codes, Ns), sort(Ns, Ns1), length(Ns, L), length(Ns1, L1),
    (   L =:= L1 -> true ; domain_error(codes_distincts_sous_la_politique, T) ).

annoter(Etats, RangDe, C, C1, Difference) :-
    (   get_dict(a_pref_rang, C, _) -> permission_error(annoter, couple_deja_annote, C.notation) ; true ),
    texte_du_couple(C, T),
    get_assoc(T, Etats, Etat),
    (   Etat == non_termine
    ->  V = null, Raison = texte_non_termine_sous_la_politique, Difference = 0
    ;   Etat = codes(A),
        atom_string(N, C.notation),
        get_assoc(N, A, _-Code),
        premiere_preuve(Code, RangDe, V, Raison),
        length(Code.ps, NP),
        ( NP =:= C.nombre_preuves -> Difference = 0 ; Difference = 1 )
    ),
    C1 = C.put(_{a_pref_rang: V, raison_a_pref_rang: Raison}).
