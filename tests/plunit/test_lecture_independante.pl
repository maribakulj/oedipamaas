/*  La lecture d'un texte ne dépend pas des autres textes de son lot (docs/REPRODUCTIBILITE_LECTURE.md).

    udpipe:analyser_lot/3 lit tous les textes d'un lot en un seul appel d'UDPipe. Sans --immediate, le segmenteur d'UDPipe
    (un réseau récurrent sur les caractères) lisait l'entrée d'un seul bloc : un même texte était coupé autrement selon ce
    qui le précédait (« bras. » lu comme un seul mot). C'était la cause des 12 textes sur 600 lus autrement entre deux
    exécutions du même état du moteur (mesure du lot 1 de la campagne B, 21/12/2026).

    Le lot ci-dessous est SYNTHÉTIQUE (phrases écrites pour ce test, aucune notice de musée). Sans --immediate (constaté avec
    UDPipe 1 et le modèle french-gsd-ud-2.5-191206) : dans le lot retourné, une copie de la cible est lue « bras. » (un mot)
    au lieu de « bras » et « . » ; dans le lot, un texte du contexte est lu « tableau; » (un mot). La propriété vérifiée est
    générale : chaque texte du lot est lu comme s'il était seul, quel que soit l'ordre du lot.

    Demande OEDIPAMAAS_UDPIPE et OEDIPAMAAS_MODELES ; sinon le groupe est sauté, avec un message, sauf sous
    OEDIPAMAAS_CI_CHAINE=1 (le job de la chaîne complète), où un prérequis absent est un échec. */
:- use_module('../../oedipamaas/socle/udpipe').
:- use_module(library(plunit)).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- encoding(utf8).

cible("La Vierge assise tient l'Enfant dans ses bras.").

% le contexte (trouvé par un tirage à graine fixe de 400 copies de la cible entre des remplissages, puis réduit)
contexte([
    "(détail) Paysage avec arbres signé en bas à droite",
    cible,
    "Étude pour un tableau; Étude pour un tableau; XVIIe siècle Dessin à la plume et encre brune Paysage avec arbres Étude pour un tableau; Huile sur toile. XVIIe siècle",
    cible,
    "Huile sur toile. Étude pour un tableau; signé en bas à droite Dessin à la plume et encre brune (détail) Paysage avec arbres cadre doré Huile sur toile. Huile sur toile. Huile sur toile.",
    cible,
    "Dessin à la plume et encre brune XVIIe siècle Huile sur toile. personnages Dessin à la plume et encre brune Étude pour un tableau; Étude pour un tableau;",
    cible,
    "Dessin à la plume et encre brune Dessin à la plume et encre brune Étude pour un tableau; signé en bas à droite Huile sur toile. XVIIe siècle",
    cible,
    "signé en bas à droite Paysage avec arbres cadre doré",
    cible,
    "Dessin à la plume et encre brune signé en bas à droite signé en bas à droite (détail) Étude pour un tableau; personnages XVIIe siècle (détail) Huile sur toile.",
    cible,
    "XVIIe siècle XVIIe siècle une rivière, cadre doré",
    cible,
    "Étude pour un tableau; personnages"
]).

lot(Textes) :-
    cible(C), contexte(Cx),
    maplist({C}/[X, T]>>( X == cible -> T = C ; T = X ), Cx, T0),
    append(T0, [C], Textes).

formes(Phrases, Fs) :- findall(F, ( member(phrase(Ms), Phrases), member(mot(_, F, _, _, _, _, _, _, _), Ms) ), Fs).

udpipe_present :- getenv('OEDIPAMAAS_UDPIPE', U), U \== '', getenv('OEDIPAMAAS_MODELES', M), exists_directory(M).
condition_lecture :-
    (   udpipe_present -> true
    ;   getenv('OEDIPAMAAS_CI_CHAINE', '1') -> true
    ;   format(user_error, "test_lecture_independante : SAUTÉ (OEDIPAMAAS_UDPIPE ou OEDIPAMAAS_MODELES absent)~n", []), fail
    ).

:- begin_tests(lecture_independante, [condition(condition_lecture)]).

% la cible seule : « bras » et « . » sont deux mots
test(cible_seule) :-
    cible(C), udpipe:analyser_lot([C], fr, [Ps]), formes(Ps, Fs),
    assertion(append(_, [bras, '.'], Fs)).

% chaque copie de la cible, dans le lot et dans le lot retourné, est lue comme la cible seule (sans --immediate, une copie
% du lot retourné était lue « bras. », un seul mot)
test(copies_de_la_cible) :-
    cible(C), udpipe:analyser_lot([C], fr, [PsSeule]),
    lot(Ts), reverse(Ts, Rs),
    forall(member(Lot, [Ts, Rs]),
           ( udpipe:analyser_lot(Lot, fr, Ls),
             forall(( nth1(I, Lot, T), T == C ), ( nth1(I, Ls, Ps), formes(Ps, Fs),
                                                    assertion(\+ memberchk('bras.', Fs)), assertion(Ps == PsSeule) )) )).

% la propriété générale : chaque texte du lot est lu (formes, lemmes, catégories, traits, arbre, positions) comme seul
test(chaque_texte_lu_comme_seul) :-
    lot(Ts), udpipe:analyser_lot(Ts, fr, Ls),
    findall(I, ( nth1(I, Ts, T), nth1(I, Ls, PsLot), udpipe:analyser_lot([T], fr, [PsSeul]), PsLot \== PsSeul ), Ecarts),
    assertion(Ecarts == []).

% l'ordre du lot ne change pas la lecture d'un texte (lot retourné)
test(ordre_du_lot_indifferent) :-
    lot(Ts), reverse(Ts, Rs),
    udpipe:analyser_lot(Ts, fr, Ls), udpipe:analyser_lot(Rs, fr, Lr), reverse(Lr, Lr1),
    assertion(Ls == Lr1).

:- end_tests(lecture_independante).
