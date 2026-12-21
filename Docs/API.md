# Kampus API Contract

This file is the agreement between the Flask backend and the Flutter app.
If Flask returns something different from what is written here, the Flutter screen breaks. So **this file wins**: build exactly what it says, and if it needs to change, edit this file first.

---

## How to use this file

1. Find your endpoint in [section 2](#2-all-endpoints-at-a-glance) and jump to its details.
2. **Flask side:** write the route so it accepts and returns exactly the JSON shown.
3. **Flutter side:** write the model (`fromJson`) and repository call using exactly the same keys.
4. Test the endpoint in the browser (for `GET`) or in Postman / Thunder Client (for the rest) **before** building the screen.
5. Tick the boxes in the table when you finish.
6. Want to change something? Open a pull request that edits this file, and tell the team.

---

## 1. Basics (read this first)

### 1.1 Base URL

Every URL in this file starts with `/api`.

| Where the app runs | Base URL |
|---|---|
| Chrome or Windows desktop | `http://127.0.0.1:5000/api` |
| Android emulator | `http://10.0.2.2:5000/api` |
| Real phone | `http://<your-PC-IP>:5000/api` |

So `GET /clubs` means `GET http://127.0.0.1:5000/api/clubs`.

### 1.2 JSON rules

| Rule | Example |
|---|---|
| Everything is JSON (`Content-Type: application/json`) | |
| Keys are `snake_case` and match the database column names | `full_name`, `event_date` |
| Dates and times are ISO 8601 text | `"2026-12-17T10:00:00"` |
| Yes/no values are real booleans | `true`, `false` |
| Money is a number, and `0` means free | `0`, `25.5` |
| A missing value is `null`, not an empty string | `"end_date": null` |
| **Categories are always sent and filtered by name** | `"category": "Technology"` |

### 1.3 Who is logged in (the token)

After login or sign-up the server returns a `token`. Flutter keeps it and sends it with **every** request:

```
Authorization: Bearer <token>
```

- The server reads the user from the token. **Never send `user_id` in a request body** to say who you are.
- Every endpoint needs a token **except** the ones marked "Public" in the table below.
- Tokens last 7 days. After that the server answers `401` and the app sends the user back to the login screen.
- **Logging out** just means Flutter deletes the token. There is no logout endpoint.

How the backend does it (Member 1 builds this first, everyone else reuses it):
- The token is signed with `itsdangerous`, which is already installed with Flask, so no new package.
- `SECRET_KEY` goes in `.env` (and a fake one in `.env.example`).
- A `login_required` decorator in `app/utils/auth.py` puts the current user on the request.
- A `role_required("club_representative")` decorator protects representative-only endpoints.

### 1.4 Roles

| Role | Who | Can do |
|---|---|---|
| `student` | Normal users | Browse, register for events, follow clubs |
| `club_representative` | Club organisers | Everything a student can, plus manage their own club, events, check-in and reports |

A representative can only touch **their own club's** data. Otherwise answer `403`.
A representative of a club that is not `approved` yet can log in, but cannot create or publish events (`403`).

### 1.5 Status codes

| Code | Meaning | When |
|---|---|---|
| `200` | OK | Normal success |
| `201` | Created | A new row was made (sign-up, new event, new registration) |
| `400` | Bad request | Missing or invalid field |
| `401` | Not logged in | No token, or token expired or wrong |
| `403` | Not allowed | Logged in, but wrong role or not your club |
| `404` | Not found | The id does not exist |
| `409` | Conflict | Already registered, event full, email already used |
| `500` | Server error | A bug. It should never be on purpose |

### 1.6 Errors always look the same

```json
{ "error": "This event is full" }
```

One key, `error`, holding a message that is safe to show to the user. Flutter's `ApiClient` already reads this key.

---

## 2. All endpoints at a glance

Tick **Flask** when the endpoint works in Postman, and **Flutter** when the screen uses it.

| # | Method | URL | What it does | Login? | Owner | Flask | Flutter |
|---|---|---|---|---|---|---|---|
| **Authentication** | | | | | | | |
| 1 | GET | `/universities` | List universities for the dropdown | Public | Member 1 | ☑ | ☑ |
| 2 | POST | `/auth/register/student` | Create student account | Public | Member 1 | ☑ | ☑ |
| 3 | POST | `/auth/register/club` | Request club representative account | Public | Member 1 | ☑ | ☑ |
| 4 | POST | `/auth/login` | Log in | Public | Member 1 | ☑ | ☑ |
| 5 | POST | `/auth/forgot-password` | Send reset link | Public | Member 1 | ☑ | ☑ |
| 6 | POST | `/auth/reset-password` | Set new password from the link | Public | Member 1 | ☑ | ☑ |
| **Profile and settings** | | | | | | | |
| 7 | GET | `/profile` | My profile and stats | Yes | Member 1 | ☑ | ☑ |
| 8 | PUT | `/profile` | Edit my details | Yes | Member 1 | ☑ | ☑ |
| 9 | PUT | `/profile/password` | Change password | Yes | Member 1 | ☑ | ☑ |
| 10 | GET | `/profile/preferences` | Get notification settings | Yes | Member 1 | ☑ | ☑ |
| 11 | PUT | `/profile/preferences` | Save notification settings | Yes | Member 1 | ☑ | ☑ |
| **Clubs** | | | | | | | |
| 12 | GET | `/clubs` | List and search clubs | Yes | Member 2 | ☐ | ☐ |
| 13 | GET | `/clubs/<club_id>` | One club | Yes | Member 2 | ☐ | ☐ |
| 14 | PUT | `/clubs/<club_id>` | Edit club profile | Rep | Member 2 | ☐ | ☐ |
| 15 | POST | `/clubs/<club_id>/follow` | Follow a club | Yes | Member 2 | ☐ | ☐ |
| 16 | DELETE | `/clubs/<club_id>/follow` | Unfollow a club | Yes | Member 2 | ☐ | ☐ |
| **Events: managing (club side)** | | | | | | | |
| 17 | GET | `/clubs/<club_id>/events` | My club's events (Published / Drafts / Past) | Rep | Member 2 | ☐ | ☐ |
| 18 | POST | `/events` | Create an event | Rep | Member 2 | ☐ | ☐ |
| 19 | PUT | `/events/<event_id>` | Edit an event | Rep | Member 2 | ☐ | ☐ |
| 20 | DELETE | `/events/<event_id>` | Delete (cancel) an event | Rep | Member 2 | ☐ | ☐ |
| **Events: discovery (student side)** | | | | | | | |
| 21 | GET | `/categories` | List categories | Yes | Member 3 | ☐ | ☐ |
| 22 | GET | `/events` | Browse, search, filter events | Yes | Member 3 | ☐ | ☐ |
| 23 | GET | `/events/<event_id>` | One event | Yes | Member 3 | ☐ | ☐ |
| 24 | GET | `/events/saved` | My saved events | Yes | Member 3 | ☐ | ☐ |
| 25 | POST | `/events/<event_id>/save` | Save an event | Yes | Member 3 | ☐ | ☐ |
| 26 | DELETE | `/events/<event_id>/save` | Unsave an event | Yes | Member 3 | ☐ | ☐ |
| **Registration and tickets** | | | | | | | |
| 27 | POST | `/events/<event_id>/register` | Register and get a ticket | Yes | Member 4 | ☐ | ☐ |
| 28 | GET | `/registrations/mine` | My events (Upcoming / Past) | Yes | Member 4 | ☐ | ☐ |
| 29 | GET | `/registrations/<registration_id>` | One ticket (for the QR screen) | Yes | Member 4 | ☐ | ☐ |
| 30 | DELETE | `/registrations/<registration_id>` | Cancel my registration | Yes | Member 4 | ☐ | ☐ |
| **Check-in and attendance** | | | | | | | |
| 31 | POST | `/check-in` | Check a ticket in | Rep | Member 5 | ☐ | ☐ |
| 32 | GET | `/events/<event_id>/attendance` | Attendance numbers | Rep | Member 5 | ☐ | ☐ |
| 33 | GET | `/events/<event_id>/students` | Registered students list | Rep | Member 5 | ☐ | ☐ |
| **Club dashboard** | | | | | | | |
| 34 | GET | `/clubs/<club_id>/dashboard` | Dashboard numbers | Rep | Member 5 | ☐ | ☐ |

**"Rep"** means a logged-in `club_representative` of that club.
**Already exists:** `GET /health` (checks Flask and MySQL).

How this maps to the checklist in issue #22: authentication = section 3, clubs = section 5, events = section 6, registration = section 7, check-in = section 8. Sections 4 and 9 cover profile and dashboard screens that the checklist did not list.

---

## 3. Authentication (Member 1)

Figma pages: 3 Log in, 5 Student sign-up, 6 Club sign-up, 7 Forgot password.

### The `user` object

Login and sign-up return this. Use it everywhere a user is shown.

```json
{
  "user_id": 7,
  "full_name": "Alex Morgan",
  "email": "alex.morgan@northbridge.edu",
  "role": "student",
  "student_id": "202601248",
  "university_id": 1,
  "club_id": null,
  "club_status": null
}
```

For a representative, `club_id` is their club and `club_status` is `"pending"`, `"approved"` or `"rejected"`. For a student both are `null`.

### 1. GET `/universities`  · Public

Fills the "Select your university" dropdown.

Success `200`:
```json
[
  { "university_id": 1, "name": "Northbridge University" }
]
```

### 2. POST `/auth/register/student`  · Public

Request:
```json
{
  "full_name": "Alex Morgan",
  "email": "alex.morgan@northbridge.edu",
  "student_id": "202601248",
  "university_id": 1,
  "password": "secret123"
}
```
Success `201`:
```json
{ "token": "eyJ...", "user": { "...the user object..." } }
```
Errors:
- `400` a field is missing, the email is invalid, or the password is shorter than 8 characters or has no number ("Use at least 8 characters, with a number")
- `409` `"This email is already registered"` or `"This student ID is already registered"`

### 3. POST `/auth/register/club`  · Public

Creates the user (role `club_representative`) **and** a club with `approval_status = pending`.

Request:
```json
{
  "full_name": "Sara Ali",
  "email": "sara.ali@northbridge.edu",
  "university_id": 1,
  "club_name": "Innovation Society",
  "club_role": "President",
  "password": "secret123"
}
```
Success `201`: same shape as student sign-up. The `user` has `club_id` set and `club_status: "pending"`.
Errors: same as student sign-up.

> The Figma club form has no university field. See [open question 1](#7-open-questions-decide-these-this-week).

### 4. POST `/auth/login`  · Public

Request:
```json
{ "email": "alex.morgan@northbridge.edu", "password": "secret123" }
```
Success `200`:
```json
{ "token": "eyJ...", "user": { "...the user object..." } }
```
Errors: `400` missing field · `401` `"Wrong email or password"` (use the same message for both cases so nobody can guess which emails exist).

### 5. POST `/auth/forgot-password`  · Public

Request:
```json
{ "email": "alex.morgan@northbridge.edu" }
```
Success `200`, **always**, even if the email does not exist:
```json
{ "message": "If this email exists, a reset link has been sent" }
```
The backend saves a token in `password_reset_tokens` (expires in 30 minutes). While developing, **print the link in the Flask console** instead of sending a real email.

### 6. POST `/auth/reset-password`  · Public

There is no Figma screen for this yet. Build it last.

Request:
```json
{ "token": "the-token-from-the-link", "new_password": "newsecret123" }
```
Success `200`: `{ "message": "Password updated" }`
Errors: `400` `"This link is invalid or has expired"`

---

## 4. Profile and settings (Member 1)

Figma pages: 18 My profile, 19 Settings.
The user always comes from the token, so there is **no id in these URLs**.

### 7. GET `/profile`

Success `200`:
```json
{
  "user_id": 7,
  "full_name": "Alex Morgan",
  "email": "alex.morgan@northbridge.edu",
  "role": "student",
  "student_id": "202601248",
  "university_name": "Northbridge University",
  "attended_count": 8,
  "upcoming_count": 3,
  "following_count": 4,
  "saved_count": 6
}
```
`attended_count` = events I was checked in to · `upcoming_count` = my confirmed future registrations · `following_count` = clubs I follow.

### 8. PUT `/profile`

Send only the fields you want to change.
```json
{ "full_name": "Alex M. Morgan", "student_id": "202601249" }
```
Success `200`: the same object as `GET /profile`.
Errors: `409` `"This student ID is already registered"`

### 9. PUT `/profile/password`

```json
{ "current_password": "secret123", "new_password": "newsecret123" }
```
Success `200`: `{ "message": "Password updated" }`
Errors: `400` new password too weak · `400` `"Current password is wrong"` (not `401`, which would log the user out)

### 10. GET `/profile/preferences`

Success `200`:
```json
{ "event_reminders": true, "event_updates": true, "club_updates": true }
```

### 11. PUT `/profile/preferences`

Send any of the three keys. Success `200`: the full object, as in endpoint 10.

---

## 5. Clubs (Member 2)

Figma pages: 16 Clubs list, 17 Club details, 21 Club profile edit.

### The `club` object

Used by endpoints 12, 13 and 14.

```json
{
  "club_id": 1,
  "name": "Innovation Society",
  "category_id": 1,
  "category": "Technology",
  "description": "We bring together thinkers, makers, and future founders.",
  "contact_email": "innovation@northbridge.edu",
  "social_link": "@northbridge.innovation",
  "member_count": 642,
  "event_count": 12,
  "founded_year": 2021,
  "is_following": false
}
```

- `member_count` = number of **followers** of the club (rows in `club_followers`). Figma calls them "members" on the club page and "followers" on the dashboard, but it is the same number.
- `event_count` = published events of this club.
- `is_following` = whether **I** follow it.
- Only clubs with `approval_status = approved` appear in the list.

### 12. GET `/clubs`

Query parameters, all optional:

| Parameter | Example | Meaning |
|---|---|---|
| `search` | `?search=music` | Name contains this text |
| `category` | `?category=Technology` | Category name from `GET /categories` |
| `following` | `?following=true` | Only clubs I follow (for the "Following clubs" row on the profile) |

Success `200`: a list of `club` objects, ordered by name.
```json
[ { "club_id": 1, "name": "Innovation Society", "...": "..." } ]
```

### 13. GET `/clubs/<club_id>`

Success `200`: one `club` object.
Errors: `404` `"Club not found"`

### 14. PUT `/clubs/<club_id>`  · Rep of this club

Send only the fields you want to change:
```json
{
  "name": "Innovation Society",
  "category": "Technology",
  "description": "We bring together thinkers, makers, and future founders.",
  "contact_email": "innovation@northbridge.edu",
  "social_link": "@northbridge.innovation"
}
```
Success `200`: the updated `club` object.
Errors: `400` `"Unknown category"` or empty name · `403` not your club

### 15. POST `/clubs/<club_id>/follow`

No body. Following twice is fine and does nothing extra.
Success `200`:
```json
{ "is_following": true, "member_count": 643 }
```

### 16. DELETE `/clubs/<club_id>/follow`

Success `200`:
```json
{ "is_following": false, "member_count": 642 }
```

---

## 6. Events (Members 2 and 3)

### The `event` object

Used by every events endpoint, and inside tickets and the dashboard.

```json
{
  "event_id": 5,
  "club_id": 1,
  "club_name": "Innovation Society",
  "category_id": 1,
  "category": "Technology",
  "title": "Campus Innovation Summit",
  "description": "Meet student founders, explore bold ideas...",
  "event_date": "2026-12-17T10:00:00",
  "end_date": "2026-12-17T16:00:00",
  "location": "Main Auditorium",
  "capacity": 300,
  "registered_count": 248,
  "spots_left": 52,
  "price": 0,
  "is_free": true,
  "status": "published",
  "is_saved": false,
  "is_registered": false,
  "registration_id": null
}
```

- `registered_count` = confirmed registrations. `spots_left` = `capacity - registered_count`, or `null` if there is no capacity.
- `is_saved`, `is_registered` and `registration_id` are about **me** (the logged-in user). `registration_id` is set only when I am registered.
- `status` is one of `draft`, `published`, `cancelled`, `completed`.

### Managing events (Member 2)

Figma pages: 22 Create, 23 Edit, 24 Manage events, 25 Delete.

#### 17. GET `/clubs/<club_id>/events`  · Rep of this club

| Parameter | Values | Meaning |
|---|---|---|
| `status` | `published` (default), `draft`, `past` | The three tabs on the Manage events screen |

Success `200`: a list of `event` objects, newest date first.
Errors: `403` not your club

#### 18. POST `/events`  · Rep

The club is taken from the logged-in representative.

Request:
```json
{
  "title": "Campus Innovation Summit",
  "description": "Talks, demos, and conversations with student founders.",
  "category": "Technology",
  "event_date": "2026-12-17T10:00:00",
  "end_date": "2026-12-17T16:00:00",
  "location": "Main Auditorium",
  "capacity": 300,
  "price": 0,
  "status": "draft"
}
```
- `title` and `event_date` are required. The rest are optional.
- `status` is `"draft"` ("Save draft" button) or `"published"` ("Publish event" button). Default is `"draft"`.

Success `201`: the new `event` object.
Errors: `400` missing title or date, `"End time must be after start time"`, `"Unknown category"` · `403` `"Your club has not been approved yet"`

#### 19. PUT `/events/<event_id>`  · Rep of this club

Same fields as endpoint 18, all optional. To publish a draft, send `{ "status": "published" }`.

If the date, time or location changed, the backend:
1. writes a row in `event_change_logs`, and
2. adds a row in `notifications` for every student with a confirmed registration.

Success `200`: the updated `event` object.
Errors: `400` invalid value · `403` not your event · `404` not found

#### 20. DELETE `/events/<event_id>`  · Rep of this club

**This does not remove the row.** Registrations point at events, so the backend sets `events.status = 'cancelled'`, sets every registration of the event to `cancelled` (their tickets stop working), and notifies those students.

Success `200`:
```json
{ "message": "Event deleted", "students_notified": 248 }
```
Errors: `403` · `404`

### Discovery (Member 3)

Figma pages: 8 Discover, 9 Search results, 10 Filter events, 11 Event details.

#### 21. GET `/categories`

Success `200`:
```json
[
  { "category_id": 1, "name": "Technology" },
  { "category_id": 2, "name": "Arts" },
  { "category_id": 3, "name": "Social" },
  { "category_id": 4, "name": "Sports" },
  { "category_id": 5, "name": "Career" }
]
```
Build every category chip and dropdown from this list. Never type the names into Flutter by hand.

#### 22. GET `/events`

Only `published` events. By default only upcoming ones (not yet started).

| Parameter | Example | Meaning |
|---|---|---|
| `search` | `?search=innovation` | Title, description or club name contains this |
| `category` | `?category=Arts` | Category name |
| `club_id` | `?club_id=1` | Only this club's events |
| `free` | `?free=true` | Only free events |
| `date_from` | `?date_from=2026-12-14` | From this day (inclusive). Using it also allows past dates |
| `date_to` | `?date_to=2026-12-20` | Until this day (inclusive) |
| `limit` | `?limit=10` | Maximum number of results (default 50) |

Success `200`: a list of `event` objects, earliest first.
The Flutter app turns "Today", "This week" and "This month" into `date_from` and `date_to` itself.

#### 23. GET `/events/<event_id>`

Success `200`: one `event` object.
Errors: `404` `"Event not found"`. Drafts also return `404`, except to a representative of that club.

#### 24. GET `/events/saved`

Success `200`: a list of `event` objects I saved.

#### 25. POST `/events/<event_id>/save`

No body. Saving twice is fine.
Success `200`: `{ "is_saved": true }`

#### 26. DELETE `/events/<event_id>/save`

Success `200`: `{ "is_saved": false }`

---

## 7. Registration and tickets (Member 4)

Figma pages: 11 Register button, 12 and 13 My events, 14 Ticket, 15 Cancel.

### 27. POST `/events/<event_id>/register`

No body. One ticket per student per event.

Success `201`:
```json
{
  "registration_id": 42,
  "ticket_code": "TKT-2026-A8F3K2",
  "status": "confirmed",
  "event_id": 5,
  "registered_count": 249,
  "spots_left": 51
}
```
Errors:
- `404` event not found
- `400` `"Registration is closed for this event"` (not published, or already started)
- `409` `"You are already registered"`
- `409` `"This event is full"`

If I cancelled earlier, registering again reuses my old registration row (the table allows only one row per student and event): set it back to `confirmed` with a new `ticket_code`.

`ticket_code` format: `TKT-<year>-<6 random capital letters or digits>`. It must be unique. The scanner never checks the format, it only looks the code up.

### 28. GET `/registrations/mine`

| Parameter | Values | Meaning |
|---|---|---|
| `when` | `upcoming` (default), `past` | The two tabs on My events |

Cancelled registrations are not shown.

Success `200`:
```json
{
  "stats": { "events_attended": 8, "clubs_explored": 4 },
  "items": [
    {
      "registration_id": 42,
      "ticket_code": "TKT-2026-A8F3K2",
      "status": "confirmed",
      "attended": false,
      "event": { "...the event object..." }
    }
  ]
}
```
- `attended` is `true` if I was checked in. In the **Past** tab, `attended: false` is shown as "Missed".
- `events_attended` = events I was checked in to. `clubs_explored` = number of different clubs among the events I registered for.

### 29. GET `/registrations/<registration_id>`

This feeds the QR ticket screen. It must be **my** registration, otherwise `403`.

Success `200`:
```json
{
  "registration_id": 42,
  "ticket_code": "TKT-2026-A8F3K2",
  "qr_data": "TKT-2026-A8F3K2",
  "status": "confirmed",
  "checked_in": false,
  "student": { "full_name": "Alex Morgan", "student_id": "202601248" },
  "event": { "...the event object..." }
}
```
Flutter draws the QR code from `qr_data`. The scanner sends this exact text to `POST /check-in`.

### 30. DELETE `/registrations/<registration_id>`

Frees the spot and makes the ticket invalid. Success `200`:
```json
{ "registration_id": 42, "status": "cancelled", "message": "Registration cancelled" }
```
Errors: `400` `"This event has already started"` · `403` not yours · `404`

---

## 8. Check-in and attendance (Member 5)

Figma pages: 26 Scanner, 27 Checked in, 28 Invalid, 29 Already checked in, 30 Attendance report, 31 Registered students.

### 31. POST `/check-in`  · Rep of the event's club

Used for scanning **and** for typing a ticket ID by hand.

Request:
```json
{ "ticket_code": "TKT-2026-A8F3K2", "event_id": 5 }
```

**All three outcomes return `200`**, with a `result` field. Flutter picks the screen from `result`. (Non-200 answers are treated as errors by `ApiClient`, which would throw away the details we need for these screens.)

**`"result": "checked_in"`**, the green "You're checked in!" screen:
```json
{
  "result": "checked_in",
  "message": "You're checked in!",
  "student": { "full_name": "Alex Morgan", "student_id": "202601248" },
  "ticket_code": "TKT-2026-A8F3K2",
  "event_title": "Campus Innovation Summit",
  "check_in_time": "2026-12-17T09:41:00",
  "checked_in_count": 199,
  "registered_count": 248
}
```

**`"result": "already_checked_in"`**, the "Already checked in" screen. Nothing new is saved:
```json
{
  "result": "already_checked_in",
  "message": "This ticket has already been used.",
  "student": { "full_name": "Alex Morgan", "student_id": "202601248" },
  "ticket_code": "TKT-2026-A8F3K2",
  "event_title": "Campus Innovation Summit",
  "first_check_in_time": "2026-12-17T09:38:00"
}
```

**`"result": "invalid"`**, the red "Invalid ticket" screen. It is used when the code does not exist, belongs to a different event, or the registration was cancelled:
```json
{ "result": "invalid", "message": "This QR code isn't valid for this event." }
```

Real errors still use the normal codes: `401` not logged in, `403` not your event, `400` missing field.

### 32. GET `/events/<event_id>/attendance`  · Rep

Feeds the Attendance report and the "198 checked in / 248 registered" bar on the scanner.

Success `200`:
```json
{
  "event_id": 5,
  "title": "Campus Innovation Summit",
  "registered": 248,
  "attended": 198,
  "absent": 50,
  "attendance_rate": 79.8
}
```
`absent = registered - attended`. `attendance_rate` is a percentage with 1 decimal (`0` if nobody registered).

### 33. GET `/events/<event_id>/students`  · Rep

Feeds the Registered students screen.

| Parameter | Values | Meaning |
|---|---|---|
| `status` | `all` (default), `checked_in`, `absent` | The three filter chips |
| `search` | `?search=alex` | Name or student ID contains this text |
| `page` | `1` (default) | Page number |
| `limit` | `20` (default) | Rows per page |

Success `200`:
```json
{
  "registered": 248,
  "checked_in": 198,
  "absent": 50,
  "page": 1,
  "has_more": true,
  "items": [
    {
      "user_id": 7,
      "full_name": "Alex Morgan",
      "student_id": "202601248",
      "ticket_code": "TKT-2026-A8F3K2",
      "status": "checked_in"
    }
  ]
}
```
Only confirmed registrations are listed. The `ticket_code` is included so "Find student manually" can call `POST /check-in` with it. "Load more students" asks for `page + 1` while `has_more` is `true`.

---

## 9. Club dashboard (Member 5)

Figma page: 20 Club dashboard.

### 34. GET `/clubs/<club_id>/dashboard`  · Rep of this club

| Parameter | Values | Meaning |
|---|---|---|
| `period` | `semester` (default), `month` | The "This semester" dropdown |

Success `200`:
```json
{
  "registrations": 1248,
  "registrations_change_percent": 18,
  "attendance_rate": 84.0,
  "attendance_change_points": 6,
  "events_hosted": 12,
  "followers": 642,
  "week_registrations": [12, 20, 15, 34, 28, 41, 25],
  "next_event": { "...the event object..." }
}
```
- `week_registrations` is exactly 7 numbers, Monday to Sunday, for the current week. Flutter draws the bar chart from it.
- `registrations_change_percent` and `attendance_change_points` compare with the previous period. Send `null` if you have not built the comparison yet. Flutter then hides the arrow.
- `next_event` is the club's next published event, or `null`.

---

## 10. Database changes needed

**Done:** these columns are now in `database/schema.sql` (in the `CREATE TABLE` statements). Re-create your local database from it, or run the `ALTER` lines below on your existing one. They were missing columns that the screens need:

```sql
-- Student ID is on the sign-up form, the ticket and the check-in screens
ALTER TABLE users ADD COLUMN student_id VARCHAR(20) UNIQUE NULL;

-- The club screens need these
ALTER TABLE clubs
  ADD COLUMN category_id INT NULL,
  ADD COLUMN contact_email VARCHAR(100) NULL,
  ADD COLUMN social_link VARCHAR(150) NULL,
  ADD COLUMN founded_year INT NULL,
  ADD CONSTRAINT fk_clubs_category
    FOREIGN KEY (category_id) REFERENCES categories(category_id);
```

When you put these into `CREATE TABLE` statements in `schema.sql`, remove the `ALTER` lines. Everyone then re-creates their local database. Cover photos are not in this contract yet.

Computed on the fly, **not** stored: `member_count`, `event_count`, `registered_count`, `spots_left`, `attendance_rate`, `is_following`, `is_saved`, `is_registered`.

---

## 11. Tips for writing the Flask side

These are the mistakes beginners make most often. Each one produces a bug in the Flutter app that is hard to trace.

1. **Dates:** Flask's default JSON turns a `datetime` into text like `Thu, 17 Dec 2026 10:00:00 GMT`, and Dart cannot read it. Always return `value.isoformat()`.
2. **Money:** MySQL `DECIMAL` becomes a string (`"0.00"`). Return `float(price)`.
3. **Booleans:** MySQL gives `1` and `0`. Return `bool(value)` so the JSON has `true` and `false`.
4. **SQL:** always use `%s` placeholders: `query("SELECT * FROM users WHERE email = %s", (email,))`. Never put values into the SQL text with an f-string.
5. **Passwords:** store `generate_password_hash(password)`, check with `check_password_hash`. Never return `password_hash`.
6. **Route ids:** write `<int:event_id>`, not `<event_id>`. It also stops `/events/saved` clashing with `/events/<id>`.
7. **Errors:** `return jsonify({"error": "message"}), 400` (always with a status code).
8. **One blueprint file per feature** in `app/routes/`, registered with one line in `app/__init__.py`.

A complete small endpoint to copy from (`GET /categories`):

```python
from flask import Blueprint, jsonify
from app.database import query

categories_bp = Blueprint("categories", __name__)

@categories_bp.get("/categories")
def list_categories():
    rows = query("SELECT category_id, name FROM categories ORDER BY category_id")
    return jsonify(rows)
```

---

## 12. Tips for writing the Flutter side

- Model keys must match this file exactly. `json['club_id']`, not `json['clubId']`.
- Parse dates with `DateTime.parse(json['event_date'])`.
- Build category chips from `GET /categories`. Do not hardcode the names. (The club screen's chips in the first version, "Tech / Creative / Social", must change to match the real category names, or the filter shows nothing.)
- After login, `ApiClient` must add `Authorization: Bearer <token>` to every request. Member 1 updates `ApiClient` once, and nobody else touches it.
- On a `401`, send the user to the login screen.
- Drawing the QR code needs the `qr_flutter` package, and the scanner needs `mobile_scanner`. Member 4 and Member 5 tell the team before adding them.

---

## 13. Open questions (decide these this week)

| # | Question | Suggested answer |
|---|---|---|
| 1 | The club sign-up form has no university field, but `users.university_id` is required | Add a university dropdown to the club form (the simplest) |
| 2 | **Event approval:** the issue exists but no screens do. Does an admin approve events, or only club accounts? | Only club accounts for now (`clubs.approval_status`). If events need approval too, add `pending_approval` and `rejected` to `events.status`, an `admin` role, and approve/reject endpoints |
| 3 | Who approves a club account in the demo? | Change `approval_status` by hand in MySQL Workbench, or seed an approved club |
| 4 | The bell icon on Discover has no screen, but the `notifications` table exists | Leave notifications out of v1, the backend still writes rows |
| 5 | Profile shows "Class of 2028" but there is no column | Skip it in v1 |
| 6 | Cover photos for clubs and events | Skip in v1, show a plain colour or placeholder |

---

## 14. Closing issue #22

Tick the boxes in the issue once these are true:

- [ ] This file is in the repo as `docs/API.md` and merged into `dev`
- [ ] Every member has read their sections and said "ok" (or asked for changes)
- [ ] The open questions in section 13 have an answer
- [ ] The database changes in section 10 are in `schema.sql`
- [ ] Member 1 has pushed the token helper (`login_required`) so others can use it
