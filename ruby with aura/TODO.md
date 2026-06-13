- [x] Modifier `config.ru` pour ajouter une route vers la page `test` (ex: `"/test" => "test"`).
- [x] Modifier le lien dans la home (fichier `index.rb` à la racine) pour pointer vers `"/test"`.
- [ ] Vérifier que `find_page_file("test")` trouve bien la bonne page (selon la recherche `app/test.rb` ou `test.rb`).
  - Si `app/pages/test.rb` n’est pas trouvé par `find_page_file`, alors il faudra soit renommer/coller `app/pages/test.rb` vers `app/test.rb`, soit changer la logique de résolution.
- [ ] Lancer le serveur et valider : URL `/` puis `/test`.

