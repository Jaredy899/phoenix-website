// Include phoenix_html to handle method=PUT/DELETE in forms and buttons.
import "phoenix_html"
// Establish Phoenix Socket and LiveView configuration.
import {Socket} from "phoenix"
import {LiveSocket} from "phoenix_live_view"
import topbar from "../vendor/topbar.cjs"

// Custom Hooks
const Hooks = {}

// Toggle sidebar function (globally available)
window.toggleSidebar = function(open = null) {
  const sidebar = document.getElementById("sidebar")
  const overlay = document.getElementById("sidebar-overlay")

  if (!sidebar || !overlay) return

  const isCurrentlyOpen = sidebar.classList.contains('open')
  const shouldOpen = open !== null ? open : !isCurrentlyOpen

  if (shouldOpen) {
    sidebar.classList.add('open')
    overlay.classList.add('active')
  } else {
    sidebar.classList.remove('open')
    overlay.classList.remove('active')
  }
}

// Sidebar Toggle Hook
Hooks.SidebarToggle = {
  mounted() {
    this.el.addEventListener("click", () => {
      window.toggleSidebar()
    })
  }
}

// Sidebar Overlay Hook
Hooks.SidebarOverlay = {
  mounted() {
    // Close on overlay click (but not on sidebar click)
    this.el.addEventListener("click", (e) => {
      if (e.target === this.el) {
        window.toggleSidebar(false)
      }
    })

    // Setup close button
    const closeBtn = document.getElementById('sidebar-close-btn')
    if (closeBtn) {
      closeBtn.addEventListener('click', () => {
        window.toggleSidebar(false)
      })
    }
  }
}

// Sidebar Link Hook - closes sidebar when clicking a link
Hooks.SidebarLink = {
  mounted() {
    this.el.addEventListener("click", () => {
      window.toggleSidebar(false)
    })
  }
}

// Theme Toggle Hook
Hooks.ThemeToggle = {
  mounted() {
    this.updateIcons()
    
    this.el.addEventListener("click", () => {
      const isDark = document.documentElement.classList.toggle("dark")
      localStorage.setItem("theme", isDark ? "dark" : "light")
      this.updateIcons()
      this.syncAllToggles(isDark)
    })
  },
  
  updateIcons() {
    const isDark = document.documentElement.classList.contains("dark")
    
    // Update this toggle's icons
    const sunIcon = this.el.querySelector("#sun-icon") || document.getElementById("sun-icon")
    const moonIcon = this.el.querySelector("#moon-icon") || document.getElementById("moon-icon")
    
    if (sunIcon && moonIcon) {
      if (isDark) {
        sunIcon.classList.remove('hidden')
        moonIcon.classList.add('hidden')
      } else {
        sunIcon.classList.add('hidden')
        moonIcon.classList.remove('hidden')
      }
    }
  },
  
  syncAllToggles(isDark) {
    // Sync global toggle icons if they exist
    const globalSunIcon = document.getElementById('sun-icon')
    const globalMoonIcon = document.getElementById('moon-icon')
    if (globalSunIcon && globalMoonIcon) {
      if (isDark) {
        globalSunIcon.classList.remove('hidden')
        globalMoonIcon.classList.add('hidden')
      } else {
        globalSunIcon.classList.add('hidden')
        globalMoonIcon.classList.remove('hidden')
      }
    }
  }
}

// Blog Header Hook - scroll show/hide behavior
Hooks.BlogHeader = {
  mounted() {
    this.lastScrollY = 0
    
    this.handleScroll = () => {
      const currentScrollY = window.scrollY
      
      if (currentScrollY < 100) {
        this.el.classList.remove('header-hidden')
      } else if (currentScrollY > this.lastScrollY) {
        this.el.classList.add('header-hidden')
      } else {
        this.el.classList.remove('header-hidden')
      }
      
      this.lastScrollY = currentScrollY
    }
    
    window.addEventListener('scroll', this.handleScroll, { passive: true })
  },
  
  destroyed() {
    window.removeEventListener('scroll', this.handleScroll)
  }
}

// Copy Button Hook - adds copy buttons to code blocks
Hooks.CopyButton = {
  mounted() {
    this.setupCopyButtons()
  },
  
  updated() {
    this.setupCopyButtons()
  },
  
  setupCopyButtons() {
    const codeBlocks = this.el.querySelectorAll("pre code")
    if (codeBlocks.length === 0) return

    codeBlocks.forEach((codeBlock) => {
      const wrapper = codeBlock.parentElement
      if (!wrapper) return

      // Skip if already has wrapper or button
      if (wrapper.classList.contains("code-block-wrapper") ||
          wrapper.querySelector(".copy-code-button")) return

      // Create wrapper and move code block
      const newWrapper = document.createElement("div")
      newWrapper.className = "code-block-wrapper"
      wrapper.insertBefore(newWrapper, codeBlock)
      newWrapper.appendChild(codeBlock)

      // Create and add copy button
      const btn = document.createElement("button")
      btn.className = "copy-code-button"
      btn.setAttribute("aria-label", "Copy code")
      btn.innerHTML = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
        <rect x="9" y="9" width="13" height="13" rx="2" ry="2"/>
        <path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1"/>
      </svg>`

      btn.addEventListener("click", async (e) => {
        e.preventDefault()
        try {
          const text = codeBlock.textContent || ""
          await navigator.clipboard.writeText(text)

          const originalHTML = btn.innerHTML
          btn.innerHTML = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <polyline points="20 6 9 17 4 12"/>
          </svg><span class="btn-text">Copied!</span>`
          btn.classList.add("copied")

          setTimeout(() => {
            btn.innerHTML = originalHTML
            btn.classList.remove("copied")
          }, 2000)
        } catch (err) {
          console.error("Failed to copy code:", err)
        }
      })

      newWrapper.appendChild(btn)
    })
  }
}

// View Transitions API support
document.addEventListener("phx:page-loading-stop", () => {
  // Initialize theme icons on page load
  const isDark = document.documentElement.classList.contains("dark")
  const sunIcon = document.getElementById('sun-icon')
  const moonIcon = document.getElementById('moon-icon')
  
  if (sunIcon && moonIcon) {
    if (isDark) {
      sunIcon.classList.remove('hidden')
      moonIcon.classList.add('hidden')
    } else {
      sunIcon.classList.add('hidden')
      moonIcon.classList.remove('hidden')
    }
  }
})

const csrfToken = document.querySelector("meta[name='csrf-token']").getAttribute("content")
const liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: {_csrf_token: csrfToken},
  hooks: Hooks,
  // Enable View Transitions API for smooth page transitions
  viewTransitions: true,
})

// Show progress bar on live navigation and form submits
topbar.config({barColors: {0: "#29d"}, shadowColor: "rgba(0, 0, 0, .3)"})
window.addEventListener("phx:page-loading-start", _info => topbar.show(300))
window.addEventListener("phx:page-loading-stop", _info => topbar.hide())

// connect if there are any LiveViews on the page
liveSocket.connect()

// expose liveSocket on window for web console debug logs and latency simulation:
// >> liveSocket.enableDebug()
// >> liveSocket.enableLatencySim(1000)  // enabled for duration of browser session
// >> liveSocket.disableLatencySim()
window.liveSocket = liveSocket
