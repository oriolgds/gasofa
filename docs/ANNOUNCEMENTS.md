# Remote Config Announcements

This app supports dynamic announcements fetched from the self-hosted remote config endpoint:
`https://gasofas.pages.dev/v2/remote/gasofa.json`.
The `announcements` field in the response must be a valid JSON array of objects.

## Data Structure

Here is an example of the expected JSON structure:

```json
[
  {
    "id": "promo_2024_spring",
    "type": "overlay",
    "title": "Spring Promo!",
    "description": "Get a special discount at participating stations. **Click here** to read more.",
    "image_url": "https://example.com/promo.png",
    "link": "https://example.com",
    "created_at": "2024-04-10T12:00:00Z"
  },
  {
    "id": "welcome_update_v2",
    "type": "modal",
    "title": "Welcome to Version 2.0",
    "description": "We have added *new features* and improved performance.",
    "image_url": "https://example.com/welcome.jpg",
    "created_at": "2024-04-09T08:30:00Z"
  },
  {
    "id": "general_news",
    "type": "page_only",
    "title": "Maintenance Notice",
    "description": "The app might be unstable on Sunday between 2am and 4am due to server maintenance.",
    "created_at": "2024-04-01T00:00:00Z"
  }
]
```

## Fields

| Field | Type | Required | Description |
|---|---|---|---|
| `id` | String | Yes | Unique identifier for the announcement. Used to track if the user has already seen it. |
| `type` | String | No | The behavior type. Defaults to `page_only` if omitted. (See types below). |
| `title` | String | No | The headline of the announcement. |
| `description` | String | No | The body text. **Supports Markdown**, including links and basic formatting. |
| `image_url` | String | No | URL to an image to be displayed with the announcement. It will be cached locally. |
| `link` | String | No | External URL to open when the user taps "Read More" or taps on the overlay. |
| `created_at` | String | No | ISO-8601 date string. Used to sort the announcements from newest to oldest. Defaults to current time if omitted. Announcements with a future date are hidden and will only appear once that date has arrived. |

## Announcement Types

The `type` field dictates how the announcement is presented to the user:

1. **`overlay`**
   - Appears as a non-intrusive notification banner sliding down from the top of the screen while the app is open.
   - It automatically disappears after a few seconds.
   - It can be dismissed manually by swiping up or tapping the close button.
   - Tapping it will open the associated `link` (if provided).
   - Only the newest unseen `overlay` is shown per app launch.

2. **`modal`**
   - Appears as a dialog box in the center of the screen when the user opens the app.
   - Forces the user to acknowledge it before continuing.
   - Only the newest unseen `modal` is shown per app launch.

3. **`page_only`**
   - Does not interrupt the user with an overlay or modal.
   - It will trigger a "new" indicator (red dot) on the gift icon in the top app bar.
   - It can only be viewed by navigating to the Announcements screen.

**Note on Seen Status:**
For `overlay` and `modal` types, once they are shown to the user, their `id` is stored locally, and they will not pop up again. They will remain visible in the Announcements screen. When a user visits the Announcements screen, *all* current announcements are marked as seen.
