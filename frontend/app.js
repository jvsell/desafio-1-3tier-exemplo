const API = window.API_URL;
const form = document.getElementById('contact-form');
const tbody = document.getElementById('contacts-body');
const feedback = document.getElementById('feedback');
const submitBtn = document.getElementById('submit-btn');
const cancelBtn = document.getElementById('cancel-btn');
const formTitle = document.getElementById('form-title');

function showFeedback(msg, isError = false) {
  feedback.textContent = msg;
  feedback.className = 'feedback ' + (isError ? 'error' : 'success');
  if (msg) setTimeout(() => { feedback.textContent = ''; feedback.className = 'feedback'; }, 4000);
}

function resetForm() {
  form.reset();
  document.getElementById('contact-id').value = '';
  formTitle.textContent = 'Novo contato';
  submitBtn.textContent = 'Salvar';
  cancelBtn.classList.add('hidden');
}

async function loadContacts() {
  try {
    const res = await fetch(`${API}/contacts`);
    if (!res.ok) throw new Error('Falha ao carregar');
    const contacts = await res.json();
    render(contacts);
  } catch (err) {
    tbody.innerHTML = `<tr><td colspan="4" class="empty">Erro ao carregar contatos. Verifique a API.</td></tr>`;
  }
}

function render(contacts) {
  if (!contacts.length) {
    tbody.innerHTML = `<tr><td colspan="4" class="empty">Nenhum contato ainda.</td></tr>`;
    return;
  }
  tbody.innerHTML = contacts.map(c => `
    <tr>
      <td>${escapeHtml(c.nome)}</td>
      <td>${escapeHtml(c.email)}</td>
      <td>${escapeHtml(c.telefone || '—')}</td>
      <td class="row-actions">
        <button class="link" onclick="editContact(${c.id}, '${escapeAttr(c.nome)}', '${escapeAttr(c.email)}', '${escapeAttr(c.telefone || '')}')">Editar</button>
        <button class="link danger" onclick="deleteContact(${c.id})">Excluir</button>
      </td>
    </tr>
  `).join('');
}

function escapeHtml(str) {
  return String(str).replace(/[&<>"']/g, s => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[s]));
}
function escapeAttr(str) {
  return String(str).replace(/'/g, "\\'").replace(/"/g, '&quot;');
}

window.editContact = function (id, nome, email, telefone) {
  document.getElementById('contact-id').value = id;
  document.getElementById('nome').value = nome;
  document.getElementById('email').value = email;
  document.getElementById('telefone').value = telefone;
  formTitle.textContent = 'Editar contato';
  submitBtn.textContent = 'Atualizar';
  cancelBtn.classList.remove('hidden');
  window.scrollTo({ top: 0, behavior: 'smooth' });
};

window.deleteContact = async function (id) {
  if (!confirm('Excluir este contato?')) return;
  try {
    const res = await fetch(`${API}/contacts/${id}`, { method: 'DELETE' });
    if (!res.ok && res.status !== 204) throw new Error();
    showFeedback('Contato excluído.');
    loadContacts();
  } catch {
    showFeedback('Erro ao excluir.', true);
  }
};

cancelBtn.addEventListener('click', resetForm);

form.addEventListener('submit', async (e) => {
  e.preventDefault();
  const id = document.getElementById('contact-id').value;
  const payload = {
    nome: document.getElementById('nome').value,
    email: document.getElementById('email').value,
    telefone: document.getElementById('telefone').value,
  };
  const url = id ? `${API}/contacts/${id}` : `${API}/contacts`;
  const method = id ? 'PUT' : 'POST';
  try {
    const res = await fetch(url, {
      method,
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
    });
    const data = await res.json().catch(() => ({}));
    if (!res.ok) {
      throw new Error(data.error || (data.errors && data.errors.join(', ')) || 'Erro ao salvar');
    }
    showFeedback(id ? 'Contato atualizado.' : 'Contato criado.');
    resetForm();
    loadContacts();
  } catch (err) {
    showFeedback(err.message, true);
  }
});

loadContacts();
