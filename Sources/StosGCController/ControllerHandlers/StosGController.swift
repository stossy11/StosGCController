// pretend the Xcode header is here i'm stuck using vscode

#if canImport(GameController)
import GameController

public typealias ButtonCallback = (_ button: StosGControllerButton, _ isPressed: Bool) -> Void
public typealias StickCallback = (_ stick: StosGControllerStick) -> Void

public class StosGController {
    public var controller: GCController
    public var index: Int

    public init(_ controller: GCController, index: Int) {
        self.controller = controller
        self.index = index
    }

    public func bindStickHandlers(deadzone: (Float, Float) = (0.15, 0.15), onEvent: @escaping StickCallback) {
        if let gamepad = controller.extendedGamepad {
            // left Thumbstick
            gamepad.leftThumbstick.valueChangedHandler = { dpad, xValue, yValue in
                let x = abs(xValue) > deadzone.0 ? xValue : 0
                let y = abs(yValue) > deadzone.0 ? yValue : 0
                
                onEvent(.left(x, y))
            }

            // right Thumbstick
            gamepad.rightThumbstick.valueChangedHandler = { dpad, xValue, yValue in
                let x = abs(xValue) > deadzone.1 ? xValue : 0
                let y = abs(yValue) > deadzone.1 ? yValue : 0
                
                onEvent(.right(x, y))
            }
        }

    }

    func bind(_ input: GCControllerButtonInput?, to mappedButton: StosGControllerButton, onEvent: @escaping ButtonCallback) {
        input?.pressedChangedHandler = { _, _, isPressed in
            onEvent(mappedButton, isPressed)
        }
    }

    public func bindPressedHandlers(onEvent: @escaping ButtonCallback) {
        func bind(_ input: GCControllerButtonInput?, to mappedButton: StosGControllerButton) {
            input?.pressedChangedHandler = { _, _, isPressed in
                onEvent(mappedButton, isPressed)
            }
        }

        if let gamepad = controller.extendedGamepad {
            // main buttons
            bind(gamepad.buttonA, to: .A)
            bind(gamepad.buttonB, to: .B)
            bind(gamepad.buttonX, to: .X)
            bind(gamepad.buttonY, to: .Y)

            // shoulders and triggers
            bind(gamepad.leftShoulder, to: .leftShoulder)
            bind(gamepad.rightShoulder, to: .rightShoulder)
            bind(gamepad.leftTrigger, to: .leftTrigger)
            bind(gamepad.rightTrigger, to: .rightTrigger)

            // menu / system buttons
            bind(gamepad.buttonMenu, to: .start)
            bind(gamepad.buttonOptions, to: .back)
            bind(gamepad.buttonHome, to: .guide)

            // thumbstick clicks (L3 / R3)
            bind(gamepad.leftThumbstickButton, to: .leftStick)
            bind(gamepad.rightThumbstickButton, to: .rightStick)

            // dpad directions
            bind(gamepad.dpad.up, to: .dPadUp)
            bind(gamepad.dpad.down, to: .dPadDown)
            bind(gamepad.dpad.left, to: .dPadLeft)
            bind(gamepad.dpad.right, to: .dPadRight)
            
        } else if let micro = controller.microGamepad {
            bind(micro.buttonA, to: .A)
            bind(micro.buttonX, to: .X)
            bind(micro.buttonMenu, to: .start)

            bind(micro.dpad.up, to: .dPadUp)
            bind(micro.dpad.down, to: .dPadDown)
            bind(micro.dpad.left, to: .dPadLeft)
            bind(micro.dpad.right, to: .dPadRight)
        }
    }
}
#endif