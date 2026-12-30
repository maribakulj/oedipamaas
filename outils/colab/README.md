# Relais d'exécution sur GPU Colab

Ce dossier permet de lancer un calcul sur un GPU Colab depuis le dépôt public, de recueillir ses sorties dans Google Drive
et de les vérifier ici. La propriétaire exécute le carnet dans son navigateur, et seuls des fichiers reviennent.

Le relais n'emploie aucun tunnel, ni SSH, ni autre accès distant au runtime, par choix : robustesse et conditions d'usage.
Selon la FAQ de Colab (<https://research.google.com/colaboratory/faq.html>, lue le 30/12/2026), SSH et le bureau à
distance sont interdits sur les runtimes gratuits sans unités de calcul, et les proxys distants le sont partout.

## 1. Le flux, pas à pas

1. Ouvrir le carnet dans Colab depuis GitHub par le SHA complet du commit voulu, en remplaçant `<sha40>` :
   `https://colab.research.google.com/github/maribakulj/oedipamaas/blob/<sha40>/outils/colab/relais_gpu.ipynb`,
   puis mettre `COMMIT=<sha40>` et, dans `BRANCHE`, la branche qui contient ce commit. Le carnet ouvert et le code exécuté
   sont alors ceux du même commit. L'adresse par nom de branche existe aussi, mais sa résolution n'a pas été vérifiée pour
   un nom de branche qui contient « / ».
2. Dans « Exécution », puis « Modifier le type d'exécution », choisir un GPU.
3. Régler les paramètres de la première cellule. `BRANCHE` désigne la branche clonée : elle vaut `main` par défaut, quelle
   que soit la branche dont vient le carnet, et il faut donc la changer pour essayer une branche non fusionnée. `COMMIT`,
   s'il est donné, est un SHA complet de 40 caractères ; vide, c'est la tête de la branche. `DOSSIER_DRIVE`, `EPOQUES` et
   `GRAINE` fixent le dossier de sortie et l'essai. `DOSSIER_DRIVE` est un chemin relatif à « Mon Drive », non vide, sans
   composant vide, `.` ni `..`, et non absolu ; sinon le carnet s'arrête à la première cellule. `GRAINE` est entre 0 et
   2**32 − 1.
4. « Exécution », puis « Tout exécuter », et autoriser le montage de Google Drive. Sans GPU, le carnet le dit et l'essai
   se fait sur CPU : le champ `peripherique` du manifeste vaut alors `cpu`, et un tel essai ne prouve rien sur le GPU.
5. Les sorties sont dans `Mon Drive/<DOSSIER_DRIVE>/<horodatage UTC>_<commit court>/`, un dossier par exécution. Le
   carnet refuse de lancer l'essai si ce chemin, liens résolus, n'est pas sous `/content/drive/MyDrive`.
6. L'orchestrateur rapatrie les trois fichiers, par le connecteur Drive, dans un dossier vide hors du dépôt, sous
   `/home/user/donnees/`, puis les vérifie :

       python3 outils/colab/verifier_sortie.py /home/user/donnees/<dossier>

   Un code de sortie non nul et les lignes `ÉCART` signalent un fichier absent, en trop, altéré ou mal formé. La
   dernière ligne est la synthèse. L'orchestrateur compare en outre le commit et le `peripherique` qu'elle affiche à ceux
   qui étaient attendus : le script ne les connaît pas.
7. L'orchestrateur archive le dossier selon `docs/CONSERVATION_DONNEES.md` : archive et sommes dans
   `/mnt/project-files/`, et aussi sur la branche `donnees/banc-graphes` pour un contenu public (§ 3), restauration
   testée, inscription au registre, dans le même tour.

## 2. Format d'une sortie

`essai_gpu.py` écrit trois fichiers dans un dossier qui doit être absent ou vide. Il refuse, avant de créer quoi que ce
soit, un `--sortie` qui est un fichier, une graine hors de [0, 2**32 − 1] et un `--commit` qui n'est pas un SHA complet.

- `modele.pt` : le `state_dict` du réseau, ramené sur CPU.
- `mesures.json` : `format`, `perte_par_epoque`, `exactitude_evaluation` (sur la partie tenue à l'écart),
  `duree_totale_s` (entraînement et évaluation), `duree_par_epoque_s`, `debit_exemples_par_s` (exemples d'entraînement
  traités, divisés par la somme des durées des époques).
- `manifeste.json`, écrit en dernier : `format` (1), `commit` (exactement 40 caractères hexadécimaux minuscules),
  `horodatage_utc` (strictement `AAAA-MM-JJTHH:MM:SSZ`, date valide), `peripherique` (`cpu` ou `cuda`), `gpu`
  (nom, ou `null` sur CPU), `versions` (`python`, `torch`), `parametres`, et `fichiers` (`nom`, `taille`, `sha256` de
  chaque fichier produit ; le manifeste ne se liste pas).

`verifier_sortie.py` refuse en outre : un lien symbolique dans le dossier ; une entrée en double dans `fichiers` ; un
manifeste qui se liste lui-même ; un nom qui contient un séparateur ou `..`, ou qui n'est pas un simple nom de 255 octets
au plus ; à toute profondeur, un surrogate isolé ou un nombre non fini ou trop grand pour un flottant. Toute entrée
malformée donne une ligne `ÉCART : …` et un code de sortie non nul, jamais une trace Python.

Les sommes détectent une altération ou une perte au transfert. Le manifeste n'est pas signé et ne se couvre pas lui-même :
elles ne prouvent pas l'origine d'une sortie. `verifier_sortie.py` ne charge pas `modele.pt`.

## 3. Ce que l'essai prouve, et ce qu'il ne prouve pas

L'essai entraîne un petit réseau à deux couches à séparer des points synthétiques, linéairement séparables, tirés depuis
la graine. Il n'utilise que `torch`, fourni par Colab, et la bibliothèque standard ; rien n'est installé et aucune donnée
du dépôt n'est lue. S'il réussit avec `peripherique` égal à `cuda`, la chaîne fonctionne : ouverture depuis GitHub, clone,
calcul sur GPU, écriture dans Drive, rapatriement, vérification. Il ne dit rien d'un modèle utile, ni de la qualité d'un
entraînement sur des données réelles, ni d'un gain pour le moteur ; son débit, sur un réseau aussi petit, ne renseigne
pas non plus sur le débit d'un vrai modèle. À graine égale, les pertes sont reproductibles sur CPU dans un même
environnement ; la reproductibilité sur GPU n'est pas garantie.

Le job CI ordinaire (`tests`, `.github/workflows/tests.yml`) n'a pas `torch` : les tests de `essai_gpu.py` n'y tournent
pas, ils y sont sautés. Ils se lancent à la main, dans un environnement qui a `torch` :
`python3 -m pytest -q tests/test_colab_relais.py`.

## 4. Justification du langage

Exigée par `docs/ARCHITECTURE_LANGAGES.md`, § 5, règle 3, pour toute nouvelle responsabilité confiée à Python. Le besoin
que Prolog ne couvre pas est l'exécution d'un entraînement sur un GPU Colab : Colab n'offre pas de noyau Prolog, ses
carnets s'exécutent ici en Python, et `torch` est l'écosystème GPU disponible sans installation. Il s'agit d'une
expérimentation (§ 5, « certaines expérimentations »), hors du moteur, dont le moteur ne dépend pas. `verifier_sortie.py`
appartient au même outil expérimental : il contrôle l'intégrité de fichiers produits par cet essai, pas des structures
sémantiques, et reste en bibliothèque standard pour tourner sans `torch`.

## 5. Règles

- Seules des données synthétiques ou de développement partent sur Colab. Jamais les références scellées, ni le jeu
  indépendant de qualification.
- Aucune information personnelle dans le carnet, ses paramètres, les données ou les sorties.
- Tout entraînement d'un vrai modèle destiné au moteur demande une décision de la propriétaire, inscrite au registre
  (`docs/REGISTRE_DECISIONS.md`). PERF-20 dit : « Traiter des corpus patrimoniaux massifs sans dépendance à des GPU est
  un objectif à part entière. »
- Toute sortie employée ou rapportée est archivée selon `docs/CONSERVATION_DONNEES.md` : une copie dans Drive seule n'est
  pas une conservation.
