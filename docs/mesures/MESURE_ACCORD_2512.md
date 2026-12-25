# Mesure des 510 assertions attestées par accord (lignees_0_2) : résultats, 25/12/2026

Protocole figé avant le tirage : `docs/mesures/PROTOCOLE_ACCORD_2512.md` (consigne
`CONSIGNE_ANNOTATION_ACCORD_2512.md`, script `outils/mesure/tirer_mesure_accord.py`, archivés dans
`/mnt/project-files/attestation_2512/` avant l'exécution, `MANIFESTE_AVANT_TIRAGE.txt`). **Jugements de modèle**, à
l'aveugle, quatre annotateurs en contextes séparés ; aucune validation humaine. Le jeu de qualification n'a pas été ouvert.

## 0. En bref

- **Le critère principal n'est pas atteint.** Sur 200 assertions tirées parmi les 510, 175 sont des équivalences sûres :
  25 ne le sont pas (seuil fixé : 4 ; niveau B : 9). Même en comptant les équivalences douteuses comme justes, 15 sur 200
  ne sont pas des équivalences. **Aucune assertion n'entre dans la production certifiée** sous la règle `accord_0_1`.
- **Aucun faux** : 0 X sur 200 (borne supérieure à 95 % : 1,5 %). Le critère des faux est atteint.
- **Les écarts sont des relations d'inclusion** : 9 spécialisations (le concept de WordNet est plus étroit que le mot),
  4 généralisations, 2 compatibilités, et 10 équivalences jugées douteuses.
- **Leur cause probable est le pas du pivot, pas la traduction** (lecture des cas, non classification ; voir la fin du § 3). Les 25 passent toutes par une détermination `mono(W)` :
  les deux sources indépendantes s'accordent sur le mot anglais W, puis W n'a dans WordNet qu'un sens, plus étroit ou plus
  large que ce que visent les deux sources (« drill bit » n'y est que le trépan pétrolier). Ce pas est commun aux deux
  témoins : l'accord ne l'atteste pas. C'est la prémisse de clôture de l'inventaire anglais, que la décision du 25/12 (Q-C)
  demande de justifier dans un périmètre explicite (§ 4).

## 1. Résultats

| Strate | n | E sûre | E douteuse | G | S | C | X | non-E (E douteuse comprise), borne sup. 95 % | X, borne sup. 95 % |
|---|---|---|---|---|---|---|---|---|---|
| **A, validées (accord, lignees_0_2)** | 200 | 175 | 10 | 4 | 9 | 2 | **0** | 25, soit 17,0 % | 1,5 % |
| B, témoins dépendants | 100 | 70 | 8 | 7 | 5 | 7 | 3 | 30, soit 38,4 % | 7,6 % |
| C, WOLF seul | 100 | 37 | 12 | 7 | 4 | 15 | 25 | 63, soit 71,1 % | 33,1 % |

Bornes de Clopper-Pearson unilatérales, sans correction de population finie (prudentes). Décompte des certitudes de A :
G 4 sûres ; S 3 sûres et 6 douteuses ; C 2 douteuses.

- **Contrôle de l'annotateur** : WOLF seul donne 25 % de faux, contre 32 % le 24/12 et 34,6 % le 28/11. L'annotateur
  n'est pas complaisant.
- **Par paire de témoins (A)** : aat-wiktionnaire 125 E sur 135 ; aat-iconclass 35 sur 38 ; aat-wolf 25 sur 27.
  **Par détermination** : 199 `mono`, 1 `convergence` (E).
- **Accord avec la mesure du 24/12** sur les 52 assertions de A jugées les deux fois : 46 O → E ; 3 O → G ou S ;
  2 ~ → S ; 1 ~ → E. Les deux mesures ne posaient pas la même question (« peut désigner » contre « équivalence ») : les
  écarts sont attendus, et ils vont dans le sens de la consigne plus stricte.

## 2. Les 25 assertions de A qui ne sont pas des équivalences sûres

| Cote | Mot | Concept (WordNet) | W | Paire | Raison de l'annotateur |
|---|---|---|---|---|---|
| G | chaire | *pulpit* | pulpit | aat-iconclass | la chaire est une tribune ; le concept, toute estrade |
| G | fournil | *bakehouse* | bakehouse | aat-wiktionnaire | lieu de fabrication du pain, pas la boutique |
| G | boucanier | *buccaneer* | buccaneer | aat-wiktionnaire | pirate des Antilles, espèce de pirate |
| G | anneau de dentition | *teething ring* | teething ring | aat-iconclass | le concept couvre aussi la tétine |
| S | mannequin | *lay figure* | lay figure | aat-wiktionnaire | le mot est plus large (couture, vitrine) |
| S | hangar | *hangar* (d'aviation) | hangar | aat-iconclass | hangar désigne tout abri |
| S | sachet | *sachet* (parfumé) | sachet | aat-wiktionnaire | sachet est tout petit sac |
| S (d) | foret | *drill bit* (trépan) | drill bit | aat-wolf | le concept est le trépan pétrolier |
| S (d) | mèche | *drill bit* (trépan) | drill bit | aat-wiktionnaire | idem |
| S (d) | étoupe | *oakum* | oakum | aat-wiktionnaire | étoupe de vieux cordages seulement |
| S (d) | voilier | *sailboat* (petit) | sailboat | aat-wolf | tout navire à voiles |
| S (d) | armoire | *armoire* (grande, ancienne) | armoire | aat-wiktionnaire | toute armoire en français |
| S (d) | sortie de secours | *fire escape* | emergency exit | aat-wiktionnaire | le concept est un escalier |
| C (d) | statut | *statute* | statute | aat-wiktionnaire | loi votée, sens rare en français |
| C (d) | arbre généalogique | *family tree* (la lignée) | family tree | aat-wiktionnaire | le mot désigne plutôt le schéma |
| E (d) | phaéton, fléchette, rosaire, bougeoir, insigne, corset, tuyau d'orgue, soufre, écossais, cistercien | | | | nuances de granularité ou de forme |

(d) : certitude douteuse.

**Lecture, la mienne, faite après désaveuglement** (non à l'aveugle, non une recotation) : pour « mannequin »,
« sachet », « hangar », « armoire » et « voilier », un des sens usuels du mot français est bien le sens étroit du concept.
La consigne demandait alors E ; la cote S peut être sévère. On garde les cotes telles quelles : les références ne se
modifient pas d'après les résultats, et la consigne dit de compter une hésitation comme une hésitation. Même en retirant
ces cinq cas, il resterait 20 non-E, toujours au-dessus des seuils.

## 3. Cause : un pas commun aux deux témoins

Chaque témoin dérivé fait deux pas : (1) une équivalence de traduction, mot français ↔ W, écrite par la source ; (2) la
détermination du concept de W dans WordNet. L'indépendance des lignées porte sur le pas (1). Le pas (2) est le même pour
les deux témoins quand ils donnent le même W, ce qui est le cas dans 21 des 25 écarts. Dans les 4 autres (paire aat-wolf :
« foret », « voilier », « tuyau d'orgue », « écossais »), un seul témoin passe par W, et WOLF a choisi le même synset ;
mais WOLF est construit sur l'inventaire de WordNet, et son choix ne témoigne pas de la clôture de cet inventaire. L'accord de deux sources indépendantes sur W
n'atteste donc rien du pas (2) : celui-ci repose seulement sur l'inventaire de WordNet, et sur la prémisse que cet
inventaire est clos pour W (§ 2.3 de `ATTESTATION_ACCORD.md`).

Ce que la mesure montre : sur le périmètre mesuré (noms français à deux témoins indépendants, détermination `mono`), la
clôture de l'inventaire anglais donne une inclusion environ une fois sur 15 (13 G ou S sur 200), et une non-équivalence
une fois sur 13 à une fois sur 8 (15 non-E strictes, 25 en comptant les équivalences douteuses). Elle
ne crée pas de faux (0 X), mais elle transforme des inclusions en équivalences apparentes.

**Écart au protocole (signalé après la revue du 25/12).** Le protocole prévoyait de classer la cause de chaque non-E de A
(inventaire du pivot, granularité, catégorie, traduction fautive d'une source, autre), de donner des bornes par cote et
de compter les certitudes de B et C. Cette classification n'est pas faite. Le constat que les 25 non-E passent par
`mono(W)` ne l'établit pas à lui seul, puisque 199 des 200 assertions de A y passent. La cause « pas du pivot » est donc
une **lecture** des 25 cas du § 2, qui n'est pas une classification selon le protocole. Elle est cohérente avec ces cas,
mais elle n'est pas démontrée. Le résultat du critère (25 non-E pour un seuil de 4) n'en dépend pas.

## 4. Conséquences pour la règle (décision du 25/12, Q-C et § 4)

- **La clôture d'un inventaire n'est plus une prémisse tacite.** `mono(W)` ne vaut équivalence que si la clôture de
  l'inventaire anglais pour W est justifiée dans un périmètre explicite. Cette mesure ne la justifie pas : elle la réfute
  sur le périmètre mesuré, avec 7,5 % de non-équivalences observées (12,5 % si les équivalences douteuses comptent).
- **L'attestation par accord atteste le pas (1), pas le pas (2).** La version suivante de la règle doit les séparer :
  l'équivalence de traduction (mot français ↔ W) est attestée par deux sources indépendantes ; le rattachement de W à un
  concept demande son propre témoignage, indépendant de WordNet.
- **Ce qui reste exploitable** : aucune assertion de A n'est fausse. Elles peuvent servir de liens lexicaux **proposés**
  et de relations d'inclusion candidates (le mot et le concept se recouvrent), pas de liens certifiés.
- **Le relevé « peut désigner » est distinct de la détermination du sens en contexte** (§ 4 du 25/12) : rien ici ne
  porte sur le sens dans un texte.

## 5. Fichiers

Lots, jugements, clé de désaveuglement, population et manifeste : `/home/user/donnees/k/mesure_2512/`, archive privée
`/mnt/project-files/attestation_2512/`. La clé ne doit être donnée à aucun annotateur de ces lots.
