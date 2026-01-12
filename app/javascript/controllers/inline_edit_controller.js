import { Controller } from "@hotwired/stimulus"

// Inline edit controller for editable fields
// Handles click-to-edit functionality with save/cancel buttons
export default class extends Controller {
  static targets = ["field"]
  static values = { url: String }

  connect() {
    this.fieldTargets.forEach(field => {
      const display = field.querySelector('[data-inline-edit-target="display"]')
      const editor = field.querySelector('[data-inline-edit-target="editor"]')
      const input = field.querySelector('[data-inline-edit-target="input"]')
      const saveBtn = field.querySelector('[data-inline-edit-target="saveBtn"]')
      const cancelBtn = field.querySelector('[data-inline-edit-target="cancelBtn"]')

      if (display && editor && input) {
        display.addEventListener('click', () => this.startEdit(field))
        input.addEventListener('keydown', (e) => this.handleKeydown(e, field))
        if (saveBtn) saveBtn.addEventListener('click', () => this.save(field))
        if (cancelBtn) cancelBtn.addEventListener('click', () => this.cancel(field))
      }
    })
  }

  startEdit(field) {
    const display = field.querySelector('[data-inline-edit-target="display"]')
    const editor = field.querySelector('[data-inline-edit-target="editor"]')
    const input = field.querySelector('[data-inline-edit-target="input"]')

    display.style.display = 'none'
    editor.style.display = 'flex'
    input.focus()
    input.select()
  }

  handleKeydown(event, field) {
    if (event.key === 'Enter') {
      event.preventDefault()
      this.save(field)
    } else if (event.key === 'Escape') {
      this.cancel(field)
    }
  }

  cancel(field) {
    const display = field.querySelector('[data-inline-edit-target="display"]')
    const editor = field.querySelector('[data-inline-edit-target="editor"]')
    const input = field.querySelector('[data-inline-edit-target="input"]')

    // Restore original value
    const displayText = display.childNodes[0].textContent.trim()
    input.value = displayText !== input.placeholder ? displayText : ''

    editor.style.display = 'none'
    display.style.display = 'inline-flex'
  }

  async save(field) {
    const display = field.querySelector('[data-inline-edit-target="display"]')
    const editor = field.querySelector('[data-inline-edit-target="editor"]')
    const input = field.querySelector('[data-inline-edit-target="input"]')
    const fieldName = field.dataset.field
    const newValue = input.value.trim()

    // Hide editor, show display
    editor.style.display = 'none'
    display.style.display = 'inline-flex'

    // Update display text (use placeholder if empty)
    const displayText = newValue || input.placeholder
    display.childNodes[0].textContent = displayText + ' '

    // Save to server
    try {
      const response = await fetch(this.urlValue, {
        method: 'PATCH',
        headers: {
          'Content-Type': 'application/json',
          'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content,
          'Accept': 'application/json'
        },
        body: JSON.stringify({
          teaching_assignment: { [fieldName]: newValue }
        })
      })

      if (!response.ok) {
        console.error('Failed to save')
      }
    } catch (error) {
      console.error('Error saving:', error)
    }
  }
}
