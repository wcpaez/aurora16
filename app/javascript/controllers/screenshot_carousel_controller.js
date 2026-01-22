import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["slide", "dot", "loader", "image"]
  static values = {
    interval: { type: Number, default: 4000 },
    currentIndex: { type: Number, default: 0 }
  }

  connect() {
    this.loadedImages = 0
    this.totalImages = this.imageTargets.length

    // Check if images are already loaded (cached)
    this.imageTargets.forEach(img => {
      if (img.complete && img.naturalHeight !== 0) {
        this.imageLoaded({ target: img })
      }
    })

    this.startAutoplay()
  }

  disconnect() {
    this.stopAutoplay()
  }

  imageLoaded(event) {
    const img = event.target

    // Fade in the loaded image
    img.classList.remove("opacity-0")
    img.classList.add("opacity-100")

    this.loadedImages++

    // Hide loader when first image is loaded
    if (this.loadedImages === 1 && this.hasLoaderTarget) {
      setTimeout(() => {
        this.loaderTarget.style.opacity = "0"
        setTimeout(() => {
          if (this.hasLoaderTarget) {
            this.loaderTarget.remove()
          }
        }, 300)
      }, 100)
    }
  }

  startAutoplay() {
    this.autoplayTimer = setInterval(() => {
      this.next()
    }, this.intervalValue)
  }

  stopAutoplay() {
    if (this.autoplayTimer) {
      clearInterval(this.autoplayTimer)
    }
  }

  next() {
    this.currentIndexValue = (this.currentIndexValue + 1) % this.slideTargets.length
    this.showSlide(this.currentIndexValue)
  }

  goToSlide(event) {
    // Stop autoplay when user manually navigates
    this.stopAutoplay()

    const index = parseInt(event.currentTarget.dataset.index)
    this.currentIndexValue = index
    this.showSlide(index)

    // Restart autoplay after 10 seconds
    setTimeout(() => {
      this.startAutoplay()
    }, 10000)
  }

  showSlide(index) {
    // Hide all slides
    this.slideTargets.forEach((slide, i) => {
      if (i === index) {
        slide.classList.remove("hidden")
        slide.classList.add("opacity-100")
      } else {
        slide.classList.add("hidden")
        slide.classList.remove("opacity-100")
      }
    })

    // Update dots
    this.dotTargets.forEach((dot, i) => {
      if (i === index) {
        dot.classList.remove("bg-neutral-400")
        dot.classList.add("bg-neutral-800")
        dot.classList.add("scale-125")
      } else {
        dot.classList.add("bg-neutral-400")
        dot.classList.remove("bg-neutral-800")
        dot.classList.remove("scale-125")
      }
    })
  }
}
