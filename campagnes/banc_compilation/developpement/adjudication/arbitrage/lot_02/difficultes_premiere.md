# Lot 02, lecture première (arbitre A2) : les difficultés

Premier temps seulement (GUIDE_ADJUDICATION § 3). 47 fiches dans `premiere/`, `annotateur` `A2-premiere`,
`version_guide` 2.1. Toutes passent le schéma 2.1 (Draft 2020-12), les contrôles croisés du § 10 du guide d'annotation
et R-F1. Le validateur et ses contre-épreuves sont dans le brouillon de l'arbitre (`arbitre_A2/valider.py`,
`arbitre_A2/contre_epreuves.py`), hors des données. Le journal `journal_regles_dev.md` a été lu figé (empreinte
vérifiée) et n'a pas été modifié.

Lectures permises seulement : les feuilles `phase1/`, les guides v2.1, le schéma, les exemples, l'erratum, le journal.

## 1. Les critères généraux que j'ai adoptés et que ni le guide ni le journal ne donnent

Ce sont des choix de lecture première, pas des règles : ils ne sont pas inscrits au journal.

- **C1. Un enfant qui relève de la notation sans montrer la scène du libellé fait du libellé une rubrique d'épisode.**
  J'applique l'argument du 8.2 (« l'argument le plus sûr vient des enfants ») aux libellés de scène dont un enfant
  est un épisode voisin. La lecture de scène est écartée (`forme_du_libelle`). La lecture retenue est un `theme` (L1).
  Ses sujets sont les figures du libellé que nomment tous les enfants ; le reste va dans l'aspect. Unités :
  7fe66b24 (94I32), 2c1c4d09 (71C3146), 6575b95b (73F25214), cd163eb0 (71E1134).
  Il y a une tension avec le 3.3 : pour une `designation_d_episode`, le 3.3 garde Φ littéral. C'est le point le plus
  exposé du lot. **Il peut demander une décision de l'orchestrateur.**
- **C2. « story of X », « histoire de X » sans parenthèses.** Je relève le D4 (of + figure après un nom qui n'est pas
  d'action), mais j'écris Φ par le `theme` du mot de rubrique du 4.9 (sujet X ; l'histoire et la relation de
  possession ne valent que dans l'aspect). Le guide n'exempte de D4 que le préfixe entre parenthèses et le générique.
  Unités : d532922d (71G), 3a18804c (71Q).
- **C3. Le « en » d'une locution d'état n'est pas un D5.** Exemple : « en couches », dont l'autre langue dit « in
  child-bed ». Il s'écrit par une propriété. Le 2.1 n'excepte que le « en » de résultat. Unité : 1518f37a (42A23).
- **C4. Je ne relève pas de D1 pour un « ; » ou une virgule qui séparent des propositions.** Le D1 ne joue qu'entre des
  termes de même nature (noms, verbes, adjectifs). Unité : 73ed61b9 (71C3183).
- **C5. J'étends R-15 au point-virgule entre deux désignations d'une même figure.** Le nom cité chez Ripa devient
  alors une clé de plus. Unité : 90315b94 (92E51).
- **C6. J'étends R-13 aux verbes d'intention** (« sets out to », fr « veut »). L'infinitif est un contenu non figuré
  et ses participants ne font pas de D2. Une sœur couvre l'action accomplie, ce qui est le motif même de R-13.
  Unité : afc1c248 (83(OVID, Metamorphoses III:253-272)).
- **C7. Pas de D4 pour le génitif saxon d'un nom d'action** (« Moses' marriage »). Le génitif y donne un rôle, comme
  « of » (3.7). Unité : cd163eb0.
- **C8. J'étends R-5 au nom d'action singulier dont le complément coordonne deux figures** (« devotion of St. Gervase
  & Protase ») : un événement par figure. Le générique singulier (« male saint ») d'une notation qui nomme deux
  personnes s'applique à chacune. Unité : 2ce8dd4d (11H(GERVASE & PROTASE)36).

## 2. Les unités en difficulté (une phrase chacune)

- **1518f37a, 42A23 fr.** Faut-il relever un D5 pour « en couches » (C3) ? Le marquage non distinctif de la femme en couches repose sur l'implication par le parent « accouchement ».
- **cfc5ee14, 42B122 fr.** Le guide ne dit pas comment écrire la glose de rubrique « (amour maternel) », qui reprend le parent : je l'ai écrite par l'événement amour et la propriété maternel, sans rôle (un `theme` L1 était possible).
- **97266c6d, 73C7423 fr.** Le « : » de « dit : » est lu comme celui du discours rapporté (pas de D9). « à propos d' » est écrit par une relation de la parole vers le partage.
- **7fe66b24, 94I32 en.** Trois enfants sans conflit ni prétendants écartent la scène (C1).
- **d532922d, 71G en ; 3a18804c, 71Q fr.** D4 et `theme` à la fois (C2). Pour 71Q, plusieurs enfants ne nomment pas Esther : si le sujet d'un `theme` doit être figuré, la règle du 4.9 est plus étroite que la notation.
- **2c1c4d09, 71C3146 fr.** L'enfant « Rachel reçoit Bilha » écarte la scène (C1) : sujet Rachel seule, Jacob en aspect. S'y ajoutent la réciprocité du mariage (élément `autre`, L5) et une tension avec le 3.3.
- **6575b95b, 73F25214 en ; cd163eb0, 71E1134 en.** Un enfant d'épisode voisin écarte la scène (C1). Pour 73F25214, le numéral sept est lu en cardinalité figurée.
- **abe589af, 71F21882 en.** Aucun verbe n'a deux figures, donc pas de D2. Le passif met la meule en agent (5.6). La relation « on the head » part de l'événement, et non de la figure comme le voudrait R-3.
- **c54a711f / 409fb7e2, 11H(BONIFACE) fr/en.** Les épithètes coordonnées sont écrites en conjonction, avec le titre entre guillemets en concept `oc:`. En anglais, l'étendue du D1 exclut « the martyr Boniface ».
- **17eb51b1, 11H(WILLIBRORD) fr ; 53e1d971, 11H(JOSEPH) en.** R-15 : pas de D1. « (d'Echternach) » est lu comme une origine et non comme une variante du nom.
- **2ce8dd4d, 11H(GERVASE & PROTASE)36 en.** Notation qui nomme deux personnes (E-3), traitée par R-2 et C8.
- **170f1d7f, 98B(AQUILIUS, M'.)1 en.** La clé `AQUILIUS, M'.` est refusée par `cle_nom` (E-3). R-2 ne vaut que pour « & ». J'ai donc retiré la virgule (`AQUILIUS M'.`).
- **6ac35733, 11H(SIMEON)4 fr.** Le `theme` du « ~ saint » a pour sujet l'événement et pour aspect le générique, qui est Siméon. D'après R-15, « le Vieillard » est un type et « le Juste » un surnom. Le D13 `tete_seule` est attesté par la sœur 5.
- **b2bc7c10, 11HH(CECILIA)0 fr.** Le libellé français ne dit pas que Cécile est dans le « groupe de saintes » : l'appartenance n'est pas écrite (5.8). La feuille n'a qu'un parent (E-6).
- **15840695, 71W64(Job 41) fr.** Une citation sert de sujet sans verbe de parole : je l'ai écrite comme un contenu concept, sujet d'un `theme`.
- **f7c30164, 92N1 fr.** La feuille porte « (histoire de » sans parenthèse fermante. L'anglais « (story of) » et les enfants montrent le gabarit. La feuille reste lisible : pas d'escalade.
- **f28e52a5, 11I62(JESUS SIRACH)5 fr.** « Ancien Testament » est écrit par un nom sur un référent `concept` : le guide hésite entre nom et type (F5).
- **b79fcc3a, 71F271 en.** C'est la seule ambiguïté intrinsèque : cardinalité figurée ou ensemble connu, pour les trois numéraux pris ensemble (70 = 40 + 30). Les lectures mixtes ne sont pas écrites.
- **dcb49e8b, 25F72(SQUID) en.** L'autre langue et les mots-clés français sont fautifs (E-4) et ne sont pas retenus comme source.

## 3. Escalades

Aucune feuille n'est incomplète ou illisible au point d'empêcher une fiche valide. Le critère C1 est porté à la
connaissance de l'orchestrateur comme un point de principe (8.2 contre 3.3), non comme un blocage.
