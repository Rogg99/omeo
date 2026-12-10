/* Effets de la page d'accueil. Tout est désactivé si l'utilisateur préfère moins d'animations. */
(function () {
  const calm = matchMedia("(prefers-reduced-motion: reduce)").matches;
  const fine = matchMedia("(pointer: fine)").matches;

  // Apparition au scroll
  const io = new IntersectionObserver((es) => es.forEach((e) => { if (e.isIntersecting) { e.target.classList.add("shown"); io.unobserve(e.target); } }), { rootMargin: "0px 0px -10% 0px" });
  document.querySelectorAll(".reveal").forEach((el) => (calm ? el.classList.add("shown") : io.observe(el)));

  // Compteurs
  const fmt = new Intl.NumberFormat("fr-FR");
  document.querySelectorAll("[data-count]").forEach((el) => {
    if (calm) return;
    const to = +el.dataset.count, t0 = performance.now() + 900;
    const step = (t) => { const k = Math.min(1, Math.max(0, (t - t0) / 1400)); el.textContent = fmt.format(Math.round(to * (1 - Math.pow(1 - k, 3)))); if (k < 1) requestAnimationFrame(step); };
    requestAnimationFrame(step);
  });
  if (calm) return;

  // Hero : la scène suit la souris, s'ouvre en éventail et bascule au scroll
  const stage = document.getElementById("stage"), rig = document.getElementById("rig");
  if (rig) {
    let mx = 0, my = 0, sy = 0, queued = false;
    const paint = () => {
      queued = false;
      rig.style.setProperty("--ry", -14 + mx * 12 + "deg");
      rig.style.setProperty("--rx", 6 - my * 8 + sy * 18 + "deg");
      rig.style.setProperty("--fan", 150 + sy * 90 + "px");
    };
    const ask = () => { if (!queued) { queued = true; requestAnimationFrame(paint); } };
    if (fine) addEventListener("pointermove", (e) => { mx = e.clientX / innerWidth - 0.5; my = e.clientY / innerHeight - 0.5; ask(); }, { passive: true });
    addEventListener("scroll", () => { sy = Math.min(1, scrollY / (stage.offsetHeight || 1)); ask(); }, { passive: true });
  }

  // Inclinaison + reflet au survol
  if (fine) document.querySelectorAll(".tile.tilt").forEach((el) => {
    el.addEventListener("pointermove", (e) => {
      const r = el.getBoundingClientRect(), x = (e.clientX - r.left) / r.width, y = (e.clientY - r.top) / r.height;
      el.classList.add("live");
      el.style.setProperty("--ty", (x - 0.5) * 10 + "deg"); el.style.setProperty("--tx", (0.5 - y) * 8 + "deg");
      el.style.setProperty("--gx", x * 100 + "%"); el.style.setProperty("--gy", y * 100 + "%");
    });
    el.addEventListener("pointerleave", () => { el.classList.remove("live"); el.style.setProperty("--tx", "0deg"); el.style.setProperty("--ty", "0deg"); });
  });
})();
