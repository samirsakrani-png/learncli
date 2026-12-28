#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <tcl.h>
#include <tk.h>

static void get_distro_family(char *buf, size_t size) {
    FILE *fp = fopen("/etc/os-release", "r");
    char line[256];
    strncpy(buf, "unknown", size);
    buf[size - 1] = '\0';
    if (!fp) return;

    while (fgets(line, sizeof(line), fp)) {
        if (strncmp(line, "ID=", 3) == 0 || strncmp(line, "ID_LIKE=", 8) == 0) {
            if (strstr(line, "debian") || strstr(line, "ubuntu") || strstr(line, "mint")) {
                strncpy(buf, "debian", size);
                break;
            } else if (strstr(line, "fedora") || strstr(line, "rhel") || strstr(line, "centos")) {
                strncpy(buf, "fedora", size);
                break;
            } else if (strstr(line, "arch") || strstr(line, "manjaro")) {
                strncpy(buf, "arch", size);
                break;
            }
        }
    }
    fclose(fp);
}

static int Tcl_DetectDistro(ClientData cd, Tcl_Interp *interp, int objc, Tcl_Obj *const objv[]) {
    char distro[64];
    (void)cd; (void)objc; (void)objv;
    get_distro_family(distro, sizeof(distro));
    Tcl_SetObjResult(interp, Tcl_NewStringObj(distro, -1));
    return TCL_OK;
}

int AppInit(Tcl_Interp *interp) {
    if (Tcl_Init(interp) == TCL_ERROR) return TCL_ERROR;
    if (Tk_Init(interp) == TCL_ERROR) return TCL_ERROR;

    Tcl_CreateObjCommand(interp, "detect_distro", Tcl_DetectDistro, NULL, NULL);

    if (Tcl_EvalFile(interp, "ui.tcl") == TCL_ERROR) {
        fprintf(stderr, "Erreur Tcl (ui.tcl) : %s\n", Tcl_GetStringResult(interp));
        return TCL_ERROR;
    }
    return TCL_OK;
}

int main(int argc, char *argv[]) {
    Tk_Main(argc, argv, AppInit);
    return 0;
}
