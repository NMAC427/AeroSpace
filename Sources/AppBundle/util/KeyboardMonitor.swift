import AppKit

struct KeyboardEvent {
    let flags: CGEventFlags
    let keyCode: UInt32
}

enum KeyboardMonitorEventAction: Equatable {
    case handle
    case reenable
    case forward
}

final class KeyboardMonitor {
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private let handler: (KeyboardEvent) -> Bool

    init?(handler: @escaping (KeyboardEvent) -> Bool) {
        self.handler = handler
        guard start() else { return nil }
    }

    static func action(for type: CGEventType) -> KeyboardMonitorEventAction {
        switch type {
            case .keyDown: .handle
            case .tapDisabledByTimeout, .tapDisabledByUserInput: .reenable
            default: .forward
        }
    }

    private func start() -> Bool {
        let mask = CGEventMask(1 << CGEventType.keyDown.rawValue)
        guard let eventTap = unsafe CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: mask,
            callback: { (proxy, type, event, refcon) in
                if let refcon = unsafe refcon {
                    let this = unsafe Unmanaged<KeyboardMonitor>.fromOpaque(refcon).takeUnretainedValue()
                    switch KeyboardMonitor.action(for: type) {
                        case .handle:
                            let flags = event.flags
                            let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
                            let keyboardEvent = KeyboardEvent(flags: flags, keyCode: UInt32(keyCode))
                            if this.handler(keyboardEvent) {
                                return nil
                            }
                        case .reenable:
                            if let eventTap = this.eventTap {
                                CGEvent.tapEnable(tap: eventTap, enable: true)
                            }
                        case .forward:
                            break
                    }
                }
                return unsafe Unmanaged.passUnretained(event)
            },
            userInfo: unsafe Unmanaged.passUnretained(self).toOpaque(),
        ) else {
            return false
        }
        self.eventTap = eventTap

        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0)
        CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: eventTap, enable: true)
        return true
    }

    deinit {
        if let eventTap {
            CGEvent.tapEnable(tap: eventTap, enable: false)
            CFMachPortInvalidate(eventTap)
        }
        if let runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        }
    }
}
