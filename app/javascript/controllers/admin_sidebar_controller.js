import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["sidebar", "mobileSidebar", "backdrop"]

  toggle() {
    this.mobileSidebarTarget.classList.toggle("-translate-x-full")
    this.backdropTarget.classList.toggle("hidden")
  }

  close() {
    this.mobileSidebarTarget.classList.add("-translate-x-full")
    this.backdropTarget.classList.add("hidden")
  }
}
