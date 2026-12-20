# Journal de la préparation de la contre-annotation humaine P1 et c5 (ajout seulement, jamais réécrit)

> **LA CONTRE-ANNOTATION HUMAINE N'EST PAS RÉALISÉE.** Ce journal consigne une préparation : populations gelées, tirage, feuilles,
> consignes. Aucun humain n'a annoté quoi que ce soit ; aucun taux d'erreur n'est mesuré ; la justesse des annotations reste
> **non mesurée** (docs/BILAN_NOYAU_0_4.md, D-6). Spécification : `docs/CONTRE_ANNOTATION_HUMAINE.md` (§ 3.4 : le journal est ajouté
> seulement). Les événements calculés (empreintes, graines, cellules, sommes des feuilles) sont aussi dans `tirage/journal_tirage.jsonl`
> et `tirage/journal_remise.jsonl`, qui sont régénérés à l'identique par `scripts/lancer.sh` ; les décisions et écarts sont ici.

## 2026-12-19 : entrée 1 — contexte et choix provisoires

**Décision de la propriétaire (19/12) :** « préparer le dispositif de contre-annotation humaine en commençant par P1 et c5 ». On prépare ;
personne n'annote. Rôle : ingénieur Python (outil de mesure indépendant du moteur : ARCHITECTURE_LANGAGES § 5, justification de
l'orchestrateur). Aucun fichier du dépôt ni de la branche de données n'est modifié ; les sources sont lues en lecture seule sous
`/home/user/donnees/campagnes_1912/sources_1412/`.

**Choix provisoires de l'orchestrateur (ce ne sont pas des décisions de la propriétaire ; ils restent à confirmer) :**

1. dispositif A (humain principal H1, second lecteur H2 ciblé, § 3.2) ;
2. tirage emboîté, 10 % ⊂ 15 % (§ 2.5) ;
3. plancher de 40 éléments pour c5 (option de CAH.Q3) ;
4. feuilles TSV (CAH.Q5, option a) ;
5. graine publique `cah-1912-p1-c5`, fixée par l'orchestrateur avant tout calcul (§ 2.4, point 2) ; le premier calcul de tirage a eu lieu après ;
6. pilote de 10 éléments par consigne, tiré dans le complément (§ 2.4, point 7).

**Comptes contrôlés contre le document (arrêt si écart) :** P1 915 = 823 accords complets + 92 adjudiqués ; c5 200 = 194 accords + 6 adjudiqués.
Les comptes correspondent. « Accord complet » de P1 = même réponse et même motif avant adjudication (recoupé avec la colonne `origine`
de `p1_final.json`) ; pour c5, accord = même réponse et même marque de spécificité (`accord_avec_specificite` : 98 + 96 = 194).

**Consignes gelées trouvées :** P1 `campagne/annot/{A,B}/CONSIGNES_P1.md` (identiques ; SHA-256 `21477fcd…01e1`, reproduit mot pour mot) ;
c5 `PROTOCOLE.md` (le bloc « Question et réponses », celui des en-têtes de feuilles des agents ; il n'existe pas d'autre consigne c5
séparée dans les sources). Empreintes : `tirage/empreintes_consignes_gelees.json`.

## 2026-12-19 : entrée 2 — choix de mise en œuvre à faire relire (la spécification est muette ou laisse un choix)

Ces choix sont **de mise en œuvre** ; ils ne changent ni la question posée à l'humain ni la population. Chacun est à relire par
l'orchestrateur ; aucun n'a été décidé par la propriétaire.

1. **Unité du tirage à deux degrés (CAH.Q14, point ouvert).** On retient la « grappe ∩ cellule » (§ 2.5) avec k = 3. Pour tenir l'emboîtement
   exactement, la séquence d'une cellule est fixée (unités rangées par clé de grappe ; dans chaque unité les 3 éléments de plus petite clé) et
   l'échantillon d'une fraction est le **préfixe** de longueur n_h(f) (la dernière unité peut être tronquée). Conséquence : π n'est pas exacte.
   La clé porte `pi_10`/`pi_15` (formule approchée du § 2.5 : (g_h/G_h) × min(k, m_g)/m_g, g_h = unités touchées) **et** `pi_sim_10`/`pi_sim_15`
   (fréquence d'inclusion sur 2 000 graines sans rapport avec le tirage publié). Écart moyen 0,006 à 0,012, maximum 0,03 à 0,034 (du même ordre que le
   bruit de simulation, 0,01) ; mais la formule s'écarte de la simulation de 8 à 12 % sur le poids moyen de certaines cellules de c5
   (`tirage/c5_effectifs.tsv`). **Laquelle des deux sert aux poids de l'analyse est à décider avec CAH.Q14.**
2. **Grappe.** P1 : le lemme français tel qu'écrit (majuscules comprises) ; un élément sans texte disponible est une grappe singleton.
   c5 : le texte (langue, fiche, type de texte) ; § 4.5 demande « la plus prudente » parmi texte et code : taille moyenne 200/165 = 1,21 pour le
   texte, 200/183 = 1,09 pour le code, donc le texte.
3. **Séparateur de hachage.** La spécification note « ‖ » ; on concatène avec le caractère U+001F. Les clés sont des SHA-256 en hexadécimal.
4. **Cellules et fusion (§ 2.3 : « fusionnée avec sa plus proche », sans définir la proximité).** Jamais de fusion entre statuts ni entre langues ;
   d'abord par l'étiquette (voisine dans l'ordre oui/non/indécidable de la spécification), puis par S1/S2, puis par les deux. Résultats :
   P1 : accord × indécidable (1 élément) fusionné avec accord × non. c5 : 5 fusions (adjudiqués de chaque langue ; accords S2 juste avec fausse
   en fr et en). Le détail est dans `tirage/journal_tirage.jsonl`. **Si la propriétaire préfère ne pas fusionner (cellule de 1 élément retenue
   avec certitude) ou une autre proximité, le tirage est à refaire.**
5. **Allocation.** n(f) = max(⌈f·N⌉, plancher) ; adjudiqués = min(⌈25 % × n⌉, disponibles) répartis proportionnellement à l'effectif de leur cellule
   (la spécification ne dit rien de leur répartition) ; accords proportionnels, au moins 3 par cellule. Plus forts restes, égalités par nom de cellule.
   Contrôle : l'allocation est monotone entre 10 % et 15 % (sinon arrêt).
6. **Complément de couverture (§ 2.4, point 6).** Variables disponibles : P1 la catégorie seulement (les 11 strates d'origine, la source et la
   polysémie ne sont pas dans les sources) ; c5 le genre du texte (« inconnu » pour 73 éléments : textes absents) et la division de tête de la
   notation (« catégorie du code » est interprétée ainsi). Aucune modalité de plus de 30 éléments n'est restée sans représentant : aucun
   complément n'a été ajouté.
7. **Test-retest (§ 3.2).** 10 % (arrondi au supérieur) des éléments à texte disponible de chaque groupe (cœur, extension) sont représentés dans le
   **dernier** lot du groupe, sous un autre `id_feuille`, parmi des éléments neufs ; l'original est dans un lot précédent. L'intervalle de 7 jours
   au moins se règle à la remise : **livrer le dernier lot d'un groupe au moins 7 jours après les lots précédents** (calendrier à la charge de
   l'orchestrateur). Les lots d'un groupe sont de tailles égales à un élément près (≤ 60 pour P1, ≤ 25 pour c5, § 6).
8. **Éléments sans texte.** Ils gardent un `id_feuille` réservé et un lot dans la clé mais n'ont pas de ligne de feuille (aucun texte inventé) ; ils
   ne sont jamais choisis pour le retest ni le pilote. P1 : 11 éléments en accord complet sans texte dans la copie locale (le `lot_04.md` de la série A
   et le `lot_01.md` de la série B manquent) ; 1 seul est tiré (cellule accord × non, extension à 15 %, `HP1-0124`). Les 2 adjudiqués concernés
   ont été retrouvés dans la feuille d'adjudication. c5 : 70 éléments en sans texte (positifs et négatifs ; `feuilles/en.json` retenu hors branche) ;
   12 sont tirés (`cle/c5_attente_texte.tsv`). Retrouver ces textes est un préalable à la mesure de c5 en.
9. **Pilote (§ 2.4, point 7).** Tiré dans le complément de l'échantillon à 15 %, parmi les éléments à texte disponible, par la même séquence par cellule avec la
   graine `cah-1912-p1-c5:pilote`, au moins 1 par cellule quand c'est possible. Pour c5, il ne reste aucun adjudiqué dans le complément (les 6 sont tirés).
10. **Écarts à l'annexe A.** (a) P1 : `synset_id` retiré (absent des feuilles gelées et identifiant d'origine) ; `synset_relation` ajouté (ligne « hyperonyme »
    ou « sens voisin » des feuilles gelées, que la consigne gelée demande de lire). (b) c5 : libellé en français suivi de « (en : …) » pour un texte français,
    libellé anglais seul pour un texte anglais (comme les feuilles gelées) ; ancêtres dans une seule colonne séparés par « > » ; les textes sont courts, donc
    en ligne (pas de fichier de renvoi) ; pas de colonne de spécificité (A.5 n'en a pas ; le texte gelé la demandait aux agents).
11. **Cadre des consignes.** `remarque` remplace la « justification d'une ligne » de la consigne gelée ; elle est **obligatoire** pour `indecidable`, un doute
    et une gêne, facultative autrement. Cela s'écarte de la consigne gelée (justification obligatoire partout) pour tenir le temps unitaire du § 7.1 ; à valider.
    L'outil de recherche Iconclass du § 5.5 n'est pas fourni et la consigne c5 ne l'autorise pas (le protocole gelé n'en prévoit aucun) : à décider.
12. **Population c5 : poids d'origine.** `cle/c5_cle_tirage.tsv` porte `poids_c5_origine` (effectif de la population de 69 541 + 18 714 couples sur le quota
    de langue × S × type de texte), calculé d'après `population_effectifs.json`, pour ramener à la population du codage libre ; il n'est pas utilisé par le tirage.

## 2026-12-19 : entrée 3 — exécution (tirage unique pour cette version de population)

Un seul tirage par campagne et par version de population ; aucun retirage. Valeurs (le journal régénéré `tirage/journal_tirage.jsonl` fait foi) :

| campagne | empreinte de population | graine effective |
|---|---|---|
| P1 | `sha256:dc1d2692…20ec` | `sha256:62f9935c…f4f3` |
| c5 | `sha256:efb8f2f8…308a` | `sha256:d241b7a0…795ba` |

Effectifs tirés : P1 92 (23 adjudiqués) à 10 %, 138 (35) à 15 % ; c5 40 (6) aux deux niveaux (plancher). Retest : P1 15 doublons, c5 3. Pilote : 10 + 10.
Contrôles mécaniques (`tirage/controle.md`) : 0 échec ; tests : `python3 -m pytest -q scripts/test_cah.py`. Sommes de contrôle : `SHA256SUMS`.

Rien n'a été remis à un annotateur : pas de lot de remise, pas de retour, pas de mesure.
