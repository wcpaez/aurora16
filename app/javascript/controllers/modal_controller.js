import { Controller } from "@hotwired/stimulus"

// Aurora16 Design System - Modal Controller
// Handles modal interactions, accessibility, and keyboard navigation
export default class extends Controller {
  static targets = ["backdrop", "container"]
  static values = {
    size: String,
    backdrop: Boolean
  }

  connect() {
    // Store the previously focused element
    this.previouslyFocusedElement = null

    // Bind keyboard event listener
    this.keydownHandler = this.handleKeydown.bind(this)

    // Set up focus trap elements
    this.setupFocusTrap()
  }

  disconnect() {
    // Clean up event listeners
    document.removeEventListener("keydown", this.keydownHandler)

    // Restore focus to previously focused element
    if (this.previouslyFocusedElement) {
      this.previouslyFocusedElement.focus()
    }
  }

  // Open modal
  open() {
    // Store currently focused element
    this.previouslyFocusedElement = document.activeElement

    // Show the modal using native dialog API
    this.element.showModal()

    // Update accessibility attributes
    this.updateAccessibilityOnOpen()

    // Add event listener for keyboard navigation
    document.addEventListener("keydown", this.keydownHandler)

    // Focus the first focusable element
    this.focusFirstElement()

    // Prevent body scroll
    document.body.style.overflow = "hidden"

    // Dispatch custom event
    this.dispatch("opened")
  }

  // Close modal
  close() {
    // Close the modal using native dialog API
    this.element.close()

    // Update accessibility attributes
    this.updateAccessibilityOnClose()

    // Remove event listener
    document.removeEventListener("keydown", this.keydownHandler)

    // Restore body scroll
    document.body.style.overflow = ""

    // Restore focus
    if (this.previouslyFocusedElement) {
      this.previouslyFocusedElement.focus()
    }

    // Dispatch custom event
    this.dispatch("closed")
  }

  // Handle keyboard events
  handleKeydown(event) {
    // Only handle events if this modal is open
    if (!this.element.open) return

    // Close on Escape key
    if (event.key === "Escape") {
      event.preventDefault()
      this.close()
      return
    }

    // Handle Tab key for focus trap
    if (event.key === "Tab") {
      this.handleTabKey(event)
    }

    // Handle Enter and Space on close button
    if ((event.key === "Enter" || event.key === " ") &&
        event.target.matches('[data-action*="modal#close"]')) {
      event.preventDefault()
      this.close()
    }
  }

  // Handle Tab key navigation (focus trap)
  handleTabKey(event) {
    const focusableElements = this.getFocusableElements()

    if (focusableElements.length === 0) return

    const firstElement = focusableElements[0]
    const lastElement = focusableElements[focusableElements.length - 1]

    // If Shift+Tab on first element, focus last element
    if (event.shiftKey && document.activeElement === firstElement) {
      event.preventDefault()
      lastElement.focus()
      return
    }

    // If Tab on last element, focus first element
    if (!event.shiftKey && document.activeElement === lastElement) {
      event.preventDefault()
      firstElement.focus()
      return
    }
  }

  // Get all focusable elements within the modal
  getFocusableElements() {
    const focusableSelectors = [
      'button:not([disabled])',
      'input:not([disabled])',
      'select:not([disabled])',
      'textarea:not([disabled])',
      'a[href]',
      '[tabindex]:not([tabindex="-1"])'
    ].join(', ')

    return Array.from(this.element.querySelectorAll(focusableSelectors))
      .filter(element => {
        return element.offsetWidth > 0 &&
               element.offsetHeight > 0 &&
               !element.disabled &&
               element.tabIndex !== -1
      })
  }

  // Focus the first focusable element
  focusFirstElement() {
    const focusableElements = this.getFocusableElements()

    if (focusableElements.length > 0) {
      focusableElements[0].focus()
    } else {
      // If no focusable elements, focus the modal container
      this.containerTarget.focus()
    }
  }

  // Set up focus trap
  setupFocusTrap() {
    // Make the container focusable if it's not already
    if (!this.hasContainerTarget) return

    if (this.containerTarget.tabIndex === -1) {
      this.containerTarget.tabIndex = 0
    }

    // Ensure proper ARIA attributes
    this.ensureAccessibilityAttributes()
  }

  // Ensure proper accessibility attributes
  ensureAccessibilityAttributes() {
    // Set role if not already set
    if (!this.element.getAttribute('role')) {
      this.element.setAttribute('role', 'dialog')
    }

    // Ensure aria-modal is set when open
    if (this.element.open) {
      this.element.setAttribute('aria-modal', 'true')
    }

    // Note: Don't use aria-hidden on <dialog> elements - the browser handles
    // visibility automatically via the open attribute

    // Ensure proper labeling
    const titleElement = this.element.querySelector('[id$="-title"]')
    const descriptionElement = this.element.querySelector('[id$="-description"]')

    if (titleElement && !this.element.getAttribute('aria-labelledby')) {
      this.element.setAttribute('aria-labelledby', titleElement.id)
    }

    if (descriptionElement && !this.element.getAttribute('aria-describedby')) {
      this.element.setAttribute('aria-describedby', descriptionElement.id)
    }
  }

  // Update accessibility attributes when opening
  updateAccessibilityOnOpen() {
    this.element.setAttribute('aria-modal', 'true')
    // Note: Don't manipulate aria-hidden on <dialog> - browser handles it

    // Announce to screen readers
    this.announceToScreenReader('Modal opened')
  }

  // Update accessibility attributes when closing
  updateAccessibilityOnClose() {
    this.element.removeAttribute('aria-modal')
    // Note: Don't use aria-hidden on <dialog> elements - the browser
    // automatically handles visibility via the open attribute

    // Announce to screen readers
    this.announceToScreenReader('Modal closed')
  }

  // Announce messages to screen readers
  announceToScreenReader(message) {
    const announcement = document.createElement('div')
    announcement.setAttribute('aria-live', 'polite')
    announcement.setAttribute('aria-atomic', 'true')
    announcement.className = 'sr-only'
    announcement.textContent = message

    document.body.appendChild(announcement)

    // Remove after announcement
    setTimeout(() => {
      document.body.removeChild(announcement)
    }, 1000)
  }

  // Handle backdrop click
  backdropClicked(event) {
    // Only close if clicking directly on backdrop, not on modal content
    if (event.target === event.currentTarget) {
      this.close()
    }
  }

  // Utility method to open modal from external triggers
  static openModal(modalId) {
    const modal = document.getElementById(modalId)
    if (modal && modal.dataset.controller?.includes('modal')) {
      const controller = this.application.getControllerForElementAndIdentifier(modal, 'modal')
      if (controller) {
        controller.open()
      }
    }
  }

  // Utility method to close modal from external triggers
  static closeModal(modalId) {
    const modal = document.getElementById(modalId)
    if (modal && modal.dataset.controller?.includes('modal')) {
      const controller = this.application.getControllerForElementAndIdentifier(modal, 'modal')
      if (controller) {
        controller.close()
      }
    }
  }
}
