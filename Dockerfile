FROM rocker/shiny:4.4.2

# 1. Pasang pustaka sistem Linux untuk OCR Tesseract, PDF, & XML (DOCX)
RUN apt-get update && apt-get install -y --no-install-recommends \
    libpoppler-cpp-dev \
    tesseract-ocr \
    libtesseract-dev \
    libleptonica-dev \
    libxml2-dev \
    libcurl4-openssl-dev \
    libssl-dev \
    zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*

# 2. Pasang seluruh paket R yang digunakan TextX-Ray
RUN R -e "install.packages(c( \
    'bslib', 'dplyr', 'stringr', 'tibble', \
    'tidymodels', 'ranger', 'visNetwork', \
    'pdftools', 'tesseract', 'xml2' \
    ), repos='https://cloud.r-project.org/')"

# 3. Unduh model OCR Bahasa Indonesia langsung ke direktori user shiny
RUN su - shiny -c "R -e 'tesseract::tesseract_download(\"ind\")'"

# 4. Salin seluruh file aplikasi ke direktori Shiny Server
RUN rm -rf /srv/shiny-server/*
COPY . /srv/shiny-server/
RUN chown -R shiny:shiny /srv/shiny-server

# 5. Sesuaikan port Shiny Server ke port standar Hugging Face Spaces (7860)
RUN sed -i 's/3838/7860/g' /etc/shiny-server/shiny-server.conf

EXPOSE 7860

CMD ["/usr/bin/shiny-server"]