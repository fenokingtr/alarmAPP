#!/usr/bin/env bash
#
# alarmAPP kurulum / kaldırma betiği (Termux, Linux, macOS uyumlu)
#

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_BIN="$SCRIPT_DIR/alarm"

UNINSTALL=0
SKIP_DEPS=0
CUSTOM_PREFIX=""

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
    C_RESET=$'\033[0m'
    C_BOLD=$'\033[1m'
    C_RED=$'\033[31m'
    C_GREEN=$'\033[32m'
    C_YELLOW=$'\033[33m'
    C_CYAN=$'\033[36m'
else
    C_RESET=""
    C_BOLD=""
    C_RED=""
    C_GREEN=""
    C_YELLOW=""
    C_CYAN=""
fi

log_info()  { printf '%s[BİLGİ]%s %s\n'  "$C_CYAN"   "$C_RESET" "$*"; }
log_ok()    { printf '%s[TAMAM]%s %s\n'  "$C_GREEN"  "$C_RESET" "$*"; }
log_warn()  { printf '%s[UYARI]%s %s\n'  "$C_YELLOW" "$C_RESET" "$*" >&2; }
log_error() { printf '%s[HATA]%s %s\n'   "$C_RED"    "$C_RESET" "$*" >&2; }

is_termux() {
    [[ -n "${TERMUX_VERSION:-}" || -d "/data/data/com.termux/files/usr" ]]
}

usage() {
    cat <<EOF
${C_BOLD}alarmAPP Kurulum Betiği${C_RESET}

Kullanım:
  ./install.sh [seçenekler]

Seçenekler:
  --prefix <DİZİN>   Kurulum yapılacak bin klasörünü belirt (örn: /usr/local/bin)
  --no-deps          Bağımlılık kurulum adımını atla
  --uninstall        Kurulu 'alarm' komutunu kaldır
  -h, --help         Bu yardım mesajını göster
EOF
}

parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --prefix)
                [[ $# -lt 2 ]] && { log_error "--prefix bir klasör yolu gerektirir."; exit 1; }
                CUSTOM_PREFIX="$2"
                shift 2
                ;;
            --no-deps)
                SKIP_DEPS=1
                shift
                ;;
            --uninstall)
                UNINSTALL=1
                shift
                ;;
            -h|--help)
                usage
                exit 0
                ;;
            *)
                log_error "Bilinmeyen seçenek: $1"
                usage
                exit 1
                ;;
        esac
    done
}

resolve_bin_dir() {
    if [[ -n "$CUSTOM_PREFIX" ]]; then
        printf '%s' "$CUSTOM_PREFIX"
    elif is_termux; then
        printf '%s/bin' "${PREFIX:-/data/data/com.termux/files/usr}"
    else
        printf '%s/.local/bin' "$HOME"
    fi
}

check_dependencies() {
    if [[ "$SKIP_DEPS" -eq 1 ]]; then
        return 0
    fi

    if command -v mpv >/dev/null 2>&1; then
        log_ok "mpv kurulu: $(command -v mpv)"
    else
        if is_termux && command -v pkg >/dev/null 2>&1; then
            log_info "Termux üzerinde 'mpv' kuruluyor..."
            pkg install -y mpv || log_warn "mpv otomatik kurulamadı; elle deneyin: pkg install mpv"
        else
            log_warn "'mpv' bulunamadı (müzik ve dahili alarm tonu için gereklidir)."
            if command -v apt-get >/dev/null 2>&1; then
                log_info "Kurulum komutu: sudo apt-get install mpv"
            elif command -v dnf >/dev/null 2>&1; then
                log_info "Kurulum komutu: sudo dnf install mpv"
            elif command -v pacman >/dev/null 2>&1; then
                log_info "Kurulum komutu: sudo pacman -S mpv"
            elif command -v brew >/dev/null 2>&1; then
                log_info "Kurulum komutu: brew install mpv"
            else
                log_info "Lütfen sisteminizin paket yöneticisinden 'mpv' paketini kurun."
            fi
        fi
    fi

    if ! command -v yt-dlp >/dev/null 2>&1; then
        log_info "İpucu (opsiyonel): YouTube/stream linkleri için 'yt-dlp' kurabilirsiniz."
    fi
    if ! command -v figlet >/dev/null 2>&1; then
        log_info "İpucu (opsiyonel): Büyük ASCII başlık için 'figlet' kurabilirsiniz (olmadan da çalışır)."
    fi
}

check_path_hint() {
    local bin_dir="$1"
    case ":${PATH:-}:" in
        *":$bin_dir:"*)
            return 0
            ;;
        *)
            log_warn "'$bin_dir' PATH değişkeninizde görünmüyor."
            log_info "Kabuk profilinize (~/.bashrc veya ~/.zshrc) şu satırı ekleyin:"
            # shellcheck disable=SC2016
            printf '  export PATH="%s:$PATH"\n' "$bin_dir"
            ;;
    esac
}

do_uninstall() {
    local bin_dir="$1"
    local target="$bin_dir/alarm"

    if [[ -f "$target" ]]; then
        rm -f "$target"
        log_ok "Kaldırıldı: $target"
    else
        log_warn "Kurulu 'alarm' dosyası bulunamadı: $target"
    fi

    # Eski sürümden kalma alarmAPP 'play' betiği varsa (sox'un play'ine dokunmadan) temizle
    local legacy_play="$bin_dir/play"
    if [[ -f "$legacy_play" ]] && grep -q '^# MP3 player$' "$legacy_play" 2>/dev/null; then
        rm -f "$legacy_play"
        log_ok "Eski sürümden kalan 'play' betiği kaldırıldı: $legacy_play"
    fi

    local cfg="${XDG_CONFIG_HOME:-$HOME/.config}/alarmapp/config"
    if [[ -f "$cfg" ]]; then
        log_info "Ayar dosyanız korundu: $cfg (isterseniz elle silebilirsiniz)"
    fi
}

do_install() {
    local bin_dir="$1"
    local target="$bin_dir/alarm"

    if [[ ! -f "$SOURCE_BIN" ]]; then
        log_error "Kaynak 'alarm' betiği bulunamadı: $SOURCE_BIN"
        exit 1
    fi

    check_dependencies

    mkdir -p "$bin_dir"
    cp "$SOURCE_BIN" "$target"
    chmod 755 "$target"

    log_ok "Kurulum tamamlandı: $target"
    log_info "Kaynak klasör korundu (silinmedi): $SCRIPT_DIR"

    check_path_hint "$bin_dir"

    if is_termux && [[ ! -d "$HOME/storage" ]]; then
        log_warn "Termux depolama izni henüz ayarlanmamış görünüyor."
        log_info "Android müzik klasörlerini görebilmek için şu komutu çalıştırın: termux-setup-storage"
    fi

    printf '\n%sHızlı Başlangıç:%s\n' "$C_BOLD" "$C_RESET"
    printf '  alarm --scan             # Müzik klasörlerini tara ve kontrol et\n'
    printf '  alarm --test-sound       # Ses ve dahili alarm tonunu 5 sn test et\n'
    printf '  alarm 07:30              # Saat 07:30 için alarm kur\n'
    printf '  alarm +30m               # 30 dakika sonrası için alarm kur\n'
    printf '  alarm -s 08 -d 30        # Eski kullanım (desteklenmeye devam eder)\n'
    printf '  alarm --help             # Tüm seçenekleri gör\n'
}

main() {
    parse_args "$@"
    local bin_dir
    bin_dir="$(resolve_bin_dir)"

    if [[ "$UNINSTALL" -eq 1 ]]; then
        do_uninstall "$bin_dir"
    else
        do_install "$bin_dir"
    fi
}

main "$@"
