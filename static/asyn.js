const API_URL = 'http://192.168.0.45:8080/api/users';

// Segédfüggvény a válasz megjelenítéséhez
function displayResponse(data) {
    const output = document.getElementById('responseOutput');
    output.textContent = JSON.stringify(data, null, 2);
}

// GET: Összes felhasználó
async function getAllUsers() {
    try {
        const response = await fetch(API_URL);
        const data = await response.json();
        displayResponse(data);
    } catch (error) {
        displayResponse({ error: 'Hiba történt!', message: error.message });
    }
}

// GET: Egy felhasználó ID alapján
async function getUserById() {
    const id = document.getElementById('userIdInput').value;
    if (!id) return alert('Adj meg egy ID-t!');
    
    try {
        const response = await fetch(`${API_URL}/${id}`);
        const data = await response.json();
        displayResponse(data);
    } catch (error) {
        displayResponse({ error: 'Nincs ilyen ID vagy hiba történt.' });
    }
}

// POST: Új felhasználó
async function addUser() {
    const name = document.getElementById('userName').value;
    const email = document.getElementById('userEmail').value;

    try {
        const response = await fetch(API_URL, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ name, email })
        });
        const data = await response.json();
        displayResponse(data);
    } catch (error) {
        displayResponse({ error: 'Hiba a hozzáadás során.' });
    }
}

// PUT: Felhasználó módosítása
async function updateUser() {
    const id = document.getElementById('updateId').value;
    const name = document.getElementById('userName').value;
    const email = document.getElementById('userEmail').value;

    if (!id) return alert('Adj meg egy ID-t a módosításhoz!');

    try {
        const response = await fetch(`${API_URL}/${id}`, {
            method: 'PUT',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ name, email })
        });
        const data = await response.json();
        displayResponse(data);
    } catch (error) {
        displayResponse({ error: 'Hiba a módosítás során.' });
    }
}

// DELETE: Felhasználó törlése
async function deleteUser() {
    const id = document.getElementById('deleteId').value;
    if (!id) return alert('Adj meg egy ID-t!');

    try {
        const response = await fetch(`${API_URL}/${id}`, {
            method: 'DELETE'
        });
        if (response.ok) {
            displayResponse({ success: true, message: `User ${id} törölve.` });
        } else {
            displayResponse({ error: 'Hiba a törlés során.' });
        }
    } catch (error) {
        displayResponse({ error: error.message });
    }
}
