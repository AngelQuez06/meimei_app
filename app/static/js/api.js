export async function api(path, options = {}) {
  const response = await fetch(`/api/${path}`, {
    credentials: 'same-origin',
    ...options,
    headers: {'Content-Type': 'application/json', ...(options.headers || {})},
  });
  let payload;
  try { payload = await response.json(); }
  catch { throw new Error('El servidor devolvió una respuesta inválida.'); }
  if (!response.ok || !payload.ok) throw new Error(payload.error || 'No fue posible completar la operación.');
  return payload.data;
}

export const get = path => api(path);
export const send = (path, body, method = 'POST') => api(path, {method, body: JSON.stringify(body)});
export const remove = path => api(path, {method: 'DELETE'});
