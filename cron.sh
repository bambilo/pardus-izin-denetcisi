# shellcheck shell=bash
# Rapor işlevini crontab'a ekler ve kaldırır
CRON_ETIKET="# izin-denetcisi"

cron_ekle() {
    local satir
    bagimlilik_kontrol crontab || return 1
    satir="$CRON_ZAMANI \"$BETIK_DIZINI/arac.sh\" --rapor $CRON_ETIKET"

    # Eski satırı çıkarıp yenisini ekle, böylece iki kez eklenmez
    if { crontab -l 2> /dev/null | grep -vF "$CRON_ETIKET"; echo "$satir"; } | crontab - 2>> "$LOG_DOSYASI"; then
        echo "Zamanlama eklendi: $CRON_ZAMANI"
        log_yaz "Cron eklendi: $CRON_ZAMANI"
    else
        hata_ver "Crontab güncellenemedi"
        return 1
    fi
}

cron_kaldir() {
    bagimlilik_kontrol crontab || return 1
    if ! crontab -l 2> /dev/null | grep -qF "$CRON_ETIKET"; then
        hata_ver "Kayıtlı bir zamanlama yok"
        return 1
    fi
    crontab -l | grep -vF "$CRON_ETIKET" | crontab - 2>> "$LOG_DOSYASI"
    echo "Zamanlama kaldırıldı."
    log_yaz "Cron kaldırıldı"
}
