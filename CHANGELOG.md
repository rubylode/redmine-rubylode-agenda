# Changelog

## [1.1.3] - 2026-12-15

### Changed

- The stage list in "Since the last meeting" shows only the stages that moved since the previous meeting, last stage first, and says how many are unchanged. Before the first meeting is closed there is nothing to compare with, so it lists the stages that are still open. A project with years of finished stages no longer fills the side panel.
- No migration.

## [1.1.2] - 2026-11-22

### Fixed

- The Agenda tab opened a 404 from pages that carry an id of their own, such as the project overview: it linked to `/projects/x/agendas/x`, taking the project's id for an agenda's. It now always links to `/projects/x/agenda`.
- No migration.

## [1.1.1] - 2026-11-22

### Changed

- The tooltips are short facts: each states the one thing its label does not say. Close meeting reads "Locks the numbers at today's values."
- No migration since 1.1.0. Version 1.1.0 was tagged but never published, so upgrading from 1.0.0 needs `bundle exec rake redmine:plugins:migrate RAILS_ENV=production` for the links of 1.1.0.

## [1.1.0] - 2026-11-22

### Added

- Standing links for each project: a list of up to 12 links with a label and a web address, listed in the rail of every meeting, up to two of them also as buttons at the top (for the call). The two former link fields, KPI sheet and Progress page, become entries of the list. Upgrading from 1.0.0 needs `bundle exec rake redmine:plugins:migrate RAILS_ENV=production`.
- Colour that means something: status pills by kind, carried chips that warm with age, a dot for lines new this period, number tiles in their own colours with Overdue marked only above zero, owner initials, amber for carried things, green bars in the closed breakdown and green buttons for links at the top. Every colour is a property a theme can change.
- Buttons whose effect is not obvious, the number tiles and a few row controls explain themselves in a tooltip on hover and keyboard focus, read out by screen readers too.

## [1.0.0] - 2026-11-21

### Changed

- The sidebar shows closed per project (with a subproject) or per category in place of closed per person, each row linked to Redmine's issue list. Closed per person is now an option of the agenda settings, off by default, listed by name.
- Upgrading from 0.1.0 needs `bundle exec rake redmine:plugins:migrate RAILS_ENV=production`: it adds one column for that option.

## [0.1.0] - 2026-11-21

### Added

- A project module "Rubylode Agenda" with two permissions, View the agenda and Edit the agenda, and an Agenda tab after the roadmap.
- Meetings: start the first or the next one, change its date and period, close it. Starting the next meeting closes the open one and carries over the notes that are not done.
- Numbered topics with an owner and lettered lines under them: add a line by typing and pressing Enter, edit in place, tick done, delete, drag to reorder, and drag a line into another topic.
- Every change of a topic or line raises the meeting's revision, and a save made from an out-of-date copy is refused with the current version.
- Two people can edit one meeting at once: the page fetches others' changes every few seconds, never replaces a field being typed in, and offers "Keep mine" or "Take theirs" when a save meets a newer text.
- Two links per project, to a KPI sheet and a progress page, set on the agenda settings page and shown under the agenda.
- A "Since the last meeting" sidebar: progress before and after (with Progress installed), tickets closed, opened and still open, and the closed tickets grouped by version. Closing a meeting stores a snapshot that the sidebar shows as "as of" that date and the next meeting uses as its "before". A saved issue query can be chosen in the agenda settings to narrow what is counted.
- The KPI rows in the sidebar: average days from creation to close, overdue tickets, and tickets closed per person, with the previous meeting's average and overdue count beside the current ones. A closed meeting counts overdue as of its own date.

- Ticket links: link a line or a topic to a ticket by number, or type `#123` alone as a line's text. A linked line shows the ticket number, its status and, when the ticket is closed, strikes through. A ticket the viewer may not see shows as plain text. Clicking the arrow beside the number opens the latest note, the subtasks, the time logged and a form to add a note.
- Quick-create: Ctrl+Enter in a line opens a small form that makes a ticket from the line, with the parent and version from the topic's ticket and the assignee from the topic's owner, and links it. It follows the viewer's own permissions, trackers and workflow, and remembers the last tracker chosen.
- Starting the next meeting also carries lines whose ticket is still open, and leaves behind lines whose ticket is closed.

- Quiet lines fold: under each topic, carried lines that were not edited and whose ticket (if any) has not changed since the period began collapse into one row "N carried, no change". Every carried line shows how many meetings it has been carried.
- Parked lines: park a line to take it off the agenda and out of carry-over. A collapsed "Parked" list under the agenda shows each with the topic it left and the date, and Bring back puts it under the topic of the same title in the open meeting, made again if missing.
- A topic's owner can only be a member of the project.
- Alt+P in a line's text parks the line. When another person parks or brings back a line, the Parked heading says "reload to refresh".

- Items of several lines: Enter breaks a line inside an item and the field grows with the text. Shift+Enter saves the item and opens a new one right below it at the same depth; Backspace removes a new item while it is empty, and ArrowUp and ArrowDown at the start or end of a field move to the item above or below. A ticket made from such an item takes the first line as subject and the rest as description.
- Sub-points: Tab indents a line under the line above it and Shift+Tab moves it back, up to two levels (lettered, numbered, bulleted). The depth is saved like any other field, carried over, and a ticket made from a sub-point is offered its parent line's ticket as parent.
- A menu on each line, from a small button or a right click: make or open a ticket, show its details, indent, outdent, move up, move down, park and delete, each with its shortcut. Topics have move up, move down and delete.

- A topic rail beside the agenda: each topic with its active and quiet line counts, the topic in view marked, and the parked list and project links under it. The page has three columns on a wide screen, a row of topic links above the agenda on a middle one, and one column on a narrow one.
- Several tickets at once: "Make tickets" selects lines without a ticket (by line, by topic, or a Shift+click range), and a review table sets each ticket's subject, project, tracker, assignee, version and parent before one request makes them all, parents first, or none. At most 50 at a time.
- Ticket actions in the line menu: make a child ticket, link a ticket from a picker, change a ticket's status, assignee, priority, version, due date and percent done with a note, make it a child or the parent of another ticket, remove its parent, and unlink it. Redmine's permissions, workflow and journals apply.

### Changed

- Inside the plugin the record of a meeting is an agenda: the table is `rubylode_agenda_agendas`, the model `RubylodeAgenda::Agenda`, and one agenda lives at `/projects/:id/agendas/:id`. Every table and index name starts with `rubylode_agenda_`.
- The sidebar's numbers link to Redmine's issue list of exactly their tickets: every tile, every person under closed per person, and "See all N in the issue list" under the closed tickets.
- The rail's counts are two badges, active and carried with no change, explained by a tooltip of the plugin's own. The menus are grouped with rules and Delete stands last in red. The fifth number tile spans the sidebar's width.
- Sparklines in the sidebar's number tiles: each number over the last meetings, from the stored snapshots.
- The rail says "4 +3 carried" instead of "4 + 3", and its links name the counts in words.
- The drag handles, menu buttons and ticket arrows no longer carry a title, so Redmine's tooltip cannot stay stuck on the page after a drag or a refresh of the row.
- Buttons follow one order: one filled primary button per place, bordered secondary ones beside it, and row controls that are always visible with a clear hover and focus ring. The sidebar card has a heading with the period, sections divided by rules, number tiles that say "up from" or "down from" the previous value, closed per person with proportional bars, closed tickets one per line, and it stays in view when it fits the window.
- The page header names the meeting, the sidebar is a card with a two-part progress bar and number tiles, and the KPI sheet, Progress page and settings links moved into the rail.
- A menu action on a line waits for the line's text save, and the menu prints Cmd instead of Ctrl on Apple keyboards.
- In a line, Enter is now a line break inside the item; Shift+Enter saves it and opens the next one. The separate Park and Delete buttons on a line and the delete cross on a topic are replaced by the row menu.
- Redmine 7.0 or newer is required.
- The global Agenda page and the plugin setting are gone; the agenda lives in each project.
