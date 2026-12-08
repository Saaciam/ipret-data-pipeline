@echo off
setlocal
chcp 65001 >nul
pushd "%~dp0" || exit /b 1

if not exist "dbt_project.yml" (
    echo ERREUR : placez ce fichier a la racine du projet dbt IPRET.
    goto :error
)

rem Dossier OneDrive Entreprise surveille par Power Automate.
set "TRIGGER_DIR=%USERPROFILE%\OneDrive\IPRET_TRIGGER"

if not defined TRIGGER_DIR goto :folder_error
if not exist "%TRIGGER_DIR%\." goto :folder_error

if exist ".venv\Scripts\activate.bat" (
    call ".venv\Scripts\activate.bat"
    if errorlevel 1 goto :error
) else if exist "..\.venv\Scripts\activate.bat" (
    call "..\.venv\Scripts\activate.bat"
    if errorlevel 1 goto :error
)

where dbt >nul 2>&1
if errorlevel 1 (
    echo ERREUR : dbt introuvable. Activez votre environnement virtuel.
    goto :error
)

echo [1/4] Verification de la connexion Snowflake
call dbt debug
if errorlevel 1 goto :error

echo [2/4] Construction du projet IPRET
call dbt build --exclude test_type:data path:models/example
if errorlevel 1 goto :error

echo [3/4] Generation de la documentation
call dbt docs generate
if errorlevel 1 goto :error

echo.
echo SUCCES : pipeline dbt IPRET termine.
echo [4/4] Signal de fin dbt pour Power Automate

:unique_file
set "TRIGGER_FILE=%TRIGGER_DIR%\dbt_success_%RANDOM%_%RANDOM%_%RANDOM%.txt"
if exist "%TRIGGER_FILE%" goto :unique_file

>"%TRIGGER_FILE%" echo IPRET - dbt SUCCESS - %DATE% %TIME%
if errorlevel 1 goto :trigger_error
if not exist "%TRIGGER_FILE%" goto :trigger_error

echo Fichier cree : "%TRIGGER_FILE%"
echo SUCCES : dbt termine et signal depose dans OneDrive.
echo Power Automate doit encore declencher et terminer l actualisation Power BI.
popd
exit /b 0

:error
echo ECHEC : consultez les messages ci-dessus et logs\dbt.log.
popd
exit /b 1

:folder_error
echo ERREUR : dossier OneDrive IPRET_TRIGGER introuvable.
echo Verifiez la synchronisation OneDrive Entreprise et TRIGGER_DIR dans ce BAT.
popd
exit /b 1

:trigger_error
echo ECHEC : dbt a reussi mais le fichier temoin n a pas pu etre cree.
echo Verifiez le chemin et les droits du dossier OneDrive.
popd
exit /b 1
