// pretend the Xcode header is here lmfao

import Foundation

// because i want to support the earliest versions of iOS i possibly can, legacy apis are needed
public class ButtonRegistry {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var _items: Set<StosGControllerButton> = []

    public static func insert(_ item: StosGControllerButton) {
        lock.withLock {
            _ = _items.insert(item)
        }
    }
    
    public static func contains(_ item: StosGControllerButton) -> Bool {
        lock.withLock {
            _items.contains(item)
        }
    }

    public static func contains(where predicate: (StosGControllerButton) -> Bool) -> Bool {
        lock.withLock {
            _items.contains(where: predicate)
        }
    }
    
    public static var allItems: Set<StosGControllerButton> {
        lock.withLock {
            _items
        }
    }
}
