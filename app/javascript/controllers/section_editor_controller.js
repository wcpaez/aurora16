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

    // Focus textarea and move cursor to end
    this.textareaTarget.focus()
    this.textareaTarget.setSelectionRange(
      this.textareaTarget.value.length,
      this.textareaTarget.value.length
    )

    // Trigger auto-resize now that textarea is visible
    this.resizeTextarea()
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
    // Convert newlines to paragraphs (similar to simple_format)
    const formattedContent = content
      .split(/\n\n+/)
      .map(paragraph => `<div>${this.escapeHtml(paragraph).replace(/\n/g, "<br>")}</div>`)
      .join("")

    this.displayTarget.innerHTML = formattedContent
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
