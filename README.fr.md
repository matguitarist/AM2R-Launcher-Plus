# AM2R Launcher Plus

> [English version](README.md)

Une app Mac native pour Apple Silicon qui transforme votre propre copie d’AM2R 1.1 en dernière version des [Community Updates](https://github.com/AM2R-Community-Developers) et la lance nativement, sans Rosetta.

**[Télécharger AM2R Launcher Plus](https://github.com/matguitarist/AM2R-Launcher-Plus/releases/latest/download/AM2RLauncherPlus.dmg)** · macOS 26 ou plus récent, Apple Silicon.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/play-dark.webp">
  <img src="docs/screenshots/play-light.webp" alt="Page Jouer d’AM2R Launcher Plus avec réglages d’affichage">
</picture>

- **Installation :** glissez `AM2R_11.zip` (ou un `.7z` ou son dossier) sur la fenêtre. L’app vérifie qu’il s’agit bien de la version 1.1, télécharge le correctif Mac et l’applique avec son décodeur xdelta intégré. Aucun autre outil n’est nécessaire.
- **Jeu natif :** tourne sur [Butterscotch](https://github.com/ButterscotchRunner/Butterscotch), un moteur GameMaker open source compilé pour Apple Silicon. Chaque profil peut aussi revenir au moteur officiel via Rosetta.
- **Réglages par profil :** affichage, filtres CRT et lignes de balayage, manette adaptée au Mac et langue du jeu directement sous le bouton Jouer.
- **Toujours à jour :** signale chaque nouvelle version des Community Updates et applique la mise à jour dans le même profil en conservant sauvegardes et réglages. Le lanceur se met à jour avec Sparkle.
- **Profils :** renommer, dupliquer, afficher dans le Finder et supprimer en conservant éventuellement les sauvegardes. Le dossier de données peut être déplacé sur un autre disque.

## Prérequis

- Un Mac Apple Silicon sous macOS 26 ou plus récent.
- Votre propre copie d’AM2R 1.1. **Ce projet ne contient aucun fichier du jeu** et n’en télécharge jamais.

## Installation

Téléchargez le DMG depuis [Releases](https://github.com/matguitarist/AM2R-Launcher-Plus/releases), ouvrez-le et glissez AM2R Launcher Plus dans Applications.

## Compiler depuis les sources

```sh
./build.sh --open        # compile, signe et installe ~/Applications/AM2RLauncherPlus.app
swift test --scratch-path ~/Library/Developer/AM2RLauncherPlus/test-build
```

`build.sh` clone, corrige et compile aussi Butterscotch (`tools/build-butterscotch.sh`).

## Licence

AM2R Launcher Plus est un logiciel libre sous licence GNU GPL v3.0 ou ultérieure (`LICENSE`).

Le moteur inclus, Butterscotch, est sous AGPL-3.0 (`Contents/Helpers/AM2R.app`), accompagné de sa licence, du commit amont (`Engine/BUTTERSCOTCH_COMMIT`) et de nos correctifs (`patches/butterscotch/`). Projet non officiel, sans lien avec DoctorM64, les AM2R Community Developers ni Nintendo.
