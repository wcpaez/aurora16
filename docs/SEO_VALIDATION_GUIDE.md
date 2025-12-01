# SEO Validation Guide

This guide provides step-by-step instructions for validating the SEO optimizations implemented in the Aurora16 landing page.

## Overview

This validation covers:
1. HTML validation with W3C validator
2. Structured data testing with Google Rich Results Test
3. Meta description length verification (80-150 characters)
4. Heading hierarchy validation
5. Page load performance with Lighthouse

## Prerequisites

- Application running locally or on staging server
- Access to browser developer tools
- Internet connection for external validation tools

## 1. HTML Validation with W3C Validator

### Online Validation

1. **Start the Rails server**:
   ```bash
   bin/rails server
   ```

2. **Visit W3C Validator**:
   - Go to: https://validator.w3.org/
   - Select "Validate by Direct Input" tab

3. **Validate each page**:
   
   **Landing Page**:
   - Visit: http://localhost:3000/
   - View page source (Ctrl+U or Cmd+U)
   - Copy entire HTML
   - Paste into W3C validator
   - Click "Check"
   - Review results and fix any errors

   **Trust Pages**:
   - Repeat for:
     - http://localhost:3000/confianza/cumplimiento
     - http://localhost:3000/confianza/gobernanza
     - http://localhost:3000/confianza/acreditacion

### Expected Results

✅ **Pass Criteria**:
- No HTML errors
- Warnings are acceptable if they don't affect functionality
- All semantic HTML tags properly closed
- Valid DOCTYPE declaration
- Proper character encoding (UTF-8)

❌ **Common Issues to Fix**:
- Unclosed tags
- Invalid nesting
- Missing required attributes
- Duplicate IDs

## 2. Structured Data Testing

### Google Rich Results Test

1. **Visit Google Rich Results Test**:
   - Go to: https://search.google.com/test/rich-results

2. **Test Landing Page**:
   - Enter URL: http://localhost:3000/ (or staging URL)
   - Click "Test URL"
   - Wait for results

3. **Verify Review Microdata**:
   - Should detect "Review" structured data
   - Check for:
     - ✅ Author field present
     - ✅ Review body present
     - ✅ Item reviewed ("Aurora16")
   - No errors or warnings

4. **Test Trust Pages**:
   - Test each trust page URL:
     - http://localhost:3000/confianza/cumplimiento
     - http://localhost:3000/confianza/gobernanza
     - http://localhost:3000/confianza/acreditacion

5. **Verify Article Structured Data**:
   - Should detect "Article" structured data
   - Check for:
     - ✅ Headline present
     - ✅ Description present
     - ✅ Author (Aurora16)
     - ✅ Publisher with logo
     - ✅ Date published
     - ✅ Date modified
   - No errors or warnings

### Schema.org Validator (Alternative)

1. **Visit Schema.org Validator**:
   - Go to: https://validator.schema.org/

2. **Validate JSON-LD**:
   - View page source
   - Copy JSON-LD script content
   - Paste into validator
   - Check for validation errors

### Expected Results

✅ **Pass Criteria**:
- All structured data detected correctly
- No missing required fields
- Valid JSON-LD syntax
- Correct Schema.org types (Review, Article, BreadcrumbList)

## 3. Meta Description Validation

### Manual Check

1. **View Page Source**:
   - Visit each page
   - View source (Ctrl+U or Cmd+U)
   - Find `<meta name="description" content="...">`

2. **Check Length**:
   - Copy meta description content
   - Count characters (use online tool or text editor)
   - Verify: **80-150 characters**

### Pages to Check

| Page | Expected Length | Content Preview |
|------|----------------|-----------------|
| Landing Page | 80-150 chars | Should describe Aurora16 main value proposition |
| Cumplimiento | 80-150 chars | Should describe compliance features |
| Gobernanza | 80-150 chars | Should describe governance features |
| Acreditación | 80-150 chars | Should describe accreditation features |

### Automated Check

Run the validation script:
```bash
ruby script/seo_validation.rb
```

This will check meta description lengths automatically.

### Expected Results

✅ **Pass Criteria**:
- All meta descriptions between 80-150 characters
- Descriptions are descriptive and include keywords
- No duplicate descriptions across pages

❌ **Issues to Fix**:
- Too short (< 80 characters): Add more descriptive content
- Too long (> 150 characters): Trim to essential information
- Missing descriptions: Add meta tags

## 4. Heading Hierarchy Validation

### Browser Developer Tools Method

1. **Open Developer Tools**:
   - Press F12 or Ctrl+Shift+I (Cmd+Option+I on Mac)
   - Go to "Elements" or "Inspector" tab

2. **Search for Headings**:
   - Use search function (Ctrl+F)
   - Search for: `<h1`, `<h2`, `<h3`, etc.

3. **Verify Hierarchy**:
   
   **Landing Page**:
   ```
   h1 (1x) - Main page title
   ├── h2 (multiple) - Main sections
   │   └── h3 (multiple) - Subsections
   ```

   **Trust Pages**:
   ```
   h1 (1x) - Page title (unique per page)
   ├── h2 (multiple) - Main content sections
   │   └── h3 (multiple) - Subsections
   ```

### HeadingsMap Extension (Recommended)

1. **Install Extension**:
   - Chrome: [HeadingsMap](https://chrome.google.com/webstore/detail/headingsmap/flbjommegcjonpdmenkdiocclhjacmbi)
   - Firefox: [HeadingsMap](https://addons.mozilla.org/en-US/firefox/addon/headingsmap/)

2. **Use Extension**:
   - Click extension icon
   - View heading hierarchy tree
   - Check for proper nesting

### Expected Results

✅ **Pass Criteria**:
- Exactly **one h1** per page
- No heading level skips (e.g., h1 → h3 without h2)
- Logical hierarchy that matches content structure
- Unique h1 text on each page

❌ **Issues to Fix**:
- Multiple h1 tags: Consolidate to one
- Heading skips: Add intermediate heading levels
- Duplicate h1 text: Make each page's h1 unique

## 5. Page Load Performance with Lighthouse

### Run Lighthouse Audit

1. **Open Chrome DevTools**:
   - Press F12
   - Go to "Lighthouse" tab
   - If not visible, click "+" and select "Lighthouse"

2. **Configure Audit**:
   - Select "Desktop" or "Mobile"
   - Check "Performance" category
   - Check "SEO" category
   - Check "Accessibility" category
   - Click "Analyze page load"

3. **Pages to Test**:
   - Landing page: http://localhost:3000/
   - Cumplimiento: http://localhost:3000/confianza/cumplimiento
   - Gobernanza: http://localhost:3000/confianza/gobernanza
   - Acreditación: http://localhost:3000/confianza/acreditacion

### Performance Metrics to Check

**Core Web Vitals**:
- **LCP (Largest Contentful Paint)**: < 2.5s (Good)
- **FID (First Input Delay)**: < 100ms (Good)
- **CLS (Cumulative Layout Shift)**: < 0.1 (Good)

**Other Metrics**:
- **First Contentful Paint**: < 1.8s
- **Speed Index**: < 3.4s
- **Time to Interactive**: < 3.8s
- **Total Blocking Time**: < 200ms

### SEO Score

Target: **90+** out of 100

**Key SEO Checks**:
- ✅ Document has a meta description
- ✅ Page has successful HTTP status code
- ✅ Links have descriptive text
- ✅ Document has a valid `rel=canonical`
- ✅ Image elements have `[alt]` attributes
- ✅ Document has a `<title>` element
- ✅ `<html>` element has a `[lang]` attribute

### Image Optimization Checks

- ✅ Images have explicit width and height
- ✅ Images use modern formats (WebP)
- ✅ Images below fold use lazy loading
- ✅ Properly sized images (not oversized)

### Expected Results

✅ **Pass Criteria**:
- Performance score: **80+** (Good)
- SEO score: **90+** (Excellent)
- Accessibility score: **90+** (Excellent)
- All Core Web Vitals in "Good" range
- No critical SEO issues

⚠️ **Acceptable Warnings**:
- Minor performance optimizations
- Third-party script delays
- Font loading optimizations

❌ **Issues to Fix**:
- SEO score < 90: Fix reported issues
- Missing alt text: Add to all images
- Layout shift (CLS > 0.1): Add width/height to images
- Slow LCP: Optimize largest image or text block

## 6. Additional Validation Tools

### Screaming Frog SEO Spider (Optional)

For comprehensive site crawl:
1. Download: https://www.screamingfrogseoseo.com/seo-spider/
2. Enter site URL
3. Click "Start"
4. Review:
   - Page titles
   - Meta descriptions
   - Heading hierarchy
   - Image alt text
   - Internal links

### Google Search Console (Production Only)

After deployment:
1. Submit sitemap
2. Request indexing for new pages
3. Monitor:
   - Coverage issues
   - Mobile usability
   - Core Web Vitals
   - Rich results status

## Validation Checklist

Use this checklist to track validation progress:

### HTML Validation
- [ ] Landing page validates with W3C
- [ ] Cumplimiento page validates with W3C
- [ ] Gobernanza page validates with W3C
- [ ] Acreditación page validates with W3C

### Structured Data
- [ ] Landing page Review microdata valid
- [ ] Cumplimiento Article schema valid
- [ ] Gobernanza Article schema valid
- [ ] Acreditación Article schema valid
- [ ] All structured data passes Google Rich Results Test

### Meta Descriptions
- [ ] Landing page: 80-150 characters
- [ ] Cumplimiento: 80-150 characters
- [ ] Gobernanza: 80-150 characters
- [ ] Acreditación: 80-150 characters

### Heading Hierarchy
- [ ] Landing page: One h1, proper hierarchy
- [ ] Cumplimiento: One h1, proper hierarchy
- [ ] Gobernanza: One h1, proper hierarchy
- [ ] Acreditación: One h1, proper hierarchy

### Performance
- [ ] Landing page Lighthouse score 80+
- [ ] Cumplimiento Lighthouse score 80+
- [ ] Gobernanza Lighthouse score 80+
- [ ] Acreditación Lighthouse score 80+
- [ ] All pages: LCP < 2.5s
- [ ] All pages: CLS < 0.1
- [ ] All images have width/height
- [ ] Images below fold use lazy loading

## Troubleshooting

### Issue: W3C Validator Shows Errors

**Solution**:
1. Review specific error messages
2. Check line numbers in source
3. Fix HTML syntax issues
4. Re-validate

### Issue: Structured Data Not Detected

**Solution**:
1. Check JSON-LD syntax with validator
2. Ensure script tag has `type="application/ld+json"`
3. Verify required fields are present
4. Check for JavaScript errors preventing rendering

### Issue: Meta Description Too Long/Short

**Solution**:
1. Edit translation file: `config/locales/es.yml`
2. Adjust description text
3. Restart server
4. Re-check length

### Issue: Multiple h1 Tags

**Solution**:
1. Search codebase for `<h1` tags
2. Ensure only one per page
3. Convert extra h1s to h2 or h3
4. Re-validate

### Issue: Poor Lighthouse Performance Score

**Solution**:
1. Review specific recommendations
2. Optimize images (compress, resize, WebP)
3. Add lazy loading to below-fold images
4. Minimize JavaScript execution
5. Enable caching headers
6. Consider CDN for assets

## Automated Validation Script

Run the included validation script:

```bash
# Make script executable
chmod +x script/seo_validation.rb

# Run validation
ruby script/seo_validation.rb
```

This script checks:
- Meta description lengths
- Heading hierarchy
- Structured data validity
- Image attributes

## Continuous Monitoring

After deployment, set up monitoring:

1. **Google Search Console**:
   - Monitor indexing status
   - Track Core Web Vitals
   - Review rich results

2. **PageSpeed Insights**:
   - Regular performance checks
   - Track Core Web Vitals trends

3. **Automated Testing**:
   - Add SEO checks to CI/CD pipeline
   - Run validation script on each deployment

## References

- [W3C HTML Validator](https://validator.w3.org/)
- [Google Rich Results Test](https://search.google.com/test/rich-results)
- [Schema.org Documentation](https://schema.org/)
- [Google Lighthouse](https://developers.google.com/web/tools/lighthouse)
- [Core Web Vitals](https://web.dev/vitals/)
- [SEO Starter Guide](https://developers.google.com/search/docs/beginner/seo-starter-guide)

## Conclusion

Complete all validation steps in this guide to ensure the SEO optimizations meet requirements 3.4, 4.1, 4.2, 4.3, and 5.5. Document any issues found and track their resolution.
