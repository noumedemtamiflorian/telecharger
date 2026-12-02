# telecharger

Téléchargeur multimédia interactif, rapide et résilient basé sur `yt-dlp`, utilisable sur **Android (Termux)**, **Linux**, **macOS**, **WSL** et **Windows (Git Bash)**.

## Nouveautés v4.4

- **Reprise des playlists** : une playlist interrompue (espace disque plein, `Ctrl+C`, coupure réseau) reprend désormais en mode playlist avec son profil, sa sélection et l'archive anti-doublons, plutôt que fichier par fichier.
- **Gestionnaire de playlists (`p`)** : suivi de l'avancement, téléchargement par lots de N vidéos (pratique quand l'espace est limité), et changement de qualité ou de sélection.
- **Gestion groupée des inachevés (`i`)** : regroupement par vidéo (flux vidéo/audio + `.aria2`/`.ytdl`), tri par taille reçue, suppression en un clic des fichiers vides (`0 o`) ou par plage.
- **Collecteur de pages paginées (`c`)** : donne une page de catalogue (ex. `?page=2`, `/page/2/`, bouton *Suivant*, ou `{page}`) et une plage de pages (ex. `1:5`) pour extraire automatiquement les liens vidéo, filtrer, exporter en `.txt` ou lancer en file d'attente.
- **Connexion simplifiée (`o` / `Options > 9`)** : utilisez directement la session de votre navigateur (`--cookies-from-browser` : Firefox, Chrome, Brave, Edge…) ou un fichier `cookies.txt`, avec proposition de connexion et relance immédiate sur vidéo restreinte.
- **Traversée automatique des vidéos privées en playlist (`Options > 11`)** : activée par défaut, une vidéo privée ou indisponible n'interrompt plus le téléchargement du reste de la playlist.
- **Suppression sélective sans retéléchargement** : supprimez tout ou partie des vidéos déjà transférées tout en conservant leur identifiant dans `~/.telecharger_archive.txt` pour ne pas les retélécharger lors de la reprise.
- **Détection d'espace disque saturé** : arrêt immédiat et propre en cas de disque plein (`No space left on device`), avec sauvegarde de la progression.

## Nouveautés v4.3

- **Multiplateforme** : fonctionne sur Termux/Android, Linux, macOS (compatible avec le Bash 3.2 d'origine), WSL et Windows Git Bash.
- **Intégration adaptée à chaque OS** : lecture du presse-papiers (`termux-clipboard-get`, `pbpaste`, `wl-paste`/`xclip`/`xsel`, `/dev/clipboard`/PowerShell), notifications (`termux-notification`, `osascript`, `notify-send`), anti-veille (`termux-wake-lock`, `caffeinate`) et dossier de téléchargement détecté automatiquement.
- **Installation simplifiée** : option `--install` et script `install.sh` universel.

## Installation rapide (tous systèmes)

En une commande :

```bash
curl -fsSL https://raw.githubusercontent.com/noumedemtamiflorian/telecharger/main/install.sh | bash
```

Ou via `git clone` :

```bash
git clone https://github.com/noumedemtamiflorian/telecharger.git
cd telecharger
bash install.sh
```

> Sous Linux/macOS/Git Bash, si `~/.local/bin` n'est pas encore dans votre `PATH`, ajoutez :
> ```bash
> export PATH="$HOME/.local/bin:$PATH"
> ```

## Prérequis

Requis : `yt-dlp`, `ffmpeg`, `python3` (v3+)
Optionnels (recommandés) : `aria2` (mode turbo multi-connexions) et `curl_cffi` (imitation de navigateur pour les sites protégés).

Le script propose d'installer les dépendances manquantes au premier lancement, ou vous pouvez les installer à l'avance :

- **Android (Termux)** :
  ```bash
  termux-setup-storage
  pkg update && pkg install -y python ffmpeg aria2 termux-api
  pip install yt-dlp curl_cffi
  ```
- **Debian / Ubuntu / WSL** :
  ```bash
  sudo apt update && sudo apt install -y python3 python3-pip ffmpeg aria2 libnotify-bin
  pip3 install yt-dlp curl_cffi
  ```
- **Fedora** :
  ```bash
  sudo dnf install -y python3 python3-pip ffmpeg aria2 libnotify
  pip3 install yt-dlp curl_cffi
  ```
- **Arch Linux** :
  ```bash
  sudo pacman -S python python-pip ffmpeg yt-dlp aria2 libnotify
  pip install curl_cffi
  ```
- **macOS (Homebrew)** :
  ```bash
  brew install python ffmpeg yt-dlp aria2
  pip3 install curl_cffi
  ```
- **Windows (Git Bash)** :
  Dans PowerShell :
  ```powershell
  winget install Python.Python.3.12 Gyan.FFmpeg yt-dlp.yt-dlp aria2.aria2
  pip install curl_cffi
  ```
  Puis lancez `telecharger` depuis **Git Bash** (ou **WSL**).

## Utilisation

```bash
telecharger                      # Mode interactif (presse-papiers, fiche vidéo, menu formats)
telecharger URL                  # Interactif avec lien pré-rempli
telecharger -a URL [profil]      # Mode automatique sans menu
telecharger --install            # Installe 'telecharger' dans le PATH
telecharger --install-share      # Active "Partager > Termux" (Android uniquement)
telecharger -h                   # Affiche l'aide
```

**Profils disponibles pour `-a` :** `max` (défaut), `1080`, `720`, `480`, `360`, `mp3`, `m4a`.

Exemple :
```bash
telecharger -a "https://www.youtube.com/watch?v=..." mp3
```

## Fichiers locaux (non versionnés)

Vos préférences et journaux restent strictement locaux dans `$HOME` :
- `~/.telecharger.conf` : options (dossier cible, sous-titres, mode turbo, cookies, etc.)
- `~/.telecharger_history.log` : historique (détection anti-doublons)
- `~/.telecharger_errors.log` : journal d'erreurs
- `~/.telecharger_archive.txt` : archive des playlists (empêche de retélécharger les vidéos déjà téléchargées ou supprimées après transfert)
- `~/.telecharger_playlists.json` : suivi des playlists en cours (reprise, lots et gestion des vidéos)
