# Renforcer la condition suffisante (F-28) : spécification

État : 15/12/2026. Décision de la propriétaire du 15/12 sur F-28 (`docs/BILAN_NOYAU_0_4.md`, § 4.F) : Q1 (a), Q2 (a),
Q4 (b) après Q1. Ce document dit ce que ces décisions exigent du code et des mesures. Il est la spécification des
tests de la PR qui l'introduit ; les tests ne se règlent pas sur le code.

## 1. Les décisions

- **Q1 (a).** Une ligne dont la suffisante exige plus que le libellé (Q_s ⊑ Φ pour toute lecture admissible Φ) peut
  être `compilee`, si cette implication est **établie, documentée et revue**. La note `renforcee(Regle)` reste
  explicite. **Pas de nouveau statut logique.** Les mesures distinguent toujours les compilations équivalentes des
  compilations suffisantes renforcées. Une compilation renforcée reste **au plus `etablissable`** jusqu'à une
  qualification indépendante.
- **Q2 (a) maintenant.** Une personne héritée d'un récit ou d'un gabarit, que la lecture ne relie à rien, ne rend pas
  la ligne `compilee` (D18). L'option (c) (libellé autonome, comme renforcement) ne s'étudie qu'après Q1, et seulement
  si le caractère autonome du libellé et la validité de l'implication sont démontrés. La présence héritée d'un
  personnage ne vaut jamais automatiquement participation.
- **Q4 (b) après Q1.** Les lignes `construction_modale(possible)` peuvent recevoir une suffisante qui exige le contenu
  modalisé, comme renforcement, sous les garanties de Q1. Fréquence, possibilité et caractère facultatif ne sont jamais
  fusionnés dans une catégorie unique.

## 2. Q1 : le contrat

**R1. La note.** `renforcee(Regle)` est une note au sens de `requetes_iconclass` : elle ne rend pas la compilation
`partielle`. `Regle` est un atome qui nomme une règle de renforcement **inscrite au registre** (R2). Aucune autre partie
du code n'émet cette note.

**R2. Le registre.** Un module Prolog, `oedipamaas/socle/renforcement.pl`, porte la liste fermée des règles :
`regle_de_renforcement(Regle, Preuve, Revue)`.
- `Preuve` : le chemin, relatif à la racine du dépôt, d'un document qui écrit la preuve de Q_s ⊑ Φ pour toute lecture
  admissible du libellé, sur le domaine de la règle, et la preuve que la nécessaire de la ligne n'exige rien de plus
  que Φ (INV-NEC, `FONDEMENTS_SEMANTIQUES.md` § 2.8) ;
- `Revue` : la référence non vide de la revue Opus ciblée de cette preuve (document ou section).

Le registre est vide à l'introduction : aucune règle de renforcement n'existe encore. Une règle s'y ajoute sous les
cinq conditions de F-4 (preuve écrite et revue, tests écrits avant, contrôles mécaniques, mesure sur la partition de
développement, statut au plus `etablissable`).

**Règles inscrites sous option.** Sans option, le registre reste vide. `coordination_de_classe` (26/12) : un « and/et/& » d'un
libellé de classe ou de genre exige ses termes ; preuve `docs/preuves/COORDINATION_DE_CLASSE.md`, revues
`docs/revues/COORDINATION_DE_CLASSE.md`. Sa mesure n'a tenu ni le critère 1 ni le critère 2 bis
(`docs/mesures/COORDINATION_DE_CLASSE_2612.md`) : elle n'est inscrite, pour un processus, que par l'option
`--coordination-classes`, désactivée par défaut (`oedipamaas/socle/coordination_classes.pl`). Plafond `etablissable` (R4).
La limite du § 5 bis sur la raison d'exploitabilité reste sans effet tant qu'aucune famille n'est justifiée (gel A8).

**R3. Pas de repli silencieux.** Une compilation qui porterait `renforcee(R)` avec `R` absent du registre est une
erreur du compilateur : elle lève une exception nommée, elle ne devient ni `compilee` ni `partielle` en silence. Un
contrôle mécanique vérifie que chaque `Preuve` du registre existe dans le dépôt et que chaque `Revue` est non vide.

**R4. Le plafond.** Au codage (`codage.pl`), une compilation `compilee` qui porte une note `renforcee(_)` donne au plus
`etablissable`, **même si sa famille est justifiée**. Le passage à `etabli` demandera un mécanisme de qualification
indépendante qui n'existe pas encore et une décision de la propriétaire. Les autres statuts (candidat, conditionnel,
rejet par le vérificateur…) suivent les règles actuelles, inchangées.

**R5. La défense au validateur.** Le validateur de la sortie (`protocole.pl`) refuse un code `etabli` dont les raisons
de compilation contiennent une note `renforcee(...)`. C'est une seconde barrière, indépendante de R4.

**R6. Ce qui ne change pas.** La liste des statuts de compilation (`compilee | partielle | non_prise_en_charge |
invalide`), le format de l'index (`requete_compilee/8`) et le format de sortie. La note se lit dans les raisons, déjà
publiées. INV-NEC n'est pas touché : un renforcement porte sur Q_s seule. Les corrections conservatrices C1 à C14
s'appliquent après un renforcement comme avant ; une ligne renforcée qu'elles attrapent n'est plus `compilee` : elle
devient `partielle` et garde sa note, ou `non_prise_en_charge` (C7, sans ses notes).

**R4 bis. Le plafond est dans la règle de statut.** Tout outil qui calcule un statut de code à partir d'une compilation
(mesures comprises : `outils/croise/croiser.pl`, `outils/bancs/mesurer_moteur.pl`) applique le même plafond, par le même
prédicat, avec les raisons de la compilation. Des raisons qui ne sont pas une liste sont une erreur.

**R3 bis.** Une preuve du registre est un chemin relatif sous la racine du dépôt : un chemin absolu ou un segment `..`
est refusé. Au traitement par lot (`compiler_tout.pl`), une note hors registre arrête le lot avec l'exception ; elle ne
devient pas une ligne `invalide`.

**R7. Les mesures.** Tout compte de `compilee` se donne en deux parts : `compilee` équivalentes (sans note
`renforcee`) et `compilee` renforcées, par langue et, pour les renforcées, par règle. Le premier outil concerné est
`outils/requetes/compiler_tout.pl` (comptes par statut sur la sortie d'erreur). Tant que le registre est vide, la part
renforcée vaut 0 et doit être affichée comme telle.

## 3. Q2 : le statu quo, écrit en invariant

Le code actuel l'implémente : après l'héritage des noms (`requetes_iconclass.pl`, `liens_apres_heritage/3`), un graphe
non connexe donne la raison `personne_heritee_non_liee`, qui rend la ligne `partielle`. L'invariant à tester :
**une personne héritée que la lecture ne relie à aucune entité ni à aucun événement de la requête ne laisse jamais la
ligne `compilee`.** Contre-exemple de référence de l'option (b) : 11H(KILIAN)682 en, « their corpses are buried ».

L'option (c) n'est pas ouverte. Elle exigera, avant tout code : la définition écrite d'un libellé autonome (tous ses
arguments écrits), une preuve d'implication au sens de R2, et une règle inscrite au registre.

## 4. Q4 : la suite, après Q1 et la fusion de F-5 (a)

Rien n'est implémenté ici. Le contrat, pour la règle à venir :
- son domaine : les lignes dont la seule raison bloquante est `construction_modale(possible)` (646 lignes au 15/12 :
  316 en, 330 fr, à recompter sur l'index reconstruit) ;
- Q_s exige le contenu modalisé, avec la note `renforcee(modale_possible)` ou un nom de règle équivalent inscrit au
  registre ; Q_n est calculée sans la région modalisée (compilation séparée de F-5 (a)) ;
- trois catégories restent distinctes dans les raisons, les notes et les mesures : la **fréquence** (« sometimes »,
  « often », « parfois »… : `limite_necessaire` de F-5 (a)), la **possibilité** (`construction_modale(possible)`) et le
  **facultatif** (l'option, les parenthèses facultatives). Aucune règle ne les regroupe ;
- les autres modalités (`construction_modale(M)` pour M ≠ `possible`) et `construction_negative(_)` restent
  `non_prise_en_charge`.

## 5. Ce qui reste bloqué

- Les lots de récupération qui renforcent (aspects « groupe », rencontres, fusions de variables) : ils demandent chacun
  une règle au registre, donc une preuve, et la mesure sur la partition de développement de la vague 0.
- Le passage d'une compilation renforcée au-delà d'`etablissable` : qualification indépendante (F-24), puis décision.

- La règle `coordination_de_classe` (D1, étape 0 : un « et » d'un libellé de classe ou de genre exige ses termes ; option
  désactivée par défaut) a sa preuve et ses limites dans `docs/preuves/COORDINATION_DE_CLASSE.md`. Limite de la juxtaposition (R4 de cette règle) :
  les libellés dont les termes ne sont séparés que par des virgules ou des points-virgules restent lus en union
  (1 800 lignes en anglais, 1 684 en français ; 116 et 91 `compilee`).

## 5 bis. Limites connues (revue du 15/12)

- La raison d'exploitabilité publiée pour un code `etablissable` dit « la famille de constructions n'est pas
  justifiée » (`sortie_noyau.pl`). Pour un code renforcé d'une famille justifiée, elle serait inexacte. Sans effet tant
  que le registre est vide et qu'aucune famille n'est justifiée (gel A8) ; à corriger avec la première règle inscrite,
  avec la référence figée `sortie_noyau_1_1.pl.ref` revue à part, jamais d'après la sortie.
- Le registre est `dynamic` pour que les tests injectent un registre d'essai. R4 et R5 ne dépendent pas du registre.
- R7 n'est appliquée qu'à `compiler_tout.pl`. Les autres outils de mesure qui comptent les `compilee` séparent les deux
  parts au plus tard avec la première règle inscrite.

## 5 ter. Correction des deux limites (décision de la propriétaire du 16/12)

La propriétaire a validé l'architecture le 16/12 et demandé de corriger les deux limites du § 5 bis **avant**
l'inscription de la première règle. Ce qui suit les remplace.

**L1. La raison d'exploitabilité d'un code `etablissable`.** Elle dit pourquoi le code est plafonné, d'après les deux
causes possibles, lues dans les mêmes données que le statut (la famille, par `codage:famille_justifiee/1` ; la note,
dans les raisons de compilation de la requête). Les quatre cas, et les seuls textes admis :

| famille justifiée | note `renforcee(R)` | raison |
|---|---|---|
| non | non | « etablissable : la famille de constructions n'est pas justifiée » (inchangé) |
| non | oui | « etablissable : la famille de constructions n'est pas justifiée ; suffisante renforcée (R) » |
| oui | oui | « etablissable : suffisante renforcée (R), plafond F-28 » |
| oui | non | ne se produit pas (le statut serait `etabli`) : si le cas survient, c'est une erreur levée, pas un texte |

Avec plusieurs notes `renforcee`, R est la liste de leurs règles, triées, sans doublon, séparées par « , ». Le champ `exploitable`
ne change dans aucun cas (il reste faux). Aucun autre champ de la sortie ne change. La référence figée 1.1
(`tests/plunit/references/sortie_noyau_1_1.pl.ref`) n'est pas régénérée : la 1.1 ne connaît pas de note `renforcee` ;
les tests qui la comparent à la sortie courante admettent l'écart, et lui seul, pour un code qui porte la note. Cette
exception est écrite d'après ce paragraphe, jamais d'après la sortie, et reçoit une revue à part. Elle exige le texte
**exact** : R est recalculé à partir des raisons de compilation de la requête, par la règle ci-dessus, et non lu dans
la sortie. Un test l'exerce sur un code qui porte la note.

**Note mal formée (précision du 16/12, après revue).** Une note est bien formée si et seulement si elle est
`renforcee(R)`, d'arité 1, où R est un atome dont le nom s'écrit `[a-z][a-z0-9_]*` (un nom de règle du registre ;
le registre refuse tout autre nom). Sa forme chaîne (raisons publiées en JSON) est exactement `renforcee(R)`, avec ce
nom écrit sans guillemets. Tout autre atome (`+`, `'r1'` écrit entre guillemets, `'a b'`…) donne une note mal formée,
en Prolog comme en Python. Toute autre raison dont le foncteur est `renforcee`, ou dont la forme
chaîne est exactement « renforcee » ou commence par « renforcee( », est **mal formée**, et lève une erreur sous ses deux formes, terme et chaîne. Un autre nom, comme
`non_renforcee`, `renforcee_seule` ou `renforceee`, n'est pas de la famille : ce n'est pas une note. Une note est mal formée
notamment dans les cas suivants :
- une arité différente de 1, comme `renforcee(a,b)` ou `renforcee` ;
- une règle qui n'est pas un atome, comme `renforcee(_)` ou `renforcee(f(x))` ;
- une chaîne qui ne se relit pas exactement, comme « renforcee() » ou « renforcee(r1)x) ».

Cela vaut partout où la note est lue : `renforcement:part_compilee/2`, la raison d'exploitabilité, le plafond du
statut (`codage`) et les outils en Python. Une note mal formée n'est jamais comptée comme `equivalente`, ni ignorée :
ce serait un repli silencieux. `exploitabilite/7`, l'ancienne interface sans les causes, lève une erreur pour un code
`etablissable` : elle ne peut pas dire la cause du plafond.

**L2. Les comptes (R7 étendu).** Tout outil du dépôt qui publie un compte de lignes ou de codes `compilee` le donne en
deux parts, équivalentes et renforcées (par règle pour les renforcées), avec le total, par le même prédicat
(`renforcement:part_compilee/2`, qui rend `equivalente` ou `renforcee(Regles)` pour des raisons de compilation données ;
des raisons qui ne sont pas une liste sont une erreur). Les outils en Python lisent la note dans les raisons publiées et
appliquent la même règle (une note `renforcee(...)` présente ⇒ part renforcée). Un outil d'archive qui ne sert plus
qu'à rejouer une mesure passée est listé avec la mention « archive, sans compte renforcé » plutôt que modifié, si le
modifier changerait la sortie rejouée ; la liste figure ci-dessous après l'inventaire.

Inventaire des outils (établi par `git grep -n compilee -- outils oedipamaas`, complété par une recherche des comptes par statut de
compilation ; à vérifier par la revue) :
- modifiés :
  - `oedipamaas/socle/renforcement.pl` : `part_compilee/2` ; `comptes_de_compilee/2` s'appuie sur lui ; l'affichage donne le total ;
  - `outils/requetes/compiler_tout.pl` : comptes par statut de l'index, sur la sortie d'erreur (R7, déjà branché) : il affiche désormais
    le total avec les deux parts, par langue, et les renforcées par règle ;
  - `outils/bancs/mesurer_moteur.py` : publie des comptes de `compilee` (`compilation`, `compilation_par_chemin_reel`,
    `dont_declarees_compilees`, `compilation_par_legitimite`) ; la clé nouvelle `compilee_en_deux_parts` les redonne en deux parts, avec le total
    et les renforcées par règle (la part nulle est écrite), par la même règle lue dans les raisons publiées ; les clés existantes ne changent pas ;
  - `oedipamaas/socle/sortie_noyau.pl` : la raison d'exploitabilité (L1), qui lit `part_compilee/2` ;
- archives laissées en l'état (« archive, sans compte renforcé ») : ce sont des outils de rejeu ou de résumé de mesures passées (C3, D30) ;
  les modifier changerait la sortie rejouée, et les comparaisons qu'ils lisent (`comparaison_*.json`) ne portent pas les raisons :
  - `outils/mesure/resumer_c3.py` : résumé avant/après de la mesure C3 (statuts de `compilees_*.json`) ;
  - `outils/mesure/transitions_c3.py` : transitions et compte des « compilées et trop faibles » de la mesure C3 ;
  - `outils/mesure/resume_reference.py` : tableau du comparateur de la mesure de référence D30 (lignes `compilee` de `comparaison_*.json`) ;
  - `outils/mesure/c3_corrections.sh`, `outils/mesure/reference_d30.sh` : l'enchaînement de ces rejeux, sans compte propre ;
- sans compte de `compilee` publié (rien à scinder ; non modifiés) :
  - `outils/croise/croiser.pl` : une ligne par texte, avec son statut de compilation, jamais un compte ; le plafond de R4 bis y est déjà appliqué ;
  - `outils/croise/tableaux.py` : compte les issues et les statuts de code (la qualification), non les `compilee` ;
  - `outils/requetes/comparer.pl` : une ligne par comparaison (le statut de la ligne), le seul compte est celui des comparaisons ;
  - `outils/bancs/adaptateur_scene.pl` : compile une scène ; la note y est déjà une note de compilation, il ne publie aucun compte ;
- compte de `compilee` publié, mais d'une autre compilation, où la note ne peut pas apparaître (non modifié) :
  - `outils/definitions/compiler_definitions.pl` : compte les définitions par statut (`compilation.pl`) ; cette compilation n'émet jamais la note
    `renforcee(_)` (R1 : elle ne vaut que pour les requêtes).

Les deux parts sont données par langue quand la langue est connue de l'outil. `outils/bancs/mesurer_moteur.py` publie la
clé `compilee_en_deux_parts` par langue. Le banc ne compile aujourd'hui qu'en `en` ; la clé le dit, sans inventer de
part pour une langue absente. Une sortie brute sans langue de requête (rejeu `--brut` d'anciennes mesures) écrit
`par_langue: null` avec la raison, au lieu d'échouer ; le total et les deux parts restent donnés.

## 6. Tests attendus (écrits d'après ce document)

- R1, R6 : `renforcee(x)` est une note ; une raison bloquante n'en est pas une.
- R2, R3 : le registre est vide ; une note `renforcee(R)` avec R hors registre lève une exception nommée ; le contrôle
  du registre échoue sur une preuve absente ou une revue vide (registre d'essai injecté dans le test).
- R4 : avec un index d'essai, une ligne `compilee` + `renforcee(r)` + famille justifiée donne `etablissable`, jamais
  `etabli` ; la même ligne sans la note donne `etabli` (témoin).
- R5 : le validateur refuse un document où un code `etabli` porte la note dans ses raisons ; il accepte le même code
  `etablissable`.
- R7 : sur un index d'essai, les comptes séparent équivalentes et renforcées, et la part renforcée nulle s'affiche.
- Q2 : un cas synthétique et, si la base est présente, 11H(KILIAN)682 en ne sont pas `compilee`.
