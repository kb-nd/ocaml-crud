const API_URL = '/api/users'; // Relatív út, mivel egy szerveren vannak

// Segédfüggvény a válasz megjelenítéséhez
function displayResponse(data) {
    const output = document.getElementById('responseOutput');
    output.textContent = JSON.stringify(data, null, 2);
}

// GET: Összes felhasználó
function getAllUsers() {
    fetch(API_URL)
        .then(response => {
            if (!response.ok) throw new Error('Hálózati hiba');
            return response.json();
        })
        .then(data => displayResponse(data))
        .catch(error => displayResponse({ error: error.message }));
}

// GET: Egy felhasználó ID alapján
function getUserById() {
    const id = document.getElementById('userIdInput').value;
    if (!id) return alert('Adj meg egy ID-t!');

    fetch(`${API_URL}/${id}`)
        .then(response => response.json())
        .then(data => displayResponse(data))
        .catch(error => displayResponse({ error: 'Nincs ilyen ID' }));
}

// POST: Új felhasználó
function addUser() {
    const name = document.getElementById('userName').value;
    const email = document.getElementById('userEmail').value;

    fetch(API_URL, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ name, email })
    })
    .then(response => response.json())
    .then(data => displayResponse(data))
    .catch(error => displayResponse({ error: 'Sikertelen hozzáadás' }));
}

// PUT: Felhasználó módosítása
function updateUser() {
    const id = document.getElementById('updateId').value;
    const name = document.getElementById('userName').value;
    const email = document.getElementById('userEmail').value;

    if (!id) return alert('Adj meg egy ID-t!');

    fetch(`${API_URL}/${id}`, {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ name, email })
    })
    .then(response => response.json())
    .then(data => displayResponse(data))
    .catch(error => displayResponse({ error: 'Sikertelen módosítás' }));
}

// DELETE: Felhasználó törlése
function deleteUser() {
    const id = document.getElementById('deleteId').value;
    if (!id) return alert('Adj meg egy ID-t!');

    fetch(`${API_URL}/${id}`, { method: 'DELETE' })
        .then(response => {
            if (response.ok) {
                displayResponse({ success: true, message: `User ${id} törölve.` });
            } else {
                throw new Error('Hiba a törlés során');
            }
        })
        .catch(error => displayResponse({ error: error.message }));
}