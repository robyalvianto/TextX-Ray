library(dplyr)
library(tidyr)
library(stringr)
library(tidytext)
library(visNetwork)

# Daftar stopword dasar Bahasa Indonesia agar bebas ketergantungan file eksternal
id_stopwords <-c(
    'yang', 'dan', 'di', 'ke', 'dari', 'pada', 'dalam', 'untuk', 'dengan',
    'adalah', 'ini', 'itu', 'atau', 'juga', 'akan', 'oleh', 'sebagai',
    'dapat', 'bisa', 'lebih', 'sangat', 'karena', 'sehingga', 'namun',
    'tetapi', 'jika', 'bila', 'agar', 'supaya', 'bagi', 'tentang', 'antara',
    'seperti', 'yaitu', 'yakni', 'hal', 'tersebut', 'satu', 'dua', 'ada',
    'tidak', 'bukan', 'telah', 'sudah', 'sedang', 'masih', 'harus', 'perlu',
    'secara', 'melalui', 'terhadap', 'atas', 'bawah', 'saat', 'ketika'
)

build_concept_network <-function(sentences, top_n = 15) {
    sentences <-sentences[nchar(str_trim(sentences)) > 0]

    if (length(sentences) == 0) 
        return(list(nodes = tibble(), edges = tibble(), widget = NULL))

    if (length(sentences) == 1) {
        clauses <- unlist(str_split(string = sentences, pattern = "[,;:]\\s+"))
        clauses <- str_trim(clauses[nchar(clauses) >= 5])

        if (length(clauses) >= 2) 
            sentences <- clauses
    }

    df_sent <-tibble(
        sent_id = seq_along(sentences),
        text = str_to_lower(sentences)
    )
    
    # 1. Tokenisasi & hitung TF-IDF per kalimat
    tokens <-df_sent %>%
        unnest_tokens(word, text) %>%
        filter(str_detect(word, '^[a-z]{4,}$'), !word %in% id_stopwords)
    
    if (nrow(tokens) == 0) 
        return(list(nodes = tibble(), edges = tibble(), widget = NULL))

    n_docs <- n_distinct(tokens$sent_id)
    
    tfidf_scores <-tokens %>%
        count(sent_id, word, name = "n") %>%
        group_by(sent_id) %>%
        mutate(tf = n / sum(n)) %>%
        group_by(word) %>%
        summarise(
            doc_freq = n_distinct(sent_id),
            freq = sum(n),
            mean_tf = mean(tf),
            .groups = "drop"
        ) %>%
        mutate(
            idf = log((n_docs + 1) / (doc_freq + 1)) + 1,
            score = mean_tf * idf
        ) %>%
        arrange(desc(score), desc(freq)) %>%
        slice_head(n = top_n)
    
    top_words <-tfidf_scores$word
    
    # 2. Bangun simpul (Nodes)
    nodes <-tfidf_scores %>%
      mutate(
            id = word,
            label = str_to_title(word),
            value = if (n() == 1) 25 else scales::rescale(score, to = c(15, 42)),
            title = paste0('<b>', str_to_title(word), '</b><br>Frekuensi: ', freq, '<br>Skor TF-IDF: ', round(score, digits = 3)),
            color.background = if_else(condition = score >= quantile(score, 0.7), true = '#0D6EFD', false = '#6EA8FE'),
            color.border = '#084298'
      ) %>%
      select(id, label, value, title, color.background, color.border)
    
    # 3. Bangun hubungan kemunculan bersama dalam 1 kalimat (Edges)
    filtered_tokens <-tokens %>%
        filter(word %in% top_words) %>%
        distinct(sent_id, word)
    
    edges <-filtered_tokens %>%
        inner_join(filtered_tokens, by = 'sent_id', relationship = 'many-to-many') %>%
        filter(word.x < word.y) %>%
        count(from = word.x, to = word.y, name = 'weight') %>%
        mutate(
            width = pmin(6, weight * 1.5),
            color = '#ADB5BD',
            title = paste0('Muncul bersama di ', weight, ' segmen')
        )
    
    # 4. Render grafik interaktif visNetwork
    net_widget <-visNetwork(nodes, edges, width = '100%', height = '420px') %>%
        visEdges(smooth = list(enabled = T, type = 'continuous')) %>%
        visOptions(highlightNearest = list(enabled = T, degree = 1, hover = T)) %>%
        visPhysics(stabilization = T, barnesHut = list(gravitationalConstant = -2500)) %>%
        visLayout(randomSeed = 2026)
    
    list(nodes = nodes, edges = edges, widget = net_widget)
}

