# Pardus Dosya İzin Denetçisi

BLM0365 Linux Araçları ve Kabuk Programlama dersi, 2026-2027 Güz projesi. Seçtiğim konu: Dosya İzin Denetçisi.

Bu bir Bash betiği. Bir klasörün içinde tehlikeli izinli dosya var mı diye bakıyor, istenirse izinleri düzeltiyor ve rapor yazıyor. Üç şekilde kullanılıyor: Zenity penceresiyle, whiptail menüsüyle ve doğrudan komut satırından. Üçü de aynı fonksiyonları çalıştırıyor.

Tanıtım videosu: https://youtu.be/jy9d_j7DJuI

## Ne yapıyor
- Herkesin yazabildiği dosyaları buluyor
- Sahibi olmayan dosyaları buluyor
- Çalıştırma izni olan betikleri buluyor
- Bir dosyanın iznini ve sahibini değiştiriyor
- Klasördeki tüm dizinleri 755, dosyaları 644 yapıyor (şablon)
- Yaptığı son değişikliği geri alabiliyor, çünkü değiştirmeden önce eski izni kaydediyor
- Sonuçları rapor dosyasına yazıyor, istenirse cron ile her gün kendi çalıştırıyor

## Kurulum
Pardus 25.2 XFCE üzerinde denedim.

```bash
sudo apt update
sudo apt install git zenity whiptail cron
git clone https://github.com/bambilo/pardus-izin-denetcisi.git
cd pardus-izin-denetcisi
chmod +x arac.sh
```

Gerekli paketler: zenity (pencere arayüzü), whiptail (terminal menüsü), cron (zamanlama). Geri kalanlar Pardus'ta zaten kurulu geliyor.

## Kullanım
Taranacak klasör `ayarlar.conf` dosyasındaki `HEDEF_DIZIN` satırında yazıyor, varsayılanı `~/test_alani`. Tek seferlik değiştirmek için: `HEDEF_DIZIN=/baska/klasor ./arac.sh --rapor`
```
./arac.sh --gui pencere arayüzü
./arac.sh --tui terminal menüsü
./arac.sh --yazilabilir herkese yazılabilir dosyalar
./arac.sh --sahipsiz sahibi olmayan dosyalar
./arac.sh --betikler çalıştırılabilir betikler
./arac.sh --izin 644 dosya izin değiştir
sudo ./arac.sh --sahip kisi dosya sahip değiştir
./arac.sh --sablon 755/644 şablonu uygula
./arac.sh --geri-al son değişikliği geri al
./arac.sh --rapor rapor.txt oluştur
./arac.sh --cron-ekle raporu zamanla (saati ayarlar.conf'ta)
./arac.sh --cron-kaldir zamanlamayı kaldır
```

Yapılan işlemler ve hatalar `islemler.log` dosyasına tarihle yazılıyor.

### Ekran görüntüleri
Zenity arayüzü:

![GUI](ekran/gui-menu.png)

whiptail arayüzü:

![TUI](ekran/tui-menu.png)

## Zorunlu özellikler
| No | Özellik | Dosya ve satır |
|---|---|---|
| 1 | Üç çalışma kipi | `arac.sh:213` (`--tui`), `arac.sh:216` (`--gui`), `tui.sh:14`, `gui.sh:19`, komut satırı kipi `arac.sh` içindeki `case` (satır 182) |
| 2 | Cron ile zamanlama | `cron.sh:5` (ekleme), `cron.sh:20` (kaldırma) |
| 3 | Günlük tutma | `arac.sh:15-16` (`>>`), `arac.sh:48` (`2>>`) |
| 4 | Fonksiyonlar | `arac.sh:15`, `:20`, `:34`, `:75`, `sablon.sh:3`, `rapor.sh:3`, `cron.sh:5` |
| 5 | Koşul ve döngü | `if`: `arac.sh:27`, `for`: `arac.sh:66`, `case`: `arac.sh:182` |
| 6 | Dizi | `arac.sh:46` ve `:48` (`dosyalar` dizisi) |
| 7 | Pipe zinciri | `rapor.sh:17` (`find`, `sort`, `uniq`, `sort`) |
| 8 | Düzenli ifade | `arac.sh:97` (`grep -Eq '^[0-7]{3}$'`) |
| 9 | Ayarlar | `ayarlar.conf`, okunduğu yer `arac.sh:12` |
| 10 | Hata kontrolü | `kontrol.sh:6-10` (eksik paket), `arac.sh:8-10` (ayar dosyası yok), `arac.sh:27-29` (klasör yok), `arac.sh:97` (yanlış izin girişi) |

## Dosyalar
- `arac.sh`: ana betik, tarama ve izin fonksiyonları
- `ayarlar.conf`: ayarlar
- `sablon.sh`, `rapor.sh`, `cron.sh`, `kontrol.sh`: ayrı fonksiyon dosyaları
- `tui.sh`: whiptail menüsü
- `gui.sh`: Zenity menüsü
