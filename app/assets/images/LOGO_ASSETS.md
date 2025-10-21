# Logo Assets Documentation

## Available Logo Files

### Primary Logos
- `logo-desktop.png` - Main logo for desktop displays (500x120px)
- `logo-mobile.png` - Optimized logo for mobile displays (currently same as desktop, should be optimized)

### Logo Variants (to be created)
- `logo-hero.png` - Large version for hero sections
- `logo-navigation.png` - Compact version for navigation bars
- `logo-footer.png` - Small version for footer usage

## Optimization Guidelines

### Image Specifications
- **Desktop Logo**: 500x120px, optimized for screens ≥768px
- **Mobile Logo**: Should be 300x72px, optimized for screens <768px
- **Hero Logo**: 600x144px for large hero sections
- **Navigation Logo**: 200x48px for navigation bars
- **Footer Logo**: 150x36px for footer usage

### Format Recommendations
1. **PNG**: Current format, good for logos with transparency
2. **SVG**: Recommended for scalability and smaller file sizes
3. **WebP**: Modern format with better compression (with PNG fallback)

### Loading Optimization
- Use `loading="eager"` for above-the-fold logos (hero, navigation)
- Use `loading="lazy"` for below-the-fold logos (footer)
- Implement proper alt text for accessibility
- Add width/height attributes to prevent layout shift

### Responsive Behavior
- Desktop logo displays on screens ≥768px (md breakpoint)
- Mobile logo displays on screens <768px
- Automatic fallback to desktop logo if mobile version doesn't exist
- Smooth transitions between variants using CSS transitions

## Implementation Notes

The logo component uses:
- Stimulus controller for responsive behavior
- Helper methods for consistent styling
- Proper accessibility attributes
- Loading state management
- Error handling with fallbacks

## Future Enhancements

1. **SVG Implementation**: Convert to SVG for better scalability
2. **WebP Support**: Add WebP versions with PNG fallbacks
3. **Dark Mode**: Create dark theme variants
4. **Animation**: Add subtle loading animations
5. **Lazy Loading**: Implement intersection observer for non-critical logos
