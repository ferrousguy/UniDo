//
//  Actions.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/23/25.
//

import SwiftUI

protocol Action {
  associatedtype Result
  func execute(in store: TodoStore) async -> Result
}

protocol AuthRequiredAction: Action {
  var userId: String { get }
}

protocol AsyncAction: Action {
  func executeAsync(in store: TodoStore) async -> Result
}

struct CreateListAction: AuthRequiredAction {
  let name: String
  let userId: String
  
  func execute(in store: TodoStore) async -> TodoList? {
    let newList = TodoList(name: name, ownerId: userId)
    store.appendList(newList)
    return newList
  }
}

struct DeleteListAction: AuthRequiredAction {
  let list: TodoList
  let userId: String
  
  func execute(in store: TodoStore) async -> Bool {
    guard list.ownerId == userId else {
      store.setError("Can only delete your own lists")
      return false
    }
    
    store.removeList(list)
    return true
  }
}

struct ShareListAction: AuthRequiredAction, AsyncAction {
  let list: TodoList
  let withEmail: String
  let userId: String
  
  func execute(in store: TodoStore) async -> Bool {
    return await executeAsync(in: store)
  }
  
  func executeAsync(in store: TodoStore) async -> Bool {
    store.setLoading(true)
    defer { store.setLoading(false) }
    
    try? await Task.sleep(nanoseconds: 1_000_000_000)
    
    var updatedList = list
    updatedList.sharedWith.append(withEmail)
    store.updateList(updatedList)
    return true
  }
}

struct AddTodoAction: AuthRequiredAction {
  let list: TodoList
  let title: String
  let userId: String
  
  func execute(in store: TodoStore) async -> Todo? {
    let todo = Todo(title: title)
    var updatedList = list
    updatedList.todos.append(todo)
    store.updateList(updatedList)
    return todo
  }
}

struct ToggleTodoAction: Action {
  let todo: Todo
  let list: TodoList
  
  func execute(in store: TodoStore) async -> Bool {
    guard var updatedList = store.getList(list.id),
          let todoIndex = updatedList.todos.firstIndex(where: { $0.id == todo.id }) else {
      return false
    }
    
    updatedList.todos[todoIndex].isCompleted.toggle()
    store.updateList(updatedList)
    return true
  }
  
}
