library(shiny)
library(bslib)
library(DT)
library(htmltools)
library(tidyverse)
library(tidymodels)
library(tidytext)
library(ranger)
library(tokenizers)
library(pdftools)
library(visNetwork)
library(plotly)
library(tesseract)
library(magick)

source(here::here('function', 'nlp_features.r'))
source(here::here('function', 'ocr_engine.r'))
source(here::here('function', 'concept_graph.r'))

model <-readRDS(here::here('models/model.rds'))

safe_extract_features <-function(sentences) {
    extract_linguistic_features(sentences)
}

# Preset 1: Teks Sains Kompleks (Beban Kognitif Tinggi)
#sample_text_complex <-paste(
#  "Fotosintesis merupakan proses biokimia fundamental yang dilakukan oleh tumbuhan hijau, alga, dan beberapa jenis bakteri untuk mengonversi energi cahaya matahari menjadi energi kimia yang tersimpan dalam molekul glukosa.",
#  "Di dalam organel kloroplas, pigmen klorofil menyerap foton cahaya terutama pada spektrum panjang gelombang merah dan biru, sedangkan cahaya hijau dipantulkan kembali sehingga daun tampak berwarna hijau.",
#  "Reaksi terang menghasilkan molekul pembawa energi ATP dan NADPH melalui fotolisis air yang melepaskan oksigen ke atmosfer.",
#  "Selanjutnya, pada siklus Calvin yang berlangsung di stroma, karbon dioksida difiksasi oleh enzim RuBisCO menjadi senyawa organik berkarbon tiga sebelum akhirnya disintesis menjadi karbohidrat."
#)
#
## Preset 2: Teks Narasi Sederhana (Beban Kognitif Rendah)
#sample_text_simple <-paste(
#  "Pagi ini udara di desa terasa sangat sejuk dan segar.",
#  "Rani berangkat ke sekolah bersama adiknya melewati jalan setapak di tepi sawah.",
#  "Mereka melihat petani mulai menanam padi sambil menyapa warga yang lewat.",
#  "Sesampainya di kelas, ibu guru mengajak siswa membaca buku cerita bersama."
#)

# Teks contoh khusus pratinjau di Landing Page
landing_preview_sentences <-list(
  tinggi = "Fotosintesis merupakan proses biokimia fundamental yang dilakukan oleh tumbuhan hijau untuk mengonversi energi cahaya menjadi energi kimia.",
  sedang = "Pigmen klorofil menyerap foton cahaya pada spektrum merah dan biru.",
  rendah = "Proses ini menghasilkan oksigen bagi makhluk hidup."
)





























