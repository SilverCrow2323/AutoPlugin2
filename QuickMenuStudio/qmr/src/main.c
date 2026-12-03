/*
 * QuickMenu Studio - QuickMenuReborn companion
 * Initial safe UI module. GPL/MIT compatibility follows the upstream QMR API.
 * No taiHEN config is modified by this module.
 */
#include <kernel.h>
#include <libdbg.h>
#include <ctrl.h>
#include <quickmenureborn/qm_reborn.h>

#define ID_SEP       "qms_sep"
#define ID_HEADER    "qms_header"
#define ID_STATUS    "qms_status"
#define ID_PLUGIN    "qms_plugin_status"
#define ID_STORAGE   "qms_storage_status"
#define ID_GAME      "qms_game_status"

static void set_text(const char *id, const char *value)
{
    QuickMenuRebornSetWidgetLabel(id, value);
}

ONLOAD_HANDLER(qms_on_load)
{
    (void)id;
    set_text(ID_STATUS, "Quick Menu companion loaded");
    set_text(ID_PLUGIN, "Plugin changes: managed in Settings");
    set_text(ID_STORAGE, "Storage monitor: initializing");
    set_text(ID_GAME, "Game details: initializing");
}

static int add_text(const char *id, const char *label, float y, float height)
{
    if (!QuickMenuRebornRegisterWidget(id, NULL, text))
        return -1;
    QuickMenuRebornSetWidgetSize(id, SCE_PLANE_WIDTH, height, 0, 0);
    QuickMenuRebornSetWidgetPosition(id, 0, y, 0, 0);
    QuickMenuRebornSetWidgetColor(id, 1.0f, 1.0f, 1.0f, 1.0f);
    QuickMenuRebornSetWidgetLabel(id, label);
    return 0;
}

int module_start(SceSize argc, const void *args)
{
    (void)argc;
    (void)args;

    QuickMenuRebornSeparator(ID_SEP, SCE_SEPARATOR_HEIGHT);
    if (add_text(ID_HEADER, "QUICKMENU STUDIO", 0.0f, 52.0f) < 0)
        return SCE_KERNEL_START_FAILED;
    if (add_text(ID_STATUS, "Quick Menu companion loaded", 0.0f, 44.0f) < 0)
        return SCE_KERNEL_START_FAILED;
    if (add_text(ID_PLUGIN, "Plugin changes: managed in Settings", 0.0f, 44.0f) < 0)
        return SCE_KERNEL_START_FAILED;
    if (add_text(ID_STORAGE, "Storage monitor: initializing", 0.0f, 44.0f) < 0)
        return SCE_KERNEL_START_FAILED;
    if (add_text(ID_GAME, "Game details: initializing", 0.0f, 44.0f) < 0)
        return SCE_KERNEL_START_FAILED;

    QuickMenuRebornAssignOnLoadHandler(qms_on_load, ID_STATUS);
    return SCE_KERNEL_START_SUCCESS;
}

int module_stop(SceSize argc, const void *args)
{
    (void)argc;
    (void)args;
    QuickMenuRebornUnregisterWidget(ID_GAME);
    QuickMenuRebornUnregisterWidget(ID_STORAGE);
    QuickMenuRebornUnregisterWidget(ID_PLUGIN);
    QuickMenuRebornUnregisterWidget(ID_STATUS);
    QuickMenuRebornUnregisterWidget(ID_HEADER);
    QuickMenuRebornRemoveSeparator(ID_SEP);
    return SCE_KERNEL_STOP_SUCCESS;
}
