extract_clean_paragraphs <-function(page_df) {
    if (nrow(page_df) == 0) 
        return(character(0))

    max_y <-max(page_df$y, na.rm = TRUE)
  
    body_df <-page_df %>%
        filter(y > (max_y * 0.07), y < (max_y * 0.93)) %>%
        mutate(y_bin = round(y / 3) * 3) %>%
        arrange(y_bin, x)
    
    if (nrow(body_df) == 0) 
        return(character(0))
    
    lines_df <-body_df %>%
        group_by(y_bin) %>%
        mutate(
            x_end = x + width,
            gap = x - lag(x_end, default = first(x)),
            seg_id = cumsum(gap > 25) + 1
        ) %>%
        group_by(y_bin, seg_id) %>%
        summarise(
            x_start = min(x),
            y_pos = mean(y),
            n_words = n(),
            line_text = paste(text, collapse = ' '),
            .groups = 'drop'
        ) %>%
        filter(n_words >= 6)
    
    if (nrow(lines_df) == 0) 
        return(character(0))
    
    paras_df <-lines_df %>%
        mutate(col_band = round(x_start / 45)) %>%
        arrange(col_band, y_pos) %>%
        mutate(
            dx = abs(x_start - lag(x_start, default = first(x_start))),
            dy = y_pos - lag(y_pos, default = first(y_pos)),
            new_para = (dx > 35) | (dy < 0) | (dy > 32),
            para_id = cumsum(new_para)
        ) %>%
        group_by(para_id) %>%
        summarise(
            paragraph = paste(line_text, collapse = ' '),
            .groups = 'drop'
        )

    paras_df$paragraph
}

is_valid_indonesian_sentence <-function(s) {
    words <-str_extract_all(s, '\\b[A-Za-z]+\\b')[[1]]
    n_w <-length(words)

    if (n_w < 5 || n_w > 45) 
        return(F)
    
    word_lens <-nchar(words)
    
    if (any(word_lens > 22)) 
        return(F)
    
    if (mean(word_lens <= 2) > 0.20) 
        return(F)
    
    long_words <-words[word_lens >= 4]
    
    if (length(long_words) > 0 && any(!str_detect(long_words, '[aiueoAIUEO]'))) 
        return(F)
    
    has_grammar_word <-str_detect(
        str_to_lower(s),
        '\\b(adalah|yang|dan|di|ke|dari|untuk|dengan|pada|dalam|dapat|akan|ini|itu|sebagai|oleh|karena|atau|merupakan|memiliki|menjadi)\\b'
    )

    if (!has_grammar_word) 
        return(F)
    
    if (str_count(s, '[0-9•●▪■►◆○□/\\\\|=_+*<>]') > 2) 
        return(F)

    if (str_detect(s, '^(Gambar|Tabel|Sumber|Bab|Unit|Kegiatan|Pertanyaan|Jawablah|Perhatikan|Ayo)\\b')) 
        return(F)
    
    TRUE
}

parse_single_pdf <-function(file_path, label_kelas) {
    message('Memproses: ', basename(file_path))
    
    raw_pages <-tryCatch(
        expr = pdf_text(file_path),
        error = function(e) {
            warning(
                'Gagal membaca file: ', basename(file_path), 
                ' | Alasan: ', conditionMessage(e)
            )
            return(character(0))
        }
    )
  
    total_pages <-length(raw_pages)

    if (total_pages < 10) 
        return(tibble())
  
    start_page <-max(6, floor(total_pages * 0.12))
    end_page <-max(start_page, floor(total_pages * 0.90))
  
    paragraphs <-map(pages_data[start_page:end_page], extract_clean_paragraphs) %>%
        unlist() %>%
        str_replace_all('-\\s+', '') %>% 
        str_squish()
  
    sentences <-map(paragraphs, split_sentences) %>% 
        unlist()
  
    candidates <- sentences[str_detect(sentences, '^[A-Z][a-z]') & str_detect(sentences, '[.!?]$')]
    valid_sentences <-candidates[map_lgl(candidates, is_valid_indonesian_sentence)]
  
    if (length(valid_sentences) == 0) 
        return(tibble())
  
    tibble(
        sumber_file = basename(file_path),
        sentence = valid_sentences,
        beban_kognitif = label_kelas
    )
}

parse_single_pdf <-function(file_path, label_kelas) {
    message('Memproses: ', basename(file_path))
    
    pages_data <-tryCatch(
        expr = pdf_data(file_path),
        error = function(e) {
            warning('Gagal membaca file: ', basename(file_path))
            return(list())
        }
    )
    
    total_pages <-length(pages_data)

    if (total_pages < 10) 
        return(tibble())
    
    start_page <-max(6, floor(total_pages * 0.12))
    end_page <-max(start_page, floor(total_pages * 0.90))
    
    paragraphs <-map(pages_data[start_page:end_page], extract_clean_paragraphs) %>%
        unlist() %>%
        str_replace_all('-\\s+', '') %>% 
        str_squish()
    
    sentences <-map(paragraphs, split_sentences) %>% unlist()
    
    candidates <-sentences[str_detect(sentences, '^[A-Z][a-z]') & str_detect(sentences, '[.!?]$')]
    valid_sentences <-candidates[map_lgl(candidates, is_valid_indonesian_sentence)]
    
    if (length(valid_sentences) == 0) 
        return(tibble())
    
    tibble(
        sumber_file = basename(file_path),
        sentence = valid_sentences,
        beban_kognitif = label_kelas
    )
}