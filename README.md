# Torque Auto Care team guide

[Open the project on GitHub](https://github.com/yousefammmar/mobile-project) · [Set up your copy](#local-setup) · [Find the design pages](#reference-pages) · [Test a booking](#team-test)

## Team list

Choose your task below. Yousef owns Tasks 1 and 3A. Salman builds the six manager screens in Task 3B using Yousef’s shared components.

| Task and lead | Work | Screens | Widgets PDF pages | Files on GitHub |
| --- | --- | --- | --- | --- |
| [1 · Yousef](#task-1-yousef) | Sign-in, registration, both profiles and shared setup | 7, 19–21 | 18, 30–32 | 33 |
| [2 · Joanne](#task-2-joanne) | Customer booking, calendar and tracking | 1–6 | 11–17 | 26 |
| [3A · Yousef](#task-3a-yousef) | Service catalogue, mechanic account creation and reusable widgets | Shared across roles | 19–24 for manager use | 9 |
| [3B · Salman](#task-3b-salman) | Manager screens, navigation, statistics and filters | 8–13 | 19–24 | 9 |
| [4 · Jbreel](#task-4-jbreel) | Mechanic jobs, timer, history and notifications | 14–18 | 25–29 | 14 |

**91 assigned source files** across 86 Dart files and 5 JavaScript files. Yousef owns 42, Joanne 26, Salman 9 and Jbreel 14. Shared files count once. The two configuration files in [Firebase setup](#firebase-setup) are tracked separately.

Use these tables for ownership when an older source header still says “Member 3” or “Member 4”. Check with the owner before changing a shared interface.

## Integration order

1. **Yousef** shares the widget constructors, service model and catalogue methods in [Task 3A](#task-3a-yousef). **Joanne** shares the request model and methods for reading, assigning, starting and completing bookings.
2. **Salman** can start the manager tabs, statistics and filters with sample data. Connect the six screens using the [manager dependencies](#manager-dependencies). **Jbreel** supplies the round button for Team and the launcher for calls and directions.
3. **Joanne, Salman and Jbreel** provide `CustomerShell`, `ManagerShell` and `MechanicShell`, respectively. Use constructors with no required arguments. **Yousef** connects them in `role_gate.dart` and agrees on route arguments with the screen owners.
4. Run the [team test](#team-test) using the same booking across all three accounts.

## Local setup

For a first checkout, run the following in a terminal.

```bash
git clone https://github.com/yousefammmar/mobile-project.git
cd mobile-project
flutter pub get
```

If you already cloned the project, open its folder and run `git pull --ff-only` on a clean `main` branch, then `flutter pub get`. Keep the committed [pubspec.lock](https://github.com/yousefammmar/mobile-project/blob/main/pubspec.lock) so the team uses the same package versions.

**Find a file in VS Code.** Open the folder that contains [pubspec.yaml](https://github.com/yousefammmar/mobile-project/blob/main/pubspec.yaml). Press `Cmd+P` on macOS or `Ctrl+P` on Windows and paste the path from your table. Clicking a path here opens the file on GitHub’s `main` branch.

The navigation instructions describe the intended flow. While a role’s shell is unfinished, use its temporary destination to test sign-in and profile access.

## Reference pages

Use the two Torque Auto Care PDFs shared separately from the code. The repository does not contain the PDFs. The numbers in the **Widgets PDF** columns are document pages. Screen numbers identify the app designs. For example, **screen 2** spans **pages 12–13**.

| Document | Where to look |
| --- | --- |
| **Widgets and Attributes** | Page 5 for the app map, 6–7 for colours, text and icons, 8–10 for shared widgets, 11–32 for the 21 designs, 33–39 for data and status rules, and 40–42 for open questions. |
| **Firebase Structure** | Pages 2–3 for accounts and the database map, 4–6 for fields, 7 for status changes, 8–9 for permissions and draft rules, 10 for queries and indexes, and 11 for functions and notifications. |

The Firebase document describes a proposed schema. Check the existing project before changing field names. Forms and settings mentioned on Widgets page 41 have no separate design page. Agree on those details with the relevant lead.

## Task 1 Yousef

**Own sign-in, registration, both profile pages and the shared app setup.** Start in [lib/screens/auth/](https://github.com/yousefammmar/mobile-project/tree/main/lib/screens/auth) and [lib/core/](https://github.com/yousefammmar/mobile-project/tree/main/lib/core). The customer and mechanic profile files live in their respective role folders.

1. Connect the existing Firebase project, then set the app theme and role routing. Use Widgets pages 5–7 and Firebase pages 2–4.
2. Build the two account screens and connect each successful sign-in to the correct home. Customer goes to 1, manager to 8 and mechanic to 14.
3. Implement both profile pages. Joanne connects your customer profile to the customer tabs. Jbreel connects your mechanic profile to the mechanic tabs.

| Screen | Widgets PDF | How to reach it | File to edit | What to build |
| --- | --- | --- | --- | --- |
| **20 · Sign in** | 31 | Open the app while signed out. | [lib/screens/auth/sign_in_screen.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/auth/sign_in_screen.dart) | Accept email and password. Offer a reset link and route each role to its home. |
| **21 · Sign up** | 32 | On Sign in, tap **Create an account**. | [lib/screens/auth/sign_up_screen.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/auth/sign_up_screen.dart) | Collect name, email, phone and password. Require at least eight password characters and terms acceptance. Register a customer. |
| **7 · Customer profile** | 18 | Sign in as a customer and tap **Profile**. | [lib/screens/customer/customer_profile_screen.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/customer/customer_profile_screen.dart) | Show name, email, vehicles and addresses. Connect Add a vehicle, Notifications and Sign out. |
| **19 · Mechanic profile** | 30 | Sign in as a mechanic and tap **Profile**. | [lib/screens/mechanic/mechanic_profile_screen.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/mechanic/mechanic_profile_screen.dart) | Show the name and role. Connect Notifications, Navigation app, Help and Sign out. |

**Coordinate with** Joanne for the shared [title bar](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/layout/title_bar.dart) and Jbreel for the [notification service](https://github.com/yousefammmar/mobile-project/blob/main/lib/services/notification_service.dart) on both profiles. Yousef also owns the shared page heading in [Task 3A](#task-3a-yousef).

### App startup, routing and styles

| Project file | Screens using it | Widgets PDF | What to build |
| --- | --- | --- | --- |
| [lib/main.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/main.dart) | 1–21 | 11–32 | Initialise Firebase before starting the app. |
| [lib/firebase_options.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/firebase_options.dart) | 1–21 | 11–32 | Generate or restore the FlutterFire configuration for the existing project. Keep this generated file free of manual edits. |
| [lib/app.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/app.dart) | 1–21 | 11–32 | Set up MaterialApp, the theme and the first route. |
| [lib/core/routing/app_router.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/core/routing/app_router.dart) | 1–21 | 11–32 | Register route names, destination screens and the request or service identifiers they need. |
| [lib/core/routing/role_gate.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/core/routing/role_gate.dart) | 1, 8, 14, 20 | 11, 19, 25, 31 | Read the signed-in role and open the matching home. Return signed-out users to screen 20. |
| [lib/core/theme/app_colors.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/core/theme/app_colors.dart) | 1–21 | 11–32 | Define the 11 colours from Widgets page 6. |
| [lib/core/theme/app_text_styles.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/core/theme/app_text_styles.dart) | 1–21 | 11–32 | Define reusable headings, body text and labels. The suggested fonts are Plus Jakarta Sans and Inter. |
| [lib/core/theme/app_theme.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/core/theme/app_theme.dart) | 1–21 | 11–32 | Combine colours and typography into one app theme. |

### Accounts, profiles and Cloud Functions

| Project file | Screens using it | Widgets PDF | What to build |
| --- | --- | --- | --- |
| [lib/models/user_role.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/models/user_role.dart) | 1, 7–9, 12, 14, 19–21 | 11, 18–20, 23, 25, 30–32 | Represent customer, manager and mechanic roles. |
| [lib/models/app_user.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/models/app_user.dart) | 1, 7–9, 12, 19–21 | 11, 18–20, 23, 30–32 | Represent identity, preferences and mechanic availability. See Firebase page 4. |
| [lib/models/vehicle.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/models/vehicle.dart) | 2, 4, 6–11, 14–18 | 12–13, 15, 17–22, 25–29 | Store make, model, year and plate for saved cars and booking snapshots. |
| [lib/models/address.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/models/address.dart) | 2, 4, 7, 9, 11, 14–17 | 12–13, 15, 18, 20, 22, 25–28 | Store the address label, house, street, area and optional coordinates. |
| [lib/services/auth_service.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/services/auth_service.dart) | 7, 19–21 | 18, 30–32 | Handle sign-in, registration, reset emails, role claims and sign-out. |
| [lib/services/user_service.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/services/user_service.dart) | 1, 7–9, 12, 19, 21 | 11, 18–20, 23, 30, 32 | Read and update profiles. List mechanics and call the mechanic creation function for Salman. |
| [lib/services/vehicle_service.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/services/vehicle_service.dart) | 2, 7 | 12–13, 18 | List and add vehicles for the signed-in customer. Share saved vehicles with Joanne. |
| [lib/services/address_service.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/services/address_service.dart) | 2, 7 | 12–13, 18 | List and add addresses for profiles and booking prefill. |
| [functions/index.js](https://github.com/yousefammmar/mobile-project/blob/main/functions/index.js) | 2, 9, 12, 15–16, 21 | 12–13, 20, 23, 26–27, 32 | Initialise Firebase Admin and export the four functions from the team. See Firebase page 11. |
| [functions/set_customer_role.js](https://github.com/yousefammmar/mobile-project/blob/main/functions/set_customer_role.js) | 21 | 32 | Set the customer role for a new customer registration. See Firebase pages 2 and 11. |

### Shared inputs and profile widgets

| Project file | Screens using it | Widgets PDF | What to build |
| --- | --- | --- | --- |
| [lib/core/utils/validators.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/core/utils/validators.dart) | 2, 20–21 | 12–13, 31–32 | Check email, password length, phone and required fields. |
| [lib/core/utils/initials.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/core/utils/initials.dart) | 1, 6–7, 9, 11–12, 19 | 11, 17–18, 20, 22–23, 30 | Build initials from the first and last name. |
| [lib/widgets/avatar.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/avatar.dart) | 1, 6–7, 9, 11–12, 19 | 11, 17–18, 20, 22–23, 30 | Render a reusable initials circle in the sizes used on cards and profiles. |
| [lib/widgets/buttons/primary_button.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/buttons/primary_button.dart) | 2–3, 9, 13, 15, 17, 20–21 | 12–14, 20, 24, 26, 28, 31–32 | Build the main action button with disabled and loading states. |
| [lib/widgets/fields/app_text_field.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/fields/app_text_field.dart) | 2, 20–21 | 12–13, 31–32 | Build a labelled input with optional validation feedback. |
| [lib/widgets/fields/password_field.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/fields/password_field.dart) | 20–21 | 31–32 | Hide password characters and allow the user to toggle visibility. |
| [lib/widgets/fields/phone_field.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/fields/phone_field.dart) | 2, 21 | 12–13, 32 | Display the country code and phone input shared by booking and sign-up. |
| [lib/widgets/fields/terms_checkbox.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/fields/terms_checkbox.dart) | 21 | 32 | Capture consent and expose the Terms and Privacy Policy links. |
| [lib/widgets/layout/logo_lockup.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/layout/logo_lockup.dart) | 1, 20 | 11, 31 | Combine the wrench icon with the Torque Auto Care name. |
| [lib/widgets/layout/menu_row.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/layout/menu_row.dart) | 7, 19 | 18, 30 | Build settings rows and the sign-out variant for both profiles. |
| [lib/widgets/text_link.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/text_link.dart) | 7–8, 20–21 | 18–19, 31–32 | Build inline actions such as Forgot password, Add a vehicle and See all. |

### Firebase setup

Reuse the existing Firebase project, `torque-auto-care-bb9c4`. Yousef coordinates the two configuration files below with the team before any changes to live settings.

| Project root path | Firebase PDF | What to check |
| --- | --- | --- |
| `firestore.rules` | 8–9 | Compare the existing role permissions with the draft. Preserve the working rules when bringing them into the repository. |
| `firestore.indexes.json` | 10 | Compare existing indexes with the queries used by the three roles. Preserve the project’s current indexes. |

**Spark demo.** Keep the Cloud Functions code for local testing. The live Spark demo uses active customer profiles, existing staff accounts and Firestore status updates. When a request has no number, display its document ID. Test mechanic creation, automatic numbering and notification triggers separately in the emulator. Keep service account keys out of Git.

### Yousef’s checks

- [ ] Each role lands on its own home. Sign out from either profile returns to screen 20.
- [ ] Registration catches invalid fields, a short password and missing consent. A valid sign-up creates a customer.
- [ ] Joanne can read the user’s saved vehicles and addresses. Jbreel can use the stored navigation preference.

[Back to the team list](#team-list) · [Test a booking together](#team-test)

## Task 2 Joanne

**Own the customer booking flow, calendar and tracking.** Start in [lib/screens/customer/](https://github.com/yousefammmar/mobile-project/tree/main/lib/screens/customer). Build the calendar in [lib/widgets/date_sheet.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/date_sheet.dart). Yousef owns the customer profile on screen 7.

1. Build the three customer tabs and connect the service grid to Yousef’s catalogue. Read Widgets pages 11–17.
2. Use Yousef’s vehicle and address services to prefill the form. Confirm a date, submit a booking and pass the saved request ID to the confirmation screen.
3. Agree on the shared request methods with Salman and Jbreel. Use Firebase pages 6–7 and 10–11 for fields, transitions, queries and numbering.

| Screen | Widgets PDF | How to reach it | File to edit | What to build |
| --- | --- | --- | --- | --- |
| **1 · Services** | 11 | Sign in as a customer or tap **Services**. | [lib/screens/customer/services_screen.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/customer/services_screen.dart) | Show enabled services in a two-column grid with icons and durations. Pass the selected service to screen 2. |
| **2 · New request** | 12–13 | Tap a service on screen 1. | [lib/screens/customer/new_request_screen.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/customer/new_request_screen.dart) | Prefill vehicle and location. Validate the phone and appointment, show the notice and submit one request. |
| **3 · Preferred date** | 14 | Tap **Preferred date** on screen 2. | [lib/widgets/date_sheet.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/date_sheet.dart) | Open the calendar as a bottom sheet. Disable past dates and return the confirmed day to screen 2. |
| **4 · Request sent** | 15 | Tap **Submit request** on screen 2. | [lib/screens/customer/request_sent_screen.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/customer/request_sent_screen.dart) | Show the saved booking summary and live progress. **Back to services** returns to screen 1. |
| **5 · My requests** | 16 | Tap the customer **Requests** tab. | [lib/screens/customer/my_requests_screen.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/customer/my_requests_screen.dart) | List the signed-in customer’s bookings under Active and Past. Open the selected request by ID. |
| **6 · Request details** | 17 | Open a booking on screen 5. | [lib/screens/customer/request_details_screen.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/customer/request_details_screen.dart) | Show the status, assigned mechanic and timestamped timeline. Enable calling when a mechanic’s number is available. |

**Reuse** Yousef’s [vehicle service](https://github.com/yousefammmar/mobile-project/blob/main/lib/services/vehicle_service.dart) and [address service](https://github.com/yousefammmar/mobile-project/blob/main/lib/services/address_service.dart), Yousef’s [catalogue](https://github.com/yousefammmar/mobile-project/blob/main/lib/services/catalog_service.dart) and Jbreel’s [phone launcher](https://github.com/yousefammmar/mobile-project/blob/main/lib/services/launcher_service.dart). Use [Yousef’s customer profile](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/customer/customer_profile_screen.dart) for the third tab.

### Customer navigation and shared request data

| Project file | Screens using it | Widgets PDF | What to build |
| --- | --- | --- | --- |
| [lib/screens/customer/customer_shell.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/customer/customer_shell.dart) | 1, 5–7 | 11, 16–18 | Connect Services, Requests and Yousef’s Profile tab. Preserve the Requests tab on screen 6. |
| [lib/models/request_status.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/models/request_status.dart) | 2, 4–6, 8–12, 14–18 | 12–13, 15–17, 19–23, 25–29 | Represent the stored values `new`, `assigned`, `in_progress` and `completed`. |
| [lib/models/service_request.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/models/service_request.dart) | 2, 4–6, 8–12, 14–18 | 12–13, 15–17, 19–23, 25–29 | Store a snapshot of the service, vehicle and address, plus assignment details and timestamps. |
| [lib/services/request_service.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/services/request_service.dart) | 2, 4–6, 8–12, 14–18 | 12–13, 15–17, 19–23, 25–29 | Create and watch requests. Provide queries for each role and shared methods to assign, start and complete work. |
| [functions/number_request.js](https://github.com/yousefammmar/mobile-project/blob/main/functions/number_request.js) | 2, 9, 11 | 12–13, 20, 22 | Assign the next request number when a booking is created. Coordinate with Yousef’s function exports. See Firebase pages 6 and 11. |

### Dates, service cards and booking controls

| Project file | Screens using it | Widgets PDF | What to build |
| --- | --- | --- | --- |
| [lib/core/utils/date_formatter.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/core/utils/date_formatter.dart) | 2–6, 8–12, 14–18 | 12–17, 19–23, 25–29 | Format calendar labels, appointment times and event times using Widgets page 37. |
| [lib/core/utils/duration_formatter.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/core/utils/duration_formatter.dart) | 1–2, 13, 16–17 | 11–13, 24, 27–28 | Format estimated service durations and time spent on a job. |
| [lib/core/utils/service_icons.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/core/utils/service_icons.dart) | 1–2, 5, 8, 10, 13–14, 17–18 | 11–13, 16, 19, 21, 24–25, 28–29 | Map the service keys on Firebase page 5 to icons. |
| [lib/widgets/service_icon_tile.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/service_icon_tile.dart) | 1–2, 5, 8, 10, 13–14, 17–18 | 11–13, 16, 19, 21, 24–25, 28–29 | Render a service icon inside a rounded tile. |
| [lib/widgets/cards/service_card.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/cards/service_card.dart) | 1 | 11 | Show an enabled service, icon and estimated duration on the home grid. |
| [lib/widgets/fields/dropdown_field.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/fields/dropdown_field.dart) | 2 | 12–13 | Open the date sheet or preferred time list and show the selected value. |
| [lib/widgets/cards/notice_card.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/cards/notice_card.dart) | 2 | 12–13 | Explain that a preferred appointment awaits confirmation. |
| [lib/widgets/buttons/round_back_button.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/buttons/round_back_button.dart) | 2, 6, 9, 11, 15–16, 21 | 12–13, 17, 20, 22, 26–27, 32 | Return from detail pages and forms. |
| [lib/widgets/buttons/secondary_button.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/buttons/secondary_button.dart) | 4 | 15 | Return to Services from the booking confirmation. |

### Tracking and shared layouts

| Project file | Screens using it | Widgets PDF | What to build |
| --- | --- | --- | --- |
| [lib/widgets/cards/request_card.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/cards/request_card.dart) | 5, 8, 10 | 16, 19, 21 | Show customer and manager request cards, including their different details. |
| [lib/widgets/cards/summary_card.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/cards/summary_card.dart) | 4, 17 | 15, 28 | Render labelled rows for a request or a completed job. |
| [lib/widgets/layout/section_label.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/layout/section_label.dart) | 2, 5–7, 9, 11, 14, 17–19 | 12–13, 16–18, 20, 22, 25, 28–30 | Build reusable section labels and day headings. |
| [lib/widgets/layout/success_header.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/layout/success_header.dart) | 4, 17 | 15, 28 | Show the confirmation icon, heading and message on screens 4 and 17. |
| [lib/widgets/layout/title_bar.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/layout/title_bar.dart) | 2, 6, 9, 11, 15–16, 21 | 12–13, 17, 20, 22, 26–27, 32 | Centre the page title with a back button and optional status chip. |
| [lib/widgets/progress_timeline.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/progress_timeline.dart) | 4, 6, 11 | 15, 17, 22 | Render progress from the same request timestamps on screens 4, 6 and 11. See Widgets page 38. |

### Joanne’s checks

- [ ] A disabled service is hidden. Choosing an enabled one keeps the correct service through submission.
- [ ] The calendar blocks past days and returns the confirmed date. The submission creates one request with status `new`.
- [ ] My requests shows only the current customer’s bookings. The timeline updates after assignment, start and completion.

[Back to the team list](#team-list) · [Test a booking together](#team-test)

## Task 3A Yousef

**Build the components Salman uses on screens 8–13.** These nine files also support customer booking and mechanic jobs. Use Widgets pages 19–24 and 37–38, plus Firebase pages 4–7, 10 and 11.

### Shared widgets

| Project file | Screens using it | Widgets PDF | What to build |
| --- | --- | --- | --- |
| [lib/widgets/layout/page_heading.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/layout/page_heading.dart) | 1, 5, 8–16, 18, 20–21 | 11, 16, 19–27, 29, 31–32 | Build large headings with optional subtext and a trailing action. |
| [lib/widgets/status_chip.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/status_chip.dart) | 5–6, 8–12, 14–16, 18 | 16–17, 19–23, 25–27, 29 | Show request status and mechanic availability. Use the colours and labels on Widgets page 38. |
| [lib/widgets/cards/info_card.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/cards/info_card.dart) | 2, 9, 11, 15–16 | 12–13, 20, 22, 26–27 | Build labelled rows for service, customer, car, address or appointment details with optional actions. |
| [lib/widgets/cards/person_card.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/cards/person_card.dart) | 6, 11–12 | 17, 22–23 | Combine avatar, name, subtitle and an optional action or availability label. |
| [lib/widgets/cards/mechanic_select_card.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/cards/mechanic_select_card.dart) | 9 | 20 | Show the mechanic’s name, workload on the requested date and selection indicator. |
| [lib/widgets/cards/service_switch_row.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/cards/service_switch_row.dart) | 13 | 24 | Show the service icon, name, duration and enabled switch. |

### Catalogue and mechanic accounts

| Project file | Screens using it | Widgets PDF | What to build |
| --- | --- | --- | --- |
| [lib/models/service.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/models/service.dart) | 1–2, 13 | 11–13, 24 | Represent service name, icon key, duration, enabled flag and sort order. See Firebase page 5. |
| [lib/services/catalog_service.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/services/catalog_service.dart) | 1, 13 | 11, 24 | List enabled services for customers and all services for managers. Implement add and toggle actions. |
| [functions/create_mechanic.js](https://github.com/yousefammmar/mobile-project/blob/main/functions/create_mechanic.js) | 12 | 23 | Check the caller’s manager role, create the mechanic account and save the user record. Export through Task 1’s index.js. See Firebase page 11. |

### Task 3A checks

- [ ] Share the six widget constructors with Salman. Confirm that the widgets can be tested with sample values without importing manager screens.
- [ ] Verify that managers see every service and customers see only enabled ones. Share the catalogue methods with Joanne and Salman.
- [ ] Test mechanic creation locally with an active manager and confirm that a customer cannot create a staff account.

[Back to the team list](#team-list) · [Test a booking together](#team-test)

## Task 3B Salman

**Build the manager experience on screens 8–13.** Salman owns six screens, one navigation shell and two controls. Start with the four tabs in [lib/screens/manager/](https://github.com/yousefammmar/mobile-project/tree/main/lib/screens/manager). Use Widgets pages 19–24 and Firebase pages 4–7 and 10.

| Screen | Widgets PDF | How to reach it | File to edit | What to build |
| --- | --- | --- | --- | --- |
| **8 · Dashboard** | 19 | Sign in as a manager or tap **Dashboard**. | [lib/screens/manager/dashboard_screen.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/manager/dashboard_screen.dart) | Show the greeting, counts for New, In progress and Done today, and new request cards. **See all** opens screen 10. |
| **9 · Assign a mechanic** | 20 | Open a **New** card on screen 8 or 10. | [lib/screens/manager/assign_request_screen.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/manager/assign_request_screen.dart) | Show booking details, mechanic availability and daily workload. Enable Assign after selecting one mechanic. |
| **10 · Requests** | 21 | Tap **Requests** or **See all**. | [lib/screens/manager/manager_requests_screen.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/manager/manager_requests_screen.dart) | Filter by status. Open new requests on screen 9 and in-progress requests on screen 11. |
| **11 · Request in progress** | 22 | On screen 10, open an **In progress** card. | [lib/screens/manager/manager_request_screen.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/manager/manager_request_screen.dart) | Show a read-only view of the customer, vehicle, address, assigned mechanic and progress. |
| **12 · Team** | 23 | Tap the manager **Team** tab. | [lib/screens/manager/team_screen.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/manager/team_screen.dart) | Show mechanic count and availability. Test the **+** action with the local account function. Use existing mechanics for the Spark demo. |
| **13 · Manage services** | 24 | Tap the manager **Services** tab. | [lib/screens/manager/manage_services_screen.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/manager/manage_services_screen.dart) | List every service with a switch and duration. Add a service and reflect availability changes on screen 1. |

### Manager navigation and controls

| Project file | Screens using it | Widgets PDF | What to build |
| --- | --- | --- | --- |
| [lib/screens/manager/manager_shell.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/manager/manager_shell.dart) | 8, 10–13 | 19, 21–24 | Connect Dashboard, Requests, Team and Services. Keep the Requests tab on screen 11. |
| [lib/widgets/cards/stat_tile.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/cards/stat_tile.dart) | 8 | 19 | Display the three dashboard counts using the definitions on Widgets page 37. |
| [lib/widgets/filter_chip_row.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/filter_chip_row.dart) | 10 | 21 | Offer All, New, Assigned, In progress and Completed filters. |

### Manager dependencies

| Screen | Yousef supplies through Tasks 1 and 3A | Other team input |
| --- | --- | --- |
| 8 · Dashboard | `PageHeading`, user profile and theme | Joanne’s request service and request cards |
| 9 · Assign a mechanic | `PageHeading`, `InfoCard`, `MechanicSelectCard`, `StatusChip` and mechanic list | Joanne’s request details, daily workload data and assignment method |
| 10 · Requests | `PageHeading` and theme | Joanne’s request stream, statuses and cards |
| 11 · Request in progress | `PageHeading`, `InfoCard`, `PersonCard` and `StatusChip` | Joanne’s request details and progress timeline |
| 12 · Team | `PageHeading`, `PersonCard`, `StatusChip`, user service and local account function | Joanne’s workload data and Jbreel’s round button |
| 13 · Manage services | `PageHeading`, service model, catalogue service and `ServiceSwitchRow` | Joanne verifies changes on screen 1 |

**Reuse** Yousef’s [user service](https://github.com/yousefammmar/mobile-project/blob/main/lib/services/user_service.dart) for mechanic accounts and Joanne’s [request service](https://github.com/yousefammmar/mobile-project/blob/main/lib/services/request_service.dart) for assignments. Jbreel supplies the [round button](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/buttons/round_icon_button.dart) used on Team.

Salman passes the selected request and mechanic to Joanne’s assignment method. When the four tabs are ready, Salman gives Yousef the `ManagerShell` entry point for sign-in routing.

### Salman’s checks

- [ ] Dashboard counts and request filters match the same underlying records.
- [ ] A new request opens screen 9. Assignment saves the selected mechanic and the job appears for that mechanic.
- [ ] The Team page reflects availability. Switching a service off removes it from the customer grid.

[Back to the team list](#team-list) · [Test a booking together](#team-test)

## Task 4 Jbreel

**Own mechanic jobs, the timer, history and notifications.** Start in [lib/screens/mechanic/](https://github.com/yousefammmar/mobile-project/tree/main/lib/screens/mechanic). Yousef owns the mechanic profile on screen 19. Read Widgets pages 25–29 and Firebase pages 5–7, 10 and 11.

1. Connect Jobs, History and Yousef’s Profile tab. Use Joanne’s request service to load work for the signed-in mechanic.
2. Build both states of the same job screen. Read the stored start time whenever the job reopens so the timer stays accurate.
3. Connect phone calls and directions, then handle notification permission, device tokens and request updates.

| Screen | Widgets PDF | How to reach it | File to edit | What to build |
| --- | --- | --- | --- | --- |
| **14 · My jobs** | 25 | Sign in as a mechanic or tap **Jobs**. | [lib/screens/mechanic/my_jobs_screen.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/mechanic/my_jobs_screen.dart) | Show today’s assigned and active work. Highlight Next up and list Later today in time order. |
| **15 · Assigned job** | 26 | Open an assigned job on screen 14 or the next job on screen 17. | [lib/screens/mechanic/job_screen.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/mechanic/job_screen.dart) | Show the customer, car, location and appointment. Connect Call, Directions and Start service. |
| **16 · Job in progress** | 27 | Tap **Start service** on screen 15 or reopen an active job. | [lib/screens/mechanic/job_screen.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/mechanic/job_screen.dart) | Use the saved start time for the timer. **Mark as completed** saves the finish time and opens screen 17. |
| **17 · Job completed** | 28 | Finish a job on screen 16. | [lib/screens/mechanic/job_completed_screen.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/mechanic/job_completed_screen.dart) | Show start, finish and elapsed time. Offer the next job if one exists and a return to My jobs. |
| **18 · History** | 29 | Tap the mechanic **History** tab. | [lib/screens/mechanic/history_screen.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/mechanic/history_screen.dart) | Group the signed-in mechanic’s completed jobs by day and show the finish time, newest first. |

**Reuse** [Yousef’s mechanic profile](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/mechanic/mechanic_profile_screen.dart) for the third tab, [Joanne’s request service](https://github.com/yousefammmar/mobile-project/blob/main/lib/services/request_service.dart) for job updates and [Yousef’s information card](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/cards/info_card.dart) for customer, vehicle and address details. Screens 15 and 16 share one Dart file.

### Mechanic navigation, actions and notifications

| Project file | Screens using it | Widgets PDF | What to build |
| --- | --- | --- | --- |
| [lib/screens/mechanic/mechanic_shell.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/screens/mechanic/mechanic_shell.dart) | 14, 18–19 | 25, 29–30 | Connect Jobs, History and the mechanic profile supplied by Yousef. |
| [lib/services/launcher_service.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/services/launcher_service.dart) | 6, 15, 19 | 17, 26, 30 | Support calls on screens 6 and 15. Open directions using the navigation preference from screen 19. |
| [lib/services/notification_service.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/services/notification_service.dart) | 2, 7, 9, 15–16, 19 | 12–13, 18, 20, 26–27, 30 | Request permission, store and refresh device tokens, and receive messages. Connect both profile settings with Yousef. |
| [functions/notify_on_request_change.js](https://github.com/yousefammmar/mobile-project/blob/main/functions/notify_on_request_change.js) | 2, 9, 15–16 | 12–13, 20, 26–27 | Send updates for creation, assignment, start and completion. Follow the proposed recipients on Firebase page 11 and coordinate exports with Yousef. |

### Job cards and controls

| Project file | Screens using it | Widgets PDF | What to build |
| --- | --- | --- | --- |
| [lib/widgets/cards/next_up_card.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/cards/next_up_card.dart) | 14 | 25 | Show the first job, vehicle, address, status and open-job action. |
| [lib/widgets/cards/job_row.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/cards/job_row.dart) | 14, 17–18 | 25, 28–29 | Render later jobs, the next job after completion and completed history entries. |
| [lib/widgets/cards/status_banner.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/cards/status_banner.dart) | 6, 16 | 17, 27 | Provide the active timer banner for screen 16 and the completed banner for Joanne’s screen 6. |
| [lib/widgets/buttons/directions_button.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/buttons/directions_button.dart) | 15 | 26 | Launch directions from the assigned job address. |
| [lib/widgets/buttons/round_icon_button.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/buttons/round_icon_button.dart) | 3, 6, 12, 14–15 | 14, 17, 23, 25–26 | Provide the compact action used to close the calendar, call, add a mechanic or open a job. |
| [lib/widgets/buttons/success_button.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/widgets/buttons/success_button.dart) | 16 | 27 | Show the green Mark as completed action on screen 16. |

### Jbreel’s checks

- [ ] Each mechanic sees only their own work. Starting a job once records its start time, and reopening the job preserves elapsed time.
- [ ] Completion saves the finish time, opens the summary and moves the job to History. Hide Next job when none remains.
- [ ] Calls, directions and notification preferences work on a device. Denying notification permission still allows the mechanic to use Jobs.

[Back to the team list](#team-list) · [Test a booking together](#team-test)

## Team test

Use one customer, one manager and one mechanic. Follow the same request ID through all four stages. Joanne owns the shared [lib/services/request_service.dart](https://github.com/yousefammmar/mobile-project/blob/main/lib/services/request_service.dart). Each screen owner connects their own button to it. Firebase pages 6–7 define the stored fields.

| Step | Who acts | Expected result | Who checks the result |
| --- | --- | --- | --- |
| 1 · Submit | Joanne, screen 2 | `new` and `createdAt` | Joanne sees confirmation on 4. Salman finds the same booking on 8. |
| 2 · Assign | Salman, screen 9 | `assigned`, `mechanicId` and `assignedAt` | Jbreel sees the job on 14 for its scheduled day. Joanne sees the mechanic on 6. |
| 3 · Start | Jbreel, screen 15 | `in_progress` and `startedAt` | Jbreel sees the timer on 16. Salman checks 11 and Joanne checks 6. |
| 4 · Complete | Jbreel, screen 16 | `completed` and `completedAt` | Jbreel checks 17 and 18. Joanne checks Past on 5. Salman checks the completed filter on 10. |

**Before the demo**, Yousef checks sign-in and profile access for the test users. Choose an appointment for today so the job appears on screen 14. Jbreel can compare each notification with the recipient list on Firebase page 11.

[Back to the team list](#team-list)
