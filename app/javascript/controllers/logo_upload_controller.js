import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="logo-upload"
export default class extends Controller {
  static targets = ["input", "preview", "dropzone", "fileName", "fileSize", "error"]

  connect() {
    this.setupDragAndDrop()
  }

  setupDragAndDrop() {
    const dropzone = this.dropzoneTarget

    // Prevent default drag behaviors
    ;['dragenter', 'dragover', 'dragleave', 'drop'].forEach(eventName => {
      dropzone.addEventListener(eventName, this.preventDefaults, false)
      document.body.addEventListener(eventName, this.preventDefaults, false)
    })

    // Highlight drop zone when item is dragged over it
    ;['dragenter', 'dragover'].forEach(eventName => {
      dropzone.addEventListener(eventName, () => this.highlight(), false)
    })

    ;['dragleave', 'drop'].forEach(eventName => {
      dropzone.addEventListener(eventName, () => this.unhighlight(), false)
    })

    // Handle dropped files
    dropzone.addEventListener('drop', (e) => this.handleDrop(e), false)
  }

  preventDefaults(e) {
    e.preventDefault()
    e.stopPropagation()
  }

  highlight() {
    this.dropzoneTarget.classList.add('border-primary-500', 'bg-primary-50')
    this.dropzoneTarget.classList.remove('border-neutral-300')
  }

  unhighlight() {
    this.dropzoneTarget.classList.remove('border-primary-500', 'bg-primary-50')
    this.dropzoneTarget.classList.add('border-neutral-300')
  }

  handleDrop(e) {
    const dt = e.dataTransfer
    const files = dt.files

    if (files.length > 0) {
      this.inputTarget.files = files
      this.handleFileSelect({ target: this.inputTarget })
    }
  }

  handleFileSelect(event) {
    const file = event.target.files[0]

    if (!file) {
      this.clearPreview()
      return
    }

    // Clear previous errors
    this.clearError()

    // Validate file type
    const validTypes = ['image/png', 'image/jpg', 'image/jpeg', 'image/svg+xml']
    if (!validTypes.includes(file.type)) {
      this.showError('El archivo debe ser PNG, JPG, JPEG o SVG')
      this.clearPreview()
      return
    }

    // Validate file size (5MB)
    const maxSize = 5 * 1024 * 1024 // 5MB in bytes
    if (file.size > maxSize) {
      this.showError('El archivo debe ser menor a 5MB')
      this.clearPreview()
      return
    }

    // Show file info
    if (this.hasFileNameTarget) {
      this.fileNameTarget.textContent = file.name
    }
    if (this.hasFileSizeTarget) {
      this.fileSizeTarget.textContent = this.formatFileSize(file.size)
    }

    // Show preview
    this.showPreview(file)
  }

  showPreview(file) {
    const reader = new FileReader()

    reader.onload = (e) => {
      if (this.hasPreviewTarget) {
        this.previewTarget.src = e.target.result
        this.previewTarget.classList.remove('hidden')
      }
    }

    reader.readAsDataURL(file)
  }

  clearPreview() {
    if (this.hasPreviewTarget) {
      this.previewTarget.src = ''
      this.previewTarget.classList.add('hidden')
    }
    if (this.hasFileNameTarget) {
      this.fileNameTarget.textContent = ''
    }
    if (this.hasFileSizeTarget) {
      this.fileSizeTarget.textContent = ''
    }
  }

  showError(message) {
    if (this.hasErrorTarget) {
      this.errorTarget.textContent = message
      this.errorTarget.classList.remove('hidden')
    }
  }

  clearError() {
    if (this.hasErrorTarget) {
      this.errorTarget.textContent = ''
      this.errorTarget.classList.add('hidden')
    }
  }

  formatFileSize(bytes) {
    if (bytes === 0) return '0 Bytes'
    const k = 1024
    const sizes = ['Bytes', 'KB', 'MB', 'GB']
    const i = Math.floor(Math.log(bytes) / Math.log(k))
    return Math.round(bytes / Math.pow(k, i) * 100) / 100 + ' ' + sizes[i]
  }

  triggerFileInput() {
    this.inputTarget.click()
  }

  removeFile() {
    this.inputTarget.value = ''
    this.clearPreview()
    this.clearError()
  }
}
