#include <psp2/kernel/modulemgr.h>
#include <psp2/kernel/clib.h>
#include <psp2/io/fcntl.h>
#include <psp2/io/stat.h>
#include <quickmenureborn/qm_reborn.h>

#define QMS_ID_TITLE       "qms_title"
#define QMS_ID_STATUS      "qms_status"
#define QMS_ID_BACKUP      "qms_backup"
#define QMS_ID_RESTORE     "qms_restore"
#define QMS_ID_REFRESH     "qms_refresh"
#define QMS_SEPARATOR     "qms_separator"

#define CONFIG_PATH       "ur0:tai/config.txt"
#define DATA_DIR          "ur0:data/quickmenu-studio"
#define BACKUP_PATH       DATA_DIR "/config.txt.bak"
#define DISABLED_PATH     DATA_DIR "/disabled"
#define PRE_RESTORE_PATH  DATA_DIR "/config.txt.pre-restore"
#define TEMP_PATH         "ur0:tai/config.txt.qms-tmp"
#define ROLLBACK_PATH     "ur0:tai/config.txt.qms-rollback"
#define MAX_CONFIG_SIZE   (64 * 1024)

typedef void (*QmsButtonHandler)(const char *, SceInt32, SceInt32, void *);

static char g_config[MAX_CONFIG_SIZE];
static char g_status[0x400];
static int g_registered;
static int g_restore_armed;

static int read_config(char *out, unsigned int cap, int *out_size)
{
    SceUID fd;
    int total = 0;
    int n;
    if (!out || cap == 0 || !out_size) return -1;
    fd = sceIoOpen(CONFIG_PATH, SCE_O_RDONLY, 0);
    if (fd < 0) return fd;
    while ((unsigned int)total < cap) {
        n = sceIoRead(fd, out + total, cap - (unsigned int)total);
        if (n < 0) { sceIoClose(fd); return n; }
        if (n == 0) break;
        total += n;
    }
    sceIoClose(fd);
    if ((unsigned int)total == cap) return -2;
    *out_size = total;
    return 0;
}

static int write_file(const char *path, const char *data, int size)
{
    SceUID fd = sceIoOpen(path, SCE_O_WRONLY | SCE_O_CREAT | SCE_O_TRUNC, 0777);
    int written = 0;
    if (fd < 0) return fd;
    while (written < size) {
        int n = sceIoWrite(fd, data + written, size - written);
        if (n <= 0) { sceIoClose(fd); return n < 0 ? n : -3; }
        written += n;
    }
    sceIoClose(fd);
    return written == size ? 0 : -4;
}

static int copy_config_to(const char *destination)
{
    int size = 0;
    int ret = read_config(g_config, sizeof(g_config), &size);
    if (ret < 0) return ret;
    return write_file(destination, g_config, size);
}

static int is_plugin_path_line(const char *line, int len)
{
    int first = 0, end = len, i;
    while (first < end && (line[first] == ' ' || line[first] == '\t')) first++;
    while (end > first && (line[end - 1] == '\r' || line[end - 1] == ' ' || line[end - 1] == '\t')) end--;
    if (first >= end || line[first] == '#' || line[first] == '*') return 0;
    for (i = first; i + 6 <= end; ++i) {
        if (line[i] == '.' &&
            ((line[i + 1] == 's' && line[i + 2] == 'k' && line[i + 3] == 'p' && line[i + 4] == 'r' && line[i + 5] == 'x') ||
             (line[i + 1] == 's' && line[i + 2] == 'u' && line[i + 3] == 'p' && line[i + 4] == 'r' && line[i + 5] == 'x')))
            return 1;
    }
    return 0;
}

static int count_plugins(const char *data, int size)
{
    int count = 0, start = 0, i;
    for (i = 0; i <= size; ++i) {
        if (i == size || data[i] == '\n') {
            if (is_plugin_path_line(data + start, i - start)) count++;
            start = i + 1;
        }
    }
    return count;
}

static void refresh_status(void)
{
    SceIoStat st;
    g_restore_armed = 0;
    int size = 0;
    int ret = read_config(g_config, sizeof(g_config), &size);
    int plugins = ret < 0 ? -1 : count_plugins(g_config, size);
    int has_backup = sceIoGetstat(BACKUP_PATH, &st) >= 0;
    if (ret < 0)
        sceClibSnprintf(g_status, sizeof(g_status), "taiHEN config unavailable (0x%08X)\nBackup: %s",
            (unsigned int)ret, has_backup ? "available" : "not created");
    else
        sceClibSnprintf(g_status, sizeof(g_status), "taiHEN plugin paths: %d\nConfig size: %d bytes\nBackup: %s",
            plugins, size, has_backup ? "available" : "not created");
    QuickMenuRebornSetWidgetLabel(QMS_ID_STATUS, g_status);
    QuickMenuRebornSetWidgetLabel(QMS_ID_RESTORE,
        has_backup ? "Restore previous config (reboot required)" : "Restore config (no backup yet)");
}

static int create_backup(void)
{
    sceIoMkdir(DATA_DIR, 0777);
    return copy_config_to(BACKUP_PATH);
}

static int restore_backup(void)
{
    SceIoStat st;
    SceUID fd;
    int backup_size = 0, ret;
    if (sceIoGetstat(BACKUP_PATH, &st) < 0) return -1;

    sceIoMkdir(DATA_DIR, 0777);
    ret = copy_config_to(PRE_RESTORE_PATH);
    if (ret < 0) return ret;

    fd = sceIoOpen(BACKUP_PATH, SCE_O_RDONLY, 0);
    if (fd < 0) return fd;
    while (backup_size < MAX_CONFIG_SIZE) {
        int n = sceIoRead(fd, g_config + backup_size, MAX_CONFIG_SIZE - backup_size);
        if (n < 0) { sceIoClose(fd); return n; }
        if (n == 0) break;
        backup_size += n;
    }
    sceIoClose(fd);
    if (backup_size >= MAX_CONFIG_SIZE) return -2;

    ret = write_file(TEMP_PATH, g_config, backup_size);
    if (ret < 0) return ret;

    sceIoRemove(ROLLBACK_PATH);
    ret = sceIoRename(CONFIG_PATH, ROLLBACK_PATH);
    if (ret < 0) return ret;
    ret = sceIoRename(TEMP_PATH, CONFIG_PATH);
    if (ret < 0) {
        sceIoRename(ROLLBACK_PATH, CONFIG_PATH);
        return ret;
    }

    refresh_status();
    sceClibStrncpy(g_status, "Config restored. Reboot the Vita to apply taiHEN changes.", sizeof(g_status) - 1);
    g_status[sizeof(g_status) - 1] = '\0';
    QuickMenuRebornSetWidgetLabel(QMS_ID_STATUS, g_status);
    return 0;
}

static void on_backup(const char *id, SceInt32 hash, SceInt32 event, void *user)
{
    int ret;
    (void)id; (void)hash; (void)event; (void)user;
    ret = create_backup();
    if (ret < 0) sceClibSnprintf(g_status, sizeof(g_status), "Backup failed: 0x%08X", (unsigned int)ret);
    else sceClibStrncpy(g_status, "Backup saved: ur0:data/quickmenu-studio/config.txt.bak", sizeof(g_status) - 1);
    g_status[sizeof(g_status) - 1] = '\0';
    QuickMenuRebornSetWidgetLabel(QMS_ID_STATUS, g_status);
}

static void on_restore(const char *id, SceInt32 hash, SceInt32 event, void *user)
{
    int ret;
    (void)id; (void)hash; (void)event; (void)user;
    if (!g_restore_armed) {
        g_restore_armed = 1;
        QuickMenuRebornSetWidgetLabel(QMS_ID_RESTORE, "CONFIRM: restore backup (tap again)");
        QuickMenuRebornSetWidgetLabel(QMS_ID_STATUS, "Restore is armed. Tap Restore again to confirm.");
        return;
    }
    g_restore_armed = 0;
    ret = restore_backup();
    if (ret < 0) {
        sceClibSnprintf(g_status, sizeof(g_status), "Restore failed: 0x%08X", (unsigned int)ret);
        QuickMenuRebornSetWidgetLabel(QMS_ID_STATUS, g_status);
    }
}

static void on_refresh(const char *id, SceInt32 hash, SceInt32 event, void *user)
{
    (void)id; (void)hash; (void)event; (void)user;
    g_restore_armed = 0;
    refresh_status();
}

static void register_text(const char *id, const char *label, float height, float y)
{
    QuickMenuRebornRegisterWidget(id, NULL, text);
    QuickMenuRebornSetWidgetSize(id, SCE_PLANE_WIDTH, height, 0, 0);
    QuickMenuRebornSetWidgetPosition(id, 0, y, 0, 0);
    QuickMenuRebornSetWidgetColor(id, 1.0f, 1.0f, 1.0f, 1.0f);
    QuickMenuRebornSetWidgetLabel(id, label);
}

static void register_button(const char *id, const char *label, float y, QmsButtonHandler handler)
{
    QuickMenuRebornRegisterWidget(id, NULL, button);
    QuickMenuRebornSetWidgetSize(id, 760, 64, 0, 0);
    QuickMenuRebornSetWidgetPosition(id, 0, y, 0, 0);
    QuickMenuRebornSetWidgetColor(id, 1.0f, 1.0f, 1.0f, 1.0f);
    QuickMenuRebornSetWidgetLabel(id, label);
    QuickMenuRebornRegisterEventHanlder(id, QMR_BUTTON_RELEASE_ID, handler, NULL);
}

int module_start(SceSize args, void *argp)
{
    (void)args; (void)argp;
    SceIoStat disabled_stat;
    sceIoMkdir(DATA_DIR, 0777);
    if (sceIoGetstat(DISABLED_PATH, &disabled_stat) >= 0)
        return SCE_KERNEL_START_SUCCESS;
    QuickMenuRebornSeparator(QMS_SEPARATOR, SCE_SEPARATOR_HEIGHT);
    register_text(QMS_ID_TITLE, "QUICK MENU STUDIO", 56, 0);
    register_text(QMS_ID_STATUS, "Reading taiHEN configuration...", 92, 0);
    register_button(QMS_ID_BACKUP, "Back up taiHEN config", 150, on_backup);
    register_button(QMS_ID_RESTORE, "Restore previous config", 225, on_restore);
    register_button(QMS_ID_REFRESH, "Refresh status", 300, on_refresh);
    refresh_status();
    g_registered = 1;
    return SCE_KERNEL_START_SUCCESS;
}

int module_stop(SceSize args, void *argp)
{
    (void)args; (void)argp;
    if (!g_registered) return SCE_KERNEL_STOP_SUCCESS;
    QuickMenuRebornUnregisterWidget(QMS_ID_TITLE);
    QuickMenuRebornUnregisterWidget(QMS_ID_STATUS);
    QuickMenuRebornUnregisterWidget(QMS_ID_BACKUP);
    QuickMenuRebornUnregisterWidget(QMS_ID_RESTORE);
    QuickMenuRebornUnregisterWidget(QMS_ID_REFRESH);
    QuickMenuRebornRemoveSeparator(QMS_SEPARATOR);
    return SCE_KERNEL_STOP_SUCCESS;
}