import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="auto-resize"
// Auto-expands textarea to fit content
export default class extends Controller {
  connect() {
    this.resize()
  }

  resize() {
    this.element.style.height = 'auto'
    this.element.style.height = this.element.scrollHeight + 'px'
  }

  input() {
    this.resize()
  }
}
