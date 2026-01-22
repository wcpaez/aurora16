import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["slide", "dot"]
  static values = {
    interval: { type: Number, default: 4000 },
    currentIndex: { type: Number, default: 0 }
  }

  connect() {
    this.startAutoplay()
  }

  disconnect() {
    this.stopAutoplay()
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
