import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="nested-fields"
// Generic controller for dynamic nested fields (JSONB arrays)
export default class extends Controller {
  static targets = ["container", "template", "number"]
  static values = {
    fieldName: String,
    minItems: { type: Number, default: 0 }
  }

  connect() {
    // Ensure at least minItems exist
    if (this.minItemsValue > 0 && this.itemCount === 0) {
      for (let i = 0; i < this.minItemsValue; i++) {
        this.add()
      }
    }
    this.updateNumbers()
  }

  get itemCount() {
    return this.containerTarget.querySelectorAll('[data-nested-item]').length
  }

  add(event) {
    if (event) event.preventDefault()

    const template = this.templateTarget.innerHTML
    const index = Date.now() // Unique index
    const newFields = template.replace(/NEW_INDEX/g, index)

    this.containerTarget.insertAdjacentHTML('beforeend', newFields)
    this.updateNumbers()

    // Auto-resize new textareas
    const newItem = this.containerTarget.lastElementChild
    newItem.querySelectorAll('textarea').forEach(ta => {
      ta.style.height = 'auto'
      ta.style.height = ta.scrollHeight + 'px'
    })
  }

  remove(event) {
    event.preventDefault()

    const item = event.target.closest('[data-nested-item]')
    if (item && this.itemCount > this.minItemsValue) {
      item.remove()
      this.updateNumbers()
    }
  }

  updateNumbers() {
    const items = this.containerTarget.querySelectorAll('[data-nested-item]')
    items.forEach((item, index) => {
      const numberEl = item.querySelector('[data-nested-fields-target="number"]')
      if (numberEl) {
        numberEl.textContent = index + 1
      }
    })
  }
}
