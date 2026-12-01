server <- function(input, output, session) {
  
  # State awal kosong (hasil baru muncul setelah pengguna memindai teks/PDF/foto)
  active_text <- reactiveVal("")
  selected_idx <- reactiveVal(1)
  
  # Flag reaktif untuk menampilkan/menyembunyikan bagian hasil analisis
  output$has_results <- reactive({
    nchar(str_trim(active_text())) > 0
  })
  outputOptions(output, "has_results", suspendWhenHidden = FALSE)
  
  # Simpan indeks kalimat yang diklik pengguna
  observeEvent(input$selected_sent_idx, {
    selected_idx(as.integer(input$selected_sent_idx))
  })
  
  # Proses Ekstraksi Input & Auto-Scroll ke Hasil
  observeEvent(input$btn_analyze, {
    if (input$input_mode == "text") {
      txt <- str_trim(input$raw_text_input)
      if (nchar(txt) < 10) {
        showNotification("Masukkan minimal satu kalimat lengkap terlebih dahulu.", type = "warning")
        return()
      }
      active_text(txt)
      selected_idx(1)
      session$sendCustomMessage("scrollToResults", TRUE)
      
    } else if (input$input_mode == "pdf") {
      req(input$pdf_file)
      withProgress(message = "Membaca dokumen PDF...", value = 0.5, {
        txt <- tryCatch(
          extract_text_from_pdf(input$pdf_file$datapath, max_pages = 10),
          error = function(e) {
            showNotification(paste("Gagal membaca PDF:", e$message), type = "error")
            return("")
          }
        )
        if (nchar(txt) >= 10) {
          active_text(txt)
          selected_idx(1)
          session$sendCustomMessage("scrollToResults", TRUE)
          showNotification("Dokumen PDF berhasil dipindai!", type = "message")
        }
      })
      
    } else if (input$input_mode == "image") {
      req(input$image_file)
      withProgress(message = "Mengekstrak teks foto dengan OCR...", value = 0.5, {
        txt <- tryCatch(
          extract_text_from_image(input$image_file$datapath),
          error = function(e) {
            showNotification(paste("Gagal memproses OCR:", e$message), type = "error")
            return("")
          }
        )
        if (nchar(txt) >= 10) {
          active_text(txt)
          selected_idx(1)
          session$sendCustomMessage("scrollToResults", TRUE)
          showNotification("Teks foto berhasil diekstrak!", type = "message")
        } else {
          showNotification("Teks kurang jelas terbaca. Pastikan foto tegak dan terang.", type = "warning")
        }
      })
    }
  })
  
  # Pipeline Inferensi Model & Fitur Linguistik
  analysis_df <- reactive({
    txt <- active_text()
    req(nchar(str_trim(txt)) > 0)
    sentences <- split_into_sentences(txt)
    req(length(sentences) > 0)
    
    feats <- extract_linguistic_features(sentences)
    pred_class <- predict(model, new_data = feats)
    pred_probs <- predict(model, new_data = feats, type = "prob")
    
    feats %>%
      bind_cols(pred_class, pred_probs) %>%
      mutate(
        sent_no = row_number(),
        cognitive_score = round((0.5 * .pred_sedang + 1.0 * .pred_tinggi) * 100, 1)
      )
  })
  
  # Render 4 Kartu KPI (Teks Rata Tengah)
  output$kpi_cards_ui <- renderUI({
    df <- analysis_df()
    avg_score <- round(mean(df$cognitive_score, na.rm = TRUE), 1)
    
    if (avg_score < 40) {
      kat_label <- "Rendah"
      kat_sub <- "Mudah dipahami pembaca umum"
      kat_color <- "#10B981"
    } else if (avg_score < 65) {
      kat_label <- "Sedang"
      kat_sub <- "Membutuhkan fokus menengah"
      kat_color <- "#F59E0B"
    } else {
      kat_label <- "Tinggi"
      kat_sub <- "Padat istilah & struktur kompleks"
      kat_color <- "#F43F5E"
    }
    
    layout_columns(
      col_widths = c(3, 3, 3, 3),
      
      div(
        class = "bento-kpi",
        div(class = "bento-label", "Indeks Beban Kognitif"),
        div(class = "bento-number", paste0(avg_score, " / 100")),
        div(
          class = "metric-bar-bg mt-3",
          div(class = "metric-bar-fill", style = paste0("width:", min(100, avg_score), "%; background:", kat_color, ";"))
        )
      ),
      
      div(
        class = "bento-kpi",
        div(class = "bento-label", "Kategori Bacaan"),
        div(class = "bento-number", style = paste0("color:", kat_color, ";"), kat_label),
        tags$small(class = "text-muted d-block mt-2", kat_sub)
      ),
      
      div(
        class = "bento-kpi",
        div(class = "bento-label", "Volume Teks"),
        div(class = "bento-number", paste0(nrow(df), " Kalimat")),
        tags$small(class = "text-muted d-block mt-2", paste0("Total ", sum(df$n_words), " kata terdeteksi"))
      ),
      
      div(
        class = "bento-kpi",
        div(class = "bento-label", "Kepadatan Kalimat"),
        div(class = "bento-number", paste0(round(mean(df$n_words), 1), " Kata")),
        tags$small(class = "text-muted d-block mt-2", "Rata-rata panjang per kalimat")
      )
    )
  })
  
  # Render Pembaca Inklusif (Tinggi Tetap + Scrollbar Halus)
  output$highlighted_reader_ui <- renderUI({
    df <- analysis_df()
    cur_idx <- min(max(1, selected_idx()), nrow(df))
    
    sentence_spans <- lapply(seq_len(nrow(df)), function(i) {
      kelas <- as.character(df$.pred_class[i])
      css_class <- switch(
        kelas,
        "Rendah" = "sent-block sent-rendah",
        "Sedang" = "sent-block sent-sedang",
        "Tinggi" = "sent-block sent-tinggi",
        "sent-block"
      )
      if (i == cur_idx) {
        css_class <- paste(css_class, "sent-selected")
      }
      
      tags$span(
        class = css_class,
        `data-idx` = i,
        df$sentence[i]
      )
    })
    
    div(
      id = "reader-container",
      class = paste(
        if (isTRUE(input$dyslexia_toggle)) "dyslexia-mode" else "",
        if (isTRUE(input$ruler_toggle)) "ruler-active" else ""
      ),
      div(id = "reading-ruler"),
      sentence_spans
    )
  })
  
  # Render Panel Bedah Kalimat (Tinggi Sejajar & Responsif)
  output$sentence_inspector_ui <- renderUI({
    df <- analysis_df()
    cur_idx <- min(max(1, selected_idx()), nrow(df))
    row <- df[cur_idx, ]
    kelas <- as.character(row$.pred_class)
    
    badge_style <- switch(
      kelas,
      "Rendah" = "background: #D1FAE5; color: #065F46;",
      "Sedang" = "background: #FEF3C7; color: #92400E;",
      "Tinggi" = "background: #FFE4E6; color: #9F1239;",
      "background: #E2E8F0; color: #1E293B;"
    )
    
    pct_words <- min(100, round((row$n_words / 30) * 100))
    pct_affix <- min(100, round(row$complex_affix_ratio * 100))
    pct_passive <- min(100, round(row$passive_ratio * 100))
    pct_conj <- min(100, round((row$sub_conj_count / 4) * 100))
    
    div(
      class = "xray-inspector-card",
      div(
        div(
          class = "inspector-header-row",
          tags$span(class = "fw-bold text-dark", paste0("Bedah Kalimat ke-
          ", cur_idx)),
          tags$span(class = "inspector-cat-badge", style = badge_style, paste(kelas, ' - ', row$cognitive_score))
        ),
        
        p(
          class = "text-muted fst-italic mb-3",
          style = "font-size: 0.83rem; background: #F8FAFC; padding: 10px 12px; border-radius: 12px; border: 1px solid #E2E8F0;",
          paste0("\"", str_trunc(row$sentence, 105), "\"")
        ),
        
        div(
          class = "mb-2",
          div(class = "d-flex justify-content-between", style = "font-size: 0.81rem;",
              tags$span("Panjang Kalimat"), tags$strong(paste0(row$n_words, " kata"))),
          div(class = "metric-bar-bg", div(class = "metric-bar-fill", style = paste0("width:", pct_words, "%; background: #4F46E5;")))
        ),
        
        div(
          class = "mb-2",
          div(class = "d-flex justify-content-between", style = "font-size: 0.81rem;",
              tags$span("Imbuhan Kompleks"), tags$strong(paste0(pct_affix, "%"))),
          div(class = "metric-bar-bg", div(class = "metric-bar-fill", style = paste0("width:", pct_affix, "%; background: #0EA5E9;")))
        ),
        
        div(
          class = "mb-2",
          div(class = "d-flex justify-content-between", style = "font-size: 0.81rem;",
              tags$span("Konstruksi Pasif"), tags$strong(paste0(pct_passive, "%"))),
          div(class = "metric-bar-bg", div(class = "metric-bar-fill", style = paste0("width:", pct_passive, "%; background: #F59E0B;")))
        ),
        
        div(
          class = "mb-3",
          div(class = "d-flex justify-content-between", style = "font-size: 0.81rem;",
              tags$span("Konjungsi Bertingkat"), tags$strong(paste0(row$sub_conj_count, " klausa"))),
          div(class = "metric-bar-bg", div(class = "metric-bar-fill", style = paste0("width:", pct_conj, "%; background: #F43F5E;")))
        )
      ),
      
      actionButton(
        "btn_speak_single",
        "Bacakan Kalimat Ini",
        icon = icon("volume-low"),
        class = "btn-outline-primary btn-sm w-100 fw-semibold rounded-pill py-2"
      )
    )
  })
  
  # Putar suara khusus kalimat terpilih + aktifkan tombol Stop
  observeEvent(input$btn_speak_single, {
    df <- analysis_df()
    cur_idx <- min(max(1, selected_idx()), nrow(df))
    session$sendCustomMessage("speakSingleSentence", list(
      idx = cur_idx,
      text = df$sentence[cur_idx]
    ))
  })
  
  # Render Gelombang Kesulitan Kalimat (Penuh Kiri ke Kanan)
  output$cognitive_flow_ui <- renderUI({
    df <- analysis_df()
    
    bars <- lapply(seq_len(nrow(df)), function(i) {
      score <- df$cognitive_score[i]
      kelas <- as.character(df$.pred_class[i])
      bar_color <- switch(
        kelas,
        "Rendah" = "#10B981",
        "Sedang" = "#F59E0B",
        "Tinggi" = "#F43F5E",
        "#51bcff"
      )
      bar_height <- max(16, round((score / 100) * 110))
      
      div(
        class = "flow-bar-item",
        `data-idx` = i,
        title = paste0("Kalimat ke-", i, " (", kelas, " - ", score, "/100)"),
        tags$small(style = "font-size: 0.74rem; font-weight: 700; color: #475569; margin-bottom: 5px;", round(score)),
        div(
          class = "flow-bar-col",
          style = paste0("height:", bar_height, "px; background:", bar_color, ";")
        ),
        tags$small(style = "font-size: 0.74rem; color: #64748B; margin-top: 6px;", paste0("ke-", i))
      )
    })
    
    div(class = "flow-chart-wrap", bars)
  })
  
  # Render Peta Konsep TF-IDF
  output$concept_net <- renderVisNetwork({
    df <- analysis_df()
    graf <- build_concept_network(df$sentence, top_n = 15)
    validate(need(!is.null(graf$widget), "Teks terlalu pendek untuk membentuk jaringan konsep."))
    graf$widget
  })
  
  # Render Tabel Diagnostik (Tajuk Sejajar 1 Baris)
  output$table_diagnostics <- renderTable({
    analysis_df() %>%
      transmute(
        `No` = sent_no,
        `Kalimat Bacaan` = sentence,
        `Kategori` = as.character(.pred_class),
        `Skor` = cognitive_score,
        `Kata` = n_words,
        `Imbuhan (%)` = round(complex_affix_ratio * 100, 1),
        `Pasif (%)` = round(passive_ratio * 100, 1),
        `Konjungsi` = sub_conj_count
      )
  }, striped = FALSE, hover = TRUE, bordered = FALSE, width = "100%")
  
  # Kontrol Aksesibilitas & Pemutar Suara Berurutan
  observeEvent(input$dyslexia_toggle, {
    session$sendCustomMessage("toggleDyslexiaMode", input$dyslexia_toggle)
  })
  
  observeEvent(input$ruler_toggle, {
    session$sendCustomMessage("toggleReadingRuler", input$ruler_toggle)
  })
  
  observeEvent(input$font_size_slider, {
    session$sendCustomMessage("updateTypography", list(
      fontSize = input$font_size_slider,
      lineHeight = round(1.55 + (input$font_size_slider - 14) * 0.04, 2)
    ))
  })
  
  observeEvent(input$btn_tts_play, {
    df <- analysis_df()
    session$sendCustomMessage("speakSentences", as.list(df$sentence))
  })
  
  observeEvent(input$btn_tts_stop, {
    session$sendCustomMessage("stopSpeech", TRUE)
  })
}