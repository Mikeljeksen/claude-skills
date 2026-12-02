# claude-skills

Kumpulan skill, mod dan plugin Claude Code yang saya pakai, bisa dipasang dan di-update dengan satu perintah (Windows, macOS, Linux).

Repo ini tidak menyimpan isi skill-nya. Isinya cuma daftar link ke repo aslinya ([`skills.txt`](skills.txt), [`plugins.txt`](plugins.txt)). Installer selalu mengambil versi terbaru langsung dari sumbernya, jadi update dari pembuatnya otomatis ikut.

## Pasang

### Lewat Claude (paling gampang)

Tempel ini ke Claude Code:

```
install skill https://github.com/Mikeljeksen/claude-skills
```

<details>
<summary>Instructions for Claude (read this when asked to install or update from this repo)</summary>

1. Clone the repo to a temp folder: `git clone https://github.com/Mikeljeksen/claude-skills.git <tmp>`.
2. Run `bash <tmp>/install.sh --list` to see what is installable.
3. Before installing, ask the user (AskUserQuestion, in their language) which scope they want: **everything**, **skills only**, **mods & plugins only**, or **explain first** (summarize the catalog below by group, then ask again). If they want to pick, offer the groups from the catalog with `multiSelect: true` (max 4 options per question).
4. Install:
   - everything: `bash <tmp>/install.sh`
   - skills only: `bash <tmp>/install.sh --skills-only`
   - mods & plugins only: `bash <tmp>/install.sh --plugins-only`
   - a selection: `bash <tmp>/install.sh <name> <name> ...`
   - update only what is installed: `bash <tmp>/install.sh --update`

   On Windows run it with the Bash tool (Git Bash), not PowerShell. Mods and plugins need the `claude` CLI.
5. Report what was installed or skipped, the per-machine setup the user's picks need (table below), and tell them to open a new chat. Delete the temp clone.

</details>

### Dari terminal (Git Bash di Windows)

```bash
git clone https://github.com/Mikeljeksen/claude-skills && cd claude-skills
./install.sh                     # semuanya
./install.sh --skills-only       # skill saja
./install.sh --plugins-only      # mod dan plugin saja
./install.sh better-ui supabase  # cuma yang disebut
./install.sh --list              # lihat semua yang bisa dipasang
```

Setelah itu buka **chat baru** di Claude Code (`/clear` tidak cukup).

### Update

```bash
git pull && ./install.sh --update   # update yang sudah terpasang saja
git pull && ./install.sh            # update + pasang yang baru
```

## Isinya

### Desain & frontend
| Skill | Sumber | Fungsinya |
| --- | --- | --- |
| `prototype` | [emilkowalski](https://github.com/emilkowalski/skills) | Beberapa versi UI yang benar-benar beda, dipilih lewat picker visual |
| `emil-design-eng` | [emilkowalski](https://github.com/emilkowalski/skills) | Filosofi Emil Kowalski soal polish UI, desain komponen dan animasi |
| `apple-design` | [emilkowalski](https://github.com/emilkowalski/skills) | Prinsip desain dan gerak ala Apple (gesture, spring, sheet) untuk web |
| `mobile-native` | [emilkowalski](https://github.com/emilkowalski/skills) | Bikin web app terasa native di HP: hover, tap highlight, 100vh, safe area |
| `break-ui` | [emilkowalski](https://github.com/emilkowalski/skills) | Uji UI dengan data terburuk: nama panjang, list kosong, angka besar |
| `scroll-craft` | [nateherkai](https://github.com/nateherkai/scroll-craft) | Landing page premium berbasis scroll |

### Kualitas interface, dari [jakubkrehel/skills](https://github.com/jakubkrehel/skills)
| Skill | Fungsinya |
| --- | --- |
| `better-interface` | Review satu layar atau seluruh interface, hasilnya satu laporan berperingkat |
| `interface-review` | Review branch/PR untuk masalah interface yang baru muncul |
| `better-accessibility` | Keyboard, fokus, ARIA, form, motion dan zoom sesuai WCAG 2.2 |
| `better-colors` | Palet, token warna semantik, konversi format, cek kontras |
| `better-layout` | Pengelompokan, alignment, urutan baca, struktur responsif |
| `better-typography` | Skala huruf, spasi, wrapping, truncation, tanda baca |
| `better-ui` | Radius, shadow, alignment optik, state ikon dengan nilai pasti |
| `better-writing` | Teks interface: label, error, empty state, konfirmasi |
| `build-design` | Bangun UI dari file Figma atau gambar desain |
| `state-machine` | Tampilkan semua state komponen di satu halaman dengan switcher |
| `explain-interface` | Jelaskan cara sebuah website atau efek dibuat, dari URL atau screenshot |
| `afk` | Kerjakan perbaikan proyek selagi kamu pergi, lalu tinggalkan laporan |

### Animasi, dari [emilkowalski/skills](https://github.com/emilkowalski/skills)
| Skill | Fungsinya |
| --- | --- |
| `animate` | Bikin animasi dari nol: tujuan, alat, properti, kurva, durasi |
| `animation-performance` | Jaga animasi tetap mulus dan cari penyebab patah-patah |
| `find-animation-opportunities` | Cari bagian yang sebaiknya dianimasikan |
| `improve-animations` | Audit semua animasi di codebase dan buat rencana perbaikan |
| `review-animations` | Review kode animasi dengan standar tinggi |
| `choreograph` | Atur beberapa elemen yang bergerak bersamaan |
| `gestures` | Drag, swipe dan sheet yang mengikuti jari 1:1 |
| `remove-animations` | Buang animasi yang tidak perlu |

### Video (HyperFrames), dari [heygen-com/hyperframes](https://github.com/heygen-com/hyperframes)
| Skill | Fungsinya |
| --- | --- |
| `hyperframes` | Pintu masuk wajib untuk semua permintaan video/animasi |
| `hyperframes-cli` | CLI: init, preview, render, publish |
| `hyperframes-registry` | Sekitar 450 blok dan komponen siap pakai |
| `slideshow` | Presentasi dengan presenter mode |
| `remotion-to-hyperframes` | Pindahkan video dari Remotion dan tool lain |
| `figma` | Pakai aset dan desain Figma di video |
| `media-use` | Musik, SFX, gambar, ikon, voiceover, color grade |
| `reverse-any-video` | Bangun ulang video apa pun jadi proyek HyperFrames yang bisa diedit |
| `style-sampling` | Episode baru dengan gaya video yang sudah terbukti |

### Database & browser
| Skill | Sumber | Fungsinya |
| --- | --- | --- |
| `supabase` | [supabase](https://github.com/supabase/agent-skills) | Semua urusan Supabase: database, auth, edge functions, storage, debugging |
| `supabase-postgres-best-practices` | [supabase](https://github.com/supabase/agent-skills) | Aturan Postgres untuk schema, migration, RLS, index, query lambat |
| `playwright-cli` | [microsoft](https://github.com/microsoft/playwright-cli) | Kendalikan browser dari shell untuk testing. Installer juga memasang CLI-nya |

### Mod (mengubah tampilan Claude Code)
| Mod | Sumber | Fungsinya |
| --- | --- | --- |
| `token-weather-usage` | [augiefra/claude-mods](https://github.com/augiefra/claude-mods) | Bar di atas prompt: sisa limit 5 jam/7 hari, hitung mundur cache, biaya sesi |
| `cache-keeper` | [nateherkai/claude-code-mods](https://github.com/nateherkai/claude-code-mods) | Peringatan cache, `/keepwarm`, `/board`, `/handoff`, `/cache` |

### Plugin
| Plugin | Sumber | Fungsinya |
| --- | --- | --- |
| `claude-security` | [anthropics](https://github.com/anthropics/claude-plugins-official) | `/claude-security`: cari dan verifikasi celah keamanan di codebase |
| `openseo` | [every-app/open-seo](https://github.com/every-app/open-seo) | Riset keyword, audit SEO, analisis kompetitor |

## Yang perlu disiapkan di komputer

| Item | Butuh |
| --- | --- |
| Semua | `git` 2.25+; di Windows jalankan dari Git Bash |
| `hyperframes*` dan skill video | Node.js / `npx` |
| `playwright-cli` | Node 18+ dan npm, plus Chrome atau browser lain |
| `scroll-craft` | Node, ffmpeg, Chrome/Edge |
| Mod | Claude Code 2.1.287+ dengan mods aktif di akunnya |
| `claude-security` | Python 3.9+ di `PATH` |
| `openseo` | Login sekali lewat `/mcp`, pilih OpenSEO. Layanan hosted-nya berbayar |

Tidak ada API key atau password di repo ini.

## Nambah atau hapus item

- Skill: satu baris di `skills.txt` (`nama  owner/repo  path/ke/folder-skill`) dan satu baris di tabel di atas.
- Mod atau plugin: satu baris di `plugins.txt` (`nama  owner/repo  nama-marketplace  mod|plugin`).
- Kalau installer bilang `not found in <repo>`, pembuatnya memindahkan skill itu; perbaiki path-nya di `skills.txt`.
