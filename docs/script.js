(() => {
  const FRUITS = [
    { id: 'tomato', name: 'Tomate', category: 'Estudos', ring: '#FFCA28', accent: '#E53935' },
    { id: 'orange', name: 'Laranja', category: 'Trabalho', ring: '#9CCC65', accent: '#FB8C00' },
    { id: 'strawberry', name: 'Morango', category: 'Projetos', ring: '#69F0AE', accent: '#E91E63' },
    { id: 'kiwi', name: 'Kiwi', category: 'Leitura', ring: '#FFF59D', accent: '#7CB342' },
    { id: 'lime', name: 'Limão', category: 'Revisão', ring: '#EEFF41', accent: '#66BB6A' },
    { id: 'watermelon', name: 'Melancia', category: 'Escrita', ring: '#69F0AE', accent: '#FF1744' },
    { id: 'dragon_fruit', name: 'Pitaia', category: 'Design', ring: '#FF4081', accent: '#EC407A' },
    { id: 'starfruit', name: 'Carambola', category: 'Código', ring: '#FFE57F', accent: '#FFB300' },
    { id: 'passion_fruit', name: 'Maracujá', category: 'Planejamento', ring: '#FFD740', accent: '#FF8F00' },
    { id: 'pineapple', name: 'Abacaxi', category: 'Energia', ring: '#FFEE58', accent: '#FFCA28' },
    { id: 'fig', name: 'Figo', category: 'Criatividade', ring: '#EA80FC', accent: '#AB47BC' },
    { id: 'cucumber', name: 'Pepino', category: 'Calma', ring: '#A5D6A7', accent: '#4CAF50' },
  ];

  function fruitInnerSvg(id) {
    switch (id) {
      case 'tomato': {
        const locules = [0, 72, 144, 216, 288]
          .map(
            (deg) => `
            <g transform="rotate(${deg} 50 50)">
              <path d="M50 38 C43 22, 57 22, 50 38 Z" fill="#8E0000" opacity="0.85"/>
              <path d="M44 26 Q50 18 56 26 Q54 36 50 38 Q46 36 44 26 Z" fill="#9E0B15"/>
              <ellipse cx="47" cy="27" rx="1.4" ry="2.6" transform="rotate(-15 47 27)" fill="#FFE082"/>
              <ellipse cx="50" cy="25" rx="1.4" ry="2.6" fill="#FFE082"/>
              <ellipse cx="53" cy="27" rx="1.4" ry="2.6" transform="rotate(15 53 27)" fill="#FFE082"/>
            </g>`
          )
          .join('');
        return `
          <circle cx="50" cy="50" r="40" fill="#8E0000"/>
          <circle cx="50" cy="50" r="35" fill="#E53935"/>
          ${locules}
          <circle cx="50" cy="50" r="9.5" fill="#FF8A80"/>
          <circle cx="50" cy="50" r="4" fill="#FFCCBC"/>
        `;
      }
      case 'orange': {
        const segs = Array.from({ length: 9 }, (_, i) => i * 40)
          .map(
            (deg) => `
            <g transform="rotate(${deg} 50 50)">
              <path d="M50 45 L41 18 A32 32 0 0 1 59 18 Z" fill="#FF9800"/>
            </g>`
          )
          .join('');
        return `
          <circle cx="50" cy="50" r="40" fill="#F57C00"/>
          <circle cx="50" cy="50" r="35" fill="#FFF8E1"/>
          ${segs}
          <circle cx="50" cy="50" r="5" fill="#FFF8E1"/>
        `;
      }
      case 'lime': {
        const segs = Array.from({ length: 9 }, (_, i) => i * 40)
          .map(
            (deg) => `
            <g transform="rotate(${deg} 50 50)">
              <path d="M50 45 L41 18 A32 32 0 0 1 59 18 Z" fill="#C5E1A5"/>
            </g>`
          )
          .join('');
        return `
          <circle cx="50" cy="50" r="40" fill="#43A047"/>
          <circle cx="50" cy="50" r="35" fill="#F9FBE7"/>
          ${segs}
          <circle cx="50" cy="50" r="5" fill="#F9FBE7"/>
        `;
      }
      case 'strawberry': {
        const seeds = Array.from({ length: 14 }, (_, i) => (i * 360) / 14)
          .map((deg) => {
            const rad = (deg * Math.PI) / 180;
            const x = 50 + 31 * Math.cos(rad);
            const y = 50 + 31 * Math.sin(rad);
            return `<circle cx="${x.toFixed(1)}" cy="${y.toFixed(1)}" r="1.3" fill="#FFE082"/>`;
          })
          .join('');
        return `
          <path d="M50 11 C74 11 89 35 84 62 C79 84 62 90 50 90 C38 90 21 84 16 62 C11 35 26 11 50 11 Z" fill="#C62828"/>
          <path d="M50 17 C70 17 82 37 78 60 C74 78 60 84 50 84 C40 84 26 78 22 60 C18 37 30 17 50 17 Z" fill="#FF6B7A"/>
          <polygon points="50,36 54,45 64,46 56,53 58,63 50,58 42,63 44,53 36,46 46,45" fill="#FCE4EC"/>
          ${seeds}
        `;
      }
      case 'kiwi': {
        const seeds = Array.from({ length: 20 }, (_, i) => (i * 360) / 20)
          .map((deg) => {
            const rad = (deg * Math.PI) / 180;
            const r = i % 2 === 0 ? 15 : 18;
            const x = 50 + r * Math.cos(rad);
            const y = 50 + r * Math.sin(rad);
            return `<circle cx="${x.toFixed(1)}" cy="${y.toFixed(1)}" r="1.4" fill="#1A1A1A"/>`;
          })
          .join('');
        return `
          <circle cx="50" cy="50" r="40" fill="#6D4C41"/>
          <circle cx="50" cy="50" r="36" fill="#8BC34A"/>
          <ellipse cx="50" cy="50" rx="10" ry="7.5" fill="#F9FBE7"/>
          ${seeds}
        `;
      }
      case 'watermelon': {
        const seeds = Array.from({ length: 10 }, (_, i) => i * 36)
          .map((deg) => {
            const rad = (deg * Math.PI) / 180;
            const x = 50 + 21 * Math.cos(rad);
            const y = 50 + 21 * Math.sin(rad);
            return `<ellipse cx="${x.toFixed(1)}" cy="${y.toFixed(1)}" rx="2.6" ry="1.4" transform="rotate(${deg} ${x.toFixed(1)} ${y.toFixed(1)})" fill="#1A1A1A"/>`;
          })
          .join('');
        return `
          <circle cx="50" cy="50" r="40" fill="#1B5E20"/>
          <circle cx="50" cy="50" r="35" fill="#DCEDC8"/>
          <circle cx="50" cy="50" r="32" fill="#FF1744"/>
          ${seeds}
        `;
      }
      case 'dragon_fruit': {
        const seeds = Array.from({ length: 30 }, (_, i) => {
          const r = 26 * Math.sqrt((i + 1) / 30);
          const theta = (i + 1) * 2.39996;
          const x = 50 + r * Math.cos(theta);
          const y = 50 + r * Math.sin(theta);
          return `<circle cx="${x.toFixed(1)}" cy="${y.toFixed(1)}" r="1.2" fill="#1C1C1C"/>`;
        }).join('');
        return `
          <circle cx="50" cy="50" r="40" fill="#EC407A"/>
          <circle cx="50" cy="50" r="34" fill="#FAFAFA"/>
          ${seeds}
        `;
      }
      case 'starfruit': {
        return `
          <polygon points="50,10 60,34 86,36 66,54 73,82 50,67 27,82 34,54 14,36 40,34" fill="#FBC02D" stroke="#AFB42B" stroke-width="2" stroke-linejoin="round"/>
          <polygon points="50,18 58,36 78,38 62,52 67,74 50,62 33,74 38,52 22,38 42,36" fill="#FFD54F" stroke-linejoin="round"/>
          <circle cx="50" cy="48" r="2.2" fill="#795548"/>
          <circle cx="45" cy="52" r="1.8" fill="#795548"/>
          <circle cx="55" cy="52" r="1.8" fill="#795548"/>
        `;
      }
      case 'passion_fruit': {
        const seeds = Array.from({ length: 14 }, (_, i) => {
          const r = 21 * Math.sqrt((i + 1) / 14);
          const theta = (i + 1) * 2.39996;
          const x = 50 + r * Math.cos(theta);
          const y = 50 + r * Math.sin(theta);
          return `<circle cx="${x.toFixed(1)}" cy="${y.toFixed(1)}" r="2.1" fill="#212121"/>`;
        }).join('');
        return `
          <circle cx="50" cy="50" r="40" fill="#FDD835"/>
          <circle cx="50" cy="50" r="35" fill="#FFFDE7"/>
          <circle cx="50" cy="50" r="27" fill="#FF8F00"/>
          ${seeds}
        `;
      }
      case 'pineapple': {
        const rays = Array.from({ length: 16 }, (_, i) => i * 22.5)
          .map(
            (deg) => `
            <line x1="50" y1="50" x2="${(50 + 36 * Math.cos((deg * Math.PI) / 180)).toFixed(1)}" y2="${(50 + 36 * Math.sin((deg * Math.PI) / 180)).toFixed(1)}" stroke="#FFFDE7" stroke-opacity="0.35" stroke-width="1.2"/>`
          )
          .join('');
        return `
          <circle cx="50" cy="50" r="40" fill="#FFD54F" stroke="#F57F17" stroke-opacity="0.45" stroke-width="2"/>
          ${rays}
          <circle cx="50" cy="50" r="10" fill="#FFF8E1" stroke="#FFB300" stroke-width="1.5"/>
        `;
      }
      case 'fig': {
        const seeds = Array.from({ length: 18 }, (_, i) => {
          const r = 20 * Math.sqrt((i + 1) / 18);
          const theta = (i + 1) * 2.39996;
          const x = 50 + r * Math.cos(theta);
          const y = 50 + r * Math.sin(theta);
          return `<circle cx="${x.toFixed(1)}" cy="${y.toFixed(1)}" r="1.2" fill="#FFE082"/>`;
        }).join('');
        return `
          <circle cx="50" cy="50" r="40" fill="#4A148C"/>
          <circle cx="50" cy="50" r="35" fill="#FAF3FA"/>
          <circle cx="50" cy="50" r="29" fill="#D81B60"/>
          ${seeds}
        `;
      }
      case 'cucumber':
      default: {
        const lobes = [0, 120, 240]
          .map(
            (deg) => `
            <g transform="rotate(${deg} 50 50)">
              <path d="M50 50 Q42 36 50 28 Q58 36 50 50 Z" fill="#81C784" opacity="0.75"/>
              <ellipse cx="47.5" cy="36" rx="1.6" ry="3" fill="#FFFDE7"/>
              <ellipse cx="52.5" cy="36" rx="1.6" ry="3" fill="#FFFDE7"/>
            </g>`
          )
          .join('');
        return `
          <circle cx="50" cy="50" r="40" fill="#2E7D32"/>
          <circle cx="50" cy="50" r="35" fill="#C8E6C9"/>
          ${lobes}
        `;
      }
    }
  }

  function buildFruitSvg(fruit, withRing = true) {
    const ring = withRing
      ? `<circle cx="50" cy="50" r="46" fill="none" stroke="${fruit.ring}" stroke-opacity="0.24" stroke-width="3.2"/>
         <circle cx="50" cy="50" r="46" fill="none" stroke="${fruit.ring}" stroke-width="3.2" stroke-linecap="round" stroke-dasharray="225 289" transform="rotate(-90 50 50)"/>`
      : '';
    return `<svg viewBox="0 0 100 100" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">${ring}${fruitInnerSvg(fruit.id)}</svg>`;
  }

  // 1. Flat-lay Background Pattern
  function mountFlatLayPattern() {
    const bgEl = document.getElementById('fruit-bg-pattern');
    if (!bgEl) return;

    const placements = [
      { id: 'tomato', x: 56, y: 58, size: 78, rot: -14 },
      { id: 'watermelon', x: 185, y: 66, size: 90, rot: 18 },
      { id: 'kiwi', x: 325, y: 52, size: 62, rot: -22 },
      { id: 'orange', x: 448, y: 74, size: 84, rot: 12 },
      { id: 'strawberry', x: 112, y: 188, size: 58, rot: 24 },
      { id: 'dragon_fruit', x: 248, y: 196, size: 86, rot: -10 },
      { id: 'starfruit', x: 392, y: 184, size: 70, rot: 16 },
      { id: 'lime', x: 52, y: 318, size: 66, rot: -18 },
      { id: 'passion_fruit', x: 188, y: 328, size: 76, rot: 8 },
      { id: 'pineapple', x: 332, y: 314, size: 92, rot: -15 },
      { id: 'fig', x: 458, y: 324, size: 60, rot: 22 },
      { id: 'cucumber', x: 116, y: 446, size: 56, rot: -8 },
      { id: 'tomato', x: 256, y: 452, size: 68, rot: 20 },
      { id: 'orange', x: 398, y: 444, size: 74, rot: -19 },
    ];

    const items = placements
      .map((p) => {
        const scale = p.size / 100;
        const half = p.size / 2;
        return `<g transform="translate(${p.x - half}, ${p.y - half}) rotate(${p.rot} ${half} ${half}) scale(${scale.toFixed(3)})">${fruitInnerSvg(p.id)}</g>`;
      })
      .join('');

    const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="520" height="520" viewBox="0 0 520 520">${items}</svg>`;
    const encoded = encodeURIComponent(svg);
    bgEl.style.backgroundImage = `url("data:image/svg+xml,${encoded}")`;
  }

  // 2. Live Widget Simulator
  let currentFruitIndex = 0;
  let simSeconds = 24 * 60 + 58;

  function renderSimulatorFruit() {
    const fruit = FRUITS[currentFruitIndex];
    const svgWrap = document.getElementById('sim-fruit-svg');
    const taskLabel = document.getElementById('sim-task-label');
    if (svgWrap) svgWrap.innerHTML = buildFruitSvg(fruit, true);
    if (taskLabel) taskLabel.textContent = fruit.category;
  }

  function setupSimulator() {
    const sim = document.getElementById('widget-simulator');
    const timerText = document.getElementById('sim-timer-text');
    if (!sim) return;

    renderSimulatorFruit();

    const cycleFruit = () => {
      currentFruitIndex = (currentFruitIndex + 1) % FRUITS.length;
      renderSimulatorFruit();
    };

    sim.addEventListener('click', cycleFruit);
    sim.addEventListener('keydown', (e) => {
      if (e.key === 'Enter' || e.key === ' ') {
        e.preventDefault();
        cycleFruit();
      }
    });

    setInterval(() => {
      simSeconds = simSeconds > 1 ? simSeconds - 1 : 25 * 60;
      const m = String(Math.floor(simSeconds / 60)).padStart(2, '0');
      const s = String(simSeconds % 60).padStart(2, '0');
      if (timerText) timerText.textContent = `${m}:${s}`;
    }, 1000);
  }

  // 3. Vitrine das Frutas
  function mountFruitsShowcase() {
    const grid = document.getElementById('fruits-grid');
    if (!grid) return;

    grid.innerHTML = FRUITS.map(
      (fruit, idx) => `
      <button class="fruit-card" type="button" data-fruit-idx="${idx}">
        <div class="fruit-card-svg">${buildFruitSvg(fruit, true)}</div>
        <h3>${fruit.name}</h3>
        <span class="fruit-category-tag">${fruit.category}</span>
      </button>`
    ).join('');

    grid.addEventListener('click', (e) => {
      const card = e.target.closest('[data-fruit-idx]');
      if (!card) return;
      currentFruitIndex = Number(card.dataset.fruitIdx);
      renderSimulatorFruit();
      document
        .getElementById('widget-simulator')
        ?.scrollIntoView({ behavior: 'smooth', block: 'center' });
    });
  }

  // 4. Copy Buttons
  function setupCopyButtons() {
    document.querySelectorAll('[data-copy-target]').forEach((btn) => {
      btn.addEventListener('click', async () => {
        const targetId = btn.getAttribute('data-copy-target');
        const target = targetId ? document.getElementById(targetId) : null;
        if (!target) return;

        const original = btn.textContent;
        try {
          await navigator.clipboard.writeText(target.textContent.trim());
          btn.textContent = 'Copiado! ✔';
        } catch {
          btn.textContent = 'Erro ao copiar';
        }
        setTimeout(() => {
          btn.textContent = original;
        }, 1800);
      });
    });
  }

  mountFlatLayPattern();
  setupSimulator();
  mountFruitsShowcase();
  setupCopyButtons();
})();
