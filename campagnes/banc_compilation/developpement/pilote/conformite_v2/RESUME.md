# Conformité structurelle R-F1 : fiches du second pilote et fiches exemplaires

Outil : `banc_compilation/outils_controle/controle_conformite.py` (règle, limites et usage : `LISEZMOI.md` du même
dossier). Règle R-F1 : une construction dont la fonction choisie est `enumeration` ou `variante_alternative` doit
produire, dans Φ, une union d'au moins deux termes ou une disjonction qui lie les éléments de ses termes (guide v2.1,
§ 3.1, § 3.2, § 5.12 ; `CHANGEMENTS_V2_1.md`, § 6 F1). Cette mesure est distincte de l'accord entre annotateurs.

Entrées, lues sans modification (les sommes de `annotations_v2/SHA256SUMS.txt` sont vérifiées après l'exécution) :
`annotations_v2/C/fiches.json`, `annotations_v2/D/fiches.json`, `guide_v2_1/exemples/*.json`.
Sorties : un JSON par unité dans `C/`, `D/`, `exemples/`, et `_RESUME.json` dans chacun.

## Comptes par verdict (unités)

| jeu | unités | conforme | non_conforme | indetermine | sans_objet |
|---|---|---|---|---|---|
| C | 46 | 13 | 0 | 0 | 33 |
| D | 46 | 13 | 0 | 0 | 33 |
| exemples | 10 | 4 | 0 | 0 | 6 |

Constructions évaluées (une par couple construction et lecture dont la fonction choisie est visée) : C 14, D 14,
exemples 5 ; toutes conformes. Aucune exception du guide (§ 3.10, § 5.9) n'a joué.

Les unités `sans_objet` n'ont aucune construction `enumeration` ni `variante_alternative` dans le choix des lectures.

## Non conformes

Aucune, dans C, dans D et dans les exemples.

## Indéterminés

Aucun.

## Remarque à l'orchestrateur

`CHANGEMENTS_V2_1.md` (§ 6, F1) dit que C et D ont écrit 31D172 « ugly old woman, hag » en deux référents conjoints,
sans union ni disjonction. Les fiches lues (`annotations_v2/{C,D}/fiches.json`, état du dépôt de données à cette date)
écrivent toutes deux une `disjonctions` (branches : woman, ugly, old / hag), que le contrôle reconnaît. Le contrôle
reconnaît ce cas comme non conforme quand la disjonction est retirée (contre-épreuve `nc01`). Le constat de F1 ne se
retrouve donc pas dans ces fichiers : soit les fiches ont été corrigées depuis, soit le constat visait un état antérieur.
Le contrôle ne dit rien de la justesse du reste de Φ (rôles, types, marquage), ni du choix entre union et
disjonction : R-F1 accepte les deux écritures (§ 5.12). Les constructions conformes par une disjonction (et non par
une union) sont : C : 31D172, 43C7123, 45C14(LANCE), 48A7 (c1) ; D : 31D172, 43C7123, 48A7 (c1). Les autres le sont par
une union.
