# mcp-forge-gui-roblox-setup

Proyek game Roblox **Guardian Rising**: kode, gambar, suara, trailer, dan alat pembuatnya.

| Folder | Isi |
|---|---|
| `src/` | Kode game (Luau), sama susunannya dengan di Studio. Angka-angka game: `src/ReplicatedStorage/Shared/Config.luau` |
| `assets/` | Gambar dan suara asli (halaman game, toko, ikon, langit, efek, suara Jepang) dan model 3D |
| `preview/` | Contoh gambar dan video |
| `trailer/` | Trailer, klip TikTok, musik, naskah |
| `tools/sim/` | Tes game tanpa Studio |
| `tools/forge/` | Pembuat model 3D (Blender) dan gambar |
| `tools/ui48/` | Contoh UI baru (belum masuk game) dan angka percobaan tempo permainan (`config-percobaan.diff`) |
| `tools/studio/` | Pengirim skrip ke RuStudio |
| `tools/render/` | Penggambar layar game jadi foto |
| `tools/trailer/`, `tools/rilis/` | Pembuat trailer dan banner rilis |

Panduan: `CARA_UPDATE.md`, `CARA_HALAMAN_GAME.md`, `CARA_GAME_RAME.md`.

## Lanjut dari akun lain

1. Sambungkan GitHub di akun Claude yang baru: https://claude.ai/connect-github. Repo ini privat, jadi akun GitHub-nya harus yang punya akses (pemilik atau kolaborator).
2. Buka sesi Claude Code baru, pilih repo ini.
3. Tulis: `Baca CLAUDE.md, jalankan tools/setup/setup.sh, lalu lanjutkan`.
4. Kalau mau mengirim ke Roblox lagi, masukkan ulang token RuStudio dan kunci API Roblox di pengaturan environment (Network secrets). Keduanya tidak ikut di repo ini.

## Perintah

- `bash tools/setup/setup.sh`: pasang semua alat di mesin baru
- `bash tools/check.sh`: cek semua skrip bisa di-compile
- `python3 tools/sim/sim.py export`, lalu `tools/sim/off.sh <tes>`: jalankan satu tes (`tools/sim/all.sh`: semua)
- `python3 tools/place.py`: buat `GuardianRising.rbxl`

## Yang perlu diketahui

- Alat-alat memakai dua folder tetap; `tools/setup/setup.sh` yang membuatnya.
- Tidak ada token atau kunci di sini. `tools/studio/rs.py` membaca `RUSTUDIO_URL` dan `RUSTUDIO_TOKEN` dari environment.
- File `.rbxl` tidak disimpan karena hasil build.
