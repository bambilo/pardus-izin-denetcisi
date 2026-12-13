# shellcheck shell=bash
# Zenity ile grafik arayüz (işi arac.sh'taki fonksiyonlar yapar)

# Metni kaydırılabilir pencerede gösterir
gui_goster() {
    printf '%s\n' "$2" | zenity --text-info --title="$1" --width=720 --height=450
}

# Kullanıcıdan metin alır; İptal edilirse 1 döner
gui_sor() {
    zenity --entry --title="$1" --text="$2" --entry-text="$3"
}

# Dosya seçtirir; İptal edilirse 1 döner
gui_dosya_sec() {
    zenity --file-selection --title="Dosya seçin" --filename="$HEDEF_DIZIN/"
}

gui_menu() {
    local secim mod yol sahip cikti
    bagimlilik_kontrol zenity || return 1
    if [[ -z "$DISPLAY" && -z "$WAYLAND_DISPLAY" ]]; then
        hata_ver "Grafik ekran bulunamadı; --tui veya komut satırı kipini kullanın"
        return 1
    fi

    while true; do
        secim=$(zenity --list --title="Pardus Dosya İzin Denetçisi" \
            --text="Hedef: $HEDEF_DIZIN" --width=480 --height=420 \
            --column="Kod" --column="İşlem" --hide-column=1 --print-column=1 \
            1 "Herkese yazılabilir dosyalar" \
            2 "Sahipsiz dosyalar" \
            3 "Çalıştırılabilir betikler" \
            4 "İzin değiştir" \
            5 "Sahip değiştir" \
            6 "İzin şablonu uygula" \
            7 "Son işlemi geri al" \
            8 "Rapor oluştur" \
            9 "Zamanlama ekle / kaldır") || break

        case "$secim" in
            1) gui_goster "Yazılabilir dosyalar" "$(herkese_yazilabilir_bul 2>&1)" ;;
            2) gui_goster "Sahipsiz dosyalar" "$(sahipsiz_bul 2>&1)" ;;
            3) gui_goster "Betikler" "$(betik_bul 2>&1)" ;;
            4)
                yol=$(gui_dosya_sec) || continue
                mod=$(gui_sor "İzin değiştir" "Yeni izin (örnek: 644):" "644") || continue
                gui_goster "Sonuç" "$(izin_degistir "$mod" "$yol" 2>&1)"
                ;;
            5)
                yol=$(gui_dosya_sec) || continue
                sahip=$(gui_sor "Sahip değiştir" "Yeni sahip:" "$(id -un)") || continue
                gui_goster "Sonuç" "$(sahip_degistir "$sahip" "$yol" 2>&1)"
                ;;
            6)
                if zenity --question --title="Onay" \
                    --text="Dizinler $DIZIN_IZNI, dosyalar $DOSYA_IZNI olacak:\n$HEDEF_DIZIN\n\nDevam edilsin mi?"; then
                    gui_goster "Sonuç" "$(sablon_uygula 2>&1)"
                fi
                ;;
            7) gui_goster "Sonuç" "$(geri_al 2>&1)" ;;
            8)
                rapor_olustur > /dev/null 2>&1
                cikti="$(cat "$RAPOR_DOSYASI" 2>&1)"
                gui_goster "Rapor" "$cikti"
                ;;
            9)
                if zenity --question --title="Zamanlama" --ok-label="Ekle" \
                    --cancel-label="Kaldır" --text="Zamanlama eklensin mi, kaldırılsın mı?"; then
                    gui_goster "Sonuç" "$(cron_ekle 2>&1)"
                else
                    gui_goster "Sonuç" "$(cron_kaldir 2>&1)"
                fi
                ;;
        esac
    done
}
