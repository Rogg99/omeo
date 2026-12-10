"use client";

import { useEffect } from "react";

/**
 * Effets de l'accueil : la scène 3D du hero suit le pointeur et s'ouvre au défilement, les tuiles
 * s'inclinent au survol. Ne fait que poser des variables CSS ; rien si le mouvement est réduit.
 */
export function HomeMotion() {
  useEffect(() => {
    if (matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    const fine = matchMedia("(pointer: fine)").matches;
    const ac = new AbortController();
    const opts = { passive: true, signal: ac.signal };

    const rig = document.querySelector<HTMLElement>(".rig");
    if (rig) {
      let mx = 0,
        my = 0,
        sy = 0,
        queued = false;
      const paint = () => {
        queued = false;
        rig.style.setProperty("--ry", `${-14 + mx * 12}deg`);
        rig.style.setProperty("--rx", `${6 - my * 8 + sy * 18}deg`);
        rig.style.setProperty("--fan", `${150 + sy * 90}px`);
      };
      const ask = () => {
        if (!queued) {
          queued = true;
          requestAnimationFrame(paint);
        }
      };
      if (fine)
        addEventListener(
          "pointermove",
          (e) => {
            mx = e.clientX / innerWidth - 0.5;
            my = e.clientY / innerHeight - 0.5;
            ask();
          },
          opts,
        );
      addEventListener(
        "scroll",
        () => {
          sy = Math.min(1, scrollY / (rig.offsetHeight || 1));
          ask();
        },
        opts,
      );
    }

    if (fine)
      document.querySelectorAll<HTMLElement>(".tile.tilt").forEach((el) => {
        el.addEventListener(
          "pointermove",
          (e) => {
            const r = el.getBoundingClientRect();
            const x = (e.clientX - r.left) / r.width;
            const y = (e.clientY - r.top) / r.height;
            el.classList.add("live");
            el.style.setProperty("--ty", `${(x - 0.5) * 10}deg`);
            el.style.setProperty("--tx", `${(0.5 - y) * 8}deg`);
            el.style.setProperty("--gx", `${x * 100}%`);
            el.style.setProperty("--gy", `${y * 100}%`);
          },
          opts,
        );
        el.addEventListener(
          "pointerleave",
          () => {
            el.classList.remove("live");
            el.style.setProperty("--tx", "0deg");
            el.style.setProperty("--ty", "0deg");
          },
          opts,
        );
      });

    return () => ac.abort();
  }, []);
  return null;
}
