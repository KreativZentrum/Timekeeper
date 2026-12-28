# Timekeeper

**User guide · Version 0.2 · Mac and iPhone**

Track your time, see this month’s billable value and decide where your records live.

> **Upgrading from 0.1?** Open your original copy first. Choose **Data → Back up JSON**. Keep that file somewhere safe. If the new version opens empty, restore the backup using the steps in section 5. Never overwrite the only copy of your records.

## 1. Start your first timer

On your Mac, save the HTML app in a permanent folder and open it in Chrome. Use a normal window and the same browser profile each time. The app starts empty. You can track time without signing in.

1. Select **Clients → New client**. Enter a name and hourly rate in NZ dollars. Choose a colour and an optional monthly hours goal. Select **Save**.
2. Open **Timer**. Type a short description, then select **Choose work & billing**. You can select an existing client or type a new one. Add the levels you need in order. For example, Harbour Studio → Exhibition → Layout → Design review.
3. Tick **Billable** for paid work. Leave it clear for study or personal time. Select **Use details**, then **Start**.
4. Select **Stop** when finished. Closing the window leaves the timer running. When you reopen it, elapsed time is calculated from the saved start time.

![Timer overview with a sample eight-hour design review and one hour of study](Guide/overview.png)

In this example, nine hours were tracked. Eight are billable at NZ$125, so the value is NZ$1,000. The study hour adds no charge.

## 2. Correct a timesheet

- **Change an entry.** Click its bold description or **Untitled** in Timer or Timesheet. Change the times, work, tags or billing flag and select **Save**. To edit a running timer, click its work label.
- **Delete a test entry.** Click the description, then **Delete** at the bottom left. **Undo** appears for eight seconds. It restores the most recently deleted entry. Delete entries one at a time.
- **Add missed time.** Choose **Add time**. Set the start and end dates and times, or enter a duration in minutes to override the end. For overnight work set the end date to the following day.
- **Round an entry.** Choose Exact or the nearest 5, 10 or 15 minutes. A 53-minute entry becomes 55, 50 or 60 minutes respectively. The original timestamps remain visible. The rounded duration affects reports and billable value.
- **Repeat work.** Select the triangle beside a stopped entry to start another interval. The star adds a favourite for quick starts. Select the star again to remove it.
- **Review the month.** Timesheet starts with This month on a fresh launch. Use the date selector, search, sort and Group by controls. Filters affect the totals. Clear the search before checking a whole month. An active timer contributes to totals. Check for overlapping manual entries.

**Missing a dollar amount?** Check the Billable box and the client rate. Unrated billable time counts towards hours but is excluded from the dollar total. A rate change recalculates earlier entries too. Export a CSV before changing a rate. The monthly goal uses raw hours, including non-billable work.

## 3. Know where your data lives

| Choice | Where the records go |
| --- | --- |
| Local only in Chrome | The browser keeps a working copy in your profile on this computer. The HTML file contains the app. Copying it to another computer does not carry your entries with it. |
| Local only in the Apple apps | The Mac app uses a local file in Application Support. The iPhone app and widget use a private app group on that phone. They have separate stores from Chrome. |
| Shared file | Each device retains a working copy and the last comparison copy. Timekeeper reads and writes a JSON file you choose. Your cloud provider can copy it to its servers and other connected devices. |
| Backup or export | A separate file is saved to the destination you choose. A folder already synced by your operating system may upload it automatically. |

The app has no analytics or Timekeeper account. It does not send your timesheets to GitHub. Local records can still be included in computer or phone backups. Clearing browser data, changing profiles, moving or renaming the HTML file, or uninstalling an app can make local records unavailable.

**Treat the files like invoices.** JSON and CSV are readable text. Timekeeper does not add encryption. Anyone with access to the file may read client names, work descriptions and financial information. Use a private folder outside the source repository. Keep a separate dated backup.

## 4. Work between two devices

> **Release status.** The Mac browser build is available now. The iPhone controls below require a compiled and signed iPhone app. The Apple source is included for testing. Opening the HTML in iPhone Files will not install it. Live provider transfers and Apple device operation still need testing.

![Shared file settings under Data](Guide/shared.png)

### Set up one shared file

1. Start on the device with the most complete records. Back up both devices before combining data. Make a private Timekeeper folder inside OneDrive or Google Drive, visible in Finder.
2. Select **Data → Create shared file** once. Save the file beginning with **Timekeeper-shared-** in that folder. If Chrome puts it in Downloads, move it into the folder using Finder.
3. On that same device select **Choose shared file**, open that file and allow read and write access. Review the record counts, then **Connect**. Check for duplicates and select **Sync now**. Wait until your provider finishes uploading.
4. In the iPhone app, make sure the same cloud account is available in **Files → Browse**. If needed, enable the provider under **More → Edit**. Choose **Data → Choose shared file**, select the existing file and **Connect**. Check the entries before syncing. Avoid creating a second file.
5. After restarting the app, choose **Reopen shared file** and select the same file again. Reopening performs a sync. If your browser lacks file selection, use desktop Chrome. A provider that only offers a downloaded copy cannot support this workflow.

### Hand off a running timer

Start on the phone. Open the full app and select **Data → Sync now**, even if you started from the widget. Wait for upload. On the Mac wait for the updated file to arrive, then select **Sync now** or **Reopen shared file**. Check that the description and original start time match before pressing **Stop**. Sync again. Verify the stopped entry on the phone.

**Use one device at a time.** Sync before and after work. A file check confirms the copy available to that device. It cannot confirm a remote upload. Two offline edits can produce competing cloud copies. Try the handoff with a test entry before relying on it for billing.

### Understand a warning

- **Sync pending** means local changes are waiting. Reopen the shared file if necessary, then sync.
- **File checked** means your last check succeeded. It does not monitor changes in the background.
- **Check sync** means you should read the message under Data. If offline, keep working on that device only. Wait for the provider to reconnect.
- **Two timers** means each device started a timer. Stop the unwanted one on its original device, sync that device, then check the other. Review any overlapping time.
- **Conflict or older copy** means you should pause. Back up each device separately and copy the cloud file before resolving anything. Let the provider finish, check its version history and retry. Independent edits can merge. If the same entry was edited twice, compare both versions and make them agree before retrying. If uncertain, keep every copy.
- **Disconnect** stops using the file. Both the cloud file and your local records remain. Disconnecting cannot remove a file already uploaded to your provider.

## 5. Protect and recover your records

**Full backup.** Choose **Data → Back up JSON** and keep a dated copy. It includes entries, rates, goals and favourites. A shared file can propagate a deletion, so keep backups separately.

**Restore.** Save a backup of the current device first. Under **Data → Import or restore**, choose a backup and check the counts. **Replace** replaces all local records and disconnects the shared file. Check the restored month before reconnecting. Connecting combines records and may bring back entries that exist only in the shared file.

**CSV.** Choose **Export CSV** for a spreadsheet containing all entries. To import Timekeeper or Toggl Detailed CSV, select it under Import or restore. Use YYYY-MM-DD dates and 24-hour times for Toggl. Projects become Epics. Review the preview and skipped duplicates before selecting Import. Keep the original CSV. Set rates separately.

**Before relying on a month-end total**, check the date range, stop outstanding timers, clear filters, review missing rates and save both a JSON backup and CSV export.
