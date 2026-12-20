# Archive : ressources n_prototype et contrôle N

Date d'archivage : 2026-12-20. Source : `/home/user/donnees/ressources/n_prototype/` et `/home/user/brouillons/n_controle/`. Sources non modifiées.

## Contenu

- `DIVERGENCES.tsv`, `NOTES.md`, `SCHEMA.md` : copiés tels quels.
- `faits_archive.tsv` : version filtrée de `faits.tsv` (même en-tête), écrite à la place de `faits.tsv`.
- `n_controle/` : contrôle indépendant N (TIRAGE.txt, CONTROLE.jsonl, SYNTHESE.txt, les lots j01.txt à j12.txt, et les scripts tirage.py, extrait.py, fin.py).

## Filtre appliqué à faits.tsv

- Filtre : colonne 3 (`version`) différente de `ovide_lat_magnus1892` et de `ovide_en_more1922`.
- Lignes de données en entrée : 4 541.
- Lignes retirées : 2 009 (970 `ovide_lat_magnus1892`, 1 039 `ovide_en_more1922`).
- Lignes conservées dans `faits_archive.tsv` : 2 532 (`lsg1910` 782, `kjv1769` 783, `ovide_fr_nisard1850` 967).
- Contrôle : aucune ligne de version Perseus résiduelle ; `faits.tsv` absent de la destination.
- `faits.tsv` n'est pas copié : il contient les lignes Perseus. Il reste dans `/home/user/donnees/ressources/n_prototype/`.

## DIVERGENCES.tsv

Copié tel quel, sans filtre : sur 43 lignes, 32 citent `ovide_lat_magnus1892` ou `ovide_en_more1922` comme version. Ces lignes ne reproduisent pas de passage Perseus ; leurs notes contiennent quelques mots latins ou anglais isolés, entre guillemets (par exemple « Tegeaea », « nocuit », « violate »). Décision à arbitrer : soit conserver ces lignes (copie actuelle), soit les filtrer comme les faits.

## Licences

- Lignes `fr_nisard1850` : traduction Nisard 1850 (Wikisource, CC BY-SA 4.0).
- Lignes `lsg1910`, `kjv1769` : domaine public déclaré (eBible.org) ; voir la note KJV dans l'archive `etudes_s9`.
- Lignes Perseus : retirées de `faits_archive.tsv` (licence ambiguë, CC BY-SA 3.0 US / mention non commerciale).

## Sommes de contrôle

Sha256 de chaque fichier copié, calculé sur la source puis sur la copie (identiques), sauf `faits_archive.tsv`, dont le sha256 est celui de la copie filtrée (la source n'est pas comparable). Les fichiers `n_controle/` sont comparés octet à octet à leurs sources.

## Fichiers

| Fichier | sha256 (copie, vérifié) | Octets | Origine |
|---|---|---|---|
| `DIVERGENCES.tsv` | `230a0849b3b45e52568e21c3d29d68ae4970ec201ee811ceac40f9df33af8436` | 9246 | `donnees/ressources/n_prototype/DIVERGENCES.tsv` |
| `NOTES.md` | `45b88fde8ba05885adb5811ee172cfb26894090fd9cdc683fa66a2ae33ee7d79` | 8467 | `donnees/ressources/n_prototype/NOTES.md` |
| `SCHEMA.md` | `4b82e316d1cf4f480160eb8f68cdc9af19fd9d26b65e080f23129c9f5ed5aa5f` | 2027 | `donnees/ressources/n_prototype/SCHEMA.md` |
| `faits_archive.tsv` | `a92f97db6f6a9d2b1e3428fb8891ba04a37286c85f935b4451eda34c48457563` | 428406 | `(filtré de /home/user/donnees/ressources/n_prototype/faits.tsv, voir ci-dessus)` |
| `n_controle/CONTROLE.jsonl` | `f49466f49a084eb696ed74332b40982d803227e7b513930d487888574dfe6cb4` | 25460 | `brouillons/n_controle/CONTROLE.jsonl` |
| `n_controle/SYNTHESE.txt` | `47ded438bf14b8680895c26582e5b145083eb35e72174c8534aad0333c2f3e2f` | 3738 | `brouillons/n_controle/SYNTHESE.txt` |
| `n_controle/TIRAGE.txt` | `96e92d213359341b63d75270c7a8952a8a861f196a5e46ba1291ed87c000b4dd` | 5675 | `brouillons/n_controle/TIRAGE.txt` |
| `n_controle/extrait.py` | `40ee2d5ed3479075723af4016327099c9a267eeff81a6ae52376b7aaff5a32fe` | 3434 | `brouillons/n_controle/extrait.py` |
| `n_controle/fin.py` | `ce26d65188f81ad74a433343d7a2095bcdc5c7609501bfd7acbf29b387063ec7` | 1275 | `brouillons/n_controle/fin.py` |
| `n_controle/j01.txt` | `fb5fecf7a0131c5a2c82643b10ce66ceb2bcf5c3632ece5dab42f6c0d3bb551b` | 620 | `brouillons/n_controle/j01.txt` |
| `n_controle/j02.txt` | `483d31cd6720af1afdc303ad4407974b46d2849849bded6dde1039b1ec5dd872` | 809 | `brouillons/n_controle/j02.txt` |
| `n_controle/j03.txt` | `3c4103ee09e13ae9c9112b0ea978f08cfda1b86915785d1627ff131faee4f45c` | 627 | `brouillons/n_controle/j03.txt` |
| `n_controle/j04.txt` | `b51cdd40364216f893f471892be231826c8571b08d63f80a94eaba70f852f75b` | 1056 | `brouillons/n_controle/j04.txt` |
| `n_controle/j05.txt` | `76e8b580e10ab380ad78695ab2ce5bd56c1532c58c7428720ec489e9bf356638` | 1113 | `brouillons/n_controle/j05.txt` |
| `n_controle/j06.txt` | `28c67e00c58e704486b484cfed979c8449e31ff162deee89975355482fe35c16` | 1266 | `brouillons/n_controle/j06.txt` |
| `n_controle/j07.txt` | `8263a90f3385f28a0cf01ec54f9814d5ce9fa584c36ed15de878706c1faab53f` | 933 | `brouillons/n_controle/j07.txt` |
| `n_controle/j08.txt` | `acc87c2b7479c8c3fa1e2572169677d86d9932e850fdd5e74794b1a7b0124ec4` | 883 | `brouillons/n_controle/j08.txt` |
| `n_controle/j09.txt` | `e317d83ce6a3e5b0473aac983808feabe2bc274b5459c2026e3776282978ada8` | 1482 | `brouillons/n_controle/j09.txt` |
| `n_controle/j10.txt` | `0c27783d7a321cf64a0d2f7e908480f1e8bfccf8fcafea7cb2f619b024964dad` | 1229 | `brouillons/n_controle/j10.txt` |
| `n_controle/j11.txt` | `050f27b87d706165ea7044cd398e26d4f4f5e9235c0585bc4042e33682f59bad` | 1990 | `brouillons/n_controle/j11.txt` |
| `n_controle/j12.txt` | `82ca81e00f8fe1c5b6a0e1397557105bed62443d098e8489a8f56dbc91277dfa` | 1460 | `brouillons/n_controle/j12.txt` |
| `n_controle/tirage.py` | `12cd88f4bb35daf449028a873423c438ea4c7e1c5029522239ce6257178ef6e6` | 787 | `brouillons/n_controle/tirage.py` |
