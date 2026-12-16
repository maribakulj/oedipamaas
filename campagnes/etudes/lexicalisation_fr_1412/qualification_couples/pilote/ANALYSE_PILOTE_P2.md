# Analyse du pilote P2 (P2a puis P2b, quatre annotateurs isolés)

Sources lues : `pilote/annot/A2/` et `B2/` (`reponses_p2a.json`, feuille P2a), `pilote/p2a_final.json` (gel de P2a), `pilote/p2b_filtre/` (feuilles P2b restreintes aux unités P2a = oui), `pilote/annot/A3/` et `B3/` (`reponses_p2b.json`). Les corrections de format et de consigne (§ 4) sont tirées des défauts signalés par les annotateurs et de la définition des jugements ; la clé du pilote n'a été ouverte qu'après leur rédaction, pour le § 6.

## 1. Accord

| passe | éléments | réponses identiques | κ de Cohen | « non » communs | motifs identiques |
|---|---:|---:|---:|---:|---:|
| P2a | 15 | 15 (100 %) | 1,00 | 3 | 3 sur 3 |
| P2b (12 unités, celles où P2a = oui) | 12 | 12 (100 %) | 1,00 | 5 | **3 sur 5** |

- P2a : 12 oui et 3 non pour chacun. P2b : 7 oui et 5 non pour chacun. Aucun `indecidable` dans les deux passes.
- κ = 1,00 avec des classes très déséquilibrées et 12 à 15 éléments : il n'a pas de pouvoir discriminant. Seul l'accord sur les motifs en dit plus. Mise en garde : quatre annotateurs du même modèle partagent peut-être les mêmes biais ; l'accord n'est pas la justesse.
- Formes : 15 et 12 réponses par annotateur, aucune manquante ; `motif` présent exactement pour les `non` ; justifications de 5 à 28 mots en P2a, de 13 à 30 mots en P2b (limite : 30).

## 2. Désaccords

Aucun sur les réponses. Deux sur les motifs de P2b, symétriques :

- **b6440c79** : A `autre_sens_du_mot_anglais`, B `sens_voisin` ; le synset est le coup donné avec un fouet, la cravache est l'instrument (relation instrument et coup).
- **dad4dca1** : A `sens_voisin`, B `autre_sens_du_mot_anglais` ; le synset est la vivacité d'esprit, « rapidité » traduit la vitesse (relation sens propre et étendu).

Chaque annotateur écrit lui-même, dans sa justification, que l'autre motif est possible. Origine : la consigne ne dit pas à partir de quand un sens proche est un `sens_voisin` plutôt qu'un autre sens du mot anglais ; c'est la même frontière que dans le jugement 1, qui y avait reçu un test de la relation et pas ici.

## 3. Lecture des justifications

- **Application de la partie commune v2** : tous les doutes (P2a : 9 justifications sur 30 contiennent « doute » ; P2b : 7 sur 24) portent sur une nuance (intensité de « repugnance », registre de « pignouf », précision plus étroite d'un mot, rareté de « vaticinator ») et sont tranchés en `oui` ou `non` avec la raison du doute ; aucun `indecidable`. La règle « hésitation et ignorance » a donc fonctionné comme voulu.
- **P2a** : les justifications citent un équivalent attesté (« goldfinch », « ice cap », « zip »/« zipper »), distinguent l'équivalent usuel et l'équivalent possible (« speed est plus courant » ; « riding crop est plus précis, mais whip est souvent donné »), et refusent (`non`, `sans_rapport`) deux traductions que l'indication jointe ne soutient pas. Un refus en `sens_voisin` (« génie » traduit par « angel », apparenté seulement dans « bon génie ») est identique chez A et B.
- **P2b** : les cinq `non` sont motivés par un autre sens **nommé** du mot anglais (code postal pour « zip », occasion favorable pour « day », course d'une came pour « throw », coup pour « whip », vivacité d'esprit pour « quickness ») ; les sept `oui` reprennent la glose en la rapportant à une traduction du mot français.
- **Défauts signalés par les quatre annotateurs** : l'exemple de format des feuilles P2a et P2b emploie le motif `autre_sens`, absent des listes de motifs de ces jugements. C'était une erreur de la feuille, que le vérificateur ne contrôlait pas (l'exemple du jugement 1 était valide, ceux de P2a et P2b ne l'étaient pas). Les annotateurs n'ont pas été induits en erreur : tous ont employé les motifs de la liste.
- **Doutes de portée et de registre** (36c025d1 : glose plus étroite, droit d'aînesse ; 9b90ada9 : nuance de grossièreté) : tous quatre répondent `oui` en notant le doute. La consigne ne dit pas si une précision entre parenthèses (« especially by primogeniture ») restreint le sens ; la réponse unanime est cohérente, mais elle repose sur l'intuition de chacun.

## 4. Corrections (consigne v3) et leur justification

| défaut | correction | pourquoi elle suit de la définition |
|---|---|---|
| exemple de format avec un motif absent de la liste (P2a, P2b) | l'exemple prend désormais le premier motif de la liste du jugement concerné (`sans_rapport` en P2a, `autre_sens_du_mot_anglais` en P2b ; `autre_sens` en P1, inchangé) ; les trois vérificateurs contrôlent que le motif de l'exemple appartient à la liste | un exemple de format ne doit pas contredire la liste de motifs |
| frontière `autre_sens_du_mot_anglais` / `sens_voisin` (dad4dca1, b6440c79) | **test de la relation** en P2b, symétrique de P1 : `sens_voisin` seulement si la justification nomme le sens du mot anglais qui traduit réellement le mot français et la relation qui le relie au synset visé (plus particulier, plus général, outil et coup, propre et étendu, contenant et contenu, partie et tout, cause et effet) ; sinon `autre_sens_du_mot_anglais`. Dans les deux cas `non` | le motif doit se vérifier dans la justification ; les deux cas du pilote auraient reçu `sens_voisin` (relations nommables : instrument et coup ; propre et étendu) |
| portée de la glose, registre (36c025d1, 9b90ada9) | les précisions introduites par « especially », « usually », « often », « typically », « such as », « e.g. » ou données en exemple ne restreignent pas le sens ; une restriction dans le corps de la définition le restreint ; test de la phrase neutre à deux mots (le mot français et le mot anglais, dans le sens décrit, peuvent-ils désigner la même chose dans la même phrase ?) | la question est une correspondance de sens, pas d'identité de définition ; le critère est celui de la substituabilité déjà retenu pour P1 |

Seul le texte des jugements 2a et 2b change (nouvelle section « Précisions du jugement 2b » ; le jugement 2a et la partie commune ne changent pas). Le texte du jugement 1 est **inchangé** de v2 à v3 : l'extrait P1 de la v3 est octet pour octet celui de `pilote2/annot/A|B/CONSIGNES_P1.md`, qui n'ont donc pas à être régénérés.

## 5. Limites

- 15 et 12 éléments : le pilote ne mesure pas de taux ; il dit que la consigne se lit de la même façon par quatre lecteurs du même modèle.
- Les précisions de P2b ne sont pas éprouvées. Le motif `sens_voisin` de P2b dépend de la justification : il faudra la relire après la campagne pour les statistiques par mécanisme (la règle d'attribution n'utilise de P2b que `autre_casse` et `autre_categorie`, donc ce flottement ne change pas la classe d'erreur attribuée).
- Aucune unité du pilote n'a testé `autre_categorie` ni `autre_casse` en P2b.

## 6. Répartition par strate et traits K (calculée après les corrections)

Sans valeur d'estimation (15 unités P2a, 12 P2b).

| unité P2b | strate du couple | nsyn du mot anglais | casse exacte | A / B |
|---|---|---:|---|---|
| ice cap | DW\|n1 | 1 | oui | oui / oui |
| patrimony | DW\|n2-3 | 2 | oui | oui / oui |
| vaticinator | DW\|n1 | 1 | oui | oui / oui |
| door | DW\|n4+ | 5 | oui | oui / oui |
| day | D\|n4+ | 10 | oui | non / non |
| repugnance | D\|n2-3 | 2 | oui | oui / oui |
| goldfinch | DW\|n2-3 | 2 | oui | oui / oui |
| zip | D\|casse_repliee | 4 | **non** | non / non |
| oaf | D\|n1 | 1 | oui | oui / oui |
| whip | D\|n4+ | 5 | oui | non / non |
| quickness | D\|n2-3 | 3 | oui | non / non |
| throw | DW\|n4+ | 5 | oui | non / non |

Les cinq `non` de P2b ont un mot anglais à au moins 3 synsets nominaux de WordNet (3, 4, 5, 5, 10) ; les sept `oui` ont 1 à 5 synsets (six d'entre eux 1 ou 2). Cela va dans le sens du mécanisme du pivot polysémique décrit dans l'étude, sans aucune valeur statistique ici. Les trois `non` de P2a sont deux traductions du même mot (« requête » -> « effort », « exertion », strate D\|n1) et « génie » -> « angel » (DW\|casse_repliee) : trois erreurs de **ressource** selon la règle d'attribution (traduction fausse), dans les strates D et DW : une traduction fausse relève de la ressource, quelle que soit la polysémie du pivot.
