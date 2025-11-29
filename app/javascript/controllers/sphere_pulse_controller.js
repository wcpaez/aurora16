import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="sphere-pulse"
// Aurora16 AI Sphere - Subtle, organic, living entity
export default class extends Controller {
  static targets = ["sphere", "glow"]

  connect() {
    // Check for reduced motion preference
    const prefersReducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches
    
    // Only enable animations if user hasn't requested reduced motion
    if (!prefersReducedMotion) {
      // Add gentle pulsing animation
      this.sphereTarget.classList.add('sphere-pulse')
      
      // Track mouse position for subtle organic reactions
      this.boundMouseMove = this.handleMouseMove.bind(this)
      
      // Add event listener for proximity detection
      document.addEventListener('mousemove', this.boundMouseMove)
      
      // Idle floating animation
      this.startIdleFloat()
    }
    
    // Listen for changes to reduced motion preference
    this.mediaQuery = window.matchMedia('(prefers-reduced-motion: reduce)')
    this.mediaQuery.addEventListener('change', this.handleReducedMotionChange.bind(this))
  }
  
  handleReducedMotionChange(e) {
    if (e.matches) {
      // User enabled reduced motion - stop all animations
      this.stopAnimations()
    } else {
      // User disabled reduced motion - restart animations
      this.startAnimations()
    }
  }
  
  startAnimations() {
    if (!this.sphereTarget.classList.contains('sphere-pulse')) {
      this.sphereTarget.classList.add('sphere-pulse')
      this.boundMouseMove = this.handleMouseMove.bind(this)
      document.addEventListener('mousemove', this.boundMouseMove)
      this.startIdleFloat()
    }
  }
  
  stopAnimations() {
    this.sphereTarget.classList.remove('sphere-pulse')
    if (this.boundMouseMove) {
      document.removeEventListener('mousemove', this.boundMouseMove)
    }
    if (this.idleAnimation) {
      clearInterval(this.idleAnimation)
      this.idleAnimation = null
    }
    // Reset transform to default position
    this.sphereTarget.style.transform = ''
    this.sphereTarget.style.transition = ''
    if (this.hasGlowTarget) {
      this.glowTarget.style.opacity = ''
      this.glowTarget.style.transition = ''
    }
  }

  startIdleFloat() {
    // Very subtle idle movement - like floating in space
    let time = 0
    this.idleAnimation = setInterval(() => {
      if (!this.isNearMouse) {
        time += 0.02
        const floatX = Math.sin(time) * 1.5
        const floatY = Math.cos(time * 0.7) * 1.5
        this.sphereTarget.style.transform = `translate(${floatX}px, ${floatY}px)`
      }
    }, 50)
  }

  handleMouseMove(event) {
    const rect = this.sphereTarget.getBoundingClientRect()
    const sphereCenterX = rect.left + rect.width / 2
    const sphereCenterY = rect.top + rect.height / 2
    
    // Calculate distance from mouse to sphere center
    const deltaX = event.clientX - sphereCenterX
    const deltaY = event.clientY - sphereCenterY
    const distance = Math.sqrt(deltaX * deltaX + deltaY * deltaY)
    
    // React when mouse is within detection range (300px)
    if (distance < 300) {
      this.isNearMouse = true
      
      // Calculate angle for directional response
      const angle = Math.atan2(deltaY, deltaX)
      
      // Very subtle movement towards mouse (max 2px)
      const intensity = Math.max(0, 1 - distance / 300) // 0 to 1
      const moveX = Math.cos(angle) * intensity * 2
      const moveY = Math.sin(angle) * intensity * 2
      
      // Apply transform with very smooth transition
      this.sphereTarget.style.transform = `translate(${moveX}px, ${moveY}px)`
      this.sphereTarget.style.transition = 'transform 1s cubic-bezier(0.25, 0.46, 0.45, 0.94)'
      
      // Subtle glow intensity increase when very close (within 150px)
      if (distance < 150 && this.hasGlowTarget) {
        const glowIntensity = Math.max(0, 1 - distance / 150)
        this.glowTarget.style.opacity = 0.4 + (glowIntensity * 0.3)
        this.glowTarget.style.transition = 'opacity 1s ease'
      }
    } else {
      this.isNearMouse = false
      
      // Reset glow to normal
      if (this.hasGlowTarget) {
        this.glowTarget.style.opacity = ''
      }
    }
  }

  disconnect() {
    // Clean up
    if (this.boundMouseMove) {
      document.removeEventListener('mousemove', this.boundMouseMove)
    }
    if (this.mediaQuery) {
      this.mediaQuery.removeEventListener('change', this.handleReducedMotionChange)
    }
    this.sphereTarget.classList.remove('sphere-pulse')
    if (this.idleAnimation) {
      clearInterval(this.idleAnimation)
    }
  }
}
