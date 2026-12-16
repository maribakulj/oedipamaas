# Contrôles du script `accord_lots_v21.py`

## 1. Déterminisme

Deux exécutions de `accord` en processus séparés (PYTHONHASHSEED = 1 puis 2) : 9 fichiers ; sorties identiques entre elles : **oui** ; identiques aux sorties publiées dans `accord/` : **oui**.

## 2. Test `--jouets` de `accord_pilote_v2.py` (non modifié)

Commande : `python3 -I accord_pilote_v2.py --jouets guide_v2/exemples DEST` ; code de retour 0 ; sortie : `jouets : désaccords attendus mesurés (fonction 5 dont 1 D8, représentabilité 1, ambiguïté 1, Φ 2 ; E7 et E8 vérifiés)`.

Empreinte de `accord_pilote_v2.py` : 6e21c5817d4f6a69bcf9b2c8e01f0050f1944ef38711899f7c63583cff89c608 ; empreinte consignée dans `pilote/accord_v2/SHA256SUMS.txt` : 6e21c5817d4f6a69bcf9b2c8e01f0050f1944ef38711899f7c63583cff89c608 ; inchangé.

## 3. Compatibilité : chiffres du pilote v2 (C, D)

Détail et comparaison clé par clé : `COMPARAISON_PILOTE_V2.md`. Résultat : **identique**.

## 4. Sommes de `annotations_initiales/SHA256SUMS.txt`

8 fichiers vérifiés ; non conformes : aucun.

