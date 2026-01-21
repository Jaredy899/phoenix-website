# Jared Cervantes - Phoenix Blog

A personal blog built with Phoenix LiveView, featuring markdown posts with syntax highlighting and smooth view transitions.

## Features

- **Phoenix LiveView** - SPA-like navigation without page reloads
- **Markdown blog posts** - Write posts in markdown with YAML frontmatter
- **Syntax highlighting** - Code blocks highlighted with Makeup (github-dark theme)
- **Dark/light mode** - Theme toggle with localStorage persistence
- **Responsive sidebar** - Slide-out navigation on all screen sizes
- **View transitions** - Smooth logo animation between pages
- **Copy button** - Easy code copying from code blocks

## Development

### Prerequisites

- Elixir 1.15+ (with OTP 26+)
- Node.js (for asset compilation)

### Setup

```bash
# Install dependencies
mix setup

# Start the development server
mix phx.server
```

Visit [`localhost:4000`](http://localhost:4000) in your browser.

### Adding Blog Posts

Add markdown files to `priv/posts/` with YAML frontmatter:

```markdown
---
title: "My Post Title"
description: "A brief description"
pubDate: 2025-01-20
draft: false
---

# Your content here

Write your post in markdown...
```

## Deployment with Docker

### Build and Run

```bash
# Generate a secret key
mix phx.gen.secret

# Create .env file
cp .env.example .env
# Edit .env and add your SECRET_KEY_BASE

# Build and start with Docker Compose
docker compose up -d --build
```

### With HTTPS (Caddy)

1. Edit `Caddyfile` with your domain
2. Uncomment the Caddy service in `docker-compose.yml`
3. Run `docker compose up -d`

Caddy will automatically obtain and renew SSL certificates.

### Manual Docker Build

```bash
docker build -t jared-blog .
docker run -d -p 4000:4000 \
  -e SECRET_KEY_BASE=$(mix phx.gen.secret) \
  -e PHX_HOST=yourdomain.com \
  jared-blog
```

## Project Structure

```
lib/
├── phoenix_blog/
│   ├── blog.ex          # Blog context with NimblePublisher
│   ├── slug.ex          # Slug cleaning utilities
│   └── yaml_parser.ex   # YAML frontmatter parser
└── phoenix_blog_web/
    ├── components/
    │   └── layouts.ex   # Layout components (sidebar, theme toggle, etc.)
    ├── live/
    │   ├── home_live.ex # Home page LiveView
    │   └── blog_live.ex # Blog post LiveView
    └── router.ex        # Routes
priv/
└── posts/               # Markdown blog posts
assets/
├── css/app.css          # All styles
└── js/app.js            # LiveView hooks
```

## License

MIT
