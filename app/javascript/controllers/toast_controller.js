import { Controller } from "@hotwired/stimulus"

// Toast notification controller
// Automatically dismisses after duration and handles manual dismiss
export default class extends Controller {
  static values = {
    duration: { type: Number, default: 5000 }
  }

  connect() {
    // Auto-dismiss after duration
    this.timeout = setTimeout(() => {
      this.dismiss()
    }, this.durationValue)
  }

  disconnect() {
    if (this.timeout) {
      clearTimeout(this.timeout)
    }
  }

  dismiss() {
    // Add fade-out animation
    this.element.classList.add("animate-fade-out")

    // Remove element after animation
    setTimeout(() => {
      this.element.remove()
    }, 300)
  }
}
