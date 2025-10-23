# Email Configuration Guide

This document explains how email delivery is configured in Aurora16 for both development and production environments.

## Development Environment

### Configuration
In development, emails are configured to use **letter_opener_web**, which captures emails and displays them in a web interface instead of sending them.

**Configuration location**: `config/environments/development.rb`

```ruby
config.action_mailer.default_url_options = { host: "localhost", port: 3000 }
config.action_mailer.delivery_method = :letter_opener_web
config.action_mailer.raise_delivery_errors = true
```

### Viewing Emails in Development

1. Start your Rails server: `bin/rails server`
2. Trigger an email (register a user, request password reset, etc.)
3. View all sent emails at: **http://localhost:3000/letter_opener**

All emails sent in development will be captured and displayed in the browser. No actual emails are sent, and no external SMTP server is needed.

## Production Environment

### Configuration
Production uses **Zeptomail** SMTP for email delivery. Configuration is managed through environment variables.

**Configuration location**: `config/environments/production.rb`

```ruby
config.action_mailer.perform_caching = false
config.action_mailer.perform_deliveries = true
config.action_mailer.delivery_method = :smtp
config.action_mailer.default_url_options = {
  host: "aurora16.app",
  protocol: "https"
}
config.action_mailer.asset_host = "https://aurora16.app"
config.action_mailer.smtp_settings = {
  address: ENV["ZEPTO_SMTP_SERVER"],
  port: 587,
  user_name: ENV["ZEPTO_SMTP_USERNAME"],
  password: ENV["ZEPTO_SMTP_PASSWORD"],
  authentication: :login,
  enable_starttls_auto: true
}
```

### Required Environment Variables

Add these to your production environment (via Kamal secrets, hosting provider, etc.):

```bash
ZEPTO_SMTP_SERVER=smtp.zeptomail.com
ZEPTO_SMTP_USERNAME=your_zeptomail_username
ZEPTO_SMTP_PASSWORD=your_zeptomail_password
```

### Zeptomail Setup

1. **Create a Zeptomail account**: https://www.zoho.com/zeptomail/
2. **Verify your domain**:
   - Add your domain (aurora16.app) in Zeptomail dashboard
   - Add the required DNS records (SPF, DKIM, DMARC) to your domain
   - Wait for verification (usually takes a few minutes)
3. **Get SMTP credentials**:
   - Go to Settings → SMTP
   - Create a new SMTP user or use existing credentials
   - Copy the SMTP server, username, and password
4. **Configure environment variables** in your production environment

### Zeptomail Features

- **Transactional Email Service**: Designed specifically for transactional emails
- **High Deliverability**: Built-in SPF, DKIM, and DMARC support
- **Free Tier**: 10,000 emails/month free
- **Fast Delivery**: Optimized for speed
- **Email Analytics**: Track opens, clicks, bounces, and more

## Devise Email Configuration

The default sender email is configured in `config/initializers/devise.rb`:

```ruby
config.mailer_sender = "noreply@aurora16.com"
```

### Emails Sent by Devise

1. **Confirmation Email** - Sent when user registers with email/password
2. **Password Reset Email** - Sent when user requests password reset
3. **Email Changed Notification** - Sent when user changes their email
4. **Password Changed Notification** - Sent when user changes their password

## Testing Email Delivery

### In Development

1. Start Rails server: `bin/rails server`
2. Register a new user or request password reset
3. View all sent emails at: **http://localhost:3000/letter_opener**

The letter_opener_web interface shows:
- All emails sent during the current session
- Email subject, sender, and recipients
- Both HTML and plain text versions
- Email headers and metadata

### In Production

Test email delivery after deployment:

```bash
# Access production console
bin/kamal console

# Send a test email
User.first.send_confirmation_instructions
```

## Troubleshooting

### Emails not appearing in development
- Ensure Rails server is running
- Visit http://localhost:3000/letter_opener to see all emails
- Check Rails logs: `tail -f log/development.log`
- Verify letter_opener_web is installed: `bundle list | grep letter_opener`

### Emails not sending in production
- Verify all Zeptomail environment variables are set correctly
- Check SMTP credentials are valid in Zeptomail dashboard
- Review production logs: `bin/kamal app logs`
- Ensure your domain (aurora16.app) is verified in Zeptomail
- Check that SPF, DKIM, and DMARC DNS records are properly configured
- Verify the sender email (noreply@aurora16.com) is authorized in Zeptomail
- Check spam folder for test emails

### Domain verification issues
- Ensure DNS records are added correctly
- Wait 24-48 hours for DNS propagation
- Use DNS checker tools to verify records
- Contact Zeptomail support if verification fails

### Rate limiting issues
- Zeptomail free tier: 10,000 emails/month
- Monitor usage in Zeptomail dashboard
- Upgrade plan if needed for higher volume

## Security Best Practices

1. **Never commit SMTP credentials** to version control
2. **Use environment variables** for all sensitive configuration
3. **Use App Passwords** instead of regular passwords when possible
4. **Enable TLS/SSL** for SMTP connections (enabled by default)
5. **Monitor email sending** for suspicious activity
6. **Set up SPF and DKIM** records for your domain to improve deliverability

## Email Templates

Devise email templates are located in:
- `app/views/devise/mailer/confirmation_instructions.html.erb`
- `app/views/devise/mailer/reset_password_instructions.html.erb`
- `app/views/devise/mailer/email_changed.html.erb`
- `app/views/devise/mailer/password_change.html.erb`

Customize these templates to match Aurora16's branding and design system.
