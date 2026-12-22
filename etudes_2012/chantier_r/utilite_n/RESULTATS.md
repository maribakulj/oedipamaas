# Mesure d'utilité de N : résultats (22/12)

Protocole figé : `PROTOCOLE.md` (sha256 f0410c4e…). Règle d'appariement figée avant la mesure : `REGLE_APPARIEMENT.md`
(sha256 6066d681…). Défauts constatés après coup, non corrigés : `DEFAUTS.md`.

## Résultat

**Exploratoire et défavorable.** Population : 26 documents du banc R de développement, 6 positifs (73C13, 73B57, 73D6,
en français et en anglais) et 20 témoins ; moins de 30 positifs, donc aucun seuil applicable (§ 2). Les 240 notices
réelles n'ont pas d'étalon de développement et n'entrent pas dans la population. N : versions LSG, KJV et Nisard
(Wikisource) ; les versions Perseus d'Ovide étaient exclues au moment de la mesure.

- U1 (reconnaissance d'épisode) : 31 candidats, 26 ajouts par rapport au moteur (6 sur les positifs, 20 sur les
  témoins). **Aucun ajout ne porte sur un épisode de l'étalon du document.** Le bon épisode n'est candidat que pour 1
  positif sur 6 (crucifixion, français), que le moteur rendait déjà. Critère U1 (au moins 5 ajouts justes) : non atteint.
- U2 (écart au récit) : 1 mention, vraisemblablement un artefact ; 0 convention ou absence de composition.
- U3 (sous-notation) : non mesurable (30 cas « étalon muet », 1 sans choix).
- Coût : appariement 4 ms par document, lecture 7 ms, analyse UDPipe 2,0 s (modèle rechargé à chaque document) ;
  préparation de N environ 15 s ; mémoire 118 à 132 Mo. Rejeu identique.

## Jugement à l'aveugle : non lancé

Le protocole prévoyait deux annotateurs à l'aveugle sur les ajouts et les mentions. Il n'est pas lancé : aucun des 26
ajouts ne correspond à l'étalon, 12 ne reposent que sur des prépositions comptées comme événements (défaut 2), et le
critère U1 ne peut pas être atteint quel que soit le jugement (6 positifs). Les fichiers à juger restent dans `A_JUGER/`.

## Lecture

La mesure évalue surtout les défauts de la règle (prépositions, atomes composés, lemmes fautifs) et la petitesse de la
population. Elle ne montre aucune utilité de N pour la reconnaissance d'épisode sur le banc actuel. Conformément au
protocole (§ 4) : **pas d'extension de N.** Une mesure concluante demanderait une population plus grande d'épisodes
étalonnés (par exemple une annotation des épisodes des 240 notices, à l'aveugle) et une règle v2 évaluée sur une
population non vue : coût et opportunité à décider plus tard, sans urgence.
