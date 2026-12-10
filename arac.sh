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

# Tarama sonucunu ekrana ve loga yazar
sonuc_goster() {
    local baslik="$1"
    shift
    echo "$baslik: $#"
    if (( $# > 0 )); then
        printf '%s\n' "$@"
    fi
    log_yaz "$baslik: $# sonuç"
}

# Herkesin yazabildiği dosyaları listeler
herkese_yazilabilir_bul() {
    local dosyalar=()
    dizin_kontrol || return 1
    mapfile -t dosyalar < <(find "$HEDEF_DIZIN" -type f -perm -o+w 2>> "$LOG_DOSYASI")
    sonuc_goster "Herkese yazılabilir dosya" "${dosyalar[@]}"
}

# Kullanıcısı veya grubu sistemde olmayan dosyaları listeler
sahipsiz_bul() {
    local dosyalar=()
    dizin_kontrol || return 1
    mapfile -t dosyalar < <(find "$HEDEF_DIZIN" \( -nouser -o -nogroup \) 2>> "$LOG_DOSYASI")
    sonuc_goster "Sahipsiz dosya" "${dosyalar[@]}"
}

# Çalıştırma izni olan ve #! ile başlayan dosyaları listeler
betik_bul() {
    local adaylar=() betikler=() dosya
    dizin_kontrol || return 1
    mapfile -t adaylar < <(find "$HEDEF_DIZIN" -type f -perm /111 2>> "$LOG_DOSYASI")

    for dosya in "${adaylar[@]}"; do
        if [[ "$(head -c 2 "$dosya" 2>> "$LOG_DOSYASI")" == "#!" ]]; then
            betikler+=("$dosya")
        fi
    done
    sonuc_goster "Çalıştırılabilir betik" "${betikler[@]}"
}

yardim() {
    echo "Kullanım: ./arac.sh [parametre]"
    echo "  --yardim         Bu yardım metnini gösterir"
    echo "  --yazilabilir    Herkese yazılabilir dosyaları listeler"
    echo "  --sahipsiz       Sahibi olmayan dosyaları listeler"
    echo "  --betikler       Çalıştırılabilir betikleri listeler"
}

case "$1" in
    --yardim|"")
        yardim
        ;;
    --yazilabilir)
        herkese_yazilabilir_bul
        ;;
    --sahipsiz)
        sahipsiz_bul
        ;;
    --betikler)
        betik_bul
        ;;
    *)
        echo "Hata: Bilinmeyen parametre: $1" >&2
        log_yaz "HATA: Bilinmeyen parametre: $1"
        exit 1
        ;;
esac
