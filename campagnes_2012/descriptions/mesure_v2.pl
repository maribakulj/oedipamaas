% Description de l'archive mesure_v2 (archiver_campagne.pl). Générée par archives-mesures-2012 (règles de la délégation).
% Les fichiers privés sont dans exclus/4 ; leurs empreintes sont dans EMPREINTES_PRIVEES_resultats_bruts.tsv.
identifiant('mesure_v2').
date('2026-12-20').
objet("Mesure v2 de la campagne c5 suivante (projet 0.2 du protocole) : estimateur par strate, intervalles garantis, plan d'allocation et couverture simulée. Moteur 853b607a (E7). Résultats par texte et par transition privés.").
protocole('docs/mesures/PROTOCOLE_C5_SUIVANTE_RAPPEL.md', '2615f0197ed943c5ae46cea2dae92e415a19bf3a').
moteur('853b607a4821d882ad3d7e9085162223fb8c5e98', []).
ressource('K', 'k_iconclass_0_4_aat202612', '3a6e52b31ebfe78dc59ca90cdeca6b1fe7d11b63d52bc67d2ba2f064d9088596', "composite : WordNet 3.0 (licence Princeton) ; DBnary CC BY-SA 4.0 ; WOLF CeCILL-C ; AAT ODC-By (le manifeste de K indique CC0 1.0 pour AAT : écart signalé)", false("reconstruction privée")).
sans_objet(population, "aucune population gelée dans ce dossier ; les données de campagne sont décrites dans REPRODUCTIBILITE.md").
sans_objet(echantillon, "aucune unité tirée : allocation.json fixe les tailles par strate et ne tire rien (ne_tire_rien)").
sans_objet(annotations, "aucune annotation dans cette campagne de mesure").
sans_objet(adjudications, "aucune adjudication dans cette campagne de mesure").
fichier('EMPREINTES_PRIVEES_resultats_bruts.tsv', resultats_bruts, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('6a450c0288cb36568eaa2099fa963c9c39affb2da4b7fa2cb83a7c4e0b969124')]).
fichier('LISEZMOI.md', consignes, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('6c0e133c67be02dd20093b01bc88e91203216b521fbdd4b89212872a4df415b2')]).
fichier('REPRODUCTIBILITE.md', consignes, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('08aff14c89b2ccbb8b0218cee201c775274b18a42a2304c4e064ae00b6285e82')]).
fichier('RESULTATS_V2.md', consignes, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('4d173e111af568b53f64f11ce0eff2dfd9b6667ba1dd4c4472d4abce50a44ce3')]).
fichier('SHA256SUMS', consignes, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('76bbe5bfd9abc985c4bdbe8a0fba4f39a5977b6e9d40d75431aa372536d5b3c4')]).
fichier('allocation.json', mesures, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('1d5ebdb59f9bf38965f7944ab5356d64445b1741a38753cec8d69ff4c068024e')]).
fichier('allocation.md', consignes, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('75f515427a6a6d9be813ceb0b54f901e7a51ac8cb2c2b7cbd0f7f15b1f2a9337')]).
fichier('couverture.json', mesures, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('cb2ea63634455265e33f828b51868f5be1a02ec4ce2d15428470eac2764ea1c8')]).
fichier('couverture_v1_beta_4000rep.json', mesures, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('f9f6dcb3b5cd716513a96b63401dc0dc93ee9828a06326ae0aac98148852be94')]).
exclu('resultats_v2.json', "doute : résultats par texte, par transition et par cellule, avec identifiants de texte ; privé par précaution", "archive privée mesure_v2_privee.tar.xz (SHA-256 9778f4de6ea4878ac777aff04be2a2cb4860fe33f49646c2cbe45164c439097a), membre mesure_v2/resultats_v2.json ; contenu non publié", [sha256('96bb39a64f5a71ff24b0cf283e05ced8a24916416d593ae4d7ef8afe4e4406d7')]).
fichier('scripts/allouer_echantillon.py', scripts, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('a911113183491dd09617838cb844f5bffc9fa288724ca4d28641ee75114db1ec')]).
fichier('scripts/mesurer_v2.py', scripts, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('9360eeb7df217f19e8dd00d9319f726f76814e618d95d3cb393943c8a8b52aee')]).
fichier('scripts/simuler_couverture.py', scripts, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('b4b8fdb95432772567fcd1a21acddcc6025cb5ed1800d2b9fc5b94d4f343ec91')]).
fichier('tests/test_allouer_echantillon.py', scripts, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('3b23835a1f57901b6cb76ad16546bd13c68d944bb2d2741f0bf38ac06c468984')]).
fichier('tests/test_corrections.py', scripts, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('d520407beb76c1366d03b9f9660c2a38f40db517bfe16f77d7903b050784855d')]).
fichier('tests/test_fumee_mesurer_v2.py', scripts, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('908297f815de5ec044bbdc59ad5567e70861ff46f0ddc889d4a08f678a02d4f9')]).
fichier('tests/test_intervalle_garanti.py', scripts, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('451af37f9c24e0648c0ffc8a95d4c62a020c14b1872e0fff206dc1bcdf00beee')]).
fichier('tests/test_intervalle_kg.py', scripts, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('40cfbbfc2337e5ab2cc1a38fc80b365139b1d9dd9946ae355980762adf9ab1ae')]).
fichier('tests_spec/conftest.py', scripts, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('da9dfb25e290500d189ecf906c9978e6debbe26b0a54f5dd694594d378981e6f')]).
fichier('tests_spec/outils_spec.py', scripts, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('3b719bf95d3f3d2ac092e41fe8bd5e7d4dfb1d47c716109049b17304c81fd67a')]).
fichier('tests_spec/test_spec_allocation.py', scripts, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('d576ef0cb17a992c5ee5bd5ff96585b06986b8b738130ffd11957c35a521ed36')]).
fichier('tests_spec/test_spec_clopper_pearson.py', scripts, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('772b8b9d20287be5e407360c42e3f3d9b512542b5eee45755fe05312a4bb643f')]).
fichier('tests_spec/test_spec_controles.py', scripts, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('e0bac63de2866d18a846b635b34e39310db4be6ca0ee2a5158eca9bf8dc99978')]).
fichier('tests_spec/test_spec_estimateur_ht.py', scripts, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('3c37c9abcbff24e4752e6418e0e20339566e8a1d33590228d20a82c7cce8c829')]).
fichier('tests_spec/test_spec_garanti_publie.py', scripts, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('a4c2ad742677748a7ba47b08d10f093de88c8f983c6e683c16cc6b65729169b7')]).
fichier('tests_spec/test_spec_intervalle_garanti.py', scripts, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('ff053d0da97b3768fc55ec5df5a3e395c10de12c2c939277cf9c0d956d51b16b')]).
fichier('tests_spec/test_spec_reproductibilite.py', scripts, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('11f2dd7566e93d1bdfcb1110b188feb0bb4cfe2551c70890c58ba42993bda7e1')]).
fichier('tests_spec/test_spec_robustesse.py', scripts, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('f8c2bea2c4167ef0bff6e4311d2fb4e8011df9e87e386213fefa52e57bd4faa9')]).
fichier('tests_spec/test_spec_transitions.py', scripts, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('95463855603decb5adc8aa08b95fdfe6798b5225282483261284b7240f6cd3e2')]).
fichier('tests_spec/test_spec_ventilations.py', scripts, "non_decidee (contenu original du projet ; décision de la propriétaire à prendre)", [sha256('8ae9d727172d2e4f91dd0a2a07a0b2508a1f13b4a795626115ad8af9312fe5f5')]).
