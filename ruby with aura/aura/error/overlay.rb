# frozen_string_literal: true

module Aura
  module Error
    class Overlay
      def self.render(error_data)
        type      = error_data[:type]
        message   = escape(error_data[:message])
        file      = escape(error_data[:file].to_s)
        line      = error_data[:line]
        bad_paths = error_data[:bad_paths]
        backtrace = error_data[:backtrace]

        bad_paths_html = if bad_paths.any?
          items = bad_paths.map { |p| "<li><span class='icon'>⚠</span> #{escape(p)}</li>" }.join
          "<div class='section'><div class='section-label'>Chemins invalides</div><ul class='bad-paths'>#{items}</ul></div>"
        else
          ""
        end

        trace_html = backtrace.each_with_index.map do |l, i|
          klass = i == 0 ? "trace-line trace-first" : "trace-line"
          "<div class='#{klass}'><span class='trace-num'>#{i + 1}</span><span class='trace-text'>#{escape(l)}</span></div>"
        end.join

        <<~HTML
          <!DOCTYPE html>
          <html lang="fr">
          <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>Aura — Erreur</title>
            <style>
              *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

              body {
                background: #0d0d0f;
                color: #e8e8e8;
                font-family: 'SF Mono', 'Fira Code', 'Cascadia Code', monospace;
                min-height: 100vh;
                display: flex;
                align-items: flex-start;
                justify-content: center;
                padding: 40px 20px;
              }

              .overlay {
                width: 100%;
                max-width: 860px;
                border: 1px solid #2a2a2e;
                border-radius: 10px;
                overflow: hidden;
                box-shadow: 0 0 0 1px #1a1a1e, 0 24px 64px rgba(0,0,0,0.6);
              }

              .header {
                background: #1a0a0a;
                border-bottom: 1px solid #3a1a1a;
                padding: 20px 28px;
                display: flex;
                align-items: center;
                gap: 14px;
              }

              .badge {
                background: #c0392b;
                color: #fff;
                font-size: 11px;
                font-weight: 700;
                letter-spacing: 0.08em;
                padding: 4px 10px;
                border-radius: 4px;
                text-transform: uppercase;
                flex-shrink: 0;
              }

              .error-type {
                color: #e74c3c;
                font-size: 15px;
                font-weight: 600;
              }

              .body { padding: 0; }

              .message-block {
                background: #111115;
                padding: 22px 28px;
                border-bottom: 1px solid #1e1e24;
              }

              .message-text {
                color: #f0c27f;
                font-size: 14px;
                line-height: 1.7;
                word-break: break-word;
              }

              .section {
                padding: 20px 28px;
                border-bottom: 1px solid #1a1a1e;
              }

              .section-label {
                font-size: 10px;
                letter-spacing: 0.12em;
                text-transform: uppercase;
                color: #555560;
                margin-bottom: 12px;
              }

              .location {
                display: flex;
                align-items: center;
                gap: 10px;
                flex-wrap: wrap;
              }

              .location-file {
                color: #7ec8e3;
                font-size: 13px;
              }

              .location-sep { color: #444; }

              .location-line {
                color: #a8e6a3;
                font-size: 13px;
              }
              .location-line::before { content: "ligne "; color: #555560; }

              .bad-paths {
                list-style: none;
                display: flex;
                flex-direction: column;
                gap: 8px;
              }

              .bad-paths li {
                background: #1c1008;
                border: 1px solid #3a2a10;
                border-radius: 6px;
                padding: 10px 14px;
                font-size: 13px;
                color: #e0a050;
                display: flex;
                align-items: center;
                gap: 10px;
                word-break: break-all;
              }

              .icon { flex-shrink: 0; }

              .trace-block {
                background: #0a0a0c;
              }

              .trace-line {
                display: flex;
                align-items: flex-start;
                gap: 16px;
                padding: 8px 28px;
                border-bottom: 1px solid #131318;
                font-size: 12px;
                transition: background 0.1s;
              }

              .trace-line:hover { background: #131318; }

              .trace-first {
                background: #0f0f1a;
                border-left: 3px solid #e74c3c;
              }

              .trace-num {
                color: #333340;
                min-width: 22px;
                text-align: right;
                flex-shrink: 0;
                padding-top: 1px;
              }

              .trace-text {
                color: #888898;
                word-break: break-all;
                line-height: 1.5;
              }

              .trace-first .trace-text { color: #c0c0d0; }

              .footer {
                background: #0d0d0f;
                padding: 14px 28px;
                display: flex;
                align-items: center;
                justify-content: space-between;
              }

              .footer-brand {
                font-size: 11px;
                color: #2a2a3a;
                letter-spacing: 0.06em;
              }

              .footer-env {
                font-size: 11px;
                color: #2a2a3a;
              }
            </style>
          </head>
          <body>
            <div class="overlay">
              <div class="header">
                <span class="badge">Erreur</span>
                <span class="error-type">#{escape(type)}</span>
              </div>

              <div class="body">
                <div class="message-block">
                  <div class="message-text">#{message}</div>
                </div>

                <div class="section">
                  <div class="section-label">Localisation</div>
                  <div class="location">
                    <span class="location-file">#{file}</span>
                    <span class="location-sep">/</span>
                    <span class="location-line">#{line}</span>
                  </div>
                </div>

                #{bad_paths_html}

                <div class="section-label" style="padding: 20px 28px 10px;">Backtrace</div>
                <div class="trace-block">
                  #{trace_html}
                </div>
              </div>

              <div class="footer">
                <span class="footer-brand">AURA FRAMEWORK</span>
                <span class="footer-env">mode: development</span>
              </div>
            </div>
          </body>
          </html>
        HTML
      end

      private

      def self.escape(str)
        str.to_s
           .gsub("&", "&amp;")
           .gsub("<", "&lt;")
           .gsub(">", "&gt;")
           .gsub('"', "&quot;")
      end
    end
  end
end