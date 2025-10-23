import { Controller } from "@hotwired/stimulus"

// Flash message controller with auto-dismiss functionality
export default class extends Controller {
  static targets = ["message"]
  static values = {
    autoDismiss: { type: Boolean, default: true },
    dismissAfter: { type: Number, default: 5000 }
  }

  connect() {
    if (this.autoDismissValue) {
      this.messageTargets.forEach((message) => {
        this.scheduleAutoDismiss(message)
      })
    }
  }

  scheduleAutoDismiss(message) {
    setTimeout(() => {
      this.dismissMessage(message)
    }, this.dismissAfterValue)
  }

  dismiss(event) {
    const message = event.currentTarget.closest('[data-flash-target="message"]')
    this.dismissMessage(message)
  }

  dismissMessage(message) {
    message.style.transition = "opacity 300ms ease-out, transform 300ms ease-out"
    message.style.opacity = "0"
    message.style.transform = "translateX(100%)"

    setTimeout(() => {
      message.remove()
    }, 300)
  }
}
