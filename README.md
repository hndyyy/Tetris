# Implementasi Game Tetris di FPGA Basys 3 (100% VHDL)

Implementasi game **Tetris** berbasis **VHDL** penuh untuk board FPGA **Digilent Basys 3 (Xilinx/AMD Artix-7 `xc7a35tcpg236-1`)**. Proyek ini menampilkan arena permainan melalui **VGA 640×480 @ 60Hz**, menampilkan skor secara real-time di **7-Segment Display 4-digit**, dan dikendalikan langsung menggunakan **5 tombol fisik (Push Buttons) bawaan Basys 3** tanpa memerlukan keyboard PS/2 eksternal.

---

## Ringkasan Perubahan Utama

Dibandingkan versi awal (Verilog + Keyboard PS/2), proyek ini telah dimigrasikan dan diperbarui sebagai berikut:

1. **Migrasi Penuh ke 100% VHDL (`.vhd`)**
   - Seluruh modul (`Tetris_top`, `tetris_main`, `tetris_vga2`, `tetris_seg`, `button_input`, `debouncer`) telah ditulis dalam VHDL standar (kompatibel VHDL-1993) dan seluruh file `.v` lama beserta modul keyboard PS/2 (`key_input.v`) telah dihapus.
   - File proyek Vivado (`project_tetris.xpr`) telah diperbarui dengan `TargetLanguage = VHDL` dan mendaftarkan seluruh file `.vhd` aktif.
2. **Migrasi Input dari Keyboard PS/2 ke Push Buttons Basys 3**
   - Menggantikan interface PS/2 (`kclk`, `kdata`) dengan 5 push button bawaan Basys 3 (`btnU`, `btnD`, `btnL`, `btnR`, `btnC`) melalui modul `button_input.vhd` dan `debouncer.vhd`.
   - Dilengkapi *2-stage input synchronizer*, *debouncer* ~10 ms, *rising-edge detector*, serta *pulse stretcher* 8 siklus `clk` (80 ns = 2 siklus `clk2` 25 MHz) agar setiap tekanan tombol selalu terbaca oleh FSM `tetris_main` tanpa terlewat.
   - Constraint pin di `Basys3_Master.xdc` telah diselaraskan ke tombol fisik Basys 3 dan pin PS/2 dinonaktifkan.
3. **Perbaikan Kompilasi & Sintesis VHDL**
   - Memperbaiki bentrok penamaan *case-insensitive* VHDL (`B` vs `b`) di `tetris_vga2.vhd` (sinyal internal diganti ke `row_a` dan `row_b`).
   - Memperbaiki warning `VRFC 10-471` di `tetris_main.vhd` dengan mengubah konstanta state `PS_*` dan `S_*` menjadi literal biner 5-bit yang *locally static*.
   - Menyelaraskan port `Tetris_top.vhd` dengan `button_input.vhd` dan men-drive sinyal output LED `t <= '0'`.

---

## Fitur Utama

- **Tampilan VGA 640×480 @ 60Hz**:
  - Arena permainan 10 kolom × 20 baris dengan masker dinding berbentuk trapesium/corong di bagian bawah.
  - Double buffering (`GridA_Buff` dan `GridB_Buff`) untuk rendering stabil tanpa tearing.
  - Pewarnaan 8-bit RGB (`R[2:0]`, `G[2:0]`, `B[1:0]`):
    - Latar belakang: Hitam (`000_000_00`)
    - Bingkai/dinding: Putih (`111_111_11`)
    - Balok yang sudah terkunci (`GridS` / `GridA` VGA): Cyan (`000_111_11`)
    - Balok aktif yang sedang jatuh (`GridA` / `GridB` VGA): Ungu (`011_001_11`)
    - Overlap (indikator tumpukan): Merah (`111_000_00`)
- **Kontrol Push Button Bawaan Basys 3**:
  - Menggunakan 5 tombol arah & tengah (`BTNU`, `BTND`, `BTNL`, `BTNR`, `BTNC`) dengan debouncing stabil.
- **Skor Real-Time di 7-Segment Display**:
  - Menampilkan skor 4 digit desimal (BCD) secara multiplexed pada 4-digit common-anode 7-segment display.
- **Mekanisme Game Tetris Lengkap**:
  - 7 jenis Tetromino (`O`, `I`, `S`, `Z`, `L`, `J`, `T`) dengan total 19 state rotasi.
  - Deteksi tabrakan dinding, balok terkunci, serta koreksi posisi setelah rotasi (*spin correction*).
  - Penurunan balok otomatis (*auto descent*) dan percepatan manual (*soft drop*).
  - Penghapusan baris penuh (*multi-line clear*) dan deteksi *Game Over*.

---

## Kebutuhan Hardware & Software

- **Board FPGA**: Digilent Basys 3 (AMD/Xilinx Artix-7 `xc7a35tcpg236-1`)
- **Monitor**: Monitor dengan input VGA (640×480 @ 60Hz)
- **Kabel**: Kabel Micro-USB (power & programming) dan kabel VGA
- **Software**: AMD/Xilinx Vivado Design Suite (teruji sukses sintesis, implementasi, dan *bitstream generation* di **Vivado 2026.1**)

---

## Arsitektur & Struktur Proyek

```text
Tetris/
├── project_tetris.xpr                     # File proyek Vivado (TargetLanguage: VHDL)
├── README.md                              # Dokumentasi proyek
└── project_tetris.srcs/
    ├── sources_1/new/
    │   ├── Tetris_top.vhd                 # Modul Top-Level (integrasi seluruh sistem)
    │   ├── button_input.vhd               # Pemroses 5 tombol Basys 3 (edge detect + pulse stretch)
    │   ├── debouncer.vhd                  # 2-FF synchronizer + debouncer generik (~10 ms)
    │   ├── tetris_main.vhd                # Core game engine & Finite State Machine (FSM)
    │   ├── tetris_vga2.vhd                # Kontroler VGA 640x480 @ 60Hz & renderer grid
    │   └── tetris_seg.vhd                 # Driver 7-segment display 4-digit (BCD multiplexed)
    └── constrs_1/new/
        └── Basys3_Master.xdc              # Pemetaan pin I/O Basys 3
```

### Hierarki Modul

```text
Tetris_top (Tetris_top.vhd)
├── btn_ctrl : button_input (button_input.vhd)
│   ├── deb_u : debouncer (debouncer.vhd)  -- btnU (Up)
│   ├── deb_d : debouncer (debouncer.vhd)  -- btnD (Down)
│   ├── deb_l : debouncer (debouncer.vhd)  -- btnL (Left)
│   ├── deb_r : debouncer (debouncer.vhd)  -- btnR (Right)
│   └── deb_c : debouncer (debouncer.vhd)  -- btnC (Center)
├── M_TET    : tetris_main  (tetris_main.vhd)
├── M_VGA    : tetris_vga2  (tetris_vga2.vhd)
└── M_SEG    : tetris_seg   (tetris_seg.vhd)
```

---

## Deskripsi Modul

### 1. `Tetris_top.vhd`
Modul *top-level* yang menghubungkan seluruh komponen:
- Menerima clock 100 MHz (`clk`) dan 5 push button Basys 3 (`btnU`, `btnD`, `btnL`, `btnR`, `btnC`).
- Menghubungkan pulsa hasil `button_input` (`pulse_left`, `pulse_right`, `pulse_down`, `pulse_spin`, `pulse_reset`) ke `tetris_main` (`Btn_Pause` di-set `'0'`).
- Meneruskan `GridS` dan `GridA` (masing-masing 200 bit) ke `tetris_vga2` serta `Score` (13 bit) ke `tetris_seg`.
- Men-drive LED indikator `t <= '0'`.

### 2. `debouncer.vhd`
Modul *debouncer* generik (`COUNT_MAX`, `COUNT_WIDTH`):
- Menggunakan *2-stage flip-flop synchronizer* (`sync_0`, `sync_1`) untuk menghindari metastabilitas dari tombol fisik asinkron.
- Menahan perubahan output hingga sinyal tombol stabil selama `COUNT_MAX` siklus clock.

### 3. `button_input.vhd`
Modul antarmuka 5 push button Basys 3:
- Menginstansiasi 5 `debouncer` dengan `COUNT_MAX = 1_000_000` (`COUNT_WIDTH = 20`) untuk waktu debounce **~10 ms** pada clock 100 MHz.
- Mendeteksi *rising edge* (saat tombol mulai ditekan) dan membangkitkan pulsa aktif-tinggi selama **8 siklus `clk` (80 ns = 2 siklus `clk2` 25 MHz)** sehingga pasti tertangkap oleh domain clock `clk2` di `tetris_main` tanpa pemicuan ganda.

### 4. `tetris_main.vhd`
Inti logika permainan berbasis FSM pada `clk2` (25 MHz dari pembagi `clk / 4`):
- **Grid**: `Grid_Settled(199 downto 0)` untuk balok terkunci dan `Grid_Active(229 downto 0)` untuk balok aktif (dengan 3 baris spawn buffer di atas).
- **State Machine**: `S_Start`, `S_Initialize`, `S_GenerateNewPiece`, `S_Idle`, `S_MoveLeft`, `S_MoveRight`, `S_Spin`, `S_SpinCorrection`, `S_Wait`, `S_Tick`, `S_CleanFullRows`, `S_CleanEmptyRows`, `S_CheckLoss`, `S_GameOver`, `S_Pause`.
- **Sistem Skor** (`Score` 13-bit, maks 8191):
  - 1 baris terhapus: **+5 poin**
  - 2 baris terhapus: **+15 poin**
  - 3 baris terhapus: **+25 poin**
  - 4 baris terhapus (Tetris): **+40 poin**

### 5. `tetris_vga2.vhd`
Kontroler sinyal VGA 640×480 @ 60Hz:
- Menghasilkan `pxl_clk` 25 MHz (`clk / 4`), sinyal sinkronisasi `HSync` dan `VSync`, serta koordinat `HorizontalCounter` (0–799) dan `VerticalCounter` (0–524).
- Merender arena 10×20 sel (masing-masing sel 16×16 piksel → area game 160×320 piksel di tengah layar) beserta border putih dan bentuk trapesium melalui fungsi `is_trapezium_space`.

### 6. `tetris_seg.vhd`
Driver display 7-segment 4-digit (common anode, active-low):
- Menggunakan pembagi clock 13-bit secara sinkron pada `clk` 100 MHz (~12,2 kHz) untuk mengekstrak 4 digit desimal (`satuan`, `puluhan`, `ratusan`, `ribuan`) dari `num(12 downto 0)` dan melakukan multiplexing anoda `an(3 downto 0)` beserta pola segmen `seg(7 downto 0)`.

---

## Kontrol Permainan (Push Buttons Basys 3)

| Tombol Basys 3 | Port | Pin | Fungsi |
| :--- | :--- | :--- | :--- |
| **Up (`BTNU`)** | `btnU` | `T18` | Putar balok (*Rotate*) / Mulai game (di layar *Start* & *Game Over*) |
| **Down (`BTND`)** | `btnD` | `U17` | Turunkan balok lebih cepat (*Soft Drop*) |
| **Left (`BTNL`)** | `btnL` | `W19` | Geser balok ke kiri |
| **Right (`BTNR`)** | `btnR` | `T17` | Geser balok ke kanan |
| **Center (`BTNC`)** | `btnC` | `U18` | Mulai / Reset permainan |

---

## Pemetaan Pin (`Basys3_Master.xdc`)

Semua port menggunakan standar tegangan `LVCMOS33` (`CFGBVS = VCCO`, `CONFIG_VOLTAGE = 3.3V`):

| Sinyal | Pin Basys 3 | Keterangan |
| :--- | :--- | :--- |
| `clk` | `W5` | System clock 100 MHz |
| `btnU`, `btnD`, `btnL`, `btnR`, `btnC` | `T18`, `U17`, `W19`, `T17`, `U18` | 5 Push Buttons |
| `HSync`, `VSync` | `P19`, `R19` | Sinkronisasi VGA |
| `R[2:0]` | `N19`, `J19`, `H19` | VGA Red (3-bit) |
| `G[2:0]` | `D17`, `G17`, `H17` | VGA Green (3-bit) |
| `B[1:0]` | `J18`, `K18` | VGA Blue (2-bit) |
| `Seg[7:0]` | `V7`, `U7`, `V5`, `U5`, `V8`, `U8`, `W6`, `W7` | Katoda 7-Segment (DP, CG–CA, active-low) |
| `An[3:0]` | `W4`, `V4`, `U4`, `U2` | Anoda 7-Segment 4-digit (active-low) |
| `t` | `U16` | LED0 (di-set `'0'`) |

---

## Cara Membuka, Build, dan Upload di Vivado

1. Buka **AMD/Xilinx Vivado** → klik **Open Project** → pilih `project_tetris.xpr`.
   - Jika membuka di versi Vivado lebih baru (misal Vivado 2026.1), klik **OK** pada pop-up *Automatically upgrade to the current version*.
2. Pastikan di panel **Sources → Design Sources**, `Tetris_top` menjadi **Top Module** dengan seluruh submodul `.vhd` terdeteksi, dan `Basys3_Master.xdc` aktif di **Constraints**.
3. Pada panel **Flow Navigator** di kiri, jalankan berurutan:
   - **Run Synthesis**
   - **Run Implementation**
   - **Generate Bitstream** (menghasilkan `project_tetris.runs/impl_1/Tetris_top.bit`)
4. Sambungkan board **Basys 3** ke komputer via kabel USB, sambungkan monitor ke port **VGA**, lalu nyalakan switch **POWER** ke ON.
5. Klik **Open Hardware Manager** → **Open Target** → **Auto Connect** → **Program Device** → pilih `Tetris_top.bit` → klik **Program**.
6. Tekan tombol **Up (`BTNU`)** atau **Center (`BTNC`)** pada Basys 3 untuk memulai permainan.

---

## Hasil Implementasi (Vivado 2026.1 — Artix-7 `xc7a35tcpg236-1`)

Hasil aktual setelah *Synthesis*, *Implementation (Place & Route)*, dan *Generate Bitstream*:

### Utilisasi Resource

| Resource | Terpakai | Tersedia | Utilisasi |
| :--- | ---: | ---: | ---: |
| **Slice LUTs** | 2.822 | 20.800 | 13,57% |
| **Slice Registers (Flip-Flops)** | 1.196 | 41.600 | 2,88% |
| **Latches** | 0 | 41.600 | 0,00% |
| **Block RAM Tile** | 0 | 50 | 0,00% |
| **DSPs** | 0 | 90 | 0,00% |
| **Bonded IOB** | 29 | 106 | 27,36% |
| **BUFGCTRL** | 3 | 32 | 9,38% |

### Ringkasan Timing & Daya

- **Clock Constraint (`sys_clk_pin` 100 MHz / 10 ns)**: **All user specified timing constraints are met**
  - Setup — **WNS**: `+6,135 ns` (`0` failing endpoints)
  - Hold — **WHS**: `+0,154 ns` (`0` failing endpoints)
  - Pulse Width — **WPWS**: `+4,500 ns` (`0` failing endpoints)
- **Estimasi Daya Total On-Chip**: `0,089 W` (`0,017 W` dynamic, `0,072 W` static)
- **Bitstream**: `project_tetris.runs/impl_1/Tetris_top.bit` berhasil dibuat
