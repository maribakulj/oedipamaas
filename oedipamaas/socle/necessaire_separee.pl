/*  La compilation séparée de la condition nécessaire Q_n (docs/FONDEMENTS_SEMANTIQUES.md, § 2.8 ; docs/INTEGRATION_NOYAU.md, § 8 ;
    décision F-5 (a) du 15/12 ; spécification SPEC_F5A, palier P1 : fréquence, option, alternative, « etc. » devenu atome).

    Ce que la règle fait. Q_n est la condition nécessaire compilée d'un libellé (requetes_iconclass:necessaire/2 : les types, noms et
    genres de la suffisante). Elle exige ce que le libellé ne donne que sous un marqueur facultatif (« sometimes surrounded by
    virtues », CE22) ou comme un des termes d'une alternative (« Madonna (or Mary alone) »). La règle affaiblit Q_n : N0 (la nécessaire
    actuelle) implique toujours N (la nouvelle). Elle ne lit ni n'écrit la suffisante, le statut, le type, la famille, ni les raisons
    propres : seuls changent le 5e argument de requete_compilee/8 et des notes limite_necessaire(R) à la fin des raisons
    (analyse_corrigee:note/1 : une note ne change pas le statut). Q_n ne fonde aucune réfutation (INV-NEC) : l'affaiblir est sûr.

    Entrée de la règle : la lecture de base de la partie 1 (libelles_lus:partie/7 : Net, Marques, Phrases), la position dans Net où
    chaque parenthèse « alternative(C) » a été ôtée (calculée ici, sans changer libelles_iconclass:pretraiter/3 ni libelles_lus.pl),
    et N0 avec la PROVENANCE de chaque atome : l'ensemble des mots de la partie 1 qui l'ont produit. La variable v(e_P_T) ou v(v_P_T)
    est le mot T de la phrase P ; les mots contigus d'un terme à plusieurs mots s'y ajoutent (provenance INCERTAINE si on ne peut pas
    les compléter) ; genre(W) a pour provenance les mots de lemme W ; une autre variable (v(p), v(x), v(a1_…)) ou un atome sans mot est
    EXTERNE : l'atome est exigé et n'est jamais retiré.

    La région d'un marqueur est un ensemble de mots d'une proposition (suite de mots d'une phrase entre deux frontières : début, fin,
    mot PUNCT « ; » ou « : »). Un atome dont TOUTE la provenance est dans l'union des régions devient ⊤ (substitution : retirer un
    disjoint renforcerait le « ou ») ; le « et » ôte ses ⊤, un « ou » qui en contient un devient ⊤ ; une racine ⊤ donne Nec = aucune
    (jamais invalide). Une portée incertaine prend la région haute (toute la proposition) et une limite nommée, attachée à Q_n.
    Une limite n'est écrite que si elle a un effet : au moins un atome est passé à ⊤ dans la région qu'elle qualifie.

    Les paliers (drapeau de compilation) : le drapeau Prolog necessaire_paliers est la liste des paliers actifs ; seul p1 est écrit
    (P2 : possibilité, capacité, saillance, éléments de liste avant « etc. » : non implémenté). Au chargement,
    OEDIPAMAAS_NECESSAIRE_PALIERS vaut « p1 » (défaut) ou le vide : aucune règle (l'index « avant » du contrôle) ; toute autre valeur
    est une erreur. Le palier effectif est dans l'empreinte de code de l'index.

    Interface :
      affiner_compilation(+C0, -C)         C0, C : compilation(N, L, Type, Suff, Nec, Statut, Raisons, Famille) ; ne change que Nec et
                                           ajoute des notes limite_necessaire(R) à la fin des raisons
      affiner_ligne(+N, +L, +F0, -F, -Limites, -Info)     la même chose pour une notation : lit libelles_lus:partie/7 et les coupes
      affiner_formule(+Langue, +Ph, +Alts, +F0, -F, -Limites[, -Info])
                                           le noyau pur : Ph les phrases de la partie 1 (libelles_lus), Alts [alt(Pos, Contenu)] la
                                           position dans Net et le contenu de chaque marque alternative(C) (dans l'ordre), F0 la
                                           formule de N0 ; F la formule de N, ou l'atome aucune ; Limites triées, sans doublon ;
                                           Info = info(Causes, NbTop, NbOu) pour la mesure (affiner_formule/7)
      coupes_des_marques(+N, +L, +Net, +Marques, -Alts)   les positions de coupe des marques alternative(_)
      regions_facultatives(+Langue, +Ph, -Ids)            les mots (indices dans la première phrase de Ph) des régions de fréquence et
                                           d'option, telles que la règle les calcule, quel que soit le palier actif. Lecture seule : la
                                           coordination des classes n'y exige aucun conjoint (docs/preuves/COORDINATION_DE_CLASSE.md)
    Une anomalie (exception, N non bien formée) laisse la ligne telle quelle et s'écrit sur la sortie d'erreur : elle n'est jamais tue.
*/
:- module(necessaire_separee, [ affiner_compilation/2, affiner_formule/6, affiner_formule/7, affiner_ligne/6, coupes_des_marques/5, paliers_actifs/1,
                                regions_facultatives/3 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pcre)).
:- use_module(library(error)).
:- use_module(requetes, []).
:- use_module(empreinte_code, [paliers_de_l_environnement/1]).
:- use_module(noms_propres, []).
:- use_module(libelles_iconclass, []).
:- use_module(sujets, []).

% --- Les paliers -------------------------------------------------------------------------------------------------------------
%
% OEDIPAMAAS_NECESSAIRE_PALIERS : la valeur vide (règle désactivée : l'index « avant » du contrôle), ou « p1 » (défaut si la variable est
% absente). Toute autre valeur est une erreur explicite (empreinte_code:paliers_de_l_environnement/1), jamais une règle coupée en silence.
% Le palier effectif entre dans l'empreinte de code de l'index (compiler_tout.pl, empreinte_code.pl : un index compilé avec un autre
% palier est périmé).

:- catch(( empreinte_code:paliers_de_l_environnement(Ps), create_prolog_flag(necessaire_paliers, Ps, [type(term), keep(true)]) ),
         E, print_message(error, E)).

% le drapeau s'il existe ; sinon (valeur de l'environnement refusée au chargement) l'erreur est relevée ici, à chaque usage
paliers_actifs(Ps) :-
    (   current_prolog_flag(necessaire_paliers, Ps0) -> Ps = Ps0
    ;   empreinte_code:paliers_de_l_environnement(Ps)
    ).

% --- Le point d'entrée de la compilation --------------------------------------------------------------------------------------
%
% Le garde d'affaiblissement (SPEC_F5A § 3.5, avenant D4) : N0 => N, contrôlé à la compilation sur la forme normale disjonctive de N0,
% les atomes étant pris comme des propositions (N0 et N sont des « et » / « ou » d'atomes, sans négation : sinon la règle est refusée).
% Si le garde échoue ou est refusé : N0 est gardée, la note limite_necessaire(garde_echoue) est ajoutée, l'anomalie est signalée.

affiner_compilation(C0, C) :-
    C0 = compilation(N, L, Type, Suff, Nec0, Statut, Rs, Fam),
    (   paliers_actifs(Ps), memberchk(p1, Ps), memberchk(Type, [scene, classe, gabarit, genre]), Nec0 = requete(Id, F0)
    ->  (   bien_formee_acceptee(Nec0)
        ->  affiner_necessaire(N, L, Id, F0, Nec0, Rs, Nec, Rs1),
            C = compilation(N, L, Type, Suff, Nec, Statut, Rs1, Fam)
        ;   signaler(N, L, nec_mal_formee(Nec0)), C = C0
        )
    ;   C = C0
    ).

% bien_formee_acceptee(+Nec) : la nécessaire est bien formée pour le vérificateur de requetes.pl, ou ne l'est que par un « et » ou un « ou » à un
% seul élément (« ou([type(…)]) », 46A21 en), qui est bien formé : la forme est jugée sur sa copie sans l'élément unaire ; N0 n'est jamais réécrite
bien_formee_acceptee(Nec) :-
    (   requetes:bien_formee(Nec, []) -> true
    ;   Nec = requete(Id, F), sans_unaire(F, G), G \== F, requetes:bien_formee(requete(Id, G), [])
    ).

sans_unaire(F, F) :- var(F), !.
sans_unaire(et([F]), G) :- !, sans_unaire(F, G).
sans_unaire(ou([F]), G) :- !, sans_unaire(F, G).
sans_unaire(et(Fs), et(Gs)) :- !, maplist(sans_unaire, Fs, Gs).
sans_unaire(ou(Fs), ou(Gs)) :- !, maplist(sans_unaire, Fs, Gs).
sans_unaire(F, F).

% affiner_necessaire(+N, +L, +Id, +F0, +Nec0, +Rs, -Nec, -Rs1) : la règle, puis le garde
affiner_necessaire(N, L, Id, F0, Nec0, Rs, Nec, Rs1) :-
    (   catch(affiner_ligne(N, L, F0, F, Lims, _), E, ( signaler(N, L, exception(E)), fail )),
        F \== F0
    ->  (   F == aucune -> Nec1 = aucune ; Nec1 = requete(Id, F) ),
        (   ( F == aucune ; bien_formee_acceptee(Nec1) ), garde(F0, F)
        ->  Nec = Nec1,
            findall(limite_necessaire(R), member(R, Lims), Notes),
            append(Rs, Notes, Rs1)
        ;   signaler(N, L, garde_echoue(F0, F)),
            Nec = Nec0, append(Rs, [limite_necessaire(garde_echoue)], Rs1)
        )
    ;   Nec = Nec0, Rs1 = Rs
    ).

% garde(+F0, +F) : F0 implique F (F : formule ou l'atome aucune = ⊤). Échoue si l'une n'est pas propositionnelle (négation, atome inconnu)
% ou si la forme normale disjonctive de F0 dépasse la borne (jamais un repli : l'appelant garde N0 et le dit).
garde(F0, F) :-
    propositionnelle(F0),
    (   F == aucune -> true
    ;   propositionnelle(F),
        aggregate_all(count, limit(4097, clause_dnf(F0, _)), K), K =< 4096,
        forall(clause_dnf(F0, Cl), satisfait(F, Cl))
    ).

propositionnelle(F) :- var(F), !, fail.
propositionnelle(et(Fs)) :- !, is_list(Fs), Fs \== [], maplist(propositionnelle, Fs).
propositionnelle(ou(Fs)) :- !, is_list(Fs), Fs \== [], maplist(propositionnelle, Fs).
propositionnelle(A) :- ground(A), A =.. [Nom|As], length(As, Ar), memberchk(Nom/Ar, [type/2, nom/2, genre/1, evenement/2]).

clause_dnf(et(Fs), Cl) :- !, clauses_liste(Fs, Cl).
clause_dnf(ou(Fs), Cl) :- !, member(F, Fs), clause_dnf(F, Cl).
clause_dnf(A, [A]).
clauses_liste([], []).
clauses_liste([F|Fs], Cl) :- clause_dnf(F, C1), clauses_liste(Fs, C2), append(C1, C2, Cl).
satisfait(et(Fs), Cl) :- !, forall(member(F, Fs), satisfait(F, Cl)).
satisfait(ou(Fs), Cl) :- !, member(F, Fs), satisfait(F, Cl), !.
satisfait(A, Cl) :- member(X, Cl), X == A, !.

signaler(N, L, Ce) :- format(user_error, "necessaire_separee : anomalie ~q ~q : ~q~n", [N, L, Ce]).

% la lecture de base de la partie 1, ses marques et les positions de coupe : puis le noyau pur. Pas de partie 1, pas de changement.
affiner_ligne(N, L, F0, F, Lims, Info) :-
    libelles_lus:partie(N, L, 1, _, Net, Ms, Ph), !,
    (   memberchk(alternative(_), Ms) -> coupes_des_marques(N, L, Net, Ms, Alts) ; Alts = [] ),
    affiner_formule(L, Ph, Alts, F0, F, Lims, Info).

% --- Les positions de coupe des parenthèses -----------------------------------------------------------------------------------
%
% Copie de libelles_iconclass:parentheses/3 qui, en plus, rend pour chaque marque la position dans Net (en caractères) où la
% parenthèse a été ôtée : la longueur du texte normalisé qui précède la coupe. libelles_iconclass.pl ne change pas (l'empreinte de la
% chaîne de la base en dépend) ; la copie est contrôlée contre ce que libelles_lus.pl a enregistré : Net et marques doivent être
% les mêmes, sinon l'erreur est levée (aucun repli).

coupes_des_marques(N, L, Net, Marques, Alts) :-
    iconclass:libelle(N, L, T), sujets:parties(T, L, Ps), Ps = [_-P1|_],
    atom_string(P1, S0),
    re_replace("([A-Za-z])\\((s|us|u|es|i|a|e|is|ae|um|en|n|ux)\\)"/g, "$1", S0, S1),
    paren_coupes(S1, "", Texte, Ms, Cs),
    normalize_space(atom(NetMien), Texte),
    (   Ms == Marques, NetMien == Net -> true
    ;   throw(error(coupes_incoherentes(N, L, NetMien-Ms, Net-Marques), _))
    ),
    findall(alt(Pos, C), ( nth1(I, Marques, alternative(C0)), nth1(I, Cs, Pos), atom_string(C, C0) ), Alts).

% paren_coupes(+S, +Acc, -Texte, -Marques, -Coupes) : Acc est le texte déjà réduit qui précède S
paren_coupes(S, Acc, Texte, Ms, Cs) :-
    (   sub_string(S, B, 1, _, "("), libelles_iconclass:fermante(S, B, F)
    ->  sub_string(S, 0, B, _, Av), Lc is F - B - 1, B1 is B + 1, sub_string(S, B1, Lc, _, C0),
        F1 is F + 1, sub_string(S, F1, _, 0, Ap),
        normalize_space(string(C), C0),
        libelles_iconclass:avant(Av, MotAvant),
        libelles_iconclass:classer(C, MotAvant, M),
        (   M = definition(_) -> string_concat(Av, " ", Av1), string_concat(Av1, C, Tete) ; Tete = Av ),
        string_concat(Acc, Tete, Acc1),
        normalize_space(string(Pre), Acc1), string_length(Pre, Pos),
        string_concat(Acc1, " ", Acc2),
        paren_coupes(Ap, Acc2, Texte, Ms1, Cs1),
        Ms = [M|Ms1], Cs = [Pos|Cs1]
    ;   string_concat(Acc, S, Texte), Ms = [], Cs = []
    ).

% --- Le noyau pur ------------------------------------------------------------------------------------------------------------

affiner_formule(L, Ph, Alts, F0, F, Limites) :- affiner_formule(L, Ph, Alts, F0, F, Limites, _).

% affiner_formule/7 : en plus, Info = info(Causes, NbTop, NbOu) pour la mesure : les causes qui ont changé N (frequence(M, Regle),
% option(Quoi), alternative(parenthesee | libre, Genre), conjoints_d_un_mot, etc), le nombre d'atomes passés à ⊤ et de « ou » introduits
affiner_formule(L, Ph, Alts, F0, F, Limites, Info) :-
    must_be(oneof([en, fr]), L),
    affiner_une_fois(L, Ph, Alts, F0, F1, Lims1, Info1),
    (   F1 == F0 -> F = F0, Limites = Lims1, Info = Info1
    ;   stabiliser(L, Ph, Alts, F1, Lims1, Info1, 1, F, Limites, Info)
    ).

% La règle est idempotente PAR CONSTRUCTION : la formule obtenue est reprise jusqu'à ce qu'elle ne change plus (deux alternatives qui
% touchent le même atome : « a or b near x x or c » : la seconde retire encore un atome que la première avait recopié dans un « ou »).
% Les limites s'ajoutent, les causes aussi. Pas de point fixe en MaxPasses passes : une erreur, jamais un résultat instable.
stabiliser(L, Ph, Alts, F1, Lims1, Info1, Pass, F, Limites, Info) :-
    (   F1 == aucune -> F = aucune, Limites = Lims1, Info = Info1
    ;   Pass >= 8 -> throw(error(regle_non_stable(F1), _))
    ;   affiner_une_fois(L, Ph, Alts, F1, F2, Lims2, Info2),
        (   F2 == F1 -> F = F1, Limites = Lims1, Info = Info1
        ;   append(Lims1, Lims2, Ls0), sort(Ls0, Lims3),
            Info1 = info(C1, T1, O1), Info2 = info(C2, T2, O2),
            append(C1, C2, Cs0), sort(Cs0, C3), T3 is T1 + T2, O3 is O1 + O2,
            P1 is Pass + 1,
            stabiliser(L, Ph, Alts, F2, Lims3, info(C3, T3, O3), P1, F, Limites, Info)
        )
    ).

affiner_une_fois(L, Ph, Alts, F0, F, Limites, Info) :-
    mots_plats(Ph, Tous),
    propositions(Ph, Props),
    findall(Pos, member(alt(Pos, _), Alts), Coupes),
    findall(E, ( member(Ws, Props), effets_proposition(L, Ws, Coupes, E) ), Effs0),
    findall(E, ( member(A, Alts), effet_alternative_parenthesee(L, Tous, Props, A, E) ), Effs1),
    append(Effs0, Effs1, Effs),
    traiter(Tous, F0, Effs, F, Limites, Info).

% --- Les mots ----------------------------------------------------------------------------------------------------------------

% m(Id, Forme, Lemme, UPOS, Traits, Debut, Fin) : Id = Phrase-Rang ; Forme et Lemme en minuscules (atomes)
mots_plats(Ph, Tous) :-
    findall(M, ( nth1(P, Ph, phrase(Ms)), member(Mot, Ms), mot_interne(P, Mot, M) ), Tous).

mot_interne(P, mot(I, F0, Lm0, U, Tr, _, _, Db, Fn), m(P-I, F, Lm, U, Tr, Db, Fn)) :-
    minuscule(F0, F), minuscule(Lm0, Lm).

minuscule(X, A) :- ( atom(X) -> A0 = X ; format(atom(A0), '~w', [X]) ), downcase_atom(A0, A).

% les propositions : les mots de chaque phrase entre deux frontières (début, fin, mot PUNCT « ; » ou « : »)
propositions(Ph, Props) :-
    findall(Ws, ( nth1(P, Ph, phrase(Ms)), maplist(mot_interne(P), Ms, Tous), coupees(Tous, Pars), member(Ws, Pars), Ws \== [] ), Props).

coupees(Ms, Pars) :- coupees(Ms, [], Pars).
coupees([], Cur, [Ws]) :- reverse(Cur, Ws).
coupees([M|Ms], Cur, Pars) :-
    (   frontiere(M) -> reverse(Cur, Ws), Pars = [Ws|Pars1], coupees(Ms, [], Pars1)
    ;   coupees(Ms, [M|Cur], Pars)
    ).
frontiere(m(_, F, _, 'PUNCT', _, _, _)) :- memberchk(F, [';', ':']).

id(m(Id, _, _, _, _, _, _), Id).
forme(m(_, F, _, _, _, _, _), F).
lemme(m(_, _, Lm, _, _, _, _), Lm).
upos(m(_, _, _, U, _, _, _), U).
fin(m(_, _, _, _, _, _, Fn), Fn).

ids_de(Ws, Ids) :- maplist(id, Ws, Ids).

% le mot d'index I (à partir de 1) de la proposition, ou son absence
mot_a(Ws, I, M) :- I >= 1, nth1(I, Ws, M).

% --- Les marqueurs : la table fermée du palier P1 -----------------------------------------------------------------------------

frequence(en, [sometimes, occasionally, usually, often, generally, mostly, frequently]).
frequence(fr, [parfois, occasionnellement, généralement, habituellement, souvent, éventuellement]).

negateurs([not, 'n\'t', no, never, without, ne, pas, jamais, sans, ni, aucun]).

conj_ou(en, or).
conj_ou(fr, ou).
conj_et_ou(en, [and, '/', or]).
conj_et_ou(fr, [et, '/', ou]).
mot_et_ou(en, 'and/or').
mot_et_ou(fr, 'et/ou').
autre(en, [other, others]).
autre(fr, [autre, autres]).
avec_ou_sans(en, [with, or, without]).
avec_ou_sans(fr, [avec, ou, sans]).
ou_non(en, [or, not]).
ou_non(fr, [ou, non]).
sans_necessairement(en, [not, necessarily]).
a_volonte(en, [at, will]).

relatifs([who, which, that, qui, que, dont]).
conjonctions([and, or, et, ou]).

% les mots d'une alternance de nombre ou de déterminant (« (or more) », « (ou des) ») : ni DET, ni NUM, ni quantifieur ne sont des termes
quantifieurs([a, an, the, some, any, more, most, several, many, few, fewer, both, all, each, one, two, three, four, five, six, seven,
              eight, nine, ten, eleven, twelve, un, une, le, la, les, l, des, du, de, d, plusieurs, quelques, certains, certaines,
              plus, deux, trois, quatre, cinq, sept, huit, neuf, dix, onze, douze, tous, toutes, chaque]).

% --- Les effets d'une proposition ---------------------------------------------------------------------------------------------
%
% Un effet : reg(Ids, Limites)            les mots Ids sont facultatifs ; Limites sont attachées à cette région
%            alibre(Gauche, Droite, Genre) une alternative libre (Genre : autre(Id) | mots(IdA, IdB) | groupe(Ids)) : à évaluer
%                                          contre N0 (une classe déjà disjonctive n'est pas touchée)

effets_proposition(L, Ws, Coupes, E) :-
    length(Ws, N),
    findall(claim(Cl, E1), options(L, Ws, N, Cl, E1), Cls),
    findall(I, ( member(claim(Cl, _), Cls), member(I, Cl) ), Claimed),
    (   member(claim(_, E0), Cls), E0 \== aucun, E = E0
    ;   frequence(L, Fs), between(1, N, I), mot_a(Ws, I, M), forme(M, F), memberchk(F, Fs), \+ memberchk(I, Claimed),
        effet_frequence(Ws, N, I, F, E)
    ;   effet_conjonction(L, Ws, N, Claimed, Coupes, E)
    ).

% regions_facultatives(+L, +Ph, -Ids) : l'union des régions de fréquence (F) et d'option (O) des propositions de la première phrase ;
% Ids : les indices des mots, triés. Les alternatives (A) n'en sont pas : « or » est une disjonction, lue comme telle ailleurs.
regions_facultatives(L, Ph, Ids) :-
    must_be(oneof([en, fr]), L),
    propositions(Ph, Props),
    findall(I, ( member(Ws, Props), effets_proposition(L, Ws, [], E), region_facultative(E, Rs), member(1-I, Rs) ), Ids0),
    sort(Ids0, Ids).

region_facultative(reg(Ids, _, Cause), Ids) :- cause_facultative(Cause).
cause_facultative(frequence(_, _)).
cause_facultative(option(_)).

% --- Les options (O) : « with or without X », « or not », « not necessarily », « at will » ---

options(L, Ws, N, Cl, E) :-
    (   avec_ou_sans(L, Fs), suite(Ws, N, I, Fs), I1 is I + 1, I2 is I + 2, I3 is I + 3,
        Cl = [I, I1, I2], jusqu_a_la_virgule(Ws, N, I3, Ids), E = reg(Ids, [], option(avec_ou_sans))
    ;   ou_non(L, Fs), suite(Ws, N, I, Fs), I1 is I + 1,
        Cl = [I, I1],
        I0 is I - 1, ( mot_a(Ws, I0, M0) -> id(M0, Id0), E = reg([Id0], [], option(ou_non)) ; E = aucun )
    ;   sans_necessairement(L, Fs), suite(Ws, N, I, Fs), I1 is I + 1, I2 is I + 2,
        Cl = [I, I1],
        ( mot_a(Ws, I2, M2) -> id(M2, Id2), E = reg([Id2], [], option(pas_necessairement)) ; E = aucun )
    ;   a_volonte(L, Fs), suite(Ws, N, I, Fs), I1 is I + 1,
        Cl = [I, I1], E = aucun
    ).

% suite(+Ws, +N, ?I, +Formes) : les formes se suivent à partir de l'indice I
suite(Ws, N, I, Fs) :-
    length(Fs, K), Max is N - K + 1, between(1, Max, I),
    forall(nth0(J, Fs, F), ( I1 is I + J, mot_a(Ws, I1, M), forme(M, F) )).

jusqu_a_la_virgule(Ws, N, I, Ids) :-
    findall(Id, ( between(I, N, J), mot_a(Ws, J, M), id(M, Id),
                  \+ ( between(I, J, K), mot_a(Ws, K, Mk), forme(Mk, ',') ) ), Ids).

% --- La fréquence (F) : les régions R-a, R-b, R-e, R-d, et la négation ---

effet_frequence(Ws, N, I, F, reg(Ids, Lims, frequence(F, Regle))) :-
    portee_frequence(Ws, N, I, F, Ids0, Lims0, Regle0),
    (   negation(Ws, Ids0)
    ->  ids_de(Ws, Ids), Lims = [modalite_et_negation(F)|Lims0], Regle = negation
    ;   Ids = Ids0, Lims = Lims0, Regle = Regle0
    ).

portee_frequence(Ws, N, I, F, Ids, Lims, Regle) :-
    (   premier_non_ponctuation(Ws, I0), I0 =:= I                                  % R-a : en tête de proposition
    ->  ids_de(Ws, Ids), Lims = [], Regle = r_a
    ;   I > 1, avant_ok(Ws, I), \+ virgule_apres(Ws, N, I)                          % R-b : après « , », conjonction, relatif, auxiliaire
    ->  de_a(Ws, I, N, Ids), Lims = [], Regle = r_b
    ;   premodificateur(Ws, N, I)                                                    % R-e : « usually brown horses »
    ->  I1 is I + 1, mot_a(Ws, I1, M1), id(M1, Id1), Ids = [Id1], Lims = [], Regle = r_e
    ;   ids_de(Ws, Ids), Lims = [portee_modale_incertaine(F)], Regle = r_d                        % R-d : portée incertaine, région haute
    ).

premier_non_ponctuation(Ws, I) :-
    nth1(I, Ws, M), upos(M, U), U \== 'PUNCT', !.

avant_ok(Ws, I) :-
    I0 is I - 1, mot_a(Ws, I0, M), forme(M, F), upos(M, U),
    (   F == ','
    ;   conjonctions(Cs), memberchk(F, Cs)
    ;   relatifs(Rs), memberchk(F, Rs)
    ;   U == 'AUX'
    ), !.

virgule_apres(Ws, N, I) :- I1 is I + 1, between(I1, N, J), mot_a(Ws, J, M), forme(M, ','), !.

premodificateur(Ws, N, I) :-
    I1 is I + 1, I2 is I + 2, I1 =< N, mot_a(Ws, I1, M1), upos(M1, U1),
    (   U1 == 'ADJ'
    ;   U1 == 'VERB', M1 = m(_, _, _, _, Tr, _, _), memberchk('VerbForm'='Part', Tr)
    ),
    mot_a(Ws, I2, M2), upos(M2, 'NOUN'), !.

negation(Ws, Ids) :-
    negateurs(Ns), member(M, Ws), id(M, Id), memberchk(Id, Ids), forme(M, F), memberchk(F, Ns), !.

de_a(Ws, I, N, Ids) :-
    findall(Id, ( between(I, N, J), mot_a(Ws, J, M), id(M, Id) ), Ids).

% --- Les alternatives libres (A) : « or », « ou », « and/or », « et/ou », « soit … soit » ---

effet_conjonction(L, Ws, N, Claimed, Coupes, E) :-
    conjonction(L, Ws, N, Claimed, Coupes, Is, Ie, Soit),
    classer_conjonction(L, Ws, N, Is, Ie, Soit, Genre),
    Is1 is Is - 1, Ie1 is Ie + 1,
    findall(Id, ( between(1, Is1, J), mot_a(Ws, J, M), id(M, Id) ), Gauche),
    findall(Id, ( between(Ie1, N, J), mot_a(Ws, J, M), id(M, Id) ), Droite),
    E = alibre(Gauche, Droite, Genre).

% une conjonction : [Is, Ie] ses indices ; Soit : vrai pour le second « soit »
conjonction(L, Ws, N, Claimed, Coupes, Is, Ie, Soit) :-
    (   between(1, N, I), \+ memberchk(I, Claimed), mot_a(Ws, I, M), forme(M, F),
        (   conj_ou(L, F), \+ ( I > 1, I0 is I - 1, mot_a(Ws, I0, M0), forme(M0, '/') ), Is = I, Ie = I, Soit = non
        ;   mot_et_ou(L, F), Is = I, Ie = I, Soit = non
        ;   conj_et_ou(L, Fs), suite(Ws, N, I, Fs), Is = I, Ie is I + 2, Soit = non
        )
    ;   L == fr, findall(I, soit_marqueur(Ws, N, Coupes, I), [_|Seconds]), member(Is, Seconds), Ie = Is, Soit = oui
    ).

soit_marqueur(Ws, N, Coupes, I) :-
    between(1, N, I), mot_a(Ws, I, M), forme(M, soit),
    once(( I =:= 1
         ; I0 is I - 1, mot_a(Ws, I0, M0), ( forme(M0, ',') ; fin(M0, Fin), memberchk(Fin, Coupes) )
         ;   soit_correlatif(Ws, N, I) )).

% « soit A soit B » corrélatif sans virgule avant le « soit » (« est représentée soit par un objet, soit par un animal ») : deux « soit »
% conjonctifs (CCONJ ; le « soit » du subjonctif est AUX) dans la même proposition, ce « soit » étant l'un d'eux. Un « soit » conjonctif isolé
% reste sans effet (avenant P1, précisions finales).
soit_correlatif(Ws, N, I) :-
    mot_a(Ws, I, M), upos(M, 'CCONJ'),
    findall(J, ( between(1, N, J), J =\= I, mot_a(Ws, J, Mj), forme(Mj, soit), upos(Mj, 'CCONJ') ), [_|_]).

% Le genre d'une alternative libre, dans l'ordre (SPEC_F5A § 3.3 et avenant P1) :
%   neutre                         alternance de nombre ou de déterminant (« la, ou les, croix ») : aucun effet, le nom reste exigé
%   liste(Ids, Gauche, Droite)     « A, B or C », « A, B and/or other C », « A, B or others » : a termine une énumération ; région = la liste
%   autre(IdA, Extra)              « A or other(s) [N] » : l'atome de A passe à ⊤ (Extra : le mot « others » sans nom)
%   mots(IdA, IdB, Xs, Mode)       conjoints d'un mot de même catégorie (noms, adjectifs, verbes, adverbes, prépositions) : ou([a, b]) ;
%                                  Xs : le groupe prépositionnel qui suit b (« a or b of x » : ou([a, et([b, x])]), Mode = et), ou, si
%                                  son rattachement ne se lit pas, x passe à ⊤ (Mode = top)
%   groupe(Ids, Paire)             sinon : toute la proposition (la paire des catégories de a et de b, pour la mesure)
classer_conjonction(L, Ws, N, Is, Ie, Soit, Genre) :-
    ids_de(Ws, Tous),
    (   Soit == non, alternance_libre(Ws, Is, Ie)
    ->  Genre = neutre
    ;   Soit == non, conjoint_a(Ws, Is, Soit, Ia), liste_avant(Ws, Ia, GIds)
    ->  droite_de_liste(L, Ws, N, Ie, DIds),
        append(GIds, DIds, Ids), Genre = liste(Ids, GIds, DIds)
    ;   I1 is Ie + 1,
        autre(L, As), mot_a(Ws, I1, M1), forme(M1, F1), memberchk(F1, As),
        conjoint_a(Ws, Is, Soit, Ia), mot_a(Ws, Ia, Ma), nom(Ma), id(Ma, IdA)
    ->  I2 is I1 + 1,
        (   mot_a(Ws, I2, M2), upos(M2, U2), memberchk(U2, ['NOUN', 'PROPN', 'ADJ']) -> Extra = [] ; id(M1, Id1), Extra = [Id1] ),
        Genre = autre(IdA, Extra)
    ;   conjoints_d_un_mot(Ws, N, Is, Ie, Soit, Ia, Ib, Xs, Mode)
    ->  mot_a(Ws, Ia, Ma), mot_a(Ws, Ib, Mb), id(Ma, IdA), id(Mb, IdB), Genre = mots(IdA, IdB, Xs, Mode)
    ;   paire_de_categories(Ws, Is, Ie, Soit, Paire),
        Genre = groupe(Tous, Paire)
    ).

nom(M) :- upos(M, U), memberchk(U, ['NOUN', 'PROPN']).

% le mot avant la conjonction ; pour un second « soit », en sautant une virgule
conjoint_a(Ws, Is, Soit, Ia) :-
    I0 is Is - 1,
    (   Soit == oui, mot_a(Ws, I0, M0), forme(M0, ',') -> Ia is I0 - 1 ; Ia = I0 ).

paire_de_categories(Ws, Is, Ie, Soit, Paire) :-
    conjoint_a(Ws, Is, Soit, Ia), ( mot_a(Ws, Ia, Ma) -> upos(Ma, Ua) ; Ua = aucun ),
    J is Ie + 1, ( mot_a(Ws, J, Mj) -> ( upos(Mj, 'DET'), J1 is J + 1, mot_a(Ws, J1, Mj1) -> upos(Mj1, Ub) ; upos(Mj, Ub) ) ; Ub = aucun ),
    format(atom(Paire), "~w-~w", [Ua, Ub]).

% --- l'alternance de nombre ou de déterminant d'une alternative libre : « la, ou les, croix », « un ou des chanteurs », « two or three »
% (avis (a) : l'exception d'une alternative parenthésée s'étend à l'alternative libre) : de part et d'autre, un déterminant, un numéral ou un
% quantifieur (une virgule comprise : « la, ou les »)
alternance_libre(Ws, Is, Ie) :-
    Ia0 is Is - 1, mot_a(Ws, Ia0, M0),
    (   forme(M0, ',') -> Ia is Ia0 - 1 ; Ia = Ia0 ),
    mot_a(Ws, Ia, Ma), determinant_ou_quantifieur(Ma),
    J0 is Ie + 1, mot_a(Ws, J0, Mj0),
    (   forme(Mj0, ',') -> J is J0 + 1 ; J = J0 ),
    mot_a(Ws, J, Mj), determinant_ou_quantifieur(Mj).

determinant_ou_quantifieur(M) :-
    (   upos(M, U), memberchk(U, ['DET', 'NUM']) -> true
    ;   forme(M, F), quantifieurs(Qs), memberchk(F, Qs)
    ).

% --- les listes « A, B or C » (avenant D5) -----------------------------------------------------------------------------------------
%
% a (indice Ia) termine une énumération si le segment qui le contient (les mots qui le composent, déterminants compris) est précédé d'une
% virgule. Les éléments sont les segments chaînés par des virgules vers la gauche. Un segment est une suite de mots de la catégorie de a
% (a nominal : déterminants, adjectifs, noms, numéraux, « and/et », « of/de » ; sinon la même catégorie que a).

liste_avant(Ws, Ia, Ids) :-
    mot_a(Ws, Ia, Ma), categorie_de_segment(Ma, Cat),
    segment_gauche(Ws, Ia, Cat, S, Seg),
    S > 1, Ic is S - 1, mot_a(Ws, Ic, Mc), forme(Mc, ','),
    segments_precedents(Ws, Ic, Cat, Prec),
    (   Cat == nominal -> true ; Prec \== [] ),            % une liste d'adjectifs, de verbes : au moins deux éléments avant « or »
    append(Prec, Seg, Ids).

categorie_de_segment(M, Cat) :- ( nom(M) -> Cat = nominal ; upos(M, Cat) ).

mot_de_segment(nominal, M) :-
    (   upos(M, U), memberchk(U, ['DET', 'ADJ', 'NOUN', 'PROPN', 'NUM']) -> true
    ;   upos(M, 'CCONJ'), forme(M, F), memberchk(F, [and, et, '&']) -> true
    ;   upos(M, 'ADP'), forme(M, F), memberchk(F, [of, de, du, des, d, 'd\'']) -> true
    ).
mot_de_segment(Cat, M) :- Cat \== nominal, upos(M, Cat).

% segment_gauche(+Ws, +I, +Cat, -S, -Ids) : les mots S..I (le plus long segment qui finit en I)
segment_gauche(Ws, I, Cat, S, Ids) :-
    mot_a(Ws, I, M), mot_de_segment(Cat, M),
    debut_de_segment(Ws, I, Cat, S),
    findall(Id, ( between(S, I, J), mot_a(Ws, J, Mj), id(Mj, Id) ), Ids).

debut_de_segment(Ws, I, Cat, S) :-
    I0 is I - 1,
    (   mot_a(Ws, I0, M0), mot_de_segment(Cat, M0) -> debut_de_segment(Ws, I0, Cat, S) ; S = I ).

% segments_precedents(+Ws, +Ic, +Cat, -Ids) : la virgule est en Ic ; les segments qui la précèdent, chaînés par des virgules
segments_precedents(Ws, Ic, Cat, Ids) :-
    I1 is Ic - 1,
    (   segment_gauche(Ws, I1, Cat, S, Seg)
    ->  (   S > 1, Ic2 is S - 1, mot_a(Ws, Ic2, Mc), forme(Mc, ',')
        ->  segments_precedents(Ws, Ic2, Cat, Prec), append(Prec, Seg, Ids)
        ;   Ids = Seg
        )
    ;   Ids = []
    ).

% la droite d'une liste : le segment après la conjonction ; « other(s) N » (N nommé : un hyperonyme) n'ajoute rien ; « others » sans nom
% est lui-même à ⊤
droite_de_liste(L, Ws, N, Ie, Ids) :-
    J0 is Ie + 1,
    (   mot_a(Ws, J0, M0), upos(M0, 'DET') -> J is J0 + 1 ; J = J0 ),
    (   mot_a(Ws, J, M), autre(L, As), forme(M, F), memberchk(F, As)
    ->  J1 is J + 1,
        (   J1 =< N, mot_a(Ws, J1, M1), upos(M1, U1), memberchk(U1, ['NOUN', 'PROPN', 'ADJ']) -> Ids = [] ; id(M, Id), Ids = [Id] )
    ;   mot_a(Ws, J0, Mj0)
    ->  categorie_de_segment_droite(Ws, J0, Mj0, Cat),
        (   mot_de_segment(Cat, Mj0) -> segment_droit(Ws, J0, Cat, Ids) ; Ids = [] )
    ;   Ids = []
    ).

categorie_de_segment_droite(Ws, J0, M0, Cat) :-
    (   upos(M0, 'DET'), J1 is J0 + 1, mot_a(Ws, J1, M1) -> categorie_de_segment(M1, Cat)
    ;   categorie_de_segment(M0, Cat)
    ).

segment_droit(Ws, J, Cat, Ids) :-
    findall(Id, ( nth1(I, Ws, M), I >= J, mot_de_segment(Cat, M), tout_contigu(Ws, J, I, Cat), id(M, Id) ), Ids).

tout_contigu(Ws, J, I, Cat) :- forall(between(J, I, K), ( mot_a(Ws, K, M), mot_de_segment(Cat, M) )).

% --- les conjoints d'un mot ---------------------------------------------------------------------------------------------------
%
% « A or B » : deux mots de même catégorie. Nominaux : a est en tête de proposition ou précédé d'un déterminant, d'une préposition, de
% « either/soit » ; b (précédé d'un déterminant au plus) est en fin de proposition, ou suivi d'une ponctuation ou d'une préposition. Non
% nominaux (adjectifs, verbes, adverbes, prépositions) : a et b se touchent la conjonction, sans autre condition (le nom ou le complément
% qui suit reste exigé). Un groupe prépositionnel après b nominal est lu : voir groupe_prepositionnel/5.

conjoints_d_un_mot(Ws, N, Is, Ie, Soit, Ia, Ib, Xs, Mode) :-
    conjoint_a(Ws, Is, Soit, Ia), mot_a(Ws, Ia, Ma), upos(Ma, Ua),
    J is Ie + 1, mot_a(Ws, J, Mj),
    (   nom(Ma)
    ->  (   Ia =:= 1
        ;   Iv is Ia - 1, mot_a(Ws, Iv, Mv), upos(Mv, Uv), forme(Mv, Fv),
            ( memberchk(Uv, ['DET', 'ADP']) ; memberchk(Fv, [either, soit]) )
        ),
        (   upos(Mj, 'DET') -> Ib is J + 1 ; Ib = J ),
        mot_a(Ws, Ib, Mb), nom(Mb),
        (   Ib =:= N, Xs = [], Mode0 = et
        ;   Ia1 is Ib + 1, mot_a(Ws, Ia1, Mn),
            (   upos(Mn, 'PUNCT'), Xs = [], Mode0 = et
            ;   upos(Mn, 'ADP'), groupe_prepositionnel(Ws, N, Ia1, Xs, Mode1), rattachement(Mn, Mode1, Mode0)
            )
        ),
        amont_of(Ws, Ia, Mode0, Mode)
    ;   memberchk(Ua, ['ADJ', 'VERB', 'ADV', 'ADP']), Ib = J, upos(Mj, Ua), Xs = [], Mode = et
    ), !.

% amont_of(+Ws, +Ia, +Mode0, -Mode) : « N of a or b » (a directement précédé de « of/de » : « a jug of wine or water ») : la lecture étroite
% est gardée (N et ou([a, b]) exigés), mais l'autre lecture (« N of a », ou « b » seul) n'est pas exclue : Mode = et_amont, ou
% et_incertain_amont si le groupe qui suit b est lui-même de rattachement incertain (avenant P1, décision sur les cas « of » à décider)
amont_of(Ws, Ia, Mode0, Mode) :-
    (   Ia > 1, Iv is Ia - 1, mot_a(Ws, Iv, Mv), upos(Mv, 'ADP'), forme(Mv, Fv), memberchk(Fv, [of, de, du, des, d, 'd\'']), Mode0 \== top
    ->  (   Mode0 == et -> Mode = et_amont ; Mode0 == et_incertain -> Mode = et_incertain_amont )
    ;   Mode = Mode0
    ).

% rattachement(+Prep, +Mode0, -Mode) : un complément du nom (« of/de ») se rattache à b : sûr ; toute autre préposition (« near », « on »,
% « près de ») : le rattachement n'est pas sûr, même forme, note rattachement_incertain (Mode = et_incertain)
rattachement(Mn, et, Mode) :- !, ( forme(Mn, F), memberchk(F, [of, de, du, des, d, 'd\'']) -> Mode = et ; Mode = et_incertain ).
rattachement(_, Mode, Mode).

% groupe_prepositionnel(+Ws, +N, +IAdp, -Xs, -Mode) : le complément qui suit b (« a flask of oil ») : les mots du groupe nominal après la
% préposition ; il peut se rattacher à b seul ou aux deux conjoints, donc ou([a, et([b, x])]) (Mode = et). Sans nom à lire : x, toute la fin
% de la proposition, passe à ⊤ (Mode = top)
groupe_prepositionnel(Ws, N, IAdp, Xs, Mode) :-
    I0 is IAdp + 1,
    findall(I, ( between(I0, N, I), tout_contigu(Ws, I0, I, nominal) ), Is),
    findall(Id, ( member(I, Is), mot_a(Ws, I, M), id(M, Id) ), Ids),
    (   member(I, Is), mot_a(Ws, I, Mn), nom(Mn)
    ->  Xs = Ids, Mode = et
    ;   findall(Id, ( between(I0, N, I), mot_a(Ws, I, M), id(M, Id) ), Rest), Xs = Rest, Mode = top
    ).

% --- Les alternatives entre parenthèses : alternative(C) coupée à la position Pos de Net ---

effet_alternative_parenthesee(L, Tous, Props, alt(Pos, C), E) :-
    \+ alternance_de_nombre(L, C),
    findall(M, ( member(M, Tous), fin(M, Fn), Fn =< Pos ), Avant),
    Avant \== [],
    last(Avant, T), id(T, IdT),
    member(Ws, Props), nth1(It, Ws, T0), id(T0, IdT), !,
    (   nom(T),
        (   It =:= 1
        ;   Iv is It - 1, nth1(Iv, Ws, Mv), upos(Mv, Uv), forme(Mv, Fv), ( memberchk(Uv, ['DET', 'ADP']) ; Fv == ',' )
        )
    ->  E = reg([IdT], [], alternative(parenthesee, antecedent))
    ;   findall(Id, ( member(Mw, Ws), fin(Mw, Fw), Fw =< Pos, id(Mw, Id) ), Ids),
        E = reg(Ids, [alternative_de_portee_incertaine], alternative(parenthesee, groupe))
    ).

% le contenu après la conjonction n'a que des déterminants, des numéraux ou des quantifieurs : aucun effet sur le nom
alternance_de_nombre(_, C) :-
    atom_string(C, S0), string_lower(S0, S),
    re_matchsub("^(or|ou bien|ou|alternatively|and/or|et/ou)\\b\\s*(?<reste>.*)$", S, M, []),
    split_string(M.reste, " ,;.", " ,;.", Ps0), exclude(==(""), Ps0, Ps),
    quantifieurs(Qs),
    forall(member(P, Ps), ( atom_string(A, P), ( memberchk(A, Qs) ; number_string(_, P) ) )).

% --- La provenance des atomes ------------------------------------------------------------------------------------------------
%
% ext : externe ; ids(Ensemble) : certaine ; inc(Ensemble) : incertaine (les mots connus)

provenance(Tous, type(V, T), P) :- !, prov_variable(Tous, V, [T], P).
provenance(Tous, nom(V, Ks), P) :- !, prov_variable(Tous, V, Ks, P).
provenance(Tous, evenement(V, _), P) :- !, prov_variable(Tous, V, [], P).
provenance(Tous, genre(W), P) :- !,
    minuscule(W, Wm),
    findall(Id, ( member(M, Tous), lemme(M, Wm), id(M, Id) ), Ids0), sort(Ids0, Ids),
    ( Ids == [] -> P = ext ; P = ids(Ids) ).
provenance(_, _, ext).

prov_variable(Tous, v(Nom), Termes, P) :-
    atom(Nom), atomic_list_concat([K, PA, IA], '_', Nom), memberchk(K, [e, v]),
    atom_number(PA, Ph), atom_number(IA, Ra), Id = Ph-Ra, member(M, Tous), id(M, Id), !,
    (   Termes == [] -> P = ids([Id])
    ;   prov_terme(Tous, Id, Termes, P)
    ).
prov_variable(_, _, _, ext).

% un terme d'un seul mot : le mot de la variable ; plusieurs mots : les mots contigus qui le complètent, sinon incertaine
prov_terme(Tous, Id, Termes, P) :-
    maplist(pieces, Termes, Variantes),
    (   member(Ps, Variantes), Ps = [_, _|_], fenetre(Tous, Id, Ps, Ids) -> P = ids(Ids)
    ;   member(Ps, Variantes), length(Ps, Lg), Lg =< 1 -> P = ids([Id])
    ;   P = inc([Id])
    ).

pieces(T, Ps) :-
    minuscule(T, A), atom_string(A, S), split_string(S, " -'’", " -'’", Ps0), exclude(==(""), Ps0, Ps1),
    maplist(cle_de_piece, Ps1, Ps).

cle_de_piece(X, K) :- atom_string(X0, X), noms_propres:normaliser_nom(X0, K).

% une fenêtre de mots contigus qui contient le mot Id et dont les pièces (forme ou lemme, normalisés) sont celles du terme
fenetre(Tous, Id, Ps, Ids) :-
    nth1(K, Tous, M0), id(M0, Id),
    length(Ps, NP), Smin is max(1, K - NP - 2),
    between(Smin, K, S), drop(S, Tous, Reste),
    consommer(Ps, Reste, Utilises), Utilises = [_|_],
    length(Utilises, Lg), E is S + Lg - 1, E >= K, !,
    exclure_vides(Utilises, Ids).
drop(S, L, R) :- S1 is S - 1, length(P, S1), append(P, R, L).

exclure_vides(Ms, Ids) :-
    findall(Id, ( member(M, Ms), cles_du_mot(M, [Kf, Kl]), ( Kf \== [] ; Kl \== [] ), id(M, Id) ), Ids).

% consommer(+Pieces, +Mots, -Utilises) : les mots qui épuisent les pièces dans l'ordre
consommer([], _, []).
consommer([P|Ps], [M|Ms], [M|U]) :-
    cles_du_mot(M, [Kf, Kl]),
    (   Kf \== [], append(Kf, Reste, [P|Ps]) -> true
    ;   Kl \== [], append(Kl, Reste, [P|Ps]) -> true
    ;   Kf == [], Kl == [], Reste = [P|Ps]
    ),
    consommer(Reste, Ms, U).

cles_du_mot(m(_, F, Lm, _, _, _, _), [Kf, Kl]) :- pieces(F, Kf), pieces(Lm, Kl).

% --- Les atomes de N0 : arbre indexé, feuilles ---------------------------------------------------------------------------------

% arbre(+F, -Arbre, -Feuilles) : Arbre : et(Ts) | ou(Ts) | f(Idx) ; Feuilles : [f(Idx, Atome, Chemin)]
arbre(F, T, Fs) :- arbre(F, [], 0, _, T, Fs).
arbre(F, Ch, N0, N, T, Fs) :-
    (   F = et(Cs) -> T = et(Ts), enfants(Cs, Ch, 1, N0, N, Ts, Fs)
    ;   F = ou(Cs) -> T = ou(Ts), enfants(Cs, Ch, 1, N0, N, Ts, Fs)
    ;   N is N0 + 1, T = f(N), reverse(Ch, Chemin), Fs = [f(N, F, Chemin)]
    ).
enfants([], _, _, N, N, [], []).
enfants([C|Cs], Ch, I, N0, N, [T|Ts], Fs) :-
    arbre(C, [I|Ch], N0, N1, T, F1), I1 is I + 1, enfants(Cs, Ch, I1, N1, N, Ts, F2), append(F1, F2, Fs).

% --- Le traitement : les effets appliqués à N0 --------------------------------------------------------------------------------

traiter(Tous, F0, Effs, F, Limites, Info) :-
    (   Effs == [], \+ avec_etc(F0) -> F = F0, Limites = [], Info = info([], 0, 0)
    ;   traiter_(Tous, F0, Effs, F, Limites, Info)
    ).

avec_etc(F) :- ( F = et(Fs) ; F = ou(Fs) ), !, member(G, Fs), avec_etc(G).
avec_etc(A) :- atome_etc(A).

traiter_(Tous, F0, Effs, F, Limites, Info) :-
    arbre(F0, Arbre, Feuilles0),
    findall(feuille(I, A, Ch, P), ( member(f(I, A, Ch), Feuilles0), provenance(Tous, A, P) ), Feuilles),
    % les alternatives libres sont jugées contre N0 (une classe déjà disjonctive n'est pas touchée)
    findall(Ef, ( member(Ef0, Effs), effet_resolu(Arbre, Feuilles, Ef0, Ef), Ef \== aucun ), Efs),
    findall(Ids, member(reg(Ids, _, _), Efs), Idss), append(Idss, Ids0), sort(Ids0, U),
    % les atomes passés à ⊤ par les régions, par « etc. » ; les provenances incertaines qui touchent une région
    findall(I, ( member(feuille(I, _, _, P), Feuilles), a_retirer(P, U) ), TopR),
    findall(I, ( member(feuille(I, A, _, _), Feuilles), atome_etc(A) ), TopE),
    % « A or B » de conjoints d'un mot : un « ou » dans le « et » de l'atome de A
    findall(op(A, B, Xs), member(mots(A, B, Xs, _), Efs), Ops),
    append(TopR, TopE, Top0), sort(Top0, Top1),
    foldl(appliquer_op(Arbre, Feuilles), Ops, Top1-[], Top2-Repl),
    subtract(Top2, Top1, TopOps),
    findall(I, ( member(feuille(I, _, _, inc(S)), Feuilles), member(op(A, B, Xs), Ops), ord_inter(S, [A, B|Xs]) ), TopIncOp),
    append(Top2, TopIncOp, Top3), sort(Top3, Top),
    (   Top == [], Repl == [] -> F = F0, Limites = [], Info = info([], 0, 0)
    ;   rebuild(Arbre, Feuilles, Top, Repl, F1),
        (   F1 == top -> F = aucune ; F = F1 ),
        limites(Efs, Feuilles, TopR, TopE, TopIncOp, TopOps, Repl, F1, Limites),
        causes(Tous, Efs, Feuilles, TopR, TopE, TopOps, Repl, Causes),
        length(Top, NbTop), length(Repl, NbOu), Info = info(Causes, NbTop, NbOu)
    ).

ord_inter(S, U) :- member(X, S), memberchk(X, U), !.

a_retirer(ids(S), U) :- S \== [], subset(S, U).
a_retirer(inc(S), U) :- ord_inter(S, U).

atome_etc(type(_, T)) :- memberchk(T, ['etc.', etc]).
atome_etc(genre(T)) :- memberchk(T, ['etc.', etc]).

% une alternative libre est jugée contre N0 : si toutes les paires de feuilles des deux côtés sont séparées par un « ou » (une
% classe déjà disjonctive), elle ne change rien
effet_resolu(Arbre, Feuilles, alibre(G0, D0, Genre), Ef) :- !,
    % le jugement « déjà disjonctive » porte sur les mots de l'alternative : pour des conjoints d'un mot, ces deux mots ; pour une liste, ses
    % éléments à gauche et à droite (sinon un mot voisin, sans rapport, empêcherait de reconnaître un « ou » déjà écrit : la règle ne serait
    % pas idempotente)
    (   Genre = mots(A0, B0, Xs0, _) -> G = [A0], D = [B0|Xs0]
    ;   Genre = liste(_, G, D) -> true
    ;   G = G0, D = D0
    ),
    findall(Ch, ( member(feuille(_, _, Ch, P), Feuilles), connu(P, S), ord_inter(S, G) ), CG),
    findall(Ch, ( member(feuille(_, _, Ch, P), Feuilles), connu(P, S), ord_inter(S, D) ), CD),
    (   Genre == neutre -> Ef = aucun
    ;   CG \== [], CD \== [], \+ ( member(A, CG), member(B, CD), \+ separees(Arbre, A, B) )
    ->  Ef = aucun
    ;   Genre = autre(Id, Extra) -> Ef = reg([Id|Extra], [], alternative(libre, autre))
    ;   Genre = liste(Ids, _, _) -> Ef = reg(Ids, [alternative_de_liste], alternative(libre, liste))
    ;   Genre = mots(A, B, Xs, et) -> Ef = mots(A, B, Xs, sur)
    ;   Genre = mots(A, B, Xs, et_incertain) -> Ef = mots(A, B, Xs, incertain)
    ;   Genre = mots(A, B, Xs, et_amont) -> Ef = mots(A, B, Xs, amont)
    ;   Genre = mots(A, B, Xs, et_incertain_amont) -> Ef = mots(A, B, Xs, incertain_amont)
    ;   Genre = mots(A, B, Xs, top)
    ->  (   Ef = mots(A, B, [], sur)
        ;   Ef = reg(Xs, [alternative_de_portee_incertaine], alternative(libre, groupe_prepositionnel))
        )
    ;   Genre = groupe(Ids, Paire) -> Ef = reg(Ids, [alternative_de_portee_incertaine], alternative(libre, groupe, Paire))
    ).
effet_resolu(_, _, E, E).

connu(ids(S), S).
connu(inc(S), S).

% deux feuilles sont séparées si le plus petit nœud qui les contient est un « ou »
separees(Arbre, A, B) :-
    prefixe_commun(A, B, P), noeud_a(Arbre, P, N), N = ou(_).
prefixe_commun([X|A], [X|B], [X|P]) :- !, prefixe_commun(A, B, P).
prefixe_commun(_, _, []).
noeud_a(T, [], T) :- !.
noeud_a(T, [I|Is], N) :- ( T = et(Ts) ; T = ou(Ts) ), nth1(I, Ts, T1), noeud_a(T1, Is, N).

% « A or B [of X] » (conjoints d'un mot) : dans chaque « et » (le parent de la feuille) qui a les feuilles des deux mots, leurs atomes sont
% remplacés par ou([A, B]) ; si un groupe prépositionnel X suit B : ou([A, et([B, X])]) (il peut se rattacher à B seul ou aux deux : c'est
% toujours un affaiblissement de et(A, B, X)) ; avec le seul A, ou sans A, les atomes deviennent ⊤ ; un atome déjà ⊤ rend le « ou » ⊤
appliquer_op(Arbre, Feuilles, op(A, B, Xs), Top0-Repl0, Top-Repl) :-
    findall(Pa-feuille(I, At, Ch, P), ( member(feuille(I, At, Ch, P), Feuilles), P = ids(S), memberchk(A, S), portee(Arbre, Ch, Pa) ), FA),
    findall(Pb-feuille(I, At, Ch, P), ( member(feuille(I, At, Ch, P), Feuilles), P = ids(S), memberchk(B, S), portee(Arbre, Ch, Pb) ), FB),
    findall(Px-feuille(I, At, Ch, P), ( Xs \== [], member(feuille(I, At, Ch, P), Feuilles), P = ids(S), S \== [], subset(S, Xs),
                                       \+ member(_-feuille(I, _, _, _), FA), \+ member(_-feuille(I, _, _, _), FB), portee(Arbre, Ch, Px) ), FX),
    findall(Pa, ( member(Pa-_, FA) ; member(Pa-_, FB) ), Ps0), sort(Ps0, Ps),
    foldl(groupe_op(FA, FB, FX), Ps, Top0-Repl0, Top-Repl).

% la portée d'une feuille : son « et » parent ; une feuille directement sous un « ou » (ou la racine) est sa propre portée
portee(Arbre, Ch, Pa) :-
    (   append(Pa0, [_], Ch), noeud_a(Arbre, Pa0, et(_)) -> Pa = Pa0 ; Pa = Ch ).

groupe_op(FA, FB, FX, Pa, Top0-Repl0, Top-Repl) :-
    findall(F, member(Pa-F, FA), As), findall(F, member(Pa-F, FB), Bs), findall(F, member(Pa-F, FX), Xs),
    append(Bs, Xs, BXs),
    findall(I, ( member(feuille(I, _, _, _), As) ; member(feuille(I, _, _, _), BXs) ), Is0), sort(Is0, Is),
    (   As \== [], BXs \== [],
        \+ ( member(I, Is), ( memberchk(I, Top0) ; memberchk(I-_, Repl0) ) )
    ->  Is = [I1|Reste],
        sous_formule(As, SA), sous_formule(BXs, SD),
        Repl = [I1-ou([SA, SD])|Repl0],
        append(Top0, Reste, Top1), sort(Top1, Top)
    ;   append(Top0, Is, Top1), sort(Top1, Top), Repl = Repl0
    ).

sous_formule([feuille(_, A, _, _)], A) :- !.
sous_formule(Fs, et(As)) :- findall(A, member(feuille(_, A, _, _), Fs), As).

% la reconstruction : substitution par ⊤ puis simplification ; l'ordre des atomes restants est celui de N0
rebuild(f(I), Feuilles, Top, Repl, F) :- !,
    (   memberchk(I-R, Repl) -> F = R
    ;   memberchk(I, Top) -> F = top
    ;   memberchk(feuille(I, A, _, _), Feuilles), F = A
    ).
rebuild(et(Ts), Fs, Top, Repl, F) :- !,
    rebuild_liste(Ts, Fs, Top, Repl, Xs0), exclude(==(top), Xs0, Xs),
    (   Xs == [] -> F = top ; Xs = [X1] -> F = X1 ; F = et(Xs) ).
rebuild(ou(Ts), Fs, Top, Repl, F) :-
    rebuild_liste(Ts, Fs, Top, Repl, Xs),
    (   memberchk(top, Xs) -> F = top ; F = ou(Xs) ).

rebuild_liste([], _, _, _, []).
rebuild_liste([T|Ts], Fs, Top, Repl, [X|Xs]) :- rebuild(T, Fs, Top, Repl, X), rebuild_liste(Ts, Fs, Top, Repl, Xs).

% les limites : une limite n'est écrite que si un atome de sa région est passé à ⊤
limites(Efs, Feuilles, TopR, TopE, TopIncOp, TopOps, Repl, F1, Limites) :-
    findall(Lim, ( member(reg(Ids, Lims, _), Efs), member(Lim, Lims),
                   member(I, TopR), member(feuille(I, _, _, P), Feuilles), connu(P, S), ord_inter(S, Ids) ), L1),
    ( TopE \== [] -> L2 = [liste_ouverte(etc)] ; L2 = [] ),
    (   ( member(feuille(I, _, _, inc(_)), Feuilles), memberchk(I, TopR) ; TopIncOp \== [] )
    ->  L3 = [provenance_incertaine] ; L3 = [] ),
    ( F1 == top -> L4 = [necessaire_vide] ; L4 = [] ),
    % un groupe prépositionnel x lu dans « a or b ADP x » dont le rattachement n'est pas sûr, ou « N of a or b » : dès qu'un atome de a, de b ou de x
    % a été touché (passé en ou, ou à ⊤), même si x n'a aucun atome
    (   member(mots(A, B, Xs, M), Efs), memberchk(M, [incertain, amont, incertain_amont]),
        member(feuille(I, _, _, ids(S)), Feuilles), S \== [], append([A, B], Xs, AB), subset(S, AB),
        ( memberchk(I, TopOps) ; memberchk(I-_, Repl) )
    ->  L5 = [rattachement_incertain] ; L5 = [] ),
    append([L1, L2, L3, L4, L5], Ls), sort(Ls, Limites).

% les causes de la modification (mesure) : celles dont la région a un atome passé à ⊤, celles des « ou » introduits, « etc. » ; pour un
% groupe libre, en plus detail(Paire) : les catégories des deux conjoints (la ventilation des nécessaires vidées)
causes(Tous, Efs, Feuilles, TopR, TopE, TopOps, Repl, Causes) :-
    findall(C, ( member(reg(Ids, _, C), Efs),
                 member(I, TopR), member(feuille(I, _, _, P), Feuilles), connu(P, S), ord_inter(S, Ids) ), C1a),
    findall(C, ( member(C0, C1a), cause_visible(C0, Cs0), member(C, Cs0) ), C1),
    findall(C, ( member(mots(A, B, Xs, _), Efs),
                 member(feuille(I, _, _, ids(S)), Feuilles), ord_inter(S, [A, B|Xs]),
                 ( memberchk(I, TopOps) ; memberchk(I-_, Repl) ),
                 detail_conjoints(Tous, A, Xs, Dt), member(C, [conjoints_d_un_mot, detail(Dt)]) ), C2),
    ( TopE \== [] -> C3 = [etc] ; C3 = [] ),
    append([C1, C2, C3], Cs), sort(Cs, Causes).

cause_visible(alternative(libre, groupe, Paire), [alternative(libre, groupe), detail(Paire)]) :- !.
cause_visible(C, [C]).

detail_conjoints(Tous, A, Xs, Dt) :-
    (   Xs \== [] -> Dt = conjoints(groupe_prepositionnel)
    ;   member(M, Tous), id(M, A), nom(M) -> Dt = conjoints(nominal)
    ;   Dt = conjoints(non_nominal)
    ).
