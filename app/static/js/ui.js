export const $ = (selector, root = document) => root.querySelector(selector);
export const $$ = (selector, root = document) => [...root.querySelectorAll(selector)];

export function element(tag, className = '', text = '') {
  const item = document.createElement(tag);
  if (className) {
    item.className = className;
  }
  if (text !== '') {
    item.textContent = String(text);
  }
  return item;
}

let toastTimer;
export function notify(message) {
  const toast = $('#toast');
  toast.textContent = message;
  toast.classList.add('visible');
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => toast.classList.remove('visible'), 4200);
}

export function money(value, currency = 'MXN') {
  return new Intl.NumberFormat('es-MX', {style: 'currency', currency}).format(Number(value || 0));
}

export function showDialog(title, content, options = {}) {
  const locked = Boolean(options.locked);
  const dialog = $('#detailDialog');
  $('#detailTitle').textContent = title;
  const host = $('#detailContents');
  host.replaceChildren(content);
  const closeBtn = $('#dialogClose');
  closeBtn.hidden = locked;
  if (!locked) {
    closeBtn.onclick = closeDialog;
  } else {
    closeBtn.onclick = null;
  }
  if (locked) {
    dialog.dataset.locked = 'true';
  } else {
    dialog.dataset.locked = 'false';
  }
  if (!dialog.open) {
    dialog.showModal();
  }
}

export function closeDialog() {
  const dialog = $('#detailDialog');
  if (dialog && dialog.open && dialog.dataset.locked !== 'true') {
    dialog.close();
  }
}

export function lines(items, renderer) {
  const box = element('div', 'detail-list');
  if (!items || !items.length) {
    box.append(element('p', 'empty-feedback', 'Todavía no hay registros.'));
  } else {
    for (const item of items) {
      box.append(renderer(item));
    }
  }
  return box;
}
