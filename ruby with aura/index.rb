use aura from ".aura"

title "Aura Test"
lang "fr"

asset css "app/styles/main.css"

@count = 0
@name  = ""
@items = ["Ruby", "Aura", "Framework"]

on :mount do
  @greeting = "Bienvenue sur Aura"
end

on :increment do
  @count += 1
end

on :decrement do
  @count -= 1 if @count > 0
end

on :update_name do |val|
  @name = val
end

on :add_item do
  @items << "Item #{@items.size + 1}" unless @name.empty?
  @items << @name unless @name.empty?
  @name = ""
end

render do
  body do
    div class: "container" do

      # Header
      h1 @greeting.to_s

      # Compteur reactif
      div class: "card" do
        h2 "Compteur reactif"
        p "Valeur : #{@count}"

        div class: "actions" do
          button onclick: "decrement" do
            "−"
          end
          button onclick: "increment" do
            "+"
          end
        end
      end

      # Input reactif
      div class: "card" do
        h2 "Input reactif"
        input type: "text",
              value: @name,
              oninput: "update_name",
              placeholder: "Ecris quelque chose..."

        p "Tu as écrit : #{@name.empty? ? '...' : @name}"

        button onclick: "add_item" do
          "Ajouter à la liste"
        end
      end

      # Liste dynamique
      div class: "card" do
        h2 "Liste dynamique"
        ul do
          @items.each do |item|
            li item
          end
        end
      end

      # Composant inline
      define :Badge, label:, color: "purple" do
        span style: "background: #{color}; padding: 4px 10px; border-radius: 999px; color: white; font-size: 12px;" do
          label
        end
      end

      div class: "card" do
        h2 "Composants"
        div style: "display: flex; gap: 8px; flex-wrap: wrap;" do
          component :Badge, label: "Ruby",      color: "#e74c3c"
          component :Badge, label: "Aura",      color: "#8e44ad"
          component :Badge, label: "Framework", color: "#2980b9"
          component :Badge, label: "v1.0",      color: "#27ae60"
        end
      end

      # Toast
      div class: "card" do
        h2 "Notifications"
        button onclick: "show_success" do
          "Toast success"
        end
      end

      # Footer
      p style: "text-align: center; color: #555; margin-top: 40px;" do
        "Aura Framework — test complet"
      end

    end
  end
end

on :show_success do
  toast.success "Tout fonctionne correctement"
end