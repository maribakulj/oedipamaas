/*  La ressource lexicale de la figuration (docs/FIGURATION_ET_MENTION.md 1.4, § 3) : des FAITS sur des sens, jamais sur des formes.

    Chaque classe est définie par des synsets racines de WordNet 3.0, déclarés un à un avec leur glose et leur raison. Les classes
    de noms (et `representer`) sont fermées par hyponymie (wordnet:hyp/2). Les classes qui retirent un appui par le verbe ou
    l'adjectif ne sont PAS fermées par troponymie : `non_visible` est faite des seuls synsets déclarés, sans les satellites des
    adjectifs (wordnet:sim/2) ; `communiquer` est le fichier `verb.communication` (wordnet:lexfile/2),
    sans racine.
    Provenance : [wordnet, declaration(figuration_1_0)]. Une racine ajoutée après la mesure (§ 5) demande une nouvelle mesure sur des
    textes neufs.

    Rien n'est précompilé : la classe est calculée à la demande à partir de wordnet:s/6, hyp/2, lexfile/2 (et mp/2 pour la
    méronymie de F5). Un prédicat de K absent lève son erreur : aucun repli.

    classe_figuration(?Classe, ?Synset)   Synset est dans la classe (les sept classes du § 3)
    racine_figuration(?Classe, ?Synset)   les racines déclarées
    representation_figuration(+Synset)    le sens est celui d'une représentation : support_ou_representation, hors des supports nus
    partie_du_corps(+Synset)              F5, fichier `noun.body`
    partie_figuration(+Partie, +Tout)     F5, méronymie de partie (wordnet:mp(Partie, Tout)), héritée par hyponymie des deux côtés
    evenement_figuration(+Synset)         F5 (1.4), nom d'action ou d'événement : fichier `noun.act` ou `noun.event`, ou lien
                                          dérivationnel (wordnet:der/4) vers un verbe

    La fermeture des hyperonymes est calculée une fois par synset et gardée pour la session ; elle est recalculée si wordnet:hyp/2
    change (génération du prédicat).  */
:- module(figuration_lexique, [ classe_figuration/2,
                                racine_figuration/2,
                                representation_figuration/1,
                                partie_du_corps/1,
                                partie_figuration/2,
                                evenement_figuration/1
                              ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(error)).

:- dynamic racine_figuration/2.          % les racines sont des faits de la ressource ; les tests en injectent de minuscules
:- discontiguous racine_figuration/2.
:- dynamic ancetres_memo/3.              % ancetres_memo(Synset, Generation, Ancetres) : la fermeture des hyperonymes, gardée

% --- Les classes ------------------------------------------------------------------------------------------------------------

classe(support_ou_representation).
classe(partie_de_l_oeuvre).
classe(texte).
classe(representer).
classe(communiquer).
classe(non_visible).
classe(contenant_ou_collection).
classe(praticien).                     % docs/DISCOURS_SUR_L_OEUVRE.md, D2
classe(oeuvre).                        % docs/DISCOURS_SUR_L_OEUVRE.md, D3-b et D4
classe(matiere_ou_outil).              % docs/DISCOURS_SUR_L_OEUVRE.md, D4
classe(portrait).                      % docs/ETIQUETTE_APPUI.md, S2
classe(autoportrait).                  % docs/ETIQUETTE_APPUI.md, S1

% --- support_ou_representation ----------------------------------------------------------------------------------------------
% « a creation that is a visual or tangible rendering of someone or something » : la représentation elle-même
racine_figuration(support_ou_representation, 104076846).   % representation
% « paper used for writing or printing » : la feuille, support de l'œuvre
racine_figuration(support_ou_representation, 106255777).   % sheet, piece of paper, sheet of paper
% « art that is a product of one of the fine arts (especially a painting or sculpture of artistic merit) » : l'œuvre d'art
racine_figuration(support_ou_representation, 104601690).   % work of art
% « the arts of drawing or painting or printmaking » : ajoutée par la vérification des racines (à confirmer). Dans WordNet 3.0, la
% peinture, l'estampe (gravure, bois) et la vue (« scene, view ») sont sous ce sens, ni sous « representation » ni sous « work of
% art » : sans lui, les exemples des §§ 2 et 4 (« a woodcut shows a ship », « a view of a harbour », « a painting hangs on the
% wall ») ne seraient couverts par aucune racine
racine_figuration(support_ou_representation, 103453809).   % graphic art
% « a three-dimensional work of plastic art » (1.4, § 3) : la sculpture (le bas-relief et le buste en sont des hyponymes) ; le sens
% 100937656 (l'activité de sculpter) n'en est pas
racine_figuration(support_ou_representation, 104157320).   % sculpture
% « a sculpture representing a human or animal » (1.4, § 3) : la statue (déjà sous la précédente ; déclarée comme le dit le § 3)
racine_figuration(support_ou_representation, 104306847).   % statue
% « a painted or carved screen placed above and behind an altar or communion table » (1.4, § 3) : le retable (WOLF : « retable »)
racine_figuration(support_ou_representation, 102699770).   % altarpiece, reredos
% « a wall hanging of heavy handwoven fabric with pictorial designs » : la tapisserie à images (pas l'étoffe d'ameublement)
racine_figuration(support_ou_representation, 104393404).   % tapestry, arras
% « sheet that forms a distinct (usually flat and rectangular) section or component of something » : le panneau. WordNet 3.0 n'a
% aucun synset du panneau PEINT ; c'est le seul sens de « panel » qui désigne une plaque (racine approchante, à revoir)
racine_figuration(support_ou_representation, 103882058).   % panel
% « a framework that supports and protects a picture or a mirror » : le cadre de tableau (le sens de « frame »)
racine_figuration(support_ou_representation, 103390983).   % frame, framing
% « a framework in which a picture is mounted » : le cadre de tableau (le sens de « picture frame », hors du précédent)
racine_figuration(support_ou_representation, 103931765).   % picture frame

% --- partie_de_l_oeuvre -----------------------------------------------------------------------------------------------------
% « the blank space that surrounds the text on a page » : la marge de la feuille
racine_figuration(partie_de_l_oeuvre, 106389398).          % margin
% « the boundary line or the area immediately inside the boundary » : la marge, le bord
racine_figuration(partie_de_l_oeuvre, 113903387).          % margin, border, perimeter
% « the boundary of a surface » : le bord d'une surface
racine_figuration(partie_de_l_oeuvre, 108565701).          % edge, border
% « the outside limit of an object or area or surface » : le bord extérieur (et la bordure, hyponyme)
racine_figuration(partie_de_l_oeuvre, 103264542).          % edge
% « the point where two lines meet or intersect » (les coins d'un rectangle) : le coin de l'image
racine_figuration(partie_de_l_oeuvre, 108544275).          % corner
% « a projecting part where two sides or edges meet » : le coin d'une feuille, d'un panneau
racine_figuration(partie_de_l_oeuvre, 109257011).          % corner
% « the part of a scene that is near the viewer » : le premier plan
racine_figuration(partie_de_l_oeuvre, 105934278).          % foreground
% « the part of a scene (or picture) that lies behind objects in the foreground » : le fond
racine_figuration(partie_de_l_oeuvre, 105933834).          % background, ground
% « right-hand page » : le recto
racine_figuration(partie_de_l_oeuvre, 106257484).          % recto
% « left-hand page » : le verso
racine_figuration(partie_de_l_oeuvre, 106257569).          % verso
% « the side of a coin or medal that does not bear the principal design » : le revers (second sens de « verso »)
racine_figuration(partie_de_l_oeuvre, 104085181).          % reverse, verso

% --- texte ------------------------------------------------------------------------------------------------------------------
% « communication by means of written symbols » : l'écrit (inscription, légende, titre de section, texte)
racine_figuration(texte, 106349220).                       % written communication
% « a written document preserving knowledge of facts or events » : la note, le document conservé
racine_figuration(texte, 106502378).                       % written record
% « a copy of a printed work offered for distribution » : le livre, le manuel
racine_figuration(texte, 106589574).                       % publication
% « the name of a work of art or literary composition etc. » : le titre d'une œuvre (hors de la communication écrite)
racine_figuration(texte, 106343520).                       % title
% « an identifying or descriptive marker that is attached to an object » : l'étiquette
racine_figuration(texte, 107272172).                       % label

% --- representer ------------------------------------------------------------------------------------------------------------
% Les sens de « represent », « depict », « portray », « show » qui ont pour objet ce qui est représenté dans une image.
% « show in, or as in, a picture » (« this scene depicts country life »)
racine_figuration(representer, 201686956).                 % picture, depict, render, show
% « make a portrait of »
racine_figuration(representer, 201688256).                 % portray, depict, limn
% « represent abstractly, for example in a painting, drawing, or sculpture »
racine_figuration(representer, 201688771).                 % portray, present
% « create an image or likeness of » (« the painter represented his wife as a young girl »)
racine_figuration(representer, 201686132).                 % represent, interpret

% --- non_visible : verbes ----------------------------------------------------------------------------------------------------
% « prevent from being seen or discovered »
racine_figuration(non_visible, 202144835).                 % hide, conceal
% « be or go into hiding; keep out of sight »
racine_figuration(non_visible, 202145814).                 % hide, hide out
% « make undecipherable or imperceptible by obscuring or concealing »
racine_figuration(non_visible, 200313987).                 % obscure, blot out, obliterate, veil, hide
% « hold back; keep from being perceived by others »
racine_figuration(non_visible, 202146790).                 % conceal, hold back, hold in
% « get lost, as without warning or explanation »
racine_figuration(non_visible, 200426958).                 % disappear, vanish, go away
% « become invisible or unnoticeable »
racine_figuration(non_visible, 202156546).                 % vanish, disappear, go away
% « cease to exist »
racine_figuration(non_visible, 200427397).                 % vanish, disappear
% « remove by or as if by rubbing or erasing »
racine_figuration(non_visible, 201548718).                 % erase, rub out, score out, efface, wipe off
% « remove completely from recognition or memory »
racine_figuration(non_visible, 200311338).                 % obliterate, efface
% « remove from memory or existence »
racine_figuration(non_visible, 200479391).                 % erase, wipe out
% « diminish, as by friction »
racine_figuration(non_visible, 201254324).                 % wear away, wear off
% « become ground down or deteriorate »
racine_figuration(non_visible, 200275253).                 % erode, gnaw, gnaw at, eat at, wear away
% le verbe « lose » n'est pas une racine (1.2) : « he loses a battle » montre la bataille ; seul l'adjectif « lost » compte
% « cut off » (couper de la vue) : WordNet 3.0 n'a aucun synset de ce sens ; aucune racine (escaladé).

% --- non_visible : adjectifs (les synsets déclarés, sans leurs satellites : 1.3) ---------------------------------------------
% « impossible or nearly impossible to see; imperceptible by the eye »
racine_figuration(non_visible, 302517265).                 % invisible, unseeable
% « not accessible to view » (satellite du précédent, déclaré pour lui-même)
racine_figuration(non_visible, 302517817).                 % concealed, hidden, out of sight
% « (of handwriting, print, etc.) not legible »
racine_figuration(non_visible, 301405214).                 % illegible
% « no longer in your possession or control; unable to be found or recovered » : l'objet perdu. Les autres sens de « lost » ne sont
% pas déclarés (pas gagné, condamné, désorienté, absorbé, non perçu)
racine_figuration(non_visible, 301449564).                 % lost

% --- contenant_ou_collection -------------------------------------------------------------------------------------------------
% « any object that can be used to hold things »
racine_figuration(contenant_ou_collection, 103094503).     % container
% « any number of entities (members) considered as a unit » : la collection, le groupe de membres
racine_figuration(contenant_ou_collection, 100031264).     % group, grouping
% « how much there is or how many there are of something that you can quantify » : la quantité et la mesure (un seul synset)
racine_figuration(contenant_ou_collection, 100033615).     % measure, quantity, amount
% « a grouping of a number of similar things » (déjà sous `group` ; déclaré comme le dit le § 3)
racine_figuration(contenant_ou_collection, 107959943).     % bunch, clump, cluster, clustering

% --- praticien, oeuvre, matiere_ou_outil (docs/DISCOURS_SUR_L_OEUVRE.md 1.1, § 2 ; lus par l'option de sûreté discours) ----------------
% le praticien d'une image ; les sens d'artiste, non ceux d'ouvrier (peintre en bâtiment, dessinateur industriel)
racine_figuration(praticien, 110391653).                   % painter : « an artist who paints »
racine_figuration(praticien, 110566072).                   % sculptor : « an artist who creates sculptures »
racine_figuration(praticien, 110426749).                   % photographer : « someone who takes photographs professionally »
racine_figuration(praticien, 110475687).                   % printmaker : « an artist who designs and makes prints »
racine_figuration(praticien, 110058027).                   % engraver : « a printmaker who prints from an engraved printing plate »
racine_figuration(praticien, 110029068).                   % draftsman : « an artist skilled at drawing »
racine_figuration(praticien, 109812068).                   % illustrator : « an artist who makes illustrations »
% le synset artist lui-même, sans ses hyponymes (qui comptent les musiciens) : « a person whose creative work shows sensitivity and imagination »
racine_seule(praticien, 109812338).                        % artist, creative person

% la classe oeuvre : support_ou_representation (inclut/2), et les racines art et printmaking
inclut(oeuvre, support_ou_representation).
racine_figuration(oeuvre, 102743547).                      % art, fine art : « the products of human creativity; works of art collectively »
racine_figuration(oeuvre, 100937476).                      % printmaking : « artistic design and manufacture of prints as woodcuts or silkscreens »

% la matière et l'outil d'une fiche technique
racine_figuration(matiere_ou_outil, 104608567).            % writing implement : « an implement that is used to write »
racine_figuration(matiere_ou_outil, 103823111).            % nib, pen nib : « the writing point of a pen »
racine_figuration(matiere_ou_outil, 114917635).            % ink : « a liquid used for printing or writing or drawing »
racine_figuration(matiere_ou_outil, 114989820).            % pigment : « dry coloring material ... to be mixed with a liquid to produce paint »
racine_figuration(matiere_ou_outil, 114984973).            % coloring material : « any material used for its color »
racine_figuration(matiere_ou_outil, 103875218).            % paint : « a substance used as a coating to protect or decorate a surface »
racine_figuration(matiere_ou_outil, 102730265).            % applicator : « a device for applying a substance »
racine_figuration(matiere_ou_outil, 103309808).            % fabric : « artifact made by weaving or felting or knitting ... fibers »
racine_figuration(matiere_ou_outil, 114974264).            % paper (la matière) : « a material made of cellulose pulp »
racine_figuration(matiere_ou_outil, 114586769).            % alloy, metal : « a mixture containing two or more metallic elements »
racine_figuration(matiere_ou_outil, 114625458).            % metallic element, metal : « any of several chemical elements ... shiny solids »
racine_figuration(matiere_ou_outil, 114991712).            % plant material : « material derived from plants »
racine_figuration(matiere_ou_outil, 114786479).            % building material : « material used for constructing buildings »
racine_figuration(matiere_ou_outil, 114796575).            % graphite, black lead, plumbago

% hors_fermeture(Classe, Synset) : ce synset et ses hyponymes ne sont pas de la classe, bien qu'une racine les atteigne. WordNet range la
% carte à jouer sous la matière papier, et sous elle le roi, la reine et le valet
hors_fermeture(matiere_ou_outil, 103963982).               % playing card : « one of a set of 52 pieces of stiff paper »

% la danse est un art et un sujet : « Danse paysanne »
hors_fermeture(oeuvre, 107020538).                         % dance : « an artistic form of nonverbal communication »

% --- portrait, autoportrait (docs/ETIQUETTE_APPUI.md 1.0, § 2 ; lus par l'option de sûreté etiquettes) ----------------------
% le portrait comme image d'une personne (non le portrait en mots, 107202391)
racine_figuration(portrait, 103987079).                    % portrait, portrayal : « any likeness of a person, in any medium »
racine_figuration(autoportrait, 104169935).                % self-portrait : « a portrait of yourself created by yourself »

% --- Les supports nus -----------------------------------------------------------------------------------------------------------
% Des racines de support_ou_representation qui ne sont pas des représentations : une feuille ou un cadre ne « disent » pas un sujet
% (« le cadre du tableau »). L'exception de la représentation (F3) et l'attestation de F5 valent pour les autres racines de la classe.
support_nu(106255777).                                     % sheet, piece of paper
support_nu(103390983).                                     % frame, framing
support_nu(103931765).                                     % picture frame

% --- La fermeture ------------------------------------------------------------------------------------------------------------

classe_figuration(Classe, Synset) :-
    (   nonvar(Classe), \+ classe(Classe) -> domain_error(classe_figuration, Classe) ; true ),
    classe(Classe),
    (   nonvar(Synset) -> once(membre(Classe, Synset)) ; membres(Classe, Ss), member(Synset, Ss) ).

membres(communiquer, Ss) :- !,
    findall(S, wordnet:lexfile(S, 'verb.communication'), L), sort(L, Ss).
membres(Classe, Ss) :-
    findall(R, racine_figuration(Classe, R), Rs),
    ( sans_fermeture(Classe) -> Ds = Rs ; descendants(Rs, Ds) ),
    findall(S, racine_seule(Classe, S), Seules),
    findall(S, ( inclut(Classe, C2), membres(C2, L), member(S, L) ), Incluses),
    append([Ds, Seules, Incluses], Tous), sort(Tous, Ss0),
    findall(H, hors_fermeture(Classe, H), Hs),
    ( Hs == [] -> Ss = Ss0 ; descendants(Hs, Exclus), subtract(Ss0, Exclus, Ss) ).

membre(communiquer, S) :- !,
    wordnet:lexfile(S, 'verb.communication').
membre(Classe, S) :-
    ( sans_fermeture(Classe) -> As = [S] ; ancetres(S, As) ),
    (   member(A, As), racine_figuration(Classe, A)
    ;   racine_seule(Classe, S)
    ;   inclut(Classe, C2), membre(C2, S)
    ),
    \+ ( hors_fermeture(Classe, H), ancetres(S, As1), memberchk(H, As1) ).

sans_fermeture(non_visible).                               % § 3 : synsets déclarés seulement

representation_figuration(Synset) :-
    must_be(integer, Synset),
    ancetres(Synset, As),
    once(( member(A, As), racine_figuration(support_ou_representation, A), \+ support_nu(A) )).

partie_du_corps(Synset) :-
    must_be(integer, Synset),
    once(wordnet:lexfile(Synset, 'noun.body')).

evenement_figuration(Synset) :-
    must_be(integer, Synset),
    (   wordnet:lexfile(Synset, F), memberchk(F, ['noun.act', 'noun.event']) -> true
    ;   wordnet:der(Synset, _, V, _), V // 100000000 =:= 2 -> true
    ).

partie_figuration(Partie, Tout) :-
    must_be(integer, Partie), must_be(integer, Tout),
    ancetres(Partie, Ps), ancetres(Tout, Ts),
    once(( member(P, Ps), wordnet:mp(P, T), memberchk(T, Ts) )).

% ancetres(+S, -As) : S et tous ses hyperonymes ; descendants(+Racines, -Ds) : les racines et tous leurs hyponymes. Les synsets déjà
% vus sont écartés : la hiérarchie des verbes de WordNet 3.0 a un cycle.
ancetres(S, As) :-
    (   predicate_property(wordnet:hyp(_, _), last_modified_generation(G)) -> true
    ;   existence_error(predicate, wordnet:hyp/2)
    ),
    (   ancetres_memo(S, G, As0) -> As = As0
    ;   fermeture(monter, [S], [S], As),
        retractall(ancetres_memo(S, _, _)), assertz(ancetres_memo(S, G, As))
    ).
descendants(Rs, Ds) :- fermeture(descendre, Rs, Rs, Ds).

monter(S, P) :- wordnet:hyp(S, P).
descendre(S, E) :- wordnet:hyp(E, S).

fermeture(_, [], Vus, Vus).
fermeture(Pas, [S|Front], Vus0, Vus) :-
    findall(N, ( call(Pas, S, N), \+ memberchk(N, Vus0) ), Ns0),
    sort(Ns0, Ns),
    append(Vus0, Ns, Vus1),
    append(Front, Ns, Front1),
    fermeture(Pas, Front1, Vus1, Vus).
