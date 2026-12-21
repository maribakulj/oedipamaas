/*  TESTS DE SPÉCIFICATION du lot 1 de la campagne B : correction D2 (clés parasites des listes de noms d'une notation d'individu : R-C, R-K).
    D1b (un mot en minuscule n'entre pas dans un nom propre du texte ; D-b) est DIFFÉRÉE (décision de l'orchestrateur après la revue ciblée : à respécifier) :
    ses groupes de tests (d1b_*) ne sont pas dans ce fichier.

    SPÉCIFICATION (fait foi) : docs/CAMPAGNE_B_LOT1.md (v4, 20/12/2026 : § 1 à § 4 de la v1, § 5 « Amendement v2 », § 6 « Amendement v3 » et § 7 « Amendement v4 »),
    citée par « R-C » (règles 1 à 4), « R-K » (règles 5 et 6), « I-D2-1 » à « I-D2-4 » (D1b, règles 7 à 10, et ses invariants : différée, non testée ici), le tableau d'exemples du § 1 et les
    arbitrages du § 5 : A1 (retrait par source), A2 (R-K exige Kn), A3 (seuls « Nom (St) » comptent), A4 (article après le lien), A5 (R-K par langue),
    D-a (préfixe commun : NERO / NERON), D-b (particules dans un nom : « Leonardo da Vinci ») ; et ceux du § 6 : D-c (traduction protégée à rang égal),
    D-d (D-a vaut aussi pour R-K), A3 précisé (le rôle entre parenthèses est le titre de saint), D-b précisé (la grappe) et corrigé (d' et d’ hors de l'ensemble) ;
    et ceux du § 7 : D-b contiguïté (un nom est d'un seul tenant), mots de Kn séparés sur l'espace ET la ponctuation, lectures retenues (D-d à la lettre, D-c symétrique),
    A3 (« (Saint) », « San », « Santa » comptent), limite déclarée de D-c (nombres de compléments différents).
    Les tests écrits d'après la v1, la v2 et la v3 (SPEC_LOT1_v1.md, _v2.md, _v3.md) qui restent valides sont gardés ; ceux que la v2, la v3 ou la v4 contredit ou précise sont modifiés avec
    un commentaire qui cite la règle et garde l'ancien attendu en commentaire (« v1 : », « v2 : », « v3 : »).
    Les valeurs attendues viennent de ce texte et de rien d'autre : ni du code testé, ni de ses sorties. Ce que le fichier lit du code : les
    interfaces (definitions:conditions/7 pour la liste de noms d'une notation d'individu, interpretation:interpreter/5 pour les faits `nom` du
    texte, la forme des jetons mot/9 et t/10, libelles_lus:partie/7, iconclass:mot_cle/3).

    ÉTAT « AVANT ». Les invariants (I-D2-1 à I-D2-4) relient l'état d'avant à l'état d'après. L'état d'avant est celui de `main` (ec1dec2b),
    figé tel quel dans tests/plunit/references/definitions_avant_lot1.pl (le module est renommé, rien d'autre ; definitions.pl n'a pas changé sur main depuis).
    Ces copies ne s'adaptent JAMAIS d'après le moteur. Un test de précondition (groupe etat_avant) vérifie que les fixtures reproduisent bien le
    défaut dans l'état figé : sans cela, un test « après » ne prouverait rien.

    SANS DONNÉES. Aucune base n'est lue (la CI du job `tests` n'en a pas) : les libellés (libelles_lus:partie/7), les mots clés (iconclass:mot_cle/3)
    et un petit lexique (wordnet:s/6, exc/3, ...) sont écrits ici ; les jetons reprennent la forme des analyses d'UDPipe des libellés réels cités
    par le diagnostic (diagnostic_noms/DIAGNOSTIC.md, §§ 2.1, 3.2) : 11H(JOSEPH), 11H(JOACHIM), 11H(DENIS), 11H(FOURTEEN HOLY HELPERS), 11H(COSMAS & DAMIAN).
    Le contrôle exhaustif sur deux index complets est hors CI : outils/base/controle_listes_d2.pl. Le contrôle sur les extraits de la CI (base compilée par
    outils/ci/construire_base_ci.sh) est tests/plunit/test_lot1_noms_chaine_ci.pl.

    GROUPES
      etat_avant           les fixtures reproduisent le défaut dans l'état figé (listes d'avant du diagnostic).
      d2_tableau           les six lignes du tableau d'exemples (§ 1), en et fr.
      d2_rc                R-C : les dix liens, le complément retiré, le nom propre gardé, l'exception (Kn, mot de 4 lettres, 3 lettres), Kn vide, l'autre
                           langue, l'ordre (suppression pure APRÈS le filtre).
      d2_rk                R-K : deux personnes, une personne, deux mots clés d'une même personne, seuil de 4 lettres, trois mots clés, paire « A & B ».
      d2_v2_arbitrages     les cinq points ouverts de la v1, tranchés par le § 5 : A5 (R-K par langue), A2 (R-K exige Kn : I-D2-3 par construction), A1 (retrait par
                           source), A3 (seuls « Nom (St) » comptent), A4 (article après le lien).
      d2_v2_source         A1 : la clé d'un complément reste si une autre source indépendante l'apporte (variante, mot clé admis) ; elle est retirée sinon.
      d2_v2_article        A4 : « the king of the Franks » ; les six articles, les dix liens ; le mot qui précède le lien décide.
      d2_v2_prefixe        D-a : préfixe commun d'au moins 4 lettres couvrant au moins la longueur du plus court moins 2 (NERO / NERON ; MARY / MARTHA).
      d2_v2_kn_vide        A2 : sans nom de notation, R-C et R-K ne s'appliquent pas ; aucune liste ne devient vide.
      d2_invariants        I-D2-1 à I-D2-4 sur des cas tirés (graine fixée ET graine variable) : après == avant moins les clés que la spécification retire.
      d2_hors_individu     I-D2-4 : les types classe et attribut ne changent pas.
      d2_v3_dc             D-c : la traduction du complément de relation protégé est protégée à rang égal (« youth of Benedict » / « jeunesse de Benoît »), si les deux
                           libellés ont le même nombre de compléments ; sinon R-C seule ; « father of Mary » / « père de Marie » : retirés dans les deux langues.
      d2_v3_dd             D-d : un mot clé « Nom (St) » dont la clé est une forme de Kn au sens de D-a (SOPHIE pour SOPHIA) n'est jamais retiré par R-K.
      d2_v3_a3             A3 précisé : seul le titre de saint ((St), (St.), (Ste), (Sts) et variantes) compte pour R-K ; (order), (King)… non.
      d2_v4_kn             § 7 : les mots de Kn sont pris sur l'espace ET la ponctuation (BRUTUS, D.J. : BRUTUS, D, J) : « Decimus Junius Brutus » partage BRUTUS (règle 2) ; D-a, D-c et D-d lisent
                           Kn de la même façon ; négatifs : mots d'une lettre, aucun mot commun.
      d2_v4_lectures       § 7 : D-d à la lettre, D-c symétrique (les deux sens, les deux listes), A3 (« (Saint) », « San », « Santa » comptent).
      d2_v4_limite         § 7 « limite déclarée » : quand les nombres de compléments diffèrent, D-c ne protège pas (SABA pour SHEBA, ELIE, NOE, LOUIS DE GONZAGUE) : la clé est retirée (limite connue).

    GRAINES. OEDIPAMAAS_GRAINE (entier) fixe la graine du test « graine variable » (sinon l'horloge) ; elle est écrite sur la sortie d'erreur et la
    rejoue. Graine fixée : 20261220. OEDIPAMAAS_CAS_LOT1 : nombre de cas tirés par propriété (défaut : 300).

    v3 : « PRUDENCE SUR DEUX POINTS NON TRANCHÉS PAR LA v3 » : (1) D-d avec EXACTEMENT UNE autre personne en plus d'une forme de Kn ; (2) D-c et la liste de l'AUTRE langue.
    v4 (§ 7) les tranche : (1) D-d à la lettre (la forme n'est pas comptée comme une autre personne ; l'autre personne seule : R-K ne s'applique pas, la liste est celle d'avant) ;
    (2) D-c symétrique (le complément de rang i protégé d'un libellé protège celui de rang i de l'autre, dans les deux sens, et dans les listes des deux langues). Le générateur ne
    rejette plus (1) et compare maintenant les clés de (2). Reste non tranché et non comparé : la variante du libellé anglais dans la liste française (A1 muette).

    LECTURE DES RÉSULTATS. Un test qui échoue contre l'implémentation est un résultat, pas un test à ajuster (rôle : ingénieur de tests).
    (Les points laissés ouverts par la v1 sont tranchés par la v2 : voir les groupes d2_v2_*.)  */
% (déclarées AVANT le chargement des modules : morphologie.pl indexe wordnet:s/6 à son chargement)
:- dynamic iconclass:mot_cle/3, libelles_lus:partie/7.
:- dynamic wordnet:s/6, wordnet:lexfile/2, wordnet:hyp/2, wordnet:ins/2, wordnet:exc/3, wordnet:fr/3.
:- use_module('../../oedipamaas/socle/definitions', []).
:- use_module('../../oedipamaas/socle/raisonnement', []).
:- use_module('../../oedipamaas/socle/sujets', []).
:- use_module('../../oedipamaas/socle/morphologie', []).
:- use_module('references/definitions_avant_lot1', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- encoding(utf8).


% ================================================================================================================================
% Le petit lexique (le même pour les deux moteurs, d'avant et d'après) et la morphologie qui en est tirée
% ================================================================================================================================

lexique([ s(1, 1, father, n, 1, 5), lexfile(1, 'noun.person'), s(2, 1, bishop, n, 1, 5), lexfile(2, 'noun.person'),
          s(3, 1, king, n, 1, 5), lexfile(3, 'noun.person'), s(4, 1, friend, n, 1, 5), lexfile(4, 'noun.person'),
          s(5, 1, pupil, n, 1, 5), lexfile(5, 'noun.person'), s(6, 1, mother, n, 1, 5), lexfile(6, 'noun.person'),
          s(7, 1, husband, n, 1, 5), lexfile(7, 'noun.person'), s(8, 1, brother, n, 1, 5), lexfile(8, 'noun.person'),
          s(9, 1, disciple, n, 1, 5), lexfile(9, 'noun.person'), s(10, 1, apostle, n, 1, 5), lexfile(10, 'noun.person'),
          s(11, 1, angel, n, 1, 5), lexfile(11, 'noun.person'), s(12, 1, bishop, n, 1, 5), s(13, 1, body, n, 1, 5),
          lexfile(13, 'noun.body'), s(14, 1, lion, n, 1, 5), lexfile(14, 'noun.animal'), s(15, 1, dragon, n, 1, 5),
          lexfile(15, 'noun.animal'), s(16, 1, saint, n, 1, 5), lexfile(16, 'noun.person'), s(17, 1, friar, n, 1, 5),
          lexfile(17, 'noun.person'), s(18, 1, abbess, n, 1, 5), lexfile(18, 'noun.person'), s(19, 1, god, n, 1, 5),
          lexfile(19, 'noun.person'), s(20, 1, desert, n, 1, 5), lexfile(20, 'noun.location'),
          s(21, 1, take, v, 1, 5), s(22, 1, preach, v, 1, 5), fr(21, 0, 8), fr(22, 0, 2),
          exc(v, takes, take) ]).

installer_lexique :-
    forall(member(F, [s/6, lexfile/2, hyp/2, ins/2, exc/3, fr/3]), ( F = N/A, functor(H, N, A), retractall(wordnet:H) )),
    lexique(Fs), forall(member(F, Fs), assertz(wordnet:F)),
    morphologie:indexer.

% ================================================================================================================================
% Les jetons d'un libellé (mot/9), écrits à la main sous la forme des analyses d'UDPipe : mot(I, Forme, Lemme, Cat, Traits, Tete, Rel, Debut, Fin)
% (ni les têtes ni les relations ne servent à la liste de noms : elles sont fictives ; la catégorie sert à `compatible`, la forme à `propre/1`)
% ================================================================================================================================

initiale_majuscule(W) :- sub_atom(W, 0, 1, _, C), char_type(C, upper(_)).
categorie(W, C) :-
    (   memberchk(W, [',', ';', ':', '.', '-']) -> C = 'PUNCT'
    ;   memberchk(W, [the, a, an, le, la, les, un, une, 'l\'', 'l’']) -> C = 'DET'
    ;   memberchk(W, [of, de, du, des, 'd\'', 'd’', von, van, da, di, with, avec, in, dans]) -> C = 'ADP'
    ;   memberchk(W, [and, et, or, ou]) -> C = 'CCONJ'
    ;   initiale_majuscule(W) -> C = 'PROPN'
    ;   C = 'NOUN'
    ).
phrase_de(Texte, [phrase(Ms)]) :-
    atomic_list_concat(Ws, ' ', Texte),
    findall(M, ( nth1(I, Ws, W), categorie(W, C), ( C == 'PROPN' -> L = W ; downcase_atom(W, L) ),
                 D is I * 10, Fi is D + 5, M = mot(I, W, L, C, [], 0, dep, D, Fi) ), Ms).

% l'état : le libellé et les marques des deux langues, les mots clés ; tout ce qui précède est effacé
%   etat(N, [lab(en, Texte, Marques), lab(fr, Texte, Marques)], [kw(en, Mot), ...])
etat(N, Labs, Kws) :-
    installer_lexique, abolish_all_tables,
    retractall(libelles_lus:partie(_, _, _, _, _, _, _)), retractall(iconclass:mot_cle(_, _, _)),
    forall(member(lab(L, T, Ms), Labs), ( phrase_de(T, Ph), assertz(libelles_lus:partie(N, L, 1, propre, T, Ms, Ph)) )),
    forall(member(kw(L, K), Kws), assertz(iconclass:mot_cle(N, L, K))).

% la liste de noms de (N, L) par le module Mod (definitions : l'état testé ; definitions_avant_lot1 : l'état figé)
liste(Mod, N, L, Ks) :-
    nb_setval(definitions_langue, L),
    libelles_lus:partie(N, L, 1, _, Net, Ms, Ph),
    (   Mod:conditions(individu, N, L, Net, Ph, Ms, Cs), memberchk(nom(r, Ks0), Cs) -> Ks = Ks0 ; Ks = '$sans_liste' ).
apres(N, L, Ks) :- liste(definitions, N, L, Ks).
avant(N, L, Ks) :- liste(definitions_avant_lot1, N, L, Ks).

% Ks (liste, ordre sans importance) et Attendu ont les mêmes éléments
meme_ensemble(Ks, Attendu) :- is_list(Ks), sort(Ks, S1), sort(Attendu, S2), S1 == S2.

% une liste d'attendus (en puis fr) contre l'état testé, avec un message utile
verifie_listes(N, Es, Ef) :-
    forall(member(L-E, [en-Es, fr-Ef]),
           (   apres(N, L, Ks),
               (   meme_ensemble(Ks, E) -> true
               ;   format(user_error, "~w ~w : obtenu ~q, attendu ~q~n", [N, L, Ks, E]), fail ) )).

% ================================================================================================================================
% Les fixtures du tableau du § 1 (jetons des analyses réelles, textes réduits à leur premier segment utile et à ce qui le suit)
% ================================================================================================================================

fix_joseph(N, Labs, Kws) :-
    N = '11H(JOSEPH)',
    Labs = [ lab(en, 'the foster - father of Christ , Joseph of Nazareth , husband of Mary ;', []),
             lab(fr, 'Joseph de Nazareth , époux de Marie et père adoptif de Jésus ;', []) ],
    Kws = [ kw(en, 'Joseph (St.)'), kw(en, carpenter), kw(en, lily), kw(en, 'rod (flowering)'), kw(en, tool),
            kw(fr, 'Joseph (St)'), kw(fr, 'bâton fleuri'), kw(fr, charpentier), kw(fr, lis), kw(fr, outil) ].
fix_joachim(N, Labs, Kws) :-
    N = '11H(JOACHIM)',
    Labs = [ lab(en, 'the father of Mary , Joachim ;', []), lab(fr, 'Joachim , père de Marie ;', []) ],
    Kws = [ kw(en, 'Joachim (St.)'), kw(en, book), kw(en, dove), kw(fr, 'Joachim (St)'), kw(fr, agneau), kw(fr, colombe) ].
fix_denis(N, Labs, Kws) :-
    N = '11H(DENIS)',
    Labs = [ lab(en, 'the bishop of Paris , Denis ;', [variante("Dionysius")]), lab(fr, 'Denis , évêque de Paris ;', []) ],
    Kws = [ kw(en, 'Denis (St.)'), kw(en, bishop), kw(en, chain), kw(fr, 'Denis (St)'), kw(fr, chaîne), kw(fr, 'évêque') ].
fix_quatorze(N, Labs, Kws) :-
    N = '11H(FOURTEEN HOLY HELPERS)',
    Labs = [ lab(en, 'group of fourteen auxiliary saints together : Achatius , Barbara , Blaise , Catherine , Christopher , Cyriacus , Denis',
                 [facultatif("'Vierzehnheiligen'")]),
             lab(fr, 'groupe des quatorze saints auxiliaires : Acace , Barbe , Blaise , Catherine , Christophe , Cyriaque , Denis',
                 [facultatif("'Vierzehnheiligen'")]) ],
    Kws = [ kw(en, 'Achatius (St.)'), kw(en, 'Barbara (St.)'), kw(en, 'Blaise (St.)'), kw(en, 'Catherine of Alexandria (St.)'),
            kw(en, 'Christopher (St.)'), kw(en, 'Cyriacus of Rome (St.)'), kw(en, 'Denis (St.)'), kw(en, 'George (St.)'), kw(en, 'Giles (St.)'),
            kw(en, 'Margaret (St.)'), kw(en, 'Vitus (St.)'),
            kw(fr, 'Acace (St)'), kw(fr, 'Barbe (Ste)'), kw(fr, 'Blaise (St)'), kw(fr, 'Catherine d\'Alexandrie (Ste)'), kw(fr, 'Christophe (St)'),
            kw(fr, 'Cyriaque de Rome (St)'), kw(fr, 'Denis (St)'), kw(fr, 'Georges (St)'), kw(fr, 'Gilles (St)'), kw(fr, 'Gui (St)'),
            kw(fr, 'Marguerite (Ste)'), kw(fr, 'Saints Auxiliaires'), kw(fr, aide), kw(fr, quatorze) ].
fix_paire(N, Labs, Kws) :-
    N = '11H(COSMAS & DAMIAN)',
    Labs = [ lab(en, 'the twin - brothers Cosmas and Damian , martyrs and physicians ;', []),
             lab(fr, 'les jumeaux Côme et Damien , martyrs et médecins ;', []) ],
    Kws = [ kw(en, 'Cosmas (St.)'), kw(en, 'Damian (St.)'), kw(en, twin), kw(en, martyr),
            kw(fr, 'Côme (St)'), kw(fr, 'Damien (St)'), kw(fr, jumeau), kw(fr, martyr) ].

% ================================================================================================================================
:- begin_tests(etat_avant).
% (précondition) l'état figé reproduit les listes d'avant du diagnostic (DIAGNOSTIC.md § 3.2 et 3.5) : sans cela, les tests « après » ne prouveraient rien
test(joseph_avant) :- fix_joseph(N, Ls, Ks), etat(N, Ls, Ks),
    avant(N, en, A), avant(N, fr, B), assertion(meme_ensemble(A, ['CHRIST', 'JOSEPH', 'JOSEPH DE NAZARETH'])),
    assertion(meme_ensemble(B, ['CHRIST', 'JOSEPH', 'JOSEPH DE NAZARETH'])).
test(joachim_avant) :- fix_joachim(N, Ls, Ks), etat(N, Ls, Ks),
    avant(N, en, A), avant(N, fr, B), assertion(meme_ensemble(A, ['JOACHIM', 'MARY'])), assertion(meme_ensemble(B, ['JOACHIM', 'MARY'])).
test(denis_avant) :- fix_denis(N, Ls, Ks), etat(N, Ls, Ks),
    avant(N, en, A), avant(N, fr, B), assertion(meme_ensemble(A, ['DENIS', 'DIONYSIUS', 'PARIS'])), assertion(meme_ensemble(B, ['DENIS'])).
test(quatorze_avant) :- fix_quatorze(N, Ls, Ks), etat(N, Ls, Ks),
    avant(N, en, A), avant(N, fr, B),
    assertion(memberchk('FOURTEEN HOLY HELPERS', A)), assertion(memberchk('BARBARA', A)), assertion(memberchk('BARBE', B)),
    assertion(memberchk('CATHERINE OF ALEXANDRIA', A)), assertion(memberchk('GEORGES', B)).
test(paire_avant) :- fix_paire(N, Ls, Ks), etat(N, Ls, Ks),
    avant(N, en, A), avant(N, fr, B),
    assertion(meme_ensemble(A, ['COME', 'COSMAS', 'COSMAS & DAMIAN', 'DAMIAN', 'DAMIEN'])),
    assertion(meme_ensemble(B, ['COME', 'COSMAS', 'COSMAS & DAMIAN', 'DAMIAN', 'DAMIEN'])).
:- end_tests(etat_avant).

% ================================================================================================================================
:- begin_tests(d2_tableau).
% § 1, « Exemples attendus » (la spécification donne les listes ; l'ordre n'est pas significatif)
test(joseph_en_fr) :- fix_joseph(N, Ls, Ks), etat(N, Ls, Ks), verifie_listes(N, ['JOSEPH', 'JOSEPH DE NAZARETH'], ['JOSEPH', 'JOSEPH DE NAZARETH']).
test(joseph_christ_retire) :- fix_joseph(N, Ls, Ks), etat(N, Ls, Ks),
    apres(N, en, A), apres(N, fr, B), assertion(\+ memberchk('CHRIST', A)), assertion(\+ memberchk('CHRIST', B)).
test(joachim_en_fr) :- fix_joachim(N, Ls, Ks), etat(N, Ls, Ks), verifie_listes(N, ['JOACHIM'], ['JOACHIM']).
test(denis_en_fr) :- fix_denis(N, Ls, Ks), etat(N, Ls, Ks), verifie_listes(N, ['DENIS', 'DIONYSIUS'], ['DENIS']).
test(quatorze_en_fr) :- fix_quatorze(N, Ls, Ks), etat(N, Ls, Ks), verifie_listes(N, ['FOURTEEN HOLY HELPERS'], ['FOURTEEN HOLY HELPERS']).
test(paire_inchangee) :- fix_paire(N, Ls, Ks), etat(N, Ls, Ks),
    forall(member(L, [en, fr]), ( apres(N, L, A), avant(N, L, B), assertion(meme_ensemble(A, B)) )).
:- end_tests(d2_tableau).

% ================================================================================================================================
% R-C
% ================================================================================================================================

% une notation de nom Kn (11H(<Nom>)) dont le premier segment du libellé anglais est Seg et celui du libellé français SegFr (sans autre source de nom)
etat_rc(Nom, SegEn, SegFr) :-
    atomic_list_concat(['11H(', Nom, ')'], N),
    etat(N, [lab(en, SegEn, []), lab(fr, SegFr, [])], []).
nom_not(Nom, N) :- atomic_list_concat(['11H(', Nom, ')'], N).

:- begin_tests(d2_rc).

% (règle 1, 2) chacun des dix liens : « the <relation> <lien> <Nom> » : le nom est retiré, la clé de la notation reste
rc_lien(Lien) :-
    atomic_list_concat([the, friend, Lien, 'Mary'], ' ', Seg),
    nom_not('JOACHIM', N), etat_rc('JOACHIM', Seg, 'Joachim'),
    avant(N, en, Av), assertion(memberchk('MARY', Av)),                                 % précondition : sans R-C, MARY est dans la liste
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM'])).
test(lien_of) :- rc_lien(of).
test(lien_de) :- rc_lien(de).
test(lien_du) :- rc_lien(du).
test(lien_des) :- rc_lien(des).
test(lien_d_apostrophe_droite) :- rc_lien('d\'').
test(lien_d_apostrophe_typographique) :- rc_lien('d’').
test(lien_von) :- rc_lien(von).
test(lien_van) :- rc_lien(van).
test(lien_da) :- rc_lien(da).
test(lien_di) :- rc_lien(di).

% (règle 1) le complément « Paris » d'« the bishop of Paris »
test(complement_d_un_eveque) :- etat_rc('JOACHIM', 'the bishop of Paris', 'Joachim'), nom_not('JOACHIM', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM'])).

% (règle 1) pas de lien, pas de complément : « the friend Mary » (apposition) : le nom est gardé comme avant (seul nom du segment)
test(sans_lien_garde) :- etat_rc('JOACHIM', 'the friend Mary', 'Joachim'), nom_not('JOACHIM', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM', 'MARY'])).
% un autre mot qu'un lien devant le nom (« with ») : pas un complément de relation
test(autre_mot_que_lien_garde) :- etat_rc('JOACHIM', 'the friend with Mary', 'Joachim'), nom_not('JOACHIM', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM', 'MARY'])).
% un nom en tête de segment n'a pas de mot précédent : gardé
test(tete_de_segment_garde) :- etat_rc('JOACHIM', 'Mary and the father', 'Joachim'), nom_not('JOACHIM', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM', 'MARY'])).

% (règle 1) « le mot qui précède ce lien n'est pas un nom propre au sens de propre/1 » : « Saint » (initiale capitale, donc propre/1, bien qu'il ne soit pas
% un nom de la personne) précède « van » : « Gogh » n'est pas un complément de relation, il reste le seul nom du segment
test(mot_propre_avant_le_lien_garde) :- etat_rc('JOACHIM', 'Saint van Gogh', 'Joachim'), nom_not('JOACHIM', N),
    avant(N, en, Av), assertion(memberchk('GOGH', Av)),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['GOGH', 'JOACHIM'])).
test(mot_propre_avant_le_lien_garde_autre_langue) :- etat_rc('JOACHIM', 'Joachim', 'Saint da Vinci'), nom_not('JOACHIM', N),
    avant(N, en, Av), assertion(memberchk('VINCI', Av)),
    apres(N, en, Ap), assertion(memberchk('VINCI', Ap)).

% (règle 1) un nom propre après un autre nom propre (« Catherine of Siena ») : un seul nom, gardé ; la jointure « of » n'en fait pas un complément
test(nom_propre_apres_nom_propre_garde) :- etat_rc('JOACHIM', 'Catherine of Siena', 'Joachim'), nom_not('JOACHIM', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['CATHERINE OF SIENA', 'JOACHIM'])).
test(nom_propre_apres_nom_propre_garde_fr) :- etat_rc('JOACHIM', 'Joachim', 'Catherine de Sienne'), nom_not('JOACHIM', N),
    apres(N, fr, Ap), assertion(meme_ensemble(Ap, ['JOACHIM', 'CATHERINE DE SIENNE'])).
% … mais « the mother of Catherine of Siena » : le nom propre entier (avec sa suite) est le complément
test(complement_avec_sa_suite_retire) :- etat_rc('JOACHIM', 'the mother of Catherine of Siena', 'Joachim'), nom_not('JOACHIM', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM'])).
% … et le complément à deux mots (« Mary Magdalene ») : sa clé entière est retirée
test(complement_a_deux_mots_retire) :- etat_rc('JOACHIM', 'the friend of Mary Magdalene', 'Joachim'), nom_not('JOACHIM', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM'])).
% (règle 1) seul le premier segment compte : après la virgule, un complément reste ce que le segment dit (hors du premier segment : jamais lu)
test(hors_premier_segment_inchange) :- etat_rc('JOACHIM', 'Joachim , the friend of Mary', 'Joachim'), nom_not('JOACHIM', N),
    apres(N, en, Ap), avant(N, en, Av), assertion(meme_ensemble(Ap, Av)).

% (règle 2) exception : K partage avec Kn un mot d'au moins 4 lettres : gardé (« Peter » pour PETER OF ALCANTARA)
test(exception_mot_de_4_lettres_ou_plus) :- etat_rc('PETER OF ALCANTARA', 'the disciple of Peter', 'Pierre d\' Alcantara'), nom_not('PETER OF ALCANTARA', N),
    avant(N, en, Av), assertion(memberchk('PETER', Av)),
    apres(N, en, Ap), assertion(memberchk('PETER', Ap)).
test(exception_exactement_4_lettres) :- etat_rc('MARY', 'the mother of Mary Magdalene', 'Marie'), nom_not('MARY', N),
    apres(N, en, Ap), assertion(memberchk('MARY MAGDALENE', Ap)).
% (règle 2) un mot partagé de 3 lettres ne fait pas exception : « Ann Marie » est retiré de la liste de la notation ANN
test(trois_lettres_ne_font_pas_exception) :- etat_rc('ANN', 'the mother of Ann Marie', 'Ann'), nom_not('ANN', N),
    avant(N, en, Av), assertion(memberchk('ANN MARIE', Av)),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['ANN'])).
% (règle 2) K est le nom de la notation lui-même : il reste (I-D2-2)
test(la_cle_de_la_notation_reste) :- etat_rc('JOACHIM', 'the husband of Joachim', 'Joachim'), nom_not('JOACHIM', N),
    apres(N, en, Ap), assertion(memberchk('JOACHIM', Ap)).
% … y compris quand la notation est celle d'un nom de 3 lettres (la règle des 4 lettres ne le retient pas : l'égalité à Kn suffit)
test(la_cle_de_la_notation_reste_trois_lettres) :- etat_rc('IVO', 'the husband of Ivo', 'Ivo'), nom_not('IVO', N),
    apres(N, en, Ap), assertion(memberchk('IVO', Ap)).

% (règle 3) R-C s'applique APRÈS le filtre noms_de_la_personne/3 : suppression pure. « the Dominican father of Mary » a deux noms (Dominican, Mary),
% aucun ne se rapporte à JOACHIM : le filtre les écarte tous les deux. Retirer MARY d'abord laisserait « Dominican » seul, et la règle du nom
% unique le garderait : une clé qui n'y était pas.
test(ordre_suppression_pure_segment_propre) :- etat_rc('JOACHIM', 'the Dominican father of Mary', 'Joachim'), nom_not('JOACHIM', N),
    avant(N, en, Av), assertion(\+ memberchk('DOMINICAN', Av)),                                 % précondition : DOMINICAN n'y était pas
    apres(N, en, Ap), assertion(\+ memberchk('DOMINICAN', Ap)), assertion(meme_ensemble(Ap, ['JOACHIM'])).
% … de même pour le libellé de l'autre langue (la liste « en » lit le libellé « fr »)
test(ordre_suppression_pure_autre_langue) :- etat_rc('JOACHIM', 'Joachim', 'le Carmélite père de Marie'), nom_not('JOACHIM', N),
    avant(N, en, Av), assertion(\+ memberchk('CARMELITE', Av)),
    apres(N, en, Ap), assertion(\+ memberchk('CARMELITE', Ap)), assertion(meme_ensemble(Ap, ['JOACHIM'])).
% le même ordre, avec une variante : « the bishop of Paris, Denis (Dionysius) » : la variante vient avec le libellé de l'autre langue, filtrée avec lui
test(ordre_suppression_pure_variante_autre_langue) :- fix_denis(N, Ls, Ks), etat(N, Ls, Ks),
    avant(N, fr, Av), assertion(\+ memberchk('DIONYSIUS', Av)),
    apres(N, fr, Ap), assertion(\+ memberchk('DIONYSIUS', Ap)).

% (règle 1) application au libellé de l'autre langue : le complément du libellé français est retiré de la liste anglaise, et inversement
test(autre_langue_fr_vers_en) :- etat_rc('JOACHIM', 'Joachim', 'le père de Marie'), nom_not('JOACHIM', N),
    avant(N, en, Av), assertion(memberchk('MARIE', Av)),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM'])).
test(autre_langue_en_vers_fr) :- etat_rc('JOACHIM', 'the father of Mary', 'Joachim'), nom_not('JOACHIM', N),
    avant(N, fr, Av), assertion(memberchk('MARY', Av)),
    apres(N, fr, Ap), assertion(meme_ensemble(Ap, ['JOACHIM'])).
test(autre_langue_lien_d_apostrophe) :- etat_rc('JOACHIM', 'Joachim', 'le père d\' Anne'), nom_not('JOACHIM', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM'])).
test(autre_langue_complement_a_deux_mots) :- etat_rc('MARY', 'Mary', 'la mère de Marie Madeleine'), nom_not('MARY', N),      % MARIE MADELEINE ne partage rien avec MARY : retiré
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['MARY'])).
test(autre_langue_garde_le_nom_propre_apres_nom_propre) :- etat_rc('JOACHIM', 'Joachim', 'Catherine de Sienne'), nom_not('JOACHIM', N),
    apres(N, en, Ap), assertion(memberchk('CATHERINE DE SIENNE', Ap)).

% (règle 4) R-C ne s'applique qu'aux notations qui ont un nom entre parenthèses : sans nom (Kn vide), la liste est celle d'avant
test(kn_vide_inchange) :-
    N = '46C13', etat(N, [lab(en, 'the father of Mary', []), lab(fr, 'le père de Marie', [])], []),
    forall(member(L, [en, fr]), ( apres(N, L, Ap), avant(N, L, Av), assertion(meme_ensemble(Ap, Av)) )),
    apres(N, en, Ae), assertion(memberchk('MARY', Ae)).
test(kn_vide_recit_inchange) :-          % « (story of) Hercules » : le nom du récit vient du premier segment, sans complément
    N = '95B1', etat(N, [lab(en, 'story of Hercules', []), lab(fr, 'histoire d\' Hercule', [])], []),
    forall(member(L, [en, fr]), ( apres(N, L, Ap), avant(N, L, Av), assertion(meme_ensemble(Ap, Av)) )).

:- end_tests(d2_rc).

% ================================================================================================================================
% R-K
% ================================================================================================================================

% (hors unité : partagé avec d2_v2_*)
etat_kw(Nom, KwsEn, KwsFr) :-
    nom_not(Nom, N),
    findall(kw(en, K), member(K, KwsEn), A), findall(kw(fr, K), member(K, KwsFr), B), append(A, B, Kws),
    etat(N, [lab(en, 'group of saints', []), lab(fr, 'groupe de saints', [])], Kws).

:- begin_tests(d2_rk).

% (règle 5) deux personnes distinctes dans une langue : aucun des deux mots clés n'est ajouté ; la liste est celle du nom de la notation
test(deux_personnes_aucune_ajoutee) :-
    etat_kw('THREE KINGS', ['Caspar (St.)', 'Melchior (St.)'], ['Gaspard (St)', 'Melchior (St)']), nom_not('THREE KINGS', N),
    avant(N, en, Av), assertion(memberchk('CASPAR', Av)),
    verifie_listes(N, ['THREE KINGS'], ['THREE KINGS']).
test(trois_personnes_aucune_ajoutee) :-
    etat_kw('THREE KINGS', ['Caspar (St.)', 'Melchior (St.)', 'Balthasar (St.)'], ['Gaspard (St)', 'Melchior (St)', 'Balthazar (St)']), nom_not('THREE KINGS', N),
    verifie_listes(N, ['THREE KINGS'], ['THREE KINGS']).
% (règle 5) une seule personne : le mot clé est ajouté comme avant
test(une_personne_comme_avant) :-
    etat_kw('PETER', ['Peter (St.)', book], ['Pierre (St)', livre]), nom_not('PETER', N),
    verifie_listes(N, ['PETER', 'PIERRE'], ['PETER', 'PIERRE']).
test(une_personne_ajoutee_hors_nom_de_notation) :-       % le mot clé qui n'est pas le nom de la notation est bien ajouté quand il n'y a qu'une personne
    etat_kw('JACOB', ['Israel (St.)', key], ['Israël (St)', clé]), nom_not('JACOB', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JACOB', 'ISRAEL'])).
% (règle 5) deux mots clés d'une même personne (un mot de 4 lettres en commun) : une seule personne : tous deux ajoutés comme avant
test(meme_personne_deux_mots_cles) :-
    etat_kw('CATHERINE', ['Catherine of Alexandria (St.)', 'Catherine of Siena (St.)'], []), nom_not('CATHERINE', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['CATHERINE', 'CATHERINE OF ALEXANDRIA', 'CATHERINE OF SIENA'])).
% (règle 5) seuil de 4 lettres : exactement 4 lettres partagées (JEAN) : une personne ; 3 lettres partagées (IVO) : deux personnes
test(seuil_quatre_lettres_une_personne) :-
    etat_kw('JOHNS', ['Jean Marc (St.)', 'Jean Luc (St.)'], []), nom_not('JOHNS', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOHNS', 'JEAN MARC', 'JEAN LUC'])).
test(seuil_trois_lettres_deux_personnes) :-
    etat_kw('IVOS', ['Ivo Mark (St.)', 'Ivo Luke (St.)'], []), nom_not('IVOS', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['IVOS'])).
% (règle 5) « au moins deux personnes distinctes » : trois mots clés dont deux d'une même personne, un troisième distinct : aucun n'est ajouté
test(trois_mots_cles_dont_deux_meme_personne) :-
    etat_kw('GROUP', ['Catherine of Alexandria (St.)', 'Catherine of Siena (St.)', 'Barbara (St.)'], []), nom_not('GROUP', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['GROUP'])).
% les mots clés sans « (St) » ne sont pas des noms et ne comptent pas comme des personnes (ils ne sont pas ajoutés avant non plus)
test(mot_cle_commun_ne_compte_pas) :-
    etat_kw('PETER', ['Peter (St.)', lion, book], []), nom_not('PETER', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['PETER'])).
% (règle 5) le titre « (Ste) » compte comme « (St) »
test(ste_compte_comme_st) :-
    etat_kw('GROUP', ['Barbe (Ste)', 'Blaise (St)'], []), nom_not('GROUP', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['GROUP'])).
% (règle 5) le nom de la notation partage un mot avec un mot clé : v2 : « sans effet sur R-K » (deux personnes distinctes : aucun ajouté ; Kn reste), attendu ['PETER'].
% v2 : ['PETER'] ; v3 (D-d, lu à la lettre : « n'est pas compté comme une autre personne ») : « Peter (St.) » est une forme de Kn (même clé) : il n'est pas compté ; « Paul (St.) » est alors la seule autre
% personne, R-K ne s'applique pas et PAUL est ajouté comme avant : ['PAUL', 'PETER']. LECTURE NON TRANCHÉE (voir l'en-tête) : si la forme de Kn compte pour décider (mais n'est jamais retirée), l'attendu de la v2
% ['PETER'] reste vrai ; ce test et d2_v3_dd:forme_et_une_autre_personne_lecture_litterale sont à changer ensemble.
test(deux_personnes_dont_celle_de_la_notation) :-
    etat_kw('PETER', ['Peter (St.)', 'Paul (St.)'], []), nom_not('PETER', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['PETER', 'PAUL'])).
% … trois personnes dont celle de la notation : « Paul » et « Mark » sont deux autres personnes : R-K s'applique (les deux lectures s'accordent) ; Kn reste
test(trois_personnes_dont_celle_de_la_notation) :-
    etat_kw('PETER', ['Peter (St.)', 'Paul (St.)', 'Mark (St.)'], []), nom_not('PETER', N),
    avant(N, en, Av), assertion(memberchk('PAUL', Av)), assertion(memberchk('MARK', Av)),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['PETER'])).
% (règle 6) la paire « A & B » n'est pas concernée par R-K : sa liste est inchangée (et les deux membres restent des noms)
test(paire_inchangee_deux_personnes) :-
    etat_kw('COSMAS & DAMIAN', ['Cosmas (St.)', 'Damian (St.)'], ['Côme (St)', 'Damien (St)']), nom_not('COSMAS & DAMIAN', N),
    forall(member(L, [en, fr]), ( apres(N, L, Ap), avant(N, L, Av), assertion(meme_ensemble(Ap, Av)) )),
    apres(N, en, Ae), assertion(memberchk('DAMIAN', Ae)), assertion(memberchk('COME', Ae)).
% … tandis que la même liste de mots clés pour une notation qui n'est pas une paire est retranchée
% v2 : la notation était `COSMAS AND DAMIAN` et l'attendu ['COSMAS AND DAMIAN'] ; la v3 (D-d) le contredit : « Cosmas (St.) » est une forme de Kn au sens de D-a (même premier
% mot : COSMAS) et n'est jamais retirée par R-K. La notation devient `TWIN SAINTS` (aucune forme de Kn parmi les mots clés) : l'attendu de la v2 est conservé ; le cas
% `COSMAS AND DAMIAN` est dans d2_v3_dd:cosmas_and_damian_forme_gardee.
test(non_paire_meme_mots_cles_retranches) :-
    etat_kw('TWIN SAINTS', ['Cosmas (St.)', 'Damian (St.)'], ['Côme (St)', 'Damien (St)']), nom_not('TWIN SAINTS', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['TWIN SAINTS'])).
% R-K ne dépend pas du nom de la notation (R-C seule porte la règle 4) : les noms de la partie propre du libellé restent
test(rk_garde_les_noms_du_libelle) :-
    nom_not('THREE KINGS', N),
    etat(N, [lab(en, 'the three kings Caspar', []), lab(fr, 'les trois rois Gaspard', [])],
         [kw(en, 'Caspar (St.)'), kw(en, 'Melchior (St.)'), kw(fr, 'Gaspard (St)'), kw(fr, 'Melchior (St)')]),
    apres(N, en, Ap), assertion(memberchk('CASPAR', Ap)), assertion(\+ memberchk('MELCHIOR', Ap)).

:- end_tests(d2_rk).

% ================================================================================================================================
% L'AMENDEMENT v2 (§ 5) : les cinq points que la v1 laissait ouverts, tranchés. Chaque test dont l'attendu change par rapport à la v1 le dit (« v1 : »).
% ================================================================================================================================
:- begin_tests(d2_v2_arbitrages).

% A5. R-K par langue : « les mots clés d'une notation, dans une langue, désignent au moins deux personnes ». Lecture de la v2 : langue par langue.
% (inchangé depuis la v1, où le test était dans les « lectures ouvertes ».) Ici : deux personnes en anglais, une seule en français : les mots clés anglais
% ne sont pas ajoutés, le mot clé français l'est (aux listes des deux langues, comme avant : il n'y a qu'une personne dans sa langue).
test(portee_par_langue_de_mots_cles) :-
    nom_not('EVANGELISTS', N),
    etat(N, [lab(en, 'group of saints', []), lab(fr, 'groupe de saints', [])],
         [kw(en, 'Matthew (St.)'), kw(en, 'Mark (St.)'), kw(fr, 'Marc (St)')]),
    apres(N, en, Ae), apres(N, fr, Af),
    assertion(meme_ensemble(Ae, ['EVANGELISTS', 'MARC'])), assertion(meme_ensemble(Af, ['EVANGELISTS', 'MARC'])).

% A2. R-K exige un nom de notation (Kn non vide), comme R-C (règle 4) : « I-D2-3 doit tenir par construction ». Une notation sans parenthèse dont la liste ne
% vient que de mots clés de deux personnes garde sa liste.
% v1 : le test exigeait seulement « liste non vide » (l'implémentation la vidait) ; la v2 est plus précise : la liste est celle d'avant, non vide.
test(liste_de_mots_cles_seuls_ne_devient_pas_vide) :-
    N = '46C13', etat(N, [lab(en, 'group of saints', []), lab(fr, 'groupe de saints', [])],
                            [kw(en, 'Caspar (St.)'), kw(en, 'Melchior (St.)'), kw(fr, 'Gaspard (St)'), kw(fr, 'Melchior (St)')]),
    avant(N, en, Av), assertion(( is_list(Av), Av \== [] )),
    apres(N, en, Ap), assertion(( is_list(Ap), Ap \== [] )),
    assertion(meme_ensemble(Ap, Av)),
    assertion(memberchk('CASPAR', Ap)), assertion(memberchk('MELCHIOR', Ap)).

% A1. R-C retire la clé apportée par le premier segment en position de complément ; une autre source indépendante la garde.
% v1 : le test `complement_aussi_variante` attendait `JOACHIM` seul (retrait « de la liste », quelle que soit la source) ; la v2 attend `JOACHIM, MARY`.
test(complement_aussi_variante) :-
    N = '11H(JOACHIM)', etat(N, [lab(en, 'the father of Mary', [variante("Mary")]), lab(fr, 'Joachim', [])], []),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM', 'MARY'])).

% A3. Seuls les mots clés de la forme « Nom (St) » comptent pour décider qu'ils désignent deux personnes ; les autres ne changent pas la décision.
% (inchangé depuis la v1.) Ici (notation IVO) « Ivo (St.) » est la seule personne ; « Ivo Luke (order) » est ajouté (il contient IVO) mais ne compte pas : tout reste
% comme avant. (Si « Ivo Luke (order) » comptait, IVO et IVO LUKE, qui ne partagent aucun mot de 4 lettres, seraient deux personnes et rien ne serait ajouté.)
test(mot_cle_non_st_ne_compte_pas) :-
    nom_not('IVO', N),
    etat(N, [lab(en, 'group of saints', []), lab(fr, 'groupe de saints', [])], [kw(en, 'Ivo (St.)'), kw(en, 'Ivo Luke (order)')]),
    avant(N, en, Av), assertion(memberchk('IVO LUKE', Av)),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, Av)).
% … et un mot clé non St ne s'ajoute pas à deux personnes St pour en faire « trois » : la décision reste celle des deux St (aucun n'est ajouté)
test(mot_cle_non_st_deux_personnes_st) :-
    nom_not('IVO', N),
    etat(N, [lab(en, 'group of saints', []), lab(fr, 'groupe de saints', [])], [kw(en, 'Paul (St.)'), kw(en, 'Mark (St.)'), kw(en, 'Ivo Luke (order)')]),
    apres(N, en, Ap), assertion(\+ memberchk('PAUL', Ap)), assertion(\+ memberchk('MARK', Ap)).
% … un mot clé non St d'une autre personne ne fait pas de deux personnes avec une seule St : le mot clé St est ajouté comme avant
test(mot_cle_non_st_autre_personne_une_seule_st) :-
    nom_not('PETER', N),
    etat(N, [lab(en, 'group of saints', []), lab(fr, 'groupe de saints', [])], [kw(en, 'Peter (St.)'), kw(en, 'Paul (apostle)')]),
    apres(N, en, Ap), assertion(memberchk('PETER', Ap)),
    avant(N, en, Av), assertion(meme_ensemble(Ap, Av)).

% A4. (voir le groupe d2_v2_article) ; le test de la v1 `determinant_entre_lien_et_nom_garde` y est inversé.

:- end_tests(d2_v2_arbitrages).

% ================================================================================================================================
% A1 : le retrait par source
% ================================================================================================================================
:- begin_tests(d2_v2_source).

% variante de la notation : la clé du complément reste (c'est le test `complement_aussi_variante` du groupe d2_v2_arbitrages) ; une variante d'une autre clé n'y change rien
test(variante_d_une_autre_cle_le_complement_est_retire) :-
    N = '11H(JOACHIM)', etat(N, [lab(en, 'the father of Mary', [variante("Maria")]), lab(fr, 'Joachim', [])], []),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM', 'MARIA'])), assertion(\+ memberchk('MARY', Ap)).
% mot clé « Nom (St) » admis (une seule personne) : sa clé reste, bien que le premier segment l'apporte comme complément
test(mot_cle_admis_garde_la_cle) :-
    N = '11H(JOACHIM)', etat(N, [lab(en, 'the father of Mary', []), lab(fr, 'Joachim', [])], [kw(en, 'Mary (St.)')]),
    avant(N, en, Av), assertion(memberchk('MARY', Av)),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM', 'MARY'])).
% mot clé NON admis (R-K : deux personnes dans la langue) : plus aucune autre source ; le complément est retiré
test(mot_cle_non_admis_ne_garde_pas_la_cle) :-
    N = '11H(JOACHIM)', etat(N, [lab(en, 'the father of Mary', []), lab(fr, 'Joachim', [])], [kw(en, 'Mary (St.)'), kw(en, 'Anna (St.)')]),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM'])).
% le complément du libellé de l'AUTRE langue ; la variante est celle du libellé anglais (la liste anglaise la porte)
test(variante_de_la_liste_garde_le_complement_de_l_autre_langue) :-
    N = '11H(JOACHIM)', etat(N, [lab(en, 'Joachim', [variante("Marie")]), lab(fr, 'le père de Marie', [])], []),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM', 'MARIE'])).
% sans autre source, le complément est retiré (rappel de la règle 2 : la v2 ne la change pas)
test(sans_autre_source_retire) :-
    N = '11H(JOACHIM)', etat(N, [lab(en, 'the father of Mary', []), lab(fr, 'Joachim', [])], []),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM'])).
% le nom de la notation est une source : K = Kn reste (règle 2, inchangée)
test(nom_de_la_notation_est_une_source) :-
    N = '11H(MARY)', etat(N, [lab(en, 'the mother of Mary', []), lab(fr, 'Marie', [])], []),
    apres(N, en, Ap), assertion(memberchk('MARY', Ap)).
:- end_tests(d2_v2_source).

% ================================================================================================================================
% A4 : l'article après le lien
% ================================================================================================================================
:- begin_tests(d2_v2_article).

% § 5, A4 : « the king of the Franks » : FRANKS retiré.
% v1 : le test `determinant_entre_lien_et_nom_garde` attendait `JOACHIM, FRANKS` (le mot qui précède « Franks » est « the », pas un lien) ; la v2 le retire.
test(determinant_entre_lien_et_nom_retire) :- etat_rc('JOACHIM', 'the king of the Franks', 'Joachim'), nom_not('JOACHIM', N),
    avant(N, en, Av), assertion(memberchk('FRANKS', Av)),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM'])).
test(article_fr_la) :- etat_rc('JOACHIM', 'Joachim', 'le roi de la France'), nom_not('JOACHIM', N),
    avant(N, en, Av), assertion(memberchk('FRANCE', Av)),
    verifie_listes(N, ['JOACHIM'], ['JOACHIM']).
test(article_fr_l_apostrophe_droite) :- etat_rc('JOACHIM', 'Joachim', 'le roi de l\' Angleterre'), nom_not('JOACHIM', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM'])).
test(article_fr_l_apostrophe_typographique) :- etat_rc('JOACHIM', 'Joachim', 'le roi de l’ Angleterre'), nom_not('JOACHIM', N),
    avant(N, en, Av), assertion(memberchk('ANGLETERRE', Av)),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM'])).
test(article_fr_les) :- etat_rc('JOACHIM', 'Joachim', 'le roi de les Francs'), nom_not('JOACHIM', N),         % (« des » est le lien usuel ; « de les » seulement pour exercer l'article « les »)
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM'])).
test(article_fr_dans_la_liste_francaise) :- etat_rc('JOACHIM', 'Joachim', 'le roi de la France'), nom_not('JOACHIM', N),
    apres(N, fr, Ap), assertion(meme_ensemble(Ap, ['JOACHIM'])).
% le complément avec sa suite, après l'article
test(article_complement_a_deux_mots) :- etat_rc('JOACHIM', 'the mother of the Mary Magdalene', 'Joachim'), nom_not('JOACHIM', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM'])).

% les dix liens et les six articles : chaque couple « <lien> <article> » (cas : « the friend <lien> <article> Mary »)
test(tous_les_liens_et_tous_les_articles) :-
    liens_rc(Ls), articles_a4(As), nom_not('JOACHIM', N),
    findall(Lien-Art,
            (   member(Lien, Ls), member(Art, As),
                atomic_list_concat([the, friend, Lien, Art, 'Mary'], ' ', Seg), etat_rc('JOACHIM', Seg, 'Joachim'),
                apres(N, en, Ap), \+ meme_ensemble(Ap, ['JOACHIM']) ),
            Echecs),
    assertion(Echecs == []).
articles_a4([the, le, la, les, 'l\'', 'l’']).

% « Le mot qui précède le lien reste celui qui décide » : un nom propre avant le lien : pas un complément de relation, même avec un article après.
test(titre_propre_avant_of_the_garde) :- etat_rc('JOACHIM', 'Saint of the Franks', 'Joachim'), nom_not('JOACHIM', N),
    avant(N, en, Av), assertion(( member(K, Av), sub_atom(K, _, _, _, 'FRANKS') )),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, Av)).
test(titre_propre_avant_le_lien_article_garde) :- etat_rc('JOACHIM', 'Saint van the Gogh', 'Joachim'), nom_not('JOACHIM', N),
    avant(N, en, Av), assertion(( member(K, Av), sub_atom(K, _, _, _, 'GOGH') )),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, Av)).
% un déterminant qui n'est pas un des six articles (« a », « un ») ne s'efface pas : « of a Mary » n'est pas un complément (§ 5, A4 énumère the, le, la, les, l', l’)
test(determinant_indefini_garde) :- etat_rc('JOACHIM', 'the friend of a Mary', 'Joachim'), nom_not('JOACHIM', N),
    avant(N, en, Av), assertion(memberchk('MARY', Av)),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM', 'MARY'])).
test(determinant_indefini_garde_fr) :- etat_rc('JOACHIM', 'Joachim', 'le père de un Marie'), nom_not('JOACHIM', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM', 'MARIE'])).
% un article sans lien n'est pas un complément (« the friend the Mary ») ; l'article en tête non plus
test(article_sans_lien_garde) :- etat_rc('JOACHIM', 'the friend the Mary', 'Joachim'), nom_not('JOACHIM', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM', 'MARY'])).
% la règle 4 reste vraie : sans Kn, « of the Franks » n'est pas retiré
test(kn_vide_article_inchange) :-
    N = '46C13', etat(N, [lab(en, 'the king of the Franks', []), lab(fr, 'le roi des Francs', [])], []),
    forall(member(L, [en, fr]), ( apres(N, L, Ap), avant(N, L, Av), assertion(meme_ensemble(Ap, Av)) )),
    apres(N, en, Ae), assertion(memberchk('FRANKS', Ae)).
:- end_tests(d2_v2_article).

% ================================================================================================================================
% D-a : formes du nom de la personne elle-même (préfixe commun)
% ================================================================================================================================
:- begin_tests(d2_v2_prefixe).

% D-a : K est gardée si le premier mot de K et celui de Kn ont un préfixe commun d'au moins 4 lettres couvrant au moins (la longueur du plus court - 2).
% Le complément est « the story of <Nom> » : sans D-a la clé serait retirée (v1 : NERON retiré de la liste de 98B(NERO)).
da_garde(Kn, Compl, K) :-
    atomic_list_concat([the, story, of, Compl], ' ', Seg), nom_not(Kn, N), etat_rc(Kn, Seg, histoire),
    avant(N, en, Av), assertion(memberchk(K, Av)),
    apres(N, en, Ap), assertion(memberchk(K, Ap)), assertion(memberchk(Kn, Ap)).
da_retire(Kn, Compl, K) :-
    atomic_list_concat([the, story, of, Compl], ' ', Seg), nom_not(Kn, N), etat_rc(Kn, Seg, histoire),
    avant(N, en, Av), assertion(memberchk(K, Av)),
    apres(N, en, Ap), assertion(\+ memberchk(K, Ap)), assertion(memberchk(Kn, Ap)).
test(nero_neron) :- da_garde('NERO', 'Neron', 'NERON').
test(homer_homere) :- da_garde('HOMER', 'Homere', 'HOMERE').
test(augustus_auguste) :- da_garde('AUGUSTUS', 'Auguste', 'AUGUSTE').
test(fulvia_fulvie) :- da_garde('FULVIA', 'Fulvie', 'FULVIE').
test(forme_francaise_accentuee) :-       % la clé est celle de « Néron » (sans accent) ; l'autre langue : « l'histoire de Néron »
    etat_rc('NERO', 'Nero', 'histoire de Néron'), nom_not('NERO', N),
    avant(N, en, Av), assertion(memberchk('NERON', Av)),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['NERO', 'NERON'])), apres(N, fr, Af), assertion(memberchk('NERON', Af)).
test(autre_langue_homere) :- etat_rc('HOMER', 'Homer', 'le poème d\' Homère'), nom_not('HOMER', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['HOMER', 'HOMERE'])).
% les cas limites de la longueur : préfixe de 4 exactement (ALEXIS / ALEXANDER : 4 >= 6 - 2) ; préfixe égal à (plus court - 2) exactement (THEODORE / THEODOSIUS : 6 = 8 - 2)
test(limite_prefixe_4_plus_court_6) :- da_garde('ALEXIS', 'Alexander', 'ALEXANDER').
test(limite_plus_court_moins_2_exactement) :- da_garde('THEODORE', 'Theodosius', 'THEODOSIUS').
% juste en dessous : THEODORE / THEODULF : préfixe THEOD = 5 < 8 - 2 : retiré
test(juste_sous_la_limite_retire) :- da_retire('THEODORE', 'Theodulf', 'THEODULF').
% préfixe long (6) mais plus court encore : CHRISTOPHER / CHRISTINA : préfixe CHRIST = 6 < 9 - 2 = 7 : retiré
test(prefixe_long_mais_trop_court_retire) :- da_retire('CHRISTOPHER', 'Christina', 'CHRISTINA').
% cas négatif proche : MARY / MARTHA (préfixe MAR = 3 < 4) : retiré (v2 : « un cas négatif proche »)
test(mary_martha_retire) :- da_retire('MARY', 'Martha', 'MARTHA').
% préfixe de 3 lettres seulement (le maximum possible d'un nom de 3 lettres) : ANN / ANNA : retiré
test(ann_anna_retire) :- da_retire('ANN', 'Anna', 'ANNA').
% seul le PREMIER mot compte : « Mary Neron » (premier mot MARY) n'est pas une forme de NERO
test(second_mot_ne_compte_pas) :- da_retire('NERO', 'Mary Neron', 'MARY NERON').
% le premier mot du nom de la notation : Kn à deux mots (« NERO CAESAR »)
test(kn_a_deux_mots_premier_mot) :- da_garde('NERO CAESAR', 'Neron', 'NERON').
% la règle 2 d'origine : un mot partagé d'au moins 4 lettres garde, MÊME s'il n'est le premier mot ni de K ni de Kn (D-a ne s'en mêle pas : MARY / JOHN)
test(mot_partage_de_4_lettres_non_initial_garde) :- da_garde('MARY ANNE', 'John Anne', 'JOHN ANNE').
test(mot_partage_de_3_lettres_non_initial_retire) :- da_retire('MARY ANN', 'John Ann', 'JOHN ANN').
% la règle 2 d'origine reste : un mot partagé de 4 lettres garde ; l'égalité à Kn garde
test(mot_partage_toujours_garde) :- da_garde('PETER OF ALCANTARA', 'Peter', 'PETER').
% D-a ne s'applique pas à une autre notation : sans nom de notation (règle 4), la liste est celle d'avant
test(kn_vide_inchange_avec_prefixe) :-
    N = '46C13', etat(N, [lab(en, 'the story of Neron', []), lab(fr, 'histoire de Néron', [])], []),
    forall(member(L, [en, fr]), ( apres(N, L, Ap), avant(N, L, Av), assertion(meme_ensemble(Ap, Av)) )).
:- end_tests(d2_v2_prefixe).

% ================================================================================================================================
% A2 : sans nom de notation, ni R-C ni R-K ; aucune liste ne devient vide
% ================================================================================================================================
:- begin_tests(d2_v2_kn_vide).
% R-K sans Kn : les listes d'avant, dans les deux langues, quel que soit le nombre de personnes (deux, trois)
test(deux_personnes_sans_kn) :-
    N = '46C13', etat(N, [lab(en, 'group of saints', []), lab(fr, 'groupe de saints', [])],
                        [kw(en, 'Caspar (St.)'), kw(en, 'Melchior (St.)'), kw(fr, 'Gaspard (St)'), kw(fr, 'Melchior (St)')]),
    forall(member(L, [en, fr]), ( apres(N, L, Ap), avant(N, L, Av), assertion(Av \== []), assertion(meme_ensemble(Ap, Av)) )).
test(trois_personnes_sans_kn) :-
    N = '46C13', etat(N, [lab(en, 'group', []), lab(fr, 'groupe', [])],
                        [kw(en, 'Caspar (St.)'), kw(en, 'Melchior (St.)'), kw(en, 'Balthasar (St.)')]),
    apres(N, en, Ap), avant(N, en, Av), assertion(Av \== []), assertion(meme_ensemble(Ap, Av)).
% une seule personne sans Kn : comme avant (R-K ne la touchait pas non plus)
test(une_personne_sans_kn) :-
    N = '46C13', etat(N, [lab(en, 'group', []), lab(fr, 'groupe', [])], [kw(en, 'Caspar (St.)')]),
    apres(N, en, Ap), avant(N, en, Av), assertion(meme_ensemble(Ap, Av)), assertion(memberchk('CASPAR', Ap)).
% récit sans nom entre parenthèses
test(recit_sans_kn) :-
    N = '95B1', etat(N, [lab(en, 'story of Hercules', []), lab(fr, 'histoire d\' Hercule', [])], [kw(en, 'Caspar (St.)'), kw(en, 'Melchior (St.)')]),
    forall(member(L, [en, fr]), ( apres(N, L, Ap), avant(N, L, Av), assertion(meme_ensemble(Ap, Av)) )).
% avec Kn, la liste après R-K n'est jamais vide (Kn y est) : I-D2-3 « par construction »
test(avec_kn_jamais_vide) :-
    etat_kw('THREE KINGS', ['Caspar (St.)', 'Melchior (St.)'], ['Gaspard (St)', 'Melchior (St)']), nom_not('THREE KINGS', N),
    forall(member(L, [en, fr]), ( apres(N, L, Ap), assertion(( is_list(Ap), Ap \== [] )) )).
:- end_tests(d2_v2_kn_vide).

% ================================================================================================================================
% L'AMENDEMENT v3 (§ 6)
% ================================================================================================================================

% ---------------------------------------------------------------------------------------------------------------------------------
% D-c : forme du nom dans l'autre langue. Pour une notation N et une langue L : si le premier segment du libellé de l'autre langue L2 contient le MÊME NOMBRE de compléments de
% relation que celui de L, et si le complément de rang i de L2 est protégé (règle 2 : nom de la notation, mot commun d'au moins 4 lettres, ou D-a), alors le complément de rang i
% de L est protégé aussi (« youth of St Benedict » / « jeunesse de St Benoît »). Si les nombres diffèrent, R-C s'applique sans cette protection.
% Dans ces tests, la clé protégée est cherchée dans la liste de la langue DE SON PROPRE libellé (c'est la lecture sans ambiguïté). La même clé dans la liste de l'autre langue est
% testée à part (d2_v3_dc:benedict_dans_la_liste_de_l_autre_langue), signalée comme lecture non tranchée.
% ---------------------------------------------------------------------------------------------------------------------------------
:- begin_tests(d2_v3_dc).

% § 6 D-c, l'exemple de la spécification : « youth of St Benedict » / « jeunesse de St Benoît » (Kn = BENEDICT). v2 : BENOIT retiré de la liste française.
test(benedict_benoit_garde_dans_la_liste_francaise) :-
    etat_rc('BENEDICT', 'the youth of Benedict', 'la jeunesse de Benoît'), nom_not('BENEDICT', N),
    avant(N, fr, Av), assertion(memberchk('BENOIT', Av)),                                      % précondition : BENOIT était dans la liste d'avant
    apres(N, fr, Ap), assertion(meme_ensemble(Ap, ['BENEDICT', 'BENOIT'])).
% le titre devant le nom (« St Benedict » / « St Benoît »), tel que le donne la spécification
test(benedict_benoit_avec_le_titre) :-
    etat_rc('BENEDICT', 'the youth of St Benedict', 'la jeunesse de St Benoît'), nom_not('BENEDICT', N),
    avant(N, fr, Av), assertion(memberchk('BENOIT', Av)),                                      % le titre « St » n'est pas dans la clé (le lecteur des libellés l'écarte déjà)
    apres(N, fr, Ap), assertion(meme_ensemble(Ap, ['BENEDICT', 'BENOIT'])).
% v3 : « la lecture symétrique (non tranchée) » ; v4 (§ 7) : D-c symétrique RETENUE. La liste anglaise porte aussi la forme française protégée (la traduction du complément du libellé français est le complément anglais, protégé)
test(benedict_dans_la_liste_de_l_autre_langue) :-
    etat_rc('BENEDICT', 'the youth of Benedict', 'la jeunesse de Benoît'), nom_not('BENEDICT', N),
    avant(N, en, Av), assertion(memberchk('BENOIT', Av)),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['BENEDICT', 'BENOIT'])).
% l'autre sens (le libellé français porte le nom de la notation, l'anglais l'écrit autrement) : « queen of Sheba » / « reine de Saba » (SABA pour SHEBA, cité par la spécification)
test(saba_sheba_garde_dans_la_liste_anglaise) :-
    etat_rc('SABA', 'the queen of Sheba', 'la reine de Saba'), nom_not('SABA', N),
    avant(N, en, Av), assertion(memberchk('SHEBA', Av)),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['SABA', 'SHEBA'])).
% « Jules César » pour « Julius Caesar » (cité par la spécification) : le complément du libellé anglais est le nom de la notation
test(jules_cesar_garde) :-
    etat_rc('JULIUS CAESAR', 'the death of Julius Caesar', 'la mort de Jules César'), nom_not('JULIUS CAESAR', N),
    avant(N, fr, Av), assertion(memberchk('JULES CESAR', Av)),
    apres(N, fr, Ap), assertion(meme_ensemble(Ap, ['JULIUS CAESAR', 'JULES CESAR'])).
% la protection du complément de L2 vient d'un mot commun d'au moins 4 lettres (et non du nom de la notation) : MAGDALENE
test(protege_par_un_mot_commun_de_4_lettres) :-
    etat_rc('MAGDALENE', 'the friend of Mary Magdalene', 'la mère de Marie Madeleine'), nom_not('MAGDALENE', N),
    avant(N, fr, Av), assertion(memberchk('MARIE MADELEINE', Av)),
    apres(N, en, Ae), assertion(memberchk('MARY MAGDALENE', Ae)),                                % le complément anglais est protégé de lui-même (règle 2)
    apres(N, fr, Ap), assertion(memberchk('MARIE MADELEINE', Ap)).
% … ou d'une forme au sens de D-a : PETERSON pour PETER (préfixe de 5 lettres)
test(protege_par_d_a) :-
    etat_rc('PETER', 'the pupil of Peterson', 'le disciple de Pierre'), nom_not('PETER', N),
    avant(N, fr, Av), assertion(memberchk('PIERRE', Av)),
    apres(N, en, Ae), assertion(memberchk('PETERSON', Ae)),
    apres(N, fr, Ap), assertion(memberchk('PIERRE', Ap)).
% NÉGATIF : le complément de L2 n'est pas protégé : « father of Mary » / « père de Marie » : retirés dans les deux langues
test(pere_de_marie_retires_dans_les_deux_langues) :-
    etat_rc('JOACHIM', 'the father of Mary', 'le père de Marie'), nom_not('JOACHIM', N),
    avant(N, en, Ave), assertion(memberchk('MARY', Ave)), avant(N, fr, Avf), assertion(memberchk('MARIE', Avf)),
    verifie_listes(N, ['JOACHIM'], ['JOACHIM']).
% NB (lecture des listes d'avant) : le filtre existant `noms_de_la_personne/3` ne garde, d'un libellé qui a plusieurs noms, que ceux qui partagent avec Kn un mot d'au moins 4 lettres ; un nom
% unique est toujours gardé. R-C est une suppression pure après lui (règle 3). Un complément qui n'est pas protégé par la règle 2 ne peut donc être dans la liste d'avant que s'il est le seul
% nom de son libellé : les cas à plusieurs compléments sont écrits en conséquence (un seul complément survit au filtre, par libellé), avec « with » / « avec » (ni « and » ni « , » ne coupent
% un segment : « premier segment » = ce que `premier_segment/2` coupe à « , », « ; », « and », « or », « et », « ou »).
% NÉGATIF (nombres différents) : deux compléments en anglais (Benedict, Mary), un en français : pas de protection ; BENOIT est retiré (R-C seule)
test(nombres_differents_deux_en_anglais_pas_de_protection) :-
    etat_rc('BENEDICT', 'the youth of Benedict with the friend of Mary', 'la jeunesse de Benoît'), nom_not('BENEDICT', N),
    avant(N, fr, Av), assertion(memberchk('BENOIT', Av)),                                      % précondition : sans R-C, BENOIT y est
    apres(N, fr, Ap), assertion(meme_ensemble(Ap, ['BENEDICT'])).
% NÉGATIF (nombres différents, l'autre sens) : un complément en anglais (Benedict), deux en français (Benoît, Marie), Kn = BENOIT : pas de protection de BENEDICT
test(nombres_differents_deux_en_francais_pas_de_protection) :-
    etat_rc('BENOIT', 'the youth of Benedict', 'la jeunesse de Benoît avec la mère de Marie'), nom_not('BENOIT', N),
    avant(N, en, Av), assertion(memberchk('BENEDICT', Av)),
    verifie_listes(N, ['BENOIT'], ['BENOIT']).
% POSITIF, même nombre (un de chaque), Kn = BENOIT : la traduction anglaise (Benedict) du complément français protégé (Benoît = Kn) est gardée dans la liste anglaise
test(benedict_garde_dans_la_liste_anglaise_quand_kn_est_francais) :-
    etat_rc('BENOIT', 'the youth of Benedict', 'la jeunesse de Benoît'), nom_not('BENOIT', N),
    avant(N, en, Av), assertion(memberchk('BENEDICT', Av)),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['BENOIT', 'BENEDICT'])).
% CAS LIMITE : deux compléments de part et d'autre (même nombre) : seuls les noms qui partagent un mot de 4 lettres avec Kn survivent au filtre (Benedict) ; Benoît et Marie n'y sont pas : la liste est celle d'avant
test(deux_complements_de_part_et_d_autre_comme_avant) :-
    etat_rc('BENEDICT', 'the youth of Benedict with the friend of Mary', 'la jeunesse de Benoît avec la mère de Marie'), nom_not('BENEDICT', N),
    forall(member(L, [en, fr]), ( apres(N, L, Ap), avant(N, L, Av), assertion(meme_ensemble(Ap, Av)) )).
% CAS LIMITE : le complément protégé de L2 n'entraîne rien pour un nom qui n'est pas un complément : « Benoît » sans lien n'est pas un complément (R-C ne le retire jamais)
test(sans_complement_en_francais_inchange) :-
    etat_rc('BENEDICT', 'the youth of Benedict', 'Benoît'), nom_not('BENEDICT', N),
    apres(N, fr, Ap), avant(N, fr, Av), assertion(memberchk('BENOIT', Ap)), assertion(meme_ensemble(Ap, Av)).
% D-c ne s'applique pas sans nom de notation (règle 4) : liste d'avant
test(kn_vide_inchange) :-
    N = '46C13', etat(N, [lab(en, 'the youth of Benedict', []), lab(fr, 'la jeunesse de Benoît', [])], []),
    forall(member(L, [en, fr]), ( apres(N, L, Ap), avant(N, L, Av), assertion(meme_ensemble(Ap, Av)) )).
% la protection ne peut que GARDER des clés : jamais plus que la liste d'avant (I-D2-1)
test(jamais_plus_que_la_liste_d_avant) :-
    etat_rc('BENEDICT', 'the youth of Benedict and the friend of Mary', 'la jeunesse de Benoît et la mère de Marie'), nom_not('BENEDICT', N),
    forall(member(L, [en, fr]), ( avant(N, L, Av), apres(N, L, Ap), assertion(subset(Ap, Av)) )).
:- end_tests(d2_v3_dc).

% ---------------------------------------------------------------------------------------------------------------------------------
% D-d : D-a vaut aussi pour R-K. Un mot clé « Nom (St) » dont la clé est une forme de Kn au sens de D-a (SOPHIE pour SOPHIA) n'est pas compté comme une autre personne et n'est
% jamais retiré par R-K. (Non tranché : avec une forme de Kn et EXACTEMENT UNE autre personne, l'autre est-elle retirée ? les tests n'affirment que ce que les deux lectures
% ont en commun : la forme reste. Voir l'en-tête.)
% ---------------------------------------------------------------------------------------------------------------------------------
:- begin_tests(d2_v3_dd).

etat_sophia(KwsEn, KwsFr) :-
    nom_not('SOPHIA', N),
    findall(kw(en, K), member(K, KwsEn), A), findall(kw(fr, K), member(K, KwsFr), B), append(A, B, Kws),
    etat(N, [lab(en, 'the martyr Sophia of Rome', []), lab(fr, 'la martyre Sophie de Rome', [])], Kws).

% § 6 D-d : SOPHIE pour SOPHIA : v2 : retirée par R-K (« Sophie (Ste) » et deux autres personnes en français) ; v3 : gardée, les deux autres personnes sont retirées
test(sophie_forme_de_sophia_gardee) :-
    etat_sophia(['Sophia (St.)', 'Faith (St.)', 'Hope (St.)'], ['Sophie (Ste)', 'Foy (Ste)', 'Espérance (Ste)']), nom_not('SOPHIA', N),
    avant(N, fr, Av), forall(member(K, ['SOPHIE', 'FOY', 'ESPERANCE', 'FAITH', 'HOPE']), assertion(memberchk(K, Av))),
    forall(member(L, [en, fr]),
           (   apres(N, L, Ap), avant(N, L, A0), subtract(A0, ['FOY', 'ESPERANCE', 'FAITH', 'HOPE'], Attendu),
               assertion(memberchk('SOPHIE', Ap)), assertion(meme_ensemble(Ap, Attendu)),
               assertion(\+ memberchk('FOY', Ap)), assertion(\+ memberchk('ESPERANCE', Ap)) )).
% … la liste française exacte (les noms du libellé et la forme)
test(sophie_liste_francaise_exacte) :-
    etat_sophia([], ['Sophie (Ste)', 'Foy (Ste)', 'Espérance (Ste)']), nom_not('SOPHIA', N),
    apres(N, fr, Ap), assertion(meme_ensemble(Ap, ['SOPHIA', 'SOPHIA OF ROME', 'SOPHIE DE ROME', 'SOPHIE'])).
% D-a par le préfixe : DENISE pour DENIS (préfixe de 5 lettres)
test(denise_forme_de_denis_gardee) :-
    etat_kw('DENIS', ['Denise (St.)', 'Paul (St.)', 'Mark (St.)'], []), nom_not('DENIS', N),
    avant(N, en, Av), assertion(memberchk('DENISE', Av)), assertion(memberchk('PAUL', Av)),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['DENIS', 'DENISE'])).
% NÉGATIF : une clé qui n'est PAS une forme de Kn au sens de D-a (ANNA / ANN : préfixe de 3 lettres) est une autre personne : retirée
test(anna_n_est_pas_une_forme_de_ann) :-
    etat_kw('ANN', ['Anna (Ste)', 'Paul (St.)'], []), nom_not('ANN', N),
    avant(N, en, Av), assertion(memberchk('ANNA', Av)),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['ANN'])).
% NÉGATIF, cas limite : préfixe long mais trop court (CHRISTINA / CHRISTOPHER : 6 < 9 - 2) : une autre personne
test(christina_n_est_pas_une_forme_de_christopher) :-
    etat_kw('CHRISTOPHER', ['Christina (Ste)', 'Paul (St.)'], []), nom_not('CHRISTOPHER', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['CHRISTOPHER'])).
% CAS LIMITE : à la limite de D-a (THEODOSIUS / THEODORE : préfixe 6 = 8 - 2) : une forme, gardée
test(theodosius_forme_de_theodore_limite) :-
    etat_kw('THEODORE', ['Theodosius (St.)', 'Paul (St.)', 'Mark (St.)'], []), nom_not('THEODORE', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['THEODORE', 'THEODOSIUS'])).
% … et juste en dessous (THEODULF / THEODORE : préfixe 5 < 8 - 2) : une autre personne : retirée
test(theodulf_juste_sous_la_limite) :-
    etat_kw('THEODORE', ['Theodulf (St.)', 'Paul (St.)', 'Mark (St.)'], []), nom_not('THEODORE', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['THEODORE'])).
% la forme seule, ou une forme avec une autre personne : la forme reste, dans les deux langues (la lecture des deux interprétations)
test(forme_et_une_autre_personne_la_forme_reste) :-
    etat_sophia([], ['Sophie (Ste)', 'Foy (Ste)']), nom_not('SOPHIA', N),
    forall(member(L, [en, fr]), ( apres(N, L, Ap), assertion(memberchk('SOPHIE', Ap)) )).
% v3 : « LECTURE NON TRANCHÉE » ; v4 (§ 7) : D-d à la lettre RETENUE (« n'est pas compté comme une autre personne ») : la forme SOPHIE n'est pas comptée, FOY est la seule autre personne : R-K ne s'applique
% pas : la liste est celle d'avant (FOY reste). (L'autre lecture, la forme compte pour décider, retirerait FOY : écartée par la v4.)
test(forme_et_une_autre_personne_lecture_litterale) :-
    etat_sophia([], ['Sophie (Ste)', 'Foy (Ste)']), nom_not('SOPHIA', N),
    forall(member(L, [en, fr]), ( apres(N, L, Ap), avant(N, L, Av), assertion(memberchk('FOY', Av)), assertion(meme_ensemble(Ap, Av)) )).
test(forme_seule_comme_avant) :-
    etat_sophia([], ['Sophie (Ste)']), nom_not('SOPHIA', N),
    forall(member(L, [en, fr]), ( apres(N, L, Ap), avant(N, L, Av), assertion(memberchk('SOPHIE', Ap)), assertion(meme_ensemble(Ap, Av)) )).
% deux formes de Kn (aucune autre personne) : jamais retirées, bien que « deux personnes » avant (DENISE / DENISA ne partagent aucun mot de 4 lettres)
test(deux_formes_de_kn_jamais_retirees) :-
    etat_kw('DENIS', ['Denise (St.)', 'Denisa (St.)'], []), nom_not('DENIS', N),
    avant(N, en, Av), assertion(memberchk('DENISE', Av)), assertion(memberchk('DENISA', Av)),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, Av)).
% le cas COSMAS AND DAMIAN (v2 : `non_paire_meme_mots_cles_retranches` attendait ['COSMAS AND DAMIAN'] seul) : « Cosmas (St.) » est une forme de Kn (même premier mot) : il reste ;
% les noms français (Côme, Damien : deux personnes qui ne sont pas des formes de Kn) sont retirés
test(cosmas_and_damian_forme_gardee) :-
    etat_kw('COSMAS AND DAMIAN', ['Cosmas (St.)', 'Damian (St.)'], ['Côme (St)', 'Damien (St)']), nom_not('COSMAS AND DAMIAN', N),
    avant(N, en, Av), assertion(memberchk('COSMAS', Av)), assertion(memberchk('COME', Av)), assertion(memberchk('DAMIEN', Av)),
    apres(N, en, Ap), assertion(memberchk('COSMAS', Ap)), assertion(\+ memberchk('COME', Ap)), assertion(\+ memberchk('DAMIEN', Ap)),
    assertion(memberchk('COSMAS AND DAMIAN', Ap)).
% la paire « A & B » reste hors de R-K (règle 6) : inchangée (rappel : d2_rk:paire_inchangee_deux_personnes)
test(paire_toujours_inchangee) :-
    etat_kw('COSMAS & DAMIAN', ['Cosmas (St.)', 'Damian (St.)'], ['Côme (St)', 'Damien (St)']), nom_not('COSMAS & DAMIAN', N),
    forall(member(L, [en, fr]), ( apres(N, L, Ap), avant(N, L, Av), assertion(meme_ensemble(Ap, Av)) )).
% sans nom de notation (A2) : rien n'est retiré, forme ou non
test(kn_vide_inchange) :-
    N = '46C13', etat(N, [lab(en, 'group', []), lab(fr, 'groupe', [])], [kw(fr, 'Sophie (Ste)'), kw(fr, 'Foy (Ste)'), kw(fr, 'Espérance (Ste)')]),
    apres(N, fr, Ap), avant(N, fr, Av), assertion(meme_ensemble(Ap, Av)), assertion(memberchk('SOPHIE', Ap)).
:- end_tests(d2_v3_dd).

% ---------------------------------------------------------------------------------------------------------------------------------
% v4 (§ 7) : « (Saint) », « San », « Santa » comptent aussi : voir d2_v4_lectures:a3_*.
% A3 précisé : seuls les mots clés dont le rôle entre parenthèses est le titre de saint (« (St) », « (St.) », « (Ste) », « (Sts) » et leurs variantes de ponctuation) comptent pour
% R-K. « Ivo Luke (order) », « X (King) » ne comptent pas et sont ajoutés ou non comme avant le lot.
% ---------------------------------------------------------------------------------------------------------------------------------
:- begin_tests(d2_v3_a3).

roles_saint(['St', 'St.', 'Ste', 'Ste.', 'Sts', 'Sts.']).
roles_autres([order, 'King', 'Virgin', river, 'Mount', 'Emperor']).
kw_role(Tete, Role, Mc) :- format(atom(Mc), '~w (~w)', [Tete, Role]).

% POSITIF : chacun des titres de saint des données (« St. », « St », « Ste ») compte, en première ou en seconde position : deux personnes : aucun n'est ajouté
test(les_titres_usuels_comptent) :-
    nom_not('GROUP', N),
    findall(R1-R2, ( member(R1, ['St.', 'St', 'Ste']), member(R2, ['St.', 'St', 'Ste']),
                     kw_role('Paul', R1, K1), kw_role('Mark', R2, K2),
                     etat_kw('GROUP', [K1, K2], []),
                     ( apres(N, en, Ap), meme_ensemble(Ap, ['GROUP']) -> fail ; true ) ),
            Echecs),
    assertion(Echecs == []).
test(les_titres_usuels_comptent_precondition) :-          % sans cela le test précédent ne prouverait rien : avant, les deux mots clés étaient ajoutés
    nom_not('GROUP', N), etat_kw('GROUP', ['Paul (St.)', 'Mark (Ste)'], []),
    avant(N, en, Av), assertion(memberchk('PAUL', Av)), assertion(memberchk('MARK', Av)).
% POSITIF (la spécification les cite, les données n'en ont pas) : « Ste. », « Sts », « Sts. » (variantes de ponctuation et pluriel) comptent aussi, en face d'un « (St.) » admis
test(titres_rares_comptent) :-
    nom_not('GROUP', N),
    findall(R-Ordre, ( member(R, ['Ste.', 'Sts', 'Sts.']), member(Ordre, [rare_second, rare_premier]),
                       kw_role('Paul', 'St.', K1), kw_role('Mark', R, K2),
                       ( Ordre == rare_second -> Ks = [K1, K2] ; Ks = [K2, K1] ),
                       etat_kw('GROUP', Ks, []),
                       ( apres(N, en, Ap), meme_ensemble(Ap, ['GROUP']) -> fail ; true ) ),
            Echecs),
    assertion(Echecs == []).
% NB (lecture de l'admission, avant le lot) : un mot clé « Nom (Rôle) » n'est ajouté à la liste que si son rôle est un titre de saint ou si sa clé contient le nom entier de la notation. Pour qu'un mot clé
% dont le rôle n'est PAS un titre de saint existe dans la liste d'avant (et puisse donc être compté à tort), sa tête contient Kn : « Ivo Luke (order) » pour la notation IVO, « Olaf II (King) » pour OLAF.
% NÉGATIF : un autre rôle ne compte pas : « Paul (St.) » est la seule personne : R-K ne s'applique pas ; la liste est celle d'avant (qui contient le mot clé non saint)
test(les_autres_roles_ne_comptent_pas) :-
    roles_autres(Rs), nom_not('OLAF', N),
    findall(R, ( member(R, Rs), kw_role('Olaf II', R, K2), etat_kw('OLAF', ['Paul (St.)', K2], []),
                 apres(N, en, Ap), avant(N, en, Av),
                 \+ ( memberchk('PAUL', Av), memberchk('OLAF II', Av), memberchk('PAUL', Ap), meme_ensemble(Ap, Av) ) ),
            Echecs),
    assertion(Echecs == []).
% le même, avec le mot clé non saint en premier (l'ordre ne change rien)
test(les_autres_roles_en_premier) :-
    roles_autres(Rs), nom_not('OLAF', N),
    findall(R, ( member(R, Rs), kw_role('Olaf II', R, K1), etat_kw('OLAF', [K1, 'Paul (St.)'], []),
                 apres(N, en, Ap), avant(N, en, Av),
                 \+ ( memberchk('PAUL', Av), memberchk('OLAF II', Av), memberchk('PAUL', Ap), meme_ensemble(Ap, Av) ) ),
            Echecs),
    assertion(Echecs == []).
% NÉGATIF : deux mots clés non saints (deux personnes distinctes : IVO LUKE et IVO MARK ne partagent aucun mot de 4 lettres) et un saint : trois « personnes » si tout comptait ; seul le saint compte :
% une personne : comme avant
test(deux_non_saints_une_seule_personne_saint) :-
    etat_kw('IVO', ['Paul (St.)', 'Ivo Luke (King)', 'Ivo Mark (order)'], []), nom_not('IVO', N),
    avant(N, en, Av), assertion(memberchk('IVO LUKE', Av)), assertion(memberchk('IVO MARK', Av)), assertion(memberchk('PAUL', Av)),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, Av)).
% deux saints et un non saint : R-K s'applique aux deux saints ; le non saint reste comme avant
test(deux_saints_un_non_saint_reste_comme_avant) :-
    etat_kw('IVO', ['Paul (St.)', 'Mark (St.)', 'Ivo Luke (King)'], []), nom_not('IVO', N),
    avant(N, en, Av), assertion(memberchk('IVO LUKE', Av)), apres(N, en, Ap),
    assertion(\+ memberchk('PAUL', Ap)), assertion(\+ memberchk('MARK', Ap)), assertion(memberchk('IVO LUKE', Ap)), assertion(memberchk('IVO', Ap)).
% le cas de la spécification : « Ivo Luke (order) » avec « Ivo (St.) » : comme avant (voir aussi d2_v2_arbitrages:mot_cle_non_st_ne_compte_pas)
test(ivo_luke_order) :-
    etat_kw('IVO', ['Ivo (St.)', 'Ivo Luke (order)'], []), nom_not('IVO', N),
    avant(N, en, Av), apres(N, en, Ap), assertion(memberchk('IVO LUKE', Av)), assertion(meme_ensemble(Ap, Av)).
% « X (King) » : le même, avec un roi : « Ivo Luke (King) » et « Ivo Mark (St.) » (deux personnes distinctes si le roi comptait) : le roi ne compte pas, une seule personne : comme avant
test(ivo_luke_king) :-
    etat_kw('IVO', ['Ivo Mark (St.)', 'Ivo Luke (King)'], []), nom_not('IVO', N),
    avant(N, en, Av), apres(N, en, Ap), assertion(memberchk('IVO LUKE', Av)), assertion(memberchk('IVO MARK', Av)), assertion(meme_ensemble(Ap, Av)).
% en français : « (Ste) » compte, « (Virgin) » non
test(ste_compte_virgin_non_en_francais) :-
    etat_kw('GROUP', [], ['Barbe (Ste)', 'Blaise (St)']), nom_not('GROUP', N),
    apres(N, fr, Ap), assertion(meme_ensemble(Ap, ['GROUP'])),
    etat_kw('MARIE', [], ['Barbe (Ste)', 'Marie Jeanne (Virgin)']), nom_not('MARIE', N2),
    avant(N2, fr, Av2), assertion(memberchk('MARIE JEANNE', Av2)), assertion(memberchk('BARBE', Av2)),
    apres(N2, fr, Ap2), assertion(meme_ensemble(Ap2, Av2)).
:- end_tests(d2_v3_a3).

% ================================================================================================================================
% L'AMENDEMENT v4 (§ 7)
% ================================================================================================================================

% ---------------------------------------------------------------------------------------------------------------------------------
% § 7 « Mots du nom de la notation (règle 2, D-a, D-c, D-d) » : les mots de Kn sont pris après séparation sur les espaces ET la ponctuation (virgule, point, parenthèse) :
% `BRUTUS, D.J.` a pour mots BRUTUS, D, J ; « Decimus Junius Brutus » partage donc BRUTUS (règle 2). Même lecture pour toute comparaison de mots avec Kn.
% v3 : les mots étaient séparés sur les espaces seuls (« BRUTUS, » ne valait pas « BRUTUS ») : « Decimus Junius Brutus » était retiré (les 8 notations `98B(NOM, initiales)4`).
% ---------------------------------------------------------------------------------------------------------------------------------
:- begin_tests(d2_v4_kn).

% POSITIF (règle 2 : mot commun d'au moins 4 lettres après séparation) : le complément est gardé, dans les deux langues
test(brutus_decimus_junius_brutus_garde) :-
    etat_rc('BRUTUS, D.J.', 'the friend of Decimus Junius Brutus', 'le père de Decimus Junius Brutus'), nom_not('BRUTUS, D.J.', N),
    forall(member(L, [en, fr]),
           (   avant(N, L, Av), assertion(memberchk('DECIMUS JUNIUS BRUTUS', Av)),               % précondition : sans R-C, la clé est dans la liste
               apres(N, L, Ap), assertion(memberchk('DECIMUS JUNIUS BRUTUS', Ap)), assertion(memberchk('BRUTUS, D.J.', Ap)),
               assertion(meme_ensemble(Ap, Av)) )).
% POSITIF, le même avec une seule langue qui porte le complément (le libellé de l'autre langue n'en a pas)
test(brutus_decimus_junius_brutus_garde_un_seul_libelle) :-
    etat_rc('BRUTUS, D.J.', 'the friend of Decimus Junius Brutus', 'Brutus'), nom_not('BRUTUS, D.J.', N),
    apres(N, en, Ap), assertion(memberchk('DECIMUS JUNIUS BRUTUS', Ap)).
% POSITIF, un autre nom de la forme « NOM, initiales » (CORVUS, M.V.)
test(corvus_marcus_valerius_corvus_garde) :-
    etat_rc('CORVUS, M.V.', 'the friend of Marcus Valerius Corvus', 'le père de Marcus Valerius Corvus'), nom_not('CORVUS, M.V.', N),
    forall(member(L, [en, fr]), ( apres(N, L, Ap), assertion(memberchk('MARCUS VALERIUS CORVUS', Ap)) )).
% NÉGATIF : aucun mot commun d'au moins 4 lettres avec Kn (BRUTUS, D, J) : retiré, la clé de la notation reste
test(sans_mot_commun_retire) :-
    etat_rc('BRUTUS, D.J.', 'the friend of Decimus Junius Maximus', 'le père de Decimus Junius Maximus'), nom_not('BRUTUS, D.J.', N),
    forall(member(L, [en, fr]),
           (   avant(N, L, Av), assertion(memberchk('DECIMUS JUNIUS MAXIMUS', Av)),
               apres(N, L, Ap), assertion(meme_ensemble(Ap, ['BRUTUS, D.J.'])) )).
% CAS LIMITE : les mots d'une lettre (D, J) ne font jamais exception, même s'ils sont communs avec Kn (seuil de 4 lettres)
test(mots_d_une_lettre_ne_font_pas_exception) :-
    etat_rc('BRUTUS, D.J.', 'the friend of Junius D', 'le père de Junius J'), nom_not('BRUTUS, D.J.', N),
    forall(member(L, [en, fr]),
           (   avant(N, L, Av), assertion(memberchk('JUNIUS D', Av) ; memberchk('JUNIUS J', Av)),
               apres(N, L, Ap), assertion(meme_ensemble(Ap, ['BRUTUS, D.J.'])) )).
% CAS LIMITE : le mot partagé n'est pas en tête du nom (« Lucius Brutus ») : la règle 2 le garde quand même (mot commun, pas préfixe)
test(mot_commun_en_fin_de_nom) :-
    etat_rc('BRUTUS, D.J.', 'the friend of Lucius Brutus', 'le père de Lucius Brutus'), nom_not('BRUTUS, D.J.', N),
    forall(member(L, [en, fr]), ( apres(N, L, Ap), assertion(memberchk('LUCIUS BRUTUS', Ap)) )).
% D-a lit Kn de la même façon (premier mot de Kn = BRUTUS) : BRUTUSA est une forme de BRUTUS (préfixe de 6 lettres = la longueur du plus court) : gardée
test(d_a_premier_mot_de_kn_apres_separation) :-
    etat_rc('BRUTUS, D.J.', 'the friend of Brutusa', 'le père de Brutusa'), nom_not('BRUTUS, D.J.', N),
    forall(member(L, [en, fr]), ( avant(N, L, Av), assertion(memberchk('BRUTUSA', Av)), apres(N, L, Ap), assertion(memberchk('BRUTUSA', Ap)) )).
% … et négatif : un nom dont le premier mot n'est pas une forme du premier mot de Kn (« Marcus Brutusa » n'a pas pour premier mot BRUTUSA ; MARCUS est trop loin de BRUTUS) :
% mais il partage avec Kn le mot BRUTUSA ? non (BRUTUSA ≠ BRUTUS) : retiré
test(d_a_ne_s_applique_qu_au_premier_mot) :-
    etat_rc('BRUTUS, D.J.', 'the friend of Marcus Brutusa', 'le père de Marcus Brutusa'), nom_not('BRUTUS, D.J.', N),
    forall(member(L, [en, fr]), ( avant(N, L, Av), assertion(memberchk('MARCUS BRUTUSA', Av)), apres(N, L, Ap), assertion(meme_ensemble(Ap, ['BRUTUS, D.J.'])) )).
% D-a à la limite de la couverture, avec un Kn à ponctuation : CORVINO / CORVUS : préfixe commun CORV (4 lettres) = (longueur du plus court, 6) - 2 : une forme, gardée. Avec la virgule comptée dans le premier mot
% de Kn (« CORVUS, » : 7 lettres), la couverture exigée serait 5 : le test distingue les deux lectures de la § 7
test(d_a_limite_de_couverture_apres_separation) :-
    etat_rc('CORVUS, M.V.', 'the friend of Corvino', 'le père de Corvino'), nom_not('CORVUS, M.V.', N),
    forall(member(L, [en, fr]), ( avant(N, L, Av), assertion(memberchk('CORVINO', Av)), apres(N, L, Ap), assertion(memberchk('CORVINO', Ap)) )).
% … et juste en dessous : CORBINO / CORVUS : préfixe commun COR (3 lettres) : pas une forme : retiré
test(d_a_juste_sous_la_limite_avec_ponctuation) :-
    etat_rc('CORVUS, M.V.', 'the friend of Corbino', 'le père de Corbino'), nom_not('CORVUS, M.V.', N),
    forall(member(L, [en, fr]), ( avant(N, L, Av), assertion(memberchk('CORBINO', Av)), apres(N, L, Ap), assertion(meme_ensemble(Ap, ['CORVUS, M.V.'])) )).
% D-d lit Kn de la même façon : « Brutusa (St.) » est une forme de Kn (premier mot BRUTUS) : jamais comptée comme une autre personne ni retirée par R-K ; Paul et Mark (deux autres personnes) sont retirés
test(d_d_forme_de_kn_a_ponctuation) :-
    etat_kw('BRUTUS, D.J.', ['Brutusa (St.)', 'Paul (St.)', 'Mark (St.)'], []), nom_not('BRUTUS, D.J.', N),
    avant(N, en, Av), assertion(memberchk('BRUTUSA', Av)), assertion(memberchk('PAUL', Av)),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['BRUTUS, D.J.', 'BRUTUSA'])).
% chaque séparateur de la § 7 séparément, SANS espace autour (c'est le séparateur qui décide) : « PETRUS.ALCANTARA » (point), « PETRUS,ALCANTARA » (virgule), « PETRUS (ALCANTARA) » (parenthèse) :
% le complément « Alcantara » partage ALCANTARA (9 lettres) avec Kn : gardé ; sans la séparation, ALCANTARA ne serait pas un mot de Kn
sep_kn('PETRUS.ALCANTARA').
sep_kn('PETRUS,ALCANTARA').
sep_kn('PETRUS (ALCANTARA)').
% (« (PETRUS)ALCANTARA » : le nom de la notation lu par le moteur est « (PETRUS » : une notation mal formée, hors sujet)
test(chaque_separateur_de_kn_point_virgule_parenthese) :-
    forall(sep_kn(Kn),
           (   etat_rc(Kn, 'the friend of Alcantara', 'le père de Alcantara'), nom_not(Kn, N),
               forall(member(L, [en, fr]),
                      (   avant(N, L, Av), ( memberchk('ALCANTARA', Av) -> true ; format(user_error, "précondition : ~w ~w ~q~n", [Kn, L, Av]), fail ),
                          apres(N, L, Ap), ( memberchk('ALCANTARA', Ap) -> true ; format(user_error, "~w ~w : ALCANTARA retiré (~q)~n", [Kn, L, Ap]), fail ) )) )).
% NÉGATIF (même Kn) : un mot de moins de 4 lettres ou sans rapport n'est pas gardé
test(separateurs_de_kn_sans_mot_commun_retire) :-
    forall(sep_kn(Kn),
           (   etat_rc(Kn, 'the friend of Mary', 'le père de Marie'), nom_not(Kn, N),
               apres(N, en, Ap), assertion(\+ memberchk('MARY', Ap)) )).
% R-K ne lit Kn que par D-a (D-d : « forme de Kn au sens de D-a ») : un mot clé « Decimus Junius Brutus (St.) » qui partage le mot BRUTUS avec Kn n'est PAS une forme de Kn (D-a compare
% les PREMIERS mots : DECIMUS / BRUTUS) ; la règle 5 compte les personnes entre têtes de mots clés (DECIMUS JUNIUS BRUTUS et PAUL ne partagent aucun mot de 4 lettres) : deux personnes, les deux sont retirés
test(mot_cle_qui_partage_un_mot_avec_kn_n_est_pas_une_forme) :-
    etat_kw('BRUTUS, D.J.', ['Decimus Junius Brutus (St.)', 'Paul (St.)'], []), nom_not('BRUTUS, D.J.', N),
    avant(N, en, Av), assertion(memberchk('PAUL', Av)), assertion(memberchk('DECIMUS JUNIUS BRUTUS', Av)),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['BRUTUS, D.J.'])).
% D-c lit Kn de la même façon : le complément anglais « Decimus Junius Brutus » est protégé (mot commun BRUTUS) : sa traduction à rang égal (« Decimus Junius Brute ») l'est aussi
test(d_c_traduction_du_complement_protege) :-
    etat_rc('BRUTUS, D.J.', 'the friend of Decimus Junius Brutus', 'le père de Decimus Junius Brute'), nom_not('BRUTUS, D.J.', N),
    avant(N, fr, Av), assertion(memberchk('DECIMUS JUNIUS BRUTE', Av)),
    apres(N, fr, Ap), assertion(memberchk('DECIMUS JUNIUS BRUTE', Ap)), assertion(memberchk('DECIMUS JUNIUS BRUTUS', Ap)),
    apres(N, en, Ae), assertion(memberchk('DECIMUS JUNIUS BRUTE', Ae)).                       % D-c symétrique (§ 7) : aussi dans la liste de l'autre langue
% NÉGATIF de D-c (nombres égaux, mais aucun complément protégé) : « Decimus Junius Brute » seul est retiré
test(d_c_sans_complement_protege_retire) :-
    etat_rc('BRUTUS, D.J.', 'the friend of Decimus Junius Maximus', 'le père de Decimus Junius Brute'), nom_not('BRUTUS, D.J.', N),
    avant(N, fr, Av), assertion(memberchk('DECIMUS JUNIUS BRUTE', Av)),
    apres(N, fr, Ap), assertion(meme_ensemble(Ap, ['BRUTUS, D.J.'])).
% sans nom de notation (A2) : rien ne change, ponctuation ou non
test(kn_vide_inchange_avec_noms_a_virgule) :-
    N = '46C13', etat(N, [lab(en, 'the friend of Decimus Junius Brutus', []), lab(fr, 'le père de Decimus Junius Brutus', [])], []),
    forall(member(L, [en, fr]), ( apres(N, L, Ap), avant(N, L, Av), assertion(meme_ensemble(Ap, Av)) )).
% la ponctuation d'un nom de notation ne change pas les cas sans ponctuation (régression : « JOACHIM » : mêmes résultats qu'avant)
test(sans_ponctuation_comme_avant) :-
    etat_rc('JOACHIM', 'the friend of Mary', 'Joachim'), nom_not('JOACHIM', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['JOACHIM'])).
:- end_tests(d2_v4_kn).

% ---------------------------------------------------------------------------------------------------------------------------------
% § 7 : lectures retenues. D-d à la lettre (une forme de Kn n'est pas comptée comme une autre personne ; les autres mots clés suivent la règle d'avant le lot) ;
% D-c symétrique (le complément de rang i de L2 protégé protège celui de rang i de L, dans les deux sens, dans les listes des deux langues) ;
% A3 : « (Saint) », « San », « Santa » et formes voisines du titre de saint comptent pour R-K.
% ---------------------------------------------------------------------------------------------------------------------------------
:- begin_tests(d2_v4_lectures).

% D-d à la lettre : DEUX formes de Kn et UNE autre personne : une seule autre personne est comptée : R-K ne s'applique pas, la liste est celle d'avant (PAUL reste)
test(d_d_deux_formes_et_une_autre_personne) :-
    etat_kw('DENIS', ['Denise (St.)', 'Denisa (St.)', 'Paul (St.)'], []), nom_not('DENIS', N),
    avant(N, en, Av), assertion(memberchk('PAUL', Av)),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, Av)).
% D-d à la lettre : une forme de Kn et DEUX autres personnes : R-K s'applique aux deux autres, la forme reste
test(d_d_une_forme_et_deux_autres_personnes) :-
    etat_kw('DENIS', ['Denise (St.)', 'Paul (St.)', 'Mark (St.)'], []), nom_not('DENIS', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['DENIS', 'DENISE'])).
% D-d à la lettre, en français (la portée de R-K est par langue, A5) : SOPHIE et FOY seuls : FOY est la seule autre personne : liste d'avant
test(d_d_forme_et_une_autre_personne_en_francais) :-
    etat_sophia_kws([], ['Sophie (Ste)', 'Foy (Ste)']), nom_not('SOPHIA', N),
    apres(N, fr, Ap), avant(N, fr, Av), assertion(memberchk('FOY', Ap)), assertion(memberchk('SOPHIE', Ap)), assertion(meme_ensemble(Ap, Av)).
% D-c symétrique : Kn = BENOIT (le libellé français porte Kn) : la traduction anglaise (Benedict) du complément protégé est gardée dans la liste ANGLAISE (lecture déjà testée)
% et dans la liste FRANÇAISE (le complément anglais protégé par D-c est lu dans la liste de l'autre langue)
test(d_c_symetrique_liste_francaise_quand_kn_est_francais) :-
    etat_rc('BENOIT', 'the youth of Benedict', 'la jeunesse de Benoît'), nom_not('BENOIT', N),
    avant(N, fr, Av), assertion(memberchk('BENEDICT', Av)),
    apres(N, fr, Ap), assertion(meme_ensemble(Ap, ['BENOIT', 'BENEDICT'])).
% D-c symétrique : les deux listes portent les deux clés (Kn = BENEDICT)
test(d_c_symetrique_les_deux_listes_les_deux_cles) :-
    etat_rc('BENEDICT', 'the youth of Benedict', 'la jeunesse de Benoît'), nom_not('BENEDICT', N),
    forall(member(L, [en, fr]), ( apres(N, L, Ap), assertion(meme_ensemble(Ap, ['BENEDICT', 'BENOIT'])) )).
% D-c symétrique, rang 2 : le rang compte : deux compléments de chaque côté (le second du libellé français est protégé par Kn = MAGDALENE ; le premier non)
% (pour rester dans les listes d'avant, chaque libellé n'a qu'un complément qui survit au filtre : cas écrit avec un seul complément par libellé, rang 1)
test(d_c_rang_un_seulement) :-
    etat_rc('MAGDALENE', 'the friend of Mary Magdalene', 'la mère de Marie Madeleine'), nom_not('MAGDALENE', N),
    forall(member(L, [en, fr]), ( apres(N, L, Ap), assertion(memberchk('MARY MAGDALENE', Ap)), assertion(memberchk('MARIE MADELEINE', Ap)) )).

% A3 : les titres de saint « (Saint) », « (San) », « (Santa) » comptent : « Ivo Mark (St.) » et « Ivo Luke (<titre>) » sont deux personnes : R-K les retire, seule la clé de la notation reste
test(a3_saint_san_santa_comptent) :-
    nom_not('IVO', N),
    forall(member(R, ['Saint', 'San', 'Santa']),
           (   kw_titre('Ivo Luke', R, K2), etat_kw('IVO', ['Ivo Mark (St.)', K2], []),
               avant(N, en, Av), assertion(memberchk('IVO LUKE', Av)), assertion(memberchk('IVO MARK', Av)),     % précondition : sans R-K les deux sont dans la liste
               apres(N, en, Ap), assertion(meme_ensemble(Ap, ['IVO'])) )).
% … en seconde position, et avec un nom d'une autre forme (ni Ivo ni nom de la notation)
test(a3_saint_san_santa_comptent_nom_ordinaire) :-
    nom_not('GROUP', N),
    forall(member(R, ['Saint', 'San', 'Santa']),
           (   kw_titre('Mark', R, K2), etat_kw('GROUP', ['Paul (St.)', K2], []),
               avant(N, en, Av), assertion(memberchk('MARK', Av)), assertion(memberchk('PAUL', Av)),
               apres(N, en, Ap), assertion(meme_ensemble(Ap, ['GROUP'])) )).
% … et dans la liste française
test(a3_saint_san_santa_comptent_en_francais) :-
    nom_not('GROUP', N),
    forall(member(R, ['Saint', 'San', 'Santa']),
           (   kw_titre('Marc', R, K2), etat_kw('GROUP', [], ['Paul (St)', K2]),
               apres(N, fr, Ap), assertion(meme_ensemble(Ap, ['GROUP'])) )).
% « et formes voisines » (§ 7) : « (Sainte) » (le féminin de « (Saint) », la forme développée de « (Ste) ») et « (Santo) » (voisin de « San », « Santa ») comptent aussi
test(a3_formes_voisines_sainte_santo) :-
    nom_not('GROUP', N),
    forall(member(R, ['Sainte', 'Santo']),
           (   kw_titre('Mark', R, K2), etat_kw('GROUP', ['Paul (St.)', K2], []),
               avant(N, en, Av), assertion(memberchk('MARK', Av)),
               apres(N, en, Ap), assertion(meme_ensemble(Ap, ['GROUP'])) )).
% NÉGATIF : un seul titre de saint (« Paul (San) ») et un rôle qui n'en est pas un : une personne : R-K ne s'applique pas (liste d'avant)
test(a3_un_seul_saint_san_comme_avant) :-
    nom_not('GROUP', N), etat_kw('GROUP', ['Paul (San)', 'Mark (King)'], []),
    avant(N, en, Av), assertion(memberchk('PAUL', Av)),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, Av)).
% NÉGATIF : « (Saint) » n'est pas « (King) » : les non-saints ne comptent toujours pas
test(a3_roi_ne_compte_pas_apres_saint) :-
    etat_kw('IVO', ['Ivo Mark (Saint)', 'Ivo Luke (King)'], []), nom_not('IVO', N),
    avant(N, en, Av), assertion(memberchk('IVO LUKE', Av)), assertion(memberchk('IVO MARK', Av)),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, Av)).
kw_titre(Tete, Role, Mc) :- format(atom(Mc), '~w (~w)', [Tete, Role]).
% (déjà défini pour d2_v3_dd : le même état de fixture)
etat_sophia_kws(KwsEn, KwsFr) :-
    nom_not('SOPHIA', N),
    findall(kw(en, K), member(K, KwsEn), A), findall(kw(fr, K), member(K, KwsFr), B), append(A, B, Kws),
    etat(N, [lab(en, 'the martyr Sophia of Rome', []), lab(fr, 'la martyre Sophie de Rome', [])], Kws).
:- end_tests(d2_v4_lectures).

% ---------------------------------------------------------------------------------------------------------------------------------
% § 7 « Limite déclarée » (gardée, mesurée, non corrigée dans ce lot) : quand les deux langues n'ont PAS le même nombre de compléments, D-c ne protège pas (SABA pour SHEBA, ELIE, NOE,
% LOUIS DE GONZAGUE) : la clé du complément est retirée par R-C. Ces tests fixent la limite CONNUE ; si une version ultérieure la corrige, ils échoueront et seront à réviser avec la
% spécification (jamais avant). Contre-épreuve : à nombre égal (un de chaque), la clé est gardée (d2_v3_dc:saba_sheba_garde_dans_la_liste_anglaise).
% ---------------------------------------------------------------------------------------------------------------------------------
:- begin_tests(d2_v4_limite).

limite(Nom, SegEn, SegFr, CleRetiree) :-
    etat_rc(Nom, SegEn, SegFr), nom_not(Nom, N),
    avant(N, en, Av), assertion(memberchk(CleRetiree, Av)),                                   % précondition : la clé est dans la liste d'avant
    apres(N, en, Ap), assertion(\+ memberchk(CleRetiree, Ap)), assertion(memberchk(Nom, Ap)).
test(limite_saba_sheba) :- limite('SABA', 'the queen of Sheba', 'la reine de Saba avec la mère de Marie', 'SHEBA').
test(limite_elie_elijah) :- limite('ELIE', 'the father of Elijah', 'le père d\' Élie avec la mère de Marie', 'ELIJAH').
% (revue ciblée, K3 : sur les données, le retrait de NOE (11I62(NOAH'S SONS)) est correct (Noé n'est pas ses fils) ; ce cas synthétique ne fixe que le mécanisme : nombres de compléments différents.)
test(limite_noe_noah) :- limite('NOE', 'the father of Noah', 'le père de Noé avec la mère de Marie', 'NOAH').
test(limite_louis_de_gonzague) :- limite('LOUIS DE GONZAGUE', 'the friend of Aloysius Gonzaga', 'le père de Louis de Gonzague avec la mère de Marie', 'ALOYSIUS GONZAGA').
% la limite est symétrique en langues : le libellé anglais à deux compléments, le français à un seul
test(limite_saba_sheba_sens_inverse) :-
    etat_rc('SHEBA', 'the queen of Sheba with the friend of Mary', 'la reine de Saba'), nom_not('SHEBA', N),
    avant(N, fr, Av), assertion(memberchk('SABA', Av)),
    apres(N, fr, Ap), assertion(meme_ensemble(Ap, ['SHEBA'])).
% le contre-exemple du même cas à nombre égal : un complément de chaque côté, protégé (Kn = SABA) : SHEBA est gardé (D-c)
test(sans_la_limite_saba_sheba_garde) :-
    etat_rc('SABA', 'the queen of Sheba', 'la reine de Saba'), nom_not('SABA', N),
    apres(N, en, Ap), assertion(meme_ensemble(Ap, ['SABA', 'SHEBA'])).
:- end_tests(d2_v4_limite).


% ================================================================================================================================
% I-D2-1 à I-D2-4 sur des cas tirés. L'oracle de « ce que la spécification retire » est écrit ici, sur la STRUCTURE du cas tiré (jamais sur la sortie
% du moteur) : après == avant moins (compléments de relation hors exception) moins (mots clés d'une langue à plusieurs personnes, hors paire).
% Les sources de clés sont tirées dans des réservoirs disjoints (libellé anglais, libellé français, variantes, mots clés, nom de la notation), de
% sorte que la lecture « retirée de la liste » et la lecture « retirée de sa source » coïncident.
% ================================================================================================================================

graine_fixee(20261220).
graine_variable(S) :-
    (   getenv('OEDIPAMAAS_GRAINE', A), atom_number(A, S0), integer(S0) -> S = S0
    ;   nb_current(lot1_graine_tiree, S) -> true
    ;   get_time(T), S is floor(T * 1000) mod 1000000000, nb_setval(lot1_graine_tiree, S)
    ).
% proba(P) : réussit avec la probabilité P. (v2 : le fichier appelait random(P), qui unifie un flottant tiré avec P et n'est donc presque jamais vrai : les choix « une fois sur trois »
% du générateur de la v2 n'ont jamais été pris ; corrigé en v3, voir le rapport.)
proba(P) :- random(X), X < P.
nombre_de_cas(Defaut, N) :- ( getenv('OEDIPAMAAS_CAS_LOT1', A), atom_number(A, N0), integer(N0), N0 > 0 -> N = N0 ; N = Defaut ).

% les réservoirs
liens_rc([of, de, du, des, 'd\'', 'd’', von, van, da, di]).
communs([father, bishop, king, friend, pupil, mother, husband, brother, disciple, apostle]).
adjectifs_majuscules(['Dominican', 'Carmelite', 'Roman']).        % un mot à majuscule qui n'est pas un nom de la personne (tagué PROPN ou NOUN : peu importe)
noms_en(['Mary', 'London', 'Christ', 'Zachary', 'Tobias', 'Oswald', 'Mary Magdalene', 'Elizabeth Anne']).
noms_fr(['Marie', 'Londres', 'Jésus', 'Zacharie', 'Tobie', 'Oswaldo', 'Marie Madeleine', 'Élisabeth Anne']).
noms_kn(['JOACHIM', 'DENIS', 'PETER', 'PETER OF ALCANTARA', 'MARY MAGDALENE', 'ANN', 'IVO', 'COSMAS & DAMIAN', 'JEAN LUC', 'SOPHIA', 'NERO',
         'BRUTUS, D.J.', 'CORVUS, M.V.', 'BRUTUS, D.J.', 'CORVUS, M.V.', 'BRUTUS, D.J.']).         % (répétés : tirés plus souvent) v4 : des noms de notation à virgule et à points (§ 7) ; v3 : sans eux
noms_partages(['Peter', 'Mary Magdalene', 'Ann Marie', 'Ivo', 'Jean Luc Paul', 'Denis', 'Joachim', 'Cosmas', 'Alcantara',
               'Denise', 'Dennis', 'Anna', 'Marina', 'Jeanne', 'Joachimus', 'Peterson', 'Ivor', 'Marti',
               'Decimus Junius Brutus', 'Brutusa', 'Marcus Valerius Corvus', 'Corvino']).      % v4 : BRUTUS, CORVUS (mots de Kn après séparation) ; BRUTUSA (D-a sur le premier mot de Kn) ; CORVINO (D-a : préfixe CORV de 4, couverture 4 = 6 - 2 : une forme de CORVUS, à la limite)   % partagent (ou non) un mot avec un Kn ; D-a : DENISE, JEANNE, JOACHIMUS, PETERSON gardés, ANNA, MARINA, DENNIS, IVOR, MARTI retirés
noms_variantes(['Dionysius', 'Hieronymus', 'Lucia']).
% les personnes des mots clés, par paires (nom anglais, nom français) : la structure « même personne » (un mot de 4 lettres en commun) est la même dans les deux langues
% (c'est ce qui rend l'oracle indépendant de la portée de R-K par langue : voir d2_v2_arbitrages:portee_par_langue_de_mots_cles)
personnes_mots_cles([ 'Achatius'-'Acace', 'Barbara'-'Barbe', 'Blaise'-'Blaise', 'Erasmus'-'Erasme', 'Eustace'-'Eustache', 'Giles'-'Gilles',
                      'Catherine of Alexandria'-'Catherine d\' Alexandrie', 'Catherine of Siena'-'Catherine de Sienne', 'Jean Marc'-'Jean Marc',
                      'Jean Luc'-'Jean Luc', 'Ivo Mark'-'Ivo Mark', 'Ivo Luke'-'Ivo Luke', 'Caspar'-'Gaspard', 'Melchior'-'Melchior',
                      % v3 (D-d) : des formes de Kn au sens de D-a (SOPHIE pour SOPHIA, DENISE pour DENIS, PETERSON pour PETER, JEANNE pour JEAN LUC, NERON pour NERO) et des non-formes (ANNA pour ANN)
                      'Sophie'-'Sophie', 'Foy'-'Foy', 'Esperance'-'Esperance', 'Denise'-'Denise', 'Peterson'-'Peterson', 'Jeanne'-'Jeanne', 'Joachimus'-'Joachim', 'Anna'-'Anna',
                      'Neron'-'Neron' ]).
% v3 (A3 précisé) : des mots clés dont le rôle n'est pas le titre de saint ; ils ne comptent pas pour R-K et restent comme avant
personnes_autres_roles([ 'Zeno'-'King', 'Olaf'-'King', 'Elias'-'river', 'Clovis'-'Virgin', 'Hugo'-order ]).
% (les rôles de titre de saint des données : « St. », « St », « Ste » ; « Ste. », « Sts », « Sts. » sont dans la spécification, absents des données : testés à part, d2_v3_a3:titres_rares_comptent)
roles_saint_en(['St.', 'St', 'Ste', 'Saint', 'San', 'Santa']).         % v3 : St., St, Ste ; v4 (A3, § 7) : « (Saint) », « San », « Santa » comptent aussi

% une phrase (texte) et l'information structurelle : les compléments de relation tirés, avec leur surface
% gabarit(Id, Mots, Complements, Noms) : Mots = atomes du texte ; Complements = noms (surfaces) qui sont des compléments de relation ;
% Noms = surfaces de tous les noms du segment
tirer_segment(Pool, Seg) :-
    random_member(T, [rel, rel, rel, rel_art, rel_art, rel2, rel2, nom, appos, suite, capital_rel, imbrique, vide]),
    tirer_nom(Pool, N1), tirer_nom(Pool, N2), N1 \== N2,
    liens_rc(Ls), random_member(Lien, Ls), communs(Cs), random_member(C, Cs), random_member(C2, Cs),
    adjectifs_majuscules(As), random_member(Adj, As),
    segment(T, N1, N2, Lien, C, C2, Adj, Seg).
tirer_nom(Pool, N) :- ( proba(0.35) -> noms_partages(Ps), random_member(N, Ps) ; random_member(N, Pool) ).
mots_de(Atom, Ws) :- atomic_list_concat(Ws, ' ', Atom).
segment(rel, N1, _, Lien, C, _, _, seg(Ws, [N1], [N1])) :- mots_de(N1, Ns), append([the, C, Lien], Ns, Ws).
segment(rel_art, N1, _, Lien, C, _, _, seg(Ws, [N1], [N1])) :-             % A4 : « the king of the Franks » : l'article après le lien
    mots_de(N1, Ns), random_member(Art, [the, le, la, les, 'l\'', 'l’']), append([the, C, Lien, Art], Ns, Ws).
segment(rel2, N1, N2, Lien, C, C2, _, seg(Ws, [N1, N2], [N1, N2])) :-       % v3 (D-c) : deux compléments de relation (le rang compte) ; « with » ne coupe pas le segment (« and » le couperait)
    mots_de(N1, A), mots_de(N2, B), append([the, C, Lien|A], [with, the, C2, Lien|B], Ws).
segment(nom, N1, _, _, _, _, _, seg(Ns, [], [N1])) :- mots_de(N1, Ns).
segment(appos, N1, _, _, C, _, _, seg(Ws, [], [N1])) :- mots_de(N1, Ns), append([the, C], Ns, Ws).
segment(suite, N1, N2, _, _, _, _, seg(Ws, [], [Suite])) :-             % « N1 of N2 » : un seul nom (la jointure par « of »), aucun complément
    mots_de(N1, A), mots_de(N2, B), append(A, [of|B], Ws), atomic_list_concat([N1, of, N2], ' ', Suite).
segment(capital_rel, N1, _, Lien, C, _, Adj, seg(Ws, [N1], [Adj, N1])) :- mots_de(N1, Ns), append([the, Adj, C, Lien], Ns, Ws).
segment(imbrique, N1, _, Lien, C, C2, _, seg(Ws, [N1], [N1])) :- mots_de(N1, Ns), append([the, C, of, C2, Lien], Ns, Ws).
segment(vide, _, _, _, C, _, _, seg([the, C], [], [])).
% (les modèles de segment fr : le même, avec un lien français et un déterminant français)

% le cas : notation, libellés en/fr (texte, marques), mots clés, informations de l'oracle
tirer_cas(cas(N, Kn, Labs, Kws, Compl, VarEn, KwFr)) :-
    noms_kn(Kns), random_member(Kn1, Kns),
    (   proba(0.12) -> N = '46C13', Kn = none                                          % A2 : sans nom de notation, ni R-C ni R-K
    ;   Kn = Kn1, atomic_list_concat(['11H(', Kn, ')'], N) ),
    noms_en(PEn0), noms_fr(PFr0),
    % D-c : une fois sur trois, le complément d'un des deux libellés est tiré parmi les noms protégés par la règle 2 pour ce Kn (l'autre libellé reste libre) : la traduction à rang égal est exercée
    (   Kn \== none, proba(0.35) -> pool_protege(Kn, Pr), random_member(Cote, [en, fr]),
        ( Cote == en -> PEn = Pr, PFr = PFr0 ; PEn = PEn0, PFr = Pr )
    ;   PEn = PEn0, PFr = PFr0 ),
    tirer_segment(PEn, seg(WEn, CEn, NEn)), tirer_segment(PFr, seg(WFr0, CFr, NFr)),
    adapter_fr(WFr0, WFr),
    maplist(cle, NEn, KEn), maplist(cle, NFr, KFr), \+ ( member(K1, KEn), memberchk(K1, KFr) ),      % aucune clé commune aux deux libellés
    tirer_queue(QEn), tirer_queue(QFr),
    append(WEn, QEn, TEn), append(WFr, QFr, TFr),
    atomic_list_concat(TEn, ' ', TexteEn), atomic_list_concat(TFr, ' ', TexteFr),
    noms_variantes(Vs),
    % la variante du libellé anglais : une variante neuve (réservoir disjoint), ou (A1) la surface d'un complément du libellé anglais : la clé du complément reste alors dans la liste anglaise
    (   proba(0.25), CEn = [C|_] -> V = C, VarEn = [KC], cle(C, KC), atom_string(V, VS), MsEn = [variante(VS)]
    ;   proba(0.3) -> random_member(V, Vs), atom_string(V, VS), MsEn = [variante(VS)], VarEn = []
    ;   MsEn = [], VarEn = [] ),
    Labs = [lab(en, TexteEn, MsEn), lab(fr, TexteFr, [])],
    tirer_mots_cles(Kn, Kws0), ajouter_kw_non_saint(Kn, Kws0, Kws), KwFr = [],
    tetes_toutes(en, Kws, TKe), tetes_toutes(fr, Kws, TKf), append([KEn, KFr], KNoms),               % aucune clé de nom du libellé n'est aussi la clé d'un mot clé (quel que soit son rôle)
    \+ ( member(K2, KNoms), ( memberchk(K2, TKe) ; memberchk(K2, TKf) ) ),
    Compl = compl(CEn, CFr).
% v3 : `\+ ambigu_dd(Kn, Kws)` écartait le cas de D-d que la v3 ne tranchait pas (une forme de Kn et exactement une autre personne) ; v4 (§ 7) : D-d à la lettre : plus d'écart, l'oracle l'exerce.
% les noms des réservoirs que la règle 2 protège pour ce Kn (égal, mot commun de 4 lettres, ou D-a) ; au moins deux, sinon le réservoir ordinaire
pool_protege(Kn, Pool) :-
    noms_en(A), noms_fr(B), noms_partages(C), append([A, B, C], Tous0), sort(Tous0, Tous), cle(Kn, KnK),
    findall(N, ( member(N, Tous), cle(N, K), exception_rc(K, KnK) ), Pool0),
    (   sub_atom(Kn, _, _, _, ' & ') -> Propres = []
    ;   sub_atom(Kn, _, _, _, ',') -> Propres = []                                 % v4 : les noms à virgule n'ont pas de surface « titrée » simple
    ;   atomic_list_concat(Ws, ' ', Kn), maplist(titre_mot, Ws, Ts), atomic_list_concat(Ts, ' ', T1), atom_concat(T1, ' Magnus', T2), Propres = [T1, T2] ),
    append(Pool0, Propres, Pool1), sort(Pool1, Pool),
    length(Pool, L), L >= 2, !.
pool_protege(_, Pool) :- noms_en(A), noms_partages(C), append(A, C, Pool).
% la queue : après la virgule, hors du premier segment (jamais lue)
tirer_queue(Q) :- random_member(Q, [[], [',', husband, of, 'Zebedee', ';'], [',', the, friend, of, 'Salome'], [';', 'Gabriel']]).
% le segment français : le déterminant et les mots communs restent ceux du réservoir (le lecteur ne les lit pas) ; les liens sont les mêmes
adapter_fr(W, W).
% les mots clés d'un cas : mêmes personnes dans les deux langues (mode les_deux), ou une seule langue (en, fr)
% (la couverture du cas « une forme de Kn et exactement une autre personne » (D-d à la lettre) est rare dans un tirage libre : une fois sur huit, le cas est construit : une forme de Kn
% (au sens de D-a, par la même fonction de l'oracle) et une personne qui n'en est pas une ; sans cela, une graine variable pouvait ne jamais l'exercer et le garde de couverture échouait.)
tirer_mots_cles(Kn, Kws) :-
    personnes_mots_cles(Pool),
    (   Kn \== none, proba(0.125), cle(Kn, KnK),
        findall(P, ( member(P, Pool), P = E-_, cle(E, KE), forme_de_kn(KE, KnK) ), Formes), Formes \== [],
        findall(P, ( member(P, Pool), P = E-_, cle(E, KE), \+ forme_de_kn(KE, KnK) ), NonFormes)
    ->  random_member(F1, Formes), random_member(A1, NonFormes), Ps = [F1, A1]
    ;   random_between(0, 4, K),
        findall(P, ( between(1, K, _), random_member(P, Pool) ), Ps0), sort(Ps0, Ps) ),
    random_member(Mode, [les_deux, les_deux, en, fr]),
    findall(kw(en, Mc), ( member(E-_, Ps), ( Mode == fr -> fail ; titre_saint(E, Mc) ) ), KwEn0),
    findall(kw(fr, Mc), ( member(_-F, Ps), ( Mode == en -> fail ; titre_saint(F, Mc) ) ), KwFr0),
    % A3 précisé : des mots clés dont le rôle n'est pas le titre de saint : ils ne comptent pas, ils ne sont jamais retirés
    personnes_autres_roles(Autres), random_between(0, 2, KA), findall(A, ( between(1, KA, _), random_member(A, Autres) ), As0), sort(As0, As),
    findall(kw(en, Mc), ( member(T-R, As), format(atom(Mc), '~w (~w)', [T, R]) ), KwEnA),
    ( proba(0.5) -> KwEn = [kw(en, lion)|KwEn0] ; KwEn = KwEn0 ), ( proba(0.5) -> KwFr = [kw(fr, lion)|KwFr0] ; KwFr = KwFr0 ),
    append([KwEn, KwEnA, KwFr], Kws).
% A3 précisé : un mot clé dont le rôle n'est pas un titre de saint mais dont la tête contient Kn (« Olaf II (King) » pour OLAF) : admis comme avant, jamais compté, jamais retiré
ajouter_kw_non_saint(none, Kws, Kws) :- !.
ajouter_kw_non_saint(Kn, Kws0, Kws) :-
    (   \+ sub_atom(Kn, _, _, _, ' & '), \+ sub_atom(Kn, _, _, _, ','), proba(0.35)
    ->  roles_autres_liste(Rs), random_member(R, Rs), atomic_list_concat(Ws, ' ', Kn), maplist(titre_mot, Ws, Ts), atomic_list_concat(Ts, ' ', T),
        format(atom(Mc), '~w II (~w)', [T, R]), Kws = [kw(en, Mc)|Kws0]
    ;   Kws = Kws0 ).
roles_autres_liste(['King', order, 'Virgin', river, 'Mount', 'Emperor']).
titre_mot(W, T) :- downcase_atom(W, D), sub_atom(D, 0, 1, _, I), sub_atom(D, 1, _, 0, R), upcase_atom(I, IU), atom_concat(IU, R, T).
% « Nom (St.) » : les six variantes du titre de saint (A3 précisé)
titre_saint(Nom, Mc) :- roles_saint_en(Rs), random_member(R, Rs), format(atom(Mc), '~w (~w)', [Nom, R]).

% --- l'oracle ---------------------------------------------------------------------------------------------------------------

cle(Surface, K) :- raisonnement:normaliser_nom(Surface, K).
% v3 : les mots d'une clé = séparation sur les espaces seuls. v4 (§ 7) : sur les espaces ET la ponctuation (virgule, point, parenthèse) : `BRUTUS, D.J.` a pour mots BRUTUS, D, J.
% (Les mots clés du générateur n'ont aucune ponctuation de ce genre : la séparation ne change que les comparaisons avec Kn.)
mots_cle(K, Ws) :-
    atom_codes(K, Cs), maplist(sep_en_espace, Cs, Cs1), atom_codes(A, Cs1), atomic_list_concat(Ws0, ' ', A), exclude(==(''), Ws0, Ws).
sep_en_espace(C, 0' ) :- memberchk(C, [0',, 0'., 0'(, 0')]), !.
sep_en_espace(C, C).
partage4(K1, K2) :- mots_cle(K1, A), mots_cle(K2, B), member(X, A), atom_length(X, Lg), Lg >= 4, memberchk(X, B), !.
exception_rc(K, Kn) :- ( K == Kn -> true ; partage4(K, Kn) -> true ; prefixe_da(K, Kn) ).
% D-a (§ 5) : les premiers mots de K et de Kn ont un préfixe commun d'au moins 4 lettres, couvrant au moins (la longueur du plus court - 2)
prefixe_da(K, Kn) :-
    mots_cle(K, [A|_]), mots_cle(Kn, [B|_]),                      % v3 : atomic_list_concat([A|_], ' ', K) (espaces seuls) ; v4 : les mots de la § 7
    atom_codes(A, As), atom_codes(B, Bs), prefixe_long(As, Bs, P), P >= 4,
    atom_length(A, LA), atom_length(B, LB), Min is min(LA, LB), P >= Min - 2.
prefixe_long([X|Xs], [X|Ys], P) :- !, prefixe_long(Xs, Ys, P0), P is P0 + 1.
prefixe_long(_, _, 0).
est_paire(Kn) :- sub_atom(Kn, _, _, _, ' & ').

% A3 précisé (§ 6) : la tête d'un mot clé « Nom (Rôle) » ne compte que si le rôle est le titre de saint (St, St., Ste, Ste., Sts, Sts.)
role_saint(R) :- memberchk(R, ['St', 'St.', 'Ste', 'Ste.', 'Sts', 'Sts.', 'Saint', 'San', 'Santa']).         % v4 : + Saint, San, Santa (§ 7, A3)
tetes(Lang, Kws, Ks) :-
    findall(K, ( member(kw(Lang, Mc), Kws), sub_atom(Mc, B, _, _, ' ('), sub_atom(Mc, 0, B, _, T), B2 is B + 2, sub_atom(Mc, B2, _, 1, R), sub_atom(Mc, _, 1, 0, ')'),
                 role_saint(R), cle(T, K) ), Ks0), sort(Ks0, Ks).
% toutes les têtes, quel que soit le rôle (pour vérifier qu'aucune clé de nom n'en est aussi une)
tetes_toutes(Lang, Kws, Ks) :- findall(K, ( member(kw(Lang, Mc), Kws), sub_atom(Mc, B, _, _, ' ('), sub_atom(Mc, 0, B, _, T), cle(T, K) ), Ks0), sort(Ks0, Ks).
deux_personnes(Ks) :- member(A, Ks), member(B, Ks), A @< B, \+ partage4(A, B), !.

% D-d (§ 6) : une tête qui est une forme de Kn au sens de D-a n'est pas une autre personne et n'est jamais retirée par R-K
forme_de_kn(K, Kn) :- prefixe_da(K, Kn).
% v3 : `ambigu_dd/2` (le cas de D-d non tranché : une forme de Kn et exactement une autre personne) écartait des cas du générateur ; supprimé en v4 (D-d à la lettre, § 7).

% les clés des compléments de chaque libellé et leur protection : D-c (§ 6) : à nombre égal de compléments, le complément de rang i est protégé si celui de rang i de l'autre libellé l'est
cles_de_surfaces(Ss, Ks) :- maplist(cle, Ss, Ks).
protection_dc(Kn, KEn, KFr, PEn, PFr, DcSeulEn, DcSeulFr) :-
    maplist(protege_seul(Kn), KEn, SEn), maplist(protege_seul(Kn), KFr, SFr),
    (   length(KEn, L), length(KFr, L)
    ->  maplist(ou_vis_a_vis, SEn, SFr, PEn), maplist(ou_vis_a_vis, SFr, SEn, PFr)
    ;   PEn = SEn, PFr = SFr ),
    findall(K, ( nth1(I, KEn, K), nth1(I, PEn, true), nth1(I, SEn, false) ), DcSeulEn),
    findall(K, ( nth1(I, KFr, K), nth1(I, PFr, true), nth1(I, SFr, false) ), DcSeulFr).
protege_seul(Kn, K, B) :- ( exception_rc(K, Kn) -> B = true ; B = false ).
ou_vis_a_vis(A, B, C) :- ( ( A == true ; B == true ) -> C = true ; C = false ).

% le retrait que la spécification prescrit, pour le cas : (compléments non protégés) ∪ (mots clés d'une langue à plusieurs personnes, hors paire, hors formes de Kn)
a_retirer(cas(_, none, _, _, _, _, _), []) :- !.                  % A2 : sans nom de notation, rien n'est retiré
a_retirer(cas(_, Kn0, _, Kws, compl(CEn, CFr), _, _), Retire) :-
    cle(Kn0, Kn),
    cles_de_surfaces(CEn, KEn), cles_de_surfaces(CFr, KFr),
    protection_dc(Kn, KEn, KFr, PEn, PFr, DcEn, DcFr),
    (   ( DcEn \== [] ; DcFr \== [] ) -> compter(lot1_dc_actif) ; true ),
    % v4 : un complément n'est protégé que par la séparation sur la ponctuation (Kn à virgule, mot commun BRUTUS) : le cas exerce la § 7
    (   \+ \+ ( sub_atom(Kn, _, _, _, ','), append(KEn, KFr, KTous), member(Kp, KTous), Kp \== Kn, exception_rc(Kp, Kn) ) -> compter(lot1_ponct_actif) ; true ),
    findall(K, ( nth1(I, KEn, K), nth1(I, PEn, false) ), RCen), findall(K, ( nth1(I, KFr, K), nth1(I, PFr, false) ), RCfr),
    append(RCen, RCfr, RC),
    tetes(en, Kws, Ten), tetes(fr, Kws, Tfr),
    (   est_paire(Kn) -> RK = []
    ;   findall(K, ( member(Ks, [Ten, Tfr]), member(K, Ks), forme_de_kn(K, Kn) ), Formes),
        ( Formes \== [] -> compter(lot1_dd_actif) ; true ),
        % v4 : le cas que la v3 écartait (une forme de Kn et exactement UNE autre personne : D-d à la lettre, l'autre reste)
        (   \+ \+ ( Formes \== [], member(Kx, [Ten, Tfr]), exclude({Kn}/[K]>>forme_de_kn(K, Kn), Kx, Au), Au \== [], \+ deux_personnes(Au) ) -> compter(lot1_dd_une_autre) ; true ),
        findall(T, ( member(Ks, [Ten, Tfr]), exclude({Kn}/[K]>>forme_de_kn(K, Kn), Ks, Autres), deux_personnes(Autres), member(T, Autres) ), Vus),     % clés des langues « à plusieurs personnes »
        findall(T, ( member(Ks, [Ten, Tfr]), exclude({Kn}/[K]>>forme_de_kn(K, Kn), Ks, Autres), \+ deux_personnes(Autres), member(T, Autres) ), Gardees0),  % celles des langues « à une personne » restent
        append(Gardees0, Formes, Gardees),                                                                                                               % … et les formes de Kn : jamais retirées
        subtract(Vus, Gardees, RK)
    ),
    append(RC, RK, R0), sort(R0, Retire).
% v3 : `dc_ambigus/3` (les clés protégées par D-c seulement, lues dans la liste de l'AUTRE langue : non comparées) ; supprimé en v4 (D-c symétrique, § 7).

installer_cas(cas(N, _, Labs, Kws, _, _, _)) :- etat(N, Labs, Kws).

% les propriétés d'un cas (la liste après est celle de `definitions:conditions`, la liste avant celle de l'état figé)
verifier_cas(Cas) :-
    Cas = cas(N, Kn0, _, _, _, VarEn, _), ( Kn0 == none -> Kn = none ; cle(Kn0, Kn) ),
    installer_cas(Cas),
    a_retirer(Cas, Retire0),               % v3 : dc_ambigus(Cas, AmbEn, AmbFr) ; v4 : D-c symétrique, les clés protégées par D-c sont comparées dans les deux listes
    forall(( member(L, [en, fr]), avant(N, L, Av), apres(N, L, Ap), \+ ( Av == '$sans_liste', Ap == '$sans_liste' ) ),     % (pas de liste de noms ni avant ni après : rien à comparer)
           (   (   is_list(Av), is_list(Ap) -> true ; throw(cas_sans_liste(N, L, Av, Ap)) ),
               % l'oracle (A1, retrait par source) : la clé d'un complément retiré reste si une autre source l'apporte : ici la variante du libellé anglais (liste
               % anglaise) ; pour la liste française, la spécification ne dit pas si la variante du libellé anglais y entre : cette clé n'est pas comparée
               subtract(Retire0, [Kn], Retire1),
               (   L == en -> subtract(Retire1, VarEn, Retire) ; Retire = Retire1 ),
               subtract(Av, Retire, Attendu0),
               (   L == fr -> subtract(Attendu0, VarEn, Attendu1), subtract(Ap, VarEn, Ap0) ; Attendu1 = Attendu0, Ap0 = Ap ),
               Attendu = Attendu1, Ap1 = Ap0,
               (   meme_ensemble(Ap1, Attendu) -> true ; throw(ecart_oracle(N, L, avant(Av), apres(Ap), attendu(Attendu))) ),
               % I-D2-1
               (   subset(Ap, Av) -> true ; throw(i_d2_1(N, L, Av, Ap)) ),
               % I-D2-2
               (   ( \+ memberchk(Kn, Av) ; memberchk(Kn, Ap) ) -> true ; throw(i_d2_2(N, L, Kn, Av, Ap)) ),
               % I-D2-3
               (   ( Av == [] ; Ap \== [] ) -> true ; throw(i_d2_3(N, L, Av, Ap)) ),
               % couverture : combien de listes l'oracle fait réellement changer
               (   Av \== Ap -> compter(lot1_listes_changees) ; true ) )).
compter(Cle) :- ( nb_current(Cle, K) -> true ; K = 0 ), K1 is K + 1, nb_setval(Cle, K1).

essai_cas(Cas) :- catch(( verifier_cas(Cas) -> true ; throw(echec_sans_motif) ), E, ( format(user_error, "cas ~q~n  ~q~n", [Cas, E]), fail )).

generer_cas(Graine, N) :-
    set_random(seed(Graine)),
    format(user_error, "test_lot1_noms_spec : D2, graine ~d, ~d cas~n", [Graine, N]),
    nb_setval(lot1_listes_changees, 0), nb_setval(lot1_dc_actif, 0), nb_setval(lot1_dd_actif, 0), nb_setval(lot1_ponct_actif, 0), nb_setval(lot1_dd_une_autre, 0),
    forall(between(1, N, I), ( tirer_cas_valide(Cas) -> ( essai_cas(Cas) -> true ; format(user_error, "échec au cas ~d (graine ~d)~n", [I, Graine]), fail ) ; true )),
    nb_getval(lot1_listes_changees, Ch), format(user_error, "  listes que l'oracle fait changer : ~d sur ~d~n", [Ch, 2 * N]),
    % le générateur n'est pas vide : au moins une liste sur dix change (sinon l'égalité à l'oracle ne prouverait presque rien)
    nb_getval(lot1_dc_actif, Dc), nb_getval(lot1_dd_actif, Dd),
    nb_getval(lot1_ponct_actif, Po), nb_getval(lot1_dd_une_autre, Du),
    format(user_error, "  dont D-d avec une forme de Kn et une seule autre personne (cas que la v3 écartait) : ~d~n", [Du]),
    format(user_error, "  cas où D-c protège une clé que R-C retirerait : ~d ; cas avec une forme de Kn parmi les mots clés (D-d) : ~d ; cas d'un Kn à ponctuation (§ 7) : ~d~n", [Dc, Dd, Po]),
    (   N < 50 -> true ; Ch * 10 >= 2 * N -> true ; format(user_error, "  générateur trop pauvre : ~d listes changées sur ~d~n", [Ch, 2 * N]), fail ),
    (   N < 200 -> true ; Dc >= 3, Dd >= 3, Po >= 3, Du >= 1 -> true ; format(user_error, "  générateur trop pauvre pour D-c / D-d / § 7 : ~d, ~d, ~d~n", [Dc, Dd, Po]), fail ).
tirer_cas_valide(Cas) :- repeat, ( catch(tirer_cas(Cas), _, fail) -> ! ).

:- begin_tests(d2_invariants).
test(graine_fixee) :- graine_fixee(G), nombre_de_cas(300, N), generer_cas(G, N).
test(graine_variable) :- graine_variable(G), nombre_de_cas(300, N), generer_cas(G, N).
% un cas écrit à la main qui exerce toutes les sources à la fois (contre-épreuve de l'oracle : il retire exactement ce que la spécification dit)
test(oracle_sur_cas_complet) :-
    N = '11H(PETER OF ALCANTARA)',
    etat(N, [lab(en, 'the disciple of Peter , Franciscan', [variante("Hieronymus")]), lab(fr, 'le disciple de Zacharie , franciscain', [])],
         [kw(en, 'Achatius (St.)'), kw(en, 'Barbara (St.)'), kw(fr, 'Acace (St)')]),
    avant(N, en, Av), apres(N, en, Ap), avant(N, fr, Avf), apres(N, fr, Apf),
    % v2 : ZACHARIE (complément du libellé français) était retiré et la liste anglaise attendue ['PETER OF ALCANTARA', 'PETER', 'HIERONYMUS', 'ACACE'].
    % v3 (D-c) : les deux libellés ont un complément (Peter ; Zacharie), celui du libellé anglais est protégé (mot commun PETER) : ZACHARIE, sa traduction à rang égal, l'est aussi
    % dans la liste française (le libellé est le sien). Dans la liste anglaise, ZACHARIE vient de l'autre langue : v3 : lecture non tranchée, non comparé ; v4 (D-c symétrique) : gardé aussi.
    assertion(memberchk('ZACHARIE', Avf)), assertion(memberchk('ZACHARIE', Apf)),
    assertion(memberchk('ZACHARIE', Ap)),
    assertion(subtract(Av, ['ACHATIUS', 'BARBARA'], Ap)),
    assertion(meme_ensemble(Ap, ['PETER OF ALCANTARA', 'PETER', 'HIERONYMUS', 'ACACE', 'ZACHARIE'])).
:- end_tests(d2_invariants).

% I-D2-4 : les autres types ne changent pas (classe et attribut, exercés sur les mêmes fixtures lexicales)
:- begin_tests(d2_hors_individu).
test(classe_inchangee) :-
    etat('11H', [lab(en, 'beasts of prey', [])], []),
    Ph = [phrase([mot(1, beasts, beast, 'NOUN', [], 0, root, 0, 6), mot(2, of, of, 'ADP', [], 3, case, 7, 9), mot(3, prey, prey, 'NOUN', [], 1, nmod, 10, 14)])],
    nb_setval(definitions_langue, en),
    definitions:conditions(classe, '11H', en, 'beasts of prey', Ph, [], A),
    definitions_avant_lot1:conditions(classe, '11H', en, 'beasts of prey', Ph, [], B),
    assertion(A == B).
test(attribut_inchange) :-
    etat('11H', [lab(en, 'attributes of Peter : keys', [])], []),
    Ph = [phrase([mot(1, attributes, attribute, 'NOUN', [], 0, root, 0, 10), mot(2, of, of, 'ADP', [], 3, case, 11, 13), mot(3, 'Peter', 'Peter', 'PROPN', [], 1, nmod, 14, 19),
                  mot(4, ':', ':', 'PUNCT', [], 5, punct, 20, 21), mot(5, keys, key, 'NOUN', [], 1, appos, 22, 26)])],
    nb_setval(definitions_langue, en),
    definitions:conditions(attribut, '11H(PETER)1', en, 'attributes of Peter : keys', Ph, [], A),
    definitions_avant_lot1:conditions(attribut, '11H(PETER)1', en, 'attributes of Peter : keys', Ph, [], B),
    assertion(A == B).
test(rubrique_inchangee) :-
    nb_setval(definitions_langue, en),
    definitions:conditions(rubrique, '1', en, x, [], [], A), definitions_avant_lot1:conditions(rubrique, '1', en, x, [], [], B), assertion(A == B).
:- end_tests(d2_hors_individu).
