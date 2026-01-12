import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["container", "template", "item"]

  add() {
    const content = this.templateTarget.innerHTML
    this.containerTarget.insertAdjacentHTML("beforeend", content)
  }

  remove(event) {
    const item = event.target.closest("[data-employability-field-target='item']")
    if (this.itemTargets.length > 1) {
      item.remove()
    } else {
      item.querySelector("input").value = ""
      item.querySelector("textarea").value = ""
    }
  }
}
