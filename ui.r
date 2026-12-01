ui <-page_fluid(
  title = "TextX-Ray — Pemindai Beban Kognitif & Pembaca Inklusif AI",
  theme = bs_theme(
    version = 5,
    bg = "#F8FAFC",
    fg = "#0F172A",
    primary = "#4F46E5",
    base_font = font_google("Plus Jakarta Sans"),
    heading_font = font_google("Plus Jakarta Sans")
  ),
  tags$head(
    tags$link(rel = "stylesheet", type = "text/css", href = "custom.css"),
    tags$script(src = "custom.js")
  ),
  
  # =========================================================
  # NAVBAR UTAMA (STICKY GLASSMORPHISM)
  # =========================================================
  tags$header(
    class = "web-navbar",
    div(
      class = "web-container d-flex justify-content-between align-items-center",
      tags$a(
        class = "brand-trigger go-landing",
        div(class = "brand-logo-box", icon("microscope")),
        div(
          tags$span(class = "text-dark fs-5", style = "font-weight: 800; letter-spacing: -0.02em;", "TextX-Ray"),
          tags$span(class = "text-muted ms-2 d-none d-md-inline", style = "font-size: 0.82rem; font-weight: 600;", "Literasi Inklusif AI")
        )
      ),
      
      div(
        class = "d-flex align-items-center gap-1 gap-md-2",
        tags$a(class = "nav-menu-link go-landing active-nav d-none d-sm-inline-block", `data-target` = "landing", "Beranda"),
        tags$a(class = "nav-menu-link go-landing d-none d-md-inline-block", `data-anchor` = "#fitur-section", "Fitur"),
        tags$a(class = "nav-menu-link go-landing d-none d-md-inline-block", `data-anchor` = "#cara-kerja-section", "Cara Kerja"),
        tags$a(class = "nav-menu-link go-studio d-none d-sm-inline-block", `data-target` = "studio", "Ruang Analisis"),
        tags$button(
          type = "button",
          class = "btn-nav-cta go-studio ms-1",
          "Mulai Pindai ", icon("arrow-right")
        )
      )
    )
  ),
  
  # =========================================================
  # VIEW 1: LANDING PAGE (BERANDA PRODUK)
  # =========================================================
  div(
    id = "view-landing",
    class = "page-view",
    
    div(
      class = "web-container",
      
      # 1. HERO SECTION (Hanya tombol "Mulai Pindai Sekarang" + Pratinjau Fotosintesis)
      tags$section(
        class = "landing-hero",
        div(
          class = "row align-items-center g-5",
          
          div(
            class = "col-lg-6 reveal-on-scroll",
            div(class = "hero-pill-badge", "Platform AI Keterbacaan Teks Bahasa Indonesia"),
            h1(
              class = "landing-headline",
              "Pindai Beban Kognitif Bacaan, ",
              tags$span(class = "text-gradient-brand", "Buka Akses Literasi"),
              " untuk Semua."
            ),
            p(
              class = "landing-lead",
              "TextX-Ray membantu guru, penulis, dan pelajar untuk mendeteksi kalimat yang terlalu padat secara sintaksis, memetakan konsep inti materi, serta menyajikannya dalam mode baca ramah disleksia."
            ),
            div(
              class = "mb-4",
              tags$button(
                type = "button",
                class = "btn-hero-primary go-studio",
                "Mulai Pindai Sekarang ", icon("arrow-right")
              )
            ),
            div(
              class = "d-flex flex-wrap gap-4 text-muted",
              style = "font-size: 0.84rem; font-weight: 600;",
              tags$span(icon("circle-check", class = "text-success me-1"), "Gratis dan Tanpa Login"),
              tags$span(icon("circle-check", class = "text-success me-1"), "Mendukung Upload File"),
              tags$span(icon("circle-check", class = "text-success me-1"), "Ramah Disleksia dan Suara"),
              tags$span(icon("circle-check", class = "text-success me-1"), "Aman, File Unggahan Tidak Tersimpan")
            )
          ),
          
          # Jendela Pratinjau Fotosintesis di Landing Page
          div(
            class = "col-lg-6 reveal-on-scroll reveal-delay-1",
            div(
              class = "hero-mockup-window",
              div(
                class = "mockup-header",
                div(
                  class = "mockup-dots",
                  tags$span(style = "background: #F43F5E;"),
                  tags$span(style = "background: #F59E0B;"),
                  tags$span(style = "background: #10B981;")
                ),
                tags$small(class = "text-muted fw-bold", "Pratinjau Pemindai TextX-Ray"),
                div(class = "mockup-score-pill", icon("gauge-high"), "Skor: 74 / 100")
              ),
              div(
                class = "mockup-body",
                div(
                  class = "d-flex justify-content-between align-items-center mb-3",
                  tags$small(class = "fw-bold text-uppercase text-muted", style = "letter-spacing: 0.05em;", "Hasil Sorotan Otomatis"),
                  span(class = "badge rounded-pill", style = "background: #EEF2FF; color: #4F46E5;", "Mode Disleksia Siap")
                ),
                div(
                  style = "line-height: 1.9; font-size: 0.94rem; color: #1E293B;",
                  tags$span(class = "sent-block sent-tinggi", landing_preview_sentences$tinggi),
                  tags$span(class = "sent-block sent-sedang", landing_preview_sentences$sedang),
                  tags$span(class = "sent-block sent-rendah", landing_preview_sentences$rendah)
                ),
                hr(class = "my-3"),
                div(
                  class = "row g-2 text-center",
                  div(
                    class = "col-4",
                    div(class = "p-2 rounded-3", style = "background: #F8FAFC; border: 1px solid #E2E8F0;",
                        tags$small(class = "text-muted d-block", style = "font-size: 0.72rem;", "Imbuhan Kompleks"),
                        tags$strong(class = "text-dark", "38.5%"))
                  ),
                  div(
                    class = "col-4",
                    div(class = "p-2 rounded-3", style = "background: #F8FAFC; border: 1px solid #E2E8F0;",
                        tags$small(class = "text-muted d-block", style = "font-size: 0.72rem;", "Konjungsi"),
                        tags$strong(class = "text-dark", "3 Klausa"))
                  ),
                  div(
                    class = "col-4",
                    div(class = "p-2 rounded-3", style = "background: #ECFDF5; border: 1px solid #A7F3D0;",
                        tags$small(class = "text-success d-block", style = "font-size: 0.72rem;", "Peta Konsep"),
                        tags$strong(class = "text-success", "Aktif"))
                  )
                )
              )
            )
          )
        )
      ),
      
      # 2. STATS & VALUE STRIP
      div(
        class = "stats-strip reveal-on-scroll",
        div(
          class = "row g-4 text-center text-md-start align-items-center",
          div(
            class = "col-md-4",
            div(class = "d-flex align-items-center justify-content-center justify-content-md-start gap-3",
                div(class = "feature-icon mb-0", style = "background: #EEF2FF; color: #4F46E5;", icon("brain")),
                div(
                  tags$h6(class = "fw-bold text-dark mb-1", "7 Indikator Linguistik"),
                  tags$small(class = "text-muted", "Evaluasi objektif berbasis struktur morfologi & sintaksis Indonesia.")
                ))
          ),
          div(
            class = "col-md-4",
            div(class = "d-flex align-items-center justify-content-center justify-content-md-start gap-3",
                div(class = "feature-icon mb-0", style = "background: #ECFDF5; color: #10B981;", icon("camera")),
                div(
                  tags$h6(class = "fw-bold text-dark mb-1", "Input Multi-Format"),
                  tags$small(class = "text-muted", "Analisis langsung dari teks tempel, dokumen PDF, maupun foto buku.")
                ))
          ),
          div(
            class = "col-md-4",
            div(class = "d-flex align-items-center justify-content-center justify-content-md-start gap-3",
                div(class = "feature-icon mb-0", style = "background: #FEF3C7; color: #D97706;", icon("universal-access")),
                div(
                  tags$h6(class = "fw-bold text-dark mb-1", "Desain Inklusif"),
                  tags$small(class = "text-muted", "Dilengkapi mode disleksia, penggaris fokus baca, dan pembaca suara.")
                ))
          )
        )
      ),
      
      # 3. FITUR UNGGULAN
      tags$section(
        id = "fitur-section",
        class = "reveal-on-scroll",
        style = "scroll-margin-top: 90px;",
        div(
          class = "section-header",
          div(class = "section-eyebrow", "Fitur Unggulan"),
          h2(class = "section-title", "Satu Platform untuk Analisis Teks & Kenyamanan Membaca"),
          p(class = "text-muted", "Dirancang khusus untuk membantu pendidik menyusun materi ajar yang proporsional sekaligus membantu siswa memahami bacaan kompleks.")
        ),
        div(
          class = "row g-4",
          div(
            class = "col-md-6 col-lg-3 reveal-on-scroll",
            div(
              class = "feature-card",
              div(class = "feature-icon", style = "background: #EEF2FF; color: #4F46E5;", icon("microscope")),
              h5(class = "fw-bold text-dark mb-2", "X-Ray Beban Kognitif"),
              p(class = "text-muted mb-0", style = "font-size: 0.9rem; line-height: 1.65;", "Model Random Forest mengklasifikasikan setiap kalimat ke tingkat Rendah, Sedang, atau Tinggi lengkap dengan skor berskala 0–100.")
            )
          ),
          div(
            class = "col-md-6 col-lg-3 reveal-on-scroll reveal-delay-1",
            div(
              class = "feature-card",
              div(class = "feature-icon", style = "background: #FFF1F2; color: #F43F5E;", icon("eye")),
              h5(class = "fw-bold text-dark mb-2", "Mode Ramah Disleksia"),
              p(class = "text-muted mb-0", style = "font-size: 0.9rem; line-height: 1.65;", "Mengubah latar baca menjadi warna krem hangat anti silau, memperlebar spasi antar-huruf, serta menyediakan reading ruler untuk memandu saat membaca.")
            )
          ),
          div(
            class = "col-md-6 col-lg-3 reveal-on-scroll reveal-delay-2",
            div(
              class = "feature-card",
              div(class = "feature-icon", style = "background: #ECFDF5; color: #10B981;", icon("diagram-project")),
              h5(class = "fw-bold text-dark mb-2", "Peta Konsep TF-IDF"),
              p(class = "text-muted mb-0", style = "font-size: 0.9rem; line-height: 1.65;", "Mengekstrak istilah inti kalimat secara otomatis dan membentuk jaringan hubungan antar-konsep yang interaktif.")
            )
          ),
          div(
            class = "col-md-6 col-lg-3 reveal-on-scroll reveal-delay-3",
            div(
              class = "feature-card",
              div(class = "feature-icon", style = "background: #FEF3C7; color: #D97706;", icon("file-pdf")),
              h5(class = "fw-bold text-dark mb-2", "OCR Buku & Pembaca Suara"),
              p(class = "text-muted mb-0", style = "font-size: 0.9rem; line-height: 1.65;", "Pindai halaman buku cetak melalui foto gambar dan dengarkan narasi bacaan dengan mode text-to-speech berbahasa Indonesia.")
            )
          )
        )
      ),
      
      # 4. CARA KERJA
      tags$section(
        id = "cara-kerja-section",
        class = "mt-5 pt-4 reveal-on-scroll",
        style = "scroll-margin-top: 90px;",
        div(
          class = "section-header",
          div(class = "section-eyebrow", "Cara Penggunaan"),
          h2(class = "section-title", "Analisis Materi dalam Tiga Langkah Sederhana")
        ),
        div(
          class = "row g-4",
          div(
            class = "col-md-4 reveal-on-scroll",
            div(
              class = "step-card",
              div(class = "step-badge-num", "01"),
              h5(class = "fw-bold text-dark mb-2", "Masukkan Sumber Bacaan"),
              p(class = "text-muted mb-0", style = "font-size: 0.9rem; line-height: 1.65;", "Tempel paragraf soal, unggah file modul PDF, atau pilih foto halaman buku Lembar Kerja Siswa (LKS) yang ingin diuji.")
            )
          ),
          div(
            class = "col-md-4 reveal-on-scroll reveal-delay-1",
            div(
              class = "step-card",
              div(class = "step-badge-num", "02"),
              h5(class = "fw-bold text-dark mb-2", "Pemindaian Sintaksis dan AI"),
              p(class = "text-muted mb-0", style = "font-size: 0.9rem; line-height: 1.65;", "Sistem memecah kalimat, menghitung imbuhan kompleks, konstruksi pasif, serta memetakan bobot kata kunci.")
            )
          ),
          div(
            class = "col-md-4 reveal-on-scroll reveal-delay-2",
            div(
              class = "step-card",
              div(class = "step-badge-num", "03"),
              h5(class = "fw-bold text-dark mb-2", "Lihat & Baca Nyaman"),
              p(class = "text-muted mb-0", style = "font-size: 0.9rem; line-height: 1.65;", "Klik kalimat berwarna merah untuk melihat penyebab kerumitannya atau aktifkan mode baca inklusif.")
            )
          )
        )
      ),
      
      # 5. BOTTOM CTA BANNER
      div(
        class = "cta-banner reveal-on-scroll",
        h2(class = "fw-bold mb-3", style = "letter-spacing: -0.02em;", "Siap Menguji Tingkat Keterbacaan Teks Anda?"),
        p(class = "mb-4 mx-auto", style = "max-width: 560px; opacity: 0.92; font-size: 1.02rem;", "Gunakan TextX-Ray sekarang untuk menyederhanakan materi ajar yang rumit atau membaca dokumen dengan lebih fokus."),
        tags$button(
          type = "button",
          class = "btn-cta-white go-studio",
          "Mulai Pindai Sekarang ", icon("arrow-right")
        )
      )
    )
  ),
  
  # =========================================================
  # VIEW 2: STUDIO WORKSPACE (KOSONG SAAT PERTAMA DIBUKA)
  # =========================================================
  div(
    id = "view-studio",
    class = "page-view",
    style = "display: none;",
    
    div(
      class = "web-container pt-4",
      
      # Bar Navigasi Kembali ke Beranda (Tanpa label Ruang Pemindai Aktif)
      div(
        class = "mb-3",
        tags$button(
          type = "button",
          class = "btn btn-light border btn-sm rounded-pill px-3 fw-semibold go-landing",
          icon("arrow-left"), " Kembali ke Beranda"
        )
      ),
      
      # STUDIO INPUT CARD
      div(
        id = "studio-section",
        class = "studio-card",
        
        # Topbar Memanjang Penuh untuk 3 Pilihan Input
        div(
          class = "studio-topbar",
          radioButtons(
            "input_mode",
            label = NULL,
            choices = c(
              "Teks Langsung" = "text",
              "Dokumen PDF" = "pdf",
              "Foto Buku (OCR)" = "image"
            ),
            selected = "text"
          )
        ),
        
        # Body Input: Awalnya Kosong & Rata Tengah
        div(
          class = "studio-body",
          conditionalPanel(
            condition = "input.input_mode == 'text'",
            textAreaInput(
              "raw_text_input",
              label = NULL,
              value = "",
              rows = 5,
              width = "100%",
              placeholder = "Ketik atau tempel paragraf bacaan, soal ujian, maupun materi pelajaran di sini..."
            )
          ),
          conditionalPanel(
            condition = "input.input_mode == 'pdf'",
            div(
              class = "upload-center-box",
              fileInput(
                "pdf_file",
                "Pilih dokumen PDF materi ajar (maksimal 10 halaman pertama):",
                accept = c(".pdf"),
                width = "100%",
                buttonLabel = "Pilih File PDF",
                placeholder = "Belum ada dokumen PDF dipilih..."
              )
            )
          ),
          conditionalPanel(
            condition = "input.input_mode == 'image'",
            div(
              class = "upload-center-box",
              fileInput(
                "image_file",
                "Unggah foto halaman buku cetak atau LKS (JPG / PNG):",
                accept = c("image/png", "image/jpeg", "image/jpg"),
                width = "100%",
                buttonLabel = "Pilih Foto Halaman",
                placeholder = "Belum ada foto dipilih..."
              )
            )
          )
        ),
        
        # Footer Studio: Hanya Tombol Pindai di Tengah
        div(
          class = "studio-footer",
          actionButton(
            "btn_analyze",
            "Pindai Beban Kognitif",
            icon = icon("wand-magic-sparkles"),
            class = "btn-scan-hero"
          )
        )
      ),
      
      # HASIL ANALISIS (TERSEMBUNYI SAMPAI PENGGUNA MEMINDAI TEKS)
      conditionalPanel(
        condition = "output.has_results",
        div(
          id = "results-section",
          class = "page-view",
          style = "scroll-margin-top: 85px;",
          
          # Baris 4 Kartu KPI Rata Tengah
          uiOutput("kpi_cards_ui"),
          
          # Bilah Alat Aksesibilitas Harmonis Selebar Penuh
          div(
            class = "reader-toolbar mt-4",
            div(
              class = "toolbar-slot",
              input_switch("dyslexia_toggle", "Mode Ramah Disleksia", value = FALSE)
            ),
            div(
              class = "toolbar-slot",
              input_switch("ruler_toggle", "Garis Fokus Baca", value = FALSE)
            ),
            div(
              class = "toolbar-slider-slot",
              tags$small(class = "fw-semibold text-muted text-nowrap", icon("text-height"), " Ukuran:"),
              sliderInput("font_size_slider", label = NULL, min = 14, max = 24, value = 16, step = 1, ticks = FALSE)
            ),
            div(
              class = "toolbar-audio-slot",
              actionButton(
                "btn_tts_play",
                "Dengarkan Semua",
                icon = icon("volume-high"),
                class = "btn-outline-primary btn-sm fw-semibold rounded-pill px-3"
              ),
              actionButton(
                "btn_tts_stop",
                "Stop",
                icon = icon("stop"),
                class = "btn-danger btn-sm fw-semibold rounded-pill px-3",
                style = "display: none;"
              )
            )
          ),
          
          # Grid Sejajar Tinggi Tetap: Pembaca Inklusif (Kiri) + Bedah Kalimat (Kanan)
          div(
            class = "reader-inspector-grid",
            
            div(
              class = "reader-column-wrap",
              div(
                class = "d-flex flex-wrap justify-content-between align-items-center mb-2 px-1 gap-2",
                div(
                  class = "d-flex flex-wrap gap-2",
                  span(class = "badge rounded-pill px-3 py-2 sent-rendah text-dark fw-semibold", "Beban Rendah"),
                  span(class = "badge rounded-pill px-3 py-2 sent-sedang text-dark fw-semibold", "Beban Sedang"),
                  span(class = "badge rounded-pill px-3 py-2 sent-tinggi text-dark fw-semibold", "Beban Tinggi")
                ),
                tags$small(class = "text-muted", icon("hand-pointer"), " Klik kalimat untuk melihat detail")
              ),
              uiOutput("highlighted_reader_ui")
            ),
            
            div(
              class = "inspector-column-wrap",
              div(
                class = "d-flex align-items-center mb-2 px-1",
                tags$small(class = "text-muted fw-semibold", icon("magnifying-glass-chart"), " Rincian Sintaksis Kalimat")
              ),
              uiOutput("sentence_inspector_ui")
            )
          ),
          
          # Deep-Dive Tabs (Gelombang Kesulitan, Peta Konsep, Tabel Diagnostik)
          div(
            id = "deepdive-section",
            class = "deepdive-card reveal-on-scroll",
            style = "scroll-margin-top: 85px;",
            navset_pill(
              id = "deepdive_tabs",
              
              nav_panel(
                title = "Gelombang Kesulitan Kalimat",
                icon = icon("chart-column"),
                div(
                  class = "pt-3",
                  p(class = "text-muted mb-3", style = "font-size: 0.9rem;", "Visualisasi fluktuasi skor beban kognitif dari awal hingga akhir bacaan. Klik batang mana pun untuk membedah kalimatnya."),
                  uiOutput("cognitive_flow_ui")
                )
              ),
              
              nav_panel(
                title = "Peta Konsep (TF-IDF)",
                icon = icon("diagram-project"),
                div(
                  class = "pt-3",
                  p(class = "text-muted mb-2", style = "font-size: 0.9rem;", "Simpul besar menunjukkan istilah kunci paling dominan; garis menghubungkan konsep yang muncul dalam konteks berdekatan."),
                  visNetworkOutput("concept_net", height = "460px")
                )
              ),
              
              nav_panel(
                title = "Tabel Diagnostik",
                icon = icon("table-list"),
                div(
                  class = "pt-3 diag-table-scroll",
                  tableOutput("table_diagnostics")
                )
              )
            )
          )
        )
      )
    )
  ),
  
  # =========================================================
  # FOOTER MINIMALIS
  # =========================================================
  tags$footer(
    class = "web-footer",
    div(
      class = "web-container d-flex flex-column flex-md-row justify-content-between align-items-center gap-2",
      tags$span(class = "fw-semibold text-dark", "TextX-Ray"),
      tags$span("Pemindai Beban Kognitif & Aksesibilitas Literasi Berbasis AI")
    )
  )
)