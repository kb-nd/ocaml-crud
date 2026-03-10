open Lwt.Infix

let error_handler_middleware next_handler request =
  Lwt.catch
    (fun () -> next_handler request)
    (fun exn ->
       let error_msg = Printexc.to_string exn in
       Dream.log "Váratlan hiba: %s" error_msg;
       
       (* Megnézzük, mi volt a hiba, és aszerint válaszolunk *)
       match exn with
       | Failure msg -> 
           Dream.json ~status:`Bad_Request (Printf.sprintf {|{"error": "%s"}|} msg)
       | _ -> 
           Dream.json ~status:`Internal_Server_Error {|{"error": "Szerveroldali hiba történt"}|})


let user_to_json (id, name, email) =
  `Assoc [
    ("id", `Int id);
    ("name", `String name);
    ("email", `String email)
  ]


(* GET /api/users *)  
let list_users_api _ =
  (* A Crud.get_users egy (int * string string) list Lwt.t értéket ad vissza *)
  Crud.get_users () >>= fun rows ->
  let json = `List (List.map user_to_json rows) in
  Dream.json (Yojson.Safe.to_string json)


(* POST /api/users *)
let add_user request =
  Dream.body request >>= fun body ->
  let json = Yojson.Safe.from_string body in
  let name = Yojson.Safe.Util.(member "name" json |> to_string) in
  let email = Yojson.Safe.Util.(member "email" json |> to_string) in
  Crud.create_user name email >>= fun () ->
  Dream.json {|{"status": "ok"}|}
  
          
(* GET /api/users/:id *)
let get_user_api request =
  let id_str = Dream.param request "id" in
  match int_of_string_opt id_str with
  | None -> Dream.empty `Bad_Request
  | Some id ->
      Crud.get_user id >>= function
      | None -> 
          (* Itt a hiba az összefűzésnél lehetett, a sprintf tisztább *)
          let error_body = Printf.sprintf {|{"error": "User not found", "id": "%s"}|} id_str in
          Dream.json ~status:`Not_Found error_body
      | Some user ->
          let json = user_to_json user in
          Dream.json (Yojson.Safe.to_string json)


(* PUT /api/users/:id *)
let update_user_api request =
  let id = Dream.param request "id" |> int_of_string in
  Dream.body request >>= fun body ->
  let json = Yojson.Safe.from_string body in
  let new_name = Yojson.Safe.Util.(member "name" json |> to_string) in
  let new_email = Yojson.Safe.Util.(member "email" json |> to_string) in
  Crud.update_user id new_name new_email >>= fun () ->
  Dream.json {|{"status": "updated"}|}

(* DELETE /api/users/:id *)
let delete_user_api request =
  let id = Dream.param request "id" |> int_of_string in
  Crud.delete_user id >>= fun () ->
  Dream.json {|{"status": "deleted"}|}          


let add_user_api request =
        (* A Dream.form aszinkron hívás, ezért kell a >>= *)
        Dream.form request >>= function
        | `Ok forms ->
            (* Megkeressük a mezőket a listában (a CSRF token is benne lesz) *)
            let name = List.assoc_opt "name" forms |> Option.value ~default:"" in
            let email = List.assoc_opt "email" forms |> Option.value ~default:"" in
            
            if name = "" || email = "" then
              Dream.empty `Bad_Request
            else
              (* Meghívjuk a crud.ml create_user függvényét  *)
              Crud.create_user name email >>= fun _ -> 
              Dream.redirect request "/users"
        | _ -> 
            Dream.empty `Bad_Request



(* GET /users - A lista megjelenítése Jingoo sablonnal *)
let user_to_jg (id, name, email) : Jingoo.Jg_types.tvalue =
  let open Jingoo.Jg_types in
  Tobj [
    ("id", Tint id);
    ("name", Tstr name);
    ("email", Tstr email)
  ]


let list_users_html request = (* Fontos: most már kell a 'request' paraméter! *)
  let open Lwt.Infix in
  let open Jingoo.Jg_types in
  
  (* 1. Generáljuk le a CSRF tokent a kérésből *)
  let csrf_token = Dream.csrf_tag request in
  
  Crud.get_users () >>= fun rows ->
  let users_jg = List.map user_to_jg rows in
  
  (* 2. Adjunk át mindent a sablonnak *)
  let models = [
    ("users", Tlist users_jg);
    ("csrf_tag", Tstr csrf_token) (* Itt adjuk át a hiányzó láncszemet *)
  ] in
  
  let html_content = 
    Jingoo.Jg_template.from_file "templates/users.html" ~models 
  in
  Dream.html html_content  



(* GET /add-user - Az űrlap megjelenítése Jingoo sablonnal *)
let add_user_html request =
  let tag = Dream.csrf_tag request in 
  let models = [("csrf_tag", Jingoo.Jg_types.Tstr tag)] in
  let html_content = 
    Jingoo.Jg_template.from_file "templates/add_user.html" ~models 
  in
  Dream.html html_content

let delete_user_web request =
  let id = Dream.param request "id" |> int_of_string in
  Crud.delete_user id >>= fun () ->
  (* JSON helyett átirányítjuk a felhasználót a listaoldalra *)
  Dream.redirect request "/users"


(* Megjeleníti a szerkesztő oldalt *)let edit_user_view request =
  let id = Dream.param request "id" |> int_of_string in
  let open Lwt.Infix in
  let open Jingoo.Jg_types in
  Crud.get_user id >>= function
  | Some (id, name, email) ->
      let user_jg = Tobj [
        ("id", Tint id);
        ("name", Tstr name);
        ("email", Tstr email)
      ] in
      let html = Jingoo.Jg_template.from_file "templates/edit_user.html"
        ~models:[
          ("user", user_jg);
          ("csrf_tag", Tstr (Dream.csrf_tag request))
        ] in
      Dream.html html
  | None -> 
      (* Ha nincs ilyen felhasználó, küldünk egy 404-es hibaoldalt *)
      Dream.html ~status:`Not_Found "<h1>A felhasználó nem található!</h1>"


(* Feldolgozza a beküldött módosítást infix operátorral *)
let update_user_handler request =
  let id = Dream.param request "id" |> int_of_string in
  let open Lwt.Infix in
  
  Dream.form request >>= function
  | `Ok form_data ->
      (* Kikeressük a mezőket a listából, függetlenül a sorrendtől vagy a CSRF tokentől *)
      let name = List.assoc "name" form_data in
      let email = List.assoc "email" form_data in
      
      Crud.update_user id name email >>= fun () ->
      Dream.redirect request "/users"
      
  | _ -> 
      (* Ha pl. hiányzik a CSRF token vagy rossz a form *)
      Dream.html ~status:`Bad_Request "<h1>Hiba a küldés során (CSRF?)</h1>"


let () =
  (* Először inicializáljuk az adatbázist *)
  Lwt_main.run (
    Crud.init () >>= fun () ->
    Dream.log "Adatbázis inicializálva.";
    Lwt.return ()
  );

  Dream.run ~interface:"0.0.0.0" ~port:8080
  @@ Dream.logger
  (* Itt adjuk hozzá a saját hibakezelőnket *)
  @@ error_handler_middleware 
  @@ Dream.memory_sessions  
  @@ Dream.router [
      Dream.get    "/static/**"      (Dream.static "static");
      Dream.get    "/api/users"      list_users_api;
      Dream.get    "/api/users/:id"  get_user_api;
      Dream.post   "/api/users"      add_user;
      Dream.put    "/api/users/:id"  update_user_api;
      Dream.delete "/api/users/:id"  delete_user_api;

      (* Webes felület sablonokkal *)
      Dream.get    "/users"           list_users_html;
      Dream.get    "/add-user"        add_user_html;
      Dream.post   "/add-user"        add_user_api;      
      Dream.post   "/api/users/:id"   delete_user_web;
      Dream.get    "/users/edit/:id"  edit_user_view;
      Dream.post   "/users/edit/:id"  update_user_handler;
]
