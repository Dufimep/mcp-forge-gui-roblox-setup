# Cara update Guardian Rising

Semua yang sering diganti ada di **satu file**: `ReplicatedStorage > Shared > Updates`.
File itu tidak menyentuh save pemain, jadi aman diubah kapan saja.

**Langkahnya selalu sama:** buka file → ubah → **Play** sebentar untuk cek → publish.
Kalau saat Play muncul error merah berisi `Updates`, biasanya ada koma atau tanda kutip yang kurang.

## 1. Kabar update (muncul sekali untuk setiap pemain)

Naikkan `U.Version`, lalu tambah satu blok baru di paling atas `U.News`:

```lua
U.Version = "4.1"
U.News = {
	{
		version = "4.1", title = "LANTERN NIGHT", c = rgb(255, 140, 70),
		notes = {
			"New code: LANTERN",
			"Bosses hit a little softer in World Tier 2",
		},
	},
	-- blok versi 4.0 yang lama tetap di bawah sini
```

Kalau `U.Version` tidak dinaikkan, kabarnya tidak muncul.

## 2. Kode hadiah

Tambah satu baris di `U.Codes`:

```lua
	LANTERN = { souls = 5, text = "+5 Souls" },
```

| Isi | Hadiah |
|---|---|
| `coins = 5000` | Coins |
| `relics = 100` | Relics |
| `souls = 5` | Souls |
| `dust = 200` | Dust |
| `pearls = 300` | Moon Pearls (mata uang utama) |
| `seals = 5` | Spirit Seal (tiket gacha, gratis dari kode) |
| `potion = "chi", seconds = 900` | x2 Chi selama 15 menit (`"coins"` untuk x2 Coins) |

- `text` adalah tulisan yang dibaca pemain.
- Nama kode pakai HURUF BESAR tanpa spasi.
- Untuk mematikan kode, tambahkan `off = true` di dalam kurungnya.

## 3. Event mingguan

Ganti sendiri setiap Senin 00:00 UTC (07:00 WIB), tanpa kamu buka apa-apa.

- Mau satu event jalan terus: `U.force = "hunt"`. Kembali normal: `U.force = nil`.
- Mau event baru: salin satu baris di `U.Events`, lalu ganti `id`, nama, dan isinya.

| Isi | Artinya |
|---|---|
| `elites = 2` | Elite 2x lebih sering |
| `lucky = 3` | Treasure Spirit 3x lebih sering |
| `loot = 1.6` | Talisman 60% lebih sering |
| `bond = 2` | Bond 2x |
| `coins = 1.25` | Coins +25% |
| `points = 2` | Poin musim dan Rank 2x |
| `titan = 2` | Relics dari world boss 2x |
| `trial = 2` | Relics dari Trial 2x |
| `souls = 0.3` | Peluang tambahan dapat Soul dari elite |
| `rest = 2` | Moon Pearls di Quiet Garden terkumpul 2x lebih cepat |

## 4. Musim (Season)

Berganti sendiri setiap 8 minggu, dan daftarnya berulang terus.

- Ganti nama atau tambah musim: ubah daftar `names` di `U.Season`.
- Jangan ubah `start` atau `weeks` di tengah musim, karena hitungan musimnya ikut bergeser.

## 5. Mengatur susah atau gampang

Ada di `ReplicatedStorage > Shared > Config`. Ubah sedikit-sedikit, misalnya 10%, lalu coba.

| Bagian | Pengaruhnya |
|---|---|
| `Config.Bond` | Lama menaikkan Bond (`base` dan `growth` makin besar = makin lama) |
| `Config.Rank` | Lama menaikkan Rank |
| `Config.World` | `foe` = musuh di awal World Tier 2, `step` = berapa kali lebih kuat tiap World Tier berikutnya |
| `souls` pada tiap guardian di `Config.Guardians` | Harga Souls guardian itu |

## 6. Menjual item Robux (Store)

Ke-20 produk **sudah dibuat** di game kamu, lengkap dengan gambar dan harga. Kamu tidak perlu membuat apa-apa.

**Mengubah harga:** buka **create.roblox.com** → **Creations** → pilih game → **Monetization** → **Developer Products** → pilih produknya → ubah harga → simpan. Toko di dalam game ikut berubah sendiri dalam beberapa menit.

**Berhenti menjual satu barang:** matikan **Item for Sale** di halaman yang sama. Barangnya hilang dari toko.

**Jangan ubah namanya.** Game mengenali produk dari namanya.

| Nama produk | Kunci | Harga awal (Robux) | Isinya |
|---|---|---|---|
| `Starter Pack` | `starter` | 49 | 800 Moon Pearls, 50 Souls, 1500 Dust, x2 Chi dan x2 Coins 2 jam (sekali beli) |
| `Moon Blessing` | `blessing` | 149 | 300 Moon Pearls langsung, lalu 120 setiap hari main selama 30 hari |
| `500 Moon Pearls` | `pearls500` | 49 | Pembelian pertama dapat 2x lipat |
| `1100 Moon Pearls` | `pearls1100` | 99 | Pembelian pertama dapat 2x lipat |
| `3000 Moon Pearls` | `pearls3000` | 249 | Pembelian pertama dapat 2x lipat |
| `6500 Moon Pearls` | `pearls6500` | 499 | Pembelian pertama dapat 2x lipat |
| `14000 Moon Pearls` | `pearls14000` | 999 | Pembelian pertama dapat 2x lipat |
| `30000 Moon Pearls` | `pearls30000` | 1999 | Pembelian pertama dapat 2x lipat |
| `1 Spirit Seal` | `seals1` | 9 | 1 tiket gacha |
| `10 Spirit Seals` | `seals10` | 79 | 10 tiket gacha |
| `55 Spirit Seals` | `seals55` | 399 | 55 tiket gacha |
| `Limited Guardian Contract` | `limited` | 1199 | Langsung dapat guardian limited yang sedang tampil, tanpa gacha |
| `Sovereign Contract` | `sovereign` | 1999 | Langsung dapat Eclipse Sovereign, tanpa gacha |
| `Double Chi Forever` | `chi` | 299 | x2 Chi selamanya |
| `Double Coins Forever` | `coins` | 249 | x2 Coins selamanya |
| `Extra Summon Slot` | `slot` | 149 | 1 slot summon tambahan |
| `Long Rest` | `rest` | 99 | Latihan offline sampai 24 jam, kekuatan penuh |
| `VIP` | `vip` | 199 | +25% poin Rank dan musim, plus gelar VIP |
| `x2 Chi 1 Hour` | `chi1h` | 19 | x2 Chi 1 jam |
| `x2 Coins 1 Hour` | `coins1h` | 19 | x2 Coins 1 jam |

**Sebelum diumumkan ke pemain, beli dulu satu yang murah** (`500 Moon Pearls`) dari aplikasi Roblox untuk memastikan hadiahnya masuk. Pembelian ini memakai Robux sungguhan.

## 7. Moon Pearls dan gacha

**Moon Pearls** adalah mata uang utama: bisa untuk gacha dan untuk semua barang di Pearl Shop. **100 Moon Pearls = 1 Spirit Seal** (tiket gacha). Seal yang dimiliki selalu dipakai dulu.

Pemain gratis mendapatkannya dari login harian, festival, misi harian (tiap misi mengisi bar dan membuka peti), misi mingguan dan bulanan, AFK di Quiet Garden (12 setiap 30 menit, paling banyak 8 kali sehari), menyelesaikan pulau baru dan mengalahkan lord realm untuk pertama kali, hadiah musim, dan kode. Di game semuanya terkumpul di satu halaman: ketuk Moon Pearls di layar.

Yang bisa kamu atur sendiri:

| Apa | Di mana |
|---|---|
| **Festival berikutnya** | `Shared > Updates`, bagian `U.Festivals`: salin satu baris, ganti `id`, `name`, tanggal `from` dan `to`, serta hadiahnya. **`id` harus baru**, kalau tidak pemain dianggap sudah mengambilnya |
| Misi harian dan hadiahnya | `Shared > Config`, bagian `Config.Quests`. Lima dipilih otomatis tiap hari |
| Isi lima peti harian | `Config.Activity` |
| Guardian pilihan pemain baru | `Config.Newcomer` |

| Banner | Harga 1x gacha | Pasti dapat hadiah utama paling lambat | Isi utama |
|---|---|---|---|
| Crown of the Eclipse | 3 Seal (300) | gacha ke-80 | Eclipse Sovereign, guardian terkuat |
| Limited Spirit | 2 Seal (200) | gacha ke-80 | Guardian limited, ganti setiap 2 minggu |
| Wandering Spirits | 1 Seal (100) | gacha ke-60 | Prism Archon, Hollow Reaper, Gale Dancer |
| Beasts of Legend | 1 Seal (100) | gacha ke-50 | Beast baru |
| Dream Menagerie | 1 Seal (100) | gacha ke-30 | Summon baru |

- Setiap 10 gacha pasti ada minimal satu hadiah Epic.
- Kalau hadiah utamanya bukan yang ada di poster, hadiah utama berikutnya **pasti** yang di poster.
- Semakin mahal bannernya, semakin besar efek serangan dan ultimate guardiannya.
- Urutan guardian limited: `Shared > Gate`, baris `G.Limited`.
- Peluang: `Shared > Gate`, bagian `G.Banners`. Angka `chance` adalah persen, dan **jumlah satu banner harus tepat 100**.
- Barang dan harga Pearl Shop: `Shared > Gate`, bagian `G.Shop`.
- Tombol **Details** di game membaca angka dari tabel yang sama. Jadi peluang yang ditampilkan selalu peluang yang dipakai.

**Aturan Roblox yang wajib dijaga:** semua peluang harus terlihat sebelum pemain membayar, dan gacha berbayar harus disembunyikan di negara yang melarangnya. Game ini sudah mengaturnya sendiri. Jangan hapus tombol Details, dan jangan jual Coins atau Relics langsung dengan Robux: Coins bisa dipakai beli Seal, dan Relics bisa dipakai memutar Spirit Eye, jadi keduanya ikut dihitung sebagai gacha berbayar.

## 8. File suara sendiri

Game punya 199 suara dalam satu file: `GuardianRisingAudio.ogg`. Semuanya diracik dari rekaman asli yang bebas dipakai (CC0); daftar sumbernya ada di `tools/sfx_cc0/SOURCES.md`. Versi 4.2 sudah diunggah ke akunmu dan nomornya sudah terisi. Langkah di bawah hanya perlu kalau kamu mau mengganti filenya sendiri.

1. Buka **create.roblox.com** di Chrome, masuk dengan akun **yang memiliki game ini**.
2. Pilih **Creations** → **Development Items** → **Audio** → **Upload Asset**.
3. Pilih file `GuardianRisingAudio.ogg`, beri nama, lalu kirim. Tunggu sampai lolos pemeriksaan Roblox.
4. Buka audionya, salin **Asset ID** (angka saja), lalu isi di `Updates`:

```lua
U.SoundFile = 1234567890
```

Selama masih `0`, atau kalau filenya belum lolos, game memakai campuran suara gratis dari Roblox. Jadi game tidak pernah bisu.

## 9. Varekh, Caldrith, dan Forgotten Salvation, guardian yang hanya bisa didapat sebagai hadiah

- Siapa pun boleh punya, asal diberi olehmu. Tidak ada di gacha, toko, atau kode. Kamu (akun pemilik game) selalu punya.
- Pemain lain melihat bayangan "???" dengan tulisan "A gift only" sampai kamu memberikannya.
- Cara memberi: buka panel Admin, ketuk tombol "Player" di atas sampai muncul nama orangnya, pilih guardian-nya, tekan GIVE dua kali. Orangnya harus satu server denganmu.
- Penerima melihat animasi gacha paling tinggi, dan guardian itu tersimpan di akunnya untuk seterusnya.
- Cara menarik kembali: pilih orangnya lagi, tekan TAKE BACK dua kali. Orangnya juga harus satu server.
- Admin lain (`Config.Admins`) tidak bisa memberi, dan penerima tidak bisa meneruskannya ke orang lain.
- Evolusi terbuka di Awaken level 2, 4, 6, dan 9. Kamu bisa mencobanya dari panel Admin, tombol 1 sampai 5.
- Isi jurus, nama, warna, dan kekuatannya ada di `src/ReplicatedStorage/Shared/Varekh.luau`, `Caldrith.luau`, dan `Salvation.luau`.
- Caldrith punya mode marah (tombol X, atau tombol "Wrath" di HP). Lama, jeda, dan bonus damage-nya diatur di `Caldrith.luau`, bagian `V.Wrath`: satu angka untuk setiap evolusi.
- Forgotten Salvation mengubah penampilan dan senjata pemainnya, lain di tiap evolusi. Tombolnya juga lain: bar ultimate terbagi dua, plus jurus keempat dan tombol ganti bentuk. Guardian lain tetap memakai tombol lama.
- Setengah bar = ultimate biasa (R). Bar penuh = Time Over (X): tiga jurusnya berubah, dan R menjadi ultimate gabungan dua dunia. Lamanya, bonus damage, dan jeda Second Chance diatur di `Salvation.luau`, bagian `V.Over` dan `V.Undo`.

## 10. Mata uang, supaya pemain tidak bingung

| Nama | Dipakai untuk | Dapat dari |
|---|---|---|
| **Coins** | Membeli guardian, jurus, dan upgrade | Pulau, musuh, misi |
| **Moon Pearls** | Gacha dan Pearl Shop | Misi, hadiah, Quiet Garden, atau Robux |

Hanya dua ini yang tampil di atas layar. Spirit Seal adalah tiket gacha. Souls, Dust, Relics, dan bahan crafting ada di **Bag**, dan setiap barang bisa ditekan untuk melihat tempat mencarinya.

Coins sekarang dihitung dalam ribuan dan jutaan, bukan quintillion. Coins lama pemain ditukar otomatis dengan nilai yang sama saat mereka masuk pertama kali. Chi memang tetap besar, karena Chi adalah kekuatan, bukan uang.

## 11. Forge (crafting)

- Setiap realm punya **bahan** (dibawa musuhnya) dan **inti** (dijaga bosnya). Dari situ pemain membuat 1 senjata dan 1 mahkota untuk setiap realm, jadi 30 resep.
- Senjata dan mahkota bisa ditingkatkan sampai +10. Bentuk guardian yang lebih tinggi (Awaken) juga memakai bahan.
- Isi dan kekuatan resep: `ReplicatedStorage > Shared > Forge`.

**Resep limited** diatur di `Updates`, bagian `U.Forge`. Salin satu blok, lalu ganti tanggal, nama, dan bahannya:

```lua
	{
		id = "lantern", name = "Lantern Festival", c = rgb(255, 150, 80), from = "2027-02-10", to = "2027-02-28", material = "Paper Flame", look = "frost",
		items = {
			{ id = "w_lantern", slot = "weapon", name = "Lanternlight Blade", side = "tech", need = 90 },
			{ id = "k_lantern", slot = "crown", name = "Festival Crown", side = "coins", need = 70 },
		},
	},
```

- `from` dan `to` adalah hari pertama dan terakhir. Di luar tanggal itu resepnya tidak bisa dibuat, tetapi barang yang sudah dibuat tetap milik pemain.
- `id` harus baru dan jangan pernah diganti lagi, karena tersimpan di akun pemain.
- `look = "frost"` memakai model yang sudah ada. Kalau mau model baru, minta saya buatkan.

## 12. Party (maksimal 3 orang)

Pemain menekan orang lain, lalu memilih **Invite**. Satu party menyelesaikan pulau bersama, bisa saling membangunkan saat kalah, dan masing-masing dapat hadiahnya sendiri. Angkanya ada di `Config.Party`.

## 13. Langit dan suasana tiap realm

- Gambar langit ada di `Shared/Icons` bagian `Icons.Skies`, lantai arena di `Icons.Floors`.
- Suasana (jam, warna cahaya, kabut) ada di `Client/World`, tabel `LOOKS`. Misalnya `clock = 16.1` berarti jam 4 sore dan `fog` adalah jarak pandang (makin besar makin jauh).
- Untuk event, langit sebuah realm bisa diganti sementara dengan langit realm lain: salin barisnya di `Icons.Skies`.

## 14. Layar pembuka (loading screen)

- Skripnya `ReplicatedFirst/LoadingScreen`. Semua gambarnya ada di tabel `ID` paling atas: langit (`back`), guardian, dua sayap, halo, awan, dan logo.
- Untuk ganti gambar, unggah gambar baru ke Roblox lalu tukar nomornya di tabel itu. Ukuran dan posisinya tetap.
- `SHOW = 3.4` adalah berapa detik gambarnya minimal tampil.

## 15. Gambar efek (VFX)

- Nomor gambarnya ada di `Shared/Icons`, tabel `Icons.Film`. `id` adalah versi ringan (16 gambar dalam satu lembar), `hd` adalah versi tajam (4 lembar, masing-masing 4 gambar).
- Versi tajam dipakai otomatis kalau efeknya besar di layar. HP lemah tetap memakai versi ringan.
- File aslinya ada di `assets/films_hd`. Ukuran satu lembar jangan lebih dari 1024 x 1024, karena Roblox mengecilkan yang lebih besar.

## Ide jadwal supaya game tetap hidup

- **Tiap minggu:** 1 kode baru dan 1 baris kabar.
- **Tiap 2–4 minggu:** 1 event baru.
- **Tiap 8 minggu:** musim baru, plus guardian limited, boss, atau realm baru. Yang ini minta saya buatkan.
