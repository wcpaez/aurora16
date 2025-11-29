import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="navigation"
export default class extends Controller {
  static targets = [
    "mobileMenu",
    "mobileMenuButton",
    "hamburgerIcon",
    "closeIcon",
    "navLink",
    "mobileNavLink"
  ]
  static values = { transparent: Boolean }

  connect() {
    this.handleScroll = this.handleScroll.bind(this)
    this.handleResize = this.handleResize.bind(this)
    this.handleClickOutside = this.handleClickOutside.bind(this)
    this.handleKeyDown = this.handleKeyDown.bind(this)

    // Initialize scroll behavior
    this.handleScroll()
    window.addEventListener('scroll', this.handleScroll, { passive: true })
    window.addEventListener('resize', this.handleResize)

    // Close mobile menu when clicking outside
    document.addEventListener('click', this.handleClickOutside)

    // Handle keyboard navigation (Escape key to close menu)
    document.addEventListener('keydown', this.handleKeyDown)

    // Initialize active section highlighting
    this.initializeActiveSection()
  }

  disconnect() {
    window.removeEventListener('scroll', this.handleScroll)
    window.removeEventListener('resize', this.handleResize)
    document.removeEventListener('click', this.handleClickOutside)
    document.removeEventListener('keydown', this.handleKeyDown)
  }

  // Toggle mobile menu visibility
  toggleMobile() {
    const isOpen = !this.mobileMenuTarget.classList.contains('hidden')

    if (isOpen) {
      this.closeMobileMenu()
    } else {
      this.openMobileMenu()
    }
  }

  // Open mobile menu
  openMobileMenu() {
    this.mobileMenuTarget.classList.remove('hidden')
    this.hamburgerIconTarget.classList.add('hidden')
    this.closeIconTarget.classList.remove('hidden')

    // Add animation classes
    this.mobileMenuTarget.classList.add('animate-slide-down')

    // Prevent body scroll when menu is open
    document.body.style.overflow = 'hidden'

    // Focus management for accessibility
    this.mobileMenuTarget.querySelector('a')?.focus()
  }

  // Close mobile menu
  closeMobileMenu() {
    this.mobileMenuTarget.classList.add('hidden')
    this.hamburgerIconTarget.classList.remove('hidden')
    this.closeIconTarget.classList.add('hidden')

    // Remove animation classes
    this.mobileMenuTarget.classList.remove('animate-slide-down')

    // Restore body scroll
    document.body.style.overflow = ''
  }

  // Handle mobile navigation link clicks
  handleMobileNavClick(event) {
    const href = event.currentTarget.getAttribute('href')

    // Close mobile menu
    this.closeMobileMenu()

    // Handle smooth scrolling for anchor links
    if (href && href.startsWith('#')) {
      event.preventDefault()
      this.smoothScrollToSection(href)
    }
  }

  // Smooth scroll to section
  smoothScroll(event) {
    const href = event.currentTarget.getAttribute('href')

    if (href && href.startsWith('#')) {
      event.preventDefault()
      this.smoothScrollToSection(href)
    }
  }

  // Smooth scroll implementation
  smoothScrollToSection(targetId) {
    const targetElement = document.querySelector(targetId)

    if (targetElement) {
      const navHeight = this.element.offsetHeight
      const targetPosition = targetElement.offsetTop - navHeight - 20 // 20px extra padding

      window.scrollTo({
        top: targetPosition,
        behavior: 'smooth'
      })

      // Update active section after scroll
      setTimeout(() => {
        this.updateActiveSection(targetId)
      }, 500)
    }
  }

  // Handle scroll events for navigation transparency and active sections
  handleScroll() {
    const scrollY = window.scrollY
    const nav = this.element

    // Navigation blur effect for Neo-Academia theme
    if (scrollY > 20) {
      nav.classList.add('backdrop-blur', 'bg-white/95', 'shadow-md')
      nav.classList.remove('bg-white', 'shadow-sm')
    } else {
      nav.classList.remove('backdrop-blur', 'bg-white/95', 'shadow-md')
      nav.classList.add('bg-white', 'shadow-sm')
    }

    // Update active section highlighting
    this.updateActiveSectionOnScroll()
  }

  // Handle window resize
  handleResize() {
    // Close mobile menu on desktop
    if (window.innerWidth >= 1024) { // lg breakpoint
      this.closeMobileMenu()
    }
  }

  // Handle clicks outside mobile menu
  handleClickOutside(event) {
    if (!this.element.contains(event.target) &&
        !this.mobileMenuTarget.classList.contains('hidden')) {
      this.closeMobileMenu()
    }
  }

  // Handle keyboard navigation
  handleKeyDown(event) {
    // Close mobile menu on Escape key
    if (event.key === 'Escape' && this.isMobileMenuOpen) {
      this.closeMobileMenu()
      // Return focus to menu button
      this.mobileMenuButtonTarget.focus()
    }
  }

  // Initialize active section highlighting
  initializeActiveSection() {
    this.sections = [
      { id: '#hero', element: document.querySelector('#hero') },
      { id: '#institutes', element: document.querySelector('#institutes') },
      { id: '#value-proposition', element: document.querySelector('#value-proposition') },
      { id: '#how-it-works', element: document.querySelector('#how-it-works') },
      { id: '#features', element: document.querySelector('#features') },
      { id: '#testimonials', element: document.querySelector('#testimonials') },
      { id: '#plans', element: document.querySelector('#plans') },
      { id: '#contact', element: document.querySelector('#contact') },
      { id: '#trust', element: document.querySelector('#trust') },
      { id: '#cta', element: document.querySelector('#cta') }
    ].filter(section => section.element) // Only keep sections that exist
  }

  // Update active section based on scroll position
  updateActiveSectionOnScroll() {
    if (!this.sections || this.sections.length === 0) return

    const scrollY = window.scrollY
    const navHeight = this.element.offsetHeight
    const windowHeight = window.innerHeight

    let activeSection = null

    // Find the section that's currently in view
    for (const section of this.sections) {
      const rect = section.element.getBoundingClientRect()
      const sectionTop = scrollY + rect.top - navHeight - 100 // 100px offset
      const sectionBottom = sectionTop + rect.height

      if (scrollY >= sectionTop && scrollY < sectionBottom) {
        activeSection = section.id
        break
      }
    }

    // If we're near the bottom of the page, highlight the last section
    if (!activeSection && (window.innerHeight + scrollY) >= document.body.offsetHeight - 100) {
      activeSection = this.sections[this.sections.length - 1]?.id
    }

    this.updateActiveSection(activeSection)
  }

  // Update active section highlighting
  updateActiveSection(activeId) {
    // Remove active class from all navigation links
    this.navLinkTargets.forEach(link => {
      link.classList.remove('text-slate-900', 'font-semibold')
      link.classList.add('text-slate-700')
    })

    this.mobileNavLinkTargets.forEach(link => {
      link.classList.remove('text-slate-900', 'font-semibold', 'bg-slate-100')
      link.classList.add('text-slate-700')
    })

    // Add active class to current section link
    if (activeId) {
      const activeDesktopLink = this.navLinkTargets.find(link =>
        link.getAttribute('href') === activeId
      )
      const activeMobileLink = this.mobileNavLinkTargets.find(link =>
        link.getAttribute('href') === activeId
      )

      if (activeDesktopLink) {
        activeDesktopLink.classList.remove('text-slate-700')
        activeDesktopLink.classList.add('text-slate-900', 'font-semibold')
      }

      if (activeMobileLink) {
        activeMobileLink.classList.remove('text-slate-700')
        activeMobileLink.classList.add('text-slate-900', 'font-semibold', 'bg-slate-100')
      }
    }
  }

  // Method to programmatically set active section (useful for other controllers)
  setActiveSection(sectionId) {
    this.updateActiveSection(sectionId)
  }

  // Method to check if mobile menu is open
  get isMobileMenuOpen() {
    return !this.mobileMenuTarget.classList.contains('hidden')
  }

  // Method to get current active section
  get activeSection() {
    const activeLink = this.navLinkTargets.find(link =>
      link.classList.contains('text-slate-900') && link.classList.contains('font-semibold')
    )
    return activeLink ? activeLink.getAttribute('href') : null
  }
}
