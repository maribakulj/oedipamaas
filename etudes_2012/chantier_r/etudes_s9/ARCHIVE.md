# Archive : chantier R 2012, étude S9 (E1, E2, E3, jugements)

Date d'archivage : 2026-12-20. Source : `/home/user/donnees/etudes/chantier_r_2012/etudes_s9/`, plus les jugements S9 (`/home/user/brouillons/jug_s9_A/`, `/home/user/brouillons/jug_s9_B/`) et le contrôle N (`/home/user/brouillons/n_controle/`). Les sources n'ont pas été modifiées.

## Contenu

- `PROTOCOLES.md`, `CONSIGNE_JUGEMENT_S9.md`, `adjudication/` : protocoles et adjudication XIC.
- `E1/`, `E2/`, `E3/` : entrées, scripts, sorties (hors trois fichiers volumineux, voir ci-dessous), analyses, empreintes, sources E3 (hors passages Ovide Perseus).
- `jugements/jug_s9_A/` (E1.jsonl, XIC.jsonl, build.py) et `jugements/jug_s9_B/` (E1.jsonl, XIC.jsonl) : jugements S9.

## Exclusions et raisons

1. Passages d'Ovide issus de Perseus (licence ambiguë : CC BY-SA 3.0 US selon la page Perseus, mention « usage non commercial » dans l'en-tête TEI ; à arbitrer avant toute redistribution). Non copiés (16 fichiers dans `E3/SOURCES/`, versions `lat_magnus1892` et `en_more1922`, désignés par `E3/SOURCES.tsv`) :
   - `E3/SOURCES/ep13_94N32_lat_magnus1892.txt`, `ep13_94N32_en_more1922.txt`
   - `ep14_92C421_lat_magnus1892.txt`, `ep14_92C421_en_more1922.txt`
   - `ep15_97CC6_lat_magnus1892.txt`, `ep15_97CC6_en_more1922.txt`
   - `ep16_97C1_lat_magnus1892.txt`, `ep16_97C1_en_more1922.txt`
   - `ep17_92B423_lat_magnus1892.txt`, `ep17_92B423_en_more1922.txt`
   - `ep18_96A1821_lat_magnus1892.txt`, `ep18_96A1821_en_more1922.txt`
   - `ep19_92C35211_lat_magnus1892.txt`, `ep19_92C35211_en_more1922.txt`
   - `ep20_94P21_lat_magnus1892.txt`, `ep20_94P21_en_more1922.txt`
   - Ressources brutes correspondantes, non copiées (hors de ce dossier, sous `/home/user/donnees/ressources/`) : `e3_ovide_perseus_lat/` (metamorphoses_lat.xml, 707 190 octets, page_licence_2026-12-20.html, MANIFESTE.json) et `e3_ovide_perseus_eng/` (metamorphoses_eng.xml, 1 157 412 octets, page_licence_2026-12-20.html, MANIFESTE.json).
   - Conséquence : `E3/SOURCES.tsv`, `E3/scripts/` et les tables qui citent ces versions restent présents ; les 16 passages correspondants ne sont pas reproductibles à partir de cette archive.
   - Les versions `fr_nisard1850` (Wikisource, CC BY-SA 4.0) et les passages bibliques sont copiés.
2. Fichiers de plus de 20 Mo (non copiés) :
   - `E1/sorties/brut.jsonl` : 74 924 409 octets
   - `E2/sorties/avec.jsonl` : 71 814 878 octets
   - `E2/sorties/sans.jsonl` : 74 924 442 octets
   Leurs manifestes (`*.manifeste.json`) et stderr sont copiés.
3. Fichiers `*SCELLE*` : seul `E1/cle_SCELLEE_E1.json` est concerné. Il est copié en binaire (cp), sans ouverture ; son contenu n'a pas été lu. Clé de mesure de développement.
4. Caches réseau et `__pycache__` : aucun dans l'arbre `etudes_s9/` (contrôle effectué).

## Choix d'interprétation (à confirmer)

- Les jugements sont copiés dans `jugements/` (sous-dossiers `jug_s9_A` et `jug_s9_B`). Le script `build.py` de `jug_s9_A` est copié avec eux, la consigne parlant de « tout » ; il n'est pas un jugement au sens strict.

## Licences

- Passages bibliques (domaine public, déclaré par eBible.org ; LSG 1910 et KJV 1769) : copiés. Pour KJV, la note de `E3/SOURCES.tsv` signale des lettres patentes de la Couronne britannique, sans effet hors du Royaume-Uni.
- Traduction Nisard 1850 (Wikisource, CC BY-SA 4.0, attribution dans l'en-tête) : copiée.
- Ovide Perseus : exclu (voir ci-dessus).
- Le reste est produit par le projet ; aucune licence tierce n'a été identifiée au-delà de ces sources.

## Sommes de contrôle

Sha256 de chaque fichier copié, calculé sur la source puis sur la copie ; les deux valeurs sont identiques pour tous les fichiers (147 fichiers, `ARCHIVE.md` exclu).

## Fichiers

| Fichier | sha256 (copie, vérifié) | Octets | Origine |
|---|---|---|---|
| `CONSIGNE_JUGEMENT_S9.md` | `d07e157a7966d1529c79d85ac0d24ba82fe159d7a317f2e3a1c7b4c5e67469a2` | 2018 | `donnees/etudes/chantier_r_2012/etudes_s9/CONSIGNE_JUGEMENT_S9.md` |
| `E1/EMPREINTES.tsv` | `eea8568b7cea347de78eecfbbc26f62532b47fffe36338c60eac1525187fe0bb` | 2316 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/EMPREINTES.tsv` |
| `E1/GRAINE.txt` | `8e46380923baebc48e7a432349f5cc9597034acfcdad1907c44bf14fe33e1063` | 23 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/GRAINE.txt` |
| `E1/LISTES.md` | `95f28595bce152cae5cfa3001a403ca30a93ef21db7f1e845e17e7f85dc16cfb` | 9333 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/LISTES.md` |
| `E1/RESULTATS_PARTIELS.md` | `86e06ce932feb404fe356c8478bda7c18ce67c673dda87cfcb38a03ceb2370aa` | 21887 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/RESULTATS_PARTIELS.md` |
| `E1/a_juger.jsonl` | `7018214e89e9d80af1880829be6c1d46028a5877d304c933e563bd756634c0f2` | 6737 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/a_juger.jsonl` |
| `E1/analyse/comptes.json` | `83d42094ce8b65713c5e26b52af571b0cb902a9a8b082190fe0053c11d5331be` | 352 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/analyse/comptes.json` |
| `E1/analyse/erreurs.json` | `3641ac111300176c2b195a0f29b757afdf8a69f7787bb5f30fcd806acfd1649a` | 138 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/analyse/erreurs.json` |
| `E1/analyse/lignes_codes.jsonl` | `94bab659dc7e923e050a173f38665526475c85da03db54dfa0039c173c150400` | 4047627 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/analyse/lignes_codes.jsonl` |
| `E1/analyse/par_cas.tsv` | `eddfe0487a14f4d28b5a996c325991d56d2aa521ea035ba11beb5b25c744ddf1` | 7447 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/analyse/par_cas.tsv` |
| `E1/analyse/par_code.tsv` | `3b71c7df8b0ecc52ab158cbce9cd323851b43e6a6a0a0ab15e765da414a6e143` | 72410 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/analyse/par_code.tsv` |
| `E1/analyse/preuves_classes.jsonl` | `b6422c8811aac1945b8acb07c094acc861390535f168d903e070ee260551ae4b` | 2513301 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/analyse/preuves_classes.jsonl` |
| `E1/analyse/sensibilite_chaines.txt` | `ce1eca325e926e615646acc6549fb00e7707a14dc79c2ee3d4c6cb6b5ebd9e05` | 460 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/analyse/sensibilite_chaines.txt` |
| `E1/analyse/tables.md` | `5d9660cda226956e72aeab7b0d18add1c050860b7caaff5093845910e8954464` | 16000 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/analyse/tables.md` |
| `E1/cle_SCELLEE_E1.json` | `e898e8096209ef276a959534c28c273bcfb0a7b61ea9a96bcadea02ea59c0a19` | 7713 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/cle_SCELLEE_E1.json` |
| `E1/entrees/docs.jsonl` | `ad650a86c8ba3718163c0198939851cb458cc2cb2782209f4442b8b9c4e89693` | 24045 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/entrees/docs.jsonl` |
| `E1/entrees/index.json` | `d630fe1286b7906b3e9b54f1e7504d397a041d032d63767615321474a4150c0d` | 43939 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/entrees/index.json` |
| `E1/scripts/analyser.py` | `ca96d27a0da80371c6f6b31001bfac779f536c5105407aa56459bddc5b57beda` | 8986 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/scripts/analyser.py` |
| `E1/scripts/construire_entrees.py` | `9aa32e838ad022aff9e3824cfac0dd366f44f24366e0a91c5f88fafdd5c23c1e` | 2277 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/scripts/construire_entrees.py` |
| `E1/scripts/diag_chaines.py` | `7df2a4e86b4f1920020110a8cf19b921ff140384e8536e2155ccf8497d651513` | 2401 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/scripts/diag_chaines.py` |
| `E1/scripts/diag_portee.py` | `28b579b3464209132ff166029048ac038c00931cb625119daea3f9de4acc273c` | 2138 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/scripts/diag_portee.py` |
| `E1/scripts/lancer.sh` | `73ef9abc6832efa29cc34406e2a9648b13a6fc424c2e27be2cc7d41b73ae10eb` | 1020 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/scripts/lancer.sh` |
| `E1/scripts/rapport.py` | `04737042f7dbf09855634c77334e2efb5899143489021c13728cb7735ec3947a` | 14833 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/scripts/rapport.py` |
| `E1/scripts/terme.py` | `69a252b60547aaae4a4fed5b3e4afda2241fd5d42bdc1bf4e677e433ad880a52` | 3927 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/scripts/terme.py` |
| `E1/sorties/brut.manifeste.json` | `0a0a0b95864e82d9f553997f8c59f126e1253667a49fab18d4b18aba194af053` | 3693 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/sorties/brut.manifeste.json` |
| `E1/sorties/brut.stderr` | `7be9825df5ee926f5d874ed4b74faa1f530ef40c7720bbbbfe3166a891acc6f8` | 1715 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/sorties/brut.stderr` |
| `E1/sorties/brut.stdout` | `f20280611714534a3602c0536573fb0aa543e556dd9ac7fdb9b53d020ed5c078` | 92 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/sorties/brut.stdout` |
| `E1/sorties/lancement.txt` | `f7c1e7b70142524850d30ef6e3933a77ebdf56fc02ef4dcba0911b6b426c9ac7` | 11 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/sorties/lancement.txt` |
| `E1/sorties/moteur_HEAD.txt` | `972f136ca6f6e8cb10c6cd0197d390e0f1d90a6a7dbb5325f6d65b1bb6ee3ccf` | 41 | `donnees/etudes/chantier_r_2012/etudes_s9/E1/sorties/moteur_HEAD.txt` |
| `E2/EMPREINTES.tsv` | `1c358c4ea4c04c7ca36653a739f1dbe29aa949a78052b6cc1f3225181991c739` | 7062 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/EMPREINTES.tsv` |
| `E2/RESULTATS.md` | `94bc2428354954f525cb3435c44fc033faaea7f6164cc8757cd31131f5be719b` | 13516 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/RESULTATS.md` |
| `E2/analyse/analyse.json` | `3c4d0567533abebc07a1cc609f4a0d64cc7ca52dad4ad67d315187df7f9b4917` | 29485 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/analyse/analyse.json` |
| `E2/analyse/pertes.json` | `0b6234995e29860fcec9005c8fed10ac4f102b2f8f77960ed2093f1dd275844a` | 6275 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/analyse/pertes.json` |
| `E2/analyse/predicats_causes.tsv` | `6f1c78d3fb7da56dea6ab4b0451fa4dcf757bc10ec10dc8eb8a4f79352cdc64e` | 3769 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/analyse/predicats_causes.tsv` |
| `E2/analyse/retraits.tsv` | `7c207ee55f21129fcef100d5c50bb0ef15a2251817adf56cb6c8c7c8f6034d4c` | 45588 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/analyse/retraits.tsv` |
| `E2/analyse/tables.md` | `f69a65a27e940db00fda6df1263a29aee7a7449c16f70b39b29fcf6bc18b3367` | 4674 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/analyse/tables.md` |
| `E2/analyse/x1_C8inconnu_retires.tsv` | `4977254e17423053902c34266fe42f8717e27ff3ef1ddf2b8fd0003717407cc0` | 2489 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/analyse/x1_C8inconnu_retires.tsv` |
| `E2/entrees/docs.jsonl` | `ad650a86c8ba3718163c0198939851cb458cc2cb2782209f4442b8b9c4e89693` | 24045 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/entrees/docs.jsonl` |
| `E2/entrees/index.json` | `d630fe1286b7906b3e9b54f1e7504d397a041d032d63767615321474a4150c0d` | 43939 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/entrees/index.json` |
| `E2/entrees/x1_C4.jsonl` | `59a0bffbd27c54908320ea489220a072d5911c30f09198c0a3431f0b218f1f4e` | 8703 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/entrees/x1_C4.jsonl` |
| `E2/entrees/x1_C8inconnu.jsonl` | `8415dfdf05ea70e4bdee37833e233ec6e4e1b3a15b4e17fd22eddd80ab091f03` | 9215 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/entrees/x1_C8inconnu.jsonl` |
| `E2/entrees/x1_C8strict.jsonl` | `6ad20161e1937828ebfb19aa1a57f306ba79f3ae971bb9b55f454feed09d97e8` | 11007 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/entrees/x1_C8strict.jsonl` |
| `E2/scripts/analyser.py` | `6a08526b8708810ee03eef23ebc24b4c3ec6ca69eecda7cd468723b80cdbba5b` | 28773 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/scripts/analyser.py` |
| `E2/scripts/construire_x1.py` | `04704cee661327c1f429e3f4b2051ad769099b156b6535778dc362a8c9618f2a` | 1470 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/scripts/construire_x1.py` |
| `E2/scripts/lancer.sh` | `e9cc1d52e82dd42d03158765e90ef78d4e499695f25f7982f34ac0ea9a3d4055` | 1309 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/scripts/lancer.sh` |
| `E2/scripts/lancer_x1.sh` | `9c67f786fc54e18b1f6bee7aae54d3b936b27de2e815b8faebbabf03c8378a1e` | 1263 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/scripts/lancer_x1.sh` |
| `E2/scripts/lecture.pl` | `6c4190467823f6e61568b53226c2b46f7b612a012335bed7ff86e633eb14c207` | 13291 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/scripts/lecture.pl` |
| `E2/scripts/rejouer.sh` | `25a91543a31b7aa646b200feaaec28fcab5957c1f0cdff12b0bcddb4b1d2e2e1` | 890 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/scripts/rejouer.sh` |
| `E2/sorties/avec.manifeste.json` | `c650f259ea21d3a3c9d46523c8df1b3c39a0ede0401d29c3d999cbdbf13105c4` | 3736 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/avec.manifeste.json` |
| `E2/sorties/avec.stderr` | `c47b0a96f64a4688eba6850b8c68f790898833c6be10acef669a909735b55c69` | 1739 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/avec.stderr` |
| `E2/sorties/avec.stdout` | `b4fabb52b3e89a23b6b04dcc56e41137dadc023a8dff9d018cf2cdfd007727a3` | 94 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/avec.stdout` |
| `E2/sorties/lancement_avec.txt` | `f9b34133e01bf170b23ca463b1e622963fa18ae19bfdd31c07f73f9f6fc15562` | 11 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/lancement_avec.txt` |
| `E2/sorties/lancement_sans.txt` | `9c3a376b3c4039b10ade75390c45cd973285ccd3eca6f48354694dd44be2bd1c` | 11 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/lancement_sans.txt` |
| `E2/sorties/lancement_x1_avec.txt` | `98d5468f0335a2661bb26a1a84b0751822ca10503acefde56d7288110e97a4de` | 52 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/lancement_x1_avec.txt` |
| `E2/sorties/lancement_x1_sans.txt` | `8fe286e027c76b75fdbaeaaee7932624d0e97753b3b7beb991e647a7cecfbfd5` | 52 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/lancement_x1_sans.txt` |
| `E2/sorties/lecture_docs.jsonl` | `f71fe4c72235d01c6ba6a302eeea9352a5406aa12c962026309953953b1d2c66` | 56523 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/lecture_docs.jsonl` |
| `E2/sorties/lecture_docs.stderr` | `fd3ebc90433e6efe7ddaf698ab20d9d2b4b3d3148e2392a5563299ef63cbe875` | 93 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/lecture_docs.stderr` |
| `E2/sorties/moteur_HEAD.txt` | `304b8600087c2a22dc8cd10150e26e5ace2716015ec291ce87ef32b9ef92ce51` | 41 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/moteur_HEAD.txt` |
| `E2/sorties/sans.manifeste.json` | `623392e7e8560bb7620ad69b734eccd08321798210567049a7cd923e1012cd76` | 3697 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/sans.manifeste.json` |
| `E2/sorties/sans.stderr` | `7c453a4a7590d7fa5776e201933f6caa5799b0bb42d1b932eafc7e781a89053d` | 1739 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/sans.stderr` |
| `E2/sorties/sans.stdout` | `f2987c1503a6fd24d569e192e0dcbf373eff01ec89c8c77df2ebe66509a3b30d` | 94 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/sans.stdout` |
| `E2/sorties/x1_C4_avec.jsonl` | `97283a99d75a2a1281b0340f5ed40ccfa6425c25cb006e645a57bd2789057ffd` | 203525 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C4_avec.jsonl` |
| `E2/sorties/x1_C4_avec.manifeste.json` | `9494e3bfd3a2932477d852f4309a0788b595f1a373d672ddeb2221ae252de728` | 3654 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C4_avec.manifeste.json` |
| `E2/sorties/x1_C4_avec.stderr` | `1df850d2a3b36fb9b81f79e1ed5fd463f9ae33f385476fd90f47a9ebc7b1ba77` | 1729 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C4_avec.stderr` |
| `E2/sorties/x1_C4_avec.stdout` | `1ee7a059a8d52efe1ddbf69fc1fc9b62b2a7afcb60d67a3bea90c04b093d8caa` | 92 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C4_avec.stdout` |
| `E2/sorties/x1_C4_sans.jsonl` | `40ea59406d6b163b5515af0d1eedc73904af58cec7b4ff41c709417121dd87a2` | 197947 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C4_sans.jsonl` |
| `E2/sorties/x1_C4_sans.manifeste.json` | `096ff84a67e3a29dd7e6c6d460d00e4e016fbda4680b95e2a184c9d986934205` | 3613 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C4_sans.manifeste.json` |
| `E2/sorties/x1_C4_sans.stderr` | `4ba29b82df543f16c29ff6e174db7562b0b797ff4516ba9de2e30e8703290971` | 1729 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C4_sans.stderr` |
| `E2/sorties/x1_C4_sans.stdout` | `82e3ce726ebde8e93dea01647d1157bdfe5924a343903f11da61fc83d4e7b8b4` | 92 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C4_sans.stdout` |
| `E2/sorties/x1_C8inconnu_avec.jsonl` | `f056b3dbbd12b498ff2fa8fad7ad6365625d64f5eb9d186e5e95bb4090c4a91e` | 7180296 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C8inconnu_avec.jsonl` |
| `E2/sorties/x1_C8inconnu_avec.manifeste.json` | `8c2d1f76791f3ed4e5c27bed47f391bae3d09aac495e009e105fc5ba2c63b224` | 3703 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C8inconnu_avec.manifeste.json` |
| `E2/sorties/x1_C8inconnu_avec.stderr` | `1df850d2a3b36fb9b81f79e1ed5fd463f9ae33f385476fd90f47a9ebc7b1ba77` | 1729 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C8inconnu_avec.stderr` |
| `E2/sorties/x1_C8inconnu_avec.stdout` | `0b13266d6ca0589ad2fe86dc42c818c83cfe0467cc315ccf5d900f07050a9aed` | 93 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C8inconnu_avec.stdout` |
| `E2/sorties/x1_C8inconnu_sans.jsonl` | `a5fc7eae4ab625c4f448fad36487cdab21f20ea231528813bf92eaf6c3116322` | 7270698 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C8inconnu_sans.jsonl` |
| `E2/sorties/x1_C8inconnu_sans.manifeste.json` | `96936c9141f8e88e0d47165177eca115c52ae1dcd61defe796436355187c32fb` | 3666 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C8inconnu_sans.manifeste.json` |
| `E2/sorties/x1_C8inconnu_sans.stderr` | `4ba29b82df543f16c29ff6e174db7562b0b797ff4516ba9de2e30e8703290971` | 1729 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C8inconnu_sans.stderr` |
| `E2/sorties/x1_C8inconnu_sans.stdout` | `97491ca045f88ee533770dc99ce1a3d111e6339a71f41d5ad865a4389f98caf8` | 93 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C8inconnu_sans.stdout` |
| `E2/sorties/x1_C8strict_avec.jsonl` | `15fef6388242bf25ac453208e1b11911dfd3dc9f0a8b4d90e5e9b467f75c3ed3` | 203902 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C8strict_avec.jsonl` |
| `E2/sorties/x1_C8strict_avec.manifeste.json` | `5a2dfe12cdc1b2da76ea33427da80b52d88fa45b6cb17424297681c2f6027aff` | 3658 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C8strict_avec.manifeste.json` |
| `E2/sorties/x1_C8strict_avec.stderr` | `1df850d2a3b36fb9b81f79e1ed5fd463f9ae33f385476fd90f47a9ebc7b1ba77` | 1729 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C8strict_avec.stderr` |
| `E2/sorties/x1_C8strict_avec.stdout` | `39a2693ea1c91c656f3c9327806fb0b4e69e209fe9543b403fa702b0590d6343` | 92 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C8strict_avec.stdout` |
| `E2/sorties/x1_C8strict_sans.jsonl` | `d180aedb42ff5214160c1b29b62c35bc230999d08fe25cc54181efc3b9133429` | 198335 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C8strict_sans.jsonl` |
| `E2/sorties/x1_C8strict_sans.manifeste.json` | `e957f24c8fc5cd67eb25340d15993a2ce87bf9367a6e739ea727584f93f7fe98` | 3619 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C8strict_sans.manifeste.json` |
| `E2/sorties/x1_C8strict_sans.stderr` | `4ba29b82df543f16c29ff6e174db7562b0b797ff4516ba9de2e30e8703290971` | 1729 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C8strict_sans.stderr` |
| `E2/sorties/x1_C8strict_sans.stdout` | `83a4e9d9187a369d7cab3b471bb1240d034e5fae2c2bf69f6dc858131387ccf8` | 92 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/x1_C8strict_sans.stdout` |
| `E2/sorties/xdesc.jsonl` | `ea2502dbaff92e7147008177e3d8e30750120cbd705a976bdc80dc546f4c320c` | 27096 | `donnees/etudes/chantier_r_2012/etudes_s9/E2/sorties/xdesc.jsonl` |
| `E3/CONTROLE_MOTS_AJOUTES.tsv` | `527656a074f7b00a341b16da48e70dfd1112da2a7652cbcd7aa26d5c45fa795a` | 3621 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/CONTROLE_MOTS_AJOUTES.tsv` |
| `E3/ECARTES.tsv` | `3cbe9d8fea1bd39c04bd82b427d4e2b9b4437015217fbb3bb7007800d3850e7a` | 14038 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/ECARTES.tsv` |
| `E3/EPISODES.tsv` | `0bdcc98f472680c874ff90caae051617956d714604366811e25f6694cd642e53` | 5413 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/EPISODES.tsv` |
| `E3/FAITS_ICONO.tsv` | `a08bc8b1f5b5a4372ce541988dfa8e36bd9ad1258fbe9ea83b8546b48cfc5570` | 25645 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/FAITS_ICONO.tsv` |
| `E3/METHODE_EPISODES.md` | `c3cf0ff878fb2964703a3c48476cbb399633bd9ad68807a23b085d23e7e12ca1` | 6767 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/METHODE_EPISODES.md` |
| `E3/REGLE_DECOUPAGE.md` | `7c140cfd86afda55267cea5fb111ed3824f9c1513f02c922813d9e09c02de287` | 6231 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/REGLE_DECOUPAGE.md` |
| `E3/SOURCES.tsv` | `5c8525e206c3eb8213fbf2597bf38d79b71d870244b694dd306c0cfc2a0aff44` | 29075 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES.tsv` |
| `E3/SOURCES/ep01_73D6_kjv1769.txt` | `3d1ba022a7d52c76fd66b3dfe06dc968d19db8dc7bd8e0094e0423825bf4d3b7` | 11447 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep01_73D6_kjv1769.txt` |
| `E3/SOURCES/ep01_73D6_lsg1910.txt` | `883bba4b298fdc98c9af33a54224741582707db6650c92a493da7cfd0d6aa6f8` | 11728 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep01_73D6_lsg1910.txt` |
| `E3/SOURCES/ep02_73B57_kjv1769.txt` | `0c690f0a2583cca3302d1fd0679329c9586d09fbeb3f4647b3773da74f5a3d94` | 2375 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep02_73B57_kjv1769.txt` |
| `E3/SOURCES/ep02_73B57_lsg1910.txt` | `3a58e479b2042dc38b5281117adf66bd65f0252f96be880da78aacc46840db50` | 2301 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep02_73B57_lsg1910.txt` |
| `E3/SOURCES/ep03_73A5_kjv1769.txt` | `35507b75e1ffa31f5d0af580a9be8e8dd4fedce2f4b8f3a97670919f3a46d2d7` | 2270 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep03_73A5_kjv1769.txt` |
| `E3/SOURCES/ep03_73A5_lsg1910.txt` | `df9600a9f90ebc83252412a22015e3b1ff3639be5ecc69c6c685293f9e9605ac` | 1976 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep03_73A5_lsg1910.txt` |
| `E3/SOURCES/ep04_73B25_kjv1769.txt` | `be8fdc8a60f31a651522825ff5d19592f8fc5fc119d036c470ad9c83741f4406` | 2220 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep04_73B25_kjv1769.txt` |
| `E3/SOURCES/ep04_73B25_lsg1910.txt` | `596382af9d49583c1935db59d3a12cff446e5b9584a7c50d0fcfed728603173c` | 2174 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep04_73B25_lsg1910.txt` |
| `E3/SOURCES/ep05_73D4_kjv1769.txt` | `a4d6590a01e14f563fa7c9783e6d8957bde8c9a2febc503dac9c1f4163641bcb` | 2742 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep05_73D4_kjv1769.txt` |
| `E3/SOURCES/ep05_73D4_lsg1910.txt` | `d12dcebeaa3d7387917e5d2c7b9531d6eae14b5d7e711e625371272abbe47d64` | 2566 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep05_73D4_lsg1910.txt` |
| `E3/SOURCES/ep06_73D71_kjv1769.txt` | `6ebba93bf65d3ef6e9cab89688e174f9e1c2b13f5b68843d6a9aaa76369af59e` | 3655 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep06_73D71_kjv1769.txt` |
| `E3/SOURCES/ep06_73D71_lsg1910.txt` | `0ad20c032008d5575f5e7addeb0f6cbff6b52fc81741c46138539cc8960448b9` | 3593 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep06_73D71_lsg1910.txt` |
| `E3/SOURCES/ep07_73D31_kjv1769.txt` | `a92323bd0cda633d268f5e2c16be7b258f1958ab5d09fd28134eead40d87986e` | 9078 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep07_73D31_kjv1769.txt` |
| `E3/SOURCES/ep07_73D31_lsg1910.txt` | `bf82253ea54a51617e0888d09e35b40e7b77770a02902c10a6ba366517315161` | 9528 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep07_73D31_lsg1910.txt` |
| `E3/SOURCES/ep08_73D2_kjv1769.txt` | `0f59569348e4524f7c5f42f3d7db085b2889473410fe5e05f1ca38cb8f8f92bd` | 14690 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep08_73D2_kjv1769.txt` |
| `E3/SOURCES/ep08_73D2_lsg1910.txt` | `5a6f957b3406579f30772b35efc91a20ca823d056278f11ddf407e28f453769d` | 15514 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep08_73D2_lsg1910.txt` |
| `E3/SOURCES/ep09_73D36_kjv1769.txt` | `0e192c2a5a89fcd1fd54bde6e90945448f42f41ef0b46edb65a306c32a5a347d` | 2840 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep09_73D36_kjv1769.txt` |
| `E3/SOURCES/ep09_73D36_lsg1910.txt` | `41b1c3b37fe19b2ca4ce6922c5f3c786b2cd9eee3f74e182544fa6022c36101e` | 2687 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep09_73D36_lsg1910.txt` |
| `E3/SOURCES/ep10_71A4_kjv1769.txt` | `0f2cb0d6f021d66e62a788522efa9786259de1d5fb92946ffbe872606169e538` | 1731 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep10_71A4_kjv1769.txt` |
| `E3/SOURCES/ep10_71A4_lsg1910.txt` | `aa9271a7d539346ce1bedc3fb5889d757a2ac742c24b3a7e054fe1c499ed85d3` | 1589 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep10_71A4_lsg1910.txt` |
| `E3/SOURCES/ep11_73C13_kjv1769.txt` | `2f82fa9daf7a710b45871fda3184070e8b4fed9d0a4a8455af67665363121d4c` | 3475 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep11_73C13_kjv1769.txt` |
| `E3/SOURCES/ep11_73C13_lsg1910.txt` | `8fcb659b33a1f1916f9fa74afd1e0a4474e3facb154e4728ed1278fe75fca00e` | 3398 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep11_73C13_lsg1910.txt` |
| `E3/SOURCES/ep12_73E1_kjv1769.txt` | `0fc6a209aff847f7a802ba25dec8040b0846b90890dc14553b87cdc47665d7ce` | 6881 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep12_73E1_kjv1769.txt` |
| `E3/SOURCES/ep12_73E1_lsg1910.txt` | `c418a32596c1bb412c691a2ec56e5a8d440253212b1f26b18c16874f4f12d6ac` | 7089 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep12_73E1_lsg1910.txt` |
| `E3/SOURCES/ep13_94N32_fr_nisard1850.txt` | `676d21fe7acf8276bd3f13a0b7c704a08f91e1a4489ad56a5334b2d64bda323d` | 13945 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep13_94N32_fr_nisard1850.txt` |
| `E3/SOURCES/ep14_92C421_fr_nisard1850.txt` | `5acb38995a5a275f406a4ac2b24766ee9f97f977cd3b80e7d8d8909de127e8c9` | 6488 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep14_92C421_fr_nisard1850.txt` |
| `E3/SOURCES/ep15_97CC6_fr_nisard1850.txt` | `793473a335bfdc4177555d4c21fa0856136a9e0199719eebafa038c86849d6bb` | 7284 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep15_97CC6_fr_nisard1850.txt` |
| `E3/SOURCES/ep16_97C1_fr_nisard1850.txt` | `53d9b3fee7f13db4aeec24ff162ad95776a8d888217c1143148b64c525537052` | 9624 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep16_97C1_fr_nisard1850.txt` |
| `E3/SOURCES/ep17_92B423_fr_nisard1850.txt` | `36faac075b67ab20f95868e779daec06eda9d6746cd1f4ad9b871b36d02fbf1a` | 2518 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep17_92B423_fr_nisard1850.txt` |
| `E3/SOURCES/ep18_96A1821_fr_nisard1850.txt` | `d4b3df10ad9a8e58d29df050dc6508a5528e0e2d77f3a11e25e414b0d955a6bf` | 10980 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep18_96A1821_fr_nisard1850.txt` |
| `E3/SOURCES/ep19_92C35211_fr_nisard1850.txt` | `16c7fe9b832c7f3621cd3e0e7ce8efb2ef725db330573c67e5ddc8b99f1aa184` | 8136 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep19_92C35211_fr_nisard1850.txt` |
| `E3/SOURCES/ep20_94P21_fr_nisard1850.txt` | `0d487847d0fb00e9703f3726fd373b7890f2419a5ce7e652d800ca453a4be6bb` | 8654 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/SOURCES/ep20_94P21_fr_nisard1850.txt` |
| `E3/scripts/DECISIONS.tsv` | `650cbcc470c7d6933850c2fde1db9bb522eadb834a1276bca27a5c1dcf0d30b1` | 7005 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/scripts/DECISIONS.tsv` |
| `E3/scripts/DECOUPAGE_MAIN.tsv` | `08affdb8c7d0d3c0e1a6d1f12c6eaf371667c26c4538ae2aca51b52052c60672` | 9630 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/scripts/DECOUPAGE_MAIN.tsv` |
| `E3/scripts/SOURCES_PREVUES.tsv` | `3ae06f316dea09eb666ce1fe1002fa192ab08f840a95ea4aa8999ab26a436708` | 2841 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/scripts/SOURCES_PREVUES.tsv` |
| `E3/scripts/bible.py` | `9f7490ec841e830e99db27575c9d0dd00c2c7b9a54957ce3a0047b3c7bb0256f` | 2034 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/scripts/bible.py` |
| `E3/scripts/build_faits.py` | `17ee22f6db6283fcc0154d1907780e267a6c730258ae8402a8c272542706ad2a` | 3468 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/scripts/build_faits.py` |
| `E3/scripts/build_sources.py` | `a1cd8f58e4bb24a02dfff9dfb2694ca41a3dc66f464b6a98ada3c36bf26ea56b` | 8995 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/scripts/build_sources.py` |
| `E3/scripts/en_more_spec.tsv` | `1e41117b35f2395da0ccf341f27179d9f2e8702e2a2d2ecc8ffc93209055afe9` | 472 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/scripts/en_more_spec.tsv` |
| `E3/scripts/english.py` | `586249a60aeeee3352c7b586d958c0d8e000fde43532a79c4de374fdb227e682` | 1702 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/scripts/english.py` |
| `E3/scripts/episodes.py` | `6f4d65ebbfcb13ffbd1f3c206bd2bceeeab32df2f9a662339044bbb3db7eb6cc` | 3243 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/scripts/episodes.py` |
| `E3/scripts/fr_nisard_spec.tsv` | `52f33367c2e493c082c666f1ace9beb40506e89fd8780b9b9f2d97134745c2e4` | 272 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/scripts/fr_nisard_spec.tsv` |
| `E3/scripts/latin.py` | `d62cb793c73492fc3fecaef0114e528ff3015e049591a85b5406a995fdf61bbd` | 862 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/scripts/latin.py` |
| `E3/scripts/manifestes.py` | `0dab520e67c5e5415c2ac49bd4c56a3ec9dfef4b68caa92347f702fa59d23a3f` | 3802 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/scripts/manifestes.py` |
| `E3/scripts/nisard.py` | `f4b05b074601aba9bbc6ff7931e815ab869408f519956cca1ffe6948f158bb85` | 759 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/scripts/nisard.py` |
| `E3/scripts/phr.py` | `76a5dcd61362e697697162ea404d6e3471382a494c4c58d9d26476a49b56575d` | 327 | `donnees/etudes/chantier_r_2012/etudes_s9/E3/scripts/phr.py` |
| `PROTOCOLES.md` | `3a7c383a4d97033239b15c72ffbb29e308fd98b13ca3c295d94a38f50f18f2ee` | 5115 | `donnees/etudes/chantier_r_2012/etudes_s9/PROTOCOLES.md` |
| `adjudication/XIC_ADJUDICATION.tsv` | `e561fc9a6e449b44dfe05674cc488f48fa9fb4dffbb0e0d54f49c59e14834d5a` | 1185 | `donnees/etudes/chantier_r_2012/etudes_s9/adjudication/XIC_ADJUDICATION.tsv` |
| `adjudication/XIC_FINAL.json` | `97d9cedd1da9f3839ca8a87864317a99cc19c20f0a93cfe6c9f68d517a9138e6` | 3663 | `donnees/etudes/chantier_r_2012/etudes_s9/adjudication/XIC_FINAL.json` |
| `jugements/jug_s9_A/E1.jsonl` | `5f871c869584c1b8cbe8efbfd651130375e97fd4aae92957370d38aec618c3c0` | 1531 | `brouillons/jug_s9_A/E1.jsonl` |
| `jugements/jug_s9_A/XIC.jsonl` | `4df11254fb616828f8caa8ef7b978468c7531788d9e6bee0b3e5636004aeb2d4` | 30524 | `brouillons/jug_s9_A/XIC.jsonl` |
| `jugements/jug_s9_A/build.py` | `be0a8bb2d0f823c20f122994fe9cb00953bbfc51079b4625cf05106dd16cc1a0` | 18894 | `brouillons/jug_s9_A/build.py` |
| `jugements/jug_s9_B/E1.jsonl` | `908e8fc295343431505359b52a5737b1ea1ff297d08d327c442db9c4ecbb99a2` | 1973 | `brouillons/jug_s9_B/E1.jsonl` |
| `jugements/jug_s9_B/XIC.jsonl` | `a302d7f815db19c6fed00a942df1e7c0a89671e03590d08e5a1ee08771e52445` | 35223 | `brouillons/jug_s9_B/XIC.jsonl` |
