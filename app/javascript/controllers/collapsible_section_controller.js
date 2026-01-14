import { Controller } from "@hotwired/stimulus"

/**
 * Collapsible Section Controller
 * Allows sections to be collapsed/expanded by clicking on the header
 */
export default class extends Controller {
  static targets = ["content", "icon"]
  static values = { collapsed: { type: Boolean, default: false } }

  connect() {
    if (this.collapsedValue) {
      this.collapse(false)
    }
  }

  toggle() {
    this.collapsedValue ? this.expand() : this.collapse()
  }

  collapse(animate = true) {
    this.collapsedValue = true

    if (this.hasContentTarget) {
      if (animate) {
        this.contentTarget.style.maxHeight = this.contentTarget.scrollHeight + "px"
        this.contentTarget.offsetHeight // Force reflow
        this.contentTarget.style.maxHeight = "0"
      } else {
        this.contentTarget.style.maxHeight = "0"
      }
      this.contentTarget.style.overflow = "hidden"
      this.contentTarget.classList.add("opacity-0")
    }

    if (this.hasIconTarget) {
      this.iconTarget.classList.add("-rotate-90")
    }
  }

  expand() {
    this.collapsedValue = false

    if (this.hasContentTarget) {
      this.contentTarget.style.maxHeight = this.contentTarget.scrollHeight + "px"
      this.contentTarget.classList.remove("opacity-0")

      // Remove max-height after transition to allow dynamic content
      setTimeout(() => {
        if (!this.collapsedValue) {
          this.contentTarget.style.maxHeight = ""
          this.contentTarget.style.overflow = ""
        }
      }, 200)
    }

    if (this.hasIconTarget) {
      this.iconTarget.classList.remove("-rotate-90")
    }
  }
}
