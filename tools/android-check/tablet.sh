#!/system/bin/sh
# Read-only. Run through an already authorised USB connection after tapping the APK.
# Never print installer log lines, URIs, serial numbers or arbitrary file names.
set -u

installer_check() {
    since=$(date -d "@$(( $(date +%s) - 120 ))" '+%m-%d %H:%M:%S.000' 2>/dev/null) ||
        { echo 'Yükleyici zamanı okunamadı.'; return; }
    # Both Android 16 installer implementations use the parse error dialog for
    # staging failures too. A concrete cause takes priority over a generic error.
    logcat -b main -b system -d -t "$since" -v time -s \
        InstallStaging:W InstallRepository:W InstallStart:W PackageInstaller:W \
        PackageInstallerSession:W 2>/dev/null | awk '
        {
            msg = tolower($0)
            stamp = ($2 ~ /^[0-9][0-9]:[0-9][0-9]:[0-9][0-9][.]/) ? substr($2, 1, 8) "  " : "· "
        }
        msg ~ /not enough space|no space left|enospc|no suitable internal storage|install_failed_insufficient_storage/ { space = stamp }
        msg ~ /failed to allocate [0-9]+ because only [0-9]+ allocatable/ { space = stamp }
        msg ~ /failed to open asset file descriptor|filenotfoundexception|permission denial.*(read|uri)|cannot access content:|eacces/ { readerr = stamp }
        msg ~ /failed to create a staging session|error staging apk|session info is invalid/ { stage = stamp }
        msg ~ /parse error when parsing manifest|install_parse_failed_/ { manifest = stamp }
        msg ~ /install_failed_user_restricted|disallow_install_(apps|unknown_sources)/ { policy = stamp }
        END {
            if (space) print space "Yükleyici yeterli alan ayıramadı."
            if (readerr) print readerr "Yükleyici dosyaya erişemedi."
            if (policy) print policy "Yükleyici kurulum kısıtlaması bildirdi."
            if (manifest) print manifest "Yükleyici paket bilgilerini ayrıştıramadı."
            if (stage && !space && !readerr) print stage "Kurulum hazırlığı başarısız oldu."
            if (!space && !readerr && !policy && !manifest && !stage)
                print "Son iki dakikada tanınan bir yükleyici hatası bulunamadı."
        }'
}

check_file() {
    name=$1
    path=/sdcard/Download/$name
    if [ ! -f "$path" ] || [ -L "$path" ]; then
        return
    fi
    found=1
    if ! size=$(stat -c %s "$path" 2>/dev/null); then
        echo "$name okunamadı."
    elif [ "$size" != "$2" ]; then
        echo "$name boyutu farklı. Bu dosyayı kurma."
    elif ! hash=$(sha256sum "$path" 2>/dev/null); then
        echo "$name okunamadı."
    elif [ "${hash%% *}" != "$3" ]; then
        echo "$name içeriği farklı. Bu dosyayı kurma."
    else
        echo "$name yayımlanan dosyayla aynı."
    fi
}

installer_check
df -k /data 2>/dev/null | awk 'NR == 2 && $4 ~ /^[0-9]+$/ {
    printf "Dahili depolamada %.0f MiB boş alan var.\n", $4 / 1024
}'
case ",$(getprop ro.product.cpu.abilist)," in
    *,arm64-v8a,*) echo 'Android ARM64 desteği bildiriyor.' ;;
    *,,*) echo 'İşlemci desteği okunamadı.' ;;
    *) echo 'Android ARM64 desteği bildirmiyor. Dino90.apk bu mimariyi gerektirir.' ;;
esac
found=0
check_file Dino90.apk 65219431 5aadd5cf066ebd339c04398b30e73f139b9a216299b247144621ba60779550a5
check_file Dino80.apk 63960510 ec4ac22a492455883e131285b87445cde4899a61dc62440609a724e5d2a7cf57
check_file Dino70.apk 52375818 8b3c5b11a1158481c85b6b2a89a7ef18dbdbc57ceb3d279c977ee0f31e9a604f
check_file Dino61.apk 41545296 c0d2c22bd8f658addda14c79130b70f9d3750482650bdd90753dec2b3847fab1
check_file Dino60.apk 41545296 e6eadd9a11805d2ef7458e6a634ad19da3c143aa7080edf2ff8389df3c700298
check_file Dino51.apk 38032813 792451f6f3269fd81f809ace8f7bca98ea5c9fb9a2c5e95c2e95058134985031
check_file Dino50.apk 38032813 c7dd23a2060ae0d085b87ab00cd9e3c79de82d90be8665fdd7a5b3d571dd180f
check_file Dino45.apk 37758704 61d894a15200f245ceca58a53651e339111082765539076eafdd08d5a40a59c4
check_file Dino44.apk 37754608 7e0657822bcd9e3647ed202c927e4d1223124fd8be96bd80bb933b3348e3d2d6
check_file DinoKontrol.apk 16847 45ddececffb070f1a50086c2fd1d96f9d33062f8e341d69fdc1810f6c2d7e0c0
check_file Dino43.apk 63604566 b374571c6198208ce3ba62be43391d659df78ba5d1cd153ba04965beb74abf6e
if [ "$found" -eq 0 ]; then
    echo 'Download klasöründe bilinen adlarla bir Dino APK bulunamadı.'
fi
