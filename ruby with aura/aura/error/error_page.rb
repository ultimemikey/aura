# frozen_string_literal: true

module Aura
  module Error
    class ErrorPage
      PAGES = {
        404 => { title: "404 — Page introuvable",  message: "La route demandée n'existe pas.",              color: "#4a9eff" },
        500 => { title: "500 — Erreur serveur",     message: "Une erreur interne s'est produite.",           color: "#e74c3c" },
        403 => { title: "403 — Accès refusé",       message: "Vous n'avez pas accès à cette ressource.",    color: "#f39c12" },
        422 => { title: "422 — Requête invalide",   message: "Les données envoyées sont incorrectes.",       color: "#9b59b6" }
      }.freeze

      def self.render(status, path: nil)
        config  = PAGES[status] || { title: "#{status} — Erreur", message: "Une erreur est survenue.", color: "#e74c3c" }
        title   = config[:title]
        message = config[:message]
        color   = config[:color]
        path_hint = path ? "<p class='path'>#{escape(path)}</p>" : ""

        <<~HTML
          <!DOCTYPE html>
          <html lang="fr">
          <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>Aura — #{escape(title)}</title>
            <style>
              *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

              body {
                background: #0d0d0f;
                color: #e8e8e8;
                font-family: 'SF Mono', 'Fira Code', monospace;
                min-height: 100vh;
                display: flex;
                align-items: center;
                justify-content: center;
              }

              .page {
                text-align: center;
                padding: 40px 20px;
              }

              .code {
                font-size: 96px;
                font-weight: 800;
                color: #{color};
                opacity: 0.15;
                line-height: 1;
                letter-spacing: -4px;
                margin-bottom: 24px;
                font-family: 'SF Mono', monospace;
              }

              .title {
                font-size: 18px;
                font-weight: 600;
                color: #{color};
                margin-bottom: 12px;
                letter-spacing: 0.02em;
              }

              .message {
                font-size: 14px;
                color: #555560;
                margin-bottom: 20px;
                line-height: 1.6;
              }

              .path {
                font-size: 12px;
                color: #333340;
                background: #111115;
                border: 1px solid #1e1e24;
                border-radius: 6px;
                padding: 8px 16px;
                display: inline-block;
                margin-bottom: 32px;
              }

              .brand {
                font-size: 10px;
                letter-spacing: 0.14em;
                color: #222230;
                text-transform: uppercase;
              }
            </style>
          </head>
          <body>
            <div class="page">
              <div class="code">#{status}</div>
              <div class="title">#{escape(title)}</div>
              <div class="message">#{escape(message)}</div>
              #{path_hint}
              <div class="brand">Aura Framework</div>
            </div>
          </body>
          </html>
        HTML
      end

      private

      def self.escape(str)
        str.to_s.gsub("&", "&amp;").gsub("<", "&lt;").gsub(">", "&gt;")
      end
    end
  end
end