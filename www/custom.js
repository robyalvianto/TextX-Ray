$(document).ready(function() {
  // =========================================================
  // 1. INTERSECTION OBSERVER UNTUK ANIMASI SCROLL-REVEAL
  // =========================================================
  const revealObserver = new IntersectionObserver(function(entries) {
    entries.forEach(function(entry) {
      if (entry.isIntersecting) {
        entry.target.classList.add("is-visible");
        revealObserver.unobserve(entry.target);
      }
    });
  }, {
    threshold: 0.12,
    rootMargin: "0px 0px -30px 0px"
  });

  function initScrollReveals() {
    document.querySelectorAll(".reveal-on-scroll").forEach(function(el) {
      revealObserver.observe(el);
    });
  }

  initScrollReveals();

  // =========================================================
  // 2. PENGALIH HALAMAN (LANDING PAGE <-> RUANG ANALISIS)
  // =========================================================
  function switchView(targetView, scrollAnchor) {
    stopAllSpeech();

    if (targetView === "studio") {
      $("#view-landing").hide();
      $("#view-studio").fadeIn(260, function() {
        initScrollReveals();
      });
      $(".nav-menu-link").removeClass("active-nav");
      $('.nav-menu-link[data-target="studio"]').addClass("active-nav");

      setTimeout(function() {
        window.dispatchEvent(new Event("resize"));
      }, 150);

      if (scrollAnchor) {
        setTimeout(function() {
          const el = document.querySelector(scrollAnchor);
          if (el) el.scrollIntoView({ behavior: "smooth", block: "start" });
        }, 120);
      } else {
        window.scrollTo({ top: 0, behavior: "smooth" });
      }
    } else {
      $("#view-studio").hide();
      $("#view-landing").fadeIn(260, function() {
        initScrollReveals();
      });
      $(".nav-menu-link").removeClass("active-nav");
      $('.nav-menu-link[data-target="landing"]').addClass("active-nav");

      if (scrollAnchor) {
        setTimeout(function() {
          const el = document.querySelector(scrollAnchor);
          if (el) el.scrollIntoView({ behavior: "smooth", block: "start" });
        }, 120);
      } else {
        window.scrollTo({ top: 0, behavior: "smooth" });
      }
    }
  }

  $(document).on("click", ".go-studio", function(e) {
    e.preventDefault();
    const anchor = $(this).data("anchor") || null;
    switchView("studio", anchor);
  });

  $(document).on("click", ".go-landing", function(e) {
    e.preventDefault();
    const anchor = $(this).data("anchor") || null;
    switchView("landing", anchor);
  });

  // =========================================================
  // 3. AUTO-SCROLL HALUS KE BAGIAN HASIL SETELAH PINDAI
  // =========================================================
  Shiny.addCustomMessageHandler("scrollToResults", function(msg) {
    setTimeout(function() {
      initScrollReveals();
      const target = document.getElementById("results-section");
      if (target) {
        target.scrollIntoView({ behavior: "smooth", block: "start" });
      }
    }, 150);
  });

  // =========================================================
  // 4. AKSESIBILITAS: MODE DISLEKSIA, TIPOGRAFI & READING RULER
  // =========================================================
  Shiny.addCustomMessageHandler("toggleDyslexiaMode", function(active) {
    const container = document.getElementById("reader-container");
    if (!container) return;
    container.classList.toggle("dyslexia-mode", !!active);
  });

  Shiny.addCustomMessageHandler("updateTypography", function(params) {
    const root = document.documentElement;
    if (params.fontSize) {
      root.style.setProperty("--reader-font-size", params.fontSize + "px");
    }
    if (params.lineHeight) {
      root.style.setProperty("--reader-line-height", params.lineHeight);
    }
  });

  Shiny.addCustomMessageHandler("toggleReadingRuler", function(active) {
    const container = document.getElementById("reader-container");
    if (!container) return;
    container.classList.toggle("ruler-active", !!active);
  });

  $(document).on("mousemove", "#reader-container.ruler-active", function(e) {
    const rect = this.getBoundingClientRect();
    const ruler = document.getElementById("reading-ruler");
    if (ruler) {
      const yPos = Math.max(0, Math.min(e.clientY - rect.top - 23, rect.height - 46));
      ruler.style.top = yPos + "px";
    }
  });

  // =========================================================
  // 5. KLIK KALIMAT ATAU BATANG GRAFIK UNTUK BEDAH KALIMAT
  // =========================================================
  $(document).on("click", ".sent-block, .flow-bar-item", function() {
    const idx = $(this).data("idx");
    if (idx) {
      $(".sent-block").removeClass("sent-selected");
      $('.sent-block[data-idx="' + idx + '"]').addClass("sent-selected");
      Shiny.setInputValue("selected_sent_idx", idx, { priority: "event" });
    }
  });

  // =========================================================
  // 6. TEXT-TO-SPEECH BERURUTAN + AUTO-SCROLL + TOMBOL STOP DINAMIS
  // =========================================================
  let isSpeakingQueue = false;

  function setSpeechUiActive(active) {
    const stopBtn = document.getElementById("btn_tts_stop");
    if (stopBtn) {
      stopBtn.style.display = active ? "inline-flex" : "none";
    }
    if (!active) {
      $(".sent-block").removeClass("sent-speaking");
    }
  }

  function scrollReaderToSentence(idx) {
    const container = document.getElementById("reader-container");
    const spanEl = document.querySelector('.sent-block[data-idx="' + idx + '"]');
    if (!container || !spanEl) return;

    const targetTop = spanEl.offsetTop - (container.clientHeight / 2) + (spanEl.offsetHeight / 2);
    container.scrollTo({
      top: Math.max(0, targetTop),
      behavior: "smooth"
    });
  }

  function stopAllSpeech() {
    isSpeakingQueue = false;
    if ("speechSynthesis" in window) {
      window.speechSynthesis.cancel();
    }
    setSpeechUiActive(false);
  }

  // Baca seluruh kalimat secara berurutan sambil menggulir otomatis
  Shiny.addCustomMessageHandler("speakSentences", function(sentences) {
    if (!("speechSynthesis" in window)) {
      alert("Browser Anda tidak mendukung fitur pembaca suara otomatis.");
      return;
    }

    stopAllSpeech();
    const list = Array.isArray(sentences) ? sentences : [sentences];
    if (list.length === 0) return;

    isSpeakingQueue = true;
    setSpeechUiActive(true);
    let currentIdx = 0;

    function speakNext() {
      if (!isSpeakingQueue || currentIdx >= list.length) {
        isSpeakingQueue = false;
        setSpeechUiActive(false);
        return;
      }

      const oneBasedIdx = currentIdx + 1;
      const utterance = new SpeechSynthesisUtterance(list[currentIdx]);
      utterance.lang = "id-ID";
      utterance.rate = 0.95;

      utterance.onstart = function() {
        $(".sent-block").removeClass("sent-speaking sent-selected");
        $('.sent-block[data-idx="' + oneBasedIdx + '"]').addClass("sent-speaking sent-selected");
        Shiny.setInputValue("selected_sent_idx", oneBasedIdx, { priority: "event" });
        scrollReaderToSentence(oneBasedIdx);
      };

      utterance.onend = function() {
        currentIdx++;
        speakNext();
      };

      utterance.onerror = function() {
        isSpeakingQueue = false;
        setSpeechUiActive(false);
      };

      window.speechSynthesis.speak(utterance);
    }

    speakNext();
  });

  // Baca 1 kalimat terpilih
  Shiny.addCustomMessageHandler("speakSingleSentence", function(payload) {
    if (!("speechSynthesis" in window)) {
      alert("Browser Anda tidak mendukung fitur pembaca suara otomatis.");
      return;
    }

    stopAllSpeech();
    isSpeakingQueue = true;
    setSpeechUiActive(true);

    const utterance = new SpeechSynthesisUtterance(payload.text);
    utterance.lang = "id-ID";
    utterance.rate = 0.95;

    utterance.onstart = function() {
      $(".sent-block").removeClass("sent-speaking");
      $('.sent-block[data-idx="' + payload.idx + '"]').addClass("sent-speaking");
      scrollReaderToSentence(payload.idx);
    };

    utterance.onend = function() {
      isSpeakingQueue = false;
      setSpeechUiActive(false);
    };

    utterance.onerror = function() {
      isSpeakingQueue = false;
      setSpeechUiActive(false);
    };

    window.speechSynthesis.speak(utterance);
  });

  Shiny.addCustomMessageHandler("stopSpeech", function(msg) {
    stopAllSpeech();
  });
});