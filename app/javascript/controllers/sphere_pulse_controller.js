import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="sphere-pulse"
export default class extends Controller {
  connect() {
    // Add pulsing animation class
    this.element.classList.add('sphere-pulse')
    
    // Start the breathing animation
    this.startPulse()
  }

  startPulse() {
    // The CSS animation will handle the pulsing effect
    // This method can be extended for more complex animations if needed
  }

  disconnect() {
    // Clean up if needed
    this.element.classList.remove('sphere-pulse')
  }
}
