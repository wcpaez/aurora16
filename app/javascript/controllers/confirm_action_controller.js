import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="confirm-action"
// This controller triggers the global confirm dialog
export default class extends Controller {
  open(event) {
    event.preventDefault()
    event.stopPropagation()

    const trigger = event.currentTarget
    const title = trigger.dataset.confirmTitle
    const description = trigger.dataset.confirmDescription
    const confirmText = trigger.dataset.confirmText
    const action = trigger.dataset.confirmAction
    const method = trigger.dataset.confirmMethod || "post"
    const variant = trigger.dataset.confirmVariant || "danger"

    // Dispatch custom event to open the global dialog
    document.dispatchEvent(new CustomEvent("confirm-dialog:open", {
      detail: { title, description, confirmText, action, method, variant }
    }))
  }
}
