import Cocoa
import os.log

let musicID = "com.apple.Music"
let spotifyID = "com.spotify.client"
let debounceInterval: CFAbsoluteTime = 3

// Read it with: /usr/bin/log show --last 1h --predicate 'subsystem == "com.isdelnorte.nomusic"'
let agentLog = OSLog(subsystem: "com.isdelnorte.nomusic", category: "agent")

// Asks Spotify to play and checks once per second that it did: right after a cold
// start it can accept the order and still stay silent.
final class SpotifyPlayer {
    static let shared = SpotifyPlayer()
    private static let maxAttempts = 15
    private static let permissionDenied = -1743 // errAEEventNotPermitted

    private var attemptsLeft = 0
    // Top-level `let`s in main.swift initialize eagerly; `lazy` defers loading the
    // AppleScript component until Spotify actually has to play.
    private lazy var script = NSAppleScript(source: """
        with timeout of 5 seconds
            tell application id "\(spotifyID)"
                if player state is playing then return true
                play
                return false
            end tell
        end timeout
        """)

    func play(after delay: TimeInterval) {
        let isIdle = attemptsLeft == 0
        attemptsLeft = Self.maxAttempts
        if isIdle { scheduleAttempt(after: delay) }
    }

    private func scheduleAttempt(after delay: TimeInterval) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { self.attempt() }
    }

    private func attempt() {
        // Without this check the script itself would reopen a Spotify that was just closed.
        guard isRunning(spotifyID) else {
            os_log("Spotify closed before it started playing", log: agentLog, type: .error)
            attemptsLeft = 0
            return
        }

        var error: NSDictionary?
        let result = script?.executeAndReturnError(&error)
        attemptsLeft -= 1

        if error == nil, result?.booleanValue == true {
            os_log("Spotify is playing", log: agentLog, type: .default)
            attemptsLeft = 0
            return
        }

        let code = error?[NSAppleScript.errorNumber] as? Int
        if code == Self.permissionDenied {
            os_log("No permission to control Spotify: allow it in Privacy & Security > Automation",
                   log: agentLog, type: .error)
            attemptsLeft = 0
            return
        }
        if attemptsLeft == 0 {
            os_log("Spotify did not start playing (last error: %{public}d)", log: agentLog, type: .error, code ?? 0)
            return
        }
        scheduleAttempt(after: 1)
    }
}

var lastReplaceTime: CFAbsoluteTime = 0
// Music opened on purpose (holding Shift), so waking the Mac doesn't close it.
var allowedMusicPID: pid_t?

func isRunning(_ bundleID: String) -> Bool {
    !NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).isEmpty
}

// Resolve by bundle ID so Spotify works from ~/Applications or any other path.
func spotifyURL() -> URL? {
    NSWorkspace.shared.urlForApplication(withBundleIdentifier: spotifyID)
}

func close(_ music: NSRunningApplication) {
    if music.forceTerminate() {
        os_log("Closed Music", log: agentLog, type: .default)
    } else {
        os_log("Could not close Music", log: agentLog, type: .error)
    }
}

func launchSpotifyAndPlay(at url: URL) {
    guard !isRunning(spotifyID) else {
        SpotifyPlayer.shared.play(after: 0.5)
        return
    }
    NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration()) { _, error in
        DispatchQueue.main.async {
            if let error = error {
                os_log("Could not open Spotify: %{public}@", log: agentLog, type: .error, error.localizedDescription)
            } else {
                SpotifyPlayer.shared.play(after: 1)
            }
        }
    }
}

// Closes Music and opens Spotify, at most once per debounce window.
// Music is always closed; only the Spotify part is debounced.
func replace(_ music: NSRunningApplication) {
    guard let url = spotifyURL() else {
        os_log("Spotify is not installed: leaving Music open", log: agentLog, type: .error)
        return
    }
    if NSEvent.modifierFlags.contains(.shift) {
        os_log("Shift is held: leaving Music open", log: agentLog, type: .default)
        allowedMusicPID = music.processIdentifier
        return
    }
    close(music)

    let now = CFAbsoluteTimeGetCurrent()
    guard now - lastReplaceTime > debounceInterval else { return }
    lastReplaceTime = now
    launchSpotifyAndPlay(at: url)
}

// At login and on wake nobody pressed Play, so Music is closed and Spotify stays as it was.
func closeRunningMusic() {
    guard spotifyURL() != nil else { return }
    NSRunningApplication.runningApplications(withBundleIdentifier: musicID)
        .filter { $0.processIdentifier != allowedMusicPID }
        .forEach(close)
}

let center = NSWorkspace.shared.notificationCenter

closeRunningMusic()

// Stored as globals so they live for the process lifetime
let _obs1: Any = center.addObserver(
    forName: NSWorkspace.willLaunchApplicationNotification,
    object: nil,
    queue: .main
) { notification in
    guard let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
          app.bundleIdentifier == musicID else { return }
    replace(app)
}

let _obs2: Any = center.addObserver(
    forName: NSWorkspace.didWakeNotification,
    object: nil,
    queue: .main
) { _ in
    DispatchQueue.main.asyncAfter(deadline: .now() + 2) { closeRunningMusic() }
}

RunLoop.main.run()
