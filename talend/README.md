# Jobs Talend — projet IPRET

Talend Open Studio for Data Integration 8.0.1, projet `IPRET`. Le job maître est exporté en script autonome (`JM_IPRET_INGESTION_run.bat`), lancé avant dbt.

Les sources des jobs (`.item`) et les exports compilés (`.jar`) ne sont pas publiés : ils contiennent les paramètres de connexion à Snowflake et à Google Drive.

## Job maître — `JM_IPRET_INGESTION`

Dix `tRunJob` reliés par `OnSubjobOk` : si un job échoue, la chaîne s'arrête.

![JM_IPRET_INGESTION](../docs/images/talend/JM_IPRET_INGESTION.png)

## `J00_DOWNLOAD_DRIVE` — téléchargement Google Drive

| Composant | Rôle |
|---|---|
| `tGoogleDriveConnection` | Connexion avec le compte de service Google |
| `tGoogleDriveList` | Liste des fichiers du dossier partagé |
| `tFlowToIterate` | Une itération par fichier |
| `tGoogleDriveGet` | Téléchargement du fichier dans le dossier local de travail |

![J00_DOWNLOAD_DRIVE](../docs/images/talend/J00_DOWNLOAD_DRIVE.png)

## `J01` à `J09` — chargement de la zone bronze

Chaque job lit un CSV (séparateur `|`, ligne d'en-tête) avec `tFileInputDelimited` et l'écrit dans la table Snowflake correspondante avec `tSnowflakeOutput`. J01 affiche aussi les lignes lues (`tLogRow`), pour le contrôle.

| Job | Fichier source | Table Snowflake |
|---|---|---|
| J01_LOAD_TB_TYPE_EMPRUNTEUR | `TB_TYPE_EMPRUNTEUR.csv` | `IPRET.BRONZE.TB_TYPE_EMPRUNTEUR` |
| J02_LOAD_TB_STATUT_EMPRUNTEUR | `TB_STATUT_EMPRUNTEUR.csv` | `IPRET.BRONZE.TB_STATUT_EMPRUNTEUR` |
| J03_LOAD_TB_TYPE_PRET | `TB_TYPE_PRET.csv` | `IPRET.BRONZE.TB_TYPE_PRET` |
| J04_LOAD_TB_STATUT_PRET | `TB_STATUT_PRET.csv` | `IPRET.BRONZE.TB_STATUT_PRET` |
| J05_LOAD_TB_MODE_REMBOURSEMENT | `TB_MODE_REMBOURSEMENT.csv` | `IPRET.BRONZE.TB_MODE_REMBOURSEMENT` |
| J06_LOAD_TB_PERIODICITE_REMBOURSEMENT | `TB_PERIODICITE_REMBOURSEMENT.csv` | `IPRET.BRONZE.TB_PERIODICITE_REMBOURSEMENT` |
| J07_LOAD_TB_EMPRUNTEUR | `TB_EMPRUNTEUR.csv` | `IPRET.BRONZE.TB_EMPRUNTEUR` |
| J08_LOAD_TB_PRET | `TB_PRET.csv` | `IPRET.BRONZE.TB_PRET` |
| J09_LOAD_TB_REMBOURSEMENT | `TB_REMBOURSEMENT.csv` | `IPRET.BRONZE.TB_REMBOURSEMENT` |

Les référentiels sont chargés en premier, puis les emprunteurs, les prêts et enfin les remboursements.

| | |
|---|---|
| **J01** ![J01](../docs/images/talend/J01_LOAD_TB_TYPE_EMPRUNTEUR.png) | **J02** ![J02](../docs/images/talend/J02_LOAD_TB_STATUT_EMPRUNTEUR.png) |
| **J03** ![J03](../docs/images/talend/J03_LOAD_TB_TYPE_PRET.png) | **J04** ![J04](../docs/images/talend/J04_LOAD_TB_STATUT_PRET.png) |
| **J05** ![J05](../docs/images/talend/J05_LOAD_TB_MODE_REMBOURSEMENT.png) | **J06** ![J06](../docs/images/talend/J06_LOAD_TB_PERIODICITE_REMBOURSEMENT.png) |
| **J07** ![J07](../docs/images/talend/J07_LOAD_TB_EMPRUNTEUR.png) | **J08** ![J08](../docs/images/talend/J08_LOAD_TB_PRET.png) |
| **J09** ![J09](../docs/images/talend/J09_LOAD_TB_REMBOURSEMENT.png) | |
