import { Controller } from "@hotwired/stimulus"

/**
 * Section Navigation Controller
 * Provides floating dropdown navigation for syllabus sections
 */
export default class extends Controller {
  static targets = ["menu", "button", "chevron", "label"]
  static values = { sections: Array }

  connect() {
    this.isOpen = false
    this.boundCloseOnClickOutside = this.closeOnClickOutside.bind(this)
    document.addEventListener("click", this.boundCloseOnClickOutside)
  }

  disconnect() {
    document.removeEventListener("click", this.boundCloseOnClickOutside)
  }

  toggle(event) {
    event.stopPropagation()
    this.isOpen ? this.close() : this.open()
  }

  open() {
    this.isOpen = true
    this.menuTarget.classList.remove("opacity-0", "invisible", "translate-y-2")
    this.menuTarget.classList.add("opacity-100", "visible", "translate-y-0")
    this.chevronTarget.classList.add("rotate-180")
  }

  close() {
    this.isOpen = false
    this.menuTarget.classList.add("opacity-0", "invisible", "translate-y-2")
    this.menuTarget.classList.remove("opacity-100", "visible", "translate-y-0")
    this.chevronTarget.classList.remove("rotate-180")
  }

  closeOnClickOutside(event) {
    if (this.isOpen && !this.element.contains(event.target)) {
      this.close()
    }
  }

  goToSection(event) {
    const sectionId = event.currentTarget.dataset.sectionId
    const section = document.getElementById(sectionId)

    if (section) {
      // Get the section's position with offset for fixed navbar
      const rect = section.getBoundingClientRect()
      const scrollTop = window.pageYOffset || document.documentElement.scrollTop
      const navbarHeight = 80 // Account for fixed navbar height
      const targetPosition = scrollTop + rect.top - navbarHeight

      window.scrollTo({
        top: targetPosition,
        behavior: "smooth"
      })
    }

    this.close()
  }
}
