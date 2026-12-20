# Fichiers non archivés et fichiers filtrés (campagne B du 19/12)

Produit par l'agent data-operator (archivage mécanique), 19/12/2026. Les chemins sont relatifs à `/home/user/donnees/campagne_b_1912/`.

## 1. Filtrage appliqué

- **Texte Joconde** : retiré. Une ligne est retirée si elle porte un identifiant `joconde:` en champ entier, ou si elle contient une chaîne Joconde de 25 caractères et plus (titre, description, précisions, texte).
- **Suites de 12 mots** : une ligne est retirée si elle partage une suite de 12 mots (normalisée en minuscules) avec un texte de `corpus/textes_fr.jsonl` ou `corpus/textes_en.jsonl`. Cette règle reprend `NOTICES.md` (« aucune suite de douze mots ou plus commune avec les notices de musées »).
- Les fichiers sans aucune ligne de ce type (identifiants, clés normalisées, comptes) sont archivés tels quels.
- Les fichiers `.jsonl.gz` de `priorites_reelles/hyp/brut/` ont été contrôlés après décompression (valeurs chaînes, mêmes règles) : aucun enregistrement retiré ; ils ne contiennent que des identifiants `joconde:` dans le champ `document`, sans texte.
- Ne pas recopier ces fichiers dans une autre branche ; leur régénération demande les ressources locales.

## 2. Fichiers non archivés en entier

| chemin | SHA-256 d'origine | taille (octets) | motif | régénération |
|---|---|---|---|---|
| corpus/textes_fr.jsonl | ded5d88b025bbec8d33688c9de8d845b93f27a9a5397d487c1a8ca9d58e51d02 | 2107621 | Q-B4 : réutilisation incertaine (POP : textes pour partie soumis au droit d'auteur) ; conservation privée | `sh outils_corpus/commandes.sh` (étapes construire_corpus.py puis verifier_corpus.py) |

Mise à jour du 20/12/2026 (décision Q-B4 de la propriétaire) : `corpus/textes_en.jsonl` n'est plus dans cette liste.
Il est archivé en deux fichiers séparés par licence, sans aucune ligne Joconde :
`corpus/textes_en_cleveland_cc0.jsonl` (lignes Cleveland, CC0 1.0) et `corpus/textes_en_aic_cc_by_4_0.jsonl`
(lignes AIC, CC BY 4.0 pour `description`). Voir `LICENCES.md`. Le fichier d'origine `textes_en.jsonl` reste
privé et n'est pas publié.

## 3. Caches et fichiers d'octets compilés (non archivés)

9 fichiers `__pycache__/*.pyc` (CPython 3.13), total 243324 octets. Régénérés à l'exécution de Python ou de pytest.

| chemin | SHA-256 | taille |
|---|---|---|
| pilote/kit/__pycache__/cles.cpython-313.pyc | 08366f97b1a3da8d372b82047401efa4b0a53c387889a7b29b10f16e8c9fb4ee | 6565 |
| pilote/kit/__pycache__/journal.cpython-313.pyc | c63f1f17f480882aa5f24e406d87ef70279176ff4174eae2b8bb1965bff58dad | 19130 |
| pilote/outils/__pycache__/construire_fiches.cpython-313.pyc | 6d5b6a84ef36a9a41d215668b98a5f44ac0afd56ea298f4270dedae248e3fe94 | 64464 |
| pilote/outils/__pycache__/lecture_requetes.cpython-313.pyc | 5e40d3b62d41376c4b35f08bd8d165f40217d9d74fcb9818ea77061b208b13ae | 9806 |
| pilote/tests/__pycache__/conftest.cpython-313-pytest-9.1.1.pyc | 484c1d7b07215bdf8fc253c20fd97259c8ab67b709143c40de54232532c8bba2 | 1728 |
| pilote/tests/__pycache__/test_cles.cpython-313-pytest-9.1.1.pyc | 70a391cc52bd734a759829161911b1fe5aa3051e303dcf3ce5d7cc5853b5681d | 28943 |
| pilote/tests/__pycache__/test_fiches.cpython-313-pytest-9.1.1.pyc | 793fd31757178edcffec65adfc19a8f2a6c2ba30e263f02de1193a6b76eb253f | 52057 |
| pilote/tests/__pycache__/test_journal.cpython-313-pytest-9.1.1.pyc | b3d111c9ec7b194070f81689d8b9daa698df3f0abc827e4a6cff1decb55eca03 | 52470 |
| priorites_reelles/outils/__pycache__/commun_mesure.cpython-313.pyc | 0665d0c73c5d8cc3e93349b7190cb1f93e9d856e301ac8fb09927b36fa8a49f6 | 8161 |

## 4. Fichiers filtrés ou retirés en partie (listés par le rapport de filtrage)

| chemin | statut | SHA-256 d'origine | taille d'origine | lignes | lignes retirées | motif | régénération de l'original |
|---|---|---|---|---|---|---|---|
| priorites_reelles/audit_a_juger.tsv | filtré | 3999aeadc9deb730d0e7d1a6e83e60847c7438163d52c7eab605dd0716d84790 | 14671 | 122 | 101 | id_joconde=12; joconde_texte=11; suite_12_mots=78 | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/audit_a_juger.tsv) |
| priorites_reelles/defauts/defauts_cles.tsv | filtré | d7d7d2857619343bb0b37a01005a4f9ab347d875ca6ced640f4b940fe62e7a26 | 63667 | 929 | 4 | joconde_texte=4 | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/defauts/defauts_cles.tsv) |
| priorites_reelles/defauts/sans_notation.tsv | filtré | 4f782f9ceca29fbd3450cdc6e5ec7874e538cd81366344ab2f9e217f8475dfc6 | 555516 | 9112 | 10 | joconde_texte=10 | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/defauts/sans_notation.tsv) |
| priorites_reelles/entrees_jugement/audit_a_juger.tsv | filtré | 3999aeadc9deb730d0e7d1a6e83e60847c7438163d52c7eab605dd0716d84790 | 14671 | 122 | 101 | id_joconde=12; joconde_texte=11; suite_12_mots=78 | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/entrees_jugement/audit_a_juger.tsv) |
| priorites_reelles/entrees_jugement/audit_rares.tsv | filtré | 30913fb7a5aaf086985cb64de2cc0e570ab6ed73ad52607fce94e40d83d9d712 | 5049 | 122 | 60 | id_joconde=58; joconde_texte=2 | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/entrees_jugement/audit_rares.tsv) |
| priorites_reelles/freq/cles_a_typer.tsv | filtré | a3e452288ec9096d001d5363227f08d8b1ecd4bd18fcc27f7e6fefbf90ac744c | 114889 | 1087 | 634 | joconde_texte=62; suite_12_mots=572 | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/freq/cles_a_typer.tsv) |
| priorites_reelles/freq/freq_reel.tsv | filtré | 5b53645fadbaa8f09756ce7711e2746f149a904063047a83032bd5ae57039539 | 1095919 | 10019 | 10 | joconde_texte=10 | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/freq/freq_reel.tsv) |
| priorites_reelles/freq/nom_cles_agreg.tsv | filtré | 1211c8c85657b0b632f81dcb63a3271fef4b310f0751f2ffdf7a239b4e8a5496 | 531163 | 17562 | 4 | joconde_texte=4 | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/freq/nom_cles_agreg.tsv) |
| priorites_reelles/hyp/brut/e1_0.jsonl | retiré entier (toutes lignes concernées) | 19f6e1c701a4c6b8dfb0f3d7ed6ac89e5bfc99b374622fcaa21e9b855f5acb6d | 37377 | 51 | 51 | toutes les lignes retirées | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/hyp/brut/e1_0.jsonl) |
| priorites_reelles/hyp/brut/e1_1.jsonl | retiré entier (toutes lignes concernées) | b2034aae9600fe95697139d0d85aaa1b45123b762a846fbe69096e4b04fc13b6 | 56877 | 51 | 51 | toutes les lignes retirées | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/hyp/brut/e1_1.jsonl) |
| priorites_reelles/hyp/brut/e1_10.jsonl | retiré entier (toutes lignes concernées) | 3eb8956b5fc615e6d3da25c015e8687574b2c1be4ef892de076afb61a779f2d5 | 33420 | 51 | 51 | toutes les lignes retirées | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/hyp/brut/e1_10.jsonl) |
| priorites_reelles/hyp/brut/e1_11.jsonl | retiré entier (toutes lignes concernées) | 375e67bc5009b56a30f74b5487f174ba3605dca5405a08245e96bcb5a3d60043 | 22894 | 51 | 51 | toutes les lignes retirées | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/hyp/brut/e1_11.jsonl) |
| priorites_reelles/hyp/brut/e1_12.jsonl | retiré entier (toutes lignes concernées) | ecdfe5b7d9f8f3be38b5d69367a4a42c2e7a03693a422bcaccec812cdfa6242c | 34623 | 51 | 51 | toutes les lignes retirées | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/hyp/brut/e1_12.jsonl) |
| priorites_reelles/hyp/brut/e1_13.jsonl | retiré entier (toutes lignes concernées) | a9c95aed39a1e950437cdfbe2d59a40d5fd724f0e1a593fa397be103eead3e16 | 32561 | 51 | 51 | toutes les lignes retirées | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/hyp/brut/e1_13.jsonl) |
| priorites_reelles/hyp/brut/e1_14.jsonl | retiré entier (toutes lignes concernées) | d3fc13b54517b1f457e9be395140765ab512945697d6a39aa3b79a6d659168b8 | 4609 | 6 | 6 | toutes les lignes retirées | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/hyp/brut/e1_14.jsonl) |
| priorites_reelles/hyp/brut/e1_2.jsonl | retiré entier (toutes lignes concernées) | 8bbc4fe7e37fccc62201ddcade247720cbc03e28d5773caadff5d94b348c349f | 38929 | 51 | 51 | toutes les lignes retirées | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/hyp/brut/e1_2.jsonl) |
| priorites_reelles/hyp/brut/e1_3.jsonl | retiré entier (toutes lignes concernées) | 205cae9f1ca74a6051eb608c1c5be9ebdbfe47eb67e67d855c1f4d75034d57ad | 38572 | 51 | 51 | toutes les lignes retirées | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/hyp/brut/e1_3.jsonl) |
| priorites_reelles/hyp/brut/e1_4.jsonl | filtré | f7acdf8bc70c133e3f853880335d2c85314cd4f633abb358b950e4e1929d559c | 35169 | 51 | 49 | suite_12_mots=49 | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/hyp/brut/e1_4.jsonl) |
| priorites_reelles/hyp/brut/e1_5.jsonl | retiré entier (toutes lignes concernées) | 8cea4ae3cbaada03af3a2a44f0b97c46fbc329cbaf30076f263742d093d292d3 | 36431 | 51 | 51 | toutes les lignes retirées | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/hyp/brut/e1_5.jsonl) |
| priorites_reelles/hyp/brut/e1_6.jsonl | filtré | 3315132313824f624549a42c10e82fbffbe0f63f0c055c84ec6d15d1e21de6b8 | 37704 | 51 | 49 | suite_12_mots=49 | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/hyp/brut/e1_6.jsonl) |
| priorites_reelles/hyp/brut/e1_7.jsonl | retiré entier (toutes lignes concernées) | f6b2b3c46fb13ac6194ac4f6afa467c57a8b85cc14b9db34835d01e915e89fb6 | 36447 | 51 | 51 | toutes les lignes retirées | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/hyp/brut/e1_7.jsonl) |
| priorites_reelles/hyp/brut/e1_8.jsonl | retiré entier (toutes lignes concernées) | ea2618e90781445979d6012f9f005daa9b91a9c19747bf672a4576f3ff99a6d2 | 41872 | 51 | 51 | toutes les lignes retirées | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/hyp/brut/e1_8.jsonl) |
| priorites_reelles/hyp/brut/e1_9.jsonl | retiré entier (toutes lignes concernées) | 3034d59320c58216f13b563233655635cef154e32f1824a157f411f8ed8520ed | 33806 | 51 | 51 | toutes les lignes retirées | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/hyp/brut/e1_9.jsonl) |
| priorites_reelles/hyp/brut/e2_0.jsonl | retiré entier (toutes lignes concernées) | b0a0b739d7589f5f6c5f6bc29200774f25d53d5d9eae32004ae7273d0d90368d | 28951 | 49 | 49 | toutes les lignes retirées | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/hyp/brut/e2_0.jsonl) |
| priorites_reelles/hyp/brut/es_0.jsonl | retiré entier (toutes lignes concernées) | 8a7fe8f85713fbb6593c518702e499e78c3a38ddbde7345099e30a11c77befd2 | 1306 | 2 | 2 | toutes les lignes retirées | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/hyp/brut/es_0.jsonl) |
| priorites_reelles/hyp/brut/es_1.jsonl | retiré entier (toutes lignes concernées) | e8aab5aa373139079dedb3dc7a2db167ab785b33ff29d552da879731f2f11aa4 | 1690 | 2 | 2 | toutes les lignes retirées | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/hyp/brut/es_1.jsonl) |
| priorites_reelles/lecture/entree_lecture.tsv | filtré | 1d5bfbb99b4021dc95f7a69f19a98b84996f5627622106efe058e52c3fcd1db4 | 1997888 | 4001 | 3987 | id_joconde=124; joconde_texte=1876; suite_12_mots=1987 | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/lecture/entree_lecture.tsv) |
| priorites_reelles/lecture/faits_nom.tsv | filtré | 2db3823503a0a22d842d103aaaa4809cea3dac11c4dc4bc46c29f7221f675bb6 | 1349756 | 21361 | 6901 | id_joconde=6888; joconde_texte=13 | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/lecture/faits_nom.tsv) |
| priorites_reelles/lecture/fragments/e0.tsv | retiré entier (toutes lignes concernées) | cd49bf15c0ea536238c3c410991a93d95a68ce397f57d5f6de94994e07933ad0 | 360380 | 1001 | 1001 | toutes les lignes retirées | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/lecture/fragments/e0.tsv) |
| priorites_reelles/lecture/fragments/e1.tsv | retiré entier (toutes lignes concernées) | d584ca1ae09e4c9cd4738995476117e7ce10fba48f1848ba17b442b3af8e29e6 | 337642 | 1001 | 1001 | toutes les lignes retirées | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/lecture/fragments/e1.tsv) |
| priorites_reelles/lecture/fragments/e2.tsv | filtré | 1a04e331ca89e5ed0cfa9c10bbd1c61624133660e7fb6f5d1f0eeb8a6f11c977 | 729581 | 1001 | 998 | suite_12_mots=998 | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/lecture/fragments/e2.tsv) |
| priorites_reelles/lecture/fragments/e3.tsv | filtré | 49f7cb503dc101150cb0e27f752101c1affd5a8b4ec8ae85659fef8798e3d7be | 570285 | 1001 | 989 | suite_12_mots=989 | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/lecture/fragments/e3.tsv) |
| priorites_reelles/lecture/fragments/n0.tsv | retiré entier (toutes lignes concernées) | 61ec7f65bd5cc7afc7b1875c81935b712562f223b2269ac1be97d2a01ce7d92e | 219052 | 3193 | 3193 | toutes les lignes retirées | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/lecture/fragments/n0.tsv) |
| priorites_reelles/lecture/fragments/n1.tsv | retiré entier (toutes lignes concernées) | e2084e69587b18d3220cacd204ed0b310332d79e3b13b172cfa8fe972763dbb8 | 253427 | 3710 | 3710 | toutes les lignes retirées | sh /home/user/donnees/campagne_b_1912/priorites_reelles/outils/rejouer_tout.sh <SORTIE> (chaîne complète ; sortie à relire dans <SORTIE>/lecture/fragments/n1.tsv) |

## 5. Ressources brutes et base compilée (non archivées)

| élément | emplacement | contenu | empreintes | régénération |
|---|---|---|---|---|
| Joconde POP | `/home/user/donnees/ressources/joconde_pop_20261219/` | joconde.csv (1 260 833 876 octets), curl.log, entetes_http.txt | MANIFESTE.json du dossier (SHA-256 et ETag) | `sh outils_corpus/commandes.sh` (partie curl) |
| Cleveland | `/home/user/donnees/ressources/cleveland_oa_20261219/` | artworks.jsonl, requetes.txt (68 826 enregistrements) | MANIFESTE.json du dossier | `sh outils_corpus/commandes.sh` (recolte_cleveland.py) |
| AIC | `/home/user/donnees/ressources/aic_api_20261219/` | artworks.jsonl, requetes.txt (13 873 enregistrements) | MANIFESTE.json du dossier | `sh outils_corpus/commandes.sh` (recolte_aic.py) |
| base compilée | `/home/user/donnees/base_main_1912/` | index .pl et .qlf, definitions_index.pl (55 Mo), libelles_lus.pl (67 Mo), iconclass.pl (74 Mo), manifeste-iconclass.json | `campagne_b_1912/diagnostic_noms/BASE_EMPREINTES_pl_json.sha256` et `BASE_EMPREINTES_qlf.sha256` | `campagne_b_1912/diagnostic_noms/scripts/construire_base_main_1912.sh` |

Les empreintes ne sont pas recopiées ici : elles figurent dans les fichiers cités, déjà calculés.

## 6. Fichiers archivés

Les fichiers archivés sont listés dans `MANIFESTE.sha256` (ce dossier). Les fichiers de ce dossier sont tous des copies de la source, sauf les fichiers filtrés de la section 4 (ils ont une empreinte nouvelle dans MANIFESTE.sha256).
