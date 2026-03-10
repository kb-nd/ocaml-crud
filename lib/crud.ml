open Lwt.Infix

module Db = struct
  let uri = Uri.of_string "sqlite3:db.sqlite"

  let with_db f =
    Caqti_lwt_unix.with_connection uri f >>= function
    | Ok result -> Lwt.return result
    | Error err -> Lwt.fail (Failure (Caqti_error.show err))
end


let init () =
  Db.with_db (fun (module Conn : Caqti_lwt.CONNECTION) ->
    let open Caqti_request.Infix in
    
    (* 1. Tábla létrehozása email mezővel *)
    let create_table = (Caqti_type.unit ->. Caqti_type.unit) 
      {|
        CREATE TABLE IF NOT EXISTS users (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          email TEXT NOT NULL UNIQUE
        )
      |}
    in
    
    (* 2. Példa adatok beszúrása (név és email párban) *)
    let insert_sample = (Caqti_type.(t2 string string) ->. Caqti_type.unit)
      "INSERT OR IGNORE INTO users (name, email) VALUES (?, ?)"
    in

    Conn.exec create_table () >>= fun _ ->
    (* Tuple-ként adjuk át a nevet és az emailt *)
    Conn.exec insert_sample ("Alice", "alice@example.com") >>= fun _ ->
    Conn.exec insert_sample ("Fred", "fred@example.com") >>= fun _ ->
    Conn.exec insert_sample ("Bill", "bill@example.com")
  )

let init_simple () =
  Db.with_db (fun (module Conn : Caqti_lwt.CONNECTION) ->
    let open Caqti_request.Infix in
    (* Inert kérés, mert nem várunk vissza adatot, csak végrehajtunk *)
    let query = (Caqti_type.unit ->. Caqti_type.unit) 
      {|
        CREATE TABLE IF NOT EXISTS users (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL
        )
      |}
    in
    Conn.exec query ()
  )


let create_user name email =
  Db.with_db (fun (module Conn : Caqti_lwt.CONNECTION) ->
    let open Caqti_request.Infix in
    (* 1. Javítás: A bemenet egy t2 (string * string) *)
    let query = (Caqti_type.(t2 string string) ->. Caqti_type.unit) 
      "INSERT INTO users (name, email) VALUES (?, ?)"  
    in
    (* 2. Javítás: A paramétereket párként (tuple) adjuk át *)
    Conn.exec query (name, email)
  )

let get_users_1 () =
  Db.with_db (fun (module Conn : Caqti_lwt.CONNECTION) ->
    (* Megnyitjuk az Infix modult, ami tartalmazza a bűvös operátorokat *)
    let open Caqti_request.Infix in
    
    (* A ( ->* ) operátor jelentése: "több sort várok" (Multiple/Many)
       Bemenet: unit, Kimenet: (int * string) *)
    let query = 
      (Caqti_type.unit ->* Caqti_type.(t2 int string)) 
      "SELECT id, name FROM users ORDER BY id ASC" 
    in
    
    Conn.collect_list query ()
  )

let get_users () =
  Db.with_db (fun (module Conn : Caqti_lwt.CONNECTION) ->
    let open Caqti_request.Infix in
    let query = 
      (* 1. A kimeneti típus most már t3 (három oszlop): int, string és string *)
      (Caqti_type.unit ->* Caqti_type.(t3 int string string)) 
      (* 2. A SELECT-be bekerül az email mező is *)
      "SELECT id, name, email FROM users" 
    in
    Conn.collect_list query ()
  )

let get_user id =
  Db.with_db (fun (module Conn : Caqti_lwt.CONNECTION) ->
    let open Caqti_request.Infix in
    (* Bemenet: int, Kimenet: (int * string string) opció *)
    let query = 
      (Caqti_type.int ->? Caqti_type.(t3 int string string)) 
      "SELECT id, name, email FROM users WHERE id = ?" 
    in
    Conn.find_opt query id
  )

(* Felhasználó nevének frissítése *)
let update_user id new_name new_email =
  Db.with_db (fun (module Conn : Caqti_lwt.CONNECTION) ->
    let open Caqti_request.Infix in
    (* Bemenet: (string * int) - a sorrend számít az SQL-ben! *)
    let query = (Caqti_type.(t3 string string int) ->. Caqti_type.unit)
      "UPDATE users SET name = ?, email = ? WHERE id = ?" 
    in
    Conn.exec query (new_name, new_email, id)
  )

(* Felhasználó törlése *)
let delete_user id =
  Db.with_db (fun (module Conn : Caqti_lwt.CONNECTION) ->
    let open Caqti_request.Infix in
    let query = (Caqti_type.int ->. Caqti_type.unit)
      "DELETE FROM users WHERE id = ?" 
    in
    Conn.exec query id
  )  

