// todo add xcode header

import Foundation
import SwiftUI
import StosGCController
import GameController
import Combine

struct ButtonCallbackHandler {
    var controllerIndex: Int
    var callback: ButtonCallback
}

struct StickCallbackHandler {
    var controllerIndex: Int
    var callback: StickCallback
}

class StosGCManager: ObservableObject {
    @Published var controllers: [StosGController] = [] {
        didSet {
            for changed in controllersChanged.values {
                changed(controllers)
            }
        }
    }

    private var buttonHandlers: [String: ButtonCallbackHandler] = [:]
    private var stickHandlers: [String: StickCallbackHandler] = [:]
    private var cancellables = Set<AnyCancellable>()

    private var controllersChanged: [String: ([StosGController]) -> Void] = [:]  

    static var shared: StosGCManager = .init()
    
    init() {
        setControllers()

        NotificationCenter.default.publisher(for: .GCControllerDidConnect)
            .sink { [weak self] _ in
                self?.setControllers()
            }
            .store(in: &cancellables)

        NotificationCenter.default.publisher(for: .GCControllerDidDisconnect)
            .sink { [weak self] _ in
                self?.setControllers()
            }
            .store(in: &cancellables)
    }

    func getControllers() -> [StosGController] {
        var tmpControllers: [StosGController] = []

        for (index, element) in GCController.controllers().enumerated() {
            tmpControllers.append(.init(element, index: index))
        }

        return tmpControllers
    }

    @discardableResult
    func setControllers() -> [StosGController] {
        let controllers = getControllers()

        var indexMap: [Int: Int] = [:]
        for (oldIndex, oldCont) in self.controllers.enumerated() {
            if let newIndex = controllers.firstIndex(where: { $0.controller == oldCont.controller }) {
                indexMap[oldIndex] = newIndex
            }
        }

        for (uuid, handler) in buttonHandlers {
            if let newIndex = indexMap[handler.controllerIndex] {
                buttonHandlers[uuid]?.controllerIndex = newIndex
            }
        }

        for (uuid, handler) in stickHandlers {
            if let newIndex = indexMap[handler.controllerIndex] {
                stickHandlers[uuid]?.controllerIndex = newIndex
            }
        }

        self.controllers = controllers
        return controllers
    }

    @discardableResult
    func setButtonActionFor(controllerIndex index: Int, onEvent: @escaping ButtonCallback) -> String {
        let uuid = UUID().uuidString
        buttonHandlers[uuid] = .init(controllerIndex: index, callback: onEvent)
        return uuid
    }

    func removeButtonHandler(uuid: String) {
        guard let removedHandler = buttonHandlers.removeValue(forKey: uuid),
              let controller = controllers[safe: removedHandler.controllerIndex],
              let nextHandler = buttonHandlers.values.first(where: { $0.controllerIndex == removedHandler.controllerIndex }) else {
            return
        }
        
        controller.bindPressedHandlers(onEvent: nextHandler.callback)
    }

    @discardableResult
    func addOnControllerHandler(_ changed: @escaping ([StosGController]) -> Void) -> String {
        let uuid = UUID().uuidString
        self.controllersChanged[uuid] = changed
        return uuid  
    }

    func removeOnControllerHandler(uuid: String) {
        self.controllersChanged.removeValue(forKey: uuid)
    }

    @discardableResult
    func setStickActionFor(controllerIndex index: Int, onEvent: @escaping StickCallback) -> String {
        let uuid = UUID().uuidString
        stickHandlers[uuid] = .init(controllerIndex: index, callback: onEvent)
        return uuid
    }

    func removeStickHandler(uuid: String) {
        guard let removedHandler = stickHandlers.removeValue(forKey: uuid),
              let controller = controllers[safe: removedHandler.controllerIndex],
              let nextHandler = stickHandlers.values.first(where: { $0.controllerIndex == removedHandler.controllerIndex }) else {
            return
        }
        
        controller.bindStickHandlers(onEvent: nextHandler.callback)
    }
}

internal extension Collection {
    subscript(safe index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}