# Protocole de la mesure des 510 assertions attestées par accord (lignees_0_2), 25/12/2026

Figé avant le tirage. Demande de la propriétaire du 25/12 (§ 4) : avant toute intégration à la production certifiée, une
nouvelle mesure représentative de la population retenue (510 assertions validées sous `lignees_0_2`), qui distingue les
équivalences lexicales des relations de généralisation, de spécialisation et de simple compatibilité, et qui documente les
cas douteux sans les compter comme corrects. Règle mesurée : `docs/ATTESTATION_ACCORD.md`.

Les jugements sont **des jugements de modèle**, faits à l'aveugle et étiquetés comme tels. Aucun n'est une validation
humaine. Le jeu de qualification n'est pas ouvert.

## 1. Population et tirage

- **Population** : les 510 assertions françaises nominales `validee_independamment` de
  `/home/user/donnees/k/accord_2412_v02/provenance_lexicale.pl` (K du 19/12, SHA-256 `a36ed2f6…7d50b5f`). Ce sont les
  assertions, pas les relations de K : une assertion portée par deux relations (WOLF et DBnary) compte une fois.
- **Strate A** : 200 assertions tirées uniformément sans remise parmi les 510 ; probabilité d'inclusion 200/510 pour
  chacune. Les 108 assertions déjà jugées le 24/12 ne sont pas exclues : la population est mesurée entière, par de
  nouveaux annotateurs, et les jugements du 24/12 ne sont pas réutilisés.
- **Liens témoins**, pour que l'annotateur ne puisse pas deviner le statut : strate B, 100 assertions parmi les 5 831
  `temoins_dependants` ; strate C, 100 parmi les assertions à un seul témoin WOLF. Ils ne servent qu'au contrôle de
  l'annotateur.
- **Graine** : 20261225, `random.Random` de Python 3 ; listes triées avant tirage ; 400 liens mélangés, identifiants
  `N001` à `N400`, 4 lots de 100.
- **Script** : `outils/mesure/tirer_mesure_accord.py`, archivé avec cette consigne dans
  `/mnt/project-files/attestation_2512/` **avant** son exécution (empreintes au `MANIFESTE_AVANT_TIRAGE.txt`).

## 2. Annotation

Consigne : `docs/mesures/CONSIGNE_ANNOTATION_ACCORD_2512.md`, donnée mot pour mot. Un annotateur modèle par lot, dans un
contexte séparé, sans la strate, les témoins, la règle, ni la clé. Il voit le mot français et le concept de WordNet 3.0
(lemmes anglais, définition, fichier lexicographique, hyperonyme direct et sa définition).

Cotes : **E** équivalence ; **G** le concept est plus général que le mot ; **S** le concept est plus spécifique que le mot ;
**C** simple compatibilité (sens voisin, chevauchement, métonymie, catégorie grammaticale discordante) ; **X** faux.
Chaque cote porte une certitude, **sure** ou **douteuse**, et une raison.

## 3. Critères, fixés avant la mesure

Ce que l'attestation affirme est une **équivalence lexicale** : « ce mot français peut désigner ce concept ».

- **Critère principal (équivalence, niveau A)** : au plus **4** liens non E sur 200 dans la strate A, toutes certitudes
  confondues, une cote E douteuse comptant comme non E. Borne inférieure de confiance unilatérale à 95 % (Clopper-Pearson)
  ≥ 95 % de la proportion d'équivalences.
- **Niveau B (opérationnel)** : au plus 9 non E sur 200. Ne garantit pas 95,5 % (consigne du 22/12).
- **Critère des faux** : au plus 4 X sur 200.
- Les cotes G, S et C ne comptent jamais comme correctes pour une équivalence. Elles sont publiées à part, par type.
- Les bornes ignorent la correction de population finie (200 sur 510) : elles sont prudentes.
- Si le critère principal n'est pas atteint, aucune assertion n'entre dans la production certifiée sous la règle
  `accord_0_1` ; on publie les causes. Les seuils ne changent pas d'après les résultats.

## 4. Analyse prévue

- Proportions par cote et par certitude, avec bornes, pour A, B et C.
- Pour A : par paire de témoins (aat-wolf, aat-wiktionnaire, aat-iconclass) et par mode de détermination (`mono`,
  `convergence`).
- Pour chaque non-E de A : la cause, classée après désaveuglement (inventaire du pivot incomplet, granularité, catégorie,
  traduction fautive d'une source, autre). La part des erreurs dues à l'inventaire du pivot sert à la justification de sa
  clôture dans le périmètre mesuré (Q-C, 25/12).
- Accord avec la mesure du 24/12 sur les assertions communes : publié, non utilisé pour décider.
