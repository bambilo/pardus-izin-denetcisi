# shellcheck shell=bash
# whiptail ile terminal arayüzü (işi arac.sh'taki fonksiyonlar yapar)

# Metni kaydırılabilir pencerede gösterir
tui_goster() {
    whiptail --title "$1" --scrolltext --msgbox "$2" 20 76
}

# Kullanıcıdan metin alır; İptal edilirse 1 döner
tui_sor() {
    whiptail --title "$1" --inputbox "$2" 10 70 "$3" 3>&1 1>&2 2>&3
}

tui_menu() {
    local secim mod yol sahip cikti
    bagimlilik_kontrol whiptail || return 1

    while true; do
        secim=$(whiptail --title "Pardus Dosya İzin Denetçisi" \
            --menu "Hedef: $HEDEF_DIZIN" 20 72 10 \
            "1" "Herkese yazılabilir dosyalar" \
            "2" "Sahipsiz dosyalar" \
            "3" "Çalıştırılabilir betikler" \
            "4" "İzin değiştir" \
            "5" "Sahip değiştir" \
            "6" "İzin şablonu uygula" \
            "7" "Son işlemi geri al" \
            "8" "Rapor oluştur" \
            "9" "Zamanlama ekle / kaldır" \
            "0" "Çıkış" 3>&1 1>&2 2>&3) || break

        case "$secim" in
            1) tui_goster "Yazılabilir dosyalar" "$(herkese_yazilabilir_bul 2>&1)" ;;
            2) tui_goster "Sahipsiz dosyalar" "$(sahipsiz_bul 2>&1)" ;;
            3) tui_goster "Betikler" "$(betik_bul 2>&1)" ;;
            4)
                yol=$(tui_sor "İzin değiştir" "Dosya yolu:" "$HEDEF_DIZIN/") || continue
                mod=$(tui_sor "İzin değiştir" "Yeni izin (örnek: 644):" "644") || continue
                tui_goster "Sonuç" "$(izin_degistir "$mod" "$yol" 2>&1)"
                ;;
            5)
                yol=$(tui_sor "Sahip değiştir" "Dosya yolu:" "$HEDEF_DIZIN/") || continue
                sahip=$(tui_sor "Sahip değiştir" "Yeni sahip:" "$(id -un)") || continue
                tui_goster "Sonuç" "$(sahip_degistir "$sahip" "$yol" 2>&1)"
                ;;
            6)
                if whiptail --yesno "Dizinler $DIZIN_IZNI, dosyalar $DOSYA_IZNI olacak.\n$HEDEF_DIZIN\nDevam edilsin mi?" 11 70; then
                    tui_goster "Sonuç" "$(sablon_uygula 2>&1)"
                fi
                ;;
            7) tui_goster "Sonuç" "$(geri_al 2>&1)" ;;
            8)
                rapor_olustur > /dev/null 2>&1
                cikti="$(cat "$RAPOR_DOSYASI" 2>&1)"
                tui_goster "Rapor" "$cikti"
                ;;
            9)
                if whiptail --yesno "Zamanlama EKLENSİN mi?\n(Hayır: mevcut zamanlama kaldırılır)" 10 60; then
                    tui_goster "Sonuç" "$(cron_ekle 2>&1)"
                else
                    tui_goster "Sonuç" "$(cron_kaldir 2>&1)"
                fi
                ;;
            0) break ;;
        esac
    done
}
