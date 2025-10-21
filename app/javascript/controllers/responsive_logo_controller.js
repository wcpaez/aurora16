import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="responsive-logo"
export default class extends Controller {
  static targets = ["desktop", "mobile", "desktopImage", "mobileImage"]
  static values = { context: String }

  connect() {
    this.handleResize = this.handleResize.bind(this)
    this.handleResize() // Initial check
    window.addEventListener('resize', this.handleResize)
  }

  disconnect() {
    window.removeEventListener('resize', this.handleResize)
  }

  handleResize() {
    const isMobile = window.innerWidth < 768 // md breakpoint in Tailwind

    if (this.hasDesktopTarget && this.hasMobileTarget) {
      if (isMobile) {
        this.desktopTarget.classList.add('hidden')
        this.desktopTarget.classList.remove('block')
        this.mobileTarget.classList.remove('hidden')
        this.mobileTarget.classList.add('block')
      } else {
        this.mobileTarget.classList.add('hidden')
        this.mobileTarget.classList.remove('block')
        this.desktopTarget.classList.remove('hidden')
        this.desktopTarget.classList.add('block')
      }
    }

    // Dispatch custom event for other components that might need to know about logo changes
    this.dispatch('logoChanged', {
      detail: {
        isMobile: isMobile,
        breakpoint: 768
      }
    })
  }

  // Method to programmatically switch logo variant
  switchVariant(variant) {
    if (this.hasDesktopImageTarget) {
      this.desktopImageTarget.classList.remove('filter', 'drop-shadow-2xl', 'hover:scale-105')

      switch(variant) {
        case 'hero':
          this.desktopImageTarget.classList.add('filter', 'drop-shadow-2xl')
          break
        case 'navigation':
          this.desktopImageTarget.classList.add('hover:scale-105')
          break
      }
    }

    if (this.hasMobileImageTarget) {
      this.mobileImageTarget.classList.remove('filter', 'drop-shadow-2xl', 'hover:scale-105')

      switch(variant) {
        case 'hero':
          this.mobileImageTarget.classList.add('filter', 'drop-shadow-2xl')
          break
        case 'navigation':
          this.mobileImageTarget.classList.add('hover:scale-105')
          break
      }
    }
  }

  // Method to handle logo loading states
  handleImageLoad(event) {
    const image = event.target
    // Logo is already visible, just ensure it stays visible
    image.classList.add('opacity-100')
  }

  // Method to handle logo loading errors
  handleImageError(event) {
    const image = event.target
    console.warn('Logo image failed to load:', image.src)

    // Fallback to a default image or hide the logo
    if (image.src.includes('logo-mobile.png')) {
      image.src = image.src.replace('logo-mobile.png', 'logo-desktop.png')
    }
  }
}
