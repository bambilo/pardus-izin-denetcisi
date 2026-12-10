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

yardim() {
    echo "Kullanım: ./arac.sh [parametre]"
    echo "  --yardim    Bu yardım metnini gösterir"
}

case "$1" in
    --yardim|"")
        yardim
        ;;
    *)
        echo "Hata: Bilinmeyen parametre: $1" >&2
        log_yaz "HATA: Bilinmeyen parametre: $1"
        exit 1
        ;;
esac
