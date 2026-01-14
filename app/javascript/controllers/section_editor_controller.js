import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="section-editor"
// Handles inline editing of syllabus sections
// Requirements: 15.1, 15.2
export default class extends Controller {
  static targets = ["display", "editForm", "editButton", "textarea"]
  static values = {
    url: String,
    sectionId: Number
  }

  connect() {
    this.isEditing = false
    this.originalContent = this.textareaTarget?.value || ""
  }

  // Start editing mode
  startEdit(event) {
    event.preventDefault()

    if (this.isEditing) return

    this.isEditing = true
    this.originalContent = this.textareaTarget.value

    // Hide display and edit button, show edit form
    this.displayTarget.classList.add("hidden")
    this.editButtonTarget.classList.add("hidden")
    this.editFormTarget.classList.remove("hidden")

    // Focus the editor (TipTap or textarea)
    // TipTap will auto-focus when it connects
    if (!this.hasTiptapEditor()) {
      this.textareaTarget.focus()
      this.textareaTarget.setSelectionRange(
        this.textareaTarget.value.length,
        this.textareaTarget.value.length
      )
      this.resizeTextarea()
    }
  }

  // Check if TipTap editor is present
  hasTiptapEditor() {
    return this.editFormTarget.querySelector('[data-controller="tiptap-editor"]') !== null
  }

  // Resize textarea to fit content
  resizeTextarea() {
    this.textareaTarget.style.height = "auto"
    this.textareaTarget.style.height = this.textareaTarget.scrollHeight + "px"
  }

  // Cancel editing and restore original content
  cancelEdit(event) {
    event.preventDefault()
    this.textareaTarget.value = this.originalContent
    this.exitEditMode()
  }

  // Save changes via PATCH request
  async saveEdit(event) {
    event.preventDefault()

    const newContent = this.textareaTarget.value.trim()

    if (!newContent) {
      this.showError("El contenido no puede estar vacío")
      return
    }

    if (newContent === this.originalContent.trim()) {
      this.exitEditMode()
      return
    }

    try {
      this.setLoading(true)

      const response = await fetch(this.urlValue, {
        method: "PATCH",
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "X-CSRF-Token": this.csrfToken
        },
        body: JSON.stringify({ content: newContent })
      })

      if (response.ok) {
        this.updateDisplayContent(newContent)
        this.originalContent = newContent
        this.exitEditMode()
      } else {
        const data = await response.json().catch(() => ({}))
        this.showError(data.error || "Error al guardar los cambios")
      }
    } catch (error) {
      console.error("Error saving section:", error)
      this.showError("Error de conexión. Intenta de nuevo.")
    } finally {
      this.setLoading(false)
    }
  }

  // Exit edit mode and show display
  exitEditMode() {
    this.isEditing = false
    this.displayTarget.classList.remove("hidden")
    this.editButtonTarget.classList.remove("hidden")
    this.editFormTarget.classList.add("hidden")
  }

  // Update the display content after successful save
  updateDisplayContent(content) {
    const formattedContent = this.formatAsHtml(content)
    const displayContent = this.displayTarget.querySelector('.section-content-display')
    if (displayContent) {
      displayContent.innerHTML = formattedContent
    } else {
      this.displayTarget.innerHTML = `<div class="section-content-display text-justify">${formattedContent}</div>`
    }
  }

  // Basic markdown to HTML conversion for immediate display
  formatAsHtml(content) {
    // Normalize escaped newlines
    let text = content.replace(/\\n/g, '\n')

    // Split into blocks by double newlines
    const blocks = text.split(/\n\n+/)

    const htmlBlocks = blocks.map(block => {
      block = block.trim()
      if (!block) return ''

      // Check if block is a list (lines start with - or *)
      const lines = block.split('\n')
      const listLines = lines.filter(line => /^[-*]\s+/.test(line.trim()))

      if (listLines.length > 0 && listLines.length === lines.filter(l => l.trim()).length) {
        // It's a list block
        const listItems = listLines
          .map(line => {
            let itemContent = line.replace(/^[-*]\s+/, '').trim()
            itemContent = itemContent.replace(/\*\*(.+?)\*\*/g, '<strong>$1</strong>')
            itemContent = itemContent.replace(/\*(.+?)\*/g, '<em>$1</em>')
            return `<li>${itemContent}</li>`
          })
          .join('')
        return `<ul class="hanging-list">${listItems}</ul>`
      } else {
        // Regular paragraph
        let paragraph = block
          .replace(/\*\*(.+?)\*\*/g, '<strong>$1</strong>')
          .replace(/\*(.+?)\*/g, '<em>$1</em>')
          .replace(/\n/g, '<br>')
        return `<p>${paragraph}</p>`
      }
    })

    return htmlBlocks.filter(b => b).join('')
  }

  // Set loading state on save button
  setLoading(loading) {
    const saveButton = this.editFormTarget.querySelector('[data-action*="saveEdit"]')
    if (saveButton) {
      saveButton.disabled = loading
      saveButton.textContent = loading ? "Guardando..." : "Guardar"
    }
  }

  showError(message) {
    this.showFlash(message, "error")
  }

  showFlash(message, type) {
    const flash = document.createElement("div")
    flash.className = type === "success"
      ? "fixed bottom-4 right-4 bg-green-600 text-white px-4 py-2 rounded-lg shadow-lg z-50 animate-fade-in"
      : "fixed bottom-4 right-4 bg-red-600 text-white px-4 py-2 rounded-lg shadow-lg z-50 animate-fade-in"
    flash.textContent = message

    document.body.appendChild(flash)

    setTimeout(() => {
      flash.classList.add("opacity-0", "transition-opacity", "duration-300")
      setTimeout(() => flash.remove(), 300)
    }, 3000)
  }

  get csrfToken() {
    return document.querySelector('meta[name="csrf-token"]')?.content || ""
  }

  keydown(event) {
    if ((event.ctrlKey || event.metaKey) && event.key === "Enter") {
      event.preventDefault()
      this.saveEdit(event)
    }

    if (event.key === "Escape") {
      event.preventDefault()
      this.cancelEdit(event)
    }
  }
}
