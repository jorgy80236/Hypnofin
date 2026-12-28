# Hypnofin TODO

## GitHub
- [ ] Fork jellyfin/Swiftfin on GitHub and rename the fork to **Hypnofin**
- [ ] Disable GitHub Actions on the fork (Settings → Actions → General); Swiftfin's workflows need Jellyfin's secrets
- [ ] Point this repo at the fork and push:
      `git remote rename origin upstream`
      `git remote add origin https://github.com/YOURNAME/Hypnofin.git`
      `git push -u origin main` (use `--force` if the brand-new fork rejects it as non-fast-forward)
- [ ] Delete the `_to_delete/` folder (old Jellyfin logo)

## TestFlight — project prep (one time)
- [ ] Choose a permanent bundle ID under my own domain (e.g. `com.unixguys.hypnofin`); currently `org.jellyfin.hypnofin`
- [ ] Set the bundle ID and paid Team ID in `XcodeConfig/DevelopmentTeam.xcconfig`
- [ ] Add `ITSAppUsesNonExemptEncryption = NO` to the tvOS `Info.plist` (standard HTTPS only)
- [ ] Set version (e.g. 1.0) and build number (1); raise the build number on every upload

## TestFlight — Apple setup
- [ ] Register the App ID in Certificates, Identifiers & Profiles (or let Xcode do it on first archive)
- [ ] Create the app in App Store Connect: tvOS, name "Hypnofin" (or a variant if taken), bundle ID, SKU `hypnofin`

## TestFlight — build and upload
- [ ] Scheme **Hypnofin tvOS**, destination **Any tvOS Device (arm64)**
- [ ] Product → Archive (fix any release-only build errors)
- [ ] Organizer → Distribute App → App Store Connect → Upload
- [ ] Wait for the build to finish processing in App Store Connect → TestFlight

## TestFlight — testing
- [ ] Internal: add myself as an internal tester; install via the TestFlight app on Apple TV (no review)
- [ ] External (optional): beta description, feedback email, contact info, and a demo Jellyfin server + login for Beta App Review
- [ ] Builds expire after 90 days: upload a new build at least that often

## Licensing
- [ ] Keep the fork public so the MPL 2.0 source (with my changes) is available
- [ ] Keep all MPL license headers and `LICENSE.md` unchanged
- [ ] Keep "Jellyfin" out of the app name and icon

## App ideas / open items
- [ ] Optionally hide empty collections on the Collections tab
- [ ] Try switching library tabs on focus (Wholphin style) instead of on press
- [ ] Make the "Combine Continue and Next Up" setting apply without relaunching
- [ ] Library screen extras from Wholphin: Play All / Shuffle buttons, "1 / N" counter
- [ ] Home screen hero area (logo, details, description over the backdrop)
- [ ] Detail page restyle (logo title, "Ends at" time, quality badges, round action buttons)
- [ ] Player restyle ("Ends at" time, centered transport buttons)
- [ ] Rename the internal `jellyfin-blob-blue` asset; replace iOS-only Jellyfin artwork if the iOS app is ever used
