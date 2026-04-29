# Firestore Sync Plan

## Current baseline

- Local user isolation now has two layers:
  - SQLite is scoped per storage user under `user_data/<storageUserId>/feynman_ai.sqlite`.
  - `SharedPreferences` values that belong to user content are namespaced with `user.<storageUserId>.`.
- Runtime user switching now resets scoped in-memory caches without deleting the previous user's local data.
- The app does **not** currently depend on `cloud_firestore`, and there is no remote sync pipeline yet.

## Recommended scope

### Phase 1: Sync these first

- Library notes from `library_notes`
- Custom folders from `LibraryFolderService`
- Selected folder id

### Phase 2: Sync after Phase 1 is stable

- Flashcards
- Quiz questions
- Flashcard review state

### Phase 3: Sync later if still needed

- Progress daily study log
- Study room action log

### Do not sync from client in Firestore

- Subscription state
- AI quota / billing counters
- Temporary focus timer state
- In-memory AI cache
- Analytics rollups that can be recomputed

## Why Phase 1 should start with library data

- `library_notes` already has `created_at` and `updated_at`, so it can support dirty tracking with minimal schema work.
- Notes are the highest-value user data and the most visible loss risk.
- Progress and study-room data are still prefs-backed, so they need extra local storage refactors before reliable sync.
- Folder data is currently in prefs, which is manageable, but it should be normalized before building a general sync engine.

## Required local refactors before Firestore writes

### 1. Move folders out of prefs

- Add a local `folders` table in SQLite.
- Migrate `library_custom_folders_v2` and `library_selected_folder_v1` into SQLite once.
- Keep folder CRUD behind a repository instead of direct `SharedPreferences`.

### 2. Add sync metadata

For syncable entities, add fields or a companion sync table with:

- `updated_at`
- `deleted_at` or tombstone flag
- `last_synced_at`
- `sync_status` such as `clean`, `dirty`, `deleted`

### 3. Add a signed-in-only sync gate

- Only signed-in, non-anonymous Firebase users should sync with Firestore.
- Guest and anonymous sessions stay local-only.
- On sign-out, stop sync workers immediately and keep local scoped data untouched.

## Suggested Firestore shape

```text
users/{uid}/meta/app
users/{uid}/folders/{folderId}
users/{uid}/notes/{noteId}
users/{uid}/note_reviews/{flashcardId}
users/{uid}/progress_daily/{yyyy-mm-dd}
users/{uid}/study_room_days/{yyyy-mm-dd}
```

### Notes document

Store only user-owned note data and sync metadata:

- `id`
- `title`
- `folderId`
- `source`
- `transcript`
- `editableBody`
- `summary`
- `keyPoints`
- `sourceMetadata`
- `citations`
- `sourceArtifactId`
- `generationRecordId`
- `createdAt`
- `updatedAt`
- `deletedAt`

### Folder document

- `id`
- `name`
- `createdAt`
- `updatedAt`
- `deletedAt`

## Conflict strategy

For MVP, use:

- local-first writes
- background push / pull
- per-document last-write-wins using server timestamps
- tombstones for deletes

Avoid trying to merge rich text bodies line-by-line in Phase 1.

## Bootstrap and migration flow

### First signed-in sync

Recommended behavior:

1. Load the signed-in local scope.
2. Pull Firestore snapshot for that `uid`.
3. If Firestore is empty, upload the signed-in local scope.
4. If both sides contain data, merge by `updatedAt` and tombstones.

### Guest-to-account import

Do **not** silently upload guest data into a signed-in account on auth change.

Instead:

- keep guest data isolated locally
- offer an explicit "Import local guest notes into this account" action later

This avoids cross-user mixing and matches the storage isolation work completed now.

## First implementation slice

The safest next coding slice is:

1. Add `cloud_firestore`.
2. Add a SQLite-backed folder repository and migrate folder prefs into it.
3. Add sync metadata for notes and folders.
4. Add a `LibrarySyncRemoteDatasource` for Firestore read/write.
5. Add a `LibrarySyncService` that syncs notes + folders for signed-in users only.
6. Trigger sync from auth-ready signed-in sessions after local scope resolution.

## Files most likely to change next

- `pubspec.yaml`
- `lib/storage/study_database.dart`
- `lib/storage/study_repository.dart`
- `lib/features/library/application/library_folder_service.dart`
- `lib/features/library/data/library_store.dart`
- `lib/features/auth/application/storage_user_scope_coordinator.dart`
- new Firestore sync files under `lib/features/library/data/` or `lib/storage/`

## Success criteria for Phase 1

- Signed-in user sees the same notes and folders across installs/devices.
- Sign-out does not delete or leak another user's local data.
- Guest data remains local unless explicitly imported.
- Sync retries are idempotent and safe after app restart.
