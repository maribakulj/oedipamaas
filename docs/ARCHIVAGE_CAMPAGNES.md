# Archivage reproductible des campagnes

Décision de la propriétaire du 16/12 : « Mets en place un archivage reproductible des campagnes : populations,
échantillons, graines, consignes, annotations, adjudications, résultats bruts, scripts, versions des ressources et
commits du moteur. Respecte évidemment les contraintes de licence et le cloisonnement des jeux scellés. »

Origine : les fichiers des campagnes du 07 au 15/12 n'existaient que dans le conteneur de travail d'une session.
Les sessions ouvertes dans d'autres conteneurs les ont crus perdus (`BILAN_NOYAU_0_4.md`, constat de conservation du
15/12). Le rapport de cet incident est `docs/CONSERVATION_CAMPAGNES_1412.md`.

## 1. Règle

**Une campagne n'est pas terminée tant qu'elle n'est pas archivée et vérifiée sur la branche de données.** Une mesure,
une annotation ou une adjudication citée dans un document du dépôt (bilan, registre, PR) cite son archive : chemin sur
`donnees/banc-graphes` et empreinte de son manifeste. Un chiffre dont l'archive manque est marqué « non archivé ».

## 2. Contenu d'une archive de campagne

Dossier `campagnes/<identifiant>/` sur la branche de données, avec un manifeste `CAMPAGNE.json` (§ 3). Rôles exigés
(un rôle absent se déclare `sans_objet` avec une raison, jamais en silence) :

| rôle | contenu |
|---|---|
| `population` | la liste gelée des unités de la campagne (une ligne par unité, triée, UTF-8 NFC, LF), avec son empreinte |
| `echantillon` | les unités tirées, le programme de tirage, la graine publique et la graine effective |
| `consignes` | le guide remis aux annotateurs, gelé, avec son empreinte |
| `annotations` | les réponses brutes de chaque annotateur, séparées (un fichier par annotateur), avec l'agent et le modèle |
| `adjudications` | les décisions de l'arbitre, les clés de désaveuglement, la lecture première scellée si elle existe |
| `resultats_bruts` | les sorties du moteur ou des outils sur lesquelles portent les mesures |
| `mesures` | les chiffres publiés et le programme qui les calcule depuis les résultats bruts |
| `scripts` | tout programme de la campagne qui n'est pas dans le dépôt, avec son empreinte |
| `ressources` | les versions des ressources (K, index, base, WordNet, DBnary, Iconclass…) : empreinte et manifeste, jamais la ressource tierce elle-même |
| `moteur` | le commit du moteur (40 caractères), la branche, les variables d'environnement qui changent la sortie (délai, budget, paliers, politique) |

## 3. Le manifeste `CAMPAGNE.json`

Champs : `identifiant`, `date`, `objet`, `protocole` (chemin dans le dépôt et commit), `moteur` (commit, variables),
`ressources` (liste : nom, version, empreinte, licence, `archivee` vrai/faux et, si faux, la recette de régénération),
`fichiers` (liste : chemin relatif, rôle, taille, SHA-256, licence, `forme` = `clair` ou `archive:<fichier tar.xz>`),
`exclus` (liste : chemin d'origine, SHA-256, motif, recette), `cloisonnement` (§ 5), `verification` (date, résultat).
S'y ajoutent `sans_objet` (liste : rôle, raison) et, dans `cloisonnement`, `controle` (`"chemin"` ou
`"chemin+empreintes"`, selon que la liste d'empreintes interdites du § 5 a été fournie ou non). Une liste fournie
mais vide est refusée, avec une erreur : elle ferait croire à un contrôle par empreintes qui n'a pas eu lieu.
Le seuil de 2 Mo vaut 2 097 152 octets : un fichier de cette taille exacte reste en clair. Un `protocole` sans objet
s'écrit `"protocole": null` dans le manifeste, et le rôle figure dans `sans_objet`.

Le `protocole` est exigé. Pour une campagne antérieure au 16/12 qui n'a pas de protocole écrit séparément, il se
déclare `sans_objet` avec sa raison, et le rôle `consignes` doit alors être présent. Un rôle ne peut pas être à la fois
fourni et déclaré `sans_objet`.

La date de `verification` est celle de l'archivage déclarée dans la description, jamais l'heure courante : deux
archivages des mêmes sources donnent les mêmes octets.

## 4. Licences

La branche de données est publique. Ne sont jamais archivés en clair : les PDF et textes tiers ; les copies de
ressources tierces dont la licence n'a pas été vérifiée pour ce fichier. Ils figurent dans `exclus`, avec leur empreinte
et le moyen de les retrouver. Les dérivés d'Iconclass suivent CC0 ; ceux de DBnary, CC BY-SA ; de WOLF, CeCILL-C ;
de WordNet, sa licence (notices dans `NOTICES.md` de la branche de données). Un fichier dérivé ne part qu'avec sa
couche de licence écrite dans le manifeste.

## 5. Cloisonnement

Une campagne de qualification ou un jeu scellé n'est jamais archivé par une session de développement. Le manifeste
d'une campagne de développement déclare `cloisonnement: {scelle: false, lu: []}`. Un contrôle refuse tout chemin qui
contient `banc_scelle`, `banc_qualif`, `reference_autorisee`, `qualification_independante` ou
`oedipamaas-qualif-wt`, et tout fichier dont
l'empreinte est celle d'un fichier de ces dossiers (liste d'empreintes interdites tenue hors des sessions de
développement, à fournir par la propriétaire ; en son absence, le contrôle par chemin seul est déclaré).

Les sceaux de l'adjudication de développement (`SCELLE_PREMIERE.sha256`, `SCELLE`, `GROUPES_EXCLUS_SCELLE.txt` :
empreintes des lectures premières scellées, F-22) ne sont pas des jeux scellés. Ils font partie de la preuve de
l'adjudication et sont archivés. Le contrôle ne porte donc pas sur le mot `scelle` seul.

## 6. Outils

- `outils/archives/archiver_campagne.pl` : construit le dossier d'archive depuis un fichier de description (rôles et
  chemins), copie en clair (≤ 2 Mo) ou en `tar.xz` déterministe (au-delà), calcule les empreintes, écrit
  `CAMPAGNE.json`. Il refuse un rôle exigé absent sans `sans_objet`, un chemin cloisonné, un fichier sans licence.
- `outils/archives/verifier_campagne.pl` : relit `CAMPAGNE.json`, vérifie chaque empreinte (y compris dans les
  archives), les rôles, les licences, le cloisonnement ; sortie non nulle au premier écart, avec la liste complète.
- La CI de la branche de code n'en dépend pas ; la vérification se lance sur un worktree de la branche de données.

Langage : Prolog (défaut). Les empreintes passent par `library(sha)`/`crypto` de SWI-Prolog ; `tar` et `xz` sont
appelés par processus, avec les options déterministes `--sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner`.

## 7. Reprise des campagnes du 07 au 15/12

Les fichiers ont été sauvés le 16/12 dans `campagnes/` de la branche de données, en l'état (manifeste par fichier,
exclusions, vérification). Chaque campagne y reçoit ensuite son `CAMPAGNE.json` par l'outil ; les rôles introuvables
sont déclarés, pas reconstitués.
