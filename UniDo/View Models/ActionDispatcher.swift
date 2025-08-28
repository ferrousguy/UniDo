//
//  ActionDispatcher.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/27/25.
//

import SwiftUI

@Observable
class ActionDispatcher {
  private let store: TodoStore
  private let authService: AuthService
  
  var pendingAuthAction: (any Action)?
  var isExecuting = false
  
  init(store: TodoStore, authService: AuthService) {
    self.store = store
    self.authService = authService
  }
  
  func dispatch<A: Action>(_ action: A) async -> A.Result {
    isExecuting = true
    defer { isExecuting = false }
    
    if let authAction = action as? any AuthRequiredAction {
      guard let user = authService.currentUser else {
        pendingAuthAction = action
        if A.Result.self == Bool.self {
          return false as! A.Result
        } else if A.Result.self == Optional<TodoList>.self {
          return Optional<TodoList>.none as! A.Result
        } else if A.Result.self == Optional<Todo>.self {
          return Optional<Todo>.none as! A.Result
        }
        fatalError("Unhandled return type: \(A.Result.self)")
      }
      
      if let createAction = authAction as? CreateListAction {
        let authedAction = CreateListAction(
          name: createAction.name,
          userId: user.id.uuidString
        )
        return await authedAction.execute(in: store) as! A.Result
      } else if let deleteAction = authAction as? DeleteListAction {
        let authedAction = DeleteListAction(
          list: deleteAction.list,
          userId: user.id.uuidString
        )
        return await authedAction.execute(in: store) as! A.Result
      } else if let shareAction = authAction as? ShareListAction {
        let authedAction = ShareListAction(
          list: shareAction.list,
          withEmail: shareAction.withEmail,
          userId: user.id.uuidString
        )
        return await authedAction.execute(in: store) as! A.Result
      } else if let addAction = authAction as? AddTodoAction {
        let authedAction = AddTodoAction(
          list: addAction.list,
          title: addAction.title,
          userId: user.id.uuidString
        )
        return await authedAction.execute(in: store) as! A.Result
      }
    }
    
    return await action.execute(in: store)
  }
  
  func retryPendingAction() async {
    guard let action = pendingAuthAction else { return }
    pendingAuthAction = nil
    
    await dispatchErased(action)
  }
  
  private func dispatchErased(_ action: any Action) async {
    if let createAction = action as? CreateListAction {
      _ = await dispatch(createAction)
    } else if let deleteAction = action as? DeleteListAction {
      _ = await dispatch(deleteAction)
    } else if let shareAction = action as? ShareListAction {
      _ = await dispatch(shareAction)
    } else if let addAction = action as? AddTodoAction {
      _ = await dispatch(addAction)
    } else if let toggleAction = action as? ToggleTodoAction {
      _ = await dispatch(toggleAction)
    }
  }
}
