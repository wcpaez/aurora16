# Rails 8.1 allow_browser Fix

## Issue
Rails 8.1 has a bug with the `allow_browser` feature when using the `:modern` symbol shorthand. The error occurs in `ActionController::AllowBrowser::BrowserBlocker#expanded_versions` where it tries to call `with_indifferent_access` on a Symbol.

## Error Message
```
NoMethodError (undefined method 'with_indifferent_access' for an instance of Symbol)
```

## Root Cause
The `allow_browser versions: :modern` syntax is not properly handled in Rails 8.1.0. The framework expects a hash but receives a symbol, causing the error when trying to expand browser versions.

## Solution
Temporarily disabled the `allow_browser` directive in both `app/controllers/application_controller.rb` and `app/controllers/pages_controller.rb` until Rails fixes this bug in a future release.

### ApplicationController - Before
```ruby
class ApplicationController < ActionController::Base
  allow_browser versions: :modern
  # ...
end
```

### ApplicationController - After
```ruby
class ApplicationController < ActionController::Base
  # Temporarily disabled due to Rails 8.1 bug with allow_browser
  # allow_browser versions: :modern
  # ...
end
```

### PagesController - Before
```ruby
class PagesController < ApplicationController
  allow_browser versions: :all
  # ...
end
```

### PagesController - After
```ruby
class PagesController < ApplicationController
  # Temporarily disabled due to Rails 8.1 bug with allow_browser
  # allow_browser versions: :all
  # ...
end
```

## Impact
- The application will no longer block older browsers
- All modern and legacy browsers will be able to access the application
- This is a temporary workaround until Rails releases a fix

## Future Action
Once Rails releases a fix for this issue (likely in Rails 8.1.1 or 8.2), we can:
1. Update Rails to the fixed version
2. Re-enable the `allow_browser` directive
3. Test that modern browser detection works correctly

## References
- Rails Issue: https://github.com/rails/rails/issues
- ActionController::AllowBrowser documentation
- Related to Rails 8.1.0 release

## Date
November 30, 2025
