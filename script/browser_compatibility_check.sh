#!/bin/bash

# Browser Compatibility Check Script for Aurora16 Landing Page
# This script helps verify browser compatibility and provides testing guidance

set -e

echo "🌐 Aurora16 Landing Page - Browser Compatibility Check"
echo "========================================================"
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Check if server is running
check_server() {
  echo "📡 Checking if Rails server is running..."
  if curl -s http://localhost:3000 > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} Server is running on http://localhost:3000"
    return 0
  else
    echo -e "${RED}✗${NC} Server is not running"
    echo "   Please start the server with: bin/rails server"
    return 1
  fi
}

# Display browser testing instructions
show_browser_instructions() {
  echo ""
  echo "🧪 Browser Testing Instructions"
  echo "================================"
  echo ""
  echo "1. Chrome (Latest)"
  echo "   - Open: http://localhost:3000"
  echo "   - DevTools: F12 or Cmd+Option+I"
  echo "   - Responsive Mode: Ctrl+Shift+M or Cmd+Option+M"
  echo "   - Performance: DevTools > Performance tab"
  echo ""
  echo "2. Firefox (Latest)"
  echo "   - Open: http://localhost:3000"
  echo "   - DevTools: F12 or Cmd+Option+I"
  echo "   - Responsive Mode: Ctrl+Shift+M or Cmd+Option+M"
  echo "   - Performance: DevTools > Performance tab"
  echo ""
  echo "3. Safari (Latest)"
  echo "   - Open: http://localhost:3000"
  echo "   - Web Inspector: Cmd+Option+I"
  echo "   - Responsive Mode: Enter Responsive Design Mode"
  echo "   - Performance: Web Inspector > Timelines"
  echo ""
  echo "4. Edge (Latest)"
  echo "   - Open: http://localhost:3000"
  echo "   - DevTools: F12 or Cmd+Option+I"
  echo "   - Responsive Mode: Ctrl+Shift+M or Cmd+Option+M"
  echo "   - Performance: DevTools > Performance tab"
  echo ""
}

# Display reduced motion testing instructions
show_reduced_motion_instructions() {
  echo ""
  echo "♿ Reduced Motion Testing"
  echo "========================="
  echo ""
  echo "Enable Reduced Motion in your OS:"
  echo ""
  echo "macOS:"
  echo "  System Preferences > Accessibility > Display > Reduce motion"
  echo ""
  echo "Windows 10/11:"
  echo "  Settings > Ease of Access > Display > Show animations (Turn OFF)"
  echo ""
  echo "Linux (GNOME):"
  echo "  Settings > Universal Access > Reduce Animation"
  echo ""
  echo "Browser DevTools (for testing):"
  echo ""
  echo "Chrome/Edge:"
  echo "  DevTools > Rendering tab > Emulate CSS media feature prefers-reduced-motion"
  echo ""
  echo "Firefox:"
  echo "  about:config > ui.prefersReducedMotion = 1"
  echo ""
  echo "Safari:"
  echo "  Develop > Experimental Features > Prefers Reduced Motion"
  echo ""
  echo "Test Page:"
  echo "  Open: file://$(pwd)/tmp/test_reduced_motion.html"
  echo ""
}

# Display viewport testing matrix
show_viewport_matrix() {
  echo ""
  echo "📱 Viewport Testing Matrix"
  echo "=========================="
  echo ""
  printf "%-15s %-10s %-30s\n" "Device" "Width" "Description"
  printf "%-15s %-10s %-30s\n" "-------" "-----" "-----------"
  printf "%-15s %-10s %-30s\n" "Mobile" "375px" "iPhone SE, small phones"
  printf "%-15s %-10s %-30s\n" "Mobile" "390px" "iPhone 12/13/14"
  printf "%-15s %-10s %-30s\n" "Mobile" "414px" "iPhone Plus models"
  printf "%-15s %-10s %-30s\n" "Tablet" "768px" "iPad portrait"
  printf "%-15s %-10s %-30s\n" "Tablet" "1024px" "iPad landscape"
  printf "%-15s %-10s %-30s\n" "Desktop" "1280px" "Small laptop"
  printf "%-15s %-10s %-30s\n" "Desktop" "1440px" "Standard laptop"
  printf "%-15s %-10s %-30s\n" "Desktop" "1920px" "Full HD desktop"
  echo ""
}

# Display animation checklist
show_animation_checklist() {
  echo ""
  echo "🎬 Animation Performance Checklist"
  echo "==================================="
  echo ""
  echo "Target: 60fps for all animations"
  echo ""
  echo "Animations to verify:"
  echo "  [ ] Fade-up animations (0.45s duration)"
  echo "  [ ] Sphere floating animation (4s duration)"
  echo "  [ ] Sphere pulse animation (4s duration)"
  echo "  [ ] Smooth scroll behavior"
  echo "  [ ] Hover transitions"
  echo ""
  echo "Performance testing:"
  echo "  1. Open DevTools > Performance tab"
  echo "  2. Start recording"
  echo "  3. Scroll through entire page"
  echo "  4. Stop recording"
  echo "  5. Check frame rate (should be ~60fps)"
  echo "  6. Check for layout shifts (should be zero)"
  echo ""
}

# Display feature checklist
show_feature_checklist() {
  echo ""
  echo "✅ Feature Testing Checklist"
  echo "============================"
  echo ""
  echo "Layout & Structure:"
  echo "  [ ] Sticky header remains fixed on scroll"
  echo "  [ ] All sections render correctly"
  echo "  [ ] Grid layouts adapt responsively"
  echo "  [ ] Typography renders correctly (serif/sans-serif)"
  echo "  [ ] Images and SVG icons display properly"
  echo ""
  echo "Interactions:"
  echo "  [ ] Navigation links work (smooth scroll)"
  echo "  [ ] All buttons are clickable"
  echo "  [ ] Hamburger menu works on mobile"
  echo "  [ ] Focus states are visible"
  echo "  [ ] Keyboard navigation works"
  echo ""
  echo "Animations (when motion enabled):"
  echo "  [ ] Fade-up animations work"
  echo "  [ ] Sphere floating animation works"
  echo "  [ ] Sphere pulse animation works"
  echo "  [ ] Hover transitions work"
  echo ""
  echo "Reduced Motion:"
  echo "  [ ] All animations disabled when enabled"
  echo "  [ ] All functionality still works"
  echo "  [ ] Content immediately visible"
  echo "  [ ] No layout issues"
  echo ""
}

# Generate test report template
generate_test_report() {
  local report_file="tmp/browser_test_report_$(date +%Y%m%d_%H%M%S).md"
  
  cat > "$report_file" << 'EOF'
# Browser Compatibility Test Report

**Date:** [Test Date]
**Tester:** [Your Name]
**Landing Page Version:** [Version/Commit]

---

## Test Environment

- **OS:** [Operating System and Version]
- **Screen Resolution:** [Resolution]
- **Network:** [Connection Type]

---

## Browser Test Results

### Chrome (Latest)

**Version:** [Version Number]

| Feature | Status | Notes |
|---------|--------|-------|
| Layout | ✅ / ❌ | |
| Animations | ✅ / ❌ | |
| Performance (60fps) | ✅ / ❌ | |
| Sticky Header | ✅ / ❌ | |
| Smooth Scroll | ✅ / ❌ | |
| Grid Layouts | ✅ / ❌ | |
| Typography | ✅ / ❌ | |
| SVG Icons | ✅ / ❌ | |
| Focus States | ✅ / ❌ | |
| Reduced Motion | ✅ / ❌ | |

**Issues Found:**
1. [Issue description]

---

### Firefox (Latest)

**Version:** [Version Number]

| Feature | Status | Notes |
|---------|--------|-------|
| Layout | ✅ / ❌ | |
| Animations | ✅ / ❌ | |
| Performance (60fps) | ✅ / ❌ | |
| Sticky Header | ✅ / ❌ | |
| Smooth Scroll | ✅ / ❌ | |
| Grid Layouts | ✅ / ❌ | |
| Typography | ✅ / ❌ | |
| SVG Icons | ✅ / ❌ | |
| Focus States | ✅ / ❌ | |
| Reduced Motion | ✅ / ❌ | |

**Issues Found:**
1. [Issue description]

---

### Safari (Latest)

**Version:** [Version Number]

| Feature | Status | Notes |
|---------|--------|-------|
| Layout | ✅ / ❌ | |
| Animations | ✅ / ❌ | |
| Performance (60fps) | ✅ / ❌ | |
| Sticky Header | ✅ / ❌ | |
| Smooth Scroll | ✅ / ❌ | |
| Grid Layouts | ✅ / ❌ | |
| Typography | ✅ / ❌ | |
| SVG Icons | ✅ / ❌ | |
| Focus States | ✅ / ❌ | |
| Reduced Motion | ✅ / ❌ | |

**Issues Found:**
1. [Issue description]

---

### Edge (Latest)

**Version:** [Version Number]

| Feature | Status | Notes |
|---------|--------|-------|
| Layout | ✅ / ❌ | |
| Animations | ✅ / ❌ | |
| Performance (60fps) | ✅ / ❌ | |
| Sticky Header | ✅ / ❌ | |
| Smooth Scroll | ✅ / ❌ | |
| Grid Layouts | ✅ / ❌ | |
| Typography | ✅ / ❌ | |
| SVG Icons | ✅ / ❌ | |
| Focus States | ✅ / ❌ | |
| Reduced Motion | ✅ / ❌ | |

**Issues Found:**
1. [Issue description]

---

## Viewport Testing

| Viewport | Width | Status | Notes |
|----------|-------|--------|-------|
| Mobile | 375px | ✅ / ❌ | |
| Mobile | 390px | ✅ / ❌ | |
| Mobile | 414px | ✅ / ❌ | |
| Tablet | 768px | ✅ / ❌ | |
| Tablet | 1024px | ✅ / ❌ | |
| Desktop | 1280px | ✅ / ❌ | |
| Desktop | 1440px | ✅ / ❌ | |
| Desktop | 1920px | ✅ / ❌ | |

---

## Reduced Motion Testing

**Test Method:** [OS Setting / Browser DevTools]

| Test | Status | Notes |
|------|--------|-------|
| Fade-up animations disabled | ✅ / ❌ | |
| Sphere floating disabled | ✅ / ❌ | |
| Sphere pulse disabled | ✅ / ❌ | |
| Transitions near-instant | ✅ / ❌ | |
| All functionality works | ✅ / ❌ | |
| Content immediately visible | ✅ / ❌ | |
| No layout issues | ✅ / ❌ | |

---

## Performance Metrics

### Chrome Lighthouse

- **Performance Score:** [Score]
- **Accessibility Score:** [Score]
- **Best Practices Score:** [Score]
- **SEO Score:** [Score]

### Core Web Vitals

- **LCP (Largest Contentful Paint):** [Time] (Target: < 2.5s)
- **FID (First Input Delay):** [Time] (Target: < 100ms)
- **CLS (Cumulative Layout Shift):** [Score] (Target: < 0.1)

---

## Summary

**Overall Status:** ✅ Approved / ❌ Needs Fixes

**Critical Issues:**
1. [Issue]

**Recommendations:**
1. [Recommendation]

**Sign-off:**
- **Tested by:** [Name]
- **Date:** [Date]
- **Approved:** Yes / No
EOF

  echo -e "${GREEN}✓${NC} Test report template generated: $report_file"
}

# Main menu
show_menu() {
  echo ""
  echo "Select an option:"
  echo "  1) Show browser testing instructions"
  echo "  2) Show reduced motion testing instructions"
  echo "  3) Show viewport testing matrix"
  echo "  4) Show animation checklist"
  echo "  5) Show feature checklist"
  echo "  6) Generate test report template"
  echo "  7) Open reduced motion test page"
  echo "  8) Run all checks"
  echo "  9) Exit"
  echo ""
  read -p "Enter option (1-9): " option
  
  case $option in
    1) show_browser_instructions ;;
    2) show_reduced_motion_instructions ;;
    3) show_viewport_matrix ;;
    4) show_animation_checklist ;;
    5) show_feature_checklist ;;
    6) generate_test_report ;;
    7) 
      if [ -f "tmp/test_reduced_motion.html" ]; then
        echo "Opening reduced motion test page..."
        if command -v xdg-open > /dev/null; then
          xdg-open "tmp/test_reduced_motion.html"
        elif command -v open > /dev/null; then
          open "tmp/test_reduced_motion.html"
        else
          echo "Please open: file://$(pwd)/tmp/test_reduced_motion.html"
        fi
      else
        echo -e "${RED}✗${NC} Test file not found: tmp/test_reduced_motion.html"
      fi
      ;;
    8)
      show_browser_instructions
      show_reduced_motion_instructions
      show_viewport_matrix
      show_animation_checklist
      show_feature_checklist
      generate_test_report
      ;;
    9) 
      echo "Goodbye!"
      exit 0
      ;;
    *)
      echo -e "${RED}Invalid option${NC}"
      ;;
  esac
  
  show_menu
}

# Main execution
main() {
  check_server || true
  show_menu
}

main
