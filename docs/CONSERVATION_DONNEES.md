# Conservation durable des données et des résultats

Adoptée le 24/12/2026, à la demande de la propriétaire (§ 8 de son message du 24/12). Cause : les bancs scellés
(`banc_scelle`, `banc_qualif*`) ont disparu avec les conteneurs où ils vivaient. Un conteneur est éphémère : rien de ce
qui compte ne doit y vivre seul.

## 1. Règle

Un résultat n'existe que s'il est conservé hors du conteneur, avec ses sommes, et si sa restauration a été testée.
Le fil qui produit une donnée l'archive **dans le même tour** que la mesure qui l'emploie, avant d'en rendre compte.

## 2. Ce qui se conserve

1. **Données originales et leurs versions** : collectes, réservoirs, jeux tirés, avec leur source, leur date et leur licence.
   Une nouvelle version est une nouvelle archive ; l'ancienne reste.
2. **Annotations et adjudications** : feuilles, jugements, arbitrages, avec l'étiquette de leur auteur (humain ou modèle).
3. **Manifestes et empreintes** : `SHA256SUMS` des archives, et manifeste du contenu (sortie de `sha256sum` sur les
   fichiers d'origine, chemins relatifs à la racine de l'archive).
4. **Scripts de génération et d'évaluation** : ceux qui ont réellement servi, avec la commande exacte.
5. **État exact du moteur et de ses ressources** : commit du dépôt, empreinte de la base (`requetes_index.pl`,
   `libelles_lus.pl`) et du K ; la base elle-même si elle n'est pas déjà archivée (par exemple `base_ref_2312/`).
6. **Copies indépendantes et tests de restauration** : § 4 et § 5.

## 3. Où

| contenu | lieu |
|---|---|
| public (réutilisation permise) | branche orpheline `donnees/banc-graphes` **et** dossier du projet |
| privé (licence, textes tiers) | dossier du projet, `/mnt/project-files/<sujet>_<jjmm>/` |
| scellé ou de qualification | dossier du projet, **chiffré** avec `age` ; clé hors du dossier de l'archive et chez la propriétaire |

Jamais de texte privé, de donnée scellée ni de clé sur une branche publique.

## 4. Comment

- `tar.xz` ; **aucun fichier de plus de 400 Mio** (le montage refuse au-delà de 500 Mio) : découper avec
  `split -b 400M -d -a 2 archive archive.part-` et donner la somme du fichier entier.
- **Pas de lien symbolique** dans une archive : `tar -h` (suit les liens), ou archiver la cible à part. Un lien vers
  `/home/user/donnees` ne survit pas au conteneur.
- Un `LISEZMOI.md` court : contenu, origine, commit, licence, commande de restauration. Ne plus le modifier une fois la
  somme écrite (sinon refaire `SHA256SUMS`).
- Inscrire l'archive au registre `/mnt/project-files/conservation/REGISTRE_ARCHIVES.tsv`.

## 5. Restauration testée

Pour chaque archive, dans un dossier neuf, effacé ensuite :
`sh /mnt/project-files/conservation/tester_restauration.sh ARCHIVE [MANIFESTE_DU_CONTENU] [CLE_AGE]`.
Relire le montage une dizaine de secondes après l'écriture. Le résultat va au registre. Le registre entier est
réexaminé à chaque grande étape (fin de campagne, qualification).

## 6. Copies indépendantes

Une copie dans le même dossier n'est pas indépendante : le dossier du projet est un seul stockage. La copie
indépendante est tenue par la propriétaire, hors du projet (disque personnel et un second support), mise à jour à
chaque grande étape ; les archives privées y vont chiffrées. La branche `donnees/banc-graphes` est une seconde copie
des seules données publiques.
