cahier de charge 
1. Rendering (DOM)
2. Components
3. State (reactivity)
4. Events
5. Routing
6. Assets
7. Styling
8. Lifecycle
9. Data/API
10. Security
11. Storage
12. Performance
13. Responsive design
14. Dev tools
15. SSR / SSG / Hydration
Rendu côté serveur, génération statique, et hydration partielle. En 2026 c'est non-négociable. Next.js, Nuxt, SvelteKit l'ont tous. Ton framework Ruby est déjà côté serveur donc c'est un avantage naturel — mais il faut définir clairement SSR pur vs SSG vs islands architecture.
16. Streaming HTML
Envoyer le HTML au client progressivement (comme React Suspense + streaming). Les pages lourdes s'affichent partiellement sans attendre le rendu complet.
17. Forms & validation
Gestion native des formulaires, validation côté client et serveur, gestion des erreurs par champ. Rails l'a, Aura doit l'avoir.
18. Internationalisation (i18n)
Multilingue natif. Traductions, pluralisation, formats de dates/nombres selon la locale. Obligatoire pour tout app sérieuse.
19. Accessibilité (a11y)
ARIA natif, navigation clavier, gestion du focus, contrastes. En 2026 c'est légal dans beaucoup de pays (EU Accessibility Act entré en vigueur).
20. Error boundaries / gestion d'erreurs
Capturer les erreurs de rendu sans crasher toute la page. Afficher des fallbacks propres.
21. Testing
Framework de test intégré pour les composants, les routes, le rendu. Sans ça les devs n'adopteront pas.
22. CLI & scaffolding
aura new mon-app, aura generate component Button, aura build, aura dev. Obligatoire pour l'adoption.
23. Meta / SEO
Gestion native des balises <meta>, Open Graph, Twitter Cards, canonical URLs, sitemap. Ton title existe déjà, il faut l'étendre.
24. Middleware pipeline
Auth, logging, CORS, rate limiting, compression — un système de middleware Rack-compatible.
25. Hot Reload (HMR)
En dev, recharger uniquement le composant modifié sans perdre l'état. Standard en 2026.
26. TypeScript-style type hints (Ruby)
Sorbet ou RBS pour typer les composants et props. Les devs Ruby modernes s'y attendent.