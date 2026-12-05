document.addEventListener('DOMContentLoaded', () => {
  const dialog = document.createElement('dialog');
  dialog.className = 'memo-image-dialog';
  dialog.setAttribute('aria-label', 'Diagram viewer');
  dialog.innerHTML = `<div class="memo-image-dialog__toolbar">
    <button type="button" data-action="out" aria-label="Zoom out">−</button>
    <output aria-live="polite">100%</output>
    <button type="button" data-action="in" aria-label="Zoom in">+</button>
    <button type="button" data-action="width">Fit width</button>
    <button type="button" data-action="original">Original size</button>
    <a target="_blank" rel="noopener">Open image</a>
    <button type="button" data-action="close" aria-label="Close enlarged image">Close</button>
    </div><p class="memo-image-dialog__hint">Scroll to inspect the diagram, or drag to pan. Use + and − to zoom.</p>
    <div class="memo-image-dialog__viewport" tabindex="0" aria-label="Scrollable diagram"><img alt="" draggable="false"></div>`;
  document.body.append(dialog);
  const image = dialog.querySelector('img');
  const viewport = dialog.querySelector('.memo-image-dialog__viewport');
  const output = dialog.querySelector('output');
  const close = dialog.querySelector('[data-action="close"]');
  let scale = 1, opener, drag;
  const zoom = (next) => {
    const old = scale;
    const centerX = (viewport.scrollLeft + viewport.clientWidth / 2) / old;
    const centerY = (viewport.scrollTop + viewport.clientHeight / 2) / old;
    scale = Math.min(4, Math.max(0.15, next));
    image.style.width = `${image.naturalWidth * scale}px`;
    output.value = `${Math.round(scale * 100)}%`;
    viewport.scrollLeft = centerX * scale - viewport.clientWidth / 2;
    viewport.scrollTop = centerY * scale - viewport.clientHeight / 2;
  };
  dialog.querySelector('[data-action="in"]').addEventListener('click', () => zoom(scale * 1.25));
  dialog.querySelector('[data-action="out"]').addEventListener('click', () => zoom(scale / 1.25));
  dialog.querySelector('[data-action="width"]').addEventListener('click', () => zoom(viewport.clientWidth / image.naturalWidth));
  dialog.querySelector('[data-action="original"]').addEventListener('click', () => zoom(1));
  close.addEventListener('click', () => dialog.close());
  dialog.addEventListener('click', (event) => { if (event.target === dialog) dialog.close(); });
  dialog.addEventListener('close', () => { drag = undefined; opener?.focus(); });
  viewport.addEventListener('pointerdown', (event) => {
    if (event.button !== 0) return;
    drag = { x: event.clientX, y: event.clientY, left: viewport.scrollLeft, top: viewport.scrollTop };
    viewport.setPointerCapture(event.pointerId);
    viewport.classList.add('is-panning');
    event.preventDefault();
  });
  viewport.addEventListener('pointermove', (event) => {
    if (!drag) return;
    viewport.scrollLeft = drag.left + drag.x - event.clientX;
    viewport.scrollTop = drag.top + drag.y - event.clientY;
  });
  const stop = () => { drag = undefined; viewport.classList.remove('is-panning'); };
  viewport.addEventListener('pointerup', stop);
  viewport.addEventListener('pointercancel', stop);
  const open = (thumbnail) => {
    opener = thumbnail.closest('a') || thumbnail;
    image.alt = thumbnail.alt || 'Diagram';
    const src = thumbnail.closest('a')?.getAttribute('href') || thumbnail.currentSrc || thumbnail.src;
    dialog.querySelector('a').href = src;
    image.onload = () => { zoom(Math.min(1, viewport.clientWidth / image.naturalWidth)); viewport.scrollTo(0, 0); };
    dialog.showModal();
    image.src = src;
    if (image.complete && image.naturalWidth) image.onload();
    close.focus();
  };
  document.querySelectorAll('.md-content img').forEach((thumbnail) => {
    thumbnail.classList.add('memo-zoomable-image');
    const trigger = thumbnail.closest('a') || thumbnail;
    trigger.setAttribute('role', 'button');
    trigger.setAttribute('tabindex', '0');
    trigger.setAttribute('aria-label', `Open larger image: ${thumbnail.alt || 'diagram'}`);
    trigger.addEventListener('click', (event) => { event.preventDefault(); open(thumbnail); });
    trigger.addEventListener('keydown', (event) => {
      if (event.key === 'Enter' || event.key === ' ') { event.preventDefault(); open(thumbnail); }
    });
  });
});
