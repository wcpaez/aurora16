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

    // Restore original content
    this.textareaTarget.value = this.originalContent

    this.exitEditMode()
  }

  // Save changes via PATCH request
  async saveEdit(event) {
    event.preventDefault()

    const newContent = this.textareaTarget.value.trim()

    // Don't save if content is empty
    if (!newContent) {
      this.showError("El contenido no puede estar vacío")
      return
    }

    // Don't save if content hasn't changed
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
        // Update display content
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

    // Show display and edit button, hide edit form
    this.displayTarget.classList.remove("hidden")
    this.editButtonTarget.classList.remove("hidden")
    this.editFormTarget.classList.add("hidden")
  }

  // Update the display content after successful save
  updateDisplayContent(content) {
    // Request a Turbo Stream update to re-render with proper markdown
    // For now, do a simple text update - the full render happens on page reload
    // or we can request a turbo stream response
    const formattedContent = this.formatAsHtml(content)
    const displayContent = this.displayTarget.querySelector('.section-content-display')
    if (displayContent) {
      displayContent.innerHTML = formattedContent
    } else {
      this.displayTarget.innerHTML = `<div class="section-content-display text-justify space-y-3">${formattedContent}</div>`
    }
  }

  // Basic markdown to HTML conversion for immediate display
  // Full markdown rendering happens server-side on next load
  formatAsHtml(content) {
    return content
      // Bold
      .replace(/\*\*(.+?)\*\*/g, '<strong>$1</strong>')
      // Italic
      .replace(/\*(.+?)\*/g, '<em>$1</em>')
      // Bullet lists
      .replace(/^[-*]\s+(.+)$/gm, '<li>$1</li>')
      // Wrap consecutive li in ul
      .replace(/(<li>.*<\/li>\n?)+/g, '<ul class="list-disc list-inside space-y-1 mb-3">$&</ul>')
      // Paragraphs (double newlines)
      .split(/\n\n+/)
      .map(p => p.trim())
      .filter(p => p && !p.startsWith('<ul'))
      .map(p => p.startsWith('<ul') ? p : `<p class="mb-3">${p.replace(/\n/g, '<br>')}</p>`)
      .join('')
  }

  // Escape HTML to prevent XSS
  escapeHtml(text) {
    const div = document.createElement("div")
    div.textContent = text
    return div.innerHTML
  }

  // Set loading state on save button
  setLoading(loading) {
    const saveButton = this.editFormTarget.querySelector('[data-action*="saveEdit"]')
    if (saveButton) {
      saveButton.disabled = loading
      saveButton.textContent = loading ? "Guardando..." : "Guardar"
    }
  }

  // Show success message (brief flash)
  showSuccess(message) {
    this.showFlash(message, "success")
  }

  // Show error message
  showError(message) {
    this.showFlash(message, "error")
  }

  // Show a brief flash message
  showFlash(message, type) {
    // Create flash element
    const flash = document.createElement("div")
    flash.className = type === "success"
      ? "fixed bottom-4 right-4 bg-green-600 text-white px-4 py-2 rounded-lg shadow-lg z-50 animate-fade-in"
      : "fixed bottom-4 right-4 bg-red-600 text-white px-4 py-2 rounded-lg shadow-lg z-50 animate-fade-in"
    flash.textContent = message

    document.body.appendChild(flash)

    // Remove after 3 seconds
    setTimeout(() => {
      flash.classList.add("opacity-0", "transition-opacity", "duration-300")
      setTimeout(() => flash.remove(), 300)
    }, 3000)
  }

  // Get CSRF token from meta tag
  get csrfToken() {
    return document.querySelector('meta[name="csrf-token"]')?.content || ""
  }

  // Handle keyboard shortcuts
  keydown(event) {
    // Save on Ctrl/Cmd + Enter
    if ((event.ctrlKey || event.metaKey) && event.key === "Enter") {
      event.preventDefault()
      this.saveEdit(event)
    }

    // Cancel on Escape
    if (event.key === "Escape") {
      event.preventDefault()
      this.cancelEdit(event)
    }
  }
}
