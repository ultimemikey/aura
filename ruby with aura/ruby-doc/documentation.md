# Aura Framework

Aura est un framework web moderne basé sur Ruby. Son objectif est de fournir une syntaxe simple, lisible et expressive pour construire des interfaces web rapidement tout en conservant la puissance de Ruby.

---

# Installation

```ruby
use aura from ".aura"
```

Charge le moteur Aura et initialise l'application.

---

# Métadonnées

Définissez les informations principales de votre page.

```ruby
title "Aura App"
lang "fr"

meta name: "description", content: "Mon application Aura"
meta property: "og:title", content: "Aura App"
```

---

# Assets

Chargez vos ressources CSS, JavaScript et favicon.

```ruby
asset css "src/styles/main.css"
asset script "aura/aura.js"
asset favicon "public/assets/aura.png"
```

---

# Rendu principal

Chaque page Aura possède un point d'entrée unique grâce à `render`.

```ruby
render do
  body do
    h1 "Hello Aura"
  end
end
```

---

# Balises HTML

Toutes les balises HTML sont disponibles directement sous forme de méthodes Ruby.

## Contenu simple

```ruby
h1 "Titre"
p "Paragraphe"
```

## Avec attributs

```ruby
div class: "container", id: "app" do
  h1 "Bienvenue"
end
```

## Balises auto-fermantes

```ruby
img src: "logo.png", alt: "Logo"
input type: "text"
link rel: "stylesheet", href: "style.css"
```

---

# Fragments

Les fragments permettent de grouper plusieurs éléments sans générer de balise HTML supplémentaire.

```ruby
<>
  h1 "Titre"
  p "Description"
</>
```

---

# Includes

Réutilisez facilement du contenu partagé.

```ruby
include "includes/nav"
include "includes/footer"
```

Les fichiers inclus sont injectés directement dans le rendu final.

---

# Composants

## Utilisation

```ruby
component "Card",
          title: "Mon titre",
          body: "Mon contenu"
```

## Avec contenu personnalisé

```ruby
component "Modal", title: "Information" do
  p "Contenu du modal"
end
```

---

# Définition d'un composant

```ruby
define :Card, title:, body: do
  div class: "card" do
    h2 title
    p body
  end
end
```

---

# Événements

Aura supporte tous les événements HTML standards.

```ruby
button onclick: "handleClick" do
  "Cliquer"
end
```

```ruby
input type: "text",
      oninput: "search"
```

---

# Handlers

Définissez la logique en Ruby.

```ruby
on :handleClick do
  @count += 1
end
```

---

# Réactivité

Les variables préfixées par `@` sont réactives.

```ruby
@counter = 0

button onclick: "increment" do
  "Compteur : #{@counter}"
end

on :increment do
  @counter += 1
end
```

---

# Formulaires

```ruby
form action: "/contact",
     method: "post" do

  field :name,
        type: "text",
        label: "Nom"

  field :email,
        type: "email",
        label: "Email"

  submit "Envoyer"
end
```

---

# Lifecycle

## Chargement

```ruby
on :mount do
  @users = fetch "/api/users"
end
```

## Mise à jour

```ruby
on :update do |previous, current|
end
```

## Destruction

```ruby
on :unmount do
end
```

---

# API

```ruby
on :mount do
  @posts = fetch "/api/posts"
end
```

Puis :

```ruby
@posts.each do |post|
  h2 post[:title]
end
```

---

# Layouts

## Définition

```ruby
layout :main do
  html do
    body do
      include "includes/nav"

      slot :content

      include "includes/footer"
    end
  end
end
```

## Utilisation

```ruby
use layout :main

render do
  h1 "Ma page"
end
```

---

# SEO

```ruby
seo do
  title "Accueil"
  description "Page d'accueil"

  og title: "Accueil"
  canonical "/"
end
```

---

# Routing

```ruby
route "/" => "pages/home"
route "/about" => "pages/about"
route "/users/:id" => "pages/user"
```

---

# Stockage

## Session

```ruby
session[:user_id] = 1
```

## Cookies

```ruby
cookie :theme,
       value: "dark"
```

## Store local

```ruby
store :cart, @items
```

---

# Accessibilité

```ruby
aria role: "navigation",
     label: "Menu principal" do

  nav do
  end
end
```

---

# Notifications

```ruby
toast.success "Utilisateur créé"

toast.error "Une erreur est survenue"
```

---

# Upload de fichiers

```ruby
field :avatar,
      type: :file,
      accept: "image/*"
```

---

# Philosophie

Aura repose sur trois principes :

* Simplicité
* Lisibilité
* Productivité

Écrivez moins de code, créez plus rapidement.
