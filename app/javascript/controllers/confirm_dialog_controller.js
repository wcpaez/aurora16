import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="confirm-dialog"
// Global confirmation dialog that listens for custom events
export default class extends Controller {
  static targets = ["dialog", "title", "description", "confirmButton", "form", "icon", "iconContainer"]

  connect() {
    this.boundHandleEscape = this.handleEscape.bind(this)
    this.boundHandleConfirmRequest = this.handleConfirmRequest.bind(this)
    document.addEventListener("keydown", this.boundHandleEscape)
    document.addEventListener("confirm-dialog:open", this.boundHandleConfirmRequest)
  }

  disconnect() {
    document.removeEventListener("keydown", this.boundHandleEscape)
    document.removeEventListener("confirm-dialog:open", this.boundHandleConfirmRequest)
  }

  handleConfirmRequest(event) {
    const { title, description, confirmText, action, method, variant } = event.detail

    this.titleTarget.textContent = title
    this.descriptionTarget.textContent = description
    this.confirmButtonTarget.textContent = confirmText

    this.formTarget.action = action
    this.formTarget.querySelector('input[name="_method"]').value = method

    // Update button variant
    this.updateButtonVariant(variant || "danger")

    // Update icon and colors based on variant
    this.updateIconAndColors(variant || "danger")

    this.dialogTarget.style.display = "flex"
    this.dialogTarget.classList.remove("hidden")
    document.body.style.overflow = "hidden"

    // Close any open dropdowns
    document.querySelectorAll('[data-dropdown-target="menu"]').forEach(menu => {
      menu.classList.add("hidden")
    })
  }

  updateButtonVariant(variant) {
    // Remove all variant classes
    this.confirmButtonTarget.className = this.confirmButtonTarget.className
      .replace(/bg-\S+/g, '')
      .replace(/hover:bg-\S+/g, '')
      .replace(/focus:ring-\S+/g, '')
      .replace(/text-\S+/g, '')

    // Add base classes
    const baseClasses = "inline-flex items-center justify-center font-medium rounded-lg transition-colors focus:outline-none focus:ring-2 focus:ring-offset-2 cursor-pointer px-4 py-2.5 text-sm flex-1"

    if (variant === "danger") {
      this.confirmButtonTarget.className = `${baseClasses} bg-red-600 hover:bg-red-700 text-white focus:ring-red-500`
    } else {
      this.confirmButtonTarget.className = `${baseClasses} bg-neutral-900 hover:bg-neutral-800 text-white focus:ring-neutral-900`
    }
  }

  updateIconAndColors(variant) {
    if (variant === "danger") {
      // Red warning icon
      this.iconContainerTarget.className = "w-12 h-12 rounded-full bg-red-50 flex items-center justify-center mx-auto mb-4"
      this.iconTarget.setAttribute("class", "w-6 h-6 text-red-600")
      this.iconTarget.innerHTML = '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z"></path>'
    } else {
      // Neutral check icon
      this.iconContainerTarget.className = "w-12 h-12 rounded-full bg-neutral-100 flex items-center justify-center mx-auto mb-4"
      this.iconTarget.setAttribute("class", "w-6 h-6 text-neutral-700")
      this.iconTarget.innerHTML = '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"></path>'
    }
  }

  close(event) {
    if (event) {
      event.preventDefault()
    }
    this.dialogTarget.classList.add("hidden")
    this.dialogTarget.style.display = "none"
    document.body.style.overflow = ""
  }

  handleEscape(event) {
    if (event.key === "Escape" && !this.dialogTarget.classList.contains("hidden")) {
      this.close()
    }
  }

  closeOnBackdrop(event) {
    if (event.target === event.currentTarget) {
      this.close()
    }
  }

  confirm() {
    document.body.style.overflow = ""
  }
}
