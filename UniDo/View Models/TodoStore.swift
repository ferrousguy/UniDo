//
//  TodoStore.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/22/25.
//

import Observation

@Observable
@MainActor
class TodoStore {
  private(set) var state = TodoState()
  private var middlewares: [Middleware] = []
  
  private var stateHistory: [TodoState] = []
  private let maxHistorySize = 50
  
  init(middlewares: [Middleware] = []) {
    self.middlewares = middlewares
    self.stateHistory = [state]
  }
  
  func dispatch(_ action: TodoAction) {
    for middleware in middlewares {
      middleware.process(action: action, state: state, dispatch: dispatch)
    }
    
    // Reduce
    let oldState = state
    state = todoReducer(state: state, action: action)
    
    // Track history
    stateHistory.append(state)
    if stateHistory.count > maxHistorySize {
      stateHistory.removeFirst()
    }
    
    // Log state changes in debug
    #if DEBUG
    if oldState != state {
      print("Action: \(action)")
      print("State changed: \(oldState) -> \(state)")
    }
    #endif
  }
  
  func rewindToState(at index: Int) {
    guard index >= 0, index < stateHistory.count else { return }
    state = stateHistory[index]
    stateHistory = Array(stateHistory.prefix(index + 1))
  }
  
  var canUndo: Bool {
    stateHistory.count > 1
  }
  
  func undo() {
    guard stateHistory.count > 1 else { return }
    stateHistory.removeLast()
    state = stateHistory.last!
  }
}
