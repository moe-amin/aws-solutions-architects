/*
 * Progressive enhancement only: the page is complete without JavaScript.
 * 1. Mobile navigation  2. Header state  3. Active section in nav
 * 4. Reveal on scroll   5. Count-up figures  6. Card light
 * 7. Copy email         8. Reduced motion for the topology  9. Footer year
 */
(function () {
  "use strict";

  var reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  var hasObserver = "IntersectionObserver" in window;

  /* 1. Mobile navigation */
  var toggle = document.querySelector(".nav-toggle");
  var nav = document.getElementById("nav");

  if (toggle && nav) {
    var setOpen = function (open) {
      toggle.setAttribute("aria-expanded", String(open));
      toggle.setAttribute("aria-label", open ? "Close menu" : "Open menu");
      nav.classList.toggle("is-open", open);
      document.body.classList.toggle("nav-open", open);
    };

    toggle.addEventListener("click", function () {
      setOpen(toggle.getAttribute("aria-expanded") !== "true");
    });

    nav.addEventListener("click", function (event) {
      var link = event.target.closest("a");
      if (!link) return;
      var wasOpen = toggle.getAttribute("aria-expanded") === "true";
      setOpen(false);

      // Scroll after the menu's scroll lock is released
      var hash = link.getAttribute("href");
      var target = hash && hash.charAt(0) === "#" ? document.querySelector(hash) : null;
      if (wasOpen && target) {
        event.preventDefault();
        target.scrollIntoView();
        if (history.pushState) history.pushState(null, "", hash);
      }
    });

    document.addEventListener("keydown", function (event) {
      if (event.key === "Escape" && toggle.getAttribute("aria-expanded") === "true") {
        setOpen(false);
        toggle.focus();
      }
    });

    var wide = window.matchMedia("(min-width: 56em)");
    if (wide.addEventListener) {
      wide.addEventListener("change", function (mq) {
        if (mq.matches) setOpen(false);
      });
    }
  }

  /* 2. Header background once scrolled */
  var header = document.querySelector(".header");
  if (header) {
    var queued = false;
    var onScroll = function () {
      header.classList.toggle("is-scrolled", window.scrollY > 10);
      queued = false;
    };
    window.addEventListener(
      "scroll",
      function () {
        if (!queued) {
          queued = true;
          window.requestAnimationFrame(onScroll);
        }
      },
      { passive: true }
    );
    onScroll();
  }

  /* 3. Highlight the nav link of the section in view */
  var navLinks = Array.prototype.slice.call(document.querySelectorAll(".nav__link[href^='#']"));
  var sections = navLinks
    .map(function (link) {
      return document.querySelector(link.getAttribute("href"));
    })
    .filter(Boolean);

  if (hasObserver && sections.length) {
    var spy = new IntersectionObserver(
      function (entries) {
        entries.forEach(function (entry) {
          if (!entry.isIntersecting) return;
          navLinks.forEach(function (link) {
            var active = link.getAttribute("href") === "#" + entry.target.id;
            link.classList.toggle("is-active", active);
            if (active) link.setAttribute("aria-current", "true");
            else link.removeAttribute("aria-current");
          });
        });
      },
      { rootMargin: "-45% 0px -50% 0px" }
    );
    sections.forEach(function (section) {
      spy.observe(section);
    });
  }

  /* 4. Reveal content that starts below the fold */
  if (!reduceMotion && hasObserver) {
    var revealer = new IntersectionObserver(
      function (entries) {
        entries.forEach(function (entry) {
          if (entry.isIntersecting) {
            entry.target.classList.add("is-visible");
            revealer.unobserve(entry.target);
          }
        });
      },
      { rootMargin: "0px 0px -8% 0px" }
    );
    var fold = window.innerHeight;
    document.querySelectorAll("[data-reveal]").forEach(function (el) {
      if (el.getBoundingClientRect().top > fold) {
        el.classList.add("reveal");
        revealer.observe(el);
      }
    });
  }

  /* 5. Count-up figures */
  var counters = document.querySelectorAll("[data-count]");
  if (!reduceMotion && hasObserver && counters.length) {
    var format = function (n) {
      return Math.round(n).toLocaleString("en-US");
    };
    var counter = new IntersectionObserver(
      function (entries) {
        entries.forEach(function (entry) {
          if (!entry.isIntersecting) return;
          counter.unobserve(entry.target);
          var el = entry.target;
          var end = parseFloat(el.getAttribute("data-count"));
          var suffix = el.getAttribute("data-suffix") || "";
          var start = null;
          var duration = 1400;
          var finalText = el.textContent;
          var done = false;
          // Always end on the real figure, even if animation frames are paused
          window.setTimeout(function () {
            done = true;
            el.textContent = finalText;
          }, duration + 300);
          var tick = function (time) {
            if (done) return;
            if (start === null) start = time;
            var p = Math.min((time - start) / duration, 1);
            var eased = 1 - Math.pow(1 - p, 3);
            var value = end * eased;
            // Small targets (such as "1M+") count with one decimal place
            el.textContent = (end < 10 && p < 1 ? value.toFixed(1) : format(value)) + suffix;
            if (p < 1) window.requestAnimationFrame(tick);
          };
          window.requestAnimationFrame(tick);
        });
      },
      { threshold: 0.6 }
    );
    counters.forEach(function (el) {
      counter.observe(el);
    });
  }

  /* 6. Light that follows the cursor on cards */
  if (window.matchMedia("(hover: hover)").matches) {
    document.querySelectorAll(".card").forEach(function (card) {
      card.addEventListener("pointermove", function (event) {
        var rect = card.getBoundingClientRect();
        card.style.setProperty("--mx", event.clientX - rect.left + "px");
        card.style.setProperty("--my", event.clientY - rect.top + "px");
      });
    });
  }

  /* 7. Copy email address */
  var copyButton = document.querySelector("[data-copy]");
  var copyNote = document.querySelector(".copy-note");
  if (copyButton && navigator.clipboard) {
    copyButton.addEventListener("click", function () {
      navigator.clipboard.writeText(copyButton.getAttribute("data-copy")).then(
        function () {
          if (copyNote) copyNote.textContent = "Email address copied to clipboard.";
        },
        function () {
          if (copyNote) copyNote.textContent = copyButton.getAttribute("data-copy");
        }
      );
    });
  } else if (copyButton) {
    copyButton.hidden = true;
  }

  /* 8. Stop the topology animation for reduced-motion users */
  var topology = document.querySelector(".topology");
  if (reduceMotion && topology && topology.pauseAnimations) {
    topology.pauseAnimations();
  }

  /* 9. Footer year */
  var year = String(new Date().getFullYear());
  document.querySelectorAll("[data-year]").forEach(function (el) {
    el.textContent = year;
  });
})();
