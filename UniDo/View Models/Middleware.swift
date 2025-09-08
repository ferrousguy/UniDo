//
//  Middleware.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/28/25.
//

import Foundation

protocol Middleware {
  func process(action: TodoAction, state: TodoState, dispatch: @escaping (TodoAction) -> Void)
}

class AuthMiddleware: Middleware {
  private let authService: AuthService
  
  init(authService: AuthService) {
    self.authService = authService
  }
  
  func process(action: TodoAction, state: TodoState, dispatch: @escaping (TodoAction) -> Void) {
    let requiresAuth = switch action {
      case .createList, .deleteList, .updateList, .addTodo, .deleteTodo, .shareList, .unshareList:
        true
      default:
        false
    }
    
    if requiresAuth, authService.currentUser == nil {
      // Store pending action and trigger path
      dispatch(.setPendingAction(action))
      dispatch(.setError("Authentication required"))
      authService.showLoginPrompt()
      return
    }
    
    switch action {
      case let .createList(name, _):
        if let userId = authService.currentUser?.id.uuidString {
          dispatch(.createList(name: name, userId: userId))
        }
      case .deleteList(let id, let userId):
        if let userId = authService.currentUser?.id.uuidString {
          dispatch(.deleteList(id: id, userId: userId))
        }
      default:
        break
    }
  }
}

class SideEffectsMiddleware: Middleware {
  func process(action: TodoAction, state: TodoState, dispatch: @escaping (TodoAction) -> Void) {
    switch action {
      case let .shareList(listId, email, userId):
        Task {
          do {
            // Simulate API call
            try await Task.sleep(nanoseconds: 1_000_000_000)
            
            // Simulate success/failure
            if Bool.random() {
              dispatch(.listShared(listId: listId, email: email))
            } else {
              dispatch(.listShareFailed(
                listId: listId,
                error: "Failed to share list"
              ))
            }
          } catch {
            dispatch(.listShareFailed(
              listId: listId,
              error: error.localizedDescription
            ))
          }
        }
        
      default:
        break
    }
  }
}

class LoggingMiddleware: Middleware {
  func process(action: TodoAction, state: TodoState, dispatch: @escaping (TodoAction) -> Void) {
    let timestamp = Date()
    let listCount = state.lists.count
    let todoCount = state.totalTodos
    
    print("""
        🎬 [\(timestamp)]
        Action: \(action)
        Lists: \(listCount), Todos: \(todoCount)
        Loading: \(state.isLoading)
        Error: \(state.lastError ?? "none")
        ---
        """)
  }
}

class AnalyticsMiddleware: Middleware {
  func process(action: TodoAction, state: TodoState, dispatch: @escaping (TodoAction) -> Void) {
    switch action {
      case .createList:
        Analytics.track("list_created", properties: [
          "total_lists": state.lists.count + 1
        ])
        
      case .addTodo:
        Analytics.track("todo_added", properties: [
          "total_todos": state.totalTodos + 1
        ])
        
      case .toggleTodo:
        Analytics.track("todo_toggled")
        
      case .shareList:
        Analytics.track("list_shared")
        
      default:
        break
    }
  }
}
