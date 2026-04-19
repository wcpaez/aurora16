import { Controller } from "@hotwired/stimulus"

// Opens a sibling <dialog data-controller="modal"> by id without inline onclick.
// Usage:
//   data-controller="modal-opener"
//   data-modal-opener-target-id-value="<modal element id>"
//   data-action="click->modal-opener#open"
export default class extends Controller {
  static values = { targetId: String }

  open(event) {
    event?.preventDefault()
    const dialog = document.getElementById(this.targetIdValue)
    if (!dialog) return

    if (typeof dialog.showModal === "function") {
      dialog.showModal()
    } else {
      dialog.setAttribute("open", "")
    }
  }
}
