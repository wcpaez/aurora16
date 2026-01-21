import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "mobileMenu",
    "mobileMenuButton",
    "hamburgerIcon",
    "closeIcon",
    "header",
    "logoText",
    "logoSubtext"
  ]

  static values = {
    isHome: Boolean
  }

  connect() {
    this.handleScroll = this.handleScroll.bind(this)
    this.handleResize = this.handleResize.bind(this)
    this.handleClickOutside = this.handleClickOutside.bind(this)

    // Only add scroll listener if we're on home page
    if (this.isHomeValue) {
      this.handleScroll()
      window.addEventListener("scroll", this.handleScroll, { passive: true })
    }

    window.addEventListener("resize", this.handleResize)
    document.addEventListener("click", this.handleClickOutside)
  }

  disconnect() {
    window.removeEventListener("scroll", this.handleScroll)
    window.removeEventListener("resize", this.handleResize)
    document.removeEventListener("click", this.handleClickOutside)
  }

  toggleMobile() {
    const isOpen = !this.mobileMenuTarget.classList.contains("hidden")
    if (isOpen) {
      this.closeMobileMenu()
    } else {
      this.openMobileMenu()
    }
  }

  openMobileMenu() {
    this.mobileMenuTarget.classList.remove("hidden")
    this.hamburgerIconTarget.classList.add("hidden")
    this.closeIconTarget.classList.remove("hidden")
    document.body.style.overflow = "hidden"
    this.mobileMenuTarget.querySelector("a")?.focus()
  }

  closeMobileMenu() {
    this.mobileMenuTarget.classList.add("hidden")
    this.hamburgerIconTarget.classList.remove("hidden")
    this.closeIconTarget.classList.add("hidden")
    document.body.style.overflow = ""
  }

  handleMobileNavClick() {
    this.closeMobileMenu()
  }

  handleScroll() {
    // Only do scroll effects on home page
    if (!this.isHomeValue) return

    const scrollY = window.scrollY
    const header = this.headerTarget

    if (scrollY > 50) {
      // Scrolled - white background
      header.classList.add("bg-white", "border-b", "border-slate-200", "shadow-sm")
      header.classList.remove("bg-transparent")

      // Update logo text colors
      this.logoTextTargets.forEach((text) => {
        text.classList.remove("text-white")
        text.classList.add("text-slate-900")
      })

      this.logoSubtextTargets.forEach((text) => {
        text.classList.remove("text-purple-200")
        text.classList.add("text-slate-600")
      })

      // Update mobile button
      if (this.hasMobileMenuButtonTarget) {
        this.mobileMenuButtonTarget.classList.remove("text-white", "hover:bg-white/10", "focus:ring-white")
        this.mobileMenuButtonTarget.classList.add("text-slate-700", "hover:bg-slate-100", "focus:ring-slate-900")
      }

      // Update mobile menu
      if (this.hasMobileMenuTarget) {
        this.mobileMenuTarget.classList.remove("border-white/20", "bg-purple-900/95")
        this.mobileMenuTarget.classList.add("border-slate-200", "bg-white")
      }
    } else {
      // At top - transparent
      header.classList.remove("bg-white", "border-b", "border-slate-200", "shadow-sm")
      header.classList.add("bg-transparent")

      // Update logo text colors
      this.logoTextTargets.forEach((text) => {
        text.classList.remove("text-slate-900")
        text.classList.add("text-white")
      })

      this.logoSubtextTargets.forEach((text) => {
        text.classList.remove("text-slate-600")
        text.classList.add("text-purple-200")
      })

      // Update mobile button
      if (this.hasMobileMenuButtonTarget) {
        this.mobileMenuButtonTarget.classList.remove("text-slate-700", "hover:bg-slate-100", "focus:ring-slate-900")
        this.mobileMenuButtonTarget.classList.add("text-white", "hover:bg-white/10", "focus:ring-white")
      }

      // Update mobile menu
      if (this.hasMobileMenuTarget) {
        this.mobileMenuTarget.classList.remove("border-slate-200", "bg-white")
        this.mobileMenuTarget.classList.add("border-white/20", "bg-purple-900/95")
      }
    }
  }

  handleResize() {
    if (window.innerWidth >= 768) {
      this.closeMobileMenu()
    }
  }

  handleClickOutside(event) {
    if (!this.element.contains(event.target) && !this.mobileMenuTarget.classList.contains("hidden")) {
      this.closeMobileMenu()
    }
  }

  get isMobileMenuOpen() {
    return !this.mobileMenuTarget.classList.contains("hidden")
  }
}
