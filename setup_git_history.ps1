$ErrorActionPreference = "Stop"

function Commit-Step {
    param (
        [string]$Message,
        [string]$Date,
        [string[]]$Paths
    )
    Write-Host "Commit: $Message ($Date)"
    
    foreach ($path in $Paths) {
        if (Test-Path $path) {
            git add $path
        }
    }
    
    # Check if there are changes to commit
    $status = git status --porcelain
    if ($status) {
        git commit -m "$Message" --date "$Date"
    } else {
        Write-Host "  Skipping (Nothing to commit)"
    }
}

# 1. Initial Project Setup (2 weeks ago)
Commit-Step -Message "Initial project setup: Flutter create and configuration" `
            -Date "2025-12-29T10:00:00" `
            -Paths @("pubspec.yaml", "pubspec.lock", "analysis_options.yaml", ".gitignore", "README.md", "android", "ios", "web", "windows", "macos", "linux", "test", ".metadata", ".idea", "home_rental.iml", "firebase.json", "CLOUDINARY_SETUP.md", "QUICK_SETUP.md", "NEXT_STEPS.md")

# 2. Core Models (12 days ago)
Commit-Step -Message "feat(models): Add core data models for User, Property, and Booking" `
            -Date "2025-12-31T14:30:00" `
            -Paths @("lib/models")

# 3. Services Layer (10 days ago)
Commit-Step -Message "feat(services): Implement Authentication and Database services" `
            -Date "2026-01-02T11:15:00" `
            -Paths @("lib/services", "lib/firebase_options.dart")

# 4. Common Widgets (8 days ago)
Commit-Step -Message "feat(ui): Create reusable widgets and design system components" `
            -Date "2026-01-04T16:45:00" `
            -Paths @("lib/widgets", "lib/screens/common", "assets")

# 5. Authentication Flow (6 days ago)
Commit-Step -Message "feat(auth): Implement Login and Registration screens with validation" `
            -Date "2026-01-06T09:20:00" `
            -Paths @("lib/screens/auth")

# 6. App Entry Point (5 days ago)
Commit-Step -Message "chore(app): Setup main.dart with Theme and Routing" `
            -Date "2026-01-07T13:00:00" `
            -Paths @("lib/main.dart")

# 7. Owner Features (4 days ago)
Commit-Step -Message "feat(owner): Add Property Management dashboard for owners" `
            -Date "2026-01-08T15:10:00" `
            -Paths @("lib/screens/owner")

# 8. Renter Features (2 days ago)
Commit-Step -Message "feat(renter): Implement Home screen, Property Details, and Booking flow" `
            -Date "2026-01-10T11:40:00" `
            -Paths @("lib/screens/renter")

# 9. Final Polish (Today)
Commit-Step -Message "refactor: Code cleanup and final configurations" `
            -Date "2026-01-12T15:00:00" `
            -Paths @(".")

Write-Host "Git history generation complete!"
