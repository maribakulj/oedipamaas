# Q-A1 (a) : le constructeur émet en mode `complet` les relations d'individus non attestées (spécification, orchestrateur, 19/12)

Décision de la propriétaire (19/12), citée : « Q-A1 : option a à préparer avant la construction du K de la campagne B, avec une revue
ciblée des effets des relations non attestées. » Option (a) (`SPEC_CAMPAGNE_A.md` § 8, copie
`/home/user/donnees/arch/etudes_1712/campagne_a_1712/SPEC_CAMPAGNE_A.md`) : « Aligner le constructeur : émettre en `complet` les alias,
distinctions et désignations non attestés avec leur fondement `hypothese(…)`, invisibles en `attestees_seules`. » Écart d'origine :
G-1 (§ 1.4) ; textes de référence : `docs/NOYAU_0_4.md` § 1.4, `docs/SPECIFICATION_K.md` § 7.2 (`complet` rend visibles toutes les
relations non rejetées, avec leur fondement).

Base : `main` (853b607). Composant : `oedipamaas/k/compiler.pl` (`individus_k/11`), éventuellement `valider.pl` et le manifeste.
Ni le noyau, ni le vérificateur, ni l'oracle, ni l'interpréteur de référence ne changent.

## 1. Règles

- **Q1-1.** En mode `complet`, une `relation_individus(Etiq, alias|distinction, I1, I2, Src)` dont la relation qualifiée est
  **proposée** ou **contestée** (non rejetée : `visible_selon(complet, Cls)`) est compilée : `alias_k/5`, `distincts_k/5` (et
  `distinction_individus_k/5` comme pour l'attestée), avec le fondement que donne `fondement_des/5` en mode `complet`
  (`hypothese(connaissance_non_attestee | connaissance_contestee, prov_k(Items, Jugements), conditions(toutes, Perimetre))`), groupé par
  fait comme aujourd'hui (`fondement_groupe/4`). Même traitement que les clôtures `rd` proposées (`exhaustivites_designation/8`).
- **Q1-2.** En mode `attestees_seules`, rien ne change : seules les relations attestées et non contestées sont émises.
- **Q1-3.** Une relation rejetée n'est jamais compilée (aucun mode). Un fait porté à la fois par une relation attestée et par une
  relation contestée suit `fondement_des/5` (la contestation l'emporte : hypothèse contestée).
- **Q1-4 (invariants de K).** Un alias non certain entre deux individus certainement distincts est **admis** (F-2 (a) : le conflit reste
  dans K, neutralisé par le noyau) ; INV-K5 ne porte que sur les alias certains et reste contrôlé. INV-X1 n'est pas concerné (les
  `designe_k` restent attestés). Le validateur (`valider.pl`) doit accepter ces faits ; un contrôle qui les refuserait est à signaler
  (escalade), pas à contourner.
- **Q1-5 (compteurs, manifeste).** `compiler_relations_d_individus_non_attestees` garde son sens d'aujourd'hui (relations non attestées
  rencontrées). Ajouter deux compteurs : `compiler_alias_non_certains`, `compiler_distincts_non_certains` (faits compilés de fondement
  `hypothese`, 0 en `attestees_seules`). `compiler_alias` et `compiler_distincts` comptent tous les faits émis.
- **Q1-6 (désignations non attestées : hors de portée, dit tel quel).** Le format `individu(Id, Source, Noms)` n'a pas de statut par nom
  (G-3) : aucune désignation proposée ou contestée n'est constructible. Ne rien inventer ; écrire la limite dans le commentaire de
  `individus_k/11`, dans `oedipamaas/k/README.md` et `docs/SPECIFICATION_K.md` § 7.2 (une désignation non attestée demandera une
  extension du format de configuration, à décider avant la campagne B si elle en a besoin).
- **Q1-7 (documentation).** Commentaire de `individus_k/11` (supprimer « un fait non certain n'est pas compilé » pour `complet`),
  `oedipamaas/k/README.md`, `docs/SPECIFICATION_K.md` § 7.2, `docs/NOYAU_0_4.md` § 1.4 si un renvoi à G-1 y existe.

## 2. Tests (autre agent que l'implémenteur)

- Configuration de test minimale (dans `tests/plunit/`, données d'essai, usage `tests`) : un alias proposé, un alias contesté, une
  distinction proposée, un alias rejeté, une distinction attestée qui contredit l'alias proposé. En `complet` : les faits et leurs fondements
  exacts ; en `attestees_seules` : absents ; le rejeté : absent partout ; compteurs. Le K compilé se charge (noyau : INV-K5 sans erreur).
- Couche C de la campagne A (`oedipamaas/k/configs/synthetique_a*.pl`, `tests/plunit/test_campagne_a_couche_c.pl`,
  `tests/plunit/donnees_campagne_a/`) : les attendus écrits sous G-1 (« aucun alias non attesté compilé », F-2 = 0 « par structure »)
  sont **réécrits d'après Q1-1 à Q1-5**, jamais d'après la sortie, l'ancien attendu gardé en trace (`ancien attendu`, règle citée
  « Q-A1 (a), 19/12 ») ; le jeu passe de KSA-2 à KSA-3 si un attendu change (LISEZMOI, § versionnage).
- Non-régression : toutes les suites de K (`test_k_*`, `test_campagne_a_*`), tranche 2, commande ; les K livrés (`ci.pl`,
  `verticale_04_*.pl`, `iconclass_04.pl` si la base est là) n'ont aucune relation d'individus : leur sortie compilée doit être identique
  octet pour octet (le vérifier sur `ci.pl` et `verticale_04_complet.pl`).

## 3. Revue ciblée des effets (demandée par la propriétaire)

Après implémentation, l'orchestrateur fait mesurer sur la couche C (configuration principale de la campagne A) en `complet` : nombre de
faits non certains émis ; conflits F-2 (`f2_conflits`, couche C) ; effets sur les cas ciblés de la couche C : pertes par INC-6, D26,
distinction supposée (CF3-01, CF-05, CF-06), limite B5 et déblocage d'INC-6 (étude B5/F2-L1 du 19/12, critère C_E) ; différence de
statut entre `complet` et `attestees_seules`. Le rapport va dans `docs/mesures/` et dit ce que ces relations changent pour le K de la
campagne B.
