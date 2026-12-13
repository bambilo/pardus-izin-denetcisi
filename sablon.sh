# shellcheck shell=bash
# Hedef dizine izin şablonu uygular (arac.sh tarafından yüklenir)
sablon_uygula() {
    local hedef hata=0
    dizin_kontrol || return 1
    hedef="$(realpath "$HEDEF_DIZIN")"
    if [[ "$hedef" == "/" ]]; then
        hata_ver "Kök dizine şablon uygulanamaz"
        return 1
    fi

    # Geri alabilmek için bütün eski izinleri sakla
    find "$hedef" \( -type f -o -type d \) -exec stat -c '%a|%u|%g|%n' {} + \
        > "$YEDEK_DOSYASI" 2>> "$LOG_DOSYASI" || {
        hata_ver "Eski izinler kaydedilemedi"
        return 1
    }
    if [[ -n "$SUDO_USER" ]]; then
        chown "$SUDO_USER" "$YEDEK_DOSYASI"
    fi

    find "$hedef" -type d -exec chmod "$DIZIN_IZNI" {} + 2>> "$LOG_DOSYASI" || hata=1
    find "$hedef" -type f -exec chmod "$DOSYA_IZNI" {} + 2>> "$LOG_DOSYASI" || hata=1

    if (( hata == 0 )); then
        echo "Şablon uygulandı: dizinler $DIZIN_IZNI, dosyalar $DOSYA_IZNI"
        log_yaz "Şablon uygulandı: $hedef"
    else
        hata_ver "Bazı dosyalar değiştirilemedi, sudo ile deneyin"
        return 1
    fi
}
