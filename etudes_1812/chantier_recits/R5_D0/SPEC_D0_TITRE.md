# Spécification : lot D0, partie titre (F-37 = Q-R1 (a), 18/12)

Branche `claude/r-d0-titre`, worktree `/home/user/oedipamaas-d0-wt`, base `origin/main` 16e54e6.

## Décision appliquée (registre, F-37)

Un texte de genre `titre` est la déclaration du titre de l'œuvre. Il n'entre pas dans le processus de figure. Aucune
assertion `affirme`/`represente` n'est tirée d'un titre (D15/I2 : un titre n'est pas une preuve de figuration). Le même
principe vaut pour le champ `titre` : c'est la condition S0 de l'étude d'architecture, « le processus de figure reçoit
`{id, description | texte, langue, genre, options}`, rien d'autre ».

## Constat de départ (audit R1-A, E1 ; étude contradictoire, O1)

- `texte_et_titre/3` (`oedipamaas/socle/oedipamaas.pl` ~1320) concatène « Titre. Description » et analyse le tout ;
  `dit_par_le_titre/3` requalifie en modalité `titre` ce que seul le titre dit.
- Avec `texte` + `genre: "titre"`, FinTitre = 0 : tout le titre devient une prémisse `affirme`/`represente`. Exemple :
  `{texte: "Le Sacrifice d'Isaac par Abraham", genre: "titre", langue: "fr"}` donne 6 codes `conditionnel` dont les
  preuves s'appuient sur `nom(v(p),['ABRAHAM'])` tiré du titre.
- Même avec le champ `titre`, le titre change la sortie de figure (analyse commune) : sur le banc de l'étude, des
  assertions tirées du titre et des statuts de codes changent entre « description » et « titre + description ».

## Comportement exigé, chemin du noyau (raisonneur `noyau`, commande publique et `--texte`)

R1. **Texte de figure.** Le texte soumis au lecteur et au noyau est : le champ `description` s'il est présent et non
    vide ; sinon le champ `texte`, **sauf** si le genre effectif du document est `titre`. Le champ `titre` n'en fait
    jamais partie. Le genre effectif est celui du document, ou le genre par défaut (`--genre`) s'il n'en a pas.
R2. **Déclaration de titre.** La déclaration de titre du document est : le champ `titre` s'il est présent et non vide ;
    sinon le champ `texte` si le genre effectif est `titre`. Si les deux existent (champ `titre` et `texte` de genre
    `titre`), la déclaration est le champ `titre` et le `texte` de genre `titre` n'est pas une description (R1) :
    signalez ce cas dans votre rapport, et choisissez la forme de sortie la moins surprenante (les deux chaînes, ou le
    champ `titre` seul), sans erreur.
R3. **Aucune analyse du titre** dans le processus de figure : ni lecture (UDPipe compris, y compris l'analyse par lot
    `analyse_de_langue/3`), ni assertion, ni requalification. `dit_par_le_titre/3` n'est plus appelé sur ce chemin
    (FinTitre vaut toujours 0). Aucune assertion de modalité `titre` ne peut apparaître sur ce chemin.
R4. **Sortie.** La déclaration est rendue telle quelle (chaîne d'entrée, espaces de bord retirés comme `champ/3`), sans
    analyse, dans un champ **additif** de la sortie du document, par exemple `"declarations": {"titre": "..."}`. Le
    champ est **absent** quand il n'y a pas de titre, pour que la sortie d'un document sans titre reste octet pour
    octet celle d'avant. Documentez le champ dans `docs/INTEGRATION_NOYAU.md` (schéma de sortie et ligne `genre`
    § 82). S'il existe un schéma JSON de la sortie ou un validateur qui refuserait un champ nouveau, mettez-le à jour
    de façon additive et dites-le.
R5. **Document sans texte de figure** (titre seul, ou `texte` de genre `titre` sans `description`) : ce n'est pas une
    erreur (l'entrée reste acceptée comme aujourd'hui). Aucun appel au lecteur ni au noyau. Aucun code. La sortie dit
    explicitement qu'aucune description n'a été analysée (un champ nommé, par exemple `"figure": "sans_description"`,
    ou l'équivalent le plus cohérent avec le schéma existant) et porte la déclaration (R4). Le document est `complet`
    (rien n'a été interrompu) ; aucune cause d'interruption. Pas de repli silencieux : le motif est écrit.
R6. **Équivalence.** Pour tout document : la sortie de figure de `{titre: T, description: D, ...}` est identique à celle
    de `{description: D, ...}` (mêmes codes, statuts, preuves, empreinte de graphe, `complet`, cause, phase), à
    l'exception du seul champ de déclaration (R4). De même `{texte: X, genre: "titre"}` et `{titre: X}`. Cela doit
    valoir en calcul complet **et** sous budget (borne d'inférences, déterministe). Sous délai (temps réel), l'égalité
    exacte n'est pas exigible ; R3 doit tenir.
R7. Toute empreinte d'entrée existante (par exemple un sha256 du texte analysé) porte désormais sur le texte de figure ;
    dites lesquelles changent et pour quels documents.

## Hors périmètre

- **Chemin historique** (`--raisonneur historique-t1t2`, `resultat_/4`, `echauffer_historique`) : baseline historique
  figée (décision du 28/11 et fusion #28). On n'y touche pas. Dites dans le rapport si ce chemin est atteignable par
  défaut depuis la commande publique (il ne doit pas l'être), et ce qu'il fait du genre `titre`.
  `tests/plunit/test_bout_en_bout.pl:54-56` (chemin historique) n'est ni modifié ni désactivé.
- Les autres genres non descriptifs (`notice`, `cartel`, `savant`, `inconnu`) : question Q-R2, non tranchée. Leur
  comportement ne change pas.
- Le récit rapporté dans une description (lot D-r), l'aspect, le canal documentaire (A⁻) : rien.
- `oedipamaas/socle/raisonnement.pl` est GELÉ.

## Invariants

- La sortie d'un document sans titre et de genre autre que `titre` est **octet pour octet** inchangée.
- Les tests existants passent tous, sans modification de leurs attentes, sauf un test du chemin du noyau qui attendrait
  explicitement l'ancien comportement du titre : dans ce cas, ne le modifiez pas, arrêtez-vous et remontez-le.
- Aucun test désactivé, aucune attente affaiblie.

---

## Amendement A1 (après la revue Opus du commit 140b492 ; revue : /home/user/scratch/semantic-auditor_d0/REVUE.md)

Décisions de l'orchestrateur (conventions existantes du dépôt, aucune décision nouvelle de la propriétaire) :

V1. **Version du protocole : 1.4.** `docs/INTEGRATION_NOYAU.md` § « Le protocole est versionné en semver » : un champ ajouté
    fait monter la version mineure ; c'est ce qu'ont fait la 1.1, la 1.2 et la 1.3. La commande écrit `"protocole": "1.4"`
    sur toutes les lignes ; 1.0 à 1.3 restent valides pour le validateur, chacune avec sa forme (schéma fermé : `declarations`
    et `figure` sont refusés hors 1.4) ; les cinq versions sont acceptées en entrée. La section « Protocole 1.4 (F-37) » de
    la doc dit aussi le changement de sens : `{texte, genre: "titre"}` donnait des codes et n'en donne plus.
    L'invariant « octet pour octet » devient : **identique hors le champ `protocole`** (et hors `couts_ms`, `versions.regles`).
V2. **Genre de lecture d'une description quand le document est de genre `titre`.** Le genre `titre` qualifie le champ
    `texte` ; il ne gouverne jamais la lecture d'une description. Une description d'un document de genre `titre` est lue
    avec le genre que le document aurait sans ce genre : le genre par défaut de la commande (`--genre`), ou `inconnu` si ce
    défaut est lui-même `titre`. Effet attendu : `{texte: X, genre: "titre", description: D}` a la même sortie de figure
    que `{titre: X, description: D}`, empreinte de graphe comprise (le graphe porte `doc(L, Genre)`).
V3. **Champ `titre` et `texte` de genre `titre` ensemble** : les deux chaînes sont rendues. `declarations.titre` = le champ
    `titre` ; `declarations.titre_texte` = le `texte` de genre `titre`, seulement s'il diffère après le retrait des espaces
    de bord. Le schéma reste fermé sur ces deux clés.

Corrections exigées :

C1. `--texte` avec un texte vide ou blanc : même refus que le lot (`texte_absent`), code de sortie non nul, comme 16e54e6.
    Plus généralement, le mode `--texte` ne doit accepter que ce que `lire_entree` accepte.
C2. Validateur : `figure` exige `declarations` ; `figure` est interdit sur une ligne en erreur ; `figure` exige des coûts
    nuls ; `declarations` est interdit sur une ligne d'erreur d'entrée (sans document).
C3. Manifeste : les documents `sans_description` sont comptés à part (un compteur nommé) et **exclus** des agrégats de coûts
    et de durées par phase. Documenter dans INTEGRATION_NOYAU.
C7. Doc : R7 corrigé. L'empreinte de graphe des preuves (`graphe(...)`) inclut le texte analysé et `doc(L, Genre)` : elle
    change pour tout document qui a un champ `titre` (le texte analysé n'inclut plus le titre). Le dire.
C8. Une ligne `sortie_non_conforme` d'un document qui a un titre garde sa déclaration (comme toute ligne d'un document valide).
C9. Doc : une phrase dit qu'un document `figure: "sans_description"` ne permet aucune inférence sur le sujet de l'œuvre :
    `complet` y est vrai par vacuité, l'absence de code n'est la preuve de rien.
C10. Repli silencieux antérieur : une valeur de `--raisonneur` autre que `noyau` et `historique-t1t2` est une erreur d'usage
    (aujourd'hui elle donne `noyau` sans le dire).

Hors correction (antérieur, noté) : `champ/3` ne retire pas `\r` alors que `texte_present` le fait. On ne le change pas dans
ce lot (cela changerait la sortie de documents sans titre) ; il est consigné comme défaut antérieur.

## Amendement A2 (18/12, après la seconde revue Opus ; décisions de l'orchestrateur)

- **A1-1, validateur.** Une ligne `figure: "sans_description"` (1.4) doit avoir :
  - `codes`, `sans_suffisante` et toute liste de codes calculés vides ;
  - aucune nécessaire interrompue ;
  - `omis` à zéro ;
  - `complet: true`.
  Sinon, la ligne est non conforme. Le manifeste borne `documents_sans_description` par `documents - erreurs`.
- **A1-2, projecteur 1.4 → 1.2.** Une ligne qui porte `figure` (donc `sans_description`) lève `ProjectionImpossible` : la 1.2 ne sait pas dire « rien n'a été lu ». Projeter un document complet sans code serait l'inférence interdite par C9. Une ligne avec `declarations` et une description se projette comme avant.
- **A1-3, test de flux.** `declarations` et `figure` sont retirés de la liste des différences permises du test de flux, car ces lots n'ont pas de titre. Leur apparition sur un document sans titre doit faire échouer le test.
- **A1-4, C10 annulé.** C10 reposait sur une lecture erronée. L'alias documenté `noyau-0.4` de `--raisonneur` est rétabli à l'identique de 16e54e6. Toute autre valeur reste une erreur d'usage, comme avant.
- **C1 restreint au noyau.** Avec `--raisonneur historique-t1t2`, un `--texte` blanc garde exactement le comportement de 16e54e6 (`erreur_historique`, code 0), car le chemin historique est gelé. `texte_absent` (code 1) ne vaut que pour le noyau.
