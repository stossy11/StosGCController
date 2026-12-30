// add Xcode Header

import SwiftUI
import StosGCController


public typealias ControllerChangeCallback = ([StosGController]) -> Void
public typealias AllActionCallback = ([(StosGController, ButtonAndStickCallbackWrapper)]) -> Void

public class ButtonAndStickCallbackWrapper {
    public var buttonCallback: ButtonCallback? {
        didSet {
            callback(buttonCallback, stickCallback)
        }
    }
    
    public var stickCallback: StickCallback? {
        didSet {
            callback(buttonCallback, stickCallback)
        }
    }

    private var callback: (ButtonCallback?, StickCallback?) -> Void = { _,_ in }

    init() {}

    internal func didChange(callback: @escaping (ButtonCallback?, StickCallback?) -> Void) {
        self.callback = callback
    }
}

public extension View {
    @ViewBuilder
    func onGCButtonAction(controllerIndex index: Int? = nil, action: @escaping ButtonCallback) -> some View {
        if StosGCManager.shared.controllers.isEmpty {
            self    
        } else {
            modifier(StosButtonViewModifier(index: index ?? 0, callback: action))
        } 
    }

    @ViewBuilder
    func onGCStickAction(controllerIndex index: Int? = nil, action: @escaping StickCallback) -> some View {
        if StosGCManager.shared.controllers.isEmpty {
            self    
        } else {
            modifier(StosStickViewModifier(index: index ?? 0, callback: action))
        } 
    }

    @ViewBuilder
    func gameControllers(_ controllers: @escaping ControllerChangeCallback) -> some View {
        modifier(StosControllerChangeViewModifier(callback: controllers))
    }

    @ViewBuilder
    func onGCAllAction(_ controllers: @escaping AllActionCallback) -> some View {
        modifier(StosControllerAllViewModifier(callback: controllers))
    }
}

struct StosControllerAllViewModifier: ViewModifier {
    @ObservedObject var controllerManager: StosGCManager = .shared
    @State private var callbackUUID: String? = nil   
    @State private var buttonCallbackUUIDs: [Int: String] = [:]   
    @State private var stickCallbackUUIDs: [Int: String] = [:] 

    func onChange(controller: StosGController, buttonCallback: ButtonCallback?, stickCallback: StickCallback?) {
        if let buttonCallbackUUID = buttonCallbackUUIDs[controller.index] {
            controllerManager.removeButtonHandler(uuid: buttonCallbackUUID)
        }

        if let buttonCallback {
            buttonCallbackUUIDs[controller.index] = controllerManager.setButtonActionFor(controllerIndex: controller.index, onEvent: buttonCallback)
        } 

        if let stickCallbackUUID = stickCallbackUUIDs[controller.index] {
            controllerManager.removeStickHandler(uuid: stickCallbackUUID)
        }

        if let stickCallback {
            stickCallbackUUIDs[controller.index] = controllerManager.setStickActionFor(controllerIndex: controller.index, onEvent: stickCallback)
        }
    }

    var callback: AllActionCallback

    func body(content: Content) -> some View {
        content
            .onAppear {
                setControllers()

                callbackUUID = StosGCManager.shared.addOnControllerHandler({ controllers in 
                    setControllers()
                })
            }
            .onDisappear {
                guard let callbackUUID else {
                    return
                }

                controllerManager.removeOnControllerHandler(uuid: callbackUUID)

                for uuid in buttonCallbackUUIDs.values {
                    controllerManager.removeButtonHandler(uuid: uuid)
                }

                for uuid in stickCallbackUUIDs.values {
                    controllerManager.removeStickHandler(uuid: uuid)
                }
            }
    }

    func setControllers() {
        var controllers: [(StosGController, ButtonAndStickCallbackWrapper)] = []

        for controller in StosGCManager.shared.controllers {
            let callbackWrapper: ButtonAndStickCallbackWrapper = .init()

            callbackWrapper.didChange(callback: { button, stick in
                onChange(controller: controller, buttonCallback: button, stickCallback: stick)
            })

            controllers.append((controller, callbackWrapper))
        }
        
        callback(controllers)
    }
}


struct StosControllerChangeViewModifier: ViewModifier {
    @ObservedObject var controllerManager: StosGCManager = .shared
    @State private var callbackUUID: String? = nil   

    var callback: ([StosGController]) -> Void

    func body(content: Content) -> some View {
        content
            .onAppear {
                callback(StosGCManager.shared.controllers)
                callbackUUID = StosGCManager.shared.addOnControllerHandler(callback)
            }
            .onDisappear {
                guard let callbackUUID else {
                    return
                }

                controllerManager.removeOnControllerHandler(uuid: callbackUUID)
            }
    }
}


struct StosButtonViewModifier: ViewModifier {
    @ObservedObject var controllerManager: StosGCManager = .shared
    @State private var callbackUUID: String? = nil

    var index: Int    
    var callback: ButtonCallback

    func body(content: Content) -> some View {
        content
            .onAppear {
                callbackUUID = controllerManager.setButtonActionFor(controllerIndex: index, onEvent: callback)
            }
            .onDisappear {
                guard let callbackUUID else {
                    return
                }

                controllerManager.removeButtonHandler(uuid: callbackUUID)
            }
    }
}

struct StosStickViewModifier: ViewModifier {
    @ObservedObject var controllerManager: StosGCManager = .shared
    @State private var callbackUUID: String? = nil

    var index: Int    
    var callback: StickCallback

    func body(content: Content) -> some View {
        content
            .onAppear {
                callbackUUID = controllerManager.setStickActionFor(controllerIndex: index, onEvent: callback)
            }
            .onDisappear {
                guard let callbackUUID else {
                    return
                }

                controllerManager.removeStickHandler(uuid: callbackUUID)
            }
    }
}

