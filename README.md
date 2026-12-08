# IPRET — pipeline de données end-to-end (Talend · Snowflake · dbt · Power BI)

Projet d'**entrepôt de données** réalisé en Master 2 MIAGE (ISTIC, Université de Rennes), présenté en décembre 2026.

**IPRET** est le système de suivi des **prêts** d'un organisme de crédit : emprunteurs, prêts accordés, remboursements, et leurs référentiels (types, statuts, modes et périodicités de remboursement). L'objectif est de construire toute la chaîne de la donnée : récupérer des fichiers bruts déposés sur Google Drive, les charger dans Snowflake, les nettoyer et les modéliser en étoile avec dbt, puis les restituer dans un rapport Power BI actualisé automatiquement.

## Pipeline

```mermaid
flowchart LR
    A[Google Drive<br/>9 fichiers CSV] -->|J00 : téléchargement<br/>compte de service| B[Talend Open Studio<br/>JM_IPRET_INGESTION]
    B -->|J01 → J09 : chargement| C[(Snowflake<br/>IPRET.BRONZE<br/>9 tables brutes)]
    C -->|dbt sources| D[dbt · staging<br/>nettoyage, dédoublonnage,<br/>rejets]
    D --> E[dbt · silver<br/>dimensions + faits,<br/>snapshot SCD2]
    E --> F[dbt · gold<br/>modèle en étoile]
    F -->|fichier témoin OneDrive| G[Power Automate]
    G -->|actualisation| H[Power BI<br/>rapport IPRET]
```

| Étape | Outil | Ce qui se passe |
|---|---|---|
| 1. Ingestion | **Talend Open Studio 8** | Le job maître télécharge les 9 CSV depuis Google Drive, puis enchaîne 9 jobs de chargement vers Snowflake |
| 2. Stockage brut | **Snowflake** | Base `IPRET`, schéma `BRONZE` : 9 tables d'atterrissage, données brutes non typées |
| 3. Transformation | **dbt Core / dbt Cloud** | Architecture Bronze → Silver → Gold : nettoyage, rejets tracés, historisation SCD2, modèle en étoile, tests et documentation |
| 4. Orchestration | **Scripts + Power Automate** | `run_dbt.bat` lance dbt puis dépose un fichier témoin dans OneDrive, qui déclenche l'actualisation Power BI |
| 5. Restitution | **Power BI** | Rapport de 3 pages : vue d'ensemble, prêts, remboursements |

## 1. Ingestion avec Talend

Projet Talend `IPRET` (Talend Open Studio for Data Integration 8.0.1). Le job maître enchaîne 10 sous-jobs avec des liens `OnSubjobOk` : un sous-job ne démarre que si le précédent a réussi.

![Job maître Talend JM_IPRET_INGESTION](docs/images/talend/JM_IPRET_INGESTION.png)

**J00 — téléchargement depuis Google Drive.** Connexion par compte de service, liste des fichiers du dossier partagé, puis téléchargement de chaque fichier (`tGoogleDriveConnection` → `tGoogleDriveList` → `tFlowToIterate` → `tGoogleDriveGet`).

![Job J00_DOWNLOAD_DRIVE](docs/images/talend/J00_DOWNLOAD_DRIVE.png)

**J01 à J09 — chargement d'une table bronze.** Lecture du CSV délimité par `|` (`tFileInputDelimited`) puis écriture dans Snowflake (`tSnowflakeOutput`).

| J01 · type d'emprunteur | J07 · emprunteurs |
|---|---|
| ![J01](docs/images/talend/J01_LOAD_TB_TYPE_EMPRUNTEUR.png) | ![J07](docs/images/talend/J07_LOAD_TB_EMPRUNTEUR.png) |

Le détail des 11 jobs et leurs images sont dans [talend/README.md](talend/README.md).

## 2. Zone bronze dans Snowflake

Script : [snowflake/01_bronze_ddl.sql](snowflake/01_bronze_ddl.sql). Il crée la base `IPRET`, le schéma `BRONZE` et les 9 tables :

| Table | Contenu |
|---|---|
| `TB_EMPRUNTEUR` | Emprunteurs (civilité, nom, date de naissance, e-mail, code postal, type, statut) |
| `TB_PRET` | Prêts (date, montant, durée, taux, type, statut, périodicité) |
| `TB_REMBOURSEMENT` | Remboursements (date, montant, capital, intérêts, mode, prêt) |
| `TB_TYPE_EMPRUNTEUR`, `TB_STATUT_EMPRUNTEUR` | Référentiels emprunteurs |
| `TB_TYPE_PRET`, `TB_STATUT_PRET` | Référentiels prêts |
| `TB_MODE_REMBOURSEMENT`, `TB_PERIODICITE_REMBOURSEMENT` | Référentiels remboursements |

Les colonnes sont volontairement en `VARCHAR` : la zone bronze garde la donnée telle qu'elle arrive, et c'est dbt qui la type et la contrôle.

## 3. Transformation avec dbt

Projet dbt `ipret` : [dbt/](dbt/). Il comprend 30 modèles de staging, 17 de silver et 8 de gold, 1 snapshot, 1 seed et 5 tests unitaires.

![Lineage dbt](docs/images/dbt_lineage.png)

### Staging (bronze → modèles nettoyés)
Pour chaque table source déclarée avec `source()`, trois modèles :
- `_stg_<table>_deduplicated` nettoie les valeurs : espaces, dates en plusieurs formats, montants avec `€`, `%` ou virgule. Il numérote aussi les doublons ;
- `stg_<table>` conserve les lignes valides : première occurrence, champs obligatoires présents, clés étrangères existantes ;
- `stg_<table>_rejected` est un modèle **incrémental** qui garde chaque ligne rejetée avec son motif (`duplicate loan id`, `unknown borrower id`…).

Le **seed** `FILE_ZONE_GEOGRAPHIQUE` (codes postaux, départements, régions) enrichit les emprunteurs.

### Silver (dimensions et faits)
- Dimensions : emprunteur, type et statut, type et statut de prêt, mode et périodicité de remboursement, calendrier, code postal, département, région, pays.
- **Snapshot `snap_emprunteur`** : historisation **SCD type 2** des emprunteurs (stratégie `check` sur 8 colonnes). `dim_emprunteur` expose `VALID_FROM`, `VALID_TO` et `IS_CURRENT_VERSION`.
- Faits `fact_pret` et `fact_remboursement` : chaque fait est rattaché à la version de l'emprunteur valide à la date du prêt. Un membre inconnu (`-1`) évite de perdre une ligne dont une dimension manque.

### Gold (modèle en étoile pour Power BI)
`fact_pret`, `fact_remboursement` et les dimensions `dim_calendar`, `dim_emprunteur`, `dim_type_pret`, `dim_statut_pret`, `dim_mode_remboursement`, `dim_periodicite_remboursement`.

### Qualité
- **Tests unitaires dbt** (`unit_tests`) sur les trois couches. Ils vérifient le nettoyage et le classement des doublons, la conservation d'un prêt à l'emprunteur inconnu, et le transfert sans perte des faits vers le gold.
- Documentation générée avec `dbt docs generate`, dont le lineage ci-dessus.
- Projet exécuté avec dbt Core en local et avec dbt Cloud.

### Commandes
```bash
dbt deps
dbt seed
dbt snapshot
dbt run
dbt test
dbt docs generate && dbt docs serve
```

## 4. Orchestration

1. `JM_IPRET_INGESTION_run.bat`, export du job maître Talend, charge la zone bronze.
2. [`dbt/run_dbt.bat`](dbt/run_dbt.bat) vérifie la connexion (`dbt debug`), construit et teste tout le projet (`dbt build`), puis génère la documentation.
3. En cas de succès, le script dépose un **fichier témoin** dans un dossier OneDrive surveillé par un flux **Power Automate**, qui lance l'actualisation du jeu de données Power BI.

## 5. Restitution avec Power BI

Rapport connecté au schéma gold, sur 3 pages :

| Page | Contenu |
|---|---|
| **Vue d'ensemble** | Nombre et montant des prêts, montant remboursé ; évolution mensuelle prêts / remboursements ; répartition par type d'emprunteur, par région et par type de prêt |
| **Prêts** | Taux d'intérêt et durée moyens ; montants et nombre de prêts par mois ; répartition par statut d'emprunteur, type et statut de prêt ; détail des prêts |
| **Remboursements** | Capital et intérêts payés par mois ; répartition par mode de remboursement, région et département ; détail des remboursements |

![Power BI — vue d'ensemble](docs/images/powerbi/01_vue_ensemble.png)
![Power BI — prêts](docs/images/powerbi/02_prets.png)
![Power BI — remboursements](docs/images/powerbi/03_remboursements.png)

## Structure du dépôt

```
ipret-data-pipeline/
├── snowflake/01_bronze_ddl.sql   création de la base, du schéma et des tables bronze
├── talend/README.md              description des 11 jobs Talend
├── dbt/                          projet dbt (models, snapshots, seeds, macros, run_dbt.bat)
└── docs/images/                  captures : jobs Talend, lineage dbt, rapport Power BI
```

## Ce qui n'est pas dans le dépôt

- **Les données sources** : les CSV de prêts, de remboursements et d'emprunteurs font plusieurs dizaines de Mo.
- **Les identifiants** : `profiles.yml` de dbt, clé JSON du compte de service Google, connexion Snowflake. Les fichiers `.item` et les `.jar` exportés par Talend contiennent ces paramètres de connexion, c'est pourquoi les jobs sont documentés par leurs images et leur description.
- Pour rejouer le projet dbt, créez un `profiles.yml` avec un profil `ipret` pointant vers votre compte Snowflake (base `IPRET`).
