package require Tk

# --- 1. Détection de la distribution (fallback si learncli.c ne la fournit pas) ---
if {![info exists distro] || $distro eq ""} {
    set distro "linux"
    if {[file exists "/etc/os-release"]} {
        set f [open "/etc/os-release" r]
        set content [string tolower [read $f]]
        close $f
        if {[string first "debian" $content] >= 0 || [string first "ubuntu" $content] >= 0 || [string first "mint" $content] >= 0} {
            set distro "debian"
        } elseif {[string first "fedora" $content] >= 0 || [string first "rhel" $content] >= 0 || [string first "centos" $content] >= 0} {
            set distro "fedora"
        } elseif {[string first "arch" $content] >= 0 || [string first "manjaro" $content] >= 0} {
            set distro "arch"
        } elseif {[string first "suse" $content] >= 0 || [string first "opensuse" $content] >= 0} {
            set distro "suse"
        }
    }
}

# --- 2. Détection automatique de la langue (FR si LANG commence par "fr", sinon EN) ---
set lang "en"
if {[info exists env(LANG)] && [string match "fr*" [string tolower $env(LANG)]]} {
    set lang "fr"
}

if {$lang eq "fr"} {
    array set tr {
        title         "LearnCLI - Premiers pas Linux"
        search_frame  " Exprimez votre besoin (ex: lister fichiers, créer un dossier, compiler) "
        search_btn    "Chercher"
        confirm_btn   "Valider ce choix"
        p1_frame      " 1. Fonctionnalité & Options "
        choose_lbl    "Choisir une action :"
        p2_frame      " 2. Commande (modifiable à la main) "
        run_btn       "Exécuter"
        clear_btn     "Effacer résultat"
        read_chk      "J'ai lu l'explication"
        p3_frame      " 3. Explications pédagogiques "
        p4_frame      " 4. Résultat de la commande "
        done_msg      "--- Commande terminée ---"
        not_found     "Aucune commande trouvée pour :"
        try_msg       "Essayez : lister fichiers, dossier, copier, supprimer, compiler, installer, chmod, ssh..."
        suggest_lbl   "Suggestion :"
        suggest_hint  "Cliquez sur « Valider ce choix » pour afficher ses options."
        conf_file     "commands.conf"
        missing_title "Fichier manquant"
        missing_msg   "Le fichier de commandes est introuvable dans le dossier courant :"
        pkg_auto      "📦 GESTIONNAIRE CHOISI AUTOMATIQUEMENT :"
        pkg_note      "   Cette commande est adaptée à votre distribution actuelle.\n   Sur une autre famille Linux, seule la commande change :"
        sudo_title    "🔑 POURQUOI LA COMMANDE « sudo » EST-ELLE REQUISE ?"
        sudo_body     "   Installer un logiciel modifie des dossiers protégés du système.\n   • sudo (« SuperUser DO ») vous accorde temporairement les droits administrateur\n     (comme la fenêtre de confirmation sous Windows).\n   • Votre mot de passe vous sera demandé : c'est normal qu'aucun caractère ni étoile ne s'affiche."
        opts_title    "⚙️ OPTIONS ACTIVES :"
        rm_warn       "⚠️ ATTENTION : rm supprime définitivement sans passer par la corbeille !"
    }
} else {
    array set tr {
        title         "LearnCLI - First Steps on Linux"
        search_frame  " Describe what you want to do (e.g. list files, create folder, compile) "
        search_btn    "Search"
        confirm_btn   "Use this command"
        p1_frame      " 1. Action & Options "
        choose_lbl    "Choose an action:"
        p2_frame      " 2. Command (editable manually) "
        run_btn       "Run"
        clear_btn     "Clear output"
        read_chk      "I have read the explanation"
        p3_frame      " 3. Pedagogical Explanation "
        p4_frame      " 4. Command Output "
        done_msg      "--- Command finished ---"
        not_found     "No command found for:"
        try_msg       "Try: list files, folder, copy, delete, compile, install, chmod, ssh..."
        suggest_lbl   "Suggestion:"
        suggest_hint  "Click \"Use this command\" to load its options."
        conf_file     "commands_en.conf"
        missing_title "Missing file"
        missing_msg   "Command catalog file not found in the current directory:"
        pkg_auto      "📦 PACKAGE MANAGER SELECTED AUTOMATICALLY:"
        pkg_note      "   This command matches your current Linux distribution.\n   On another family, only the package manager changes:"
        sudo_title    "🔑 WHY IS THE « sudo » COMMAND REQUIRED?"
        sudo_body     "   Installing software modifies protected system directories.\n   • sudo (\"SuperUser DO\") temporarily grants administrator rights\n     (similar to the Windows UAC confirmation prompt).\n   • When typing your password, it is normal that no characters or stars appear."
        opts_title    "⚙️ ACTIVE OPTIONS:"
        rm_warn       "⚠️ WARNING: rm deletes permanently without using the Trash!"
    }
}

# --- 3. Registre dynamique des commandes ---
set cmd_list {}
array set cmd_data {}

proc add_cmd {name base kw desc inputs checks} {
    global cmd_list cmd_data
    lappend cmd_list $name
    set cmd_data($name,base)   $base
    set cmd_data($name,kw)     $kw
    set cmd_data($name,desc)   $desc
    set cmd_data($name,inputs) $inputs
    set cmd_data($name,checks) $checks
}

if {[file exists $tr(conf_file)]} {
    source -encoding utf-8 $tr(conf_file)
} else {
    tk_messageBox -icon error -title $tr(missing_title) -message "$tr(missing_msg) $tr(conf_file)"
    exit 1
}

# --- 4. Interface principale ---
wm title . "$tr(title) ($distro)"
wm geometry . "1050x700"

set search_query ""
set suggested_action ""
set current_action [lindex $cmd_list 0]
set read_confirm 0
array set opt_vals {}

# Barre de recherche en haut
ttk::labelframe .search -text $tr(search_frame) -padding 8
pack .search -fill x -padx 10 -pady {10 5}

ttk::entry .search.entry -textvariable search_query -font {Sans 11}
ttk::button .search.btn -text $tr(search_btn) -command do_search
ttk::button .search.val -text $tr(confirm_btn) -command confirm_suggestion -state disabled

pack .search.entry -side left -fill x -expand 1 -padx {0 6}
pack .search.btn -side left -padx {0 6}
pack .search.val -side left

bind .search.entry <Return> do_search

# Panneau vertical principal (Haut : Volets 1/2/3 | Bas : Volet 4)
ttk::panedwindow .vpane -orient vertical
pack .vpane -fill both -expand 1 -padx 10 -pady {5 10}

ttk::panedwindow .hpane -orient horizontal
.vpane add .hpane -weight 3

# Volet 1 : Fonctionnalité & Options
ttk::labelframe .p1 -text $tr(p1_frame) -padding 10
.hpane add .p1 -weight 1

ttk::label .p1.lbl -text $tr(choose_lbl) -font {Sans 10 bold}
pack .p1.lbl -anchor w -pady {0 4}

ttk::combobox .p1.combo -values $cmd_list -textvariable current_action -state readonly -width 32
pack .p1.combo -fill x -pady {0 10}
bind .p1.combo <<ComboboxSelected>> build_options

ttk::frame .p1.opts
pack .p1.opts -fill both -expand 1

# Colonne droite : Volet 2 + Volet 3
ttk::panedwindow .vpane_right -orient vertical
.hpane add .vpane_right -weight 2

# Volet 2 : Commande
ttk::labelframe .p2 -text $tr(p2_frame) -padding 10
.vpane_right add .p2 -weight 2

text .p2.cmd -height 4 -font {Monospace 11} -wrap word -relief solid -borderwidth 1 -background {#f8fafc}
pack .p2.cmd -fill both -expand 1

ttk::frame .p2.btns
pack .p2.btns -fill x -pady {8 0}

ttk::button .p2.btns.run -text $tr(run_btn) -command run_command -state disabled
ttk::button .p2.btns.clear -text $tr(clear_btn) -command clear_output
ttk::checkbutton .p2.btns.read -text $tr(read_chk) -variable read_confirm -command toggle_run_btn

pack .p2.btns.run -side left -padx {0 6}
pack .p2.btns.clear -side left -padx {0 12}
pack .p2.btns.read -side left

# Volet 3 : Explications pédagogiques
ttk::labelframe .p3 -text $tr(p3_frame) -padding 10
.vpane_right add .p3 -weight 3

text .p3.exp -font {Sans 10} -wrap word -relief solid -borderwidth 1 -background {#ffffff} -state disabled
pack .p3.exp -fill both -expand 1

# Tags visuels pour inciter à la lecture
.p3.exp tag configure title -font {Sans 10 bold} -foreground {#0b5394} -spacing1 6 -spacing3 2
.p3.exp tag configure warn  -font {Sans 10 bold} -foreground {#b45309} -background {#fef3c7} -spacing1 6 -spacing3 2
.p3.exp tag configure body  -font {Sans 10} -foreground {#1f2937} -lmargin1 12 -lmargin2 12

# Volet 4 : Résultat de la commande
ttk::labelframe .p4 -text $tr(p4_frame) -padding 10
.vpane add .p4 -weight 2

text .p4.out -font {Monospace 10} -wrap word -background {#1e1e1e} -foreground {#f0f0f0} -insertbackground white
pack .p4.out -fill both -expand 1

# --- 5. Procédures ---
proc normalize {txt} {
    set txt [string tolower [string trim $txt]]
    return [string map {
        é e è e ê e ë e
        à a â a ä a
        î i ï i
        ô o ö o
        ù u û u ü u
        ç c
    } $txt]
}

proc set_explanation {txt} {
    .p3.exp configure -state normal
    .p3.exp delete 1.0 end

    foreach line [split $txt "\n"] {
        if {[string match "🔑*" $line] || [string match "⚠*" $line]} {
            .p3.exp insert end "$line\n" warn
        } elseif {[string match "📦*" $line] || [string match "⚙*" $line] || [string match "•*" $line]} {
            .p3.exp insert end "$line\n" title
        } else {
            .p3.exp insert end "$line\n" body
        }
    }

    .p3.exp configure -state disabled
}

proc toggle_run_btn {} {
    global read_confirm
    if {$read_confirm} {
        .p2.btns.run configure -state normal
    } else {
        .p2.btns.run configure -state disabled
    }
}

proc do_search {} {
    global search_query suggested_action cmd_list cmd_data tr
    set q [normalize $search_query]
    if {$q eq ""} { return }

    set best_score 0
    set best_name ""

    foreach name $cmd_list {
        set score 0
        foreach kw [regexp -all -inline {\S+} $cmd_data($name,kw)] {
            set kw [normalize $kw]
            if {$kw ne "" && [string first $kw $q] >= 0} {
                incr score
            }
        }
        if {$score > $best_score} {
            set best_score $score
            set best_name $name
        }
    }

    if {$best_name eq ""} {
        set suggested_action ""
        .search.val configure -state disabled
        set_explanation "$tr(not_found) \"$search_query\"\n$tr(try_msg)"
        return
    }

    set suggested_action $best_name
    .search.val configure -state normal
    .p2.cmd delete 1.0 end
    .p2.cmd insert end $cmd_data($best_name,base)
    set_explanation "$tr(suggest_lbl) $best_name ($cmd_data($best_name,base))\n$cmd_data($best_name,desc)\n\n$tr(suggest_hint)"
}

proc confirm_suggestion {} {
    global suggested_action current_action
    if {$suggested_action ne ""} {
        set current_action $suggested_action
        build_options
    }
}

proc build_options {} {
    global current_action cmd_data opt_vals
    foreach w [winfo children .p1.opts] {
        destroy $w
    }

    if {![info exists cmd_data($current_action,base)]} { return }

    # Champs texte (inputs)
    foreach inp $cmd_data($current_action,inputs) {
        lassign $inp var label default prefix
        set opt_vals($var) $default
        ttk::label .p1.opts.lbl_$var -text $label
        pack .p1.opts.lbl_$var -anchor w -pady {4 1}
        ttk::entry .p1.opts.ent_$var -textvariable opt_vals($var)
        pack .p1.opts.ent_$var -fill x -pady {0 4}
        bind .p1.opts.ent_$var <KeyRelease> update_cmd
    }

    # Cases à cocher (checks)
    foreach chk $cmd_data($current_action,checks) {
        lassign $chk var label flag def cexp
        set opt_vals($var) $def
        ttk::checkbutton .p1.opts.chk_$var -text $label -variable opt_vals($var) -command update_cmd
        pack .p1.opts.chk_$var -anchor w -pady 2
    }

    update_cmd
}

proc update_cmd {} {
    global current_action cmd_data opt_vals distro tr read_confirm

    set base $cmd_data($current_action,base)
    set exp "$cmd_data($current_action,desc)\n\n"

    if {$base eq "AUTO_INSTALL"} {
        if {$distro eq "debian"} {
            set cmd "sudo apt install"
            set pkg_mgr "apt (Debian / Ubuntu / Mint)"
        } elseif {$distro eq "fedora"} {
            set cmd "sudo dnf install"
            set pkg_mgr "dnf (Fedora / RHEL)"
        } elseif {$distro eq "arch"} {
            set cmd "sudo pacman -S"
            set pkg_mgr "pacman (Arch / Manjaro)"
        } elseif {$distro eq "suse"} {
            set cmd "sudo zypper install"
            set pkg_mgr "zypper (openSUSE)"
        } else {
            set cmd "sudo apt install"
            set pkg_mgr "apt (default — '$distro' unrecognized)"
        }

        set exp "$tr(pkg_auto) $pkg_mgr\n"
        append exp "$tr(pkg_note)\n"
        append exp "   • Debian / Ubuntu : sudo apt install <pkg>\n"
        append exp "   • Fedora / RHEL   : sudo dnf install <pkg>\n"
        append exp "   • openSUSE        : sudo zypper install <pkg>\n"
        append exp "   • Arch / Manjaro  : sudo pacman -S <pkg>\n\n"
        append exp "$tr(sudo_title)\n$tr(sudo_body)\n\n"
        append exp "$tr(opts_title)\n"

        foreach c $cmd_data($current_action,checks) {
            lassign $c var label flag def cexp
            if {$opt_vals($var)} {
                if {$flag eq "SIM"} {
                    if {$distro eq "debian"} { append cmd " -s" } \
                    elseif {$distro eq "fedora"} { append cmd " --setopt=tsflags=test" } \
                    elseif {$distro eq "suse"} { append cmd " --dry-run" } \
                    elseif {$distro eq "arch"} { append cmd " -p" }
                } elseif {$flag eq "YES"} {
                    if {$distro eq "arch"} { append cmd " --noconfirm" } else { append cmd " -y" }
                }
                append exp "$cexp\n"
            }
        }
        set pkg [string trim $opt_vals(inst_pkg)]
        if {$pkg ne ""} { append cmd " $pkg" }
    } else {
        set cmd $base
        if {$base eq "rm"} {
            append exp "$tr(rm_warn)\n\n"
        }

        set active_opts ""
        foreach c $cmd_data($current_action,checks) {
            lassign $c var label flag def cexp
            if {$opt_vals($var)} {
                append cmd " $flag"
                append active_opts "$cexp\n"
            }
        }
        foreach inp $cmd_data($current_action,inputs) {
            lassign $inp var label default prefix
            set val [string trim $opt_vals($var)]
            if {$val ne ""} {
                if {$prefix ne ""} {
                    append cmd " $prefix $val"
                } else {
                    append cmd " $val"
                }
            }
        }
        if {$active_opts ne ""} {
            append exp "$tr(opts_title)\n$active_opts"
        }
    }

    .p2.cmd delete 1.0 end
    .p2.cmd insert end $cmd
    set_explanation $exp

    # Pause lecture obligatoire pour sudo et rm
    set read_confirm 0
    .p2.btns.run configure -state disabled
}

proc clear_output {} {
    .p4.out delete 1.0 end
}

proc run_command {} {
    global tr
    set cmd [string trim [.p2.cmd get 1.0 end]]
    if {$cmd eq ""} { return }

    .p4.out insert end "$ $cmd\n"

    if {[string match "sudo *" $cmd]} {
        # Crée une petite fenêtre modale pour demander le mot de passe
        set pwd [ask_sudo_password]
        if {$pwd eq ""} {
            .p4.out insert end "--- Cancelled (no password entered) ---\n\n"
            .p4.out see end
            return
        }

        # Remplace "sudo " par "sudo -S " pour lire le mot de passe depuis l'entrée standard
        set sudo_cmd [string replace $cmd 0 4 "sudo -S "]
        if {[catch {exec sh -c "printf '%s\\n' \"$pwd\" | $sudo_cmd 2>&1"} result]} {
            .p4.out insert end "$result\n"
        } else {
            .p4.out insert end "$result\n"
        }
    } else {
        if {[catch {exec sh -c "$cmd 2>&1"} result]} {
            .p4.out insert end "$result\n"
        } else {
            .p4.out insert end "$result\n"
        }
    }

    .p4.out insert end "$tr(done_msg)\n\n"
    .p4.out see end
}

proc ask_sudo_password {} {
    global lang sudo_pwd_val
    set sudo_pwd_val ""

    toplevel .pwd_dlg
    if {$lang eq "fr"} {
        wm title .pwd_dlg "Authentification sudo"
        set msg "Cette commande nécessite les droits administrateur.\nEntrez votre mot de passe :"
        set ok_txt "Valider"
        set cancel_txt "Annuler"
    } else {
        wm title .pwd_dlg "sudo Authentication"
        set msg "This command requires administrator privileges.\nEnter your password:"
        set ok_txt "OK"
        set cancel_txt "Cancel"
    }
    wm transient .pwd_dlg .
    wm resizable .pwd_dlg 0 0

    ttk::label .pwd_dlg.lbl -text $msg -padding {15 12 15 6}
    ttk::entry .pwd_dlg.ent -textvariable sudo_pwd_val -show "*" -width 30
    ttk::frame .pwd_dlg.btns -padding {15 10 15 12}

    ttk::button .pwd_dlg.btns.ok -text $ok_txt -command {destroy .pwd_dlg}
    ttk::button .pwd_dlg.btns.cancel -text $cancel_txt -command {set sudo_pwd_val ""; destroy .pwd_dlg}

    pack .pwd_dlg.lbl -anchor w
    pack .pwd_dlg.ent -padx 15 -fill x
    pack .pwd_dlg.btns -fill x
    pack .pwd_dlg.btns.cancel -side right -padx {6 0}
    pack .pwd_dlg.btns.ok -side right

    bind .pwd_dlg.ent <Return> {destroy .pwd_dlg}
    bind .pwd_dlg <Escape> {set sudo_pwd_val ""; destroy .pwd_dlg}

    focus .pwd_dlg.ent
    grab .pwd_dlg
    tkwait window .pwd_dlg

    return $sudo_pwd_val
}

# --- 6. Initialisation & proportions des volets ---
build_options
update idletasks
.vpane_right sashpos 0 155
.vpane sashpos 0 440
