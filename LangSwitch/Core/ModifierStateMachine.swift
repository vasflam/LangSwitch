//
//  ModifierStateMachine.swift
//  LangSwitch
//
//  Created by user on 28.11.2026.
//

enum CommandKey: Equatable {
    case left
    case right
}

struct ModifierStateMachine {
    
    private enum State {
        case idle
        case candidate(CommandKey)
        case cancelled
    }
    
    private var state: State = .idle
    
    mutating func commandChanged(
        _ key: CommandKey,
        isPressed: Bool,
        anyCommandPressed: Bool,
        otherModifiersPressed: Bool
    ) -> CommandKey? {
        switch state {
        case .idle:
            if isPressed {
                state = otherModifiersPressed
                    ? .cancelled
                    : .candidate(key)
            }
            
        case .candidate(let candidate):
            if isPressed {
                state = .cancelled
            } else if key == candidate {
                state = anyCommandPressed
                ? .cancelled
                : .idle
                
                if !anyCommandPressed && !otherModifiersPressed {
                    return candidate
                }
            } else {
                state = anyCommandPressed
                ? .cancelled
                : .idle
            }
        case .cancelled:
            if !anyCommandPressed {
                state = .idle
            }
        }
        
        return nil
    }
    
    mutating func cancel() {
        if case .candidate = state {
            state = .cancelled
        }
    }
    
    mutating func reset() {
        state = .idle
    }
}
