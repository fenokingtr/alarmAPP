#!/usr/bin/env bash
#
# alarmAPP otomatik test paketi
#

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ALARM_BIN="$REPO_DIR/alarm"
INSTALL_BIN="$REPO_DIR/install.sh"

TMP_ROOT="$(mktemp -d)"
cleanup() {
    rm -rf "$TMP_ROOT"
}
trap cleanup EXIT

TESTS_RUN=0
TESTS_PASSED=0
TESTS_FAILED=0

pass() {
    TESTS_RUN=$((TESTS_RUN + 1))
    TESTS_PASSED=$((TESTS_PASSED + 1))
    printf '  [PASS] %s\n' "$1"
}

fail() {
    TESTS_RUN=$((TESTS_RUN + 1))
    TESTS_FAILED=$((TESTS_FAILED + 1))
    printf '  [FAIL] %s\n' "$1" >&2
    if [[ -n "${2:-}" ]]; then
        printf '         Detay: %s\n' "$2" >&2
    fi
}

assert_contains() {
    local haystack="$1"
    local needle="$2"
    local label="$3"
    if [[ "$haystack" == *"$needle"* ]]; then
        pass "$label"
    else
        fail "$label" "Beklenen '$needle' bulunamadı. Çıktı: $haystack"
    fi
}

assert_exit_nonzero() {
    local label="$1"
    shift
    if "$@" >/dev/null 2>&1; then
        fail "$label" "0 yerine hata kodu bekleniyordu"
    else
        pass "$label"
    fi
}

# İzole test ortamı (kullanıcının gerçek ayarlarını etkilemez)
export ALARMAPP_CONFIG="$TMP_ROOT/config/alarmapp.conf"
export NO_COLOR=1

printf '=== 1. CLI Yardım, Sürüm ve Hata Doğrulama ===\n'

out="$("$ALARM_BIN" --version)"
assert_contains "$out" "alarm 2." "--version sürüm bilgisini döndürür"

out="$("$ALARM_BIN" --help)"
assert_contains "$out" "KULLANIM:" "--help kullanım metnini gösterir"

assert_exit_nonzero "Argümansız çalıştırma sonsuz döngüye girmez, hata verir" "$ALARM_BIN"
assert_exit_nonzero "Geçersiz saat (25:00) reddedilir" "$ALARM_BIN" 25:00
assert_exit_nonzero "Geçersiz dakika (12:60) reddedilir" "$ALARM_BIN" 12:60
assert_exit_nonzero "Saat olmadan yalnızca -d reddedilir" "$ALARM_BIN" -d 30
assert_exit_nonzero "Geçersiz göreceli süre (+0s) reddedilir" "$ALARM_BIN" +0s
assert_exit_nonzero "Geçersiz göreceli süre (+abc) reddedilir" "$ALARM_BIN" +abc
assert_exit_nonzero "Geçersiz ses seviyesi (-v 200) reddedilir" "$ALARM_BIN" 07:30 -v 200
assert_exit_nonzero "Geçersiz erteleme (-z 0) reddedilir" "$ALARM_BIN" 07:30 -z 0
assert_exit_nonzero "Var olmayan dosya (-f) başlangıçta hata verir" "$ALARM_BIN" +5s -f "$TMP_ROOT/yok.mp3"

printf '\n=== 2. Akıllı Müzik Keşfi (--scan) ===\n'

MUSIC_ROOT="$TMP_ROOT/Müzik Kütüphanem"
mkdir -p "$MUSIC_ROOT/Alt Klasör/Derin"
touch "$MUSIC_ROOT/track 1.mp3"
touch "$MUSIC_ROOT/Rock'n Roll.FLAC"
touch "$MUSIC_ROOT/Alt Klasör/Şarkı Örneği ğüşıöç.m4a"
touch "$MUSIC_ROOT/Alt Klasör/Derin/sabah.opus"
touch "$MUSIC_ROOT/Alt Klasör/not_audio.txt"
touch "$MUSIC_ROOT/kapak.jpg"

# Aynı klasöre işaret eden sembolik bağlantı (tekilleştirme testi)
ln -s "$MUSIC_ROOT" "$TMP_ROOT/music_link"

scan_out="$("$ALARM_BIN" --scan -m "$MUSIC_ROOT" -m "$TMP_ROOT/music_link")"
assert_contains "$scan_out" "Taranan Klasörler (1):" "Sembolik bağlantı tekilleştirildi (1 benzersiz klasör)"
assert_contains "$scan_out" "Bulunan Ses Dosyaları: 4" "Alt klasörlerdeki 4 ses dosyası bulundu, txt/jpg hariç tutuldu"
assert_contains "$scan_out" "Rock'n Roll.FLAC" "Tek tırnak ve büyük harfli uzantı (.FLAC) yakalandı"
assert_contains "$scan_out" "Şarkı Örneği ğüşıöç.m4a" "Türkçe karakterli alt klasör dosyası yakalandı"

EMPTY_DIR="$TMP_ROOT/bos_klasor"
mkdir -p "$EMPTY_DIR"
empty_scan="$("$ALARM_BIN" --scan -m "$EMPTY_DIR" 2>&1)"
assert_contains "$empty_scan" "Bulunan Ses Dosyaları: 0" "Boş klasör 0 parça raporlar"
assert_contains "$empty_scan" "dahili sentetik alarm tonu" "Boş klasörde dahili ton uyarısı verilir"

printf '\n=== 3. Kalıcı Yapılandırma (--save-config / --show-config) ===\n'

save_out="$("$ALARM_BIN" -m "$MUSIC_ROOT" -v 92 -z 7 --fade 10 --no-loop --save-config)"
assert_contains "$save_out" "Ayarlar kaydedildi:" "--save-config ayar dosyasını yazar"
assert_contains "$save_out" "Müzik klasörü : $MUSIC_ROOT" "Boşluklu müzik klasörü kaydedildi ve hemen gösterildi"
assert_contains "$save_out" "Ses seviyesi  : 92%" "Ses seviyesi kaydedildi"
assert_contains "$save_out" "Erteleme      : 7 dakika" "Erteleme süresi kaydedildi"
assert_contains "$save_out" "Ses artırma   : 10 saniye" "Fade süresi kaydedildi"
assert_contains "$save_out" "Döngü         : Kapalı" "Döngü ayarı kaydedildi"

# Kayıtlı klasörü -m vermeden otomatik kullanabilmeli
auto_scan="$("$ALARM_BIN" --scan)"
assert_contains "$auto_scan" "Bulunan Ses Dosyaları: 4" "Kayıtlı müzik klasörü otomatik yüklendi"

printf '\n=== 4. Uçtan Uca Oynatma ve Yedek Ton (mpv --ao=null) ===\n'

if command -v mpv >/dev/null 2>&1; then
    # Kısa test için --ao=null ve --end=1 kullan
    test_out="$(ALARM_MPV_EXTRA_ARGS="--ao=null --end=1" "$ALARM_BIN" --test-sound --tone 2>&1)"
    assert_contains "$test_out" "Dahili Alarm Tonu" "--test-sound --tone dahili alarm tonunu çalar"
    assert_contains "$test_out" "Ses testi tamamlandı." "--test-sound başarıyla tamamlanır"

    # Göreceli alarm (+1s) + dahili ton uçtan uca
    run_out="$(ALARM_MPV_EXTRA_ARGS="--ao=null --end=1" "$ALARM_BIN" +1s --tone --no-loop --no-fade 2>&1)"
    assert_contains "$run_out" "ALARM ÇALIYOR!" "+1s alarmı zamanında tetiklenir"
    assert_contains "$run_out" "Dahili Alarm Tonu" "+1s alarmı dahili tonu oynatır"

    # Bozuk mp3 dosyasında otomatik dahili tona geçiş (fallback)
    CORRUPT_MP3="$TMP_ROOT/bozuk.mp3"
    printf 'not a valid mp3 stream' > "$CORRUPT_MP3"
    fb_out="$(ALARM_MPV_EXTRA_ARGS="--ao=null --end=1.5" "$ALARM_BIN" +1s -f "$CORRUPT_MP3" --no-fade --no-loop 2>&1)"
    assert_contains "$fb_out" "Yedek dahili alarm tonuna geçiliyor!" "Bozuk mp3 dosyasında yedek dahili alarm tonuna düşer"
else
    printf '  [SKIP] mpv kurulu olmadığı için oynatma testleri atlandı.\n'
fi

printf '\n=== 5. Güvenli Kurulum ve Kaldırma (install.sh) ===\n'

PREFIX_DIR="$TMP_ROOT/install_bin"
inst_out="$("$INSTALL_BIN" --prefix "$PREFIX_DIR" --no-deps 2>&1)"
assert_contains "$inst_out" "Kurulum tamamlandı:" "install.sh özel prefix içine kurar"

if [[ -x "$PREFIX_DIR/alarm" ]]; then
    pass "Kurulu 'alarm' çalıştırılabilir"
else
    fail "Kurulu 'alarm' çalıştırılabilir değil"
fi

perms="$(stat -c '%a' "$PREFIX_DIR/alarm" 2>/dev/null || stat -f '%Lp' "$PREFIX_DIR/alarm")"
if [[ "$perms" == "755" ]]; then
    pass "Kurulu 'alarm' yetkisi güvenli (755, 777 değil)"
else
    fail "Beklenen dosya yetkisi 755, bulunan: $perms"
fi

if [[ -f "$ALARM_BIN" ]]; then
    pass "Kaynak repo ve 'alarm' dosyası kurulum sonrası korundu (silinmedi)"
else
    fail "Kaynak 'alarm' dosyası silinmiş!"
fi

# Kaldırma testi: kendi eski 'play'ini silmeli ama sox'un 'play'ine dokunmamalı
cat <<'EOF' > "$PREFIX_DIR/play"
#!/bin/sh
echo "sox play mock"
EOF
chmod 755 "$PREFIX_DIR/play"

uninst_out="$("$INSTALL_BIN" --prefix "$PREFIX_DIR" --uninstall 2>&1)"
assert_contains "$uninst_out" "Kaldırıldı:" "--uninstall alarm komutunu kaldırır"

if [[ ! -e "$PREFIX_DIR/alarm" ]]; then
    pass "Kurulu 'alarm' kaldırıldı"
else
    fail "Kurulu 'alarm' kaldırılamadı"
fi

if [[ -f "$PREFIX_DIR/play" ]]; then
    pass "Üçüncü parti (sox) 'play' dosyasına dokunulmadı"
else
    fail "Üçüncü parti 'play' yanlışlıkla silindi!"
fi

printf '\n=== ÖZET: %d/%d test geçti (%d başarısız) ===\n' "$TESTS_PASSED" "$TESTS_RUN" "$TESTS_FAILED"
(( TESTS_FAILED == 0 ))
