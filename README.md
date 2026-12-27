# mcp-forge-gui-roblox-setup

Proyek game Roblox **Guardian Rising**: kode, gambar, suara, trailer, dan alat pembuatnya.

| Folder | Isi |
|---|---|
| `src/` | Kode game (Luau), sama susunannya dengan di Studio. Angka-angka game: `src/ReplicatedStorage/Shared/Config.luau` |
| `assets/` | Gambar dan suara asli (halaman game, toko, ikon, langit, efek, suara Jepang) |
| `preview/` | Contoh gambar dan video |
| `trailer/` | Trailer, klip TikTok, musik, naskah |
| `tools/sim/` | Tes game tanpa Studio |
| `tools/forge/` | Pembuat model 3D (Blender) dan gambar |
| `tools/ui48/` | Contoh UI baru (belum masuk game) dan angka percobaan tempo permainan (`config-percobaan.diff`) |
| `tools/studio/` | Pengirim skrip ke RuStudio |
| `tools/render/` | Penggambar layar game jadi foto |
| `tools/trailer/`, `tools/rilis/` | Pembuat trailer dan banner rilis |

Panduan: `CARA_UPDATE.md`, `CARA_HALAMAN_GAME.md`, `CARA_GAME_RAME.md`.

## Perintah

- `bash tools/check.sh`: cek semua skrip bisa di-compile
- `python3 tools/sim/sim.py export`, lalu `tools/sim/off.sh <tes>`: jalankan satu tes (`tools/sim/all.sh`: semua)
- `python3 tools/place.py`: buat `GuardianRising.rbxl`

## Yang perlu diketahui

- Alat-alat memakai alamat tetap `/home/user/guardian-rising` (di mesin baru: `ln -s <folder repo ini> /home/user/guardian-rising`) dan folder sementara `/tmp/claude-0/s/451803826324/scratchpad`, tempat lune, luau-compile, dan Blender dipasang. Keduanya tidak ada di repo ini.
- Tidak ada token atau kunci di sini. `tools/studio/rs.py` membaca `RUSTUDIO_URL` dan `RUSTUDIO_TOKEN` dari environment.
- File `.rbxl` tidak disimpan karena hasil build.
