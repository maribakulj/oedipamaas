# Extrait de WordNet 3.0

**Licence : licence de Princeton University** (texte : `LICENSE`, copié de `WordNet-3.0/LICENSE`). Elle autorise la copie, la
modification et la distribution « for any purpose and without fee or royalty », à condition que la notice et la non-garantie
figurent sur **toutes** les copies : elles sont dans `LICENSE`, et gardées dans l'en-tête des fichiers `dict/data.noun` et
`dict/data.verb`. Le nom de Princeton ne sert à aucune publicité.

WordNet 3.0 Copyright 2006 by Princeton University. All rights reserved.
THIS SOFTWARE AND DATABASE IS PROVIDED "AS IS" AND PRINCETON UNIVERSITY MAKES NO REPRESENTATIONS OR WARRANTIES, EXPRESS OR IMPLIED.

Extrait (modification) : les synsets que les mots des dix textes de `../textes/` atteignent, avec leurs hyperonymes jusqu'à la
racine, ceux que K lit (`oedipamaas/k/configs/ci.pl`) et les synsets nominaux qui partagent un lemme avec eux. `prolog/wn_*.pl`
(édition WNprolog 3.0) : les lignes dont tous les synsets sont retenus, et, dans
`wn_s.pl` seul, la ligne du mot 1 (le mot de tête) de tout autre synset que garde `../wolf/`, pour que l'extrait soit clos
(`docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md`, § 12.1 ; ni hyperonymes, ni autres mots, ni ligne dans `dict/`) ; `dict/data.noun` et `dict/data.verb` : les lignes des
synsets retenus, avec l'en-tête ; `dict/*.exc` : les lignes dont une forme est dans le vocabulaire des textes ; `dict/lexnames` : entier.
Les fichiers sont en latin-1, comme dans la source. Les liens morphosémantiques de Princeton ne sont pas repris.
