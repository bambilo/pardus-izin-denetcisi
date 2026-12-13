# shellcheck shell=bash
# Riskli dosyaların raporunu dosyaya yazar
rapor_olustur() {
    dizin_kontrol || return 1
    {
        echo "=== Dosya İzin Raporu ==="
        echo "Tarih : $(date '+%d.%m.%Y %H:%M')"
        echo "Dizin : $HEDEF_DIZIN"
        echo
        herkese_yazilabilir_bul
        echo
        sahipsiz_bul
        echo
        betik_bul
        echo
        echo "Sahiplerine göre dosya sayısı:"
        find "$HEDEF_DIZIN" -type f -printf '%u\n' 2>> "$LOG_DOSYASI" | sort | uniq -c | sort -rn
    } > "$RAPOR_DOSYASI" || {
        hata_ver "Rapor yazılamadı: $RAPOR_DOSYASI"
        return 1
    }
    if [[ -n "$SUDO_USER" ]]; then
        chown "$SUDO_USER" "$RAPOR_DOSYASI"
    fi
    echo "Rapor oluşturuldu: $RAPOR_DOSYASI"
    log_yaz "Rapor oluşturuldu"
}
