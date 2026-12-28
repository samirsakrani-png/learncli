# LearnCLI

A lightweight, pedagogical GUI (inspired by LibreOffice Math) designed to help Linux beginners — especially students coming from Windows — **understand and read** essential terminal commands instead of blindly clicking *"Next → Next → Finish"*.

Built with a tiny **C loader + Tcl/Tk UI + editable `.conf` catalogs** (no heavy dependencies, zero recompilation needed to add commands or languages).

## Features

- **4-Pane pedagogical layout**: Action & options, live editable command, structured explanation, and command output.
- **Distribution-aware package manager**: Automatically detects Debian/Ubuntu (`apt`), Fedora/RHEL (`dnf`), Arch/Manjaro (`pacman`), or openSUSE (`zypper`), while showing equivalents and explaining the role of `sudo`.
- **Active reading by default**: The *"I have read the explanation"* checkbox starts **unchecked** on every command, keeping the Run button disabled until the user intentionally acknowledges it.
- **Bilingual (FR / EN) out of the box**: Automatically follows the system `LANG` environment variable.
- **Core commands included**: `cd`, `ls`, `mkdir`, `cp`, `mv`, `rm`, `find`, `df`, `gcc`, `chmod`, `ssh`, `scp`, `rsync`, and `AUTO_INSTALL`.

## Build & Run

### Debian / Ubuntu / Linux Mint
```bash
sudo apt install gcc tcl-dev tk-dev
gcc learncli.c -o learncli -I/usr/include/tcl8.6 -ltk8.6 -ltcl8.6
./learncli
```
### Fedora / RHEL
```bash
sudo dnf install gcc tcl-devel tk-devel
gcc learncli.c -o learncli -ltk -ltcl
./learncli
```

### Test a specific language
```bash
LANG=en_US.UTF-8 ./learncli
LANG=fr_FR.UTF-8 ./learncli
```

### Status & Feedback WelcomeStatus & Feedback Welcome

This is an early work-in-progress prototype developed for teaching Linux basics to engineering students. Feedback, criticism, and ideas are very welcome — especially on:

    Are these core commands the right starting set for Windows migrants?

    Is the mandatory "I have read the explanation" checkbox helpful or too strict?

    What is the cleanest way to handle interactive sudo / ssh password prompts?

### Version française (résumé)

LearnCLI est une petite interface pédagogique inspirée de LibreOffice Math pour aider les débutants Linux (notamment les étudiants habitués à Windows) à lire et comprendre les commandes essentielles plutôt que de cliquer par réflexe. Elle s'appuie sur un chargeur C minimaliste, une interface Tcl/Tk et des fichiers de configuration séparés (commands.conf / commands_en.conf).

<img width="1121" height="1000" alt="image" src="https://github.com/user-attachments/assets/fa875bb9-10f6-4d71-aa7a-5a0237bff897" />
