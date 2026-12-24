% Les lignées des témoins d'une attestation par accord (oedipamaas/k/accord.pl ; docs/ATTESTATION_ACCORD.md, § 2).
% Remplace lignees_0_1.pl (gardé pour rejouer la mesure du 24/12) : Iconclass et les restrictions de VerbNet déclarent leurs dépendances possibles.
% lignee(Temoin, Sources, Justification) : les sources dont les assertions du témoin peuvent dériver, directement ou indirectement.
% Deux témoins sont indépendants quand leurs sources sont disjointes. Une source déclarée par précaution (dépendance possible mais
% non établie) compte comme une source : aucune présomption d'indépendance. La lecture de l'inventaire du pivot (WordNet 3.0) est
% commune à toutes les dérivations et n'est pas une source de témoignage (document, § 2.3).
% Lu par lire_k.pl, schéma `lignees` (aucun opérateur, termes clos).

version_lignees('lignees_0_2').

% WOLF (OMW 1.4) : construit par alignement de corpus parallèles désambiguïsé par d'autres wordnets, lexiques bilingues tirés de
% Wikipédia et de thésaurus, puis étendu par des paires de traduction et le graphe des traductions du Wiktionnaire (docs/ETUDE_RESSOURCES_LEXICALES.md,
% § 4.1, vérifié). La provenance n'est pas donnée couple par couple : la lignée est celle de toute la ressource.
lignee(wolf, [wolf, corpus_paralleles, wordnets_balkanet, wikipedia, thesaurus_eurovoc, lexiques_bilingues, wiktionnaire, lefff],
       'WOLF : méthodes et sources de Sagot et Fiser (2008, 2012) ; provenance par couple inconnue, toute la lignée compte').

% Le Wiktionnaire français, lu par DBnary : traductions écrites par les contributeurs, rattachées à un sens de l'entrée.
lignee(wiktionnaire, [wiktionnaire],
       'DBnary : extraction du Wiktionnaire français (traductions fr vers en et leur sens source) ; aucune autre source').

% L'AAT du Getty : termes français écrits par des équipes de traduction (KIK-IRPA, FRANTIQ / PACTOLS), sur preuves, sous contrôle du Getty.
lignee(aat, [getty_aat],
       'AAT : traductions françaises contribuées par des institutions, sources exigées par terme (guide des contributeurs du Getty)').

% Iconclass : libellés français et anglais d'une même notation, rédigés par l'équipe d'Iconclass (couche Iconclass : outils/k/temoins_iconclass.pl).
% Le traducteur français n'est pas documenté : une dépendance à WOLF ou au Wiktionnaire n'est pas établie, mais elle n'est pas exclue.
% Par la règle (une dépendance possible compte), ces deux sources sont déclarées par précaution.
lignee(iconclass, [iconclass, wolf, wiktionnaire],
       'Iconclass : textes fr et en d une meme notation ; traducteur francais non documente : WOLF et Wiktionnaire declares par precaution (dependance possible, non etablie)').

% --- les cadres verbaux (docs/CADRES_VERBAUX.md ; outils/k/importer_cadres_verbaux.pl) -------------------------------------------
% Les cadres de WordNet 3.0 : 35 phrases-types attribuées à la main aux sens par les lexicographes de Princeton.
lignee(cadres_wordnet, [wordnet30],
       'WordNet 3.0 : cadres verbaux (frames) des sens, rédigés à Princeton ; antérieurs à VerbNet, qui ne les a pas repris').
% VerbNet 3.3 : classes de Levin (1993) étendues ; rôles thématiques, restrictions de sélection et cadres syntaxiques rédigés par l'équipe
% de VerbNet. Sa correspondance vers les sens de WordNet dépend de WordNet (elle y pointe) : elle a sa propre lignée.
lignee(verbnet, [verbnet, levin],
       'VerbNet 3.3 : classes, rôles thématiques et cadres syntaxiques rédigés (Kipper et al. 2008), sans les cadres de WordNet').
% Les restrictions de sélection (animate, concrete, organization...) forment une hiérarchie dont l'origine n'est pas documentée par
% VerbNet (page de référence 3.3 lue le 24/12) ; une influence de WordNet, directe ou par l'ontologie de tête d'EuroWordNet, est
% possible et non exclue : WordNet 3.0 est déclaré par précaution.
lignee(restrictions_verbnet, [verbnet, levin, wordnet30],
       'VerbNet 3.3 : restrictions de selection des roles ; origine de la hierarchie non documentee, WordNet declare par precaution').
lignee(correspondance_verbnet_wordnet, [verbnet, levin, wordnet30],
       'VerbNet 3.3 : clés de sens WordNet des membres, choisies par l équipe de VerbNet dans l inventaire de WordNet').
