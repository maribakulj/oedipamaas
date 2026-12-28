# La commande et la limite de pile : un lot ne se perd plus sur une ligne trop grande (23/12/2026)

## 1. Constat (rejeu E11, `docs/mesures/REJEU_E11_2312.md`, § 3)

Sous `swipl --stack-limit=3g` et `ulimit -v 7300000`, 3 processus, lots de 40 à 50 documents, six lots P-réel ont été perdus
(code de sortie 2 ; sortie publiée absente ou incomplète, 63 documents sur 200 manquants en S et 45 en C à la passe 2). Aucun
lot P-comp n'a été perdu. Les messages d'erreur (stderr des six lots, sans texte) situent tous le débordement hors du calcul
d'un document, donc hors de toute capture :

- 5 lots : pendant la **relecture JSON d'une ligne de sortie** (`json_string_codes`, `json_pairs`, `terms_to_dicts`), c'est-à-dire
  dans `valider_ligne/4`, qui écrit chaque ligne en JSON dans une chaîne puis la relit pour la valider ; les lignes déjà
  écrites de ces lots vont jusqu'à 62 Mo ;
- 1 lot : pendant le **hachage du fichier de sortie** pour le manifeste (`sha256_du_fichier/2`, `hacher_flux/3`, 17 780
  cadres, global de 2,0 Go), alors que ses 50 lignes étaient écrites (601 Mo, la plus longue de 103 Mo).

Le résultat d'un document dépendait donc de la composition de son lot : un document perdu à la passe 1 aboutissait à la
passe 2 dans un autre lot.

## 2. Reproduction (sans P-réel)

Une ligne réelle de P-comp dont les codes sont répétés jusqu'à 100 Mo : sa relecture par l'ancien `atom_json_dict_ecrit/2`
déborde sous `--stack-limit=3g` dès qu'elle est faite deux fois dans le même calcul (le texte JSON, les termes lus et les dicts
coexistent sur la pile). Le hachage d'un fichier de 1 Go par l'ancien code ne déborde pas seul : le débordement d'E11 (pile
de 17 780 cadres) n'a pas été reproduit isolément.

## 3. Correction (`oedipamaas/socle/oedipamaas.pl`)

1. **Relecture hors des piles.** `atom_json_dict_ecrit/2` écrit la ligne dans un fichier en mémoire (`library(memfile)`, hors
   des piles de Prolog) et la relit par `json_read_dict/3`, au lieu de passer par une chaîne. Le dict relu est le même
   (mêmes options).
2. **Une ligne trop grande est signalée, jamais perdue.** Si la validation épuise la mémoire (`error(resource_error(_), _)`),
   la ligne du document devient une `erreur_interne` qui le dit (« ressources épuisées … pendant la validation de la sortie du
   document »), validée à son tour ; elle compte au manifeste et met le code de sortie à 1. Le lot continue. Seule
   `resource_error` est capturée : toute autre exception suit son chemin d'avant. La ligne de remplacement ne garde pas
   `declarations` (ni `historique` en mode baseline), à la différence du chemin `sortie_non_conforme` : elle reste conforme,
   mais la déclaration d'un titre est perdue pour ce document.
3. **Hachage en C.** `sha256_du_fichier/2` appelle `crypto_file_hash/3` : la mémoire ne dépend plus de la taille de la sortie.
   L'empreinte est la même (les octets du fichier).
   (Précision du 28/12, § 5 : le condensat est calculé en C, mais `crypto_file_hash/3` lit le fichier en Prolog, par blocs
   de codes sur la pile ; des déchets encore sur la pile peuvent donc faire échouer le hachage.)

Tests : `tests/plunit/test_memoire_commande.pl` (4 tests, sans base ni K ; le test de la ligne trop grande échoue sans la
correction). Aucune ligne des références du flux ne change hors de `versions.base` (`tests/donnees_flux/LISEZMOI.md`,
huitième étape).

## 4. Ce qui n'est pas fait

- Une ligne de 100 Mo reste coûteuse : la validation garde encore deux copies du document (le dict produit et le dict
  relu). Une ligne assez grande pour épuiser la mémoire devient une `erreur_interne` : le document est signalé, mais sans
  codes. Le remède de fond est de réduire la taille des preuves écrites (des lignes de 100 Mo pour un texte de 2 Ko).
- Un débordement pendant le calcul d'un document était déjà capturé (`erreur_du_calcul/7` : `erreur_interne`) ; il dépend
  encore de ce qui occupe la pile à ce moment, donc du lot (les 4 documents en `erreur_interne` en passe 1, aboutis en passe
  2, de P-réel C).
- Le rejeu P-réel n'est pas refait ici (réservé à la mesure du gain). Le pilote à file de travail du fil du banc comparatif
  relancera un document perdu seul.

## 5. Ramasser les déchets avant les étapes lourdes d'une ligne (28/12/2026)

### Constat

Un document réel (base lue par UDPipe, K `p1_022`, délai de 30 s) donne une ligne de sortie de 107 Mo. Sous la limite de pile
par défaut (1 Gio) :

- lot **parallèle** : la ligne est remplacée par une `erreur_interne` (« ressources épuisées (stack) pendant la validation de la
  sortie du document »), à chaque rejeu ; code de sortie 1 ;
- lot **série** : la ligne est validée et écrite, puis le lot est perdu (code 2, `Stack limit (1.0Gb) exceeded`, pile globale de
  0,9 Go) dans le hachage de la sortie pour le manifeste.

Mesures du diagnostic : juste avant `valider_ligne_/4`, la pile globale tient 391 Mo, dont 246 Mo de déchets (145 Mo vivants
après `garbage_collect/0`) ; avant le hachage du manifeste, il ne reste que 1,5 Mo de vivant après ramassage.

### Cause

Les déchets du calcul d'un gros document ne sont pas ramassés avant des étapes qui allouent beaucoup, en partie dans du code
étranger (lecture de flux pour la relecture JSON et pour le hachage) : cette allocation ne déclenche pas le ramasse-miettes et
lève directement `resource_error`. Cas minimal (sans donnée) : sous `--stack-limit=200m`, avec 120 Mo de déchets
(`numlist(1, 5000000, L), length(L, _)`), `crypto_file_hash/3` sur un fichier de 100 Mo lève `resource_error(stack)` ; précédé de
`garbage_collect/0`, il réussit.

### Correction

`garbage_collect/0` au début de `valider_ligne_/4` (donc avant l'écriture et la relecture JSON de chaque ligne, en lot série comme
en lot parallèle) et au début de `sha256_du_fichier/2`. Ni la ligne, ni le manifeste, ni l'ordre ne changent. La garde
`ligne_trop_grande/5` reste.

### Mesures après correction (SWI-Prolog 11.0.3, 4 cœurs)

- **Le document du constat** : série et parallèle (3 fils, délai de 30 s), deux rejeux chacun : code 0, ligne de
  106 859 012 octets écrite, aucune erreur. Hors `versions` et durées, les quatre lignes sont identiques à celle que la série
  écrivait avant la correction. Le document reste `complet: false` (délai atteint pendant la vérification), comme avant.
- **Sorties inchangées** : `descriptions_ci` et `entree_avec_fautes` sur la base de la CI, en série et en parallèle : lignes,
  manifestes et résumés identiques octet pour octet avant et après, hors `versions`, durées et l'empreinte `sha256_sortie` (qui
  dépend des durées écrites ; contrôlée contre son fichier).
- **Coût des ramassages**, chronométrés un à un : 40 ms au total pour les 10 lignes de `descriptions_ci` (7 ms au plus), 12 ms pour
  les 6 lignes d'`entree_avec_fautes`, 0,5 à 3 ms avant le manifeste. Sur le document du constat : 174 ms avant la validation et
  281 ms avant le manifeste, pour un lot d'environ 167 s.
- **Durée totale d'un lot de CI**, médiane de 10 exécutions alternées avant/après, chargement compris :

| lot | avant | après | écart |
|---|---|---|---|
| `descriptions_ci`, série | 10,27 s | 10,25 s | -0,2 % |
| `entree_avec_fautes`, série | 8,26 s | 8,24 s | -0,3 % |
| `descriptions_ci`, parallèle | 9,00 s | 9,03 s | +0,3 % |
| `entree_avec_fautes`, parallèle | 7,97 s | 8,10 s | +1,6 % |

### Limites

- Le ramassage rend la place des déchets, il n'en crée pas : une ligne dont les données vivantes ne tiennent pas reste une
  `erreur_interne`.
- Le ramassage de `valider_ligne_/4` parcourt les données vivantes à chaque ligne : son coût croît avec elles.
- La réduction de la taille des preuves écrites (§ 4) reste le remède de fond.
