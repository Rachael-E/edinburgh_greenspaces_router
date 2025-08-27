# WalkGreen: Edinburgh Greenspaces Router

A cross platform mobile app for iOS and Android that finds walking routes through urban green spaces instead of just the fastest path. This app was built with Esri's [ArcGIS Maps SDK for Flutter](https://developers.arcgis.com/flutter/), running on mobile map package data authored in ArcGIS Pro.

You can read more about this app and how it was built in the blog post [Find walking routes through urban green spaces with Flutter Maps SDK](https://www.esri.com/arcgis-blog/products/sdk-flutter/developers/find-walking-routes-via-urban-green-spaces-with-flutter-maps-sdk) on Esri's ArcGIS Blog.

<img width="826" height="465" alt="Greenspace_ArticleImage" src="https://github.com/user-attachments/assets/8bed768b-45db-4444-bceb-2192b174d87e" />

## Important data disclaimer
This app is for inspiration and planning only. Route results may not reflect real-world walkability. The routing does not account for elevation differences (e.g. bridges or underpasses) or whether streets are pedestrian-friendly or vehicle-accessible. Results are for guidance and exploration only, not suitable for navigation. Results to be exercised with caution.
 
## Data copyright info
Contains OS data © Crown copyright and database right 2025 (network and openspace data), green space data from OpenStreetMap, tree data Copyright City of Edinburgh Council, contains Ordnance Survey data © Crown copyright and database right 2025.

## Running the app

The app can be run on an iOS or Android simulator or device. 

- Clone or download this repository
- Navigate to the `edinburgh_greenspaces_router` directory and run `flutter pub upgrade` from the terminal to configure the dependencies.
- Install arcgis_maps_core from the terminal with `dart run arcgis_maps install`
- You will also need an API Key access token to run this app.
    - Follow the [Create an API Key tutorial](https://developers.arcgis.com/documentation/security-and-authentication/api-key-authentication/tutorials/create-an-api-key/) and copy your generated API Key.
    - Add the new API key directly to `main.dart` (not recommended for production use) or create an environment JSON file that can be loaded with `flutter run --dart-define-from-file=path/to/json/file.json`
    - The JSON file should be of format: `{ "API_KEY": "your_api_key_here"}`
- Ensure a simulator is running or a device is connected to your development machine
- Run or debug the app to launch it

## App screenshots

<img width="909" height="614" alt="GreenspacesSummary" src="https://github.com/user-attachments/assets/e5a88a4d-ece5-4aed-a2ff-a13c70d26b01" />



