# SEO Validation Quick Reference

Quick reference card for validating SEO optimizations.

## 🚀 Quick Start

```bash
# 1. Run automated tests
bin/rails test test/integration/seo_validation_test.rb

# 2. Start server
bin/rails server

# 3. Follow manual validation steps below
```

## 📋 Validation Steps

### 1. HTML Validation (5 min)
- Visit: https://validator.w3.org/
- Test each page:
  - http://localhost:3000/
  - http://localhost:3000/confianza/cumplimiento
  - http://localhost:3000/confianza/gobernanza
  - http://localhost:3000/confianza/acreditacion
- ✅ Target: No errors

### 2. Structured Data (5 min)
- Visit: https://search.google.com/test/rich-results
- Test landing page for Review microdata
- Test trust pages for Article schema
- ✅ Target: All structured data detected, no errors

### 3. Meta Descriptions (2 min)
- View page source for each page
- Find: `<meta name="description" content="...">`
- Count characters
- ✅ Target: 80-150 characters each

### 4. Heading Hierarchy (3 min)
- Open DevTools (F12)
- Search for `<h1`, `<h2`, `<h3` tags
- ✅ Target: 
  - Exactly 1 h1 per page
  - Unique h1 on each page
  - No heading level skips

### 5. Lighthouse Performance (10 min)
- Open Chrome DevTools → Lighthouse tab
- Run audit for each page
- ✅ Target:
  - Performance: 80+
  - SEO: 90+
  - Accessibility: 90+
  - LCP < 2.5s
  - CLS < 0.1

## 🎯 Success Criteria

| Check | Target | Status |
|-------|--------|--------|
| HTML Valid | No errors | ⬜ |
| Structured Data | All detected | ⬜ |
| Meta Descriptions | 80-150 chars | ⬜ |
| Heading Hierarchy | 1 h1, no skips | ⬜ |
| Performance Score | 80+ | ⬜ |
| SEO Score | 90+ | ⬜ |
| LCP | < 2.5s | ⬜ |
| CLS | < 0.1 | ⬜ |

## 🔧 Common Issues & Fixes

### Issue: Meta description too long
**Fix**: Edit `config/locales/es.yml`, trim to 150 chars

### Issue: Multiple h1 tags
**Fix**: Convert extra h1s to h2 or h3

### Issue: Structured data not detected
**Fix**: Check JSON-LD syntax, ensure `type="application/ld+json"`

### Issue: Poor performance score
**Fix**: 
- Optimize images (compress, resize, WebP)
- Add lazy loading to below-fold images
- Add width/height to images

### Issue: Layout shift (high CLS)
**Fix**: Add width/height attributes to all images

## 📊 Requirements Mapping

| Requirement | Validation Step | Target |
|-------------|----------------|--------|
| 3.4 | Meta descriptions | 80-150 chars |
| 4.1 | Heading hierarchy | 1 h1 per page |
| 4.2 | Heading hierarchy | h2 for main sections |
| 4.3 | Heading hierarchy | h3 for subsections |
| 5.5 | Performance | Fast load, optimized images |

## 📝 Pages to Validate

1. **Landing Page**: http://localhost:3000/
2. **Cumplimiento**: http://localhost:3000/confianza/cumplimiento
3. **Gobernanza**: http://localhost:3000/confianza/gobernanza
4. **Acreditación**: http://localhost:3000/confianza/acreditacion

## 🔗 Tools

- **W3C Validator**: https://validator.w3.org/
- **Rich Results Test**: https://search.google.com/test/rich-results
- **Schema Validator**: https://validator.schema.org/
- **Lighthouse**: Chrome DevTools → Lighthouse tab
- **PageSpeed Insights**: https://pagespeed.web.dev/

## ⏱️ Time Estimate

- Automated tests: 1 min
- HTML validation: 5 min
- Structured data: 5 min
- Meta descriptions: 2 min
- Heading hierarchy: 3 min
- Lighthouse audits: 10 min
- **Total: ~25 minutes**

## ✅ Final Checklist

- [ ] Automated tests pass
- [ ] HTML validates (all pages)
- [ ] Structured data detected (all pages)
- [ ] Meta descriptions 80-150 chars (all pages)
- [ ] Heading hierarchy correct (all pages)
- [ ] Performance scores meet targets (all pages)
- [ ] All requirements validated

## 📚 Documentation

- Full guide: [SEO_VALIDATION_GUIDE.md](./SEO_VALIDATION_GUIDE.md)
- Detailed checklist: [SEO_VALIDATION_CHECKLIST.md](./SEO_VALIDATION_CHECKLIST.md)
