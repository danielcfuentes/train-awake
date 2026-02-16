# Google Maps API key (Directions)

For the **"Enter destination"** flow, the app uses the Google Directions API (transit mode).

1. **Get an API key**  
   - [Google Cloud Console](https://console.cloud.google.com/) → APIs & Services → Credentials → Create credentials → API key.  
   - Enable **Directions API** for the project.

2. **Restrict the key**  
   - Restrict by API: only **Directions API**.  
   - Restrict by app: add your iOS bundle ID (e.g. `com.trainawake.app`) so the key cannot be used from other apps.

3. **Add the key to the app (do not commit it)**  
   - Copy `Config.example.plist` to `Config.plist` (add `Config.plist` to `.gitignore`).  
   - Replace `YOUR_DIRECTIONS_API_KEY` with your key.  
   - At runtime, read the key from `Config.plist` (or from a build config / environment variable) and pass it to `GoogleDirectionsService(apiKey:)`.

Never commit the real key. Use a placeholder in the repo and document the steps here.
