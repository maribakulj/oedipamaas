# L'intégration du noyau dans la commande publique : la spécification (version 0.2, 29/11)

**La décision de la propriétaire (28/11).** La coexistence de deux raisonneurs actifs est un défaut architectural
prioritaire. Elle a fixé ce qui suit :
- la commande publique appelle le noyau actuel par `codage.pl`, avec ses mécanismes de vérification et de
  certification ;
- l'intégration se prépare sans modifier les fondements sémantiques, et sans prétendre que le noyau est qualifié pour
  la production ;
- les fonctions de `raisonnement.pl` encore légitimement réutilisées sont séparées de l'ancien algorithme ;
- l'ancien raisonneur reste comme baseline historique, derrière des commandes explicitement identifiées comme telles ;
- l'API publique est indépendante du langage : un protocole JSON/JSONL versionné. Un client Python facultatif peut
  l'appeler, sans logique métier ;
- les dépendances sont distinguées par catégorie.

**L'instruction :** l'analyse du 28/11, `/home/user/donnees/integration_noyau/ANALYSE.md`, avec ses mesures et ses
options E1 à E10. Ce document les tranche, sous réserve de la propriétaire. Aucune règle du noyau n'est modifiée.

## 1. Ce que l'analyse a établi

1. **La commande publique** (`swipl oedipamaas/socle/commande.pl`) passe par `raisonnement:coder`, l'algorithme T1/T2.
   Le noyau n'est appelé que par des outils et des tests.
2. **Le noyau dépend lui-même de `raisonnement.pl`,** par K : `cle_de_nom` appelle `raisonnement:normaliser_nom`.
   Charger `codage` charge donc l'ancien raisonneur.
3. **Trois fonctions de `raisonnement.pl` sont légitimement réutilisées :** `normaliser_nom` (16 appels, aucun test
   dédié), `tete_mot_cle` et `sens_de_lieu`. Le reste est T1/T2, et T6 est du code mort.
4. **`charger_base` paie environ 4 s de `raisonnement:preparer` et 1,6 s de `morphologie`,** dont ni le lecteur ni le
   noyau n'ont besoin. Seize outils l'appellent.
5. **Le noyau ne rend aucun `etabli` aujourd'hui :** `familles_justifiees/1` n'est affirmé nulle part, et son meilleur
   statut est donc `etablissable`. Sa sortie est faite de termes Prolog, sans JSON de preuve.
6. **Des écarts de sens avec T1/T2 ont été mesurés sur dix textes inventés :**
   - `25F23(LION)` passe de « établi » à `conditionnel` ;
   - les négations ne laissent plus de trace ;
   - « Saint Jean » donne deux codes établissables ;
   - les candidats avec une cause disparaissent ;
   - 100 à 270 codes par texte ne tiennent qu'à leur condition nécessaire.
7. **Le coût :** une médiane d'environ 3 s par texte pour le noyau, contre environ 0 s pour T1/T2. Les cibles du cahier
   des charges (100 ms pour un titre, 2 s pour une page) ne sont pas atteintes.
8. **`pyproject.toml` décrit encore la version 0.2 :** `pip install` installe l'ancienne CLI Python. Stanza et `xlrd` n'y
   sont pas déclarés.
9. **Des défauts de la commande :**
   - un `id` manquant arrête tout le lot ;
   - les erreurs sont des chaînes sans code ;
   - une option inconnue lève une exception brute ;
   - le chemin de Stanza est codé en dur ;
   - `OEDIPAMAAS_REFONTE` change les sorties sans figurer dans `versions`.

## 2. Les étapes

**Étape 1 : séparer les fonctions réutilisées.** C'est une refactorisation sans changement de comportement.
- `normaliser_nom`, `tete_mot_cle` et `sens_de_lieu` passent dans un module neutre, `oedipamaas/socle/noms_propres.pl` (le nom `noms.pl` est déjà pris par l'ancien module des gabarits, qui reste tel quel), que
  `raisonnement.pl`, K et le noyau importent.
- Le noyau et `codage.pl` ne chargent plus `raisonnement.pl`. Un test le vérifie sur la vraie chaîne de chargement, et
  pas seulement sur un K de test.
- `charger_base` sépare ce dont le lecteur et le noyau ont besoin de ce que seul T1/T2 demande (`preparer`).
- **Critère d'acceptation :** tous les tests existants passent sans modification, et les sorties de la commande sont
  identiques à l'octet près sur les textes de l'analyse. Des tests dédiés couvrent `normaliser_nom` : aujourd'hui, aucun.

**Étape 2 : la commande sur le noyau, et la baseline historique.**
- `commande.pl` appelle `codage.pl` et le noyau.
- L'ancien chemin reste disponible sous un nom explicite : `commande_historique_t1t2.pl`, ou une option
  `--raisonneur historique-t1t2`. Sa sortie porte `"raisonneur": "historique-t1t2"` et `"qualification": "baseline
  historique"`.
- Les deux chemins écrivent le protocole du § 3.

**Étape 3 : les dépendances et la distribution.**
- `pyproject.toml` ne décrit plus la commande comme un paquet Python. Le moteur est distribué comme moteur Prolog (§ 4).
- Les extras Python sont nommés par catégorie, et la version 0.2 est marquée historique.

## 3. Le protocole JSON/JSONL, version 1.0

**Le protocole est indépendant du langage.** Il est spécifié ici et vérifié par un validateur de schéma écrit en Prolog.
Un client, en Python ou dans un autre langage, ne fait que l'écrire et le lire.

**L'entrée :** une ligne JSON par document.

| champ | statut | contenu |
|---|---|---|
| `protocole` | facultatif | `"1.0"` |
| `id` | obligatoire | une chaîne ou un entier |
| `texte`, ou `titre` et `description` | au moins un | le texte de figure est `description`, sinon `texte` (jamais `titre`) ; sur le chemin du noyau, un `texte` de genre `titre` et le champ `titre` sont des déclarations de titre, rendues telles quelles et jamais lues (F-37, voir « Protocole 1.4 » au § 3) |
| `langue` | facultatif | `"fr"` ou `"en"` |
| `genre` | facultatif | `titre`, `cartel`, `notice`, `description`, `savant` ou `inconnu`. Sur le chemin du noyau, le genre `titre` dit que `texte` est le titre de l'œuvre, non sa description (F-37) |
| `options` | facultatif | `{"budget": n, "delai_ms": n, "diagnostic": bool}` |

Une ligne fautive donne une ligne de sortie `erreur` pour ce document ; elle n'arrête pas le lot. **C'est E5 et le
défaut 9.**

**La sortie :** une ligne JSON par document, dans l'ordre de l'entrée.

```json
{"protocole": "1.0", "document": "…",
 "raisonneur": "noyau-0.3",
 "qualification": "noyau 0.3, non qualifié pour la production ; aucune famille justifiée",
 "versions": {"moteur": "…", "noyau": "…", "regles": "…", "base": "…", "k": "…", "analyseur": "…",
              "reglages": {"refonte": false, "genre_par_defaut": "inconnu", "surete": [], "budget": 300000, "delai_ms": null}},
 "complet": true,
 "codes": [{"notation": "25F23(LION)",
            "satisfaction": {"statut": "conditionnel",
                             "preuves": [{"referents": {"…": "…"}, "belnap": "V",
                                          "derivation": {"positive": true, "negative": false},
                                          "certification": {"positive": false, "negative": false},
                                          "terme": "…"}]},
            "compilation": {"statut": "compilee", "raisons": []},
            "qualification": {"k": "…", "famille_justifiee": false, "connaissances_non_attestees": [], "connaissances_contestees": []},
            "exploitabilite": {"exploitable": false, "raison": "conditionnel"},
            "hypotheses": [{"nature": "…", "contenu": "…"}],
            "complet": true,
            "raisons_non_etablissement": [{"code": "hypothese_requise", "disponible": true, "detail": {"hypotheses": ["…"]}}]}],
 "ecartes": [{"notation": "…", "portee": "substitution", "referents": {"…": "…"}, "fondements": ["…"]}],
 "diagnostic": null,
 "couts_ms": {"lecture": 0, "compilation": 0, "indexation": 0, "raisonnement": 0, "verification": 0},
 "erreur": null}
```

**La forme fait foi** (précisions du 29/11, sur les doutes des tests) :
- **`statut`** est dans `satisfaction`, et **`exploitable`** dans `exploitabilite`. Il n'y a ni `statut` ni `exploitable` au
  niveau du code ;
- **le validateur** est `protocole:valider_sortie(+Dict, -Erreurs)`. Il rend une liste vide si le document est conforme,
  sinon une liste de `erreur(Champ, Message)`, où `Champ` est le chemin du champ en cause (par exemple
  `'codes/1/satisfaction/statut'`). Il contrôle :
  - la présence et le type de chaque champ de l'exemple ;
  - les vocabulaires : les statuts du noyau, les statuts de compilation, les raisonneurs, les codes de raison et les
    natures d'hypothèses ;
  - les règles de cohérence : un `conditionnel` ou un document incomplet n'est jamais exploitable ; un code
    `complet: false` ou une raison `budget_interrompu` rend le document `complet: false` ; une raison de T1/T2 a
    toujours `disponible: false` ; une raison disponible a un `detail` ; une réfutation a une portée non vide ;
- **les chemins** comptent les éléments d'une liste à partir de 1 : `codes/1` est le premier code ;
- **les règles de cohérence, complètes** (deuxième précision, 29/11) :
  - **un code `etabli`** remplit trois conditions : au moins une preuve dont la certification positive est vraie, aucune
    hypothèse, et `qualification.famille_justifiee` vraie. C'est l'invariant I3 du noyau, « établi ⇒ famille
    justifiée ». Sinon, l'erreur nomme `codes/N/satisfaction/statut`. Le noyau 0.3 n'affirme aucune famille justifiée :
    il met `famille_justifiee` à faux partout, et aucun de ses codes ne peut donc être `etabli` ;
  - **un code n'est `exploitable`** que s'il réunit trois conditions : il est `etabli`, il est complet, et sa compilation
    est `compilee`. Avec le noyau 0.3, qui ne rend aucun `etabli`, aucun code n'est donc exploitable : c'est attendu.
    Avec le noyau 0.4, trois raisons s'y ajoutent (arbitrages de la propriétaire du 19/12, Q-A2 (a) et Q-A4 (a), et du 20/12, QB5-1 (a) ; ordre : « K d'essai »,
    « hypothèse non attestée », « alias réfuté », « clôture postulée », « K en mode attestees_seules », puis « compilation partielle », « code incomplet », « document incomplet »). Le code reste
    rendu en entier (statut, preuves, `qualification.postulats`) ; il n'est pas `certifie` (`certifie` ⇔ `exploitable`, `docs/USAGES_SORTIE.md`) :
    - **« alias réfuté »** (C_E ; décision de la propriétaire du 20/12, registre de décisions, section XIV ; `docs/USAGES_SORTIE.md` pour les trois
      formes et pour ce que la raison n'affirme pas) : un code `etabli` sans hypothèse dont aucune preuve rendue ne tient sans les alias réfutés de
      K (le vérificateur la rejette sous K⁻ pour la seule raison `incompatibilites`). Elle vient **avant** « clôture postulée » (elle reste visible
      avec les K à clôtures postulées). Le raccord : `oedipamaas.pl` note, pour chaque preuve sans hypothèse acceptée sous K quand K a des alias
      réfutés, un second verdict du vérificateur sous K⁻ (`verdict_preuve_moins/2`, hors de l'enveloppe des verdicts, sans écraser le verdict sous K,
      soumis à l'échéance comme les autres : passée, `non_verifie` ; une erreur `error(_, _)` en construisant K⁻ ou sous K⁻ donne aussi `non_verifie`, avec un avertissement : jamais un document en erreur pour ces erreurs de construction de K⁻ et du vérificateur sous K⁻ ; ni `soft(_)` ni l'échéance dure ne sont rattrapés ; en revanche une K invalide (INV-K1, par exemple un `alias/2` sans fondement) lève son erreur dans le calcul des alias réfutés, comme pour toute K invalide : le document est en erreur, aucun code n'est rendu exploitable ; un `alias/2` importé par K d'un autre module est traité comme défini dans K) ; `sortie_noyau:codes_vers_json/5` accepte `reglage(B, D, E, Vs, VsMoins)` en plus
      de `reglage/3` et `/4` (VsMoins = []), et `exploitabilite/12` ajoute l'argument de qualification C_E (`/11` délègue avec `aucun`). Aucun champ
      nouveau dans le protocole 1.3. Sur un K valide (INV-K1) sans alias réfuté : aucun effet, sortie identique octet pour octet ;
    - **« clôture postulée »** : une preuve du code emploie un `exhaustif(_)` (de désignation ou lexical) fondé par un postulat. Les postulats
      d'inclusion, de `distincts` et d'`alias` n'y comptent pas. **Conséquence :** avec `--k-convention d30` (K historique), dont les clôtures
      sont déclarées par le postulat `convention:d30_inventaire_clos`, aucun code n'est exploitable (F-1 : pas de clôture générale
      conventionnelle) ;
    - **« K en mode attestees_seules : information incertaine masquée (vérification en mode complet requise) »** : le mode se lit par
      `K:mode/1` ou, à défaut, dans la version de K ; un K sans mode déclaré n'est pas concerné ; le K de production est en `complet` ;
  - **tout code non établi** porte les quatre raisons de T1/T2 (`modalite`, `alternative`, `portee`, `ambigu`), avec
    `disponible: false`. Les raisons que fournit le noyau (`sans_suffisante`, `appui_manquant`, `hypothese_requise`,
    `contradiction`, `non_certifiable`, `refutation_locale`, `budget_interrompu`, `compilation_partielle`) ont toujours
    `disponible: true` quand elles figurent ;
  - **un code `complet: false`** porte la raison `budget_interrompu` ;
  - **un code `conditionnel`** porte la raison `hypothese_requise` ;
  - **`ecartes`** liste toutes les réfutations certifiées que rend le noyau, chacune avec sa portée et ses fondements,
    quel que soit le statut de la notation dans `codes`. **Postulats des réfutations** (arbitrages du 19/12, Q-A3 (a)) : quand une réfutation
    repose sur une distinction documentaire, ses `fondements` portent, après ceux du noyau, une chaîne `postulat(P)` par postulat des faits dont
    dépend la contrainte `meme` réfutée (les faits de B1, `docs/NOYAU_0_4.md`, § 6 et § 7), triée, sans doublon ; la même liste figure dans le
    détail de la raison `refutation_locale`. Une réfutation sans postulat reste écrite à l'identique. **Limite :** seuls les postulats des
    distinctions documentaires sont affichés ; les autres fondements (`auteur`, `cite(S)`, `texte`, négation d'un atome) n'en ont aucun. Le
    schéma est inchangé (liste de chaînes) ;
  - **les natures d'hypothèses** sont celles du noyau 0.3 : `sens_suppose`, `distinction_supposee` et
    `negation_autre_sens` ;
  - **les codes d'erreur d'entrée** sont `id_manquant`, `id_invalide`, `texte_absent`, `champ_invalide`,
    `protocole_inconnu` et `ligne_illisible` ;
- **les règles ajoutées après la revue de sûreté** (troisième précision, 29/11) :
  - **le schéma est fermé.** Tout champ hors de la forme est refusé, au niveau du document comme du code : par exemple
    un `statut` ou un `exploitable` au niveau du code, ou un `etablis` ou un `contredits` dans un document du noyau ;
  - **un document sans erreur** a `complet`, `qualification` et `raisonneur` non nuls ;
  - **un document en erreur** n'a aucun code ;
  - **une preuve à certification positive vraie** a une dérivation positive vraie et la valeur `V` ;
  - **un `conditionnel`** a une certification positive fausse dans chaque preuve, et des hypothèses non vides ;
  - **un `etabli`** a une compilation `compilee` ;
  - **chaque preuve garde ses propres hypothèses** (`preuves[].hypotheses`), en plus de leur réunion au niveau du code ;
- **le délai et le budget s'appliquent aux deux chemins :** sur la baseline aussi, un délai dépassé donne
  `delai_depasse` et `complet: false`. Aucun `catch` ne doit avaler l'interruption : une exception inattendue dans la
  traduction donne `erreur_interne`, jamais une valeur par défaut ;
- **le manifeste compte comme incomplet** tout document interrompu, par le budget ou par le délai *(en 1.3 : au sens décisionnel ; les
  documents dont seule une condition nécessaire est interrompue sont comptés à part, `incomplets_diagnostiques`)* ;
- **le code de sortie** vaut 1 dès qu'un document est en `sortie_non_conforme` ou en `erreur_interne`, en mode
  `--texte` comme en lot ;
- **`ecartes`** ne contient, avec le noyau 0.3, que les réfutations des conditions suffisantes, parce que `codage.pl` ne
  rend pas les autres. C'est une limite déclarée du noyau 0.3, signalée dans `qualification` ;
- **un document interrompu** est un document dont `complet` vaut faux *(en 1.3 : complet au sens décisionnel ; voir « Protocole 1.3 »)* ;
- **`couts_ms`** donne les cinq phases du document. `chargement` n'est que dans le manifeste du lot, à
  `couts_ms.chargement` ;
- **une entrée fautive** donne une sortie avec `erreur` pour ce document : un `id` absent, nul ou objet, une ligne qui
  n'est pas du JSON, un texte absent, une langue, un genre ou un protocole inconnus. `erreur` vaut
  `{"code": "…", "champ": "…", "message": "…"}`. Les autres champs du document sont alors absents ou nuls, et le
  validateur l'accepte ainsi : seuls `protocole`, `document` et `erreur` y sont exigés.
- **une analyse mal formée** est refusée à l'entrée du lecteur (`interpretation:jetons/2`), sous toute option, par une erreur au contexte clos : le document est en erreur (la commande y met le code
  `erreur_interne` et le terme d'erreur, qui est clos, comme message), le lot continue.
  - **une analyse cyclique** (une tête qui est le jeton lui-même, deux jetons qui se désignent l'un l'autre) : `error(arbre_de_dependances_cyclique(S, I), context(interpretation:jetons/2, 'cycle de
    têtes'))`. Sans ce refus, la remontée des têtes (ancrage v1 ou v2) **pouvait** boucler ou déborder la pile, mais beaucoup d'analyses cycliques terminaient (91 sur 150 analyses aléatoires dans la
    revue de la PR 74) : elles sont **toutes** refusées désormais, y compris celles qui auraient donné une sortie.
  - **deux jetons d'une même phrase de même identifiant** : `error(analyse_jetons_en_double(S, I), context(interpretation:jetons/2, 'identifiants en double'))` (la tête d'un identifiant n'est alors plus
    définie, et un cycle pouvait échapper au contrôle). Un CoNLL-U valide a des identifiants uniques.
  - Le contrôle est **linéaire** en nombre de jetons (marquage des jetons dont la remontée a abouti ; une chaîne de 2 000 jetons coûte quelques millisecondes). Une analyse à plusieurs racines ou une
    tête qui désigne un jeton absent n'est pas un cycle : elle n'est pas refusée, et sa lecture ne change pas. Aucune analyse réelle observée n'est mal formée.
- **les règles ajoutées après la revue de code** (quatrième précision, 29/11). Elles remplacent la troisième là où
  elles la contredisent.
  - **Le délai a deux niveaux.**
    - **`delai_ms`** est transmis au noyau par son option `temps(S)`. Un document dont le calcul est interrompu garde ce
      qu'il a calculé : `complet` vaut faux, chaque code garde son propre `complet`, et `erreur` est nul. C'est E5.
    - **La garde dure** vaut le double de `delai_ms` plus 5 000 ms. C'est une limite de temps réel, autour du lecteur et
      du noyau. Si elle est atteinte, rien d'exploitable n'est sûr. Le document est alors en erreur `delai_depasse`, sans
      codes, et il est compté parmi les incomplets du manifeste comme parmi les erreurs.
    - **Le document dit pourquoi il est incomplet,** par le champ `interruption` : nul, ou
      `{"cause": "delai" | "budget", "phase": "lecture" | "compilation" | "satisfaction" | "verification" | "traduction"}`.
      Un document interrompu pendant la lecture a une liste `codes` vide et `complet` faux.
    - **La garde est vérifiée.** Un test mesure qu'un document qui ne finirait pas sans elle s'arrête avant la garde, plus
      une seconde. Si le noyau retient l'interruption, par exemple avec un `catch` qui avale `time_limit_exceeded`,
      l'endroit est localisé et rapporté. Le noyau n'est pas modifié sans autorisation.
  - **La garde par document** (27/12) : une exception levée hors du calcul d'un document, ou l'impossibilité d'établir sa
    ligne, met ce seul document en `erreur_interne`, et le lot continue, en série comme en parallèle. Comme les autres
    `erreur_interne` du noyau, sa ligne porte les langues du document et la déclaration de son titre
    (`docs/AUTOCHARGEMENT_DELAI.md`).
  - **Sur la baseline historique,** qui ne rend rien de partiel, `delai_ms` est une interruption dure : à l'expiration,
    le document est en erreur `delai_depasse`, sans codes. Pour `delai_depasse`, `erreur.champ` est nul.
  - **Un document complet** a `interruption` nul. Un code `incomplet` n'a jamais `complet` vrai. Un code
    `rejete_par_le_verificateur` a au moins une preuve.
  - **Le code de sortie** se calcule par un prédicat de la commande, qui est testé directement. Aucun crochet d'injection de
    panne n'est ajouté au code de production.
  - **Les valeurs par défaut :** `delai_ms` vaut 30 000 et le budget 300 000 appuis par requête. Les deux figurent dans
    `versions.reglages`. Aucune valeur par défaut n'est « sans borne ».
  - **Les codes d'erreur forment deux listes fermées.**
    - **À l'entrée :** `id_manquant`, `id_invalide`, `texte_absent`, `champ_invalide`, `protocole_inconnu` et
      `ligne_illisible`. Une langue, un genre ou une option invalides donnent `champ_invalide`, avec `champ` valant
      `langue`, `genre` ou `options.<clé>`. Un `id` vide (`""`) est `id_invalide`.
    - **Au traitement :** `analyse_impossible`, `assertions_invalides`, `delai_depasse`, `erreur_historique`,
      `erreur_interne` et `sortie_non_conforme`.
    - Le validateur refuse tout autre code, et les tests vérifient le code, pas seulement le champ.
  - **Une ligne vide ou faite d'espaces** n'est pas un document. Elle ne donne aucune ligne de sortie, et le manifeste la
    compte dans `lignes_vides`.
  - **La sortie d'un document ne dépend pas du lot** sur le chemin du noyau. Le même document, seul ou à n'importe quelle
    place d'un lot, donne la même sortie, empreintes comprises.
    - Un test le vérifie en comparant chaque document seul à sa sortie dans un lot mélangé.
    - Un état qui fuit d'un document à l'autre (compteur, `assert`, `gensym`) est corrigé dans la commande ou dans le
      lecteur. S'il est dans le noyau, il est localisé et rapporté.
    - La baseline historique garde sa dépendance au lot, déclarée comme défaut connu et figé.
  - **Ce que le noyau 0.3 ne sait pas dire est indisponible, et non vide.** `connaissances_non_attestees` et
    `connaissances_contestees` valent `null` avec le noyau 0.3, et non `[]`, puisqu'un `sens_suppose` peut reposer sur une
    connaissance non attestée.
  - **Les preuves d'un code `rejete_par_le_verificateur`** sont restituées comme les autres, avec leur certification.
  - **`satisfaction.necessaire`** (booléen : la condition nécessaire est satisfaite) fait partie du schéma, comme les
    réglages `budget`, `delai_ms` et `garde_ms`.
  - **`satisfaction.necessaire`** vaut `null` quand la requête n'a pas de condition nécessaire : c'est sans objet, et ce
    n'est pas un échec.
  - **Le délai doux passe par une enveloppe,** faute d'autre chemin sans modifier le noyau. *(Remplacé le 06/12 par la
    sixième précision : le délai est transmis au noyau. Ce paragraphe garde l'état de la 4e précision.)* `codage:coder/5` ne transmet
    pas `temps(S)` à `satisfaire_lot/5`, qui ne l'honore pas. Une enveloppe sur `satisfaction:resoudre_une/5` rend, une
    fois le délai passé, le résultat que le noyau rend lui-même pour `temps(S)` dépassé :
    `resultat(incomplet, [temps_depasse], incomplet)`.
    - Ce choix est provisoire. Il est soumis à une revue de sûreté, et `versions.reglages` le déclare.
    - L'autre voie est que `codage.pl` transmette `temps(S)` et que `satisfaire_lot/5` l'honore. C'est une modification
      du noyau, qui attend l'autorisation de la propriétaire.
    - La vérification n'est jamais interrompue par le délai doux : seule la garde l'arrête.
  - **La phase `compilation` de `couts_ms`** est mesurée, et non calculée comme un reste. Un reste éventuel s'appelle
    `autres`.
  - **Le validateur contrôle aussi :**
    - le champ `historique` de la baseline (la présence et le type) ;
    - des `fondements` non vides pour toute réfutation de `ecartes`.
- **les règles ajoutées après la contre-revue de sûreté** (cinquième précision, 29/11). Elles remplacent les précédentes là
  où elles divergent.
  - **`satisfaction.necessaire` a trois valeurs :**
    - `true` : la condition nécessaire est établie, avec ou sans hypothèses ;
    - `false` : elle n'est pas établie au terme d'un calcul **complet**. C'est un non-établissement, pas une réfutation ;
    - `null` : la requête n'a pas de condition nécessaire, ou son calcul est `incomplet`.

    Un calcul interrompu ne donne jamais `false` (D32 : une absence d'établissement n'est pas une réfutation).
    *(Précisé en 1.3, F-27 : `null` ne dit plus à la fois « aucune », « calcul interrompu » et « mal formée » ; `necessaire_etat` les
    distingue. Un code `incomplet` dit désormais sa nécessaire d'après son propre calcul. Voir « Protocole 1.3 ».)*
  - **Chaque preuve porte le verdict du vérificateur :** `verificateur` vaut `accepte`, `rejete` ou `non_verifie`.
    - `certification.positive: true` exige `verificateur: accepte`.
    - Une preuve rejetée a `certification.positive: false`, et elle reste restituée avec son verdict.
    - Un code `rejete_par_le_verificateur` a au moins une preuve dont le verdict n'est pas `accepte`. Le verdict est noté
      par une enveloppe autour de `verificateur:verifier/5`, qui ne change aucun résultat : la revue de sûreté l'a vérifié
      sur 1 283 codes, empreintes comprises. Il n'est jamais déduit du statut.
  - **Les preuves d'un code** sont celles de sa dérivation positive. Une réfutation pour une substitution va dans `ecartes`,
    jamais dans les `preuves` d'un code (L6) : un code dont une preuve a `certification.negative: true` est non conforme.
  - **Dans `ecartes`,** la portée vaut `substitution` avec le noyau 0.3. Le noyau n'a pas de réfutation de la notation
    (D31). Une autre portée est non conforme.
  - **Un code apparaît une seule fois** par document (E6). Un doublon est non conforme.
  - **Le délai de la baseline** se contrôle aussi après coup, dans la commande : si le temps écoulé dépasse `delai_ms`, le
    document est `delai_depasse`, sans codes.
    - La baseline figée avale l'interruption à un endroit localisé : `raisonnement:nom_de_lieu/1`,
      `catch(_, _, fail)`. Elle n'est pas modifiée.
    - Ce défaut est déclaré dans `qualification` de la baseline.
  - **Un document interrompu** a `null`, et non `[]`, pour toute liste qu'il n'a pas pu calculer (`ecartes`,
    `diagnostic.sans_suffisante`).
  - **La sortie d'un document interrompu dépend du temps,** donc de la machine et du lot. L'indépendance au lot ne vaut que
    pour les documents complets. `complet: false` le signale déjà, et `qualification` le dit.
  - **`versions.reglages`** déclare le délai doux par enveloppe : `delai_doux: enveloppe_resoudre_une`. `qualification`
    signale la limite de `ecartes` du noyau 0.3. *(Depuis le 06/12, la valeur est `noyau` : sixième précision.)*
  - **Le validateur refuse** un `delai_depasse` dont `champ` n'est pas nul.
  - **Une requête mal formée interrompue** garde son erreur de compilation. L'enveloppe ne la masque pas en `incomplet`.
    *(Depuis le 06/12, c'est le noyau qui la rend telle quelle, sans l'enveloppe.)*
  - **Le chemin du noyau ne charge pas `raisonnement.pl`.** Seul le chemin historique le charge.
  - **Le README et le message d'usage** suivent les options réelles : `--delai-ms`, et non la clé interne.

- **le délai doux transmis au noyau** (sixième précision, 06/12). Elle remplace l'enveloppe de la quatrième précision, avec
  l'autorisation de la propriétaire : « je t'autorise à modifier le noyau pour lui transmettre explicitement le délai,
  plutôt que de conserver l'enveloppe provisoire. Préserve les garanties relatives aux calculs interrompus et aux preuves
  partielles. »
  - **L'échéance est absolue.** La commande fixe l'échéance du document une fois, au début du document (début + `delai_ms`),
    et la passe à `codage:coder/5` par l'option `echeance(T)` (`T` : un instant de `get_time/1`, en secondes). `coder/5` la
    transmet à `satisfaire_lot/5` (et à `satisfaire/5`, qui honore aussi `echeance(T)`). Ce n'est pas une durée relative
    recalculée à chaque requête : toutes les requêtes du document partagent la même échéance.
  - **Le contrôle est coopératif.** Le noyau compare l'heure à l'échéance aux points où il consomme le budget (chaque appui
    examiné) et au début de chaque requête. Il n'y a pas de `call_with_time_limit` dans le noyau pour l'échéance. À échéance
    donnée, le calcul est déterministe ; seul l'instant où il s'arrête dépend de la machine. Le budget garde sa règle.
  - **Le résultat d'une requête interrompue** est celui que le noyau rendait déjà pour `temps(S)` dépassé :
    `resultat(incomplet, [temps_depasse], incomplet)`, même si une solution certifiable vraie avait été trouvée (voir NOYAU
    § 4.5 pour la différence avec le budget). Une requête mal formée garde son erreur de compilation (`mal_formee` dans le
    lot), un graphe invalide son erreur : l'échéance ne les masque pas.
  - **Les garanties sont inchangées.** Un code dont le calcul est interrompu n'a jamais de conclusion négative ni
    `etablie_sous_hypotheses` (D32), et son `satisfaction.necessaire` vaut `null`
    *(en 1.3 : la nécessaire d'un code dont seule la suffisante est interrompue se dit d'après son propre calcul ; elle ne vaut `null` que si
    c'est sa propre requête qui est interrompue sans conclusion)*. Une preuve rendue avant l'échéance est
    complète et passe par le vérificateur comme avant ; un calcul interrompu ne rend jamais de preuve partielle. La
    vérification n'est jamais interrompue par le délai doux : seule la garde l'arrête.
  - **Sans délai, la sortie ne change pas** : à `delai_ms` grand, les sorties sont identiques octet pour octet à celles de
    l'enveloppe (hors `versions.regles`, empreinte des sources, et `versions.reglages.delai_doux`, `noyau` au lieu de
    `enveloppe_resoudre_une`, ainsi que `couts_ms`).
  - **`versions.reglages.delai_doux`** vaut `noyau` pour le noyau, `aucun` pour la baseline. L'ancienne valeur
    `enveloppe_resoudre_une` n'est plus du vocabulaire du validateur (`protocole.pl`).
  - **L'enveloppe de mesure et celle du verdict** (`satisfaire_lot/5` pour les coûts, `verifier/5` pour le verdict) restent.
    La commande lit seulement les résultats de `satisfaire_lot/5` pour dire quelles notations le délai a interrompues
    (`budget_interrompu` avec `delai_ms`, plutôt que `budget`).
  - **Ce que la 6e précision ne change pas** : la phase avant la satisfaction (lecture, compilation) reste interrompue par le
    délai de la commande, et la garde dure vaut toujours 2 * `delai_ms` + 5 000 ms.
  - **La limite du contrôle coopératif :** l'arrêt n'a lieu qu'à un point de contrôle. Un calcul qui passerait longtemps sans
    examiner d'appui ne s'arrête qu'à la garde. Les mesures sont dans la synthèse de la modification.

**Les choix, avec l'option de l'analyse qu'ils retiennent :**

| | choix | raison |
|---|---|---|
| **E1** | (b) : **une liste unique `codes`,** dont le `statut` est celui du noyau, tel quel (`etabli`, `etablissable`, `candidat`, `conditionnel`…). Plus de liste `etablis` | on ne renomme aucun statut. L'option (d) est exclue : elle compterait `etablissable` comme établi et contredirait I3 (« établi ⇒ famille justifiée »). Le changement de forme est une version majeure du protocole |
| **E2** | (c) : **les réfutations dans `ecartes`,** avec leur portée (la substitution) et leurs fondements. Plus de `contredits` | le noyau n'a pas de statut « notation contredite » (D31). Une réfutation pour des référents ne réfute pas la notation (L6) |
| **E3** | `conditionnel` est émis avec `"exploitable": false` | rien n'est caché, et le drapeau porte la consigne « ne pas exploiter automatiquement » |
| **E4** | `sans_suffisante` ne figure que dans `diagnostic`, et seulement si l'option le demande | ce ne sont pas des candidats |
| **E5** | `complet` par document et par code. Un budget et un délai explicites ; leurs valeurs par défaut sont dans `versions.reglages`. Un document interrompu n'est jamais présenté comme complet | PLAN C10 |
| **E6** | un élément par notation, avec la liste de ses preuves par référents. La réduction aux codes les plus précis est une présentation à part, absente de la version 1.0 | I11 |
| **E7** | la raison d'un non-établissement n'est pas restituée en 1.0 | la recalculer serait une logique hors du noyau, et étendre le noyau sort du périmètre. **C'est une perte mesurée par rapport à T1/T2,** à documenter |
| **E8** | les corrections propres à T1/T2 (lieu, récit biblique, titre de saint, ordres) ne sont pas reprises | elles relèvent de la compilation des requêtes ou de K. Les écarts sont mesurés contre la baseline (§ 5) |
| **E9** | le champ `qualification` est obligatoire | le noyau n'est pas qualifié pour la production |
| **E10** | `versions.reglages` porte tout réglage qui change la sortie, dont `OEDIPAMAAS_REFONTE`. Le chemin de Stanza devient une option ou une variable documentée, jamais une valeur codée en dur | la reproductibilité |

**Les décisions de la propriétaire du 29/11 :**
- l'étape 1 est validée, et l'étape 2 autorisée ;
- la liste unique `codes` et la séparation des réfutations sont validées ;
- le protocole distingue quatre dimensions, et garde les hypothèses, les preuves, la portée des réfutations et la
  complétude ;
- les raisons de non-établissement ont un schéma ;
- l'ancien chemin reste une baseline historique explicite. Le noyau devient la voie principale expérimentale, sans se
  dire qualifié pour la production ;
- un test de bout en bout tourne sur la vraie base, et les coûts sont mesurés par phase.

**Les quatre dimensions d'un code**, qui ne se confondent jamais :

| champ | dimension | valeurs |
|---|---|---|
| `satisfaction` | **la satisfaction logique** (le noyau) | `statut` du noyau tel quel (`etabli`, `etablissable`, `candidat`, `conditionnel`…) ; pour chaque preuve, la valeur de Belnap, `derivation` (D⁺ et D⁻) et `certification` (C⁺ et C⁻), séparées |
| `compilation` | **la qualité de compilation** de la requête de la notation | `compilee`, `partielle` ou `non_prise_en_charge`, avec les raisons du compilateur ; une requête partielle ne peut rien établir de connexe |
| `qualification` | **la qualification scientifique** du chemin qui a produit le résultat | au niveau du document : `noyau-0.3, non qualifié pour la production` ; la version de K et ses statuts de qualification utilisés ; au niveau du code, les connaissances `proposée` ou `contestée` qui fondent ses hypothèses |
| `exploitabilite` | **l'exploitabilité documentaire** : peut-on retenir ce code pour une notice ? | `exploitable` (booléen) et la `raison`. Un `conditionnel`, un code sous une hypothèse non attestée ou contestée, une compilation partielle ou un document incomplet ne sont jamais exploitables automatiquement |

**Les raisons de non-établissement** (`raisons_non_etablissement`), une liste par code.

```json
{"code": "appui_manquant", "disponible": true, "detail": {"atomes": ["…"]}}
{"code": "modalite", "disponible": false, "detail": "non fournie par le noyau 0.3"}
```

- **Les raisons que le noyau fournit,** restituées telles quelles :
  - `sans_suffisante` (aucune condition suffisante satisfaite) ;
  - `appui_manquant`, avec les atomes sans appui ;
  - `hypothese_requise`, avec la nature et le contenu des hypothèses ;
  - `contradiction` (une substitution B) ;
  - `non_certifiable`, avec l'appui négatif connu ;
  - `refutation_locale`, avec σ et fondements (`LANGAGE_REFERENCE.md`, § 3.13, D1) ;
  - `budget_interrompu` ;
  - `compilation_partielle`.
- **Les raisons que T1/T2 donnait et que le noyau ne fournit pas** sont signalées avec `"disponible": false` : `modalite`,
  `alternative`, `portee` et `ambigu`.
- **Aucune raison n'est reconstruite** par un nouveau raisonneur heuristique, ni dans la commande, ni dans un client.

**Les coûts, par phase,** dans `couts_ms` pour chaque document et en agrégat dans le manifeste du lot :
- `lecture` : l'analyseur et le lecteur C7 ;
- `compilation` : les requêtes ;
- `indexation` : celle du document par le noyau ;
- `raisonnement` : la satisfaction ;
- `verification` : le vérificateur des preuves ;
- `chargement` : une fois par processus, rapporté à part.

**Les deux chemins :**
- le noyau est la voie par défaut, `"raisonneur": "noyau-0.3"` ;
- `--raisonneur historique-t1t2` donne l'ancienne sortie, enveloppée dans le protocole, avec
  `"raisonneur": "historique-t1t2"` et `"qualification": "baseline historique"`. Ses trois listes y restent dans un
  champ `historique` : elles ne se mélangent pas à `codes` ;
- la normalisation historique des noms reste celle de T1/T2 sur ce chemin.

**Le protocole est versionné en semver.** Un champ ajouté fait monter la version mineure ; un changement de forme ou de
sens, la version majeure. La version 1.0 est la première ; l'ancienne sortie n'avait pas de version.

**Version 1.1 (NOYAU 0.4, tranche 1 ; `docs/NOYAU_0_4.md`, § 7).** La commande écrit désormais `"protocole": "1.1"` pour les
deux chemins, et accepte `"1.0"` ou `"1.1"` en entrée. La sortie 1.0 de `noyau-0.3` reste valide pour le validateur
(`protocole:valider_sortie/2` : la version du document choisit le schéma). Ajouts de la 1.1 :
- `"raisonneur": "noyau-0.4"` (la baseline garde `historique-t1t2`) ;
- `versions.k_mode` : `{mode, options, usage}`, `mode` ∈ `attestees_seules` | `complet` | `historique`, `usage` ∈ `normal` |
  `tests` ; un K compilé n'a pas d'option, le K historique a celles de la comparaison avec 0.3 (`--k-convention d30`) ;
  `null` pour la baseline et pour une ligne en erreur ; `versions.langues` : `{texte, requete}` (par document ; des listes
  dans le manifeste) ;
- une hypothèse est `{nature, contenu}` ; natures : `lecture_sens`, `inventaire_non_exhaustif`, `connaissance_non_attestee`,
  `connaissance_contestee`, `identite`, `designation` ; une hypothèse de connaissance dit aussi `fait`, `provenance`,
  `conditions` (les trois ensemble) ;
- `qualification` d'un code : `connaissances_non_attestees` et `connaissances_contestees` sont des listes de chaînes
  (`null` est réservé à `noyau-0.3`) ; `postulats` (nouveau) ; un K d'usage `tests` ne rend aucun code exploitable ;
- `diagnostic.preuves_avant_interruption` (Q3, avec `--diagnostic`) : par code, les preuves trouvées avant l'interruption,
  vérifiées, avec la mention « calcul incomplet : d'autres solutions, peut-être sans hypothèse, n'ont pas été cherchées »,
  hors de `codes`, de tout statut et de toute mesure ; `[]` dans un document complet ; seules les solutions certifiées
  sous hypothèses de la condition suffisante sont gardées, complètes (une solution vraie trouvée avant l'échéance reste perdue,
  § 4.5 de NOYAU.md) ; ces preuves sont vérifiées seulement si le délai du document le permet, sinon `non_verifie` ;
- la vérification est bornée : passé le délai du document, aucune vérification ne commence ; une preuve non examinée a le
  verdict `non_verifie` (C+ faux) ; un code dont une preuve est ainsi non vérifiée (et aucune rejetée) est `incomplet`, avec
  `budget_interrompu {delai_ms, phase: "verification"}` ; le document est incomplet et garde ses codes ; un appel du
  vérificateur déjà commencé n'est jamais interrompu.

**Version 1.2 (les usages de la sortie ; `docs/USAGES_SORTIE.md`).** La commande écrivait `"protocole": "1.2"` (elle écrit la 1.3 depuis F-27, voir la
section suivante) ; la 1.0 et la 1.1
restent valides pour le validateur (chacune avec sa forme : le schéma reste fermé), et la 1.0, la 1.1 et la 1.2 sont acceptées en entrée.
Un champ ajouté : version mineure. Ajouts de la 1.2 (un classement de présentation, jamais un statut de vérité : les champs existants
ne changent pas, aucun usage ne rend un code exploitable, l'ordre des codes est conservé) :
- par code, `usage` : `{classe, appui_lexical, raison, nature}`, `classe` ∈ `certifie` | `appui_lexical_direct` | `exploratoire` |
  `hors_usage`, `appui_lexical` ∈ `mot_egal_type` | `direct` | `inclusion` | `null`, `raison` la règle qui s'applique, `nature` toujours
  `presentation`. La raison d'un `appui_lexical_direct` dit, en clair, quand aucune preuve acceptée du code n'a d'appui lexical (une
  preuve par la seule clé d'un nom : la classe `mot_egal_type` y vaut par défaut, comme dans l'étude) : elle se termine alors par
  « aucune preuve acceptée n'a d'appui lexical (preuve par clé, alias ou égalité) » ;
- par preuve, `appui_lexical` : la classe de la preuve ;
- l'option d'entrée `options.usages` : une liste non vide de classes, par défaut les quatre ; les codes d'une classe absente de la
  liste ne sont pas écrits, et le document le dit par `usages_filtres: {retenus, omis: {classe: n}}`, présent dans tout document
  écrit avec ses codes dès que l'option est donnée (aucun filtrage silencieux ; `retenus` suit l'ordre fixe `certifie`,
  `appui_lexical_direct`, `exploratoire`, `hors_usage`). Une classe inconnue, une liste vide ou une classe répétée rend `champ_invalide`
  (`options.usages`) : il n'y a pas de dédoublonnage implicite. Une ligne en erreur n'a pas de codes, donc rien d'omis : elle ne porte
  pas `usages_filtres` ;
- le manifeste du lot garde les comptes de statuts des codes écrits et ajoute, toujours présents : `codes_appui_lexical_direct_sans_appui_lexical`
  (le nombre de codes écrits d'usage `appui_lexical_direct` dont la raison porte la mention ci-dessus ; 0 s'il n'y en a pas) et
  `codes_omis_par_usage: {classe: n}` (la somme des `omis` des documents du lot ; une clé par classe non retenue dans au moins un
  document, de valeur éventuellement 0 ; `{}` si aucun document du lot n'a l'option `usages`) ;
- le validateur contrôle : `certifie` ⇔ `exploitable` ; `appui_lexical_direct` ⇒ statut `etabli` ou `conditionnel`, code complet,
  classe `mot_egal_type` ; la classe d'un code est la meilleure de ses preuves acceptées ; les classes écrites sont des classes
  retenues, et `omis` a une entrée par classe non retenue. Que la somme des `omis` soit le nombre de codes non écrits ne se décide pas
  d'après le seul document : le moteur le garantit et ses tests le contrôlent. Dans le manifeste 1.2,
  `codes_appui_lexical_direct_sans_appui_lexical` et `codes_omis_par_usage` sont obligatoires ; les manifestes 1.0 et 1.1 n'ont ni
  l'un ni l'autre.

**Protocole 1.3 : complétude décisionnelle et diagnostique (F-27).** Décision de la propriétaire du 15/12 (F-27, option 2) : « Je valide le
découplage entre la condition nécessaire Q_n et la complétude décisionnelle du document. Il faut distinguer : la complétude des calculs
susceptibles de modifier une conclusion ; la complétude des calculs diagnostiques ; l'exploitabilité effective des codes. L'interruption
d'un calcul diagnostique ne doit pas rendre inexploitable une conclusion indépendante, mais doit rester visible. Je valide également la
distinction dans le format de sortie entre une condition nécessaire absente et un calcul de condition nécessaire interrompu. » Le
fondement est INV-NEC (§ 8, `docs/FONDEMENTS_SEMANTIQUES.md`, § 2.8) : Q_n ne fonde aucun statut ; rien de ce qu'elle calcule ne peut changer
une conclusion ; son calcul est diagnostique. Avant la 1.3, l'interruption du calcul de Q_n rendait le code incomplet, puis le document
(couplage), et `necessaire: null` disait à la fois « aucune », « calcul incomplet » et « mal formée ».

La commande écrivait `"protocole": "1.3"` (elle écrit la 1.8, voir « Protocole 1.4 » à « Protocole 1.8 » ci-dessous) ; la 1.0, la 1.1 et la 1.2 restent valides pour le validateur, chacune avec sa forme (le schéma reste
fermé : un champ de la 1.3 dans un document 1.2 est refusé), et les quatre versions sont acceptées en entrée. C'est une version mineure :
des champs ajoutés ; mais le **sens** de `complet` est précisé, ce qui est la raison d'une nouvelle version et non d'un simple ajout.

*Les trois notions.*
- **Complétude décisionnelle** (`complet`, par code et par document). Un code est complet quand le calcul de tout ce qui peut changer son
  statut ou ses preuves s'est terminé : le lot de sa condition suffisante Q_s, et la vérification de ses preuves. Un document est complet
  quand tous ses codes, ceux du diagnostic `sans_suffisante` compris, le sont, et qu'aucune phase décisionnelle (lecture, compilation,
  indexation, satisfaction des suffisantes, vérification) n'a été interrompue. Un code `sans_suffisante` n'existe que par sa nécessaire :
  sa suffisante est `inconnue` au terme d'un calcul complet (sinon il serait `incomplet`) ; il est donc toujours complet au sens
  décisionnel, et l'interruption de sa Q_n est diagnostique.
- **Complétude diagnostique** (`complet_diagnostic`, nouveau). Un code l'a quand le calcul de sa Q_n s'est terminé, ou qu'elle est absente
  (`aucune`) ou mal formée (non calculée : ce n'est pas une interruption). Un document l'a quand tous ses codes, `sans_suffisante` compris,
  l'ont.
- **Exploitabilité.** Inchangée dans ses conditions, sauf que « code complet » et « document complet » s'entendent au sens décisionnel.
  La complétude diagnostique n'y entre pas : elle reste visible, jamais décisive. Un code dont seule la Q_n est interrompue garde son statut,
  ses preuves, leurs verdicts et son exploitabilité.

*Par code.*
- `complet` : la complétude décisionnelle.
- `complet_diagnostic` (booléen, nouveau).
- `satisfaction.necessaire` : trois valeurs. `true` : Q_n établie, sous hypothèses comprises, **même si son calcul a été interrompu après la
  conclusion** ; `false` : non établie au terme d'un calcul **complet** (un non-établissement, jamais une réfutation) ; `null` : pas de Q_n
  (`aucune`), calcul interrompu sans conclusion, ou Q_n mal formée. Un calcul interrompu ne donne jamais `false` (D32). La règle de la 5e
  précision (« un code `incomplet` ne dit pas sa nécessaire ») est **retirée** : la nécessaire est un calcul séparé, dont la valeur se dit
  d'après son propre calcul. Seule exception, qui n'en est pas une : le code reclassé `incomplet` parce que sa vérification n'a pas été
  commencée (`sortie_noyau:reclasser/3`) garde sa nécessaire telle que calculée, car elle ne dépend pas de la vérification.
- `satisfaction.necessaire_etat` (chaîne, nouveau, liste fermée) : `"absente"` (aucune requête nécessaire), `"calculee"` (calcul complet),
  `"interrompue"` (calcul arrêté avant la fin, quelle que soit la valeur), `"mal_formee"`. C'est la distinction demandée entre une
  condition nécessaire absente et un calcul interrompu. Le validateur contrôle : `"absente"` et `"mal_formee"` vont avec `necessaire: null` ;
  `"calculee"` avec `true` ou `false` ; `"interrompue"` jamais avec `false` ; `complet_diagnostic: false` si et seulement si `"interrompue"`.
- `raisons_non_etablissement` : `budget_interrompu` (budget ou délai) ne vient que de l'interruption **décisionnelle** ; un code complet ne la
  porte pas (le validateur le contrôle). Une Q_n interrompue n'ajoute aucune raison : elle ne dit rien de l'établissement, et se lit dans
  `necessaire_etat` et `complet_diagnostic`.
- `exploitabilite.raison` : vocabulaire inchangé ; « code incomplet » et « document incomplet » au sens décisionnel.

*Par document.*
- `complet` : la complétude décisionnelle du document.
- `complet_diagnostic` (booléen, nouveau).
- `interruption` : nul si le document est complet au sens décisionnel ; sinon `{cause, phase}` comme avant, la cause et la phase étant celles
  de l'interruption **décisionnelle**.
- `interruption_diagnostique` (nouveau) : nul si `complet_diagnostic` ; sinon `{"cause": "delai" | "budget", "necessaires_interrompues": N}`,
  N étant le nombre de codes, `sans_suffisante` compris, dont la Q_n est interrompue. **Un document interrompu avant tout lot de
  nécessaires** (lecture, compilation, indexation, satisfaction des suffisantes : A-1 de l'avenant du 15/12 de la spécification F-27) écrit
  `complet_diagnostic: false` et `{cause, necessaires_interrompues: 0}` : le diagnostic n'a pas été calculé, ce qui n'est pas une
  complétude par vacuité (un document sans code n'est pas « complet » parce qu'il n'a rien à vérifier). `necessaires_interrompues` peut donc
  valoir 0, mais seulement quand `interruption` n'est pas nul ; la cause est alors `"delai"` (la commande n'interrompt ces phases que par l'échéance). Une ligne en erreur écrit `complet_diagnostic: false` et `interruption_diagnostique: null`.
  La baseline historique, qui n'a pas de Q_n, écrit `complet_diagnostic: true` et `interruption_diagnostique: null`.
- **La garde dure pendant le lot des nécessaires** (A-3). La garde de la commande (2 × délai + 5 s) n'est pas assouplie : si elle tombe
  pendant le lot des nécessaires, le document entier est une **ligne en erreur**, comme sur la baseline de main, et ses conclusions
  décisionnelles, pourtant calculées, sont perdues (l'erreur n'a ni code ni `interruption_diagnostique`). Ce risque n'est pas nouveau : il
  suppose une étape du noyau qui ne consulte pas l'échéance pendant plus que le délai et 5 s. Le découplage ne le réduit pas ; il se compte dans
  la mesure de la régression R2 (les lignes de garde dont la phase courante était le lot des nécessaires).
- `ecartes` et `diagnostic.sans_suffisante` : `null` seulement si le document est incomplet au sens décisionnel (la liste `sans_suffisante`
  est complète dès que les suffisantes le sont : sa composition ne dépend que d'elles et de l'existence d'une Q_n non `inconnue` ; un
  code dont la Q_n est interrompue y figure).
- Le validateur contrôle : `complet_diagnostic` vrai si et seulement si `interruption_diagnostique` nul (hors erreur) ; aucun code écrit
  dont la Q_n est interrompue dans un document `complet_diagnostic`; `necessaires_interrompues` au moins égal au nombre de codes écrits dont
  la Q_n est interrompue, et au moins 1 si le document est complet au sens décisionnel ; une ligne en erreur n'a pas
  d'`interruption_diagnostique`.

*La chaîne `qualification`* du document change de texte : elle dit que `complet` est décisionnel et que `complet_diagnostic` dit celle des
conditions nécessaires (A-2 de l'avenant : l'invariant « seuls des champs s'ajoutent » vaut pour les codes et les listes, pas pour cette phrase).

*Le manifeste.* `incomplets` compte les documents incomplets au sens décisionnel (inchangé : tout document dont `interruption` n'est pas
nul) ; `incomplets_diagnostiques` (nouveau, obligatoire en 1.3) compte ceux dont **seule** la complétude diagnostique manque (sans erreur,
`interruption` nul, `complet_diagnostic: false`). Un document n'est compté que d'un côté : leur somme ne dépasse pas `documents`.

*L'ordre des calculs (`codage.pl`).* Le lot des suffisantes, puis les statuts des suffisantes **avec la vérification de leurs preuves**, puis le lot
des nécessaires. La vérification ne dépend que du lot des suffisantes : en calcul complet (aucune échéance), les résultats sont ceux de
l'ordre précédent (nécessaires avant statuts). Sous échéance, le lot des nécessaires, qui reçoit la même échéance, ne prend plus le temps de la
vérification : avant la 1.3, un lot de Q_n long pouvait faire passer l'échéance avant que la vérification des suffisantes commence, et leurs
codes devenaient `incomplet` (un couplage indirect par le temps). Aucun temps supplémentaire n'est accordé au diagnostic. Pour les assertions
dérivées (`derivations(oui)`, jamais demandées par la commande), `Complet` est celui de la suffisante sur le graphe augmenté et la nécessaire
est celle du graphe d'origine.

*L'annexe du noyau (`codage.pl`).* `code(N, Statut, Detail, annexe(Complet, Necessaire))` garde sa forme : `Complet` est la complétude
décisionnelle (`complet` | `incomplet`) ; `Necessaire` est le statut du noyau d'un calcul complet (`etablie`, `etablie_sous_hypotheses`,
`contradictoire`, `non_certifiee`, `ecartee`, `inconnue`), ou `aucune`, ou `mal_formee`, ou `interrompue(S)` quand le calcul de Q_n s'est arrêté avant
la fin, S étant le statut atteint : `incomplet`, `etablie` ou `etablie_sous_hypotheses` (une conclusion positive trouvée avant l'arrêt). Jamais
`interrompue` d'un autre statut (D32) : `domain_error`. L'ancienne valeur `incomplet` de l'annexe n'existe plus : la traduction la refuse.
La règle d'émission d'un code est inchangée (un code est donné si la suffisante ou la nécessaire n'est pas `inconnue` ; `interrompue(_)` n'est
ni `aucune` ni `inconnue`).

*La commande.* `ids_en_retard` (les notations dont une requête a été interrompue par l'échéance) est séparé en deux listes : les suffisantes
(`ids_en_retard`), dont la cause et la phase de l'interruption décisionnelle ne lisent que celles-ci, et les nécessaires
(`ids_en_retard_necessaires`), que seule `interruption_diagnostique.cause` lit. Le lot est reconnu par `codage:lot_en_cours/1`.

*L'équivalence avec l'ancien contrat* (contrôle de la mesure). Pour un même calcul, la vue couplée (1.2) se déduit de la 1.3 :
`complet_1_2(code) = complet ∧ complet_diagnostic` ; `complet_1_2(document) = complet ∧ complet_diagnostic` ;
`exploitable_1_2 = exploitable_1_3 ∧ complet_diagnostic(code) ∧ complet_diagnostic(document)`. En calcul complet (aucune interruption), la
sortie 1.3 a les mêmes codes, statuts, preuves, verdicts, exploitabilités et `ecartes` que la 1.2 ; seuls s'ajoutent `complet_diagnostic: true`,
`necessaire_etat` et `interruption_diagnostique: null`.


**Protocole 1.4 : le titre est une déclaration (F-37 ; décision de la propriétaire du 18/12, Q-R1 option (a) ; amendement A1).** La commande écrit
`"protocole": "1.4"` sur toutes les lignes et dans le manifeste ; la 1.0, la 1.1, la 1.2 et la 1.3 restent valides pour le validateur, chacune avec sa
forme (le schéma est fermé : `declarations` et `figure` sont refusés hors 1.4), et les cinq versions sont acceptées en entrée. Un champ ajouté fait
monter la version mineure (semver, ci-dessus) : c'est ce qu'ont fait la 1.1, la 1.2 et la 1.3.

**Un changement de sens, que le numéro de version signale.** Avant la 1.4, `{texte: X, genre: "titre"}` donnait des codes : le titre était lu comme
une description (6 codes conditionnels pour « Le Sacrifice d'Isaac par Abraham »), et le champ `titre` entrait dans le texte analysé (« Titre.
Description »). Depuis la 1.4, ni l'un ni l'autre : le document n'a pas de texte de figure, ou son texte de figure est la seule `description`. Sur le
chemin du noyau (le raisonneur `noyau`, la commande publique en lot comme en `--texte`), un titre n'entre pas dans le processus de figure : ce n'est
pas une preuve de figuration (D15, I2), et le lecteur et le noyau ne reçoivent que `{id, description | texte, langue, genre, options}` (condition S0
de l'étude d'architecture). La sortie d'un document sans titre et de genre autre que `titre` est identique à celle de la 1.3, à l'octet près, **hors
le champ `protocole`**, hors `couts_ms` (temps mesurés) et hors `versions.regles` (l'empreinte du code, qui change avec toute modification du moteur).

- **Texte de figure** : le champ `description` s'il est présent et non vide ; sinon le champ `texte`, *sauf si le genre effectif du document est
  `titre`*. Le champ `titre` n'en fait jamais partie. Le genre effectif est celui du document, ou, s'il n'en a pas, le genre par défaut (`--genre`).
- **Genre de lecture d'une description** (A1, V2). Le genre `titre` qualifie le champ `texte` ; il ne gouverne jamais la lecture d'une description.
  Une description d'un document de genre `titre` est lue avec le genre que le document aurait sans ce genre : le genre par défaut de la commande
  (`--genre`), ou `inconnu` si ce défaut est lui-même `titre`. Ainsi `{texte: X, genre: "titre", description: D}` a la même sortie de figure que
  `{titre: X, description: D}` et que `{description: D}`, empreinte de graphe comprise (le graphe porte `doc(Langue, Genre)`).
- **Déclaration de titre** : le champ `titre` s'il est présent et non vide ; sinon le champ `texte` si le genre effectif est `titre`. Si les deux
  existent (un champ `titre` et un `texte` de genre `titre`), les deux chaînes sont rendues (A1, V3) : `declarations.titre` est le champ `titre`, et
  `declarations.titre_texte` le `texte` de genre `titre`, seulement s'il diffère du champ après le retrait des espaces de bord. Ce n'est pas une
  erreur, et aucune chaîne d'entrée ne disparaît de la sortie.
- **Aucune analyse du titre** : ni lecture (l'analyse par lot de l'analyseur ne reçoit que des textes de figure), ni assertion, ni requalification
  (`dit_par_le_titre/3` n'est plus appelé ; aucune assertion de modalité `titre` n'existe sur ce chemin). Le résultat de figure de
  `{titre: T, description: D}` est donc celui de `{description: D}` (codes, statuts, preuves, empreinte de graphe, `complet`, interruption), en
  calcul complet comme sous budget ; de même `{texte: X, genre: "titre"}` et `{titre: X}`. Sous délai (temps réel), l'égalité exacte n'est pas
  exigible, l'absence d'analyse du titre l'est.
- **`declarations`** (champ facultatif du document) : `{"titre": "<la déclaration>"}`, plus `"titre_texte"` dans le cas ci-dessus ; les chaînes
  d'entrée, espaces de bord retirés (`" \t\n"`). Absent quand le document n'a pas de titre. Présent sur toute ligne d'un document valide qui a un
  titre, y compris une ligne en erreur de traitement (dont `sortie_non_conforme`, quand la ligne ainsi complétée est conforme). Absent d'une ligne
  d'erreur d'entrée (aucun document) : le validateur la refuse. Le schéma est fermé : `titre` (chaîne non vide, obligatoire) et `titre_texte`
  (chaîne non vide, facultative, différente de `titre`, sans sens sans `titre`).
- **`figure`** (champ facultatif du document) : `"sans_description"`, seule valeur, quand le document n'a **pas de texte de figure** (un titre seul,
  ou un `texte` de genre `titre` sans `description`). Ce n'est pas une erreur : l'entrée est acceptée, ni le lecteur ni le noyau ne sont appelés, le
  document n'a aucun code (`codes: []`, `ecartes: []`), il est `complet` (rien n'a été interrompu : `interruption: null`) et ses coûts sont nuls.
  Le champ dit le motif : aucune description n'a été analysée. Le validateur exige `declarations`, une ligne sans erreur, aucun code, aucun écart,
  `complet`, aucune interruption et des coûts nuls ; en plus (A2) aucune liste de codes calculés : `complet_diagnostic` vrai et aucune
  `interruption_diagnostique` (aucune nécessaire interrompue), `diagnostic` nul ou `{sans_suffisante: [], preuves_avant_interruption: []}`, et
  tous les `usages_filtres.omis` à 0. Toute autre forme est refusée. Absent dès qu'il y a un texte de figure.
- **Un document `figure: "sans_description"` ne dit rien du sujet de l'œuvre** (A1, C9). `complet: true` y est vrai par vacuité (aucune phase
  décisionnelle n'a été interrompue, parce qu'aucune n'a eu lieu) ; l'absence de code n'est la preuve de rien, pas même de son titre. Aucune
  inférence négative ne s'en tire.
- **Le manifeste** (A1, C3) compte à part les documents sans description : `documents_sans_description` (obligatoire en 1.4, entier >= 0,
  jamais supérieur à `documents - erreurs` : un document sans description n'est jamais en erreur). Ces documents sont **exclus** des agrégats de coûts par phase (`couts_ms.lecture`, `compilation`, `indexation`,
  `raisonnement`, `verification` : somme, moyenne, médiane, max et `documents` ne comptent que les documents réellement analysés), et la durée par
  document du résumé du lot (`ms_par_document`) est calculée sur les seuls documents analysés (0 s'il n'y en a aucun). Les compter à zéro tirerait les
  médianes vers 0 : une mesure biaisée vers le favorable.
- **Le mode `--texte` du noyau** (A1, C1 ; restreint au noyau par A2) n'accepte que ce que le lot accepte (`lire_entree/3`) : un texte blanc donne la
  ligne d'erreur `texte_absent` (`document` vaut `"texte"`), écrite sur la sortie standard, et le code de sortie 1 (comme avant ce lot, où le texte blanc
  faisait échouer la commande). Avec `--raisonneur historique-t1t2`, le chemin historique étant gelé, `--texte` garde exactement son comportement
  d'avant ce lot : un texte blanc donne une ligne `erreur_historique` (« texte absent ou vide »), code de sortie 0. `texte_absent` ne vaut que pour le noyau.
- **`--raisonneur`** : `noyau`, son alias documenté `noyau-0.4`, ou `historique-t1t2`, comme avant ce lot ; toute autre valeur est une erreur d'usage, code 2
  (A2, A1-4 : le refus des valeurs inconnues existait déjà ; l'amendement A1, C10, qui retirait l'alias, est annulé).
- **Les empreintes d'entrée** (A1, C7). Le chemin du noyau n'écrit pas de sha256 du texte analysé : seul le chemin historique écrit `versions.entree`,
  et il est inchangé. Mais chaque terme de preuve porte `graphe(H)`, l'empreinte du graphe de la lecture, qui contient `texte(Texte)` et
  `doc(Langue, Genre)` : elle porte désormais sur le texte de figure. **Elle change pour tout document qui a un champ `titre`** (le texte analysé n'inclut
  plus le titre ; avant, « Titre. Description »), et, pour un document de genre `titre` qui a une description, selon le genre de lecture (V2). Elle ne
  change pas pour un document sans titre. `versions.regles` change pour tous les documents.
- **Le chemin historique** (`--raisonneur historique-t1t2`, baseline figée) n'est pas modifié : il concatène toujours « Titre. Description » et
  analyse un `texte` de genre `titre` comme n'importe quel texte ; il écrit la 1.4 comme le noyau, sans jamais porter `declarations` ni `figure`.
  Il n'applique pas le contrôle `lire_entree` du mode `--texte` (voir ci-dessus). Il n'est
  pas le chemin par défaut : la commande publique prend le noyau, sauf `--raisonneur historique-t1t2` explicite. L'API exportée `analyser_documents/3`
  et l'outil `outils/sujets/scenes.pl` y appartiennent.
- **Un défaut antérieur, consigné, non changé** : `champ/3` retire `" \t\n"` mais pas `\r`, alors que le contrôle d'entrée (`texte_present`) retire aussi
  `\r`. Une déclaration ou un texte de figure peut donc garder un `\r` de bord. Le corriger changerait la sortie de documents sans titre.

**Protocole 1.5 : le genre de lecture, le mode strict et le récit rapporté (chantier R : lots D0-b et D-r ; décisions de la propriétaire du 19/12, Q-R2 (b)
et Q-R13 (a) ; spécification : `docs/CHANTIER_R.md`, §§ 4.1 et 4.2).** La commande écrivait `"protocole": "1.5"` (elle écrit la 1.8, voir « Protocole 1.8 ») sur toutes les lignes et dans le manifeste ; la 1.0
à la 1.4 restent valides pour le validateur, chacune avec sa forme (le schéma est fermé : `lecture`, `versions.marqueurs_recit` et
`documents_par_ancrage` sont refusés hors 1.5), et les six versions sont acceptées en entrée.

- **Ce qui change de sens.** Sur le chemin du noyau, l'ancrage dans l'image est **requis** pour les genres `cartel`, `notice` et `savant` : une assertion n'y
  garde la portée `represente` que si le texte la rattache à l'image (ancrage **v1** : `ancre_base/2`, propagation par les relations, les rôles, la coordination, les
  compléments du nom et la coréférence, `requalifier_portee/4` : `non_ancre` sauf rattachement ; amendement du 19/12, restreint par l'amendement 2 : voir plus bas) ; sinon elle prend la portée `non_ancre` et n'appuie rien (`qualifie/5` exige `represente`). Le genre `description` n'y est jamais soumis. `inconnu` est lu comme une
  description hors mode strict (compatibilité), comme un genre non descriptif en mode strict. Aucun refus de la commande. `OEDIPAMAAS_REFONTE` ne gouverne
  plus le chemin du noyau (ni l'ancrage, ni les noms de cadre) : le lecteur reçoit l'ancrage par l'option `ancrage(requis | par_construction)` que seule la commande
  passe (`interpretation:interpreter/7`) ; sans option (`interpreter/5`, `/6` : chemin historique, compilateurs, outils), le lecteur est celui d'avant.
  La v2 (`mondes.pl`, deux mondes) lit toute proposition au présent ou sans verbe comme figurée : elle ne produit pas `non_ancre` pour les textes sans rattachement
  de A3 et ne réalise donc pas « `non_ancre` par défaut ». Elle n'est plus qu'un réglage de comparaison explicite sur ce chemin : `OEDIPAMAAS_ANCRAGE=v2` (la commande pose
  l'option `variante_ancrage(v2)`), dit par `versions.reglages.ancrage` (`"v2"` ; `"defaut"` sinon). Sur la baseline, `OEDIPAMAAS_ANCRAGE=v1` garde son sens d'avant.
- **Le mode strict.** `--strict` (lot et `--texte`, le noyau seulement : avec `--raisonneur historique-t1t2`, erreur d'usage, code 2) ou l'option de document
  `options.strict` (booléen, qui l'emporte sur `--strict`, y compris pour la mettre à `false`). Par défaut non strict. Sur la baseline, `options.strict` est sans effet.
  **`options.strict: null` est refusé** (`champ_invalide`, `options.strict`) : un nul n'est ni vrai ni faux, et le lire comme « non fourni » serait un repli silencieux ; pour ne pas
  fixer le mode dans le document, on omet la clé.
- **`lecture`** (champ du document, obligatoire en 1.5 sur toute ligne du noyau sans erreur qui a un texte de figure ; absent d'une ligne en erreur, d'une ligne
  `figure: "sans_description"`, et de la baseline) : `{"genre": <genre effectif de la lecture>, "ancrage": "requis" | "par_construction", "strict": <booléen>, "marqueurs_sans_portee": <entier >= 0>}`, et, **seulement si
  la commande a reçu `--experience`**, le champ facultatif `experience` `{"nom": "passe_narratif", "appliquee": <booléen>}` (voir « L'expérience du lecteur » plus bas ; schéma fermé, contrôlé par le
  validateur). Sans `--experience`, aucun champ nouveau : `lecture` est celle ci-dessus.
  Le genre effectif est celui de `genre_de_lecture/3` (jamais `titre`). Table, contrôlée par le validateur : `description` : `par_construction` ;
  `cartel`, `notice`, `savant` : `requis` ; `inconnu` : `par_construction` si `strict` est faux, `requis` s'il est vrai. Un usage d'entraînement peut ainsi exiger
  `ancrage = requis` ou `genre = description`, et refuser `inconnu` hors mode strict. **`lecture.ancrage` ne dit pas la variante d'ancrage** : il dit seulement si
  l'ancrage est requis par le genre (`requis`) ou acquis par construction (`par_construction`). La variante employée, quand c'est la v2 de comparaison
  (`OEDIPAMAAS_ANCRAGE=v2`), est dite par `versions.reglages.ancrage` (`"v2"` ; `"defaut"` sinon, c'est-à-dire la v1 restreinte) : un usage d'entraînement qui
  exige `ancrage = requis` doit aussi lire `versions.reglages.ancrage` et refuser `"v2"`, qui lit comme figurée toute proposition au présent ou sans verbe.
  **`lecture.marqueurs_sans_portee`** (amendement 3 du 19/12, D-r ; obligatoire dans `lecture`, entier >= 0, schéma fermé ; pour tous les genres) : le nombre d'**occurrences d'un marqueur
  de la liste M qui n'ont ouvert aucune portée** (marqueur rattaché à un nom : « gravure d'après Rubens » ; parataxe ; incise non fermée ; marqueur sans tête gouvernante reconnue). Il ne dit rien de ce
  qui n'est pas un marqueur (« selon un axe diagonal », « according to the inscription » : X n'est pas une source) ni du récit non marqué. **Un usage d'entraînement exclut les documents où ce nombre
  n'est pas nul** : le récit rapporté qui n'a pas pu être borné par l'analyse reste lisible comme une figure. Un document dont la lecture a été interrompue par le délai (aucun code) a le même compte :
  il est refait sur la même analyse, jamais écrit 0 faute de savoir.
- **L'expérience du lecteur : `--experience passe_narratif`** (étude E2, Q-R13 (b) ; EXPÉRIMENTALE, **désactivée par défaut**). Option de la commande (lot et `--texte`, le noyau seulement ;
  la seule valeur est `passe_narratif`), passée au lecteur par l'option `experience(passe_narratif)` de `interpretation:interpreter/7,8` ; il n'y a ni variable d'environnement ni option de
  document. Règle exacte : section « Le passé narratif » de `oedipamaas/socle/interpretation.pl` ; étude et mesures : docs/ (étude E2). En deux mots : quand l'ancrage est par construction
  (genre `description`, ou `inconnu` hors mode strict), une assertion dans une proposition **au passé fini** (passé simple, imparfait, plus-que-parfait, passé composé en français ;
  simple past, past perfect en anglais ; le passif au passé en est) que l'**ancrage restreint** rendrait `non_ancre` devient `non_ancre` au lieu de `represente` ; les autres assertions sont
  inchangées. Le conditionnel et le subjonctif (`Mood=Cnd`, `Mood=Sub` : « aurait tué », « eût tué », « aurait été peint par… ») ne sont pas du passé narratif et gardent le traitement
  actuel. L'option ne retire donc que des `represente`, jamais n'en ajoute.
  - **Limite : un statut peut monter (revue de la PR 74, B3).** « Ne retire que des `represente` » vaut **au niveau des portées**, pas au niveau des statuts du noyau : le noyau n'est pas
    monotone (une assertion niée au statut `represente` réfute), et retirer une assertion niée des `represente` peut donc faire **monter** un statut. Contre-exemple exécutable (revue de la PR 74,
    `ce_negation_entite.pl`) : « Un agnelet dort. Le berger partit sans agneau. » (genre `description`) avec le K `k1_agneau_clos` des cas du noyau 0.4, puis `type(v(x), agnelet)` :
    **`contradictoire` sans l'option, `etablie` avec** (l'`agneau` nié, « sans agneau », dans une proposition au passé fini, passe à `non_ancre` et ne réfute plus ; « Un agnelet dort » est au présent). L'appui positif vient du texte de figure au présent, pas du récit : aucune
    certification n'est transférée depuis le récit (Q-R0), mais l'option peut lever une contradiction ou une réfutation. La même propriété existe déjà pour l'ancrage requis et pour D-r. L'option reste
    **expérimentale et désactivée par défaut**. Compte (mesure E2, 21/12, sur les sorties existantes du banc R de développement, 81 documents) : **0 montée** et 2 descentes (`conditionnel` vers `non_certifie`, hors étalon) sur 12 908 codes communs, 12 906 inchangés. Ce zéro ne garantit rien en général : le banc ne contient presque aucun code `etabli` ni `contradictoire`, et le scénario du contre-exemple n'y est guère exposé.
  - **Cohérence du validateur (B2).** `lecture.experience` et `versions.reglages.experience` sont présents **ensemble ou absents ensemble** sur une ligne qui a une `lecture` (une ligne sans lecture
    : erreur, document sans description, ne porte que le réglage) ; `appliquee: true` avec `lecture.ancrage = "requis"` est refusé (l'ancrage requis ignore l'expérience : `appliquee` vaut `false`).
  - **Erreurs d'usage** (code 2, message d'usage) : `--experience` avec une valeur autre que `passe_narratif` ; `--experience` avec `--raisonneur historique-t1t2` (la baseline n'a pas de lecture
    par genre : aucune option sans effet). Au niveau du lecteur : `domain_error(experience, V)` pour toute valeur autre (toutes les occurrences de `experience(_)` sont validées),
    `existence_error(option, ancrage)` sans l'option `ancrage(_)` ; les erreurs ont un contexte clos.
  - **Sortie.** Quand `--experience` est demandée, chaque ligne du noyau qui a une `lecture` porte `lecture.experience` = `{"nom": "passe_narratif", "appliquee": <booléen>}` et
    `versions.reglages.experience` = `"passe_narratif"` (un réglage qui change la sortie est déclaré : E10). Sans `--experience`, **aucun** de ces champs (facultatifs, additifs : protocole 1.5 inchangé de forme ;
    la sortie sans l'option est identique à l'octet à celle d'avant, hors `couts_ms`, `versions.regles` et `versions.reglages.index_perime`).
  - **Sémantique d'`appliquee`.** `true` : le document est lu avec l'ancrage par construction (`lecture.ancrage = "par_construction"`), la règle a été évaluée sur son texte. `false` : le genre du
    document requiert déjà l'ancrage (`cartel`, `notice`, `savant`, `inconnu` en mode strict) ; l'expérience est **ignorée avec mention** (jamais refusée : un lot mêle les genres) et la lecture
    est celle du lecteur sans l'option. `appliquee: true` ne dit pas qu'un code a changé : un texte au présent, ou déjà non ancré, y est identique.
  - **Mise en garde (usages d'entraînement).** Une sortie produite avec `--experience` **n'est pas la lecture par défaut** : elle ne doit pas servir à l'entraînement de figure, ni à aucun
    usage qui suppose la lecture par défaut, sans une décision de la propriétaire. Un usage qui lit `lecture` doit refuser (ou traiter à part) les lignes où `lecture.experience` ou
    `versions.reglages.experience` est présent.
- **Le manifeste** compte les documents par valeur d'ancrage : `documents_par_ancrage` `{requis, par_construction}` (obligatoire en 1.5, entiers >= 0 ; 0 et 0 avec la baseline).
- **Le récit rapporté (D-r).** Une liste M de marqueurs (`oedipamaas/socle/marqueurs_recit.pl` : données, avec un exemple et un contre-exemple par marqueur ;
  « selon X », « d'après X », « according to X », « dans le récit (de X) », « in the story (of X) », « X raconte que », « la légende veut que », « as told in X »)
  ouvre une portée : les assertions de la proposition gouvernée prennent `portee(A, source)` et `enonciateur(A, cite(X))` (`cite(recit_non_nomme)` sans source
  nommée) ; elles n'appuient rien. Actif par défaut pour tous les genres, sans changement de forme de la sortie ; **une description sans marqueur de M a la même
  sortie qu'avant**. Un marqueur rattaché à un nom (« gravure d'après Rubens ») n'ouvre aucune portée ; « selon un axe diagonal » et « according to the inscription »
  n'en ouvrent pas (X n'est pas une source). Un oblique (`obl`) de la racine de l'analyse est lu comme un oblique d'un prédicat, même si la racine est un nom (« Dans l'histoire de Jonas, une baleine avale le prophète » : l'analyseur fait de « baleine » la racine) ; un complément du nom (`nmod`) d'une racine reste sans portée. « the legend tells (that) » : « that » est facultatif quand le sujet est un nom de récit placé juste avant le verbe. Repli déclaré : un marqueur sans tête gouvernante, ou un verbe de récit sans complément dans l'analyse, couvre le reste de
  la phrase (une analyse défaillante ne laisse pas passer le récit : le repli ne peut que retirer des appuis). Hors garantie : tout récit sans marqueur de M, tout
  marqueur rattaché à un nom par l'analyseur, sauf l'incise ci-dessous (l'analyseur attache souvent un « d'après X » ou un « according to X » placé après un nom au nom qui le précède :
  « A saint reads a book, according to the legend » n'est pas couvert, faute de virgule après le marqueur ; mesuré sur des phrases d'essai,
  non sur le banc), une proposition liée à la principale par une parataxe ou un point-virgule (« According to Genesis, Abraham sacrifices Isaac; an angel stops him »), toute source hors de la liste (« Dans la Bible, … » : « dans » ne vaut que devant un nom de récit ; « livre » et « book » ne sont une source qu'avec un nom propre pour complément : « d'après le livre de Tobie »),
  un récit dont la source n'est introduite par aucun des quatre motifs (« the story goes that » l'est ; « the story has it that » ne l'est pas). La liste a une version et une empreinte (celle du contenu, indépendante des commentaires) :
  `versions.marqueurs_recit` `{version, empreinte}` (obligatoire pour le noyau en 1.5, absent de la baseline).
- **L'ancrage restreint (amendement 2 du 19/12, après la revue de sûreté et la mesure du banc R ; `docs/CHANTIER_R.md`, § 4.1, point 1).** La v1 d'avant prenait
  pour ancres le sujet ou l'objet de tout verbe d'action, le porteur d'une posture, le sujet d'un verbe à cadre spatial ; elle laissait `represente` à un événement sans
  participant, propageait l'ancrage d'une entité à tout événement dont elle est un participant et ancrait « voir » quelle que soit la personne qui voit (« Judith tue
  Holopherne. » en notice : 14 codes `conditionnel`). Sous l'option `ancrage(requis)` **seulement** (le chemin d'avant, les outils et la lecture `description` / `inconnu`
  non strict restent à l'octet) :
  - **ancres** : le complément d'un pont (verbe de représentation ou de monstration, nom de représentation « portrait de X », « image of X », « visible »,
    `interpretation.pl`, `ar_ancre_base/2`) ; une entité placée dans un cadre de l'image ; « voir » / « see » seulement si celui qui voit est le spectateur
    (on, nous, we, one, the viewer, le spectateur, un nom d'œuvre) ou au passif sans complément d'agent (« vue par David » ne rattache rien). Un verbe d'action, une
    posture, un cadre non pictural n'ancrent rien. Le complément d'agent d'un pont (« représenté par Rubens ») n'est pas une ancre ; le sujet d'un passif en est une. **Amendement 3 du 19/12** :
    le sujet actif d'un pont n'est plus une ancre, pour aucun verbe (le sujet d'un verbe d'apparition, « Le Christ apparaît à Marie-Madeleine » ; l'ancre d'« un lion figure au centre » est le cadre).
  - **cadre de l'image** : plan, premier plan, arrière-plan, gauche, droite (foreground, background, left, right) sont toujours de l'image ; coin, angle, fond, centre,
    milieu, distance, côté, haut, bas (corner, center, middle, distance, side, top, bottom) sont ambigus (« au milieu du désert », « au fond de la mer ») : de l'image sans
    complément du nom (« au centre, un homme lit ») ou avec un complément qui est l'image (une œuvre ou un autre nom de cadre : « au centre du tableau »), sinon **prudence : pas d'ancre**.
  - **propagation** entité → événement : seulement si l'événement n'est pas un verbe fini au passé (`Tense=Past`, passé composé compris ; l'imparfait et le plus-que-parfait
    du français, `Imp` et `Pqp`, sont lus comme du passé). Un événement fini au passé est `non_ancre` même si un de ses participants est ancré, et ne relie plus ses participants
    (« Le tableau représente le lion de saint Marc, qui mourut à Alexandrie » : le lion est représenté, mourir et Alexandrie ne le sont pas). Les relations, la coordination,
    les compléments du nom et la coréférence propagent comme avant.
  - **événement ou assertion sans participant** : `non_ancre` (« Il mourut en 1520. »).
  - **Amendement 3 du 19/12, après la seconde revue de sûreté** (même option `ancrage(requis)` seulement) :
    - **un pont verbal** (représenter, montrer, peindre, depict, show…, `voir` compris) **n'ancre son complément que si celui qui représente est le spectateur, l'œuvre (un nom d'œuvre) ou absent** : au passif sans
      complément d'agent, ou avec un agent qui est le spectateur ou l'œuvre ; un participe actif ou une relative prend pour sujet sa tête (« un tableau montrant saint Jérôme » : l'œuvre ; « un homme montrant un livre » :
      une personne), un infinitif ou un conjoint le sujet de son verbe gouverneur. Un sujet personne en fait une action du récit (« Moïse montre les tables de la Loi au peuple. ») : « Rubens a représenté un lion » perd son
      ancre (perte de rappel acceptée) ;
    - **un nom de pont dans une locution n'ancre rien** : « à l'image de », « en vue de », « à la figure de », « in view of », « in the image of », « in the likeness of » (liste fermée `locution_de_pont/2`) ;
      « portrait de X » reste un pont (son complément est ancré ; le nom de pont lui-même ne l'est pas : amendement 4 plus bas) ;
    - **« voir » / « see » au passif n'ancre que sous forme de participe sans auxiliaire ou au présent** (« vu de dos », « seen at left », « A lion is seen ») ; jamais au passé fini (« Saint Pierre fut vu à Rome »,
      « Saint Peter was seen in Rome » ; passé composé compris). Les participes « vu », « vue », « vus », « vues » que l'analyseur donne pour lemme sont lus comme « voir » (ancrage requis seulement) ;
    - **l'événement pont et son sujet œuvre sont `non_ancre`**, et rien ne se propage par les rôles de cet événement (« The painting shows a lion. » : le lion est représenté ; « painting » et « show » ne le sont pas) ;
    - **aucune propagation par une apposition**, ni par une coréférence née d'une apposition, ni par les compléments du nom d'une apposition (« Portrait de Charles Quint, vainqueur des Turcs à Tunis. » : Charles Quint est
      représenté, « vainqueur », « Turcs » et « Tunis » non).
  - **Amendement 4 du 20/12 (réserve (c) de la revue finale ; même option `ancrage(requis)` seulement ; description, `inconnu` non strict et chemin historique inchangés) : le nom de pont lui-même
    n'est pas figuré.** Le nom de la liste fermée `nom_de_pont/1` (« portrait », « image », « représentation », « depiction »…), hors locution, est `non_ancre` avec son complément
    (« Portrait de Charles Quint. », « Portrait of a man. ») ou sans (« Un portrait. »), y compris quand il est lui-même le complément d'un pont verbal (« Le tableau représente un portrait de
    X »). Il n'est ni une ancre ni une voie de propagation : ses propriétés, ses autres compléments et les rôles qui le relient à d'autres participants ne propagent rien, et la relation qui le relie
    à son complément est `non_ancre`. Le complément (X) reste `represente`, avec ce qui s'y rattache par les voies autorisées. Une entité coréférente du nom de pont (apposition ou copule : « Roman
    silver denarius, portrait of Augustus » : le denarius) le suit : `non_ancre`, sauf si elle est elle-même une ancre de base (« On voit un lion, image de la force » : le lion reste représenté).
    Le nom de pont ne tire donc plus de code (« Portrait de X » : 45E, 45E1, 48A71, 82B en moins). Un conjoint du nom de pont garde l'ancrage de la tête seulement si celle-ci était une graine
    avant l'amendement (ni sujet œuvre d'un pont, ni en portée de récit), à chaque maillon (« On voit un portrait et un lion. » : le lion reste représenté ; « À gauche, l'image et le texte montrent
    un lion » : le texte ne l'est pas). « study », « étude », « sketch », « esquisse » sont `non_ancre` mais n'ancrent pas leur complément (« Study of a lion. » : rien d'ancré) ; « figure »
    n'est pas un nom de pont. **Amendement 4 bis** : l'amendement est strictement soustractif (l'ancrage avec amendement est inclus dans l'ancrage sans amendement : test
    `test_amendement4_monotonie.pl`). Pertes de rappel connues, par le sens sûr : un participe que l'analyseur rattache au nom de pont (« Portrait de saint Georges tuant le dragon. ») ne propage
    plus ; un référent ancré par propagation perd l'ancrage par coréférence (« On voit un roi et sa femme, image de la Vierge ») ; dans une chaîne de conjoints, un maillon intermédiaire qui n'est
    pas un nom de pont coupe l'ancrage (« un lion, un portrait et un chien » : le chien) ; un portrait figuré comme objet devient `non_ancre`.
  - **ordre D-r** : les portées de M sont calculées **avant** l'ancrage ; un jeton en portée n'est jamais une ancre, et rien ne se propage par les rôles ni les relations d'une
    assertion en portée. Pour tous les genres (chemin du noyau) : un marqueur **en incise** (entre deux virgules) que l'analyseur rattache à un argument (`nsubj`, `obj`, `obl`) d'un
    prédicat ouvre la portée du prédicat, sauf si l'argument est un nom d'œuvre (« Gravure, d'après Rubens, montre un lion » : aucune portée de récit) ; un marqueur **en tête de phrase**
    qui gouverne la racine couvre aussi les propositions coordonnées (`conj`) à la principale, même avec leur propre sujet. **Amendement 3 du 19/12 (D-r, tous les genres)** : une incise
    **entre parenthèses ou entre tirets** vaut une incise entre virgules (« Abraham (selon la Bible) lève son couteau », « Abraham – selon la Bible – lève son couteau ») ; le compte de ce qui n'a ouvert aucune portée est
    dit par `lecture.marqueurs_sans_portee`.
  - **Hors garantie** de l'ancrage restreint : l'étiquetage de l'analyseur (un verbe au présent étiqueté au passé, « lit » étiqueté `Tense=Past`, perd l'appui de l'événement ; un
    verbe passé étiqueté au présent le garde ; une analyse qui ne donne pas un participe pour un participe, ou qui rattache mal une incise : « Judith, d'après la Bible, tua Holopherne » est comptée dans
    `marqueurs_sans_portee`, elle n'ouvre rien) ; un « voir » dont le sujet n'est pas dans la liste des spectateurs (« you », « vous », « the visitor ») ; les propriétés
    (`propriete`) issues d'un verbe passé (« He was old », « il fut roi ») : la restriction au passé ne porte que sur les événements ; les noms de pont et d'œuvre absents des listes
    fermées de `interpretation.pl` (`nom_de_pont/1`, `nom_d_oeuvre_ferme/1` : aucune lecture de K par l'ancrage) ; les cadres ambigus avec un complément autre que l'image (« au milieu
    du tableau » est de l'image ; « au milieu de la place » ne l'est pas, même si la place est peinte).
- **Ce qui ne change pas.** Le chemin historique, à l'octet près, hors `protocole` et `versions.regles` (l'empreinte du code, qui change avec toute modification
  du moteur : `interpretation.pl` et `oedipamaas.pl` en font partie). Un document `description`, ou `inconnu` hors mode strict, sans marqueur de M : la même ligne
  qu'en 1.4, hors `protocole`, `versions.regles`, `versions.marqueurs_recit`, `couts_ms` et `lecture`. Sans `--experience`, la sortie du noyau est identique à l'octet à celle d'avant l'option (hors `couts_ms`, `versions.regles` et `versions.reglages.index_perime`). Le noyau 0.4, son vérificateur et son oracle ne sont pas modifiés.
- **Conséquence d'exploitation.** `interpretation.pl` fait partie du code qui produit l'index des requêtes compilées (`empreinte_code.pl`) : toute modification de ce
  fichier rend l'index de la base périmé (`index_perime`, code 2) jusqu'à sa reconstruction (`outils/base/reconstruire_chaine.pl`, `docs/INSTALLATION.md`). Le contenu
  de l'index ne change pas (les compilateurs appellent `interpreter/5` et `/6`, dont le comportement est inchangé).
- **Coût de l'ancrage v1 (A6 le publie).** Sur les genres à ancrage requis, la v1 perd du rappel sur les notices (de l'ordre de la moitié des éléments d'après l'étude F3) : un
  élément que le texte ne rattache pas à l'image (« Le Sacrifice d'Isaac. », « Abraham sacrifie son fils Isaac. », « Saint Jérôme, vers 1603. ») n'appuie aucun code ;
  « On y voit un ange qui retient le bras d'Abraham. » et « The painting shows a lion. » gardent `represente` pour les référents rattachés.

**Protocole 1.6 : une définition partielle ne certifie rien (étape 0 de la V1, 24/12 ; `docs/USAGES_SORTIE.md`, §§ 3 et 4).** La commande
écrit `"protocole": "1.6"` sur toutes les lignes et dans le manifeste. La forme est celle de la 1.5 (schéma fermé, aucun champ ajouté ni retiré, les mêmes
obligations). Ce qui change : la règle d'usage 2 (`appui_lexical_direct`) exige une requête `compilee`, et le validateur contrôle en 1.6
`appui_lexical_direct` ⇒ `compilation.statut == "compilee"`. La 1.0 à la 1.5 restent valides, chacune avec sa forme et ses règles, et les sept
versions sont acceptées en entrée. Aucun statut, preuve, hypothèse ni exploitabilité ne change, et aucun code n'est retiré.
(La commande écrit la 1.8, ci-dessous.)

**Protocole 1.7 : les propositions en deux rangs (25/12 ; `docs/USAGES_SORTIE.md`, § 3, règle 5, et § 4).** La commande écrivait `"protocole": "1.7"`
sur toutes les lignes et dans le manifeste. À la forme de la 1.6 s'ajoutent `usage.rang` sur chaque code, `rang` sur chaque preuve et
`versions.k_rangs` ; les codes de rang 1 précèdent ceux de rang 2. La fusion de deux passes (`outils/sortie/fusion_rangs.pl`,
`docs/USAGES_SORTIE.md`, § 3 bis) ajoute `versions.rangs`. Le rang vient de K (`rang_relation(R, 2)`) ; avec un K qui ne définit pas ce
prédicat, tous les rangs valent 1 et `versions.k_rangs` vaut `"absents"`. La 1.0 à la 1.6 restent valides, et les huit versions sont acceptées en
entrée. Aucun statut, preuve, hypothèse ni exploitabilité ne change, et aucun code n'est retiré.

**Protocole 1.8 : les deux modes (26/12 ; `docs/USAGES_SORTIE.md`, §§ 3 bis et 4).** La commande écrit `"protocole": "1.8"` sur toutes les lignes
et dans le manifeste. À la forme de la 1.7 s'ajoute `versions.second_rang`, obligatoire : `"non_calcule"` (mode opérationnel, par défaut : K à la
règle 0.2 et au `pivot_rang_2(cache)` ou sans ce terme), `"passage_unique"` (règle 0.2 et `visible_marque`), `"sans_objet"` (autre règle de pivot, terme de règle absent du
manifeste, ou pas de K compilé) ; avec une passe 2, la fusion écrit `"calcule"`, ou `"interrompu"` pour un document resté sans rang 2. La valeur
est lue dans le manifeste du K chargé. La 1.0 à la 1.7 restent valides, chacune avec sa forme, et les neuf
versions sont acceptées en entrée. Aucun statut, preuve, hypothèse ni exploitabilité ne change, et aucun code n'est retiré.
(La commande écrit la 1.9, ci-dessous.)

**Protocole 1.9 : la politique d'approbation et le témoin de chaque preuve (26/12 ; `docs/CHEMIN_COMPLET_2612.md`, § 3, I-3 et I-5).** La
commande écrit `"protocole": "1.9"` sur toutes les lignes et dans le manifeste. À la forme de la 1.8 s'ajoutent, obligatoires :

- `versions.politique` (lignes et manifeste) : `{identifiant, empreinte, familles: [{signature, langue, empreinte}]}` ; `null` pour la
  référence historique. Les familles sont les entrées `famille_justifiee(Signature, Langue)` de `codage:familles_justifiees/1`, triées
  et sans doublon ; une entrée d'une autre forme (dont l'ancienne, `Type/NA/Formes`) est une erreur, de même qu'une chaîne `Signature`
  qui n'est pas une signature canonique (elle ne se relit pas en un terme `signature(Type, Formule)` que `signature/3` réécrirait à
  l'identique : elle n'approuverait jamais rien). `empreinte` : `sha256:` de la forme écrite par `write_canonical` de cette liste triée ;
  celle de chaque famille, `sha256:` de la forme écrite par `write_canonical` du couple `(Signature, Langue)` (exemple :
  `','("signature(classe,type(v1,w))",en)`), pour qu'un tiers la recalcule et que deux approbations de langues différentes aient deux
  empreintes. La langue d'une entrée est un atome quelconque (le moteur n'a pas de liste close) ; une autre forme de terme est une
  erreur. `identifiant` : `"aucune"` pour la liste vide, sinon `"familles-"` et les douze premiers chiffres de l'empreinte. Le validateur
  recalcule l'identifiant et les empreintes à partir de la liste et refuse une politique dont ils ne dérivent pas, ou dont la liste n'est
  pas triée. Aucune famille n'est approuvée à ce jour. Aucune famille à branche n'est approuvable : une entrée dont la signature contient
  `relationnelle(` lève `domain_error(famille_sans_branche, Entree)` et refuse la politique entière, quel que soit le régime d'identité
  (1.10) ; une strate à signature de branche lève de même `domain_error(strate_sans_branche, Entree)`
  (`docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md`, § 16.2).
- **La signature d'une famille** (`requetes_iconclass:signature/3`, `signature_famille.pl`) abstrait les seuls mots de la suffisante,
  en gardant la **partition d'égalité de leurs emplacements** (26-27/12, C6) : les mots de `type`, `propriete`, `evenement` et `genre`
  deviennent `w1`, `w2`…, deux emplacements de même mot ayant le même indice ; `type(x,homme) ∧ type(y,homme)` et
  `type(x,homme) ∧ type(y,pomme)` ont deux signatures. La liste de variantes d'un nom est un seul emplacement, quelle que soit sa
  longueur ; comparée comme ensemble, elle n'a le même indice qu'une liste de mêmes variantes. Le **mot d'une relation** reste écrit
  (`relation(v1,de,v2)` et `relation(v1,tient,v2)` diffèrent). Sont aussi gardés le type du libellé, l'arbre des `et`/`ou`, les atomes,
  le rôle, le nombre et le partage des variables (renommées `v1`, `v2`… dans une forme canonique, avec les mots). Une famille n'est
  approuvée que dans la langue de la requête ; la règle du statut (`etabli`) et `qualification.famille_justifiee` lisent la signature
  exacte. Liste vide, la signature n'est pas calculée et la langue n'est pas contrôlée. La famille `reference` (les requêtes de
  référence de `outils/croise/croiser.pl`) n'est jamais justifiée.
- **Une satisfaction `etablie` est sans hypothèse** (R-1) : `codage:statut/10` le contrôle sur les termes de preuve, sans s'en remettre
  au moteur ; une preuve qui porte une hypothèse sous ce statut lève `erreur_interne(etablie_avec_hypotheses(...))`, jamais un repli
  vers `conditionnel`.
- **Une satisfaction établie a au moins une preuve** (CE9) : sous `etablie` comme sous `etablie_sous_hypotheses`, `codage:statut/10`
  exige une liste de preuves non vide, sinon `erreur_interne(etablie_sans_preuve)` (erreur de type pour une non-liste). La voie
  `conditionnel_par_derivation` (option `derivations(oui)`) applique la même règle, par le même prédicat, à la suffisante établie sur
  le graphe augmenté : l'erreur remonte, la notation ne retombe pas en `sans_suffisante`.
- **Un lot n'a qu'une politique** (R3) : toutes les lignes et le manifeste portent la même `versions.politique`. La commande le vérifie
  avant de renommer la sortie partielle (la sortie et le manifeste d'un lancement précédent restent alors en place), puis de nouveau
  avec le manifeste construit (refus `manifeste_non_conforme` dans les deux cas) ; le validateur l'offre par
  `protocole:politique_portee/2` (la politique d'une ligne) et `protocole:valider_politique_du_lot/3`. **Limites** : la validation du
  reste du manifeste vient après le renommage, et un refus à ce stade laisse la nouvelle sortie à côté de l'ancien manifeste ; avec le
  pilote parallèle, `SORTIE.pertes.json` d'un lancement précédent est déjà supprimé quand le contrôle de la politique refuse.
- par preuve, `temoins` : un objet par jugement de la preuve (les atomes de la requête satisfaits, contraintes comprises) :
  `atome` (écrit), `referent` (null pour une contrainte), `assertion` (le fait du graphe qui l'appuie), `champ` (`"description"` ou
  `"texte"`), `debut` et `fin` (positions en caractères dans la valeur reçue du champ, fin exclue), `mot` (le texte du passage que le
  graphe porte : pour un rôle ou une relation, ce passage est celui de l'événement ou du terme lié, non le mot de la préposition),
  `portee` (`{negation, modalite, citation, mention}`, d'après `polarite`, `modalite`, `enonciateur` et `portee` de l'assertion ; un
  rôle prend celle de son événement ; `null` sans portée dans le graphe), `type_appui` (`mot_egal`, `chemin_de_sens`, `couverture`,
  `designation`, `alias`, `egalite`, `contrainte`), et `raison` / `raison_type`, qui disent pourquoi les décalages ou le type sont
  `null`. Une contrainte (`distincts`, `meme`, `nombre`) a le type `contrainte`, des décalages `null` et leur raison. `mot_egal` : un seul nœud,
  mêmes langues, mot égal (la classe `mot_egal_type`), que le lien soit un chemin ou une couverture ; `alias` : une chaîne de
  désignation de deux individus ou plus.
- par preuve, `type_preuve` (le type commun des témoins qui ne sont pas des contraintes, sinon `"mixte"`) et `sans_lien_lexical` (aucun chemin ni couverture, donc aucun
  témoin `mot_egal`, `chemin_de_sens` ou `couverture`) ;
- par code, `usage.sans_lien_lexical` : vrai si toutes les preuves acceptées qui donnent la classe `appui_lexical` du code sont sans lien
  lexical, faux sinon, `null` sans preuve acceptée.

La 1.0 à la 1.8 restent valides, chacune avec sa forme. Aucun statut, classe, preuve, hypothèse ni exploitabilité ne change, et aucun code
n'est retiré.

(La commande écrit la 1.11, ci-dessous.)

**Additifs facultatifs, à partir de la 1.9 : de quoi parle l'appui** (`docs/ETIQUETTE_APPUI.md` 1.3 ; option `etiquettes` de `OEDIPAMAAS_SURETE`,
désactivée par défaut ; le noyau seulement, quand l'ancrage est acquis par construction) :

- par code, `perimetre_appui` : `{etiquette, regles, version}` ; `etiquette` : `oeuvre`, `mention` ou `indetermine` ; `regles` : la liste triée,
  non vide, des règles en jeu parmi `D2`, `D3-a`, `D3-b`, `D3-c`, `D3-d`, `D4`, `E-complement`, `E-coref`, `E-pluriel`, `E-reprise`, `E-sens`,
  `E-sujet` ; `version` : `"1.3"`. Il se lit sur les preuves acceptées ; il est absent du code sans étiquette et du code incomplet (preuves non
  vérifiées, délai) ;
- par témoin étiqueté, `perimetre` (une des trois valeurs).

Le validateur refuse les deux champs quand `versions.reglages.surete` ne contient pas `etiquettes`, et une étiquette de code `oeuvre` ou
`mention` dont un témoin étiqueté d'une preuve acceptée dit autre chose.

Sans l'un de ces champs, le moteur n'a rien reconnu : l'appui n'est pas pour autant du contenu. Rien d'autre ne change que
`versions.reglages.surete` : ni les assertions, ni les codes, ni leur ordre, leurs rangs, leurs statuts ou leurs preuves. Réserve : le
calcul des étiquettes compte dans le délai du document.

**Protocole 1.10 : l'identité des entités et les trois catégories de codes (31/12 ; arbitrages de la propriétaire, Q-P1 à Q-P3).** La
commande écrivait `"protocole": "1.10"` sur toutes les lignes et dans le manifeste (elle écrit la 1.11, ci-dessous). À la forme de la 1.9 s'ajoutent, obligatoires :

- `versions.politique.familles[].regime_identite` : `"sans_objet"` (entrée `famille_justifiee(Signature, Langue)`, admise seulement si la
  signature n'a aucune paire libre), `"classes_distinctes"` ou `"coreference_comprise"` (entrée `famille_justifiee(Signature, Langue,
  Regime)`, exigée si elle en a au moins une). L'empreinte d'une famille et celle de la politique couvrent le régime : changer le régime
  change l'identifiant. Une signature à paire libre **coargumentale** n'est approuvable sous aucun régime : la distinction doit d'abord
  être écrite dans la requête (`distincts`). De même une signature dont une sélection porte **deux variables d'événement** non
  identifiées : deux événements de la requête peuvent tomber sur un seul du graphe, et rien ne le dit encore (choix prudent et
  réversible ; `famille_a_deux_evenements_refusee`). Une entrée non conforme (paires libres sans régime, régime sans paire libre, distinction
  coargumentale non représentée, régime inconnu) et deux régimes pour un même (Signature, Langue) sont des `domain_error` levées par
  `codage:familles_de_la_politique/1`, jamais ignorées.
- **Les paires libres** (`oedipamaas/socle/identite_famille.pl`) : deux variables de référent d'une même sélection de la suffisante que
  ni des `meme/2` n'identifient ni un `distincts/2` (à `meme` près) ne sépare ; libre dans la suffisante si elle l'est dans au moins une
  sélection. Coargumentale : dans une sélection où la paire X, Y est libre, un même événement a pour rôles X' identique à X et Y'
  identique à Y (à `meme` près). Les variables d'événement n'ont pas de paire. Au-delà d'une borne de sélections, `resource_error`, jamais un résultat partiel.
- **Le statut `etabli`** : sous `classes_distinctes`, un code n'est établi, exploitable ou certifié que s'il le serait à la fois
  sur toutes ses preuves et sur ses seules preuves dans le régime. Les conditions universelles (preuves acceptées, vérifiées, sans
  clôture postulée) se lisent donc sur toutes les preuves, et l'existentielle des alias réfutés (au moins une preuve tient sans eux)
  sur celles du régime. Une preuve hors régime reste montrée ; elle ne compense aucun défaut d'une preuve du régime. Le statut demande au moins une preuve dans le régime : sous
  `classes_distinctes`, pour chaque paire libre liée par la preuve et présente dans la sélection prouvée, les deux représentants
  diffèrent (une paire libre dans la suffisante compte même si la sélection prouvée l'identifie par `meme` : la preuve est alors hors
  régime) ; `sans_objet` et `coreference_comprise` admettent toute preuve. Ce régime et le plafond des versions du libellé
  (`docs/VERSIONS_LIBELLE.md`) sont deux conditions indépendantes de `etabli` : leurs causes se cumulent dans la raison. Sinon le statut est `etablissable`, la raison
  d'exploitabilité « etablissable : l'approbation de la famille ne couvre pas la coréférence de deux entités de la requête » (suivie
  de « ; suffisante renforcée (R) » avec la note). Les preuves ne sont ni retirées ni changées. Sans paire libre ou sous
  `coreference_comprise`, toutes les preuves comptent, comme avant. Les champs descriptifs (`hypotheses`, `qualification`,
  `usage.appui_lexical`, `usage.rang`) restent calculés sur toutes les preuves.
- `versions.politique.strates` : la liste (vide à ce jour) des strates qualifiées, `{id, langue, signature, natures, niveau, mesure,
  versions: {k, base, regles}}`, triée par `id` ; l'empreinte de la politique les couvre (sans strate, l'empreinte et l'identifiant
  restent ceux de la 1.9 ; avec, l'identifiant commence par `politique-`).
- `versions.politique.versions_attestees` : les entrées de la politique des versions (`docs/VERSIONS_LIBELLE.md`), attestations
  `{signature, langue, notations, qualification: {id, date, reference}}` et exclusions `{notation, langue, source}`, toutes en chaînes,
  dans l'ordre standard des termes. `notations` est la population figée de l'attestation : liste non vide de chaînes non vides,
  strictement croissante, obligatoire ; une notation hors de la liste n'est pas couverte. L'empreinte de la politique couvre ces
  entrées, listes comprises (aucune entrée : l'identifiant et l'empreinte ne changent pas ; sinon l'identifiant commence par
  `politique-`).
- par code, `versions_libelle` : `null` si la famille du code n'est pas justifiée ; sinon, par langue de l'édition, dans l'ordre des
  langues, `{langue, etat, raison}`, `etat` parmi `absente`, `contredite`, `non_formalisee`, `formalisee` ; `raison` (la source de la
  contradiction, ou la raison de non-formalisation) est nulle pour les deux autres états.
- par preuve, `identites` : la liste (souvent vide) des paires libres liées par cette preuve, `{variables: ["x","y"], nature:
  "simple"|"coargumentale", classes: "meme"|"differentes"}`, triée. C'est un constat sur la preuve : `differentes` dit deux classes
  du graphe, **pas** que deux individus sont établis distincts (monde ouvert).
- par code, `categorie: {classe, raison, strate}` (`docs/USAGES_SORTIE.md`, § 3 ter) ; au manifeste, `codes_par_categorie`, un compte
  par classe (les quatre clés toujours présentes).

Le validateur contrôle en 1.10 les listes fermées, l'identité de la politique (familles, strates et versions attestées),
`versions_libelle` nul si et seulement si `qualification.famille_justifiee` est faux (une langue une fois, dans l'ordre), et : `categorie.classe == "etabli"`
⇒ `usage.classe == "certifie"` ; `"conditionnel_qualifie"` ⇒ statut `conditionnel` et `strate` non nulle présente dans
`versions.politique.strates` ; `strate` nulle pour les autres classes ; `"hors_categorie"` ⇔ `usage.classe == "hors_usage"`. La 1.0 à la
1.9 restent valides, chacune avec sa forme (les champs de la 1.10 y sont refusés). La fusion des deux passes accepte des passes 1.10
et recalcule la catégorie d'après les champs fusionnés (un code de rang 2 est au mieux `exploratoire_non_qualifie`). Sans politique
(listes vides, l'état de production), aucun statut, preuve, exploitabilité ni usage ne change : seuls ces champs s'ajoutent.

**Protocole 1.11 : l'hypothèse de même sens (1/1/2027 ; `docs/HYPOTHESE_MEME_SENS.md`).** La commande écrit `"protocole": "1.11"`.
À la forme de la 1.10 s'ajoute, obligatoire, par preuve (celles de `diagnostic.preuves_avant_interruption` comprises),
`meme_sens_suppose` : un élément `{mot, langue, texte, libelle, enonce}` par témoin `mot_egal`, dans l'ordre de `temoins`, vide sans
un tel témoin. Il dit, sans la prouver, que le mot a le même sens dans le texte et dans le libellé. Présentation seulement : ni
`hypotheses`, ni `raisons_non_etablissement`, ni statut, catégorie, usage, rang, exploitabilité ou ordre ne change. Le validateur
contrôle le champ (§ 3 de la spécification) et le refuse dans les versions 1.0 à 1.10, restées valides. La fusion des deux passes
accepte des passes 1.11 et garde le champ de chaque preuve.

## 4. Les dépendances par catégorie

| catégorie | dépendances | qui en a besoin |
|---|---|---|
| exécution du noyau et de la commande | SWI-Prolog 11 et la base compilée (Iconclass, WordNet, K) | le moteur seul |
| lecture linguistique | UDPipe 1 (binaire) et ses modèles ; facultativement Stanza (processus Python externe) | la commande, par la frontière CoNLL-U |
| compilation des connaissances | SWI-Prolog ; les scripts Python de compilation existants, jusqu'à leur remplacement par K (`ARCHITECTURE_LANGAGES.md`, § 5) | la construction de la base |
| vérification indépendante | Python 3, pytest | l'oracle et l'interpréteur de référence |
| expérimentation et mesure | Python 3 ; `xlrd` tant qu'il sert | les outils de `outils/` |
| historique, version 0.2 | `numpy`, `sentence-transformers`, Janus | figé |

## 5. La vérification

- **Étape 1 :** les sorties de la commande sont identiques à l'octet près avant et après. Les tests existants passent
  sans modification.
- **Étape 2 :**
  - le validateur de schéma accepte toutes les sorties, et refuse des sorties mutées ;
  - les tests de bout en bout couvrent les deux raisonneurs ;
  - la baseline historique produit exactement l'ancienne sortie, enveloppée dans le protocole ;
  - un test texte → noyau tourne sur la vraie base, dans un job de CI qui la construit ou la télécharge, ou en local s'il
    ne le peut pas. Aucun test de ce genre n'existe aujourd'hui.
- **Les écarts entre les deux raisonneurs** sont mesurés sur les textes de développement, jamais sur les données de
  qualification. Ils sont publiés sans être corrigés dans les règles du noyau.
- **Une revue Opus ciblée,** puisque la modification touche la commande et la certification exposée.

## 6. Ce que les tests de caractérisation ont révélé (28/11)

Les tests de `normaliser_nom` (`tests/plunit/test_noms_propres.pl`) figent le comportement actuel sans le corriger, et
marquent dix questions (`% QUESTION :`). Les principales :
- seules É, È, À et Ç sont repliées, de sorte que `JÉRÔME` et `Jérôme` ne donnent pas la même clé ;
- une forme NFD ne donne pas la même clé que sa forme NFC ;
- les apostrophes typographiques et les tirets ne sont pas unifiés ;
- les titres de saint donnent cinq clés différentes ;
- surtout, la clé **confond `Pâris` et `Paris`, ou `Léon` et `Leon`, c'est-à-dire des individus distincts,** alors
  qu'elle sert à l'alias (`NOYAU.md`, § 2).

**C'est la question des clés distinctes** de `docs/SPECIFICATION_K.md` (§ 4). Une clé de recherche peut confondre ; un
identifiant d'individu ne le doit pas. La corriger changerait les clés de tous les index. Ce n'est donc pas une
refactorisation, mais une décision, à prendre avec la normalisation de K, et non dans cette intégration.

## 7. Ce qui reste à la propriétaire

- **E1 et E2 :** la forme du protocole, et en particulier l'abandon des listes `etablis` et `contredits`.
- **E7 :** accepter, en version 1.0, la perte de la raison d'un non-établissement.
- **Le coût :** une médiane de 3 s par texte, au-dessus des cibles du cahier des charges. C'est un sujet de performance
  du noyau, distinct de cette intégration.

## 8. La condition nécessaire compilée ne réfute pas (INV-NEC, décision du 15/12)

**La décision de la propriétaire** (15/12, F-5, option (b) ; `docs/BILAN_NOYAU_0_4.md`) : « la condition nécessaire
compilée dans le dispositif actuel ne constitue pas un fondement de réfutation d'une notation. Sa non-satisfaction ne doit
pas permettre de conclure à l'exclusion de la notation. Il faut distinguer la non-satisfaction, l'absence de preuve, la
négation explicite et la réfutation. Cet invariant doit être indépendant des évolutions ultérieures de la condition
suffisante. » Et : « L'éventuelle utilisation future de conditions nécessaires à des fins de réfutation devra relever d'un
arbitrage scientifique distinct et d'une qualification spécifique. »

Les définitions et l'invariant sont dans `docs/FONDEMENTS_SEMANTIQUES.md`, § 2.8. Cette section dit ce que le contrat du
moteur garantit. Q_n est la condition nécessaire compilée d'une notation, Q_s sa condition suffisante.

**Ce que la sortie garantit.**
- **`satisfaction.statut`** ne dépend que de Q_s (`codage.pl`, `statut/10`). Q_n n'y entre pas.
- **`satisfaction.necessaire`** vaut `true`, `false` ou `null` (§ 3, cinquième précision ; 1.3 : `necessaire_etat` dit pourquoi `null`).
  `false` est la non-satisfaction de Q_n au terme d'un calcul complet. Ce n'est ni une réfutation de la notation, ni un signal
  d'exclusion. Un client ne filtre et ne rejette aucun code parce que ce champ vaut `false`.
- **`ecartes`** ne contient que des réfutations de Q_s, de portée `substitution`. Aucune réfutation de Q_n n'y entre.
- **`exploitabilite`, `usage` et `raisons_non_etablissement`** ne lisent pas la valeur de Q_n.
- **Un code `sans_suffisante`** (Q_s inconnue) ne va que dans `diagnostic.sans_suffisante` (E4). Il n'y figure que si
  Q_n existe et n'est pas `inconnue`. Q_n ajoute donc une notation à ce diagnostic ; elle n'en retire aucune de `codes`.
- **Le validateur** accepte `necessaire` à `true`, `false` ou `null` quel que soit le statut du code. Aucune règle de
  conformité ne lie les deux.

**Les voies par lesquelles Q_n agit aujourd'hui** (audit du 15/12, chemins d'appel du code). Aucune ne réfute ni
n'exclut une notation à partir de la non-satisfaction de Q_n.
1. **L'index.** `codage:indexer/0` range sous une clé chaque clause de Q_s et de Q_n. Les clés de Q_n ajoutent des
   notations à examiner ; elles n'en retirent aucune. Le mode exhaustif ne lit pas l'index. L'index n'est complet que pour
   les conclusions positives. En mode indexé (celui de la commande), une notation examinée grâce à une clé de Q_n peut
   donc recevoir `suffisante_ecartee` et des entrées dans `ecartes`, qu'elle n'aurait pas sans Q_n. Ce sont des
   réfutations de Q_s, de portée `substitution`, fondées sur les atomes de Q_s : INV-NEC tient. Mais la liste `ecartes`
   d'un document dépend de Q_n en mode indexé ; elle n'en dépend pas en mode exhaustif.
2. **L'annexe.** `codage:code/5` assemble le statut de Q_n à part (`satisfaire_lot/5`, calculé après le statut de Q_s et la
   vérification de ses preuves : F-27). Il ne va que dans `annexe(Complet, Necessaire)`, puis dans les champs
   `satisfaction.necessaire` et `satisfaction.necessaire_etat` (`sortie_noyau:necessaire/3`).
3. **Le diagnostic.** La dernière condition de `codage:code/5` garde un code `sans_suffisante` si Q_n n'est ni absente
   ni `inconnue` (une Q_n interrompue n'est ni l'une ni l'autre).
4. **La complétude.** *(Remplacée par F-27, protocole 1.3.)* Avant la 1.3, un calcul de Q_n interrompu rendait le code incomplet,
   puis le document. Depuis la 1.3, `complet` est la complétude décisionnelle (Q_s et la vérification) : l'interruption de Q_n ne rend
   incomplet ni le code ni le document, n'ote aucune exploitabilité, et se lit dans `complet_diagnostic`, `necessaire_etat` et
   `interruption_diagnostique`. Q_n n'a plus, par le temps, aucune influence sur une conclusion (l'ordre des calculs). Voir
   « Protocole 1.3 : complétude décisionnelle et diagnostique (F-27) » au § 3.
5. **La compilation.** Une Q_n mal formée rend la compilation `invalide`. Une Q_n impossible à construire
   (`necessaire/2` échoue) la rend aussi `invalide` (`echec`). C'est un défaut de compilation, pas une conclusion sur
   un document ; mais la notation n'est alors pas examinée, même si Q_s est bien formée.

Les outils de mesure (`outils/croise/croiser.pl`, `outils/bancs/mesurer_moteur.pl`, `outils/vertical/coder.pl`,
`outils/requetes/compiler_vertical.pl`) ne font que rapporter Q_n et son statut.

**Hors de l'objet de l'invariant.** Deux autres « conditions nécessaires » existent ; elles ne sont pas Q_n.
- La condition nécessaire d'une définition du langage de référence (`docs/LANGAGE_REFERENCE.md`, § 1.9) est écrite à la
  main, avec un statut. Elle fonde des réfutations dans l'interpréteur de référence. Aucune Q_n n'y est traduite
  (`docs/FONDEMENTS_SEMANTIQUES.md`, § 2.8).
- Les noms exigés des hypothèses de sujet (`hypotheses.pl`, `necessaire/3`) filtrent les sujets proposés par l'outil
  expérimental `outils/sujets/scenes.pl`. Ce chemin ne passe ni par le noyau, ni par la commande.

**CE22 et INV-NEC ne testent pas la même chose.** Le test `ce22_necessaire`
(`tests/plunit/test_compilation_fidelite.pl`) demande que Q_n n'exige pas un facultatif. C'est la propriété de la
compilation séparée (option (a) de F-5) ; il reste rouge jusqu'à elle. INV-NEC demande que la non-satisfaction de Q_n ne
réfute ni n'exclue la notation. D'après l'audit, il tient déjà sur CE22 : le statut du code y est celui que donne Q_s, et
Q_n `ecartee` n'apparaît que dans l'annexe. Si Q_s exige aussi le facultatif, « pas de vertus » écarte des substitutions
de Q_s (`suffisante_ecartee`, dans `ecartes`, portée `substitution`) : c'est une réfutation de Q_s, qui ne dit rien de la
notation (D31), et non une réfutation par Q_n.

**Les tests.** La décision demande des tests de régression (CE22 et les lignes de l'index à mots facultatifs) et des
tests métamorphiques (renforcer Q_s ; affaiblir ou retirer Q_n ; mutations du code qui brancheraient Q_n sur un rejet).
Ils viennent d'une spécification écrite avant leur implémentation, et non des sorties du moteur.

**Questions ouvertes** (à trancher, sans effet sur INV-NEC tel qu'il est écrit) :
- la voie 1 : faut-il que `ecartes` ne dépende pas de Q_n en mode indexé ? Retirer les clés de Q_n de l'index le
  ferait, mais `diagnostic.sans_suffisante` perdrait des notations ;
- la voie 4 : l'interruption de Q_n doit-elle rendre incomplet un code dont Q_s est établie, et le document entier ? *(Tranchée le 15/12 par la
  propriétaire, F-27 option 2 : non ; voir le § 3, « Protocole 1.3 ».)*
- la voie 5 : une Q_n mal formée ou impossible doit-elle retirer de l'examen une notation dont Q_s est bien formée ? La
  compilation séparée (option (a)) peut lever ce couplage.

**Réponses de l'orchestrateur (15/12),** dans le cadre de la décision F-5 et sans toucher à INV-NEC :
- voie 1 : acceptée telle quelle. Les entrées de `ecartes` sont des réfutations de Q_s, fondées sur les atomes de Q_s ;
  Q_n ne fait qu'amener la notation à l'examen. En mode indexé, la liste `ecartes` n'est donc pas exhaustive, et son
  contenu dépend des notations que les clés de l'index amènent (dont celles de Q_n). Les tests vérifient, en mode
  exhaustif, que retirer Q_n ne change aucune entrée de `ecartes` ; en mode indexé, que toute entrée de `ecartes` est
  fondée sur des atomes de Q_s seulement, et que les entrées du mode indexé sont incluses dans celles du mode exhaustif ;
- voie 4 : gardée à l'époque (rendre incomplet un code dont le calcul n'est pas fini est une prudence, pas une réfutation) ; **remplacée** par
  la décision F-27 de la propriétaire (protocole 1.3 : la complétude décisionnelle ne dépend plus de Q_n) ;
- voie 5 : renvoyée à la compilation séparée (option (a) de F-5), avec sa mesure ;
- les noms exigés de `hypotheses.pl` : si ce filtre entre un jour dans le moteur ou la commande, INV-NEC s'y applique ;
- la non-interférence complète (Q_n ne change rien d'autre que l'annexe et le diagnostic) n'est pas érigée en invariant ;
  elle est vérifiée par les tests, en mode exhaustif, comme une propriété mesurée.
