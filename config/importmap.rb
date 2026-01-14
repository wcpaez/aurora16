# Pin npm packages by running ./bin/importmap

pin "application"
pin "@hotwired/turbo-rails", to: "turbo.min.js"
pin "@hotwired/stimulus", to: "stimulus.min.js"
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin_all_from "app/javascript/controllers", under: "controllers"

# TipTap editor (WYSIWYG with markdown support)
pin "@tiptap/core", to: "https://esm.sh/@tiptap/core@2.11.5"
pin "@tiptap/pm/state", to: "https://esm.sh/@tiptap/pm@2.11.5/state"
pin "@tiptap/pm/view", to: "https://esm.sh/@tiptap/pm@2.11.5/view"
pin "@tiptap/pm/model", to: "https://esm.sh/@tiptap/pm@2.11.5/model"
pin "@tiptap/pm/transform", to: "https://esm.sh/@tiptap/pm@2.11.5/transform"
pin "@tiptap/pm/commands", to: "https://esm.sh/@tiptap/pm@2.11.5/commands"
pin "@tiptap/pm/schema-list", to: "https://esm.sh/@tiptap/pm@2.11.5/schema-list"
pin "@tiptap/starter-kit", to: "https://esm.sh/@tiptap/starter-kit@2.11.5"
pin "tiptap-markdown", to: "https://esm.sh/tiptap-markdown@0.8.10"
