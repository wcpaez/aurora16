import { Controller } from "@hotwired/stimulus"
import { Editor } from "@tiptap/core"
import StarterKit from "@tiptap/starter-kit"
import { Markdown } from "tiptap-markdown"

// TipTap WYSIWYG editor with markdown support
// Connects to data-controller="tiptap-editor"
export default class extends Controller {
  static targets = ["input", "editor"]
  static values = {
    placeholder: { type: String, default: "Escribe aquí..." }
  }

  connect() {
    this.initEditor()
  }

  disconnect() {
    if (this.editor) {
      this.editor.destroy()
    }
  }

  initEditor() {
    const initialContent = this.inputTarget.value || ""

    this.editor = new Editor({
      element: this.editorTarget,
      extensions: [
        StarterKit.configure({
          heading: { levels: [2, 3] },
          bulletList: { keepMarks: true },
          orderedList: { keepMarks: true }
        }),
        Markdown.configure({
          html: false,
          transformPastedText: true,
          transformCopiedText: true
        })
      ],
      content: initialContent,
      editorProps: {
        attributes: {
          class: "tiptap-content prose prose-sm prose-neutral max-w-none focus:outline-none min-h-[200px] p-3"
        }
      },
      onUpdate: ({ editor }) => {
        // Sync markdown back to hidden input
        this.inputTarget.value = editor.storage.markdown.getMarkdown()
      }
    })
  }

  // Toolbar actions
  toggleBold() {
    this.editor.chain().focus().toggleBold().run()
  }

  toggleItalic() {
    this.editor.chain().focus().toggleItalic().run()
  }

  toggleBulletList() {
    this.editor.chain().focus().toggleBulletList().run()
  }

  toggleOrderedList() {
    this.editor.chain().focus().toggleOrderedList().run()
  }

  // Get current markdown content
  getMarkdown() {
    return this.editor.storage.markdown.getMarkdown()
  }

  // Set content from markdown
  setContent(markdown) {
    this.editor.commands.setContent(markdown)
  }
}
