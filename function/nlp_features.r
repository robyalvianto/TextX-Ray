split_sentences <-function(text) {
    clean_text <-str_squish(text)
    if (is.na(clean_text) || clean_text == '') return(character(0))
    
    sentences <-tokenize_sentences(clean_text)[[1]]
    sentences[str_count(sentences, '\\w+') >= 2]
}
extract_linguistic_features <-function(sentences) {
    if (length(sentences) == 0) return(tibble())
        sub_conj_pattern <-'\\b(yang|bahwa|meskipun|walaupun|sehingga|apabila|sedangkan|sementara|melainkan|namun|karena)\\b'
        complex_affix_pattern <-'^(me|di|pe|ke|ber|ter)[a-z]+(kan|an|i)$'
        passive_pattern <-'^(di|ter)[a-z]{3,}$'

    lapply(X = seq_along(sentences), FUN = function(i) {
        s <-sentences[i]
        words <-str_extract_all(str_to_lower(s), '\\b[a-z]+\\b')[[1]]
        n_words <-length(words)

        if (n_words == 0) {
            return(tibble(
                sentence_id = i,
                sentence = s,
                n_words = 0,
                avg_word_len = 0,
                long_word_ratio = 0,
                complex_affix_ratio = 0,
                passive_ratio = 0,
                sub_conj_count = 0,
                clause_punct_count = 0
            ))
        }

        word_lengths <-nchar(words)

        tibble(
            sentence_id = i,
            sentence = s,
            n_words = n_words,
            avg_word_len = mean(word_lengths),
            long_word_ratio = mean(word_lengths >= 8),
            complex_affix_ratio = mean(str_detect(words, complex_affix_pattern)),
            passive_ratio = mean(str_detect(words, passive_pattern)),
            sub_conj_count = str_count(str_to_lower(s), sub_conj_pattern),
            clause_punct_count = str_count(s, '[,;:()]')
        )
    }) %>% 
        bind_rows()
}