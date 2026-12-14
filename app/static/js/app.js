import {get, remove, send} from './api.js?v=3';
import {$, $$, closeDialog, element, lines, money, notify, showDialog} from './ui.js?v=3';

const state = {
  session: null,
  profile: null,
  wallet: null,
  library: {oracle: [], recent: []},
  users: [],
  games: [],
  gamePage: 1,
  products: [],
  players: [],
  queue: null,
  queueStartedAt: null,
  queueTimer: null
};

const GAME_ART = {
  1: {colors: ['#d97706', '#451a03'], tag: 'SCI-FI FPS', shape: 'lambda'},
  2: {colors: ['#0284c7', '#1e1b4b'], tag: 'QUANTUM PUZZLE', shape: 'portal'},
  3: {colors: ['#ea580c', '#1e293b'], tag: 'TACTICAL 5V5', shape: 'crosshair'},
  4: {colors: ['#dc2626', '#1f1215'], tag: 'MOBA ARENA', shape: 'shield'},
  5: {colors: ['#db2777', '#1e1b4b'], tag: 'CYBER RPG', shape: 'hex'},
  6: {colors: ['#991b1b', '#1c1917'], tag: 'DARK FANTASY', shape: 'sword'},
  7: {colors: ['#e11d48', '#0f172a'], tag: 'HERO SHOOTER', shape: 'crosshair'},
  8: {colors: ['#2563eb', '#172554'], tag: 'CHAMPIONS MOBA', shape: 'shield'},
  9: {colors: ['#ea580c', '#1c1917'], tag: 'BATTLE ROYALE', shape: 'crosshair'},
  10: {colors: ['#4f46e5', '#090d16'], tag: 'SPACE ODYSSEY', shape: 'planet'},
  11: {colors: ['#ca8a04', '#1c1917'], tag: 'MEIMEI ARENA', shape: 'hex'},
  12: {colors: ['#06b6d4', '#0f172a'], tag: 'NEON CIRCUIT', shape: 'track'},
  13: {colors: ['#16a34a', '#052e16'], tag: 'FOREST GUARD', shape: 'shield'},
  14: {colors: ['#0891b2', '#0f172a'], tag: 'ORBIT CO-OP', shape: 'planet'},
  15: {colors: ['#7c3aed', '#1e1b4b'], tag: 'STREET LEAGUE', shape: 'hex'},
  16: {colors: ['#334155', '#090d16'], tag: 'STEALTH OPS', shape: 'crosshair'},
  17: {colors: ['#b91c1c', '#0f172a'], tag: 'TITAN FORGE', shape: 'sword'},
  18: {colors: ['#4d7c0f', '#141a10'], tag: 'AETHER WORLD', shape: 'planet'},
  19: {colors: ['#1d4ed8', '#0f172a'], tag: 'HYPER DRIFT', shape: 'track'},
  20: {colors: ['#0d9488', '#132a2e'], tag: 'NOVA STRIKE', shape: 'crosshair'},
  21: {colors: ['#475569', '#0f172a'], tag: 'CRIMSON SIEGE', shape: 'shield'},
  22: {colors: ['#be123c', '#180909'], tag: 'ECHOES TERRA', shape: 'planet'},
  23: {colors: ['#0369a1', '#0c192c'], tag: 'QUANTUM MAZE', shape: 'portal'},
  24: {colors: ['#b45309', '#271a0c'], tag: 'SOLARIS 4X', shape: 'planet'},
  25: {colors: ['#be123c', '#0f172a'], tag: 'ZERO GRAVITY', shape: 'track'},
  26: {colors: ['#4338ca', '#18181b'], tag: 'IRON BASTION', shape: 'shield'},
  27: {colors: ['#059669', '#064e3b'], tag: 'MYSTIC VALLEY', shape: 'sword'},
  28: {colors: ['#9333ea', '#1e1b4b'], tag: 'VALKYRIE SKY', shape: 'sword'},
  29: {colors: ['#e11d48', '#1f1215'], tag: 'BRAWLERS', shape: 'hex'},
  30: {colors: ['#0e7490', '#082f49'], tag: 'ABYSSAL DEEP', shape: 'portal'}
};

function buildShapeSvg(shape) {
  switch (shape) {
    case 'crosshair':
      return `<circle cx="255" cy="72" r="28" fill="none" stroke="#fff" stroke-opacity="0.22" stroke-width="3"/>
              <line x1="255" y1="36" x2="255" y2="108" stroke="#fff" stroke-opacity="0.22" stroke-width="2.5"/>
              <line x1="219" y1="72" x2="291" y2="72" stroke="#fff" stroke-opacity="0.22" stroke-width="2.5"/>`;
    case 'portal':
      return `<ellipse cx="255" cy="72" rx="22" ry="34" fill="none" stroke="#38bdf8" stroke-opacity="0.45" stroke-width="4"/>
              <ellipse cx="255" cy="72" rx="12" ry="20" fill="none" stroke="#f97316" stroke-opacity="0.45" stroke-width="3"/>`;
    case 'planet':
      return `<circle cx="255" cy="72" r="24" fill="#fff" fill-opacity="0.16"/>
              <ellipse cx="255" cy="72" rx="44" ry="11" transform="rotate(-18 255 72)" fill="none" stroke="#fff" stroke-opacity="0.28" stroke-width="3"/>`;
    case 'shield':
      return `<path d="M255 40 L282 52 V76 C282 94 255 106 255 106 C255 106 228 94 228 76 V52 Z" fill="#fff" fill-opacity="0.16" stroke="#fff" stroke-opacity="0.26" stroke-width="2.5"/>`;
    case 'track':
      return `<rect x="224" y="46" width="62" height="46" rx="14" fill="none" stroke="#fff" stroke-opacity="0.26" stroke-width="4"/>
              <line x1="236" y1="69" x2="274" y2="69" stroke="#fff" stroke-opacity="0.22" stroke-dasharray="6 5" stroke-width="2.5"/>`;
    default:
      return `<polygon points="255,38 286,56 286,90 255,108 224,90 224,56" fill="#fff" fill-opacity="0.15" stroke="#fff" stroke-opacity="0.26" stroke-width="2.5"/>`;
  }
}

function buildSvgCover(gameId, title) {
  const meta = GAME_ART[Number(gameId)] || {colors: ['#3b82f6', '#0f172a'], tag: 'MEIMEI EDITION', shape: 'hex'};
  const [c1, c2] = meta.colors;
  const rawTitle = String(title || 'MeiMei Game');
  const safeTitle = rawTitle.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
  let fontSize = 22;
  if (rawTitle.length > 18) {
    fontSize = 18;
  }
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="320" height="180" viewBox="0 0 320 180">
    <defs>
      <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0%" stop-color="${c1}"/>
        <stop offset="100%" stop-color="${c2}"/>
      </linearGradient>
    </defs>
    <rect width="320" height="180" fill="url(#bg)"/>
    <circle cx="275" cy="35" r="70" fill="#ffffff" fill-opacity="0.06"/>
    ${buildShapeSvg(meta.shape)}
    <rect x="18" y="18" width="124" height="22" rx="5" fill="#000000" fill-opacity="0.42"/>
    <text x="26" y="33" fill="#f1f5f9" font-family="Inter,Arial,sans-serif" font-size="10" font-weight="700" letter-spacing="0.8">${meta.tag}</text>
    <text x="18" y="138" fill="#ffffff" font-family="Inter,Arial,sans-serif" font-size="${fontSize}" font-weight="800">${safeTitle}</text>
    <text x="18" y="160" fill="#cbd5e1" font-family="Inter,Arial,sans-serif" font-size="11" font-weight="600">MeiMei Official · ID #${gameId || 1}</text>
  </svg>`;
  return `data:image/svg+xml;charset=UTF-8,${encodeURIComponent(svg)}`;
}

function applyGameCover(imgEl, gameId, gameName) {
  if (!imgEl) return;
  imgEl.alt = gameName || 'Portada de videojuego';
  imgEl.style.objectFit = 'fill';
  imgEl.src = buildSvgCover(gameId, gameName);
}

const avatarSources = Object.fromEntries(
  $$('.player-row').map(row => [row.dataset.name, $('.player-avatar', row)?.src])
);

function button(label, action, className = 'invite') {
  const item = element('button', className, label);
  item.type = 'button';
  item.addEventListener('click', action);
  return item;
}

function field(label, input) {
  const wrapper = element('label', 'field');
  wrapper.append(element('span', '', label), input);
  return wrapper;
}

function renderWalletBadge() {
  const walletChip = $('#walletChip');
  if (walletChip && state.wallet) {
    walletChip.hidden = false;
    walletChip.textContent = `Cartera: ${money(state.wallet.balance, state.wallet.currency)}`;
  }
}

function ownedPackageIds() {
  const ids = new Set();
  (state.library?.oracle || []).forEach(item => ids.add(Number(item.package_id)));
  (state.library?.recent || []).forEach(item => ids.add(Number(item.package_id)));
  return ids;
}

function createPager(totalItems, pageSize, currentPage, onPageChange) {
  const pager = element('div', 'pager');
  const totalPages = Math.max(1, Math.ceil(totalItems / pageSize));
  if (totalPages <= 1) return pager;

  for (let p = 1; p <= totalPages; p++) {
    let btnClass = 'page-btn';
    if (p === currentPage) {
      btnClass = 'page-btn active';
    }
    const btn = button(String(p), () => onPageChange(p), btnClass);
    pager.append(btn);
  }
  return pager;
}

function createPaginatedUserSelect(users, selectedId = null, pageSize = 10) {
  const container = element('div', 'stack');
  const select = document.createElement('select');
  select.required = true;

  const totalPages = Math.max(1, Math.ceil(users.length / pageSize));
  let initialIndex = 0;
  if (selectedId) {
    initialIndex = users.findIndex(u => u.id === selectedId);
  }
  let currentPage = 1;
  if (initialIndex >= 0) {
    currentPage = Math.floor(initialIndex / pageSize) + 1;
  }

  const pager = element('div', 'pager');

  function renderPage(page) {
    currentPage = page;
    select.replaceChildren();
    if (!selectedId) select.append(new Option('Selecciona un usuario…', ''));

    const start = (page - 1) * pageSize;
    const slice = users.slice(start, start + pageSize);
    slice.forEach(user => {
      select.append(new Option(`${user.alias} — ${user.name}`, user.id, false, user.id === selectedId));
    });

    pager.replaceChildren();
    if (totalPages > 1) {
      for (let p = 1; p <= totalPages; p++) {
        let btnClass = 'page-btn';
        if (p === currentPage) {
          btnClass = 'page-btn active';
        }
        const btn = button(String(p), () => renderPage(p), btnClass);
        pager.append(btn);
      }
    }
  }

  renderPage(currentPage);
  container.append(field('Usuario', select), pager);
  return {container, select};
}

function setActiveNav(sectionName) {
  $$('.nav-link').forEach(btn => {
    btn.classList.toggle('active', btn.dataset.section === sectionName);
  });
  $('#sidebar').classList.remove('open');
  $('#mobileShadow').classList.remove('open');
}

function showDashboard(scrollToQueue = false) {
  if (state.session?.is_admin) {
    showAdminDashboard();
    return;
  }
  if (scrollToQueue) {
    setActiveNav('Matchmaking');
  } else {
    setActiveNav('Inicio');
  }
  $('#sectionView').hidden = true;
  $('#inicio').hidden = false;
  if (scrollToQueue) {
    document.querySelector('.queue')?.scrollIntoView({behavior: 'smooth'});
  } else {
    window.scrollTo({top: 0, behavior: 'smooth'});
  }
}

function renderSectionPage(sectionName, title, subtitle, contentNode) {
  setActiveNav(sectionName);
  $('#inicio').hidden = true;
  const view = $('#sectionView');
  view.hidden = false;
  view.replaceChildren();

  const header = element('div', 'page-heading');
  header.append(element('h1', '', title), element('p', '', subtitle));
  view.append(header, contentNode);
  window.scrollTo({top: 0, behavior: 'smooth'});
}

async function openUserFormDialog(userId = null) {
  try {
    let existing = null;
    if (userId) {
      existing = await get(`users/${userId}`);
    }
    const geo = await get('catalogs/geo');
    const box = element('div', 'stack');

    const aliasIn = document.createElement('input');
    aliasIn.maxLength = 40;
    aliasIn.value = existing?.alias || '';
    aliasIn.placeholder = 'Ej. GamerMX';

    const emailIn = document.createElement('input');
    emailIn.type = 'email';
    emailIn.maxLength = 120;
    emailIn.value = existing?.email || '';
    emailIn.placeholder = 'correo@ejemplo.com';

    const nombreIn = document.createElement('input');
    nombreIn.maxLength = 50;
    nombreIn.value = existing?.nombre || '';

    const paternoIn = document.createElement('input');
    paternoIn.maxLength = 50;
    paternoIn.value = existing?.paterno || '';

    const maternoIn = document.createElement('input');
    maternoIn.maxLength = 50;
    maternoIn.value = existing?.materno || '';

    const paisSel = document.createElement('select');
    geo.countries.forEach(c => {
      paisSel.append(new Option(`${c.name} (${c.region || 'GLOBAL'})`, c.id, false, Number(c.id) === Number(existing?.cve_pais)));
    });

    const monedaSel = document.createElement('select');
    geo.currencies.forEach(m => {
      monedaSel.append(new Option(`${m.code} — ${m.name}`, m.id, false, Number(m.id) === Number(existing?.cve_moneda)));
    });

    box.append(
      field('Alias (único)', aliasIn),
      field('Correo electrónico (único)', emailIn),
      field('Nombre(s)', nombreIn),
      field('Apellido paterno', paternoIn),
      field('Apellido materno (opcional)', maternoIn),
      field('País', paisSel)
    );
    if (!existing) box.append(field('Moneda de cartera inicial', monedaSel));

    let submitLabel = 'Crear usuario';
    if (existing) {
      submitLabel = 'Guardar cambios';
    }
    box.append(button(submitLabel, async () => {
      try {
        const payload = {
          alias: aliasIn.value.trim(),
          email: emailIn.value.trim(),
          nombre: nombreIn.value.trim(),
          paterno: paternoIn.value.trim(),
          materno: maternoIn.value.trim() || null,
          cve_pais: Number(paisSel.value)
        };
        if (existing) {
          await send(`users/${userId}`, payload, 'PUT');
          notify('Usuario actualizado.');
        } else {
          payload.cve_moneda = Number(monedaSel.value);
          await send('users', payload, 'POST');
          notify('Usuario creado.');
        }
        closeDialog();
        location.reload();
      } catch (error) {
        notify(error.message);
      }
    }));

    let dialogTitle = 'Nuevo usuario (sin contraseña)';
    if (existing) {
      dialogTitle = `Editar usuario · ${existing.alias}`;
    }
    showDialog(dialogTitle, box);
  } catch (error) {
    notify(error.message);
  }
}

function showLoginScreen() {
  $('#appLayout').hidden = true;
  const loginView = $('#loginView');
  const grid = $('#loginGrid');
  loginView.hidden = false;
  grid.replaceChildren();

  const playerCard = element('article', 'panel login-card');
  playerCard.append(
    element('h2', '', 'Acceso Jugador'),
    element('p', 'help-text', 'Elige el perfil con el que deseas jugar o administra los usuarios registrados.')
  );
  const {container, select} = createPaginatedUserSelect(state.users);
  playerCard.append(container);
  playerCard.append(button('Entrar como jugador', async () => {
    if (!select.value) return notify('Selecciona un usuario.');
    try {
      await send('session/select', {user_id: Number(select.value)});
      location.reload();
    } catch (error) {
      notify(error.message);
    }
  }));

  const crudRow = element('div', 'buy-line');
  crudRow.append(
    button('+ Nuevo usuario', () => openUserFormDialog(null), 'link-button'),
    button('Editar', () => {
      if (!select.value) return notify('Selecciona un usuario para editar.');
      openUserFormDialog(Number(select.value));
    }, 'link-button'),
    button('Eliminar', async () => {
      if (!select.value) return notify('Selecciona un usuario para eliminar.');
      if (!window.confirm('¿Eliminar este usuario? Solo es posible si no tiene pedidos, licencias o movimientos.')) return;
      try {
        await remove(`users/${Number(select.value)}`);
        notify('Usuario eliminado correctamente.');
        location.reload();
      } catch (error) {
        notify(error.message);
      }
    }, 'link-button')
  );
  playerCard.append(crudRow);

  const adminCard = element('article', 'panel login-card');
  adminCard.append(
    element('h2', '', 'Modo Administrador'),
    element('p', 'help-text', 'Ingresa la clave administrativa de 10 caracteres para gestionar reembolsos, licencias, ofertas y Oracle.')
  );
  const password = document.createElement('input');
  password.type = 'password';
  password.minLength = 10;
  password.placeholder = 'Contraseña administrativa';
  password.autocomplete = 'current-password';
  adminCard.append(field('Contraseña', password));
  adminCard.append(button('Entrar como administrador', async () => {
    if (!password.value || password.value.length < 10) {
      return notify('La contraseña debe tener al menos 10 caracteres.');
    }
    try {
      await send('admin/login', {password: password.value});
      location.reload();
    } catch (error) {
      notify(error.message);
    }
  }));

  grid.append(playerCard, adminCard);
}

function configureAdminSidebar() {
  const nav = $('.nav');
  nav.replaceChildren();
  const items = [
    {section: 'AdminTickets', label: 'Reembolsos', icon: '#i-help', action: showAdminDashboard},
    {section: 'AdminLicenses', label: 'Usuarios y Licencias', icon: '#i-library', action: showAdminLicenses},
    {section: 'AdminOffers', label: 'Catálogo y Ofertas', icon: '#i-cart', action: showAdminOffers},
    {section: 'AdminOracle', label: 'Explorador Oracle', icon: '#i-bag', action: showOracleExplorer}
  ];
  items.forEach(item => {
    const btn = document.createElement('button');
    btn.type = 'button';
    btn.className = 'nav-link';
    btn.dataset.section = item.section;
    btn.innerHTML = `<svg class="ico"><use href="${item.icon}"></use></svg>${item.label}`;
    btn.addEventListener('click', item.action);
    nav.append(btn);
  });

  $('#notificationBtn').hidden = true;
  $('#searchInput').placeholder = 'Modo Administrador activo';
  $('#searchInput').disabled = true;
  $('.side-user span').textContent = 'Panel de administración';
}

async function loadIdentity() {
  let session;
  try {
    session = await get('session');
  } catch {
    try {
      state.users = await get('users');
    } catch {
      state.users = [];
    }
    showLoginScreen();
    return false;
  }

  state.session = session;
  $('#loginView').hidden = true;
  $('#appLayout').hidden = false;

  if (state.session.is_admin) {
    $$('.avatar-initial').forEach(item => item.textContent = 'AD');
    $('.side-user strong').textContent = 'Administrador';
    $('.account span:nth-child(2)').textContent = 'admin';
    $('#inicio').hidden = true;
    configureAdminSidebar();
    return true;
  }

  // Paint basic identity immediately from session while data loads in parallel.
  $$('.avatar-initial').forEach(item => item.textContent = state.session.alias.slice(0, 2).toUpperCase());
  $('.side-user strong').textContent = state.session.alias;
  $('.account span:nth-child(2)').textContent = state.session.alias;
  $('#inicio').hidden = false;
  return true;
}

async function loadPlayerCore() {
  const [profileRes, walletRes, libraryRes, usersRes] = await Promise.allSettled([
    get('profile'),
    get('wallet'),
    get('library'),
    get('users')
  ]);
  if (profileRes.status === 'fulfilled') {
    state.profile = profileRes.value;
  } else {
    state.profile = {oracle: {alias: state.session.alias, name: state.session.alias}};
  }
  if (walletRes.status === 'fulfilled') {
    state.wallet = walletRes.value;
  } else {
    state.wallet = null;
  }
  if (libraryRes.status === 'fulfilled') {
    state.library = libraryRes.value;
  } else {
    state.library = {oracle: [], recent: []};
  }
  if (usersRes.status === 'fulfilled') {
    state.users = usersRes.value;
  } else {
    state.users = [];
  }

  const profile = state.profile.oracle;
  $$('.avatar-initial').forEach(item => item.textContent = profile.alias.slice(0, 2).toUpperCase());
  $('.side-user strong').textContent = profile.name || profile.alias;
  $('.account span:nth-child(2)').textContent = profile.alias;

  const walletChip = $('#walletChip');
  if (walletChip && state.wallet) {
    renderWalletBadge();
    walletChip.style.cursor = 'pointer';
    walletChip.title = 'Ver inventario y mercado';
    walletChip.onclick = showInventoryAndMarket;
  }
  configureChat();
  if (state.games.length) {
    renderGameSelectorPage(state.queue?.game_id || 3, true);
  }
}

function showPreferencesDialog() {
  const social = state.profile?.social || {};
  const oracle = state.profile?.oracle || {};
  const box = element('div', 'stack');

  box.append(
    element('p', 'detail-line', `Alias: ${oracle.alias || state.session.alias} · País: ${oracle.country || 'N/A'}`),
    element('p', 'detail-line', `Privacidad de perfil: ${social.privacy || 'PUBLICO'} · Idioma: ${social.language || 'es'}`),
    element('p', 'help-text', social.bio || 'Perfil de jugador activo.')
  );
  box.append(button('Volver a Cuenta', switchUserDialog, 'link-button'));
  showDialog('Preferencias y perfil', box);
}

async function switchUserDialog() {
  const box = element('div', 'stack');
  if (!state.session.is_admin) {
    const {container, select} = createPaginatedUserSelect(state.users, state.session.user_id);
    box.append(container);
    const switchBtn = button('Cambiar usuario', async () => {
      try {
        await send('session/select', {user_id: Number(select.value)});
        location.reload();
      } catch (error) {
        notify(error.message);
      }
    });
    switchBtn.style.width = '100%';
    switchBtn.style.height = '44px';
    box.append(switchBtn);
    box.append(button('Editar mi usuario', () => openUserFormDialog(state.session.user_id), 'link-button'));
    box.append(button('Recargar saldo en cartera', showTopupDialog, 'link-button'));
    box.append(button('Preferencias y privacidad', showPreferencesDialog, 'link-button'));
    box.append(button('Mis pedidos y reembolsos', showOrders, 'link-button'));
  } else {
    box.append(element('p', 'help-text', 'Sesión iniciada en Modo Administrador.'));
    box.append(button('Reembolsos', () => { closeDialog(); showAdminDashboard(); }, 'link-button'));
    box.append(button('Usuarios y Licencias', () => { closeDialog(); showAdminLicenses(); }, 'link-button'));
    box.append(button('Catálogo y Ofertas', () => { closeDialog(); showAdminOffers(); }, 'link-button'));
    box.append(button('Explorar Tablas Oracle', () => { closeDialog(); showOracleExplorer(); }, 'link-button'));
  }
  box.append(button('Cerrar sesión', async () => {
    await remove('session');
    location.reload();
  }, 'link-button'));
  showDialog('Cuenta', box);
}

// ==========================================
// ADMIN VIEWS
// ==========================================

function showTopupDialog() {
  const box = element('div', 'stack');
  const amountIn = document.createElement('input');
  amountIn.type = 'number';
  amountIn.min = 10;
  amountIn.max = 50000;
  amountIn.step = '0.01';
  amountIn.value = '500';
  box.append(
    element('p', 'help-text', 'Agrega fondos a tu cartera para comprar juegos y artículos en la tienda.'),
    field('Monto a depositar', amountIn),
    button('Depositar en cartera', async () => {
      try {
        await send('wallet/topup', {amount: Number(amountIn.value)});
        state.wallet = await get('wallet');
        renderWalletBadge();
        closeDialog();
        notify(`Saldo actualizado: ${money(state.wallet.balance, state.wallet.currency)}`);
      } catch (error) {
        notify(error.message);
      }
    })
  );
  showDialog('Recargar cartera', box);
}

async function showAdminDashboard() {
  try {
    const refunds = await get('admin/refunds');
    const container = element('div', 'stack');

    const refundPanel = element('section', 'panel page-extra');
    const refundBox = element('div', 'stack');
    refundBox.append(element('h3', '', `Solicitudes de Reembolso en Oracle (${refunds.length})`));

    if (!refunds.length) {
      refundBox.append(element('p', 'empty-feedback', 'No hay solicitudes de reembolso registradas en Oracle.'));
    } else {
      refunds.forEach(req => {
        const card = element('article', 'panel catalog-card');
        const meta = element('div', 'detail-line');
        meta.append(
          element('strong', '', `Reembolso #${req.id} · Pedido #${req.order_id} · Usuario: ${req.alias}`),
          element('span', 'tag', req.status)
        );
        card.append(
          meta,
          element('p', '', `Importe a devolver a cartera: ${money(req.amount, req.currency)} · Motivo: ${req.reason}`)
        );
        if (req.status === 'PENDIENTE') {
          const actions = element('div', 'buy-line');
          actions.append(
            button('Aprobar y devolver saldo', async () => {
              try {
                await send(`admin/refunds/${req.id}`, {status: 'APROBADO'}, 'PATCH');
                notify(`Reembolso #${req.id} aprobado. Saldo devuelto a ${req.alias} en Oracle.`);
                await showAdminDashboard();
              } catch (error) {
                notify(error.message);
              }
            }, 'small-blue'),
            button('Rechazar reembolso', async () => {
              try {
                await send(`admin/refunds/${req.id}`, {status: 'RECHAZADO'}, 'PATCH');
                notify(`Reembolso #${req.id} rechazado.`);
                await showAdminDashboard();
              } catch (error) {
                notify(error.message);
              }
            }, 'link-button')
          );
          card.append(actions);
        }
        refundBox.append(card);
      });
    }
    refundPanel.append(refundBox);
    container.append(refundPanel);
    renderSectionPage('AdminTickets', 'Panel de Administración', 'Gestión de reembolsos en cartera Oracle', container);
  } catch (error) {
    notify(error.message);
  }
}

async function showAdminLicenses() {
  try {
    if (!state.users.length) {
      state.users = await get('users');
    }
    const products = await get('admin/catalog');
    const panel = element('section', 'panel page-extra');
    const box = element('div', 'stack');

    box.append(element('h3', '', 'Alta y Baja (Revocación) de Licencias por Usuario'));
    const {container: userPicker, select: userSelect} = createPaginatedUserSelect(state.users, state.users[0]?.id || 1);

    const pkgSelect = document.createElement('select');
    const pkgPager = element('div', 'pager');
    let pkgPage = 1;
    let availablePackages = [];

    function renderPackagePage(page) {
      pkgPage = page;
      const pageSize = 10;
      const totalPages = Math.max(1, Math.ceil(availablePackages.length / pageSize));
      if (pkgPage > totalPages) pkgPage = totalPages;

      pkgSelect.replaceChildren();
      pkgPager.replaceChildren();

      if (!availablePackages.length) {
        pkgSelect.append(new Option('El usuario ya posee todos los paquetes activos', ''));
        pkgSelect.disabled = true;
        grantBtn.disabled = true;
        return;
      }

      pkgSelect.disabled = false;
      grantBtn.disabled = false;
      const start = (pkgPage - 1) * pageSize;
      availablePackages.slice(start, start + pageSize).forEach(p => {
        pkgSelect.append(new Option(`Paquete #${p.package_id} · ${p.game} (${p.name})`, p.package_id));
      });

      if (totalPages > 1) {
        for (let p = 1; p <= totalPages; p++) {
          let btnClass = 'page-btn';
          if (p === pkgPage) {
            btnClass = 'page-btn active';
          }
          const btn = button(String(p), () => renderPackagePage(p), btnClass);
          pkgPager.append(btn);
        }
      }
    }

    const grantBtn = button('Dar de alta licencia (ACTIVA)', async () => {
      const uid = Number(userSelect.value);
      const pid = Number(pkgSelect.value);
      if (!uid || !pid) return;
      try {
        await send('admin/licenses', {user_id: uid, package_id: pid, action: 'GRANT'});
        notify('Licencia otorgada y activada para el jugador.');
        await loadSelectedUserLicenses(true);
      } catch (error) {
        notify(error.message);
      }
    }, 'small-blue');

    const userLibHost = element('div', 'stack');
    let activeListPage = 1;

    async function loadSelectedUserLicenses(preserveScroll = false) {
      const scrollY = window.scrollY;
      const uid = Number(userSelect.value);
      if (!uid) return;
      userLibHost.replaceChildren(element('p', 'empty-feedback', 'Consultando licencias en Oracle…'));
      try {
        const data = await get(`admin/users/${uid}/licenses`);
        const ownedPkgIds = new Set([
          ...data.oracle.map(x => Number(x.package_id)),
          ...data.granted.map(x => Number(x.package_id))
        ]);

        availablePackages = products.filter(p => !ownedPkgIds.has(Number(p.package_id)));
        renderPackagePage(pkgPage);

        const allActive = [
          ...data.oracle.map(item => ({
            package_id: Number(item.package_id),
            label: `${item.game} · ${item.package_name} (${item.dlc_name}) · Origen: ${item.origin}`
          })),
          ...data.granted.map(item => ({
            package_id: Number(item.package_id),
            label: `${item.game} · ${item.name} (Asignada en sesión)`
          }))
        ];

        const pageSize = 10;
        const totalPages = Math.max(1, Math.ceil(allActive.length / pageSize));
        if (activeListPage > totalPages) activeListPage = totalPages;

        function renderActivePage(page) {
          activeListPage = page;
          userLibHost.replaceChildren();
          userLibHost.append(element('h4', '', `Licencias activas del usuario (${allActive.length})`));

          if (!allActive.length) {
            userLibHost.append(element('p', 'empty-feedback', 'Este usuario no tiene licencias de pago activas.'));
            return;
          }

          const start = (page - 1) * pageSize;
          allActive.slice(start, start + pageSize).forEach(entry => {
            const row = element('div', 'detail-line');
            row.append(
              element('span', '', entry.label),
              button('Revocar licencia', async () => {
                await send('admin/licenses', {user_id: uid, package_id: entry.package_id, action: 'REVOKE'});
                notify('Licencia revocada correctamente.');
                await loadSelectedUserLicenses(true);
              }, 'link-button')
            );
            userLibHost.append(row);
          });

          userLibHost.append(createPager(allActive.length, pageSize, activeListPage, renderActivePage));
        }

        renderActivePage(activeListPage);
        if (preserveScroll) window.scrollTo({top: scrollY});
      } catch (error) {
        userLibHost.replaceChildren(element('p', 'empty-feedback', error.message));
      }
    }

    userSelect.addEventListener('change', () => {
      pkgPage = 1;
      activeListPage = 1;
      loadSelectedUserLicenses(false);
    });

    const pkgBlock = element('div', 'stack');
    pkgBlock.append(field('Paquete / Juego disponible para asignar', pkgSelect), pkgPager);

    box.append(userPicker, pkgBlock, grantBtn, userLibHost);
    panel.append(box);
    renderSectionPage('AdminLicenses', 'Usuarios y Licencias', 'Control de acceso a videojuegos y DLCs', panel);
    await loadSelectedUserLicenses(false);
  } catch (error) {
    notify(error.message);
  }
}

async function showAdminOffers() {
  try {
    const products = await get('admin/catalog');
    const panel = element('section', 'panel page-extra');
    const box = element('div', 'stack');

    box.append(element('h3', '', `Gestión de Ofertas y Descuentos (${products.length} paquetes)`));
    const grid = element('div', 'catalog-grid');

    products.slice(0, 15).forEach(product => {
      const card = element('article', 'catalog-item');
      const discountInput = document.createElement('input');
      discountInput.type = 'number';
      discountInput.min = 0;
      discountInput.max = 100;
      discountInput.value = Number(product.discount_pct || 0);

      card.append(
        element('strong', '', product.name),
        element('p', '', `Juego: ${product.game}`),
        element('p', '', `Precio base: ${money(product.base_price, product.currency)} · Actual: ${money(product.price, product.currency)}`),
        field('Descuento vigente (%)', discountInput),
        button('Aplicar oferta', async () => {
          try {
            await send('admin/promos', {
              package_id: Number(product.package_id),
              discount_pct: Number(discountInput.value)
            });
            notify(`Descuento del ${discountInput.value}% aplicado a ${product.name}.`);
            await showAdminOffers();
          } catch (error) {
            notify(error.message);
          }
        }, 'small-blue')
      );
      grid.append(card);
    });

    box.append(grid);
    panel.append(box);
    renderSectionPage('AdminOffers', 'Catálogo y Ofertas', 'Configuración de campañas de descuento vigentes en tienda', panel);
  } catch (error) {
    notify(error.message);
  }
}

// ==========================================
// PLAYER VIEWS
// ==========================================

function ownedGameIds() {
  const ids = new Set();
  (state.library?.oracle || []).forEach(item => ids.add(Number(item.game_id)));
  (state.library?.recent || []).forEach(item => {
    const match = state.games.find(g => g.name.toLowerCase() === String(item.game || '').toLowerCase());
    if (match) ids.add(Number(match.id));
  });
  return ids;
}

function isGamePlayable(game) {
  if (!game) return false;
  if (game.mode === 'GRATUITO') return true;
  return ownedGameIds().has(Number(game.id));
}

function updateQueueMeta(game, mode = 'COMPETITIVO') {
  const modeEl = $('#queueMode');
  const genreEl = $('#queueGenre');
  const typeEl = $('#queueGameType');
  if (modeEl) modeEl.textContent = mode || 'COMPETITIVO';
  if (genreEl) genreEl.textContent = game?.genre || 'General';
  if (typeEl) {
    if (game?.mode === 'PAGO') {
      typeEl.textContent = 'Licencia de pago';
    } else {
      typeEl.textContent = 'Gratuito';
    }
  }
  if (game) applyGameCover($('#queueGameCover'), game.id, game.name);
}

function renderGameSelectorPage(selectedGameId = null, syncPageFromGame = false) {
  const select = $('#queueGameSelect');
  if (!select || !state.games.length) return;

  const pageSize = 10;
  const totalPages = Math.max(1, Math.ceil(state.games.length / pageSize));
  if (syncPageFromGame && selectedGameId) {
    const idx = state.games.findIndex(g => Number(g.id) === Number(selectedGameId));
    if (idx >= 0) state.gamePage = Math.floor(idx / pageSize) + 1;
  }

  const owned = ownedGameIds();
  select.replaceChildren();
  const start = (state.gamePage - 1) * pageSize;
  const slice = state.games.slice(start, start + pageSize);

  slice.forEach(game => {
    const hasAccess = game.mode === 'GRATUITO' || owned.has(Number(game.id));
    let badge = 'Disponible en Tienda';
    if (hasAccess) {
      badge = 'En biblioteca';
    }
    const opt = new Option(
      `${game.name} (${game.genre}) · ${badge}`,
      game.id,
      false,
      Number(game.id) === Number(selectedGameId)
    );
    select.append(opt);
  });

  if (selectedGameId && slice.some(g => Number(g.id) === Number(selectedGameId))) {
    select.value = String(selectedGameId);
  } else if (slice.length) {
    select.value = String(slice[0].id);
  }

  const visibleGame = state.games.find(g => Number(g.id) === Number(select.value));
  updateQueueMeta(visibleGame);

  let pagerHost = $('#queueGamePager');
  if (!pagerHost) {
    pagerHost = element('div', 'pager');
    pagerHost.id = 'queueGamePager';
    pagerHost.style.justifyContent = 'flex-start';
    pagerHost.style.marginTop = '6px';
    pagerHost.style.marginBottom = '8px';
    select.insertAdjacentElement('afterend', pagerHost);
  }
  pagerHost.replaceChildren();
  if (totalPages > 1) {
    for (let p = 1; p <= totalPages; p++) {
      let btnClass = 'page-btn';
      if (p === state.gamePage) {
        btnClass = 'page-btn active';
      }
      const btn = button(String(p), () => {
        state.gamePage = p;
        renderGameSelectorPage(null, false);
      }, btnClass);
      btn.style.minWidth = '26px';
      btn.style.height = '26px';
      btn.style.fontSize = '11px';
      pagerHost.append(btn);
    }
  }
}

async function loadGames(selectedGameId = null) {
  try {
    state.games = await get('games');
    const select = $('#queueGameSelect');
    if (!select) return;
    renderGameSelectorPage(selectedGameId || 3, true);

    select.onchange = async () => {
      const chosenId = Number(select.value);
      const chosenGame = state.games.find(g => Number(g.id) === chosenId);
      const prevQueue = state.queue;
      if (!isGamePlayable(chosenGame)) {
        const fallbackId = prevQueue?.game_id || 3;
        renderGameSelectorPage(fallbackId, true);
        const fallbackGame = state.games.find(g => Number(g.id) === Number(fallbackId));
        updateQueueMeta(fallbackGame, prevQueue?.mode || 'COMPETITIVO');
        notify(`No tienes "${chosenGame.name}" en tu biblioteca. Adquiérelo en la Tienda para jugar.`);
        await showStore();
        return;
      }
      updateQueueMeta(chosenGame, prevQueue?.mode || 'COMPETITIVO');
      try {
        if (Number(prevQueue?.game_id) !== chosenId) {
          state.queueStartedAt = null;
        }
        const updated = await send('queue', {
          active: prevQueue?.status === 'ACTIVA',
          region: prevQueue?.region || null,
          game_id: chosenId
        });
        applyQueueState(updated);
        await loadPlayers();
        notify(`Juego seleccionado: ${chosenGame.name}.`);
      } catch (error) {
        notify(error.message);
      }
    };
  } catch (error) {
    notify(error.message);
  }
}

function applyQueueState(queue) {
  state.queue = queue;
  const active = queue?.status === 'ACTIVA';
  const countryName = state.profile?.oracle?.country || queue?.region || 'AUTO';
  const regionCode = queue?.region || 'AUTO';

  if (state.games.length) {
    renderGameSelectorPage(queue?.game_id || 3, true);
  }

  const activeGame = state.games.find(g => Number(g.id) === Number(queue?.game_id || 3));
  updateQueueMeta(activeGame, queue?.mode || 'COMPETITIVO');

  if (active) {
    $('#queueState').textContent = 'En cola…';
    $('#queueLabel').textContent = 'BUSCANDO PARTIDA';
  } else {
    $('#queueState').textContent = 'Búsqueda pausada';
    $('#queueLabel').textContent = 'COLA PAUSADA';
  }
  $('.region-pill .flag').textContent = regionCode;
  $('.region-pill span:nth-child(2)').textContent = countryName;
  $('.region-pill .latency').lastChild.textContent = `${queue?.estimated_ping ?? '—'} ms`;

  const action = $('#queueActionLabel');
  const wheel = $('#queueBtn');
  let queueText = 'Iniciar partida';
  if (active) {
    queueText = 'Pausar búsqueda';
  }
  if (action) {
    action.textContent = queueText;
  }
  if (wheel) {
    wheel.classList.toggle('searching', active);
    wheel.title = queueText;
    wheel.setAttribute('aria-label', wheel.title);
    const icon = $('use', wheel);
    if (icon) {
      if (active) {
        icon.setAttribute('href', '#i-pause');
      } else {
        icon.setAttribute('href', '#i-play');
      }
    }
  }
  updateQueueTimer(active);
  return queue;
}

async function loadQueue() {
  const queue = await get('queue');
  if (!state.games.length) {
    await loadGames(queue?.game_id || 3);
  }
  return applyQueueState(queue);
}

function updateQueueTimer(active) {
  clearInterval(state.queueTimer);
  if (!active) {
    state.queueStartedAt = null;
    $('#timer').textContent = '00:00';
    return;
  }
  if (!state.queueStartedAt) {
    state.queueStartedAt = Date.now();
  }
  const paint = () => {
    const elapsed = Math.max(0, Math.floor((Date.now() - state.queueStartedAt) / 1000));
    $('#timer').textContent = `${String(Math.floor(elapsed / 60)).padStart(2, '0')}:${String(elapsed % 60).padStart(2, '0')}`;
  };
  paint();
  state.queueTimer = setInterval(paint, 1000);
}

async function toggleQueue() {
  try {
    const queue = state.queue || await get('queue');
    const isActive = queue?.status === 'ACTIVA';
    const gameId = isActive ? Number(queue?.game_id || 3) : Number($('#queueGameSelect')?.value || queue?.game_id || 3);
    const chosenGame = state.games.find(g => Number(g.id) === gameId);
    if (!isActive && chosenGame && !isGamePlayable(chosenGame)) {
      notify(`Debes tener "${chosenGame.name}" en tu biblioteca para iniciar partida.`);
      await showStore();
      return;
    }
    const updated = await send('queue', {
      active: !isActive,
      region: queue?.region || null,
      game_id: gameId
    });
    applyQueueState(updated);
    await loadPlayers();
  } catch (error) {
    notify(error.message);
  }
}

function drawPlayers(players, host = $('#playersList')) {
  host.replaceChildren();
  if (!players.length) {
    host.append(element('p', 'empty-feedback', 'No hay jugadores compatibles con la cola actual.'));
    return;
  }
  for (const player of players) {
    const row = element('div', 'player-row');
    row.dataset.name = player.alias.toLowerCase();
    const identity = element('div', 'player-cell');
    const avatar = element('span', 'online-avatar');
    if (avatarSources[player.alias.toLowerCase()]) {
      const image = document.createElement('img');
      image.className = 'player-avatar';
      image.src = avatarSources[player.alias.toLowerCase()];
      avatar.append(image);
    } else {
      avatar.textContent = player.alias.slice(0, 2).toUpperCase();
    }
    identity.append(avatar, element('span', 'player-name', player.alias));
    if (player.friend) identity.append(element('span', 'friend', 'Amigo'));
    row.append(
      identity,
      element('div', 'number', `${player.level ?? '—'}`),
      element('div', 'number', `${player.achievements ?? 0}`),
      element('div', 'number ping', `${player.estimated_ping ?? '—'} ms`)
    );

    let inviteText = 'Invitar';
    let inviteClass = 'invite';
    if (player.invited) {
      inviteText = 'Invitado';
      inviteClass = 'invite sent';
    }
    const inviteBtn = button(inviteText, async event => {
      const btn = event.currentTarget;
      btn.disabled = true;
      try {
        const active = !player.invited;
        await send('invitations', {recipient_id: player.id, active});
        player.invited = active;
        if (active) {
          btn.textContent = 'Invitado';
          notify('Invitación enviada.');
        } else {
          btn.textContent = 'Invitar';
          notify('Invitación cancelada.');
        }
        btn.classList.toggle('sent', active);
      } catch (error) {
        notify(error.message);
      } finally {
        btn.disabled = false;
      }
    }, inviteClass);

    row.append(inviteBtn);
    host.append(row);
  }
}

async function loadPlayers() {
  try {
    state.players = await get('players');
    drawPlayers(state.players.slice(0, 5));
  } catch (error) {
    state.players = [];
    $('#playersList').replaceChildren(element('p', 'empty-feedback', error.message));
  }
}

async function showAllPlayers() {
  await loadPlayers();
  const pageSize = 10;
  let currentPage = 1;

  const panel = element('section', 'panel players');
  const head = element('div', 'section-heading');
  head.append(element('h3', '', `Todos los jugadores compatibles (${state.players.length})`));
  head.append(button('Volver al inicio', () => showDashboard(false), 'link-button'));

  const table = element('div', 'players-table');
  const thead = element('div', 'table-head');
  thead.innerHTML = '<div>Jugador</div><div>Nivel</div><div>Logros</div><div>Ping</div><div></div>';
  const list = element('div', '');
  const pagerHost = element('div', '');

  function renderPlayersPage(page) {
    currentPage = page;
    const start = (page - 1) * pageSize;
    drawPlayers(state.players.slice(start, start + pageSize), list);
    pagerHost.replaceChildren(createPager(state.players.length, pageSize, currentPage, renderPlayersPage));
  }

  table.append(thead, list);
  panel.append(head, table, pagerHost);
  renderPlayersPage(1);
  renderSectionPage('Matchmaking', 'Jugadores compatibles', 'Emparejamiento en tiempo real según tu región, juego y nivel', panel);
}

async function loadStore() {
  state.products = await get('store');
  const featured = state.products[0];
  if (!featured) return;
  const owned = ownedPackageIds().has(Number(featured.package_id));
  applyGameCover($('#featuredGameCover'), featured.game_id, featured.game);
  $('.shop-copy h4').textContent = featured.name;
  $('.shop-copy p').textContent = `${featured.game} · ${featured.description}`;
  let priceLabel = money(featured.price, featured.currency);
  if (owned) {
    priceLabel = 'En biblioteca';
  } else if (featured.discount_pct > 0) {
    priceLabel = `${money(featured.price, featured.currency)} (-${featured.discount_pct}%)`;
  }
  $('.buy-line strong').textContent = priceLabel;
  $('#cartBtn').disabled = false;
  if (owned) {
    $('#cartBtn').title = 'Ver en Mi Biblioteca';
  } else {
    $('#cartBtn').title = 'Agregar al carrito';
  }
  $('#cartBtn').onclick = async () => {
    if (ownedPackageIds().has(Number(featured.package_id))) {
      await showLibrary();
      return;
    }
    try {
      await send('cart/items', {package_id: featured.package_id, quantity: 1}, 'PUT');
      notify('Producto agregado al carrito.');
    } catch (error) {
      notify(error.message);
    }
  };
}

async function showStore() {
  try {
    const [products, lib] = await Promise.all([get('store'), get('library')]);
    state.products = products;
    state.library = lib;
    const ownedSet = ownedPackageIds();
    const pageSize = 10;
    let currentPage = 1;

    const wrapper = element('div', 'stack');
    const topBar = element('div', 'section-heading');
    topBar.append(
      element('h3', '', `Catálogo disponible (${state.products.length} paquetes/DLCs)`),
      button('Ver carrito y pagar', showCart)
    );

    const grid = element('div', 'catalog-grid');
    const pagerHost = element('div', '');

    function renderStorePage(page) {
      currentPage = page;
      grid.replaceChildren();
      const start = (page - 1) * pageSize;
      state.products.slice(start, start + pageSize).forEach(product => {
        const isOwned = ownedSet.has(Number(product.package_id));
        const card = element('article', 'catalog-item');
        const cover = document.createElement('img');
        cover.className = 'card-cover';
        applyGameCover(cover, product.game_id, product.game);

        let priceText = money(product.price, product.currency);
        if (isOwned) {
          priceText = 'En tu biblioteca';
        } else if (product.discount_pct > 0) {
          priceText = `${money(product.price, product.currency)} (${product.discount_pct}% DTO)`;
        }

        let actionBtn;
        if (isOwned) {
          actionBtn = button('Abrir biblioteca', showLibrary, 'invite sent');
        } else {
          actionBtn = button('Agregar al carrito', async () => {
            try {
              await send('cart/items', {package_id: product.package_id, quantity: 1}, 'PUT');
              notify('Producto agregado al carrito.');
            } catch (error) {
              notify(error.message);
            }
          }, 'small-blue');
        }
        actionBtn.style.width = '100%';

        card.append(
          cover,
          element('strong', '', product.name),
          element('p', '', `Juego: ${product.game}`),
          element('p', '', product.description),
          element('div', 'price', priceText),
          actionBtn
        );
        grid.append(card);
      });
      pagerHost.replaceChildren(createPager(state.products.length, pageSize, currentPage, renderStorePage));
    }

    wrapper.append(topBar, grid, pagerHost);
    renderStorePage(1);
    renderSectionPage('Tienda', 'Tienda MeiMei', 'Juegos, paquetes, DLCs y ofertas vigentes', wrapper);
  } catch (error) {
    notify(error.message);
  }
}

async function showCart() {
  try {
    const [cart, currentWallet] = await Promise.all([get('cart'), get('wallet')]);
    state.wallet = currentWallet;
    renderWalletBadge();

    const box = lines(cart.items, item => {
      const row = element('div', 'detail-line');
      row.append(element('span', '', `${item.name} × ${item.quantity}`), element('strong', '', money(item.subtotal, item.currency)));
      row.append(button('Quitar', async () => {
        await remove(`cart/items/${item.package_id}`);
        await showCart();
      }, 'link-button'));
      return row;
    });
    box.append(element('h3', '', `Total: ${money(cart.total, cart.currency)}`));
    if (cart.items.length) {
      const methodSelect = document.createElement('select');
      let walletBalanceTxt = '';
      if (state.wallet) {
        walletBalanceTxt = ` (${money(state.wallet.balance, state.wallet.currency)} disponibles)`;
      }
      methodSelect.append(new Option(`Saldo de Cartera MeiMei${walletBalanceTxt}`, 'wallet'));
      methodSelect.append(new Option('Tarjeta de crédito / débito', 'card'));
      box.append(field('Método de pago', methodSelect));

      box.append(button('Confirmar pago', async () => {
        try {
          const order = await send('checkout', {payment_method: methodSelect.value, accept_simulation: true});
          state.wallet = await get('wallet');
          renderWalletBadge();
          state.library = await get('library');
          renderGameSelectorPage(Number($('#queueGameSelect')?.value || 3), false);
          closeDialog();
          notify(`Pago aprobado (${order.payment_method}) · Saldo actual: ${money(state.wallet.balance, state.wallet.currency)}`);
          await showLibrary();
        } catch (error) {
          notify(error.message);
        }
      }));
    }
    showDialog('Carrito', box);
  } catch (error) {
    notify(error.message);
  }
}

async function showLibrary() {
  try {
    state.library = await get('library');
    if (!state.games.length) {
      state.games = await get('games');
    }

    const panel = element('section', 'panel page-extra');
    const box = element('div', 'stack');

    const ownedNames = new Set([
      ...state.library.oracle.map(x => String(x.game || '').toLowerCase()),
      ...state.library.recent.map(x => String(x.game || '').toLowerCase())
    ]);

    const freeGames = state.games.filter(
      g => g.mode === 'GRATUITO' && !ownedNames.has(String(g.name || '').toLowerCase())
    );
    const totalOwned = state.library.oracle.length + state.library.recent.length + freeGames.length;

    const topBar = element('div', 'section-heading');
    topBar.append(
      element('h3', '', `Mis Juegos, Licencias y DLCs (${totalOwned})`),
      button('Explorar Tienda', showStore, 'small-blue')
    );
    box.append(topBar);

    const grid = element('div', 'catalog-grid');
    state.library.oracle.forEach(item => {
      const card = element('article', 'catalog-item');
      const cover = document.createElement('img');
      cover.className = 'card-cover';
      applyGameCover(cover, item.game_id, item.game);

      card.append(
        cover,
        element('strong', '', item.game),
        element('p', '', `Paquete: ${item.package_name}`),
        element('p', '', `Contenido: ${item.dlc_name}`),
        element('span', 'tag', `Licencia ${item.origin} · ${item.status}`),
        button('Jugar en Matchmaking', async () => {
          await send('queue', {active: true, game_id: Number(item.game_id)});
          showDashboard(true);
          await loadQueue();
          await loadPlayers();
        }, 'small-blue')
      );
      grid.append(card);
    });

    state.library.recent.forEach(item => {
      const matchedGame = state.games.find(g => g.name.toLowerCase() === String(item.game || '').toLowerCase());
      const card = element('article', 'catalog-item');
      const cover = document.createElement('img');
      cover.className = 'card-cover';
      applyGameCover(cover, matchedGame?.id || 1, item.game);

      card.append(
        cover,
        element('strong', '', item.game),
        element('p', '', `Paquete: ${item.name}`),
        element('span', 'tag', `Adquirido · Pedido #${item.order_id}`),
        button('Ir a Matchmaking', async () => {
          if (matchedGame) {
            await send('queue', {active: true, game_id: Number(matchedGame.id)});
          }
          showDashboard(true);
          await loadQueue();
          await loadPlayers();
        }, 'small-blue')
      );
      grid.append(card);
    });

    freeGames.forEach(game => {
      const card = element('article', 'catalog-item');
      const cover = document.createElement('img');
      cover.className = 'card-cover';
      applyGameCover(cover, game.id, game.name);

      card.append(
        cover,
        element('strong', '', game.name),
        element('p', '', `Género: ${game.genre}`),
        element('span', 'tag', 'Gratuito · Listo para jugar'),
        button('Jugar en Matchmaking', async () => {
          await send('queue', {active: true, game_id: Number(game.id)});
          showDashboard(true);
          await loadQueue();
          await loadPlayers();
        }, 'small-blue')
      );
      grid.append(card);
    });

    box.append(grid);
    panel.append(box);
    renderSectionPage('Biblioteca', 'Mi Biblioteca', 'Juegos base, paquetes, DLCs y licencias activas', panel);
  } catch (error) {
    notify(error.message);
  }
}

async function showInventoryAndMarket() {
  try {
    const data = await get('inventory');
    const panel = element('section', 'panel page-extra');
    const box = element('div', 'stack');

    box.append(element('h3', '', `Mi Inventario de Objetos (${data.items.length})`));
    if (!data.items.length) {
      box.append(element('p', 'empty-feedback', 'No tienes objetos registrados en tu inventario.'));
    } else {
      const invGrid = element('div', 'catalog-grid');
      data.items.forEach(item => {
        const card = element('article', 'catalog-item');
        let tag = 'Ligado a cuenta';
        if (item.tradable === 'S') {
          tag = 'Negociable en Mercado';
        }
        card.append(
          element('strong', '', item.item_name),
          element('p', '', `Juego: ${item.game}`),
          element('span', 'tag', tag)
        );
        invGrid.append(card);
      });
      box.append(invGrid);
    }

    box.append(element('h3', '', `Mercado de Anuncios Activos (${data.market.length})`));
    if (!data.market.length) {
      box.append(element('p', 'empty-feedback', 'No hay anuncios activos en el mercado.'));
    } else {
      const mktGrid = element('div', 'catalog-grid');
      data.market.forEach(listing => {
        const card = element('article', 'catalog-item');
        card.append(
          element('strong', '', listing.item_name),
          element('p', '', `Juego: ${listing.game} · Vendedor: ${listing.seller}`),
          element('div', 'price', money(listing.price, listing.currency))
        );
        mktGrid.append(card);
      });
      box.append(mktGrid);
    }

    panel.append(box);
    renderSectionPage('Inventario', 'Inventario y Mercado P2P', 'Objetos propios y anuncios activos de la comunidad', panel);
  } catch (error) {
    notify(error.message);
  }
}

function openRefundForm(order, source = 'ORACLE') {
  const box = element('div', 'stack');
  box.append(element('p', 'help-text', `Pedido #${order.id} · Monto: ${money(order.total, order.currency)}. La resolución será revisada por el administrador.`));

  const reasonSelect = document.createElement('select');
  [
    'Falla técnica o incompatibilidad de hardware',
    'Compra realizada por error',
    'Contenido adicional no recibido',
    'Rendimiento deficiente en el equipo'
  ].forEach(r => reasonSelect.append(new Option(r, r)));

  box.append(field('Motivo de reembolso', reasonSelect));
  box.append(button('Enviar solicitud de reembolso', async () => {
    try {
      await send('refunds', {
        order_id: Number(order.id),
        reason: reasonSelect.value
      });
      notify('Solicitud de reembolso enviada.');
      await showOrders();
    } catch (error) {
      notify(error.message);
    }
  }));
  box.append(button('Volver a pedidos', showOrders, 'link-button'));
  showDialog('Solicitar reembolso', box);
}

async function showOrders() {
  try {
    const data = await get('orders');
    const box = element('div', 'stack');

    box.append(element('h4', '', `Historial de pedidos (${data.oracle.length})`));
    if (!data.oracle.length) {
      box.append(element('p', 'empty-feedback', 'Todavía no tienes pedidos.'));
    } else {
      data.oracle.forEach(order => {
        const row = element('div', 'detail-line');
        let refundTxt = '';
        if (Number(order.refunded_amount) > 0) {
          refundTxt = ` · Reembolso ${order.refund_status}: ${money(order.refunded_amount, order.currency)} (${order.refund_reason || 'Sin motivo'})`;
        }
        row.append(element(
          'span',
          '',
          `Pedido #${order.id} · ${order.status} · ${money(order.total, order.currency)} · Pago: ${order.payment_method || 'N/A'} (${order.payment_status || 'PENDIENTE'})${refundTxt}`
        ));
        if (order.status === 'PAGADO' && Number(order.refunded_amount) === 0) {
          row.append(button('Solicitar reembolso', () => openRefundForm(order, 'ORACLE'), 'link-button'));
        }
        box.append(row);
      });
    }

    if (data.refund_requests && data.refund_requests.length) {
      box.append(element('h4', '', `Solicitudes de reembolso enviadas (${data.refund_requests.length})`));
      data.refund_requests.forEach(req => {
        box.append(element(
          'p',
          'detail-line',
          `Solicitud #${req.id} · Pedido #${req.order_id} · ${money(req.amount, req.currency)} · Estado: ${req.status} (${req.reason})`
        ));
      });
    }

    showDialog('Mis pedidos, pagos y reembolsos', box);
  } catch (error) {
    notify(error.message);
  }
}

async function loadClans() {
  const clans = await get('clans');
  const host = $('#clanes');
  $$('.clan-row, .empty-feedback', host).forEach(item => item.remove());
  if (!clans.length) {
    host.append(element('p', 'empty-feedback', 'No perteneces a ningún clan todavía.'));
    return clans;
  }
  clans.slice(0, 3).forEach(clan => {
    const row = button('', async () => {
      try {
        const members = await get(`clans/${clan.id}`);
        showDialog(clan.name, lines(members, member => element('p', 'detail-line', `${member.alias} · ${member.role}`)));
      } catch (error) {
        notify(error.message);
      }
    }, 'clan-row');
    row.append(element('span', 'clan-symbol', 'ϟ'), element('span', 'clan-copy', `${clan.name} · ${clan.members} miembros`));
    host.append(row);
  });
  return clans;
}

async function showClans() {
  try {
    const clans = await loadClans();
    const pageSize = 10;
    let currentPage = 1;

    const panel = element('section', 'panel page-extra');
    panel.append(element('h3', '', `Clanes registrados (${clans.length})`));
    const listHost = element('div', '');
    const pagerHost = element('div', '');

    function renderClansPage(page) {
      currentPage = page;
      const start = (page - 1) * pageSize;
      const slice = clans.slice(start, start + pageSize);
      listHost.replaceChildren(lines(slice, clan => {
        const row = element('div', 'detail-line');
        row.append(element('span', '', `${clan.name} · ${clan.members} miembros`));
        row.append(button('Ver miembros', async () => {
          try {
            const members = await get(`clans/${clan.id}`);
            showDialog(clan.name, lines(members, member => element('p', 'detail-line', `${member.alias} · ${member.role}`)));
          } catch (error) {
            notify(error.message);
          }
        }));
        return row;
      }));
      pagerHost.replaceChildren(createPager(clans.length, pageSize, currentPage, renderClansPage));
    }

    panel.append(listHost, pagerHost);
    renderClansPage(1);
    renderSectionPage('Clanes', 'Clanes', 'Comunidades y roles', panel);
  } catch (error) {
    notify(error.message);
  }
}

async function loadMessages() {
  const records = await get('messages');
  const host = $('#messages');
  host.replaceChildren();
  if (!records.length) {
    host.append(element('p', 'empty-feedback', 'Aún no tienes mensajes directos.'));
    return;
  }
  records.forEach(message => {
    const row = element('div', 'message');
    row.append(element('span', 'chat-avatar initial', message.author.slice(0, 2).toUpperCase()));
    const body = element('div', 'chat-body');
    const target = element('small', '', `Para ${message.recipient || 'usuario'}`);
    target.style.display = 'block';
    target.style.color = '#7f91aa';
    target.style.fontSize = '11px';
    target.style.marginBottom = '2px';

    body.append(
      element('strong', '', message.author),
      target,
      element('p', '', message.content)
    );
    row.append(body);
    host.append(row);
  });
}

async function showCommunity() {
  try {
    const posts = await get('feed');
    const panel = element('section', 'panel page-extra');
    const form = element('div', 'feed-form');
    const content = document.createElement('textarea');
    content.maxLength = 500;
    content.rows = 3;
    content.placeholder = 'Comparte una actualización o busca escuadrón...';
    form.append(content, button('Publicar', async () => {
      if (!content.value.trim()) return notify('Escribe un mensaje antes de publicar.');
      try {
        await send('feed', {content: content.value});
        notify('Publicación creada.');
        await showCommunity();
      } catch (error) {
        notify(error.message);
      }
    }));

    const feedList = element('div', '');
    posts.forEach(post => {
      const item = element('article', 'feed-post');
      const header = element('div', 'detail-line');
      header.style.borderBottom = 'none';
      header.style.padding = '0';
      let postTitle = post.author;
      if (post.game) {
        postTitle = `${post.author} · ${post.game}`;
      }
      let heart = '♡';
      let likeClass = 'small-blue';
      if (post.liked) {
        heart = '♥';
        likeClass = 'invite sent';
      }
      header.append(
        element('strong', '', postTitle),
        button(`${heart} Me gusta (${post.likes ?? 0})`, async () => {
          try {
            await send(`feed/${post.id}/react`, {});
            await showCommunity();
          } catch (error) {
            notify(error.message);
          }
        }, likeClass)
      );
      item.append(header, element('p', '', post.content));
      feedList.append(item);
    });

    panel.append(element('h3', '', 'Muro de la comunidad'), form, feedList);
    renderSectionPage('Comunidad', 'Comunidad', 'Publicaciones y reacciones sociales', panel);
  } catch (error) {
    notify(error.message);
  }
}

async function configureChat() {
  const form = $('#chatForm');
  const recipients = document.createElement('select');
  recipients.id = 'chatRecipient';
  recipients.setAttribute('aria-label', 'Destinatario');
  state.users.filter(user => user.id !== state.session.user_id).forEach(user => {
    recipients.append(new Option(user.alias, user.id));
  });
  form.insertBefore(recipients, $('#chatInput'));
  form.addEventListener('submit', async event => {
    event.preventDefault();
    const input = $('#chatInput');
    try {
      await send('messages', {recipient_id: Number(recipients.value), content: input.value});
      input.value = '';
      await loadMessages();
    } catch (error) {
      notify(error.message);
    }
  });
}

async function loadProgress() {
  const progress = await get('progress');
  $('.stats .stat:first-child strong').textContent = `${progress.hours || 0} hrs`;
  $('.stats .stat:nth-child(2) strong').textContent = `${progress.obtained || 0} / ${progress.total || 0}`;
  $('.cloud code').textContent = progress.cloud_path || 'Sincronizado en la nube';

  const card = $('#progreso');
  $$('.recent-matches-box', card).forEach(el => el.remove());
  if (progress.matches && progress.matches.length) {
    const box = element('div', 'recent-matches-box');
    box.style.marginTop = '16px';
    box.style.paddingTop = '12px';
    box.style.borderTop = '1px solid #263246';
    box.append(element('p', 'eyebrow', 'PARTIDAS RECIENTES'));
    progress.matches.slice(0, 3).forEach(match => {
      box.append(element('p', 'detail-line', `${match.game} · ${match.mode} (${match.status})`));
    });
    card.append(box);
  }
}

function updateNotificationBadge(count) {
  const badge = $('#notificationBadge');
  const bell = $('#notificationBtn');
  if (!badge || !bell) return;
  if (count > 99) {
    badge.textContent = '99+';
  } else {
    badge.textContent = String(count);
  }
  badge.hidden = count === 0;
  if (count > 0) {
    bell.setAttribute('aria-label', `Notificaciones: ${count} invitaciones pendientes`);
  } else {
    bell.setAttribute('aria-label', 'Notificaciones: sin invitaciones pendientes');
  }
}

let notificationLoading = false;
async function refreshNotifications() {
  if (notificationLoading || !state.session || state.session.is_admin || document.hidden) return;
  notificationLoading = true;
  try {
    const invitations = await get('invitations');
    updateNotificationBadge(invitations.length);
  } catch {
    // Do not keep displaying a stale count when the session or connection fails.
    updateNotificationBadge(0);
    $('#notificationBtn')?.setAttribute('aria-label', 'Notificaciones: no se pudo actualizar');
  } finally { notificationLoading = false; }
}

async function showFriends() {
  try {
    const [friends, invitations, sentInvitations] = await Promise.all([get('friends'), get('invitations'), get('invitations/sent')]);
    updateNotificationBadge(invitations.length);
    const box = element('div', 'stack');
    box.append(element('h4', '', 'Amigos'));
    const redAction = (label, action) => {
      const control = button(label, async () => {
        control.disabled = true;
        try {
          await action();
          await showFriends();
        } catch (error) {
          notify(error.message);
        } finally {
          control.disabled = false;
        }
      });
      control.style.background = '#b91c1c';
      control.style.color = '#ffffff';
      control.style.border = '1px solid #b91c1c';
      return control;
    };
    box.append(lines(friends, friend => {
      const row = element('div', 'detail-line');
      row.append(element('span', '', `${friend.alias} · ${friend.region}`));
      row.append(redAction('Eliminar amistad', async () => {
        if (!window.confirm(`¿Eliminar tu amistad con ${friend.alias}?`)) return;
        await remove(`friends/${friend.id}`);
        state.players.forEach(player => {
          if (Number(player.id) === Number(friend.id)) {
            player.friend = false;
            player.invited = false;
          }
        });
        if ($('#playersList')) drawPlayers(state.players.slice(0, 5));
        notify('Amistad eliminada.');
      }));
      return row;
    }));
    box.append(element('h4', '', 'Invitaciones recibidas'));
    box.append(lines(invitations, invite => {
      const row = element('div', 'detail-line');
      row.append(element('span', '', `${invite.alias} · ${invite.status}`));
      if (invite.status === 'PENDIENTE') {
        row.append(button('Aceptar', async () => {
          try {
            await send('invitations/respond', {sender_id: invite.id, accept: true});
            await loadPlayers();
            await showFriends();
          } catch (error) { notify(error.message); }
        }));
        row.append(redAction('Rechazar', async () => {
          await send('invitations/respond', {sender_id: invite.id, accept: false});
          notify('Invitación rechazada.');
        }));
      }
      return row;
    }));
    box.append(element('h4', '', 'Invitaciones enviadas'));
    box.append(lines(sentInvitations, invite => {
      const row = element('div', 'detail-line');
      row.append(element('span', '', invite.alias));
      row.append(redAction('Cancelar invitación', async () => {
        await send('invitations', {recipient_id: invite.id, active: false});
        await loadPlayers();
        notify('Invitación cancelada.');
      }));
      return row;
    }));
    showDialog('Amigos e invitaciones', box);
  } catch (error) {
    notify(error.message);
  }
}

async function showOracleExplorer() {
  try {
    const objects = await get('admin/oracle/objects');
    const panel = element('section', 'panel page-extra');
    const box = element('div', 'stack');

    const topBar = element('div', 'section-heading');
    topBar.append(
      element('h3', '', `Explorador de Esquema Oracle (${objects.tables.length} tablas · ${objects.views.length} vistas)`),
      button('Volver al Panel Admin', showAdminDashboard, 'link-button')
    );

    const select = document.createElement('select');
    const groupViews = document.createElement('optgroup');
    groupViews.label = 'Vistas Analíticas';
    objects.views.forEach(name => groupViews.append(new Option(name, name)));

    const groupMain = document.createElement('optgroup');
    groupMain.label = 'Tablas Principales';
    objects.tables.filter(t => !t.endsWith('_H')).forEach(name => groupMain.append(new Option(name, name)));

    const groupHist = document.createElement('optgroup');
    groupHist.label = 'Tablas Históricas (_H)';
    objects.tables.filter(t => t.endsWith('_H')).forEach(name => groupHist.append(new Option(name, name)));

    select.append(groupViews, groupMain, groupHist);

    const tableContainer = element('div', 'stack');
    const pagerHost = element('div', '');

    async function loadSelectedObject(objectName) {
      tableContainer.replaceChildren(element('p', 'empty-feedback', `Consultando ${objectName} en Oracle…`));
      pagerHost.replaceChildren();
      try {
        const data = await get(`admin/oracle/objects/${objectName}`);
        const pageSize = 10;
        let currentPage = 1;

        function renderRows(page) {
          currentPage = page;
          tableContainer.replaceChildren();
          if (!data.rows.length) {
            tableContainer.append(element('p', 'empty-feedback', 'La tabla o vista no contiene registros.'));
            pagerHost.replaceChildren();
            return;
          }

          const scrollBox = document.createElement('div');
          scrollBox.style.overflowX = 'auto';
          scrollBox.style.border = '1px solid #243044';
          scrollBox.style.borderRadius = '8px';

          const table = document.createElement('table');
          table.style.width = '100%';
          table.style.borderCollapse = 'collapse';
          table.style.fontSize = '13px';

          const thead = document.createElement('thead');
          thead.style.background = '#192330';
          const headRow = document.createElement('tr');
          data.columns.forEach(col => {
            const th = document.createElement('th');
            th.textContent = col.toUpperCase();
            th.style.padding = '10px 12px';
            th.style.textAlign = 'left';
            th.style.color = '#a3b1c8';
            th.style.whiteSpace = 'nowrap';
            headRow.append(th);
          });
          thead.append(headRow);

          const tbody = document.createElement('tbody');
          const start = (page - 1) * pageSize;
          data.rows.slice(start, start + pageSize).forEach((row, idx) => {
            const tr = document.createElement('tr');
            if (idx % 2 === 0) {
              tr.style.background = '#111a25';
            } else {
              tr.style.background = '#131d29';
            }
            tr.style.borderTop = '1px solid #263143';
            data.columns.forEach(col => {
              const td = document.createElement('td');
              td.textContent = row[col] ?? 'NULL';
              td.style.padding = '9px 12px';
              td.style.whiteSpace = 'nowrap';
              if (row[col] === null) {
                td.style.color = '#6e819f';
              } else {
                td.style.color = '#e3e9f5';
              }
              tr.append(td);
            });
            tbody.append(tr);
          });

          table.append(thead, tbody);
          scrollBox.append(table);
          tableContainer.append(
            element('p', 'help-text', `Mostrando ${data.rows.length} registros totales en ${data.name}`),
            scrollBox
          );
          pagerHost.replaceChildren(createPager(data.rows.length, pageSize, currentPage, renderRows));
        }

        renderRows(1);
      } catch (error) {
        tableContainer.replaceChildren(element('p', 'empty-feedback', error.message));
      }
    }

    select.addEventListener('change', () => loadSelectedObject(select.value));
    box.append(topBar, field('Selecciona una vista o tabla de Oracle', select), tableContainer, pagerHost);
    panel.append(box);
    renderSectionPage('AdminOracle', 'Explorador Oracle', 'Consulta directa de tablas principales, históricas y vistas analíticas', panel);

    if (select.value) await loadSelectedObject(select.value);
  } catch (error) {
    notify(error.message);
  }
}

async function showSupport() {
  if (state.session?.is_admin) {
    await showAdminDashboard();
    return;
  }
  const panel = element('section', 'panel page-extra');
  const box = element('div', 'stack');
  box.append(
    element('h3', '', 'Centro de Ayuda y Reembolsos'),
    element('p', 'help-text', 'Consulta el estado de tus pedidos, solicita reembolsos o recarga tu cartera.'),
    button('Mis pedidos y solicitar reembolso', showOrders, 'small-blue'),
    button('Recargar saldo en cartera', showTopupDialog, 'link-button'),
    button('Acceso administrativo', showAdminLogin, 'link-button')
  );
  panel.append(box);
  renderSectionPage('Soporte', 'Soporte y Reembolsos', 'Gestión de pedidos, cartera y reembolsos', panel);
}

function showAdminLogin() {
  const box = element('div', 'stack');
  const password = document.createElement('input');
  password.type = 'password';
  password.minLength = 10;
  password.autocomplete = 'current-password';
  box.append(field('Contraseña administrativa (mínimo 10 caracteres)', password));
  box.append(button('Entrar', async () => {
    try {
      await send('admin/login', {password: password.value});
      location.reload();
    } catch (error) {
      notify(error.message);
    }
  }));
  showDialog('Administración', box);
}

function wireNavigation() {
  if (!state.session?.is_admin) {
    const actions = {
      Inicio: () => showDashboard(false),
      Matchmaking: () => showDashboard(true),
      Biblioteca: showLibrary,
      Inventario: showInventoryAndMarket,
      Tienda: showStore,
      Clanes: showClans,
      Comunidad: showCommunity,
      Soporte: showSupport
    };

    $$('.nav-link').forEach(item => item.addEventListener('click', () => {
      const action = actions[item.dataset.section];
      if (action) action();
    }));

    $('#allPlayers')?.addEventListener('click', showAllPlayers);
    $$('[data-action="Tienda"]').forEach(item => item.addEventListener('click', showStore));
    $$('[data-action="Clanes"]').forEach(item => item.addEventListener('click', showClans));
    $('#notificationBtn').addEventListener('click', showFriends);

    const queueAction = button('Iniciar partida', toggleQueue, 'small-blue queue-action');
    queueAction.id = 'queueActionLabel';
    $('.queue-status').append(queueAction);
    $('#queueBtn').addEventListener('click', toggleQueue);

    $('#searchInput').addEventListener('input', event => {
      if ($('#inicio').hidden) {
        showDashboard(false);
      }
      const term = event.target.value.trim().toLowerCase();
      const filtered = state.players.filter(player => player.alias.toLowerCase().includes(term));
      if (term) {
        drawPlayers(filtered);
      } else {
        drawPlayers(state.players.slice(0, 5));
      }
    });
  }

  $('.brand')?.addEventListener('click', event => {
    event.preventDefault();
    if (state.session?.is_admin) {
      showAdminDashboard();
    } else {
      showDashboard(false);
    }
  });

  $('#accountBtn').addEventListener('click', switchUserDialog);
  $('.side-user').addEventListener('click', switchUserDialog);
  $('#settingsBtn').addEventListener('click', event => {
    event.stopPropagation();
    switchUserDialog();
  });

  $('#menuBtn').addEventListener('click', () => $('#sidebar').classList.toggle('open'));
  $('#mobileShadow').addEventListener('click', () => $('#sidebar').classList.remove('open'));
}

async function boot() {
  try {
    $('#dialogClose').addEventListener('click', closeDialog);
    $('#detailDialog').addEventListener('cancel', event => {
      if ($('#detailDialog').dataset.locked === 'true') {
        event.preventDefault();
      }
    });
    if (!(await loadIdentity())) {
      return;
    }
    wireNavigation();
    if (state.session.is_admin) {
      await Promise.allSettled([
        showAdminDashboard(),
        get('users').then(users => {
          state.users = users;
        })
      ]);
      return;
    }
    setInterval(refreshNotifications, 15000);
    document.addEventListener('visibilitychange', refreshNotifications);
    await Promise.allSettled([
      loadPlayerCore(),
      refreshNotifications(),
      loadQueue(),
      loadPlayers(),
      loadStore(),
      loadClans(),
      loadMessages(),
      loadProgress()
    ]);
  } catch (error) {
    notify(error.message);
  }
}

boot();
