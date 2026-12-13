#!/bin/bash
# shellcheck disable=SC1090,SC1091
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

# Hata mesajını hem ekrana hem loga yazar
hata_ver() {
    echo "Hata: $1" >&2
    log_yaz "HATA: $1"
}

# Hedef dizin var mı kontrol eder
dizin_kontrol() {
    if [[ ! -d "$HEDEF_DIZIN" ]]; then
        hata_ver "Dizin bulunamadı: $HEDEF_DIZIN"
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

# Dosya var mı ve sembolik bağ değil mi kontrol eder
dosya_kontrol() {
    if [[ ! -e "$1" || -L "$1" ]]; then
        hata_ver "Geçerli bir dosya değil: $1"
        return 1
    fi
}

# Değişiklikten önce izin ve sahip bilgisini saklar (son işlem için)
izin_yedekle() {
    stat -c '%a|%u|%g|%n' "$(realpath "$1")" > "$YEDEK_DOSYASI" 2>> "$LOG_DOSYASI" || {
        hata_ver "Eski izinler kaydedilemedi"
        return 1
    }
    # sudo ile oluşan dosya normal kullanıcıda kalsın
    if [[ -n "$SUDO_USER" ]]; then
        chown "$SUDO_USER" "$YEDEK_DOSYASI"
    fi
}

# Kullanım: izin_degistir 644 dosya
izin_degistir() {
    local mod="$1" yol="$2"
    if ! grep -Eq '^[0-7]{3}$' <<< "$mod"; then
        hata_ver "İzin 3 haneli olmalı (örnek: 644). Girilen: $mod"
        return 1
    fi
    dosya_kontrol "$yol" || return 1
    izin_yedekle "$yol" || return 1

    if chmod "$mod" "$yol" 2>> "$LOG_DOSYASI"; then
        echo "İzin değiştirildi: $yol -> $mod"
        log_yaz "İzin değiştirildi: $yol -> $mod"
    else
        hata_ver "İzin değiştirilemedi, sudo ile deneyin: $yol"
        return 1
    fi
}

# Kullanım: sahip_degistir kullanici[:grup] dosya
sahip_degistir() {
    local sahip="$1" yol="$2"
    if [[ -z "$sahip" ]] || ! id "${sahip%%:*}" > /dev/null 2>> "$LOG_DOSYASI"; then
        hata_ver "Böyle bir kullanıcı yok: $sahip"
        return 1
    fi
    dosya_kontrol "$yol" || return 1
    izin_yedekle "$yol" || return 1

    if chown "$sahip" "$yol" 2>> "$LOG_DOSYASI"; then
        echo "Sahip değiştirildi: $yol -> $sahip"
        log_yaz "Sahip değiştirildi: $yol -> $sahip"
    else
        hata_ver "Sahip değiştirilemedi, sudo ile deneyin: $yol"
        return 1
    fi
}

# Son değişiklikten önceki izin ve sahibi geri yükler
geri_al() {
    local mod uid gid yol hata=0
    if [[ ! -s "$YEDEK_DOSYASI" ]]; then
        hata_ver "Geri alınacak bir işlem yok"
        return 1
    fi

    while IFS='|' read -r mod uid gid yol; do
        if [[ "$(stat -c '%u:%g' "$yol" 2>> "$LOG_DOSYASI")" != "$uid:$gid" ]]; then
            chown "$uid:$gid" "$yol" 2>> "$LOG_DOSYASI" || hata=1
        fi
        chmod "$mod" "$yol" 2>> "$LOG_DOSYASI" || hata=1
    done < "$YEDEK_DOSYASI"

    if (( hata == 0 )); then
        echo "Eski izinler geri yüklendi."
        log_yaz "Geri alma tamamlandı"
    else
        hata_ver "Geri alınamadı, sudo ile deneyin"
        return 1
    fi
}

source "$BETIK_DIZINI/sablon.sh"
source "$BETIK_DIZINI/kontrol.sh"
source "$BETIK_DIZINI/rapor.sh"
source "$BETIK_DIZINI/cron.sh"
source "$BETIK_DIZINI/tui.sh"
source "$BETIK_DIZINI/gui.sh"

bagimlilik_kontrol find stat grep getent || exit 1

yardim() {
    echo "Kullanım: ./arac.sh [parametre]"
    echo "  --yardim                    Bu yardım metnini gösterir"
    echo "  --yazilabilir               Herkese yazılabilir dosyaları listeler"
    echo "  --sahipsiz                  Sahibi olmayan dosyaları listeler"
    echo "  --betikler                  Çalıştırılabilir betikleri listeler"
    echo "  --izin MOD DOSYA            Dosyanın iznini değiştirir"
    echo "  --sahip KULLANICI DOSYA     Dosyanın sahibini değiştirir"
    echo "  --geri-al                   Son değişikliği geri alır"
    echo "  --sablon                    Dizine izin şablonu uygular"
    echo "  --rapor                     Riskli dosya raporu oluşturur"
    echo "  --cron-ekle                 Raporu zamanlar"
    echo "  --cron-kaldir               Zamanlamayı kaldırır"
    echo "  --tui                       Terminal menüsünü açar"
    echo "  --gui                       Grafik arayüzü açar"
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
    --izin)
        izin_degistir "$2" "$3"
        ;;
    --sahip)
        sahip_degistir "$2" "$3"
        ;;
    --sablon)
        sablon_uygula
        ;;
    --rapor)
        rapor_olustur
        ;;
    --cron-ekle)
        cron_ekle
        ;;
    --cron-kaldir)
        cron_kaldir
        ;;
    --tui)
        tui_menu
        ;;
    --gui)
        gui_menu
        ;;
    --geri-al)
        geri_al
        ;;
    *)
        hata_ver "Bilinmeyen parametre: $1"
        exit 1
        ;;
esac
