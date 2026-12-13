# shellcheck shell=bash
# Gerekli komutlar kurulu mu kontrol eder
bagimlilik_kontrol() {
    local komut eksik=()
    for komut in "$@"; do
        command -v "$komut" > /dev/null 2>&1 || eksik+=("$komut")
    done
    if (( ${#eksik[@]} > 0 )); then
        hata_ver "Eksik komut: ${eksik[*]} (sudo apt install ile kurun)"
        return 1
    fi
}
