# Lignes de base hors ligne pour relier des descriptions d'œuvres (FR, EN) à des notations Iconclass

Rôle : researcher. Date de consultation de toutes les sources : **2026-12-20**. Usage visé : évaluation hors ligne
uniquement ; aucun composant ne devient dépendance du moteur ni référence de vérité.

## 0. Méthode, légende, limites

- **[V]** vérifié sur source primaire (fiche officielle du modèle, dépôt officiel, article, enregistrement Zenodo ou
  Crossref) lue pendant cette étude. **[S]** source secondaire (blog, agrégateur, résumé de moteur de recherche).
  **[?]** non confirmé.
- Les pages web ont été lues avec un outil de récupération qui résume la page. Pour les points qui comptent (licences,
  chiffres), la valeur est reprise du champ `license` de la fiche ou du texte de l'article. Les PDF d'articles ont été
  relus directement (Banar 2021, Santini 2023, Thomas 2025, Spinaci 2025, Springstein 2024).
- Les fichiers `LICENSE` eux-mêmes n'ont été lus que pour : Llama 3.3, Gemma (conditions Gemma 1 à 3), Lucene. Pour
  les autres modèles, la licence vient du champ `license` de la fiche Hugging Face (les dépôts HF portent en général le
  texte correspondant, non relu ici).
- L'API de métadonnées de Hugging Face a servi pour les tailles (champ `safetensors.total`), avec limitation de débit :
  tailles obtenues pour mE5-base, mE5-large, mpnet multilingue, bge-reranker-v2-m3, Arctic-l-v2, jina-v3.
- **Aucun modèle n'a été téléchargé.** Aucun temps CPU n'a été mesuré. Aucune fiche consultée ne publie de temps CPU
  (seul Granite publie un débit, sur GPU H100). Les « besoins mémoire » de la section 3 pour une exécution CPU
  quantifiée sont **mon calcul** (octets par paramètre), pas une source : à mesurer.
- Les requêtes web étaient génériques (noms de modèles, noms d'articles) : aucune information sur le projet.
- Cette étude n'est pas un avis juridique. Là où une clause est ambiguë, elle est signalée en § 6, sans trancher.

---

## 1. Plongements multilingues (CPU)

Fiches : toutes à `https://huggingface.co/<organisation>/<modèle>`.

| Modèle | Licence des poids (URL primaire) | Taille | Langues | Particularités |
|---|---|---|---|---|
| intfloat/multilingual-e5-base | MIT [V] (`huggingface.co/intfloat/multilingual-e5-base`) | 278 044 162 params [V, API HF] ; 12 couches, dim 768 | 94 (tag) ; 100 issues de XLM-R, faibles pour les langues rares [V] | préfixes obligatoires `query: ` / `passage: ` ; troncature à 512 jetons [V] |
| intfloat/multilingual-e5-large | MIT [V] (`.../multilingual-e5-large`) | 559 890 946 params [V, API HF] ; 24 couches, dim 1024 | idem | idem ; dernière modification de la fiche 2026-04-02 [V] ; existe aussi `-large-instruct` (non relu) |
| BAAI/bge-m3 | MIT [V] (`.../BAAI/bge-m3`) | ~568 M params [S : même architecture que Arctic-l-v2, 567 754 752 ; l'API n'a pas renvoyé le champ] ; dim 1024 | 100+ [V] | 8192 jetons ; dense + clairsemé + multi-vecteurs [V, arXiv:2402.03216] |
| sentence-transformers/LaBSE | Apache-2.0 [V] (`.../sentence-transformers/LaBSE`) | 0,5 G params [V] | 109 [V] | conçu pour l'appariement de traductions ; la doc sbert.net dit qu'il est moins bon pour la similarité de phrases non traduites [V, `sbert.net/docs/sentence_transformer/pretrained_models.html`] |
| sentence-transformers/paraphrase-multilingual-mpnet-base-v2 | Apache-2.0 [V] (`.../paraphrase-multilingual-mpnet-base-v2`) | 278 044 162 params [V, API HF] ; dim 768 | 50 (tag) [V] | `max_seq_length` 128 [V] : trop court pour de longues descriptions |
| Qwen/Qwen3-Embedding-0.6B (2025) | Apache-2.0 [V] (`.../Qwen/Qwen3-Embedding-0.6B`) | 0,6 G ; 32k jetons | 100+ [V] | MTEB multilingue 64,33 (moyenne tâches) [V, fiche] ; instructions en anglais recommandées |
| microsoft/harrier-oss-v1-0.6b (2026) | MIT [V] (`.../microsoft/harrier-oss-v1-0.6b`) | 0,6 G ; dim 1024 ; 32k jetons | 94 (tag) [V] | MMTEB v2 : 69,0, **auto-déclaré** par la fiche [V] ; données d'entraînement non détaillées, distillation depuis de plus gros modèles [V] |
| ibm-granite/granite-embedding-311m-multilingual-r2 | Apache-2.0 [V] (`.../ibm-granite/granite-embedding-311m-multilingual-r2`) | 311 M ; dim 768 (Matryoshka) ; 32k jetons | français dans les 52 langues à support renforcé [V] | récupération multilingue (18 tâches) 65,2 [V, fiche] ; débit 1 828 docs/s sur H100 [V] ; le tokenizer dérive de Gemma 3 et relève des conditions Gemma [V, fiche] ; la fiche dit « permissive data » puis « select proprietary data » [V] |
| Snowflake/snowflake-arctic-embed-l-v2.0 (2024) | Apache-2.0 [V] (`.../Snowflake/snowflake-arctic-embed-l-v2.0` ; article arXiv:2412.04506 note 1) | 567 754 752 params [V, API HF] ; 303 M hors plongements [V, article] | 74 (tag) [V] | évalué sur CLEF avec anglais, français, espagnol, allemand ; 0,541 nDCG@10 CLEF contre 0,431 mE5-large et 0,410 BGE-M3 [V, article, tableau 1] |
| google/embeddinggemma-300m (2025) | **Gemma Terms of Use** [V] (`.../google/embeddinggemma-300m`), accès conditionné à l'acceptation [V] | ~0,3 G | 100+ | MMTEB v2 61,15 (768 d) [V] ; pas de float16 [V] |
| jinaai/jina-embeddings-v3 | **CC-BY-NC-4.0** [V, API HF] | 572 310 396 params [V] | multilingue | non commercial |

Données d'entraînement déclarées (licences non déclarées sauf mention) :

- **mE5** : pré-entraînement sur mC4, CC-News multilingue, NLLB, Wikipedia, Reddit, S2ORC, StackExchange, xP3 ;
  ajustement sur MS MARCO, NQ, TriviaQA, SQuAD, NLI, ELI5, DuReader, Quora, Mr. TyDi, MIRACL, etc. [V, article
  arXiv:2402.05672, tableaux 1 et 2]. L'article et la fiche ne donnent **aucune licence pour ces données** : voir § 6.
- **BGE-M3** : 1,2 G de paires non supervisées (Wikipedia, S2ORC, xP3, mC4, CC-News, MTP ; parallèles NLLB, CCMatrix),
  ajustement sur HotpotQA, TriviaQA, NQ, MS MARCO, SQuAD, NLI, Mr. TyDi, MIRACL, etc., et des questions synthétiques
  **générées par GPT-3.5** (MultiLongDoc) [V, `arxiv.org/html/2402.03216`]. Aucune licence de données n'est déclarée ;
  l'emploi de GPT-3.5 pour générer des données d'entraînement est un point ouvert (§ 6).
- **paraphrase-multilingual-mpnet-base-v2** : distillation multilingue sur données parallèles (Reimers et Gurevych,
  EMNLP 2020, arXiv:2004.09813 [V]). La fiche ne liste pas les données [V].
- **LaBSE** : paires de traduction ; la fiche renvoie à l'article (Feng et al., arXiv:2007.01852, ACL 2022 [V]), détail
  des corpus non relu [?].
- **Qwen3-Embedding** : données synthétiques générées par des LLM Qwen3 [V, arXiv:2506.05176] ; pas de déclaration
  de données dans la fiche.
- **Granite r2** : sources déclarées « permissives », plus données internes IBM et synthétiques [V].
- **EmbeddingGemma** : ~320 G de jetons (web, code, synthétique) [V].

Temps CPU : **aucun publié** dans les sources lues [V : absence constatée]. mE5-base propose des exports ONNX, dont
une version quantifiée int8 AVX512-VNNI, et OpenVINO dans le dépôt [V, liste des fichiers, API HF], ce qui indique un
chemin CPU, sans chiffre.

### Tableau récapitulatif (plongements)

| Composant | Licence | Taille | Usage ici | Pourquoi |
|---|---|---|---|---|
| mE5-base | MIT | 278 M | **oui** | petit, licence propre ; limite 512 jetons ; licences des données d'entraînement non déclarées (§ 6) |
| mE5-large | MIT | 560 M | **oui** | idem, plus lourd |
| BGE-M3 | MIT | ~568 M | **oui, sous réserve** | meilleur candidat polyvalent (8192 jetons, clairsemé inclus) ; données synthétiques GPT-3.5, licences des données non déclarées |
| LaBSE | Apache-2.0 | 0,5 G | **sous réserve** | fait pour apparier des traductions, pas pour de la recherche texte-définition |
| paraphrase-multilingual-mpnet | Apache-2.0 | 278 M | **sous réserve** | longueur 128 jetons ; ligne de base « faible » acceptable, pas plus |
| Qwen3-Embedding-0.6B | Apache-2.0 | 0,6 G | **oui** | licence propre ; entraîné avec données synthétiques Qwen3 (Apache) |
| Harrier-OSS-v1-0.6b | MIT | 0,6 G | **oui, sous réserve** | très récent, score auto-déclaré, données non décrites |
| Granite-311m-r2 | Apache-2.0 | 311 M | **oui** | français supporté ; tokenizer sous conditions Gemma (à lire) |
| Arctic-embed-l-v2.0 | Apache-2.0 | 568 M | **oui** | seul à publier une évaluation incluant le français (CLEF) ; données d'entraînement non relues [?] |
| EmbeddingGemma-300m | Gemma Terms | 0,3 G | **sous réserve** | conditions Gemma, accès conditionné, renvoi à une politique d'usage interdit ; pour de la pure évaluation, possible, à faire valider |
| jina-embeddings-v3 | CC-BY-NC-4.0 | 572 M | **non (ou sous réserve)** | non commercial : à écarter si un résultat peut servir un usage commercial |

---

## 2. Reclasseurs croisés (cross-encoders)

| Modèle | Licence (URL primaire) | Taille | Langues | Données déclarées |
|---|---|---|---|---|
| BAAI/bge-reranker-v2-m3 | Apache-2.0 [V] (`huggingface.co/BAAI/bge-reranker-v2-m3`) | 567 755 777 params [V, API HF] ; base bge-m3 | multilingue (liste non donnée) | bge-m3-data, Quora, FEVER [V] ; licences non déclarées |
| Qwen/Qwen3-Reranker-0.6B | Apache-2.0 [V] (`.../Qwen/Qwen3-Reranker-0.6B`) | 0,6 G ; 28 couches ; 32k | 100+ [V] | non déclarées ; scores auto-déclarés : MTEB-R 65,80, MMTEB-R 66,36 [V] ; Transformers ≥ 4.51 |
| Alibaba-NLP/gte-multilingual-reranker-base | Apache-2.0 [V] (`.../Alibaba-NLP/gte-multilingual-reranker-base`) | 306 M ; 8192 jetons | 70+ (texte) / 75 (tag) [V] | non lues [?] ; image CPU de Text Embeddings Inference listée, pas de chiffre |
| jinaai/jina-reranker-v2-base-multilingual | **CC-BY-NC-4.0**, « recherche et évaluation » [V] (`.../jinaai/jina-reranker-v2-base-multilingual`) | 278 M | multilingue | non lues |

| Composant | Licence | Taille | Usage ici | Pourquoi |
|---|---|---|---|---|
| bge-reranker-v2-m3 | Apache-2.0 | 568 M | **oui** | référence usuelle, multilingue ; coût : une passe par couple requête-notation |
| Qwen3-Reranker-0.6B | Apache-2.0 | 0,6 G | **oui** | licence propre ; modèle décodeur, plus lent sur CPU qu'un encodeur de taille égale [?] |
| gte-multilingual-reranker-base | Apache-2.0 | 306 M | **oui** | le plus léger des trois |
| jina-reranker-v2 | CC-BY-NC-4.0 | 278 M | **sous réserve** | la fiche autorise la « recherche et évaluation » mais pas l'usage commercial |

Note : un reclasseur ne s'applique qu'à une liste de candidats (par exemple les 50 meilleures notations d'un BM25 ou
d'un plongement) ; il ne résout pas le rappel de l'étape précédente.

---

## 3. LLM à poids ouverts pour un codage direct

Rappel : une licence Apache 2.0 ne contient aucune clause sur les sorties. Seules les clauses ajoutées par l'éditeur
comptent. Pour chaque ligne : licence, clauses gênantes, matériel.

| Famille / modèle | Licence exacte (URL primaire) | Clauses pertinentes pour publication des résultats ou entraînement par sorties | Matériel (source) |
|---|---|---|---|
| **Mistral Small 4** (119 G total, 6,5 G actifs, MoE, mars 2026) | Apache-2.0 [V] (`huggingface.co/mistralai/Mistral-Small-4-119B-2603`) | aucune clause sur les sorties ; la fiche ajoute de ne pas utiliser le modèle en violation de droits de tiers, propriété intellectuelle comprise [V] ; français listé [V] | dépôt de 242 Go [S, Simon Willison] ; exemple vLLM avec parallélisme tenseur 2 [V] ; point de contrôle NVFP4 [V] ; pas de minimum déclaré [V] |
| **Mistral Small 3.2** (24 G, juin 2025) | Apache-2.0 [V] (`.../Mistral-Small-3.2-24B-Instruct-2506`) | aucune | ~55 Go de GPU en bf16 [V] |
| **Ministral 3** 3B / 8B / 14B (déc. 2025) | Apache-2.0 [V] (14B : `.../Ministral-3-14B-Instruct-2512`) | la fiche ajoute l'interdiction de violer les droits de tiers [V] ; français listé [V] | 14B tient dans 24 Go de VRAM en FP8, moins si quantifié [V] |
| **Mistral Large 3** (675 G total, 41 G actifs) | Apache-2.0 [V] (`.../Mistral-Large-3-675B-Instruct-2512`) | aucune | un nœud de H200 ou B200 en FP8 ; un nœud de H100 ou A100 en NVFP4 [V] : hors de portée d'un banc local |
| **Qwen3.5-27B** (févr. 2026) ; **Qwen3.8-27B** (août 2026) ; Qwen3-30B-A3B-2507 | Apache-2.0 [V] (`huggingface.co/Qwen/Qwen3.5-27B`, `.../Qwen3.8-27B`, `.../Qwen3-30B-A3B-Instruct-2507`) | aucune sur la fiche ; la fiche de 3.5-27B annonce 201 langues [V] | exemples de service sur 8 GPU à plein contexte (262k) [V] ; réduire le contexte en cas de manque de mémoire [V] ; 30B-A3B : 3,3 G actifs [V] |
| **Gemma 4** (2B effectif à 31B ; 2 avril 2026) | Apache-2.0 [V] (`huggingface.co/google/gemma-4-31B-it` ; annonce `opensource.googleblog.com/2026/03/gemma-4-expanding-the-gemmaverse-with-apache-20.html`) | la fiche renvoie à une page « Gemma 4 license » qui **redirige vers `gemma.ai`** (adresse non vérifiée) [V : redirection constatée] ; je n'ai pas relu ce texte [?] | 31 G dense, 256k de contexte ; mémoire non déclarée [V] |
| **Gemma 1 à 3** (et EmbeddingGemma, TranslateGemma) | **Gemma Terms of Use**, hors OSI [V] (copie lue : `gemma.ai/resources/terms/`, redirection depuis `ai.google.dev/gemma/terms`) | (a) « Model Derivatives » inclut tout modèle entraîné par distillation ou « sur des sorties de données synthétiques générées par Gemma » : les conditions se transmettent à un tel modèle ; (b) les sorties ne sont pas des dérivés et Google n'y revendique aucun droit ; (c) politique d'usage interdit incorporée par renvoi ; (d) droit de restreindre l'usage « à distance ou autrement » [V] | selon la taille |
| **Llama 3.3 70B** | **Llama 3.3 Community License** [V] (`github.com/meta-llama/llama-models/blob/main/models/llama3_3/LICENSE`) | si les sorties servent à créer, entraîner ou améliorer un modèle distribué, son nom doit commencer par « Llama » ; mention « Built with Llama » ; licence à demander au-delà de 700 M d'utilisateurs actifs mensuels ; politique d'usage acceptable incorporée ; accès conditionné ; la licence ne dit rien de la publication de résultats d'évaluation [V] | 70 G ; 8 langues dont le français [V] |
| **Llama 4 Scout** (109 G total, 17 G actifs) | **Llama 4 Community License** [V] (`.../models/llama4/LICENSE`) | mêmes clauses (préfixe « Llama », mention, 700 M, politique d'usage) [V] ; 12 langues dont le français [V] | 109 G en BF16 [V] |
| **OLMo 3 7B** (Ai2) | Apache-2.0 [V] (`huggingface.co/allenai/Olmo-3-7B-Instruct`) | la fiche dit « usage de recherche et d'éducation conforme aux Responsible Use Guidelines d'Ai2 » ; ces lignes directrices se présentent comme contraignantes, avec une exemption pour la recherche scientifique [V, `allenai.org/responsible-use`] ; aucune clause sur l'entraînement par sorties dans le texte lu, **page tronquée** [?] | 7 G, BF16 ; **anglais seulement** [V] : mauvais pour des descriptions françaises ; Dolma 3 sous ODC-By, « recherche et éducation » [V, `huggingface.co/datasets/allenai/dolma3`] |

Ordre de grandeur pour une exécution CPU quantifiée à 4 bits (**mon calcul, ~0,55 octet/param, hors cache de contexte**,
pas une source) : OLMo 3 7B ≈ 4 Go ; Ministral 3 14B ≈ 8 Go ; Mistral Small 3.2 24B ≈ 13 Go ; Qwen3.5 27B ≈ 15 Go ;
Gemma 4 31B ≈ 17 Go ; Llama 3.3 70B ≈ 39 Go ; Mistral Small 4 119B ≈ 65 Go. Le débit CPU des modèles denses de plus de
14 G sera faible : à mesurer avant de planifier un banc.

| Composant | Licence | Usage ici | Pourquoi |
|---|---|---|---|
| Mistral Small 3.2 / 4, Ministral 3 | Apache-2.0 | **oui** | pas de clause sur les sorties ; français natif ; Ministral 3 8B/14B ou Small 3.2 pour le CPU |
| Qwen3.5 / 3.8 / 3-30B-A3B | Apache-2.0 | **oui** | idem ; le MoE 30B-A3B est le plus abordable sur CPU [?, déduit des 3,3 G actifs] |
| Gemma 4 | Apache-2.0 | **oui, sous réserve** | à relire sur le texte de la licence (redirection vers un domaine tiers) |
| Gemma 1 à 3 | Gemma Terms | **sous réserve** | flux descendant des conditions sur tout modèle entraîné sur les sorties : ambigu (§ 6) |
| Llama 3.3 / 4 | licences communautaires | **sous réserve** | préfixe de nom obligatoire si les sorties servent à entraîner un modèle distribué ; politique d'usage ; accès conditionné |
| OLMo 3 | Apache-2.0 + lignes directrices Ai2 | **sous réserve** | anglais seulement ; lignes directrices contraignantes (§ 6) |
| Mistral Large 3 | Apache-2.0 | **non** (matériel) | licence propre mais hors de portée d'un banc local |

---

## 4. Travaux antérieurs sur Iconclass à partir de texte (ou texte + image)

Constat d'ensemble : **il existe très peu de travaux textuels** ; la plupart sont image seule. Le jeu « Iconclass AI Test
Set » ne contient **aucun texte descriptif**, seulement images et notations [V].

| Travail | Tâche | Données | Mesure | Résultat principal | Réutilisable ? |
|---|---|---|---|---|---|
| **Banar, Daelemans, Kestemont, 2021**, « Multi-modal Label Retrieval for the Visual Arts: The Case of Iconclass », ICAART 2021, p. 622-629, DOI 10.5220/0010390606220629 [V, Crossref + PDF] | retrouver la définition anglaise d'une notation (profondeur ≤ 5, 10 418 codes) à partir d'un titre (NL, EN) et/ou de l'image | 26 725 objets de l'RKD ; 2 000 en développement, 2 000 en test ; **un code tiré au hasard par objet** en dev/test [V] ; BERT multilingue non ajusté + SAEM | Recall@1/5/10 | titre EN seul : 62,80 / 77,30 / 80,75 ; titre NL seul : 66,45 / 77,05 / 80,55 ; image seule : 13,10 / 19,60 / 23,20 ; EN+NL+image : **70,05 / 80,35 / 83,10** [V, tableau 2] | article © SCITEPRESS, tous droits réservés [V] ; code propre non cité ; SAEM (base) : `github.com/yiling2018/saem` [V, note 1], licence non vérifiée [?] ; licence des données RKD non vérifiée [?] |
| **Banar, Daelemans, Kestemont, 2023**, « Transfer Learning for the Visual Arts: The Multi-modal Retrieval of Iconclass Codes », JOCCH 16(2), p. 1-16, DOI 10.1145/3575865 [V, Crossref] | même tâche, cadre entièrement ajustable | non relu [?] | non relu | le résumé dit « surpasse l'état de l'art par une large marge », zéro-shot et hors domaine « médiocres » [V, résumé Crossref] ; **chiffres non relus** (ACM renvoie 403) [?] | le résumé dit code et modèles « publiquement disponibles » ; **adresse non trouvée** [?] |
| **Santini, Posthumus, Tietz, Tan, Bruns, Sack, 2023**, « Multimodal Search on Iconclass using Vision-Language Pre-Trained Models », arXiv:2306.16529 (JCDL 2023 [S]) | recherche de notations par texte ou image avec CLIP et un index Faiss de 531 172 images Arkyves (2 526 145 notations, 90 347 distinctes) [V] | propriétaire (Arkyves) | enquête de préférence, 10 personnes, 25 requêtes : 105 préférences pour la recherche CLIP contre 104 pour TF-IDF ; exactitude 64 contre 72 ; exhaustivité 30 contre 17 [V, tableau 1] | **aucune mesure d'exactitude contre vérité** | article CC BY 4.0 [V] ; code `github.com/ISE-FIZKarlsruhe/iconclass/tree/main/multimodal` [V, note 5], licence [?] ; images Arkyves non libres |
| **Cetinic, 2020**, « Iconographic Image Captioning for Artworks », FAPER/ICPR 2020, arXiv:2102.03942 [V] | légendes d'images à partir de « corrélats textuels » d'Iconclass | jeu à grande échelle, non lié | mesures de légendage | chiffres non relus [?] | données non liées [?] |
| **Milani et Fraternali, 2021**, « A Data Set and a Convolutional Model for Iconography Classification in Paintings », JOCCH 14(4), DOI 10.1145/3458885 [V] | classer des saints (image seule) | jeu de peintures | précision, rappel | 71,17 % de précision, 70,89 % de rappel, 70,25 % de F1, 72,73 % d'AP [V, arXiv:2010.11697] | dépôt non lié sur la page [?] |
| **Springstein et al., 2024**, « Visual Narratives: Large-scale Hierarchical Classification of Art-historical Images », WACV 2024 [V] | classification hiérarchique multi-étiquettes, **image seule**, > 20 000 notations | ICAI (87 749 images) et ICARUS (19 collections, 477 569 œuvres) | mAP par notation | meilleure méthode (CAT) : mAP 0,1715 sur ICAI et 0,1714 sur ICARUS (toutes notations avec ≥ 1 image) ; 0,2737 et 0,3716 pour celles à plus de 1000 exemples [V, tableau 2] | code `github.com/TIBHannover/iconclass-classification`, **aucune licence affichée** [S] ; modèles `springsteinm/iconclass_cat` sur HF [S] ; **ICARUS : Zenodo 10.5281/zenodo.18980670, CC BY 4.0, 12 mars 2026** [V, API Zenodo] |
| **Thomas, 2025**, « Automating Iconclass: LLMs and RAG for Large-Scale Classification of Religious Woodcuts », arXiv:2510.19986 [V] | GPT-4o décrit l'image, puis recherche hybride (mots-clés BM25 + vecteurs) parmi les descriptions Iconclass ; Weaviate, plongements OpenAI [V] | ~593 gravures (117 + 165 + 311 thématiques), notations de vérité posées par l'auteur [V] | précision/rappel/F1 hiérarchiques | résumé : 87 % de précision à 5 niveaux, 92 % à 4 ; recherche hybride sur page entière, base hiérarchique : P 0,6801, R 0,8351, F1 0,7429 ; recherche par image seule : F1 0,3017 [V, texte extrait] | article CC BY-NC-SA 4.0 [V] ; code et données non indiqués [?] ; **dépend de GPT-4o, non hors ligne** ; l'étape de recherche texte-vers-définitions est ce qui importe ici |
| **Spinaci, Klic, Colavizza, 2025**, « Benchmarking Multimodal LLMs in Zero-shot and Few-shot Scenarios… Christian Iconography », Computational Humanities Research 2025, Anthology of Computers and the Humanities vol. 3, p. 1197-1209, DOI 10.63744/oxWtm5MhhwBH [V] | classer 10 classes de saints (étiquette unique, **image**) | sous-ensemble ICAI de 863 images ; ArtDL (1 864 images de test) ; Wikidata 718 | exactitude | sous-ensemble ICAI : Gemini-2.5 Pro 83,31 / 84,82 / 84,59 % selon la configuration ; base ResNet50 ajustée 40,46 % ; ArtDL : pics de 90,45 % et 88,20 % [V, tableaux] | article CC BY 4.0 [V] ; tâche très restreinte (10 classes) |
| **Kutt et Baczyński, 2026**, « Iconographic Classification and Content-Based Recommendation for Digitized Artworks », arXiv:2602.19698 [V] | YOLOv8 + règles vers Iconclass | non relu | aucun chiffre sur la page | — | licence arXiv ; dépôt non lié [?] |

Jeux et ressources :

| Ressource | Contenu | Licence | Utilité pour un banc texte |
|---|---|---|---|
| **Iconclass AI Test Set** (Posthumus, 21 févr. 2020), `https://iconclass.org/testset/` [V] | 87 749 images JPG (≤ 500 px) + `data.json` image → notations ; 3,1 Go | CC0 1.0 pour les **notations** ; images numérisées par Arkyves ou fournies sous licence ouverte, fichier de droits détaillé « prévu » [V] ; miroir HF `biglam/brill_iconclass`, CC0 1.0 [V] | **aucun texte** : sert de référence d'étiquettes seulement ; demande de citation et de partage des résultats [V] |
| **Données Iconclass** (`github.com/iconclass/data`) | notations, mots-clés, textes multilingues | CC0-1.0 [V] | corpus de cibles (définitions, mots-clés) pour BM25 et plongements ; liste des langues non confirmée [?] |
| **ICARUS** (Springstein et al., 2026), `zenodo.org/records/18980670` | 477 569 œuvres, 1 328 417 annotations Iconclass ; champs `title`, `creator`, `inception`, `genre`, `iconclass`, `collection` ; séparations train/val/test ; images seulement si domaine public ou libres [V, API Zenodo] | CC BY 4.0 au niveau de l'enregistrement [V] ; **licence des métadonnées moissonnées dans chaque collection non vérifiée** [?] | **le seul jeu libre repéré qui associe un titre (texte) à des notations** ; titres de langues variées (collections allemandes, néerlandaises, etc.) ; qualité et langues à échantillonner avant usage |
| **Jeu ICONCLASS Zenodo** (Brandhorst et Posthumus, 2022), DOI 10.5281/zenodo.7074601 [V, API Zenodo] | publication régulière des données Iconclass | « other-open » [V] ; texte exact non lu [?] | mêmes données que le dépôt GitHub |

Remarque : les mesures publiées ne sont **pas comparables** entre elles (une notation tirée au hasard par objet,
métriques hiérarchiques, mAP sur toutes les notations, 10 classes). Aucune ne correspond à « description libre
française ou anglaise vers notation(s) Iconclass ».

---

## 5. BM25

| Élément | Référence | Licence | Remarque |
|---|---|---|---|
| Formule | S. Robertson et H. Zaragoza, « The Probabilistic Relevance Framework: BM25 and Beyond », *Foundations and Trends in Information Retrieval* 4(1-2), p. 1-174, 2009, DOI 10.1561/1500000019 [V, Crossref] | article sous droits de l'éditeur | référence citée pour la formule |
| **Pyserini** | J. Lin et al., « Pyserini: A Python Toolkit for Reproducible Information Retrieval Research with Sparse and Dense Representations », SIGIR 2021, p. 2356-2362, DOI 10.1145/3404835.3463238 [V, Crossref] ; `github.com/castorini/pyserini` | Apache-2.0 [V] | s'appuie sur Anserini/Lucene ; **Java 21 requis** [V] ; le dépôt ne nomme pas BM25 sur la page lue, la documentation d'Anserini n'a pas été lue [?] |
| **Apache Lucene** | `github.com/apache/lucene` | Apache-2.0 [V, `LICENSE.txt`] | analyseurs par langue (dont français) : non lu sur une page primaire [?] |
| **rank_bm25** | `github.com/dorianbrown/rank_bm25` | Apache-2.0 [V] | Okapi BM25, BM25L, BM25+, BM25-Adpt, BM25T [V] ; maintenance : 20 issues et 24 PR ouvertes, date du dernier commit non lue [V partiel] |
| **bm25s** | X. H. Lù, « BM25S: Orders of magnitude faster lexical search via eager sparse scoring », arXiv:2407.03618 (2024) ; `github.com/xhluca/bm25s` | MIT [V] | variantes Robertson, ATIRE, BM25L, BM25+, Lucene (défaut) ; racinisation via PyStemmer en option, listes de mots vides NLTK ; le français n'est pas cité sur la page, **à vérifier** [V pour les variantes, ? pour le français] |

Usage ici : **oui** pour les quatre. Pour une ligne de base reproductible, fixer la variante (`k1`, `b`, IDF), la
tokenisation et la racinisation par langue, et les consigner : les écarts entre implémentations (IDF de Robertson
contre Lucene) changent les scores.

---

## 6. Ambiguïtés signalées (non tranchées)

1. **Licence des données d'entraînement des plongements (mE5, BGE-M3, bge-reranker, Arctic, etc.).** Les poids sont
   MIT ou Apache-2.0, mais les fiches ne disent rien des licences des corpus d'entraînement (MS MARCO, NLLB, mC4,
   Reddit, S2ORC, etc.). Si les conditions de ces corpus pèsent sur les poids dérivés, ce n'est pas établi ici [?].
   Pour une évaluation hors ligne, le risque paraît faible ; je ne conclus pas.
2. **BGE-M3 : questions synthétiques générées par GPT-3.5** [V]. Les conditions d'usage d'OpenAI sur l'emploi de
   sorties pour entraîner d'autres modèles ne sont pas analysées ici ; effet éventuel sur les poids MIT : indéterminé.
3. **Gemma 1 à 3** : la définition de « Model Derivatives » englobe les modèles entraînés sur des sorties de Gemma, tandis
   que « les sorties ne sont pas des dérivés » [V]. La portée exacte pour un jeu de données construit à partir de
   sorties est ambiguë. Gemma 4 est en Apache 2.0, mais le texte de licence lié redirige vers un domaine tiers (`gemma.ai`)
   que je n'ai pas pu rattacher à Google.
4. **Llama 3.3 et 4** : emploi de sorties pour **entraîner** un modèle distribué = préfixe « Llama » obligatoire [V].
   Pour la seule évaluation, rien ne gêne la publication de résultats dans le texte lu, mais la politique d'usage
   acceptable (incorporée par renvoi, non relue ici) s'applique [?].
5. **OLMo 3** : licence Apache-2.0 sur la fiche, mais « Responsible Use Guidelines » présentées comme contraignantes
   et pouvant être modifiées par Ai2 [V]. Leur articulation avec Apache-2.0 est ambiguë ; texte lu tronqué ; aucune
   clause sur les sorties comme données d'entraînement vue [?].
6. **Mistral, Ministral, Qwen** (Apache-2.0) : aucune clause sur les sorties lue ; les fiches Mistral ajoutent
   l'interdiction de violer les droits de tiers [V]. Les fiches Qwen n'ajoutent rien [V].
7. **ICARUS** : CC BY 4.0 sur l'enregistrement, mais les métadonnées proviennent de 19 collections dont les conditions
   propres n'ont pas été vérifiées [?].

## 7. Ce qui n'a pas été fait

- Aucun temps CPU mesuré ni publié ; aucun modèle téléchargé.
- Chiffres de Banar 2023 (JOCCH), de Cetinic 2020 et de Santini (hors enquête) non relus.
- Texte de la licence Gemma 4 et politique d'usage acceptable de Llama non relus ; licences des données moissonnées par ICARUS non relues.
- Classements MMTEB lus via des agrégateurs (secondaires) : seuls les scores des fiches officielles sont cités.
