# MANIFESTE de `sources/` (campagne B, 17/12/2026)

Rôle : `researcher`. Aucun fichier du dépôt n'a été modifié ; aucune ressource externe n'a été téléchargée dans un dossier de ressources (les pages web ont été lues par requête, sans copie conservée hors des notes de `references_verifiees.tsv`).

## Entrées locales lues (non copiées)

| fichier | SHA-256 | licence / droits |
|---|---|---|
| `/home/user/donnees/base/iconclass.pl` | `a644bc56ca15c0af3fed3a3bf8decc139c20ce8aba750947818fe69451debc1c` | Iconclass : CC0 (données `iconclass-data`, fichier LICENSE du dépôt amont) |
| `/home/user/donnees/base/requetes_index.pl` | `65c7b6497fae3dfd920dc5b3565d19849031b26a4e1f4c55b6a64b76e8f81a72` | dérivé de Iconclass (CC0) par le compilateur du moteur ; le pipeline de compilation a aussi utilisé d'autres ressources (WordNet, OMW/WOLF sous CeCILL-C, DBnary sous CC BY-SA) : **avant toute rediffusion publique, revue de licence nécessaire** |
| `/home/user/donnees/mesures/f26_f2_1712/brut/brut_dev_v3_avec_crochet.json` | `29b06e48042cef23bc867362ee5eb4838cded321dbc4ec45d2cad522dd9d95b0` (concorde avec le SHA256SUMS du projet) | banc de développement écrit par des agents, usage interne |

Avertissement de péremption : la base de requêtes compilées date d'avant 7 modifications de code postérieures au commit `b4c6dae` de `main`. Les fréquences sont des fréquences du banc de développement, pas d'un corpus réel.

## Reproduction

`sh sources/outils/lancer.sh SORTIE` rejoue la chaîne (extraction des atomes `nom`, fréquences du banc, agrégation, sélection, candidats Iconclass, couverture gloutonne, charge). Les scripts Python s'exécutent avec `python3 -I`, hors du dossier de données. `generer_cles_md.py DONNEES SORTIE.md` régénère `CLES_PRIORITAIRES.md`. Les entrées de jugement humain sont dans `entrees_manuelles/` (typologie des clés, familles, hypothèses de charge) : ce sont des jugements du rédacteur, non vérifiés par un tiers.

## Empreintes des fichiers de `sources/` et des deux livrables

```
888e37e9fe91e34d962f0ce38d99d3a68f35cbcb205ff229ed7d6d5104c0adff  CLES_PRIORITAIRES.md
449c3f07ee3a09cb62024a3f71e7eecf8f2146d3f3302fbb63ac776e69ecc30c  PROCEDURE_RELECTURE.md
084559b200bb42af9e83fb36557dbba7809f8612fe1e5612b13fe97b639a3807  ./donnees/agreg.tsv
6ec825164f80beafe8f348ecef24260ff9a42d7a63826043557aa7f50d777f67  ./donnees/candidats_iconclass.tsv
4b448e8ac82225af51dfff7db4a9c2f99d9075c1e87e82bc7b743831d0570216  ./donnees/charge.tsv
b67d8a69981cfc7a1f78a4d623b8ccba2bbaf0d7596d1eb9fa0674310627bf97  ./donnees/cles_prioritaires.tsv
759bce8c64e8220efa09dd7e201da5e026a1e97c99f8e80a9070449540d783d9  ./donnees/couverture.txt
108d64a90606e9cc46ae3b0324974578737ea1be19eef57524a836322ef1d13b  ./donnees/couverture_gloutonne.txt
c5194e77fa37f3f3beffe7a388c5e4789c4847ef0f0901b2d968dec1ffceffcf  ./donnees/ecartees.tsv
2640d5916520797a8b85495dc9073541c3a94dedb86e5043d87f0c466f7e82cc  ./donnees/exemples_banc.tsv
dec2d6e9a7d096a08c6b426fad93d6e1c3a91083d82b395db233801e44b2e59a  ./donnees/freq_dev.tsv
0e9dc35e7023333ee8897ae69ea74258d26e8e909b1a5347389ec0c7e9e7e00f  ./donnees/nom_cles.tsv
0578a1e2b0495fc699beae774b0ba000bd6a0ce259a728b50599c349e545b58e  ./entrees_manuelles/familles.tsv
23e72a3e5ada2bb00de4fb38684f59733f7cdc2f53201ec2e827990cd5acc87a  ./entrees_manuelles/hypotheses_charge.tsv
88cd2d9d7e99c527f3a3553b934cd510b522a8ccaced1c08cb724a2e525fe770  ./entrees_manuelles/typologie_cles.tsv
98d9f2d42333eaa620ee390bdc3c356b5cad4388671bc805d8f2730ebec07d36  ./outils/agreger_cles.py
7d5be7ee3603c982f45e9b9e752cdbaec367f6c1fd476835f293c0d1eb5c94c4  ./outils/candidats_iconclass.py
4e77aa4d02ade144bef8a5c6a3e78c57ada226d9ecbbe1ebbb62958349f64eef  ./outils/charge.py
81a8f51af81a3968c2bccb4c5254a0e85b4b92e8884ea769fad162767f9cdc75  ./outils/couverture_gloutonne.py
77ae8d95996f366b15669a0400a4a2e8e0d0b360eac1429340cf318f8423fe6f  ./outils/exemples_banc.py
31260fce1241aeb233bc059520a4635cf2ed991db39399a826f2b5f77e9cf7de  ./outils/extraire_nom_cles.py
e37db81d85ab660610861f0ae606e3c737bf5dd744bd1f564e4ab0013cfef960  ./outils/frequences_banc.py
fb379dbaf263a3445d89b5dfacb92e0601a5f1b061f2f3eb2e724e56a76bb66b  ./outils/generer_cles_md.py
e0b4a201b0102b4a7499627bf983606f887f00c13d977c47a3917a59d2caac9f  ./outils/lancer.sh
f5c3c91bca7114afe28df8b19e3c6acd71633ff028a011d27edc87434722a558  ./outils/libelles_iconclass.py
9e774135a9193381f74b8c3d827aae526ccf3ea8a9df891e1a0b7e667d0721ec  ./outils/selectionner_cles.py
888f918b234f450cd527bf65ba6190eb34bdebae3f4e270e4b99792960426070  ./references_verifiees.tsv
4e6610003d63fc2280fe071734053890cfea0fb734276a973a98950415496884  ./requetes_web.md
```

Le MANIFESTE lui-même n'est pas empreint. Les empreintes des livrables valent au moment de l'écriture (17/12/2026) ; toute modification ultérieure les invalide.
