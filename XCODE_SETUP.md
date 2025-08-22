# Xcode Project Configuration

## Fix Build Errors

The Info.plist conflict has been resolved. The project now uses Xcode's built-in configuration.

## Required Xcode Settings

### 1. Add Location Permissions

In Xcode, go to your **LimoAPP target → Info**:

1. Click the **+** button to add new entries
2. Add these keys:

```
Privacy - Location When In Use Usage Description
Value: "Luxury Limo needs your location to provide precise pickup service and show nearby points of interest during your journey."

Privacy - Location Always and When In Use Usage Description  
Value: "Luxury Limo uses your location to enhance your premium transportation experience with real-time tracking and personalized service."
```

### 2. Background Modes (Optional for later)

In **LimoAPP target → Signing & Capabilities**:

1. Click **+ Capability**
2. Add **Background Modes**
3. Check:
   - Location updates
   - Background fetch  
   - Remote notifications

### 3. App Transport Security (Optional)

For Supabase HTTPS connections, this should work automatically.

## Build Now

The project should now build successfully! 

Try **⌘+R** to build and run - you should see the luxury home screen.

## Next Steps After Successful Build

1. Add Supabase Swift package dependency
2. Uncomment code in `SupabaseClient.swift`
3. Test the luxury UI and design system