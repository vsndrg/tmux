import AppKit
import Carbon
import notify

// One instance per tmux server. Only register these shortcuts while its
// local WezTerm client is active. Carbon delivers real down/up pairs.
let signature: OSType = 0x56544B59
let keys = [
    kVK_ANSI_1, kVK_ANSI_2, kVK_ANSI_3, kVK_ANSI_4, kVK_ANSI_5,
    kVK_ANSI_6, kVK_ANSI_7, kVK_ANSI_8, kVK_ANSI_9, kVK_ANSI_0,
    kVK_ANSI_P, kVK_ANSI_N
]
let names = Array("1234567890PN").map { "M-" + String($0) }

struct Presses {
    private var held = Set<Int>()
    mutating func handle(_ key: Int, down: Bool) -> Bool {
        if down { return held.insert(key).inserted }
        held.remove(key)
        return false
    }
}

let args = CommandLine.arguments
if args.count == 2 && args[1] == "--test" {
    var p = Presses()
    for key in keys.indices {
        for _ in 0..<10 {
            precondition(p.handle(key, down: true))
            for _ in 0..<100 { precondition(!p.handle(key, down: true)) }
            precondition(!p.handle(key, down: false))
        }
    }
    print("OK: 120 presses, 12000 repeats, 120 releases")
    exit(0)
}

guard args.count == 3, let server = Int32(args[2]) else { exit(2) }
let socket = args[1]
let lockPath = socket + ".tab-keys"
let fd = open(lockPath, O_CREAT | O_RDWR | O_NOFOLLOW, 0o600)
guard fd >= 0, flock(fd, LOCK_EX | LOCK_NB) == 0 else { exit(0) }
let executable = URL(fileURLWithPath: args[0]).deletingLastPathComponent().appendingPathComponent("tmux")
let io = DispatchQueue(label: "vsnd.tab-keys")
let app = NSApplication.shared
app.setActivationPolicy(.prohibited)
let workspace = NSWorkspace.shared
var refs = [EventHotKeyRef]()
var client: String?
var presses = Presses()
var generation = 0

@discardableResult
func tmux(_ arguments: [String]) -> String {
    let proc = Process(), pipe = Pipe()
    proc.executableURL = executable
    proc.arguments = ["-S", socket] + arguments
    proc.standardOutput = pipe
    proc.standardError = FileHandle.nullDevice
    do { try proc.run() } catch { return "" }
    let output = pipe.fileHandleForReading.readDataToEndOfFile()
    proc.waitUntilExit()
    return proc.terminationStatus == 0 ? String(decoding: output, as: UTF8.self) : ""
}

let selectClient: @MainActor (String?) -> Void = { next in
    guard next != client || refs.isEmpty else { return }
    defer {
        let state = "\(getpid()) \(next ?? "inactive") \(refs.count)\n"
        ftruncate(fd, 0)
        _ = state.withCString { pwrite(fd, $0, strlen($0), 0) }
    }
    for ref in refs { UnregisterEventHotKey(ref) }
    refs.removeAll()
    presses = Presses()
    client = next
    guard next != nil else { return }
    for (index, key) in keys.enumerated() {
        let mods = optionKey | (index >= 10 ? shiftKey : 0)
        var ref: EventHotKeyRef?
        let id = EventHotKeyID(signature: signature, id: UInt32(index))
        let status = RegisterEventHotKey(UInt32(key), UInt32(mods), id,
                                         GetApplicationEventTarget(), 0, &ref)
        if status == noErr, let ref { refs.append(ref) }
    }
}

@MainActor func refresh() {
    generation += 1
    let current = generation
    guard workspace.frontmostApplication?.executableURL?.lastPathComponent == "wezterm-gui" else {
        selectClient(nil)
        return
    }
    io.async {
        let lines = tmux(["list-clients", "-F", "#{client_termname} #{client_flags} #{client_name}"])
        let active = lines.split(separator: "\n").compactMap { line -> String? in
            let fields = line.split(separator: " ", maxSplits: 2)
            guard fields.count == 3, fields[0] == "wezterm",
                  fields[1].split(separator: ",").contains("focused"),
                  fields[2].hasPrefix("/dev/tty") else { return nil }
            return String(fields[2])
        }
        DispatchQueue.main.async {
            guard generation == current else { return }
            selectClient(active.count == 1 ? active[0] : nil)
        }
    }
}

var events = [kEventHotKeyPressed, kEventHotKeyReleased].map {
    EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32($0))
}
let status = InstallEventHandler(GetApplicationEventTarget(), { _, event, _ in
    guard let event, let target = client else { return OSStatus(eventNotHandledErr) }
    var id = EventHotKeyID()
    guard GetEventParameter(event, EventParamName(kEventParamDirectObject),
        EventParamType(typeEventHotKeyID), nil, MemoryLayout<EventHotKeyID>.size,
        nil, &id) == noErr, id.signature == signature, names.indices.contains(Int(id.id))
        else { return OSStatus(eventNotHandledErr) }
    let index = Int(id.id)
    if presses.handle(index, down: GetEventKind(event) == UInt32(kEventHotKeyPressed)) {
        io.async { tmux(["send-keys", "-K", "-c", target, names[index]]) }
    }
    return noErr
}, events.count, &events, nil, nil)
guard status == noErr else { exit(1) }

let monitor = DispatchSource.makeProcessSource(identifier: server, eventMask: .exit, queue: .main)
monitor.setEventHandler { unlink(lockPath); exit(0) }
monitor.resume()
var token: Int32 = 0
notify_register_dispatch("com.vsndrg.tmux.focus.\(server)", &token, .main) { _ in DispatchQueue.main.async { refresh() } }
let observer = workspace.notificationCenter.addObserver(
    forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main
) { _ in DispatchQueue.main.async { refresh() } }
DispatchQueue.main.async { refresh() }
app.run()
