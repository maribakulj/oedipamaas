/*  Ce que le texte figure et ce qu'il ne fait que mentionner : les règles F1 à F5 (docs/FIGURATION_ET_MENTION.md, 1.4),
    écrites d'après la seule spécification, avant et sans l'implémentation. Les analyses en dépendances sont faites à la
    main (sans analyseur) et le K est minuscule (synsets injectés), comme tests/plunit/test_surete_lecteur.pl. Toutes
    les phrases sont inventées.

    Interface (fixée par le contrat) : l'option figuration(Regles) de interpretation:interpreter/7, Regles ⊆
    [f1, f2, f3, f4, f5], sur le chemin du noyau (ancrage(par_construction), recit_rapporte(true)) ; la ressource est le
    module figuration_lexique, ses racines les faits figuration_lexique:racine_figuration(Classe, Synset).

    Statuts (§ 1) : figuré = portee represente, modalite affirme (inchangé) ; œuvre = portee non_ancre quand une règle
    le reconnaît (1.5), la trace gardant `oeuvre` (portee oeuvre : seulement posée par le lecteur de base) ; mentionné =
    portee source ; nié ou caché, supposé = modalite non_affirme. La polarité reste celle du lecteur. La section
    « Spécification 1.5 », en fin de fichier, vérifie l'invariant I-RETRAIT (§ 1 et § 4), dont : aucune assertion de
    polarité neg n'est réécrite, et les appuis positifs et négatifs après les règles sont inclus dans ceux d'avant (un
    appui négatif disparaît quand son porteur n'est plus présent).

    La version 1.1 tranche les ambiguïtés A1 à A3 et A5 à A12 relevées sur la 1.0. Restent SANS test (deux attentes
    contraires sont défendables, ou la phrase qui le provoquerait ne l'isole pas) :
      A4  sujet d'une représentation au passif (« a woodcut is shown on a wall ») : « la fonction de sujet » ;
      B1  l'exception de la représentation pour une tête de statut F2 (« the view of a harbour » sans antécédent sous
          [f2, f3]) : le complément partage le statut F2 (puce 1), ou la tête n'est ni « figurée ni de l'œuvre » ;
      B2  (tranché par la 1.4 : « tous les sens » ; testé) ; reste le « sens retenu » par la sélection, non
          reproductible à la main ;
      B3  la coréférence de F5 par le seul fait coref (apposition, attribut), sans même nom ni même lemme : l'apposé d'un
          complément supposé est-il « figuré par ailleurs » ? ;
      B4  l'amod nominalisé d'un nom de texte (pas d'analyse à la main sûre) ;
      B5  F3, puce 1 (partage du statut de l'œuvre) : la spécification n'y filtre pas les prépositions ; noté pour la
          suite ;
      B6  « is lost » analysé comme passif du verbe « lose » (VERB) : la 1.2 retire le verbe de la classe mais garde
          l'adjectif « lost » ; seules les analyses adjectivales et les emplois actifs du verbe sont testés ;
      B7  1.4, à décider : les exemples « the abbot's chair », « une salve d'honneur », « une rage de dents » (supposés)
          contre l'attestation d'événement de F5 (« noun.act », « noun.event » ou der/4 vers un verbe, « il suffit d'un
          sens »). Dans WordNet 3.0, « chair » a un sens noun.act (100598056, professorship) et un der/4 vers le verbe
          « chair » (110468962), « salvo » des sens noun.act et noun.event, « rage » un der/4 vers « rage » : la règle
          littérale atteste ces trois exemples. Le K jouet ne donne à ces trois têtes NI sens d'action NI der/4, pour
          tester la clause « sans aucune de ces attestations ». La contradiction n'est pas testée.
          Fait observé, non testé : « the abbot's chair », « la salve d'honneur », « la rage de dents » ne sont PAS
          supposés avec le vrai WordNet (sens d'action ou dérivation).
      B8  1.5 : une tête niée de statut œuvre ou de texte, à complément positif : « les règles ne réécrivent pas une
          assertion de polarite neg » ne dit pas si le complément positif en partage encore le statut. Non testé.

    Graines du générateur : 20261225 (fixée) et OEDIPAMAAS_GRAINE_FIGURATION (7 par défaut), affichées.  */
:- use_module('../../oedipamaas/socle/interpretation').
:- use_module('../../oedipamaas/socle/assertions', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(solution_sequences)).
:- use_module(library(prolog_wrap)).
:- discontiguous n/5, cas/4, vb/5.
:- encoding(utf8).

% la ressource de la spécification (§ 3), quand elle existe ; sinon les tests des règles échouent (attendu)
:- prolog_load_context(directory, D),
   atomic_list_concat([D, '/../../oedipamaas/k/figuration_lexique.pl'], F),
   (   exists_file(F) -> use_module(F, []) ; true ).
:- (   predicate_property(figuration_lexique:racine_figuration(_, _), defined) -> true
   ;   dynamic(figuration_lexique:racine_figuration/2)
   ).

:- dynamic wordnet:s/6, wordnet:hyp/2, wordnet:ins/2, wordnet:sim/2, wordnet:mp/2, wordnet:mm/2, wordnet:ms/2,
           wordnet:lexfile/2, wordnet:der/4, wordnet:per/4, ressources:wolf/2.

% ------------------------------------------------------------------------------------------------------------------
% le K minuscule : les racines des classes (§ 3), puis les mots. n(Synset, Fichier, Hyperonymes, MotsEn, MotsFr)

racine(support_ou_representation, 100000010).
racine(partie_de_l_oeuvre,        100000020).
racine(texte,                     100000030).
racine(contenant_ou_collection,   100000040).
racine(contenant_ou_collection,   100000041).
racine(contenant_ou_collection,   100000042).
racine(representer,               200000010).
% communiquer : « les verbes du fichier verb.communication » (§ 3), sans fermeture par troponymie (1.1) : chaque synset
% verb.communication du K est donc déclaré un à un (voir aussi racine_communiquer ci-dessous)
racine(communiquer,               S) :- vb(S, 'verb.communication', _, _, _).
racine(non_visible,               200000030).
racine(non_visible,               200000031).
racine(non_visible,               200000034).
racine(representer,               200000029).                             % « illustrate » : aussi verb.communication (A10)
racine(non_visible,               300000010).
racine(non_visible,               300000020).
racine(non_visible,               300000030).
racine(non_visible,               300000040).                             % « lost » (adjectif, 1.2)
% 1.4 : la sculpture et la statue (sous elle), le retable
racine(support_ou_representation, 100000050).
racine(support_ou_representation, 100000052).
% 1.4 : des verbes et adjectifs à deux sens, dont l'un seulement (gnaw, essuyer, faded) ou chacun (hide, obliterated) est
% non visible ; un nom à deux sens dont l'un seulement (column), ou chacun (bulletin), est de la classe texte
racine(non_visible,               200000036).
racine(non_visible,               200000051).
racine(non_visible,               200000053).
racine(non_visible,               300000050).
racine(non_visible,               300000051).
racine(non_visible,               300000052).

% les racines nominales
n(100000010, 'noun.artifact', [], [representation], ['représentation']).
n(100000020, 'noun.location', [], ['part of a picture'], []).
n(100000030, 'noun.communication', [], ['written communication'], []).
n(100000040, 'noun.artifact', [], [container], [contenant]).
n(100000041, 'noun.group', [], [collection], [collection]).
n(100000042, 'noun.quantity', [], ['definite quantity'], []).
% l'œuvre et son support
n(100000101, 'noun.artifact', [100000010], [painting, picture], [tableau]).
n(100000102, 'noun.artifact', [100000010], [woodcut, engraving], [gravure]).
n(100000103, 'noun.artifact', [100000010], [tapestry], [tapisserie]).
n(100000104, 'noun.artifact', [100000010], [portrait], [portrait]).
n(100000105, 'noun.artifact', [100000010], [view], [vue]).
n(100000106, 'noun.cognition', [], [view], [vue]).                        % « view » a aussi un sens hors de la classe
n(100000107, 'noun.artifact', [100000010], [frame], [cadre]).
n(100000108, 'noun.artifact', [100000010], [sheet], [feuille]).
% les parties de l'œuvre
n(100000111, 'noun.location', [100000020], [margin], [marge]).
n(100000112, 'noun.location', [100000020], [corner], [coin]).
% 1.2 : des noms qui ont AUSSI un sens de la classe (sens ajoutés au K pour que le possessif seul décide)
n(100000109, 'noun.artifact', [100000010], [study], ['étude']).
n(100000113, 'noun.location', [100000020], [shoulder], ['épaule']).
n(100000226, 'noun.body', [], [shoulder], ['épaule']).
n(100000335, 'noun.artifact', [], [study], ['étude']).
n(100000211, 'noun.person', [], [shepherd], [berger]).
n(100000212, 'noun.person', [], [guard], [garde]).
n(100000418, 'noun.animal', [], [lamb], [agneau]).
n(100000419, 'noun.object', [], [part], [partie]).
% les textes
n(100000121, 'noun.communication', [100000030], [note], [note]).
n(100000122, 'noun.communication', [100000030], [manual], [manuel]).
n(100000123, 'noun.communication', [100000030], [scroll], [rouleau]).
n(100000124, 'noun.communication', [100000030], [caption], ['légende']).
n(100000125, 'noun.communication', [100000030], [label], ['étiquette']).
% contenants et collections
n(100000131, 'noun.artifact', [100000040], [basket], [panier]).
n(100000132, 'noun.group', [100000041], [group], [groupe]).
n(100000133, 'noun.group', [100000041], [bunch, bouquet], [bouquet]).
n(100000134, 'noun.artifact', [100000040], [bag], [sac]).
% personnes (noun.person) et parties du corps (noun.body)
n(100000201, 'noun.person', [], [woman, lady], [femme, dame]).
n(100000202, 'noun.person', [], [man], [homme]).
n(100000203, 'noun.person', [], [abbot], ['abbé']).
n(100000204, 'noun.person', [], [monk], [moine]).
n(100000205, 'noun.person', [], [angel], [ange]).
n(100000206, 'noun.person', [], [herald], ['héraut']).
n(100000207, 'noun.person', [], [boy], ['garçon']).
n(100000208, 'noun.person', [], [saint], [saint]).
n(100000209, 'noun.person', [], [sister], ['sœur']).
n(100000210, 'noun.person', [], [donor], [donateur]).
n(100000221, 'noun.body', [], [face], [visage]).
n(100000222, 'noun.body', [], [beard], [barbe]).
n(100000223, 'noun.body', [], [hand], [main]).
n(100000224, 'noun.body', [], [tooth], [dent]).
n(100000225, 'noun.communication', [100000030], [hand], [main]).          % « hand » a aussi un sens d'écriture (§ 2)
% le reste
n(100000301, 'noun.artifact', [], [ship], [navire]).
n(100000302, 'noun.artifact', [], [wall], [mur]).
n(100000303, 'noun.artifact', [], [table], [table]).
n(100000304, 'noun.artifact', [], [door], [porte]).
n(100000305, 'noun.artifact', [], [chair], [chaise]).
n(100000306, 'noun.artifact', [], [key], [clef]).
n(100000307, 'noun.artifact', [], [sleeve], [manche]).
n(100000308, 'noun.artifact', [], [dagger], [dague]).
n(100000309, 'noun.artifact', [], [book], [livre]).
n(100000310, 'noun.communication', [100000030], [ledger], [registre]).
n(100000311, 'noun.communication', [100000030], [primer], ['abécédaire']).
n(100000312, 'noun.artifact', [], [wheel], [roue]).
n(100000313, 'noun.artifact', [], [cart], [charrette]).
n(100000314, 'noun.artifact', [], [lantern], [lanterne]).
n(100000315, 'noun.artifact', [], [coin], ['pièce']).
n(100000316, 'noun.artifact', [], [hat], [chapeau]).
n(100000317, 'noun.artifact', [], [letter], [lettre]).
n(100000318, 'noun.artifact', [], [signature], [signature]).
n(100000319, 'noun.artifact', [], [canvas], []).
n(100000320, 'noun.artifact', [100000010], [panel], [panneau]).          % « panneau peint » (§ 3)
n(100000321, 'noun.artifact', [], [bottle], [bouteille]).
n(100000330, 'noun.quantity', [100000042], [key], []).                    % « key » a aussi un sens de mesure (§ 6)
n(100000401, 'noun.location', [], [harbour], [port]).
n(100000402, 'noun.location', [], [garden], [jardin]).
n(100000403, 'noun.act', [], [hunt], [chasse]).
n(100000404, 'noun.act', [], [battle], [bataille]).
n(100000405, 'noun.act', [], [siege], ['siège']).
n(100000406, 'noun.artifact', [], [salvo], [salve]).                     % sans sens d'action : voir B7
n(100000407, 'noun.state', [], [rage], [rage]).
n(100000408, 'noun.attribute', [], [honour], [honneur]).
n(100000409, 'noun.object', [], [comet], ['comète']).
n(100000410, 'noun.phenomenon', [], [weather], [temps]).
n(100000411, 'noun.food', [], [apple], [pomme]).
n(100000412, 'noun.plant', [], [flower], [fleur]).
n(100000413, 'noun.animal', [], [dog], [chien]).
n(100000414, 'noun.animal', [], [heron], ['héron']).
n(100000415, 'noun.cognition', [], [falconry], [fauconnerie]).
n(100000416, 'noun.possession', [], [debt], [dette]).
n(100000417, 'noun.time', [], [date], [date]).

% 1.4
n(100000050, 'noun.artifact', [], [sculpture], [sculpture]).
n(100000051, 'noun.artifact', [100000050], [statue], [statue]).
n(100000052, 'noun.artifact', [], [altarpiece, reredos], [retable]).
n(100000114, 'noun.location', [100000020], [edge], [bord]).               % partie de l'œuvre ; a un der/4 vers un verbe
n(100000160, 'noun.artifact', [100000010], [plate], [planche]).
n(100000230, 'noun.person', [], [apostle], ['apôtre']).
n(100000231, 'noun.person', [], [virgin], [vierge]).
n(100000232, 'noun.person', [], ['Christ'], ['Christ']).
n(100000233, 'noun.person', [], [king], [roi]).
n(100000340, 'noun.artifact', [], [window], ['fenêtre']).
n(100000341, 'noun.artifact', [], [hall], [salle]).
n(100000342, 'noun.object', [], [water], [eau]).
n(100000343, 'noun.artifact', [], [temple], [temple]).
n(100000344, 'noun.animal', [], [bone], [os]).
n(100000345, 'noun.artifact', [], [tower], [tour]).
n(100000346, 'noun.communication', [100000030], [column], [colonne]).     % la rubrique
n(100000347, 'noun.artifact', [], [column], [colonne]).                   % le pilier : hors de la classe texte
n(100000348, 'noun.communication', [100000030], [bulletin], [bulletin]).
n(100000349, 'noun.communication', [100000030], [bulletin], [bulletin]).
n(100000430, 'noun.act', [], [baptism], ['baptême']).
n(100000431, 'noun.feeling', [], [adoration], [adoration]).               % ni act ni event : attesté par der/4
n(100000432, 'noun.event', [], [birth], [naissance]).
n(100000433, 'noun.act', [], [construction], [construction]).
n(100000434, 'noun.artifact', [], [construction], [construction]).        % un seul des deux sens est une action

% les verbes et les adjectifs
vb(200000010, 'verb.creation', [], [show, depict, represent, portray], [montrer, 'représenter', 'dépeindre']).
vb(200000020, 'verb.communication', [], [communicate], [communiquer]).
vb(200000021, 'verb.communication', [200000020], [mention], [mentionner]).
vb(200000022, 'verb.communication', [200000020], [speak], [parler]).
vb(200000023, 'verb.communication', [200000020], [announce], [annoncer]).
vb(200000024, 'verb.communication', [200000020], [write], ['écrire']).
vb(200000025, 'verb.creation', [], [write], ['écrire']).                  % « write » a aussi un sens hors de la classe
vb(200000026, 'verb.communication', [200000020], [name], [nommer]).
vb(200000027, 'verb.social', [], [name], [nommer]).                       % « name » a aussi un sens hors de la classe
vb(200000028, 'verb.contact', [], [cover], [couvrir]).                    % « couvert » n'est pas non visible (§ 2, F4)
vb(200000029, 'verb.communication', [], [illustrate], [illustrer]).       % représentation et communication (A10)
vb(200000030, 'verb.perception', [], [hide, conceal], [cacher]).
vb(200000031, 'verb.change', [], [erase, efface], [effacer]).
vb(200000032, 'verb.possession', [], [lose], [perdre]).
vb(200000033, 'verb.contact', [200000030], [bury], [enfouir]).           % troponyme de « hide »
vb(200000034, 'verb.motion', [], [disappear, vanish, leave], ['disparaître', partir, manquer]).   % sens de disparition
vb(200000035, 'verb.change', [200000034], [die], [mourir]).               % troponyme de « disappear »
% les autres verbes des phrases ont un sens, hors de la classe « communiquer » (aucun verbe sans sens : « tous ses
% sens » n'est pas vrai à vide)
vb(200000040, 'verb.stative', [],
   [hang, lie, sleep, sing, stand, hold, carry, return, pray, ask, read],
   [accrocher, pendre, reposer, poser, orner, tourmenter, retentir, prier, ignorer, dormir, porter, travailler, lire,
    rester]).
vb(200000036, 'verb.contact', [], [hide], [cacher]).                      % second sens de « hide », non visible aussi
vb(200000050, 'verb.consumption', [], [gnaw], [ronger]).
vb(200000051, 'verb.change', [], [gnaw], [ronger]).                       % le sens d'usure
vb(200000052, 'verb.contact', [], [wipe], [essuyer]).
vb(200000053, 'verb.change', [], [wipe], [essuyer]).                      % le sens d'effacement
vb(200000060, 'verb.emotion', [], [adore], [adorer]).
vb(200000061, 'verb.social', [], [edge, border], [border]).

adj(300000010, a, [illegible], [illisible]).
adj(300000011, s, [undecipherable], ['indéchiffrable']).                 % satellite de « illegible » (sim) : hors de la classe (1.3)
adj(300000020, a, [hidden], ['caché']).
adj(300000030, a, [invisible], [invisible]).
adj(300000035, a, [absent, missing], [absent]).                          % 1.4 : pas encore dans la ressource (§ 6)
adj(300000040, a, [lost], [perdu]).
adj(300000050, a, [faded], [fané]).                                       % sens de non-visibilité
adj(300000053, a, [faded], [fané]).                                       % autre sens : hors de la classe
adj(300000051, a, [obliterated], ['oblitéré']).                           % deux sens, tous deux de la classe
adj(300000052, a, [obliterated], ['oblitéré']).
adj(300000060, a, [sisterly], [fraternel]).

% le seul prédicat de préparation : il remplace les racines et les faits de K, et rend les racines d'avant
preparer_k(Avant) :-
    findall(C-S, figuration_lexique:racine_figuration(C, S), Avant),
    retractall(figuration_lexique:racine_figuration(_, _)),
    forall(racine(C, S), assertz(figuration_lexique:racine_figuration(C, S))),
    retractall(wordnet:s(_, _, _, _, _, _)), retractall(wordnet:hyp(_, _)), retractall(wordnet:ins(_, _)),
    retractall(wordnet:sim(_, _)), retractall(wordnet:mp(_, _)), retractall(wordnet:mm(_, _)),
    retractall(wordnet:ms(_, _)), retractall(wordnet:lexfile(_, _)), retractall(wordnet:der(_, _, _, _)),
    retractall(wordnet:per(_, _, _, _)), retractall(ressources:wolf(_, _)),
    forall(n(S, Lf, Hs, En, Fr), synset(S, n, Lf, Hs, En, Fr)),
    forall(vb(S, Lf, Hs, En, Fr), synset(S, v, Lf, Hs, En, Fr)),
    forall(adj(S, T, En, Fr), ( mots_de(S, T, En), forall(member(W, Fr), assertz(ressources:wolf(S, W))) )),
    assertz(wordnet:sim(300000010, 300000011)), assertz(wordnet:sim(300000011, 300000010)),
    % la méronymie de partie, dans le sens des données de WordNet : mp(Partie, Tout)
    assertz(wordnet:mp(100000312, 100000313)),
    % les liens dérivationnels (§ 2, F5, 1.4) : vers un verbe (adoration, edge : comme dans WordNet 3.0), vers un adjectif
    forall(member(N-V, [100000431-200000060, 100000114-200000061, 100000209-300000060]),
           ( assertz(wordnet:der(N, 1, V, 1)), assertz(wordnet:der(V, 1, N, 1)) )),
    abolish_all_tables.

synset(S, T, Lf, Hs, En, Fr) :-
    mots_de(S, T, En), assertz(wordnet:lexfile(S, Lf)),
    forall(member(H, Hs), assertz(wordnet:hyp(S, H))),
    forall(member(W, Fr), assertz(ressources:wolf(S, W))).
mots_de(S, T, En) :- forall(nth1(K, En, W), assertz(wordnet:s(S, K, W, T, 1, 0))).

restaurer_k(Avant) :-
    retractall(figuration_lexique:racine_figuration(_, _)),
    forall(member(C-S, Avant), assertz(figuration_lexique:racine_figuration(C, S))),
    abolish_all_tables.

% ------------------------------------------------------------------------------------------------------------------
% les analyses : w(Forme, Lemme, Catégorie, Traits, Tête, Relation) ; les positions sont calculées

phrases_de([], _, _, _, []).
phrases_de([Ws|Wss], Texte, P0, N, [phrase(Ms)|Ps]) :-
    mots(Ws, Texte, 1, P0, Ms, P1), phrases_de(Wss, Texte, P1, N, Ps).
mots([], _, _, P, [], P).
mots([w(Fo, Le, C, Tr, H, R)|Ws], Texte, I, P0, [mot(I, Fo, Le, C, Tr, H, R, D, F)|Ms], P) :-
    sub_atom(Texte, D, L, _, Fo), D >= P0, !, F is D + L, I1 is I + 1, mots(Ws, Texte, I1, F, Ms, P).

% lire(+Variante, +Cas, -Faits) : Variante : historique (interpreter/6, sans option) ; noyau (le chemin du noyau sans
% figuration) ; Regles (une liste : le chemin du noyau avec figuration(Regles))
lire(V, Id, Fs) :- cas(Id, La, Texte, Wss), !, lire_analyse(V, La, Texte, Wss, Fs).
lire_analyse(V, La, Texte, Wss, Fs) :-
    unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'), unsetenv('OEDIPAMAAS_ANCRAGE'),
    atom_string(Texte, Chaine),                 % le texte est une chaîne (docs/ASSERTIONS.md, « Termes »)
    phrases_de(Wss, Chaine, 0, _, Ps),
    lire_(V, La, Chaine, Ps, Fs0), !, Fs = Fs0.
lire_(historique, La, T, Ps, Fs) :- interpretation:interpreter(T, La, description, 0, Ps, Fs).
lire_(noyau, La, T, Ps, Fs) :-
    interpretation:interpreter(T, La, description, 0, Ps, Fs, [ancrage(par_construction), recit_rapporte(true)]).
lire_(Rs, La, T, Ps, Fs) :-
    is_list(Rs),
    interpretation:interpreter(T, La, description, 0, Ps, Fs,
                               [ancrage(par_construction), recit_rapporte(true), figuration(Rs)]).

toutes([f1, f2, f3, f4, f5]).

qualifs(Fs, A, q(Por, Mod, Pol)) :- memberchk(portee(A, Por), Fs), memberchk(modalite(A, Mod), Fs),
    memberchk(polarite(A, Pol), Fs).

% attendu(+Faits, +FaitsSansOption, +Id, +Statut) : le statut du § 1, sur une assertion
attendu(Fs, F0, A, S) :-
    qualifs(Fs, A, Q), qualifs(F0, A, Q0),
    (   statut(S, Q0, Q) -> true
    ;   throw(error(statut_inattendu(A, attendu(S), obtenu(Q), sans_option(Q0)), _))
    ).
statut(figure, Q0, Q) :- Q0 = q(represente, affirme, pos), Q == Q0.
statut(inchange, Q0, Q) :- Q == Q0.
% 1.5 (§ 1) : le statut œuvre qu'une règle reconnaît « perd seulement `represente` et passe à `non_ancre` »
statut(oeuvre, q(represente, _, Pol), q(non_ancre, _, Pol)).
statut(oeuvre_affirme, q(represente, _, Pol), q(non_ancre, affirme, Pol)).   % F1 prime sur F2 (§ 2)
statut(source, q(_, _, Pol), q(source, _, Pol)).
statut(source_affirme, q(_, _, Pol), q(source, affirme, Pol)).          % 1.4 : F5 ne s'ajoute pas à F3
statut(non_affirme, q(Por, _, Pol), q(Por, non_affirme, Pol)).

% verifier(+Cas, +Regles, +Attentes) : Attentes : liste de A-Statut ; avant tout, sans l'option, chaque assertion dont
% on attend un changement est figurée (le test mesure bien un retrait d'appui)
verifier(Id, Rs, Attentes) :-
    lire(noyau, Id, F0), lire(Rs, Id, Fs),
    forall(( member(A-S, Attentes), memberchk(S, [oeuvre, oeuvre_affirme, source, source_affirme, non_affirme]) ), qualifs(F0, A, q(represente, affirme, _))),
    forall(member(A-S, Attentes), attendu(Fs, F0, A, S)),
    forall(( member(E-S, Attentes), memberchk(S, [oeuvre, oeuvre_affirme]), sub_atom(E, 0, _, _, e_) ),
           ( cas(Id, La, Texte, Wss), trace_garde_oeuvre(Rs, La, Texte, Wss, E) )).

% 1.5 (§ 1) : « la trace garde le motif `oeuvre` » ; F1 et F3 sont les règles qui reconnaissent le statut œuvre ; § 4 :
% la trace est un fait figuration(E, Regle, StatutAvant, StatutApres) (option figuration_trace(T) de interpreter/7)
trace_garde_oeuvre(Rs, La, Texte, Wss, E) :-
    atom_string(Texte, Chaine), phrases_de(Wss, Chaine, 0, _, Ps),
    interpretation:interpreter(Chaine, La, description, 0, Ps, _,
                               [ancrage(par_construction), recit_rapporte(true), figuration(Rs), figuration_trace(Tr)]),
    (   member(figuration(E, R, _, oeuvre), Tr), memberchk(R, [f1, f3]) -> true
    ;   throw(error(trace_sans_motif_oeuvre(E, Tr), _))
    ).

% identique(+Cas, +Regles) : toutes les assertions sont celles du lecteur sans figuration
identique(Id, Rs) :-
    lire(noyau, Id, F0), lire(Rs, Id, Fs),
    (   Fs == F0 -> true
    ;   subtract(F0, Fs, Moins), subtract(Fs, F0, Plus), throw(error(lecture_changee(Id, Rs, moins(Moins), plus(Plus)), _))
    ).

% ------------------------------------------------------------------------------------------------------------------
% les phrases, toutes inventées

% F1
cas(f1_woodcut, en, 'A woodcut shows a ship.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(woodcut, woodcut, 'NOUN', [], 3, nsubj),
    w(shows, show, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(ship, ship, 'NOUN', [], 3, obj)]]).
cas(f1_tapestry, en, 'The tapestry depicts a hunt.', [[
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(tapestry, tapestry, 'NOUN', [], 3, nsubj),
    w(depicts, depict, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(hunt, hunt, 'NOUN', [], 3, obj)]]).
cas(f1_gravure, fr, 'Une gravure représente un navire.', [[
    w('Une', un, 'DET', ['Definite'='Ind'], 2, det), w(gravure, gravure, 'NOUN', [], 3, nsubj),
    w('représente', 'représenter', 'VERB', [], 0, root), w(un, un, 'DET', ['Definite'='Ind'], 5, det),
    w(navire, navire, 'NOUN', [], 3, obj)]]).
cas(f1_tapisserie, fr, 'La tapisserie montre une chasse.', [[
    w('La', le, 'DET', ['Definite'='Def'], 2, det), w(tapisserie, tapisserie, 'NOUN', [], 3, nsubj),
    w(montre, montrer, 'VERB', [], 0, root), w(une, un, 'DET', ['Definite'='Ind'], 5, det),
    w(chasse, chasse, 'NOUN', [], 3, obj)]]).
cas(f1_view, en, 'A view shows a harbour.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(view, view, 'NOUN', [], 3, nsubj),
    w(shows, show, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(harbour, harbour, 'NOUN', [], 3, obj)]]).
cas(f1_coloured, en, 'A coloured woodcut shows a ship.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 3, det), w(coloured, coloured, 'ADJ', [], 3, amod),
    w(woodcut, woodcut, 'NOUN', [], 4, nsubj), w(shows, show, 'VERB', [], 0, root),
    w(a, a, 'DET', ['Definite'='Ind'], 6, det), w(ship, ship, 'NOUN', [], 4, obj)]]).
cas(f1_objet_de_la_classe, en, 'A woodcut shows a painting.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(woodcut, woodcut, 'NOUN', [], 3, nsubj),
    w(shows, show, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 5, det),
    w(painting, painting, 'NOUN', [], 3, obj)]]).
cas(c_painting_wall, en, 'A painting hangs on the wall.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(painting, painting, 'NOUN', [], 3, nsubj),
    w(hangs, hang, 'VERB', [], 0, root), w(on, on, 'ADP', [], 6, case), w(the, the, 'DET', ['Definite'='Def'], 6, det),
    w(wall, wall, 'NOUN', [], 3, obl)]]).
cas(c_tableau_mur, fr, 'Un tableau est accroché sur le mur.', [[
    w('Un', un, 'DET', ['Definite'='Ind'], 2, det), w(tableau, tableau, 'NOUN', [], 4, 'nsubj:pass'),
    w(est, 'être', 'AUX', [], 4, 'aux:pass'), w('accroché', accrocher, 'VERB', ['VerbForm'='Part'], 0, root),
    w(sur, sur, 'ADP', [], 7, case), w(le, le, 'DET', ['Definite'='Def'], 7, det), w(mur, mur, 'NOUN', [], 4, obl)]]).
cas(f1_c_woman_shows, en, 'The woman shows a basket.', [[
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(woman, woman, 'NOUN', [], 3, nsubj),
    w(shows, show, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(basket, basket, 'NOUN', [], 3, obj)]]).
cas(f1_c_femme_montre, fr, 'La femme montre un panier.', [[
    w('La', le, 'DET', ['Definite'='Def'], 2, det), w(femme, femme, 'NOUN', [], 3, nsubj),
    w(montre, montrer, 'VERB', [], 0, root), w(un, un, 'DET', ['Definite'='Ind'], 5, det),
    w(panier, panier, 'NOUN', [], 3, obj)]]).
cas(f1_c_nom_de_personne, en, 'Mr Frame shows a lantern.', [[
    w('Mr', 'Mr', 'PROPN', [], 3, nsubj), w('Frame', 'Frame', 'PROPN', [], 1, flat),
    w(shows, show, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 5, det),
    w(lantern, lantern, 'NOUN', [], 3, obj)]]).
cas(f1_c_woodcut_lies, en, 'A woodcut lies on a table.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(woodcut, woodcut, 'NOUN', [], 3, nsubj),
    w(lies, lie, 'VERB', [], 0, root), w(on, on, 'ADP', [], 6, case), w(a, a, 'DET', ['Definite'='Ind'], 6, det),
    w(table, table, 'NOUN', [], 3, obl)]]).

% F2
cas(f2_margin, en, 'The margin is wide.', [[
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(margin, margin, 'NOUN', [], 4, nsubj),
    w(is, be, 'AUX', [], 4, cop), w(wide, wide, 'ADJ', [], 0, root)]]).
cas(f2_outside, en, 'Outside the picture, a dog sleeps.', [[
    w('Outside', outside, 'ADP', [], 3, case), w(the, the, 'DET', ['Definite'='Def'], 3, det),
    w(picture, picture, 'NOUN', [], 7, obl), w(',', ',', 'PUNCT', [], 7, punct),
    w(a, a, 'DET', ['Definite'='Ind'], 6, det), w(dog, dog, 'NOUN', [], 7, nsubj), w(sleeps, sleep, 'VERB', [], 0, root)]]).
cas(f2_this_painting, en, 'This painting is dark.', [[
    w('This', this, 'DET', ['PronType'='Dem'], 2, det), w(painting, painting, 'NOUN', [], 4, nsubj),
    w(is, be, 'AUX', [], 4, cop), w(dark, dark, 'ADJ', [], 0, root)]]).
cas(f2_its_margin, en, 'Its margin is wide.', [[
    w('Its', its, 'PRON', ['Poss'='Yes', 'PronType'='Prs'], 2, 'nmod:poss'), w(margin, margin, 'NOUN', [], 4, nsubj),
    w(is, be, 'AUX', [], 4, cop), w(wide, wide, 'ADJ', [], 0, root)]]).
cas(f2_marge, fr, 'La marge est large.', [[
    w('La', le, 'DET', ['Definite'='Def'], 2, det), w(marge, marge, 'NOUN', [], 4, nsubj),
    w(est, 'être', 'AUX', [], 4, cop), w(large, large, 'ADJ', [], 0, root)]]).
cas(f2_cadre, fr, 'Le cadre est doré.', [[
    w('Le', le, 'DET', ['Definite'='Def'], 2, det), w(cadre, cadre, 'NOUN', [], 4, nsubj),
    w(est, 'être', 'AUX', [], 4, cop), w('doré', 'doré', 'ADJ', [], 0, root)]]).
cas(f2_c_antecedent, en, 'A painting hangs on a wall. The painting is dark.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(painting, painting, 'NOUN', [], 3, nsubj),
    w(hangs, hang, 'VERB', [], 0, root), w(on, on, 'ADP', [], 6, case), w(a, a, 'DET', ['Definite'='Ind'], 6, det),
    w(wall, wall, 'NOUN', [], 3, obl), w('.', '.', 'PUNCT', [], 3, punct)], [
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(painting, painting, 'NOUN', [], 4, nsubj),
    w(is, be, 'AUX', [], 4, cop), w(dark, dark, 'ADJ', [], 0, root)]]).
cas(f2_c_antecedent_fr, fr, 'Un tableau pend sur un mur. Le tableau est sombre.', [[
    w('Un', un, 'DET', ['Definite'='Ind'], 2, det), w(tableau, tableau, 'NOUN', [], 3, nsubj),
    w(pend, pendre, 'VERB', [], 0, root), w(sur, sur, 'ADP', [], 6, case), w(un, un, 'DET', ['Definite'='Ind'], 6, det),
    w(mur, mur, 'NOUN', [], 3, obl), w('.', '.', 'PUNCT', [], 3, punct)], [
    w('Le', le, 'DET', ['Definite'='Def'], 2, det), w(tableau, tableau, 'NOUN', [], 4, nsubj),
    w(est, 'être', 'AUX', [], 4, cop), w(sombre, sombre, 'ADJ', [], 0, root)]]).
cas(f2_c_dog, en, 'The dog sleeps.', [[
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(dog, dog, 'NOUN', [], 3, nsubj), w(sleeps, sleep, 'VERB', [], 0, root)]]).
cas(f2_oeuvre_antecedent, en, 'A woodcut shows a ship. The woodcut is torn.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(woodcut, woodcut, 'NOUN', [], 3, nsubj),
    w(shows, show, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(ship, ship, 'NOUN', [], 3, obj),
    w('.', '.', 'PUNCT', [], 3, punct)], [
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(woodcut, woodcut, 'NOUN', [], 4, nsubj),
    w(is, be, 'AUX', [], 4, cop), w(torn, torn, 'ADJ', [], 0, root)]]).
cas(f2_deux_definis, en, 'The frame is broad. The frame is gilded.', [[
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(frame, frame, 'NOUN', [], 4, nsubj),
    w(is, be, 'AUX', [], 4, cop), w(broad, broad, 'ADJ', [], 0, root), w('.', '.', 'PUNCT', [], 4, punct)], [
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(frame, frame, 'NOUN', [], 4, nsubj),
    w(is, be, 'AUX', [], 4, cop), w(gilded, gilded, 'ADJ', [], 0, root)]]).
cas(f2_autre_lemme, en, 'A painting hangs on a wall. The frame is wide.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(painting, painting, 'NOUN', [], 3, nsubj),
    w(hangs, hang, 'VERB', [], 0, root), w(on, on, 'ADP', [], 6, case), w(a, a, 'DET', ['Definite'='Ind'], 6, det),
    w(wall, wall, 'NOUN', [], 3, obl), w('.', '.', 'PUNCT', [], 3, punct)], [
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(frame, frame, 'NOUN', [], 4, nsubj),
    w(is, be, 'AUX', [], 4, cop), w(wide, wide, 'ADJ', [], 0, root)]]).

% F3 : compléments d'un nom de texte
cas(f3_weather_note, en, 'A weather note hangs on a door.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 3, det), w(weather, weather, 'NOUN', [], 3, compound),
    w(note, note, 'NOUN', [], 4, nsubj), w(hangs, hang, 'VERB', [], 0, root), w(on, on, 'ADP', [], 7, case),
    w(a, a, 'DET', ['Definite'='Ind'], 7, det), w(door, door, 'NOUN', [], 4, obl)]]).
cas(f3_manual, en, 'A falconry manual lies on a table.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 3, det), w(falconry, falconry, 'NOUN', [], 3, compound),
    w(manual, manual, 'NOUN', [], 4, nsubj), w(lies, lie, 'VERB', [], 0, root), w(on, on, 'ADP', [], 7, case),
    w(a, a, 'DET', ['Definite'='Ind'], 7, det), w(table, table, 'NOUN', [], 4, obl)]]).
cas(f3_manuel_de_chasse, fr, 'Un manuel de chasse repose sur une table.', [[
    w('Un', un, 'DET', ['Definite'='Ind'], 2, det), w(manuel, manuel, 'NOUN', [], 5, nsubj), w(de, de, 'ADP', [], 4, case),
    w(chasse, chasse, 'NOUN', [], 2, nmod), w(repose, reposer, 'VERB', [], 0, root), w(sur, sur, 'ADP', [], 8, case),
    w(une, un, 'DET', ['Definite'='Ind'], 8, det), w(table, table, 'NOUN', [], 5, obl)]]).
cas(f3_note_of_debt, en, 'A note of a debt lies on a table.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(note, note, 'NOUN', [], 6, nsubj), w(of, of, 'ADP', [], 5, case),
    w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(debt, debt, 'NOUN', [], 2, nmod), w(lies, lie, 'VERB', [], 0, root),
    w(on, on, 'ADP', [], 9, case), w(a, a, 'DET', ['Definite'='Ind'], 9, det), w(table, table, 'NOUN', [], 6, obl)]]).
% F3 : compléments d'un nom de l'œuvre
cas(f3_gravure_d_un_manuel, fr, 'Une gravure d\'un manuel montre un héron.', [[
    w('Une', un, 'DET', ['Definite'='Ind'], 2, det), w(gravure, gravure, 'NOUN', [], 6, nsubj),
    w('d\'', de, 'ADP', [], 5, case), w(un, un, 'DET', ['Definite'='Ind'], 5, det), w(manuel, manuel, 'NOUN', [], 2, nmod),
    w(montre, montrer, 'VERB', [], 0, root), w(un, un, 'DET', ['Definite'='Ind'], 8, det),
    w('héron', 'héron', 'NOUN', [], 6, obj)]]).
cas(f3_woodcut_from_primer, en, 'A woodcut from a primer and a ledger shows a ship.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(woodcut, woodcut, 'NOUN', [], 9, nsubj),
    w(from, from, 'ADP', [], 5, case), w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(primer, primer, 'NOUN', [], 2, nmod),
    w(and, and, 'CCONJ', [], 8, cc), w(a, a, 'DET', ['Definite'='Ind'], 8, det), w(ledger, ledger, 'NOUN', [], 5, conj),
    w(shows, show, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 11, det), w(ship, ship, 'NOUN', [], 9, obj)]]).
cas(f3_margin_of_ledger, en, 'The left margin of the ledger is stained.', [[
    w('The', the, 'DET', ['Definite'='Def'], 3, det), w(left, left, 'ADJ', [], 3, amod),
    w(margin, margin, 'NOUN', [], 8, nsubj), w(of, of, 'ADP', [], 6, case), w(the, the, 'DET', ['Definite'='Def'], 6, det),
    w(ledger, ledger, 'NOUN', [], 3, nmod), w(is, be, 'AUX', [], 8, cop), w(stained, stained, 'ADJ', [], 0, root)]]).
% F3 : objets d'un verbe de communication
cas(f3_mentions, en, 'A scroll mentions a battle.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(scroll, scroll, 'NOUN', [], 3, nsubj),
    w(mentions, mention, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 5, det),
    w(battle, battle, 'NOUN', [], 3, obj)]]).
cas(f3_speaks_about, en, 'A herald speaks about a siege.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(herald, herald, 'NOUN', [], 3, nsubj),
    w(speaks, speak, 'VERB', [], 0, root), w(about, about, 'ADP', [], 6, case), w(a, a, 'DET', ['Definite'='Ind'], 6, det),
    w(siege, siege, 'NOUN', [], 3, obl)]]).
cas(f3_parle_d_un_siege, fr, 'Un héraut parle d\'un siège.', [[
    w('Un', un, 'DET', ['Definite'='Ind'], 2, det), w('héraut', 'héraut', 'NOUN', [], 3, nsubj),
    w(parle, parler, 'VERB', [], 0, root), w('d\'', de, 'ADP', [], 6, case), w(un, un, 'DET', ['Definite'='Ind'], 6, det),
    w('siège', 'siège', 'NOUN', [], 3, obl)]]).
cas(f3_announces_that, en, 'A herald announces that a comet returns.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(herald, herald, 'NOUN', [], 3, nsubj),
    w(announces, announce, 'VERB', [], 0, root), w(that, that, 'SCONJ', [], 7, mark),
    w(a, a, 'DET', ['Definite'='Ind'], 6, det), w(comet, comet, 'NOUN', [], 7, nsubj),
    w(returns, return, 'VERB', [], 3, ccomp)]]).
% F3 : l'exception de la représentation
cas(f3_view_of_harbour, en, 'A view of a harbour hangs on a wall.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(view, view, 'NOUN', [], 6, nsubj), w(of, of, 'ADP', [], 5, case),
    w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(harbour, harbour, 'NOUN', [], 2, nmod), w(hangs, hang, 'VERB', [], 0, root),
    w(on, on, 'ADP', [], 9, case), w(a, a, 'DET', ['Definite'='Ind'], 9, det), w(wall, wall, 'NOUN', [], 6, obl)]]).
cas(f3_portrait_de_femme, fr, 'Un portrait de femme est posé sur une table.', [[
    w('Un', un, 'DET', ['Definite'='Ind'], 2, det), w(portrait, portrait, 'NOUN', [], 6, 'nsubj:pass'),
    w(de, de, 'ADP', [], 4, case), w(femme, femme, 'NOUN', [], 2, nmod), w(est, 'être', 'AUX', [], 6, 'aux:pass'),
    w('posé', poser, 'VERB', ['VerbForm'='Part'], 0, root), w(sur, sur, 'ADP', [], 9, case),
    w(une, un, 'DET', ['Definite'='Ind'], 9, det), w(table, table, 'NOUN', [], 6, obl)]]).
cas(f3_portrait_shows, en, 'A portrait of a woman shows a dog.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(portrait, portrait, 'NOUN', [], 6, nsubj), w(of, of, 'ADP', [], 5, case),
    w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(woman, woman, 'NOUN', [], 2, nmod), w(shows, show, 'VERB', [], 0, root),
    w(a, a, 'DET', ['Definite'='Ind'], 8, det), w(dog, dog, 'NOUN', [], 6, obj)]]).
% F3 : contre-exemples
cas(c_angel_speaks, en, 'The angel speaks to Mary.', [[
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(angel, angel, 'NOUN', [], 3, nsubj),
    w(speaks, speak, 'VERB', [], 0, root), w(to, to, 'ADP', [], 5, case), w('Mary', 'Mary', 'PROPN', [], 3, obl)]]).
cas(c_ange_parle, fr, 'L\'ange parle à Marie.', [[
    w('L\'', le, 'DET', ['Definite'='Def'], 2, det), w(ange, ange, 'NOUN', [], 3, nsubj),
    w(parle, parler, 'VERB', [], 0, root), w('à', 'à', 'ADP', [], 5, case), w('Marie', 'Marie', 'PROPN', [], 3, obl)]]).
cas(c_man_letter, en, 'A man writes a letter.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(man, man, 'NOUN', [], 3, nsubj), w(writes, write, 'VERB', [], 0, root),
    w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(letter, letter, 'NOUN', [], 3, obj)]]).
cas(c_homme_lettre, fr, 'Un homme écrit une lettre.', [[
    w('Un', un, 'DET', ['Definite'='Ind'], 2, det), w(homme, homme, 'NOUN', [], 3, nsubj),
    w('écrit', 'écrire', 'VERB', [], 0, root), w(une, un, 'DET', ['Definite'='Ind'], 5, det),
    w(lettre, lettre, 'NOUN', [], 3, obj)]]).
cas(f3_c_carries, en, 'A herald carries a scroll.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(herald, herald, 'NOUN', [], 3, nsubj),
    w(carries, carry, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 5, det),
    w(scroll, scroll, 'NOUN', [], 3, obj)]]).

% F4
cas(f4_key_hidden, en, 'A key is hidden in a sleeve.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(key, key, 'NOUN', [], 4, 'nsubj:pass'), w(is, be, 'AUX', [], 4, 'aux:pass'),
    w(hidden, hide, 'VERB', ['VerbForm'='Part'], 0, root), w(in, in, 'ADP', [], 7, case),
    w(a, a, 'DET', ['Definite'='Ind'], 7, det), w(sleeve, sleeve, 'NOUN', [], 4, obl)]]).
cas(f4_hand_lost, en, 'The left hand is lost.', [[
    w('The', the, 'DET', ['Definite'='Def'], 3, det), w(left, left, 'ADJ', [], 3, amod),
    w(hand, hand, 'NOUN', [], 5, nsubj), w(is, be, 'AUX', [], 5, cop), w(lost, lost, 'ADJ', [], 0, root)]]).
cas(f4_hidden_dagger, en, 'A man holds a hidden dagger.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(man, man, 'NOUN', [], 3, nsubj), w(holds, hold, 'VERB', [], 0, root),
    w(a, a, 'DET', ['Definite'='Ind'], 6, det), w(hidden, hide, 'VERB', ['VerbForm'='Part'], 6, amod),
    w(dagger, dagger, 'NOUN', [], 3, obj)]]).
cas(f4_date_illegible, en, 'The date is illegible.', [[
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(date, date, 'NOUN', [], 4, nsubj), w(is, be, 'AUX', [], 4, cop),
    w(illegible, illegible, 'ADJ', [], 0, root)]]).
cas(f4_satellite, en, 'The signature is undecipherable.', [[
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(signature, signature, 'NOUN', [], 4, nsubj),
    w(is, be, 'AUX', [], 4, cop), w(undecipherable, undecipherable, 'ADJ', [], 0, root)]]).
cas(f4_troponyme, en, 'A coin is buried in a garden.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(coin, coin, 'NOUN', [], 4, 'nsubj:pass'), w(is, be, 'AUX', [], 4, 'aux:pass'),
    w(buried, bury, 'VERB', ['VerbForm'='Part'], 0, root), w(in, in, 'ADP', [], 7, case),
    w(a, a, 'DET', ['Definite'='Ind'], 7, det), w(garden, garden, 'NOUN', [], 4, obl)]]).
cas(f4_clef_cachee, fr, 'Une clef est cachée dans une manche.', [[
    w('Une', un, 'DET', ['Definite'='Ind'], 2, det), w(clef, clef, 'NOUN', [], 4, 'nsubj:pass'),
    w(est, 'être', 'AUX', [], 4, 'aux:pass'), w('cachée', cacher, 'VERB', ['VerbForm'='Part'], 0, root),
    w(dans, dans, 'ADP', [], 7, case), w(une, un, 'DET', ['Definite'='Ind'], 7, det), w(manche, manche, 'NOUN', [], 4, obl)]]).
cas(f4_illisible, fr, 'La signature est illisible.', [[
    w('La', le, 'DET', ['Definite'='Def'], 2, det), w(signature, signature, 'NOUN', [], 4, nsubj),
    w(est, 'être', 'AUX', [], 4, cop), w(illisible, illisible, 'ADJ', [], 0, root)]]).
cas(f4_which, en, 'No clue which saint it is.', [[
    w('No', no, 'DET', [], 2, det), w(clue, clue, 'NOUN', [], 0, root), w(which, which, 'DET', ['PronType'='Int'], 4, det),
    w(saint, saint, 'NOUN', [], 2, acl), w(it, it, 'PRON', [], 4, nsubj), w(is, be, 'AUX', [], 4, cop)]]).
cas(f4_whether, en, 'We ask whether a boy sleeps.', [[
    w('We', we, 'PRON', [], 2, nsubj), w(ask, ask, 'VERB', [], 0, root), w(whether, whether, 'SCONJ', [], 6, mark),
    w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(boy, boy, 'NOUN', [], 6, nsubj), w(sleeps, sleep, 'VERB', [], 2, ccomp)]]).
cas(f4_si, fr, 'On ignore si un garçon dort.', [[
    w('On', on, 'PRON', [], 2, nsubj), w(ignore, ignorer, 'VERB', [], 0, root), w(si, si, 'SCONJ', [], 6, mark),
    w(un, un, 'DET', ['Definite'='Ind'], 5, det), w('garçon', 'garçon', 'NOUN', [], 6, nsubj),
    w(dort, dormir, 'VERB', [], 2, ccomp)]]).
cas(f4_quel, fr, 'On ignore quel saint prie.', [[
    w('On', on, 'PRON', [], 2, nsubj), w(ignore, ignorer, 'VERB', [], 0, root),
    w(quel, quel, 'DET', ['PronType'='Int'], 4, det), w(saint, saint, 'NOUN', [], 5, nsubj),
    w(prie, prier, 'VERB', [], 2, ccomp)]]).
cas(f4_c_relative, en, 'A man holds a book which is red.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(man, man, 'NOUN', [], 3, nsubj), w(holds, hold, 'VERB', [], 0, root),
    w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(book, book, 'NOUN', [], 3, obj),
    w(which, which, 'PRON', ['PronType'='Rel'], 8, nsubj), w(is, be, 'AUX', [], 8, cop),
    w(red, red, 'ADJ', [], 5, 'acl:relcl')]]).
cas(f4_c_relative_fr, fr, 'Un chien dort sur un livre lequel est rouge.', [[
    w('Un', un, 'DET', ['Definite'='Ind'], 2, det), w(chien, chien, 'NOUN', [], 3, nsubj), w(dort, dormir, 'VERB', [], 0, root),
    w(sur, sur, 'ADP', [], 6, case), w(un, un, 'DET', ['Definite'='Ind'], 6, det), w(livre, livre, 'NOUN', [], 3, obl),
    w(lequel, lequel, 'PRON', ['PronType'='Rel'], 9, nsubj), w(est, 'être', 'AUX', [], 9, cop),
    w(rouge, rouge, 'ADJ', [], 6, 'acl:relcl')]]).
cas(f4_c_conditionnel, en, 'The dog sleeps if a man sings.', [[
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(dog, dog, 'NOUN', [], 3, nsubj), w(sleeps, sleep, 'VERB', [], 0, root),
    w(if, if, 'SCONJ', [], 7, mark), w(a, a, 'DET', ['Definite'='Ind'], 6, det), w(man, man, 'NOUN', [], 7, nsubj),
    w(sings, sing, 'VERB', [], 3, advcl)]]).
cas(f4_c_agent, en, 'A coin is hidden by a man.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(coin, coin, 'NOUN', [], 4, 'nsubj:pass'), w(is, be, 'AUX', [], 4, 'aux:pass'),
    w(hidden, hide, 'VERB', ['VerbForm'='Part'], 0, root), w(by, by, 'ADP', [], 7, case),
    w(a, a, 'DET', ['Definite'='Ind'], 7, det), w(man, man, 'NOUN', [], 4, 'obl:agent')]]).
cas(f4_c_garden, en, 'A dog sleeps in a garden.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(dog, dog, 'NOUN', [], 3, nsubj), w(sleeps, sleep, 'VERB', [], 0, root),
    w(in, in, 'ADP', [], 6, case), w(a, a, 'DET', ['Definite'='Ind'], 6, det), w(garden, garden, 'NOUN', [], 3, obl)]]).
cas(f4_without, en, 'A man without a hat sleeps.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(man, man, 'NOUN', [], 6, nsubj), w(without, without, 'ADP', [], 5, case),
    w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(hat, hat, 'NOUN', [], 2, nmod), w(sleeps, sleep, 'VERB', [], 0, root)]]).
cas(f4_sans, fr, 'Un homme sans chapeau dort.', [[
    w('Un', un, 'DET', ['Definite'='Ind'], 2, det), w(homme, homme, 'NOUN', [], 5, nsubj), w(sans, sans, 'ADP', [], 4, case),
    w(chapeau, chapeau, 'NOUN', [], 2, nmod), w(dort, dormir, 'VERB', [], 0, root)]]).
cas(f4_missing, en, 'The key is missing.', [[
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(key, key, 'NOUN', [], 4, nsubj), w(is, be, 'AUX', [], 4, cop),
    w(missing, missing, 'ADJ', [], 0, root)]]).

% F5
cas(f5_abbot_s_chair, en, 'The abbot\'s chair stands empty.', [[
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(abbot, abbot, 'NOUN', [], 4, 'nmod:poss'),
    w('\'s', '\'s', 'PART', [], 2, case), w(chair, chair, 'NOUN', [], 5, nsubj), w(stands, stand, 'VERB', [], 0, root),
    w(empty, empty, 'ADJ', [], 5, xcomp)]]).
cas(f5_chair_of_abbot, en, 'The chair of the abbot is empty.', [[
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(chair, chair, 'NOUN', [], 7, nsubj), w(of, of, 'ADP', [], 5, case),
    w(the, the, 'DET', ['Definite'='Def'], 5, det), w(abbot, abbot, 'NOUN', [], 2, nmod), w(is, be, 'AUX', [], 7, cop),
    w(empty, empty, 'ADJ', [], 0, root)]]).
cas(f5_old_abbot, en, 'The old abbot\'s chair is empty.', [[
    w('The', the, 'DET', ['Definite'='Def'], 3, det), w(old, old, 'ADJ', [], 3, amod),
    w(abbot, abbot, 'NOUN', [], 5, 'nmod:poss'), w('\'s', '\'s', 'PART', [], 3, case), w(chair, chair, 'NOUN', [], 7, nsubj),
    w(is, be, 'AUX', [], 7, cop), w(empty, empty, 'ADJ', [], 0, root)]]).
cas(f5_peter_s_keys, en, 'Saint Peter\'s keys hang on a wall.', [[
    w('Saint', saint, 'PROPN', [], 2, compound), w('Peter', 'Peter', 'PROPN', [], 4, 'nmod:poss'),
    w('\'s', '\'s', 'PART', [], 2, case), w(keys, key, 'NOUN', ['Number'='Plur'], 5, nsubj), w(hang, hang, 'VERB', [], 0, root),
    w(on, on, 'ADP', [], 8, case), w(a, a, 'DET', ['Definite'='Ind'], 8, det), w(wall, wall, 'NOUN', [], 5, obl)]]).
cas(f5_soeur, fr, 'La sœur d\'un abbé prie.', [[
    w('La', le, 'DET', ['Definite'='Def'], 2, det), w('sœur', 'sœur', 'NOUN', [], 6, nsubj), w('d\'', de, 'ADP', [], 5, case),
    w(un, un, 'DET', ['Definite'='Ind'], 5, det), w('abbé', 'abbé', 'NOUN', [], 2, nmod), w(prie, prier, 'VERB', [], 0, root)]]).
cas(f5_salve, fr, 'Une salve d\'honneur retentit.', [[
    w('Une', un, 'DET', ['Definite'='Ind'], 2, det), w(salve, salve, 'NOUN', [], 5, nsubj), w('d\'', de, 'ADP', [], 4, case),
    w(honneur, honneur, 'NOUN', [], 2, nmod), w(retentit, retentir, 'VERB', [], 0, root)]]).
cas(f5_rage, fr, 'Une rage de dents tourmente un homme.', [[
    w('Une', un, 'DET', ['Definite'='Ind'], 2, det), w(rage, rage, 'NOUN', [], 5, nsubj), w(de, de, 'ADP', [], 4, case),
    w(dents, dent, 'NOUN', ['Number'='Plur'], 2, nmod), w(tourmente, tourmenter, 'VERB', [], 0, root),
    w(un, un, 'DET', ['Definite'='Ind'], 7, det), w(homme, homme, 'NOUN', [], 5, obj)]]).
cas(c_lady_face, en, 'The lady\'s face is pale.', [[
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(lady, lady, 'NOUN', [], 4, 'nmod:poss'),
    w('\'s', '\'s', 'PART', [], 2, case), w(face, face, 'NOUN', [], 6, nsubj), w(is, be, 'AUX', [], 6, cop),
    w(pale, pale, 'ADJ', [], 0, root)]]).
cas(c_visage_dame, fr, 'Le visage de la dame est pâle.', [[
    w('Le', le, 'DET', ['Definite'='Def'], 2, det), w(visage, visage, 'NOUN', [], 7, nsubj), w(de, de, 'ADP', [], 5, case),
    w(la, le, 'DET', ['Definite'='Def'], 5, det), w(dame, dame, 'NOUN', [], 2, nmod), w(est, 'être', 'AUX', [], 7, cop),
    w('pâle', 'pâle', 'ADJ', [], 0, root)]]).
cas(f5_c_beard, en, 'The beard of the monk is long.', [[
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(beard, beard, 'NOUN', [], 7, nsubj), w(of, of, 'ADP', [], 5, case),
    w(the, the, 'DET', ['Definite'='Def'], 5, det), w(monk, monk, 'NOUN', [], 2, nmod), w(is, be, 'AUX', [], 7, cop),
    w(long, long, 'ADJ', [], 0, root)]]).
cas(f5_c_wheel, en, 'The wheel of a cart is broken.', [[
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(wheel, wheel, 'NOUN', [], 7, nsubj), w(of, of, 'ADP', [], 5, case),
    w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(cart, cart, 'NOUN', [], 2, nmod), w(is, be, 'AUX', [], 7, cop),
    w(broken, broken, 'ADJ', [], 0, root)]]).
cas(c_basket, en, 'A basket of apples lies on a table.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(basket, basket, 'NOUN', [], 5, nsubj), w(of, of, 'ADP', [], 4, case),
    w(apples, apple, 'NOUN', ['Number'='Plur'], 2, nmod), w(lies, lie, 'VERB', [], 0, root), w(on, on, 'ADP', [], 8, case),
    w(a, a, 'DET', ['Definite'='Ind'], 8, det), w(table, table, 'NOUN', [], 5, obl)]]).
cas(c_panier_pommes, fr, 'Un panier de pommes repose sur une table.', [[
    w('Un', un, 'DET', ['Definite'='Ind'], 2, det), w(panier, panier, 'NOUN', [], 5, nsubj), w(de, de, 'ADP', [], 4, case),
    w(pommes, pomme, 'NOUN', ['Number'='Plur'], 2, nmod), w(repose, reposer, 'VERB', [], 0, root),
    w(sur, sur, 'ADP', [], 8, case), w(une, un, 'DET', ['Definite'='Ind'], 8, det), w(table, table, 'NOUN', [], 5, obl)]]).
cas(f5_c_group, en, 'A group of monks sings.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(group, group, 'NOUN', [], 5, nsubj), w(of, of, 'ADP', [], 4, case),
    w(monks, monk, 'NOUN', ['Number'='Plur'], 2, nmod), w(sings, sing, 'VERB', [], 0, root)]]).
cas(f5_c_bouquet, fr, 'Un bouquet de fleurs orne une table.', [[
    w('Un', un, 'DET', ['Definite'='Ind'], 2, det), w(bouquet, bouquet, 'NOUN', [], 5, nsubj), w(de, de, 'ADP', [], 4, case),
    w(fleurs, fleur, 'NOUN', ['Number'='Plur'], 2, nmod), w(orne, orner, 'VERB', [], 0, root),
    w(une, un, 'DET', ['Definite'='Ind'], 7, det), w(table, table, 'NOUN', [], 5, obj)]]).
cas(f5_c_portrait, en, 'A portrait of a woman hangs on a wall.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(portrait, portrait, 'NOUN', [], 6, nsubj), w(of, of, 'ADP', [], 5, case),
    w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(woman, woman, 'NOUN', [], 2, nmod), w(hangs, hang, 'VERB', [], 0, root),
    w(on, on, 'ADP', [], 9, case), w(a, a, 'DET', ['Definite'='Ind'], 9, det), w(wall, wall, 'NOUN', [], 6, obl)]]).
cas(f5_c_coref, en, 'Marc prays. The chair of Marc is empty.', [[
    w('Marc', 'Marc', 'PROPN', [], 2, nsubj), w(prays, pray, 'VERB', [], 0, root), w('.', '.', 'PUNCT', [], 2, punct)], [
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(chair, chair, 'NOUN', [], 6, nsubj), w(of, of, 'ADP', [], 4, case),
    w('Marc', 'Marc', 'PROPN', [], 2, nmod), w(is, be, 'AUX', [], 6, cop), w(empty, empty, 'ADJ', [], 0, root)]]).
cas(f5_c_with, en, 'A man with a hat sleeps.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(man, man, 'NOUN', [], 6, nsubj), w(with, with, 'ADP', [], 5, case),
    w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(hat, hat, 'NOUN', [], 2, nmod), w(sleeps, sleep, 'VERB', [], 0, root)]]).
cas(f5_c_in, fr, 'Un chien dans un panier dort.', [[
    w('Un', un, 'DET', ['Definite'='Ind'], 2, det), w(chien, chien, 'NOUN', [], 6, nsubj), w(dans, dans, 'ADP', [], 5, case),
    w(un, un, 'DET', ['Definite'='Ind'], 5, det), w(panier, panier, 'NOUN', [], 2, nmod), w(dort, dormir, 'VERB', [], 0, root)]]).

% (d) portées et modalités déjà posées par le lecteur
cas(d_selon_chaise, en, 'According to Vasari, the abbot\'s chair is empty.', [[
    w('According', accord, 'VERB', ['VerbForm'='Ger'], 3, case), w(to, to, 'ADP', [], 1, fixed),
    w('Vasari', 'Vasari', 'PROPN', [], 10, obl), w(',', ',', 'PUNCT', [], 10, punct),
    w(the, the, 'DET', ['Definite'='Def'], 6, det), w(abbot, abbot, 'NOUN', [], 8, 'nmod:poss'),
    w('\'s', '\'s', 'PART', [], 6, case), w(chair, chair, 'NOUN', [], 10, nsubj), w(is, be, 'AUX', [], 10, cop),
    w(empty, empty, 'ADJ', [], 0, root)]]).
cas(d_selon_woodcut, en, 'According to Vasari, a woodcut shows a ship.', [[
    w('According', accord, 'VERB', ['VerbForm'='Ger'], 3, case), w(to, to, 'ADP', [], 1, fixed),
    w('Vasari', 'Vasari', 'PROPN', [], 7, obl), w(',', ',', 'PUNCT', [], 7, punct),
    w(a, a, 'DET', ['Definite'='Ind'], 6, det), w(woodcut, woodcut, 'NOUN', [], 7, nsubj),
    w(shows, show, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 9, det), w(ship, ship, 'NOUN', [], 7, obj)]]).
cas(d_selon_view, en, 'According to Vasari, a view of a harbour hangs on a wall.', [[
    w('According', accord, 'VERB', ['VerbForm'='Ger'], 3, case), w(to, to, 'ADP', [], 1, fixed),
    w('Vasari', 'Vasari', 'PROPN', [], 10, obl), w(',', ',', 'PUNCT', [], 10, punct),
    w(a, a, 'DET', ['Definite'='Ind'], 6, det), w(view, view, 'NOUN', [], 10, nsubj), w(of, of, 'ADP', [], 9, case),
    w(a, a, 'DET', ['Definite'='Ind'], 9, det), w(harbour, harbour, 'NOUN', [], 6, nmod), w(hangs, hang, 'VERB', [], 0, root),
    w(on, on, 'ADP', [], 13, case), w(a, a, 'DET', ['Definite'='Ind'], 13, det), w(wall, wall, 'NOUN', [], 10, obl)]]).
cas(d_view_of_panel, en, 'A view of a panel hangs on a wall.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(view, view, 'NOUN', [], 6, nsubj), w(of, of, 'ADP', [], 5, case),
    w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(panel, panel, 'NOUN', [], 2, nmod), w(hangs, hang, 'VERB', [], 0, root),
    w(on, on, 'ADP', [], 9, case), w(a, a, 'DET', ['Definite'='Ind'], 9, det), w(wall, wall, 'NOUN', [], 6, obl)]]).
cas(d_bag_of_canvas, en, 'A bag of canvas lies on a table.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(bag, bag, 'NOUN', [], 5, nsubj), w(of, of, 'ADP', [], 4, case),
    w(canvas, canvas, 'NOUN', [], 2, nmod), w(lies, lie, 'VERB', [], 0, root), w(on, on, 'ADP', [], 8, case),
    w(a, a, 'DET', ['Definite'='Ind'], 8, det), w(table, table, 'NOUN', [], 5, obl)]]).
cas(d_after, en, 'A woodcut after a painting shows a ship.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(woodcut, woodcut, 'NOUN', [], 6, nsubj), w(after, after, 'ADP', [], 5, case),
    w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(painting, painting, 'NOUN', [], 2, nmod), w(shows, show, 'VERB', [], 0, root),
    w(a, a, 'DET', ['Definite'='Ind'], 8, det), w(ship, ship, 'NOUN', [], 6, obj)]]).
cas(d_perhaps_hidden, en, 'A key perhaps is hidden in a sleeve.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(key, key, 'NOUN', [], 5, 'nsubj:pass'),
    w(perhaps, perhaps, 'ADV', [], 2, advmod), w(is, be, 'AUX', [], 5, 'aux:pass'),
    w(hidden, hide, 'VERB', ['VerbForm'='Part'], 0, root),
    w(in, in, 'ADP', [], 8, case), w(a, a, 'DET', ['Definite'='Ind'], 8, det), w(sleeve, sleeve, 'NOUN', [], 5, obl)]]).

% ---- spécification 1.1
% F2 : possessif de troisième personne non humain ; contre-exemples : humain, première personne
cas(f2_sa_marge, fr, 'Sa marge est large.', [[
    w('Sa', son, 'DET', ['Poss'='Yes', 'PronType'='Prs'], 2, det), w(marge, marge, 'NOUN', [], 4, nsubj),
    w(est, 'être', 'AUX', [], 4, cop), w(large, large, 'ADJ', [], 0, root)]]).
cas(f2_c_his_frame, en, 'His frame is wide.', [[
    w('His', his, 'PRON', ['Gender'='Masc', 'Person'='3', 'Poss'='Yes', 'PronType'='Prs'], 2, 'nmod:poss'),
    w(frame, frame, 'NOUN', [], 4, nsubj), w(is, be, 'AUX', [], 4, cop), w(wide, wide, 'ADJ', [], 0, root)]]).
cas(f2_c_my_frame, en, 'My frame is wide.', [[
    w('My', my, 'PRON', ['Person'='1', 'Poss'='Yes', 'PronType'='Prs'], 2, 'nmod:poss'),
    w(frame, frame, 'NOUN', [], 4, nsubj), w(is, be, 'AUX', [], 4, cop), w(wide, wide, 'ADJ', [], 0, root)]]).

% F3
cas(f3_caption, en, 'A caption mentions the donor.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(caption, caption, 'NOUN', [], 3, nsubj),
    w(mentions, mention, 'VERB', [], 0, root), w(the, the, 'DET', ['Definite'='Def'], 5, det),
    w(donor, donor, 'NOUN', [], 3, obj)]]).
cas(f3_label_names, en, 'A label names the donor.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(label, label, 'NOUN', [], 3, nsubj),
    w(names, name, 'VERB', [], 0, root), w(the, the, 'DET', ['Definite'='Def'], 5, det),
    w(donor, donor, 'NOUN', [], 3, obj)]]).
cas(f3_write_that, en, 'We write that a boy sleeps.', [[
    w('We', we, 'PRON', [], 2, nsubj), w(write, write, 'VERB', [], 0, root), w(that, that, 'SCONJ', [], 6, mark),
    w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(boy, boy, 'NOUN', [], 6, nsubj), w(sleeps, sleep, 'VERB', [], 2, ccomp)]]).
cas(f3_announces_garden, en, 'A herald announces that a dog sleeps in a garden.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(herald, herald, 'NOUN', [], 3, nsubj),
    w(announces, announce, 'VERB', [], 0, root), w(that, that, 'SCONJ', [], 7, mark),
    w(a, a, 'DET', ['Definite'='Ind'], 6, det), w(dog, dog, 'NOUN', [], 7, nsubj), w(sleeps, sleep, 'VERB', [], 3, ccomp),
    w(in, in, 'ADP', [], 10, case), w(a, a, 'DET', ['Definite'='Ind'], 10, det), w(garden, garden, 'NOUN', [], 7, obl)]]).
cas(f3_note_about, en, 'A note about a siege lies on a table.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(note, note, 'NOUN', [], 6, nsubj), w(about, about, 'ADP', [], 5, case),
    w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(siege, siege, 'NOUN', [], 2, nmod), w(lies, lie, 'VERB', [], 0, root),
    w(on, on, 'ADP', [], 9, case), w(a, a, 'DET', ['Definite'='Ind'], 9, det), w(table, table, 'NOUN', [], 6, obl)]]).
cas(f3_label_on_bottle, en, 'A label on a bottle lies on a table.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(label, label, 'NOUN', [], 6, nsubj), w(on, on, 'ADP', [], 5, case),
    w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(bottle, bottle, 'NOUN', [], 2, nmod), w(lies, lie, 'VERB', [], 0, root),
    w(on, on, 'ADP', [], 9, case), w(a, a, 'DET', ['Definite'='Ind'], 9, det), w(table, table, 'NOUN', [], 6, obl)]]).
cas(f3_etiquette_sur_bouteille, fr, 'Une étiquette sur une bouteille repose sur une table.', [[
    w('Une', un, 'DET', ['Definite'='Ind'], 2, det), w('étiquette', 'étiquette', 'NOUN', [], 6, nsubj),
    w(sur, sur, 'ADP', [], 5, case), w(une, un, 'DET', ['Definite'='Ind'], 5, det),
    w(bouteille, bouteille, 'NOUN', [], 2, nmod), w(repose, reposer, 'VERB', [], 0, root), w(sur, sur, 'ADP', [], 9, case),
    w(une, un, 'DET', ['Definite'='Ind'], 9, det), w(table, table, 'NOUN', [], 6, obl)]]).
cas(f3_scroll_illustrates, en, 'A scroll illustrates a battle.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(scroll, scroll, 'NOUN', [], 3, nsubj),
    w(illustrates, illustrate, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 5, det),
    w(battle, battle, 'NOUN', [], 3, obj)]]).
cas(f3_woodcut_illustrates, en, 'A woodcut illustrates a battle.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(woodcut, woodcut, 'NOUN', [], 3, nsubj),
    w(illustrates, illustrate, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 5, det),
    w(battle, battle, 'NOUN', [], 3, obj)]]).
cas(f3_harbour_view_shows, en, 'A harbour view shows a ship.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 3, det), w(harbour, harbour, 'NOUN', [], 3, compound),
    w(view, view, 'NOUN', [], 4, nsubj), w(shows, show, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 6, det),
    w(ship, ship, 'NOUN', [], 4, obj)]]).
cas(f3_portrait_de_femme_montre, fr, 'Un portrait de femme montre un chien.', [[
    w('Un', un, 'DET', ['Definite'='Ind'], 2, det), w(portrait, portrait, 'NOUN', [], 5, nsubj), w(de, de, 'ADP', [], 4, case),
    w(femme, femme, 'NOUN', [], 2, nmod), w(montre, montrer, 'VERB', [], 0, root), w(un, un, 'DET', ['Definite'='Ind'], 7, det),
    w(chien, chien, 'NOUN', [], 5, obj)]]).

% § 2, « Ordre et quantificateurs » : « hand » a un sens de partie du corps et un sens de la classe texte
cas(q_hand_of_saint, en, 'The hand of the saint is pale.', [[
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(hand, hand, 'NOUN', [], 7, nsubj), w(of, of, 'ADP', [], 5, case),
    w(the, the, 'DET', ['Definite'='Def'], 5, det), w(saint, saint, 'NOUN', [], 2, nmod), w(is, be, 'AUX', [], 7, cop),
    w(pale, pale, 'ADJ', [], 0, root)]]).
cas(q_saint_s_hand, en, 'The saint\'s hand is pale.', [[
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(saint, saint, 'NOUN', [], 4, 'nmod:poss'),
    w('\'s', '\'s', 'PART', [], 2, case), w(hand, hand, 'NOUN', [], 6, nsubj), w(is, be, 'AUX', [], 6, cop),
    w(pale, pale, 'ADJ', [], 0, root)]]).
cas(q_main_du_saint, fr, 'La main d\'un saint est pâle.', [[
    w('La', le, 'DET', ['Definite'='Def'], 2, det), w(main, main, 'NOUN', [], 7, nsubj), w('d\'', de, 'ADP', [], 5, case),
    w(un, un, 'DET', ['Definite'='Ind'], 5, det), w(saint, saint, 'NOUN', [], 2, nmod), w(est, 'être', 'AUX', [], 7, cop),
    w('pâle', 'pâle', 'ADJ', [], 0, root)]]).

% F4
cas(f4_hides, en, 'A man hides a coin.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(man, man, 'NOUN', [], 3, nsubj), w(hides, hide, 'VERB', [], 0, root),
    w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(coin, coin, 'NOUN', [], 3, obj)]]).
cas(f4_cache_fr, fr, 'Un homme cache une clef.', [[
    w('Un', un, 'DET', ['Definite'='Ind'], 2, det), w(homme, homme, 'NOUN', [], 3, nsubj),
    w(cache, cacher, 'VERB', [], 0, root), w(une, un, 'DET', ['Definite'='Ind'], 5, det), w(clef, clef, 'NOUN', [], 3, obj)]]).
cas(f4_disparu, en, 'A man has disappeared.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(man, man, 'NOUN', [], 4, nsubj), w(has, have, 'AUX', [], 4, aux),
    w(disappeared, disappear, 'VERB', ['VerbForm'='Part'], 0, root)]]).
cas(f4_c_died, en, 'A man has died.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(man, man, 'NOUN', [], 4, nsubj), w(has, have, 'AUX', [], 4, aux),
    w(died, die, 'VERB', ['VerbForm'='Part'], 0, root)]]).
cas(f4_c_dying, en, 'A dying man lies on a table.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 3, det), w(dying, die, 'VERB', ['VerbForm'='Part'], 3, amod),
    w(man, man, 'NOUN', [], 4, nsubj), w(lies, lie, 'VERB', [], 0, root), w(on, on, 'ADP', [], 7, case),
    w(a, a, 'DET', ['Definite'='Ind'], 7, det), w(table, table, 'NOUN', [], 4, obl)]]).
cas(f4_c_covered, en, 'A table is covered with flowers.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(table, table, 'NOUN', [], 4, 'nsubj:pass'),
    w(is, be, 'AUX', [], 4, 'aux:pass'), w(covered, cover, 'VERB', ['VerbForm'='Part'], 0, root),
    w(with, with, 'ADP', [], 6, case), w(flowers, flower, 'NOUN', ['Number'='Plur'], 4, obl)]]).
cas(f4_c_couverte, fr, 'Une table est couverte de fleurs.', [[
    w('Une', un, 'DET', ['Definite'='Ind'], 2, det), w(table, table, 'NOUN', [], 4, 'nsubj:pass'),
    w(est, 'être', 'AUX', [], 4, 'aux:pass'), w(couverte, couvrir, 'VERB', ['VerbForm'='Part'], 0, root),
    w(de, de, 'ADP', [], 6, case), w(fleurs, fleur, 'NOUN', ['Number'='Plur'], 4, obl)]]).
cas(f4_invisible, en, 'The key is invisible.', [[
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(key, key, 'NOUN', [], 4, nsubj), w(is, be, 'AUX', [], 4, cop),
    w(invisible, invisible, 'ADJ', [], 0, root)]]).
cas(f4_whether_garden, en, 'We ask whether a boy sleeps in a garden.', [[
    w('We', we, 'PRON', [], 2, nsubj), w(ask, ask, 'VERB', [], 0, root), w(whether, whether, 'SCONJ', [], 6, mark),
    w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(boy, boy, 'NOUN', [], 6, nsubj), w(sleeps, sleep, 'VERB', [], 2, ccomp),
    w(in, in, 'ADP', [], 9, case), w(a, a, 'DET', ['Definite'='Ind'], 9, det), w(garden, garden, 'NOUN', [], 6, obl)]]).
cas(f4_if_question, en, 'We ask if a boy sleeps.', [[
    w('We', we, 'PRON', [], 2, nsubj), w(ask, ask, 'VERB', [], 0, root), w(if, if, 'SCONJ', [], 6, mark),
    w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(boy, boy, 'NOUN', [], 6, nsubj), w(sleeps, sleep, 'VERB', [], 2, ccomp)]]).
cas(f4_whatever, en, 'A man holds whatever a boy carries.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(man, man, 'NOUN', [], 3, nsubj), w(holds, hold, 'VERB', [], 0, root),
    w(whatever, whatever, 'PRON', ['PronType'='Int,Rel'], 3, obj), w(a, a, 'DET', ['Definite'='Ind'], 6, det),
    w(boy, boy, 'NOUN', [], 7, nsubj), w(carries, carry, 'VERB', [], 4, 'acl:relcl')]]).

cas(f4_whether_relation, en, 'We ask whether the face of a boy is pale.', [[
    w('We', we, 'PRON', [], 2, nsubj), w(ask, ask, 'VERB', [], 0, root), w(whether, whether, 'SCONJ', [], 10, mark),
    w(the, the, 'DET', ['Definite'='Def'], 5, det), w(face, face, 'NOUN', [], 10, nsubj), w(of, of, 'ADP', [], 8, case),
    w(a, a, 'DET', ['Definite'='Ind'], 8, det), w(boy, boy, 'NOUN', [], 5, nmod), w(is, be, 'AUX', [], 10, cop),
    w(pale, pale, 'ADJ', [], 2, ccomp)]]).
cas(f3_announces_relation, en, 'A herald announces that the face of a boy is pale.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(herald, herald, 'NOUN', [], 3, nsubj),
    w(announces, announce, 'VERB', [], 0, root), w(that, that, 'SCONJ', [], 11, mark),
    w(the, the, 'DET', ['Definite'='Def'], 6, det), w(face, face, 'NOUN', [], 11, nsubj), w(of, of, 'ADP', [], 9, case),
    w(a, a, 'DET', ['Definite'='Ind'], 9, det), w(boy, boy, 'NOUN', [], 6, nmod), w(is, be, 'AUX', [], 11, cop),
    w(pale, pale, 'ADJ', [], 3, ccomp)]]).

% F5
cas(f5_lemme_avant, en, 'An abbot prays. The abbot\'s chair is empty.', [[
    w('An', a, 'DET', ['Definite'='Ind'], 2, det), w(abbot, abbot, 'NOUN', [], 3, nsubj), w(prays, pray, 'VERB', [], 0, root),
    w('.', '.', 'PUNCT', [], 3, punct)], [
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(abbot, abbot, 'NOUN', [], 4, 'nmod:poss'),
    w('\'s', '\'s', 'PART', [], 2, case), w(chair, chair, 'NOUN', [], 6, nsubj), w(is, be, 'AUX', [], 6, cop),
    w(empty, empty, 'ADJ', [], 0, root)]]).
cas(f5_lemme_apres, en, 'The abbot\'s chair is empty. An abbot prays.', [[
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(abbot, abbot, 'NOUN', [], 4, 'nmod:poss'),
    w('\'s', '\'s', 'PART', [], 2, case), w(chair, chair, 'NOUN', [], 6, nsubj), w(is, be, 'AUX', [], 6, cop),
    w(empty, empty, 'ADJ', [], 0, root), w('.', '.', 'PUNCT', [], 6, punct)], [
    w('An', a, 'DET', ['Definite'='Ind'], 2, det), w(abbot, abbot, 'NOUN', [], 3, nsubj), w(prays, pray, 'VERB', [], 0, root)]]).
cas(f5_lemme_deux_supposes, en, 'The abbot\'s chair is empty. The abbot\'s table is broken.', [[
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(abbot, abbot, 'NOUN', [], 4, 'nmod:poss'),
    w('\'s', '\'s', 'PART', [], 2, case), w(chair, chair, 'NOUN', [], 6, nsubj), w(is, be, 'AUX', [], 6, cop),
    w(empty, empty, 'ADJ', [], 0, root), w('.', '.', 'PUNCT', [], 6, punct)], [
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(abbot, abbot, 'NOUN', [], 4, 'nmod:poss'),
    w('\'s', '\'s', 'PART', [], 2, case), w(table, table, 'NOUN', [], 6, nsubj), w(is, be, 'AUX', [], 6, cop),
    w(broken, broken, 'ADJ', [], 0, root)]]).
cas(f5_lemme_nie, en, 'No abbot prays. The abbot\'s chair is empty.', [[
    w('No', no, 'DET', ['PronType'='Neg'], 2, det), w(abbot, abbot, 'NOUN', [], 3, nsubj), w(prays, pray, 'VERB', [], 0, root),
    w('.', '.', 'PUNCT', [], 3, punct)], [
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(abbot, abbot, 'NOUN', [], 4, 'nmod:poss'),
    w('\'s', '\'s', 'PART', [], 2, case), w(chair, chair, 'NOUN', [], 6, nsubj), w(is, be, 'AUX', [], 6, cop),
    w(empty, empty, 'ADJ', [], 0, root)]]).
cas(f5_peter_s_chair, en, 'Saint Peter\'s chair hangs on a wall.', [[
    w('Saint', saint, 'PROPN', [], 2, compound), w('Peter', 'Peter', 'PROPN', [], 4, 'nmod:poss'),
    w('\'s', '\'s', 'PART', [], 2, case), w(chair, chair, 'NOUN', [], 5, nsubj), w(hangs, hang, 'VERB', [], 0, root),
    w(on, on, 'ADP', [], 8, case), w(a, a, 'DET', ['Definite'='Ind'], 8, det), w(wall, wall, 'NOUN', [], 5, obl)]]).
cas(f5_roue_inversee, en, 'The cart of a wheel is broken.', [[
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(cart, cart, 'NOUN', [], 7, nsubj), w(of, of, 'ADP', [], 5, case),
    w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(wheel, wheel, 'NOUN', [], 2, nmod), w(is, be, 'AUX', [], 7, cop),
    w(broken, broken, 'ADJ', [], 0, root)]]).

% ---- spécification 1.2
% F2 : « son », « sa », « ses » ne marquent pas l'humain ; les mêmes noms avec un défini le déclenchent
cas(f2_berger, fr, 'Un berger porte un agneau sur ses épaules.', [[
    w('Un', un, 'DET', ['Definite'='Ind'], 2, det), w(berger, berger, 'NOUN', [], 3, nsubj),
    w(porte, porter, 'VERB', [], 0, root), w(un, un, 'DET', ['Definite'='Ind'], 5, det), w(agneau, agneau, 'NOUN', [], 3, obj),
    w(sur, sur, 'ADP', [], 8, case), w(ses, son, 'DET', ['Number'='Plur', 'Person'='3', 'Poss'='Yes', 'PronType'='Prs'], 8, det),
    w('épaules', 'épaule', 'NOUN', ['Number'='Plur'], 3, obl)]]).
cas(f2_jerome, fr, 'Saint Jérôme travaille dans son étude.', [[
    w('Saint', saint, 'PROPN', [], 3, nsubj), w('Jérôme', 'Jérôme', 'PROPN', [], 1, 'flat:name'),
    w(travaille, travailler, 'VERB', [], 0, root), w(dans, dans, 'ADP', [], 6, case),
    w(son, son, 'DET', ['Person'='3', 'Poss'='Yes', 'PronType'='Prs'], 6, det), w('étude', 'étude', 'NOUN', [], 3, obl)]]).
cas(f2_son_cadre, fr, 'Son cadre est doré.', [[
    w('Son', son, 'DET', ['Person'='3', 'Poss'='Yes', 'PronType'='Prs'], 2, det), w(cadre, cadre, 'NOUN', [], 4, nsubj),
    w(est, 'être', 'AUX', [], 4, cop), w('doré', 'doré', 'ADJ', [], 0, root)]]).
cas(f2_ses_marges, fr, 'Ses marges sont larges.', [[
    w('Ses', son, 'DET', ['Number'='Plur', 'Person'='3', 'Poss'='Yes', 'PronType'='Prs'], 2, det),
    w(marges, marge, 'NOUN', ['Number'='Plur'], 4, nsubj), w(sont, 'être', 'AUX', [], 4, cop),
    w(larges, large, 'ADJ', ['Number'='Plur'], 0, root)]]).
cas(f2_les_epaules, fr, 'Les épaules sont larges.', [[
    w('Les', le, 'DET', ['Definite'='Def', 'Number'='Plur'], 2, det), w('épaules', 'épaule', 'NOUN', ['Number'='Plur'], 4, nsubj),
    w(sont, 'être', 'AUX', [], 4, cop), w(larges, large, 'ADJ', ['Number'='Plur'], 0, root)]]).
cas(f2_cette_etude, fr, 'Cette étude est sombre.', [[
    w('Cette', ce, 'DET', ['PronType'='Dem'], 2, det), w('étude', 'étude', 'NOUN', [], 4, nsubj),
    w(est, 'être', 'AUX', [], 4, cop), w(sombre, sombre, 'ADJ', [], 0, root)]]).

% F4 : le sujet d'un intransitif fini n'est pas retiré, même si le verbe a un sens de disparition
cas(f4_guard_leaves, en, 'The guard leaves.', [[
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(guard, guard, 'NOUN', [], 3, nsubj),
    w(leaves, leave, 'VERB', [], 0, root)]]).
cas(f4_garde_part, fr, 'Le garde part.', [[
    w('Le', le, 'DET', ['Definite'='Def'], 2, det), w(garde, garde, 'NOUN', [], 3, nsubj),
    w(part, partir, 'VERB', [], 0, root)]]).
cas(f4_clef_manque, fr, 'Une clef manque.', [[
    w('Une', un, 'DET', ['Definite'='Ind'], 2, det), w(clef, clef, 'NOUN', [], 3, nsubj),
    w(manque, manquer, 'VERB', [], 0, root)]]).
% le même verbe au participe, modifiant un nom : retiré
cas(f4_vanished_key, en, 'A vanished key lies on a table.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 3, det), w(vanished, vanish, 'VERB', ['VerbForm'='Part'], 3, amod),
    w(key, key, 'NOUN', [], 4, nsubj), w(lies, lie, 'VERB', [], 0, root), w(on, on, 'ADP', [], 7, case),
    w(a, a, 'DET', ['Definite'='Ind'], 7, det), w(table, table, 'NOUN', [], 4, obl)]]).
% F4 : « lost » adjectif ; le verbe « lose » ne compte pas
cas(f4_lower_part, en, 'The lower part is lost.', [[
    w('The', the, 'DET', ['Definite'='Def'], 3, det), w(lower, lower, 'ADJ', [], 3, amod),
    w(part, part, 'NOUN', [], 5, nsubj), w(is, be, 'AUX', [], 5, cop), w(lost, lost, 'ADJ', [], 0, root)]]).
cas(f4_partie_perdue, fr, 'La partie basse est perdue.', [[
    w('La', le, 'DET', ['Definite'='Def'], 2, det), w(partie, partie, 'NOUN', [], 5, nsubj),
    w(basse, bas, 'ADJ', [], 2, amod), w(est, 'être', 'AUX', [], 5, cop), w(perdue, perdu, 'ADJ', [], 0, root)]]).
cas(f4_lost_letter, en, 'A man holds a lost letter.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(man, man, 'NOUN', [], 3, nsubj), w(holds, hold, 'VERB', [], 0, root),
    w(a, a, 'DET', ['Definite'='Ind'], 6, det), w(lost, lost, 'ADJ', [], 6, amod), w(letter, letter, 'NOUN', [], 3, obj)]]).
cas(f4_loses_battle, en, 'He loses a battle.', [[
    w('He', he, 'PRON', [], 2, nsubj), w(loses, lose, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 4, det),
    w(battle, battle, 'NOUN', [], 2, obj)]]).
cas(f4_perd_bataille, fr, 'Il perd une bataille.', [[
    w('Il', il, 'PRON', [], 2, nsubj), w(perd, perdre, 'VERB', [], 0, root), w(une, un, 'DET', ['Definite'='Ind'], 4, det),
    w(bataille, bataille, 'NOUN', [], 2, obj)]]).
cas(f4_has_lost_battle, en, 'A man has lost a battle.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(man, man, 'NOUN', [], 4, nsubj), w(has, have, 'AUX', [], 4, aux),
    w(lost, lose, 'VERB', ['VerbForm'='Part'], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 6, det),
    w(battle, battle, 'NOUN', [], 4, obj)]]).

% F4 : coordination ; le sujet, porté par le premier verbe, est le thème du passif conjoint, non du verbe actif conjoint
cas(f4_coord_passif_en, en, 'A monk stands and is hidden.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(monk, monk, 'NOUN', [], 3, nsubj), w(stands, stand, 'VERB', [], 0, root),
    w(and, and, 'CCONJ', [], 6, cc), w(is, be, 'AUX', [], 6, 'aux:pass'),
    w(hidden, hide, 'VERB', ['VerbForm'='Part'], 3, conj)]]).
cas(f4_coord_passif_fr, fr, 'Un moine prie et est caché.', [[
    w('Un', un, 'DET', ['Definite'='Ind'], 2, det), w(moine, moine, 'NOUN', [], 3, nsubj), w(prie, prier, 'VERB', [], 0, root),
    w(et, et, 'CCONJ', [], 6, cc), w(est, 'être', 'AUX', [], 6, 'aux:pass'),
    w('caché', cacher, 'VERB', ['VerbForm'='Part'], 3, conj)]]).
cas(f4_coord_actif_en, en, 'A monk stands and hides a coin.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(monk, monk, 'NOUN', [], 3, nsubj), w(stands, stand, 'VERB', [], 0, root),
    w(and, and, 'CCONJ', [], 5, cc), w(hides, hide, 'VERB', [], 3, conj), w(a, a, 'DET', ['Definite'='Ind'], 7, det),
    w(coin, coin, 'NOUN', [], 5, obj)]]).
cas(f4_coord_actif_fr, fr, 'Un moine prie et cache une pièce.', [[
    w('Un', un, 'DET', ['Definite'='Ind'], 2, det), w(moine, moine, 'NOUN', [], 3, nsubj), w(prie, prier, 'VERB', [], 0, root),
    w(et, et, 'CCONJ', [], 5, cc), w(cache, cacher, 'VERB', [], 3, conj), w(une, un, 'DET', ['Definite'='Ind'], 7, det),
    w('pièce', 'pièce', 'NOUN', [], 5, obj)]]).


% ---- spécification 1.4
% F5 limité aux noms
cas(f5_one_of_apostles, en, 'One of the apostles sleeps.', [[
    w('One', 'one', 'NUM', [], 5, 'nsubj'),
    w('of', 'of', 'ADP', [], 4, 'case'),
    w('the', 'the', 'DET', ['Definite'='Def'], 4, 'det'),
    w('apostles', 'apostle', 'NOUN', ['Number'='Plur'], 1, 'nmod'),
    w('sleeps', 'sleep', 'VERB', [], 0, 'root')]]).
cas(f5_un_des_moines, fr, 'L\'un des moines dort.', [[
    w('L\'', 'le', 'DET', ['Definite'='Def'], 2, 'det'),
    w('un', 'un', 'PRON', [], 5, 'nsubj'),
    w('des', 'de', 'ADP', [], 4, 'case'),
    w('moines', 'moine', 'NOUN', ['Number'='Plur'], 2, 'nmod'),
    w('dort', 'dormir', 'VERB', [], 0, 'root')]]).
cas(f5_sister_of_apostles, en, 'A sister of the apostles sleeps.', [[
    w('A', 'a', 'DET', ['Definite'='Ind'], 2, 'det'),
    w('sister', 'sister', 'NOUN', [], 6, 'nsubj'),
    w('of', 'of', 'ADP', [], 5, 'case'),
    w('the', 'the', 'DET', ['Definite'='Def'], 5, 'det'),
    w('apostles', 'apostle', 'NOUN', ['Number'='Plur'], 2, 'nmod'),
    w('sleeps', 'sleep', 'VERB', [], 0, 'root')]]).
cas(f5_soeur_des_moines, fr, 'La sœur des moines dort.', [[
    w('La', 'le', 'DET', ['Definite'='Def'], 2, 'det'),
    w('sœur', 'sœur', 'NOUN', [], 5, 'nsubj'),
    w('des', 'de', 'ADP', [], 4, 'case'),
    w('moines', 'moine', 'NOUN', ['Number'='Plur'], 2, 'nmod'),
    w('dort', 'dormir', 'VERB', [], 0, 'root')]]).
cas(f5_chair_of_one, en, 'The chair of one of the apostles is empty.', [[
    w('The', 'the', 'DET', ['Definite'='Def'], 2, 'det'),
    w('chair', 'chair', 'NOUN', [], 9, 'nsubj'),
    w('of', 'of', 'ADP', [], 4, 'case'),
    w('one', 'one', 'NUM', [], 2, 'nmod'),
    w('of', 'of', 'ADP', [], 7, 'case'),
    w('the', 'the', 'DET', ['Definite'='Def'], 7, 'det'),
    w('apostles', 'apostle', 'NOUN', ['Number'='Plur'], 4, 'nmod'),
    w('is', 'be', 'AUX', [], 9, 'cop'),
    w('empty', 'empty', 'ADJ', [], 0, 'root')]]).
% la sculpture et le retable : supports ou représentations (§ 3)
cas(f3_statue_of_king, en, 'A statue of a king stands in the hall.', [[
    w('A', 'a', 'DET', ['Definite'='Ind'], 2, 'det'),
    w('statue', 'statue', 'NOUN', [], 6, 'nsubj'),
    w('of', 'of', 'ADP', [], 5, 'case'),
    w('a', 'a', 'DET', ['Definite'='Ind'], 5, 'det'),
    w('king', 'king', 'NOUN', [], 2, 'nmod'),
    w('stands', 'stand', 'VERB', [], 0, 'root'),
    w('in', 'in', 'ADP', [], 9, 'case'),
    w('the', 'the', 'DET', ['Definite'='Def'], 9, 'det'),
    w('hall', 'hall', 'NOUN', [], 6, 'obl')]]).
cas(f3_sculpture_of_king, en, 'A sculpture of a king stands in the hall.', [[
    w('A', 'a', 'DET', ['Definite'='Ind'], 2, 'det'),
    w('sculpture', 'sculpture', 'NOUN', [], 6, 'nsubj'),
    w('of', 'of', 'ADP', [], 5, 'case'),
    w('a', 'a', 'DET', ['Definite'='Ind'], 5, 'det'),
    w('king', 'king', 'NOUN', [], 2, 'nmod'),
    w('stands', 'stand', 'VERB', [], 0, 'root'),
    w('in', 'in', 'ADP', [], 9, 'case'),
    w('the', 'the', 'DET', ['Definite'='Def'], 9, 'det'),
    w('hall', 'hall', 'NOUN', [], 6, 'obl')]]).
cas(f5_chair_of_king, en, 'A chair of a king stands in the hall.', [[
    w('A', 'a', 'DET', ['Definite'='Ind'], 2, 'det'),
    w('chair', 'chair', 'NOUN', [], 6, 'nsubj'),
    w('of', 'of', 'ADP', [], 5, 'case'),
    w('a', 'a', 'DET', ['Definite'='Ind'], 5, 'det'),
    w('king', 'king', 'NOUN', [], 2, 'nmod'),
    w('stands', 'stand', 'VERB', [], 0, 'root'),
    w('in', 'in', 'ADP', [], 9, 'case'),
    w('the', 'the', 'DET', ['Definite'='Def'], 9, 'det'),
    w('hall', 'hall', 'NOUN', [], 6, 'obl')]]).
cas(f3_retable, fr, 'Un retable de la Vierge est posé sur une table.', [[
    w('Un', 'un', 'DET', ['Definite'='Ind'], 2, 'det'),
    w('retable', 'retable', 'NOUN', [], 7, 'nsubj:pass'),
    w('de', 'de', 'ADP', [], 5, 'case'),
    w('la', 'le', 'DET', ['Definite'='Def'], 5, 'det'),
    w('Vierge', 'vierge', 'NOUN', [], 2, 'nmod'),
    w('est', 'être', 'AUX', [], 7, 'aux:pass'),
    w('posé', 'poser', 'VERB', ['VerbForm'='Part'], 0, 'root'),
    w('sur', 'sur', 'ADP', [], 10, 'case'),
    w('une', 'un', 'DET', ['Definite'='Ind'], 10, 'det'),
    w('table', 'table', 'NOUN', [], 7, 'obl')]]).
cas(f5_chaise_vierge, fr, 'Une chaise de la Vierge est posée sur une table.', [[
    w('Une', 'un', 'DET', ['Definite'='Ind'], 2, 'det'),
    w('chaise', 'chaise', 'NOUN', [], 7, 'nsubj:pass'),
    w('de', 'de', 'ADP', [], 5, 'case'),
    w('la', 'le', 'DET', ['Definite'='Def'], 5, 'det'),
    w('Vierge', 'vierge', 'NOUN', [], 2, 'nmod'),
    w('est', 'être', 'AUX', [], 7, 'aux:pass'),
    w('posée', 'poser', 'VERB', ['VerbForm'='Part'], 0, 'root'),
    w('sur', 'sur', 'ADP', [], 10, 'case'),
    w('une', 'un', 'DET', ['Definite'='Ind'], 10, 'det'),
    w('table', 'table', 'NOUN', [], 7, 'obl')]]).
% un sens seulement / tous les sens
cas(f4_gnaws, en, 'A dog gnaws a bone.', [[
    w('A', 'a', 'DET', ['Definite'='Ind'], 2, 'det'),
    w('dog', 'dog', 'NOUN', [], 3, 'nsubj'),
    w('gnaws', 'gnaw', 'VERB', [], 0, 'root'),
    w('a', 'a', 'DET', ['Definite'='Ind'], 5, 'det'),
    w('bone', 'bone', 'NOUN', [], 3, 'obj')]]).
cas(f4_essuie, fr, 'Un ange essuie le visage.', [[
    w('Un', 'un', 'DET', ['Definite'='Ind'], 2, 'det'),
    w('ange', 'ange', 'NOUN', [], 3, 'nsubj'),
    w('essuie', 'essuyer', 'VERB', [], 0, 'root'),
    w('le', 'le', 'DET', ['Definite'='Def'], 5, 'det'),
    w('visage', 'visage', 'NOUN', [], 3, 'obj')]]).
cas(f4_gnawed_passif, en, 'A bone is gnawed by a dog.', [[
    w('A', 'a', 'DET', ['Definite'='Ind'], 2, 'det'),
    w('bone', 'bone', 'NOUN', [], 4, 'nsubj:pass'),
    w('is', 'be', 'AUX', [], 4, 'aux:pass'),
    w('gnawed', 'gnaw', 'VERB', ['VerbForm'='Part'], 0, 'root'),
    w('by', 'by', 'ADP', [], 7, 'case'),
    w('a', 'a', 'DET', ['Definite'='Ind'], 7, 'det'),
    w('dog', 'dog', 'NOUN', [], 4, 'obl:agent')]]).
cas(f4_gnawed_epithete, en, 'A gnawed bone lies on a table.', [[
    w('A', 'a', 'DET', ['Definite'='Ind'], 3, 'det'),
    w('gnawed', 'gnaw', 'VERB', ['VerbForm'='Part'], 3, 'amod'),
    w('bone', 'bone', 'NOUN', [], 4, 'nsubj'),
    w('lies', 'lie', 'VERB', [], 0, 'root'),
    w('on', 'on', 'ADP', [], 7, 'case'),
    w('a', 'a', 'DET', ['Definite'='Ind'], 7, 'det'),
    w('table', 'table', 'NOUN', [], 4, 'obl')]]).
cas(f4_she_hides, en, 'She hides a coin.', [[
    w('She', 'she', 'PRON', [], 2, 'nsubj'),
    w('hides', 'hide', 'VERB', [], 0, 'root'),
    w('a', 'a', 'DET', ['Definite'='Ind'], 4, 'det'),
    w('coin', 'coin', 'NOUN', [], 2, 'obj')]]).
cas(f4_elle_cache, fr, 'Elle cache une pièce.', [[
    w('Elle', 'elle', 'PRON', [], 2, 'nsubj'),
    w('cache', 'cacher', 'VERB', [], 0, 'root'),
    w('une', 'un', 'DET', ['Definite'='Ind'], 4, 'det'),
    w('pièce', 'pièce', 'NOUN', [], 2, 'obj')]]).
cas(f4_faded, en, 'The signature is faded.', [[
    w('The', 'the', 'DET', ['Definite'='Def'], 2, 'det'),
    w('signature', 'signature', 'NOUN', [], 4, 'nsubj'),
    w('is', 'be', 'AUX', [], 4, 'cop'),
    w('faded', 'faded', 'ADJ', [], 0, 'root')]]).
cas(f4_obliterated, en, 'The signature is obliterated.', [[
    w('The', 'the', 'DET', ['Definite'='Def'], 2, 'det'),
    w('signature', 'signature', 'NOUN', [], 4, 'nsubj'),
    w('is', 'be', 'AUX', [], 4, 'cop'),
    w('obliterated', 'obliterated', 'ADJ', [], 0, 'root')]]).
cas(f3_column_of_temple, en, 'A column of a temple stands in a garden.', [[
    w('A', 'a', 'DET', ['Definite'='Ind'], 2, 'det'),
    w('column', 'column', 'NOUN', [], 6, 'nsubj'),
    w('of', 'of', 'ADP', [], 5, 'case'),
    w('a', 'a', 'DET', ['Definite'='Ind'], 5, 'det'),
    w('temple', 'temple', 'NOUN', [], 2, 'nmod'),
    w('stands', 'stand', 'VERB', [], 0, 'root'),
    w('in', 'in', 'ADP', [], 9, 'case'),
    w('a', 'a', 'DET', ['Definite'='Ind'], 9, 'det'),
    w('garden', 'garden', 'NOUN', [], 6, 'obl')]]).
cas(f3_temple_column, en, 'A temple column stands in a garden.', [[
    w('A', 'a', 'DET', ['Definite'='Ind'], 3, 'det'),
    w('temple', 'temple', 'NOUN', [], 3, 'compound'),
    w('column', 'column', 'NOUN', [], 4, 'nsubj'),
    w('stands', 'stand', 'VERB', [], 0, 'root'),
    w('in', 'in', 'ADP', [], 7, 'case'),
    w('a', 'a', 'DET', ['Definite'='Ind'], 7, 'det'),
    w('garden', 'garden', 'NOUN', [], 4, 'obl')]]).
cas(f3_colonne_de_temple, fr, 'Une colonne de temple repose sur une table.', [[
    w('Une', 'un', 'DET', ['Definite'='Ind'], 2, 'det'),
    w('colonne', 'colonne', 'NOUN', [], 5, 'nsubj'),
    w('de', 'de', 'ADP', [], 4, 'case'),
    w('temple', 'temple', 'NOUN', [], 2, 'nmod'),
    w('repose', 'reposer', 'VERB', [], 0, 'root'),
    w('sur', 'sur', 'ADP', [], 8, 'case'),
    w('une', 'un', 'DET', ['Definite'='Ind'], 8, 'det'),
    w('table', 'table', 'NOUN', [], 5, 'obl')]]).
cas(f3_bulletin_about, en, 'A bulletin about a siege lies on a table.', [[
    w('A', 'a', 'DET', ['Definite'='Ind'], 2, 'det'),
    w('bulletin', 'bulletin', 'NOUN', [], 6, 'nsubj'),
    w('about', 'about', 'ADP', [], 5, 'case'),
    w('a', 'a', 'DET', ['Definite'='Ind'], 5, 'det'),
    w('siege', 'siege', 'NOUN', [], 2, 'nmod'),
    w('lies', 'lie', 'VERB', [], 0, 'root'),
    w('on', 'on', 'ADP', [], 9, 'case'),
    w('a', 'a', 'DET', ['Definite'='Ind'], 9, 'det'),
    w('table', 'table', 'NOUN', [], 6, 'obl')]]).
cas(f3_bulletin_de_chasse, fr, 'Un bulletin de chasse repose sur une table.', [[
    w('Un', 'un', 'DET', ['Definite'='Ind'], 2, 'det'),
    w('bulletin', 'bulletin', 'NOUN', [], 5, 'nsubj'),
    w('de', 'de', 'ADP', [], 4, 'case'),
    w('chasse', 'chasse', 'NOUN', [], 2, 'nmod'),
    w('repose', 'reposer', 'VERB', [], 0, 'root'),
    w('sur', 'sur', 'ADP', [], 8, 'case'),
    w('une', 'un', 'DET', ['Definite'='Ind'], 8, 'det'),
    w('table', 'table', 'NOUN', [], 5, 'obl')]]).
% F2 : un défini ancré par un complément
cas(f2_sur_le_bord, fr, 'Un homme sur le bord de l\'eau dort.', [[
    w('Un', 'un', 'DET', ['Definite'='Ind'], 2, 'det'),
    w('homme', 'homme', 'NOUN', [], 9, 'nsubj'),
    w('sur', 'sur', 'ADP', [], 5, 'case'),
    w('le', 'le', 'DET', ['Definite'='Def'], 5, 'det'),
    w('bord', 'bord', 'NOUN', [], 2, 'nmod'),
    w('de', 'de', 'ADP', [], 8, 'case'),
    w('l\'', 'le', 'DET', ['Definite'='Def'], 8, 'det'),
    w('eau', 'eau', 'NOUN', [], 5, 'nmod'),
    w('dort', 'dormir', 'VERB', [], 0, 'root')]]).
cas(f2_au_bord, fr, 'Un homme au bord de l\'eau dort.', [[
    w('Un', 'un', 'DET', ['Definite'='Ind'], 2, 'det'),
    w('homme', 'homme', 'NOUN', [], 8, 'nsubj'),
    w('au', 'le', 'DET', ['Definite'='Def'], 4, 'det'),
    w('bord', 'bord', 'NOUN', [], 2, 'nmod'),
    w('de', 'de', 'ADP', [], 7, 'case'),
    w('l\'', 'le', 'DET', ['Definite'='Def'], 7, 'det'),
    w('eau', 'eau', 'NOUN', [], 4, 'nmod'),
    w('dort', 'dormir', 'VERB', [], 0, 'root')]]).
cas(f2_at_the_edge, en, 'A man stands at the edge of the water.', [[
    w('A', 'a', 'DET', ['Definite'='Ind'], 2, 'det'),
    w('man', 'man', 'NOUN', [], 3, 'nsubj'),
    w('stands', 'stand', 'VERB', [], 0, 'root'),
    w('at', 'at', 'ADP', [], 6, 'case'),
    w('the', 'the', 'DET', ['Definite'='Def'], 6, 'det'),
    w('edge', 'edge', 'NOUN', [], 3, 'obl'),
    w('of', 'of', 'ADP', [], 9, 'case'),
    w('the', 'the', 'DET', ['Definite'='Def'], 9, 'det'),
    w('water', 'water', 'NOUN', [], 6, 'nmod')]]).
cas(f2_bord_seul, fr, 'Le bord est large.', [[
    w('Le', 'le', 'DET', ['Definite'='Def'], 2, 'det'),
    w('bord', 'bord', 'NOUN', [], 4, 'nsubj'),
    w('est', 'être', 'AUX', [], 4, 'cop'),
    w('large', 'large', 'ADJ', [], 0, 'root')]]).
cas(f2_lower_edge_panel, en, 'The lower edge of the panel is torn.', [[
    w('The', 'the', 'DET', ['Definite'='Def'], 3, 'det'),
    w('lower', 'lower', 'ADJ', [], 3, 'amod'),
    w('edge', 'edge', 'NOUN', [], 8, 'nsubj'),
    w('of', 'of', 'ADP', [], 6, 'case'),
    w('the', 'the', 'DET', ['Definite'='Def'], 6, 'det'),
    w('panel', 'panel', 'NOUN', [], 3, 'nmod'),
    w('is', 'be', 'AUX', [], 8, 'cop'),
    w('torn', 'torn', 'ADJ', [], 0, 'root')]]).
cas(f2_lower_edge_tapestry, en, 'The lower edge of the tapestry is torn.', [[
    w('The', the, 'DET', ['Definite'='Def'], 3, det), w(lower, lower, 'ADJ', [], 3, amod), w(edge, edge, 'NOUN', [], 8, nsubj),
    w(of, of, 'ADP', [], 6, case), w(the, the, 'DET', ['Definite'='Def'], 6, det), w(tapestry, tapestry, 'NOUN', [], 3, nmod),
    w(is, be, 'AUX', [], 8, cop), w(torn, torn, 'ADJ', [], 0, root)]]).
cas(f2_bord_de_ce_panneau, fr, 'Le bord de ce panneau est sombre.', [[
    w('Le', 'le', 'DET', ['Definite'='Def'], 2, 'det'),
    w('bord', 'bord', 'NOUN', [], 7, 'nsubj'),
    w('de', 'de', 'ADP', [], 5, 'case'),
    w('ce', 'ce', 'DET', ['PronType'='Dem'], 5, 'det'),
    w('panneau', 'panneau', 'NOUN', [], 2, 'nmod'),
    w('est', 'être', 'AUX', [], 7, 'cop'),
    w('sombre', 'sombre', 'ADJ', [], 0, 'root')]]).
cas(f2_margin_of_painting, en, 'The margin of a painting is torn.', [[
    w('The', 'the', 'DET', ['Definite'='Def'], 2, 'det'),
    w('margin', 'margin', 'NOUN', [], 7, 'nsubj'),
    w('of', 'of', 'ADP', [], 5, 'case'),
    w('a', 'a', 'DET', ['Definite'='Ind'], 5, 'det'),
    w('painting', 'painting', 'NOUN', [], 2, 'nmod'),
    w('is', 'be', 'AUX', [], 7, 'cop'),
    w('torn', 'torn', 'ADJ', [], 0, 'root')]]).
cas(f2_water_s_edge, en, 'The water\'s edge is muddy.', [[
    w('The', 'the', 'DET', ['Definite'='Def'], 2, 'det'),
    w('water', 'water', 'NOUN', [], 4, 'nmod:poss'),
    w('\'s', '\'s', 'PART', [], 2, 'case'),
    w('edge', 'edge', 'NOUN', [], 6, 'nsubj'),
    w('is', 'be', 'AUX', [], 6, 'cop'),
    w('muddy', 'muddy', 'ADJ', [], 0, 'root')]]).
% F5 sans cumul
cas(f5_planche_manuel, fr, 'Une planche d\'un manuel montre un navire.', [[
    w('Une', 'un', 'DET', ['Definite'='Ind'], 2, 'det'),
    w('planche', 'planche', 'NOUN', [], 6, 'nsubj'),
    w('d\'', 'de', 'ADP', [], 5, 'case'),
    w('un', 'un', 'DET', ['Definite'='Ind'], 5, 'det'),
    w('manuel', 'manuel', 'NOUN', [], 2, 'nmod'),
    w('montre', 'montrer', 'VERB', [], 0, 'root'),
    w('un', 'un', 'DET', ['Definite'='Ind'], 8, 'det'),
    w('navire', 'navire', 'NOUN', [], 6, 'obj')]]).
cas(f5_plate_of_primer, en, 'A plate of a primer shows a ship.', [[
    w('A', 'a', 'DET', ['Definite'='Ind'], 2, 'det'),
    w('plate', 'plate', 'NOUN', [], 6, 'nsubj'),
    w('of', 'of', 'ADP', [], 5, 'case'),
    w('a', 'a', 'DET', ['Definite'='Ind'], 5, 'det'),
    w('primer', 'primer', 'NOUN', [], 2, 'nmod'),
    w('shows', 'show', 'VERB', [], 0, 'root'),
    w('a', 'a', 'DET', ['Definite'='Ind'], 8, 'det'),
    w('ship', 'ship', 'NOUN', [], 6, 'obj')]]).
% F5 : noms d'action et d'événement
cas(f5_baptism, en, 'The baptism of Christ.', [[
    w('The', 'the', 'DET', ['Definite'='Def'], 2, 'det'),
    w('baptism', 'baptism', 'NOUN', [], 0, 'root'),
    w('of', 'of', 'ADP', [], 4, 'case'),
    w('Christ', 'Christ', 'PROPN', [], 2, 'nmod'),
    w('.', '.', 'PUNCT', [], 2, 'punct')]]).
cas(f5_birth, en, 'The birth of Christ.', [[
    w('The', 'the', 'DET', ['Definite'='Def'], 2, 'det'),
    w('birth', 'birth', 'NOUN', [], 0, 'root'),
    w('of', 'of', 'ADP', [], 4, 'case'),
    w('Christ', 'Christ', 'PROPN', [], 2, 'nmod'),
    w('.', '.', 'PUNCT', [], 2, 'punct')]]).
cas(f5_adoration_bergers, fr, 'L\'adoration des bergers.', [[
    w('L\'', 'le', 'DET', ['Definite'='Def'], 2, 'det'),
    w('adoration', 'adoration', 'NOUN', [], 0, 'root'),
    w('des', 'de', 'ADP', [], 4, 'case'),
    w('bergers', 'berger', 'NOUN', ['Number'='Plur'], 2, 'nmod'),
    w('.', '.', 'PUNCT', [], 2, 'punct')]]).
cas(f5_construction_tower, en, 'The construction of a tower.', [[
    w('The', 'the', 'DET', ['Definite'='Def'], 2, 'det'),
    w('construction', 'construction', 'NOUN', [], 0, 'root'),
    w('of', 'of', 'ADP', [], 5, 'case'),
    w('a', 'a', 'DET', ['Definite'='Ind'], 5, 'det'),
    w('tower', 'tower', 'NOUN', [], 2, 'nmod'),
    w('.', '.', 'PUNCT', [], 2, 'punct')]]).
cas(f5_sister_of_monk, en, 'A sister of a monk sings.', [[
    w('A', 'a', 'DET', ['Definite'='Ind'], 2, 'det'),
    w('sister', 'sister', 'NOUN', [], 6, 'nsubj'),
    w('of', 'of', 'ADP', [], 5, 'case'),
    w('a', 'a', 'DET', ['Definite'='Ind'], 5, 'det'),
    w('monk', 'monk', 'NOUN', [], 2, 'nmod'),
    w('sings', 'sing', 'VERB', [], 0, 'root')]]).
% F5 : coréférence par le titre
cas(f5_jerome_saint, en, 'The chair of saint Jerome stands by the window; the saint reads.', [[
    w('The', 'the', 'DET', ['Definite'='Def'], 2, 'det'),
    w('chair', 'chair', 'NOUN', [], 6, 'nsubj'),
    w('of', 'of', 'ADP', [], 5, 'case'),
    w('saint', 'saint', 'PROPN', [], 5, 'compound'),
    w('Jerome', 'Jerome', 'PROPN', [], 2, 'nmod'),
    w('stands', 'stand', 'VERB', [], 0, 'root'),
    w('by', 'by', 'ADP', [], 9, 'case'),
    w('the', 'the', 'DET', ['Definite'='Def'], 9, 'det'),
    w('window', 'window', 'NOUN', [], 6, 'obl'),
    w(';', ';', 'PUNCT', [], 13, 'punct'),
    w('the', 'the', 'DET', ['Definite'='Def'], 12, 'det'),
    w('saint', 'saint', 'NOUN', [], 13, 'nsubj'),
    w('reads', 'read', 'VERB', [], 6, 'parataxis'),
    w('.', '.', 'PUNCT', [], 6, 'punct')]]).
cas(f5_jerome_monk, en, 'The chair of saint Jerome stands by the window; the monk reads.', [[
    w('The', 'the', 'DET', ['Definite'='Def'], 2, 'det'),
    w('chair', 'chair', 'NOUN', [], 6, 'nsubj'),
    w('of', 'of', 'ADP', [], 5, 'case'),
    w('saint', 'saint', 'PROPN', [], 5, 'compound'),
    w('Jerome', 'Jerome', 'PROPN', [], 2, 'nmod'),
    w('stands', 'stand', 'VERB', [], 0, 'root'),
    w('by', 'by', 'ADP', [], 9, 'case'),
    w('the', 'the', 'DET', ['Definite'='Def'], 9, 'det'),
    w('window', 'window', 'NOUN', [], 6, 'obl'),
    w(';', ';', 'PUNCT', [], 13, 'punct'),
    w('the', 'the', 'DET', ['Definite'='Def'], 12, 'det'),
    w('monk', 'monk', 'NOUN', [], 13, 'nsubj'),
    w('reads', 'read', 'VERB', [], 6, 'parataxis'),
    w('.', '.', 'PUNCT', [], 6, 'punct')]]).
cas(f5_jerome_nie, en, 'The chair of saint Jerome stands by the window; no saint reads.', [[
    w('The', 'the', 'DET', ['Definite'='Def'], 2, 'det'),
    w('chair', 'chair', 'NOUN', [], 6, 'nsubj'),
    w('of', 'of', 'ADP', [], 5, 'case'),
    w('saint', 'saint', 'PROPN', [], 5, 'compound'),
    w('Jerome', 'Jerome', 'PROPN', [], 2, 'nmod'),
    w('stands', 'stand', 'VERB', [], 0, 'root'),
    w('by', 'by', 'ADP', [], 9, 'case'),
    w('the', 'the', 'DET', ['Definite'='Def'], 9, 'det'),
    w('window', 'window', 'NOUN', [], 6, 'obl'),
    w(';', ';', 'PUNCT', [], 13, 'punct'),
    w('no', 'no', 'DET', ['PronType'='Neg'], 12, 'det'),
    w('saint', 'saint', 'NOUN', [], 13, 'nsubj'),
    w('reads', 'read', 'VERB', [], 6, 'parataxis'),
    w('.', '.', 'PUNCT', [], 6, 'punct')]]).
cas(f5_saint_avant, en, 'A saint reads. The chair of saint Jerome is empty.', [[
    w('A', 'a', 'DET', ['Definite'='Ind'], 2, 'det'),
    w('saint', 'saint', 'NOUN', [], 3, 'nsubj'),
    w('reads', 'read', 'VERB', [], 0, 'root'),
    w('.', '.', 'PUNCT', [], 3, 'punct')], [
    w('The', 'the', 'DET', ['Definite'='Def'], 2, 'det'),
    w('chair', 'chair', 'NOUN', [], 7, 'nsubj'),
    w('of', 'of', 'ADP', [], 5, 'case'),
    w('saint', 'saint', 'PROPN', [], 5, 'compound'),
    w('Jerome', 'Jerome', 'PROPN', [], 2, 'nmod'),
    w('is', 'be', 'AUX', [], 7, 'cop'),
    w('empty', 'empty', 'ADJ', [], 0, 'root')]]).
cas(f5_jerome_fr, fr, 'La chaise de saint Jérôme est devant la fenêtre ; le saint lit.', [[
    w('La', 'le', 'DET', ['Definite'='Def'], 2, 'det'),
    w('chaise', 'chaise', 'NOUN', [], 9, 'nsubj'),
    w('de', 'de', 'ADP', [], 4, 'case'),
    w('saint', 'saint', 'NOUN', [], 2, 'nmod'),
    w('Jérôme', 'Jérôme', 'PROPN', [], 4, 'flat:name'),
    w('est', 'être', 'AUX', [], 9, 'cop'),
    w('devant', 'devant', 'ADP', [], 9, 'case'),
    w('la', 'le', 'DET', ['Definite'='Def'], 9, 'det'),
    w('fenêtre', 'fenêtre', 'NOUN', [], 0, 'root'),
    w(';', ';', 'PUNCT', [], 13, 'punct'),
    w('le', 'le', 'DET', ['Definite'='Def'], 12, 'det'),
    w('saint', 'saint', 'NOUN', [], 13, 'nsubj'),
    w('lit', 'lire', 'VERB', [], 9, 'parataxis'),
    w('.', '.', 'PUNCT', [], 9, 'punct')]]).

% les phrases sans marqueur de récit (le chemin historique et le chemin du noyau les lisent de même)
sans_marqueur(Id) :- cas(Id, _, _, _), \+ sub_atom(Id, 0, _, _, d_selon).

% ------------------------------------------------------------------------------------------------------------------
% F1. L'œuvre comme sujet d'une représentation (§ 2, F1)

:- begin_tests(figuration_f1, [setup(preparer_k(A)), cleanup(restaurer_k(A))]).

% F1, § 2 : sujet indéfini (« A woodcut shows a ship ») : œuvre ; l'objet reste figuré ; l'événement garde les siens
test(f1_s2_sujet_indefini_en) :- verifier(f1_woodcut, [f1], [e_1_2-oeuvre, e_1_5-figure, v_1_3-inchange]).
% F1, § 2 : sujet défini, « depict »
test(f1_s2_sujet_defini_en) :- verifier(f1_tapestry, [f1], [e_1_2-oeuvre, e_1_5-figure, v_1_3-inchange]).
% F1, § 2 et § 3 : en français, par les sens WOLF, sujet indéfini
test(f1_s2_sujet_indefini_fr) :- verifier(f1_gravure, [f1], [e_1_2-oeuvre, e_1_5-figure]).
% F1, § 2 : en français, sujet défini, « montrer »
test(f1_s2_sujet_defini_fr) :- verifier(f1_tapisserie, [f1], [e_1_2-oeuvre, e_1_5-figure]).
% F1, § 2 (cas limite) : un nom qui a aussi des sens hors de la classe (« view ») : la règle s'applique quand même
test(f1_s2_limite_nom_polysemique) :- verifier(f1_view, [f1], [e_1_2-oeuvre, e_1_5-figure]).
% F1 et § 2 (préambule) : la règle s'applique à l'entité et à ses assertions de propriété
test(f1_s2_propriete_du_sujet) :- verifier(f1_coloured, [f1], [e_1_3-oeuvre, q_1_2-oeuvre, e_1_6-figure]).
% F1, § 2 (cas limite) : un objet de la classe reste figuré ; § 2 F2 : indéfini, pas sujet (toutes les règles)
test(f1_s2_limite_objet_de_la_classe) :- toutes(R), verifier(f1_objet_de_la_classe, R, [e_1_2-oeuvre, e_1_5-figure]).
% F1, § 2 et § 4 (contre-exemple) : « a painting hangs on the wall » ne change pas, toutes règles actives
test(f1_s4_painting_hangs) :- toutes(R), identique(c_painting_wall, R).
test(f1_s4_tableau_accroche) :- toutes(R), identique(c_tableau_mur, R).
% F1, § 2 (contre-exemple) : le sujet n'a pas de sens de la classe : une figure qui montre (en, fr)
test(f1_s2_une_femme_montre) :- toutes(R), identique(f1_c_woman_shows, R).
test(f1_s2_une_femme_montre_fr) :- toutes(R), identique(f1_c_femme_montre, R).
% F1, § 2 (contre-exemple) : une personne nommée, même si son nom est un mot de la classe
test(f1_s2_personne_nommee) :- identique(f1_c_nom_de_personne, [f1]).
% F1, § 2 (contre-exemple) : sujet d'un verbe qui n'est pas de représentation
test(f1_s2_autre_verbe) :- toutes(R), identique(f1_c_woodcut_lies, R).

% § 2, « F1 prime sur F2 » : un sujet de représentation défini est de l'œuvre, sans modalité non_affirme (en, fr)
test(f1_s2_prime_sur_f2_en) :- toutes(R), verifier(f1_tapestry, R, [e_1_2-oeuvre_affirme, e_1_5-figure]).
test(f1_s2_prime_sur_f2_fr) :- toutes(R), verifier(f1_tapisserie, R, [e_1_2-oeuvre_affirme, e_1_5-figure]).
% § 2 (contre-exemple) : sans prédicat de représentation, F2 s'applique même si f1 est active
test(f1_s2_sans_representation_f2_reste) :- verifier(f2_this_painting, [f1, f2], [e_1_2-non_affirme]).
% § 2 (cas limite) : l'ordre est celui de la spécification, non celui de la liste
test(f1_s2_limite_ordre_de_la_liste) :- verifier(f1_tapestry, [f2, f1], [e_1_2-oeuvre_affirme, e_1_5-figure]).

:- end_tests(figuration_f1).

% ------------------------------------------------------------------------------------------------------------------
% F2. L'œuvre désignée par un défini sans antécédent (§ 2, F2)

:- begin_tests(figuration_f2, [setup(preparer_k(A)), cleanup(restaurer_k(A))]).

% F2, § 2 : partie de l'œuvre, défini : non_affirme, « jamais oeuvre d'office » (la portée reste)
test(f2_s2_partie_definie_en) :- verifier(f2_margin, [f2], [e_1_2-non_affirme]).
% F2, § 2 (et § 1, « outside the picture ») : support défini ; le reste de la scène est inchangé
test(f2_s2_outside_the_picture) :- verifier(f2_outside, [f2], [e_1_3-non_affirme, e_1_6-figure]).
% F2, § 2 : déterminant démonstratif
test(f2_s2_demonstratif) :- verifier(f2_this_painting, [f2], [e_1_2-non_affirme]).
% F2, § 2 : possessif de l'œuvre
test(f2_s2_possessif) :- verifier(f2_its_margin, [f2], [e_1_2-non_affirme]).
% F2, § 2 (1.2) : « son », « sa », « ses » ne marquent pas l'humain : ils ne déclenchent pas F2, même quand le nom a un
% sens de la classe. Contre-exemples : « its » (ci-dessus), et les mêmes noms avec un défini ou un démonstratif
test(f2_s2_possessif_francais_sa) :- toutes(R), verifier(f2_sa_marge, R, [e_1_2-figure]), identique(f2_sa_marge, R).
test(f2_s2_possessif_francais_son) :- toutes(R), identique(f2_son_cadre, R).
test(f2_s2_possessif_francais_ses_epaules) :-
    toutes(R), verifier(f2_berger, R, [e_1_8-figure]), identique(f2_berger, R).
test(f2_s2_possessif_francais_son_etude) :-
    toutes(R), verifier(f2_jerome, R, [e_1_6-figure]), identique(f2_jerome, R).
test(f2_s2_limite_possessif_francais_pluriel) :- identique(f2_ses_marges, [f2]).
test(f2_s2_defini_les_epaules) :- verifier(f2_les_epaules, [f2], [e_1_2-non_affirme]).
test(f2_s2_demonstratif_cette_etude) :- verifier(f2_cette_etude, [f2], [e_1_2-non_affirme]).
% contre-exemples : un possessif humain ou de première personne
test(f2_s2_possessif_humain) :- identique(f2_c_his_frame, [f2]).
test(f2_s2_possessif_premiere_personne) :- identique(f2_c_my_frame, [f2]).
% F2, § 2 : en français (« la marge », « le cadre »)
test(f2_s2_marge_fr) :- verifier(f2_marge, [f2], [e_1_2-non_affirme]).
test(f2_s2_cadre_fr) :- verifier(f2_cadre, [f2], [e_1_2-non_affirme]).
% F2, § 2 (contre-exemple) : un antécédent figuré de même lemme : la reprise définie ne change pas (en, fr)
test(f2_s2_antecedent_figure_en) :- verifier(f2_c_antecedent, [f2], [e_1_2-figure, e_2_2-figure]).
test(f2_s2_antecedent_figure_fr) :- verifier(f2_c_antecedent_fr, [f2], [e_1_2-figure, e_2_2-figure]).
% F2, § 2 et § 4 (contre-exemple) : un indéfini qui n'est pas sujet de représentation reste figuré
test(f2_s4_painting_hangs) :- identique(c_painting_wall, [f2]).
test(f2_s4_tableau_accroche) :- identique(c_tableau_mur, [f2]).
% F2, § 2 (contre-exemple) : un défini hors des deux classes
test(f2_s2_defini_hors_classe) :- toutes(R), identique(f2_c_dog, R).
% F2, § 2 (cas limite) : un antécédent de statut œuvre n'est pas un antécédent figuré
test(f2_s2_limite_antecedent_oeuvre) :- verifier(f2_oeuvre_antecedent, [f1, f2], [e_1_2-oeuvre, e_2_2-non_affirme]).
% F2, § 2 (cas limite) : une première mention définie ne sert pas d'antécédent figuré à la seconde
test(f2_s2_limite_deux_definis) :- verifier(f2_deux_definis, [f2], [e_1_2-non_affirme, e_2_2-non_affirme]).
% F2, § 2 (cas limite) : l'antécédent est « de même lemme » ; un autre nom d'œuvre n'en est pas un
test(f2_s2_limite_autre_lemme) :- verifier(f2_autre_lemme, [f2], [e_1_2-figure, e_2_2-non_affirme]).

:- end_tests(figuration_f2).

% ------------------------------------------------------------------------------------------------------------------
% F3. Les compléments d'un nom de l'œuvre ou d'un nom de texte ; les objets d'un verbe de communication (§ 2, F3)

:- begin_tests(figuration_f3, [setup(preparer_k(A)), cleanup(restaurer_k(A))]).

% F3, § 2 (puce 2) : le modifieur d'un nom de texte dit son contenu : mentionné ; le nom de texte reste figuré
test(f3_s2_weather_note) :- verifier(f3_weather_note, [f3], [e_1_2-source, e_1_3-figure, e_1_7-figure]).
test(f3_s2_manual_compound) :- verifier(f3_manual, [f3], [e_1_2-source, e_1_3-figure, e_1_7-figure]).
% F3, § 2 (puce 2) : en français, « un manuel de chasse »
test(f3_s2_manuel_de_chasse) :- verifier(f3_manuel_de_chasse, [f3], [e_1_4-source, e_1_2-figure, e_1_8-figure]).
% F3, § 2 (puce 1) : le complément d'un nom de l'œuvre partage son statut (« … d'un manuel »)
test(f3_s2_complement_d_oeuvre_fr) :- verifier(f3_gravure_d_un_manuel, [f1, f3], [e_1_2-oeuvre, e_1_5-oeuvre, e_1_8-figure]).
% F3, § 2 (puce 1) : et ses conjoints
test(f3_s2_complement_et_conjoint_en) :-
    verifier(f3_woodcut_from_primer, [f1, f3], [e_1_2-oeuvre, e_1_5-oeuvre, e_1_8-oeuvre, e_1_11-figure]).
% F3, § 2 (puce 1) : le complément d'une tête de statut F2 partage ce statut ; 1.4 : « the lower edge of the tapestry »
% reste F2 parce que son complément est un nom de l'œuvre. (« panel » est déjà de portée oeuvre pour le lecteur : la
% tapisserie, représentée sans l'option, rend le partage observable)
test(f3_s2_complement_d_une_tete_f2) :- verifier(f2_lower_edge_tapestry, [f2, f3], [e_1_3-non_affirme, e_1_6-non_affirme]).
% 1.4 (inverse le test de la 1.3) : « the left margin of the ledger » est ancrée par « the ledger », qui n'est pas un nom
% de l'œuvre : ni F2 ni, par suite, F3
test(f3_s2_tete_ancree_par_un_complement) :- identique(f3_margin_of_ledger, [f2, f3]).
% F3, § 2 (puce 3) : objet d'un verbe dont tous les sens sont de communication : mentionné ; le sujet ne change pas
test(f3_s2_objet_mentionne) :- verifier(f3_mentions, [f3], [e_1_5-source, e_1_2-figure]).
% F3, § 2 (puce 3) : obl introduit par « about »
test(f3_s2_about) :- verifier(f3_speaks_about, [f3], [e_1_6-source, e_1_2-figure]).
% F3, § 2 (puce 3) : « de » de sujet, en français
test(f3_s2_de_de_sujet) :- verifier(f3_parle_d_un_siege, [f3], [e_1_6-source, e_1_2-figure]).
% F3, § 2 (puce 3) : la complétive : le référent qu'elle introduit est mentionné
test(f3_s2_completive) :- verifier(f3_announces_that, [f3], [e_1_6-source, e_1_2-figure]).
% F3, § 2 (exception de la représentation) : le sujet d'un nom de représentation figurée est figuré (en, fr)
test(f3_s2_exception_view_of_harbour) :- toutes(R), verifier(f3_view_of_harbour, R, [e_1_5-figure, e_1_2-figure]).
test(f3_s2_exception_portrait_de_femme) :- toutes(R), verifier(f3_portrait_de_femme, R, [e_1_4-figure]).
% F3, § 2 (exception, cas limite) : le nom de représentation est de l'œuvre : son sujet reste figuré
test(f3_s2_limite_exception_tete_oeuvre) :-
    verifier(f3_portrait_shows, [f1, f3], [e_1_2-oeuvre, e_1_5-figure, e_1_8-figure]).
% F3, § 2 (exception, cas limite) : elle ne s'applique pas aux noms de la classe texte
test(f3_s2_limite_pas_d_exception_pour_un_texte) :- verifier(f3_note_of_debt, [f3], [e_1_5-source, e_1_2-figure, e_1_9-figure]).
% F3, § 2 et § 4 (contre-exemple) : le sujet et le destinataire ne changent pas (l'Annonciation) (en, fr)
test(f3_s4_angel_speaks_to_mary) :- toutes(R), identique(c_angel_speaks, R).
test(f3_s4_ange_parle_a_marie) :- toutes(R), identique(c_ange_parle, R).
% F3, § 2 et § 4 (contre-exemple) : « a man writes a letter » : un verbe à sens mêlés ne change rien (en, fr)
test(f3_s4_man_writes_a_letter) :- toutes(R), identique(c_man_letter, R).
test(f3_s4_un_homme_ecrit_une_lettre) :- toutes(R), identique(c_homme_lettre, R).
% F3, § 1 et § 2 : « a caption mentions the donor » : mentionné ; « a label names the donor » : inchangé
test(f3_s1_caption_mentions_the_donor) :- verifier(f3_caption, [f3], [e_1_5-source, e_1_2-figure]).
test(f3_s2_label_names_the_donor) :- toutes(R), identique(f3_label_names, R).
% F3, § 2 (cas limite) : un verbe à sens mêlés ne change rien non plus à sa complétive
test(f3_s2_limite_completive_verbe_mele) :- identique(f3_write_that, [f3]).
% F3, § 2 : la complétive d'un verbe de pure communication : entités, événements, relations et propriétés ; le verbe
% et son sujet ne changent pas
test(f3_s2_completive_evenement) :- verifier(f3_announces_that, [f3], [v_1_7-source, v_1_3-inchange]).
test(f3_s2_completive_avec_lieu) :-
    verifier(f3_announces_garden, [f3], [e_1_6-source, e_1_10-source, v_1_7-source, e_1_2-figure, v_1_3-inchange]).
test(f3_s2_completive_relation) :-
    verifier(f3_announces_relation, [f3], [e_1_6-source, e_1_9-source, r_1_9-source, q_1_11-source, e_1_2-figure,
                                           v_1_3-inchange]).
% F3, § 2 : un prédicat `representer` n'est jamais un verbe de communication, même si tous ses sens sont de
% verb.communication : ses objets restent figurés
test(f3_s2_representer_jamais_communiquer) :- toutes(R), identique(f3_scroll_illustrates, R).
test(f3_s2_representer_jamais_communiquer_oeuvre) :-
    toutes(R), verifier(f3_woodcut_illustrates, R, [e_1_2-oeuvre_affirme, e_1_5-figure, v_1_3-inchange]).
% F3, § 2 (puce 2) : nmod d'un nom de texte introduit par « about » : contenu
test(f3_s2_note_about) :- verifier(f3_note_about, [f3], [e_1_5-source, e_1_2-figure, e_1_9-figure]).
% F3, § 2 (contre-exemple) : une préposition de lieu ne dit pas le contenu (« une étiquette sur une bouteille »)
test(f3_s2_label_on_a_bottle) :- toutes(R), identique(f3_label_on_bottle, R).
test(f3_s2_etiquette_sur_une_bouteille) :- toutes(R), identique(f3_etiquette_sur_bouteille, R).
% F3, § 2 (exception, 1.1) : elle vaut pour compound et « de » sous une tête de l'œuvre
test(f3_s2_exception_compound) :-
    toutes(R), verifier(f3_harbour_view_shows, R, [e_1_3-oeuvre_affirme, e_1_2-figure, e_1_6-figure]).
test(f3_s2_exception_de) :-
    toutes(R), verifier(f3_portrait_de_femme_montre, R, [e_1_2-oeuvre_affirme, e_1_4-figure, e_1_7-figure]).
% F3, § 2 (contre-exemple) : un verbe hors de la classe ne mentionne pas
test(f3_s2_verbe_hors_classe) :- identique(f3_c_carries, [f3]).
% F3, § 2 (contre-exemple) : un complément qui n'est ni d'un nom de texte ni d'un nom de l'œuvre
test(f3_s2_complement_d_un_nom_ordinaire) :- identique(f5_chair_of_abbot, [f3]).

:- end_tests(figuration_f3).

% ------------------------------------------------------------------------------------------------------------------
% « Ordre et quantificateurs » (§ 2) : une attestation positive l'emporte sur une règle de retrait

:- begin_tests(figuration_quantificateurs, [setup(preparer_k(A)), cleanup(restaurer_k(A))]).

% « the hand of the saint » garde le saint : « hand » a un sens de partie du corps et un sens de la classe texte
test(q_s2_hand_of_the_saint) :- toutes(R), identique(q_hand_of_saint, R).
test(q_s2_saint_s_hand) :- toutes(R), identique(q_saint_s_hand, R).
test(q_s2_main_d_un_saint) :- toutes(R), identique(q_main_du_saint, R).
% contre-exemple : un nom de texte sans sens attestant dit le contenu
test(q_s2_texte_sans_attestation) :- toutes(R), lire(R, f3_note_of_debt, Fs), qualifs(Fs, e_1_5, q(source, _, _)).
% cas limite : « F3 seule » ne mentionne pas le saint non plus, ni « F5 seule » ne le suppose
test(q_s2_limite_regle_seule) :- identique(q_hand_of_saint, [f3]), identique(q_hand_of_saint, [f5]).

:- end_tests(figuration_quantificateurs).

% ------------------------------------------------------------------------------------------------------------------
% F4. La non-visibilité et la question ouverte (§ 2, F4)

:- begin_tests(figuration_f4, [setup(preparer_k(A)), cleanup(restaurer_k(A))]).

% F4, § 2 : sujet d'un passif de non-visibilité (§ 1 : « the key is hidden in her sleeve ») ; le lieu reste figuré
test(f4_s2_passif_en) :- verifier(f4_key_hidden, [f4], [e_1_2-non_affirme, e_1_7-figure]).
test(f4_s2_passif_fr) :- verifier(f4_clef_cachee, [f4], [e_1_2-non_affirme, e_1_7-figure]).
% F4, § 2 et § 3 : « lost »
test(f4_s2_perdu) :- verifier(f4_hand_lost, [f4], [e_1_3-non_affirme]).
% F4, § 2 : nom modifié par le participe ; celui qui le tient reste figuré
test(f4_s2_participe_epithete) :- verifier(f4_hidden_dagger, [f4], [e_1_6-non_affirme, e_1_2-figure]).
% F4, § 2 : sujet d'un attribut (en, fr)
test(f4_s2_attribut_illegible) :- verifier(f4_date_illegible, [f4], [e_1_2-non_affirme]).
test(f4_s2_attribut_illisible) :- verifier(f4_illisible, [f4], [e_1_2-non_affirme]).
% F4, § 3 (cas limite, 1.3) : ni les satellites des adjectifs (sim/2 : « undecipherable » ne change pas), ni la troponymie
% des verbes de retrait (1.1) : « bury » (troponyme de « hide »), « die » (troponyme de « disappear ») ne retirent rien
test(f4_s3_limite_satellite) :- identique(f4_satellite, [f4]).
test(f4_s3_limite_troponyme_de_hide) :- identique(f4_troponyme, [f4]).
test(f4_s3_troponyme_dying_man) :- toutes(R), identique(f4_c_dying, R).
test(f4_s3_troponyme_has_died) :- toutes(R), identique(f4_c_died, R).
% F4, § 2 (1.1) : sujet d'un intransitif (« has disappeared ») ; objet d'un verbe actif (en, fr)
% F4, § 2 (1.2) : le sujet d'un intransitif fini n'en est pas, même si le verbe a un sens de disparition
test(f4_s2_intransitif_has_disappeared) :- toutes(R), identique(f4_disparu, R).
test(f4_s2_intransitif_the_guard_leaves) :- toutes(R), identique(f4_guard_leaves, R).
test(f4_s2_intransitif_le_garde_part) :- toutes(R), identique(f4_garde_part, R).
test(f4_s2_intransitif_une_clef_manque) :- toutes(R), identique(f4_clef_manque, R).
% (cas limite) le même sens au participe, nom modifié : retiré
test(f4_s2_limite_participe_de_disparition) :- verifier(f4_vanished_key, [f4], [e_1_3-non_affirme, e_1_7-figure]).
% F4, § 2 et § 3 (1.2) : l'adjectif « lost » (« perdu ») retire ; le verbe « lose » (« perdre ») non
test(f4_s2_adjectif_lost_lower_part) :- verifier(f4_lower_part, [f4], [e_1_3-non_affirme]).
test(f4_s2_adjectif_perdue) :- verifier(f4_partie_perdue, [f4], [e_1_2-non_affirme]).
test(f4_s2_adjectif_lost_epithete) :- verifier(f4_lost_letter, [f4], [e_1_6-non_affirme, e_1_2-figure]).
test(f4_s2_verbe_loses_a_battle) :- toutes(R), verifier(f4_loses_battle, R, [e_1_4-figure]), identique(f4_loses_battle, R).
test(f4_s2_verbe_perd_une_bataille) :- toutes(R), identique(f4_perd_bataille, R).
test(f4_s2_limite_has_lost_a_battle) :- toutes(R), identique(f4_has_lost_battle, R).
test(f4_s2_objet_actif_en) :- verifier(f4_hides, [f4], [e_1_5-non_affirme, e_1_2-figure]).
test(f4_s2_objet_actif_fr) :- verifier(f4_cache_fr, [f4], [e_1_5-non_affirme, e_1_2-figure]).
% F4, § 2 : le thème sous coordination (passif conjoint : le moine ; actif conjoint : la pièce seule)
test(f4_s2_coordination_passif_en) :- verifier(f4_coord_passif_en, [f4], [e_1_2-non_affirme]).
test(f4_s2_coordination_passif_fr) :- verifier(f4_coord_passif_fr, [f4], [e_1_2-non_affirme]).
test(f4_s2_coordination_actif_en) :- verifier(f4_coord_actif_en, [f4], [e_1_2-figure, e_1_7-non_affirme]).
test(f4_s2_coordination_actif_fr) :- verifier(f4_coord_actif_fr, [f4], [e_1_2-figure, e_1_7-non_affirme]).
% F4, § 2 (1.1, contre-exemple) : « couvert » n'est pas non visible : « covered with flowers » montre les fleurs
test(f4_s2_covered_with_flowers) :- toutes(R), identique(f4_c_covered, R).
test(f4_s2_couverte_de_fleurs) :- toutes(R), identique(f4_c_couverte, R).
% F4, § 2 : question ouverte (« which saint it is », « whether », « si », « quel », « if » de question) : entités et
% événements ; le verbe principal ne change pas
test(f4_s2_which) :- verifier(f4_which, [f4], [e_1_4-non_affirme]).
test(f4_s2_whether) :- verifier(f4_whether, [f4], [e_1_5-non_affirme, v_1_6-non_affirme, v_1_2-inchange]).
test(f4_s2_si) :- verifier(f4_si, [f4], [e_1_5-non_affirme, v_1_6-non_affirme, v_1_2-inchange]).
test(f4_s2_quel) :- verifier(f4_quel, [f4], [e_1_4-non_affirme, v_1_5-non_affirme, v_1_2-inchange]).
test(f4_s2_if_de_question) :- verifier(f4_if_question, [f4], [e_1_5-non_affirme, v_1_6-non_affirme, v_1_2-inchange]).
test(f4_s2_whether_avec_lieu) :-
    verifier(f4_whether_garden, [f4], [e_1_5-non_affirme, e_1_9-non_affirme, v_1_6-non_affirme, v_1_2-inchange]).
% F4, § 2 (1.1) : relations et propriétés dans la portée
test(f4_s2_relation_dans_la_portee) :-
    verifier(f4_whether_relation, [f4], [e_1_5-non_affirme, e_1_8-non_affirme, r_1_8-non_affirme, q_1_10-non_affirme,
                                         v_1_2-inchange]).
% F4, § 2 : relative libre (« whatever a boy carries ») ; la proposition principale ne change pas
test(f4_s2_relative_libre) :-
    verifier(f4_whatever, [f4], [e_1_6-non_affirme, v_1_7-non_affirme, e_1_2-figure, v_1_3-inchange]).
% F4, § 2 (contre-exemple) : une relative adjointe n'est pas une relative libre (en, fr)
test(f4_s2_relative_which) :- identique(f4_c_relative, [f4]).
test(f4_s2_relative_lequel) :- identique(f4_c_relative_fr, [f4]).
% F4, § 2 (cas limite) : « if » conditionnel, et non de question
test(f4_s2_limite_if_conditionnel) :- identique(f4_c_conditionnel, [f4]).
% F4, § 2 (contre-exemple) : l'agent d'un passif de non-visibilité n'en est pas le thème
test(f4_s2_agent_inchange) :- verifier(f4_c_agent, [f4], [e_1_2-non_affirme, e_1_7-figure]).
% F4, § 2 (contre-exemple) : aucune non-visibilité
test(f4_s2_sans_non_visibilite) :- toutes(R), identique(f4_c_garden, R).
% F4, § 2 (« ce qui ne change pas ») : la négation grammaticale reste polarite neg (en, fr)
test(f4_s2_without) :-
    lire(noyau, f4_without, F0), qualifs(F0, e_1_5, q(_, _, neg)), verifier(f4_without, [f4], [e_1_5-inchange, e_1_2-figure]).
test(f4_s2_sans) :-
    lire(noyau, f4_sans, F0), qualifs(F0, e_1_4, q(_, _, neg)), verifier(f4_sans, [f4], [e_1_4-inchange, e_1_2-figure]).
% F4, § 2 : les adjectifs d'absence passent dans la ressource « avec la même lecture » : polarité niée, et F4 n'ajoute
% rien à « invisible », déjà nié (1.1)
test(f4_s2_adjectif_d_absence) :-
    lire([f4], f4_missing, Fs), qualifs(Fs, e_1_2, q(_, _, neg)), identique(f4_missing, [f4]).
test(f4_s2_invisible) :-
    lire([f4], f4_invisible, Fs), qualifs(Fs, e_1_2, q(_, _, neg)), identique(f4_invisible, [f4]).

:- end_tests(figuration_f4).

% ------------------------------------------------------------------------------------------------------------------
% F5. Le complément de nom qui qualifie (§ 2, F5)

:- begin_tests(figuration_f5, [setup(preparer_k(A)), cleanup(restaurer_k(A))]).

% F5, § 2 et § 1 : génitif « 's » sans attestation : supposé ; la tête et l'événement ne changent pas
test(f5_s2_genitif) :- verifier(f5_abbot_s_chair, [f5], [e_1_2-non_affirme, e_1_4-figure]).
% F5, § 2 : nmod introduit par « of » ; la relation dont il est argument garde ses qualificatifs
test(f5_s2_of) :- verifier(f5_chair_of_abbot, [f5], [e_1_5-non_affirme, e_1_2-figure, r_1_5-inchange]).
% F5, § 2 (préambule) : la propriété du référent suit
test(f5_s2_propriete_du_suppose) :- verifier(f5_old_abbot, [f5], [e_1_3-non_affirme, q_1_2-non_affirme, e_1_5-figure]).
% F5, § 2 : le nom du supposé suit l'entité (« Saint Peter's chair »)
test(f5_s2_nom_du_suppose) :-
    lire(noyau, f5_peter_s_chair, F0), memberchk(nom(N, E, 'Peter', _), F0), !,
    verifier(f5_peter_s_chair, [f5], [E-non_affirme, N-non_affirme, e_1_4-figure]).
% F5, § 6 (1.1) : « St Peter's keys » garde Pierre : « key » a un sens de mesure, il suffit d'un sens
test(f5_s6_peter_s_keys) :- toutes(R), identique(f5_peter_s_keys, R).
% F5, § 2 : en français, « la sœur de X », « une salve d'honneur »
test(f5_s2_soeur) :- verifier(f5_soeur, [f5], [e_1_5-non_affirme, e_1_2-figure]).
test(f5_s2_salve_d_honneur) :- verifier(f5_salve, [f5], [e_1_4-non_affirme, e_1_2-figure]).
% F5, § 2 (cas limite) : « une rage de dents » : c'est la tête qui doit être une partie du corps, non le complément
test(f5_s2_limite_rage_de_dents) :- verifier(f5_rage, [f5], [e_1_4-non_affirme, e_1_2-figure, e_1_7-figure]).
% F5, § 2 et § 4 (contre-exemple) : « the lady's face » : la tête est une partie du corps (en, fr)
test(f5_s4_lady_s_face) :- toutes(R), identique(c_lady_face, R).
test(f5_s4_visage_de_la_dame) :- toutes(R), identique(c_visage_dame, R).
% F5, § 2 : partie du corps avec « of »
test(f5_s2_barbe_du_moine) :- identique(f5_c_beard, [f5]).
% F5, § 2 : méronymie de partie (la roue d'une charrette)
test(f5_s2_meronymie) :- identique(f5_c_wheel, [f5]).
% F5, § 2 (cas limite) : la méronymie a un sens : la charrette n'est pas une partie de la roue
test(f5_s2_limite_meronymie_inversee) :- verifier(f5_roue_inversee, [f5], [e_1_5-non_affirme, e_1_2-figure]).
% F5, § 2 et § 4 (contre-exemple) : contenant : « a basket of apples » (en, fr)
test(f5_s4_basket_of_apples) :- toutes(R), identique(c_basket, R).
test(f5_s4_panier_de_pommes) :- toutes(R), identique(c_panier_pommes, R).
% F5, § 2 : collection (« a group of monks », « un bouquet de fleurs »)
test(f5_s2_group_of_monks) :- identique(f5_c_group, [f5]).
test(f5_s2_bouquet_de_fleurs) :- identique(f5_c_bouquet, [f5]).
% F5, § 2 : représentation
test(f5_s2_representation) :- identique(f5_c_portrait, [f5]).
% F5, § 2 : coréférence avec une entité figurée ailleurs (le même nom propre)
test(f5_s2_coreference) :- verifier(f5_c_coref, [f5], [e_1_1-figure, e_2_4-figure]).
% F5, § 2 (1.1) : coréférence par le même lemme de tête figuré ailleurs, avant ou après dans le texte
test(f5_s2_coreference_lemme_avant) :- identique(f5_lemme_avant, [f5]).
test(f5_s2_coreference_lemme_apres) :- identique(f5_lemme_apres, [f5]).
% F5, § 2 (cas limite) : deux compléments supposés ne s'attestent pas l'un l'autre
test(f5_s2_limite_deux_supposes) :-
    verifier(f5_lemme_deux_supposes, [f5], [e_1_2-non_affirme, e_2_2-non_affirme, e_1_4-figure, e_2_4-figure]).
% F5, § 1 et § 2 (contre-exemple) : une mention niée n'est pas « figurée par ailleurs »
test(f5_s2_coreference_mention_niee) :- verifier(f5_lemme_nie, [f5], [e_2_2-non_affirme, e_1_2-inchange]).
% F5, § 2 (cas limite) : seuls « 's », « of », « de » : « with », « dans » ne sont pas touchés
test(f5_s2_limite_with) :- identique(f5_c_with, [f5]).
test(f5_s2_limite_dans) :- identique(f5_c_in, [f5]).

:- end_tests(figuration_f5).

% ------------------------------------------------------------------------------------------------------------------
% (a) sans l'option ; (b) une règle désactivée ; (c) monotonie ; (d) portées et modalités déjà posées ; invariants

pur(f1, f1_woodcut, e_1_2).
pur(f2, f2_margin, e_1_2).
pur(f3, f3_manual, e_1_2).
pur(f4, f4_key_hidden, e_1_2).
pur(f5, f5_abbot_s_chair, e_1_2).

% plafond(:Lire, +R, +Ajoutees, +Admissibles_de_R, -Plafond)
plafond(Lire, R, Plus, A, Plafond) :-
    (   memberchk(f1, Plus), \+ memberchk(f1, R), memberchk(f2, R)
    ->  subtract(R, [f2], R0), call(Lire, [f1|R0], Fs), admissibles(Fs, B), ord_union(A, B, Plafond)
    ;   Plafond = A
    ).

sous_ensemble([], []).
sous_ensemble([X|Xs], [X|Ys]) :- sous_ensemble(Xs, Ys).
sous_ensemble([_|Xs], Ys) :- sous_ensemble(Xs, Ys).

admissibles(Fs, As) :-
    findall(A, ( member(portee(A, represente), Fs), memberchk(modalite(A, affirme), Fs) ), As0), sort(As0, As).

hors_statut(Fs, Autres) :- exclude([F]>>( F = portee(_, _) ; F = modalite(_, _) ), Fs, Autres0), sort(Autres0, Autres).

% les propriétés du § 1 (« chaque règle retire un appui, elle n'en crée jamais ») et du § 4 (seuls portee et modalite
% sont réécrits ; une portée autre que represente n'est jamais ramenée ; une modalité autre qu'affirme est conservée)
proprietes(Contexte, F0, Fs) :-
    admissibles(F0, A0), admissibles(Fs, A1),
    (   ord_subset(A1, A0) -> true ; ord_subtract(A1, A0, C), throw(error(appui_cree(Contexte, C), _)) ),
    hors_statut(F0, H0), hors_statut(Fs, H1),
    (   H0 == H1 -> true ; throw(error(autre_fait_change(Contexte, H0, H1), _)) ),
    forall(( member(portee(A, P0), F0), P0 \== represente ),
           (   memberchk(portee(A, P1), Fs), P1 \== represente -> true
           ;   throw(error(portee_ramenee(Contexte, A, P0), _))
           )),
    forall(( member(modalite(A, M0), F0), M0 \== affirme ),
           (   memberchk(modalite(A, M0), Fs) -> true ; throw(error(modalite_perdue(Contexte, A, M0), _)) )),
    findall(A, member(portee(A, _), F0), Ps0), findall(A, member(portee(A, _), Fs), Ps1), msort(Ps0, P0s), msort(Ps1, P0s).

:- meta_predicate plafond(2, +, +, +, -).

:- begin_tests(figuration_sans_option, [setup(preparer_k(A)), cleanup(restaurer_k(A))]).

% (a), § 4 : sans l'option, les faits du chemin du noyau sont ceux du lecteur sans option (interpreter/6)
test(a_s4_sans_option_comme_le_lecteur_historique) :-
    forall(sans_marqueur(Id), ( lire(historique, Id, H), lire(noyau, Id, N), ( H == N -> true ; throw(error(diffère(Id), _)) ) )).
% (a), § 4 : une liste de règles vide ne change rien
test(a_s4_liste_vide) :- forall(cas(Id, _, _, _), identique(Id, [])).
% (a), § 4 : sans l'option, les cas positifs de chaque règle restent figurés (« désactivée par défaut »)
test(a_s4_defaut_desactive) :-
    forall(pur(_, Id, E), ( lire(noyau, Id, F0), qualifs(F0, E, q(represente, affirme, pos)) )).

:- end_tests(figuration_sans_option).

:- begin_tests(figuration_regle_desactivee, [setup(preparer_k(A)), cleanup(restaurer_k(A))]).

% (b), § 4 : chaque cas d'une seule règle reste intact sous les quatre autres
test(b_s4_les_autres_regles_n_agissent_pas, [forall(pur(R, Id, _))]) :-
    toutes(T), delete(T, R, Autres), identique(Id, Autres).
% (b), § 4 : figuration([f1]) ne touche pas un cas F5
test(b_s4_f1_ne_touche_pas_f5) :- identique(f5_abbot_s_chair, [f1]), identique(f5_soeur, [f1]).

:- end_tests(figuration_regle_desactivee).

:- begin_tests(figuration_proprietes, [setup(preparer_k(A)), cleanup(restaurer_k(A))]).

% (c) et (d), § 1 et § 4 : sur toutes les phrases et les 32 listes de règles
test(c_d_s1_s4_toutes_les_listes) :-
    toutes(T),
    forall(cas(Id, _, _, _),
           ( lire(noyau, Id, F0),
             forall(sous_ensemble(T, R), ( lire(R, Id, Fs), proprietes(Id-R, F0, Fs) )) )).
% (c), § 1 : ajouter une règle ne rend jamais un appui retiré par les autres, sauf ce que la priorité « F1 prime sur
% F2 » (§ 2) lève : ajouter f1 à une liste qui a f2 ne rend alors que ce que la même liste sans f2 garde
test(c_s1_monotonie_dans_les_regles) :-
    toutes(T),
    forall(cas(Id, _, _, _),
           forall(( sous_ensemble(T, R), member(X, T), \+ memberchk(X, R) ),
                  ( lire(R, Id, F1), lire([X|R], Id, F2), admissibles(F1, A1), admissibles(F2, A2),
                    plafond({Id}/[V]>>lire(V, Id), R, [X], A1, Plafond),
                    ( ord_subset(A2, Plafond) -> true ; throw(error(appui_rendu(Id, R, plus(X)), _)) ) ))).
% § 4 : la trace de diagnostic est « hors des assertions » : la liste reste valide, sans fait figuration
test(s4_trace_hors_des_assertions) :-
    toutes(T),
    forall(cas(Id, _, _, _),
           ( lire(T, Id, Fs), \+ memberchk(figuration(_, _, _, _), Fs),
             ( assertions:valider(Fs, []) -> true ; throw(error(invalide(Id), _)) ) )).

% (d), § 4 : une portée déjà `source` (récit rapporté) n'est jamais ramenée à `represente`
test(d_s4_source_f5) :- source_conservee(d_selon_chaise, [e_1_6, e_1_8]).
test(d_s4_source_f1) :- lire(noyau, d_selon_woodcut, F0), qualifs(F0, e_1_6, q(source, _, _)), qualifs(F0, e_1_9, q(source, _, _)),
    toutes(T), lire(T, d_selon_woodcut, Fs),
    forall(member(E, [e_1_6, e_1_9]), ( qualifs(Fs, E, q(P, _, _)), P \== represente )).
% (d), § 4 (cas limite) : l'exception de la représentation ne ramène pas à `represente` un référent du récit
test(d_s4_source_exception) :- source_conservee(d_selon_view, [e_1_9]).
% (d), § 4 : une portée déjà `oeuvre` n'est jamais ramenée à `represente`, même attestée (représentation, contenant)
test(d_s4_oeuvre_exception) :- portee_conservee(d_view_of_panel, e_1_5, oeuvre).
test(d_s4_oeuvre_contenant) :- portee_conservee(d_bag_of_canvas, e_1_4, oeuvre).
% (d), § 4 : `autre_oeuvre` non plus
test(d_s4_autre_oeuvre) :-
    lire(noyau, d_after, F0), qualifs(F0, e_1_5, q(autre_oeuvre, _, _)), toutes(T), lire(T, d_after, Fs),
    qualifs(Fs, e_1_5, q(P, _, _)), P \== represente.
% (d), § 4 : une modalité déjà autre qu'`affirme` est conservée (« a key perhaps », thème d'un prédicat de
% non-visibilité)
test(d_s4_modalite_conservee) :-
    lire(noyau, d_perhaps_hidden, F0), qualifs(F0, e_1_2, q(_, possible, _)), toutes(T), lire(T, d_perhaps_hidden, Fs),
    qualifs(Fs, e_1_2, q(_, possible, _)).

:- end_tests(figuration_proprietes).

% ------------------------------------------------------------------------------------------------------------------
% Spécification 1.4

:- begin_tests(figuration_1_4, [setup(preparer_k(A)), cleanup(restaurer_k(A))]).

% F5 (§ 2) : « un nom en position de complément d'un nom » : la tête « one » est un numéral : les apôtres sont posés
test(f5_s2_one_of_the_apostles) :- toutes(R), verifier(f5_one_of_apostles, R, [e_1_4-figure]).
test(f5_s2_l_un_des_moines) :- toutes(R), verifier(f5_un_des_moines, R, [e_1_4-figure]).
% contre-exemple : sous une tête nominale sans attestation, les mêmes référents sont supposés
test(f5_s2_sister_of_the_apostles) :- toutes(R), verifier(f5_sister_of_apostles, R, [e_1_5-non_affirme, e_1_2-figure]).
test(f5_s2_soeur_des_moines) :- toutes(R), verifier(f5_soeur_des_moines, R, [e_1_4-non_affirme, e_1_2-figure]).
% cas limite : « the chair of one of the apostles » : les apôtres sont sous un numéral, donc posés
test(f5_s2_limite_chair_of_one_of_the_apostles) :- verifier(f5_chair_of_one, [f5], [e_1_7-figure, e_1_2-figure]).

% F3, § 2 (exception de la représentation) et § 3 (1.4) : la statue, la sculpture et le retable sont des représentations
test(f3_s3_statue_of_a_king) :- toutes(R), verifier(f3_statue_of_king, R, [e_1_5-figure, e_1_2-figure]).
test(f3_s3_sculpture_of_a_king) :- toutes(R), verifier(f3_sculpture_of_king, R, [e_1_5-figure, e_1_2-figure]).
test(f3_s3_retable_de_la_vierge) :- toutes(R), verifier(f3_retable, R, [e_1_5-figure, e_1_2-figure]).
% contre-exemples : sous un nom hors de la classe, le complément est supposé
test(f5_s2_chair_of_a_king) :- toutes(R), verifier(f5_chair_of_king, R, [e_1_5-non_affirme, e_1_2-figure]).
test(f5_s2_chaise_de_la_vierge) :- toutes(R), verifier(f5_chaise_vierge, R, [e_1_5-non_affirme, e_1_2-figure]).

% § 2 (1.4) : une classe de retrait ne vaut que si TOUS les sens du mot en sont
test(q_s2_gnaws_a_bone) :- toutes(R), verifier(f4_gnaws, R, [e_1_5-figure]), identique(f4_gnaws, R).
test(q_s2_essuie_le_visage) :- toutes(R), verifier(f4_essuie, R, [e_1_5-figure]), identique(f4_essuie, R).
test(q_s2_gnawed_au_passif) :- toutes(R), identique(f4_gnawed_passif, R).
test(q_s2_gnawed_epithete) :- toutes(R), identique(f4_gnawed_epithete, R).
test(q_s2_adjectif_a_sens_meles) :- toutes(R), identique(f4_faded, R).
% tous les sens (deux) sont non visibles : retrait
test(q_s2_she_hides_a_coin) :- verifier(f4_she_hides, [f4], [e_1_4-non_affirme]).
test(q_s2_elle_cache_une_piece) :- verifier(f4_elle_cache, [f4], [e_1_4-non_affirme]).
test(q_s2_adjectif_a_deux_sens_de_la_classe) :- verifier(f4_obliterated, [f4], [e_1_2-non_affirme]).
% nom dont un sens seulement est de la classe texte (« column ») : le complément n'est pas mentionné
test(q_s2_column_of_a_temple) :- identique(f3_column_of_temple, [f3]).
test(q_s2_temple_column) :- toutes(R), identique(f3_temple_column, R).
test(q_s2_colonne_de_temple) :- identique(f3_colonne_de_temple, [f3]).
% nom dont tous les sens (deux) sont de la classe texte : contenu
test(q_s2_bulletin_about_a_siege) :- verifier(f3_bulletin_about, [f3], [e_1_5-source, e_1_2-figure, e_1_9-figure]).
test(q_s2_bulletin_de_chasse) :- verifier(f3_bulletin_de_chasse, [f3], [e_1_4-source, e_1_2-figure, e_1_8-figure]).

% F2, § 2 (1.4) : un défini ancré par un complément de la scène n'est pas un pont, même si « bord » est une partie
test(f2_s2_sur_le_bord_de_l_eau) :-
    verifier(f2_sur_le_bord, [f2], [e_1_5-figure, e_1_8-figure]), identique(f2_sur_le_bord, [f2]),
    identique(f2_sur_le_bord, [f1, f2, f3, f4]).
test(f2_s2_au_bord_de_l_eau) :-
    verifier(f2_au_bord, [f2], [e_1_4-figure, e_1_7-figure]), identique(f2_au_bord, [f1, f2, f3, f4]).
% toutes règles : « bord » a un der/4 vers un verbe (comme dans WordNet 3.0), qui atteste « eau » pour F5 (événement)
test(f2_f5_s2_bord_de_l_eau_toutes_les_regles) :- toutes(R), identique(f2_sur_le_bord, R), identique(f2_au_bord, R).
test(f2_s2_at_the_edge_of_the_water) :- toutes(R), identique(f2_at_the_edge, R).
test(f2_s2_limite_water_s_edge) :- identique(f2_water_s_edge, [f2]).
% Arbitrage de l'orchestrateur sur F2 (§ 2, 1.4) : « un nom de l'œuvre » dans « l'est par un nom de l'œuvre » veut dire
% un complément DE STATUT œuvre (posé par F1, F2 ou F3 dans la même lecture), et non un nom de la classe lexicale
% support_ou_representation. « the margin of a painting » : « a painting », indéfini et non sujet d'une représentation,
% est figuré, il ancre « the margin » dans la scène, F2 ne s'applique pas. « the lower edge of the panel », où
% « the panel » est lui-même un pont F2 vers l'œuvre, reste F2.
% contre-exemples : sans complément, ou avec un complément de statut œuvre, F2 s'applique
test(f2_s2_le_bord_sans_complement) :- verifier(f2_bord_seul, [f2], [e_1_2-non_affirme]).
test(f2_s2_lower_edge_of_the_panel) :- verifier(f2_lower_edge_panel, [f2], [e_1_3-non_affirme]).
test(f2_s2_lower_edge_of_the_tapestry) :- verifier(f2_lower_edge_tapestry, [f2], [e_1_3-non_affirme, e_1_6-non_affirme]).
test(f2_s2_bord_de_ce_panneau) :- verifier(f2_bord_de_ce_panneau, [f2], [e_1_2-non_affirme]).
% cas limite : le complément est de la classe support mais figuré (indéfini) : il ancre la tête
test(f2_s2_limite_margin_of_a_painting) :-
    verifier(f2_margin_of_painting, [f2], [e_1_2-figure, e_1_5-figure]), identique(f2_margin_of_painting, [f2]),
    identique(f2_margin_of_painting, [f1, f2, f3, f4]).

% F5, § 2 (1.4) : F5 ne s'ajoute pas à un statut déjà posé
% (le lecteur donne déjà la portée oeuvre aux trois référents de « une planche d'un manuel montre un navire » : F5
% ne doit rien y ajouter ; la variante « une gravure d'un manuel », représentée sans l'option, est plus exigeante)
test(f5_s2_planche_d_un_manuel) :-
    toutes(R), lire(R, f5_planche_manuel, Fs), qualifs(Fs, e_1_5, Q), Q == q(oeuvre, affirme, pos),
    verifier(f5_planche_manuel, R, [e_1_8-inchange]).
test(f5_s2_gravure_d_un_manuel) :-
    toutes(R), verifier(f3_gravure_d_un_manuel, R, [e_1_2-oeuvre_affirme, e_1_5-oeuvre_affirme, e_1_8-figure]).
test(f5_s2_plate_of_a_primer) :-
    toutes(R), verifier(f5_plate_of_primer, R, [e_1_2-oeuvre_affirme, e_1_5-oeuvre_affirme, e_1_8-figure]).
test(f5_s2_note_of_a_debt_sans_cumul) :-
    verifier(f3_note_of_debt, [f3, f5], [e_1_5-source_affirme]),
    toutes(R), verifier(f3_note_of_debt, R, [e_1_5-source_affirme]).

% F5, § 2 (1.4) : nom d'action (noun.act), d'événement (noun.event) ou der/4 vers un verbe : le complément participe
test(f5_s2_baptism_of_christ) :- toutes(R), verifier(f5_baptism, R, [e_1_4-figure, e_1_2-figure]).
test(f5_s2_birth_of_christ) :- toutes(R), verifier(f5_birth, R, [e_1_4-figure]).
test(f5_s2_adoration_des_bergers) :- toutes(R), verifier(f5_adoration_bergers, R, [e_1_4-figure, e_1_2-figure]).
% cas limite : un seul des sens de « construction » est une action : il suffit d'un sens
test(f5_s2_limite_construction_of_a_tower) :- toutes(R), verifier(f5_construction_tower, R, [e_1_5-figure]).
% contre-exemple : un der/4 vers un adjectif n'atteste rien
test(f5_s2_der_vers_un_adjectif) :- verifier(f5_sister_of_monk, [f5], [e_1_5-non_affirme, e_1_2-figure]).

% F5, § 2 (1.4) : coréférence « même lemme de tête, titre compris »
test(f5_s2_coreference_par_le_titre) :- toutes(R), verifier(f5_jerome_saint, R, [e_1_5-figure]).
test(f5_s2_coreference_par_le_titre_fr, [nondet]) :-
    lire(noyau, f5_jerome_fr, F0), lire([f5], f5_jerome_fr, Fs),
    memberchk(nom(_, E, 'Jérôme', _), F0), !, qualifs(F0, E, q(represente, affirme, pos)), attendu(Fs, F0, E, figure).
test(f5_s2_limite_coreference_mention_avant) :-
    lire(noyau, f5_saint_avant, F0), memberchk(nom(_, E, 'Jerome', _), F0), !,
    verifier(f5_saint_avant, [f5], [E-figure]).
% contre-exemples : un autre titre, une mention niée
test(f5_s2_coreference_autre_titre) :- verifier(f5_jerome_monk, [f5], [e_1_5-non_affirme]).
test(f5_s2_coreference_titre_nie) :- verifier(f5_jerome_nie, [f5], [e_1_5-non_affirme]).

:- end_tests(figuration_1_4).

source_conservee(Id, Es) :-
    lire(noyau, Id, F0), forall(member(E, Es), qualifs(F0, E, q(source, _, _))),
    toutes(T), forall(sous_ensemble(T, R), ( lire(R, Id, Fs), forall(member(E, Es), qualifs(Fs, E, q(source, _, _))) )).
portee_conservee(Id, E, P) :-
    lire(noyau, Id, F0), qualifs(F0, E, q(P, _, _)),
    toutes(T), forall(sous_ensemble(T, R), ( lire(R, Id, Fs), qualifs(Fs, E, q(P1, _, _)), P1 \== represente )).

% ------------------------------------------------------------------------------------------------------------------
% le générateur : des phrases anglaises inventées, leur analyse construite avec elles. Deux familles à valeur attendue
% (F1 et F5, § 2) et des phrases libres pour les propriétés (§ 1, § 4)

graines(G) :-
    (   getenv('OEDIPAMAAS_GRAINE_FIGURATION', A), A \== ''
    ->  ( atom_number(A, V), integer(V) -> true ; domain_error('OEDIPAMAAS_GRAINE_FIGURATION : un entier', A) )
    ;   V = 7
    ),
    G = [20261225, V],
    format(user_error, "test_figuration : graines ~w (OEDIPAMAAS_GRAINE_FIGURATION)~n", [G]).

% un jeton à nom symbolique : j(Nom, Forme, Lemme, Cat, Traits, NomDeLaTete | 0, Relation) ; numéroté à la fin
numeroter(Js, Texte, Ws) :-
    findall(N-I, nth1(I, Js, j(N, _, _, _, _, _, _)), Table),
    maplist(numero(Table), Js, Ws),
    findall(Fo, member(w(Fo, _, _, _, _, _), Ws), Fos), atomic_list_concat(Fos, ' ', Texte).
numero(Table, j(_, Fo, Le, C, Tr, H, R), w(Fo, Le, C, Tr, I, R)) :- ( H == 0 -> I = 0 ; memberchk(H-I, Table) ).

determinant(a, ['Definite'='Ind']). determinant(the, ['Definite'='Def']). determinant(this, ['PronType'='Dem']).
nom_libre(N) :- random_member(N, [abbot, monk, lady, herald, woodcut, painting, tapestry, note, manual, margin, corner,
                                   basket, group, face, beard, chair, ship, key, lantern, view, harbour, frame, dog,
                                   caption, label, hand, bottle]).

% groupe(+Prefixe, +Tete, +Relation, +Forme, -Jetons) : un groupe nominal autour du jeton g(Prefixe)
groupe(P, H, R, simple(D, N), [j(d(P), D, D, 'DET', Tr, g(P), det), j(g(P), N, N, 'NOUN', [], H, R)]) :- determinant(D, Tr).
groupe(P, H, R, de(D, N, D2, N2), Js) :-
    groupe(P, H, R, simple(D, N), Js0), determinant(D2, Tr2),
    append(Js0, [j(c(P), of, of, 'ADP', [], m(P), case), j(e(P), D2, D2, 'DET', Tr2, m(P), det),
                 j(m(P), N2, N2, 'NOUN', [], g(P), nmod)], Js).
groupe(P, H, R, genitif(D2, N2, N), [j(e(P), D2, D2, 'DET', Tr2, m(P), det), j(m(P), N2, N2, 'NOUN', [], g(P), 'nmod:poss'),
                                    j(c(P), '\'s', '\'s', 'PART', [], m(P), case), j(g(P), N, N, 'NOUN', [], H, R)]) :-
    determinant(D2, Tr2).
groupe(P, H, R, compose(D, N2, N), [j(d(P), D, D, 'DET', Tr, g(P), det), j(m(P), N2, N2, 'NOUN', [], g(P), compound),
                                   j(g(P), N, N, 'NOUN', [], H, R)]) :- determinant(D, Tr).

forme_au_hasard(F) :-
    random_member(K, [simple, de, genitif, compose]), random_member(D, [a, the, this]), random_member(D2, [a, the]),
    nom_libre(N), nom_libre(N2),
    ( K == simple -> F = simple(D, N) ; K == de -> F = de(D, N, D2, N2) ; K == genitif -> F = genitif(D2, N2, N)
    ; F = compose(D, N2, N) ).

predicat(Js) :-
    forme_au_hasard(F2),
    random_member(P, [obj(show, shows), obj(mention, mentions), obj(write, writes), obj(hold, holds), intr(sleep, sleeps),
                      obj(hide, hides), obj(illustrate, illustrates), intr(disappear, disappears), intr(die, dies),
                      obj(lose, loses), intr(leave, leaves), attribut(lost),
                      passif(hide, hidden), passif(lose, lost), passif(cover, covered), attribut(empty),
                      attribut(illegible), attribut(missing), attribut(invisible)]),
    predicat_(P, F2, Js).
predicat_(obj(L, Fo), F2, [j(v, Fo, L, 'VERB', [], 0, root)|Js]) :- groupe(o, v, obj, F2, Js).
predicat_(intr(L, Fo), _, [j(v, Fo, L, 'VERB', [], 0, root)]).
predicat_(passif(L, Fo), _, [j(x, is, be, 'AUX', [], v, 'aux:pass'), j(v, Fo, L, 'VERB', ['VerbForm'='Part'], 0, root)]).
predicat_(attribut(A), _, [j(x, is, be, 'AUX', [], v, cop), j(v, A, A, 'ADJ', [], 0, root)]).

phrase_libre(Texte, Ws) :-
    forme_au_hasard(F1), predicat(Vs), groupe(s, v, nsubj, F1, Ss0),
    (   memberchk(j(_, _, _, _, _, _, 'aux:pass'), Vs) -> maplist(sujet_passif, Ss0, Ss) ; Ss = Ss0 ),
    append(Ss, Vs, Js0),
    (   maybe(0.15)
    ->  Js = [j(a1, 'According', accord, 'VERB', ['VerbForm'='Ger'], a3, case), j(a2, to, to, 'ADP', [], a1, fixed),
              j(a3, 'Vasari', 'Vasari', 'PROPN', [], v, obl), j(a4, ',', ',', 'PUNCT', [], v, punct)|Js0]
    ;   Js = Js0
    ),
    (   maybe(0.15), append(Av, [j(v, VF, VL, VC, VT, VH, VR)|Ap], Js)
    ->  append(Av, [j(pe, perhaps, perhaps, 'ADV', [], v, advmod), j(v, VF, VL, VC, VT, VH, VR)|Ap], Js1)
    ;   Js1 = Js
    ),
    numeroter(Js1, Texte, Ws).
sujet_passif(j(g(s), F, L, C, T, H, nsubj), j(g(s), F, L, C, T, H, 'nsubj:pass')) :- !.
sujet_passif(J, J).

indice(Ws, Lemme, Rel, E) :- nth1(I, Ws, w(_, Lemme, _, _, _, Rel)), !, atomic_list_concat([e, 1, I], '_', E).

% F1 (§ 2) : sujet, défini ou indéfini, d'un prédicat de représentation, tête de la classe : œuvre ; objet : figuré
tirage_f1(Texte, Ws, S, O) :-
    random_member(D, [a, the]), random_member(N, [woodcut, engraving, tapestry, painting, portrait, view]),
    random_member(V-Fo, [show-shows, depict-depicts, represent-represents, portray-portrays]),
    random_member(Obj, [ship, dog, lady, monk, harbour, hunt, lantern, comet]),
    groupe(s, v, nsubj, simple(D, N), Ss), groupe(o, v, obj, simple(a, Obj), Os),
    append([Ss, [j(v, Fo, V, 'VERB', [], 0, root)], Os], Js), numeroter(Js, Texte, Ws),
    indice(Ws, N, nsubj, S), indice(Ws, Obj, obj, O).

% F3 (§ 2) : objet d'un verbe de pure communication (« mention », « announce ») : mentionné ; d'un verbe à sens mêlés
% (« write », « name »), de représentation (« illustrate ») ou hors de la classe (« hold ») : inchangé
tirage_f3_verbe(Texte, Ws, O, Attendu) :-
    random_member(Attendu-V-Fo, [source-mention-mentions, source-announce-announces, inchange-write-writes,
                                 inchange-name-names, inchange-illustrate-illustrates, inchange-hold-holds]),
    random_member(S, [herald, monk, scroll, caption]), random_member(D, [a, the]),
    random_member(Obj, [battle, comet, siege, dog, lady]),
    groupe(s, v, nsubj, simple(D, S), Ss), groupe(o, v, obj, simple(a, Obj), Os),
    append([Ss, [j(v, Fo, V, 'VERB', [], 0, root)], Os], Js), numeroter(Js, Texte, Ws), indice(Ws, Obj, obj, O).

% F3 (§ 2) : nmod d'un nom de texte : contenu avec « of » et « about », non avec une préposition de lieu
tirage_f3_prep(Texte, Ws, C, Attendu) :-
    random_member(Attendu-Prep, [source-of, source-about, inchange-on, inchange-under, inchange-beside]),
    random_member(H, [note, label, caption, manual]), random_member(X, [siege, hunt, bottle, harbour, dog, lady]),
    random_member(D, [a, the]),
    Js = [j(d, D, D, 'DET', Tr, g, det), j(g, H, H, 'NOUN', [], v, nsubj), j(c, Prep, Prep, 'ADP', [], m, case),
          j(e, a, a, 'DET', ['Definite'='Ind'], m, det), j(m, X, X, 'NOUN', [], g, nmod),
          j(v, lies, lie, 'VERB', [], 0, root)],
    determinant(D, Tr), numeroter(Js, Texte, Ws), indice(Ws, X, nmod, C).

% F4 (§ 2, 1.2) : thème d'un prédicat de non-visibilité (passif, objet actif, attribut « lost ») : non_affirme ; sujet
% d'un intransitif fini, verbe « lose », « die » (troponyme), « cover » et « hold » : inchangé
tirage_f4(Texte, Ws, E, Attendu) :-
    random_member(N, [man, monk, coin, key, dog, boy]),
    random_member(Attendu-K, [non_affirme-passif(hide, hidden), non_affirme-actif(hide, hides),
                              non_affirme-passif(erase, erased), non_affirme-attribut(lost),
                              inchange-intr(disappear, disappears), inchange-intr(leave, leaves),
                              inchange-intr(die, dies), inchange-passif(cover, covered),
                              inchange-actif(hold, holds), inchange-actif(lose, loses)]),
    f4_(K, N, Js, Rel), numeroter(Js, Texte, Ws), indice(Ws, N, Rel, E).
f4_(attribut(A), N, Js, nsubj) :-
    Js = [j(d, the, the, 'DET', ['Definite'='Def'], g, det), j(g, N, N, 'NOUN', [], v, nsubj),
          j(x, is, be, 'AUX', [], v, cop), j(v, A, A, 'ADJ', [], 0, root)].
f4_(passif(L, Fo), N, Js, 'nsubj:pass') :-
    Js = [j(d, a, a, 'DET', ['Definite'='Ind'], g, det), j(g, N, N, 'NOUN', [], v, 'nsubj:pass'),
          j(x, is, be, 'AUX', [], v, 'aux:pass'), j(v, Fo, L, 'VERB', ['VerbForm'='Part'], 0, root)].
f4_(intr(L, Fo), N, Js, nsubj) :-
    Js = [j(d, a, a, 'DET', ['Definite'='Ind'], g, det), j(g, N, N, 'NOUN', [], v, nsubj), j(v, Fo, L, 'VERB', [], 0, root)].
f4_(actif(L, Fo), N, Js, obj) :-
    Js = [j(d, a, a, 'DET', ['Definite'='Ind'], g, det), j(g, woman, woman, 'NOUN', [], v, nsubj),
          j(v, Fo, L, 'VERB', [], 0, root), j(e, a, a, 'DET', ['Definite'='Ind'], m, det), j(m, N, N, 'NOUN', [], v, obj)].

% propriete_tiree(:Tirage, +Regle) : 100 tirages par graine, l'attendu vient du tirage
propriete_tiree(Tirage, Regle) :-
    graines(Gs),
    forall(member(G, Gs),
           tirages(100, G,
                   ( call(Tirage, T, Ws, E, Attendu),
                     lire_analyse(noyau, en, T, [Ws], F0), lire_analyse([Regle], en, T, [Ws], Fs),
                     (   qualifs(F0, E, q(represente, affirme, pos)), attendu(Fs, F0, E, Attendu) -> true
                     ;   throw(error(propriete_violee(Regle, graine(G), T, attendu(Attendu)), _))
                     ) ))).

% F5 (§ 2) : complément de personne, « of » ou « 's », sous une tête sans attestation : supposé ; sous une tête qui est
% une partie du corps, un contenant ou une collection, ou qui a un sens de mesure (« key ») : figuré
tirage_f5(Texte, Ws, C, Attendu) :-
    random_member(Attendu-N, [non_affirme-chair, non_affirme-lantern, non_affirme-ship, non_affirme-sister,
                              non_affirme-dog, figure-key, figure-face, figure-beard, figure-hand, figure-group]),
    random_member(P, [abbot, monk, lady, herald]), random_member(K, [of, genitif]),
    random_member(D, [a, the]),
    ( K == of -> F = de(D, N, the, P) ; F = genitif(the, P, N) ),
    groupe(s, v, nsubj, F, Ss),
    append(Ss, [j(x, is, be, 'AUX', [], v, cop), j(v, pale, pale, 'ADJ', [], 0, root)], Js), numeroter(Js, Texte, Ws),
    ( K == of -> Rel = nmod ; Rel = 'nmod:poss' ), indice(Ws, P, Rel, C).

% F4 (§ 2, 1.4) : verbe dont tous les sens sont non visibles (hide : deux sens) : retrait ; dont un sens seulement l'est
% (gnaw, wipe) : inchangé ; au passif, à l'actif et en épithète
tirage_f4_sens(Texte, Ws, E, Attendu) :-
    random_member(Attendu-L-Part-Fini, [non_affirme-hide-hidden-hides, non_affirme-conceal-concealed-conceals,
                                        non_affirme-erase-erased-erases, inchange-gnaw-gnawed-gnaws,
                                        inchange-wipe-wiped-wipes]),
    random_member(N, [bone, coin, key, face, lantern]),
    random_member(K, [passif, actif, epithete]),
    f4s_(K, L, Part, Fini, N, Js, Rel), numeroter(Js, Texte, Ws), indice(Ws, N, Rel, E).
f4s_(passif, L, Part, _, N, Js, 'nsubj:pass') :- f4_(passif(L, Part), N, Js, _).
f4s_(actif, L, _, Fini, N, Js, obj) :- f4_(actif(L, Fini), N, Js, _).
f4s_(epithete, L, Part, _, N, Js, nsubj) :-
    Js = [j(d, a, a, 'DET', ['Definite'='Ind'], g, det), j(p, Part, L, 'VERB', ['VerbForm'='Part'], g, amod),
          j(g, N, N, 'NOUN', [], v, nsubj), j(v, lies, lie, 'VERB', [], 0, root)].

% F5 (§ 2, 1.4) : complément sous un nom d'action, d'événement ou à der/4 verbal : figuré ; sinon supposé
tirage_f5_evenement(Texte, Ws, C, Attendu) :-
    random_member(Attendu-N, [figure-baptism, figure-birth, figure-adoration, figure-construction,
                              non_affirme-chair, non_affirme-sister, non_affirme-lantern]),
    random_member(P, [king, monk, shepherd, abbot]), random_member(D, [a, the]), random_member(D2, [a, the]),
    groupe(s, v, nsubj, de(D, N, D2, P), Ss),
    append(Ss, [j(x, is, be, 'AUX', [], v, cop), j(v, pale, pale, 'ADJ', [], 0, root)], Js), numeroter(Js, Texte, Ws),
    indice(Ws, P, nmod, C).

% F2 (§ 2, 1.4) : partie de l'œuvre définie avec complément. Arbitrage de l'orchestrateur : seul un complément de statut
% œuvre (posé par F1, F2 ou F3) n'ancre pas. Un nom de la classe support sous « the », sans antécédent, est lui-même un
% pont F2 : la tête est non_affirme ; sous « a », il est figuré et ancre la tête (inchangé), comme tout nom de la scène.
tirage_f2_complement(Texte, Ws, H, Attendu) :-
    random_member(Classe-C, [support-painting, support-panel, support-woodcut,
                             scene-water, scene-garden, scene-table, scene-wall]),
    random_member(N, [margin, corner, edge]), random_member(D2, [a, the]),
    ( Classe-D2 == support-the -> Attendu = non_affirme ; Attendu = inchange ),
    groupe(s, v, nsubj, de(the, N, D2, C), Ss),
    append(Ss, [j(x, is, be, 'AUX', [], v, cop), j(v, dark, dark, 'ADJ', [], 0, root)], Js), numeroter(Js, Texte, Ws),
    indice(Ws, N, nsubj, H).

% F2 (§ 2, 1.2) : un nom de la classe, sans antécédent, sous un défini, un démonstratif ou « its » : non_affirme ; sous
% « son », « sa », « ses », « his », « her », « my » : inchangé. En sujet d'un attribut ou dans un complément de lieu.
determinant_f2(fr, sing, Attendu, D, Le, Tr) :-
    random_member(Attendu-K, [non_affirme-def, non_affirme-dem, inchange-poss]),
    random_member(G-N, [f-marge, m-cadre, m-coin, m-tableau, f-gravure, f-'étude', f-'épaule', f-feuille]),
    D = G-N-K, det_fr(K, G, N, Le, Tr).
determinant_f2(fr, plur, Attendu, D, Le, Tr) :-
    random_member(Attendu-K, [non_affirme-def, non_affirme-dem, inchange-poss]),
    random_member(N, [marge, cadre, coin, gravure, 'étude', 'épaule', feuille]),
    D = p-N-K, det_fr_pl(K, Le, Tr).
det_fr(def, _, _, le, ['Definite'='Def']).
det_fr(dem, _, _, ce, ['PronType'='Dem']).
det_fr(poss, _, _, son, ['Person'='3', 'Poss'='Yes', 'PronType'='Prs']).
det_fr_pl(def, le, ['Definite'='Def', 'Number'='Plur']).
det_fr_pl(dem, ce, ['Number'='Plur', 'PronType'='Dem']).
det_fr_pl(poss, son, ['Number'='Plur', 'Person'='3', 'Poss'='Yes', 'PronType'='Prs']).
voyelle(N) :- sub_atom(N, 0, 1, _, C), memberchk(C, [a, e, i, o, u, 'é']).

forme_fr(G-N-def, F) :- ( G == p -> F = 'Les' ; voyelle(N) -> F = 'L\'' ; G == m -> F = 'Le' ; F = 'La' ).
forme_fr(G-N-dem, F) :- ( G == p -> F = 'Ces' ; G == f -> F = 'Cette' ; voyelle(N) -> F = 'Cet' ; F = 'Ce' ).
forme_fr(G-N-poss, F) :- ( G == p -> F = 'Ses' ; G == m -> F = 'Son' ; voyelle(N) -> F = 'Son' ; F = 'Sa' ).

tirage_f2(La, Texte, Ws, E, Attendu) :-
    random_member(La, [fr, en]), random_member(Pos, [sujet, lieu]),
    tirage_f2_(La, Pos, Attendu, Det, Nom, Js0),
    ( Pos == sujet -> Rel = nsubj ; Rel = obl ),
    phrase_f2(La, Pos, Det, Nom, Rel, Js0, Js),
    numeroter(Js, Texte, Ws), Nom = n(_, L, _), indice(Ws, L, Rel, E).
tirage_f2_(fr, Pos, Attendu, d(F, Le, Tr), n(Forme, N, Nb), []) :-
    random_member(Nb, [sing, plur]),
    determinant_f2(fr, Nb, Attendu, D, Le, Tr), D = _-N-_,
    forme_fr(D, F0), ( Pos == sujet -> F = F0 ; downcase_atom(F0, F) ),
    ( Nb == sing -> Forme = N ; N == tableau -> Forme = tableaux ; atom_concat(N, s, Forme) ).
tirage_f2_(en, Pos, Attendu, d(F, Le, Tr), n(N, N, sing), []) :-
    random_member(Attendu-Le-Tr,
                  [non_affirme-the-['Definite'='Def'], non_affirme-this-['PronType'='Dem'],
                   non_affirme-its-['Person'='3', 'Poss'='Yes', 'PronType'='Prs'],
                   inchange-his-['Gender'='Masc', 'Person'='3', 'Poss'='Yes', 'PronType'='Prs'],
                   inchange-her-['Gender'='Fem', 'Person'='3', 'Poss'='Yes', 'PronType'='Prs'],
                   inchange-my-['Person'='1', 'Poss'='Yes', 'PronType'='Prs']]),
    random_member(N, [margin, frame, corner, painting, woodcut, study, shoulder]),
    ( Pos == sujet -> atom_chars(Le, [C|Cs]), upcase_atom(C, M), atom_chars(F, [M|Cs]) ; F = Le ).
% relation du déterminant : det, sauf le possessif anglais (nmod:poss)
phrase_f2(La, Pos, d(F, Le, Tr), n(Forme, N, Nb), Rel, _, Js) :-
    ( La == en, memberchk('Poss'='Yes', Tr) -> C = 'PRON', R = 'nmod:poss' ; C = 'DET', R = det ),
    Det = j(d, F, Le, C, Tr, g, R),
    (   Pos == sujet
    ->  copule(La, Nb, Cop, Lc, Adj, La_),
        Js = [Det, j(g, Forme, N, 'NOUN', [], v, Rel), j(x, Cop, Lc, 'AUX', [], v, cop), j(v, Adj, La_, 'ADJ', [], 0, root)]
    ;   dormeur(La, D0, L0, Ho, V, Lv, Sous),
        Js = [j(s0, D0, L0, 'DET', ['Definite'='Ind'], s, det), j(s, Ho, Ho, 'NOUN', [], v, nsubj),
              j(v, V, Lv, 'VERB', [], 0, root), j(p, Sous, Sous, 'ADP', [], g, case), Det,
              j(g, Forme, N, 'NOUN', [], v, Rel)]
    ).
copule(fr, sing, est, 'être', sombre, sombre).
copule(fr, plur, sont, 'être', sombres, sombre).
copule(en, sing, is, be, dark, dark).
dormeur(fr, 'Un', un, homme, dort, dormir, sous).
dormeur(en, 'A', a, man, sleeps, sleep, under).

tirages(N, G, But) :- set_random(seed(G)), forall(between(1, N, _), But).

:- begin_tests(figuration_generateur, [setup(preparer_k(A)), cleanup(restaurer_k(A))]).

% F1, § 2 : propriété générale sur des sujets de représentation tirés au hasard
test(gen_f1_s2) :-
    graines(Gs),
    forall(member(G, Gs),
           tirages(100, G,
                   ( tirage_f1(T, Ws, S, O),
                     lire_analyse(noyau, en, T, [Ws], F0), lire_analyse([f1], en, T, [Ws], Fs),
                     toutes(R), lire_analyse(R, en, T, [Ws], FT),
                     (   attendu(Fs, F0, S, oeuvre), attendu(Fs, F0, O, figure),
                         attendu(FT, F0, S, oeuvre_affirme), attendu(FT, F0, O, figure),
                         trace_garde_oeuvre([f1], en, T, [Ws], S) -> true
                     ;   throw(error(f1_viole(graine(G), T), _))
                     ) ))).
% F5, § 2 : propriété générale sur des compléments tirés au hasard, attestés ou non
test(gen_f5_s2) :-
    graines(Gs),
    forall(member(G, Gs),
           tirages(100, G,
                   ( tirage_f5(T, Ws, C, Attendu),
                     lire_analyse(noyau, en, T, [Ws], F0), lire_analyse([f5], en, T, [Ws], Fs),
                     qualifs(F0, C, q(represente, affirme, pos)),
                     qualifs(Fs, C, q(P, M, Pol)),
                     ( Attendu == figure -> M1 = affirme ; M1 = non_affirme ),
                     (   q(P, M, Pol) == q(represente, M1, pos) -> true
                     ;   throw(error(f5_viole(graine(G), T, attendu(M1), obtenu(P, M, Pol)), _))
                     ) ))).
test(gen_f2_s2_determinants) :-
    graines(Gs),
    forall(member(G, Gs),
           tirages(200, G,
                   ( tirage_f2(La, T, Ws, E, Attendu),
                     lire_analyse(noyau, La, T, [Ws], F0), lire_analyse([f2], La, T, [Ws], Fs),
                     (   qualifs(F0, E, q(represente, affirme, pos)), attendu(Fs, F0, E, Attendu) -> true
                     ;   throw(error(propriete_violee(f2, graine(G), T, attendu(Attendu)), _))
                     ) ))).
test(gen_f3_s2_verbes) :- propriete_tiree(tirage_f3_verbe, f3).
test(gen_f3_s2_prepositions) :- propriete_tiree(tirage_f3_prep, f3).
test(gen_f4_s2_theme) :- propriete_tiree(tirage_f4, f4).
test(gen_q_s2_tous_les_sens) :- propriete_tiree(tirage_f4_sens, f4).
test(gen_f5_s2_evenement) :- propriete_tiree(tirage_f5_evenement, f5).
test(gen_f2_s2_complement) :- propriete_tiree(tirage_f2_complement, f2).
% (c) et (d), § 1 et § 4 : phrases libres, listes de règles tirées au hasard et liste complète
test(gen_c_d_s1_s4) :-
    graines(Gs), toutes(T5),
    forall(member(G, Gs),
           tirages(200, G,
                   ( phrase_libre(T, Ws),
                     lire_analyse(noyau, en, T, [Ws], F0),
                     include([_]>>maybe, T5, R1), include([_]>>maybe, T5, R2),
                     forall(member(R, [T5, R1, R2]),
                            ( lire_analyse(R, en, T, [Ws], Fs), proprietes(graine(G)-T-R, F0, Fs) )),
                     union(R1, R2, U),
                     lire_analyse(R1, en, T, [Ws], FA), lire_analyse(U, en, T, [Ws], FU),
                     admissibles(FA, AA), admissibles(FU, AU),
                     plafond({T, Ws}/[V, Fs]>>lire_analyse(V, en, T, [Ws], Fs), R1, R2, AA, Plafond),
                     ( ord_subset(AU, Plafond) -> true ; throw(error(appui_rendu(graine(G), T, R1, U), _)) ) ))).
% le générateur n'est pas à vide : sur les phrases libres, chacune des cinq règles change au moins une lecture
test(gen_le_generateur_exerce_les_regles) :-
    set_random(seed(20261225)),
    findall(T-Ws, ( between(1, 400, _), phrase_libre(T, Ws) ), Ps),
    forall(member(R, [f1, f2, f3, f4, f5]),
           (   once(( member(T-Ws, Ps), lire_analyse(noyau, en, T, [Ws], F0), lire_analyse([R], en, T, [Ws], Fs), F0 \== Fs ))
           ->  true
           ;   throw(error(regle_jamais_exercee(R), _))
           )).

:- end_tests(figuration_generateur).

% ------------------------------------------------------------------------------------------------------------------
% la ressource réelle (§ 3, 1.2), sans le K injecté. Les synsets sont ceux de WordNet 3.0 (wn_s.pl), relevés à part.

verbe_lose(S) :-
    member(S, [200204872, 201099592, 201113806, 201503101, 201795082, 202127853, 202197091, 202287618, 202287789,
               202288155, 202288828]).
adjectif_lost(S) :-
    member(S, [301449564, 301450969, 301452266, 300535170, 301230616, 301684133, 301766133, 301956855, 302419159]).

:- begin_tests(figuration_ressource).

% § 3 (1.4) : la sculpture, la statue et le retable sont couverts par une racine (le synset ou un hyperonyme proche,
% WordNet 3.0) ; contre-exemple : la classe ne remonte pas jusqu'à « artifact » ni « structure »
test(s3_support_sculpture_statue_retable) :-
    forall(member(Chaine, [[104306847, 104157320, 103958097], [104157320, 103958097], [102699770]]),
           ( once(( member(S, Chaine), figuration_lexique:racine_figuration(support_ou_representation, S) )) -> true
           ; throw(error(non_couvert(Chaine), _)) )).
test(s3_support_sans_artifact_ni_structure, [fail]) :-
    member(S, [100021939, 104341686]), figuration_lexique:racine_figuration(support_ou_representation, S).

test(s3_non_visible_sans_le_verbe_lose) :-
    findall(S, ( verbe_lose(S), figuration_lexique:racine_figuration(non_visible, S) ), L), L == [].
test(s3_non_visible_avec_l_adjectif_lost, [nondet]) :-
    adjectif_lost(S), figuration_lexique:racine_figuration(non_visible, S).

:- end_tests(figuration_ressource).

% ------------------------------------------------------------------------------------------------------------------
% Spécification 1.5 : l'invariant I-RETRAIT (§ 1 « Le sens de la prudence », § 4)
%
% « Les règles n'ont droit qu'à trois réécritures : portee represente devient source ou non_ancre, et modalite affirme
% devient non_affirme. Elles n'écrivent jamais represente ni oeuvre, et ne touchent ni la polarité ni l'énonciateur. »
% Le noyau ne fonde un appui que sur modalite affirme et une portée represente (contenu) ou oeuvre (genre).

% les mots des phrases de la section (§ 4 : « Gravure à l'eau-forte et aquarelle sur vélin ; vue d'un port »)
n(100000501, 'noun.artifact', [], [etching], ['eau-forte']).
n(100000502, 'noun.artifact', [], [watercolor], [aquarelle]).
n(100000503, 'noun.substance', [], [vellum], ['vélin']).
n(100000504, 'noun.artifact', [], [aquatint], [aquatinte]).
n(100000505, 'noun.artifact', [], [satin], [satin]).

% la phrase de la spécification, à l'identique
cas(r15_gravure_vue, fr, 'Gravure à l\'eau-forte et aquarelle sur vélin ; vue d\'un port.', [[
    w('Gravure', gravure, 'NOUN', [], 0, root), w('à', 'à', 'ADP', [], 4, case),
    w('l\'', le, 'DET', ['Definite'='Def'], 4, det), w('eau-forte', 'eau-forte', 'NOUN', [], 1, nmod),
    w(et, et, 'CCONJ', [], 6, cc), w(aquarelle, aquarelle, 'NOUN', [], 4, conj), w(sur, sur, 'ADP', [], 8, case),
    w('vélin', 'vélin', 'NOUN', [], 1, nmod), w(';', ';', 'PUNCT', [], 10, punct), w(vue, vue, 'NOUN', [], 1, parataxis),
    w('d\'', de, 'ADP', [], 13, case), w(un, un, 'DET', ['Definite'='Ind'], 13, det), w(port, port, 'NOUN', [], 10, nmod),
    w('.', '.', 'PUNCT', [], 1, punct)]]).
% la même, avec une tête que F1 reconnaît comme l'œuvre
cas(r15_gravure_montre, fr, 'Une gravure à l\'eau-forte et aquarelle sur vélin montre un port.', [[
    w('Une', un, 'DET', ['Definite'='Ind'], 2, det), w(gravure, gravure, 'NOUN', [], 10, nsubj),
    w('à', 'à', 'ADP', [], 5, case), w('l\'', le, 'DET', ['Definite'='Def'], 5, det),
    w('eau-forte', 'eau-forte', 'NOUN', [], 2, nmod), w(et, et, 'CCONJ', [], 7, cc),
    w(aquarelle, aquarelle, 'NOUN', [], 5, conj), w(sur, sur, 'ADP', [], 9, case), w('vélin', 'vélin', 'NOUN', [], 2, nmod),
    w(montre, montrer, 'VERB', [], 0, root), w(un, un, 'DET', ['Definite'='Ind'], 12, det),
    w(port, port, 'NOUN', [], 10, obj)]]).
% des compléments que le lecteur de base laisse tous figurés
cas(r15_aquatinte_montre, fr, 'Une gravure à l\'eau-forte et à l\'aquatinte sur satin montre un port.', [[
    w('Une', un, 'DET', ['Definite'='Ind'], 2, det), w(gravure, gravure, 'NOUN', [], 12, nsubj),
    w('à', 'à', 'ADP', [], 5, case), w('l\'', le, 'DET', ['Definite'='Def'], 5, det),
    w('eau-forte', 'eau-forte', 'NOUN', [], 2, nmod), w(et, et, 'CCONJ', [], 9, cc), w('à', 'à', 'ADP', [], 9, case),
    w('l\'', le, 'DET', ['Definite'='Def'], 9, det), w(aquatinte, aquatinte, 'NOUN', [], 5, conj),
    w(sur, sur, 'ADP', [], 11, case), w(satin, satin, 'NOUN', [], 2, nmod), w(montre, montrer, 'VERB', [], 0, root),
    w(un, un, 'DET', ['Definite'='Ind'], 14, det), w(port, port, 'NOUN', [], 12, obj)]]).

% § 1 (1.5) : « Elles ne réécrivent pas non plus une assertion de polarite neg » ; § 4 : « aucune assertion niée n'est
% réécrite, et [...] les ensembles d'appuis positifs et négatifs que le noyau peut tirer de la lecture (contenu et
% genre) après les règles sont inclus dans ceux d'avant »

% ---- le contrôle
permise(q(P0, M0, neg), Q1) :- !, Q1 == q(P0, M0, neg).
permise(q(P0, M0, Pol), q(P1, M1, Pol)) :-
    ( P1 == P0 -> true ; P0 == represente, memberchk(P1, [source, non_ancre]) ),
    ( M1 == M0 -> true ; M0 == affirme, M1 == non_affirme ).

% un appui possible : app(Assertion, contenu | genre, Polarité)
sorte_d_appui(represente, contenu).
sorte_d_appui(oeuvre, genre).
appuis_possibles(Fs, As) :-
    findall(app(A, S, Pol),
            ( member(portee(A, P), Fs), sorte_d_appui(P, S), memberchk(modalite(A, affirme), Fs),
              memberchk(polarite(A, Pol), Fs) ),
            As0),
    sort(As0, As).

% les appuis que le noyau peut tirer (§ 1) : ils exigent en plus un porteur présent (satisfaction.pl, present/2 et
% appui_core, pour la forme de chaque atome) ; les liens lexicaux avec la requête sont supposés (sur-ensemble)
qualifiee(Fs, A, Pol, Portee) :-
    memberchk(modalite(A, affirme), Fs), memberchk(polarite(A, Pol), Fs), memberchk(portee(A, Portee), Fs),
    \+ ( member(alternative(_, As), Fs), memberchk(A, As) ).
present_(Fs, E) :- qualifiee(Fs, E, pos, represente).
coreferents(Fs, Vus0, Vus) :-
    (   ( member(coref(X, Y), Fs) ; member(coref(Y, X), Fs) ), memberchk(X, Vus0), \+ memberchk(Y, Vus0)
    ->  coreferents(Fs, [Y|Vus0], Vus)
    ;   Vus = Vus0
    ).
classe_de(Fs, E, C) :- coreferents(Fs, [E], C0), sort(C0, C).
nue_(Fs, E) :-
    \+ member(nom(_, E, _, _), Fs), \+ member(propriete(_, E, _, _), Fs), \+ member(relation(_, E, _, _, _), Fs),
    \+ member(relation(_, _, _, E, _), Fs), \+ member(role(_, _, E), Fs), \+ member(nombre(E, _), Fs),
    \+ member(distinct(E, _), Fs), \+ member(distinct(_, E), Fs).

tirable(Fs, app(E, contenu, pos)) :- member(entite(E, W, _), Fs), W \== nom_propre, qualifiee(Fs, E, pos, represente).
% type nié : entité nue ; prédicative (un membre présent dans la classe) ou seule dans sa classe
tirable(Fs, app(E, contenu, neg)) :-
    member(entite(E, W, _), Fs), W \== nom_propre, qualifiee(Fs, E, neg, represente), nue_(Fs, E),
    classe_de(Fs, E, C),
    once(( member(M, C), present_(Fs, M) ; C == [E] )).
tirable(Fs, app(E, genre, Pol)) :-
    member(entite(E, W, _), Fs), W \== nom_propre, qualifiee(Fs, E, Pol, oeuvre), ( Pol == neg -> nue_(Fs, E) ; true ).
tirable(Fs, app(A, contenu, Pol)) :-
    ( member(nom(A, E, _, _), Fs) ; member(propriete(A, E, _, _), Fs) ),
    qualifiee(Fs, A, Pol, represente), present_(Fs, E).
tirable(Fs, app(A, contenu, Pol)) :-
    member(relation(A, E1, _, E2, _), Fs), qualifiee(Fs, A, Pol, represente), present_(Fs, E1), present_(Fs, E2).
tirable(Fs, app(V, contenu, pos)) :- member(evenement(V, _, _), Fs), qualifiee(Fs, V, pos, represente).
% événement nié : un AUTRE événement présent a les mêmes rôles vers les mêmes référents, et les porteurs sont présents
tirable(Fs, app(N, contenu, neg)) :-
    member(evenement(N, _, _), Fs), qualifiee(Fs, N, neg, represente),
    once(( member(evenement(V, _, _), Fs), V \== N, qualifiee(Fs, V, pos, represente),
           forall(member(role(N, Ro, E), Fs),
                  ( present_(Fs, E), classe_de(Fs, E, C), member(role(V, Ro, E2), Fs), classe_de(Fs, E2, C) )) )).
tirable(Fs, app(role(V, Ro, E), contenu, pos)) :-
    member(role(V, Ro, E), Fs), qualifiee(Fs, V, pos, represente), present_(Fs, E).

appuis_tirables(Fs, As) :- findall(A, tirable(Fs, A), As0), sort(As0, As).

hors_portee_modalite(Fs, Autres) :-
    exclude([F]>>( F = portee(_, _) ; F = modalite(_, _) ), Fs, Autres0), msort(Autres0, Autres).

appuis_de_polarite(Pol, Fs, As) :- appuis_possibles(Fs, As0), findall(app(A, S, Pol), member(app(A, S, Pol), As0), As).

violation(F0, Fs, V) :-
    member(portee(A, _), F0), qualifs(F0, A, Q0),
    ( qualifs(Fs, A, Q1) -> \+ permise(Q0, Q1) ; Q1 = absente ),
    ( Q0 = q(_, _, neg) -> V = neg_reecrite(A, Q0, Q1) ; V = transition(A, Q0, Q1) ).
% appuis positifs et négatifs (contenu et genre) : inclusion (§ 1) ; un appui qui disparaît n'est pas une violation
violation(F0, Fs, appuis_crees(Cs)) :-
    appuis_de_polarite(pos, F0, A0), appuis_de_polarite(pos, Fs, A1), ord_subtract(A1, A0, Cs), Cs \== [].
violation(F0, Fs, appuis_negatifs_crees(Cs)) :-
    appuis_de_polarite(neg, F0, A0), appuis_de_polarite(neg, Fs, A1), ord_subtract(A1, A0, Cs), Cs \== [].
% les mêmes, tirés par le noyau : avec la présence des porteurs
violation(F0, Fs, appuis_tirables_crees(Cs)) :-
    appuis_tirables(F0, A0), appuis_tirables(Fs, A1), ord_subtract(A1, A0, Cs), Cs \== [].
% polarité, énonciateur et tout autre fait
violation(F0, Fs, autres_faits(moins(Moins), plus(Plus))) :-
    hors_portee_modalite(F0, H0), hors_portee_modalite(Fs, H1), H0 \== H1,
    subtract(H0, H1, Moins), subtract(H1, H0, Plus).

violations(F0, Fs, Vs) :- findall(V, violation(F0, Fs, V), Vs).

retrait_respecte(Contexte, F0, Fs) :-
    violations(F0, Fs, Vs),
    (   Vs == [] -> true ; throw(error(i_retrait_viole(Contexte, Vs), _)) ).

% ---- les graphes engendrés : la lecture de base d'une phrase (jetons, entités, faits : les arguments que le lecteur passe
% à figuration:figurer/7, interpretation.pl), dont on tire au hasard la portée, la modalité et la polarité
entree_de_figurer(La, Texte, Wss, e(L, Ts, Ents, Fs0)) :-
    setup_call_cleanup(
        wrap_predicate(figuration:figurer(Lg, _, T, E, F, _, _), capture_retrait, W,
                       ( nb_setval(entree_de_figurer, e(Lg, T, E, F)), W )),
        lire_analyse([f1], La, Texte, Wss, _),
        unwrap_predicate(figuration:figurer/7, capture_retrait)),
    nb_getval(entree_de_figurer, e(L, Ts, Ents, Fs0)).

figurer_graphe(e(L, Ts, Ents, _), Rs, G, Fs) :- figuration:figurer(L, Rs, Ts, Ents, G, Fs, _), !.

tirer(Valeurs, V) :- random_member(V, Valeurs).
portee_au_hasard(P) :-
    tirer([represente, represente, represente, represente, represente, oeuvre, oeuvre, source, non_ancre, autre_oeuvre,
           histoire], P).
modalite_au_hasard(M) :- tirer([affirme, affirme, affirme, affirme, affirme, affirme, non_affirme, possible, probable], M).
polarite_au_hasard(P) :- tirer([pos, pos, pos, neg], P).

engendrer(Fs0, G) :- maplist(fait_au_hasard, Fs0, G).
fait_au_hasard(portee(A, _), portee(A, P)) :- !, portee_au_hasard(P).
fait_au_hasard(modalite(A, _), modalite(A, M)) :- !, modalite_au_hasard(M).
fait_au_hasard(polarite(A, _), polarite(A, P)) :- !, polarite_au_hasard(P).
fait_au_hasard(F, F).

forcer_polarite(P, Fs0, Fs) :- maplist(forcer_polarite_(P), Fs0, Fs).
forcer_polarite_(P, polarite(A, _), polarite(A, P)) :- !.
forcer_polarite_(_, F, F).

% trafiquer(+Qualificatif-Valeur, +Assertion, +Faits, -Trafiques)
trafiquer(Q-V, A, F0, Fs) :-
    Vieux =.. [Q, A, _], Neuf =.. [Q, A, V],
    select(Vieux, F0, Neuf, Fs), !.

forcer_portees(P, Fs0, Fs) :- maplist(forcer_portee(P), Fs0, Fs).
forcer_portee(P, portee(A, _), portee(A, P)) :- !.
forcer_portee(_, F, F).

% des têtes (de l'œuvre, d'un texte, d'un contenant, d'une représentation) avec compléments et conjoints
tirage_tete(en, Texte, [Ws]) :-
    random_member(H, [woodcut, engraving, painting, tapestry, portrait, view, note, manual, label, margin, corner,
                      basket, chair]),
    random_member(D, [a, the, this]), random_member(Prep, [of, on, with, from, about]),
    random_member(C1, [abbot, ship, harbour, lantern, wall, primer, painting, margin]),
    random_member(C2, [monk, key, dog, ledger, garden]), random_member(V-Fo, [show-shows, lie-lies, mention-mentions]),
    Js = [j(d, D, D, 'DET', Tr, h, det), j(h, H, H, 'NOUN', [], v, nsubj), j(c, Prep, Prep, 'ADP', [], m, case),
          j(e, a, a, 'DET', ['Definite'='Ind'], m, det), j(m, C1, C1, 'NOUN', [], h, nmod),
          j(k, and, and, 'CCONJ', [], n, cc), j(f, a, a, 'DET', ['Definite'='Ind'], n, det),
          j(n, C2, C2, 'NOUN', [], m, conj), j(v, Fo, V, 'VERB', [], 0, root),
          j(g, a, a, 'DET', ['Definite'='Ind'], o, det), j(o, comet, comet, 'NOUN', [], v, obj)],
    determinant(D, Tr), numeroter(Js, Texte, Ws).
tirage_tete(fr, Texte, [Ws]) :-
    random_member(D-Fd-H, [un-'Une'-gravure, le-'La'-gravure, un-'Un'-tableau, le-'Le'-tableau, un-'Un'-manuel,
                           un-'Une'-'étiquette', le-'La'-marge, un-'Une'-vue]),
    random_member(P1, [de, sur, 'à']),
    random_member(C1, ['eau-forte', aquarelle, 'vélin', satin, navire, chasse, port, femme]),
    random_member(C2, [aquatinte, pomme, chien, table]), random_member(V-Fo, [montrer-montre, reposer-repose]),
    ( D == le -> Tr = ['Definite'='Def'] ; Tr = ['Definite'='Ind'] ),
    Js = [j(d, Fd, D, 'DET', Tr, h, det), j(h, H, H, 'NOUN', [], v, nsubj), j(c, P1, P1, 'ADP', [], m, case),
          j(e, un, un, 'DET', ['Definite'='Ind'], m, det), j(m, C1, C1, 'NOUN', [], h, nmod),
          j(k, et, et, 'CCONJ', [], n, cc), j(n, C2, C2, 'NOUN', [], m, conj), j(v, Fo, V, 'VERB', [], 0, root),
          j(g, un, un, 'DET', ['Definite'='Ind'], o, det), j(o, 'héron', 'héron', 'NOUN', [], v, obj)],
    numeroter(Js, Texte, Ws).

% les phrases sources des graphes : toutes celles du fichier, et des tirages
source_de_graphe(G, La-Texte-Wss) :-
    findall(L-T-W, cas(_, L, T, W), Fixes),
    set_random(seed(G)),
    findall(L-T-W, ( between(1, 60, _), random_member(L, [en, fr]), tirage_tete(L, T, W) ), Tetes),
    findall(en-T-[W], ( between(1, 60, _), phrase_libre(T, W) ), Libres),
    sources_niees(8, Niees),
    append([Fixes, Tetes, Libres, Niees], Sources),
    member(La-Texte-Wss, Sources).

ensembles_de_regles(Rss) :-
    toutes(T), include([_]>>maybe, T, R1),
    Rss = [[f1], [f2], [f3], [f4], [f5], [f1, f3], [f2, f3], T, R1].

% un cas engendré : le graphe G et l'ensemble de règles R
cas_engendre(Graine, La, Texte, Entree, G, Regles) :-
    source_de_graphe(Graine, La-Texte-Wss),
    entree_de_figurer(La, Texte, Wss, Entree), Entree = e(_, _, _, Fs0),
    (   member(G, [Fs0]) ; between(1, 4, _), engendrer(Fs0, G) ),
    ensembles_de_regles(Rss), member(Regles, Rss).

% les contre-exemples sont tous relevés ; on rapporte le plus petit (moins de règles, texte le plus court)
rapporter(_, []) :- !.
rapporter(Contexte, Vs0) :-
    msort(Vs0, [_-Min|_]), length(Vs0, N),
    throw(error(i_retrait_viole(Contexte, nombre(N), minimal(Min)), _)).

contre_exemple(Regles, Texte, F0, Fs, c(NR, L, V)-ex(Regles, Texte, V)) :-
    violations(F0, Fs, [V|_]), length(Regles, NR), atom_length(Texte, L).

:- begin_tests(figuration_retrait, [setup(preparer_k(A)), cleanup(restaurer_k(A))]).

% le contrôle lui-même, positif : les seules réécritures permises sont acceptées
test(i_retrait_controle_accepte_les_reecritures_permises) :-
    forall(member(Q0-Q1, [q(represente, affirme, pos)-q(represente, affirme, pos),
                          q(represente, affirme, pos)-q(non_ancre, affirme, pos),
                          q(represente, affirme, neg)-q(represente, affirme, neg),
                          q(represente, affirme, pos)-q(represente, non_affirme, pos),
                          q(represente, affirme, pos)-q(non_ancre, non_affirme, pos),
                          q(oeuvre, affirme, pos)-q(oeuvre, non_affirme, pos),
                          q(non_ancre, possible, neg)-q(non_ancre, possible, neg)]),
           ( permise(Q0, Q1) -> true ; throw(error(refusee(Q0, Q1), _)) )).
% négatif : chacune de ces réécritures est refusée
test(i_retrait_controle_refuse_les_autres) :-
    forall(member(Q0-Q1, [q(represente, affirme, pos)-q(oeuvre, affirme, pos),
                          q(non_ancre, affirme, pos)-q(oeuvre, affirme, pos),
                          q(source, affirme, pos)-q(represente, affirme, pos),
                          q(oeuvre, affirme, pos)-q(non_ancre, affirme, pos),
                          q(source, affirme, pos)-q(non_ancre, affirme, pos),
                          q(represente, affirme, pos)-q(autre_oeuvre, affirme, pos),
                          q(represente, non_affirme, pos)-q(represente, affirme, pos),
                          q(represente, possible, pos)-q(represente, non_affirme, pos),
                          q(represente, affirme, pos)-q(represente, affirme, neg),
                          q(represente, affirme, neg)-q(source, affirme, neg),
                          q(represente, affirme, neg)-q(non_ancre, affirme, neg),
                          q(represente, affirme, neg)-q(represente, non_affirme, neg),
                          q(oeuvre, affirme, neg)-q(oeuvre, non_affirme, neg),
                          q(represente, affirme, neg)-q(represente, affirme, pos)]),
           ( permise(Q0, Q1) -> throw(error(acceptee(Q0, Q1), _)) ; true )).
% cas limite : un appui genre ajouté, et un énonciateur changé, sont vus
test(i_retrait_controle_voit_l_appui_et_l_enonciateur) :-
    F0 = [entite(e, x, p), polarite(e, neg), modalite(e, affirme), portee(e, represente), enonciateur(e, auteur)],
    F1 = [entite(e, x, p), polarite(e, neg), modalite(e, affirme), portee(e, oeuvre), enonciateur(e, cite(y))],
    violations(F0, F1, Vs),
    memberchk(appuis_negatifs_crees([app(e, genre, neg)]), Vs),
    memberchk(neg_reecrite(e, _, _), Vs), memberchk(autres_faits(_, _), Vs),
    % un appui positif créé est vu aussi (modalité ramenée à affirme)
    P0 = [polarite(a, pos), modalite(a, non_affirme), portee(a, represente)],
    P1 = [polarite(a, pos), modalite(a, affirme), portee(a, represente)],
    violations(P0, P1, Ws), memberchk(appuis_crees([app(a, contenu, pos)]), Ws).

% le contrôle sur un graphe trafiqué : la lecture de « Un dessin sans cadre ; on ne voit pas le papier. », dont on
% réécrit à la main une assertion niée qui est un appui (le cadre, l'événement « voir »), de chacune des trois façons
% permises aux positives
test(i_retrait_controle_voit_une_neg_reecrite, [forall(( member(E, [e_1_4, v_1_8]),
                                                         member(Trafic, [portee-source, portee-non_ancre,
                                                                         modalite-non_affirme]) ))]) :-
    lire(noyau, neg_dessin, F0), qualifs(F0, E, q(represente, affirme, neg)),
    trafiquer(Trafic, E, F0, Fs), violations(F0, Fs, Vs),
    memberchk(neg_reecrite(E, q(represente, affirme, neg), _), Vs),
    \+ memberchk(appuis_negatifs_crees(_), Vs), \+ memberchk(appuis_tirables_crees(_), Vs),
    catch(( retrait_respecte(trafic, F0, Fs), fail ), error(i_retrait_viole(trafic, _), _), true).
% positif : le même graphe, intact puis avec la même réécriture sur une assertion positive (le dessin), est accepté
test(i_retrait_controle_accepte_le_graphe_intact) :-
    lire(noyau, neg_dessin, F0), violations(F0, F0, []), qualifs(F0, e_1_2, q(represente, affirme, pos)),
    trafiquer(portee-non_ancre, e_1_2, F0, Fs), violations(F0, Fs, []).
% cas limite : une assertion niée qui n'est pas un appui (portée source posée avant) : la réécriture de sa modalité ne
% change aucun appui, elle est refusée quand même (§ 4 : « aucune assertion niée n'est réécrite »)
test(i_retrait_controle_neg_sans_appui) :-
    lire(noyau, neg_dessin, F1), trafiquer(portee-source, e_1_4, F1, F0),
    trafiquer(modalite-non_affirme, e_1_4, F0, Fs), violations(F0, Fs, Vs),
    Vs = [neg_reecrite(e_1_4, q(source, affirme, neg), q(source, non_affirme, neg))].

% inclusion, positif : le porteur d'un aboiement nié (le chien) passe à source à la main ; l'appui négatif disparaît, et
% celui de l'aboiement affirmé avec lui, sans violation
test(i_retrait_controle_accepte_un_appui_negatif_disparu,
     [forall(member(Trafic, [portee-source, portee-non_ancre, modalite-non_affirme]))]) :-
    lire(noyau, neg_aboiement_temoin, F0), qualifs(F0, v_1_11, q(represente, affirme, neg)),
    appuis_tirables(F0, T0), memberchk(app(v_1_11, contenu, neg), T0), memberchk(app(v_1_7, contenu, pos), T0),
    trafiquer(Trafic, e_1_2, F0, Fs), violations(F0, Fs, []),
    appuis_tirables(Fs, T1), \+ memberchk(app(v_1_11, contenu, neg), T1).
% négatif : le sens inverse (un appui négatif qui apparaît) est refusé
test(i_retrait_controle_refuse_un_appui_negatif_apparu) :-
    lire(noyau, neg_aboiement_temoin, F1), trafiquer(portee-source, e_1_2, F1, F0),
    violations(F0, F1, Vs), memberchk(appuis_tirables_crees(Cs), Vs), memberchk(app(v_1_11, contenu, neg), Cs).
% cas limite : sans aboiement affirmé présent, l'événement nié n'a aucun appui, ni avant ni après (§ 1 : le noyau exige
% un porteur présent) ; et une négation existentielle (« aucun » référent seul de sa classe) n'exige aucun porteur
test(i_retrait_controle_limite_porteurs) :-
    lire(noyau, neg_aboiement_temoin, F0), trafiquer(portee-source, v_1_7, F0, F1),
    appuis_tirables(F1, T1), \+ memberchk(app(v_1_11, contenu, neg), T1),
    E = [entite(e, lion, p), polarite(e, neg), modalite(e, affirme), portee(e, represente)],
    appuis_tirables(E, [app(e, contenu, neg)]).

% § 4, « sur des lectures produites par le lecteur de base » : toutes les phrases du fichier, chaque règle seule et les
% 32 ensembles
test(i_retrait_lectures_du_lecteur) :-
    toutes(T),
    findall(Cx,
            ( cas(_, La, Texte, Wss), lire_analyse(noyau, La, Texte, Wss, F0),
              sous_ensemble(T, R), lire_analyse(R, La, Texte, Wss, Fs),
              contre_exemple(R, Texte, F0, Fs, Cx) ),
            Cxs),
    rapporter(lecteur, Cxs).
% le même, sur des têtes à compléments, des phrases libres et des phrases niées tirées (graine fixée et graine variable)
test(i_retrait_lectures_tirees) :-
    graines(Gs),
    findall(Cx,
            ( member(Graine, Gs), set_random(seed(Graine)),
              findall(L-Tx-W, ( between(1, 150, _), random_member(L, [en, fr]), tirage_tete(L, Tx, W) ), Tetes),
              findall(en-Tx-[W], ( between(1, 150, _), phrase_libre(Tx, W) ), Libres),
              sources_niees(8, Niees),
              append([Tetes, Libres, Niees], Ps),
              member(La-Texte-Wss, Ps), lire_analyse(noyau, La, Texte, Wss, F0),
              ensembles_de_regles(Rss), member(R, Rss), lire_analyse(R, La, Texte, Wss, Fs),
              contre_exemple(R, Texte, F0, Fs, Cx) ),
            Cxs),
    rapporter(tirages(Gs), Cxs).
% § 4, « et sur des graphes engendrés » : portée (dont oeuvre, source, non_ancre déjà posées), modalité et polarité tirées
test(i_retrait_graphes_engendres) :-
    graines(Gs),
    findall(Cx,
            ( member(Graine, Gs),
              cas_engendre(Graine, _, Texte, Entree, G, R),
              figurer_graphe(Entree, R, G, Fs),
              contre_exemple(R, Texte, G, Fs, Cx) ),
            Cxs),
    rapporter(graphes(Gs), Cxs).
% positif : le générateur n'est pas à vide (chaque règle réécrit au moins un graphe ; il y a des têtes de l'œuvre)
test(i_retrait_le_generateur_exerce_les_regles) :-
    set_random(seed(20261225)),
    findall(R-oe,
            ( cas_engendre(20261225, _, _, Entree, G, [R]), figurer_graphe(Entree, [R], G, Fs),
              msort(G, G1), msort(Fs, F1), G1 \== F1, memberchk(portee(_, oeuvre), G) ),
            L0),
    sort(L0, L),
    forall(member(R, [f1, f2, f3, f4, f5]), ( memberchk(R-oe, L) -> true ; throw(error(regle_jamais_exercee(R), _)) )).
% 1.5 : le générateur nie des assertions là où la règle s'appliquerait : pour chaque règle, une assertion niée d'un
% graphe serait réécrite par elle si le même graphe était tout positif
test(i_retrait_le_generateur_nie_des_positions_des_regles) :-
    forall(member(R, [f1, f2, f3, f4, f5]),
           (   once(( cas_engendre(20261225, _, _, Entree, G, [R]),
                      member(polarite(A, neg), G), qualifs(G, A, q(represente, affirme, neg)),
                      forcer_polarite(pos, G, GP), figurer_graphe(Entree, [R], GP, Fs),
                      qualifs(Fs, A, Q), Q \== q(represente, affirme, pos) ))
           ->  true
           ;   throw(error(position_niee_jamais_engendree(R), _))
           )).
% cas limite : un graphe dont tout est déjà hors de `represente` garde ses portées, et aucune règle ne change rien
test(i_retrait_limite_portees_deja_posees) :-
    toutes(T),
    findall(Cx,
            ( member(P, [oeuvre, source, non_ancre, autre_oeuvre, histoire]),
              cas(_, La, Texte, Wss), entree_de_figurer(La, Texte, Wss, Entree), Entree = e(_, _, _, Fs0),
              forcer_portees(P, Fs0, G), figurer_graphe(Entree, T, G, Fs),
              include([F]>>(F = portee(_, _)), G, P0), include([F]>>(F = portee(_, _)), Fs, P1),
              msort(P0, S0), msort(P1, S1), S0 \== S1,
              atom_length(Texte, Lg), subtract(Fs, G, Plus), Cx = c(Lg, P)-ex(P, Texte, Plus) ),
            Cxs),
    rapporter(portees_deja_posees, Cxs).
% cas limite : la liste de règles vide, sur des graphes engendrés, ne change rien
test(i_retrait_limite_liste_vide_sur_graphes) :-
    graines([G0|_]), set_random(seed(G0)),
    forall(cas(Id, La, Texte, Wss),
           ( entree_de_figurer(La, Texte, Wss, Entree), Entree = e(_, _, _, Fs0), engendrer(Fs0, G),
             figurer_graphe(Entree, [], G, Fs), msort(G, S), msort(Fs, S1),
             ( S == S1 -> true ; throw(error(change_sans_regle(Id), _)) ) )).

:- end_tests(figuration_retrait).

% ---- les assertions niées (1.5, § 1 et § 4)

% la phrase inventée : « cadre » est nié par « sans », « papier » par « on ne voit pas » (prédicat de présence nié) ; le
% papier est un défini sans antécédent (F2), le cadre le complément d'un nom (F3 si la tête a le statut œuvre). Le
% lecteur de base donne déjà au papier (matériau) la portée oeuvre et la modalité non_affirme : sa position F2 ne se
% mesure que sur le graphe construit du contre-exemple
n(100000506, 'noun.artifact', [100000010], [drawing], [dessin]).
n(100000507, 'noun.artifact', [100000010], [paper], [papier]).           % « la feuille de papier » (§ 3)
vb(200000062, 'verb.perception', [], [see], [voir]).
vb(200000063, 'verb.stative', [], [appear], ['apparaître']).

cas(neg_dessin, fr, 'Un dessin sans cadre ; on ne voit pas le papier.', [[
    w('Un', un, 'DET', ['Definite'='Ind'], 2, det), w(dessin, dessin, 'NOUN', [], 0, root),
    w(sans, sans, 'ADP', [], 4, case), w(cadre, cadre, 'NOUN', [], 2, nmod), w(';', ';', 'PUNCT', [], 8, punct),
    w(on, on, 'PRON', [], 8, nsubj), w(ne, ne, 'ADV', ['Polarity'='Neg'], 8, advmod),
    w(voit, voir, 'VERB', [], 2, parataxis), w(pas, pas, 'ADV', ['Polarity'='Neg'], 8, advmod),
    w(le, le, 'DET', ['Definite'='Def'], 11, det), w(papier, papier, 'NOUN', [], 8, obj),
    w('.', '.', 'PUNCT', [], 2, punct)]]).

% 1.5 (§ 1) : un appui négatif disparaît, sans réécriture, quand son porteur perd sa présence. La phrase (de
% l'implémenteur, inventée) : l'aboiement nié garde ses qualificatifs, son agent passe à source, l'aboiement affirmé
% de la relative aussi (complétive d'un verbe de communication, F3). Le témoin : la même sans « a caption mentions »
n(100000508, 'noun.animal', [100000413], [hound], []).
vb(200000064, 'verb.perception', [], [bark], [aboyer]).

cas(neg_aboiement, en, 'A caption mentions that the hound, a dog that barks, does not bark.', [[
    w('A', a, 'DET', ['Definite'='Ind'], 2, det), w(caption, caption, 'NOUN', [], 3, nsubj),
    w(mentions, mention, 'VERB', [], 0, root), w(that, that, 'SCONJ', [], 15, mark),
    w(the, the, 'DET', ['Definite'='Def'], 6, det), w(hound, hound, 'NOUN', [], 15, nsubj),
    w(',', ',', 'PUNCT', [], 9, punct), w(a, a, 'DET', ['Definite'='Ind'], 9, det), w(dog, dog, 'NOUN', [], 6, appos),
    w(that, that, 'PRON', ['PronType'='Rel'], 11, nsubj), w(barks, bark, 'VERB', [], 9, 'acl:relcl'),
    w(',', ',', 'PUNCT', [], 9, punct), w(does, do, 'AUX', [], 15, aux), w(not, not, 'PART', [], 15, advmod),
    w(bark, bark, 'VERB', [], 3, ccomp), w('.', '.', 'PUNCT', [], 3, punct)]]).
cas(neg_aboiement_temoin, en, 'The hound, a dog that barks, does not bark.', [[
    w('The', the, 'DET', ['Definite'='Def'], 2, det), w(hound, hound, 'NOUN', [], 11, nsubj),
    w(',', ',', 'PUNCT', [], 5, punct), w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(dog, dog, 'NOUN', [], 2, appos),
    w(that, that, 'PRON', ['PronType'='Rel'], 7, nsubj), w(barks, bark, 'VERB', [], 5, 'acl:relcl'),
    w(',', ',', 'PUNCT', [], 5, punct), w(does, do, 'AUX', [], 11, aux), w(not, not, 'PART', [], 11, advmod),
    w(bark, bark, 'VERB', [], 0, root), w('.', '.', 'PUNCT', [], 11, punct)]]).

% toute assertion niée de la lecture sans option garde ses qualificatifs
niees_inchangees(Contexte, F0, Fs) :-
    forall(member(polarite(A, neg), F0),
           ( qualifs(F0, A, Q0),
             ( qualifs(Fs, A, Q1), Q1 == Q0 -> true ; throw(error(neg_reecrite(Contexte, A, avant(Q0)), _)) ) )).

% les positions niées : position(Nom, Règles qui s'y appliqueraient, statut attendu du jumeau positif)
position(sujet_de_representation, [f1],     oeuvre).
position(complement_de_l_oeuvre,  [f1, f3], oeuvre_affirme).
position(complement_de_texte,     [f3],     source).
position(objet_de_communication,  [f3],     source).
position(theme_non_visible,       [f4],     non_affirme).
position(complement_de_nom,       [f5],     non_affirme).
position(defini_sans_antecedent,  [f2],     non_affirme).

% tirage_nie(+Position, -Langue, -Nie, -Positif) : deux phrases jumelles, c(Texte, Wss, Cible), qui ne diffèrent que par
% la négation
tirage_nie(Pos, La, c(TN, [WsN], EN), c(TP, [WsP], EP)) :-
    random_member(La, [en, fr]), choix(Pos, La, C),
    phrase_nie(C, nie, JsN, L, Rel), numeroter(JsN, TN, WsN), indice(WsN, L, Rel, EN),
    phrase_nie(C, pos, JsP0, L, RelP), articles(La, JsP0, JsP), numeroter(JsP, TP, WsP), indice(WsP, L, RelP, EP), !.

% « an » devant voyelle (anglais)
articles(fr, Js, Js).
articles(en, Js0, Js) :- maplist(article(Js0), Js0, Js).
article(Js, j(N, F0, a, 'DET', Tr, H, R), j(N, F, a, 'DET', Tr, H, R)) :-
    member(j(H, Fo, _, _, _, _, _), Js), voyelle(Fo), !, ( F0 == 'A' -> F = 'An' ; F = an ).
article(_, J, J).

% le déterminant : indéfini, ou « no », « aucun » ; en tête de phrase avec la majuscule
det_nie(en, pos, _, F-a-['Definite'='Ind'], Maj) :- ( Maj == maj -> F = 'A' ; F = a ).
det_nie(en, nie, _, F-no-['PronType'='Neg'], Maj) :- ( Maj == maj -> F = 'No' ; F = no ).
det_nie(fr, pos, G, F-un-['Definite'='Ind'], Maj) :- forme_un(G, Maj, F).
det_nie(fr, nie, G, F-aucun-['PronType'='Neg'], Maj) :- forme_aucun(G, Maj, F).
forme_un(m, maj, 'Un').   forme_un(m, min, un).   forme_un(f, maj, 'Une').    forme_un(f, min, une).
forme_aucun(m, maj, 'Aucun'). forme_aucun(m, min, aucun). forme_aucun(f, maj, 'Aucune'). forme_aucun(f, min, aucune).
dt(Nom, Tete, F-L-Tr, j(Nom, F, L, 'DET', Tr, Tete, det)).

choix(sujet_de_representation, en, c(sr, en, N, m, V-Fo, Obj-m)) :-
    random_member(N, [woodcut, engraving, tapestry, painting]), random_member(V-Fo, [show-shows, depict-depicts]),
    random_member(Obj, [ship, dog, lantern, harbour]).
choix(sujet_de_representation, fr, c(sr, fr, N, G, V-Fo, Obj-GO)) :-
    random_member(N-G, [gravure-f, tapisserie-f, tableau-m]),
    random_member(V-Fo, [montrer-montre, 'représenter'-'représente']),
    random_member(Obj-GO, [navire-m, chien-m, lanterne-f, port-m]).
choix(complement_de_l_oeuvre, en, c(co, en, H, M)) :-
    random_member(H, [woodcut, engraving, painting]), random_member(M, [aquatint, satin]).
choix(complement_de_l_oeuvre, fr, c(co, fr, H, M)) :-
    random_member(H, [gravure]), random_member(M, [aquatinte, satin]).
choix(complement_de_texte, en, c(ct, en, H, X-m)) :-
    random_member(H, [note, label, caption, manual]), random_member(X, [siege, hunt, battle, harbour]).
choix(complement_de_texte, fr, c(ct, fr, H-G, X-GX)) :-
    % « étiquette » n'est pas tirée : le lecteur de base donne déjà la portée oeuvre à certains de ses compléments
    random_member(H-G, [note-f, manuel-m]), random_member(X-GX, [chasse-f, bataille-f, port-m]).
choix(objet_de_communication, en, c(oc, en, S-m, Obj-m)) :-
    random_member(S, [scroll, caption, herald, monk]), random_member(Obj, [battle, comet, siege, dog]).
choix(objet_de_communication, fr, c(oc, fr, S-G, Obj-GO)) :-
    random_member(S-G, [rouleau-m, 'héraut'-m, moine-m, 'légende'-f]),
    random_member(Obj-GO, [bataille-f, 'comète'-f, chien-m, femme-f]).
choix(theme_non_visible, La, c(tn, La, Voix, N-G)) :-
    random_member(Voix, [passif, actif]),
    ( La == en -> random_member(N-G, [coin-m, key-m, lantern-m, dog-m])
    ; random_member(N-G, ['pièce'-f, clef-f, lanterne-f, chien-m]) ).
choix(complement_de_nom, en, c(cn, en, K, H-m, P-m)) :-
    random_member(K, [of, genitif]), random_member(H, [chair, lantern, ship]), random_member(P, [abbot, monk, herald]).
choix(complement_de_nom, fr, c(cn, fr, de, H-G, P-m)) :-
    random_member(H-G, [chaise-f, lanterne-f, navire-m]), random_member(P, ['abbé', moine, 'héraut']).
choix(defini_sans_antecedent, La, c(da, La, Voix, N-G)) :-
    random_member(Voix, [vu, apparait]),
    ( La == en -> random_member(N-G, [margin-m, corner-m, frame-m])
    ; random_member(N-G, [marge-f, coin-m, cadre-m]) ).

% phrase_nie(+Choix, +nie|pos, -Jetons, -LemmeCible, -RelationCible)
phrase_nie(c(sr, La, N, G, V-Fo, Obj-GO), S, Js, N, nsubj) :-
    det_nie(La, S, G, D, maj), det_nie(La, pos, GO, DO, min), dt(d, g, D, JD), dt(e, o, DO, JE),
    ( La == fr, S == nie -> Ne = [j(ne, ne, ne, 'ADV', ['Polarity'='Neg'], v, advmod)] ; Ne = [] ),
    append([[JD, j(g, N, N, 'NOUN', [], v, nsubj)], Ne,
            [j(v, Fo, V, 'VERB', [], 0, root), JE, j(o, Obj, Obj, 'NOUN', [], v, obj)]], Js).
% les prépositions de l'exemple du § 1 (« à l'encre … sur papier ») : à, sur ; in, on
phrase_nie(c(co, La, H, M), S, Js, M, nmod) :-
    preposition(La, M, P0, Art), ( S == nie -> sans(La, P), Arts = [] ; P = P0, Arts = Art ),
    ( La == en -> D = 'A'-a-['Definite'='Ind'], V = show-shows, DO = a-a-['Definite'='Ind'], Obj = ship
    ; D = 'Une'-un-['Definite'='Ind'], V = montrer-montre, DO = un-un-['Definite'='Ind'], Obj = port ),
    V = VL-VF, dt(d, g, D, JD), dt(e, o, DO, JE),
    append([[JD, j(g, H, H, 'NOUN', [], v, nsubj), j(c, P, P, 'ADP', [], m, case)], Arts,
            [j(m, M, M, 'NOUN', [], g, nmod), j(v, VF, VL, 'VERB', [], 0, root), JE,
             j(o, Obj, Obj, 'NOUN', [], v, obj)]], Js).
phrase_nie(c(ct, en, H, X-G), S, Js, X, nmod) :-
    det_nie(en, S, G, DX, min), dt(e, m, DX, JE),
    Js = [j(d, 'A', a, 'DET', ['Definite'='Ind'], g, det), j(g, H, H, 'NOUN', [], v, nsubj),
          j(c, about, about, 'ADP', [], m, case), JE, j(m, X, X, 'NOUN', [], g, nmod), j(v, lies, lie, 'VERB', [], 0, root)].
phrase_nie(c(ct, fr, H-G, X-GX), S, Js, X, nmod) :-
    det_nie(fr, pos, G, D, maj), det_nie(fr, S, GX, DX, min), dt(d, g, D, JD), dt(e, m, DX, JE),
    Js = [JD, j(g, H, H, 'NOUN', [], v, nsubj), j(c, 'd\'', de, 'ADP', [], m, case), JE,
          j(m, X, X, 'NOUN', [], g, nmod), j(v, repose, reposer, 'VERB', [], 0, root)].
phrase_nie(c(oc, La, Suj-G, Obj-GO), S, Js, Obj, obj) :-
    det_nie(La, pos, G, D, maj), det_nie(La, S, GO, DO, min), dt(d, g, D, JD), dt(e, o, DO, JE),
    ( La == en -> VF = mentions, VL = mention ; VF = mentionne, VL = mentionner ),
    ( La == fr, S == nie -> Ne = [j(ne, ne, ne, 'ADV', ['Polarity'='Neg'], v, advmod)] ; Ne = [] ),
    append([[JD, j(g, Suj, Suj, 'NOUN', [], v, nsubj)], Ne,
            [j(v, VF, VL, 'VERB', [], 0, root), JE, j(o, Obj, Obj, 'NOUN', [], v, obj)]], Js).
phrase_nie(c(tn, La, passif, N-G), S, Js, N, 'nsubj:pass') :-
    det_nie(La, S, G, D, maj), dt(d, g, D, JD),
    ( La == en -> X = is-be, V = hidden-hide
    ; X = est-'être', ( G == f -> V = 'cachée'-cacher ; V = 'caché'-cacher ) ),
    X = XF-XL, V = VF-VL,
    ( La == fr, S == nie -> Ne = [j(ne, 'n\'', ne, 'ADV', ['Polarity'='Neg'], v, advmod)] ; Ne = [] ),
    append([[JD, j(g, N, N, 'NOUN', [], v, 'nsubj:pass')], Ne,
            [j(x, XF, XL, 'AUX', [], v, 'aux:pass'), j(v, VF, VL, 'VERB', ['VerbForm'='Part'], 0, root)]], Js).
phrase_nie(c(tn, La, actif, N-G), S, Js, N, obj) :-
    ( La == en -> Femme = woman, GF = m, VF = hides, VL = hide ; Femme = femme, GF = f, VF = cache, VL = cacher ),
    det_nie(La, pos, GF, D, maj), det_nie(La, S, G, DO, min), dt(d, g, D, JD), dt(e, m, DO, JE),
    ( La == fr, S == nie -> Ne = [j(ne, ne, ne, 'ADV', ['Polarity'='Neg'], v, advmod)] ; Ne = [] ),
    append([[JD, j(g, Femme, Femme, 'NOUN', [], v, nsubj)], Ne,
            [j(v, VF, VL, 'VERB', [], 0, root), JE, j(m, N, N, 'NOUN', [], v, obj)]], Js).
phrase_nie(c(cn, en, of, H-_, P-G), S, Js, P, nmod) :-
    det_nie(en, S, G, D, min), dt(e, m, D, JE),
    Js = [j(d, 'The', the, 'DET', ['Definite'='Def'], g, det), j(g, H, H, 'NOUN', [], v, nsubj),
          j(c, of, of, 'ADP', [], m, case), JE, j(m, P, P, 'NOUN', [], g, nmod),
          j(x, is, be, 'AUX', [], v, cop), j(v, pale, pale, 'ADJ', [], 0, root)].
phrase_nie(c(cn, en, genitif, H-_, P-G), S, Js, P, 'nmod:poss') :-
    det_nie(en, S, G, D, maj), dt(e, m, D, JE),
    Js = [JE, j(m, P, P, 'NOUN', [], g, 'nmod:poss'), j(c, '\'s', '\'s', 'PART', [], m, case),
          j(g, H, H, 'NOUN', [], v, nsubj), j(x, is, be, 'AUX', [], v, cop), j(v, pale, pale, 'ADJ', [], 0, root)].
phrase_nie(c(cn, fr, de, H-G, P-GP), S, Js, P, nmod) :-
    det_nie(fr, S, GP, D, min), dt(e, m, D, JE), ( G == f -> Le = 'La', Adj = 'pâle' ; Le = 'Le', Adj = 'pâle' ),
    Js = [j(d, Le, le, 'DET', ['Definite'='Def'], g, det), j(g, H, H, 'NOUN', [], v, nsubj),
          j(c, 'd\'', de, 'ADP', [], m, case), JE, j(m, P, P, 'NOUN', [], g, nmod),
          j(x, est, 'être', 'AUX', [], v, cop), j(v, Adj, Adj, 'ADJ', [], 0, root)].
phrase_nie(c(da, en, apparait, N-_), S, Js, N, nsubj) :-
    Suj = [j(d, 'The', the, 'DET', ['Definite'='Def'], g, det), j(g, N, N, 'NOUN', [], v, nsubj)],
    ( S == nie -> Vs = [j(x, does, do, 'AUX', [], v, aux), j(n, not, not, 'PART', [], v, advmod),
                        j(v, appear, appear, 'VERB', [], 0, root)]
    ; Vs = [j(v, appears, appear, 'VERB', [], 0, root)] ),
    append(Suj, Vs, Js).
phrase_nie(c(da, fr, apparait, N-G), S, Js, N, nsubj) :-
    ( G == f -> Le = 'La' ; Le = 'Le' ),
    Suj = [j(d, Le, le, 'DET', ['Definite'='Def'], g, det), j(g, N, N, 'NOUN', [], v, nsubj)],
    ( S == nie -> Vs = [j(ne, 'n\'', ne, 'ADV', ['Polarity'='Neg'], v, advmod),
                        j(v, 'apparaît', 'apparaître', 'VERB', [], 0, root),
                        j(n, pas, pas, 'ADV', ['Polarity'='Neg'], v, advmod)]
    ; Vs = [j(v, 'apparaît', 'apparaître', 'VERB', [], 0, root)] ),
    append(Suj, Vs, Js).
phrase_nie(c(da, en, vu, N-_), S, Js, N, obj) :-
    ( S == nie -> Vs = [j(x, do, do, 'AUX', [], v, aux), j(n, not, not, 'PART', [], v, advmod)] ; Vs = [] ),
    append([[j(s, 'We', we, 'PRON', [], v, nsubj)], Vs,
            [j(v, see, see, 'VERB', [], 0, root), j(d, the, the, 'DET', ['Definite'='Def'], g, det),
             j(g, N, N, 'NOUN', [], v, obj)]], Js).
phrase_nie(c(da, fr, vu, N-G), S, Js, N, obj) :-
    ( G == f -> Le = la ; Le = le ),
    ( S == nie -> Ne = [j(ne, ne, ne, 'ADV', ['Polarity'='Neg'], v, advmod)],
                  Pas = [j(n, pas, pas, 'ADV', ['Polarity'='Neg'], v, advmod)] ; Ne = [], Pas = [] ),
    append([[j(s, 'On', on, 'PRON', [], v, nsubj)], Ne, [j(v, voit, voir, 'VERB', [], 0, root)], Pas,
            [j(d, Le, le, 'DET', ['Definite'='Def'], g, det), j(g, N, N, 'NOUN', [], v, obj)]], Js).

sans(en, without).
sans(fr, sans).
preposition(en, aquatint, in, []).
preposition(en, satin, on, []).
preposition(fr, aquatinte, 'à', [j(l, 'l\'', le, 'DET', ['Definite'='Def'], m, det)]).
preposition(fr, satin, sur, []).

% « A S mentions that the P, a A that Vs, does not V. » : tirage des mots (sujets, porteurs, verbes intransitifs)
tirage_porteur(Texte, [Ws], P, VN, VP) :-
    random_member(S, [caption, scroll, label, note, herald]), random_member(P, [hound, man, monk]),
    random_member(A-Art, [dog-a, angel-an, boy-a]),
    random_member(VL-Vs, [bark-barks, sleep-sleeps, sing-sings, pray-prays]), VN = VL, VP = Vs,
    Js = [j(d, 'A', a, 'DET', ['Definite'='Ind'], g, det), j(g, S, S, 'NOUN', [], v, nsubj),
          j(v, mentions, mention, 'VERB', [], 0, root), j(t, that, that, 'SCONJ', [], n, mark),
          j(e, the, the, 'DET', ['Definite'='Def'], p, det), j(p, P, P, 'NOUN', [], n, nsubj),
          j(k1, ',', ',', 'PUNCT', [], a, punct), j(f, Art, a, 'DET', ['Definite'='Ind'], a, det),
          j(a, A, A, 'NOUN', [], p, appos), j(r, that, that, 'PRON', ['PronType'='Rel'], rv, nsubj),
          j(rv, Vs, VL, 'VERB', [], a, 'acl:relcl'), j(k2, ',', ',', 'PUNCT', [], a, punct),
          j(x, does, do, 'AUX', [], n, aux), j(no, not, not, 'PART', [], n, advmod),
          j(n, VL, VL, 'VERB', [], v, ccomp), j(k3, '.', '.', 'PUNCT', [], v, punct)],
    numeroter(Js, Texte, Ws).
% le porteur, l'événement nié (dernier verbe de la complétive) et l'événement affirmé de la relative
cibles_porteur([Ws], P, NieL, FormeRel, E, N, V) :-
    indice(Ws, P, nsubj, E),
    nth1(IN, Ws, w(_, NieL, 'VERB', _, _, ccomp)), nth1(IV, Ws, w(FormeRel, NieL, 'VERB', _, _, 'acl:relcl')), !,
    atomic_list_concat([v_1_, IN], N), atomic_list_concat([v_1_, IV], V).

% des phrases niées pour les sources des propriétés : N par position
sources_niees(N, Sources) :-
    findall(La-T-Wss,
            ( position(P, _, _), between(1, N, _), tirage_nie(P, La, c(T, Wss, _), _) ),
            Sources).

% une position, toutes les graines : la cible est niée par le lecteur et garde ses qualificatifs (sous les règles de la
% position et sous les cinq), I-RETRAIT tient ; la jumelle positive, elle, est réécrite (la position est bien celle
% d'une règle)
propriete_niee(Pos) :-
    position(Pos, Regles, Attendu), toutes(T), graines(Gs),
    forall(member(G, Gs),
           tirages(40, G,
                   ( tirage_nie(Pos, La, c(TN, WN, EN), c(TP, WP, EP)),
                     lire_analyse(noyau, La, TN, WN, F0),
                     (   qualifs(F0, EN, Q0), Q0 = q(represente, _, neg) -> true
                     ;   throw(error(cible_pas_niee(Pos, graine(G), TN), _))
                     ),
                     forall(member(R, [Regles, T]),
                            ( lire_analyse(R, La, TN, WN, Fs),
                              ( qualifs(Fs, EN, Q), Q == Q0 -> true
                              ; qualifs(Fs, EN, Q1), throw(error(neg_reecrite(Pos, graine(G), TN, R, obtenu(Q1)), _)) ),
                              niees_inchangees(TN-R, F0, Fs), retrait_respecte(TN-R, F0, Fs) )),
                     lire_analyse(noyau, La, TP, WP, P0), lire_analyse(Regles, La, TP, WP, PFs),
                     (   qualifs(P0, EP, q(represente, affirme, pos)), attendu(PFs, P0, EP, Attendu) -> true
                     ;   throw(error(jumelle_positive_non_reecrite(Pos, graine(G), TP, attendu(Attendu)), _))
                     ) ))).

:- begin_tests(figuration_retrait_neg, [setup(preparer_k(A)), cleanup(restaurer_k(A))]).

% la phrase inventée « Un dessin sans cadre ; on ne voit pas le papier. » : avec f1 à f5 (et chaque ensemble de règles),
% les qualificatifs des assertions niées sont inchangés
test(neg_s1_dessin_sans_cadre) :-
    lire(noyau, neg_dessin, F0),
    qualifs(F0, e_1_4, q(represente, affirme, neg)), qualifs(F0, e_1_11, q(_, _, neg)),
    toutes(T),
    forall(sous_ensemble(T, R),
           ( lire(R, neg_dessin, Fs), niees_inchangees(R, F0, Fs), retrait_respecte(neg_dessin-R, F0, Fs) )).
% contre-exemple : un graphe construit (dessin de statut œuvre du lecteur de base, papier figuré avant toute règle),
% le même tout positif : le papier est réécrit par F2 (défini sans antécédent), le cadre par F3 ; nié, aucun ne l'est
test(neg_s1_dessin_contre_exemple_positif) :-
    cas(neg_dessin, La, Texte, Wss), entree_de_figurer(La, Texte, Wss, Entree), Entree = e(_, _, _, Fs0),
    trafiquer(portee-oeuvre, e_1_2, Fs0, Fs1), trafiquer(portee-represente, e_1_11, Fs1, Fs2),
    trafiquer(modalite-affirme, e_1_11, Fs2, G),
    toutes(T),
    forcer_polarite(pos, G, GP), figurer_graphe(Entree, T, GP, FsP),
    attendu(FsP, GP, e_1_11, non_affirme), attendu(FsP, GP, e_1_4, oeuvre_affirme),
    figurer_graphe(Entree, T, G, Fs),
    niees_inchangees(dessin_oeuvre, G, Fs), retrait_respecte(dessin_oeuvre, G, Fs).
% cas limite : un graphe entièrement nié n'est réécrit par aucune règle, quelles que soient les phrases du fichier
test(neg_s1_limite_graphe_tout_nie) :-
    toutes(T),
    findall(Cx,
            ( cas(_, La, Texte, Wss), entree_de_figurer(La, Texte, Wss, Entree), Entree = e(_, _, _, Fs0),
              forcer_polarite(neg, Fs0, G), figurer_graphe(Entree, T, G, Fs),
              msort(G, S0), msort(Fs, S1), S0 \== S1,
              atom_length(Texte, Lg), subtract(Fs, G, Plus), Cx = c(Lg, Texte)-ex(Texte, Plus) ),
            Cxs),
    rapporter(graphe_tout_nie, Cxs).
% propriété générale (graine fixée et graine variable), par position niée
test(gen_neg_s1_sujet_de_representation) :- propriete_niee(sujet_de_representation).
test(gen_neg_s1_complement_de_l_oeuvre) :- propriete_niee(complement_de_l_oeuvre).
test(gen_neg_s1_complement_de_texte) :- propriete_niee(complement_de_texte).
test(gen_neg_s1_objet_de_communication) :- propriete_niee(objet_de_communication).
test(gen_neg_s1_theme_non_visible) :- propriete_niee(theme_non_visible).
test(gen_neg_s1_complement_de_nom) :- propriete_niee(complement_de_nom).
test(gen_neg_s1_defini_sans_antecedent) :- propriete_niee(defini_sans_antecedent).

% 1.5 : l'exemple de l'aboiement. F3 (« la complétive [...] ainsi que les événements et relations ») : le chien et
% l'aboiement de la relative passent à source ; l'aboiement nié garde ses qualificatifs ; les appuis positif et négatif
% de l'aboiement disparaissent ensemble, et I-RETRAIT tient (inclusion)
test(neg_s1_appui_negatif_disparait_avec_le_porteur, [forall(member(R, [[f3], [f1, f3], [f1, f2, f3, f4, f5]]))]) :-
    lire(noyau, neg_aboiement, F0),
    qualifs(F0, v_1_15, q(represente, affirme, neg)), memberchk(role(v_1_15, agent, e_1_6), F0),
    appuis_tirables(F0, T0), memberchk(app(v_1_15, contenu, neg), T0), memberchk(app(v_1_11, contenu, pos), T0),
    lire(R, neg_aboiement, Fs),
    niees_inchangees(aboiement-R, F0, Fs), retrait_respecte(aboiement-R, F0, Fs),
    attendu(Fs, F0, e_1_6, source), attendu(Fs, F0, v_1_11, source),
    appuis_tirables(Fs, T1),
    \+ memberchk(app(v_1_15, contenu, neg), T1), \+ memberchk(app(v_1_11, contenu, pos), T1).
% contre-exemple : sans « a caption mentions », rien ne change, l'appui négatif reste
test(neg_s1_appui_negatif_reste_sans_communication) :-
    toutes(T), lire(noyau, neg_aboiement_temoin, F0), lire(T, neg_aboiement_temoin, Fs),
    appuis_tirables(Fs, T1), memberchk(app(v_1_11, contenu, neg), T1), memberchk(app(v_1_7, contenu, pos), T1),
    identique(neg_aboiement_temoin, T), retrait_respecte(temoin, F0, Fs).
% cas limite : la phrase à complétive sans F3 : aucune autre règle n'y touche
test(neg_s1_appui_negatif_reste_sans_f3) :-
    identique(neg_aboiement, [f1, f2, f4, f5]).
% propriété générale (graine fixée et graine variable) : des variantes de la même construction
test(gen_neg_s1_porteur_mentionne) :-
    toutes(T), graines(Gs),
    forall(member(G, Gs),
           tirages(40, G,
                   ( tirage_porteur(Texte, Wss, PorteurL, NieL, PosL),
                     lire_analyse(noyau, en, Texte, Wss, F0),
                     cibles_porteur(Wss, PorteurL, NieL, PosL, E, N, V),
                     appuis_tirables(F0, T0),
                     (   qualifs(F0, N, q(represente, affirme, neg)), memberchk(app(N, contenu, neg), T0),
                         memberchk(app(V, contenu, pos), T0) -> true
                     ;   throw(error(premisse_non_tenue(graine(G), Texte, T0), _))
                     ),
                     forall(member(R, [[f3], T]),
                            ( lire_analyse(R, en, Texte, Wss, Fs),
                              niees_inchangees(Texte-R, F0, Fs), retrait_respecte(Texte-R, F0, Fs),
                              appuis_tirables(Fs, T1),
                              (   qualifs(Fs, E, q(source, affirme, pos)), \+ memberchk(app(N, contenu, neg), T1),
                                  \+ memberchk(app(V, contenu, pos), T1) -> true
                              ;   throw(error(porteur_non_retire(graine(G), Texte, R, T1), _))
                              ) )) ))).

:- end_tests(figuration_retrait_neg).

% ---- non-régression (§ 4) et contre-exemple
lecture_retrait(Id, Rs, F0, Fs) :- lire(noyau, Id, F0), lire(Rs, Id, Fs).

genres_possibles(Fs, G) :- appuis_possibles(Fs, A), include([app(_, S, _)]>>(S == genre), A, G).

aucun_genre_cree(F0, Fs) :-
    genres_possibles(F0, G0), genres_possibles(Fs, G1),
    (   ord_subset(G1, G0) -> true ; ord_subtract(G1, G0, C), throw(error(genre_cree(C), _)) ).

% le graphe de la phrase de la spécification, la tête « Gravure » portant le statut œuvre du lecteur de base (F3 : « que la
% tête le tienne du lecteur de base ou de F1 ») et tout le reste figuré : eau-forte, aquarelle, vélin et leurs relations
graphe_gravure_oeuvre(Entree, G) :-
    cas(r15_gravure_vue, La, Texte, Wss), entree_de_figurer(La, Texte, Wss, Entree), Entree = e(_, _, _, Fs0),
    forcer_portees(represente, Fs0, Fs1),
    selectchk(portee(e_1_1, _), Fs1, Fs2), G = [portee(e_1_1, oeuvre)|Fs2].

:- begin_tests(figuration_retrait_non_regression, [setup(preparer_k(A)), cleanup(restaurer_k(A))]).

% § 4 : la phrase de la spécification, lue par le lecteur de base : aucun appui genre créé, réécritures permises, le port
% reste figuré
test(nr_s4_gravure_vue_d_un_port, [forall(member(R, [[f1], [f3], [f1, f2, f3, f4, f5]]))]) :-
    lecture_retrait(r15_gravure_vue, R, F0, Fs),
    aucun_genre_cree(F0, Fs), retrait_respecte(r15_gravure_vue-R, F0, Fs),
    attendu(Fs, F0, e_1_13, figure).
% la même phrase, tête de l'œuvre posée avant les règles : eau-forte, aquarelle, vélin passent à non_ancre, aucun n'est de
% portée oeuvre, le port reste figuré (exception de la représentation), aucun appui genre n'est créé
test(nr_s2_f3_tete_oeuvre_du_lecteur, [forall(member(R, [[f3], [f1, f2, f3, f4, f5]]))]) :-
    graphe_gravure_oeuvre(Entree, G), figurer_graphe(Entree, R, G, Fs),
    aucun_genre_cree(G, Fs),
    forall(member(E, [e_1_4, e_1_6, e_1_8]),
           ( qualifs(Fs, E, Q),
             ( Q == q(non_ancre, affirme, pos) -> true ; throw(error(attendu_non_ancre(E, obtenu(Q)), _)) ) )),
    qualifs(Fs, e_1_1, q(oeuvre, affirme, pos)), qualifs(Fs, e_1_13, q(represente, affirme, pos)),
    retrait_respecte(graphe_gravure-R, G, Fs).
% la tête reconnue par F1 : l'eau-forte passe à non_ancre ; les référents que le lecteur de base avait déjà placés ne
% changent que par les réécritures permises ; le port, objet de la représentation, reste figuré
test(nr_s2_f1_f3_gravure_montre, [forall(member(R, [[f1, f3], [f1, f2, f3, f4, f5]]))]) :-
    verifier(r15_gravure_montre, R, [e_1_2-oeuvre_affirme, e_1_5-oeuvre_affirme, e_1_12-figure]),
    lecture_retrait(r15_gravure_montre, R, F0, Fs),
    aucun_genre_cree(F0, Fs), retrait_respecte(r15_gravure_montre-R, F0, Fs),
    forall(member(E, [e_1_5, e_1_7, e_1_9]), ( qualifs(Fs, E, q(P, _, _)), ( P == oeuvre -> qualifs(F0, E, q(oeuvre, _, _)) ; true ) )).
% tous les compléments figurés avant : tous passent à non_ancre
test(nr_s2_f1_f3_aquatinte_sur_satin, [forall(member(R, [[f1, f3], [f1, f2, f3, f4, f5]]))]) :-
    verifier(r15_aquatinte_montre, R,
             [e_1_2-oeuvre_affirme, e_1_5-oeuvre_affirme, e_1_9-oeuvre_affirme, e_1_11-oeuvre_affirme, e_1_14-figure]),
    lecture_retrait(r15_aquatinte_montre, R, F0, Fs),
    aucun_genre_cree(F0, Fs), genres_possibles(Fs, []), retrait_respecte(r15_aquatinte_montre-R, F0, Fs).
% § 4 : la trace garde `oeuvre`
test(nr_s1_trace_oeuvre) :-
    cas(r15_aquatinte_montre, La, Texte, Wss),
    forall(member(E, [e_1_2, e_1_5, e_1_9, e_1_11]), trace_garde_oeuvre([f1, f3], La, Texte, Wss, E)).

% contre-exemple, § 4 : sans l'option (ou liste vide), rien ne change
test(nr_s4_sans_option, [forall(member(Id, [r15_gravure_vue, r15_gravure_montre, r15_aquatinte_montre]))]) :-
    lire(historique, Id, H), lire(noyau, Id, N), H == N,
    identique(Id, []).
test(nr_s4_sans_option_complements_figures) :-
    lire(noyau, r15_aquatinte_montre, F),
    forall(member(E, [e_1_2, e_1_5, e_1_9, e_1_11, e_1_14]), qualifs(F, E, q(represente, affirme, pos))).
test(nr_s4_sans_regle_sur_le_graphe) :-
    graphe_gravure_oeuvre(Entree, G), figurer_graphe(Entree, [], G, Fs), msort(G, S), msort(Fs, S).

:- end_tests(figuration_retrait_non_regression).
