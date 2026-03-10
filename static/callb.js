const API_URL = '/api/users';

// Segédfüggvény a válasz megjelenítéséhez
function displayResponse(data) {
    const output = document.getElementById('responseOutput');
    output.textContent = JSON.stringify(data, null, 2);
}

// Egy univerzális kéréskezelő függvény callback-kel
function makeRequest(method, url, body, callback) {
    const xhr = new XMLHttpRequest();
    xhr.open(method, url, true);
    xhr.setRequestHeader('Content-Type', 'application/json');

    xhr.onreadystatechange = function () {
        // 4 = DONE (a kérés befejeződött)
        if (xhr.readyState === 4) {
            if (xhr.status >= 200 && xhr.status < 300) {
                // Siker esetén meghívjuk a callback-et az adattal
                const data = xhr.responseText ? JSON.parse(xhr.responseText) : { success: true };
                callback(null, data);
            } else {
                // Hiba esetén a hibaobjektumot adjuk át
                callback('Hiba történt: ' + xhr.status, null);
            }
        }
    };

    xhr.send(body ? JSON.stringify(body) : null);
}

// GET: Összes felhasználó
function getAllUsers() {
    makeRequest('GET', API_URL, null, function(error, data) {
        if (error) return displayResponse({ error });
        displayResponse(data);
    });
}

function getUserById() {
    const id = document.getElementById('userIdInput').value;
    if (!id) return alert('Adj meg egy ID-t!');
    
    makeRequest('GET', `${API_URL}/${id}`, null, function(error, data) {
        if (error) return displayResponse({ error, message: 'Nincs ilyen ID (id = ' + id + ') vagy hiba történt.' });
        displayResponse(data);
    }
    );
}

async function updateUser() {
    const id = document.getElementById('updateId').value;
    const name = document.getElementById('userName').value;
    const email = document.getElementById('userEmail').value;

    if (!id) return alert('Adj meg egy ID-t a módosításhoz!');
    
    makeRequest('PUT', `${API_URL}/${id}`, { name, email }, function(error, data) {
        if (error) return displayResponse({ error });
        displayResponse(data);
    }
    );
}

// POST: Új felhasználó
function addUser() {
    const name = document.getElementById('userName').value;
    const email = document.getElementById('userEmail').value;

    makeRequest('POST', API_URL, { name, email }, function(error, data) {
        if (error) return displayResponse({ error });
        displayResponse(data);
    });
}

// DELETE: Törlés
function deleteUser() {
    const id = document.getElementById('deleteId').value;
    makeRequest('DELETE', `${API_URL}/${id}`, null, function(error, data) {
        if (error) return displayResponse({ error });
        displayResponse({ message: `User ${id} törölve.` });
    });
}