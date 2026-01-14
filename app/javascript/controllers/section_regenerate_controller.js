import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

// Connects to data-controller="section-regenerate"
// Handles the modal for regenerating a syllabus section with user context
export default class extends Controller {
  static targets = ["modal", "modalContent", "textarea", "submitButton"]
  static values = {
    url: String,
    sectionName: String
  }

  connect() {
    this.isSubmitting = false
  }

  // Open the regenerate modal
  open(event) {
    event.preventDefault()
    this.textareaTarget.value = ""

    // Show modal with animation
    this.modalTarget.classList.remove("opacity-0", "pointer-events-none")
    this.modalTarget.classList.add("opacity-100", "pointer-events-auto")

    if (this.hasModalContentTarget) {
      this.modalContentTarget.classList.remove("scale-95")
      this.modalContentTarget.classList.add("scale-100")
    }

    // Focus textarea after animation
    setTimeout(() => this.textareaTarget.focus(), 100)

    // Prevent body scroll
    document.body.classList.add("overflow-hidden")
  }

  // Close the modal
  close(event) {
    if (event) event.preventDefault()

    // Hide modal with animation
    this.modalTarget.classList.remove("opacity-100", "pointer-events-auto")
    this.modalTarget.classList.add("opacity-0", "pointer-events-none")

    if (this.hasModalContentTarget) {
      this.modalContentTarget.classList.remove("scale-100")
      this.modalContentTarget.classList.add("scale-95")
    }

    document.body.classList.remove("overflow-hidden")
  }

  // Close modal when clicking backdrop
  closeOnBackdrop(event) {
    if (event.target === this.modalTarget) {
      this.close()
    }
  }

  // Prevent click propagation from modal content
  stopPropagation(event) {
    event.stopPropagation()
  }

  // Handle keyboard shortcuts
  keydown(event) {
    if (event.key === "Escape") {
      this.close()
    }
    // Submit on Ctrl/Cmd + Enter
    if ((event.ctrlKey || event.metaKey) && event.key === "Enter") {
      event.preventDefault()
      this.submit(event)
    }
  }

  // Submit the regeneration request
  async submit(event) {
    event.preventDefault()

    if (this.isSubmitting) return
    this.isSubmitting = true
    this.setLoading(true)

    const userContext = this.textareaTarget.value.trim()

    try {
      const response = await fetch(this.urlValue, {
        method: "POST",
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
          "Accept": "text/vnd.turbo-stream.html",
          "X-CSRF-Token": this.csrfToken
        },
        body: new URLSearchParams({ user_context: userContext })
      })

      if (response.ok) {
        // Close modal first
        this.close()

        // Process Turbo Stream response to update the UI immediately
        const html = await response.text()
        if (html.trim()) {
          Turbo.renderStreamMessage(html)
        }
      } else {
        await response.text() // consume response
        this.showError("Error al iniciar la regeneración")
      }
    } catch (error) {
      console.error("Error regenerating section:", error)
      this.showError("Error de conexión. Intenta de nuevo.")
    } finally {
      this.isSubmitting = false
      this.setLoading(false)
    }
  }

  setLoading(loading) {
    if (this.hasSubmitButtonTarget) {
      this.submitButtonTarget.disabled = loading
      this.submitButtonTarget.textContent = loading ? "Regenerando..." : "Regenerar"
    }
  }

  showSuccess(message) {
    this.showFlash(message, "success")
  }

  showError(message) {
    this.showFlash(message, "error")
  }

  showFlash(message, type) {
    const flash = document.createElement("div")
    flash.className = type === "success"
      ? "fixed bottom-4 right-4 bg-purple-600 text-white px-4 py-2 rounded-lg shadow-lg z-50 animate-fade-in"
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
}
