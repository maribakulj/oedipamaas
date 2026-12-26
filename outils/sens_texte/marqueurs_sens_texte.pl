/*  La ressource des marqueurs de la règle « le texte dit ce qu'est X » (outils/sens_texte/sens_par_texte.pl).

    Des DONNÉES : une liste fermée et générale, en français et en anglais, pour les cas d'abstention 1 (négation),
    2 (modalité, opinion, rapport) et 3 (comparaison ou métaphore marquée). Elle vient de la spécification (26/12, § 3),
    des listes déjà déclarées du lecteur (modal_adv, modal_verbe) et de la grammaire des deux langues ; elle n'est tirée
    d'aucun banc ni d'aucune notation. Une expression se compare aux lemmes et aux formes, en minuscules, d'un jeton
    et de ses dépendants `fixed` (« sans doute », « de après » pour « d'après »).

    Non couverts, hors de la liste (spécification muette) : les adjectifs privatifs ou de rapport (« faux », « prétendu »,
    « so-called », « alleged »), les questions. Ils ne provoquent pas d'abstention.

    marqueur(?Langue, ?Cas, ?Sorte, ?Expression)
      Cas : negation | modalite_rapport | comparaison
      Sorte : adverbe (dépendant advmod), determinant (det), preposition (case, mark), coordination (cc),
              auxiliaire (aux, aux:pass), verbe (le gouverneur, par ccomp, xcomp, csubj, obj ou parataxis),
              adjectif (amod), mode (le trait Mood d'un auxiliaire ou d'une copule)
    locution_de_comparaison(?Langue, ?Preposition, ?Nom) : « en forme de Y », « in the shape of Y ».  */
:- module(marqueurs_sens_texte, [ marqueur/4, locution_de_comparaison/3, version_marqueurs/1 ]).
:- encoding(utf8).

version_marqueurs(1).

marqueur(L, Cas, Sorte, E) :- liste(L, Cas, Sorte, Es), member(E, Es).

% --- 1. négation ------------------------------------------------------------------------------------------------------
% « ne » seul nie ; « ne … que » (restriction) est traité par le module ; « plus » seulement avec « ne » (module)
liste(fr, negation, adverbe, [ne, 'n\'', 'n’', pas, point, jamais, nullement, aucunement, non, 'guère']).
liste(fr, negation, determinant, [aucun, aucune, nul, nulle]).
liste(fr, negation, preposition, [sans]).
liste(fr, negation, coordination, [ni]).
liste(en, negation, adverbe, [not, 'n\'t', 'n’t', never]).
liste(en, negation, determinant, [no, neither]).
liste(en, negation, preposition, [without]).
liste(en, negation, coordination, [nor, neither]).

% --- 2. modalité, opinion, rapport -------------------------------------------------------------------------------------
liste(fr, modalite_rapport, adverbe, ['peut-être', 'sans doute', probablement, vraisemblablement, apparemment,
                                      possiblement, 'prétendument', 'supposément', traditionnellement, autrefois,
                                      jadis, anciennement, 'soi-disant', 'sûrement', certainement]).
liste(en, modalite_rapport, adverbe, [perhaps, possibly, maybe, probably, likely, apparently, seemingly, presumably,
                                      supposedly, allegedly, reportedly, traditionally, formerly, certainly, surely]).
liste(fr, modalite_rapport, preposition, [selon, 'de après', 'd\' après', 'd’ après']).
liste(en, modalite_rapport, preposition, [according]).
liste(fr, modalite_rapport, auxiliaire, [pouvoir, devoir]).
liste(en, modalite_rapport, auxiliaire, [may, might, could, can, must, would, should]).
liste(fr, modalite_rapport, verbe, [sembler, 'paraître', pouvoir, devoir, dire, appeler, nommer, surnommer, croire,
                                    penser, 'considérer', juger, 'prétendre', raconter, rapporter, supposer, estimer,
                                    affirmer, soutenir, imaginer, 'présumer', censer, demander, douter, ignorer]).
liste(en, modalite_rapport, verbe, [seem, appear, say, call, name, think, believe, consider, claim, allege, report,
                                    suppose, deem, regard, presume, assume, tell, imagine, repute, doubt, wonder]).
liste(fr, modalite_rapport, mode, ['Cnd']).

% --- 3. comparaison ou métaphore marquée --------------------------------------------------------------------------------
liste(fr, comparaison, preposition, [comme, en]).
liste(fr, comparaison, adverbe, [comme]).
liste(fr, comparaison, adjectif, [tel, telle, tels, telles]).
liste(en, comparaison, preposition, [like, as]).
liste(en, comparaison, adverbe, [like, as]).

locution_de_comparaison(fr, en, forme).
locution_de_comparaison(fr, en, guise).
locution_de_comparaison(fr, 'à', 'manière').
locution_de_comparaison(fr, 'à', 'façon').
locution_de_comparaison(fr, 'à', image).
locution_de_comparaison(en, in, form).
locution_de_comparaison(en, in, shape).
locution_de_comparaison(en, in, guise).
