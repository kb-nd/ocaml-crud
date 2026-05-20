## Technológiai stack

| Komponens | Funkció |
|-----------|---------|
| **Dream** | Web framework (szerver, routing, middleware) |
| **Caqti** | Database access library (SQLite) |
| **Lwt** | Async/await (concurrency) |
| **Yojson** | JSON feldolgozás |
| **Jingoo** | HTML template engine |
| **Dune** | Build rendszer |

## Funkciók

### REST API endpointok (`/api/users`)

- `GET /api/users` – összes user listázása (JSON)
- `GET /api/users/:id` – egy user lekérdezése
- `POST /api/users` – új user létrehozása
- `PUT /api/users/:id` – user módosítása
- `DELETE /api/users/:id` – user törlése

### Webes felület (HTML sablonokkal)

- `GET /users` – user lista oldal
- `GET /add-user` – új user űrlap
- `POST /add-user` – űrlap feldolgozása
- `GET /users/edit/:id` – szerkesztő űrlap
- `POST /users/edit/:id` – módosítás mentése
- `POST /api/users/:id` – törlés webes felületről

## Adatbázis

SQLite (`db.sqlite`), `users` tábla: `id`, `name`, `email`. Indításkor automatikusan létrehozza a táblát és beszúr 3 sample usert (Alice, Fred, Bill).

## Biztonság

- CSRF védelem a form-oknál (`Dream.csrf_tag`)
- Error handler middleware a hibakezeléshez
- Memory sessions (`Dream.memory_sessions`)

## Futtatás

```bash
dune exec ocaml_crud
```

A szerver a `0.0.0.0:8080`-on hallgat.

## API példák

### Lekérdezés
```bash
curl http://localhost:8080/api/users
curl http://localhost:8080/api/users/1
```

### Hozzáadás
```bash
curl -X POST -d '{"name":"Bill11","email":"bill11@x.hu"}' http://localhost:8080/api/users
```

### Módosítás
```bash
curl -X PUT -d '{"name": "Alice mod 222", "email": "alice222@example.com"}' http://localhost:8080/api/users/1
```

### Törlés
```bash
curl -X DELETE http://localhost:8080/api/users/1
```

## Projekt struktúra

```
ocaml_crud/
├── lib/
│   └── crud.ml          # Adatbázis műveletek (Caqti + SQLite)
├── main/
│   └── main.ml          # Web szerver, routing, handler-ek
├── templates/           # Jingoo HTML sablonok
├── static/              # Statikus fájlok (CSS, JS)
├── db.sqlite            # SQLite adatbázis
├── dune-project         # Dune projekt konfiguráció
└── ocaml_crud.opam      # OPam csomag definíció
```
