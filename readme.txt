ocaml -version
opam --version

//megmutatja milyen verziók vannak telepítve
opam switch

//környezet váltás
opam switch set stable

eval $(opam env)

//futtatás:
dune exec ocaml_crud

//ocaml 5.2-vel ment !!!



dune:
-------------------------------------------

 (executable
 (name main)
 (public_name ocaml_crud)
 (libraries dream crud lwt yojson jingoo))

-------------------------------------------

(executable
 (name main)
 (public_name ocaml_crud)
 (libraries 
  dream 
  crud     ; Feltételezve, hogy a lib/dune-ben (name crud) van megadva
  lwt 
  yojson 
  jingoo)
 (preprocess (pps lwt_ppx ppx_deriving_yojson)))




