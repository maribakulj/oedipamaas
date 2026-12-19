# Critère C* : « la tête d'un génitif est un nom d'action » (décision F-32, suite)

Rôle : researcher (researcher_lot3). Date : 2026-12-16. **Ce fichier est gelé** : son sha256 figure dans `SHA256SUMS.txt`, ainsi que celui de `cstar.pl` et de `cstar_base.pl`. Aucun des trois ne sera modifié après le gel. Les fiches aveugles, tirées après le gel, ont leurs propres sommes (`SHA256SUMS_fiches.txt`).

## 1. Définition

C* s'applique à la **tête lemmatisée** d'une relation génitive `relation(N, P, X)` de Q_s (P dans {de, of, 's}) d'une ligne `compilee` de l'index de requêtes, après les lots 1 et 2. Un génitif est marqué par C* si sa tête l'est ; une ligne l'est si l'une de ses relations génitives l'est. C* ne lit aucune notation Iconclass (pas de K) : il lit le lemme de la tête, la langue, des faits de lemmes (`cstar_base.pl`) et des listes fermées (`cstar.pl`).

Règle (Prolog, `cstar.pl`, module `cstar`, prédicat `cstar_tete/2`) :

    C*(Lang, L)  <=  non exclu(_, Lang, L)  et  ( ajoute(Lang, L, _)  ou  base(Lang, L) )

    base(Lang, L)  =  C1b ou C4ce  (fait base_lemme, drapeaux 1 et 2)
                   ou  (Lang = en et gérondif nominalisé)         (drapeau 3)
                   ou  (Lang = fr et suffixe nominal d'action)

- **C1b** : un des sens WordNet 3.0 du lemme est dans noun.act, noun.event ou noun.process (noun.communication n'en fait pas partie). En français, le sens est atteint par l'alignement OMW 1.4 `fra/wn-data-fra.tab` (WOLF).
- **C4ce** : un même sens est dans {noun.act, noun.event, noun.process, noun.communication} et porte un lien `event` du fichier morphosémantique de WordNet. Un lien `event` porté par un autre sens du lemme ne compte pas. C'est le traitement demandé de `noun.communication` : sans lien `event` sur le sens, elle ne marque pas.
- **Gérondif anglais** : lemme en -ing dont le radical est un verbe de WordNet.
- **Suffixe français** : lemme de plus de 5 lettres terminé par ation, ition, ution, sion, tion, ement, ment, age, ure, ance, ence, aison, ade ou « ée ».
- Une tête sans type (47 relations : tête non lemmatisée) n'est jamais marquée.
- Les listes d'exclusion l'emportent sur la base et sur les ajouts (aucun lemme n'est à la fois exclu et ajouté ; vérifié).
- Exclus de la base, par décision : DBnary (décision F-17 ; CC BY-SA 4.0 non retenue), NOMLEX et NomBank (licence non établie).

Les drapeaux de lemmes de `cstar_base.pl` (1 152 couples langue/lemme) viennent d'un calcul unique sur `../genitif_nom_action/relations_genitives_annotees.tsv` (script `scripts/gen_base.py`). Le calcul des marques est `scripts/cstar_marquer.pl`. La vérification indépendante en Python est `scripts/cstar_verif.py`.

## 2. Listes fermées d'exclusion

Une classe écarte des noms qu'un sens secondaire (acte, événement, lien verbal fortuit) ou un suffixe trompeur fait entrer dans la base, alors qu'ils ne désignent ni événement, ni acte, ni processus au sens du guide v2.1 § 5.6. Les listes complètes sont dans `cstar.pl` (`exclu_liste/3`) ; elles ont été composées à partir de la revue lexicale des lemmes distincts de la base, et non lemme par lemme à partir des jugements. Mais les jugements du premier tour étaient connus du rédacteur : voir § 5.

| Classe | Justification | Exemples |
|---|---|---|
| représentation | la relation est « représente » : jamais un rôle | symbol, image, model ; symbole, modèle |
| partie | partie d'un tout, du corps, côté | part, piece, head ; partie, bout, tête |
| groupe | collectif, série, paire | group, series, pair ; groupe, série |
| type_forme | taxon, manière, aspect | type, kind, form ; type, forme |
| texte_recit | le récit ou le livre est un objet ou un thème (§ 5.6), non l'événement | story, legend, book ; histoire, récit, livre |
| temps | point ou période du temps | time, period, age ; moment, période |
| concret | objet, animal, personne, lieu ; faux amis de suffixe | castle, house ; armure, ceinture, maison, personnage |
| discipline | domaine, non événement | art, music ; musique, politique |

Choix : la classe `noun.communication` sans lien `event` est écartée par la base elle-même (voir C1b et C4ce). La classe texte_recit ne vise que des textes dont un sens porte fortuitement un lien `event`.

## 3. Liste fermée de lemmes ajoutés

Noms d'action que la base manque, chacun justifié dans `cstar.pl` (`ajoute/3`).

- en : prophecy (WordNet 3.0 relie le lien `event` à un autre sens, noun.cognition), repentance, incensation, passion (la Passion), banquet, cult.
- fr : prophétie, supplice, préparatif, repentir, festin, conquête.

Ces douze lemmes sont tirés de la liste des lemmes non marqués de l'échantillon de premier tour dont le jugement était « action ». Ils sont donc en partie ajustés sur l'échantillon (voir § 5).

## 4. Comptes sur l'index (vérifiés par deux implémentations, 0 écart)

Sur 2 605 lignes génitives (fr 1 397, en 1 208) et 2 955 relations (fr 1 577, en 1 378) :

| Langue | Relations avant listes | Relations C* | Lignes avant listes | Lignes C* |
|---|---|---|---|---|
| fr | 975 | 798 | 914 | 753 |
| en | 750 | 618 | 701 | 584 |
| total | 1 725 | 1 416 | 1 615 | 1 337 |

Pour mémoire, le détecteur recommandé du premier tour (avec NOMLEX et DBnary) marquait 1 753 lignes (15,9 % des 11 048 lignes `compilee`) ; C* en marque 1 337 (12,1 %).

Relations retirées par classe (fr / en) : concret 58 / 36, discipline 3 / 3, groupe 9 / 6, partie 31 / 47, représentation 31 / 19, temps 22 / 9, texte_recit 42 / 41, type_forme 9 / 1.
Relations ajoutées (hors base) : fr prophétie 17, préparatif 4, repentir 4, supplice 1, festin 1, conquête 1 ; en prophecy 20, passion 3, repentance 3, banquet 2, cult 1, incensation 1.
Détail : `cstar_comptes.tsv`. Marques par relation : `cstar_marques.tsv`.

## 5. Limites

- **Niveau du lemme, pas du sens contextuel** : un lemme à deux sens (action et objet) est marqué même quand le libellé emploie le sens objet. Les listes d'exclusion en retirent les cas fréquents, pas tous.
- **Alignement français** : WOLF est de couverture partielle ; le suffixe français compense, au prix de faux amis (armure, ceinture, etc.) que la classe concret écarte en partie. La qualité du suffixe pour des lemmes absents des listes n'est pas mesurée.
- **Comptes bruts en échantillon** (`cstar_insample.tsv`, 526 jugements du premier tour, non pondérés, strates sur-représentant les lignes marquées) : en, C* marqué 87 relations (76 O, 7 D, 4 N), non marqué 172 (0 O, 7 D, 165 N) ; fr, marqué 86 (77 O, 6 D, 3 N), non marqué 181 (0 O, 10 D, 171 N). **Ces chiffres sont optimistes** : ces jugements étaient connus quand les listes (surtout § 3) ont été composées. Ils ne mesurent ni la précision ni le rappel de C*. La mesure valable est la validation sur les fiches aveugles, tirées après le gel et hors de ces 526 relations, jugées par un juge indépendant.
- Le repère de 2 471 lignes de la propriétaire n'est pas reproduit (voir MESURE.md du premier dossier).

## 6. Ressources et licences

- WordNet 3.0 (Princeton) : licence Princeton, permissive (copie et usage avec mention du droit d'auteur).
- WOLF via OMW 1.4 (`fra/wn-data-fra.tab`) : CeCILL-C.
- Fichier morphosémantique de WordNet (liens `event`) : pas de licence propre dans le paquet ; il accompagne WordNet de Princeton.
- Non utilisés : DBnary (CC BY-SA 4.0, décision F-17), NOMLEX et NomBank (licence non établie).
- Les faits dérivés `cstar_base.pl` ne reproduisent que des drapeaux booléens par lemme, pas de contenu de ces ressources.

## 7. Gel

Gelés : `CRITERE_CSTAR.md`, `cstar.pl`, `cstar_base.pl`. Le critère ne s'ajuste pas d'après le jugement des fiches aveugles ni d'après aucune sortie du moteur.
