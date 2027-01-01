# Licence de l'AAT du Getty : deux distributions, deux licences (rectificatif du 01/01/2027)

Le Getty diffuse l'AAT par deux canaux, sous deux licences différentes. Chaque K doit déclarer celle du canal
dont ses données viennent réellement.

| Distribution | Licence | Preuve | Utilisée par |
|---|---|---|---|
| Téléchargements LOD : `explicit.zip` (le Getty ne le sert plus), miroir triplydb (`aat.trig.gz`, 17/12) | ODC-By 1.0, attribution exigée | page « Obtain » du Getty ; `dcterms:license <http://opendatacommons.org/licenses/by/1.0/>` sur les 102 299 notices d'`aat.trig.gz` | configurations du dépôt (`oedipamaas/k/configs/*.pl`), extrait de la CI (`tests/donnees_ci/`) |
| API et point SPARQL `https://data.getty.edu/vocab/sparql` (modèle Linked Art) | CC0, attribution demandée (non exigée) | documentation de l'API archivée le 17/12 avec l'extraction : « This dataset is available under CC0 » | K de production et K du pivot depuis le 17/12 (extraction `explicit_getty202612.zip`, 17/12) |

Les K de production qui déclarent `CC0 1.0 (Getty Vocabularies)` sont donc **exacts** : leurs données viennent du
point SPARQL, et non d'`aat.trig.gz`. `aat.trig.gz` n'entre dans aucun K ; seul un inventaire d'exclusions le cite.

**Attribution.** Sous CC0, le Getty demande cette mention : « Contains information from the Getty Vocabularies or Art &
Architecture Thesaurus (AAT), which is made available under CC0, consulted 2026-12-17. » Sous ODC-By, elle est exigée.
Toute diffusion d'un K, ou de résultats qui en dérivent, porte donc la mention du Getty avec la date de consultation
(17/12/2026 pour l'extraction SPARQL). Les configurations et manifestes archivés ne sont pas réécrits : ce document
sert de rectificatif.

**Mélange.** Un K qui combinerait les deux distributions relèverait d'ODC-By pour la part qui vient des téléchargements
LOD. Aucun des K inventoriés le 01/01/2027 (configurations et manifestes ; archives et `k.pl` non ouverts) n'est dans ce cas.
