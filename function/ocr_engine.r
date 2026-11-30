library(dplyr)
library(pdftools)
library(magick)
library(tesseract)
library(stringr)

ensure_ind_ocr <-function() {
    if (!'ind' %in% tesseract_info()$available)
        tesseract_download('ind')

    tesseract('ind')
}

extract_text_from_image <-function(image_path) {
    engine_ind <-ensure_ind_ocr()
    
    img_clean <-image_read(image_path) %>%
        image_convert(colorspace = 'gray') %>%
        image_resize(geometry = '2000x') %>%
        image_contrast(sharpen = 1) %>%
        image_deskew()
    
    raw_text <-ocr(image = img_clean, engine = engine_ind)

    clean_extracted_text(raw_text)
}

extract_text_from_pdf <-function(pdf_path, max_pages = 10) {
    pages_text <-pdf_text(pdf_path)
    n_take <-min(length(pages_text), max_pages)
    raw_text <-paste(pages_text[seq_len(n_take)], collapse = '\n')
    
    clean_extracted_text(raw_text)
}

clean_extracted_text <-function(text) {
    text %>%
        str_replace_all(pattern =  '-\n', replacement = '') %>%          
        str_replace_all(pattern =  '[\\r\\n]+', replacement = ' ') %>%   
        str_replace_all(pattern =  '\\s{2,}', replacement = ' ') %>%
        str_trim()
}

split_into_sentences <-function(text) {
    clean_txt <-clean_extracted_text(text)

    if (nchar(clean_txt) == 0) 
        return(character(0))
    
    sentences <-unlist(str_split(string = clean_txt, pattern = '(?<=[.!?])\\s+'))
    sentences <-str_trim(sentences)
    sentences[nchar(sentences) >= 10]     
}