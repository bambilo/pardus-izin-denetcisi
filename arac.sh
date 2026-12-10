#!/bin/bash
# Pardus Dosya İzin Denetçisi

BETIK_DIZINI="$(cd "$(dirname "$0")" && pwd)"
AYAR_DOSYASI="$BETIK_DIZINI/ayarlar.conf"

if [[ ! -f "$AYAR_DOSYASI" ]]; then
    echo "Hata: Ayar dosyası bulunamadı: $AYAR_DOSYASI" >&2
    exit 1
fi
source "$AYAR_DOSYASI"

# İşlemleri tarih bilgisiyle log dosyasına yazar
log_yaz() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_DOSYASI"
}

# Hedef dizin var mı kontrol eder
dizin_kontrol() {
    if [[ ! -d "$HEDEF_DIZIN" ]]; then
        echo "Hata: Dizin bulunamadı: $HEDEF_DIZIN" >&2
        log_yaz "HATA: Dizin bulunamadı: $HEDEF_DIZIN"
        return 1
    fi
}

# Herkesin yazabildiği dosyaları listeler
herkese_yazilabilir_bul() {
    local dosyalar=()
    dizin_kontrol || return 1
    mapfile -t dosyalar < <(find "$HEDEF_DIZIN" -type f -perm -o+w 2>> "$LOG_DOSYASI")

    echo "Herkese yazılabilir dosya sayısı: ${#dosyalar[@]}"
    if (( ${#dosyalar[@]} > 0 )); then
        printf '%s\n' "${dosyalar[@]}"
    fi
    log_yaz "Yazılabilir dosya taraması: ${#dosyalar[@]} sonuç"
}

yardim() {
    echo "Kullanım: ./arac.sh [parametre]"
    echo "  --yardim         Bu yardım metnini gösterir"
    echo "  --yazilabilir    Herkese yazılabilir dosyaları listeler"
}

case "$1" in
    --yardim|"")
        yardim
        ;;
    --yazilabilir)
        herkese_yazilabilir_bul
        ;;
    *)
        echo "Hata: Bilinmeyen parametre: $1" >&2
        log_yaz "HATA: Bilinmeyen parametre: $1"
        exit 1
        ;;
esac
