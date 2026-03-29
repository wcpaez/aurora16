import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="form-validation"
export default class extends Controller {
  validateDates(event) {
    const form = this.element
    const activeFrom = form.querySelector('[name*="active_from"]')
    const activeUntil = form.querySelector('[name*="active_until"]')

    if (!activeFrom || !activeUntil) return

    const fromDate = new Date(activeFrom.value)
    const untilDate = new Date(activeUntil.value)

    if (activeFrom.value && activeUntil.value && fromDate >= untilDate) {
      activeUntil.setCustomValidity('La fecha de fin debe ser posterior a la fecha de inicio')
    } else {
      activeUntil.setCustomValidity('')
    }
  }
}
